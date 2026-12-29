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
	# Stepped granite foundation plinth
	box(ci, 1, 1, 0, w - 2, d - 2, 4, Color("868072"))
	box(ci, 4, 4, 4, w - 8, d - 8, 3.5, Color("a39d8e"))
	# Tapered dressed-stone tower shaft with coursed masonry & corner quoins
	box(ci, 10, 10, 7.5, w - 20, d - 20, 41.5, Color("ada99a"))
	for k in range(13, 48, 7):
		ci.draw_line(p3(10, d - 10, k), p3(w - 10, d - 10, k), Color("7a7668"), 0.9)
		ci.draw_line(p3(w - 10, d - 10, k), p3(w - 10, 10, k), Color("585449"), 0.9)
	# Stone door steps & crimson double tower gate with brass knockers
	box(ci, w * 0.5 - 10, d - 10, 4, 20, 5, 3.5, Color("9a9486"))
	var face := func(a: float, z: float) -> Vector2: return p3(10 + a, d - 10, z)
	quad(ci, face.call(14, 7.5), face.call(30, 7.5), face.call(30, 30), face.call(14, 30), Color("461b12"))
	quad(ci, face.call(15.5, 8.5), face.call(21.4, 8.5), face.call(21.4, 28.5), face.call(15.5, 28.5), Color("962e20"))
	quad(ci, face.call(22.6, 8.5), face.call(28.5, 8.5), face.call(28.5, 28.5), face.call(22.6, 28.5), Color("962e20"))
	ci.draw_circle(face.call(20.0, 18.0), 1.1, Color("f0c45c"))
	ci.draw_circle(face.call(24.0, 18.0), 1.1, Color("f0c45c"))
	# Narrow recessed spirit-arrow slit on east face
	quad(ci, p3(w - 10, d - 28, 22), p3(w - 10, d - 36, 22), p3(w - 10, d - 36, 36), p3(w - 10, d - 28, 36), Color("2b2624"))
	quad(ci, p3(w - 10, d - 30, 24), p3(w - 10, d - 34, 24), p3(w - 10, d - 34, 34), p3(w - 10, d - 30, 34), Color("6ac6be"), false)
	# First sweeping flying-eave roof
	roof(ci, 10, 10, w - 20, d - 20, 49, 12, col, 9)
	# Upper timber ward-lantern belfry with carved lacquer corner pillars & luminous jade lattice
	box(ci, 18, 18, 57, w - 36, d - 36, 20, POST)
	quad(ci, p3(21, d - 18, 60), p3(w - 21, d - 18, 60), p3(w - 21, d - 18, 73), p3(21, d - 18, 73), Color("b8fff0"))
	quad(ci, p3(w - 18, d - 21, 60), p3(w - 18, 21, 60), p3(w - 18, 21, 73), p3(w - 18, d - 21, 73), Color("6ecbc4"))
	# Gilded diamond lattice bars across lantern panes
	ci.draw_line(p3(w * 0.5, d - 18, 60), p3(w * 0.5, d - 18, 73), Color("d9aa4e"), 1.2)
	ci.draw_line(p3(21, d - 18, 66.5), p3(w - 21, d - 18, 66.5), Color("d9aa4e"), 1.2)
	ci.draw_line(p3(w - 18, d * 0.5, 60), p3(w - 18, d * 0.5, 73), Color("a67c32"), 1.2)
	ci.draw_line(p3(w - 18, 21, 66.5), p3(w - 18, d - 21, 66.5), Color("a67c32"), 1.2)
	# Upper pagoda roof & gilded cradle holding a faceted elemental spirit crystal
	roof(ci, 18, 18, w - 36, d - 36, 77, 23, col, 8)
	var cp := p3(w * 0.5, d * 0.5, 108)
	Art.poly(ci, [cp + Vector2(-4.5, 5.5), cp + Vector2(4.5, 5.5), cp + Vector2(3.0, 2.0), cp + Vector2(-3.0, 2.0)], Color("d9aa4e"), O, 0.9)
	Art.poly(ci, [cp + Vector2(0, -8.0), cp + Vector2(5.2, -1.0), cp + Vector2(0, 4.5), cp + Vector2(-5.2, -1.0)], Color("68e0d8"), O, 1.3)
	Art.poly(ci, [cp + Vector2(0, -7.2), cp + Vector2(-4.4, -1.0), cp + Vector2(0, 3.6)], Color("c4fff8"))
	ci.draw_circle(cp + Vector2(-1.3, -2.6), 1.3, Color.WHITE)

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
			# Kitchen (厨房, 3x2: w=96, d=64) — cutaway-clear earthen double hearth, bamboo steamer, cedar prep counter & ceramic water vat.
			# Back-left: warm cedar prep counter (厨案) with chopping block, cleaver & glazed spice bowls
			box(ci, 11, 11, 0, 33, 15, 11.5, wood)
			quad(ci, p3(12.2, 12.0, 11.7), p3(42.8, 12.0, 11.7), p3(42.8, 24.8, 11.7), p3(12.2, 24.8, 11.7), wood.lightened(0.18), false)
			box(ci, 14, 14, 11.6, 11, 9, 2.2, Color("d4b078"))
			quad(ci, p3(17, 16, 14.0), p3(22, 16, 14.0), p3(22, 19.5, 14.0), p3(17, 19.5, 14.0), Color("d6dde4"), false)
			for k in 3:
				disc(ci, 29 + k * 4.5, 18.0, 12.2, 2.2, [Color("c8482e"), Color("4b8278"), Color("efe4c6")][k])
			# Back-right: classic white-plaster & brick earthen double hearth (双灶) with sunken iron wok, ladle & tiered bamboo steamer
			box(ci, 50, 11, 0, 36, 18, 14, Color("d4cab4"))
			quad(ci, p3(50, 29, 0), p3(86, 29, 0), p3(86, 29, 3.8), p3(50, 29, 3.8), Color("96543d"), false)
			quad(ci, p3(86, 29, 0), p3(86, 11, 0), p3(86, 11, 3.8), p3(86, 29, 3.8), Color("703c2b"), false)
			# Glowing arched firebox + stacked firewood beside stove
			quad(ci, p3(59, 29.1, 1.5), p3(75, 29.1, 1.5), p3(75, 29.1, 9.5), p3(59, 29.1, 9.5), Color("36180f"))
			quad(ci, p3(61, 29.2, 2.0), p3(73, 29.2, 2.0), p3(73, 29.2, 8.2), p3(61, 29.2, 8.2), Color("f28226"), false)
			quad(ci, p3(63.5, 29.3, 2.4), p3(70.5, 29.3, 2.4), p3(70.5, 29.3, 6.2), p3(63.5, 29.3, 6.2), Color("ffe488"), false)
			# Left sunken cast-iron wok with simmering soup & wooden ladle
			disc(ci, 60.5, 20, 14.4, 7.6, Color("292624"))
			disc(ci, 60.5, 20, 15.0, 5.8, Color("efe3c0"))
			rod(ci, Vector3(58, 20, 15.2), Vector3(63.5, 16.5, 20.5), Color("a87442"), 1.5)
			# Right wok crowned with 2-tier bamboo steamer basket (蒸笼)
			disc(ci, 76.5, 20, 14.4, 6.8, Color("292624"))
			disc(ci, 76.5, 20, 15.2, 6.0, Color("bfa064"))
			disc(ci, 76.5, 20, 18.0, 6.0, Color("d4b67a"))
			disc(ci, 76.5, 20, 20.4, 5.0, Color("e8cfa0"))
			# Front-left: glazed ceramic water vat (水缸) with floating gourd dipper
			disc(ci, 18, 41, 0, 7.2, Color("3c5e5c"))
			disc(ci, 18, 41, 4.5, 7.5, Color("4b7674"))
			disc(ci, 18, 41, 9.0, 6.6, Color("3d6462"))
			disc(ci, 18, 41, 9.4, 5.2, Color("569db8"))
			disc(ci, 17, 40.5, 9.8, 2.0, Color("d9aa56"))
			# Front-right: low serving table with stacked porcelain bowls
			box(ci, 61, 38, 0, 22, 12, 8.5, wood.lightened(0.08))
			for bx: float in [66.5, 72.0, 77.5]:
				disc(ci, bx, 44.0, 9.0, 2.4, Color("3c76b0"))
				disc(ci, bx, 44.0, 9.6, 1.8, Color("f6f0de"))
		"hall":
			# Meditation Hall (静室, 3x3: w=96, d=96) — Daoist Bagua & Taiji inlay, incense altar, lotus futons & spirit braziers.
			var cx := w * 0.5
			var cy := d * 0.5 + 5.0
			# Inlaid jade-slate & gilded Bagua spirit meditation array
			disc(ci, cx, cy, 0.3, 35.0, Color("3b5e5a", 0.32))
			for q: Array in [[35.0, 2.4], [26.0, 1.5], [13.5, 1.8]]:
				ring(ci, cx, cy, 0.5, q[0], Color("e6bd5c"), q[1])
			for k in 8:
				var a := k * TAU / 8.0
				ci.draw_line(p3(cx + cos(a) * 26.0, cy + sin(a) * 26.0, 0.5), p3(cx + cos(a) * 35.0, cy + sin(a) * 35.0, 0.5), Color("e6bd5c"), 1.5)
			disc(ci, cx, cy, 0.55, 8.0, Color("efe6cc"))
			disc(ci, cx + 2.2, cy + 1.2, 0.6, 5.2, Color("2e3a44"))
			disc(ci, cx - 2.6, cy - 1.4, 0.65, 1.6, Color("2e3a44"))
			disc(ci, cx + 2.6, cy + 1.4, 0.65, 1.6, Color("efe6cc"))
			# Back corners: twin celadon-bronze spirit braziers
			for bx: float in [15.5, w - 15.5]:
				box(ci, bx - 4, 15, 0, 8, 8, 6.5, Color("5a3622"))
				disc(ci, bx, 19, 7.2, 3.6, Color("9a7638"))
				disc(ci, bx, 19, 8.4, 2.2, Color("f0a03e"))
			# Back center: carved rosewood Daoist incense altar (香案) with low landscape screen, bronze censer & twin candlesticks
			box(ci, cx - 19, 13, 0, 38, 11, 11.5, Color("5e2c1c"))
			quad(ci, p3(cx - 17, 24.1, 3.0), p3(cx + 17, 24.1, 3.0), p3(cx + 17, 24.1, 8.5), p3(cx - 17, 24.1, 8.5), Color("461e12"), false)
			ci.draw_line(p3(cx - 16, 24.2, 8.4), p3(cx + 16, 24.2, 8.4), Color("e3b85c"), 1.1)
			# Three-legged bronze incense censer (香炉) & flanking brass candlesticks
			disc(ci, cx, 18.5, 12.2, 4.6, Color("b88b3c"))
			disc(ci, cx, 18.5, 15.2, 3.6, Color("dfc068"))
			disc(ci, cx, 18.5, 15.6, 2.2, Color("d84828"))
			for sx: float in [-12.0, 12.0]:
				rod(ci, Vector3(cx + sx, 18.5, 11.6), Vector3(cx + sx, 18.5, 17.0), Color("d9aa4e"), 1.8)
				ci.draw_circle(p3(cx + sx, 18.5, 18.4), 1.6, Color("ffe282"))
			# Twin raised lotus silk meditation futons (蒲团)
			for q: Vector2 in [Vector2(25, 56), Vector2(71, 56)]:
				box(ci, q.x - 10, q.y - 10, 0, 20, 20, 2.2, Color("5c3620"))
				disc(ci, q.x, q.y, 2.4, 8.8, O)
				disc(ci, q.x, q.y, 3.8, 8.0, Color("b63828"))
				ring(ci, q.x, q.y, 4.3, 6.2, Color("e6bd5c"), 1.2)
				disc(ci, q.x, q.y, 4.6, 4.2, Color("df6d44"))
		"alchemy":
			# Alchemy Room (丹房, 3x3: w=96, d=96) — apothecary herb cabinet, grinding bench & gilded-bronze Daoist pill furnace.
			# Back-left: tiered rosewood apothecary cabinet (百子药柜) with brass drawer pulls & ceramic pill gourds
			box(ci, 11, 13, 0, 27, 11, 19, Color("5e311e"))
			for r_i in 3:
				for c_i in 4:
					var dx := 12.8 + c_i * 6.0
					var dz := 2.4 + r_i * 5.2
					quad(ci, p3(dx, 24.1, dz), p3(dx + 4.8, 24.1, dz), p3(dx + 4.8, 24.1, dz + 4.0), p3(dx, 24.1, dz + 4.0), Color("864a2c"), false)
					ci.draw_circle(p3(dx + 2.4, 24.2, dz + 2.0), 0.7, Color("e6be5c"))
			for gx: float in [16.0, 23.0, 31.0]:
				disc(ci, gx, 18.0, 19.6, 2.4, [Color("4f8a7c"), Color("c8482e"), Color("d9aa52")][int(gx) % 3])
				disc(ci, gx, 18.0, 21.8, 1.5, Color("f0dca2"))
			# Back-right: cedar herb-grinding bench with stone mortar & folded medicine packets
			box(ci, 58, 14, 0, 26, 13, 10.5, wood)
			quad(ci, p3(59.2, 15.0, 10.7), p3(82.8, 15.0, 10.7), p3(82.8, 25.8, 10.7), p3(59.2, 25.8, 10.7), wood.lightened(0.16), false)
			disc(ci, 65.5, 20.5, 11.2, 3.6, Color("848882"))
			disc(ci, 65.5, 20.5, 13.0, 2.4, Color("5a9464"))
			rod(ci, Vector3(65.5, 20.5, 13.0), Vector3(68.0, 19.0, 17.5), Color("aca89c"), 1.5)
			quad(ci, p3(73, 18, 10.9), p3(80, 18, 10.9), p3(80, 23.5, 10.9), p3(73, 23.5, 10.9), Color("f2e8cc"), false)
			# Center: octagonal stone ember pit & monumental gilded-bronze Pill Furnace (八卦丹炉)
			var cx := w * 0.5
			var cy := d * 0.5 + 8.0
			disc(ci, cx, cy, 0.4, 24.0, Color("66635c"))
			disc(ci, cx, cy, 1.4, 19.0, Color("2e1612"))
			disc(ci, cx, cy, 1.8, 14.0, Color("df6222"))
			disc(ci, cx, cy, 2.2, 8.5, Color("ffd96a"))
			for a: float in [0.55, 2.2, 3.9]:
				rod(ci, Vector3(cx + cos(a) * 13.5, cy + sin(a) * 13.5, 1.5), Vector3(cx + cos(a) * 10.5, cy + sin(a) * 10.5, 13.5), Color("8a682c"), 4.2)
			var m := p3(cx, cy, 20.5)
			Art.oval(ci, m, Vector2(21.5, 15.2), O)
			Art.oval(ci, m, Vector2(19.8, 13.6), Color("8f6c30"))
			Art.oval(ci, m + Vector2(-4.5, -1.2), Vector2(10.5, 8.8), Color("cfa252"))
			# Twin arched bronze ear handles & relief waist band
			for s_ear: float in [-1.0, 1.0]:
				ci.draw_arc(m + Vector2(s_ear * 18.0, -5.0), 4.6, PI * 0.7, TAU * 1.15, 12, Color("d8ad54"), 2.4)
			ci.draw_arc(m + Vector2(0, 1.5), 14.5, 0.25, PI - 0.25, 14, Color("e8c468"), 1.6)
			# Vented golden lotus lid with glowing spirit-fire crown
			Art.oval(ci, m + Vector2(0, -9.2), Vector2(16.2, 6.8), O)
			Art.oval(ci, m + Vector2(0, -9.2), Vector2(14.4, 5.4), Color("e68028"))
			Art.oval(ci, m + Vector2(0, -9.4), Vector2(9.2, 3.4), Color("ffe68a"))
			Art.oval(ci, m + Vector2(0, -10.0), Vector2(4.2, 1.8), Color("9ef5e8"))
		"library":
			# Scripture Pavilion (藏经阁, 3x3: w=96, d=96) — twin carved scripture racks, scholar carpet, reading desk & oil lamp.
			quad(ci, p3(18, 34, 0.3), p3(w - 18, 34, 0.3), p3(w - 18, d - 16, 0.3), p3(18, d - 16, 0.3), Color("28405c"), false)
			quad(ci, p3(21, 37, 0.4), p3(w - 21, 37, 0.4), p3(w - 21, d - 19, 0.4), p3(21, d - 19, 0.4), Color("365475"), false)
			# Back-left & back-right: carved multi-tier rosewood scripture racks (经架), cutaway-clear height z <= 22
			for rx: float in [11.0, w - 39.0]:
				box(ci, rx, 13, 0, 28, 10, 22, Color("5a2e1c"))
				box(ci, rx - 0.8, 12.2, 22, 29.6, 11.6, 2.0, Color("7c4026"))
				for k in 12:
					var col_i: Color = [Color("efe2bc"), Color("3a6a92"), Color("b23e2a"), Color("d9b25c")][(k * 5 + int(rx)) % 4]
					box(ci, rx + 2.4 + (k % 4) * 6.0, 22.4, 2.6 + (k / 4) * 6.4, 4.4, 0.9, 5.0, col_i, false)
			# Back drum stool behind reading desk
			disc(ci, w * 0.5, 39, 0, 5.2, Color("5a2e1c"))
			disc(ci, w * 0.5, 39, 6.2, 5.0, Color("7c4228"))
			disc(ci, w * 0.5, 39, 6.7, 3.4, Color("c49244"))
			# Center: grand scholar's reading desk (书案) with jade silk runner, open scroll, inkstone & brass oil lamp
			box(ci, w * 0.5 - 22, d * 0.5, 0, 44, 18, 11.5, wood.lightened(0.08))
			quad(ci, p3(w * 0.5 - 20, d * 0.5 + 1.5, 11.7), p3(w * 0.5 + 20, d * 0.5 + 1.5, 11.7), p3(w * 0.5 + 20, d * 0.5 + 16.5, 11.7), p3(w * 0.5 - 20, d * 0.5 + 16.5, 11.7), Color("3c6c64"), false)
			# Unfurled parchment scripture scroll with tiny ink columns
			quad(ci, p3(w * 0.5 - 11, d * 0.5 + 4, 12.0), p3(w * 0.5 + 9, d * 0.5 + 4, 12.0), p3(w * 0.5 + 9, d * 0.5 + 14, 12.0), p3(w * 0.5 - 11, d * 0.5 + 14, 12.0), Color("f5ecd2"), false)
			for lx: float in [-7.0, -3.0, 1.0, 5.0]:
				ci.draw_line(p3(w * 0.5 + lx, d * 0.5 + 5.5, 12.2), p3(w * 0.5 + lx, d * 0.5 + 12.5, 12.2), Color("3a2b20"), 0.9)
			# Slate inkstone & glowing gilded oil lamp
			box(ci, w * 0.5 - 18, d * 0.5 + 6, 11.8, 5, 6, 1.2, Color("2e3238"), false)
			disc(ci, w * 0.5 + 15, d * 0.5 + 8, 12.2, 3.4, Color("c89a44"))
			ci.draw_circle(p3(w * 0.5 + 15, d * 0.5 + 8, 16.5), 2.8, Color("ffd46e"))
			ci.draw_circle(p3(w * 0.5 + 15, d * 0.5 + 8, 17.0), 1.4, Color("fff8dc"))
			# Front drum stool
			disc(ci, w * 0.5, d * 0.5 + 25, 0, 5.2, Color("5a2e1c"))
			disc(ci, w * 0.5, d * 0.5 + 25, 6.2, 5.0, Color("7c4228"))
			disc(ci, w * 0.5, d * 0.5 + 25, 6.7, 3.4, Color("c49244"))
		"yard":
			# Training Yard (演武场, 4x3: w=128, d=96, open-air) — granite ring, weapons rack, wooden sparring dummies, stone locks & gong.
			var cx := w * 0.5
			var cy := d * 0.5 + 8.0
			disc(ci, cx, cy, 0.3, 33.5, Color("c4b488", 0.55))
			ring(ci, cx, cy, 0.5, 33.0, Color("8c8678"), 3.2)
			ring(ci, cx, cy, 0.6, 29.5, Color("e6d4a2"), 1.6)
			ring(ci, cx, cy, 0.65, 11.0, Color("b89858"), 1.2)
			# Back center: lacquered classical weapons rack (兵器架) with swords, tasseled spears & halberd
			box(ci, cx - 22, 8, 0, 44, 7, 5, Color("5c2d1d"))
			for px: float in [cx - 20, cx + 20]:
				rod(ci, Vector3(px, 11.5, 5), Vector3(px, 11.5, 25), Color("7a2c1e"), 2.4)
			rod(ci, Vector3(cx - 22, 11.5, 22), Vector3(cx + 22, 11.5, 22), Color("7a2c1e"), 2.0)
			for k in 6:
				var wx := cx - 16.0 + k * 6.4
				rod(ci, Vector3(wx, 11.5, 5), Vector3(wx, 10.5, 34), Color("dce4ea") if k % 2 == 0 else Color("a83226"), 1.7)
				if k % 2 == 1:
					ci.draw_circle(p3(wx, 10.5, 30.5), 1.8, Color("e64830"))
			# Flanking wooden sparring dummies (木人桩) with stone base collars, bound straw torsos & staggered arms
			for x: float in [18.0, w - 18.0]:
				box(ci, x - 5, 31, 0, 10, 10, 4, Color("8e8a7c"))
				rod(ci, Vector3(x, 36, 4), Vector3(x, 36, 33), Color("8c5a30"), 5.6)
				rod(ci, Vector3(x, 36, 13), Vector3(x, 36, 26), Color("c9aa64"), 5.2)
				rod(ci, Vector3(x - 11, 36, 24), Vector3(x + 11, 36, 24), wood, 3.2)
				rod(ci, Vector3(x - 6, 36, 17), Vector3(x + 9, 39, 19), wood, 2.6)
				ci.draw_circle(p3(x, 36, 37), 5.6, O)
				ci.draw_circle(p3(x, 36, 37), 4.5, Color("dec07c"))
			# Front-left: granite body-tempering stone-locks (石锁)
			for sx: float in [18.0, 30.0]:
				box(ci, sx - 3.5, d - 22, 0, 7, 5, 5.5, Color("8f8d84"))
				ci.draw_arc(p3(sx, d - 19.5, 6.2), 2.8, PI, TAU, 10, Color("66645c"), 1.6)
			# Front-right: crimson-framed bronze training gong (演武铜锣)
			for gx: float in [w - 30.0, w - 14.0]:
				rod(ci, Vector3(gx, d - 20, 0), Vector3(gx, d - 20, 22), Color("7a2c1e"), 2.4)
			rod(ci, Vector3(w - 32, d - 20, 21), Vector3(w - 12, d - 20, 21), Color("7a2c1e"), 2.2)
			ci.draw_circle(p3(w - 22, d - 20, 12), 5.6, O)
			ci.draw_circle(p3(w - 22, d - 20, 12), 4.6, Color("dfb24c"))
			ci.draw_circle(p3(w - 22, d - 20, 12), 2.2, Color("f6dc84"))
		"infirmary":
			# Healing House (医馆, 3x2: w=96, d=64) — carved Ming healer beds, bedside reed mats, medicine chest & decoction brazier.
			for rx: float in [10.0, w - 36.0]:
				quad(ci, p3(rx, 13, 0.3), p3(rx + 26, 13, 0.3), p3(rx + 26, 52, 0.3), p3(rx, 52, 0.3), Color("baa474", 0.55), false)
			for x: float in [12.0, w - 34.0]:
				bed(ci, Rect2(x, 14, 22, 37), Color("4f8a70"), Color("ecf5ec"), wood)
			# Center-back: carved apothecary medicine cabinet (药柜) with drawer grid & herb jars
			box(ci, w * 0.5 - 9, 12, 0, 18, 10, 17, Color("5e321e"))
			for k in 9:
				var dx := w * 0.5 - 7.5 + (k % 3) * 5.2
				var dz := 2.4 + (k / 3) * 4.8
				quad(ci, p3(dx, 22.1, dz), p3(dx + 4.2, 22.1, dz), p3(dx + 4.2, 22.1, dz + 3.6), p3(dx, 22.1, dz + 3.6), Color("884c2e"), false)
				ci.draw_circle(p3(dx + 2.1, 22.2, dz + 1.8), 0.65, Color("e6bd56"))
			for jx: float in [-4.5, 4.5]:
				disc(ci, w * 0.5 + jx, 17.0, 17.6, 2.2, Color("4f8a78") if jx < 0 else Color("dfd4b2"))
			# Center-mid: warm terracotta herb-brewing brazier (煎药炉)
			disc(ci, w * 0.5, 39, 0, 5.4, Color("7d6452"))
			disc(ci, w * 0.5, 39, 4.5, 5.0, Color("9a7a62"))
			disc(ci, w * 0.5, 39, 5.0, 3.4, Color("eb7b2c"))
			disc(ci, w * 0.5, 39, 7.6, 3.8, Color("4c342a"))
			disc(ci, w * 0.5, 39, 9.6, 2.6, Color("68483a"))
		"forge":
			# Forge (铁匠铺, 3x3: w=96, d=96) — stone smelter, box-bellows, cooling weapon rack, horned anvil, quench barrel & coal bin.
			# Back-left: timber cooling rack holding forged steel blades
			box(ci, 11, 12, 0, 26, 7, 10, wood)
			for k in 4:
				rod(ci, Vector3(14.5 + k * 6.2, 15.5, 9), Vector3(15.5 + k * 6.2, 14.0, 27), Color("dce4ea"), 2.0)
			# Back-mid: wooden smith's box-bellows (风箱) linked to smelter
			box(ci, 40, 15, 0, 11, 13, 10, Color("7c4c2a"))
			rod(ci, Vector3(45.5, 28, 5.5), Vector3(45.5, 33, 5.5), Color("b88854"), 2.0)
			# Back-right: sculpted dark-stone & red-brick blacksmith smelter (锻造炉)
			box(ci, 52, 12, 0, 33, 21, 19, Color("6e645c"))
			box(ci, 57, 13, 19, 22, 14, 7, Color("5a524c"))
			quad(ci, p3(58, 33.1, 2.5), p3(79, 33.1, 2.5), p3(79, 33.1, 14.0), p3(58, 33.1, 14.0), Color("30140e"))
			quad(ci, p3(60, 33.2, 3.0), p3(77, 33.2, 3.0), p3(77, 33.2, 12.2), p3(60, 33.2, 12.2), Color("f57d24"), false)
			quad(ci, p3(63.5, 33.3, 3.6), p3(73.5, 33.3, 3.6), p3(73.5, 33.3, 9.2), p3(63.5, 33.3, 9.2), Color("ffe88a"), false)
			# Center: iron-banded oak stump & horned black-iron anvil with red-hot blade blank & hammer
			disc(ci, w * 0.5, d * 0.5 + 8, 0, 9.2, Color("5a3820"))
			disc(ci, w * 0.5, d * 0.5 + 8, 4.0, 9.0, Color("3c3f46"))
			disc(ci, w * 0.5, d * 0.5 + 8, 8.2, 8.8, Color("8a5d38"))
			box(ci, w * 0.5 - 11, d * 0.5 + 3.5, 8.5, 22, 9, 6.2, Color("4c5360"))
			Art.poly(ci, [p3(w * 0.5 - 11, d * 0.5 + 4, 14.5), p3(w * 0.5 - 18, d * 0.5 + 8, 13.8), p3(w * 0.5 - 11, d * 0.5 + 12, 14.5)], Color("636c7c"), O, 0.9)
			ci.draw_line(p3(w * 0.5 - 8, d * 0.5 + 8, 15.0), p3(w * 0.5 + 6, d * 0.5 + 8, 15.0), Color("ff9e38"), 2.4)
			ci.draw_line(p3(w * 0.5 - 5, d * 0.5 + 8, 15.2), p3(w * 0.5 + 4, d * 0.5 + 8, 15.2), Color("fff0a8"), 1.1)
			# Front-left: iron-hooped quench water barrel (淬火桶)
			disc(ci, 19, d - 24, 0, 7.6, Color("5a381e"))
			disc(ci, 19, d - 24, 5.2, 7.8, Color("3a3d45"))
			disc(ci, 19, d - 24, 10.2, 7.4, Color("72492a"))
			disc(ci, 19, d - 24, 10.6, 5.8, Color("498fc2"))
			ci.draw_circle(p3(17.5, d - 25, 10.9), 1.6, Color("c4efff"))
			# Front-right: dark timber charcoal bin heaped with coal chunks
			box(ci, w - 30, d - 28, 0, 18, 15, 7.5, Color("4a3222"))
			for ck in 7:
				disc(ci, w - 25 + (ck % 3) * 4.5, d - 24 + (ck / 3) * 3.8, 8.0 + (ck % 2) * 1.4, 2.5, Color("24262c") if ck % 2 == 0 else Color("3a3e48"))
		"loom":
			# Armour Room (织造坊, 3x2: w=96, d=64) — wooden silk-weaving loom, lacquered armour stand & dyed silk bolts.
			# Back-left: timber silk-weaving frame loom (织布机) with taut gilded azure brocade
			box(ci, 11, 14, 0, 32, 16, 8.5, wood)
			for x: float in [12.5, 41.5]:
				rod(ci, Vector3(x, 16, 8.5), Vector3(x, 16, 27), wood.lightened(0.1), 2.8)
			rod(ci, Vector3(11.5, 16, 26), Vector3(42.5, 16, 26), wood.lightened(0.12), 2.4)
			quad(ci, p3(14.5, 16.5, 10), p3(39.5, 16.5, 10), p3(39.5, 16.5, 25), p3(14.5, 16.5, 25), Color("2f5d84"))
			for k in 5:
				ci.draw_line(p3(17.0 + k * 5.0, 16.6, 10), p3(17.0 + k * 5.0, 16.6, 25), Color("e3b85c"), 1.0)
			# Weaver's bench tucked in front of loom
			box(ci, 17, 36, 0, 20, 8, 6.2, wood.darkened(0.08))
			# Back-right: lacquered armour & Daoist battle-robe stand (衣甲架)
			box(ci, w - 28, 16, 0, 12, 8, 3.0, Color("5a2d1e"))
			rod(ci, Vector3(w - 22, 20, 3), Vector3(w - 22, 20, 27), Color("7a2c1e"), 2.8)
			rod(ci, Vector3(w - 34, 20, 24), Vector3(w - 10, 20, 24), Color("7a2c1e"), 2.8)
			quad(ci, p3(w - 31, 20.2, 7), p3(w - 13, 20.2, 7), p3(w - 15, 20.2, 23.5), p3(w - 29, 20.2, 23.5), Color("a63428"))
			quad(ci, p3(w - 28, 20.3, 14), p3(w - 16, 20.3, 14), p3(w - 16, 20.3, 21), p3(w - 28, 20.3, 21), Color("d9aa4e"), false)
			# Front-right: neatly rolled dyed silk cloth bolts on cedar rack
			box(ci, w - 42, d - 23, 0, 30, 12, 3.0, wood.darkened(0.1))
			for k in 3:
				var col_b: Color = [Color("3a6e92"), Color("4f8c6c"), Color("d9a64c")][k]
				rod(ci, Vector3(w - 39 + k * 10, d - 21, 5.2), Vector3(w - 39 + k * 10, d - 13, 5.2), col_b, 4.4)
				ci.draw_circle(p3(w - 39 + k * 10, d - 13, 5.2), 2.0, col_b.lightened(0.28))
		"treasury":
			# Treasury (藏宝阁, 2x2: w=64, d=64) — crimson vault carpet, bronze-bound lacquer chests, gold sycee ingots & spirit-stone cluster.
			quad(ci, p3(12, 14, 0.3), p3(w - 12, 14, 0.3), p3(w - 12, d - 12, 0.3), p3(12, d - 12, 0.3), Color("7d241e"), false)
			quad(ci, p3(14, 16, 0.4), p3(w - 14, 16, 0.4), p3(w - 14, d - 14, 0.4), p3(14, d - 14, 0.4), Color("a03226"), false)
			# Twin bronze-bound lacquer treasure chests (宝匣)
			for q: Array in [[11.0, 13.0, "a63626"], [w - 29.0, 13.0, "2e5d84"]]:
				var cx_b: float = q[0]
				var cy_b: float = q[1]
				var cc := Color(q[2])
				box(ci, cx_b, cy_b, 0, 18, 12, 9.0, cc)
				box(ci, cx_b, cy_b, 9.0, 18, 12, 3.6, cc.lightened(0.16))
				# Gilded corner straps & brass lockplate
				for sx: float in [cx_b + 3.0, cx_b + 15.0]:
					ci.draw_line(p3(sx, cy_b + 12.1, 0.5), p3(sx, cy_b + 12.1, 12.4), Color("e3b85c"), 1.3)
				ci.draw_circle(p3(cx_b + 9.0, cy_b + 12.2, 8.8), 2.1, Color("f6d068"))
			# Front-left: stacked pyramid of golden sycee ingots (金元宝)
			for gp: Vector3 in [Vector3(19, 39, 1.5), Vector3(25, 39, 1.5), Vector3(22, 43, 1.5), Vector3(22, 40.5, 4.5)]:
				disc(ci, gp.x, gp.y, gp.z, 3.1, Color("d49e38"))
				disc(ci, gp.x, gp.y, gp.z + 1.2, 2.2, Color("ffe284"))
			# Front-right: gleaming cluster of faceted cyan spirit stones (灵石)
			for sp: Array in [[39.0, 41.0, 8.0], [44.5, 42.5, 6.5], [42.0, 38.0, 10.5]]:
				var base := p3(sp[0], sp[1], 0.8)
				var h_s: float = sp[2]
				Art.poly(ci, [base + Vector2(-3.2, 0), base + Vector2(-2.2, -h_s * 0.7), base + Vector2(0, -h_s), base + Vector2(2.4, -h_s * 0.65), base + Vector2(3.2, 0)], Color("5ad2cc"), O, 0.9)
				Art.poly(ci, [base + Vector2(-2.2, -h_s * 0.7), base + Vector2(0, -h_s), base + Vector2(0.4, -0.5), base + Vector2(-2.6, -0.5)], Color("bafaf4"))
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
			# Beast Garden (灵兽园, 4x3: w=128, d=96) — lush meadow with wildflowers, shingled timber shelter, stone water trough, hay bale & fence.
			quad(ci, p3(2, 2), p3(w - 2, 2), p3(w - 2, d - 2), p3(2, d - 2), Color("67843a"), false)
			disc(ci, w * 0.56, d * 0.58, 0.2, 26.0, Color("7b9a44", 0.55))
			for k in 28:
				var gx := 8.0 + (k * 37) % int(w - 16)
				var gy := 8.0 + (k * 23) % int(d - 16)
				var gp := p3(gx, gy)
				ci.draw_line(gp, gp - Vector2(0, 4.2), Color("9ab854"), 1.3)
				if k % 5 == 0:
					ci.draw_circle(gp - Vector2(0, 4.5), 1.3, Color("f6e6a2") if k % 10 == 0 else Color("f2b0be"))
			# Back-left: cozy shingled timber beast shelter with warm straw bedding inside
			box(ci, 9, 9, 0, 36, 24, 15, Color("8f6034"))
			quad(ci, p3(18, 33.1, 0), p3(35, 33.1, 0), p3(35, 33.1, 11.5), p3(18, 33.1, 11.5), Color("24140c"))
			quad(ci, p3(20, 33.0, 0.2), p3(33, 33.0, 0.2), p3(33, 33.0, 3.0), p3(20, 33.0, 3.0), Color("d9b864"), false)
			roof(ci, 8, 8, 38, 26, 16.2, 11.0, Color("467c52"), 2.8)
			# Back-right: dressed stone watering trough with shimmering water & tied golden hay bale beside it
			box(ci, w - 45, 14, 0, 30, 11, 6.8, Color("8f8a7c"))
			quad(ci, p3(w - 42.5, 16, 7.0), p3(w - 17.5, 16, 7.0), p3(w - 17.5, 23, 7.0), p3(w - 42.5, 23, 7.0), Color("4f96b8"), false)
			ci.draw_line(p3(w - 39, 18.5, 7.1), p3(w - 28, 18.5, 7.1), Color("bfefff", 0.72), 1.2)
			box(ci, w - 34, 31, 0, 15, 10, 7.5, Color("d4b158"))
			ci.draw_line(p3(w - 29, 41.1, 0.5), p3(w - 29, 41.1, 7.5), Color("7a4e26"), 1.2)
			ci.draw_line(p3(w - 24, 41.1, 0.5), p3(w - 24, 41.1, 7.5), Color("7a4e26"), 1.2)
			# Split-rail cedar enclosure with gilded-cap gateposts
			for k in range(0, int(w) + 1, 16):
				if absf(k - w * 0.5) > 14:
					rod(ci, Vector3(k, d - 2, 0), Vector3(k, d - 2, 14), wood, 2.6)
					if absf(absf(k - w * 0.5) - 16.0) < 3.0:
						ci.draw_circle(p3(k, d - 2, 15.2), 1.9, Color("e6bd5c"))
			for k in range(0, int(d) + 1, 16):
				rod(ci, Vector3(w - 2, k, 0), Vector3(w - 2, k, 14), wood, 2.6)
			for z: float in [6.0, 11.0]:
				rod(ci, Vector3(0, d - 2, z), Vector3(w * 0.5 - 16, d - 2, z), wood.lightened(0.12), 1.8)
				rod(ci, Vector3(w * 0.5 + 16, d - 2, z), Vector3(w, d - 2, z), wood.lightened(0.12), 1.8)
				rod(ci, Vector3(w - 2, 0, z), Vector3(w - 2, d, z), wood.lightened(0.12), 1.8)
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
			# Contest Stage (比武擂台, 4x4: w=128, d=128) — stepped cedar Lei Tai, crimson silk ring, gilded Taiji, five-element swallowtail banners & gong.
			# Five-element banners along north edge drawn first (back-to-front order)
			for k in 5:
				var c: Color = [Color("66758c"), Color("2f6592"), Color("a2452f"), Color("b8893c"), Color("4a7f52")][k]
				var bx := 22.0 + k * (w - 44.0) / 4.0
				rod(ci, Vector3(bx, 6, 0), Vector3(bx, 6, 44), Color("6e3b22"), 2.2)
				ci.draw_circle(p3(bx, 6, 45.2), 1.8, Color("e6bd5c"))
				var ft := p3(bx, 6, 42.5)
				Art.poly(ci, [ft, ft + Vector2(12, 1.5), ft + Vector2(9.5, 9.5), ft + Vector2(12, 17.5), ft + Vector2(0, 16.5)], c, Color("e3b85c"), 1.0)
			# Back corner pillars behind dais
			for q: Vector2 in [Vector2(14, 14), Vector2(w - 14, 14)]:
				rod(ci, Vector3(q.x, q.y, 0), Vector3(q.x, q.y, 32), Color("7d2620"), 3.8)
				ci.draw_circle(p3(q.x, q.y, 33.4), 2.5, Color("f0c45c"))
			# Stepped stone-and-cedar Lei Tai platform + south entry steps
			box(ci, 10, 10, 0, w - 20, d - 20, 3.5, Color("8a8576"))
			box(ci, 14, 14, 3.5, w - 28, d - 28, 6.0, Color("8c5b34"))
			box(ci, w * 0.5 - 12, d - 10, 0, 24, 6, 4.0, Color("9a9486"))
			quad(ci, p3(18, 18, 9.7), p3(w - 18, 18, 9.7), p3(w - 18, d - 18, 9.7), p3(18, d - 18, 9.7), Color("a22e26"))
			quad(ci, p3(21, 21, 9.8), p3(w - 21, 21, 9.8), p3(w - 21, d - 21, 9.8), p3(21, d - 21, 9.8), Color("b8382e"), false)
			# Gilded martial compass & Yin-Yang center emblem
			ring(ci, w * 0.5, d * 0.5, 9.9, 30.0, Color("f0c45c"), 2.4)
			ring(ci, w * 0.5, d * 0.5, 9.95, 25.5, Color("d99e3e"), 1.0)
			ring(ci, w * 0.5, d * 0.5, 10.0, 10.5, Color("f0c45c"), 1.8)
			disc(ci, w * 0.5, d * 0.5, 10.0, 6.0, Color("f2e6c8"))
			disc(ci, w * 0.5 + 1.6, d * 0.5 + 1.0, 10.05, 3.8, Color("2d3844"))
			# Front corner pillars & framed bronze challenge gong
			for q: Vector2 in [Vector2(14, d - 14), Vector2(w - 14, d - 14)]:
				rod(ci, Vector3(q.x, q.y, 3.5), Vector3(q.x, q.y, 32), Color("7d2620"), 3.8)
				ci.draw_circle(p3(q.x, q.y, 33.4), 2.5, Color("f0c45c"))
			rod(ci, Vector3(22, d - 5, 0), Vector3(22, d - 5, 22), Color("6e2c1e"), 2.2)
			rod(ci, Vector3(34, d - 5, 0), Vector3(34, d - 5, 22), Color("6e2c1e"), 2.2)
			rod(ci, Vector3(20, d - 5, 21), Vector3(36, d - 5, 21), Color("6e2c1e"), 2.0)
			ci.draw_circle(p3(28, d - 5, 12.5), 5.6, O)
			ci.draw_circle(p3(28, d - 5, 12.5), 4.6, Color("e3b54e"))
			ci.draw_circle(p3(28, d - 5, 12.5), 2.0, Color("fff0a8"))
		"altar":
			# Sect Heaven Altar (祭天坛) — back obelisks, 3-tiered white-marble dais with sapphire Bagua disc, front obelisks.
			for q: Vector2 in [Vector2(9, 9), Vector2(w - 9, 9)]:
				box(ci, q.x - 5.5, q.y - 5.5, 0, 11, 11, 5, Color("8a8578"))
				box(ci, q.x - 4.2, q.y - 4.2, 5, 8.4, 8.4, 29, Color("b08e4a"))
				ci.draw_circle(p3(q.x, q.y, 40), 5.6, O)
				ci.draw_circle(p3(q.x, q.y, 40), 4.4, Color("7cece4"))
				ci.draw_circle(p3(q.x, q.y, 40) + Vector2(-1.2, -1.2), 1.5, Color.WHITE)
			for k in 3:
				var col_m := Color("b4b6b2").lightened(k * 0.08)
				box(ci, 12 + k * 13, 12 + k * 13, k * 4.2, w - 24 - k * 26, d - 24 - k * 26, 4.2, col_m)
			var cx := w * 0.5
			var cy := d * 0.5
			disc(ci, cx, cy, 12.8, 22.0, Color("1f3c5c"))
			ring(ci, cx, cy, 12.9, 22.0, Color("f0c45c"), 2.2)
			ring(ci, cx, cy, 12.95, 14.5, Color("7fd8d2"), 1.2)
			for k in 8:
				var a := k * TAU / 8.0
				ci.draw_line(p3(cx + cos(a) * 14.5, cy + sin(a) * 14.5, 12.95), p3(cx + cos(a) * 21.5, cy + sin(a) * 21.5, 12.95), Color("f0c45c"), 1.3)
			disc(ci, cx, cy, 13.0, 7.6, Color("c83b28"))
			disc(ci, cx, cy, 13.1, 3.6, Color("f6d470"))
			for q: Vector2 in [Vector2(9, d - 9), Vector2(w - 9, d - 9)]:
				box(ci, q.x - 5.5, q.y - 5.5, 0, 11, 11, 5, Color("8a8578"))
				box(ci, q.x - 4.2, q.y - 4.2, 5, 8.4, 8.4, 29, Color("b08e4a"))
				ci.draw_circle(p3(q.x, q.y, 40), 5.6, O)
				ci.draw_circle(p3(q.x, q.y, 40), 4.4, Color("7cece4"))
				ci.draw_circle(p3(q.x, q.y, 40) + Vector2(-1.2, -1.2), 1.5, Color.WHITE)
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
	# Raised stone or cedar terrace curb around the plot
	box(ci, 0, 0, 0, w, d, 2.4, Color("8a8272") if field else Color("784d2c"))
	quad(ci, p3(4.5, 4.5, 2.5), p3(w - 4.5, 4.5, 2.5), p3(w - 4.5, d - 4.5, 2.5), p3(4.5, d - 4.5, 2.5), Color("467582") if field else Color("563a24"), false)
	if field:
		# Subtle sunlit water reflection across flooded rice terrace
		quad(ci, p3(8, 8, 2.55), p3(w * 0.65, 8, 2.55), p3(w * 0.45, d - 8, 2.55), p3(8, d - 8, 2.55), Color("74b2bc", 0.35), false)
	for y in range(12, int(d - 4), 13):
		if field:
			ci.draw_line(p3(6, y + 6, 2.6), p3(w - 6, y + 6, 2.6), Color("94804a"), 2.4)
			ci.draw_line(p3(6, y + 5, 2.7), p3(w - 6, y + 5, 2.7), Color("c4b278", 0.65), 1.0)
		else:
			quad(ci, p3(6, y - 4, 2.6), p3(w - 6, y - 4, 2.6), p3(w - 6, y + 4.5, 2.6), p3(6, y + 4.5, 2.6), Color("432b1a"), false)
		if r.growth < 0: continue
		var tall: float = 4.2 + r.growth * 13.5
		var c := Color("579a3c").lerp(Color("e6bb48") if field else Color("49a896"), r.growth * r.growth)
		for x in range(11, int(w - 5), 10):
			var b := p3(x, y, 2.6)
			for k: float in [-3.2, 0.0, 3.2]:
				ci.draw_line(b, b + Vector2(k, -tall + absf(k) * 0.8), c.darkened(0.28 if k > 0 else 0.0), 1.7)
			if field and r.growth > 0.75:
				ci.draw_circle(b + Vector2(1.5, -tall + 1.0), 1.5, Color("f6dc7a"))
			elif not field and r.growth > 0.65:
				ci.draw_circle(b + Vector2(0, -tall), 2.5, Color("9ce8ff"))
				ci.draw_circle(b + Vector2(0, -tall), 1.1, Color("fff0a2"))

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

