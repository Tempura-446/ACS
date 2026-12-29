class_name Wide
## The land around the valley. The heart is made as it always was; this sets it into country four times as large, with
## four kinds of land, five peaks of our own to build on, and ways that lead there. It draws from a stream of its own, so the
## same seed still gives the same heart, and it takes in the valley of an older save without moving anything in it.

const SIZE := 192
const HEART := World.SIZE
const FAR := 40  ## nobody walks further than this for a log or a stone
const LANDS := {
	"terrace": ["The high terrace", "Bare rock and wide views. Crystals grow in its cracks."],
	"hills": ["The terraced hills", "Gentle slopes and streams: good ground for fields."],
	"forest": ["The old forest", "Trees that were here before anybody counted them."],
	"lake": ["The mirror lake", "Water at the front of whatever is built beside it."],
}
## English name, Chinese name.
const NAMES := [["Greenvine Peak", "青萝峰"], ["Fallen Cloud Peak", "落云峰"], ["Listening Pine Peak", "听松峰"], ["Moonreach Peak", "揽月峰"],
	["Hidden Edge Peak", "藏锋峰"], ["Redleaf Peak", "丹叶峰"], ["Crane Rest Peak", "栖鹤峰"], ["Plain Heart Peak", "素心峰"], ["Morning Bell Peak", "晨钟峰"], ["Snow Ear Peak", "雪耳峰"]]

static func on(g: Dictionary) -> bool: return g.has("heart") and g.w == SIZE

## The part of the map the sect began in.
static func home(g: Dictionary) -> Rect2i:
	return Rect2i(g.heart, Vector2i(HEART, HEART)) if on(g) else Rect2i(0, 0, g.w, g.h)

## Which of the four lands a place is in, or "" for the heart.
static func land(g: Dictionary, p: Vector2) -> String:
	if not on(g) or home(g).has_point(Vector2i(p)): return ""
	return _land(p - Vector2(World.center(g)), g.heart == Vector2i.ZERO)

static func _land(v: Vector2, corner: bool) -> String:
	# From the middle one looks all the way round; from the corner of an older valley only over a quarter of it.
	if corner: return ["terrace", "hills", "forest", "lake"][clampi(int((rad_to_deg(v.angle()) + 45) / 45), 0, 3)]
	if absf(v.x) > absf(v.y): return "hills" if v.x > 0 else "forest"
	return "lake" if v.y > 0 else "terrace"

static func peaks(g: Dictionary) -> Array: return g.get("peaks", []) if on(g) else []

static func peak_near(g: Dictionary, p: Vector2, far := 14.0) -> Dictionary:
	for k: Dictionary in peaks(g): if p.distance_to(Vector2(k.x, k.y)) <= far: return k
	return {}

## Sets the valley into the wider land: a new one in the middle, one that has been lived in at the corner, where every
## stone of it keeps its place.
static func grow(g: Dictionary, corner := false) -> void:
	if g.w != HEART or g.h != HEART: return
	var c := RandomNumberGenerator.new()
	c.seed = hash([g.seed, "wide"])
	var off := Vector2i.ZERO if corner else Vector2i.ONE * ((SIZE - HEART) / 2)
	var old: PackedByteArray = g.terrain
	var was: PackedFloat32Array = g.vein
	var mid := Vector2(off) + Vector2.ONE * (HEART / 2)
	var broad := _noise(c, 0.045)
	var fine := _noise(c, 0.15)
	var wet := _noise(c, 0.05)
	var brook := _noise(c, 0.018)
	# Nothing is changed near what has been built: its Feng Shui was chosen.
	var used := {}
	for r: Dictionary in g.rooms:
		var rect := World.room_rect(r).grow(5)
		for y in range(rect.position.y, rect.end.y): for x in range(rect.position.x, rect.end.x): used[Vector2i(x, y) + off] = true
	var t := PackedByteArray()
	var vein := PackedFloat32Array()
	t.resize(SIZE * SIZE)
	vein.resize(SIZE * SIZE)
	var heart := Rect2i(off, Vector2i(HEART, HEART))
	for y in SIZE:
		for x in SIZE:
			var i := y * SIZE + x
			if heart.has_point(Vector2i(x, y)):
				var j := (y - off.y) * HEART + x - off.x
				t[i] = old[j]
				vein[i] = was[j]
				# The hills that closed the valley in are broken open wherever there is land behind them now.
				if old[j] == World.ROCK and x > 3 and y > 3 and not used.has(Vector2i(x, y)) and _rim(x, y, heart) < 8 and broad.get_noise_2d(x, y) * 0.8 + fine.get_noise_2d(x, y) * 0.5 < 0.1 + _rim(x, y, heart) * 0.03: t[i] = World.GRASS
				continue
			var n := broad.get_noise_2d(x, y)
			var m := fine.get_noise_2d(x, y)
			var kind := World.GRASS
			var side := _land(Vector2(x, y) - mid, corner)
			match side:
				"terrace":
					if n * 0.7 + m * 0.4 > 0.2: kind = World.ROCK
				"hills":
					# Low walls of rock follow the slope, one above the other.
					if absf(fposmod((n + 1) * 5.0, 1.0) - 0.5) < 0.1 and m > 0.08: kind = World.ROCK
					elif absf(brook.get_noise_2d(x, y)) < 0.03 + m * 0.012: kind = World.WATER
				"forest":
					if n * 0.6 + m * 0.4 > 0.34: kind = World.ROCK
					elif wet.get_noise_2d(x, y) + m * 0.2 > 0.42: kind = World.WATER
				"lake":
					# The shore keeps some way from the valley, and wanders.
					var shore := maxf(maxf(heart.position.x - x, x - heart.end.x), maxf(heart.position.y - y, y - heart.end.y)) + n * 9
					if wet.get_noise_2d(x, y) * 0.8 + m * 0.12 > 0.05 + maxf(0, 9 - shore) * 0.04: kind = World.WATER
					elif n + m * 0.4 > 0.42: kind = World.ROCK
			if kind == World.GRASS and heart.grow(5).has_point(Vector2i(x, y)) and n * 0.8 + m * 0.5 > 0.16: kind = World.ROCK
			var edge := mini(mini(x, y), mini(SIZE - 1 - x, SIZE - 1 - y))
			if edge < 4.8 + n * 2.4 + m: kind = World.ROCK
			t[i] = kind
	_river(c, t, heart, used)
	g.peaks = _peaks(c, t, vein, mid, heart, corner)
	var ways := _ways(g, t, heart, mid, off, used)
	for k in 14: _ley(c, vein, Vector2(c.randf_range(10, SIZE - 10), c.randf_range(10, SIZE - 10)), c.randf_range(0, TAU), 26, heart)
	# Everything that already has a place in a new valley moves with it; there are only trees and stones yet.
	if off != Vector2i.ZERO:
		for n: Dictionary in g.nodes:
			n.x += off.x
			n.y += off.y
	g.w = SIZE
	g.h = SIZE
	g.heart = off
	g.terrain = t
	g.vein = vein
	g.edit_n = g.get("edit_n", 0) + 1
	World.forget()
	g.nodes = g.nodes.filter(func(n: Dictionary) -> bool: return World.reachable(g, n.x, n.y))  # the river took a few
	_scatter(g, c, heart, ways)

static func _noise(c: RandomNumberGenerator, freq: float) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.fractal_octaves = 2
	n.seed = c.randi_range(0, 1000000)
	n.frequency = freq
	return n

## How far a place in the heart is from the nearest of its borders that has land behind it.
static func _rim(x: int, y: int, heart: Rect2i) -> int:
	var out := 99
	if heart.position.x > 0: out = mini(out, mini(x - heart.position.x, y - heart.position.y))
	return mini(out, mini(heart.end.x - 1 - x, heart.end.y - 1 - y))

## The river does not end where the valley does.
static func _river(c: RandomNumberGenerator, t: PackedByteArray, heart: Rect2i, used: Dictionary) -> void:
	for dir: int in [-1, 1]:
		var from := heart.position.x + 7 if dir < 0 else heart.end.x - 8
		var ys := range(heart.position.y + HEART / 2, heart.end.y - 12).filter(func(y: int) -> bool: return t[y * SIZE + from] == World.WATER)
		if ys.is_empty() or ys.size() > 9: continue
		var y: float = ys[ys.size() / 2]
		var turn := 0.0
		var x := from
		while x > 1 and x < SIZE - 2:
			for dy in range(-1, 2):
				var p := Vector2i(x, clampi(int(y) + dy, 1, SIZE - 2))
				if not used.has(p): t[p.y * SIZE + p.x] = World.WATER
			x += dir
			turn = clampf(turn + c.randf_range(-0.12, 0.12), -0.5, 0.5)
			y = clampf(y + turn, 12, SIZE - 12)

## Five places with room for a house of their own: level ground, a crag behind, and a strong vein beneath.
static func _peaks(c: RandomNumberGenerator, t: PackedByteArray, vein: PackedFloat32Array, mid: Vector2, heart: Rect2i, corner: bool) -> Array:
	var out := []
	var names := NAMES.duplicate()
	var room := heart.grow(9)
	for gap: float in [44.0, 36.0, 28.0]:
		for _i in 500:
			if out.size() == 5: break
			var p := Vector2i(c.randi_range(17, SIZE - 18), c.randi_range(17, SIZE - 18))
			if room.has_point(p) or out.any(func(o: Dictionary) -> bool: return Vector2(o.x, o.y).distance_to(p) < gap): continue
			# While there is a choice, no land goes without one.
			var side := _land(Vector2(p) - mid, corner)
			if out.size() < 4 and out.any(func(o: Dictionary) -> bool: return o.land == side): continue
			var name: Array = names.pop_at(c.randi_range(0, names.size() - 1))
			out.append({"id": out.size(), "x": p.x, "y": p.y, "name": name[0], "han": name[1], "land": side})
	for o: Dictionary in out:
		for y in range(o.y - 13, o.y + 12):
			for x in range(o.x - 14, o.x + 15):
				if x < 3 or y < 3 or x >= SIZE - 3 or y >= SIZE - 3: continue
				var v := Vector2((x - o.x) / 10.5, (y - o.y) / 8.0)
				if v.length() < 1: t[y * SIZE + x] = World.GRASS
				elif v.length() < 1.38 and v.y < -0.45: t[y * SIZE + x] = World.ROCK
		_ley(c, vein, Vector2(o.x - 11, o.y - 4), 0.15, 26, Rect2i())
		_ley(c, vein, Vector2(o.x + c.randi_range(-4, 4), o.y - 9), PI / 2, 20, Rect2i())
	return out

static func _ley(c: RandomNumberGenerator, vein: PackedFloat32Array, p: Vector2, a: float, n: int, but: Rect2i) -> void:
	for _k in n:
		for y in range(maxi(0, int(p.y) - 5), mini(SIZE, int(p.y) + 7)):
			for x in range(maxi(0, int(p.x) - 5), mini(SIZE, int(p.x) + 7)):
				if but.has_point(Vector2i(x, y)): continue
				vein[y * SIZE + x] = maxf(vein[y * SIZE + x], exp(-p.distance_squared_to(Vector2(x, y)) / 5.76))
		p += Vector2.from_angle(a) * 0.9
		a += c.randf_range(-0.3, 0.3)

## Ways from the heart to every peak, and south to the wide world. They follow what is open, and cut through what is not.
static func _ways(g: Dictionary, t: PackedByteArray, heart: Rect2i, mid: Vector2, off: Vector2i, used: Dictionary) -> Dictionary:
	var a := AStarGrid2D.new()
	a.region = Rect2i(0, 0, SIZE, SIZE)
	a.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	a.update()
	for i in t.size():
		if t[i] == World.ROCK: a.set_point_weight_scale(Vector2i(i % SIZE, i / SIZE), 7)
		elif t[i] == World.WATER: a.set_point_weight_scale(Vector2i(i % SIZE, i / SIZE), 16)
	var kept := {}
	for p: Vector2i in used:
		if not a.is_in_boundsv(p) or t[p.y * SIZE + p.x] == World.GRASS: continue
		kept[p] = true
		a.set_point_weight_scale(p, 90)
	for k: String in ["flags", "decor"]: for o: Dictionary in g.get(k, []): kept[Vector2i(o.x, o.y) + off] = true
	var out := {}
	var goals := g.peaks.map(func(o: Dictionary) -> Vector2i: return Vector2i(o.x, o.y)) as Array
	goals.append(Vector2i(int(mid.x), SIZE - 3))
	# No large piece of land is left where nobody can get to.
	goals.append_array(_lost(t, Vector2i(mid), goals))
	for to: Vector2i in goals:
		for p: Vector2i in a.get_id_path(Vector2i(mid), to):
			a.set_point_weight_scale(p, 0.6)  # later ways join the ones before them
			for d: Vector2i in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ONE]:
				var q: Vector2i = p + d
				if q.x >= SIZE - 2 or q.y >= SIZE - 1 or kept.has(q): continue
				t[q.y * SIZE + q.x] = World.GRASS
				if not heart.has_point(q): out[q] = true
	return out

## One place in every large piece of open land that is cut off from the heart, the largest first.
static func _lost(t: PackedByteArray, mid: Vector2i, but: Array) -> Array:
	var seen := PackedByteArray()
	seen.resize(t.size())
	var found := []
	for from: int in [mid.y * SIZE + mid.x] + range(t.size()):
		if t[from] != World.GRASS or seen[from]: continue
		var all := PackedInt32Array([from])
		seen[from] = 1
		var k := 0
		while k < all.size():
			var i := all[k]
			k += 1
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var x := i % SIZE + d.x
				var y := i / SIZE + d.y
				if x < 0 or y < 0 or x >= SIZE or y >= SIZE: continue
				var j := y * SIZE + x
				if t[j] == World.GRASS and seen[j] == 0:
					seen[j] = 1
					all.append(j)
		if found.is_empty() or k > 90: found.append([k, Vector2i(all[k / 2] % SIZE, all[k / 2] / SIZE)])
	found.pop_front()
	found.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	return found.slice(0, 14).map(func(f: Array) -> Vector2i: return f[1]).filter(func(p: Vector2i) -> bool: return p not in but)

## Trees and stones of the outer lands. Their numbers start far above everybody else's, so nobody else's change.
static func _scatter(g: Dictionary, c: RandomNumberGenerator, heart: Rect2i, ways: Dictionary) -> void:
	var grove := _noise(c, 0.09)
	var id := 10_000_000
	var open := {}
	for n: Dictionary in g.nodes: open[Vector2i(n.x, n.y)] = true
	for r: Dictionary in g.rooms:
		var rect := World.room_rect(r).grow(1)
		for y in range(rect.position.y, rect.end.y): for x in range(rect.position.x, rect.end.x): open[Vector2i(x, y)] = true
	for p: Vector2i in g.floors.keys() + g.walls.keys(): open[p] = true
	for k: String in ["flags", "decor", "wonders"]: for o: Dictionary in g.get(k, []): open[Vector2i(o.x, o.y)] = true
	if g.has("post"): open[g.post] = true
	for y in range(2, SIZE - 2):
		for x in range(2, SIZE - 2):
			var p := Vector2i(x, y)
			if ways.has(p) or heart.has_point(p) and (_rim(x, y, heart) > 6 or open.has(p)) or not World.reachable(g, x, y): continue
			var r := c.randf()
			if peaks_floor(g, p) and r > 0.03: continue
			var by_rock := World.at(g, x - 1, y) == World.ROCK or World.at(g, x + 1, y) == World.ROCK or World.at(g, x, y - 1) == World.ROCK
			var kind := ""
			var side := _land(Vector2(p - World.center(g)), g.heart == Vector2i.ZERO)
			var wood: float = {"terrace": 0.07, "hills": 0.1, "forest": 0.34, "lake": 0.13}[side]
			if r < wood * lerpf(0.12, 1.9, smoothstep(-0.05, 0.2, grove.get_noise_2d(x, y))): kind = "tree"
			elif by_rock and r > (0.66 if side == "terrace" else 0.8): kind = "crystal" if r > (0.93 if side == "terrace" else 0.97) else "boulder"
			elif r > 0.992: kind = "boulder"
			if kind:
				g.nodes.append({"id": id, "kind": kind, "x": x, "y": y, "regrow": 0})
				id += 1

static func peaks_floor(g: Dictionary, p: Vector2i) -> bool:
	for o: Dictionary in g.peaks: if Vector2((p.x - o.x) / 10.5, (p.y - o.y) / 8.0).length() < 0.95: return true
	return false
