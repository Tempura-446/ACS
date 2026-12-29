class_name MarvelArt
## The great works 奇观, plain first versions. A picture under art/pictures/buildings/ with the usual name takes their place:
## bell, lamps, swordwall (and -g2, -g3) for what stands up, and mirror-inside, seasons-inside (and -g2, -g3) for what lies flat.
## Units are the game's own pixels, 32 to a tile, with the top corner of the plot at 0, 0. See House.

const STONE := Color("9b9484")
const PALE := Color("cfc8b4")
const RED := Color("8e2f22")
const TILE := Color("3f7f74")
const GOLD := Color("e6bf64")
const WOOD := Color("6e4428")

static func _plinth(ci: CanvasItem, w: float, d: float, n: int) -> float:
	for i in n: House.box(ci, 6 + i * 6, 6 + i * 6, i * 5.0, w - 12 - i * 12, d - 12 - i * 12, 5, STONE.lightened(0.05 * i))
	# A stair on the side that faces the viewer.
	for k in n * 2: House.box(ci, w / 2 - 9, d - 6 + (n * 2 - k) * 2.0 - 4, 0, 18, 4, (k + 1) * 2.5, PALE.darkened(0.04 * k))
	return n * 5.0

static func _posts(ci: CanvasItem, x: float, y: float, w: float, d: float, z: float, h: float, front: bool) -> void:
	for p: Vector2 in ([Vector2(0, 1), Vector2(1, 1), Vector2(1, 0)] if front else [Vector2(0, 0)]):
		House.rod(ci, Vector3(x + p.x * w, y + p.y * d, z), Vector3(x + p.x * w, y + p.y * d, z + h), RED, 3.4)

static func _bell(ci: CanvasItem, at: Vector2, k: float) -> void:
	var body := [Vector2(-9, 9), Vector2(-7.5, -3), Vector2(-4.5, -9), Vector2(4.5, -9), Vector2(7.5, -3), Vector2(9, 9)]
	Art.poly(ci, body.map(func(p: Vector2) -> Vector2: return at + p * k), Color("8a6a34"), House.O, 1.2)
	Art.poly(ci, [Vector2(-5.5, 8), Vector2(-4.6, -3), Vector2(-2.4, -8), Vector2(-0.6, -8), Vector2(-1.4, 8)].map(func(p: Vector2) -> Vector2: return at + p * k), Color("c79a50"))
	for y: float in [-3.0, 3.0]: ci.draw_line(at + Vector2(-7.6, y) * k, at + Vector2(7.6, y) * k, Color("4d3a1c"), 1.1)
	ci.draw_line(at + Vector2(0, -9) * k, at + Vector2(0, -14) * k, House.O, 2.2)

static func _tower(ci: CanvasItem, w: float, d: float, n: int) -> void:
	var z := _plinth(ci, w, d, mini(2, n))
	var x := 24.0
	var s := w - 48.0
	if n >= 2:
		# A gate storey with an arch to walk through.
		House.box(ci, x - 4, x - 4, z, s + 8, s + 8, 30, Color("a4553c"))
		var at := func(a: float, h: float) -> Vector2: return House.p3(x - 4 + a, x + s + 4, z + h)
		var c: float = (s + 8) / 2
		Art.poly(ci, [at.call(c - 9, 0), at.call(c - 9, 13), at.call(c - 5, 19), at.call(c + 5, 19), at.call(c + 9, 13), at.call(c + 9, 0)], Color("2a1712"), House.O, 1.2)
		z += 30
		House.roof(ci, x - 4, x - 4, s + 8, s + 8, z, 8, TILE, 7)
		z += 7
	_posts(ci, x, x, s, s, z, 34, false)
	House.quad(ci, House.p3(x, x, z), House.p3(x + s, x, z), House.p3(x + s, x + s, z), House.p3(x, x + s, z), PALE)
	_bell(ci, House.p3(x + s / 2, x + s / 2, z + 17), 1.25 if n < 3 else 1.5)
	_posts(ci, x, x, s, s, z, 34, true)
	z += 34
	House.roof(ci, x, x, s, s, z, 20 if n < 3 else 11, TILE, 9)
	if n >= 3:
		z += 15
		House.roof(ci, x + 8, x + 8, s - 16, s - 16, z, 18, TILE.lightened(0.05), 8)
		_ball(ci, House.p3(w / 2, d / 2, z + 24))

static func _ball(ci: CanvasItem, at: Vector2) -> void:
	ci.draw_line(at, at + Vector2(0, -9), House.O, 3.2)
	ci.draw_line(at, at + Vector2(0, -8), GOLD, 1.6)
	ci.draw_circle(at + Vector2(0, -3), 3.2, House.O)
	ci.draw_circle(at + Vector2(0, -3), 2.3, GOLD)

static func _lamps(ci: CanvasItem, w: float, d: float, n: int) -> void:
	var z := _plinth(ci, w, d, 2)
	var tiers: int = [0, 3, 5, 7][n]
	for i in tiers:
		var s := 46.0 - i * 4.4
		var x := (w - s) / 2
		var h := 15.0 - i * 0.9
		House.box(ci, x, x, z, s, s, h, Color("d6bd88"))
		for f in 2:
			for k in 3:
				# Every window has its lamp.
				var a := s * (0.22 + 0.28 * k)
				var p := House.p3(x + a, x + s, z + h * 0.5) if f == 0 else House.p3(x + s, x + s - a, z + h * 0.5)
				ci.draw_circle(p, 3.0, Color("6b2a1c"))
				ci.draw_circle(p, 2.1, Color("ffcf6a") if f == 0 else Color("e8a84c"))
		House.roof(ci, x, x, s, s, z + h, 6 if i < tiers - 1 else 14, Color("a6452f") if i % 2 else Color("8e3a28"), 6)
		z += h + 5
	_ball(ci, House.p3(w / 2, d / 2, z + 9))

static func _cliff(ci: CanvasItem, w: float, d: float, n: int) -> void:
	var high: float = [0, 46, 68, 92][n]
	var foot := House.p3(10, d - 22)
	var end := House.p3(w - 10, d - 22)
	var tops := []
	for k in 9:
		var u := k / 8.0
		tops.append(foot.lerp(end, u) + Vector2(0, -high * (0.62 + 0.38 * sin(u * PI)) - 5.0 * ((k * 5) % 3)))
	var back := Vector2(16, -9)
	Art.poly(ci, [foot] + tops.map(func(p: Vector2) -> Vector2: return p + back) + [end + back, end], Color("5c625f"), House.O, 1.2)
	Art.poly(ci, [foot] + tops + [end], Color("8b918a"), House.O, 1.4)
	for k in range(1, 8):
		ci.draw_line(tops[k], foot.lerp(end, k / 8.0 + 0.03) + Vector2(0, -6), Color("6c726c"), 1.1)
	# One stroke from every master.
	var c := RandomNumberGenerator.new()
	c.seed = 77
	for k in 5 + n * 5:
		var u := c.randf_range(0.1, 0.9)
		var p := foot.lerp(end, u) + Vector2(0, -high * c.randf_range(0.18, 0.72))
		var v := Vector2.from_angle(c.randf_range(-1.2, 0.5)) * c.randf_range(9, 20)
		ci.draw_line(p - v / 2 + Vector2(1, 1), p + v / 2 + Vector2(1, 1), Color("3c423f"), 2.4)
		ci.draw_line(p - v / 2, p + v / 2, Color("dff3ee") if k % 3 else Color("8fe0d8"), 1.3)
	# Swords left standing before it.
	for k in 2 + n * 2:
		var p := House.p3(24 + k * (w - 48) / (1 + n * 2.0), d - 10 + (k % 2) * 4)
		ci.draw_line(p, p + Vector2(1.5, -15), House.O, 3.2)
		ci.draw_line(p, p + Vector2(1.4, -14), Color("cfdbe0"), 1.6)
		ci.draw_line(p + Vector2(-2.6, -14.5), p + Vector2(5.4, -15.5), GOLD, 1.8)

static func outside(ci: CanvasItem, type: String, n: int, w: float, d: float) -> void:
	match type:
		"bell": _tower(ci, w, d, n)
		"lamps": _lamps(ci, w, d, n)
		"swordwall": _cliff(ci, w, d, n)

# --- what lies flat ---

static func ground(ci: CanvasItem, type: String, n: int, w: float, d: float, season: String) -> void:
	House.quad(ci, House.p3(1, 1), House.p3(w - 1, 1), House.p3(w - 1, d - 1), House.p3(1, d - 1), Color("a59e8c"))
	for k in range(1, int(w / 16)): ci.draw_line(House.p3(k * 16, 2), House.p3(k * 16, d - 2), Color("8f8876"), 0.8)
	for k in range(1, int(d / 16)): ci.draw_line(House.p3(2, k * 16), House.p3(w - 2, k * 16), Color("8f8876"), 0.8)
	if n < 1: return
	match type:
		"mirror": _pool(ci, w, d, n)
		"seasons": _garden(ci, w, d, n, season)

static func _pool(ci: CanvasItem, w: float, d: float, n: int) -> void:
	var c := Vector2(w / 2, d / 2)
	var round_ := func(rx: float, ry: float, z: float) -> PackedVector2Array:
		var pts := PackedVector2Array()
		for i in 40: pts.append(House.p3(c.x + cos(i * TAU / 40) * rx, c.y + sin(i * TAU / 40) * ry, z))
		return pts
	ci.draw_colored_polygon(round_.call(w * 0.40, d * 0.40, 0), Color("7d776a"))
	ci.draw_colored_polygon(round_.call(w * 0.40, d * 0.40, 4), PALE)
	ci.draw_colored_polygon(round_.call(w * 0.35, d * 0.35, 3), Color("1f4a5c"))
	ci.draw_colored_polygon(round_.call(w * 0.30, d * 0.30, 3), Color("2c6274"))
	var m := House.p3(c.x, c.y, 3)
	Art.oval(ci, m, Vector2(24, 12), Color("8fc6cc", 0.35))
	Art.oval(ci, m, Vector2(17, 8.5), Color("f4f1d6"))
	Art.oval(ci, m + Vector2(-3, -1), Vector2(5, 2.4), Color("dcd8ba"))
	for k in 3: ci.draw_line(m + Vector2(-26 + k * 5, 8 + k * 4), m + Vector2(4 + k * 7, 8 + k * 4), Color("bfe4e6", 0.5), 1.0)
	if n >= 2:
		for k in 7:
			var p := House.p3(c.x + cos(k * 0.55 + 0.7) * w * 0.27, c.y + sin(k * 0.55 + 0.7) * d * 0.27, 3)
			Art.oval(ci, p, Vector2(6, 3), Color("4f8a52"))
			if k % 2: for a: float in [-0.7, 0.0, 0.7]: Art.oval(ci, p + Vector2(a * 3.4, -4 - absf(a)), Vector2(1.7, 3.4), Color("f2b6c6"))
		for p: Vector2 in [Vector2(12, 12), Vector2(w - 12, 12), Vector2(12, d - 12), Vector2(w - 12, d - 12)]: _lamp(ci, p)
	if n >= 3:
		# A round gate at the far side, which stands in the water as a second moon.
		var g := House.p3(c.x, 14, 0)
		Art.oval(ci, g + Vector2(0, 1), Vector2(30, 6), Color(0, 0, 0, 0.22))
		ci.draw_rect(Rect2(g + Vector2(-32, -48), Vector2(64, 48)), House.O)
		ci.draw_rect(Rect2(g + Vector2(-30.5, -46.5), Vector2(61, 46)), Color("e6dfca"))
		ci.draw_circle(g + Vector2(0, -23), 20, Color("5a6b62"))
		ci.draw_circle(g + Vector2(0, -23), 18, Color("7fb0b4"))
		for k in 5: ci.draw_colored_polygon(PackedVector2Array([g + Vector2(-38 + k * 15.2, -47), g + Vector2(-22 + k * 15.2, -47), g + Vector2(-26 + k * 15.2, -55), g + Vector2(-34 + k * 15.2, -55)]), TILE.darkened(0.06 * (k % 2)))

static func _lamp(ci: CanvasItem, p: Vector2) -> void:
	House.box(ci, p.x - 3, p.y - 3, 0, 6, 6, 9, STONE)
	House.box(ci, p.x - 4, p.y - 4, 9, 8, 8, 6, Color("ffd98a"))
	House.box(ci, p.x - 6, p.y - 6, 15, 12, 12, 2.5, STONE.darkened(0.15))

## Four beds and a cross of ways between them. The bed whose turn it is stands in full flower.
static func _garden(ci: CanvasItem, w: float, d: float, n: int, season: String) -> void:
	var beds := [["Winter", Rect2(8, 8, w / 2 - 18, d / 2 - 18), Color("dfe8e6")], ["Spring", Rect2(w / 2 + 10, 8, w / 2 - 18, d / 2 - 18), Color("6f9a56")],
		["Autumn", Rect2(8, d / 2 + 10, w / 2 - 18, d / 2 - 18), Color("a98a45")], ["Summer", Rect2(w / 2 + 10, d / 2 + 10, w / 2 - 18, d / 2 - 18), Color("4f8450")]]
	for b: Array in beds:
		var r: Rect2 = b[1]
		House.box(ci, r.position.x, r.position.y, 0, r.size.x, r.size.y, 3, Color("8a8371"))
		House.quad(ci, House.p3(r.position.x + 3, r.position.y + 3, 3), House.p3(r.end.x - 3, r.position.y + 3, 3), House.p3(r.end.x - 3, r.end.y - 3, 3), House.p3(r.position.x + 3, r.end.y - 3, 3), b[2], false)
		var now: bool = b[0] == season or b[0] == "Summer" and season == "Late summer"
		var c := RandomNumberGenerator.new()
		c.seed = hash(b[0])
		var spots := []
		for k in 8 + n * 5: spots.append(Vector2(c.randf_range(r.position.x + 8, r.end.x - 8), c.randf_range(r.position.y + 8, r.end.y - 8)))
		spots.sort_custom(func(p: Vector2, q: Vector2) -> bool: return p.x + p.y < q.x + q.y)
		for k in spots.size():
			var p := House.p3(spots[k].x, spots[k].y, 3)
			if k % 6 == 2:
				var wood: String = {"Winter": "pine0", "Spring": "cherry1", "Autumn": "maple1", "Summer": "willow0"}[b[0]]
				ci.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
				_tree(ci, "w:" + wood, p, 0.42 + 0.05 * n)
			else: _flower(ci, p, b[0], now)
	if n >= 2:
		House.disc(ci, w / 2, d / 2, 1, 16, PALE)
		House.disc(ci, w / 2, d / 2, 1.5, 12, Color("2f6b7a"))
		Art.poly(ci, [Vector2(-9, 0), Vector2(-6, -13), Vector2(-1, -9), Vector2(3, -18), Vector2(8, 0)].map(func(p: Vector2) -> Vector2: return House.p3(w / 2, d / 2, 2) + p), Color("8f968f"), House.O, 1.0)
	if n >= 3:
		var x := w / 2 - 14
		var y := 12.0
		for p: Vector2 in [Vector2(0, 0), Vector2(28, 0), Vector2(0, 28), Vector2(28, 28)]: House.rod(ci, Vector3(x + p.x, y + p.y, 0), Vector3(x + p.x, y + p.y, 26), RED, 2.6)
		House.roof(ci, x, y, 28, 28, 26, 16, TILE, 8)

static func _tree(ci: CanvasItem, name: String, at: Vector2, k: float) -> void:
	ci.draw_set_transform(at, 0, Vector2(k, k))
	Woods.draw(ci, name)
	ci.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

static func _flower(ci: CanvasItem, p: Vector2, kind: String, now: bool) -> void:
	ci.draw_line(p, p + Vector2(0, -5), Color("3f6b3a"), 1.4)
	if not now:
		Art.oval(ci, p + Vector2(0, -4), Vector2(3.4, 2.4), Color("5d8a50") if kind != "Winter" else Color("5f8276"))
		return
	var col: Color = {"Winter": Color("d9465a"), "Spring": Color("f3a9c4"), "Autumn": Color("f0bb3c"), "Summer": Color("e9628a")}[kind]
	for a in 5: ci.draw_circle(p + Vector2(0, -6.5) + Vector2.from_angle(a * TAU / 5) * 2.3, 1.9, col)
	ci.draw_circle(p + Vector2(0, -6.5), 1.3, Color("ffe9a0"))
