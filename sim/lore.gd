class_name Lore
## How arts are followed, found, guarded and changed. A person follows one heart method and, from Foundation, a lesser one beside it:
## d.heart, d.lesser, and d.layers {art: 1 to 9}. What they have seen an enemy do is in d.seen {art: 0 to 100}.
## g.lore, with dice of its own: `of` the arts every sect keeps, `work` what is being mended or joined, `shut` the lock on the good shelves.

const TOP := 9
const SECOND := 2  ## the realm from which a lesser method can be followed
const HALF := 0.4  ## how much of itself a lesser method gives
const DEEP := 66.0  ## great success 大成: from here an art can be joined with another
const BANDS := 3  ## how many works can go on at once
const PRICES := [6, 14, 32, 70, 140]

static func fresh(g: Dictionary) -> void:
	if not g.has("lore"): g.lore = {"rng": hash(int(g.seed) * 89 + 3209) & 0xffffffff, "of": {}, "work": [], "shut": false, "ask": [], "five": false, "walls": 0}
	for d: Dictionary in Person.everyone(g): person(d)

## Those who knew a method before there were layers know it as well as it was worth then.
static func person(d: Dictionary) -> void:
	if d.has("layers"): return
	d.merge({"lesser": -1, "layers": {}, "seen": {}, "balanced": ""})
	if d.get("heart", -1) >= 0: d.layers[d.heart] = 5.0

# --- heart methods ---

static func layer(d: Dictionary, id: int) -> int: return clampi(int(d.get("layers", {}).get(id, 1.0)), 1, TOP)

## How deep a body of this realm can go, and how deep a text with holes in it goes.
static func limit(g: Dictionary, d: Dictionary, id: int) -> int:
	return clampi(mini(2 + 2 * Person.realm(d), roundi(TOP * (1.0 - g.arts[id].get("gap", 0) / 100.0))), 1, TOP)

## The fifth layer is what a manual promises.
static func depth(n: int) -> float: return 0.7 + 0.06 * n

## "" when they have nothing to say to each other, or "twin", "feed", "clash", "made" (two that fought, and have made peace in this person).
static func bond(g: Dictionary, a: int, b: int, d := {}) -> String:
	if a < 0 or b < 0: return ""
	var x: Dictionary = g.arts[a]
	var y: Dictionary = g.arts[b]
	if x.get("canon", "") and y.get("canon", "") and Canon.twin(x.canon, y.canon): return "twin"
	if Data.GENERATES[x.el] == y.el or Data.GENERATES[y.el] == x.el: return "feed"
	if x.el == y.el: return ""
	return "made" if d.get("balanced", "") == pair(a, b) else "clash"

static func pair(a: int, b: int) -> String: return "%d+%d" % [mini(a, b), maxi(a, b)]

const BONDS := {"": ["They leave each other alone", 1.0], "twin": ["They were written for each other", 1.15], "feed": ["Each feeds the other: both give 15% more, and deepen faster", 1.15],
	"clash": ["They fight: both give 20% more, and one day it may go wrong 走火入魔", 1.2], "made": ["They fought, and have made peace: both give 25% more", 1.25]}

static func hearts(g: Dictionary, d: Dictionary) -> Dictionary:
	var out := {}
	var add := func(st: Dictionary, by: float) -> void: for k: String in st: out[k] = out.get(k, 0.0) + st[k] * by
	var second: int = d.get("lesser", -1)
	var b := bond(g, d.heart, second, d)
	for one: Array in [[d.heart, 1.0], [second, HALF]]:
		if one[0] < 0: continue
		var a: Dictionary = g.arts[one[0]]
		add.call(Arts.effects(a, 100.0, d), one[1] * depth(layer(d, one[0])) * BONDS[b][1])
		if a.get("canon", ""): add.call(Canon.HEARTS[a.canon][6], one[1])
	if b == "twin": add.call(Canon.TWINS[Canon.twin(g.arts[d.heart].canon, g.arts[second].canon)][2], 1.0)
	return out

## Why they cannot begin a method, or "".
static func problem(g: Dictionary, d: Dictionary, id: int, slot := "heart") -> String:
	var a: Dictionary = g.arts[id]
	if id == d.get(slot, -1): return "Follows it already"
	if slot == "heart" and not Arts.suits(d, a): return "It does not suit their law"
	if slot == "lesser":
		if Person.realm(d) < SECOND: return "A second method needs Foundation"
		if d.heart < 0: return "Needs a first method"
		if id == d.heart: return "It is their main method"
	if a.get("canon", "") and not d.layers.has(id) and not Canon.meets(g, d, a.canon): return Canon.asks(a.canon)
	return ""

static func _worth(g: Dictionary, d: Dictionary, id: int) -> float: return Arts.rank_for(d, g.arts[id]) + (layer(d, id) - 1) * 0.7

## Where somebody left to themselves would put this method. Only the reckless take two that fight.
static func slot_for(g: Dictionary, d: Dictionary, id: int) -> String:
	if id in [d.heart, d.get("lesser", -1)]: return ""
	if problem(g, d, id) == "" and (d.heart < 0 or _worth(g, d, d.heart) < _worth(g, d, id)): return "heart"
	if problem(g, d, id, "lesser") == "" and (d.lesser < 0 or _worth(g, d, d.lesser) < _worth(g, d, id)):
		if bond(g, d.heart, id, d) != "clash" or d.traits.has("reckless"): return "lesser"
	return ""

static func take_up(g: Dictionary, d: Dictionary, id: int, slot: String) -> bool:
	if slot == "" or problem(g, d, id, slot): return false
	var was: int = d.get(slot, -1)
	d[slot] = id
	if not d.layers.has(id): d.layers[id] = 1.0
	if slot == "heart":
		if d.lesser == id: d.lesser = -1
		# What was the main one steps back, if there is room beside the new one.
		if was >= 0 and d.lesser < 0 and slot_for(g, d, was) == "lesser": d.lesser = was
	Arts.tally(g, d)
	return true

static func drop(g: Dictionary, d: Dictionary, slot: String) -> void:
	d[slot] = -1
	if slot == "heart" and d.lesser >= 0 and Arts.suits(d, g.arts[d.lesser]):
		d.heart = d.lesser
		d.lesser = -1
	Arts.tally(g, d)

## Layers a day.
static func pace(g: Dictionary, d: Dictionary, id: int) -> float:
	var a: Dictionary = g.arts[id]
	var v: float = 0.5 / (1.0 + 0.35 * layer(d, id)) / (1.0 + 0.2 * a.tier) * (1.0 + 0.04 * Stats.edge(d, "wit")) * (1.0 + d.insight / 200.0)
	if bond(g, d.heart, d.lesser, d) in ["feed", "twin"]: v *= 1.4
	return maxf(0.01, v * (0.6 if id == d.lesser else 1.0))

static func _deepen(g: Dictionary, d: Dictionary) -> void:
	for id: int in [d.heart, d.lesser]:
		if id < 0: continue
		var was := layer(d, id)
		var most := limit(g, d, id)
		if was > most or was >= TOP: continue
		d.layers[id] = minf(most + 0.99, d.layers.get(id, 1.0) + pace(g, d, id))
		if layer(d, id) == was: continue
		Arts.tally(g, d)
		if layer(d, id) == TOP:
			Mind.remember(g, d, "pride", "The ninth layer of %s" % g.arts[id].name, 8)
			Sim.say(g, "%s has reached the ninth layer of %s." % [d.name, g.arts[id].name], "good", d.id)

## In percent, a day.
static func risk(g: Dictionary, d: Dictionary) -> float:
	if bond(g, d.heart, d.get("lesser", -1), d) != "clash": return 0.0
	return clampf(2.5 * (1.0 - 0.06 * Stats.edge(d, "will")) * (2.0 if d.demon > 50 else 1.0) * (0.5 if d.traits.has("stillwater") else 1.0), 0.5, 8.0)

static func _strife(g: Dictionary, d: Dictionary) -> void:
	var p := risk(g, d)
	if p <= 0: return
	if layer(d, d.heart) >= 7 and layer(d, d.lesser) >= 7 and Rng.chance(g.lore, 0.12):
		d.balanced = pair(d.heart, d.lesser)
		d.insight = minf(100, d.insight + 25)
		Arts.tally(g, d)
		g.fame += 3
		Mind.remember(g, d, "pride", "Two methods that hated each other, and I sat between them", 10)
		Sim.say(g, "%s and %s have stopped fighting inside %s. Nobody has seen that done before." % [g.arts[d.heart].name, g.arts[d.lesser].name, d.name], "good", d.id)
	elif Rng.chance(g.lore, p / 100.0): astray(g, d)

## 走火入魔. It hurts and costs a layer, and sometimes it opens an eye.
static func astray(g: Dictionary, d: Dictionary) -> void:
	d.demon = minf(95, d.demon + 25)
	d.qi *= 0.7
	d.hp = maxf(4, d.hp * 0.5)
	for id: int in [d.heart, d.lesser]: if id >= 0: d.layers[id] = maxf(1, d.layers.get(id, 1.0) - 1)
	var saw := Rng.chance(g.lore, 0.2)
	if saw: d.insight = minf(100, d.insight + 30)
	Arts.tally(g, d)
	Person.feel(g, d, "The Qi ran backwards", -14, 4)
	g.fx.append({"kind": "layer", "pos": d.pos, "who": d.id, "el": g.arts[d.heart].el, "text": "走火入魔"})
	Sim.say(g, ("%s has gone astray 走火入魔: two methods met in one vein. They are hurt, and something stirs in them%s." % [d.name, ", and yet they saw something in there" if saw else ""]), "bad", d.id)

# --- the shelves ---

## With the good shelves locked, only inner disciples and above take a book of the second tier or better.
static func may_read(g: Dictionary, d: Dictionary, id: int) -> bool:
	return not g.has("lore") or not g.lore.shut or d.rank >= 1 or g.arts[id].tier < 2

## Our own copy of something that belongs to somebody else, whole or not.
static func copy_of(g: Dictionary, id: int) -> Dictionary:
	if g.shelf.has(id): return g.arts[id]
	for s: int in g.shelf: if g.arts[s].get("copy", -1) == id: return g.arts[s]
	return {}

static func missing(g: Dictionary, id: int) -> bool:
	var c := copy_of(g, id)
	return c.is_empty() or c.get("gap", 0) > 0

## An art comes to our shelves, with holes in it or without. Returns the one that stands there now.
static func gain(g: Dictionary, id: int, gap := 0, hot := false) -> Dictionary:
	var c := copy_of(g, id)
	if c.is_empty():
		c = g.arts[id]
		if gap:
			c = g.arts[id].duplicate(true)
			c.merge({"id": g.next_id, "gap": gap, "copy": id}, true)
			g.next_id += 1
			g.arts[c.id] = c
		Arts.shelve(g, c.id)
	else: c.gap = mini(c.get("gap", 0), gap)
	if hot: c.hot = true
	return c

static func gap_text(a: Dictionary) -> String:
	var v: int = a.get("gap", 0)
	return "" if v <= 0 else "Incomplete 残本, %d%% is missing" % v

# --- what the sects keep ---

## The arts every sect is known for: two forms and a heart method.
static func keep(g: Dictionary) -> void:
	for id: String in g.sects:
		if g.lore.of.has(id): continue
		var el: String = Sects.ALL[id].el
		var school: String = Canon.OF_SECT.get(id, "sword")
		# What they are proudest of is one of the great forms of their school, whatever its element.
		var great: Array = Canon.FORMS.values().filter(func(f: Array) -> bool: return f[2] == school and f[5] >= 3)
		var best: Array = Rng.pick(g.lore, great)
		var out := []
		for x: Array in [["form", best[5], school, best[3]], ["form", 2, school, el], ["heart", 3, "", el]]:
			var a := Arts.invent(g, x[0], x[3], x[1], "", "", -1, g.lore, x[2])
			g.arts[a].from = id
			out.append(a)
		g.lore.of[id] = out

static func theirs(g: Dictionary, sect: String) -> Array: return g.lore.of.get(sect, [])
static func open(g: Dictionary) -> bool: return g.has("lore") and g.goal >= 6

## What they would take for it: the least of ours that they do not know and that is nearly as good.
static func fair(g: Dictionary, sect: String, id: int) -> int:
	var got := -1
	for s: int in g.shelf:
		var a: Dictionary = g.arts[s]
		if a.get("from", "") == sect or a.get("gap", 0) or theirs(g, sect).has(s) or Items.rank(a) < Items.rank(g.arts[id]) - 4: continue
		if got < 0 or Items.rank(a) < Items.rank(g.arts[got]): got = s
	return got

static func price(a: Dictionary) -> int: return roundi(PRICES[a.tier] * Data.GRADE_MULT[a.get("grade", 1)])

static func deal_problem(g: Dictionary, sect: String, id: int, way: String) -> String:
	if not missing(g, id): return "We have it"
	if War.foe(g) == sect: return "We are at war with them"
	var rel: float = g.sects[sect].rel
	if way == "swap":
		if rel < 15: return "Needs relations of 15"
		if fair(g, sect, id) < 0: return "They want something nearly as good for it"
	else:
		if rel < 35: return "Needs relations of 35"
		if g.stock.spirit < price(g.arts[id]): return "Need %d spirit stones" % price(g.arts[id])
	return ""

static func deal(g: Dictionary, sect: String, id: int, way: String) -> bool:
	if deal_problem(g, sect, id, way): return false
	if way == "swap":
		var ours := fair(g, sect, id)
		g.lore.of[sect].append(ours)
		g.sects[sect].power += 2
		Sects.change(g, sect, 4, "We traded books")
		Sim.say(g, "The %s has %s now, and we have %s." % [Sects.ALL[sect].name, g.arts[ours].name, g.arts[id].name], "good")
	else:
		g.stock.spirit -= price(g.arts[id])
		g.sects[sect].wealth += price(g.arts[id])
		Sects.change(g, sect, 2, "We paid for a book")
		Sim.say(g, "The %s has sold us a copy of %s." % [Sects.ALL[sect].name, g.arts[id].name], "good")
	gain(g, id).hot = false
	return true

# --- by night ---

static func worth_stealing(g: Dictionary, sect: String) -> Array: return theirs(g, sect).filter(func(id: int) -> bool: return copy_of(g, id).is_empty())

static func steal_odds(g: Dictionary, party: Array, sect: String) -> int:
	if party.is_empty(): return 0
	var v := 0.0
	for d: Dictionary in party: v = maxf(v, d.skills.step * 2.5 + d.skills.qisense * 1.5 + Stats.edge(d, "luck") * 1.5 + Stats.edge(d, "sense") * 1.5 + Person.realm(d) * 6)
	return clampi(roundi(42 + v - g.sects[sect].power * 0.3 - (party.size() - 1) * 10 - (12 if War.foe(g) == sect else 0)), 5, 85)

## The party stands at their wall.
static func arrive(g: Dictionary, t: Dictionary, s: Dictionary, chance: int) -> void:
	var pool := worth_stealing(g, s.sect)
	var name: String = Sects.ALL[s.sect].name
	var who: String = Region.names(t.party)
	g.virtue = maxf(-100, g.virtue - 3)
	if pool.is_empty(): return
	if Rng.chance(g, chance / 100.0):
		var a := gain(g, Rng.pick(g.lore, pool), 5 * Rng.i(g.lore, 3, 10), true)
		for d: Dictionary in t.party: Person.learn(d, "step", 3)
		Sim.say(g, "%s copied %s of the %s by the light of one covered lamp. %s." % [who, a.name, name, gap_text(a)], "good")
		if Rng.chance(g.lore, 0.3): Sects.change(g, s.sect, -8, "A book was put back upside down")
		return
	t.well = false
	for d: Dictionary in t.party: d.hp = maxf(4, d.hp * 0.45)
	Sects.change(g, s.sect, -22, "We were caught between their shelves")
	Concord.blame(g, 8, "We were caught between somebody's shelves")
	Sim.say(g, "%s was caught between the shelves of the %s, and let go with a beating." % [who, name], "bad")

## Others can count shelves too.
static func guard(g: Dictionary) -> int:
	return clampi(25 + 12 * g.rooms.filter(func(r: Dictionary) -> bool: return r.type == "tower" and r.done).size() + (25 if g.lore.shut else 0), 10, 90)

static func _thief(g: Dictionary) -> void:
	var good: Array = g.shelf.filter(func(id: int) -> bool: return g.arts[id].tier >= 2 and not g.arts[id].get("gap", 0))
	var foes: Array = g.sects.keys().filter(func(id: String) -> bool: return g.sects[id].rel < 0)
	if good.is_empty() or foes.is_empty() or not Rng.chance(g.lore, 0.01 + 0.002 * mini(10, good.size())): return
	var sect: String = Rng.pick(g.lore, foes)
	var name: String = Sects.ALL[sect].name
	if Rng.chance(g.lore, guard(g) / 100.0):
		Sects.change(g, sect, -5, "We caught their thief")
		var left := worth_stealing(g, sect)
		if left and Rng.chance(g.lore, 0.25):
			var a := gain(g, Rng.pick(g.lore, left), 5 * Rng.i(g.lore, 8, 14), true)
			Sim.say(g, "A thief of the %s was caught in our library, and ran without their own notes: part of %s." % [name, a.name], "good")
		else: Sim.say(g, "A thief of the %s was caught in our library, reading." % name, "good")
		return
	good = good.filter(func(id: int) -> bool: return not theirs(g, sect).has(id))
	if good.is_empty(): return
	var id: int = Rng.pick(g.lore, good)
	g.lore.of[sect].append(id)
	g.sects[sect].power += 3
	Sim.say(g, "Somebody has been in our library by night. The %s knows %s now." % [name, g.arts[id].name], "bad")

# --- watching ---

## Someone of another sect strikes. Now and then it is an art of their house, and whoever keeps their eyes open learns from it.
static func strikes(g: Dictionary, e: Dictionary, foe: Dictionary, blow: float) -> float:
	if not g.has("lore") or g.raid_kind == "beast" or not e.get("human", false): return blow
	var sect: String = War.foe(g) if War.on(g) else g.raid_sect if g.raiding else ""
	var own: Array = theirs(g, sect).filter(func(id: int) -> bool: return g.arts[id].type == "form")
	if own.is_empty() or not Rng.chance(g.lore, 0.16 if e.get("captain", false) else 0.05): return blow
	var a: Dictionary = g.arts[own[0] if e.get("captain", false) else own[mini(1, own.size() - 1)]]
	g.fx.append({"pos": e.pos, "kind": "art", "text": a.name, "el": a.el, "power": a.power})
	for d: Dictionary in g.disciples:
		if not d.downed and d.pos.distance_to(e.pos) < 7: watch(g, d, a.id, 5.0 if d == foe else 3.0)
	return blow * 1.4

static func watch(g: Dictionary, d: Dictionary, id: int, by: float) -> void:
	if d.forms.has(id) or not missing(g, id) or copy_of(g, id) and d.forms.has(copy_of(g, id).id): return
	d.seen[id] = d.seen.get(id, 0.0) + by + d.skills.qisense * 0.3 + maxf(0, Stats.edge(d, "wit")) * 0.5 + (3.0 if d.traits.has("farsight") else 0.0)
	if d.seen[id] < 100: return
	d.seen.erase(id)
	var a := gain(g, id, clampi(55 - 2 * Stats.edge(d, "wit") - int(d.insight / 5), 15, 60))
	Arts.learn(g, d, a.id)
	Mind.remember(g, d, "pride", "I learned %s by nearly dying of it" % a.name, 9)
	Sim.say(g, "%s has seen %s often enough to write it down. %s." % [d.name, a.name, gap_text(a)], "good", d.id)

# --- a wall in a cave ---

static func wall(g: Dictionary, t: Dictionary, s: Dictionary) -> void:
	if not g.has("lore") or not Rng.chance(g.lore, {"ruin": 0.16, "shrine": 0.12, "rift": 0.14, "vale": 0.05, "lair": 0.07, "vein": 0.04}.get(s.kind, 0.0)): return
	var who: Dictionary = t.party[0]
	for d: Dictionary in t.party: if Stats.of(d, "wit") * 2 + d.insight / 5 > Stats.of(who, "wit") * 2 + who.insight / 5: who = d
	if not Rng.chance(g.lore, clampf(0.5 + 0.03 * Stats.edge(who, "wit") + who.insight / 300.0, 0.2, 0.95)):
		Sim.say(g, "Somebody once cut words into a wall at %s. %s looked at them until dark, and came away with a headache." % [s.name, Lives.short(who)], "info", who.id)
		return
	var tier := clampi(1 + int(s.danger / 60.0) + Rng.i(g.lore, 0, 1), 1, 4)
	var id := Arts.invent(g, "heart" if Rng.chance(g.lore, 0.45) else "form", Rng.pick(g.lore, Data.ELS), tier, "", "", -1, g.lore)
	var a: Dictionary = g.arts[id]
	a.gap = maxi(0, 5 * Rng.i(g.lore, -2, 10))
	Arts.shelve(g, id)
	Arts.learn(g, who, id)
	who.insight = minf(100, who.insight + 8)
	g.lore.walls += 1
	Sim.say(g, "Somebody once cut words into a wall at %s. %s sat before them for a night and wrote down %s%s." % [s.name, Lives.short(who), a.name, ". " + gap_text(a) if a.gap else ", every word"], "good", who.id)

# --- mending and joining ---

static func busy(g: Dictionary, d: Dictionary) -> bool: return g.lore.work.any(func(w: Dictionary) -> bool: return w.who == d.id)

static func mend_odds(g: Dictionary, d: Dictionary, id: int) -> int:
	var a: Dictionary = g.arts[id]
	return clampi(roundi(35 + d.skills.lore * 2.5 + d.insight * 0.3 + Stats.edge(d, "wit") * 2 - a.tier * 8 + (10 if d.forms.get(id, 0.0) >= 33 or d.layers.has(id) else 0)), 5, 95)

static func join_odds(g: Dictionary, d: Dictionary, a: int, b: int) -> int:
	var x: String = g.arts[a].el
	var y: String = g.arts[b].el
	return clampi(roundi(40 + d.skills.arts * 2.5 + d.insight * 0.25 + Stats.edge(d, "wit") * 2 + (12 if Data.GENERATES[x] == y or Data.GENERATES[y] == x else (0 if x == y else -12)) - 5 * maxi(g.arts[a].tier, g.arts[b].tier)), 5, 95)

static func work_problem(g: Dictionary, d: Dictionary, a: int, b := -1) -> String:
	if not Halls.has_room(g, "library"): return "Needs a scripture pavilion"
	if g.lore.work.size() >= BANDS: return "Three works at once are enough"
	if busy(g, d): return "They are at work on something already"
	if g.lore.work.any(func(w: Dictionary) -> bool: return w.kind == "mend" and w.a == a): return "Somebody is at it already"
	if b < 0: return "" if g.arts[a].get("gap", 0) else "Nothing is missing from it"
	if Person.realm(d) < SECOND: return "Joining two arts needs Foundation"
	if a == b or d.forms.get(a, 0.0) < DEEP or d.forms.get(b, 0.0) < DEEP: return "Both must be known to great success 大成"
	return ""

static func begin(g: Dictionary, d: Dictionary, a: int, b := -1, name := "") -> bool:
	if work_problem(g, d, a, b): return false
	var days: int = (2 if b < 0 else 4) + g.arts[a].tier
	g.lore.work.append({"kind": "mend" if b < 0 else "join", "who": d.id, "a": a, "b": b, "from": g.time, "at": g.time + days * Data.DAY, "name": name.strip_edges().substr(0, 32)})
	return true

static func _works(g: Dictionary) -> void:
	for w: Dictionary in g.lore.work.duplicate():
		var d := Person.any(g, w.who)
		if d.is_empty(): g.lore.work.erase(w)
		elif g.time >= w.at and g.disciples.has(d):
			g.lore.work.erase(w)
			if w.kind == "mend": _mended(g, d, g.arts[w.a])
			else: _joined(g, d, w)

static func _mended(g: Dictionary, d: Dictionary, a: Dictionary) -> void:
	if a.gap <= 0: return
	Person.learn(d, "lore", 3)
	if Rng.chance(g.lore, mend_odds(g, d, a.id) / 100.0):
		a.gap = maxi(0, a.gap - 5 * Rng.i(g.lore, 4, 8))
		if a.gap: Sim.say(g, "%s has filled some of the holes in %s. %s." % [d.name, a.name, gap_text(a)], "good", d.id)
		else:
			g.fame += a.tier
			Mind.remember(g, d, "pride", "%s is whole again, and I did that" % a.name, 9)
			Sim.say(g, "%s is whole again. %s wrote the last missing line." % [a.name, d.name], "good", d.id)
	elif a.type == "form" and Rng.chance(g.lore, 0.25):
		# It works. It is only no longer what it was.
		var other: Array = Canon.SCHOOLS[Arts.school(a)].powers.filter(func(p: String) -> bool: return p != a.power)
		a.gap = 0
		a.canon = ""
		a.name = "Reversed %s" % a.name
		if other: a.power = Rng.pick(g.lore, other)
		d.demon = minf(95, d.demon + 15)
		for o: Dictionary in Person.everyone(g): if o.forms.has(a.id): Arts.tally(g, o)
		Sim.say(g, "%s has finished it, and it is not what it was: %s. It works, and it is better not to ask how." % [d.name, a.name], "info", d.id)
	elif Rng.chance(g.lore, 0.5):
		a.gap = mini(80, a.gap + 10)
		Sim.say(g, "%s has mended %s in the wrong place. %s." % [d.name, a.name, gap_text(a)], "bad", d.id)
	else: Sim.say(g, "%s has read %s forty times, and is none the wiser." % [d.name, a.name], "info", d.id)

static func _joined(g: Dictionary, d: Dictionary, w: Dictionary) -> void:
	var a: Dictionary = g.arts[w.a]
	var b: Dictionary = g.arts[w.b]
	if not d.forms.has(a.id) or not d.forms.has(b.id): return
	Person.learn(d, "arts", 4)
	if not Rng.chance(g.lore, join_odds(g, d, a.id, b.id) / 100.0):
		d.demon = minf(95, d.demon + 12)
		Person.feel(g, d, "Two arts that would not become one", -8, 3)
		Sim.say(g, "%s could not make one art of %s and %s. They have broken a table over it." % [d.name, a.name, b.name], "bad", d.id)
		return
	var tier: int = mini(4, maxi(a.tier, b.tier) + int(Rng.chance(g.lore, 0.55 if a.tier == b.tier else 0.2)))
	var id := Arts.invent(g, "form", a.el, tier, d.name, a.power, -1, g.lore, Arts.school(a))
	var c: Dictionary = g.arts[id]
	if b.power != a.power: c.two = b.power
	else: c.grade = mini(3, c.grade + 1)
	if w.name: c.name = w.name
	Arts.shelve(g, id)
	if Arts.learn(g, d, id): d.forms[id] = 40.0
	Arts.tally(g, d)
	g.written += 1
	g.fame += 2 + tier * 2
	Mind.remember(g, d, "pride", "Two arts went in, and %s came out" % c.name, 10)
	Sim.say(g, "%s has made one art out of two: %s, %s." % [d.name, c.name, Items.tier_text(c)], "good", d.id)

## Those who know two arts deeply enough begin to see one, whether anybody asked or not.
static func _own_idea(g: Dictionary) -> void:
	if g.lore.work.size() >= BANDS or not Rng.chance(g.lore, 0.12): return
	var able: Array = g.disciples.filter(func(d: Dictionary) -> bool: return d.insight >= 45 and not Myself.is_me(d) and d.forms.values().filter(func(v: float) -> bool: return v >= DEEP).size() >= 2)
	if able.is_empty(): return
	var d: Dictionary = Rng.pick(g.lore, able)
	var two: Array = d.forms.keys().filter(func(id: int) -> bool: return d.forms[id] >= DEEP)
	if begin(g, d, two[0], two[1]): Sim.say(g, "%s means to make one art out of %s and %s." % [d.name, g.arts[two[0]].name, g.arts[two[1]].name], "info", d.id)

# --- they want it back ---

static func _notice(g: Dictionary) -> void:
	if g.lore.ask: return
	for id: int in g.shelf:
		var a: Dictionary = g.arts[id]
		var sect: String = a.get("from", "")
		if not a.get("hot", false) or not g.sects.has(sect) or War.foe(g) == sect or not Rng.chance(g.lore, 0.02): continue
		g.lore.ask.append({"id": "lore", "art": id, "sect": sect})
		return

static func hourly(g: Dictionary) -> void:
	if not g.has("lore") or g.lore.ask.is_empty() or g.lost or g.event or g.trib or g.bout or g.enemies or g.raid_warned or War.on(g) or Roam.here(g): return
	var h := int(Brain.hour(g))
	if h < 8 or h > 18: return
	var e: Dictionary = g.lore.ask.pop_front()
	if g.shelf.has(e.art) and g.sects.has(e.sect) and g.arts[e.art].get("hot", false): g.event = e

static func view(g: Dictionary) -> Dictionary:
	var a: Dictionary = g.arts[g.event.art]
	var name: String = Sects.ALL[g.event.sect].name
	return {"title": "They want it back", "text": "An elder of the %s has watched our disciples train, and has drunk all of our tea. \"That was %s,\" they say. \"There is one copy of it under heaven, and I dust it myself.\"" % [name, a.name], "options": [
		["Give up our copy", "It leaves our shelves. Whoever knows it keeps it. Relations +12", true],
		["Pay for it: %d spirit stones" % price(a), "It is ours by right. Relations +3", g.stock.spirit >= price(a)],
		["What an interesting coincidence", "We keep it. Relations -18", true]]}

static func choose(g: Dictionary, i: int) -> void:
	var a: Dictionary = g.arts[g.event.art]
	var sect: String = g.event.sect
	if i == 1 and g.stock.spirit < price(a): return
	g.event = {}
	a.hot = false
	match i:
		0:
			g.shelf.erase(a.id)
			Sects.change(g, sect, 12, "We gave their book back")
		1:
			g.stock.spirit -= price(a)
			Sects.change(g, sect, 3, "We paid for a book")
		_:
			Sects.change(g, sect, -18, "We keep their book, and smile")

# --- days ---

static func daily(g: Dictionary) -> void:
	fresh(g)
	if g.goal >= 5: keep(g)
	if not g.lore.five and Halls.has_room(g, "library"):
		g.lore.five = true
		for el: String in Data.ELS: Arts.shelve(g, Arts.invent(g, "heart", el, 0, "", "", 1, g.lore))
		Sim.say(g, "Five plain breathing methods came with the first shelves, one for each element.", "good")
	for d: Dictionary in Person.everyone(g):
		if d.heart < 0 and d.lesser < 0: continue
		_deepen(g, d)
		if g.disciples.has(d): _strife(g, d)
	_works(g)
	_own_idea(g)
	if open(g):
		_thief(g)
		_notice(g)
