class_name World
## Valley generation, walkability and paths.

const GRASS := 0
const WATER := 1
const ROCK := 2
const SIZE := 96

static var _astar: AStarGrid2D
static var _reach: PackedByteArray
static var _for := ""

static func at(g: Dictionary, x: int, y: int) -> int:
	return ROCK if x < 0 or y < 0 or x >= g.w or y >= g.h else g.terrain[y * g.w + x]

static func center(g: Dictionary) -> Vector2i:
	return Vector2i(g.w / 2, g.h / 2)

static func generate(g: Dictionary) -> void:
	g.w = SIZE
	g.h = SIZE
	var c := SIZE / 2.0
	var n1 := _noise(g, 0.075)
	var n2 := _noise(g, 0.17)
	var wet := _noise(g, 0.065)
	var terrain := PackedByteArray()
	for y in SIZE:
		for x in SIZE:
			var d := Vector2(x - c, y - c).length()
			var edge := mini(mini(x, y), mini(SIZE - 1 - x, SIZE - 1 - y))
			var hill := n1.get_noise_2d(x, y) * 0.8 + n2.get_noise_2d(x, y) * 0.35 + (0.06 if y < c else -0.05)
			if edge < 3:
				hill += 0.45 - edge * 0.14
			var t := GRASS
			if hill > 0.29:
				t = ROCK
			elif wet.get_noise_2d(x, y) + n2.get_noise_2d(y, x) * 0.2 > (0.28 if y > c else 0.38):
				t = WATER
			terrain.append(GRASS if Vector2((x - c) / 1.15, y - c).length() < 11.5 + n2.get_noise_2d(x * 2, y * 2) * 3 else t)
	# A crag to the north and a pond to the south, so first rooms can already use them.
	var side := -1 if Rng.chance(g, 0.5) else 1
	_blob(terrain, c + Rng.i(g, -3, 3), c + 11.5, 3.2, WATER)
	_blob(terrain, c + side * Rng.i(g, 2, 6), c - 11, 2.8, ROCK)
	g.terrain = terrain
	_veins(g, c)
	_for = ""
	_scatter(g, c)

static func _noise(g: Dictionary, freq: float) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.fractal_octaves = 2
	n.seed = Rng.i(g, 0, 1000000)
	n.frequency = freq
	return n

static func _blob(t: PackedByteArray, cx: float, cy: float, r: float, kind: int) -> void:
	for y in SIZE:
		for x in SIZE:
			if Vector2((x - cx) / 1.4, y - cy).length() < r:
				t[y * SIZE + x] = kind

static func _veins(g: Dictionary, c: float) -> void:
	var pts: Array[Vector2] = []
	for k in 9:
		var a := Rng.between(g, 0, TAU)
		var p := Vector2(c + Rng.between(g, -4, 4), c + Rng.between(g, -4, 4))
		if k > 0:
			p = Vector2(Rng.between(g, 8, SIZE - 8), Rng.between(g, 8, SIZE - 8))
		for _i in 26:
			pts.append(p)
			a += Rng.between(g, -0.45, 0.45)
			p += Vector2.from_angle(a) * 0.9
	var vein := PackedFloat32Array()
	vein.resize(SIZE * SIZE)
	for p in pts:
		for y in range(maxi(0, int(p.y) - 6), mini(SIZE, int(p.y) + 8)):
			for x in range(maxi(0, int(p.x) - 6), mini(SIZE, int(p.x) + 8)):
				var i := y * SIZE + x
				vein[i] = maxf(vein[i], exp(-p.distance_squared_to(Vector2(x, y)) / 5.76))
	g.vein = vein

static func _scatter(g: Dictionary, c: float) -> void:
	var grove := _noise(g, 0.12)
	g.nodes = []
	var used := {}
	for y in SIZE:
		for x in SIZE:
			if not reachable(g, x, y) or Vector2(x - c, y - c).length() < 5:
				continue
			var d := Vector2(x - c, y - c).length()
			var r := Rng.f(g)
			var by_rock := at(g, x - 1, y) == ROCK or at(g, x + 1, y) == ROCK or at(g, x, y - 1) == ROCK
			var kind := ""
			if r < ((0.42 if grove.get_noise_2d(x, y) > 0.02 else 0.12) * clampf(d * 0.09 - 0.35, 0.12, 1)):
				kind = "tree"
			elif by_rock and r > 0.74:
				kind = "crystal" if r > 0.965 else "boulder"
			elif r > 0.985:
				kind = "boulder"
			if kind:
				_add_node(g, kind, x, y)
				used[Vector2i(x, y)] = true
	# Every valley starts with enough to build from.
	for want: Array in [["tree", 90], ["boulder", 45], ["crystal", 18]]:
		var have: int = g.nodes.filter(func(n: Dictionary) -> bool: return n.kind == want[0]).size()
		var tries := 0
		while have < want[1] and tries < 5000:
			tries += 1
			var p := Vector2i(Rng.i(g, 2, SIZE - 3), Rng.i(g, 2, SIZE - 3))
			if used.has(p) or not reachable(g, p.x, p.y) or Vector2(p.x - c, p.y - c).length() < 6:
				continue
			used[p] = true
			_add_node(g, want[0], p.x, p.y)
			have += 1

## Four old places, one in each quarter of the valley, within a walk of home.
static func wonders(g: Dictionary) -> void:
	g.wonders = []
	var c := Vector2(center(g))
	var turn := Rng.between(g, 0, TAU)
	for kind: String in Data.WONDERS:
		for i in 200:
			var p := Vector2i((c + Vector2.from_angle(turn + Rng.between(g, -0.6, 0.6)) * Rng.between(g, 12, minf(28, g.w / 2.0 - 4))).round())
			if not reachable(g, p.x, p.y) or not reachable(g, p.x, p.y + 1) or room_at(g, p) or not Sim.decor_at(g, p).is_empty() or g.walls.has(p): continue
			for n: Dictionary in g.nodes.duplicate():
				if absi(n.x - p.x) <= 1 and absi(n.y - p.y) <= 1: g.nodes.erase(n)
			g.wonders.append({"kind": kind, "x": p.x, "y": p.y})
			break
		turn += TAU / 4

static func wonder_at(g: Dictionary, p: Vector2i) -> Dictionary:
	for w: Dictionary in g.get("wonders", []):
		if w.x == p.x and w.y == p.y: return w
	return {}

static func _add_node(g: Dictionary, kind: String, x: int, y: int) -> void:
	g.nodes.append({"id": g.next_id, "kind": kind, "x": x, "y": y, "regrow": 0})
	g.next_id += 1

## Walkability depends only on terrain (rooms are open pavilions), so one grid serves the whole game.
static func _prepare(g: Dictionary) -> void:
	var key := "%d/%d" % [hash(g.terrain), g.get("edit_n", 0)]
	if _for == key:
		return
	_for = key
	_astar = AStarGrid2D.new()
	_astar.region = Rect2i(0, 0, g.w, g.h)
	_astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_astar.update()
	_reach = PackedByteArray()
	_reach.resize(g.w * g.h)
	for i: int in g.terrain.size():
		if g.terrain[i] != GRASS:
			_astar.set_point_solid(Vector2i(i % g.w, i / g.w))
	# Walls are costly rather than solid: people use the gate, but nobody can ever be sealed in.
	for p: Vector2i in g.get("walls", {}): _astar.set_point_weight_scale(p, 25)
	for p: Vector2i in g.get("floors", {}): _astar.set_point_weight_scale(p, 0.7)
	var queue: Array[Vector2i] = [center(g)]
	_reach[center(g).y * g.w + center(g).x] = 1
	var k := 0
	while k < queue.size():
		var p := queue[k]
		k += 1
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var q := p + d
			if at(g, q.x, q.y) == GRASS and _reach[q.y * g.w + q.x] == 0:
				_reach[q.y * g.w + q.x] = 1
				queue.append(q)

static func reachable(g: Dictionary, x: int, y: int) -> bool:
	_prepare(g)
	return x >= 0 and y >= 0 and x < g.w and y < g.h and _reach[y * g.w + x] == 1

static func path(g: Dictionary, a: Vector2, b: Vector2i) -> Array:
	_prepare(g)
	var from := Vector2i(a.round())
	if not reachable(g, from.x, from.y):
		from = center(g)
	var p := _astar.get_id_path(from, b)
	return Array(p.slice(1))

static func place_problem(g: Dictionary, type: String, x: int, y: int) -> String:
	var d: Dictionary = Data.ROOMS[type]
	if x < 0 or y < 0 or x + d.w > g.w or y + d.h > g.h:
		return "Outside the valley"
	for j in range(y, y + d.h):
		for i in range(x, x + d.w):
			var t := at(g, i, j)
			if t == WATER:
				return "Cannot build on water"
			if t == ROCK:
				return "Cannot build on rock"
			if not reachable(g, i, j):
				return "Nobody can walk here"
	var rect := Rect2i(x, y, d.w, d.h)
	for r: Dictionary in g.rooms:
		if rect.intersects(room_rect(r)):
			return "Overlaps the %s" % Data.ROOMS[r.type].name.to_lower()
	for o: Dictionary in g.get("decor", []):
		if rect.has_point(Vector2i(o.x, o.y)):
			return "Overlaps the %s" % Data.DECOR[o.kind].name.to_lower()
	for f: Dictionary in g.get("flags", []): if rect.has_point(Vector2i(f.x, f.y)): return "A formation flag stands here"
	if rect.has_point(g.get("post", Vector2i(-9, -9))): return "The mission board stands here"
	for w: Dictionary in g.get("wonders", []):
		if rect.has_point(Vector2i(w.x, w.y)): return "%s stands here" % Data.WONDERS[w.kind].name
	return ""

static func room_at(g: Dictionary, p: Vector2i) -> bool:
	return g.rooms.any(func(r: Dictionary) -> bool: return room_rect(r).has_point(p))

static func room_rect(r: Dictionary) -> Rect2i:
	var d: Dictionary = Data.ROOMS[r.type]
	return Rect2i(r.x, r.y, d.w, d.h)

static func pace(g: Dictionary, pos: Vector2) -> float:
	var p := Vector2i(pos.round())
	if g.walls.has(p): return 0.25
	return 1.35 if g.floors.has(p) else 1.0
