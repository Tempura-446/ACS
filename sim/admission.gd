class_name Admission
## How new people come: the one open day each year, those who beg at the gate, and those an elder brings home.

const YEAR := 25  ## days from spring to spring
const TESTS := {
	"stone": {"name": "The root stone", "desc": "Shows every root exactly"},
	"steps": {"name": "The thousand steps", "desc": "Shows their nature, and whether they are a prodigy"},
	"bout": {"name": "A trial of hands", "desc": "Shows their attributes, their best skills and what they want from life"},
}

static func days_left(g: Dictionary) -> int:
	return YEAR - int(g.time / Data.DAY) % YEAR

static func trials(g: Dictionary) -> int:
	return 4 + Person.everyone(g).filter(func(d: Dictionary) -> bool: return d.rank == 3).size()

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
		var n := clampi(4 + g.fame / 25 + Rng.i(g, 0, 2), 4, 10)
		var people := []
		for i in n: people.append(applicant(g))
		var own: Dictionary = Outer.reader(g)
		if own:
			people.append(own)
			n += 1
			Sim.say(g, "%s has washed their only shirt, and stands in the line with the others." % own.name, "good")
		g.gate = {"people": people, "seen": {}, "trials": trials(g), "until": g.time + Data.DAY, "taken": 0}
		for i in mini(4, n): Guests.arrive(g, people[i].duplicate(true), "Hopeful", {})
		Sim.say(g, "Admission day. %d people stand at the gate, and it closes at midnight." % n, "good")

static func test(g: Dictionary, id: int, what: String) -> bool:
	if g.gate.is_empty() or g.gate.trials < 1 or what in g.gate.seen.get(id, []): return false
	g.gate.trials -= 1
	g.gate.seen[id] = g.gate.seen.get(id, []) + [what]
	return true

static func admit_problem(g: Dictionary) -> String:
	return "No free bed" if free_beds(g) < 1 else ""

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
	d.pos = Vector2(World.center(g))
	d.born += maxi(0, g.time - d.get("made", g.time))
	d.heard = g.time
	d.roamed = g.time
	g.disciples.append(d)
	Sim.say(g, "%s joins the sect." % d.name, "good", d.id)

## Whoever we send away knocks on another gate.
static func _close(g: Dictionary) -> void:
	var left: Array = g.gate.people
	var taken: int = g.gate.taken
	g.gate = {}
	left.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return worth(a) > worth(b))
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
