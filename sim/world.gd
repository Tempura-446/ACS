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
	var ci := SIZE / 2
	var n1 := _noise(g, 0.07)
	var n2 := _noise(g, 0.16)
	var wet := _noise(g, 0.06)
	var r_phase := Rng.between(g, 0.0, TAU)
	var river_phase := Rng.between(g, 0.0, TAU)
	var pass_w := c - 18.0 + Rng.between(g, -2.5, 2.5)
	var pass_e := c + 18.0 + Rng.between(g, -2.5, 2.5)
	var fx_w := ci - 20 + Rng.i(g, -2, 2)
	var fx_e := ci + 19 + Rng.i(g, -2, 2)
	var river_y := PackedFloat32Array()
	river_y.resize(SIZE)
	for x in SIZE:
		var yr := c + 12.6 + sin((x - c) * 0.085 + river_phase) * 3.4 + n1.get_noise_2d(x, c + 12.0) * 2.4
		var center_blend := clampf(1.0 - maxf(0.0, absf(x - c) - 9.0) / 6.0, 0.0, 1.0)
		river_y[x] = lerpf(yr, clampf(yr, c + 10.4, c + 15.2), center_blend)
	var terrain := PackedByteArray()
	terrain.resize(SIZE * SIZE)
	for y in SIZE:
		for x in SIZE:
			var edge := mini(mini(x, y), mini(SIZE - 1 - x, SIZE - 1 - y))
			var nv1 := n1.get_noise_2d(x, y)
			var nv2 := n2.get_noise_2d(x, y)
			var t := GRASS
			# Outer mountain bowl with a southern mountain-gate valley opening.
			var gate := y > c + 24.0 and absf(x - c) < 10.0 + nv2 * 3.0
			var rim_w := 4.8 + nv1 * 2.4 + nv2 * 1.0
			if not gate and float(edge) < rim_w:
				t = ROCK
			else:
				# Curved northern backing ridge band (背山) pierced by east/west alpine passes.
				var ridge_y := c - 15.2 + sin((x - c) * 0.085 + r_phase) * 2.2 + nv1 * 3.0
				var in_pass := absf(x - pass_w) < 3.0 or absf(x - pass_e) < 3.0
				if not in_pass and absf(x - c) < 34.0 and absf(y - ridge_y) < 2.7 + nv2 * 1.2:
					t = ROCK
				else:
					# Natural outer-flank crags and northern rocky outcrops.
					var hill := nv1 * 0.78 + nv2 * 0.34 + (0.10 if y < c - 18.0 else (-0.06 if y > c + 6.0 else 0.0))
					if hill > 0.34:
						t = ROCK
					elif y < c - 20.0 and absf(x - c) > 22.0 and wet.get_noise_2d(x, y) + nv2 * 0.2 > 0.34:
						t = WATER
			# Winding southern jade river (面水).
			var yr := river_y[x]
			var rw := 1.75 + (wet.get_noise_2d(x, y) + 1.0) * 0.35
			if absf(y - yr) <= rw and edge >= 3:
				t = WATER
			# Organic central sect plateau guaranteed buildable.
			if Vector2((x - c) / 13.5, (y - c) / 9.8).length() < 1.0 + nv2 * 0.14:
				t = GRASS
			terrain[y * SIZE + x] = t
	# Scenic southern lotus basin widening beside the central approach.
	var b_side := -1 if Rng.chance(g, 0.5) else 1
	var bx := clampi(ci + b_side * Rng.i(g, 7, 10), 10, SIZE - 11)
	_blob(terrain, float(bx), river_y[bx] + 0.6, 3.2, WATER)
	# Guaranteed northern backing crag outcrop within Feng Shui reach north of center.
	var r_side := -1 if Rng.chance(g, 0.5) else 1
	_blob(terrain, c + r_side * Rng.i(g, 1, 5), c - 12.2, 2.6, ROCK)
	# Guarantee no water directly north of center and keep central plateau altar clear.
	for y in range(ci - 7, ci + 7):
		for x in range(ci - 6, ci + 7):
			if terrain[y * SIZE + x] == WATER or (absi(x - ci) <= 4 and absi(y - ci) <= 4):
				terrain[y * SIZE + x] = GRASS
	# Carve 3 clean walkable ford/bridge crossings (central gate + east/west flanks).
	for ford: Array in [[ci - 1, ci + 1], [fx_w, fx_w + 1], [fx_e, fx_e + 1]]:
		for x in range(ford[0], ford[1] + 1):
			var cy := int(roundf(river_y[clampi(x, 0, SIZE - 1)]))
			for y in range(maxi(4, cy - 4), mini(SIZE - 5, cy + 5)):
				terrain[y * SIZE + x] = GRASS
	# Keep central southern mountain-gate approach clear down to southern foothills.
	for y in range(ci, mini(SIZE - 4, ci + 26)):
		for x in range(ci - 1, ci + 2):
			terrain[y * SIZE + x] = GRASS
	g.terrain = terrain
	_veins(g, c)
	_for = ""
	var wg := {"rng": (int(g.rng) ^ 0x51a7b3c9) & 0xffffffff}
	_scatter(g, wg, c)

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
		var a := 0.0
		var p := Vector2.ZERO
		var steps := 26
		if k < 2:
			# Primary dragon veins descend from the northern spine through the central plateau.
			p = Vector2(c + Rng.between(g, -6.0, 6.0), c - 15.0 + k * 2.0)
			a = PI * 0.5 + Rng.between(g, -0.25, 0.25)
			steps = 34
		else:
			a = Rng.between(g, 0, TAU)
			p = Vector2(Rng.between(g, 8, SIZE - 8), Rng.between(g, 8, SIZE - 8))
		for _i in steps:
			pts.append(p)
			if k < 2:
				a = clampf(a + Rng.between(g, -0.32, 0.32), PI * 0.25, PI * 0.75)
			else:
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

static func _scatter(g: Dictionary, wg: Dictionary, c: float) -> void:
	var grove := _noise(g, 0.12)
	var ci := int(c)
	g.nodes = []
	var used := {}
	for y in SIZE:
		for x in SIZE:
			if not reachable(g, x, y) or Vector2(x - c, y - c).length() < 6.0:
				continue
			if absi(x - ci) <= 1 and y >= ci + 2 and y <= ci + 24:
				continue
			# Leave river ford bridge decks clear of trees/boulders.
			var on_ford := (at(g, x - 1, y) == WATER or at(g, x - 2, y) == WATER) and (at(g, x + 1, y) == WATER or at(g, x + 2, y) == WATER)
			if on_ford:
				continue
			var d := Vector2(x - c, y - c).length()
			var r := Rng.f(wg)
			var by_rock := at(g, x - 1, y) == ROCK or at(g, x + 1, y) == ROCK or at(g, x, y - 1) == ROCK
			var gn := grove.get_noise_2d(x, y)
			var east_grove := x > ci + 8 and y > ci - 14
			var nw_crags := x < ci + 4 and y < ci - 4
			var south_meadow := y > ci + 16
			var tree_p := (0.46 if gn > -0.02 else 0.18) if east_grove else ((0.22 if gn > 0.06 else 0.06) if south_meadow else (0.38 if gn > 0.02 else 0.11))
			var kind := ""
			if r < tree_p * clampf(d * 0.085 - 0.35, 0.14, 1.0):
				kind = "tree"
			elif by_rock and r > (0.68 if nw_crags else 0.75):
				kind = "crystal" if r > (0.945 if nw_crags else 0.965) else "boulder"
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
			var p := Vector2i(Rng.i(wg, 2, SIZE - 3), Rng.i(wg, 2, SIZE - 3))
			if used.has(p) or not reachable(g, p.x, p.y) or Vector2(p.x - c, p.y - c).length() < 6.0:
				continue
			if absi(p.x - ci) <= 1 and p.y >= ci + 2 and p.y <= ci + 24:
				continue
			var on_ford := (at(g, p.x - 1, p.y) == WATER or at(g, p.x - 2, p.y) == WATER) and (at(g, p.x + 1, p.y) == WATER or at(g, p.x + 2, p.y) == WATER)
			if on_ford:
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
