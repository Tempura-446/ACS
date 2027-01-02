class_name Admission
## How new people come: the one open day each year, those who beg at the gate, and those an elder brings home.

const YEAR := 25  ## days from spring to spring
const EVERY := 5  ## days between those who simply turn up
## Whom the gate lets in without asking the master.
const DOORS := {
	"fed": ["As many as we can feed", "As long as there is a bed, and rice for a day or two"],
	"all": ["Whoever comes", "As long as there is a bed. Nobody asks what is in the pot, and hungry people do not stay for ever"],
	"gift": ["Only the gifted", "Prodigies, and those with a root of 70 or more"],
	"none": ["Nobody", "Every new face is your own choice, once a year"],
}
const TESTS := {
	"stone": {"name": "The root stone", "desc": "Shows every root exactly"},
	"steps": {"name": "The thousand steps", "desc": "Shows their nature, and whether they are a prodigy"},
	"bout": {"name": "A trial of hands", "desc": "Shows their attributes, their best skills and what they want from life"},
}

static func days_left(g: Dictionary) -> int:
	return YEAR - int(g.time / Data.DAY) % YEAR

static func trials(g: Dictionary) -> int:
	return 4 + Person.everyone(g).filter(func(d: Dictionary) -> bool: return d.rank == 3 and not Myself.is_me(d)).size()

## Someone off the road. No two are alike: some have no gift at all, some have one great one, a few have everything.
static func applicant(g: Dictionary) -> Dictionary:
	var d := Person.create(g, Vector2(World.center(g)))
	var k: float = Rng.between(g, 0.6, 1.2) * (1.0 + Court.GIFTED[Court.grade(g)] / 100.0)
	for e: String in d.roots: d.roots[e] = clampi(roundi(d.roots[e] * k), 3, 99)
	if Rng.chance(g, 0.12) and not d.traits.has("prodigy"): d.traits.append("prodigy")
	for s: String in d.skills: d.skills[s] = Rng.between(g, 0, 3)
	var known: String = Rng.pick(g, d.skills.keys())
	d.skills[known] = Rng.between(g, 3, 9)
	d.flair[known] = maxi(1, d.flair[known])
	if Rng.chance(g, 0.15): season(d, 1)
	d.purse = float(Rng.i(g, 0, 9))
	d.hp = Person.max_hp(d)
	Tenets.draw(g, d)
	return d

## Gives someone the years of practice that belong to a stage.
static func season(d: Dictionary, stage: int) -> void:
	d.stage = stage
	if stage and not d.law:
		d.law = Data.LAWS.keys()[0]
		for l: String in Data.LAWS: if d.roots[Data.LAWS[l].el] > d.roots[Data.LAWS[d.law].el]: d.law = l
	d.hp = Person.max_hp(d)

static func best_root(d: Dictionary) -> String:
	return Data.ELS.reduce(func(a: String, b: String) -> String: return a if d.roots[a] >= d.roots[b] else b)

static func free_beds(g: Dictionary) -> int:
	return Events.beds(g) - Person.everyone(g).size()

static func daily(g: Dictionary) -> void:
	if g.gate: _close(g)
	var left := days_left(g)
	if g.goal >= 1 and left == 3: Sim.say(g, "In three days it is the first of spring. The gate opens once a year, and people are already on the road.", "good")
	if left == YEAR and g.time > Data.DAY:
		var n := clampi(5 + g.fame / 15 + Person.everyone(g).size() / 8 + Rng.i(g, 0, 3), 5, 20) * Bygone.crowd(g)
		var people := []
		for i in n: people.append(Renown.stranger(g))
		var own: Dictionary = Outer.reader(g)
		if own:
			people.append(own)
			n += 1
			Sim.say(g, "%s has washed their only shirt, and stands in the line with the others." % own.name, "good")
		g.gate = {"people": people, "seen": {}, "trials": trials(g), "until": g.time + Data.DAY, "taken": 0}
		for i in mini(4, n): Guests.arrive(g, people[i].duplicate(true), "Hopeful", {})
		Sim.say(g, "Admission day. %d people stand at the gate, and it closes at midnight." % n, "good")

	elif left % EVERY == 0 and g.goal >= 4: _drift(g)

## Whether the gate opens for someone by itself.
static func opens(g: Dictionary, d: Dictionary) -> bool:
	match g.standing.get("doors", "fed"):
		"all": return free_beds(g) > 0
		"none": return false
		"gift": if not d.traits.has("prodigy") and d.roots[best_root(d)] < 70: return false
	return free_beds(g) > 0 and g.stock.rice + g.stock.meals >= Person.everyone(g).size() * 1.5

## How many turn up on an ordinary day: they have heard of us, and of how people live here.
static func pull(g: Dictionary) -> Array:
	var all: Array = g.disciples
	var mood: float = all.reduce(func(v: float, d: Dictionary) -> float: return v + d.mood, 0.0) / maxi(1, all.size())
	return [["People with nowhere else to go", 1.0], ["Our name", Renown.GRADES[Renown.grade(g)][2]], ["Those who live here tell others about it", minf(3.0, all.size() / 15.0)],
		["People are happy here" if mood >= 50 else "People are not happy here", clampf((mood - 50) / 12.0, -2, 1.5)]] + ([["The grounds look like a great sect's", Layout.DRAW[Layout.step(g)]]] if Layout.step(g) else [])

## Between the great days people come in twos and threes, and the gate sees to them by the master's rule.
static func _drift(g: Dictionary) -> void:
	if g.standing.get("doors", "fed") == "none" or g.enemies: return
	var n := clampi(roundi(pull(g).reduce(func(v: float, r: Array) -> float: return v + r[1], 0.0) + Rng.between(g, -0.8, 0.8)), 0, 8)
	var free := free_beds(g)
	var came := []
	for i in mini(n, maxi(0, free)):
		var d := Renown.stranger(g)
		if not opens(g, d): continue
		_enter(g, d)
		came.append(d)
	if free < 1 and n > 0: Sim.say(g, "%d asked for a bed at the gate, and there was none." % n, "bad")
	if came: _told(g, came)

static func _told(g: Dictionary, came: Array) -> void:
	Sim.say(g, "%d new at the gate, and there are beds for them: %s." % [came.size(), Region.names(came)] if came.size() > 1 else "%s knocked at the gate, and stayed. %s." % [came[0].name, Renown.why(came[0])], "good", came[0].id)
	for d: Dictionary in came: if d.traits.has("prodigy"): Sim.say(g, "The root stone rang when %s touched it. A prodigy, and nobody had told them." % d.name, "good", d.id)

static func test(g: Dictionary, id: int, what: String) -> bool:
	if g.gate.is_empty() or g.gate.trials < 1 or what in g.gate.seen.get(id, []): return false
	g.gate.trials -= 1
	g.gate.seen[id] = g.gate.seen.get(id, []) + [what]
	return true

static func admit_problem(g: Dictionary) -> String:
	return "" if free_beds(g) > 0 else ("A handful was the promise" if Bygone.life(g) == "few" and Person.everyone(g).size() >= Bygone.MOST else "No free bed")

static func admit(g: Dictionary, id: int) -> bool:
	if g.gate.is_empty() or admit_problem(g): return false
	for d: Dictionary in g.gate.people:
		if d.id != id: continue
		g.gate.people.erase(d)
		g.gate.taken += 1
		join(g, d)
		return true
	return false

static func join(g: Dictionary, d: Dictionary) -> void:
	if not d.has("came"): Renown.mark(d, "met")
	_enter(g, d)
	Sim.say(g, "%s joins the sect." % d.name, "good", d.id)

static func _enter(g: Dictionary, d: Dictionary) -> void:
	d.pos = Vector2(World.center(g))
	d.born += maxi(0, g.time - d.get("made", g.time))
	d.heard = g.time
	d.roamed = g.time
	g.disciples.append(d)
	Elders.place(g, d)

## Whoever we send away knocks on another gate.
static func _close(g: Dictionary) -> void:
	var left: Array = g.gate.people
	var taken: int = g.gate.taken
	g.gate = {}
	left.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return worth(a) > worth(b))
	# Whoever still stands there at midnight is let in or not by the master's rule.
	var came := []
	for d: Dictionary in left.duplicate():
		if not opens(g, d): continue
		left.erase(d)
		_enter(g, d)
		came.append(d)
	taken += came.size()
	if came: _told(g, came)
	var text := "The gate is shut for another year. We took in %s." % ("nobody" if not taken else str(taken))
	if left:
		var to: String = Rng.pick(g, g.sects.keys())
		g.sects[to].power += 4 if left[0].traits.has("prodigy") else 1
		text += " %s was last seen climbing towards the %s%s." % [left[0].name, Sects.ALL[to].name, ", who are calling them a prodigy" if left[0].traits.has("prodigy") else ""]
	Sim.say(g, text, "info")
	Outer.turned_away(g, left.size() - 1)

static func worth(d: Dictionary) -> float:
	return d.roots[best_root(d)] + (40 if d.traits.has("prodigy") else 0) + d.stage * 10

## An elder home from the road may not be alone.
static func bring(g: Dictionary, party: Array, own: bool) -> void:
	if g.event or free_beds(g) < 1: return
	for d: Dictionary in party:
		if (d.rank < 2 and d.stage < 4) or Lineage.pupils(g, d.id).size() >= Lineage.room(g, d.id) or not Rng.chance(g, 0.4 if own else 0.2): continue
		Tales.begin(g, ["protege"], {"who": d.id})
		return
