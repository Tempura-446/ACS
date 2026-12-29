class_name House
## Buildings in a slanted view. x runs down-right, y runs down-left, z is up; 32 units to a tile.
## South in the rules is +y, so doors face the lower left of the screen.

const O := Color("20130f")
const ROOF := {"wood": Color("4a7f52"), "fire": Color("a2452f"), "earth": Color("b8893c"), "metal": Color("66758c"), "water": Color("2f6592")}
const BODY := {"timber": Color("c79a62"), "brick": Color("b0634a"), "stone": Color("b3ad9c"), "bronze": Color("d8b46c"), "jade": Color("a9c9ae")}
const POST := Color("7a2c1e")
const TALL := 46.0

static func p3(x: float, y: float, z := 0.0) -> Vector2:
	return Vector2(x - y, (x + y) / 2 - z)

static func quad(ci: CanvasItem, a: Vector2, b: Vector2, c: Vector2, d: Vector2, col: Color, line := true) -> void:
	ci.draw_colored_polygon(PackedVector2Array([a, b, c, d]), col)
	if line: ci.draw_polyline(PackedVector2Array([a, b, c, d, a]), O, 0.9)

## A block with a lit top, a lit south face and a shaded east face.
static func box(ci: CanvasItem, x: float, y: float, z: float, w: float, d: float, h: float, col: Color, line := true) -> void:
	quad(ci, p3(x, y + d, z), p3(x + w, y + d, z), p3(x + w, y + d, z + h), p3(x, y + d, z + h), col, line)
	quad(ci, p3(x + w, y + d, z), p3(x + w, y, z), p3(x + w, y, z + h), p3(x + w, y + d, z + h), col.darkened(0.32), line)
	quad(ci, p3(x, y, z + h), p3(x + w, y, z + h), p3(x + w, y + d, z + h), p3(x, y + d, z + h), col.lightened(0.2), line)

static func rod(ci: CanvasItem, a: Vector3, b: Vector3, col: Color, w: float) -> void:
	ci.draw_line(p3(a.x, a.y, a.z), p3(b.x, b.y, b.z), O, w + 1.6)
	ci.draw_line(p3(a.x, a.y, a.z), p3(b.x, b.y, b.z), col, w)

static func disc(ci: CanvasItem, x: float, y: float, z: float, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 28: pts.append(p3(x + cos(i * TAU / 28) * r, y + sin(i * TAU / 28) * r, z))
	ci.draw_colored_polygon(pts, col)

static func ring(ci: CanvasItem, x: float, y: float, z: float, r: float, col: Color, w: float) -> void:
	var pts := PackedVector2Array()
	for i in 29: pts.append(p3(x + cos(i * TAU / 28) * r, y + sin(i * TAU / 28) * r, z))
	ci.draw_polyline(pts, col, w)

# --- roofs ---

static func _slope(ci: CanvasItem, eave: Callable, top_a: Vector2, top_b: Vector2, n: int, col: Color) -> void:
	for i in n:
		var u0 := i / float(n)
		var u1 := (i + 1) / float(n)
		var a: Vector2 = eave.call(u0)
		var b: Vector2 = eave.call(u1)
		var ta := top_a.lerp(top_b, u0)
		var tb := top_a.lerp(top_b, u1)
		var rows := 9
		for k in rows:
			# tiles sag towards the eave, as real roofs do
			var v0 := k / float(rows)
			var v1 := (k + 1) / float(rows)
			var sag := func(e: Vector2, t: Vector2, v: float) -> Vector2: return e.lerp(t, v) + Vector2(0, sin(PI * v) * 4.5)
			var tone := col.darkened(0.2 * (1 - v0) + (0.1 if k % 2 else 0.0))
			var face := PackedVector2Array([sag.call(a, ta, v0), sag.call(b, tb, v0), sag.call(b, tb, v1) + Vector2(0, -0.4)])
			if ta != tb or k < rows - 1: face.append(sag.call(a, ta, v1) + Vector2(0, -0.4))
			ci.draw_colored_polygon(face, tone)
		var rib := PackedVector2Array()
		for k in 9: rib.append(b.lerp(tb, k / 8.0) + Vector2(0, sin(PI * k / 8.0) * 4.5))
		ci.draw_polyline(rib, col.darkened(0.5), 1.3)
		for k in rib.size(): rib[k] += Vector2(-1.3, -0.3)
		ci.draw_polyline(rib, col.lightened(0.28), 1.1)
	for i in n:
		var e: Vector2 = eave.call((i + 0.5) / n)
		ci.draw_line(e + Vector2(0, 0.4), e + Vector2(0, 3), col.darkened(0.55), 2.4)
		ci.draw_circle(e + Vector2(0, 1), 1.3, col.lightened(0.35))

static func roof(ci: CanvasItem, x: float, y: float, w: float, d: float, z: float, rise: float, col: Color, over := 9.0) -> void:
	var x0 := x - over
	var x1 := x + w + over
	var y0 := y - over
	var y1 := y + d + over
	var inset := minf(w, d) * 0.5 * (0.72 if w > 60 else 1.0)
	var ra := Vector2(x + inset, y + d / 2)
	var rb := Vector2(x + w - inset, y + d / 2)
	var lift := func(u: float) -> float: return 9.2 * pow(absf(2 * u - 1), 2.7) * (0.65 if w < 60 else 1.0)
	var top_a := p3(ra.x, ra.y, z + rise)
	var top_b := p3(rb.x, rb.y, z + rise)
	var east := func(u: float) -> Vector2: return p3(x1, lerpf(y0, y1, u), z + lift.call(u))
	var south := func(u: float) -> Vector2: return p3(lerpf(x0, x1, u), y1, z + lift.call(u))
	# dark underside
	var under := [south.call(0.0), south.call(0.5) + Vector2(0, 4), south.call(1.0), east.call(0.5) + Vector2(0, 4), east.call(0.0), top_b]
	if top_a != top_b: under.append(top_a)
	ci.draw_colored_polygon(PackedVector2Array(under), O)
	_slope(ci, east, top_b, top_b, maxi(4, int(d / 9)), col.darkened(0.3))
	_slope(ci, south, top_a, top_b, maxi(4, int(w / 9)), col)
	var thick := 3.6 if w > 60 else 2.2
	for hip: Array in [[south.call(1.0), top_b], [south.call(0.0), top_a], [east.call(0.0), top_b]]:
		var mid: Vector2 = (hip[0] as Vector2).lerp(hip[1], 0.45) + Vector2(0, 4)
		var line := PackedVector2Array([hip[0] + Vector2(0, -3), mid, hip[1]])
		ci.draw_polyline(line, O, thick + 1.6)
		ci.draw_polyline(line, col.darkened(0.35), thick)
		for k in line.size(): line[k] += Vector2(-0.6, -1)
		ci.draw_polyline(line, col.lightened(0.3), 1.0)
	# Sweeping upturned flying-eave corner finials (飞檐) on pavilions, halls, towers, and pagodas (not 12x12 wall pillars).
	if w >= 24.0:
		for tip: Array in [[south.call(0.0), Vector2(-4.5, -5.5)], [south.call(1.0), Vector2(0.0, -5.0)], [east.call(0.0), Vector2(4.5, -5.5)]]:
			var p0: Vector2 = tip[0]
			var p1: Vector2 = p0 + (tip[1] as Vector2) * (0.75 if w < 60 else 1.0)
			ci.draw_line(p0, p1, O, 3.6)
			ci.draw_line(p0, p1, col.lightened(0.22), 1.8)
			ci.draw_circle(p1, 1.3, Color("e3b85c"))
	if ra.distance_to(rb) > 2:
		var a := top_a + Vector2(-2, -1)
		var b := top_b + Vector2(2, 1)
		ci.draw_line(a, b, O, 8)
		ci.draw_line(a, b, col.darkened(0.4), 6)
		ci.draw_line(a + Vector2(0, -2), b + Vector2(0, -2), col.lightened(0.35), 1.8)
		# Central golden ridge pearl ornament.
		var rmid := a.lerp(b, 0.5) + Vector2(0, -4.5)
		ci.draw_circle(rmid, 3.0, O)
		ci.draw_circle(rmid, 2.0, Color("e3b85c"))
		for e: Array in [[a, -1.0], [b, 1.0]]:
			ci.draw_polyline(PackedVector2Array([e[0], e[0] + Vector2(e[1] * 3, -5), e[0] + Vector2(e[1] * 1, -10)]), O, 5)
			ci.draw_polyline(PackedVector2Array([e[0], e[0] + Vector2(e[1] * 3, -5), e[0] + Vector2(e[1] * 1, -9)]), Color("d9ae58"), 2.6)
	else:
		ci.draw_circle(top_a + Vector2(0, -3), 4, O)
		ci.draw_circle(top_a + Vector2(0, -3), 2.8, Color("e3b85c"))

# --- wall faces ---

## Draws on an upright face: `at` maps (along, up) to the screen.
static func _panel(ci: CanvasItem, at: Callable, wide: float, tall: float, mat: String, shade: float) -> void:
	var body := (BODY[mat] as Color).darkened(shade)
	var q := func(a: float, b: float, c: float, d: float, col: Color, line := false) -> void: quad(ci, at.call(a, b), at.call(c, b), at.call(c, d), at.call(a, d), col, line)
	q.call(0, 0, wide, tall, body, true)
	match mat:
		"timber": for i in range(4, int(wide), 5): ci.draw_line(at.call(i, 0), at.call(i, tall), body.darkened(0.25), 0.8)
		"brick", "stone":
			var step := 5 if mat == "brick" else 8
			for k in range(step, int(tall), step):
				ci.draw_line(at.call(0, k), at.call(wide, k), body.darkened(0.26), 0.8)
				for i in range((k / step % 2) * step, int(wide), step * 2): ci.draw_line(at.call(i, k - step), at.call(i, k), body.darkened(0.26), 0.8)
	q.call(0, 0, wide, 7, Color("8c8576").darkened(shade))
	q.call(0, tall - 6, wide, tall, POST.lightened(0.08).darkened(shade))
	ci.draw_line(at.call(0, tall - 3), at.call(wide, tall - 3), Color("d9a94e").darkened(shade), 1.2)

static func _post(ci: CanvasItem, at: Callable, x: float, tall: float, shade: float) -> void:
	quad(ci, at.call(x - 2.4, 0), at.call(x + 2.4, 0), at.call(x + 2.4, tall), at.call(x - 2.4, tall), POST.darkened(shade))
	ci.draw_line(at.call(x - 1, 3), at.call(x - 1, tall - 2), POST.lightened(0.3).darkened(shade), 1)

static func _window(ci: CanvasItem, at: Callable, x: float, shade: float) -> void:
	quad(ci, at.call(x - 9, 15), at.call(x + 9, 15), at.call(x + 9, 35), at.call(x - 9, 35), Color("5a2618").darkened(shade))
	quad(ci, at.call(x - 7, 17), at.call(x + 7, 17), at.call(x + 7, 33), at.call(x - 7, 33), Color("f0dca4").darkened(shade), false)
	for k: float in [-3.5, 0, 3.5]: ci.draw_line(at.call(x + k, 17), at.call(x + k, 33), Color("6b3020").darkened(shade), 1.1)
	for k: float in [22, 28]: ci.draw_line(at.call(x - 7, k), at.call(x + 7, k), Color("6b3020").darkened(shade), 1.1)

static func _door(ci: CanvasItem, at: Callable, x: float) -> void:
	quad(ci, at.call(x - 14, 0), at.call(x + 14, 0), at.call(x + 14, 37), at.call(x - 14, 37), Color("4a1c12"))
	for s: float in [-1.0, 1.0]:
		quad(ci, at.call(x + s * 0.8, 1), at.call(x + s * 12, 1), at.call(x + s * 12, 34), at.call(x + s * 0.8, 34), Color("a03222"))
		quad(ci, at.call(x + s * 3, 18), at.call(x + s * 10, 18), at.call(x + s * 10, 31), at.call(x + s * 3, 31), Color("e9cf92"), false)
		ci.draw_line(at.call(x + s * 6.5, 18), at.call(x + s * 6.5, 31), Color("6b2418"), 1.2)
		ci.draw_line(at.call(x + s * 3, 24.5), at.call(x + s * 10, 24.5), Color("6b2418"), 1.2)
		ci.draw_circle(at.call(x + s * 2.6, 13), 1.2, Color("f0c45c"))

## The whole outside of a room, seen when nobody is in it.
static func outside(ci: CanvasItem, type: String, mat: String, el: String, w: float, d: float) -> void:
	if type == "tower":
		_tower(ci, w, d, ROOF[el])
		return
	var i := 4.0
	box(ci, 0, 0, 0, w, d, 4, Color("9b9484"))
	var south := func(a: float, z: float) -> Vector2: return p3(i + a, d - i, 4 + z)
	var east := func(a: float, z: float) -> Vector2: return p3(w - i, d - i - a, 4 + z)
	_panel(ci, east, d - i * 2, TALL - 4, mat, 0.3)
	_panel(ci, south, w - i * 2, TALL - 4, mat, 0.0)
	var n := int(w / 32)
	for k in n:
		var x := (k + 0.5) * (w - i * 2) / n
		if k == n / 2: _door(ci, south, x)
		else: _window(ci, south, x, 0.0)
	var m := int(d / 32)
	for k in m: _window(ci, east, (k + 0.5) * (d - i * 2) / m, 0.28)
	for k in n + 1: _post(ci, south, clampf(k * (w - i * 2) / n, 2, w - i * 2 - 2), TALL - 4, 0.0)
	for k in m + 1: _post(ci, east, clampf(k * (d - i * 2) / m, 2, d - i * 2 - 2), TALL - 4, 0.28)
	# shade thrown by the eaves
	for k in 4:
		for f: Array in [[south, w], [east, d]]: quad(ci, f[0].call(0, TALL - 9 - k * 2), f[0].call(f[1] - i * 2, TALL - 9 - k * 2), f[0].call(f[1] - i * 2, TALL - 4), f[0].call(0, TALL - 4), Color(0.08, 0.02, 0.04, 0.14), false)
	var c := w / 2
	if type == "guest":
		# Widened hospitality stone steps aligned with the red double doorway (even-bay door center at c + 15)
		var dc := c + 15.0
		box(ci, dc - 16, d, 0, 32, 6, 2.5, Color("b4ad9b"))
		quad(ci, p3(dc - 7, d, 2.7), p3(dc + 7, d, 2.7), p3(dc + 7, d + 5.8, 2.7), p3(dc - 7, d + 5.8, 2.7), Color("a63026"), false)
	else:
		box(ci, c - 13, d, 0, 26, 5, 2, Color("aaa392"))
	roof(ci, 0, 0, w, d, TALL + 1, d * 0.25 + 17, ROOF[el])
	if type in ["kitchen", "alchemy", "forge"]:
		box(ci, w * 0.68, d * 0.2, TALL + 16, 9, 9, 22, Color("8f6a52"))
		box(ci, w * 0.68 - 1.5, d * 0.2 - 1.5, TALL + 38, 12, 12, 3, Color("6d4a3a"))
	# a name board over the door
	var sign: Vector2 = south.call(w / 2 - i, TALL - 9)
	if type == "law":
		# Solemn Discipline Hall plaque: dark obsidian-crimson tablet with gilded balance-scales emblem (no text)
		Art.poly(ci, [sign + Vector2(-11, -10), sign + Vector2(11, 1), sign + Vector2(11, 9.5), sign + Vector2(-11, -1.5)], Color("3c1414"), Color("e3b85c"), 1.6)
		ci.draw_line(sign + Vector2(0, -3.5), sign + Vector2(0, 3.0), Color("f2d072"), 1.2)
		ci.draw_line(sign + Vector2(-5.5, -2.5), sign + Vector2(5.5, 2.5), Color("f2d072"), 1.2)
		# Twin carved stone drum-plinths (抱鼓石) & warm bronze braziers flanking the steps
		for side: float in [-1.0, 1.0]:
			var px := c + side * 19.0 - 3.5
			box(ci, px, d - 1, 0, 7, 6, 7, Color("7c7b74"))
			box(ci, px + 1, d, 7, 5, 4, 4, Color("5c5c58"))
			var embers := p3(px + 3.5, d + 2.0, 12.2)
			ci.draw_circle(embers, 3.6, Color("ff8c38", 0.34))
			ci.draw_circle(embers, 1.7, Color("ffe28a"))
	elif type == "guest":
		# Welcoming Guest Court (迎客院) emerald-jade hospitality plaque with gilded rim & cloud motif (no text)
		Art.poly(ci, [sign + Vector2(-11, -10), sign + Vector2(11, 1), sign + Vector2(11, 9), sign + Vector2(-11, -2)], Color("1d4e42"), Color("e8c060"), 1.6)
		ci.draw_circle(sign + Vector2(0, -0.5), 2.1, Color("f0cf72"))
		ci.draw_line(sign + Vector2(-5.5, -3.0), sign + Vector2(5.5, 2.2), Color("d9b252"), 1.0)
		# Flanking celadon ceramic welcome bamboo planters on either side of the doorway bay [65..93]
		var dc := c + 15.0
		for side: float in [-1.0, 1.0]:
			var px := dc + side * 20.0 - 4.0
			box(ci, px, d - 1, 0, 8, 7, 7, Color("5c8c84"))
			box(ci, px - 0.6, d - 1.6, 6.5, 9.2, 8.2, 1.8, Color("7ab0a6"))
			for b_i in 3:
				var bx := px + 2.2 + b_i * 1.9
				var by := d + 2.4
				var bh := 12.0 + (b_i % 2) * 4.5
				ci.draw_line(p3(bx, by, 8.0), p3(bx + (b_i - 1) * 0.8, by, 8.0 + bh), Color("3c763e"), 1.5)
				ci.draw_circle(p3(bx + (b_i - 1) * 1.5, by, 8.0 + bh), 2.3, Color("6ca854"))
	else:
		Art.poly(ci, [sign + Vector2(-9, -9), sign + Vector2(9, 0), sign + Vector2(9, 8), sign + Vector2(-9, -1)], Color("2b3d5c"), Color("e3b85c"), 1.4)
	# Hanging warm paper lanterns flanking the doorway beneath the south eaves.
	var lantern_xs: Array = [-30.0, -17.0, 17.0, 30.0] if type == "guest" else [-18.0, 18.0]
	for sx: float in lantern_xs:
		var lp: Vector2 = south.call(clampf(w / 2 - i + sx, 6.0, w - i * 2 - 6.0), TALL - 11.0)
		ci.draw_line(lp + Vector2(0, -6), lp + Vector2(0, -2), O, 1.0)
		Art.oval(ci, lp + Vector2(0, 1), Vector2(3.6, 4.4), O)
		Art.oval(ci, lp + Vector2(0, 1), Vector2(2.7, 3.5), Color("d6452c"))
		Art.oval(ci, lp + Vector2(-0.5, 0.6), Vector2(1.4, 2.2), Color("ffd47a"))
		ci.draw_line(lp + Vector2(0, 4.5), lp + Vector2(0, 7.2), Color("d9ae58"), 1.0)

static func _tower(ci: CanvasItem, w: float, d: float, col: Color) -> void:
	box(ci, 2, 2, 0, w - 4, d - 4, 6, Color("9b9484"))
	box(ci, 11, 11, 6, w - 22, d - 22, 44, Color("a9a596"))
	for k in range(12, 50, 7):
		ci.draw_line(p3(11, d - 11, k), p3(w - 11, d - 11, k), Color("7c7869"), 0.9)
		ci.draw_line(p3(w - 11, d - 11, k), p3(w - 11, 11, k), Color("5a564b"), 0.9)
	var face := func(a: float, z: float) -> Vector2: return p3(11 + a, d - 11, z)
	quad(ci, face.call(14, 6), face.call(28, 6), face.call(28, 28), face.call(14, 28), Color("4a1c12"))
	roof(ci, 11, 11, w - 22, d - 22, 48, 12, col, 9)
	box(ci, 19, 19, 56, w - 38, d - 38, 20, POST)
	quad(ci, p3(22, d - 19, 60), p3(w - 22, d - 19, 60), p3(w - 22, d - 19, 72), p3(22, d - 19, 72), Color("c9fff0"))
	quad(ci, p3(w - 19, d - 22, 60), p3(w - 19, 22, 60), p3(w - 19, 22, 72), p3(w - 19, d - 22, 72), Color("7fd9d0"))
	roof(ci, 19, 19, w - 38, d - 38, 76, 24, col, 8)
	ci.draw_circle(p3(w / 2, d / 2, 108), 6, O)
	ci.draw_circle(p3(w / 2, d / 2, 108), 4.6, Color("6fe0d6"))
	ci.draw_circle(p3(w / 2, d / 2, 108) + Vector2(-1.4, -1.6), 1.7, Color.WHITE)

static func pagoda(ci: CanvasItem) -> void:
	box(ci, -17, -17, 0, 34, 34, 5, Color("9b9484"))
	var z := 5.0
	for i in 4:
		var s := 22.0 - i * 3.6
		var h := 13.0 - i
		box(ci, -s / 2, -s / 2, z, s, s, h, Color("d9c08a"))
		for f in 2:
			var at := func(a: float, k: float) -> Vector2: return p3(a - s / 2, s / 2, z + k) if f == 0 else p3(s / 2, s / 2 - a, z + k)
			quad(ci, at.call(s * 0.34, 1), at.call(s * 0.66, 1), at.call(s * 0.66, h - 3), at.call(s * 0.34, h - 3), Color("7a2c1e").darkened(f * 0.3), false)
			for a: float in [1, s - 1]: ci.draw_line(at.call(a, 0), at.call(a, h), POST.darkened(f * 0.3), 1.8)
		roof(ci, -s / 2, -s / 2, s, s, z + h, 9 if i < 3 else 15, Color("3f7f74"), 6)
		z += h + 6
	ci.draw_line(Vector2(0, -z - 8), Vector2(0, -z - 17), O, 3.4)
	ci.draw_line(Vector2(0, -z - 8), Vector2(0, -z - 16), Color("f0c45c"), 1.8)

# --- cutaway ---

## One tile of wall round an open room, centred on the middle of its edge. side: n, w, s, e.
static func segment(ci: CanvasItem, side: String, mat: String) -> void:
	match side:
		"n":
			var at := func(a: float, z: float) -> Vector2: return p3(a - 16, 0, z)
			_panel(ci, at, 32, TALL, mat, 0.02)
			_post(ci, at, 0.5, TALL, 0.0)
			box(ci, -16, -4, TALL, 32, 4, 3, POST.lightened(0.12))
		"w":
			var at := func(a: float, z: float) -> Vector2: return p3(0, 16 - a, z)
			_panel(ci, at, 32, TALL, mat, 0.24)
			_post(ci, at, 31.5, TALL, 0.24)
			box(ci, -4, -16, TALL, 4, 32, 3, POST.lightened(0.12))
		"s": box(ci, -16, -4, 0, 32, 4, 8, (BODY[mat] as Color).darkened(0.12))
		"e": box(ci, -4, -16, 0, 4, 32, 8, (BODY[mat] as Color).darkened(0.12))

## A piece of the outer/courtyard wall. `mask` bits say which neighbours it joins: 1 north, 2 west, 4 south, 8 east.
static func rampart(ci: CanvasItem, mask: int) -> void:
	var plaster := Color("dfd5be")
	var plinth := Color("888274")
	var beam := Color("6e281d")
	var tile := Color("4f6474")
	var part := func(x: float, y: float, w: float, d: float) -> void:
		box(ci, x, y, 0, w, d, 30, plaster)
		# Dressed granite plinth along base (z = 0..7)
		quad(ci, p3(x, y + d, 0), p3(x + w, y + d, 0), p3(x + w, y + d, 7.5), p3(x, y + d, 7.5), plinth, false)
		quad(ci, p3(x + w, y + d, 0), p3(x + w, y, 0), p3(x + w, y, 7.5), p3(x + w, y + d, 7.5), plinth.darkened(0.28), false)
		ci.draw_line(p3(x, y + d, 7.5), p3(x + w, y + d, 7.5), plinth.lightened(0.18), 0.9)
		ci.draw_line(p3(x + w, y + d, 7.5), p3(x + w, y, 7.5), plinth.darkened(0.12), 0.9)
		# Lacquered timber top frieze band beneath tile eaves (z = 26..30)
		quad(ci, p3(x, y + d, 26.5), p3(x + w, y + d, 26.5), p3(x + w, y + d, 30), p3(x, y + d, 30), beam, false)
		quad(ci, p3(x + w, y + d, 26.5), p3(x + w, y, 26.5), p3(x + w, y, 30), p3(x + w, y + d, 30), beam.darkened(0.32), false)
	var cap := func(x: float, y: float, w: float, d: float, along_x: bool) -> void:
		box(ci, x, y, 30, w, d, 5.2, tile, false)
		if along_x:
			for k in range(0, int(w), 4):
				ci.draw_line(p3(x + k, y + d, 30), p3(x + k, y + d, 35.2), tile.darkened(0.5), 1.1)
				ci.draw_line(p3(x + k, y + d, 35.2), p3(x + k, y, 35.2), tile.darkened(0.25), 1.0)
			ci.draw_line(p3(x, y + d / 2, 38.4), p3(x + w, y + d / 2, 38.4), O, 4.8)
			ci.draw_line(p3(x, y + d / 2, 38.4), p3(x + w, y + d / 2, 38.4), tile.lightened(0.28), 2.8)
		else:
			for k in range(0, int(d), 4):
				ci.draw_line(p3(x + w, y + k, 30), p3(x + w, y + k, 35.2), tile.darkened(0.6), 1.1)
				ci.draw_line(p3(x + w, y + k, 35.2), p3(x, y + k, 35.2), tile.darkened(0.25), 1.0)
			ci.draw_line(p3(x + w / 2, y, 38.4), p3(x + w / 2, y + d, 38.4), O, 4.8)
			ci.draw_line(p3(x + w / 2, y, 38.4), p3(x + w / 2, y + d, 38.4), tile.lightened(0.18), 2.8)
	if mask == 5:
		part.call(-4, -16, 8, 32)
		# Suzhou diamond lattice garden window (花窗) on straight N-S courtyard wall
		quad(ci, p3(4.1, -6, 12), p3(4.1, 6, 12), p3(4.1, 6, 22), p3(4.1, -6, 22), Color("28343c"), true)
		ci.draw_line(p3(4.2, -6, 17), p3(4.2, 0, 22), Color("d6cbb2"), 1.0)
		ci.draw_line(p3(4.2, 0, 22), p3(4.2, 6, 17), Color("d6cbb2"), 1.0)
		ci.draw_line(p3(4.2, 6, 17), p3(4.2, 0, 12), Color("d6cbb2"), 1.0)
		ci.draw_line(p3(4.2, 0, 12), p3(4.2, -6, 17), Color("d6cbb2"), 1.0)
		cap.call(-7, -16, 14, 32, false)
		return
	if mask == 10:
		part.call(-16, -4, 32, 8)
		# Suzhou diamond lattice garden window (花窗) on straight W-E courtyard wall
		quad(ci, p3(-6, 4.1, 12), p3(6, 4.1, 12), p3(6, 4.1, 22), p3(-6, 4.1, 22), Color("2f3e46"), true)
		ci.draw_line(p3(-6, 4.2, 17), p3(0, 4.2, 22), Color("ece2cb"), 1.0)
		ci.draw_line(p3(0, 4.2, 22), p3(6, 4.2, 17), Color("ece2cb"), 1.0)
		ci.draw_line(p3(6, 4.2, 17), p3(0, 4.2, 12), Color("ece2cb"), 1.0)
		ci.draw_line(p3(0, 4.2, 12), p3(-6, 4.2, 17), Color("ece2cb"), 1.0)
		cap.call(-16, -7, 32, 14, true)
		return
	if mask & 1:
		part.call(-4, -16, 8, 13)
		cap.call(-7, -16, 14, 13, false)
	if mask & 2:
		part.call(-16, -4, 13, 8)
		cap.call(-16, -7, 13, 14, true)
	# Corner, junction, or gatepost pillar with carved stone base & crimson timber collar
	box(ci, -7, -7, 0, 14, 14, 7.5, plinth)
	box(ci, -6, -6, 7.5, 12, 12, 21.5, plaster.darkened(0.04))
	box(ci, -6.4, -6.4, 29, 12.8, 12.8, 4.5, beam)
	roof(ci, -7, -7, 14, 14, 33.5, 9.5, tile, 4)
	var is_gatepost: bool = mask in [0, 1, 2, 4, 8]
	if is_gatepost:
		# Glowing imperial palace gate-lantern (宫灯) crowning gatepost openings
		var top_p := p3(0, 0, 44.5)
		ci.draw_line(top_p + Vector2(0, 2.0), top_p + Vector2(0, -1.0), O, 2.2)
		Art.oval(ci, top_p + Vector2(0, -5.0), Vector2(4.4, 5.2), Color("ff9e38", 0.30))
		Art.poly(ci, [top_p + Vector2(-3.2, -1.8), top_p + Vector2(-4.0, -5.2), top_p + Vector2(-2.6, -8.4), top_p + Vector2(2.6, -8.4), top_p + Vector2(4.0, -5.2), top_p + Vector2(3.2, -1.8)], Color("d84628"), Color("22120c"), 1.0)
		Art.oval(ci, top_p + Vector2(0, -5.0), Vector2(2.3, 2.7), Color("ffe182"))
		Art.poly(ci, [top_p + Vector2(-4.6, -8.4), top_p + Vector2(0, -11.4), top_p + Vector2(4.6, -8.4)], Color("d9ae58"), O, 0.8)
	else:
		# Gilded bronze lotus finial pearl crowning courtyard corner & T-junction pillars
		var fp := p3(0, 0, 44.0)
		ci.draw_circle(fp, 3.0, O)
		ci.draw_circle(fp, 2.1, Color("e8bf5c"))
		ci.draw_circle(fp + Vector2(-0.6, -0.7), 0.8, Color("fff3c4"))
	if mask & 4:
		part.call(-4, 3, 8, 13)
		cap.call(-7, 3, 14, 13, false)
	if mask & 8:
		part.call(3, -4, 13, 8)
		cap.call(3, -7, 13, 14, true)

# --- floors ---

const PAVE := {"slate": Color("7b8296"), "jade": Color("3f8a80"), "jadeway": Color("3f8a80"), "sand": Color("cbb98c"), "carpet": Color("9c2620"),
	"timber": Color("98683c"), "brick": Color("a45a42"), "stone": Color("8f8b7e"), "bronze": Color("a78445")}

static func paving(ci: CanvasItem, kind: String) -> void:
	var c: Color = PAVE[kind]
	var sq := func(x: float, y: float, w: float, d: float, col: Color) -> void:
		var x1 := minf(x + w, 16.4)
		var y1 := minf(y + d, 16.4)
		x = maxf(x, -16.4)
		y = maxf(y, -16.4)
		if x1 > x and y1 > y: quad(ci, p3(x, y), p3(x1, y), p3(x1, y1), p3(x, y1), col, false)
	sq.call(-18, -18, 36, 36, c.darkened(0.36))
	match kind:
		"timber":
			for k in 4:
				sq.call(-18, -16 + k * 8 + 0.6, 36, 7.0, c.lightened((k * 7 % 4) * 0.05))
				var x := -16.0 + k * 11 % 32
				ci.draw_line(p3(x, -16 + k * 8), p3(x, -8 + k * 8), c.darkened(0.45), 1.1)
		"brick":
			for y in 4:
				for x in 2: sq.call(-16 + x * 16 + (y % 2) * 8 - 8 + 0.6, -16 + y * 8 + 0.6, 14.8, 6.8, c.lightened(((x + y) % 2) * 0.08))
				sq.call(16 + (y % 2) * 8 - 8 + 0.6, -16 + y * 8 + 0.6, 14.8, 6.8, c.lightened((y % 2) * 0.08))
		"carpet":
			sq.call(-18, -18, 36, 36, c)
			for k in range(-16, 16, 4): ci.draw_line(p3(-17, k), p3(17, k), c.lightened(0.09), 1)
			# Gilded imperial runner hem lines along the tile edges
			ci.draw_line(p3(-17, -14.5), p3(17, -14.5), Color("d9a94e", 0.65), 1.2)
			ci.draw_line(p3(-17, 14.5), p3(17, 14.5), Color("d9a94e", 0.65), 1.2)
			quad(ci, p3(0, -10), p3(10, 0), p3(0, 10), p3(-10, 0), Color("d29a3f"), false)
			quad(ci, p3(0, -7), p3(7, 0), p3(0, 7), p3(-7, 0), c.darkened(0.15), false)
			disc(ci, 0, 0, 0, 3, Color("e6bd62"))
		"jade", "jadeway", "bronze":
			sq.call(-15.2, -15.2, 30.4, 30.4, c)
			# Subtle translucent mineral specular corner sheen
			Art.poly(ci, [p3(-14.6, -14.6), p3(6.0, -14.6), p3(-14.6, 6.0)], c.lightened(0.16))
			ring(ci, 0, 0, 0, 11, c.lightened(0.30), 1.6)
			ring(ci, 0, 0, 0, 6, c.darkened(0.25), 1.4)
			for q: Vector2 in [Vector2(-13, -13), Vector2(13, -13), Vector2(13, 13), Vector2(-13, 13)]: disc(ci, q.x, q.y, 0, 2, c.lightened(0.32))
			ci.draw_line(p3(-15, 15), p3(-15, -15), c.lightened(0.38), 1.1)
			ci.draw_line(p3(-15, -15), p3(15, -15), c.lightened(0.32), 1.0)
		_:
			for y in 2:
				for x in 2:
					var base := c.lightened(((x * 3 + y * 5) % 3) * 0.05)
					sq.call(-16 + x * 16 + 0.6, -16 + y * 16 + 0.6, 14.8, 14.8, base)
					ci.draw_line(p3(-15 + x * 16, -15 + y * 16), p3(-1 + x * 16, -15 + y * 16), base.lightened(0.26), 1.0)
					ci.draw_line(p3(-15 + x * 16, -15 + y * 16), p3(-15 + x * 16, -1 + y * 16), base.lightened(0.18), 0.9)
					ci.draw_line(p3(-1 + x * 16, -14 + y * 16), p3(-1 + x * 16, -1 + y * 16), base.darkened(0.24), 0.9)
					ci.draw_line(p3(-12 + x * 16, -6 + y * 16), p3(-7 + x * 16, -9 + y * 16), base.darkened(0.16), 0.85)

## Carved Ming wooden bed (雕花木床) fitting `b` cleanly under sleeping characters (deck top at z = 7.2).
static func bed(ci: CanvasItem, b: Rect2, quilt_col: Color, pillow_col := Color("f3ebd6"), wood := Color("6e3c22")) -> void:
	var x := b.position.x
	var y := b.position.y
	var bw := b.size.x
	var bd := b.size.y
	var gold := Color("d6ad56")
	var dark_w := wood.darkened(0.28)
	var linen := Color("ede4cd")
	var inset := minf(1.5, bw * 0.08)

	# 1. Soft grounded shadow beneath the four legs
	quad(ci, p3(x - 1.0, y + 0.5, 0.1), p3(x + bw + 1.6, y + 0.5, 0.1), p3(x + bw + 1.6, y + bd + 1.6, 0.1), p3(x - 1.0, y + bd + 1.6, 0.1), Color(0.05, 0.03, 0.02, 0.28), false)

	# 2. Four carved corner legs (back-to-front painter's order) with bronze foot ferrules on front posts
	var lw := minf(2.8, bw * 0.16)
	for leg: Vector2 in [Vector2(x + 0.4, y + 0.4), Vector2(x + bw - lw - 0.4, y + 0.4), Vector2(x + 0.4, y + bd - lw - 0.4), Vector2(x + bw - lw - 0.4, y + bd - lw - 0.4)]:
		if leg.y > y + bd * 0.5:
			box(ci, leg.x, leg.y, 0.0, lw, lw, 0.9, gold.darkened(0.25))
			box(ci, leg.x, leg.y, 0.9, lw, lw, 2.1, dark_w)
		else:
			box(ci, leg.x, leg.y, 0.0, lw, lw, 3.0, dark_w)

	# 3. Carved hardwood apron frame (z = 2.6..7.2) with recessed waist molding on visible south & east faces
	box(ci, x, y, 2.6, bw, bd, 4.6, wood)
	if bw > 10.0:
		quad(ci, p3(x + 2.4, y + bd + 0.1, 3.9), p3(x + bw - 2.4, y + bd + 0.1, 3.9), p3(x + bw - 2.4, y + bd + 0.1, 5.9), p3(x + 2.4, y + bd + 0.1, 5.9), dark_w.darkened(0.18), false)
		ci.draw_line(p3(x + 2.6, y + bd + 0.15, 5.8), p3(x + bw - 2.6, y + bd + 0.15, 5.8), Color(gold, 0.65), 0.9)
	quad(ci, p3(x + bw + 0.1, y + 3.0, 3.9), p3(x + bw + 0.1, y + bd - 3.0, 3.9), p3(x + bw + 0.1, y + bd - 3.0, 5.9), p3(x + bw + 0.1, y + 3.0, 5.9), dark_w.darkened(0.35), false)
	ci.draw_line(p3(x + bw + 0.15, y + 3.2, 5.8), p3(x + bw + 0.15, y + bd - 3.2, 5.8), Color(gold, 0.42), 0.9)

	# 4. Crisp inset woven sleeping mat / linen under-sheet (z = 7.25)
	quad(ci, p3(x + inset, y + 2.2, 7.25), p3(x + bw - inset, y + 2.2, 7.25), p3(x + bw - inset, y + bd - 2.0, 7.25), p3(x + inset, y + bd - 2.0, 7.25), linen, false)
	# Subtle woven mat lines near head area
	for my: float in [4.5, 8.0, 11.5]:
		if my < bd - 4.0:
			ci.draw_line(p3(x + inset + 0.8, y + my, 7.3), p3(x + bw - inset - 0.8, y + my, 7.3), linen.darkened(0.14), 0.7)

	# 5. Sleek carved Ming headboard rail (y + 0.3..2.5, z = 7.2..10.6) drawn in strict +x order
	var hb_d := 2.2
	var pw_post := minf(2.4, bw * 0.14)
	var rail_w := maxf(4.0, bw - pw_post * 2.0)
	box(ci, x, y + 0.2, 7.2, pw_post, hb_d + 0.2, 4.4, wood.lightened(0.12))
	ci.draw_circle(p3(x + pw_post * 0.5, y + 1.3, 12.0), 1.1, gold)
	box(ci, x + pw_post, y + 0.3, 7.2, rail_w, hb_d, 3.4, wood.lightened(0.06))
	if rail_w > 6.0:
		quad(ci, p3(x + pw_post + 1.0, y + 0.3 + hb_d + 0.08, 8.0), p3(x + bw - pw_post - 1.0, y + 0.3 + hb_d + 0.08, 8.0), p3(x + bw - pw_post - 1.0, y + 0.3 + hb_d + 0.08, 9.7), p3(x + pw_post + 1.0, y + 0.3 + hb_d + 0.08, 9.7), wood.darkened(0.16), false)
		ci.draw_line(p3(x + pw_post + 1.2, y + 0.3 + hb_d + 0.12, 9.6), p3(x + bw - pw_post - 1.2, y + 0.3 + hb_d + 0.12, 9.6), Color(gold, 0.72), 0.9)
	box(ci, x + bw - pw_post, y + 0.2, 7.2, pw_post, hb_d + 0.2, 4.4, wood.lightened(0.12))
	ci.draw_circle(p3(x + bw - pw_post * 0.5, y + 1.3, 12.0), 1.1, gold)

	# 6. Plump embroidered silk bolster pillow (y + 3.4..10.6, z = 7.25..10.65)
	var p_in := clampf(bw * 0.12, 1.8, 3.2)
	var pil_w := maxf(6.0, bw - p_in * 2.0)
	var pil_y := y + 3.4
	var pil_d := minf(7.4, bd * 0.20)
	quad(ci, p3(x + p_in - 0.4, pil_y + 0.6, 7.3), p3(x + p_in + pil_w + 0.6, pil_y + 0.6, 7.3), p3(x + p_in + pil_w + 0.6, pil_y + pil_d + 0.9, 7.3), p3(x + p_in - 0.4, pil_y + pil_d + 0.9, 7.3), Color(0.1, 0.06, 0.04, 0.20), false)
	box(ci, x + p_in, pil_y, 7.25, pil_w, pil_d, 3.3, pillow_col)
	# Soft crowned bolster ridge highlight & embroidered end caps
	quad(ci, p3(x + p_in + 1.2, pil_y + pil_d * 0.22, 10.65), p3(x + p_in + pil_w - 1.2, pil_y + pil_d * 0.22, 10.65), p3(x + p_in + pil_w - 1.2, pil_y + pil_d * 0.56, 10.65), p3(x + p_in + 1.2, pil_y + pil_d * 0.56, 10.65), pillow_col.lightened(0.18), false)
	var cap_w := minf(1.8, pil_w * 0.16)
	quad(ci, p3(x + p_in + 0.2, pil_y + 0.3, 10.62), p3(x + p_in + cap_w, pil_y + 0.3, 10.62), p3(x + p_in + cap_w, pil_y + pil_d - 0.3, 10.62), p3(x + p_in + 0.2, pil_y + pil_d - 0.3, 10.62), quilt_col.lightened(0.12), false)
	quad(ci, p3(x + p_in + pil_w - cap_w, pil_y + 0.3, 10.62), p3(x + p_in + pil_w - 0.2, pil_y + 0.3, 10.62), p3(x + p_in + pil_w - 0.2, pil_y + pil_d - 0.3, 10.62), p3(x + p_in + pil_w - cap_w, pil_y + pil_d - 0.3, 10.62), quilt_col.lightened(0.12), false)

	# 7. Layered silk brocade quilt with folded-back cotton lapel cuff (被头) & quilted stitching
	var q_x := x + inset
	var q_w := bw - inset * 2.0
	var q_y := y + minf(12.2, bd * 0.32)
	var q_end := y + bd - 2.3
	var q_d := maxf(8.0, q_end - q_y)
	var cuff_d := minf(3.8, q_d * 0.18)
	# Folded ivory inner cotton cuff at top of quilt
	box(ci, q_x, q_y, 7.25, q_w, cuff_d, 3.3, Color("f4ecd8"))
	# Main brocade quilt body
	box(ci, q_x, q_y + cuff_d - 0.4, 7.25, q_w, q_d - cuff_d + 0.4, 3.1, quilt_col)
	# Pillowy sheen highlight along center-left crest of quilt
	quad(ci, p3(q_x + q_w * 0.16, q_y + cuff_d + 0.4, 10.42), p3(q_x + q_w * 0.56, q_y + cuff_d + 0.4, 10.42), p3(q_x + q_w * 0.56, q_end - 1.2, 10.42), p3(q_x + q_w * 0.16, q_end - 1.2, 10.42), quilt_col.lightened(0.28), false)
	# Subtle quilted cross-stitch seams across top face
	var seam_c := Color(quilt_col.darkened(0.32), 0.55)
	var body_len := q_end - (q_y + cuff_d)
	if body_len > 10.0:
		for k in 2:
			var sy := q_y + cuff_d + body_len * (0.32 + k * 0.34)
			ci.draw_line(p3(q_x + 1.0, sy, 10.45), p3(q_x + q_w - 1.0, sy, 10.45), seam_c, 0.8)
	# Gilded brocade hem trim near foot of quilt
	var hem_y := q_end - 3.6
	if hem_y > q_y + cuff_d + 2.0:
		quad(ci, p3(q_x + 0.6, hem_y, 10.44), p3(q_x + q_w - 0.6, hem_y, 10.44), p3(q_x + q_w - 0.6, hem_y + 1.5, 10.44), p3(q_x + 0.6, hem_y + 1.5, 10.44), Color(gold, 0.72), false)

	# 8. Low carved footboard rail (床尾栏) & twin foot corner posts in strict +x order
	var fb_d := 1.9
	box(ci, x, y + bd - fb_d - 0.1, 7.2, pw_post, fb_d + 0.1, 3.3, wood.lightened(0.10))
	ci.draw_circle(p3(x + pw_post * 0.5, y + bd - fb_d * 0.5, 10.9), 1.0, gold)
	box(ci, x + pw_post, y + bd - fb_d, 7.2, rail_w, fb_d, 2.3, wood.lightened(0.04))
	box(ci, x + bw - pw_post, y + bd - fb_d - 0.1, 7.2, pw_post, fb_d + 0.1, 3.3, wood.lightened(0.10))
	ci.draw_circle(p3(x + bw - pw_post * 0.5, y + bd - fb_d * 0.5, 10.9), 1.0, gold)

## Pulled-up sleeping quilt (drawn centered on the bed's foot at z = 0..6, y = -28..0).
static func quilt(ci: CanvasItem, wide: float, alt: bool) -> void:
	var col := Color("3a6a9c") if alt else Color("b04a38")
	var gold := Color("d6ad56")
	var hw := wide * 0.5
	# Folded ivory cotton lapel cuff near chest (y = -28..-24)
	box(ci, -hw, -28.0, 0.0, wide, 4.2, 6.2, Color("f4ecd8"))
	# Main quilted blanket draped over the sleeper (y = -24.2..0)
	box(ci, -hw, -24.2, 0.0, wide, 24.2, 6.0, col)
	# Soft raised body ridge highlight along center of blanket
	quad(ci, p3(-hw * 0.45, -23.4, 6.08), p3(hw * 0.35, -23.4, 6.08), p3(hw * 0.35, -1.5, 6.08), p3(-hw * 0.45, -1.5, 6.08), col.lightened(0.30), false)
	# Subtle quilting stitch lines & gilded foot hem
	var seam := Color(col.darkened(0.30), 0.55)
	for sy: float in [-16.5, -9.5]:
		ci.draw_line(p3(-hw + 1.0, sy, 6.12), p3(hw - 1.0, sy, 6.12), seam, 0.9)
	quad(ci, p3(-hw + 0.8, -4.6, 6.12), p3(hw - 0.8, -4.6, 6.12), p3(hw - 0.8, -2.8, 6.12), p3(-hw + 0.8, -2.8, 6.12), Color(gold, 0.78), false)

## Woven bamboo/reed sleeping mat with rolled straw bolster for sleepers without a bed (y = -46..+2).
static func mat(ci: CanvasItem) -> void:
	var straw := Color("c9ac6a")
	var cloth := Color("5b7862")
	box(ci, -13.0, -46.0, 0.0, 26.0, 48.0, 1.5, straw)
	# Cloth border binding at head & foot
	quad(ci, p3(-13.0, -46.0, 1.58), p3(13.0, -46.0, 1.58), p3(13.0, -43.5, 1.58), p3(-13.0, -43.5, 1.58), cloth, false)
	quad(ci, p3(-13.0, -0.5, 1.58), p3(13.0, -0.5, 1.58), p3(13.0, 2.0, 1.58), p3(-13.0, 2.0, 1.58), cloth, false)
	# Woven reed slats
	for i in 7:
		var ry := -39.0 + i * 5.6
		ci.draw_line(p3(-12.0, ry, 1.56), p3(12.0, ry, 1.56), straw.darkened(0.24), 0.8)
	# Rolled bolster pillow at head of mat
	box(ci, -9.5, -42.5, 1.5, 19.0, 6.2, 2.8, Color("dfd2b2"))

## What lies inside a room's footprint, drawn from its top corner.
static func inside(ci: CanvasItem, r: Dictionary) -> void:
	var def: Dictionary = Data.ROOMS[r.type]
	var w: float = def.w * 32.0
	var d: float = def.h * 32.0
	var wood := Color("7d4d2c")
	if not r.done:
		quad(ci, p3(1, 1), p3(w - 1, 1), p3(w - 1, d - 1), p3(1, d - 1), Color("97713f"))
		for k in range(8, int(w), 12): ci.draw_line(p3(k, 3), p3(k, d - 3), Color("7d5a31"), 1.2)
		var c := (BODY[r.mat] as Color)
		for q: Array in [[Vector2(4, 4), Vector2(w - 4, 4)], [Vector2(4, 4), Vector2(4, d - 4)], [Vector2(w - 4, 4), Vector2(w - 4, d - 4)], [Vector2(4, d - 4), Vector2(w - 4, d - 4)]]:
			rod(ci, Vector3(q[0].x, q[0].y, 0), Vector3(q[0].x, q[0].y, 34), c.darkened(0.15), 3.4)
			rod(ci, Vector3(q[1].x, q[1].y, 0), Vector3(q[1].x, q[1].y, 34), c.darkened(0.15), 3.4)
			rod(ci, Vector3(q[0].x, q[0].y, 32), Vector3(q[1].x, q[1].y, 32), c, 3)
		box(ci, w * 0.4, d * 0.4, 0, 22, 10, 6, wood)
		box(ci, w * 0.4 + 3, d * 0.4 + 1, 6, 18, 8, 5, wood.lightened(0.12))
		return
	if r.type in ["field", "garden"]:
		_plot(ci, r, w, d)
		return
	for y in def.h:
		for x in def.w:
			ci.draw_set_transform(p3(x * 32 + 16, y * 32 + 16), 0, Vector2.ONE)
			paving(ci, r.mat)
	ci.draw_set_transform(Vector2.ZERO)
	match r.type:
		"dorm", "long":
			# As many beds as the room counts, where `Beds` puts the sleepers.
			var n := Works.seats(r)
			for i in n:
				var b := Beds.place(r.type, n, i)
				bed(ci, b, Color("3a6a9c") if i % 3 == 0 else Color("b04a38"))
		"kitchen":
			box(ci, w - 42, 6, 0, 36, 22, 16, Color("a89f8c"))
			disc(ci, w - 24, 17, 17, 10, Color("2a2623"))
			disc(ci, w - 24, 17, 18, 7.5, Color("f1e8cd"))
			quad(ci, p3(w - 31, 28, 2), p3(w - 17, 28, 2), p3(w - 17, 28, 10), p3(w - 31, 28, 10), Color("f58f2e"))
			box(ci, 8, 8, 0, 34, 16, 13, wood)
			for k in 3: disc(ci, 15 + k * 10, 16, 14, 3.6, [Color("d8583a"), Color("77a84a"), Color("efe3c0")][k])
		"hall":
			for q: Array in [[38.0, 2.4], [28.0, 1.6], [15.0, 2.0]]: ring(ci, w / 2, d / 2, 0, q[0], Color("f0c45c"), q[1])
			for k in 8: ci.draw_line(p3(w / 2 + cos(k * TAU / 8) * 28, d / 2 + sin(k * TAU / 8) * 28), p3(w / 2 + cos(k * TAU / 8) * 38, d / 2 + sin(k * TAU / 8) * 38), Color("f0c45c"), 1.6)
			for q: Vector2 in [Vector2(22, 48), Vector2(74, 48)]:
				disc(ci, q.x, q.y, 0, 10, O)
				disc(ci, q.x, q.y, 3, 9, Color("c2452f"))
				disc(ci, q.x, q.y, 4, 5, Color("e0774a"))
			box(ci, w / 2 - 16, 6, 0, 32, 10, 12, wood)
			box(ci, w / 2 - 4, 8, 12, 8, 6, 6, Color("b99142"))
		"alchemy":
			disc(ci, w / 2, d / 2, 0, 26, Color(0.1, 0.03, 0.02, 0.35))
			for a: float in [0.6, 2.2, 3.8]: rod(ci, Vector3(w / 2 + cos(a) * 13, d / 2 + sin(a) * 13, 0), Vector3(w / 2 + cos(a) * 11, d / 2 + sin(a) * 11, 12), Color("8a6a30"), 4)
			var m := p3(w / 2, d / 2, 19)
			Art.oval(ci, m, Vector2(21, 15), O)
			Art.oval(ci, m, Vector2(19.6, 13.6), Color("9c7a3a"))
			Art.oval(ci, m + Vector2(-5, -1), Vector2(10, 9), Color("cda257"))
			Art.oval(ci, m + Vector2(0, -9), Vector2(16, 6.6), O)
			Art.oval(ci, m + Vector2(0, -9), Vector2(14, 5.2), Color("f2882c"))
			Art.oval(ci, m + Vector2(0, -9), Vector2(8, 2.8), Color("ffe58c"))
			box(ci, 7, 7, 0, 26, 12, 26, wood)
			for k in 6: ci.draw_circle(p3(11 + (k % 3) * 8, 19, 7 + k / 3 * 11), 2.4, [Color("77a84a"), Color("d8583a"), Color("e8d9a8")][k % 3])
		"library":
			for x: float in [7, w - 37]:
				box(ci, x, 6, 0, 30, 11, 36, wood)
				for k in 12: box(ci, x + 3 + (k % 4) * 6.4, 16.4, 4 + k / 4 * 11, 4.6, 0.8, 8, [Color("e9dcb4"), Color("3f6f94"), Color("a8452f"), Color("d3b064")][(k * 5 + int(x)) % 4], false)
			box(ci, w / 2 - 20, d / 2, 0, 40, 18, 12, wood.lightened(0.1))
			box(ci, w / 2 - 9, d / 2 + 4, 12, 18, 9, 1.4, Color("f3ead0"), false)
			ci.draw_circle(p3(w / 2 + 14, d / 2 + 7, 17), 3, Color("ffcf6a"))
		"yard":
			ring(ci, w / 2, d / 2 + 8, 0, 30, Color("d9c99a"), 2.4)
			for x: float in [26, w - 26]:
				rod(ci, Vector3(x, 24, 0), Vector3(x, 24, 34), wood, 5)
				rod(ci, Vector3(x - 11, 24, 24), Vector3(x + 11, 24, 24), wood, 3.6)
				ci.draw_circle(p3(x, 24, 38), 6, O)
				ci.draw_circle(p3(x, 24, 38), 5, Color("d9bd7c"))
			box(ci, w / 2 - 18, 6, 0, 36, 6, 10, wood)
			for k in 5: rod(ci, Vector3(w / 2 - 14 + k * 7, 9, 8), Vector3(w / 2 - 12 + k * 7, 7, 34), Color("dfe6e8") if k % 2 else Color("9c3426"), 1.6)
		"infirmary":
			for x: float in [12, w - 36]:
				bed(ci, Rect2(x, 12, 24, 44), Color("538c72"), Color("e8f2e8"), wood)
			box(ci, w / 2 - 9, 5, 0, 18, 10, 28, wood)
			for k in 6: ci.draw_circle(p3(w / 2 - 5 + (k % 3) * 5, 15, 8 + k / 3 * 11), 2, [Color("77a84a"), Color("d8583a"), Color("e8d9a8")][k % 3])
		"forge":
			box(ci, w - 40, 7, 0, 32, 26, 20, Color("7a6a60"))
			quad(ci, p3(w - 34, 33, 3), p3(w - 16, 33, 3), p3(w - 16, 33, 14), p3(w - 34, 33, 14), Color("ff9a30"))
			quad(ci, p3(w - 30, 33, 4), p3(w - 20, 33, 4), p3(w - 20, 33, 10), p3(w - 30, 33, 10), Color("ffe58c"), false)
			box(ci, w / 2 - 11, d / 2 + 4, 0, 16, 14, 8, wood.darkened(0.2))
			box(ci, w / 2 - 15, d / 2 + 6, 8, 26, 10, 6, Color("5d6472"))
			box(ci, 8, d - 34, 0, 16, 16, 11, Color("6a4a30"))
			disc(ci, 16, d - 26, 11, 7, Color("4f94d4"))
			box(ci, 7, 6, 0, 34, 6, 12, wood)
			for k in 4: rod(ci, Vector3(12 + k * 8, 9, 10), Vector3(14 + k * 8, 7, 34), Color("dfe6e8"), 2)
		"loom":
			box(ci, 10, 10, 0, 34, 18, 9, wood)
			for x: float in [11, 42]: rod(ci, Vector3(x, 12, 9), Vector3(x, 12, 34), wood.lightened(0.1), 3)
			quad(ci, p3(13, 12, 12), p3(40, 12, 12), p3(40, 12, 32), p3(13, 12, 32), Color("3f6f94"))
			for k in 4: ci.draw_line(p3(16 + k * 7, 12, 12), p3(16 + k * 7, 12, 32), Color("d9a94e"), 1)
			rod(ci, Vector3(w - 22, 14, 0), Vector3(w - 22, 14, 30), wood, 3)
			rod(ci, Vector3(w - 36, 14, 26), Vector3(w - 8, 14, 26), wood, 3)
			quad(ci, p3(w - 33, 14, 6), p3(w - 11, 14, 6), p3(w - 13, 14, 25), p3(w - 31, 14, 25), Color("a2452f"))
			for k in 3: box(ci, w - 38 + k * 11, d - 20, 0, 9, 10, 6, [Color("a9764a"), Color("c9b58c"), Color("7a5a3c")][k])
		"treasury":
			for q: Array in [[8, 8, "a8452f"], [w - 28, 10, "3f6f94"]]:
				box(ci, q[0], q[1], 0, 20, 14, 10, Color(q[2]))
				box(ci, q[0], q[1], 10, 20, 14, 4, Color(q[2]).lightened(0.15))
				ci.draw_circle(p3(q[0] + 10, q[1] + 14, 9), 2, Color("f2c355"))
			for k in 7: ci.draw_circle(p3(w / 2 - 8 + (k * 5) % 17, d / 2 + 6 + (k * 7) % 11, 2), 2.6, Color("7fd8d2") if k % 2 else Color("f2c355"))
		"depot":
			# Storehouse & Larder (货仓, 3x2: w=96, d=64). Every piece respects cutaway wall clearance (z <= y, z <= x, x <= w-12, y <= d-12).
			# Low cedar dunnage pallets under back cargo zone & front-left grain zone (center aisle left open to doorway).
			box(ci, 13, 14, 0, 36, 15, 1.6, Color("6c4628"))
			box(ci, 14, 37, 0, 24, 15, 1.4, Color("7d5532"))
			# Back-left: banded timber supply crates with diagonal cross-bracing & stacked bronze-bound chest.
			box(ci, 14, 15, 1.6, 17, 12, 10.4, Color("8d5d36"))
			ci.draw_line(p3(15.2, 27.1, 2.4), p3(29.8, 27.1, 11.2), Color("623e22"), 1.2)
			ci.draw_line(p3(29.8, 27.1, 2.4), p3(15.2, 27.1, 11.2), Color("623e22"), 1.2)
			box(ci, 17.0, 17.0, 12.0, 11.5, 8.5, 4.2, Color("a67644"))
			ci.draw_circle(p3(22.7, 25.6, 13.9), 1.3, Color("e6bd56"))
			box(ci, 33, 15.5, 1.6, 15, 12, 9.4, Color("7a4e2c"))
			ci.draw_line(p3(34.2, 27.6, 6.2), p3(46.8, 27.6, 6.2), Color("4f321c"), 1.3)
			# Wooden hooped grain barrel (米缸) with pale rice brim & bamboo scoop beside crates.
			for bz: float in [0.0, 2.5, 5.0, 7.5, 9.8]:
				disc(ci, 54.5, 20.5, bz, 5.2, Color("6e4424") if bz in [2.5, 7.5] else Color("8c5c34"))
			disc(ci, 54.5, 20.5, 10.4, 4.2, Color("ebe0bc"))
			rod(ci, Vector3(53.0, 20.0, 10.5), Vector3(57.2, 18.8, 13.8), Color("c89d58"), 1.4)
			# Back-right: Larder provision table (膳食案) with glazed crocks, bamboo steamer, and quartermaster ledger.
			box(ci, 62, 16, 0, 22, 12, 9.5, wood)
			quad(ci, p3(63.2, 17.0, 9.7), p3(82.8, 17.0, 9.7), p3(82.8, 26.8, 9.7), p3(63.2, 26.8, 9.7), wood.lightened(0.16), false)
			# Two glazed ceramic provision crocks (陶坛) tied with crimson cloth caps
			for jx: float in [66.5, 72.5]:
				disc(ci, jx, 20.0, 10.0, 2.8, Color("3c6b66"))
				disc(ci, jx, 20.0, 12.2, 2.5, Color("4c847c"))
				disc(ci, jx, 20.0, 13.6, 2.1, Color("b43c2c"))
			# Tiered bamboo steamer basket (蒸笼) for warm rations
			disc(ci, 79.0, 20.5, 10.0, 3.2, Color("bfa064"))
			disc(ci, 79.0, 20.5, 12.2, 3.2, Color("d4b87c"))
			disc(ci, 79.0, 20.5, 13.8, 2.6, Color("e6cfa0"))
			# Open ledger scroll & ink dot on front corner of table
			quad(ci, p3(65.0, 23.0, 9.8), p3(72.0, 23.0, 9.8), p3(72.0, 26.5, 9.8), p3(65.0, 26.5, 9.8), Color("f2ead2"), false)
			ci.draw_circle(p3(74.8, 24.8, 9.9), 1.1, Color("262220"))
			# Center aisle woven runner & brass balance scale pad leading to doorway
			quad(ci, p3(42, 33, 0.4), p3(54, 33, 0.4), p3(54, 52, 0.4), p3(42, 52, 0.4), Color("9e8558", 0.72), false)
			box(ci, 44.5, 35.0, 0.5, 7.0, 6.0, 2.2, Color("5a442e"))
			disc(ci, 48.0, 38.0, 2.9, 2.0, Color("d8ab54"))
			# Front-left: stacked plump tied burlap grain sacks (米袋)
			for q: Array in [[18.5, 42.5, 1.8], [26.5, 42.0, 1.8], [33.5, 43.0, 1.8], [22.0, 47.2, 1.8], [30.0, 47.5, 1.8], [25.5, 44.5, 5.4]]:
				var sx: float = q[0]
				var sy: float = q[1]
				var sz: float = q[2]
				var sack_col := Color("d9c27a").darkened(0.05) if sz < 3.0 else Color("d9c27a").lightened(0.08)
				disc(ci, sx, sy, sz, 4.4, O)
				disc(ci, sx, sy, sz + 0.6, 3.8, sack_col)
				disc(ci, sx, sy, sz + 2.6, 1.7, Color("b43c2c"))
			# Front-right: neatly stacked sawn cedar logs (cut rings on camera-facing +x end) & dressed granite blocks (y_max = 51.5 <= d - 12)
			for k in 3:
				rod(ci, Vector3(62.5, 35.5 + k * 4.0, 2.6), Vector3(82.5, 35.5 + k * 4.0, 2.6), Color("8a5a33").lightened(0.08 * k), 4.2)
				ci.draw_circle(p3(82.5, 35.5 + k * 4.0, 2.6), 1.9, Color("dfc08e"))
			for ly: float in [37.5, 41.5]:
				rod(ci, Vector3(63.5, ly, 5.8), Vector3(81.5, ly, 5.8), Color("9a683d"), 4.0)
				ci.draw_circle(p3(81.5, ly, 5.8), 1.8, Color("e6cb9c"))
			box(ci, 63.0, 46.5, 0.0, 9.0, 5.0, 4.8, Color("9a9890"))
			box(ci, 73.5, 46.5, 0.0, 9.0, 5.0, 4.8, Color("8c8b84"))
		"den":
			quad(ci, p3(2, 2), p3(w - 2, 2), p3(w - 2, d - 2), p3(2, d - 2), Color("6f8a3c"), false)
			for k in 26: ci.draw_line(p3(8 + (k * 37) % int(w - 16), 8 + (k * 23) % int(d - 16)), p3(8 + (k * 37) % int(w - 16), 8 + (k * 23) % int(d - 16)) - Vector2(0, 4), Color("9ab552"), 1.4)
			box(ci, 8, 8, 0, 34, 24, 14, Color("9a6b3a"))
			quad(ci, p3(18, 32, 0), p3(31, 32, 0), p3(31, 32, 11), p3(18, 32, 11), Color("20120a"))
			quad(ci, p3(4, 6, 14), p3(46, 6, 14), p3(46, 36, 22), p3(4, 36, 22), Color("4a7f52"))
			box(ci, w - 44, 14, 0, 30, 10, 6, wood)
			quad(ci, p3(w - 42, 16, 6.4), p3(w - 16, 16, 6.4), p3(w - 16, 22, 6.4), p3(w - 42, 22, 6.4), Color("5f9fbe"), false)
			for k in range(0, int(w) + 1, 16):
				if absf(k - w / 2) > 14: rod(ci, Vector3(k, d - 2, 0), Vector3(k, d - 2, 14), wood, 2.6)
			for k in range(0, int(d) + 1, 16): rod(ci, Vector3(w - 2, k, 0), Vector3(w - 2, k, 14), wood, 2.6)
			for z: float in [6, 11]:
				rod(ci, Vector3(0, d - 2, z), Vector3(w / 2 - 16, d - 2, z), wood.lightened(0.1), 1.8)
				rod(ci, Vector3(w / 2 + 16, d - 2, z), Vector3(w, d - 2, z), wood.lightened(0.1), 1.8)
				rod(ci, Vector3(w - 2, 0, z), Vector3(w - 2, d, z), wood.lightened(0.1), 1.8)
		"relay":
			# Raised stone-plinth cedar landing terrace for spirit cranes and mountain rocs.
			box(ci, 2, 2, 0, w - 4, d - 4, 4.5, Color("8a8576"))
			# Subtle stone-course joints along the visible south and east plinth faces.
			for sx in range(16, int(w) - 6, 16):
				ci.draw_line(p3(sx, d - 2, 0.2), p3(sx, d - 2, 4.4), Color("5a564c", 0.65), 0.9)
			for sy in range(14, int(d) - 6, 16):
				ci.draw_line(p3(w - 2, sy, 0.2), p3(w - 2, sy, 4.4), Color("4a463d", 0.65), 0.9)
			# Dark perimeter timber beam & warm cedar planking deck.
			quad(ci, p3(3, 3, 4.5), p3(w - 3, 3, 4.5), p3(w - 3, d - 3, 4.5), p3(3, d - 3, 4.5), Color("6b4628"))
			quad(ci, p3(6, 6, 4.6), p3(w - 6, 6, 4.6), p3(w - 6, d - 6, 4.6), p3(6, d - 6, 4.6), Color("b0804b"), false)
			for k in range(12, int(w) - 6, 8):
				if ((k - 12) / 8) % 2 == 0:
					quad(ci, p3(k, 6.2, 4.6), p3(minf(k + 8, w - 6), 6.2, 4.6), p3(minf(k + 8, w - 6), d - 6.2, 4.6), p3(k, d - 6.2, 4.6), Color("9d6e3e", 0.35), false)
				ci.draw_line(p3(k, 6, 4.65), p3(k, d - 6, 4.65), Color("7a522a", 0.8), 1.0)
			# Low carved corner bollards with gilded brass caps (south middle left open for approach).
			for bp: Vector2 in [Vector2(5, 5), Vector2(w - 5, 5), Vector2(5, d - 5)]:
				rod(ci, Vector3(bp.x, bp.y, 4.5), Vector3(bp.x, bp.y, 13.5), Color("6d2c20"), 2.6)
				ci.draw_circle(p3(bp.x, bp.y, 14.2), 1.8, O)
				ci.draw_circle(p3(bp.x, bp.y, 14.2), 1.2, Color("e3b85c"))
			# Inlaid cloud-compass landing circle (起降阵) centered on the deck.
			var cx := w * 0.5
			var cy := d * 0.5 + 1.0
			disc(ci, cx, cy, 4.7, 21.0, Color("5a4028", 0.48))
			ring(ci, cx, cy, 4.8, 20.5, Color("dfd0a8"), 2.2)
			ring(ci, cx, cy, 4.85, 16.5, Color("d9ad54", 0.8), 1.1)
			ring(ci, cx, cy, 4.9, 12.2, Color("a8322a"), 1.8)
			for a_i in 4:
				var ang := a_i * PI * 0.5
				var p_in := p3(cx + cos(ang) * 12.5, cy + sin(ang) * 12.5, 4.9)
				var p_out := p3(cx + cos(ang) * 20.0, cy + sin(ang) * 20.0, 4.9)
				ci.draw_line(p_in, p_out, Color("e3b85c"), 1.6, true)
			disc(ci, cx, cy, 4.95, 3.2, Color("a8322a"))
			disc(ci, cx, cy, 5.05, 1.7, Color("f0ca6d"))
			# Twin sculpted spirit-crane perches along the north rail with stone shoes, braces, hemp wrap & bronze finials.
			for px: float in [11.0, w - 27.0]:
				for leg: float in [px, px + 16.0]:
					box(ci, leg - 2.2, 7.5, 4.5, 4.4, 4.4, 3.0, Color("9a9688"), false)
					rod(ci, Vector3(leg, 9.5, 7.2), Vector3(leg, 9.5, 25.5), Color("7a2c1e"), 2.7)
				# Diagonal timber knee-braces.
				rod(ci, Vector3(px, 9.5, 17.5), Vector3(px + 4.5, 9.5, 24.0), Color("8d542d"), 1.4)
				rod(ci, Vector3(px + 16.0, 9.5, 17.5), Vector3(px + 11.5, 9.5, 24.0), Color("8d542d"), 1.4)
				# Main perch bar wrapped in pale hemp cord with bronze end-caps.
				rod(ci, Vector3(px - 3.5, 9.5, 24.5), Vector3(px + 19.5, 9.5, 24.5), Color("b8894c"), 3.2)
				rod(ci, Vector3(px + 2.5, 9.5, 24.7), Vector3(px + 13.5, 9.5, 24.7), Color("dfd1ae"), 2.6)
				for cap_x: float in [px - 3.5, px + 19.5]:
					ci.draw_circle(p3(cap_x, 9.5, 24.5), 2.1, O)
					ci.draw_circle(p3(cap_x, 9.5, 24.5), 1.3, Color("e3b85c"))
			# Spirit-grain feed trough with iron bands and heaped golden grain, plus a cedar water bucket beside it.
			box(ci, 8, d - 19, 4.5, 23, 9, 6.2, Color("7d4f2a"))
			for strap: float in [10.0, 29.0]:
				ci.draw_line(p3(strap, d - 10, 4.6), p3(strap, d - 10, 10.6), Color("3c3f44"), 1.3)
			quad(ci, p3(9.5, d - 17.5, 10.9), p3(29.5, d - 17.5, 10.9), p3(29.5, d - 11.5, 10.9), p3(9.5, d - 11.5, 10.9), Color("e6cb7e"), false)
			for gk in 6:
				ci.draw_circle(p3(12.5 + gk * 3.0, d - 14.5 + (gk % 2 - 0.5) * 2.0, 11.4), 1.3, Color("f6e4a8") if gk % 2 == 0 else Color("c99e44"))
			# Round cedar water bucket next to the trough (solid body -> iron hoop -> top rim -> water).
			var bc := p3(37.5, d - 14.0, 4.6)
			disc(ci, 37.5, d - 14.0, 4.6, 4.6, Color("5a361b"))
			quad(ci, bc + Vector2(-4.5, 0), bc + Vector2(4.5, 0), bc + Vector2(4.4, -5.0), bc + Vector2(-4.4, -5.0), Color("724624"), false)
			ring(ci, 37.5, d - 14.0, 7.2, 4.5, Color("3c3f44"), 1.0)
			disc(ci, 37.5, d - 14.0, 9.6, 4.5, Color("8a5730"))
			disc(ci, 37.5, d - 14.0, 9.9, 3.3, Color("5699b0"))
			ci.draw_circle(p3(36.5, d - 14.8, 10.1), 1.1, Color("c4ecf7", 0.7))
			# Grand relay banner mast in carved stone socket with fluttering swallowtail pennant and hanging signal lantern.
			var mx := w - 7.5
			var my := d - 7.5
			box(ci, mx - 3.5, my - 3.5, 4.5, 7.0, 7.0, 4.2, Color("a29f92"))
			rod(ci, Vector3(mx, my, 8.5), Vector3(mx, my, 60.0), Color("7a2c1e"), 3.0)
			var finial := p3(mx, my, 61.5)
			ci.draw_circle(finial, 3.0, O)
			ci.draw_circle(finial, 2.0, Color("e6be63"))
			# Swallowtail crimson silk relay banner edged in gold.
			var fl := p3(mx, my, 58.0)
			Art.poly(ci, [fl, fl + Vector2(26, 2.5), fl + Vector2(20, 9.5), fl + Vector2(26, 16.5), fl + Vector2(0, 15.0)], Color("a82d24"), Color("e6be63"), 1.4)
			ci.draw_line(fl + Vector2(2, 4.5), fl + Vector2(18, 8.8), Color("f0ce74", 0.85), 1.3, true)
			ci.draw_line(fl + Vector2(2, 10.5), fl + Vector2(18, 12.2), Color("f0ce74", 0.65), 1.0, true)
			# Projecting lantern bracket and warm glowing signal lantern.
			var arm0 := p3(mx, my, 43.5)
			var arm1 := arm0 + Vector2(-7.5, -1.0)
			ci.draw_line(arm0, arm1, O, 2.2, true)
			ci.draw_line(arm0, arm1, Color("5a5248"), 1.2, true)
			var lp := arm1 + Vector2(0, 5.2)
			ci.draw_circle(lp, 7.8, Color("ffb84d", 0.28))
			ci.draw_circle(lp, 4.6, Color("ffd47a", 0.25))
			Art.oval(ci, lp, Vector2(3.5, 4.4), O)
			Art.oval(ci, lp, Vector2(2.7, 3.6), Color("d94128"))
			Art.oval(ci, lp + Vector2(-0.5, -0.5), Vector2(1.2, 2.0), Color("ffa34f", 0.8))
			ci.draw_line(lp + Vector2(-2.2, -3.6), lp + Vector2(2.2, -3.6), Color("e6be63"), 1.4, true)
			ci.draw_line(lp + Vector2(-2.0, 3.6), lp + Vector2(2.0, 3.6), Color("e6be63"), 1.3, true)
			ci.draw_line(lp + Vector2(0, 4.0), lp + Vector2(0, 8.0), Color("d94128"), 1.1, true)
		"market":
			quad(ci, p3(4, 4), p3(w - 4, 4), p3(w - 4, d - 4), p3(4, d - 4), Color("c9b083"), false)
			for k in 40: ci.draw_circle(p3(8 + (k * 41) % int(w - 16), 8 + (k * 29) % int(d - 16)), 1.3, Color("ab9067"))
			# Three stalls under striped awnings, a lantern line above them.
			for k in 3:
				var x := 8.0 + k * (w - 16) / 3
				var c: Color = [Color("a8322a"), Color("2f6592"), Color("b8893c")][k]
				box(ci, x, 14, 0, 28, 14, 12, wood.lightened(0.1))
				for i in 4: ci.draw_circle(p3(x + 5 + i * 6, 21, 14), 2.7, [Color("e8893c"), Color("d8583a"), Color("9ab552"), Color("e9dcb4")][(i + k) % 4])
				for px: float in [x, x + 28]: rod(ci, Vector3(px, 28, 0), Vector3(px, 28, 27), wood, 2.2)
				for i in 5: quad(ci, p3(x - 2 + i * 6.4, 8, 36), p3(x + 4.4 + i * 6.4, 8, 36), p3(x + 4.4 + i * 6.4, 32, 26), p3(x - 2 + i * 6.4, 32, 26), c if i % 2 == 0 else Color("f0e4c4"), i in [0, 4])
			box(ci, 12, d - 24, 0, 16, 14, 11, Color("8f6238"))
			box(ci, 32, d - 20, 0, 12, 12, 8, Color("a9764a"))
			disc(ci, w - 24, d - 18, 0, 8, Color("d9c08a"))
			disc(ci, w - 24, d - 18, 5, 6, Color("efe2bb"))
			for x: float in [4, w - 4]: rod(ci, Vector3(x, d - 5, 0), Vector3(x, d - 5, 40), wood, 2.4)
			ci.draw_line(p3(4, d - 5, 39), p3(w - 4, d - 5, 39), O, 1.2)
			for k in 5: ci.draw_circle(p3(18 + k * (w - 36) / 4, d - 5, 34), 3.6, Color("d0432c"))
		"stage":
			box(ci, 14, 14, 0, w - 28, d - 28, 8, Color("8f6238"))
			quad(ci, p3(18, 18, 8.4), p3(w - 18, 18, 8.4), p3(w - 18, d - 18, 8.4), p3(18, d - 18, 8.4), Color("a8322a"))
			ring(ci, w / 2, d / 2, 8.6, 28, Color("f0c45c"), 2.4)
			ring(ci, w / 2, d / 2, 8.6, 10, Color("f0c45c"), 1.8)
			for q: Vector2 in [Vector2(14, 14), Vector2(w - 14, 14), Vector2(14, d - 14), Vector2(w - 14, d - 14)]: rod(ci, Vector3(q.x, q.y, 0), Vector3(q.x, q.y, 30), Color("7d2620"), 3.6)
			for k in 5:
				var c: Color = [Color("66758c"), Color("2f6592"), Color("a2452f"), Color("b8893c"), Color("4a7f52")][k]
				var x := 24.0 + k * (w - 48) / 4
				rod(ci, Vector3(x, 6, 0), Vector3(x, 6, 44), wood, 2)
				quad(ci, p3(x, 6, 22), p3(x + 11, 6, 22), p3(x + 11, 6, 43), p3(x, 6, 43), c)
			disc(ci, 7, d - 12, 10, 7, Color("e9dcb4"))
		"altar":
			for k in 3: box(ci, 12 + k * 13, 12 + k * 13, k * 4, w - 24 - k * 26, d - 24 - k * 26, 4, Color("9aa0a0").lightened(k * 0.07))
			disc(ci, w / 2, d / 2, 12.5, 20, Color("22405e"))
			ring(ci, w / 2, d / 2, 12.5, 20, Color("f0c45c"), 2)
			disc(ci, w / 2, d / 2, 12.5, 8, Color("d0432c"))
			for q: Vector2 in [Vector2(9, 9), Vector2(w - 9, 9), Vector2(9, d - 9), Vector2(w - 9, d - 9)]:
				box(ci, q.x - 5, q.y - 5, 0, 10, 10, 34, Color("a98a4c"))
				ci.draw_circle(p3(q.x, q.y, 40), 5.4, O)
				ci.draw_circle(p3(q.x, q.y, 40), 4.2, Color("8ff0ea"))
		"guest":
			# Guest Court (迎客院, 4x3): woven tea carpet, cutaway-clear 3-panel screen, twin guest couches, tea brazier & tea table
			quad(ci, p3(36, 48, 0.4), p3(w - 36, 48, 0.4), p3(w - 36, d - 14, 0.4), p3(36, d - 14, 0.4), Color("7d3228"), false)
			quad(ci, p3(39, 51, 0.5), p3(w - 39, 51, 0.5), p3(w - 39, d - 17, 0.5), p3(39, d - 17, 0.5), Color("9a3f30"), false)
			# 3-panel rosewood folding landscape screen (山水屏风), strictly y >= z (sy=17..19, h=15) to clear north cutaway wall
			for p_i in 3:
				var sx := w / 2 - 17.5 + p_i * 11.8
				var sy := 17.0 + (2.0 if p_i == 1 else 0.0)
				box(ci, sx, sy, 0, 11.2, 2.2, 15.0, Color("562d1c"))
				quad(ci, p3(sx + 1.1, sy + 2.3, 2.2), p3(sx + 10.1, sy + 2.3, 2.2), p3(sx + 10.1, sy + 2.3, 13.4), p3(sx + 1.1, sy + 2.3, 13.4), Color("efe6ce"), false)
				Art.poly(ci, [p3(sx + 1.3, sy + 2.4, 3.6), p3(sx + 5.6, sy + 2.4, 9.8 + (p_i % 2) * 2.0), p3(sx + 9.9, sy + 2.4, 3.6)], Color("4f7d72", 0.72))
			# Twin tidy guest couches pulled inward (x=13..35 and 93..115) so x >= z (clears ww_*) and x <= w-12 (clears we_*)
			for side_i in 2:
				var gx := 13.0 if side_i == 0 else w - 35.0
				bed(ci, Rect2(gx, 14, 22, 36), Color("4c8c78") if side_i == 0 else Color("c48a3e"), Color("f3ead4"), wood)
			# Warm bronze tea-kettle stand beside the screen (drawn after left couch for clean painter's order, y >= z)
			box(ci, 37.5, 17.0, 0, 8.0, 8.0, 7.5, Color("6b4226"))
			disc(ci, 41.5, 21.0, 7.9, 3.2, Color("b64424"))
			disc(ci, 41.5, 21.0, 9.8, 2.7, Color("6e747a"))
			# Central hospitality tea table & flanking silk floor cushions
			disc(ci, w / 2 - 22, d / 2 + 15, 0, 7.2, O)
			disc(ci, w / 2 - 22, d / 2 + 15, 2.2, 6.4, Color("c48a3e"))
			disc(ci, w / 2 - 22, d / 2 + 15, 2.8, 3.6, Color("e6b85c"))
			box(ci, w / 2 - 14, d / 2 + 6, 0, 28, 18, 8.5, Color("6e3b22"))
			quad(ci, p3(w / 2 - 12, d / 2 + 8, 8.7), p3(w / 2 + 12, d / 2 + 8, 8.7), p3(w / 2 + 12, d / 2 + 22, 8.7), p3(w / 2 - 12, d / 2 + 22, 8.7), Color("884c2c"), false)
			# Celadon teapot, three white porcelain teacups & fruit dish on the table
			disc(ci, w / 2 - 4, d / 2 + 14, 9.5, 3.6, Color("5ea08e"))
			ci.draw_circle(p3(w / 2 - 4, d / 2 + 14, 12.5), 1.4, Color("a8dfd0"))
			for tc: Vector2 in [Vector2(5, 11), Vector2(8, 15), Vector2(3, 18)]:
				disc(ci, w / 2 + tc.x, d / 2 + tc.y, 9.2, 1.8, Color("f4efe2"))
			disc(ci, w / 2 - 8, d / 2 + 19, 9.0, 2.6, Color("c8442e"))
			disc(ci, w / 2 + 22, d / 2 + 15, 0, 7.2, O)
			disc(ci, w / 2 + 22, d / 2 + 15, 2.2, 6.4, Color("c48a3e"))
			disc(ci, w / 2 + 22, d / 2 + 15, 2.8, 3.6, Color("e6b85c"))

static func _plot(ci: CanvasItem, r: Dictionary, w: float, d: float) -> void:
	var field: bool = r.type == "field"
	quad(ci, p3(0, 0), p3(w, 0), p3(w, d), p3(0, d), (BODY[r.mat] as Color).darkened(0.4))
	quad(ci, p3(5, 5), p3(w - 5, 5), p3(w - 5, d - 5), p3(5, d - 5), Color("4f7580") if field else Color("5d3f26"), false)
	for y in range(12, int(d - 4), 13):
		if field: ci.draw_line(p3(6, y + 6), p3(w - 6, y + 6), Color("8c7a45"), 2.2)
		else: ci.draw_line(p3(6, y + 5), p3(w - 6, y + 5), Color("40291a"), 2)
		if r.growth < 0: continue
		var tall: float = 4 + r.growth * 13
		var c := Color("5e9a3c").lerp(Color("e0b74a") if field else Color("4fa39a"), r.growth * r.growth)
		for x in range(11, int(w - 5), 10):
			var b := p3(x, y)
			for k: float in [-3, 0, 3]:
				ci.draw_line(b, b + Vector2(k, -tall + absf(k)), c.darkened(0.3 if k > 0 else 0.0), 1.7)
			if not field and r.growth > 0.7: ci.draw_circle(b + Vector2(0, -tall), 2.4, Color("bfeaff"))

## Collapsed, scorched ruin in place of a fallen building (1.1.0), ready to wire in place of exterior/inside.
static func ruin(ci: CanvasItem, w: float, d: float) -> void:
	# Cracked, ash-stained stone foundation pad.
	box(ci, 2, 2, 0, w - 4, d - 4, 3.0, Color("6d6a62"))
	quad(ci, p3(4, 4, 3.1), p3(w - 4, 4, 3.1), p3(w - 4, d - 4, 3.1), p3(4, d - 4, 3.1), Color("585249"), false)
	# Scorched soot patches across the floor.
	disc(ci, w * 0.42, d * 0.48, 3.2, minf(w, d) * 0.28, Color(0.14, 0.12, 0.11, 0.45))
	disc(ci, w * 0.66, d * 0.56, 3.2, minf(w, d) * 0.20, Color(0.16, 0.14, 0.12, 0.36))
	# Broken corner masonry stubs along the back and side walls.
	box(ci, 3, 3, 3, 12, 5, 13, Color("8a8579"))
	box(ci, 3, 8, 3, 5, 11, 8, Color("7b766c"))
	box(ci, w - 15, 3, 3, 12, 5, 11, Color("868175"))
	box(ci, w - 8, 8, 3, 5, 14, 7, Color("726d63"))
	box(ci, 3, d - 12, 3, 9, 5, 6, Color("7e796e"))
	# Snapped charred timber rafters fallen across the floor.
	rod(ci, Vector3(10, 12, 5), Vector3(w * 0.58, d * 0.55, 4), Color("4a3222"), 3.0)
	rod(ci, Vector3(w - 14, 14, 4), Vector3(w * 0.42, d - 12, 4), Color("3c281c"), 2.8)
	rod(ci, Vector3(w * 0.28, d * 0.62, 4), Vector3(w * 0.72, d * 0.36, 4.5), Color("5a3e2a"), 2.2)
	# Scattered broken stone chunks and roof tile shards.
	var cols: Array[Color] = [Color("566668"), Color("8e897d"), Color("48585b"), Color("6b665c")]
	for k in 12:
		var rx := 10.0 + fmod(k * 23.7 + 7.0, maxf(12.0, w - 20.0))
		var ry := 10.0 + fmod(k * 17.3 + 5.0, maxf(12.0, d - 20.0))
		var p := p3(rx, ry, 3.6)
		Art.poly(ci, [p + Vector2(-4.2, 0.6), p + Vector2(-0.8, -2.6), p + Vector2(4.0, -0.6), p + Vector2(1.4, 2.2)], cols[k % cols.size()], O, 0.8)
	# Faint smoke wisps rising from the charred center.
	for k in 3:
		var sp := p3(w * (0.38 + k * 0.13), d * (0.44 + (k % 2) * 0.14), 10.0 + k * 5.0)
		ci.draw_circle(sp, 4.5 + k * 1.4, Color(0.26, 0.24, 0.23, 0.24 - k * 0.04))

