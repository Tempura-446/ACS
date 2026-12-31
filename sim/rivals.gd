class_name Rivals
## The other sects as living houses: who counts for something there, how many they are, what they build with their money,
## and who takes the high seat when it falls empty. A handful of them are people with names; the rest are numbers.

const ROLES := ["First elder", "Elder of the law", "Elder of the stores", "First disciple", "Rising talent"]
## How somebody leaves the high seat: the news, and how much of the sect's strength goes with them.
const ENDS := [
	["%s of the %s has gone behind a stone door and will not come out in this life", 0.96], ["%s of the %s failed the thunder, and was seen to smile about it", 0.88],
	["%s of the %s has laid down the seal and taken up fishing", 0.97], ["%s of the %s did not wake up. The tea was still warm, and is being looked into", 0.9],
	["%s of the %s rose in a pillar of light, and forgot to say who comes next", 0.9],
]

static func _name(d: Dictionary) -> String: return "%s %s" % [Rng.pick(d, Data.NAME_A), Rng.pick(d, Data.NAME_B)]

static func _person(d: Dictionary, role: String) -> Dictionary:
	return {"name": _name(d), "look": Rng.i(d, 0, 9999), "role": role, "stage": {"First elder": 6, "Rising talent": 2, "First disciple": 4}.get(role, 5), "fame": Rng.i(d, 5, 40)}

## The people one hears about, made when somebody first asks. The master is not among them; see Sects.leader.
static func faces(g: Dictionary, id: String) -> Array:
	var st: Dictionary = g.sects[id]
	if not st.has("folk"):
		var d := {"rng": hash("folk %s %d %d" % [id, int(g.seed), st.get("gen", 0)]) & 0xffffffff}
		st.folk = ROLES.map(func(r: String) -> Dictionary: return _person(d, r))
	return st.folk

## How many live on that mountain.
static func heads(g: Dictionary, id: String) -> int:
	return roundi(18 + g.sects[id].power * 0.9 + Sects.built(g, id) * 60)

## The high seat passes on. Old quarrels lose half of their weight, and so do old friendships.
static func pass_on(g: Dictionary, id: String) -> void:
	var d: Dictionary = g.region.nine
	var st: Dictionary = g.sects[id]
	var folk := faces(g, id)
	var end: Array = Rng.pick(d, ENDS)
	var was: String = Sects.ALL[id].leader
	var next: Dictionary = folk[3 if Rng.chance(d, 0.55) else 0]
	st.chief = {"leader": next.name, "look": next.look}
	folk[folk.find(next)] = _person(d, next.role)
	Peers.seated(g, id, next.name)
	st.power = maxf(20, st.power * end[1])
	st.rel = lerpf(st.rel, Sects.ALL[id].base, 0.35)
	st.grudge *= 0.5
	Sects.wake(g)
	Sim.say(g, end[0] % [was, Sects.ALL[id].name] + ". %s takes the high seat." % next.name, "info")

static func daily(g: Dictionary) -> void:
	if not Nine.on(g) or not Region.open(g): return
	var d: Dictionary = g.region.nine
	for id: String in g.sects:
		var st: Dictionary = g.sects[id]
		if not st.has("built"): st.built = Sects.built(g, id)
		var war := Sects.at_war(g, id)
		if war or st.power < 45: st.built = maxf(0.05, st.built - (0.012 if war else 0.006))
		elif st.get("wealth", 50.0) > 45 and st.built < 1 and Rng.chance(d, 0.12):
			var before := Mounts.standing(id, st.built) if Mounts.has(id) else 0
			st.wealth -= 10
			st.built = minf(1, st.built + 0.04)
			if Mounts.has(id) and Mounts.standing(id, st.built) > before and Rng.chance(d, 0.35): Sim.say(g, "The %s has raised a new hall on its mountain." % Sects.ALL[id].name, "info")
	# About one high seat in every year or two falls empty somewhere.
	if g.time > 40 * Data.DAY and g.time >= d.get("heir", 0) and Rng.chance(d, 0.03):
		var free: Array = g.sects.keys().filter(func(id: String) -> bool: return War.foe(g) != id and g.sects[id].power > 30)
		if free:
			d.heir = g.time + 15 * Data.DAY
			pass_on(g, Rng.pick(d, free))
