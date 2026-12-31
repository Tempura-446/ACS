class_name BelowDraw
## The houses of the town at our feet, two steps wide and two deep. A picture art/pictures/town/<kind>.png (hut0, hut1, hut2, house0 …,
## court0 …, great0 …, ash, frame, well, clinic, school, watch, temple; 352 x 344, the middle of the ground at 176, 232) takes the
## place of a drawing as soon as there is one.

const SIZE := Vector2i(176, 172)
const FOOT := Vector2(88, 116)  ## where the middle of the ground lies
const KIND := ["hut", "house", "court", "great"]
const W := 64.0
const STRAW := Color("b89a5a")
const TILE := Color("56616a")
const MUD := Color("cbb287")
const LIME := Color("ddd3bd")
const WOOD := Color("7a5432")

static func kind(x: Dictionary, now: int) -> String:
	if x.ash: return "ash"
	if now < x.until and (x.tier == 0 or x.k != "home"): return "frame"
	return x.k if x.k != "home" else "%s%d" % [KIND[x.tier], int(x.id) % 3]

static func draw(ci: CanvasItem, k: String) -> void:
	var tex := Pictures.find("town/" + k, SIZE * 2)
	if not tex: tex = Studio.me.paint_smooth("town/" + k, SIZE * 2, (FOOT - Vector2(0, W / 2)) * 2, 2.0, func(c: CanvasItem) -> void: _paint(c, k))
	ci.draw_texture_rect(tex, Rect2(-FOOT, Vector2(SIZE)), false)

## Nought is the far corner of the ground; x runs down to the right, y down to the left. The door looks along y.
static func _paint(c: CanvasItem, k: String) -> void:
	var i := int(k[-1]) if k[-1].is_valid_int() else 0
	match k.rstrip("012"):
		"ash": _ash(c)
		"frame": _frame(c)
		"hut": _hut(c, i)
		"house": _house(c, i)
		"court": _court(c, i)
		"great": _great(c, i)
		"well": _well(c)
		"clinic": _clinic(c)
		"school": _school(c)
		"watch": _watch(c)
		"temple": _temple(c)

# --- parts ---

static func _south(c: CanvasItem, y: float, x0: float, x1: float, z0: float, z1: float, col: Color, line := true) -> void:
	House.quad(c, House.p3(x0, y, z0), House.p3(x1, y, z0), House.p3(x1, y, z1), House.p3(x0, y, z1), col, line)

static func _east(c: CanvasItem, x: float, y0: float, y1: float, z0: float, z1: float, col: Color, line := true) -> void:
	House.quad(c, House.p3(x, y1, z0), House.p3(x, y0, z0), House.p3(x, y0, z1), House.p3(x, y1, z1), col, line)

## Four walls with posts, a door and windows. `door` is how far along the front, or -1.
static func _walls(c: CanvasItem, x: float, y: float, w: float, d: float, z: float, h: float, col: Color, door := -1.0, windows: Array = [], side: Array = []) -> void:
	House.box(c, x, y, z, w, d, h, col)
	# The foot of a wall is always a little wet.
	_south(c, y + d, x, x + w, z, z + 4, col.darkened(0.28), false)
	_east(c, x + w, y, y + d, z, z + 4, col.darkened(0.48), false)
	for a: float in windows:
		_south(c, y + d, x + a - 5, x + a + 5, z + 10, z + 20, WOOD.darkened(0.3))
		_south(c, y + d, x + a - 3.8, x + a + 3.8, z + 11.2, z + 18.8, Color("efdca8"), false)
		for k: float in [-1.4, 1.4]: c.draw_line(House.p3(x + a + k, y + d, z + 11), House.p3(x + a + k, y + d, z + 19), WOOD.darkened(0.2), 0.8)
	for a: float in side:
		_east(c, x + w, y + a - 4.5, y + a + 4.5, z + 10, z + 20, WOOD.darkened(0.5))
		_east(c, x + w, y + a - 3.4, y + a + 3.4, z + 11.2, z + 18.8, Color("b9a67c"), false)
	if door >= 0:
		_south(c, y + d, x + door - 6.5, x + door + 6.5, z, z + 21, WOOD.darkened(0.45))
		_south(c, y + d, x + door - 5, x + door - 0.4, z + 0.6, z + 19.4, WOOD.lightened(0.08), false)
		_south(c, y + d, x + door + 0.4, x + door + 5, z + 0.6, z + 19.4, WOOD, false)
	for a: float in [x, x + w]: House.rod(c, Vector3(a, y + d, z), Vector3(a, y + d, z + h), WOOD.darkened(0.1), 1.8)
	House.rod(c, Vector3(x + w, y, z), Vector3(x + w, y, z + h), WOOD.darkened(0.35), 1.8)
	# What the eaves throw on it.
	_south(c, y + d, x, x + w, z + h - 5, z + h, Color(0.1, 0.06, 0.04, 0.3), false)
	_east(c, x + w, y, y + d, z + h - 5, z + h, Color(0.1, 0.06, 0.04, 0.3), false)

## Straw, laid in three thick rows, the edges ragged.
static func _thatch(c: CanvasItem, x: float, y: float, w: float, d: float, z: float, rise: float, col: Color, seed_ := 0) -> void:
	var o := 5.0
	var a := House.p3(x - o, y + d + o, z - 2)
	var b := House.p3(x + w + o, y + d + o, z - 2)
	var e := House.p3(x + w + o, y - o, z - 2)
	var ra := House.p3(x + w * 0.22, y + d / 2, z + rise)
	var rb := House.p3(x + w * 0.78, y + d / 2, z + rise)
	var back := House.p3(x - o, y - o, z - 2)
	c.draw_colored_polygon(PackedVector2Array([a, back, ra]), col.darkened(0.25))
	for face: Array in [[a, b, ra, rb, col], [b, e, rb, rb, col.darkened(0.3)]]:
		for row in 3:
			var v0 := row / 3.0
			var v1 := minf(1.0, v0 + 0.42)
			var p: Vector2 = face[0].lerp(face[2], v0)
			var q: Vector2 = face[1].lerp(face[3], v0)
			var p2: Vector2 = face[0].lerp(face[2], v1)
			var q2: Vector2 = face[1].lerp(face[3], v1)
			var pts := PackedVector2Array([p2])
			var n := 12
			for k in n + 1: pts.append(p.lerp(q, k / float(n)) + Vector2(0, 2.0 + float(absi(hash([seed_, row, k])) % 3)))
			if q2.distance_to(p2) > 0.5: pts.append(q2)
			var shade := PackedVector2Array()
			for m in pts: shade.append(m + Vector2(0, 1.6))
			c.draw_colored_polygon(shade, House.O)
			c.draw_colored_polygon(pts, (face[4] as Color).darkened(0.16 - row * 0.08))
			for k in 17:
				var t := (k + 0.5) / 17.0
				var s: Vector2 = p.lerp(q, t) + Vector2(0, 2)
				var u: Vector2 = p2.lerp(q2, t)
				c.draw_line(s, s.lerp(u, 0.75), (face[4] as Color).darkened(0.3) if k % 2 else (face[4] as Color).lightened(0.16), 0.8)
	c.draw_line(ra, rb, House.O, 6)
	c.draw_line(ra, rb, col.darkened(0.18), 4.4)
	for k in 4:
		var m := ra.lerp(rb, (k + 0.5) / 4.0)
		c.draw_line(m + Vector2(-3, -3), m + Vector2(3, 3), WOOD, 1.4)
		c.draw_line(m + Vector2(3, -3), m + Vector2(-3, 3), WOOD, 1.4)

## A plain roof whose ridge runs along y, for a wing of a house.
static func _gable(c: CanvasItem, x: float, y: float, w: float, d: float, z: float, rise: float, col: Color) -> void:
	var o := 3.0
	var m := x + w / 2
	c.draw_colored_polygon(PackedVector2Array([House.p3(x - o, y + d, z - 1), House.p3(x + w + o, y + d, z - 1), House.p3(m, y + d, z + rise)]), LIME.darkened(0.1))
	House.quad(c, House.p3(x - o, y + d + o, z - 1), House.p3(m, y + d + o, z + rise), House.p3(m, y - o, z + rise), House.p3(x - o, y - o, z - 1), col.darkened(0.1))
	House.quad(c, House.p3(x + w + o, y + d + o, z - 1), House.p3(x + w + o, y - o, z - 1), House.p3(m, y - o, z + rise), House.p3(m, y + d + o, z + rise), col.darkened(0.28))
	for k in 7:
		var b := lerpf(y - o, y + d + o, (k + 0.5) / 7.0)
		c.draw_line(House.p3(x + w + o, b, z - 1), House.p3(m, b, z + rise), col.darkened(0.55), 1)
		c.draw_line(House.p3(x - o, b, z - 1), House.p3(m, b, z + rise), col.darkened(0.45), 1)
	House.rod(c, Vector3(m, y + d + o, z + rise), Vector3(m, y - o, z + rise), col.lightened(0.12), 2.6)

static func _yard(c: CanvasItem, col := Color("a89368")) -> void:
	c.draw_colored_polygon(PackedVector2Array([House.p3(1, 1), House.p3(W - 1, 1), House.p3(W - 1, W - 1), House.p3(1, W - 1)]), Color(col, 0.55))

static func _fence(c: CanvasItem, a: Vector2, b: Vector2) -> void:
	var n := maxi(2, roundi(a.distance_to(b) / 5.0))
	for z: float in [4.0, 8.0]: c.draw_line(House.p3(a.x, a.y, z), House.p3(b.x, b.y, z), WOOD.lightened(0.15), 1.2)
	for k in n + 1:
		var p := a.lerp(b, k / float(n))
		House.rod(c, Vector3(p.x, p.y, 0), Vector3(p.x, p.y, 10 + (k * 7) % 3), WOOD.lightened(0.2), 1.2)

static func _jar(c: CanvasItem, x: float, y: float, col := Color("7c4a30"), r := 4.0) -> void:
	var p := House.p3(x, y)
	c.draw_set_transform(p + Vector2(0, -r * 0.8), 0, Vector2(1, 1.1))
	c.draw_circle(Vector2.ZERO, r + 0.8, House.O)
	c.draw_circle(Vector2.ZERO, r, col)
	c.draw_circle(Vector2(-r * 0.35, -r * 0.3), r * 0.35, col.lightened(0.3))
	c.draw_set_transform(Vector2.ZERO)
	c.draw_line(p + Vector2(-r * 0.6, -r * 1.8), p + Vector2(r * 0.6, -r * 1.8), House.O, 2.2)

static func _leeks(c: CanvasItem, x: float, y: float, w: float, d: float) -> void:
	c.draw_colored_polygon(PackedVector2Array([House.p3(x, y), House.p3(x + w, y), House.p3(x + w, y + d), House.p3(x, y + d)]), Color("6d5236"))
	var a := 3.0
	while a < d:
		var b := 2.5
		while b < w:
			var p := House.p3(x + b, y + a)
			for s: float in [-1.6, 0.0, 1.6]: c.draw_line(p, p + Vector2(s, -5 - absf(s)), Color("6f9a4a") if s else Color("8fb95e"), 1.2)
			b += 5
		a += 5.5

static func _lantern(c: CanvasItem, p: Vector2, col := Color("d8452e")) -> void:
	c.draw_line(p + Vector2(0, -6), p, House.O, 1)
	c.draw_circle(p + Vector2(0, 2.4), 3.6, House.O)
	c.draw_circle(p + Vector2(0, 2.4), 2.9, col)
	c.draw_circle(p + Vector2(-0.7, 1.8), 1.2, Color("ffd27a"))
	c.draw_line(p + Vector2(0, 5.6), p + Vector2(0, 8.6), Color("e3b85c"), 1.2)

static func _washing(c: CanvasItem, a: Vector2, b: Vector2) -> void:
	for p: Vector2 in [a, b]: House.rod(c, Vector3(p.x, p.y, 0), Vector3(p.x, p.y, 17), WOOD.lightened(0.2), 1.4)
	c.draw_line(House.p3(a.x, a.y, 16), House.p3(b.x, b.y, 16), Color("5a4a34"), 1)
	var cols := [Color("7d98a8"), Color("d9cdb0"), Color("a86a58")]
	for k in 3:
		var p := a.lerp(b, 0.12 + k * 0.29)
		var q := a.lerp(b, 0.33 + k * 0.29)
		House.quad(c, House.p3(p.x, p.y, 6.5 + k % 2 * 2), House.p3(q.x, q.y, 6.5 + k % 2 * 2), House.p3(q.x, q.y, 16), House.p3(p.x, p.y, 16), cols[k])

static func _tree(c: CanvasItem, x: float, y: float, col: Color) -> void:
	House.rod(c, Vector3(x, y, 0), Vector3(x + 1, y - 1, 24), Color("5c4030"), 3)
	var p := House.p3(x, y, 34)
	for k in 9:
		var q := p + Vector2(cos(k * 2.4) * 10, sin(k * 2.4) * 7)
		c.draw_circle(q + Vector2(0, 1), 6.6, col.darkened(0.45))
	for k in 9:
		var q := p + Vector2(cos(k * 2.4) * 10, sin(k * 2.4) * 7)
		c.draw_circle(q, 5.6, col.darkened(0.12 * float(k % 3)))
		c.draw_circle(q + Vector2(-1.6, -1.8), 2.4, col.lightened(0.18))

static func _smoke(c: CanvasItem, p: Vector2) -> void:
	for k in 4: c.draw_circle(p + Vector2(k * 2.6 + sin(k) * 2, -k * 6), 3.0 + k * 1.1, Color(0.93, 0.92, 0.88, 0.34 - k * 0.07))

# --- where people live ---

static func _hut(c: CanvasItem, i: int) -> void:
	_yard(c)
	var x := 7.0 if i != 1 else 17.0
	if i == 2: _washing(c, Vector2(56, 8), Vector2(56, 44))
	if i == 0: _leeks(c, 48, 10, 13, 34)
	_walls(c, x, 10, 38, 28, 0, 23, MUD if i != 2 else Color("bfa074"), 13.0, [28.0], [14.0])
	_thatch(c, x, 10, 38, 28, 23, 21, STRAW if i != 1 else Color("a58c56"), i)
	if i == 1: _leeks(c, 8, 47, 24, 13)
	_jar(c, x + 34, 45)
	if i == 0: _jar(c, x + 40, 48, Color("8c6040"), 3.2)
	_fence(c, Vector2(4, 61), Vector2(16, 61))
	_fence(c, Vector2(34, 61), Vector2(61, 61))

static func _house(c: CanvasItem, i: int) -> void:
	_yard(c, Color("a99c80"))
	House.box(c, 5, 6, 0, 52, 38, 3, Color("97907f"))
	_walls(c, 7, 8, 48, 34, 3, 26, LIME if i != 1 else Color("d3bf98"), 24.0, [10.0, 39.0], [11.0, 24.0])
	House.box(c, 22, 44, 0, 18, 5, 1.6, Color("aaa392"))
	House.roof(c, 7, 8, 48, 34, 30, 21, TILE if i != 2 else Color("6a5a4e"), 6.0)
	_lantern(c, House.p3(23, 47, 24))
	if i == 0:
		_leeks(c, 6, 50, 14, 11)
		_jar(c, 47, 52)
	elif i == 1:
		_washing(c, Vector2(42, 53), Vector2(61, 53))
		_jar(c, 9, 53)
	else:
		for k in 3: House.box(c, 44 + k * 5, 50, 0, 4, 9, 7 - k, Color("9a6a3e"))
		_tree(c, 9, 54, Color("7fa256"))

static func _court(c: CanvasItem, i: int) -> void:
	_yard(c, Color("b3ab98"))
	var wall := Color("d9d2c2")
	# A hall at the back, a wing on the left, a wall with a gate in front.
	House.box(c, 3, 3, 0, 58, 28, 3, Color("9b9484"))
	_walls(c, 5, 5, 54, 24, 3, 27, LIME, 27.0, [10.0, 44.0], [12.0])
	House.roof(c, 5, 5, 54, 24, 31, 19, TILE if i != 1 else Color("5d5148"), 5.0)
	_walls(c, 4, 32, 16, 22, 0, 20, LIME, -1.0, [], [11.0])
	_gable(c, 4, 32, 16, 22, 20, 10, TILE if i != 1 else Color("5d5148"))
	if i == 0: _tree(c, 46, 42, Color("e6a7b4"))
	elif i == 1: _tree(c, 46, 42, Color("cf7038"))
	else:
		House.disc(c, 44, 43, 0.5, 8, Color("8d8674"))
		House.disc(c, 44, 43, 1, 6.4, Color("5c8f98"))
	House.box(c, 59, 32, 0, 3, 28, 13, wall)
	House.box(c, 58, 31, 13, 5, 30, 2.4, TILE)
	for s: Array in [[2, 22], [42, 20]]:
		House.box(c, s[0], 58, 0, s[1], 3, 13, wall)
		House.box(c, s[0] - 1, 57, 13, s[1] + 2, 5, 2.4, TILE)
	for a: float in [25.0, 41.0]: House.rod(c, Vector3(a, 60, 0), Vector3(a, 60, 22), Color("8e3324"), 2.8)
	House.roof(c, 22, 55, 22, 9, 22, 9, TILE, 3.0)
	_lantern(c, House.p3(29, 62, 18))
	_lantern(c, House.p3(37, 62, 18))

static func _great(c: CanvasItem, i: int) -> void:
	_yard(c, Color("bdb6a4"))
	var red := Color("a3392a")
	House.box(c, 2, 2, 0, 60, 34, 5, Color("a59e8d"))
	_walls(c, 5, 5, 54, 28, 5, 25, LIME, 27.0, [10.0, 44.0], [14.0])
	House.roof(c, 5, 5, 54, 28, 31, 10, TILE, 6.0)
	_walls(c, 14, 10, 36, 18, 40, 17, Color("c9b48c"), -1.0, [9.0, 27.0], [9.0])
	House.roof(c, 14, 10, 36, 18, 58, 17, Color("3f6a68") if i != 1 else Color("7a4a30"), 6.0)
	for a: float in [16.0, 48.0]: _lantern(c, House.p3(a, 38, 27))
	if i != 2: _tree(c, 12, 46, Color("e6a7b4") if i == 0 else Color("cf7038"))
	else: _jar(c, 12, 48, Color("4f7f8c"), 5)
	var wall := Color("e2dccd")
	House.box(c, 59, 37, 0, 3, 24, 14, wall)
	House.box(c, 58, 36, 14, 5, 26, 2.6, TILE)
	for s: Array in [[2, 20], [44, 18]]:
		House.box(c, s[0], 58, 0, s[1], 3, 14, wall)
		House.box(c, s[0] - 1, 57, 14, s[1] + 2, 5, 2.6, TILE)
	for a: float in [23.0, 43.0]: House.rod(c, Vector3(a, 60, 0), Vector3(a, 60, 25), red, 3.4)
	_south(c, 60, 23, 43, 20, 25, red)
	House.roof(c, 22, 55, 22, 9, 25, 11, TILE, 4.0)
	_lantern(c, House.p3(28, 63, 20))
	_lantern(c, House.p3(38, 63, 20))

# --- what has burnt, and what is being built ---

static func _ash(c: CanvasItem) -> void:
	House.disc(c, 32, 32, 0, 30, Color(0.1, 0.09, 0.08, 0.45))
	House.box(c, 7, 9, 0, 46, 32, 2.4, Color("6a655c"))
	House.box(c, 9, 11, 2.4, 30, 3, 12, Color("5d5348"))
	House.box(c, 9, 14, 2.4, 3, 20, 8, Color("544a40"))
	for p: Array in [[12, 38, 19], [50, 13, 25], [50, 38, 12]]: House.rod(c, Vector3(p[0], p[1], 2), Vector3(p[0] + 1, p[1], p[2]), Color("2c211b"), 2.8)
	House.rod(c, Vector3(14, 20, 4), Vector3(46, 34, 6), Color("3a2a20"), 3)
	House.rod(c, Vector3(40, 14, 4), Vector3(24, 38, 5), Color("2f231c"), 2.6)
	House.rod(c, Vector3(50, 13, 24), Vector3(30, 24, 5), Color("3a2a20"), 2.4)
	for k in 14:
		var p := House.p3(10 + (k * 23) % 42, 12 + (k * 17) % 40, 2)
		c.draw_circle(p, 1.6 + k % 3, Color("4c5557") if k % 2 else Color("201a17"))
	for k in 4: c.draw_circle(House.p3(20 + k * 8, 30 - k * 3, 4), 1.5, Color("e0692c"))
	_smoke(c, House.p3(28, 24, 14))
	_smoke(c, House.p3(42, 22, 20))

static func _frame(c: CanvasItem) -> void:
	_yard(c, Color("a89368"))
	House.box(c, 7, 9, 0, 46, 34, 2.4, Color("97907f"))
	var new := Color("c79a5c")
	for y: float in [11.0, 41.0]: for x: float in [10.0, 30.0, 50.0]: House.rod(c, Vector3(x, y, 2), Vector3(x, y, 27), new, 2.6)
	for y: float in [11.0, 41.0]: House.rod(c, Vector3(10, y, 27), Vector3(50, y, 27), new, 2.4)
	for x: float in [10.0, 30.0, 50.0]:
		House.rod(c, Vector3(x, 11, 27), Vector3(x, 26, 41), new.darkened(0.1), 2.2)
		House.rod(c, Vector3(x, 41, 27), Vector3(x, 26, 41), new, 2.2)
	House.rod(c, Vector3(10, 26, 41), Vector3(50, 26, 41), new, 2.4)
	c.draw_line(House.p3(30, 26, 41), House.p3(30, 26, 47), House.O, 1.4)
	House.quad(c, House.p3(30, 26, 41), House.p3(35, 26, 40), House.p3(35, 26, 47), House.p3(30, 26, 47), Color("c8402c"))
	for k in 3: House.box(c, 12 + k, 50 + k * 3.4, 0, 28, 3, 3, new.darkened(0.08 * k))
	for k in 5: House.box(c, 47 + (k % 3) * 4, 50 + k / 3 * 4, 0, 4, 3.4, 3.4, Color("8d8a80"))

# --- what we give them ---

static func _well(c: CanvasItem) -> void:
	House.disc(c, 32, 32, 0, 27, Color("9d9582"))
	House.ring(c, 32, 32, 0.4, 27, Color("6e685b"), 1.4)
	for k in 9: c.draw_line(House.p3(32 + cos(k * 0.7) * 14, 32 + sin(k * 0.7) * 14), House.p3(32 + cos(k * 0.7) * 26, 32 + sin(k * 0.7) * 26), Color("7f7868"), 1)
	House.rod(c, Vector3(18, 32, 0), Vector3(18, 32, 34), Color("7a3a26"), 3)
	for z in 10: House.disc(c, 32, 32, z, 11, Color("7d776a").lightened(0.02 * z))
	House.disc(c, 32, 32, 10, 11, Color("b2ab99"))
	House.disc(c, 32, 32, 10.3, 8, Color("1d3238"))
	House.disc(c, 31, 31, 10.3, 4, Color("3c6873"))
	House.rod(c, Vector3(46, 32, 0), Vector3(46, 32, 34), Color("7a3a26"), 3)
	House.rod(c, Vector3(18, 32, 26), Vector3(46, 32, 26), WOOD, 3.4)
	c.draw_line(House.p3(32, 32, 26), House.p3(32, 32, 15), Color("d8c48c"), 1.2)
	House.roof(c, 16, 25, 32, 14, 34, 13, Color("5d5148"), 5.0)
	_jar(c, 48, 50, Color("8c6040"), 4)
	_jar(c, 42, 54, Color("7c4a30"), 3.4)

static func _clinic(c: CanvasItem) -> void:
	_yard(c, Color("a9a890"))
	House.box(c, 5, 6, 0, 52, 34, 3, Color("97907f"))
	_walls(c, 7, 8, 48, 30, 3, 26, Color("d8d8c4"), 30.0, [11.0], [15.0])
	House.roof(c, 7, 8, 48, 30, 30, 20, Color("4f7a5e"), 6.0)
	# Trays of drying herbs, and the gourd that every doctor hangs out.
	for k in 3:
		House.box(c, 6 + k * 13, 50, 6, 11, 9, 1.4, Color("b48a52"))
		for m in 7: c.draw_circle(House.p3(8 + k * 13 + (m * 5) % 9, 51.5 + (m * 3) % 7, 8), 1.4, [Color("7fa256"), Color("b86a4a"), Color("c9b45a")][k])
		for q: Array in [[6.5, 58.5], [16.5, 58.5]]: House.rod(c, Vector3(q[0] + k * 13, q[1], 0), Vector3(q[0] + k * 13, q[1], 6), WOOD, 1.2)
	House.rod(c, Vector3(58, 46, 0), Vector3(58, 46, 34), WOOD, 2)
	House.rod(c, Vector3(58, 46, 33), Vector3(58, 56, 33), WOOD, 1.6)
	var p := House.p3(58, 55, 24)
	for g: Array in [[p + Vector2(0, 3), 5.0], [p + Vector2(0, -4), 3.4]]:
		c.draw_circle(g[0], g[1] + 0.8, House.O)
		c.draw_circle(g[0], g[1], Color("d3963c"))
		c.draw_circle(g[0] + Vector2(-1.4, -1.2), g[1] * 0.35, Color("f0cf86"))
	c.draw_line(p + Vector2(-3, -0.6), p + Vector2(3, -0.6), Color("b8382a"), 1.6)

static func _school(c: CanvasItem) -> void:
	_yard(c, Color("b0a484"))
	House.box(c, 3, 4, 0, 46, 38, 4, Color("9b9484"))
	# Open in front, so that one can hear them recite.
	_walls(c, 6, 7, 40, 18, 4, 26, LIME, -1.0, [], [9.0])
	_south(c, 25, 9, 43, 8, 26, Color("7a4c30"))
	for k in 4: _south(c, 25, 11 + k * 8, 17 + k * 8, 11, 24, Color("efe2c0"), false)
	for k in 4: c.draw_line(House.p3(14 + k * 8, 25, 13), House.p3(14 + k * 8, 25, 22), Color("3a2c24"), 1.2)
	for k in 3: House.box(c, 9 + k * 12, 30, 4, 8, 5, 5, Color("9a6a3e"))
	for x: float in [6.0, 26.0, 46.0]: House.rod(c, Vector3(x, 39, 4), Vector3(x, 39, 30), Color("8e3324"), 2.6)
	House.roof(c, 5, 6, 42, 34, 31, 19, Color("4d6a86"), 5.0)
	_tree(c, 56, 24, Color("8fb95e"))
	for k in 5: House.box(c, 8 + k * 9, 52, 0, 5, 5, 3.4, Color("b48a52"))

static func _watch(c: CanvasItem) -> void:
	_yard(c, Color("a89b80"))
	House.box(c, 14, 14, 0, 36, 36, 4, Color("8d8674"))
	_walls(c, 18, 18, 28, 28, 4, 30, Color("a98a60"), 14.0, [], [14.0])
	House.box(c, 13, 13, 34, 38, 38, 3, WOOD)
	for x: float in [16.0, 48.0]: House.rod(c, Vector3(x, 16, 37), Vector3(x, 16, 58), Color("8e3324"), 2.4)
	# The gong, which everybody hopes not to hear.
	var p := House.p3(32, 32, 48)
	c.draw_circle(p, 7.4, House.O)
	c.draw_circle(p, 6.4, Color("c99334"))
	c.draw_circle(p, 3, Color("eac268"))
	for q: Array in [[16, 48], [48, 48]]: House.rod(c, Vector3(q[0], q[1], 37), Vector3(q[0], q[1], 58), Color("8e3324"), 2.4)
	for a: Array in [[Vector3(14, 50, 43), Vector3(50, 50, 43)], [Vector3(50, 50, 43), Vector3(50, 14, 43)]]: House.rod(c, a[0], a[1], WOOD.lightened(0.1), 2)
	House.roof(c, 15, 15, 34, 34, 58, 17, TILE, 6.0)
	_lantern(c, House.p3(16, 52, 54), Color("e0a03a"))
	_lantern(c, House.p3(50, 50, 54), Color("e0a03a"))

static func _temple(c: CanvasItem) -> void:
	_yard(c, Color("bdb6a4"))
	var red := Color("a3392a")
	House.box(c, 3, 3, 0, 58, 40, 6, Color("a59e8d"))
	House.box(c, 23, 43, 0, 18, 6, 3, Color("b4ad9b"))
	_walls(c, 8, 8, 48, 24, 6, 26, Color("b8493a"), 24.0, [9.0, 39.0], [12.0])
	for x: float in [7.0, 23.0, 41.0, 57.0]: House.rod(c, Vector3(x, 39, 6), Vector3(x, 39, 33), red, 3)
	House.roof(c, 6, 6, 52, 34, 33, 22, Color("c9973a"), 6.0)
	# The burner in front, never cold.
	House.box(c, 27, 53, 0, 10, 7, 6, Color("6c6a60"))
	House.box(c, 25.5, 52, 6, 13, 9, 2.4, Color("8b8878"))
	for k in 5: c.draw_line(House.p3(28 + k * 2, 56, 8), House.p3(28 + k * 2, 56, 15), Color("c8402c"), 1)
	_smoke(c, House.p3(32, 56, 17))
	for x: float in [15.0, 49.0]: _lantern(c, House.p3(x, 42, 27))
