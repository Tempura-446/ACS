class_name Cup
## The Contest of Five Peaks: every twenty days the sects send champions to one stage.

const EVERY := 20
const STANCES := {"press": ["Press", "wait"], "wait": ["Wait", "feint"], "feint": ["Feint", "press"]}  ## each beats the one named
const TELLS := {"press": ["Their weight is on the front foot.", "They have not blinked since the bow."], "wait": ["They breathe slowly and look at your hands.", "Their blade has not moved at all."], "feint": ["Their eyes go left. Their feet do not.", "They are smiling at something behind you."]}
const ROUNDS := ["First round", "Half of the peaks", "The last bout"]
const STYLE := ["Master of the Quiet Step", "the Unbeaten", "of the Broken Fan", "Ninth Pupil", "the Laughing Spear", "Three-Cup"]

static func open(g: Dictionary) -> bool:
	return g.goal >= 8

static func days_left(g: Dictionary) -> int:
	return maxi(0, ceili((g.cup.next - g.time) / float(Data.DAY)))

static func daily(g: Dictionary) -> void:
	if not open(g): return
	if not g.cup.next: g.cup.next = g.time + 5 * Data.DAY
	if days_left(g) == 4 and g.cup.who < 0: Sim.say(g, "The Contest of Five Peaks opens in four days. Choose a champion in World.", "good")
	if g.time < g.cup.next or g.enemies or g.event or g.trib or g.bout: return
	g.cup.next = g.time + EVERY * Data.DAY
	var d := Person.find(g, g.cup.who)
	g.cup.who = -1
	if d.is_empty() or Region.can_go(d):
		g.fame = maxi(0, g.fame - 3)
		Sim.say(g, "The Contest of Five Peaks was held without us. People noticed." if d.is_empty() else "%s was not fit to climb the stage. The Contest of Five Peaks was held without us." % d.name, "bad")
		return
	d.task = {}
	g.bout = {"who": d.id, "round": 0, "result": "", "foes": []}
	var left: Array = g.sects.keys().filter(func(id: String) -> bool: return id != Demonic.sect(g))  # nobody invites them
	for i in 3:
		var sect: String = Rng.pick(g, left)
		left.erase(sect)
		g.bout.foes.append({"sect": sect, "name": "%s, %s" % [Rng.pick(g, Data.NAME_B), Rng.pick(g, STYLE)], "look": Rng.i(g, 0, 9999), "might": (14 + g.sects[sect].power * 0.24) * (0.8 + i * 0.25) * [0.85, 1.0, 1.15][g.hard]})
	_open(g)

static func _open(g: Dictionary) -> void:
	var b: Dictionary = g.bout
	b.us = 0
	b.them = 0
	b.art = true
	b.last = "The drum stops."
	_intend(g)

static func _intend(g: Dictionary) -> void:
	var b: Dictionary = g.bout
	b.will = Rng.pick(g, STANCES.keys())
	# What they show is usually true.
	b.tell = Rng.pick(g, TELLS[b.will if Rng.chance(g, 0.65) else Rng.pick(g, STANCES.keys())])

static func foe(g: Dictionary) -> Dictionary:
	return g.bout.foes[g.bout.round]

static func foe_el(g: Dictionary) -> String: return foe(g).get("el", Sects.ALL[foe(g).sect].el)

## Chance in percent to take the exchange if the stances are even.
static func even(g: Dictionary) -> int:
	var d := Person.any(g, g.bout.who)
	return clampi(roundi(50 + (Person.might(d) / foe(g).might - 1) * 40) + Elements.odds([d], foe_el(g), 14), 10, 88)

static func best_art(g: Dictionary) -> Dictionary:
	var best := {}
	for id: int in Person.any(g, g.bout.who).get("forms", {}):
		if best.is_empty() or art_worth(g, g.arts[id]) > art_worth(g, best): best = g.arts[id]
	return best

## What an art adds to one exchange in percent. The right element against this opponent is worth more than a tier.
static func art_worth(g: Dictionary, a: Dictionary) -> int:
	return 25 + a.tier * 8 + roundi((Elements.edge(a.el, foe_el(g)) - 1) * 40)

## One exchange. First to three wins the bout.
static func act(g: Dictionary, stance: String) -> void:
	var b: Dictionary = g.bout
	if b.is_empty() or b.result: return
	var d := Person.any(g, b.who)
	if d.is_empty():
		b.result = "lost"
		return
	var c := even(g)
	var said := ""
	if stance == "art":
		if not b.art or best_art(g).is_empty(): return
		b.art = false
		c += art_worth(g, best_art(g))
		said = "%s fills the stage. " % best_art(g).name
	elif STANCES[stance][1] == b.will:
		c += 28
		said = "Read them perfectly. "
	elif STANCES[b.will][1] == stance:
		c -= 28
		said = "Walked straight into it. "
	var won := Rng.chance(g, clampi(c, 4, 96) / 100.0)
	b["us" if won else "them"] += 1
	b.last = said + ("The touch is ours." if won else "The touch is theirs.")
	if b.has("peer") and maxi(b.us, b.them) >= 3: Peers.fought(g, d, b.us >= 3)
	elif b.us >= 3:
		Person.learn(d, "combat", 2.0)
		g.cup.won += 1
		if b.round == 2: _champion(g, d)
		else:
			b.round += 1
			_open(g)
			b.last = "%s is through. %s steps onto the stage." % [Lives.short(d), foe(g).name]
	elif b.them >= 3: _out(g, d)
	else: _intend(g)

static func _champion(g: Dictionary, d: Dictionary) -> void:
	var b: Dictionary = g.bout
	b.result = "won"
	g.cup.titles += 1
	Titles.did(d, "cup")
	Zodiac.turn_up(g, 45, "With the prize came a small box, and in it lay %s.")
	g.fame += 20
	var rare := Relics.prize(g)
	if rare: Relics.win(g, rare, "Won at the Contest of Five Peaks by %s" % d.name)
	var it := Relics.piece(g, rare) if rare else Arms.roll(g, "weapon", 3)
	Items.receive(g, d, it)
	g.stock.spirit += 12
	b.last = "The five peaks bow. The prize is %s, and 12 spirit stones for the sect." % it.name
	Sim.say(g, "%s won the Contest of Five Peaks." % d.name, "good", d.id)
	Lives.loyalty(g, d, 12, "The master chose me, and I won")
	Mind.remember(g, d, "pride", "Five peaks bowed to me", 10)
	for o: Dictionary in g.disciples: Person.feel(g, o, "Champions of the five peaks", 12, 6)
	for id: String in g.sects: if g.sects[id].rel > -30: Sects.change(g, id, 5, "They admired our champion")

static func _out(g: Dictionary, d: Dictionary) -> void:
	var b: Dictionary = g.bout
	b.result = "lost"
	g.fame += b.round * 5
	g.stock.spirit += b.round * 3
	d.insight = minf(100, d.insight + 6)
	b.last = "%s is out in %s. The lesson gave 6 insight%s." % [Lives.short(d), ROUNDS[b.round].to_lower(), " and %d spirit stones" % (b.round * 3) if b.round else ""]
	Person.feel(g, d, "Lost before five peaks", -8 if b.round == 0 else 4, 3)
	Sim.say(g, "%s went out of the contest in %s." % [d.name, ROUNDS[b.round].to_lower()], "info", d.id)

static func close(g: Dictionary) -> void:
	if g.bout and g.bout.result: g.bout = {}
