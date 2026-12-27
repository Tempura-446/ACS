class_name Circles
## Circles 小团体: people who eat, work or complain together often enough begin to call themselves something. A circle helps
## its own, covers for them, competes with others, and once it is big enough it wants to be heard.
## A circle: {id, kind, key, name, who, lead, since, heat, want, foe, purse}

const MOST := 12
const SECT := 12  ## people it takes before anybody bands together
const BIG := 6  ## from here on they want something
const WAIT := 4  ## days before silence is an answer
const KINDS := {
	"craft": {"text": "They work side by side, and work a little faster for it."},
	"home": {"text": "They come from the same province, and cook the same soup."},
	"elder": {"text": "They listen to the same voice."},
	"grudge": {"text": "They cannot stand the same person."},
	"cup": {"text": "They began with one jar of wine and never stopped meeting."},
}
const CRAFT := {"works": "The Level Line", "hearth": "The Second Bowl", "cauldron": "The Low Flame", "anvil": "The Quenching Barrel", "blade": "The Empty Scabbard", "scripture": "The Late Candle", "road": "The Worn Sole"}
const CUP := ["Three Cups", "The Cold Moon Table", "The Back Stairs", "The Leaking Roof", "Those Who Stay Up", "The Ninth Bench"]
const GRUDGE := ["The Long Memory", "The Unopened Letter", "The Short Straws"]
## What a circle may ask for: [what they say, what granting it does].
const WANTS := {
	"rest": ["A day without duty for everybody", "Nobody is given work tomorrow. Everyone is in better spirits"],
	"coin": ["A spirit stone for each of them", "It comes out of the stores"],
	"feast": ["A proper feast", "It takes two bowls of rice for everybody here"],
	"head": ["One of theirs to lead the hall", "Whoever leads it now will not like it"],
	"tax": ["No more tax on the market", "The sect takes nothing from the stalls"],
	"shelf": ["The good shelves unlocked", "Everybody may read everything, and thieves have it easier"],
	"free": ["One of theirs let out of the discipline hall", "The sentence ends today, and good order suffers"],
}

static func open(g: Dictionary) -> bool: return Halls.open(g) and Person.everyone(g).size() >= SECT

static func home(d: Dictionary) -> String: return Nine.LANDS.keys()[absi(hash(int(d.look) * 31 + 7)) % Nine.LANDS.size()]

static func find(g: Dictionary, id: int) -> Dictionary:
	for c: Dictionary in g.life.circles: if c.id == id: return c
	return {}

static func of(g: Dictionary, id: int) -> Dictionary:
	for c: Dictionary in g.life.circles: if id in c.who: return c
	return {}

static func same(g: Dictionary, a: int, b: int) -> bool:
	for c: Dictionary in g.life.circles: if a in c.who: return b in c.who
	return false

static func people(g: Dictionary, c: Dictionary) -> Array: return Person.everyone(g).filter(func(d: Dictionary) -> bool: return d.id in c.who)

static func lead(g: Dictionary, c: Dictionary) -> Dictionary: return Person.any(g, c.lead)

## Whether someone belongs with what a circle is about.
static func fits(d: Dictionary, kind: String, key: Variant) -> bool:
	match kind:
		"craft": return d.hall == key
		"home": return home(d) == key
		"elder": return d.master == key or d.id == key
		"grudge": return d.id != key and d.bonds.get(key, 0.0) <= -20
	return true

static func _name(g: Dictionary, kind: String, key: Variant) -> String:
	match kind:
		"craft": return CRAFT[key]
		"home": return "The %s table" % Nine.LANDS[key].name
		"elder": return "Those around %s" % Lives.short(Person.any(g, key))
	return Rng.pick(g.life, CUP if kind == "cup" else GRUDGE)

# --- how they begin and end ---

static func daily(g: Dictionary) -> void:
	for c: Dictionary in g.life.circles.duplicate(): _day(g, c)
	if not open(g) or War.on(g): return
	var folk := Person.folk(g)
	if g.life.circles.size() < 1 + folk.size() / 14 and Rng.chance(g.life, 0.4): _found(g, folk)
	if g.life.circles.size() > 1 and not g.enemies and Rng.chance(g.life, 0.12): _meet(g)

static func _found(g: Dictionary, folk: Array) -> void:
	var loose: Array = folk.filter(func(d: Dictionary) -> bool: return of(g, d.id).is_empty())
	var best := []
	for d: Dictionary in loose:
		var near: Array = loose.filter(func(o: Dictionary) -> bool: return o.id != d.id and d.bonds.get(o.id, 0.0) >= 18)
		var ideas := [["cup", 0]]
		if d.hall: ideas.append(["craft", d.hall])
		ideas.append(["home", home(d)])
		if d.rank == 3: ideas.append(["elder", d.id])
		for id: int in d.bonds: if d.bonds[id] <= -30 and Person.any(g, id): ideas.append(["grudge", id])
		for x: Array in ideas:
			if g.life.circles.any(func(c: Dictionary) -> bool: return c.kind == x[0] and x[0] != "cup" and str(c.key) == str(x[1])): continue
			var who: Array = near.filter(func(o: Dictionary) -> bool: return fits(o, x[0], x[1]))
			if who.size() < 2: continue
			who = who.slice(0, 5)
			var v: float = who.size() + {"grudge": 1.5, "elder": 1.5, "home": 0.5, "craft": 0.5, "cup": 0.0}[x[0]] + Rng.f(g.life)
			if best.is_empty() or v > best[0]: best = [v, x[0], x[1], [d] + who]
	if best: start(g, best[1], best[2], best[3])

static func start(g: Dictionary, kind: String, key: Variant, who: Array) -> Dictionary:
	var name := _name(g, kind, key)
	for _i in 8: if g.life.circles.any(func(c: Dictionary) -> bool: return c.name == name): name = _name(g, kind, key)
	var c := {"id": Bazaar.number(g), "kind": kind, "key": key, "name": name, "who": who.map(func(d: Dictionary) -> int: return d.id), "lead": -1, "since": g.time, "heat": 10.0, "want": {}, "foe": -1, "purse": 0.0, "next": g.time + 6 * Data.DAY}
	g.life.circles.append(c)
	_choose(g, c)
	Sim.say(g, "%s and %d others have begun to sit together. They call themselves this: %s." % [lead(g, c).name, who.size() - 1, name], "info", c.lead)
	return c

static func _choose(g: Dictionary, c: Dictionary) -> void:
	if c.kind == "elder" and c.key in c.who:
		c.lead = c.key
		return
	var best := {}
	for d: Dictionary in people(g, c):
		if best.is_empty() or _pull(d) > _pull(best): best = d
	c.lead = best.get("id", -1)

static func _pull(d: Dictionary) -> float: return d.skills.talk + d.rank * 4 + d.stage + Mind.temper(d).social * 5

static func end(g: Dictionary, c: Dictionary, text := "") -> void:
	g.life.circles.erase(c)
	for o: Dictionary in g.life.circles: if o.foe == c.id: o.foe = -1
	if text: Sim.say(g, text % c.name, "info")

static func _day(g: Dictionary, c: Dictionary) -> void:
	var who := people(g, c)
	c.who = who.map(func(d: Dictionary) -> int: return d.id)
	# Those who no longer get on with the others stay away.
	for d: Dictionary in who.duplicate():
		if who.size() < 3: break
		var warm: float = who.reduce(func(v: float, o: Dictionary) -> float: return v + d.bonds.get(o.id, 0.0), 0.0) / (who.size() - 1)
		if warm >= -4: continue
		who.erase(d)
		c.who.erase(d.id)
		Sim.say(g, "%s does not come to the table any more: %s." % [d.name, c.name], "info", d.id)
	if who.size() < 3:
		end(g, c, "Nobody comes to sit together any more: %s.")
		return
	if c.lead not in c.who: _choose(g, c)
	for d: Dictionary in who:
		Person.feel(g, d, "Among my own people", 4 + int(who.size() / 4.0), 1.4)
		if d.purse >= 5:
			d.purse -= 0.5
			c.purse += 0.5
	for _i in 4:
		var a: Dictionary = Rng.pick(g.life, who)
		var b: Dictionary = Rng.pick(g.life, who)
		if a.id != b.id: Person.change_bond(g, a, b, 2.5)
	if c.kind == "grudge":
		var foe := Person.any(g, c.key)
		if foe.is_empty() or who.all(func(d: Dictionary) -> bool: return d.bonds.get(c.key, 0.0) > -10):
			end(g, c, "What they held against somebody is forgotten, and so is the table: %s.")
			return
		var one: Dictionary = Rng.pick(g.life, who)
		Person.change_bond(g, one, foe, -2)
		Person.feel(g, foe, "They whisper when I come in", -5, 1.4)
	# One new face now and then.
	if who.size() < MOST and Rng.chance(g.life, 0.4):
		var top := 14.0
		var new := {}
		for d: Dictionary in Person.folk(g):
			if not of(g, d.id).is_empty() or not fits(d, c.kind, c.key): continue
			var warm: float = who.reduce(func(v: float, o: Dictionary) -> float: return v + d.bonds.get(o.id, 0.0), 0.0) / who.size()
			if warm > top or c.kind in ["craft", "home"] and warm > 5 and new.is_empty():
				new = d
				top = maxf(top, warm)
		if new: c.who.append(new.id)
	_heat(g, c, who)

# --- what they want ---

static func _heat(g: Dictionary, c: Dictionary, who: Array) -> void:
	var loyal: float = who.reduce(func(v: float, d: Dictionary) -> float: return v + d.loyal, 0.0) / who.size()
	c.heat = clampf(c.heat + who.size() * 0.45 + (55 - loyal) * 0.08 + (2.0 if c.kind == "grudge" else 0.0) - 2.0, 0, 100)
	if c.want:
		if g.time < c.want.until: return
		c.want = {}
		c.heat = minf(100, c.heat + 15)
		for d: Dictionary in who: Lives.loyalty(g, d, -3, "We asked, and nobody answered")
		Sim.say(g, "They asked for something and have not had an answer. That is an answer too: %s." % c.name, "bad", c.lead)
		return
	if who.size() < BIG or g.time < c.next or not g.disciples.has(lead(g, c)) or not Rng.chance(g.life, 0.15 + c.heat * 0.006): return
	var some := []
	for k: String in WANTS: if _may(g, c, k): some.append(k)
	c.want = {"kind": Rng.pick(g.life, some), "until": g.time + WAIT * Data.DAY}
	c.next = g.time + 9 * Data.DAY
	Sim.say(g, "%s has come to speak for all of them (%s): %s." % [lead(g, c).name, c.name, WANTS[c.want.kind][0].to_lower()], "info", c.lead)

static func _may(g: Dictionary, c: Dictionary, k: String) -> bool:
	match k:
		"head": return c.kind == "craft" and g.halls[c.key].head != c.lead and not _head(g, c).is_empty()
		"tax": return g.life.tax > 0
		"shelf": return g.lore.shut
		"free": return people(g, c).any(func(d: Dictionary) -> bool: return d.has("penance"))
	return true

static func _head(g: Dictionary, c: Dictionary) -> Dictionary:
	for d: Dictionary in [lead(g, c)] + people(g, c): if d and Halls.head_problem(g, c.key, d) == "" and g.halls[c.key].head not in c.who: return d
	return {}

## Why it cannot be granted, or "".
static func problem(g: Dictionary, c: Dictionary) -> String:
	if c.want.is_empty(): return "They want nothing just now"
	if c.want.kind == "coin" and g.stock.spirit < c.who.size(): return "Not enough spirit stones"
	if c.want.kind == "feast" and g.stock.rice < Person.folk(g).size() * 2: return "Not enough rice"
	return "" if _may(g, c, c.want.kind) else "It is no longer up to us"

static func talk_odds(g: Dictionary, c: Dictionary) -> int:
	var me := Myself.here(g)
	return clampi(70 + int(me.skills.talk * 2.5 + Stats.edge(me, "grace") * 2 if me else 0) - int(c.heat * 0.5), 10, 92)

## "grant", "talk", "refuse" or "end".
static func answer(g: Dictionary, c: Dictionary, how: String) -> String:
	if c not in g.life.circles or how != "end" and c.want.is_empty(): return ""
	var who := people(g, c)
	match how:
		"grant":
			if problem(g, c): return ""
			_grant(g, c, who)
			c.want = {}
			c.heat = maxf(0, c.heat - 40)
			for d: Dictionary in who: Lives.loyalty(g, d, 5, "The master listened to us")
			for o: Dictionary in g.life.circles: if o != c: o.heat = minf(100, o.heat + 6)
			return "They got what they asked for. The other tables have taken note."
		"talk":
			if Rng.chance(g.life, talk_odds(g, c) / 100.0):
				c.want = {}
				c.heat = maxf(0, c.heat - 25)
				for d: Dictionary in who: Lives.loyalty(g, d, 1, "The master sat down with us")
				return "You sit with them until the lamp goes out. They leave with nothing, and in good spirits."
			c.heat = minf(100, c.heat + 8)
			c.want = {}
			for d: Dictionary in who: Lives.loyalty(g, d, -2, "Fine words, and nothing else")
			return "They hear fine words, and nothing else."
		"refuse":
			c.want = {}
			c.heat = minf(100, c.heat + 12)
			for d: Dictionary in who: Lives.loyalty(g, d, -5, "The master said no to us")
			return "You say no. They bow, and it is a very short bow."
		"end":
			var hot: bool = c.heat >= 60
			for d: Dictionary in who:
				Lives.loyalty(g, d, -11 if hot else -7, "The master broke up our table")
				Person.feel(g, d, "They took my friends from the table", -8, 4)
			end(g, c, "You have forbidden them to sit together: %s.")
			if hot: Lives.loyalty(g, Person.any(g, c.lead), -15, "The master broke up our table")
			return "The bench is carried away. Nobody says anything, and that is not a good sign."
	return ""

static func _grant(g: Dictionary, c: Dictionary, who: Array) -> void:
	match c.want.kind:
		"rest":
			g.life.rest = int(g.time / Data.DAY) + 1
			for d: Dictionary in Person.folk(g): Person.feel(g, d, "A day without duty", 7, 2)
		"coin":
			Market.spend(g, "Gifts to our people", who.size())
			for d: Dictionary in who: d.purse += 1
		"feast":
			g.stock.rice -= Person.folk(g).size() * 2
			for d: Dictionary in g.disciples:
				d.food = 100.0
				Person.feel(g, d, "A proper feast", 9, 2.5)
		"head": Halls.set_head(g, c.key, _head(g, c))
		"tax": g.life.tax = 0
		"shelf": g.lore.shut = false
		"free":
			for d: Dictionary in who: d.erase("penance")
			Justice._order(g, -6)

## A day that was given to everybody.
static func off(g: Dictionary) -> bool: return g.life.rest == int(g.time / Data.DAY)

# --- what they do ---

## What is in the common purse goes to one of them who cannot pay.
static func purse_for(g: Dictionary, d: Dictionary, much: float) -> bool:
	var c := of(g, d.id)
	if c.is_empty() or c.purse < much: return false
	c.purse -= much
	return true

## They swear that one of theirs was asleep all night. It makes a case harder to read.
static func cover(g: Dictionary, id: int) -> float:
	var c := of(g, id)
	return 0.0 if c.is_empty() else minf(0.18, c.who.size() * 0.018)

## Two tables that have looked at each other for too long.
static func _meet(g: Dictionary) -> void:
	var a: Dictionary = Rng.pick(g.life, g.life.circles)
	var rest: Array = g.life.circles.filter(func(c: Dictionary) -> bool: return c != a)
	var b := find(g, a.foe)
	if b.is_empty(): b = Rng.pick(g.life, rest)
	var x: Array = people(g, a).filter(func(d: Dictionary) -> bool: return g.disciples.has(d) and not d.downed)
	var y: Array = people(g, b).filter(func(d: Dictionary) -> bool: return g.disciples.has(d) and not d.downed)
	if x.size() < 2 or y.size() < 2: return
	var sum := func(all: Array) -> float: return all.reduce(func(v: float, d: Dictionary) -> float: return v + Person.might(d), 0.0) / sqrt(all.size())
	var won: bool = sum.call(x) * Rng.between(g.life, 0.7, 1.3) > sum.call(y) * Rng.between(g.life, 0.7, 1.3)
	var top := a if won else b
	var low := b if won else a
	a.foe = b.id
	b.foe = a.id
	for d: Dictionary in people(g, top): Person.feel(g, d, "We showed them", 6, 2)
	for d: Dictionary in people(g, low):
		Person.feel(g, d, "They laugh at our table", -4, 2)
		if d.skills.combat < 19: Person.learn(d, "combat", 0.6)
	low.heat = minf(100, low.heat + 8)
	Person.change_bond(g, lead(g, a), lead(g, b), -8)
	Sim.say(g, "Two tables met on the yard to see who is better. It was these: %s. Those who lost: %s." % [top.name, low.name], "info", top.lead)

## How much faster a day's work goes among one's own.
static func pace(g: Dictionary, d: Dictionary) -> float:
	var c := of(g, d.id)
	return 0.05 if c and c.kind == "craft" else 0.0
