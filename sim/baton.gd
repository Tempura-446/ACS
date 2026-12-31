class_name Baton
## The master's own hand in the big moments 令旗. In battle: a line on the ground that a team forms up on, a team that is pulled onto one
## enemy, and a sign in the air for the power of the peak. At home: iron that is struck in time, lightning that is caught, and the bell.
##
## g.battle.told: [{who: [ids], kind "line" or "foe", a, b (the ends of the line), way (where it looks), foe (id)}]. The latest word counts.
## Any order for everybody takes all of them back.

const LONG := 9.0  ## tiles, the longest cut
const CUT := 1.6  ## how close to it one is struck
const RING_REST := Data.DAY  ## between two calls of the bell

static func told(g: Dictionary) -> Array: return g.battle.get("told", [])

static func _for(g: Dictionary, id: int) -> Dictionary:
	for t: Dictionary in told(g): if id in t.who: return t
	return {}

## What a figure has been told: what most of those in it were.
static func figure(g: Dictionary, f: Dictionary) -> Dictionary:
	for t: Dictionary in told(g):
		var n := 0
		for id: int in f.who: if id in t.who: n += 1
		if n * 2 > f.who.size(): return t
	return {}

static func foe(g: Dictionary, t: Dictionary) -> Dictionary:
	if t.get("kind", "") == "foe": for e: Dictionary in g.enemies: if e.id == t.foe: return e
	return {}

## Whom this one has been sent against, or {}.
static func mark(g: Dictionary, id: int) -> Dictionary: return foe(g, _for(g, id)) if told(g) else {}

## The place on the line of somebody who fights alone, or null.
static func place(g: Dictionary, id: int) -> Variant:
	var t := _for(g, id)
	if t.get("kind", "") != "line": return null
	var alone: Array = t.who.filter(func(x: int) -> bool: return Zhen.mine(g, "us", x).is_empty())
	var i: int = alone.find(id)
	if i < 0: return null
	return (t.a as Vector2).lerp(t.b, 0.5 if alone.size() == 1 else i / float(alone.size() - 1))

## Those who move when this one is pulled: the whole team, or only them.
static func with(g: Dictionary, id: int) -> Array:
	var f := Zhen.mine(g, "us", id)
	return f.who.duplicate() if f else [id]

static func fights(g: Dictionary, d: Dictionary) -> bool: return Battle.on(g) and not d.downed and d.task.get("kind", "") == "fight"

static func _tell(g: Dictionary, t: Dictionary) -> void:
	var b: Dictionary = g.battle
	b.auto = false
	if b.order in ["back", "captain", "protect"]:
		b.order = "free"
		b.ward = -1
	for o: Dictionary in told(g): o.who = o.who.filter(func(id: int) -> bool: return id not in t.who)
	b.told = [t] + told(g).filter(func(o: Dictionary) -> bool: return not o.who.is_empty())
	for id: int in t.who:
		var d := Person.find(g, id)
		if d and d.task.get("kind", "") == "fight":
			d.task.path = []
			d.task.erase("foe")

static func clear(g: Dictionary) -> void: g.battle.told = []

## Why nobody can stand there, or "".
static func line_problem(g: Dictionary, a: Vector2, b: Vector2) -> String:
	var mid := a.lerp(b, 0.5)
	if Bastion.holds(g) and not Bastion.inside(g, mid): return "The gate is shut"
	if not World.reachable(g, roundi(mid.x), roundi(mid.y)): return "Nobody can stand there"
	return ""

## Who would form up on a line: whoever was pulled, or as many of the nearest teams as it has room for.
static func takes(g: Dictionary, a: Vector2, b: Vector2) -> Array:
	var mid := a.lerp(b, 0.5)
	var ours: Array = g.disciples.filter(func(d: Dictionary) -> bool: return fights(g, d))
	if ours.is_empty(): return []
	var near := func(x: Dictionary, y: Dictionary) -> bool: return x.at.distance_squared_to(mid) < y.at.distance_squared_to(mid)
	var figs: Array = Zhen.all(g, "us").filter(func(f: Dictionary) -> bool: return f.form != "grand")
	figs.sort_custom(near)
	if figs:
		var out := []
		var room := a.distance_to(b)
		for f: Dictionary in figs:
			if out and room < f.wide * 1.5: break
			room -= f.wide * 1.5
			out.append(f.who.duplicate())
		return out
	ours.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x.pos.distance_squared_to(mid) < y.pos.distance_squared_to(mid))
	return [ours.slice(0, maxi(2, ceili(a.distance_to(b) / 1.1))).map(func(d: Dictionary) -> int: return d.id)]

## A line is drawn. Several teams share it side by side. They look away from home if nobody is near, otherwise at the enemy.
static func line(g: Dictionary, a: Vector2, b: Vector2, who := []) -> int:
	if not Battle.on(g) or line_problem(g, a, b): return 0
	var groups: Array = [who] if who else takes(g, a, b)
	if groups.is_empty(): return 0
	var along := (b - a).normalized()
	var way := along.orthogonal() if a.distance_to(b) > 0.8 else Vector2.ZERO
	var to := Battle._middle(g.enemies) - a.lerp(b, 0.5)
	if way == Vector2.ZERO: way = to.normalized()
	if way.dot(to) < 0: way = -way
	# Whoever stands further along it takes the further part, so that nobody has to cross.
	groups.sort_custom(func(x: Array, y: Array) -> bool: return _mid(g, x).dot(along) < _mid(g, y).dot(along))
	var n := 0
	for i in groups.size():
		_tell(g, {"who": groups[i], "kind": "line", "a": a.lerp(b, i / float(groups.size())), "b": a.lerp(b, (i + 1) / float(groups.size())), "way": way})
		n += groups[i].size()
	return n

static func _mid(g: Dictionary, ids: Array) -> Vector2: return Battle._middle(g.disciples.filter(func(d: Dictionary) -> bool: return d.id in ids))

static func send(g: Dictionary, who: Array, e: Dictionary) -> bool:
	if not Battle.on(g) or not g.enemies.has(e) or who.is_empty(): return false
	_tell(g, {"who": who.duplicate(), "kind": "foe", "foe": e.id})
	return true

## Whoever has nobody left to go for fights on as before. When they run, everybody runs after them.
static func tick(g: Dictionary) -> void:
	if told(g).is_empty(): return
	if g.battle.foe.get("fled", false): clear(g)
	else: g.battle.told = told(g).filter(func(t: Dictionary) -> bool: return t.kind == "line" or not foe(g, t).is_empty())

# --- the sign in the air ---

## What a stroke was meant to be: a cut is straight, a bell is round, and spring comes in waves. "" is neither.
static func read(p: PackedVector2Array) -> String:
	if p.size() < 4: return ""
	var all := 0.0
	for i in p.size() - 1: all += p[i].distance_to(p[i + 1])
	if all < 40: return ""
	# Twenty-four even steps, so that a trembling finger does not count.
	var q := PackedVector2Array([p[0]])
	var left := all / 24
	for i in p.size() - 1:
		var at := p[i]
		while at.distance_to(p[i + 1]) >= left:
			at = at.move_toward(p[i + 1], left)
			q.append(at)
			left = all / 24
		left -= at.distance_to(p[i + 1])
	if q.size() < 12: return ""
	if q[0].distance_to(q[-1]) > all * 0.9: return "sword"
	# A ring comes back to where it was, going one way round. It may have begun with a hook or a tail.
	for a in 9: for b in range(q.size() - 9, q.size()):
		if b - a < 11 or q[a].distance_to(q[b]) > all * 0.12: continue
		if absf(_turns(q, a, b).x) > 3.9: return "bell"
	var way := _turns(q, 0, q.size() - 1)
	return "spring" if way.y > 1.6 and absf(way.x) < way.y * 0.65 else ""

## How far a stroke turns between two of its steps: all in all, and every bend for itself.
static func _turns(q: PackedVector2Array, a: int, b: int) -> Vector2:
	var out := Vector2.ZERO
	for i in range(a + 2, b - 1, 2):
		var by := (q[i] - q[i - 2]).angle_to(q[i + 2] - q[i])
		out += Vector2(by, absf(by))
	return out

## The power of the peak, where it was drawn. `path` lies on the ground, in tiles.
static func cast(g: Dictionary, k: String, path: Array) -> bool:
	if not Battle.ACTS.has(k) or path.is_empty() or g.battle.used or not Battle.on(g): return false
	g.battle.act = k
	return Battle.act(g, path)

## Those a cut goes through.
static func cut(all: Array, path: Array) -> Array:
	var a: Vector2 = path[0]
	var b: Vector2 = a + (path[-1] - a).limit_length(LONG)
	return all.filter(func(x: Dictionary) -> bool: return x.pos.distance_to(Geometry2D.get_closest_point_to_segment(x.pos, a, b)) < CUT)

static func inside(all: Array, path: Array) -> Array:
	var ring := PackedVector2Array(path)
	return all.filter(func(x: Dictionary) -> bool: return Geometry2D.is_point_in_polygon(x.pos, ring))

static func along(all: Array, path: Array) -> Array:
	return all.filter(func(x: Dictionary) -> bool: return path.any(func(p: Vector2) -> bool: return p.distance_to(x.pos) < 2.5))

# --- iron and lightning ---

## How well a blow met its moment: `off` is how far it was from it, in seconds. 1 is exact, 0 too early or late.
static func timing(off: float) -> float:
	off = absf(off)
	return 1.0 if off < 0.07 else (0.6 if off < 0.16 else (0.25 if off < 0.26 else 0.0))

## How much of a strike of lightning a hand can take away. Whoever does nothing gets what the cards said.
const CATCH := 0.3
## What five good blows are worth at the anvil, in percent.
const FORGE := 14

# --- the bell ---

static func bell(g: Dictionary) -> Dictionary:
	for type: String in ["bell", "great"]: for r: Dictionary in g.rooms: if r.type == type and r.done: return r
	return {}

static func ring_problem(g: Dictionary) -> String:
	if bell(g).is_empty(): return "There is no bell to ring"
	if War.on(g) or Roam.here(g): return "They are too far away to hear it"
	if g.time < g.get("rung", -RING_REST) + RING_REST: return "The bell calls once a day, or nobody comes any more"
	return ""

## Everyone at home drops what they are doing and comes, those asleep as well. If a raid is on its way they stand ready when it arrives.
static func ring(g: Dictionary) -> int:
	if ring_problem(g): return 0
	g.rung = g.time
	var war: bool = g.raid_warned or not g.enemies.is_empty()
	var spots := _yard(g, g.disciples.size())
	var n := 0
	for d: Dictionary in g.disciples:
		if d.downed or Golden.hidden(d) or Myself.is_me(d) or d.has("penance") or d.task.get("kind", "") in ["fight", "flee"] or not d.ill.is_empty(): continue
		if d.task.get("kind", "") == "sleep": d.rest = maxf(0, d.rest - 5)
		if n >= spots.size(): break
		Brain._start(g, d, "muster", spots[n], 4 * Data.HOUR if war else Data.HOUR)
		d.why = "the bell calls"
		n += 1
		if not war: Person.feel(g, d, "The bell called, and everyone was there", 2, 2)
	Sim.say(g, "The bell calls. %d drop what they are doing and come." % n, "good")
	return n

static func _yard(g: Dictionary, n: int) -> Array:
	var c := World.center(g)
	var out := []
	for r in range(1, 14):
		for y in range(-r, r + 1): for x in range(-r, r + 1):
			var p := c + Vector2i(x, y)
			if maxi(absi(x), absi(y)) == r and (x + y) % 2 == 0 and World.reachable(g, p.x, p.y) and not World.room_at(g, p): out.append(p)
		if out.size() >= n: break
	return out
