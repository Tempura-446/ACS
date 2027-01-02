class_name Endless
## The road goes on by itself from the day the first Golden Core turns: realms beyond the Golden Core, ages that change the world, and goals that never run out.

const TOP := 13  ## the last stage. From there the only way is up
const AGES := {
	"rising": {"name": "Age of Rising Qi", "desc": "Everyone gathers Qi 20% faster, beasts included: attacks are 10% larger.", "qi": 20, "raid": 1.1},
	"iron": {"name": "Age of Iron", "desc": "Attacks are 30% larger. Weapons and armour sell for much more.", "raid": 1.3, "arms": 1.6},
	"plenty": {"name": "Age of Plenty", "desc": "Rice and herbs are cheap, raiders are fat and slow: attacks are 20% smaller.", "raid": 0.8, "rice": 0.7, "herbs": 0.7},
	"ash": {"name": "Age of Ash", "desc": "Qi runs 15% thinner and inner demons grow faster. Pills sell for more.", "qi": -15, "demon": 0.12, "pills": 1.5},
	"stars": {"name": "Age of Falling Stars", "desc": "Insight comes to everyone, a little each day. Ore is cheap.", "insight": 1.0, "ore": 0.6},
}
const DECREES := {
	"raids": ["Stand the watch", "Beat back %d more attacks."], "trips": ["Long roads", "Bring %d more parties home from journeys."], "tasks": ["Ink and paper", "See %d more missions finished."],
	"craft": ["Hammer and needle", "Make %d more pieces of gear."], "write": ["New words", "Have disciples write %d more arts."], "cup": ["The stage remembers", "Win %d more bouts at the Contest of Five Peaks."],
	"fairs": ["Seen everywhere", "Attend or host %d more gatherings."], "orders": ["Good as our word", "Fill %d more paid orders."], "people": ["A fuller table", "Have %d people in the sect."], "stage": ["Higher", "Bring someone to %s."],
	"signs": ["A hand on the sky", "Move %d more signs from the star terrace."], "above": ["Above the clouds", "Go through the gate of heaven %d more times."],
	"ascend": ["Through the sky", "See someone ascend."],
}

static func begin(g: Dictionary) -> void:
	if g.endless: return
	g.endless = true
	Sim.say(g, "The Golden Core is only the first great step. Above it wait the Nascent Soul, the Spirit Transformation, and four realms more.", "good")

static func mod(g: Dictionary, key: String, normal: float) -> float:
	var v: float = AGES[g.age.id].get(key, normal) if g.age else normal
	# The sky over the terrace has a say in these two as well.
	if key == "raid": return v * Stars.times(g, "raid") * (1.15 if g.has("upper") and g.upper.throne == "take" else 1.0)
	return v + Stars.sum(g, "demon") if key == "demon" else v

static func daily(g: Dictionary) -> void:
	if not g.endless: return
	if g.goal >= 8 and (g.age.is_empty() or g.time >= g.age.until):
		var was: String = g.age.get("id", "")
		g.age = {"id": Rng.pick(g, AGES.keys().filter(func(a: String) -> bool: return a != was)), "until": g.time + Admission.YEAR * Data.DAY}
		Sim.say(g, "The %s begins. %s" % [AGES[g.age.id].name, AGES[g.age.id].desc], "info")
	if g.age.get("id", "") == "stars": for d: Dictionary in g.disciples: d.insight = minf(100, d.insight + 1)

# --- goals without end ---

static func count(g: Dictionary, kind: String) -> int:
	match kind:
		"raids": return g.raids
		"trips": return g.region.done
		"tasks": return g.tasks_done
		"craft": return g.crafted
		"write": return g.written
		"cup": return g.cup.won
		"fairs": return g.fairs
		"orders": return g.market.filled
		"people": return Person.everyone(g).size()
		"stage": return Person.everyone(g).reduce(func(v: int, d: Dictionary) -> int: return maxi(v, d.stage), 0)
		"ascend": return g.risen
		"signs": return g.stars.turned
		"above": return g.upper.visits
	return 0

static func _next(g: Dictionary) -> void:
	var no: int = g.decree.get("no", 0) + 1
	var top := count(g, "stage")
	var pool: Array = DECREES.keys().filter(func(k: String) -> bool: return k != g.decree.get("kind", "") and (k != "stage" or top < TOP) and (k != "ascend" or top == TOP) and (k != "people" or count(g, k) < 14) and (k != "signs" or Stars.grade(g) > 0) and (k != "above" or Upper.known(g)))
	var kind: String = Rng.pick(g, pool)
	var more: int = {"raids": 3, "trips": 4, "tasks": 6, "craft": 4, "write": 2, "cup": 2, "fairs": 2, "orders": 3, "signs": 2, "above": 2}.get(kind, 1) + (no / 4 if kind in ["raids", "trips", "tasks", "craft", "orders"] else 0)
	g.decree = {"kind": kind, "want": count(g, kind) + more, "more": more, "no": no}

static func goal(g: Dictionary) -> Array:
	var c: Dictionary = g.decree
	if c.is_empty(): return []
	var left: int = maxi(0, c.want - count(g, c.kind))
	var t: String = DECREES[c.kind][1]
	if c.kind == "stage": t = t % Data.STAGES[mini(TOP, c.want)].name
	elif c.kind == "people": t = t % c.want
	elif c.kind != "ascend": t = t % left
	return [DECREES[c.kind][0], t, {"spirit": mini(50, 10 + c.no * 2)}]

static func step(g: Dictionary) -> void:
	if not g.endless: return
	if g.decree.is_empty(): _next(g)
	elif count(g, g.decree.kind) >= g.decree.want:
		var it := goal(g)
		for res: String in it[2]: g.stock[res] += it[2][res]
		g.fame += 3
		Sim.say(g, "Goal reached: %s. Gift: %s." % [it[0], Sim.cost_text(it[2])], "good")
		_next(g)

# --- leaving upwards ---

static func may_ascend(d: Dictionary) -> bool:
	return d.stage >= TOP

## They leave the world, and leave something behind for everyone who stays.
static func ascend(g: Dictionary, d: Dictionary) -> void:
	if not may_ascend(d): return
	g.risen += 1
	g.fame += 40
	Sim.say(g, "%s stepped off the altar and did not come down. Everyone who sits on this mountain will gather Qi 6%% faster, for good." % d.name, "good")
	var p := d.duplicate(true)
	g.fx.append({"kind": "ascend", "pos": d.pos, "who": d.id})
	g.sky.append({"name": d.name, "look": d.look, "law": d.law, "loyal": d.loyal, "person": p, "at": g.time})
	if Myself.is_me(d): g.lost = not Heir.succeed(g, "up")
	else: Person.remove(g, d, false)
	for o: Dictionary in Person.everyone(g):
		Person.feel(g, o, "We saw someone ascend", 20, 10)
		o.insight = minf(100, o.insight + 15)
