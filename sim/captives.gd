class_name Captives
## Prisoners 囚徒: raiders taken alive. They can be asked, treated well, won over, traded back or let go, once a day each.
## Searching a soul 搜魂 (see Spells) tells everything at once, and costs more than it looks like. Our own people in
## somebody else's cellar are in War.

const EACH := 3  ## to a cell. Without one there is room for a single person in the woodshed
const MOST := 2  ## taken in one raid
const MEAL := {"meals": 2}
const PATIENCE := 6  ## days before their sect begins to mind
## What a raider knows: what it is called, and what it is worth to us.
const KNOWS := {
	"plan": "What comes next", "place": "A place we have not seen", "store": "Where they hid their supplies", "way": "The path behind their mountain", "page": "Something they carried in a boot",
}

static func fresh(g: Dictionary) -> void:
	for k: Array in [["cell", []], ["held", {"n": 0, "won": 0, "back": 0, "told": 0, "searched": 0}], ["trap", 0]]: if not g.has(k[0]): g[k[0]] = k[1]

static func find(g: Dictionary, id: int) -> Dictionary:
	for p: Dictionary in g.cell: if p.id == id: return p
	return {}

static func cells(g: Dictionary) -> Array:
	return g.rooms.filter(func(r: Dictionary) -> bool: return r.type == "cell" and r.done)

static func room_left(g: Dictionary) -> int:
	return maxi(1, Works.room(g.rooms, "cell", EACH, 1)) - g.cell.size()

## Called when a human enemy goes down: some of them are still breathing.
static func take(g: Dictionary, e: Dictionary, by: Dictionary) -> void:
	if not e.human or e.get("exile", -1) >= 0 or War.on(g) or Realm.fighting(g) or room_left(g) < 1 or g.band.get("taken", 0) >= MOST: return
	if not Rng.chance(g, 0.55 if e.get("captain", false) else 0.3): return
	g.band.taken = g.band.get("taken", 0) + 1
	var sect: String = "" if g.band.get("kind", "") == "thief" else g.raid_sect
	var head: bool = e.get("captain", false)
	hold(g, e.name if head and e.get("name", "Captain") != "Captain" else "", sect, clampi(int(Combat.pressure(g) / 12.0) + int(head), 0 if not sect else 1, 5), head, {}, by)

## Puts somebody in the cell. more: {peer, look} when it is somebody we have met before.
static func hold(g: Dictionary, name: String, sect: String, stage: int, head: bool, more := {}, by := {}) -> void:
	var d := Admission.applicant(g)
	if more.has("look"):
		d.look = more.look
		d.roots[Sects.ALL[sect].el if sect else "metal"] = 72
	Admission.season(d, stage)
	if name: d.name = name
	var home := cells(g)
	d.pos = Vector2(home[0].x, home[0].y) + Vector2(0.4 + g.cell.size() % 3 * 0.6, 1) if home else Vector2(World.center(g)) + Vector2(2, -1)
	var p := {"id": d.id, "person": d, "pos": d.pos, "sect": sect, "captain": head, "since": g.time, "will": Rng.between(g, 55, 95) + (10 if head else 0), "trust": 0.0,
		"acted": -Data.DAY, "told": [], "searched": false, "kept": false, "said": ""}
	if more.has("peer"): p.peer = more.peer
	g.cell.append(p)
	g.held.n += 1
	Sim.say(g, "%s was taken alive%s." % [d.name, " by %s" % by.name if by else ""], "good")

## The best we have for talking to somebody who does not want to talk.
static func asker(g: Dictionary) -> Dictionary:
	var best := {}
	for d: Dictionary in g.disciples: if not d.downed and (best.is_empty() or d.skills.talk + Stats.edge(d, "grace") > best.skills.talk + Stats.edge(best, "grace")): best = d
	return best

static func problem(g: Dictionary, p: Dictionary, what: String) -> String:
	if War.on(g) or not p in g.cell: return "Not now"
	if what in ["ask", "feed", "win"] and g.time - p.acted < Data.DAY: return "Leave them until tomorrow"
	match what:
		"ask":
			if left(g, p).is_empty(): return "They have told us everything"
			if asker(g).is_empty(): return "Nobody can ask"
		"feed": if not Sim.can_afford(g, MEAL): return "Needs %s" % Sim.cost_text(MEAL)
		"win": if Admission.free_beds(g) < 1: return "No free bed"
		"sell", "gift":
			if not p.sect or not g.sects.has(p.sect): return "Nobody would have them back"
		"swap": if not p.sect or War.captives(g, p.sect).is_empty(): return "They hold nobody of ours"
	return ""

## What there is still to learn from them.
static func left(g: Dictionary, p: Dictionary) -> Array:
	return KNOWS.keys().filter(func(k: String) -> bool:
		if k in p.told or not p.sect and k in ["plan", "way"]: return false
		if k == "place" and g.region.sites.all(func(s: Dictionary) -> bool: return s.known): return false
		return k != "plan" or g.trap != g.next_raid)

# --- asking ---

static func ask_odds(g: Dictionary, p: Dictionary) -> Dictionary:
	var by := asker(g)
	var why := [["They are tired of it", roundi(100 - p.will)], ["They trust us", roundi(p.trust * 0.4)]]
	if by: why.append(["%s's way with words" % Lives.short(by), roundi(by.skills.talk * 1.5 + Stats.edge(by, "grace"))])
	if Justice.open(g): why.append(["Asked in the discipline hall", 10])
	if p.captain: why.append(["Somebody others follow", -15])
	return {"chance": Mind.total(why, 5, 95, 10), "why": why}

static func ask(g: Dictionary, p: Dictionary) -> bool:
	if problem(g, p, "ask"): return false
	var odds: int = ask_odds(g, p).chance
	var by := asker(g)
	p.acted = g.time
	p.will = maxf(0, p.will - Rng.between(g, 8, 18))
	p.trust = maxf(0, p.trust - 5)
	Person.learn(by, "talk", 1.5)
	if Rng.chance(g, odds / 100.0): _tell(g, p, Rng.pick(g, left(g, p)))
	else:
		p.said = "They looked at the wall, and went on looking at it."
		Sim.say(g, "%s asked %s all evening, and learned the names of three dogs." % [by.name, p.person.name], "info", by.id)
	return true

static func _tell(g: Dictionary, p: Dictionary, k: String) -> void:
	p.told.append(k)
	g.held.told += 1
	var n: String = p.person.name
	match k:
		"plan":
			g.trap = g.next_raid
			var days: int = maxi(0, int((g.next_raid - g.time) / Data.DAY))
			p.said = "The next attack: %s, in %d days, and by which path. They will be weaker by a sixth, because we shall be waiting." % ["beasts, driven our way" if g.raid_kind == "beast" else "the " + Sects.ALL[g.raid_sect].name, days]
		"place":
			var dark: Array = g.region.sites.filter(func(s: Dictionary) -> bool: return not s.known)
			var s: Dictionary = Rng.pick(g, dark)
			s.known = true
			p.said = "They camped at %s on the way here, and could draw it from memory." % s.name
		"store":
			var n_spirit := 5 + int(minf(20, g.time / Data.DAY / 4.0))
			g.stock.spirit += n_spirit
			g.stock.herbs += 6
			p.said = "A sack under a fallen pine: %d spirit stones and 6 herbs." % n_spirit
		"way":
			g.sects[p.sect].power = maxf(20, g.sects[p.sect].power - 7)
			p.said = "The path behind the mountain of the %s, and who sleeps on watch there. Their strength counts for 7 less." % Sects.ALL[p.sect].name
		"page":
			Laws.page(g)
			p.said = "A torn page of an old law, folded very small."
	Sim.say(g, "%s talked. %s" % [n, p.said], "good")

# --- the other ways ---

static func feed(g: Dictionary, p: Dictionary) -> bool:
	if problem(g, p, "feed"): return false
	Sim.pay(g, MEAL)
	p.acted = g.time
	p.trust = minf(100 if not p.searched else 20, p.trust + Rng.between(g, 13, 22) + maxf(0, g.virtue) * 0.05)
	p.will = maxf(0, p.will - 4)
	p.person.hp = Person.max_hp(p.person)
	p.said = "They ate everything, and asked who cooks."
	return true

static func win_odds(g: Dictionary, p: Dictionary) -> Dictionary:
	var why := [["They trust us", roundi(p.trust * 0.9)], ["Their pride", -roundi(p.will * 0.3)], ["What people say of us", clampi(roundi(g.virtue * 0.2) + int(g.fame) / 20, -20, 20)]]
	if p.captain: why.append(["Somebody others follow", -12])
	if not p.sect: why.append(["Nobody is waiting for them", 15])
	if Tenets.has(g, "mercy"): why.append([Tenets.LIST.mercy.name, roundi(18 * Tenets.strength(g, "mercy"))])
	return {"chance": Mind.total(why, 2, 95, 15), "why": why}

static func win(g: Dictionary, p: Dictionary) -> bool:
	if problem(g, p, "win"): return false
	p.acted = g.time
	if not Rng.chance(g, win_odds(g, p).chance / 100.0):
		p.trust = maxf(0, p.trust - 7)
		p.said = "They laughed, though not at once."
		return false
	g.cell.erase(p)
	g.held.won += 1
	var d: Dictionary = p.person
	d.loyal = 45.0
	Renown.mark(d, "cell")
	Peers.freed(g, p, "won")
	Admission.join(g, d)
	Mind.remember(g, d, "saved", "They fed me when they could have done anything else", 9)
	if p.sect: Sects.change(g, p.sect, -5, "%s stayed with us" % d.name)
	for o: Dictionary in g.disciples: if o.id != d.id: Person.change_bond(g, o, d, -6)
	return true

static func price(p: Dictionary) -> int:
	return 6 + p.person.stage * 5 + (10 if p.captain else 0)

static func hand_back(g: Dictionary, p: Dictionary, how: String) -> bool:
	if problem(g, p, how): return false
	g.cell.erase(p)
	g.held.back += 1
	Peers.freed(g, p, how)
	var n: String = p.person.name
	match how:
		"sell":
			g.stock.spirit += price(p)
			Sects.change(g, p.sect, 3, "%s came home for a price" % n)
			Sim.say(g, "The %s paid %d spirit stones for %s, and counted them twice." % [Sects.ALL[p.sect].name, price(p), n], "good")
		"gift":
			g.virtue = minf(100, g.virtue + (4 if not p.searched else 0))
			Sects.change(g, p.sect, 12 if not p.searched else -10, "%s came home unharmed" % n if not p.searched else "What came home was not %s" % n)
			Sim.say(g, "%s was sent home to the %s, and nothing was asked for." % [n, Sects.ALL[p.sect].name], "good")
		"swap":
			Sim.say(g, "%s crossed the bridge one way, and ours crossed it the other." % n, "good")
			War._free(g, p.sect)
	return true

static func let_go(g: Dictionary, p: Dictionary) -> void:
	if not p in g.cell: return
	g.cell.erase(p)
	Peers.freed(g, p, "go")
	if not p.searched: g.virtue = minf(100, g.virtue + 2)
	Sim.say(g, "%s was shown the pass, and did not look back." % p.person.name, "info")

# --- searching a soul ---

## Everything they know, at once. Called by the spell.
static func search(g: Dictionary, by: Dictionary, id: int) -> void:
	var p := find(g, id)
	if p.is_empty() or p.searched: return
	for k: String in left(g, p): _tell(g, p, k)
	p.searched = true
	p.will = 0.0
	p.trust = 0.0
	p.person.stage = maxi(0, p.person.stage - 3)
	p.person.qi = 0.0
	p.person.insight = 0.0
	p.person.six.wit = maxi(1, p.person.six.wit - 5)
	g.held.searched += 1
	g.virtue = maxf(-100, g.virtue - 12)
	var light: bool = Spells.turn(by, "soul") == 0
	by.demon = minf(100, by.demon + (9 if light else 18))
	Mind.remember(g, by, "danger", "I went through somebody's mother's kitchen, looking for a map", -8)
	for d: Dictionary in g.disciples:
		if d.id == by.id or d.path == "crooked" or Mind.temper(d).social < 0.45: continue
		Lives.loyalty(g, d, -4, "We searched a soul")
	if not light and Rng.chance(g, 0.25):
		g.cell.erase(p)
		Peers.freed(g, p, "dead")
		g.virtue = maxf(-100, g.virtue - 6)
		if p.sect: Sects.change(g, p.sect, -18, "%s died in our cell" % p.person.name)
		Sim.say(g, "%s did not wake up." % p.person.name, "bad")
	else:
		p.said = "They ask, politely, what their name is."
		Sim.say(g, "%s has what %s knew. What is left asks politely what its name is." % [by.name, p.person.name], "bad", by.id)

# --- days ---

static func daily(g: Dictionary) -> void:
	var safe := not cells(g).is_empty()
	var watched := not Halls.holders(g, "guard").is_empty() or not Halls.holders(g, "nightwatch").is_empty()
	for p: Dictionary in g.cell.duplicate():
		p.will = maxf(0, p.will - 2)
		if g.stock.rice >= 1: g.stock.rice -= 1
		else: p.trust = maxf(0, p.trust - 6)
		if p.sect and not g.sects.has(p.sect): p.sect = ""
		if p.sect and g.time - p.since > PATIENCE * Data.DAY: Sects.change(g, p.sect, -1.5, "%s is still in our cell" % p.person.name)
		if p.searched or p.trust >= 50: continue
		if not Rng.chance(g, (0.025 if safe else 0.1) * (0.4 if watched else 1.0)): continue
		g.cell.erase(p)
		var took := mini(3, int(g.stock.spirit))
		g.stock.spirit -= took
		Sim.say(g, "%s was gone in the morning, with %d spirit stones and a good rope." % [p.person.name, took] if took else "%s was gone in the morning, with a good rope." % p.person.name, "bad")
