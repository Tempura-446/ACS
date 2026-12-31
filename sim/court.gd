class_name Court
## The great hall 宗门大殿: the master holds court in it, guests are received in it, one treasure may hang in it, and no
## other building stands at a higher grade than it does.

const WAIT := 3  ## days between two audiences
const LONG := 2  ## hours an audience takes at least
const LATE := 8  ## and how many more it waits for those still on the way
const FAME := [0, 5, 10, 20]  ## the first time it stands at each grade
const WELCOME := [0, 5, 10, 15]  ## how much better whatever warms a sect to us works, in percent
const GIFTED := [0, 4, 8, 12]  ## how much better the roots of those who come to the gate are, in percent
const TALK := [0, 15, 20, 25]  ## Qi for a day after a talk on the Dao
const SEATS := [6, 6, 7, 8]  ## the most seats one post can have
const PEACE := [0, 30, 38, 46]  ## what settling a quarrel is worth between the two
const RUIN := -8
const HUNG := 4
const KINDS := {
	"talk": {"name": "A talk on the Dao", "han": "讲道"},
	"praise": {"name": "Praise someone", "han": "嘉奖"},
	"settle": {"name": "Settle a quarrel", "han": "调解"},
	"rule": {"name": "Give the sect a rule", "han": "门规"},
}
## One rule holds at a time. Numbers are percent, mood is points.
const RULES := {
	"early": {"name": "Up before the sun", "han": "闻鸡而起", "work": 10, "mood": -4},
	"still": {"name": "An hour of silence", "han": "静修之时", "qi": 10, "work": -6},
	"table": {"name": "Nobody eats alone", "han": "同席而食", "mood": 6, "attack": -4},
	"blade": {"name": "Never without a blade", "han": "剑不离身", "attack": 8, "mood": -3},
}

static func fresh(g: Dictionary) -> void:
	if not g.has("court"): g.court = {}
	for k: Array in [["next", 0], ["on", {}], ["rule", ""], ["show", ""], ["ruin", false], ["best", 0], ["held", 0], ["told", false]]: if not g.court.has(k[0]): g.court[k[0]] = k[1]

## The hall itself, finished or not. {} without one.
static func hall(g: Dictionary) -> Dictionary:
	for r: Dictionary in g.get("rooms", []): if r.type == "great": return r
	return {}

## 0 while no hall stands.
static func grade(g: Dictionary) -> int: return Works.best(g.get("rooms", []), "great")

static func welcome(g: Dictionary) -> float: return 1.0 + WELCOME[grade(g)] / 100.0

static func seats(g: Dictionary) -> int: return SEATS[grade(g)]

# --- holding court ---

## "" when the master can call everyone together.
static func problem(g: Dictionary) -> String:
	if War.on(g) or Roam.on(g): return "Not while you are away"
	if not grade(g): return "Needs a great hall"
	if g.court.on: return "Everyone is on the way"
	if g.enemies: return "Not while we are under attack"
	if g.court.next > g.time:
		var left := ceili((g.court.next - g.time) / float(Data.HOUR))
		return "Again in %d hours" % left if left < 24 else "Again in %d days" % ceili(left / 24.0)
	var h := Brain.hour(g)
	if h < 6 or h >= 16: return "Only by day, well before the evening"
	if able(g).size() < 2: return "There is nobody to hear you"
	return ""

## Whoever could come: not the sleeping, the struck down, or those behind a closed door.
static func able(g: Dictionary) -> Array:
	return g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed and not Golden.hidden(d) and d.hp >= Person.max_hp(d) * 0.35 and d.task.get("kind", "") not in ["sleep", "fight", "flee"])

## People at home who cannot stand each other, the worst first: [a, b, bond].
static func quarrels(g: Dictionary) -> Array:
	var out := []
	for a: Dictionary in g.disciples: for b: Dictionary in g.disciples:
		if a.id >= b.id: continue
		var v: float = minf(a.bonds.get(b.id, 0.0), b.bonds.get(a.id, 0.0))
		if v <= -20 or a.feud == b.id: out.append([a, b, v])
	out.sort_custom(func(x: Array, y: Array) -> bool: return x[2] < y[2])
	return out

## `a` is a person, `b` the other one in a quarrel, `rule` a key of RULES or "" to lift the one that holds.
static func begin(g: Dictionary, kind: String, a := -1, b := -1, rule := "") -> bool:
	if problem(g) or not KINDS.has(kind): return false
	if kind in ["praise", "settle"] and Person.find(g, a).is_empty(): return false
	if kind == "settle" and not quarrels(g).any(func(q: Array) -> bool: return q[0].id == mini(a, b) and q[1].id == maxi(a, b)): return false
	if kind == "rule" and (rule == g.court.rule or rule and not RULES.has(rule)): return false
	g.court.on = {"kind": kind, "a": a, "b": b, "rule": rule, "until": g.time + LONG * Data.HOUR}
	for d: Dictionary in able(g): go(g, d)
	Sim.say(g, "The bell of the great hall calls everyone together.", "good")
	return true

static func called(g: Dictionary) -> bool: return not g.court.on.is_empty() and grade(g) > 0 and not g.enemies

## Two rows on each side of the carpet, and whoever finds no place stands at the back.
static func go(g: Dictionary, d: Dictionary) -> void:
	var r := hall(g)
	var i: int = g.disciples.find(d) % 12
	Brain._start(g, d, "court", Vector2i(r.x + [1, 3, 0, 4][i % 4], r.y + 1 + i / 4), maxf(0, g.court.on.until - g.time) + (LATE + 1) * Data.HOUR, {"room": r.id})
	d.why = "the master is holding court"

static func present(g: Dictionary) -> Array:
	var r := hall(g)
	if r.is_empty(): return []
	var area := World.room_rect(r).grow(1)
	return g.disciples.filter(func(d: Dictionary) -> bool: return d.task.get("kind", "") == "court" and area.has_point(Vector2i(d.pos.round())))

## Does the audience still wait? For those it is about, and until two in three are here, but not unreasonably long. In a wide valley the
## last one may have hours to walk, and nobody keeps sixty people standing for that.
static func _awaited(g: Dictionary) -> bool:
	var on: Dictionary = g.court.on
	if g.time >= on.until + LATE * Data.HOUR: return false
	var coming: Array = g.disciples.filter(func(d: Dictionary) -> bool: return d.task.get("kind", "") == "court" and not d.task.path.is_empty())
	if coming.is_empty(): return false
	if coming.any(func(d: Dictionary) -> bool: return d.id == on.a or d.id == on.b): return true
	return coming.size() * 2 > present(g).filter(func(d: Dictionary) -> bool: return d.task.path.is_empty()).size()

static func _close(g: Dictionary) -> void:
	var on: Dictionary = g.court.on
	var here := present(g)
	# Whoever is still on the path is not left out of a talk: the doors stand open, and the others tell them the rest.
	var all: Array = g.disciples.filter(func(d: Dictionary) -> bool: return d.task.get("kind", "") == "court")
	g.court.on = {}
	for d: Dictionary in g.disciples: if d.task.get("kind", "") == "court": d.task = {}
	if not grade(g) or g.enemies or here.is_empty():
		Sim.say(g, "The audience is broken off.", "info")
		return
	var ok := true
	match on.kind:
		"talk":
			for d: Dictionary in all:
				d.heard = g.time + Data.DAY
				d.insight = minf(100, d.insight + 1 + grade(g))
			Sim.say(g, "You speak of the Dao until the incense has burnt down. %d people listen, and carry it with them for a day." % all.size(), "good")
		"praise": ok = _praise(g, on, here)
		"settle": ok = _settle(g, on, here)
		"rule":
			g.court.rule = on.rule
			if on.rule: Sim.say(g, "A new rule is read out in the great hall: %s." % RULES[on.rule].name.to_lower(), "good")
			else: Sim.say(g, "The old rule is taken down from the wall. Everyone may do as they think right.", "good")
	if not ok:
		Sim.say(g, "The audience ends early. Those it was about never came.", "info")
		return
	g.court.held += 1
	g.court.next = g.time + WAIT * Data.DAY
	g.court.told = false
	stamp(g)

static func _praise(g: Dictionary, on: Dictionary, here: Array) -> bool:
	var d := Person.find(g, on.a)
	if not here.has(d): return false
	Lives.loyalty(g, d, 6, "Praised in the great hall")
	Person.feel(g, d, "Praised before everyone", 12, 3)
	Mind.remember(g, d, "master", "The master praised me in the great hall", 8)
	for o: Dictionary in here:
		if o.id == d.id: continue
		var v: float = o.bonds.get(d.id, 0.0)
		if v >= 40: Person.feel(g, o, "A friend was praised", 4, 2)
		elif v <= -30 or o.traits.has("proud"): Person.feel(g, o, "Somebody else was praised", -3, 2)
		else: Lives.loyalty(g, o, 1, "The master sees who works")
	Sim.say(g, "Before the whole sect you name what %s has done." % d.name, "good", d.id)
	return true

static func _settle(g: Dictionary, on: Dictionary, here: Array) -> bool:
	var a := Person.find(g, on.a)
	var b := Person.find(g, on.b)
	if not here.has(a) or not here.has(b): return false
	Person.change_bond(g, a, b, PEACE[grade(g)])
	if a.feud == b.id: a.feud = -1
	if b.feud == a.id: b.feud = -1
	for d: Dictionary in [a, b]: Mind.remember(g, d, "master", "The master heard both sides", 3)
	Sim.say(g, "%s and %s have said it all before the master's seat, and bow to each other." % [a.name, b.name], "good", a.id)
	return true

# --- what hangs in it ---

## Our one-of-a-kind treasures that lie in the stores.
static func treasures(g: Dictionary) -> Array:
	return g.vault.filter(func(it: Dictionary) -> bool: return it.get("unique", "") != "")

## The treasure on show, or {}. Once somebody takes it from the stores, it no longer hangs here.
static func hung(g: Dictionary) -> Dictionary:
	if not g.court.show or not grade(g): return {}
	for it: Dictionary in g.vault: if it.get("unique", "") == g.court.show: return it
	return {}

static func hang(g: Dictionary, unique: String) -> void:
	g.court.show = unique
	stamp(g)

# --- everyone lives by it ---

## Leaves on each person what the hall does to them, for rules that only see the person.
static func stamp(g: Dictionary) -> void:
	var mood := []
	var rule: String = g.court.rule if grade(g) else ""
	if g.court.ruin: mood.append(["The great hall lies in ruins", RUIN])
	if hung(g): mood.append(["A treasure in the great hall", HUNG])
	if rule and RULES[rule].get("mood", 0): mood.append([RULES[rule].name, RULES[rule].mood])
	mood.append_array(Justice.mood(g))
	mood.append_array(Layout.mood(g))
	var teeth := Justice.teeth(g)
	for d: Dictionary in Person.everyone(g): d.court = {"rule": rule, "mood": mood, "teeth": teeth}

static func by_rule(d: Dictionary, what: String) -> float:
	var k: String = d.get("court", {}).get("rule", "")
	var v: float = RULES[k].get(what, 0) if k else 0.0
	return v * d.court.get("teeth", 1.0) if v > 0 else v

static func qi(g: Dictionary, d: Dictionary) -> Array:
	var out := []
	if d.get("heard", 0) > g.time: out.append(["The master's talk on the Dao", TALK[maxi(1, grade(g))]])
	if by_rule(d, "qi"): out.append([RULES[d.court.rule].name, int(by_rule(d, "qi"))])
	return out

## Raiders have broken it.
static func wrecked(g: Dictionary) -> void:
	g.court.ruin = true
	g.court.on = {}
	g.fame = maxi(0, g.fame - 5)
	stamp(g)

static func hourly(g: Dictionary) -> void:
	if War.on(g) or Roam.here(g): return
	var n := grade(g)
	if g.court.ruin and (n or hall(g).is_empty()):
		g.court.ruin = false
		if n: Sim.say(g, "The great hall stands again.", "good")
	while g.court.best < n:
		g.court.best += 1
		g.fame += FAME[g.court.best]
		Sim.say(g, "People on the road speak of our great hall. Fame +%d." % FAME[g.court.best], "good")
	if g.court.on and (g.time >= g.court.on.until and not _awaited(g) or g.enemies or not n): _close(g)
	stamp(g)
	if n and not g.court.told and problem(g) == "":
		g.court.told = true
		Sim.say(g, "The great hall is swept and ready for an audience.", "info")
	if int(g.time) % (2 * Data.DAY) == 0 and hung(g): g.fame += 1
