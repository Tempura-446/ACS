class_name Heir
## The master grows old. Whoever is named goes on leading as the new master, and the sect goes on with them.

const LIFE := 72  ## years a master may count on. The seat wears people out, whatever their realm; a great name helps
const AGAIN := 5  ## days before someone who said no can be asked again
const GIFTS := {
	"sword": ["The Sword's Seat", {"attack": 0.08}], "body": ["The Mountain's Seat", {"health": 0.1}], "cauldron": ["The Maker's Seat", {"work": 0.1}],
	"heart": ["The Lamp's Seat", {"mood": 5}], "crooked": ["The Crooked Seat", {"qi": 14}], "": ["The Quiet Seat", {"qi": 7}],
}

static func age(g: Dictionary) -> int:
	return int((g.time - g.me.born) / float(Data.YEAR))

static func span(g: Dictionary) -> int:
	return LIFE + mini(12, g.fame / 12) + 25 * maxi(0, Data.STAGES[mini(g.me.get("stage", 0), Data.STAGES.size() - 1)].realm - 1)

static func years_left(g: Dictionary) -> int:
	return span(g) - age(g)

static func old(g: Dictionary) -> bool:
	return years_left(g) <= 8

static func named(g: Dictionary) -> Dictionary:
	return Person.any(g, g.me.heir)

static func pressing(g: Dictionary) -> bool:
	return years_left(g) <= 5 and named(g).is_empty() and not candidates(g).is_empty()

static func fits(g: Dictionary, d: Dictionary) -> bool:
	return Lives.age(g, d) >= 18 and not Myself.is_me(d) and (d.rank >= 2 or d.get("mine", false)) and not d.get("spouse", false)

static func candidates(g: Dictionary) -> Array:
	var out: Array = Person.everyone(g).filter(func(d: Dictionary) -> bool: return fits(g, d))
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return standing(g, a) > standing(g, b))
	return out

## How the others would take it, itemised.
static func reasons(g: Dictionary, d: Dictionary) -> Array:
	var all := Person.everyone(g).filter(func(o: Dictionary) -> bool: return o.id != d.id and not Myself.is_me(o))
	var liked := 0.0
	for o: Dictionary in all: liked += o.bonds.get(d.id, 0.0)
	var why := [[Data.RANKS[d.rank], d.rank * 6], [Cultivation.title(d), d.stage * 2], ["How the others feel about them", clampi(roundi(liked / maxf(1, all.size()) * 0.5), -25, 25)], ["Loyalty", roundi((d.loyal - 50) * 0.2)]]
	if d.get("mine", false): why.append(["Your own child", 12])
	if d.path == "crooked": why.append(["The Crooked Path", -15])
	var late := Lives.age(g, d) - 48
	if late > 0: why.append(["%d years old already" % Lives.age(g, d), -mini(30, late)])
	var above: int = all.filter(func(o: Dictionary) -> bool: return o.rank > d.rank).size()
	if above: why.append(["Others stand higher", -6 * above])
	return why.filter(func(w: Array) -> bool: return w[1] != 0)

static func standing(g: Dictionary, d: Dictionary) -> int:
	return clampi(reasons(g, d).reduce(func(v: int, w: Array) -> int: return v + w[1], 20), 0, 100)

## Nobody has to say yes.
static func odds(d: Dictionary) -> int:
	var t := Mind.temper(d)
	return clampi(roundi(20 + d.loyal * 0.6 + t.driven * 25 - (22 if d.traits.has("dreamer") else 0) - (12 if d.traits.has("timid") else 0) + (15 if d.get("mine", false) else 0)), 10, 97)

static func problem(g: Dictionary, d: Dictionary) -> String:
	if g.me.heir == d.id: return "Your heir"
	if not fits(g, d): return "Too young, or too low in rank"
	if g.time - d.get("declined", -99999) < AGAIN * Data.DAY: return "Has asked for time"
	return ""

## Asks someone to be the heir. Returns their answer.
static func ask(g: Dictionary, d: Dictionary) -> String:
	if problem(g, d): return ""
	if not Rng.chance(g, odds(d) / 100.0):
		d.declined = g.time
		return Rng.pick(g, ["I have seen what that chair does to a back. Ask me again when I am braver.", "No. And please do not look at me like that in front of the others."])
	var was := named(g)
	g.me.heir = d.id
	Lives.loyalty(g, d, 14, "The master named me heir")
	Mind.remember(g, d, "pride", "The master named me heir", 10)
	Sim.say(g, "%s has been named heir of %s." % [d.name, g.sect], "good", d.id)
	if was:
		Lives.loyalty(g, was, -24, "I was the heir, and then I was not")
		Mind.remember(g, was, "slight", "%s has the place that was mine" % Lives.short(d), -10, d.id)
	for o: Dictionary in Person.everyone(g):
		if o.id == d.id or was and o.id == was.id or not fits(g, o): continue
		var hurt: bool = o.rank > d.rank or o.traits.has("proud") or o.get("mine", false) and not d.get("mine", false)
		if not hurt: continue
		Lives.loyalty(g, o, -10, "Passed over for %s" % Lives.short(d))
		Mind.remember(g, o, "slight", "%s was named heir instead of me" % Lives.short(d), -7, d.id)
	return Rng.pick(g, ["Then I had better start listening at meetings.", "I will keep it warm for you. No hurry. Please, no hurry."])

static func daily(g: Dictionary) -> void:
	if g.me.heir >= 0 and named(g).is_empty(): g.me.heir = -1
	var left := years_left(g)
	if left <= 8 and not g.me.get("warned", false):
		g.me.warned = true
		Sim.say(g, "You are %d. The stairs have grown steeper this year, and people have begun to look past you, wondering who is next." % age(g), "bad")
	# A journey or a war is not left without its leader: old age waits at the gate.
	if left > 0 or Roam.on(g) or War.on(g) or g.event or g.enemies or g.trib or g.bout or not Rng.chance(g, 0.35): return
	succeed(g, "age")

# --- the seat changes hands ---

## Whoever the elders would settle on if nobody was named.
static func _chosen(g: Dictionary) -> Dictionary:
	var pool := candidates(g)
	if pool: return pool[0]
	var rest: Array = Person.everyone(g).filter(func(d: Dictionary) -> bool: return Lives.age(g, d) >= 16 and not Myself.is_me(d))
	if rest.is_empty(): rest = Person.folk(g)
	return rest.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if a.stage >= b.stage else b) if rest else {}

## how: "age", "fell", "aside" or "sky". Returns false when there is nobody to take the seat.
static func succeed(g: Dictionary, how: String) -> bool:
	var d := named(g)
	var willed := not d.is_empty()
	if not willed: d = _chosen(g)
	if d.is_empty() or Person.everyone(g).size() < 2: return false
	var was: Dictionary = g.me
	var all := Person.everyone(g)
	var up := standing(g, d)
	var gift: String = d.path if GIFTS.has(d.path) else ""
	g.line.append({"name": was.name, "look": was.look, "law": Master.face(g).law, "from": was.get("since", 0), "to": g.time, "how": how, "age": age(g)})
	var gone: bool = how in ["age", "fell"]
	if gone: Souls.master(g, was.name, {"look": was.look, "law": g.line[-1].law, "stage": was.get("stage", 0), "mood": 60, "scars": [], "focus": "balanced"})
	# Old loves are widowed, not forgotten.
	for h: Dictionary in was.hearts:
		var x := Person.any(g, h.who)
		if x.is_empty() or h.state == "met": continue
		x.erase("spouse")
		if gone:
			Mind.remember(g, x, "loss", "%s is gone" % was.name, -10)
			Person.feel(g, x, "Widowed", -20, 10)
	var hearts := []
	var partner := Person.any(g, d.partner)
	if partner:
		partner.spouse = true
		partner.partner = -1
		hearts.append({"who": partner.id, "person": {}, "bond": clampf(d.bonds.get(partner.id, 50.0), 45, 95), "state": "married", "since": g.time, "secret": false})
	for c: Dictionary in g.children + all:
		if d.id in c.parents: c.mine = true
		else: c.erase("mine")
	if g.cup.who == d.id: g.cup.who = -1
	var old := Myself.of(g)
	var house: int = old.get("clan", -1)
	if old:
		Clan.gone(g, old, gone)
		old.clan = -1
		_take_off(g, old)
	for o: Dictionary in Person.everyone(g): if o.master == d.id: o.master = Lineage.me(g)
	g.me = {"name": d.name, "look": d.look, "law": d.law, "stage": d.stage, "roots": d.roots, "hearts": hearts, "acted": -999999, "born": d.born, "heir": -1, "since": g.time, "gift": gift}
	Myself.take_seat(g, d)
	Clan.seated(g, d, house)
	if Roam.on(g) and g.roam.deputy == d.id: g.roam.deputy = -1
	if how == "sky":
		g.risen += 1
		g.fame += 40
		g.sky.append({"name": was.name, "look": was.look, "law": g.line[-1].law, "loyal": 100.0})
	for o: Dictionary in Person.everyone(g):
		var v: float = o.bonds.get(d.id, 0.0) * 0.15 + (up - 45) * 0.12 - (8 if o.traits.has("proud") and o.rank >= d.rank else 0) - (0 if willed else 12)
		Lives.loyalty(g, o, clampf(v, -22, 14), "%s took the seat" % Lives.short(d))
		if gone: Person.feel(g, o, "Mourning the old master", -8, 5)
		else: Person.feel(g, o, "A new master, and the old one smiling", 8, 5)
		Arts.tally(g, o)
	if not willed:
		for id: String in g.sects: Sects.change(g, id, -5, "They smell weakness")
		var pool := candidates(g)
		if pool and pool[0].id != d.id: Mind.remember(g, pool[0], "slight", "%s sits in a chair nobody gave them" % Lives.short(d), -10)
	var how_text: String = {"age": "%s died at %d, in their own bed, with the door open to the yard" % [was.name, g.line[-1].age], "fell": "%s fell, with a sword in one hand, at %d" % [was.name, g.line[-1].age], "up": "%s stepped off the altar and did not come down" % was.name, "aside": "%s set down the seal and went to grow chrysanthemums" % was.name, "sky": "%s stepped off the altar and did not come down" % was.name}[how]
	Sim.say(g, "%s. %s is master of %s now." % [how_text, d.name, g.sect], "bad" if gone else "good")
	g.event = {"id": "seat", "how": how_text, "willed": willed, "up": up}
	return true

## The one who sat here before goes. What they wore stays in the house.
static func _take_off(g: Dictionary, d: Dictionary) -> void:
	# Only a journey they made alone ends with them. One whose people stand in a battle right now looks empty as well.
	for t: Dictionary in g.region.trips.filter(func(t: Dictionary) -> bool: return t.party.has(d)):
		t.party.erase(d)
		if t.party.is_empty(): g.region.trips.erase(t)
	for it: Dictionary in Items.all_of(d):
		it.loan = false
		if Relics.bound(it): Relics._grieve(g, d, it.unique, false)
		elif it.slot == "beast": Beasts.join(g, it)
		else: g.vault.append(it)
	d.gear = {}
	d.bag = []
	d.erase("me")
	Person.remove(g, d, false)
	g.lost = false

static func aside_problem(g: Dictionary) -> String:
	if War.on(g) or Roam.on(g): return "Not while you are away"
	if named(g).is_empty(): return "Name an heir first"
	return "You have only just sat down" if g.time - g.me.get("since", -99999) < 10 * Data.DAY and g.line else ""

static func sky_problem(g: Dictionary) -> String:
	if War.on(g) or Roam.on(g): return "Not while you are away"
	if named(g).is_empty(): return "Name an heir first"
	if not g.endless or g.risen < 1: return "Nobody from here has shown the way yet"
	if Trib.altar(g).is_empty(): return "Needs a thunder altar"
	if g.fame < 100: return "Needs fame of 100"
	return ""

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	var gift: Array = GIFTS[g.me.get("gift", "")]
	return {"title": gift[0], "text": "%s.\n\nYou are %s now, %d years old. %s" % [e.how, g.me.name, age(g), ("You were named in good time, and %s." % ("most of them bow without being told" if e.up >= 55 else "some of them even bow")) if e.willed else "Nobody was named. The elders argued until the lamps burned down, and you were the one still awake."],
		"options": [["Take the seat", "For everyone here: %s" % Items.stat_text(gift[1]).to_lower(), true]]}
