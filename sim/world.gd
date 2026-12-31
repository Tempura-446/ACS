class_name World
## Valley generation, walkability and paths.

const GRASS := 0
const WATER := 1
const ROCK := 2
const SIZE := 96

static var _astar: AStarGrid2D
static var _reach: PackedByteArray
static var _for := -1
static var _land := PackedByteArray()  ## the very ground the grid was made for

static func at(g: Dictionary, x: int, y: int) -> int:
	return ROCK if x < 0 or y < 0 or x >= g.w or y >= g.h else g.terrain[y * g.w + x]

static func center(g: Dictionary) -> Vector2i:
	return (g.heart + Vector2i(SIZE / 2, SIZE / 2)) if Wide.on(g) else Vector2i(g.w / 2, g.h / 2)

## A mountain behind and water in front 背山面水, after a design by Gemini: a ridge to the north with two passes, a level
## shelf to build on, a river to the south with three fords, and a gap in the outer hills where the road comes in.
static func generate(g: Dictionary) -> void:
	g.w = SIZE
	g.h = SIZE
	g.shape = 2  ## saves without it have the older, scattered valley
	var c := SIZE / 2
	var broad := _noise(g, 0.07)
	var fine := _noise(g, 0.16)
	var wet := _noise(g, 0.06)
	var bend := Rng.between(g, 0, TAU)
	var flow := Rng.between(g, 0, TAU)
	var passes := [c - 17 + Rng.i(g, -2, 2), c + 17 + Rng.i(g, -2, 2)]
	var fords := [c, c - 20 + Rng.i(g, -2, 2), c + 20 + Rng.i(g, -2, 2)]
	var bank := PackedFloat32Array()
	for x in SIZE:
		var y := c + 12.6 + sin((x - c) * 0.085 + flow) * 3.4 + broad.get_noise_2d(x, c + 12) * 2.4
		# Before the shelf it neither floods the building land nor wanders out of sight.
		bank.append(lerpf(y, clampf(y, c + 11.4, c + 14.5), clampf((15 - absf(x - c)) / 6.0, 0, 1)))
	var t := PackedByteArray()
	for y in SIZE:
		for x in SIZE:
			var n := broad.get_noise_2d(x, y)
			var m := fine.get_noise_2d(x, y)
			var edge := mini(mini(x, y), mini(SIZE - 1 - x, SIZE - 1 - y))
			var road := y > c + 24 and absf(x - c) < 10 + m * 3
			var ridge := c - 15.2 + sin((x - c) * 0.085 + bend) * 2.2 + n * 3
			var kind := GRASS
			if edge < 4.8 + n * 2.4 + m and not road: kind = ROCK
			elif absi(x - c) < 34 and absf(y - ridge) < 2.7 + m * 1.2 and passes.all(func(p: int) -> bool: return absi(x - p) > 2): kind = ROCK
			elif n * 0.78 + m * 0.34 + (0.1 if y < c - 18 else (-0.06 if y > c + 6 else 0.0)) > 0.34: kind = ROCK
			elif y < c - 20 and absi(x - c) > 22 and wet.get_noise_2d(x, y) + m * 0.2 > 0.34: kind = WATER
			if absf(y - bank[x]) <= 1.75 + (wet.get_noise_2d(x, y) + 1) * 0.35 and edge >= 3: kind = WATER
			if Vector2((x - c) / 14.0, (y - c) / 10.2).length() < 1 + m * 0.1: kind = GRASS
			t.append(kind)
	# A lotus pool where the river slows, and a crag close behind the shelf, so first rooms can already use them.
	var pool := c + (-1 if Rng.chance(g, 0.5) else 1) * Rng.i(g, 5, 9)
	_blob(t, pool, bank[pool] + 0.4, 2.8, WATER)
	_blob(t, c + (-1 if Rng.chance(g, 0.5) else 1) * Rng.i(g, 2, 6), c - 11.6, 2.6, ROCK)
	_lake(g, t, c)
	for x: int in fords:
		if g.lake and signi(x - c) == g.lake.side: continue
		for dx in ([-1, 0, 1] if x == c else [0, 1]):
			for y in range(int(bank[x]) - 5, mini(SIZE - 5, int(bank[x]) + 6)): t[y * SIZE + x + dx] = GRASS
	for y in range(c, SIZE - 3): for x in [c - 1, c, c + 1]: t[y * SIZE + x] = GRASS
	for x: int in passes:
		for dx in [-1, 0, 1]: for y in range(c - 22, c - 7): t[y * SIZE + x + dx] = GRASS
	g.terrain = t
	_veins(g, c)
	forget()
	_scatter(g, c)
	Wide.grow(g)
	Slope.lay_out(g)
	if g.lake:
		# Nothing takes root on a bridge, and the island belongs to the one tree that is there.
		g.nodes = g.nodes.filter(func(n: Dictionary) -> bool: return not g.lake.deck.has(Vector2i(n.x, n.y) - g.heart) and (Vector2(n.x - g.lake.x - g.heart.x, n.y - g.lake.y - g.heart.y).length() > 6 or not _wet(g, n.x, n.y)))
		g.merge({"lake": g.lake.merged({"x": g.lake.x + g.heart.x, "y": g.lake.y + g.heart.y, "deck": g.lake.deck.map(func(p: Vector2i) -> Vector2i: return p + g.heart)}, true)}, true)

## Is there water on two sides that face each other?
static func _wet(g: Dictionary, x: int, y: int) -> bool:
	for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, -1)]:
		var on := 0
		for s: int in [-1, 1]:
			for k in range(1, 5): if at(g, x + d.x * s * k, y + d.y * s * k) == WATER:
				on += 1
				break
		if on == 2: return true
	return false

## Not every sect looks out over a lake. This one may: beside the way south, where the river has filled a hollow, with an
## island in it and a crooked bridge 九曲桥 out to the island.
static func _lake(g: Dictionary, t: PackedByteArray, c: int) -> void:
	g.lake = {}
	var luck := RandomNumberGenerator.new()
	luck.seed = hash([int(g.seed), "lake"])
	if luck.randf() > 0.45: return
	var side := -1 if luck.randf() < 0.5 else 1
	var at_ := Vector2(c + side * luck.randi_range(21, 23), c + 22)
	var big := Vector2(luck.randf_range(11.5, 13.5), luck.randf_range(8.2, 9.6))
	var shore := FastNoiseLite.new()
	shore.seed = luck.randi() % 100000
	shore.frequency = 0.11
	for y in range(int(at_.y) - 13, int(at_.y) + 14):
		for x in range(int(at_.x) - 18, int(at_.x) + 19):
			if x < 4 or x > SIZE - 5 or y > SIZE - 5 or absi(x - c) < 5: continue
			var far := ((Vector2(x, y) - at_) / big).length() + shore.get_noise_2d(x, y) * 0.35
			if far < 1: t[y * SIZE + x] = WATER
			elif far < 1.22 and t[y * SIZE + x] == ROCK: t[y * SIZE + x] = GRASS
	for y in range(int(at_.y) - 4, int(at_.y) + 5): for x in range(int(at_.x) - 4, int(at_.x) + 5):
		if ((Vector2(x, y) - at_) / Vector2(3.4, 3.0)).length() < 1: t[y * SIZE + x] = GRASS
	# The bridge turns at every few steps: nothing evil can walk round a corner. It goes on to the far shore.
	var deck := []
	for way: int in [-1, 1]:
		var p := Vector2i(at_) + Vector2i(0, 3 * way)
		var turn := 1 if luck.randf() < 0.5 else -1
		var n := 0
		while p.y > c + 8 and p.y < SIZE - 5 and (t[p.y * SIZE + p.x] == WATER or n < 2):
			if t[p.y * SIZE + p.x] == WATER: deck.append(p)
			n += 1
			if n % 3 == 0:
				for k in 2:
					p.x += turn
					deck.append(p)
				turn = -turn
			p.y += way
	for p: Vector2i in deck: t[p.y * SIZE + p.x] = GRASS
	var name: Array = Giants.LAKES[luck.randi() % Giants.LAKES.size()]
	g.lake = {"x": int(at_.x), "y": int(at_.y), "name": name[0], "han": name[1], "side": side, "deck": deck}

## The ground has changed under us.
static func forget() -> void: _for = -1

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
		# The dragon comes down from the ridge: two ley lines run from it across the shelf.
		var home := k < 2
		var a := Rng.between(g, 0, TAU)
		var p := Vector2(Rng.between(g, 8, SIZE - 8), Rng.between(g, 8, SIZE - 8))
		if home:
			a = PI / 2
			p = Vector2(c + (k * 2 - 1) * Rng.between(g, 1, 8), c - 15)
		for _i in 32 if home else 26:
			pts.append(p)
			a += Rng.between(g, -0.45, 0.45)
			if home: a = clampf(a, PI * 0.2, PI * 0.8)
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
			if not reachable(g, x, y) or Vector2(x - c, y - c).length() < 5 or _way(g, x, y, int(c)):
				continue
			var d := Vector2(x - c, y - c).length()
			var r := Rng.f(g)
			var by_rock := at(g, x - 1, y) == ROCK or at(g, x + 1, y) == ROCK or at(g, x, y - 1) == ROCK
			var kind := ""
			# Woods stand together, and between them the land lies open.
			if r < lerpf(0.035, 0.5, smoothstep(-0.02, 0.2, grove.get_noise_2d(x, y))) * clampf(d * 0.09 - 0.35, 0.12, 1):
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
			if used.has(p) or not reachable(g, p.x, p.y) or Vector2(p.x - c, p.y - c).length() < 6 or _way(g, p.x, p.y, int(c)):
				continue
			used[p] = true
			_add_node(g, want[0], p.x, p.y)
			have += 1

## Ground that stays open: the road from the south, and the fords.
static func _way(g: Dictionary, x: int, y: int, c: int) -> bool:
	if absi(x - c) <= 1 and y > c: return true
	return (at(g, x - 1, y) == WATER or at(g, x - 2, y) == WATER) and (at(g, x + 1, y) == WATER or at(g, x + 2, y) == WATER)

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
	return Giants.at(g, p)

## What somebody calls the place they are walking to.
static func called(kind: String) -> String: return Giants.LIST[kind.trim_prefix("tree_")].name if kind.begins_with("tree_") else Data.WONDERS[kind].name

static func _add_node(g: Dictionary, kind: String, x: int, y: int) -> void:
	g.nodes.append({"id": g.next_id, "kind": kind, "x": x, "y": y, "regrow": 0})
	g.next_id += 1

## Walkability depends only on terrain (rooms are open pavilions), so one grid serves the whole game.
## The land as a walker finds it.
static func ground(g: Dictionary) -> AStarGrid2D:
	var out := _bare(g)
	var heavy := _weigh(g)
	for p: Vector2i in heavy: out.set_point_weight_scale(p, heavy[p])
	return out

static func _bare(g: Dictionary) -> AStarGrid2D:
	var out := AStarGrid2D.new()
	out.region = Rect2i(0, 0, g.w, g.h)
	out.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	out.update()
	for i: int in g.terrain.size():
		if g.terrain[i] != GRASS:
			out.set_point_solid(Vector2i(i % g.w, i / g.w))
	return out

## What makes a step easy or hard: {tile: how hard}.
static func _weigh(g: Dictionary) -> Dictionary:
	var heavy := {}
	# Walls are costly rather than solid: people use the gate, but nobody can ever be sealed in.
	for p: Vector2i in Roads.of(g).get("trail", {}): heavy[p] = 1.0 / Roads.PACE.trail
	for p: Vector2i in g.get("floors", {}): heavy[p] = 1.0 / Roads.PACE.get(g.floors[p], Roads.PAVED)
	if g.get("high", PackedByteArray()):
		for p: Vector2i in g.stairs: heavy[p] = Slope.STEP
		for p: Vector2i in Slope.edges(g): heavy[p] = Slope.CLIMB
	for r: Dictionary in g.get("rooms", []):
		var s := Marvels.heart(r)
		for y in range(s.position.y, s.end.y): for x in range(s.position.x, s.end.x): heavy[Vector2i(x, y)] = 25.0
	for p: Vector2i in g.get("walls", {}): heavy[p] = 25.0
	for p: Vector2i in Below.ground(g): heavy[p] = 25.0
	return heavy

static var _shape := 0  ## the ground the grid was made for
static var _heavy := {}  ## tiles that are not like plain grass, and how hard they are

static func _prepare(g: Dictionary) -> void:
	if _for == g.get("edit_n", 0) and is_same(_land, g.terrain): return
	_for = g.get("edit_n", 0)
	_land = g.terrain
	# As long as the ground itself is the same, only what stands on it is weighed anew.
	var shape := hash([g.w, g.h, g.terrain])
	if _astar == null or shape != _shape:
		_shape = shape
		_astar = _bare(g)
		_reach = PackedByteArray()
		_heavy = {}
	# Only where something is different from before does the grid have to be told.
	var heavy := _weigh(g)
	for p: Vector2i in _heavy: if not heavy.has(p): _astar.set_point_weight_scale(p, 1.0)
	for p: Vector2i in heavy: if _heavy.get(p, 1.0) != heavy[p]: _astar.set_point_weight_scale(p, heavy[p])
	_heavy = heavy
	# On the mountains of others the middle can be a lake or a cliff. The road up lies south of it.
	var from := center(g)
	while at(g, from.x, from.y) != GRASS and from.y < g.h - 1: from.y += 1
	if _reach and _reach[from.y * g.w + from.x] == 1: return
	_reach = PackedByteArray()
	_reach.resize(g.w * g.h)
	var queue: Array[Vector2i] = [from]
	_reach[from.y * g.w + from.x] = 1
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
	b = b.clamp(Vector2i.ZERO, Vector2i(g.w - 1, g.h - 1))
	var p := _astar.get_id_path(from, b)
	return Array(p.slice(1))

## `but` is a room that is about to move away, so it is not in its own way.
static func place_problem(g: Dictionary, type: String, x: int, y: int, but := -1) -> String:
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
		if r.id != but and rect.intersects(room_rect(r)):
			return "Overlaps the %s" % Data.ROOMS[r.type].name.to_lower()
	for o: Dictionary in g.get("decor", []):
		if rect.has_point(Vector2i(o.x, o.y)):
			return "Overlaps the %s" % Data.DECOR[o.kind].name.to_lower()
	for f: Dictionary in g.get("flags", []): if rect.has_point(Vector2i(f.x, f.y)): return "A formation flag stands here"
	for f: Dictionary in g.get("aegis", {}).get("pillars", []): if rect.has_point(Vector2i(f.x, f.y)): return "A formation pillar stands here"
	if Roads.gate_rect(g).intersects(rect): return "The mountain gate stands here"
	if rect.has_point(g.get("post", Vector2i(-9, -9))): return "The mission board stands here"
	for w: Dictionary in g.get("wonders", []):
		if rect.has_point(Vector2i(w.x, w.y)): return "%s stands here" % Data.WONDERS[w.kind].name
	var them := Below.in_way(g, rect)
	if them: return them
	var tree := Giants.in_way(g, rect)
	if tree: return tree
	return Slope.problem(g, rect)

static func room_at(g: Dictionary, p: Vector2i) -> bool:
	for r: Dictionary in g.rooms:
		if p.x < r.x or p.y < r.y: continue
		var d: Dictionary = Data.ROOMS[r.type]
		if p.x < r.x + d.w and p.y < r.y + d.h: return true
	return false

static func room_rect(r: Dictionary) -> Rect2i:
	var d: Dictionary = Data.ROOMS[r.type]
	return Rect2i(r.x, r.y, d.w, d.h)

static func pace(g: Dictionary, pos: Vector2) -> float:
	var p := Vector2i(pos.round())
	if g.walls.has(p): return 0.25
	if g.get("high", PackedByteArray()):
		if g.stairs.has(p): return 1.0 / Slope.STEP
		if Slope.edge(g, p): return 0.25
	return Roads.pace(g, p)
