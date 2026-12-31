class_name Bastion
## Defence by layout 山门防务. Raiders come up the ways and have to get through what stands before them: walls and gates have a strength of
## their own, a gate that is broken in stays open until somebody mends it, a tower only strikes what it can see, fire goes from house to
## house where they touch, and one court is the last place to fall back to.
##
## Every gap of up to three steps between two pieces of wall has doors. They stand open for our people, and are shut while a raid lasts.
##
## g.keep: {grade: of all walls, hurt: {tile: damage}, broken: {tile: "wall" or "gate"}, fires: {building: heat}, last: chosen court or -1,
## ring: {tile: true} the outer wall, tally: {place: what happened there}, fell: [[place, when]]}

const GRADES := [
	{"name": "Rammed earth 夯土墙", "hold": 210.0, "text": "Earth, straw and patience. It keeps out boars, and people who are not in earnest."},
	{"name": "Brick wall 砖墙", "hold": 460.0, "text": "Fired brick on a stone foot. Whoever wants to come through has to want it for a while."},
	{"name": "Bluestone rampart 青石城墙", "hold": 980.0, "text": "Dressed stone, with a walk along the top. Armies have sat down before less, and gone home."},
]
const GATE := [1.0, 1.4, 1.9, 2.6]  ## how much stronger than the wall beside it the mountain gate is, by its grade
const DOORS := 0.9  ## and any other door
const WIDE := 3
const RAMS := 4  ## how many find room to strike at one gate or one piece of wall
const GAP := 4.5  ## how far one strikes into a breach
const GAPE := 2  ## how many climb through one breach at a time
const RUBBLE := 0.35  ## how fast
const BARE := 1.3  ## and how much harder they are hit there
const RUSH := 160  ## how long they pour through a new breach before they form up again
const SIGHT := 7
const HIGH := 2  ## how much further a tower sees from a terrace
const CROSS := 1.25  ## a blow where a second tower sees them too
const OVER := 7.0  ## how far our people reach across a wall that is being stormed
const ACROSS := 0.7
const SAFE := 0.85  ## what gets through to someone in the last court while its gate stands
const HANDS := 4  ## who runs to one fire
const TINDER := {"timber": 1.0, "brick": 0.45, "stone": 0.3, "bronze": 0.3, "jade": 0.2}
const LEAP := [0.18, 0.05, 0.01]  ## how easily fire crosses to a house that touches, one that is one step away, and two
const FIELD := 3  ## how far outside the last house the outer wall runs
const FOLD := 4

static func fresh(g: Dictionary) -> void:
	if not g.has("keep"): g.keep = {}
	for k: Array in [["grade", 0], ["hurt", {}], ["broken", {}], ["fires", {}], ["last", -1], ["ring", {}], ["tally", {}], ["fell", []]]: if not g.keep.has(k[0]): g.keep[k[0]] = k[1]

static func home(g: Dictionary) -> bool: return g.has("keep") and not War.on(g) and not Roam.here(g)

# --- The line: walls, doors, and what lies within ---

static var _now := {}

## What the walls make of the land: {gates: [{tiles, kind, court, at}], of: {tile: gate}, within: which tiles lie inside, held: is most of the sect inside}.
static func survey(g: Dictionary) -> Dictionary:
	var key := [g.seed, g.edit_n, g.walls.size(), g.floors.size(), g.rooms.size(), g.keep.broken.size()]
	if _now and _now.key == key and is_same(_now.land, g.terrain): return _now
	var s := {"key": key, "land": g.terrain, "gates": [], "of": {}, "within": PackedByteArray(), "held": false, "inside": 0, "grid": null, "views": {}}
	_now = s
	s.within.resize(g.w * g.h)
	if g.walls.is_empty(): return s
	_doors(g, s)
	_flood(g, s)
	return s

static func _doors(g: Dictionary, s: Dictionary) -> void:
	var main := Roads.gate_rect(g)
	# Water and rock close a gap as well as a wall does.
	var firm_ := func(p: Vector2i) -> bool: return g.walls.has(p) or World.at(g, p.x, p.y) != World.GRASS
	var ends: Array = [main.position + Vector2i.LEFT, main.end] if main.size.x else []
	if ends and firm_.call(ends[0]) and firm_.call(ends[0] + Vector2i(4, 0)) and not g.keep.broken.has(main.position):
		var x := {"tiles": [main.position, main.position + Vector2i.RIGHT, main.position + Vector2i.RIGHT * 2], "kind": "main", "court": -1, "at": main.position + Vector2i.RIGHT, "way": Vector2i.RIGHT}
		for t: Vector2i in x.tiles: s.of[t] = 0
		s.gates.append(x)
	for p: Vector2i in g.walls:
		for way: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
			var run: Array[Vector2i] = []
			var q := p + way
			while run.size() <= WIDE and not g.walls.has(q) and World.at(g, q.x, q.y) == World.GRASS and not g.keep.broken.has(q):
				run.append(q)
				q += way
			if run.is_empty() or run.size() > WIDE or not firm_.call(q): continue
			# Two walls that merely run beside each other have a lane between them, and no door.
			if not g.walls.has(p - way) and not (g.walls.has(q) and g.walls.has(q + way)): continue
			# Between a wall and the water there is a door only where a way goes through.
			if not g.walls.has(q) and not run.any(func(t: Vector2i) -> bool: return g.floors.has(t)): continue
			if run.any(func(t: Vector2i) -> bool: return s.of.has(t) or World.room_at(g, t) or main.has_point(t)): continue
			var x := {"tiles": run, "kind": "door", "court": -1, "at": run[run.size() / 2], "way": way}
			for c: Dictionary in g.get("courts", []): if Vector2i(c.gate) in run: x.merge({"kind": "court", "court": c.id}, true)
			for t: Vector2i in run: s.of[t] = s.gates.size()
			s.gates.append(x)

## Floods the open ground between the walls. The largest stretch away from all houses is outside, everything cut off from it is inside.
static func _flood(g: Dictionary, s: Dictionary) -> void:
	var w: int = g.w
	var part := PackedInt32Array()
	part.resize(w * g.h)
	var near := PackedByteArray()
	near.resize(w * g.h)
	for r: Dictionary in g.rooms:
		var b := World.room_rect(r).grow(5).intersection(Rect2i(0, 0, w, g.h))
		for y in range(b.position.y, b.end.y): for x in range(b.position.x, b.end.x): near[y * w + x] = 1
	for i in part.size(): if g.terrain[i] != World.GRASS: part[i] = -1
	for p: Vector2i in g.walls: part[p.y * w + p.x] = -1
	for p: Vector2i in s.of: part[p.y * w + p.x] = -1
	var n := 0
	var top := -1
	var out := 0
	for i0 in part.size():
		if part[i0] != 0: continue
		n += 1
		part[i0] = n
		var queue := PackedInt32Array([i0])
		var far := 0
		var k := 0
		while k < queue.size():
			var i := queue[k]
			k += 1
			if not near[i]: far += 1
			var x := i % w
			if x > 0 and part[i - 1] == 0:
				part[i - 1] = n
				queue.append(i - 1)
			if x < w - 1 and part[i + 1] == 0:
				part[i + 1] = n
				queue.append(i + 1)
			if i >= w and part[i - w] == 0:
				part[i - w] = n
				queue.append(i - w)
			if i + w < part.size() and part[i + w] == 0:
				part[i + w] = n
				queue.append(i + w)
		if far > top:
			top = far
			out = n
	for i in part.size(): s.within[i] = int(part[i] > 0 and part[i] != out)
	for r: Dictionary in g.rooms: s.inside += s.within[r.y * w + r.x]
	s.held = s.inside * 2 >= g.rooms.size() and s.inside > 0

static func inside(g: Dictionary, p: Vector2) -> bool:
	var t := Vector2i(p.round())
	if not home(g) or t.x < 0 or t.y < 0 or t.x >= g.w or t.y >= g.h: return false
	var s := survey(g)
	return s.within[t.y * g.w + t.x] == 1 or s.of.has(t) and s.held

## Is most of the sect behind a line that nobody has broken?
static func holds(g: Dictionary) -> bool: return home(g) and survey(g).held

static func stands(g: Dictionary, p: Vector2i) -> bool: return g.walls.has(p) or survey(g).of.has(p)

## What a piece of wall or a gate can take.
static func firm(g: Dictionary, p: Vector2i) -> float:
	var v: float = GRADES[g.keep.grade].hold
	var s := survey(g)
	if not s.of.has(p): return v
	var x: Dictionary = s.gates[s.of[p]]
	match x.kind:
		"main": return v * GATE[g.ways.gate.get("grade", 0)]
		"court": return v * (DOORS + 0.2 * (Precinct.find(g, x.court).get("grade", 1) - 1))
	return v * DOORS

static func _key(g: Dictionary, p: Vector2i) -> Vector2i:
	var s := survey(g)
	return s.gates[s.of[p]].tiles[0] if s.of.has(p) else p

## How much of it is left, from 0 to 1.
static func left(g: Dictionary, p: Vector2i) -> float: return clampf(1.0 - g.keep.hurt.get(_key(g, p), 0.0) / firm(g, p), 0.0, 1.0)

static func called(g: Dictionary, x: Dictionary) -> String:
	match x.kind:
		"main": return "The mountain gate"
		"court": return "The gate of %s" % Precinct.title(Precinct.find(g, x.court))
	return "The " + _side(g, Vector2(x.at)) + " gate"

static func _low(s: String) -> String: return s.left(1).to_lower() + s.substr(1)

static func _side(g: Dictionary, p: Vector2) -> String:
	var v := p - Vector2(World.center(g))
	return ("east" if v.x > 0 else "west") if absf(v.x) > absf(v.y) else ("south" if v.y > 0 else "north")

# --- The enemy before it ---

## The way for those who are not let in: round what is firm if there is a way round, or else through the weakest of it.
static func path(g: Dictionary, a: Vector2, b: Vector2i) -> Array:
	if not home(g) or g.walls.is_empty() or g.band.get("kind", "") == "thief": return World.path(g, a, b)
	var from := Vector2i(a.round())
	if not World.reachable(g, from.x, from.y): return World.path(g, a, b)
	var s := survey(g)
	if s.grid == null:
		s.grid = World.ground(g)
		for p: Vector2i in g.walls: s.grid.set_point_weight_scale(p, _toil(g, p))
		for p: Vector2i in s.of: s.grid.set_point_weight_scale(p, _toil(g, p))
	return Array((s.grid as AStarGrid2D).get_id_path(from, b).slice(1))

static func _toil(g: Dictionary, p: Vector2i) -> float: return clampf(firm(g, p) * left(g, p) / GRADES[g.keep.grade].hold * 26.0, 6.0, 70.0)

## True while an enemy stands before something that will not let them through, and has to break it first.
static func stops(g: Dictionary, e: Dictionary, foe: Dictionary) -> bool:
	if _slips(g, e) or e.path.is_empty(): return false
	var p := Vector2i(e.path[0])
	if g.keep.broken.has(p) and not g.keep.broken.has(Vector2i(e.pos.round())) and (foe.is_empty() or e.pos.distance_to(foe.pos) > 1.4):
		e.erase("storm")
		# Only so many get over the rubble side by side. The others wait for their turn.
		return g.enemies.filter(func(o: Dictionary) -> bool: return o.id != e.id and g.keep.broken.has(Vector2i(o.pos.round())) and o.pos.distance_to(e.pos) < 5).size() >= GAPE
	if not stands(g, p) or stands(g, Vector2i(e.pos.round())) and not g.walls.has(p):
		e.erase("storm")
		return false
	if foe and e.pos.distance_to(foe.pos) <= 1.4: return false
	if e.pos.distance_to(Vector2(p)) > 1.15: return false
	e.storm = p
	if e.cool > 0: return true
	var k := _key(g, p)
	if g.enemies.filter(func(o: Dictionary) -> bool: return o.id != e.id and o.has("storm") and o.cool > 0 and _key(g, o.storm) == k).size() >= RAMS: return true
	e.cool = 12
	Combat._swing(g, e, Vector2(p), e.get("el", ""), 1.0)
	batter(g, p, e.atk * Rng.between(g, 0.8, 1.2) * (1.5 if e.aim == "rooms" or e.kind == "Stone boar" else 1.0))
	return true

## Some do not care for walls, and nobody bars the way of one who runs.
static func _slips(g: Dictionary, e: Dictionary) -> bool:
	return not home(g) or g.walls.is_empty() or e.aim == "away" or g.band.get("kind", "") == "thief" or e.kind == "Mist lynx"

## No step of theirs, whatever it is for, leads onto a wall or a gate that stands.
static func bars(g: Dictionary, e: Dictionary, next: Vector2) -> bool:
	return not _slips(g, e) and stands(g, Vector2i(next.round())) and not stands(g, Vector2i(e.pos.round()))

## Over the rubble one climbs, and cannot well defend oneself.
static func climbs(g: Dictionary, p: Vector2) -> bool: return home(g) and not g.keep.broken.is_empty() and g.keep.broken.has(Vector2i(p.round()))

static func batter(g: Dictionary, p: Vector2i, much: float) -> void:
	var k := _key(g, p)
	g.keep.hurt[k] = g.keep.hurt.get(k, 0.0) + much
	g.fx.append({"pos": Vector2(p), "text": "crack", "kind": "hurt"})
	if g.keep.hurt[k] >= firm(g, p): _falls(g, p)

static func _falls(g: Dictionary, p: Vector2i) -> void:
	var s := survey(g)
	g.keep.hurt.erase(_key(g, p))
	var what := ""
	if s.of.has(p):
		var x: Dictionary = s.gates[s.of[p]]
		what = called(g, x)
		for t: Vector2i in x.tiles: g.keep.broken[t] = "gate"
	else:
		what = "The %s wall" % _side(g, Vector2(p))
		g.walls.erase(p)
		g.keep.broken[p] = "wall"
	g.keep.fell.append([what, g.time, p])
	# Once they are in, they stay for the rest of it.
	g.raid_ends = maxi(int(g.raid_ends), int(g.time) + Data.DAY * 5 / 6)
	g.edit_n += 1
	for e: Dictionary in g.enemies:
		e.path = []
		e.erase("storm")
	g.fx.append({"pos": Vector2(p), "kind": "raid"})
	Sim.say(g, "%s has been broken in." % what, "bad")
	if Battle.on(g): Battle._mark(g, "%s has been broken in." % what)

## Where they gather: before the mountain gate, or, where walls go all round, anywhere outside them. ZERO: as ever.
static func landing(g: Dictionary, human: bool) -> Vector2i:
	if not home(g): return Vector2i.ZERO
	var s := survey(g)
	var q: Dictionary = g.ways.gate
	var to: bool = human and not q.is_empty() and g.plan not in ["flank", "night"]
	if not s.held and not to: return Vector2i.ZERO
	var best := Vector2i.ZERO
	var top := 1e9
	var area := Wide.home(g).grow(-1)
	for _i in 400:
		var p := area.position + Vector2i(Rng.i(g, 0, area.size.x - 1), Rng.i(g, 0, area.size.y - 1))
		if not World.reachable(g, p.x, p.y) or stands(g, p) or inside(g, Vector2(p)): continue
		var far := 1e9
		for r: Dictionary in g.rooms: far = minf(far, Vector2(p).distance_to(Vector2(World.room_rect(r).get_center())))
		if far < 8 or far > 24: continue
		var v := absf(far - 13)
		if to: v += absf(Vector2(p).distance_to(Vector2(q.x, q.y + 1)) - 8.0) * 2.0 + (12.0 if p.y <= q.y else 0.0)
		if v < top:
			top = v
			best = p
		if v < 2: break
	return best

## They form no figure before a shut gate, nor while they pour through a broken one.
static func rush(g: Dictionary, e: Dictionary) -> bool:
	if not home(g) or g.walls.is_empty(): return false
	return holds(g) and not inside(g, e.pos) or not g.keep.fell.is_empty() and g.time - g.keep.fell[-1][1] < RUSH

# --- Our people behind it ---

static var _post := {}

## Where someone waits for them behind the line, or null when there is nothing to wait behind.
static func waits(g: Dictionary, d: Dictionary, foe: Dictionary) -> Variant:
	if not home(g) or g.walls.is_empty() or Below.holding(g): return null
	# Only an order of yours sends them out through a gate that still stands.
	if g.battle.get("order", "free") in ["charge", "back"] and not (g.battle.get("order", "") == "charge" and g.battle.get("auto", false)) or Battle.station(g, d) in ["alone", "stores"]: return null
	if not holds(g):
		# Where it has just given way they stand in the gap.
		if g.keep.fell.is_empty() or g.time - g.keep.fell[-1][1] > RUSH or _post.is_empty() or _post.now[0] != g.seed or d.pos.distance_to(foe.pos) < 3.5: return null
		return Vector2(_post.spots[int(d.id) % _post.spots.size()]) if _post.spots else null
	if inside(g, foe.pos) or not inside(g, d.pos): return null
	var spots := _behind(g)
	return Vector2(spots[int(d.id) % spots.size()]) if spots else null

## Where a formation of ours takes its stand: three steps inside what is being stormed, or has just given way. Null when there is no line.
static func rally(g: Dictionary) -> Variant:
	if not home(g) or g.walls.is_empty() or g.enemies.is_empty() or Below.holding(g) or g.battle.order == "back" or g.battle.order == "charge" and not g.battle.auto: return null
	if holds(g):
		if g.enemies.any(func(e: Dictionary) -> bool: return inside(g, e.pos)): return null
		_behind(g)
	elif g.keep.fell.is_empty() or g.time - g.keep.fell[-1][1] > RUSH: return null
	if _post.is_empty() or _post.now[0] != g.seed or _post.spots.is_empty(): return null
	var mid := Vector2.ZERO
	for p: Vector2i in _post.spots: mid += Vector2(p) / _post.spots.size()
	var at := Vector2(_post.at)
	return [at + (mid - at).normalized() * 3.0, (at - mid).normalized()]

## The ground within the line, close to where it is stormed.
static func _behind(g: Dictionary) -> Array:
	var now := [g.seed, int(g.time) / 10, g.edit_n]
	if _post and _post.now == now: return _post.spots
	var votes := {}
	for e: Dictionary in g.enemies: if e.has("storm"): votes[_key(g, e.storm)] = votes.get(_key(g, e.storm), 0) + 1
	var at := Vector2i(-1, -1)
	for p: Vector2i in votes: if at.x < 0 or votes[p] > votes[at]: at = p
	if at.x < 0:
		var mid := Battle._middle(g.enemies)
		for x: Dictionary in survey(g).gates: if _outer(g, x) and (at.x < 0 or mid.distance_to(Vector2(x.at)) < mid.distance_to(Vector2(at))): at = x.at
	var s := survey(g)
	var spots := []
	if at.x >= 0: for y in range(-3, 4): for x in range(-3, 4):
		var p := at + Vector2i(x, y)
		if p.x < 0 or p.y < 0 or p.x >= g.w or p.y >= g.h or s.within[p.y * g.w + p.x] == 0: continue
		var far := Vector2(x, y).length()
		if far >= 0.9 and far <= 2.3: spots.append(p)
	_post = {"now": now, "spots": spots, "at": at}
	return spots

## Does this gate stand between the inside and the outside?
static func _outer(g: Dictionary, x: Dictionary) -> bool:
	var s := survey(g)
	var over := Vector2i(x.way.y, x.way.x)
	var a: Vector2i = x.at + over
	var b: Vector2i = x.at - over
	return s.within[a.y * g.w + a.x] != s.within[b.y * g.w + b.x]

## Blows struck across a wall that is being stormed.
static func arm(g: Dictionary, d: Dictionary, foe: Dictionary) -> float:
	if foe.has("storm") and holds(g) and inside(g, d.pos) and not inside(g, foe.pos): return OVER
	return GAP if in_gap(g, foe.pos) and not in_gap(g, d.pos) else 0.0

## Whoever comes through a breach is struck from every side: those behind it reach into it.
static func in_gap(g: Dictionary, p: Vector2) -> bool:
	if not home(g) or g.keep.fell.is_empty() or g.time - g.keep.fell[-1][1] > RUSH * 2: return false
	var t := Vector2i(p.round())
	for y in range(-1, 2): for x in range(-1, 2): if g.keep.broken.has(t + Vector2i(x, y)): return true
	return false

## The court everyone falls back to: the chosen one, or the one round the great hall, or the largest that is closed.
static func last(g: Dictionary) -> Dictionary:
	if not Precinct.home(g) or not g.has("keep"): return {}
	var c := Precinct.find(g, g.keep.last)
	if c: return c
	var hall := Court.hall(g)
	var best := {}
	for x: Dictionary in g.courts:
		if not Precinct.closed(g, x): continue
		if hall and Precinct.inner(x).encloses(World.room_rect(hall)): return x
		if best.is_empty() or x.w * x.h > best.w * best.h: best = x
	return best

## A place inside the last court, two steps from its gate.
static func refuge(g: Dictionary) -> Variant:
	var c := last(g)
	if c.is_empty(): return null
	var p: Vector2i = Vector2i(c.gate) - Precinct.facing(c) * 2
	return Vector2(p) if World.reachable(g, p.x, p.y) else Vector2(Precinct.rect(c).get_center())

static func shelter(g: Dictionary, d: Dictionary) -> float:
	if not home(g) or g.walls.is_empty(): return 1.0
	var c := last(g)
	return SAFE if c and Precinct.inner(c).has_point(Vector2i(d.pos.round())) and survey(g).of.has(Vector2i(c.gate)) else 1.0

# --- What a tower sees ---

static func far(g: Dictionary, r: Dictionary) -> int: return SIGHT + (HIGH if Slope.at(g, Vector2i(r.x, r.y)) > 0 else 0)

## Every step of ground this tower looks down on. Houses and great trees stand in the way; walls, fields and other towers do not.
static func view(g: Dictionary, r: Dictionary) -> Dictionary:
	var s := survey(g)
	var key := [r.id, r.x, r.y]
	var now := _houses(g)
	if s.views.get("now", 0) != now: s.views = {"now": now, "dark": _dark(g)}
	if s.views.has(key): return s.views[key]
	var out := {}
	var from := Vector2(r.x + 0.5, r.y + 0.5)
	var n := far(g, r)
	for y in range(-n, n + 2): for x in range(-n, n + 2):
		var p := Vector2i(r.x + x, r.y + y)
		if Vector2(p).distance_to(from) <= n and p.x >= 0 and p.y >= 0 and p.x < g.w and p.y < g.h and _clear(s.views.dark, from, Vector2(p), r): out[p] = true
	s.views[key] = out
	return out

static func _houses(g: Dictionary) -> int:
	var v := 0
	for r: Dictionary in g.rooms: v = hash([v, r.id, r.x, r.y, r.done])
	return v

static func _dark(g: Dictionary) -> Dictionary:
	var out := {}
	for r: Dictionary in g.rooms:
		if not r.done or r.type == "tower" or r.type in Data.OPEN_AIR: continue
		var b := World.room_rect(r)
		for y in range(b.position.y, b.end.y): for x in range(b.position.x, b.end.x): out[Vector2i(x, y)] = r.id
	return out

static func _clear(dark: Dictionary, a: Vector2, b: Vector2, _r: Dictionary) -> bool:
	var n := ceili(a.distance_to(b) * 2)
	for i in range(1, n): if dark.has(Vector2i(a.lerp(b, i / float(n)).round())): return false
	return true

static func sees(g: Dictionary, r: Dictionary, p: Vector2) -> bool:
	if not home(g): return p.distance_to(Vector2(r.x + 0.5, r.y + 0.5)) <= SIGHT
	return view(g, r).has(Vector2i(p.round()))

static func towers(g: Dictionary) -> Array: return g.rooms.filter(func(r: Dictionary) -> bool: return r.type == "tower" and r.done)

## Where a new tower does most: within the line, in sight of the gates that have the fewest, or (-1, -1).
static func perch(g: Dictionary) -> Vector2i:
	var best := Vector2i(-1, -1)
	var top := 0.0
	var tow := towers(g)
	var s := survey(g)
	for x: Dictionary in s.gates:
		if x.kind != "main" and not (s.held and _outer(g, x)): continue
		var n: int = tow.filter(func(r: Dictionary) -> bool: return sees(g, r, Vector2(x.at))).size()
		if n > 1: continue
		for y in range(-6, 7): for u in range(-6, 7):
			var p: Vector2i = x.at + Vector2i(u, y)
			if p.x < 1 or p.y < 1 or p.x > g.w - 3 or p.y > g.h - 3 or s.held and s.within[p.y * g.w + p.x] == 0: continue
			var r := {"id": -1, "x": p.x, "y": p.y}
			var worth := (6.0 if x.kind == "main" else 4.0) - n * 3.0 - absf(Vector2(p).distance_to(Vector2(x.at)) - 4.0) * 0.3
			if worth <= top or World.place_problem(g, "tower", p.x, p.y) != "" or not Streets.close(g, "tower", p).is_empty() or not sees(g, r, Vector2(x.at)): continue
			top = worth
			best = p
	return best

## Two towers that look at the same spot hit harder there.
static func cross(g: Dictionary, r: Dictionary, p: Vector2) -> float:
	return CROSS if home(g) and towers(g).any(func(o: Dictionary) -> bool: return o.id != r.id and sees(g, o, p)) else 1.0

# --- Fire ---

static func _limit(g: Dictionary, r: Dictionary) -> float: return Data.ROOMS[r.type].units * 9.0 * Works.FIRM[Works.grade(r)] * Essence.firm(g)

static func burns(r: Dictionary) -> bool: return r.done and r.type not in Data.OPEN_AIR and r.type != "tower"

static func kindle(g: Dictionary, r: Dictionary, heat := 0.35) -> void:
	if not home(g) or not burns(r) or g.keep.fires.has(r.id): return
	g.keep.fires[r.id] = heat
	Sim.say(g, "The %s is on fire." % Data.ROOMS[r.type].name.to_lower(), "bad")

## Steps of open ground between two buildings; 0 when they touch.
static func gap(a: Dictionary, b: Dictionary) -> int:
	var p := World.room_rect(a)
	var q := World.room_rect(b)
	return maxi(maxi(q.position.x - p.end.x, p.position.x - q.end.x), maxi(maxi(q.position.y - p.end.y, p.position.y - q.end.y), 0))

## The houses a fire in this one could cross to.
static func beside(g: Dictionary, r: Dictionary) -> Array:
	return g.rooms.filter(func(o: Dictionary) -> bool: return o.id != r.id and burns(o) and gap(r, o) < LEAP.size())

static func step(g: Dictionary) -> void:
	if not g.has("keep") or g.keep.fires.is_empty() or int(g.time) % 10 or not home(g): return
	var wet: bool = Sim.weather(g) in ["rain", "snow"]
	for id: int in g.keep.fires.keys():
		var r := Brain.room(g, id)
		if r.is_empty() or not burns(r):
			g.keep.fires.erase(id)
			continue
		var dry: float = TINDER.get(r.mat, 1.0) * [0.6, 1.0, 1.15][g.hard]
		g.keep.fires[id] += (0.05 * dry - 0.008) * (-1.0 if wet else 1.0)
		var heat := minf(1.0, g.keep.fires[id])
		g.keep.fires[id] = heat
		if heat <= 0:
			_out(g, r)
			continue
		if g.hard: for o: Dictionary in beside(g, r):
			if not g.keep.fires.has(o.id) and Rng.chance(g, LEAP[gap(r, o)] * heat * TINDER.get(o.mat, 1.0)): kindle(g, o, 0.2)
		r.harm = r.get("harm", 0.0) + _limit(g, r) * 0.085 * heat * dry
		if r.harm >= _limit(g, r):
			g.keep.fires.erase(id)
			wreck(g, r, "The %s has burned down. It must be rebuilt.")

static func _out(g: Dictionary, r: Dictionary) -> void:
	g.keep.fires.erase(r.id)
	Sim.say(g, "The fire in the %s is out." % Data.ROOMS[r.type].name.to_lower(), "good")

static func wreck(g: Dictionary, r: Dictionary, how := "They have wrecked the %s. It must be rebuilt.") -> void:
	r.harm = 0.0
	r.done = false
	r.progress = 0.45
	r.ruin = true
	Sim.say(g, how % Data.ROOMS[r.type].name.to_lower(), "bad")
	if r.type == "great": Court.wrecked(g)
	if home(g): g.keep.fell.append(["The %s" % Data.ROOMS[r.type].name.to_lower(), g.time, World.room_rect(r).get_center()])
	for d: Dictionary in g.disciples: if d.task.get("room", -1) == r.id: d.task = {}

## The nearest few run to a fire, with buckets. True when this one goes.
static func calls(g: Dictionary, d: Dictionary) -> bool:
	if not g.has("keep") or g.keep.fires.is_empty() or not home(g) or d.task.get("kind", "") == "douse" or (int(g.time) + int(d.id)) % 10 or Travel.aloft(d): return false
	var best := {}
	for id: int in g.keep.fires:
		var r := Brain.room(g, id)
		if r.is_empty() or g.disciples.filter(func(o: Dictionary) -> bool: return o.task.get("fire", -1) == id).size() >= HANDS: continue
		if d.pos.distance_to(Vector2(r.x, r.y)) < 30 and (best.is_empty() or d.pos.distance_squared_to(Vector2(r.x, r.y)) < d.pos.distance_squared_to(Vector2(best.x, best.y))): best = r
	if best.is_empty(): return false
	Brain._start(g, d, "douse", Roads.door(best), 1, {"fire": best.id})
	return true

static func douse(g: Dictionary, d: Dictionary) -> void:
	var id: int = d.task.fire
	if not g.keep.fires.has(id):
		d.task = {}
		return
	g.keep.fires[id] -= 0.005 * (1.5 if _water(g, d.pos) else 1.0)
	if g.keep.fires[id] <= 0: _out(g, Brain.room(g, id))

static func _water(g: Dictionary, p: Vector2) -> bool:
	for y in range(-6, 7, 2): for x in range(-6, 7, 2): if World.at(g, int(p.x) + x, int(p.y) + y) == World.WATER: return true
	return false

# --- Mending ---

## What a builder could mend now: {tile} or {fix: building}, and what it costs.
static func job(g: Dictionary, d: Dictionary) -> Dictionary:
	if not g.has("keep") or g.enemies or not home(g): return {}
	var taken := {}
	for o: Dictionary in g.disciples: if o.id != d.id and o.task.get("kind", "") == "mend": taken[o.task.get("tile", o.task.get("fix", -1))] = true
	var best := {}
	var far := 1e9
	for p: Vector2i in g.keep.broken:
		if taken.has(p) or not Sim.can_afford(g, price(g, p)): continue
		var v: float = d.pos.distance_to(Vector2(p)) - (20.0 if g.keep.broken[p] == "gate" else 0.0)
		if v < far:
			far = v
			best = {"tile": p, "pos": p}
	if best: return best
	for r: Dictionary in g.rooms:
		if not r.done or r.get("harm", 0.0) < _limit(g, r) * 0.12 or taken.has(r.id) or g.keep.fires.has(r.id): continue
		if d.pos.distance_to(Vector2(r.x, r.y)) < far:
			far = d.pos.distance_to(Vector2(r.x, r.y))
			best = {"fix": r.id, "pos": Roads.door(r)}
	return best

static func price(g: Dictionary, p: Vector2i) -> Dictionary: return {"wood": 2} if g.keep.broken.get(p, "") == "gate" else {"stone": 1 + g.keep.grade}

static func mended(g: Dictionary, t: Dictionary) -> void:
	if t.has("fix"):
		var r := Brain.room(g, t.fix)
		if r: r.harm = 0.0
		return
	var p: Vector2i = t.tile
	if not g.keep.broken.has(p) or not Sim.can_afford(g, price(g, p)): return
	Sim.pay(g, price(g, p))
	var what: String = g.keep.broken[p]
	g.keep.broken.erase(p)
	if what == "wall" and Sim._paintable(g, "wall", p): g.walls[p] = true
	g.edit_n += 1
	if g.keep.broken.is_empty(): Sim.say(g, "The walls are whole again, and the gates shut.", "good")

static func hourly(g: Dictionary) -> void:
	if not g.has("keep") or g.enemies or not home(g): return
	for p: Vector2i in g.keep.hurt.keys():
		g.keep.hurt[p] -= GRADES[g.keep.grade].hold * 0.08
		if g.keep.hurt[p] <= 0: g.keep.hurt.erase(p)
	# What has been built over, or taken away, nobody mends.
	for p: Vector2i in g.keep.broken.keys(): if World.room_at(g, p) or g.walls.has(p): g.keep.broken.erase(p)

# --- The outer wall ---

## The line of an outer wall round all houses, with the mountain gate in it. Paved ways keep their openings, water and rock need no wall.
static func ring(g: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var q: Dictionary = g.ways.gate
	if q.is_empty(): return out
	var w: int = g.w
	var h: int = g.h
	var on := PackedByteArray()
	on.resize(w * h)
	var fill := func(b: Rect2i) -> void:
		b = b.intersection(Rect2i(1, 1, w - 2, h - 2))
		for y in range(b.position.y, b.end.y): for x in range(b.position.x, b.end.x): on[y * w + x] = 1
	for r: Dictionary in g.rooms: fill.call(World.room_rect(r).grow(FIELD + FOLD))
	for c: Dictionary in g.get("courts", []): fill.call(Precinct.rect(c).grow(1 + FOLD))
	for p: Vector2i in Roads._line(g, Vector2i(q.x, q.y), Roads.door(Court.hall(g)) if Court.hall(g) else World.center(g)): if p.y <= q.y: fill.call(Rect2i(p, Vector2i.ONE).grow(2 + FOLD))
	# Drawn too wide and pulled in again: that closes every narrow bay, and the wall runs straight.
	for axis: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
		var was := on.duplicate()
		for y in range(h): for x in range(w):
			if not was[y * w + x]: continue
			for k in range(1, FOLD + 1):
				var a := Vector2i(x, y) + axis * k
				var b := Vector2i(x, y) - axis * k
				if a.x >= w or a.y >= h or b.x < 0 or b.y < 0 or not was[a.y * w + a.x] or not was[b.y * w + b.x]:
					on[y * w + x] = 0
					break
	var main := Roads.gate_rect(g)
	# Where a great tree or an ornament stands in the line, the wall goes round it.
	for _round in 6:
		for y in range(q.y + 1, h): for x in range(maxi(0, q.x - 5), mini(w, q.x + 6)): on[y * w + x] = 0
		out = []
		var stuck: Array[Vector2i] = []
		for y in range(1, h - 1): for x in range(1, w - 1):
			if not on[y * w + x] or g.terrain[y * w + x] != World.GRASS: continue
			if on[y * w + x - 1] and on[y * w + x + 1] and on[(y - 1) * w + x] and on[(y + 1) * w + x] and on[(y - 1) * w + x - 1] and on[(y - 1) * w + x + 1] and on[(y + 1) * w + x - 1] and on[(y + 1) * w + x + 1]: continue
			var p := Vector2i(x, y)
			if not World.reachable(g, x, y) or g.floors.has(p) or main.has_point(p): continue
			if g.walls.has(p) or Sim._paintable(g, "wall", p): out.append(p)
			else: stuck.append(p)
		if stuck.is_empty(): break
		for p: Vector2i in stuck: fill.call(Rect2i(p, Vector2i.ONE).grow(2))
	return out

static func ring_problem(g: Dictionary) -> String:
	if not home(g) or g.enemies: return "Not while there are enemies in the valley"
	return "Raise the mountain gate first" if g.ways.gate.is_empty() else ""

## What is still missing of it.
static func gaps(g: Dictionary, line := ring(g)) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for p: Vector2i in line: if Sim._paintable(g, "wall", p): out.append(p)
	return out

static func ring_cost(g: Dictionary, n: int) -> Dictionary: return {"stone": ceili(n * (1 + g.keep.grade) / float(Data.WALL_PER))}

## Draws the wall round everything that stands today. What the old one had and the new one does not need is taken down.
static func enclose(g: Dictionary) -> bool:
	if ring_problem(g): return false
	var line := ring(g)
	var new := gaps(g, line)
	if not Sim.can_afford(g, ring_cost(g, new.size())): return false
	Sim.pay(g, ring_cost(g, new.size()))
	open(g, line)
	for n: Dictionary in g.nodes.duplicate(): if Vector2i(n.x, n.y) in new: Sim._clear_node(g, n)
	Below.give_way(g, new)
	for p: Vector2i in new: g.walls[p] = true
	for p: Vector2i in line: g.keep.ring[p] = true
	g.edit_n += 1
	Sim.say(g, "A wall goes round the whole mountain now. At night one hears the bar fall into its sockets.", "good")
	return true

## Takes the outer wall down, but for what `keep` still needs.
static func open(g: Dictionary, keep: Array[Vector2i] = []) -> void:
	var stay := {}
	for p: Vector2i in keep: stay[p] = true
	for c: Dictionary in g.get("courts", []): for p: Vector2i in Precinct.ring(Precinct.rect(c)): stay[p] = true
	for p: Vector2i in g.keep.ring: if not stay.has(p):
		g.walls.erase(p)
		g.keep.broken.erase(p)
	g.keep.ring = {}
	g.edit_n += 1

static func raise_cost(g: Dictionary) -> Dictionary:
	if g.keep.grade + 1 >= GRADES.size(): return {}
	var n: int = 10 + ceili(g.walls.size() / float(Data.WALL_PER))
	return {"stone": n} if g.keep.grade == 0 else {"stone": n * 2, "spirit": 30}

static func raise(g: Dictionary) -> bool:
	var cost := raise_cost(g)
	if cost.is_empty() or g.walls.is_empty() or g.enemies or not Sim.can_afford(g, cost): return false
	Sim.pay(g, cost)
	g.keep.grade += 1
	g.edit_n += 1
	Sim.say(g, "Every wall we have is %s now." % GRADES[g.keep.grade].name, "good")
	return true

# --- What to say about it ---

## [[text, tone]]: what holds here and what does not.
static func reasons(g: Dictionary) -> Array:
	var out := []
	var s := survey(g)
	if s.held:
		var n: int = g.rooms.size() - s.inside
		out.append(["A closed wall. Whoever comes has to break something first.", "good"])
		if n: out.append(["%d buildings stand outside the wall" % n if n > 1 else "One building stands outside the wall", "bad"])
	else: out.append(["Nothing closes the sect off. They walk in wherever they like.", "bad"])
	if g.keep.broken: out.append(["%d steps of wall and gate are broken" % g.keep.broken.size(), "bad"])
	var tow := towers(g)
	var outer: Array = s.gates.filter(func(x: Dictionary) -> bool: return s.held and _outer(g, x))
	for x: Dictionary in outer:
		var n: int = tow.filter(func(r: Dictionary) -> bool: return sees(g, r, Vector2(x.at))).size()
		if n < 2: out.append(["No tower sees %s" % _low(called(g, x)) if n == 0 else "Only one tower sees %s" % _low(called(g, x)), "bad" if n == 0 else "info"])
	if tow.is_empty(): out.append(["There is no ward tower", "bad"])
	var tinder := risky(g)
	if tinder: out.append(["Fire could cross between %d houses" % tinder, "bad"])
	else: out.append(["There is enough room between the houses to stop a fire", "good"])
	var c := last(g)
	if c: out.append(["Last court: %s" % Precinct.title(c), "good"])
	else: out.append(["There is no closed court to fall back to", "info"])
	return out

## How many houses have another one close enough for a fire to cross easily.
static func risky(g: Dictionary) -> int:
	return g.rooms.filter(func(r: Dictionary) -> bool: return burns(r) and TINDER.get(r.mat, 1.0) > 0.4 and beside(g, r).any(func(o: Dictionary) -> bool: return gap(r, o) < 1)).size()

# --- Where it was decided ---

static func begin(g: Dictionary) -> void:
	g.keep.tally = {}
	g.keep.fell = []

static func _place(g: Dictionary, p: Vector2) -> Array:
	var s := survey(g)
	for x: Dictionary in s.gates: if p.distance_to(Vector2(x.at)) < 4.5 and (x.kind != "court" or not s.held): return [called(g, x), Vector2(x.at)]
	for f: Array in g.keep.fell: if f[2] is Vector2i and p.distance_to(Vector2(f[2])) < 4.5: return [f[0], Vector2(f[2])]
	var c := Precinct.at(g, Vector2i(p.round()))
	if c: return [Precinct.title(c), Vector2(Precinct.rect(c).get_center())]
	var best := {}
	for r: Dictionary in g.rooms: if best.is_empty() or p.distance_squared_to(Vector2(r.x, r.y)) < p.distance_squared_to(Vector2(best.x, best.y)): best = r
	if best and p.distance_to(Vector2(best.x, best.y)) < 7: return ["Round the %s" % Data.ROOMS[best.type].name.to_lower(), Vector2(best.x, best.y)]
	return ["Out in the open", p]

## A blow, by us (dealt) or on us, where it fell.
static func note(g: Dictionary, p: Vector2, much: float, ours: bool, down: bool) -> void:
	if not home(g) or not Battle.on(g): return
	var at := _place(g, p)
	if not g.keep.tally.has(at[0]): g.keep.tally[at[0]] = {"at": at[1], "dealt": 0.0, "taken": 0.0, "fell": 0, "down": 0}
	var t: Dictionary = g.keep.tally[at[0]]
	t["dealt" if ours else "taken"] += much
	if down: t["fell" if ours else "down"] += 1

## For the report: {places: [[name, at, dealt, taken, fell, down]], at: where it was decided, lost: what they broke}.
static func account(g: Dictionary, won: bool) -> Dictionary:
	if not home(g) or g.keep.tally.is_empty() and g.keep.fell.is_empty(): return {}
	var list := []
	for k: String in g.keep.tally:
		var t: Dictionary = g.keep.tally[k]
		list.append([k, t.at, roundi(t.dealt), roundi(t.taken), t.fell, t.down])
	var worth := func(x: Array) -> float: return (x[2] + 60.0 * x[4]) if won else (x[3] + 60.0 * x[5])
	list.sort_custom(func(a: Array, b: Array) -> bool: return worth.call(a) > worth.call(b))
	return {"places": list.slice(0, 5), "at": list[0][0] if list else "", "lost": g.keep.fell.map(func(f: Array) -> String: return f[0]), "whole": survey(g).held and not g.keep.fell.any(func(f: Array) -> bool: return "wall" in f[0] or "gate" in f[0])}
