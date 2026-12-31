class_name Roads
## Ways through the sect 山道. A gate at the foot of the mountain, a main way up from it, and a path from the door of every building to
## the nearest way. Where many feet cross the grass it wears into a trail by itself, and a trail can be paved.
##
## g.ways: {gate: {} or {x, y, grade}, feet: {tile: how many lately}, trail: {tile: true}, auto: new buildings are joined up by themselves}

const PACE := {"trail": 1.35, "gravel": 1.7, "jade": 2.3}  ## how much faster than through the grass; every other paving: PAVED
const PAVED := 2.0
const WORN := 0.9  ## times a day that everybody together must cross a spot, for each of them, until the grass gives way
const FAR := 26  ## the longest path a building is given by itself
const KEEP := 12  ## stone that is never spent on paths unasked
const GATES := [
	{"name": "Wooden gate 木山门", "cost": {"wood": 12}, "fame": 2, "text": "Two posts, a beam and our name on a board."},
	{"name": "Stone gate 石牌坊", "cost": {"wood": 20, "stone": 45}, "fame": 5, "text": "Carved pillars that one sees from the valley road."},
	{"name": "Cloud gate 云阙", "cost": {"stone": 120, "spirit": 40}, "fame": 12, "text": "Three roofs of glazed tile. Strangers lower their voices here."},
]

static func fresh(g: Dictionary) -> void:
	if not g.has("ways"): g.ways = {"gate": {}, "feet": {}, "trail": {}, "auto": true}

static func home(g: Dictionary) -> bool: return not War.on(g) and not Roam.here(g)

static func of(g: Dictionary) -> Dictionary: return g.ways if g.has("ways") and home(g) else {}

static func pace(g: Dictionary, p: Vector2i) -> float:
	if g.floors.has(p): return PACE.get(g.floors[p], PAVED)
	return PACE.trail if of(g).get("trail", {}).has(p) else 1.0

# --- Doors and steps ---

## The tile in front of the door, in the middle of the south side.
static func door(r: Dictionary) -> Vector2i:
	var s := World.room_rect(r)
	return Vector2i(s.position.x + s.size.x / 2, s.end.y)

## The door people use: the front one, or, when something stands before it, the side door that is nearest to the root of all ways.
static func way_in(g: Dictionary, r: Dictionary) -> Vector2i:
	var grid := _ground(g)
	var free := func(p: Vector2i) -> bool: return grid.is_in_boundsv(p) and not grid.is_point_solid(p)
	var front := door(r)
	if free.call(front): return front
	var s := World.room_rect(r)
	var to := root(g)
	var best := front
	for p: Vector2i in [Vector2i(s.end.x, s.position.y + s.size.y / 2), Vector2i(s.position.x - 1, s.position.y + s.size.y / 2), Vector2i(s.position.x + s.size.x / 2, s.position.y - 1), front + Vector2i.LEFT, front + Vector2i.RIGHT]:
		if free.call(p) and (best == front or p.distance_squared_to(to) < best.distance_squared_to(to)): best = p
	return best

static func gate_rect(g: Dictionary) -> Rect2i:
	var q: Dictionary = of(g).get("gate", {})
	return Rect2i(q.x - 1, q.y, 3, 1) if q else Rect2i()

## Where every way leads in the end: the gate, or else the great hall, or else the middle of the valley.
static func root(g: Dictionary) -> Vector2i:
	var q: Dictionary = of(g).get("gate", {})
	if q: return Vector2i(q.x, q.y)
	var h := Court.hall(g)
	return door(h) if h else World.center(g)

static var _grid: AStarGrid2D
static var _for := []
static var _bare := []  ## the land the grid was made for
static var _laid := {}  ## tiles on which something stands or lies

## The ground as somebody sees it who lays a path: round buildings, along what is paved already, and not through walls.
static func _ground(g: Dictionary) -> AStarGrid2D:
	var key := [g.get("edit_n", 0), g.rooms.size(), g.floors.size(), g.walls.size(), g.has("drawn"), hash(g.terrain), g.rooms.reduce(func(n: int, r: Dictionary) -> int: return n * 31 + r.x * 7 + r.y, 0)]
	if key == _for: return _grid
	_for = key
	var land := [g.w, g.h, hash(g.terrain)]
	if _grid == null or _bare != land:
		_bare = land
		_grid = AStarGrid2D.new()
		_grid.region = Rect2i(0, 0, g.w, g.h)
		_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
		_grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
		_grid.update()
		for i: int in g.terrain.size(): if g.terrain[i] != World.GRASS: _grid.set_point_solid(Vector2i(i % g.w, i / g.w))
	else:  # the land is the same: only what was laid on it is taken off again
		for p: Vector2i in _laid:
			_grid.set_point_solid(p, World.at(g, p.x, p.y) != World.GRASS)
			_grid.set_point_weight_scale(p, 1.0)
	_laid = {}
	for r: Dictionary in g.rooms: _fill(World.room_rect(r))
	for p: Vector2i in g.walls: _block(p)
	for p: Vector2i in Below.ground(g): _block(p)
	for p: Vector2i in g.floors: _ease(p, 0.35)
	for o: Dictionary in g.decor: _block(Vector2i(o.x, o.y))
	for o: Dictionary in g.get("wonders", []): _block(Vector2i(o.x, o.y))
	# Nobody paves the roots of a great tree: the way leads round it.
	for o: Dictionary in Giants.of(g): _fill(Giants.roots(o))
	for p: Vector2i in Slope.edges(g): _ease(p, Slope.CLIMB)
	return _grid

static func _block(p: Vector2i) -> void:
	if not _grid.is_in_boundsv(p): return
	_laid[p] = true
	_grid.set_point_solid(p)

static func _ease(p: Vector2i, by: float) -> void:
	if not _grid.is_in_boundsv(p): return
	_laid[p] = true
	_grid.set_point_weight_scale(p, by)

static func _fill(s: Rect2i) -> void: for y in range(s.position.y, s.end.y): for x in range(s.position.x, s.end.x): _block(Vector2i(x, y))

static func _line(g: Dictionary, a: Vector2i, b: Vector2i) -> Array:
	var grid := _ground(g)
	if not grid.is_in_boundsv(a) or not grid.is_in_boundsv(b) or grid.is_point_solid(a): return []
	return Array(grid.get_id_path(a, b, true))

## All paving that hangs together with the root.
static func net(g: Dictionary) -> Dictionary:
	var out := {root(g): true}
	var queue := [root(g)]
	while queue:
		var p: Vector2i = queue.pop_back()
		for y in range(-1, 2):
			for x in range(-1, 2):
				var q := p + Vector2i(x, y)
				if g.floors.has(q) and not out.has(q):
					out[q] = true
					queue.append(q)
	return out

static func joined(g: Dictionary, r: Dictionary, on := {}) -> bool:
	if not on: on = net(g)
	var s := World.room_rect(r).grow(1)
	for x in range(s.position.x, s.end.x):
		for y in range(s.position.y, s.end.y): if on.has(Vector2i(x, y)): return true
	return false

## The path from its door to the nearest way that leads home: the tiles that are still grass.
static func path_for(g: Dictionary, r: Dictionary, on := {}) -> Array:
	if not on: on = net(g)
	var out := []
	for p: Vector2i in _line(g, way_in(g, r), root(g)):
		if on.has(p): return out
		if not g.floors.has(p): out.append(p)
		if out.size() > FAR: return []
	return []

static func _pave(g: Dictionary, tiles: Array, what := "gravel") -> bool:
	var list: Array[Vector2i] = []
	list.assign(tiles)
	return not list.is_empty() and Sim.paint(g, what, list)

static func join(g: Dictionary, r: Dictionary, keep := 0) -> bool:
	if joined(g, r): return true
	var way := path_for(g, r)
	return Sim.plan_cost("gravel", way.size()).get("stone", 0) <= g.stock.stone - keep and _pave(g, way)

static func loose(g: Dictionary) -> Array:
	var on := net(g)
	return g.rooms.filter(func(r: Dictionary) -> bool: return r.type not in Layout.FIELD and not joined(g, r, on))

## When a building is begun, or moved.
static func built(g: Dictionary, r: Dictionary) -> void:
	if not of(g).get("auto", false) or g.goal <= 0 or Draft.paving(g): return
	if r.type not in Layout.FIELD: join(g, r, KEEP)
	# It may stand on somebody else's path: that one is led round it.
	for o: Dictionary in loose(g): join(g, o, KEEP)

# --- The gate ---

static func gate_problem(g: Dictionary, p: Vector2i) -> String:
	for x in [-1, 0, 1]:
		var t := p + Vector2i(x, 0)
		if World.at(g, t.x, t.y) != World.GRASS or not World.reachable(g, t.x, t.y): return "The gate needs firm ground, three steps wide"
		if World.room_at(g, t): return "A building stands here"
		if Sim.decor_at(g, t) or g.walls.has(t) and x == 0: return "Something stands here"
	return ""

static func gate_cost(g: Dictionary) -> Dictionary:
	var n: int = g.ways.gate.get("grade", 0)
	return GATES[n].cost if n < GATES.size() else {}

## The first gate is put up, and later ones are raised where it stands.
static func raise(g: Dictionary, p := Vector2i(-1, -1)) -> bool:
	var q: Dictionary = g.ways.gate
	var n: int = q.get("grade", 0)
	if n >= GATES.size() or not Sim.can_afford(g, GATES[n].cost): return false
	if not q:
		if p.x < 0: p = gate_spot(g)
		if p.x < 0 or gate_problem(g, p): return false
		g.ways.gate = {"x": p.x, "y": p.y, "grade": 1}
		for t: Dictionary in g.nodes.duplicate(): if gate_rect(g).has_point(Vector2i(t.x, t.y)): Sim._clear_node(g, t)
	else: q.grade += 1
	Sim.pay(g, GATES[n].cost)
	g.fame += GATES[n].fame
	g.edit_n += 1
	Sim.say(g, "%s. Whoever comes now knows where the mountain begins." % GATES[n].name, "good")
	return true

static func move_gate(g: Dictionary, p: Vector2i) -> bool:
	if not g.ways.gate or gate_problem(g, p): return false
	g.ways.gate.merge({"x": p.x, "y": p.y}, true)
	g.edit_n += 1
	return true

## Where the plan of the sect has its gate, or else a little beyond the southernmost building.
static func gate_spot(g: Dictionary) -> Vector2i:
	var c := World.center(g)
	var from := c + Vector2i(0, 12)
	if Layout.drawn(g): from = Layout.mid(g) + Vector2i(0, Layout.PLANS[g.layout.kind].gate)
	else: for r: Dictionary in g.rooms: from.y = maxi(from.y, World.room_rect(r).end.y + 3)
	var best := Vector2i(-1, -1)
	for y in range(-9, 6):
		for x in range(-9, 10):
			var p := from + Vector2i(x, y)
			if gate_problem(g, p): continue
			if best.x < 0 or from.distance_squared_to(p) < from.distance_squared_to(best): best = p
	return best

## From the gate up to the great hall, three wide where there is room. What is missing, as tiles.
static func main_way(g: Dictionary) -> Array:
	var q: Dictionary = of(g).get("gate", {})
	if not q: return []
	var h := Court.hall(g)
	var to := door(h) if h else World.center(g)
	var out := {}
	for p: Vector2i in _line(g, Vector2i(q.x, q.y), to):
		for t: Vector2i in [p, p + Vector2i.LEFT, p + Vector2i.RIGHT]:
			if World.at(g, t.x, t.y) == World.GRASS and World.reachable(g, t.x, t.y) and not World.room_at(g, t) and not g.walls.has(t) and Sim.decor_at(g, t).is_empty() and g.floors.get(t, "gravel") == "gravel": out[t] = true
	return out.keys()

# --- Feet ---

static func tread(g: Dictionary, p: Vector2i) -> void:
	var w := of(g)
	if w and not g.floors.has(p): w.feet[p] = w.feet.get(p, 0) + 1

## Overnight the grass gives way where many walked, and grows back where nobody does.
static func daily(g: Dictionary) -> void:
	if not home(g): return
	var w: Dictionary = g.ways
	var now := {}
	var many := clampf(g.disciples.size() * WORN, 6, 45)
	for p: Vector2i in w.feet.keys():
		var n: float = w.feet[p]
		if (n >= many or w.trail.has(p) and n >= many * 0.4) and not g.floors.has(p) and not World.room_at(g, p): now[p] = true
		w.feet[p] = minf(n, many * 2) * 0.55  # however busy it was, three quiet days are enough
		if n < 2: w.feet.erase(p)
	if now.keys().any(func(p: Vector2i) -> bool: return not w.trail.has(p)) or now.size() != w.trail.size():
		if now and not w.trail: Sim.say(g, "Feet have worn a trail into the grass. It can be paved with one tap, under Build.", "info")
		w.trail = now
		g.edit_n += 1
	if w.auto and g.goal > 0 and not Draft.paving(g):
		# What came too dear yesterday, or was cut off by something new. One a day.
		var left := loose(g)
		if left: join(g, left[int(g.time / Data.DAY) % left.size()], KEEP)
		elif g.stock.stone >= KEEP * 2: _pave(g, short_cut(g))

static func pave_trails(g: Dictionary, what := "gravel") -> bool:
	return _pave(g, g.ways.trail.keys().filter(func(p: Vector2i) -> bool: return not World.room_at(g, p) and Sim.decor_at(g, p).is_empty()), what)

## Two doors that are near each other, but far apart for whoever keeps to the ways: the tiles between them, or [].
static func short_cut(g: Dictionary) -> Array:
	var them: Array = g.rooms.filter(func(r: Dictionary) -> bool: return r.done and r.type not in Layout.FIELD)
	var best := []
	var top := 5.0
	for i in them.size():
		var a := way_in(g, them[i])
		for j in range(i + 1, them.size()):
			var b := way_in(g, them[j])
			var far := absi(a.x - b.x) + absi(a.y - b.y)
			if far > 14 or far < 2: continue
			var line := _direct(g, a, b)
			if line.is_empty(): continue
			var grass := line.filter(func(p: Vector2i) -> bool: return not g.floors.has(p))
			# Worth it where much grass is crossed, and most where people eat and sleep.
			var v: float = grass.size() * (1.5 if them[i].type in ["kitchen", "dorm", "long"] or them[j].type in ["kitchen", "dorm", "long"] else 1.0) - maxf(0, line.size() - far)
			if grass.size() >= 3 and v > top:
				top = v
				best = grass
	return best

## As people walk who may leave the way, but round the buildings.
static func _direct(g: Dictionary, a: Vector2i, b: Vector2i) -> Array:
	var line := _line(g, a, b)
	return line if line and line[-1] == b and line.size() < (absi(a.x - b.x) + absi(a.y - b.y)) * 1.8 + 2 else []

# --- Placing ---

## What a spot is worth for getting about: not on anybody's doorstep, its own door free, and a way close by.
static func ease_of(g: Dictionary, type: String, at: Vector2i, but := -1) -> float:
	if type in Layout.FIELD: return -8.0 * Streets.close(g, type, at, but).size() + (-40.0 if g.rooms.any(func(r: Dictionary) -> bool: return r.id != but and r.type not in Layout.FIELD and _covers(type, at, door(r))) else 0.0)
	# Wall to wall there is no room for a road.
	var v := -12.0 * Streets.close(g, type, at, but).size()
	var mine := door({"type": type, "x": at.x, "y": at.y})
	for r: Dictionary in g.rooms:
		if r.id == but: continue
		if r.type not in Layout.FIELD and _covers(type, at, door(r)): v -= 40
		if World.room_rect(r).has_point(mine): v -= 40
	for y in range(-1, 2): for x in range(-1, 2): if g.floors.has(mine + Vector2i(x, y)): return v + 6
	return v

static func _covers(type: String, at: Vector2i, p: Vector2i) -> bool: return Rect2i(at, Vector2i(Data.ROOMS[type].w, Data.ROOMS[type].h)).has_point(p)

## A building carried close to a way clicks into place with its door on it.
static func snap(g: Dictionary, type: String, at: Vector2i, but := -1) -> Vector2i:
	var s := Vector2i(Data.ROOMS[type].w, Data.ROOMS[type].h)
	var off := Vector2i(s.x / 2, s.y)
	var best := at
	var near := 9
	for y in range(-2, 3):
		for x in range(-2, 3):
			var p := at + Vector2i(x, y)
			var d := x * x + y * y
			if d >= near or not (g.floors.has(p + off) or of(g).get("trail", {}).has(p + off)): continue
			var inside := false
			# It should stand beside the way, not on top of it.
			for i in s.x: if g.floors.has(p + Vector2i(i, s.y - 1)): inside = true
			if inside or World.place_problem(g, type, p.x, p.y, but) or Streets.close(g, type, p, but): continue
			best = p
			near = d
	return Streets.snap(g, type, best, but)

## How far it is from this door: [[what, steps], …], leaving out whatever the sect does not have.
static func steps(g: Dictionary, r: Dictionary) -> Array:
	var from := way_in(g, r)
	var out := []
	if of(g).get("gate", {}): out.append(["gate", _far(g, from, root(g))])
	for k: Array in [["bed", ["dorm", "long"]], ["kitchen", ["kitchen"]]]:
		var best := 999
		for o: Dictionary in g.rooms: if o.type in k[1] and o.get("id", -1) != r.get("id", -2): best = mini(best, _far(g, from, way_in(g, o)))
		if best < 999: out.append([k[0], best])
	return out

static func _far(g: Dictionary, a: Vector2i, b: Vector2i) -> int:
	if not World.reachable(g, a.x, a.y) or not World.reachable(g, b.x, b.y): return 999
	return World.path(g, Vector2(a), b).size()
