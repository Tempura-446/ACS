class_name Painter
## Paints people and beasts from smooth curves. Studio turns the result into textures.

const SKIN := [Color("ffe6cc"), Color("f8d2ac"), Color("e6b488"), Color("bd8558")]
const HAIR := [Color("1b1c30"), Color("33202c"), Color("5b3322"), Color("b9bfd2"), Color("1d3044")]
const LINE := Color("3a1f1c")
static var _turn := 0.0  ## how far the head turns to its right; features slide round it like a cylinder

static func turn(v: Vector2) -> Vector2:
	if _turn == 0: return v
	return Vector2(128 + 64 * sin(asin(clampf((v.x - 128) / 64, -1, 1)) - _turn), v.y)

## A soft-edged patch of light or shade.
static func soft(ci: CanvasItem, c: Vector2, r: Vector2, col: Color, a := 0.5) -> void:
	for i in 10: Art.oval(ci, c, r * (1 - i / 11.0), Color(col, a / 9))

## A smooth curve through the points (Catmull-Rom).
static func sp(p: Array, closed := true, steps := 8) -> PackedVector2Array:
	if _turn != 0: p = p.map(turn)
	var out := PackedVector2Array()
	var n := p.size()
	for i in (n if closed else n - 1):
		var a: Vector2 = p[(i - 1 + n) % n] if closed or i > 0 else p[0]
		var b: Vector2 = p[i]
		var c: Vector2 = p[(i + 1) % n]
		var d: Vector2 = p[(i + 2) % n] if closed or i + 2 < n else p[n - 1]
		for k in steps: out.append(b.cubic_interpolate(c, a, d, k / float(steps)))
	if not closed: out.append(p[n - 1])
	return out

static func shape(ci: CanvasItem, p: Array, col: Color, line := Color.TRANSPARENT, w := 1.0) -> void:
	var pts := sp(p)
	if Geometry2D.triangulate_polygon(pts).is_empty(): pts = Geometry2D.convex_hull(pts)
	ci.draw_colored_polygon(pts, col)
	if line.a > 0:
		pts.append(pts[0])
		ci.draw_polyline(pts, line, w, true)

static func stroke(ci: CanvasItem, p: Array, col: Color, w := 1.0) -> void:
	ci.draw_polyline(sp(p, false), col, w, true)

## A tapering brush stroke.
static func brush(ci: CanvasItem, p: Array, col: Color, w: float) -> void:
	var c := sp(p, false)
	for i in c.size() - 1:
		var u := i / float(c.size() - 1)
		ci.draw_line(c[i], c[i + 1], col, maxf(0.5, w * sin(PI * clampf(u * 0.86 + 0.12, 0, 1))), true)

static func flip(p: Array, axis := 128.0) -> Array:
	return p.map(func(v: Vector2) -> Vector2: return Vector2(axis * 2 - v.x, v.y))

## Hair: 0 headband and ponytail, 1 tied topknot, 2 long and loose, 3 twin buns, 4 long with flowers, 5 side tail.
static func traits(d: Dictionary) -> Dictionary:
	var l: int = d.look
	var style := (l / 20) % 6
	return {"skin": SKIN[l % 4], "hair": HAIR[(l / 4) % 5], "style": style, "soft": style >= 3, "long": style in [2, 4], "slim": ((l / 100) % 10) / 9.0,
		"eye": (l / 7) % 3, "beard": style < 3 and (l / 11) % 5 == 0, "mark": (l / 13) % 5, "ribbon": [Color("d8412f"), Color("e9b93f"), Color("4f8fd0"), Color("e889a0"), Color("5fae74")][(l / 17) % 5]}

static func shine(hair: Color) -> Color:
	return hair.lerp(Color("8fa8ea") if hair.b >= hair.r else Color("e0935a"), 0.55) if hair.v < 0.6 else Color("f4f7ff")

## One lock of hair, thick at the root and pointed at the tip, with a glint along it.
static func lock(ci: CanvasItem, a: Vector2, b: Vector2, w: float, bend: float, hair: Color, gleam := true) -> void:
	var dir := b - a
	var n := dir.orthogonal().normalized()
	var at := func(u: float, side: float) -> Vector2: return a + dir * u + n * (sin(PI * u) * bend + side * w * 0.5 * (1.0 - pow(u, 2.2)))
	shape(ci, [at.call(0.0, -1.0), at.call(0.35, -1.08), at.call(0.7, -1.0), b, at.call(0.7, 1.0), at.call(0.35, 1.08), at.call(0.0, 1.0)], hair, hair.darkened(0.62), 1.5)
	brush(ci, [at.call(0.1, 0.55), at.call(0.5, 0.6), at.call(0.9, 0.3)], hair.darkened(0.4), w * 0.26)
	if gleam:
		brush(ci, [at.call(0.3, -0.45), at.call(0.42, -0.4), at.call(0.58, -0.4)], shine(hair), w * 0.42)
		brush(ci, [at.call(0.34, 0.1), at.call(0.44, 0.12), at.call(0.53, 0.1)], shine(hair).lerp(hair, 0.35), w * 0.25)

static func robe(d: Dictionary) -> Color:
	if not d.get("law", ""): return Color("8f9a92")
	return {"wood": Color("3c7d5c"), "fire": Color("a23c30"), "earth": Color("a77b3a"), "metal": Color("7d8798"), "water": Color("2f6699")}[Data.LAWS[d.law].el]

# --- portrait, 256 x 320 ---

static func bust(ci: CanvasItem, d: Dictionary) -> void:
	var t := traits(d)
	var skin: Color = t.skin
	var hair: Color = t.hair
	var c := robe(d)
	var shade := skin.darkened(0.16).lerp(Color("c0604a"), 0.34)
	var realm: int = mini(3, Data.STAGES[d.stage].realm)
	_turn = 0.0
	_backdrop(ci, c, realm)
	ci.draw_set_transform(Vector2(-18, -8), 0, Vector2(1.14, 1.14))
	_back_hair(ci, t, hair)

	# neck, with the chin's shadow
	shape(ci, [Vector2(110, 168), Vector2(112, 206), Vector2(96, 226), Vector2(128, 254), Vector2(162, 226), Vector2(147, 204), Vector2(149, 160)], skin, LINE, 1.2)
	shape(ci, [Vector2(110, 172), Vector2(113, 196), Vector2(128, 210), Vector2(140, 212), Vector2(147, 200), Vector2(148, 164)], shade)
	_clothes(ci, c, realm, t)

	# the near ear
	shape(ci, [Vector2(168, 134), Vector2(178, 128), Vector2(180, 144), Vector2(171, 163), Vector2(166, 156)], skin, LINE, 1.3)
	stroke(ci, [Vector2(171, 137), Vector2(176, 136), Vector2(172, 152)], shade.darkened(0.2), 1.8)
	if t.soft or t.mark == 2:
		ci.draw_circle(Vector2(172, 167), 3, Look.GOLD)
		ci.draw_line(Vector2(172, 168), Vector2(172, 180), Look.GOLD, 1.8)
		ci.draw_circle(Vector2(172, 183), 4, t.ribbon)

	_turn = 0.10
	var j: float = (0.0 if t.soft else 4.0) - t.slim * 2.0
	shape(ci, [Vector2(85, 112), Vector2(85, 138), Vector2(91 - j * 0.4, 160), Vector2(105 - j, 180), Vector2(119 - j * 0.6, 193), Vector2(126, 196.5), Vector2(133 + j * 0.6, 193), Vector2(150 + j, 179), Vector2(165 + j * 0.4, 160), Vector2(172, 138), Vector2(173, 112), Vector2(160, 82), Vector2(128, 72), Vector2(96, 82)], skin, LINE, 1.8)
	# one clean step of shadow down the near side, as cel painters did it
	shape(ci, [Vector2(172, 112), Vector2(171, 138), Vector2(164 + j * 0.4, 160), Vector2(149 + j, 178), Vector2(133 + j * 0.6, 192), Vector2(148, 172), Vector2(158, 152), Vector2(162, 130)], Color(shade, 0.85))
	_turn = 0.0
	soft(ci, Vector2(97, 166), Vector2(13, 7), Color("ee6a58"), 0.34 if t.soft else 0.16)
	soft(ci, Vector2(143, 166), Vector2(14, 7), Color("e8604e"), 0.36 if t.soft else 0.18)

	_turn = 0.17
	_eyes(ci, d, t, hair, skin)
	# a small nose: only its tip and the shadow under it
	stroke(ci, [Vector2(125, 158), Vector2(121.5, 165.5), Vector2(126, 168)], shade.darkened(0.42), 1.9)
	shape(ci, [Vector2(127, 160), Vector2(132, 166), Vector2(126, 169), Vector2(124, 167)], shade)
	var glad: float = clampf((d.mood - 45) / 40.0, -1, 1)
	var dark := Color("7a2a26")
	var half := 7.5 if t.soft else 10.0
	stroke(ci, [Vector2(127 - half, 179.5 - glad * 2), Vector2(127, 180.5 + glad), Vector2(127 + half, 179.5 - glad * 2)], dark, 2.2)
	if t.soft: shape(ci, [Vector2(121, 181), Vector2(127, 182), Vector2(133, 181), Vector2(127, 185.5)], Color("e2665c"))
	else: stroke(ci, [Vector2(123, 186), Vector2(131, 186)], shade.darkened(0.15), 1.6)
	if t.beard:
		for side: float in [-1.0, 1.0]: brush(ci, [Vector2(127 + side * 2, 174), Vector2(127 + side * 11, 176), Vector2(127 + side * 17, 188)], hair, 4.4)
		for x: float in [-7, 0, 7]: lock(ci, Vector2(127 + x * 0.6, 188), Vector2(126 + x * 0.7, 222 - absf(x)), 8, 0, hair, false)
	if t.mark == 0 and t.style != 0: shape(ci, [Vector2(128, 118), Vector2(131, 124), Vector2(128, 130), Vector2(125, 124)], Color("e03c2c"))
	if d.get("scars", []): stroke(ci, [Vector2(147, 158), Vector2(152, 166), Vector2(154, 176)], Color("b23a32"), 2.8)
	_turn = 0.0

	_front_hair(ci, t, hair, skin)
	_crown(ci, realm, hair, c, t)
	ci.draw_set_transform(Vector2.ZERO)
	if realm == 3:
		for i in 22:
			var a := i * 2.4
			ci.draw_circle(Vector2(128, 130) + Vector2.from_angle(a) * (92 + (i * 37) % 28), 1.8 + (i % 3) * 0.7, Color(1, 0.86, 0.5))

## What hangs behind the head and shoulders.
static func _back_hair(ci: CanvasItem, t: Dictionary, hair: Color) -> void:
	var deep := hair.darkened(0.3)
	shape(ci, [Vector2(130, 44), Vector2(92, 58), Vector2(74, 96), Vector2(76, 140), Vector2(92, 176), Vector2(132, 184), Vector2(172, 176), Vector2(190, 140), Vector2(190, 94), Vector2(170, 58)], deep, LINE, 1.6)
	match int(t.style):
		0:
			for p: Array in [[Vector2(166, 66), Vector2(232, 158), 26.0, -26.0], [Vector2(170, 74), Vector2(214, 196), 24.0, -20.0], [Vector2(172, 80), Vector2(196, 214), 18.0, -10.0]]: lock(ci, p[0], p[1], p[2], p[3], hair)
			for p: Array in [[Vector2(176, 118), Vector2(236, 134), Vector2(248, 176)], [Vector2(176, 120), Vector2(222, 152), Vector2(228, 206)]]: brush(ci, p, t.ribbon, 10)
		2, 4:
			for i in 9:
				var x := 74.0 + i * 14
				lock(ci, Vector2(lerpf(130, x, 0.8), 110), Vector2(x + (x - 130) * 0.22, 292 - absf(x - 130) * 0.5), 24, (x - 130) * -0.05, hair if i % 2 else deep, i % 2 == 1)
		5:
			for p: Array in [[Vector2(178, 104), Vector2(214, 246), 30.0, -20.0], [Vector2(182, 106), Vector2(196, 270), 26.0, -14.0], [Vector2(184, 104), Vector2(232, 214), 18.0, -18.0]]: lock(ci, p[0], p[1], p[2], p[3], hair)

static func _backdrop(ci: CanvasItem, c: Color, realm: int) -> void:
	var dark := c.lerp(Color("160d12"), 0.84)
	var glow := c.lerp(Color("4a2c28"), 0.45)
	ci.draw_rect(Rect2(0, 0, 256, 320), dark)
	for i in 24: ci.draw_circle(Vector2(96, 120), 190 - i * 7.5, Color(glow, 0.075))
	if realm == 3: for i in 3: ci.draw_arc(Vector2(128, 130), 104 + i * 7, 0, TAU, 72, Color(1, 0.83, 0.42, 1.0 - i * 0.3), 3)

static func _clothes(ci: CanvasItem, c: Color, realm: int, t: Dictionary) -> void:
	shape(ci, [Vector2(-6, 336), Vector2(14, 268), Vector2(58, 240), Vector2(98, 221), Vector2(128, 262), Vector2(158, 221), Vector2(198, 240), Vector2(242, 268), Vector2(262, 336)], c, LINE, 2)
	for f: Array in [[Vector2(50, 246), Vector2(42, 280), Vector2(48, 322)], [Vector2(26, 266), Vector2(24, 296), Vector2(14, 322)], [Vector2(76, 262), Vector2(82, 292), Vector2(80, 322)]]:
		brush(ci, f, c.darkened(0.34), 5)
		brush(ci, flip(f), c.darkened(0.42), 6)
	for f: Array in [[Vector2(60, 243), Vector2(34, 258), Vector2(20, 276)]]:
		brush(ci, f, c.lightened(0.26), 4)
		brush(ci, flip(f), c.lightened(0.1), 3)
	var white := Color("efe9da")
	Art.poly(ci, [Vector2(152, 214), Vector2(163, 219), Vector2(118, 290), Vector2(104, 280)], white, LINE, 1.4)
	Art.poly(ci, [Vector2(104, 214), Vector2(93, 219), Vector2(142, 300), Vector2(154, 286)], white, LINE, 1.4)
	var trim := c.darkened(0.45) if realm < 2 else Color("c1974a")
	Art.poly(ci, [Vector2(163, 217), Vector2(180, 226), Vector2(122, 326), Vector2(98, 326)], trim, LINE, 1.6)
	# the wearer's left side folds over the right
	ci.draw_colored_polygon([Vector2(82, 232), Vector2(146, 330), Vector2(70, 330), Vector2(70, 240)], c)
	brush(ci, [Vector2(90, 256), Vector2(100, 290), Vector2(100, 322)], c.darkened(0.34), 5)
	soft(ci, Vector2(58, 262), Vector2(44, 26), c.lightened(0.5), 0.45)
	soft(ci, Vector2(226, 300), Vector2(52, 60), Color("14080c"), 0.6)
	soft(ci, Vector2(150, 240), Vector2(44, 26), Color("14080c"), 0.5)
	Art.poly(ci, [Vector2(93, 217), Vector2(76, 226), Vector2(142, 326), Vector2(168, 326)], trim, LINE, 1.6)
	ci.draw_line(Vector2(88, 222), Vector2(157, 326), trim.lightened(0.4), 1.5, true)
	var gold := Color("e6b84c") if realm >= 1 else c.lightened(0.45)
	if t.soft:
		# a pointed shoulder cape
		for f in 2:
			var cape := [Vector2(84, 226), Vector2(58, 238), Vector2(26, 262), Vector2(30, 284), Vector2(52, 276), Vector2(66, 296), Vector2(82, 278), Vector2(100, 288), Vector2(96, 256)]
			if f: cape = flip(cape)
			var col: Color = (t.ribbon as Color).lerp(c, 0.25)
			shape(ci, cape, col if not f else col.darkened(0.22), LINE, 1.8)
			stroke(ci, cape.slice(2, 9), gold, 3)
			var mid := [Vector2(62, 252), Vector2(70, 262), Vector2(62, 272), Vector2(54, 262)]
			shape(ci, flip(mid) if f else mid, gold)
	else:
		# a sleeveless travelling coat over the robe
		for f in 2:
			var coat := [Vector2(92, 222), Vector2(58, 236), Vector2(34, 250), Vector2(44, 290), Vector2(46, 334), Vector2(100, 334), Vector2(86, 280), Vector2(80, 248)]
			if f: coat = flip(coat)
			var col := c.darkened(0.45).lerp(t.ribbon, 0.12)
			shape(ci, coat, col if not f else col.darkened(0.25), LINE, 1.8)
			stroke(ci, [coat[2], coat[3], coat[4]], gold, 3)
			stroke(ci, [coat[7], coat[6], coat[5]], gold, 3)
			brush(ci, [coat[1] + Vector2(0, 8), coat[3] + Vector2(14 if not f else -14, 0), coat[4] + Vector2(20 if not f else -20, -8)], col.lightened(0.22), 5)

static func _eyes(ci: CanvasItem, d: Dictionary, t: Dictionary, hair: Color, skin: Color) -> void:
	var iris: Color = (Look.EL[Data.LAWS[d.law].el] as Color).darkened(0.25) if d.get("law", "") else Color("7a4a2c")
	var tall: float = (11.0 if t.soft else 7.6) + [0.0, 0.8, -0.8][t.eye]
	var tilt: float = [2.0, 0.6, 3.4][t.eye] + (0.0 if t.soft else 1.2)
	var tired: bool = d.mood < 30
	if tired: tall *= 0.72
	var ink := Color("1c1016")
	for s: float in [-1.0, 1.0]:
		var at := func(x: float, y: float) -> Vector2: return Vector2(128 + s * x, y)
		var y := 146.0
		shape(ci, [at.call(12, y + 2), at.call(15, y - tall * 0.7), at.call(24, y - tall), at.call(33, y - tall * 0.72 - tilt * 0.4), at.call(36, y - tilt * 0.6), at.call(32, y + tall * 0.55), at.call(23, y + tall * 0.72), at.call(15, y + tall * 0.5)], Color("fbf7f2"))
		shape(ci, [at.call(12, y - 1), at.call(15, y - tall * 0.75), at.call(24, y - tall), at.call(33, y - tall * 0.8), at.call(36, y - tilt), at.call(32, y - tall * 0.42), at.call(23, y - tall * 0.55), at.call(15, y - tall * 0.3)], Color("a9a3c0"))
		var eye: Vector2 = turn(at.call(23.5, y - tall * 0.1))
		var r := Vector2(7.6 if t.soft else 6.2, tall * 0.88)
		Art.oval(ci, eye, r, ink)
		Art.oval(ci, eye + Vector2(0, r.y * 0.22), r * Vector2(0.8, 0.7), iris)
		Art.oval(ci, eye + Vector2(0, r.y * 0.48), r * Vector2(0.6, 0.36), iris.lightened(0.5))
		Art.oval(ci, eye - Vector2(0, r.y * 0.05), r * Vector2(0.42, 0.44), ink)
		Art.oval(ci, eye + Vector2(-2.6, -r.y * 0.45), Vector2(2.7, 3.0), Color.WHITE)
		ci.draw_circle(eye + Vector2(2.8, r.y * 0.42), 1.5, Color.WHITE)
		# upper lid: one confident stroke, flicked at the outer corner
		brush(ci, [at.call(10.5, y - tall * 0.1), at.call(15, y - tall * 0.82), at.call(24, y - tall * 1.08), at.call(33, y - tall * 0.86), at.call(39.5, y - tilt * 0.9 - 1)], ink, 6.4 if t.soft else 5.6)
		if t.soft: brush(ci, [at.call(34, y - tall * 0.7), at.call(38, y - tall * 0.75 - 1), at.call(42, y - tall * 0.9 - 3)], ink, 3)
		stroke(ci, [at.call(17, y + tall * 0.68), at.call(24, y + tall * 0.8), at.call(32, y + tall * 0.6)], Color(skin.darkened(0.55), 0.9), 1.4)
		stroke(ci, [at.call(16, y - tall * 1.08), at.call(24, y - tall * 1.34), at.call(33, y - tall * 1.08)], skin.darkened(0.36), 1.3)
		var worry := 3.0 if tired else 0.0
		var brow := y - tall - (10.0 if t.soft else 7.5)
		var inner := 2.6 if not t.soft else 0.6
		brush(ci, [at.call(9, brow + inner + 1 - worry), at.call(21, brow - 3), at.call(32, brow - 4), at.call(41, brow + 2 + worry)], hair if hair.v < 0.6 else hair.darkened(0.45), 3.2 if t.soft else 6.0)

static func _front_hair(ci: CanvasItem, t: Dictionary, hair: Color, skin: Color) -> void:
	var style: int = t.style
	var fringe: Array = [
		[[-46, 62], [-34, 44], [-16, 58], [4, 40], [22, 60], [38, 46], [50, 66]],
		[[-48, 62], [-40, 42], [-26, 34], [-9, 50], [6, 43], [28, 32], [44, 42], [52, 66]],
		[[-48, 86], [-42, 58], [30, 34], [44, 58], [54, 88]],
		[[-44, 50], [-31, 45], [-18, 48], [-5, 44], [8, 48], [21, 44], [34, 48], [47, 54]],
		[[-46, 66], [-36, 44], [-22, 34], [24, 34], [40, 48], [52, 70]],
		[[-46, 60], [-30, 52], [-14, 50], [4, 44], [22, 38], [42, 44], [52, 62]]][style]
	var part := Vector2([130, 130, 118, 128, 128, 146][style], 62)
	# shadow thrown on the brow
	for f: Array in fringe: lock(ci, Vector2(126 + f[0] * 0.8, 88), Vector2(125 + f[0] * 0.95, 78 + f[1]), 15, 0, Color(skin.darkened(0.2).lerp(Color("b0523e"), 0.4), 1), false)
	shape(ci, [Vector2(80, 128), Vector2(74, 100), Vector2(88, 60), Vector2(128, 40), Vector2(170, 56), Vector2(190, 98), Vector2(186, 132), Vector2(176, 104), Vector2(158, 88), Vector2(128, 82), Vector2(98, 88), Vector2(86, 106)], hair, LINE, 1.7)
	for i in 11:
		var x := 82.0 + i * 9.6
		var o := Vector2(lerpf(part.x, x, 0.45), 46 + absf(x - 130) * 0.05)
		brush(ci, [o, Vector2(lerpf(part.x, x, 0.85), 62 + absf(x - 130) * 0.1), Vector2(x, 80 + (i % 3) * 6 + absf(x - 130) * 0.12)], hair.darkened(0.42) if i % 2 else hair.lightened(0.1), 3)
	# the ring of shine across the crown
	for i in 12:
		var u := i / 11.0
		var c := Vector2(88 + u * 84, 74 - sin(u * PI) * 13)
		brush(ci, [c - Vector2(0, 5 + (i % 3) * 2), c, c + Vector2((u - 0.5) * 4, 6 + (i % 2) * 4)], shine(hair), 5)
	# the fringe, outer locks first
	var order := range(fringe.size())
	order.sort_custom(func(p: int, q: int) -> bool: return absf(fringe[p][0]) > absf(fringe[q][0]))
	for i: int in order:
		var f: Array = fringe[i]
		var tip := Vector2(127 + f[0], 76 + f[1])
		var root := Vector2(lerpf(part.x, 128 + f[0], 0.72), 70 + absf(f[0]) * 0.12)
		lock(ci, root, tip, 19 if style != 3 else 16, (part.x - tip.x) * 0.1, hair)
	# locks falling in front of the ears
	if style in [2, 3, 4]:
		for side: float in [-1.0, 1.0]:
			var x := 128 + side * 48 + (3.0 if side > 0 else 0.0)
			lock(ci, Vector2(x, 104), Vector2(x + side * 3, 236 if style != 3 else 214), 17, side * 5, hair)
			lock(ci, Vector2(x - side * 5, 104), Vector2(x - side * 5, 186), 11, side * 4, hair)
	else:
		for side: float in [-1.0, 1.0]: lock(ci, Vector2(128 + side * 47, 100), Vector2(128 + side * 43, 176), 12, side * 5, hair)
	var rib: Color = t.ribbon
	match style:
		0:
			# headband across the brow, over the shorter locks
			for k in 2: brush(ci, [Vector2(76, 106), Vector2(100, 99), Vector2(128, 97), Vector2(158, 99), Vector2(187, 108)], [LINE, rib][k], [17.0, 13.0][k])
			brush(ci, [Vector2(84, 101), Vector2(110, 95), Vector2(140, 95)], rib.lightened(0.35), 3)
			for f: Array in [[-24, 58], [6, 50], [30, 58]]: lock(ci, Vector2(128 + f[0] * 0.7, 78), Vector2(127 + f[0], 76 + f[1]), 12, 0, hair)
		3:
			for side: float in [-1.0, 1.0]:
				var c := Vector2(130 + side * 47, 54)
				Art.oval(ci, c, Vector2(23, 22), LINE)
				Art.oval(ci, c, Vector2(21, 20), hair)
				for k in 3: ci.draw_arc(c, 6 + k * 5, PI * 0.9, PI * 1.75, 12, shine(hair) if k == 1 else hair.darkened(0.4), 3)
				for k: Array in [[Vector2(-3, 18), Vector2(side * 12, 50), Vector2(side * 6, 84)], [Vector2(3, 18), Vector2(side * 24, 40), Vector2(side * 26, 70)]]: brush(ci, [c + k[0], c + k[1], c + k[2]], rib, 9)
				Art.oval(ci, c + Vector2(0, 18), Vector2(11, 6), LINE)
				Art.oval(ci, c + Vector2(0, 18), Vector2(9.6, 4.6), rib.lightened(0.2))
		4, 5:
			var c := Vector2(178, 88) if style == 4 else Vector2(180, 100)
			for k in 5: Art.oval(ci, c + Vector2.from_angle(k * TAU / 5 - 0.3) * 9, Vector2(7.4, 7.4), LINE)
			for k in 5: Art.oval(ci, c + Vector2.from_angle(k * TAU / 5 - 0.3) * 9, Vector2(6.2, 6.2), rib.lightened(0.3))
			ci.draw_circle(c, 4.4, Look.GOLD)
			for k in 2: brush(ci, [c + Vector2(4, 8), c + Vector2(10 + k * 9, 34), c + Vector2(6 + k * 16, 62)], rib, 6)

static func _crown(ci: CanvasItem, realm: int, hair: Color, c: Color, t: Dictionary) -> void:
	var metal: Color = [t.ribbon, Color("dfe6ea"), Color("7fd8b8"), Color("f7cb58")][realm]
	if t.style in [1, 2]:
		shape(ci, [Vector2(112, 50), Vector2(108, 32), Vector2(120, 16), Vector2(140, 16), Vector2(152, 32), Vector2(148, 50), Vector2(130, 54)], hair, LINE, 1.7)
		for k in 3: brush(ci, [Vector2(118 + k * 8, 24), Vector2(116 + k * 9, 34), Vector2(118 + k * 8, 46)], shine(hair) if k == 0 else hair.darkened(0.4), 4)
	if realm == 0:
		if t.style in [1, 2]:
			shape(ci, [Vector2(108, 42), Vector2(130, 48), Vector2(152, 42), Vector2(152, 52), Vector2(130, 58), Vector2(108, 52)], metal, LINE, 1.4)
			for k in 2: brush(ci, [Vector2(150, 48), Vector2(172 + k * 8, 54 + k * 8), Vector2(182 + k * 4, 84 + k * 14)], metal, 8)
		return
	if t.style in [1, 2]:
		ci.draw_line(Vector2(86, 38), Vector2(174, 32), LINE, 6.4)
		ci.draw_line(Vector2(87, 38), Vector2(173, 32), metal.darkened(0.12), 3.8)
		ci.draw_circle(Vector2(175, 32), 5, metal)
		var top := 20.0 - realm * 4
		Art.poly(ci, [Vector2(110, 54), Vector2(106, 36), Vector2(115, 40), Vector2(120, top + 6), Vector2(130, top), Vector2(140, top + 6), Vector2(145, 40), Vector2(154, 36), Vector2(150, 54), Vector2(130, 59)], metal, LINE, 1.8)
		brush(ci, [Vector2(116, 50), Vector2(122, 34), Vector2(128, 22)], metal.lightened(0.5), 3)
	else:
		# a jewelled chain over the brow
		stroke(ci, [Vector2(84, 100), Vector2(104, 88), Vector2(126, 100), Vector2(150, 88), Vector2(182, 100)], LINE, 5)
		stroke(ci, [Vector2(84, 100), Vector2(104, 88), Vector2(126, 100), Vector2(150, 88), Vector2(182, 100)], metal, 2.8)
	var gem := Vector2(130, 40) if t.style in [1, 2] else (Vector2(127, 98) if t.style == 0 else Vector2(126, 107))
	ci.draw_circle(gem, 7, LINE)
	ci.draw_circle(gem, 5.6, metal)
	ci.draw_circle(gem, 3.8, c.lightened(0.3))
	ci.draw_circle(gem + Vector2(-1.2, -1.4), 1.4, Color.WHITE)

# --- figure on the map, feet on the origin, about 48 tall ---

const MAP_SKIN := [Color("f6dcc3"), Color("ecc6a2"), Color("d3a077"), Color("a8734e")]
const MAP_HAIR := [Color("17161d"), Color("2a1f22"), Color("4a2f26"), Color("c9ccd0"), Color("1c2430")]

## The same person in the simpler hair the small figures use: 1 is tied up, the others hang loose.
static func map_traits(d: Dictionary) -> Dictionary:
	var t := traits(d)
	t.skin = MAP_SKIN[int(d.look) % 4]
	t.hair = MAP_HAIR[(int(d.look) / 4) % 5]
	t.style = [1, 1, 2, 1, 0, 4][t.style]
	return t

## Poses: stand, sit, fight, walk0, walk1. Add "back_" to stand or walk to see them from behind.
static func body(ci: CanvasItem, d: Dictionary, pose := "stand") -> void:
	var back := pose.begins_with("back_")
	if back: pose = pose.substr(5)
	var stride: float = {"walk0": 1.0, "walk1": -1.0}.get(pose, 0.0)
	var t := map_traits(d)
	var c := robe(d)
	var realm: int = mini(3, Data.STAGES[d.stage].realm)
	var o := Color("1a1416")
	var trim: Color = c.darkened(0.5) if realm < 2 else Color("d3a857")
	var up := Vector2(0, 11) if pose == "sit" else Vector2(0, -absf(stride) * 0.8)
	var m := func(p: Array) -> Array: return p.map(func(v: Vector2) -> Vector2: return v + up)
	var gown := c.darkened(0.22) if realm < 1 else c.lerp(Color("ded6c2"), 0.62)
	if back: gown = c.darkened(0.06)
	var hair: Color = t.hair
	var mane := [Vector2(-1, -43), Vector2(-5, -38), Vector2(-5.8, -30), Vector2(-7.4 - absf(stride), -21), Vector2(-6 - absf(stride), -16), Vector2(-3.6, -19), Vector2(-1.4, -15.6), Vector2(1.4, -20), Vector2(4, -31), Vector2(3.6, -39)]

	if not back:
		for r: Array in [[Vector2(-2, -24), Vector2(-8, -20), Vector2(-9.4, -12), Vector2(-14, -7)], [Vector2(-2, -24), Vector2(-7, -18), Vector2(-7.6, -10), Vector2(-10.5, -4)]]: brush(ci, m.call(r), trim.lightened(0.18), 1.8)
		if t.style != 1: shape(ci, m.call(mane), hair, o, 0.6)

	if pose == "sit":
		_lap(ci, c, gown, trim, o)
	else:
		var wide := 2.6 if pose == "fight" else 0.0
		for s: float in [-1.0, 1.0]:
			var x := s * 2.9 + s * wide
			var y := s * stride * 1.7
			shape(ci, [Vector2(x - 1.6, -4 + y), Vector2(x - 1.7, 0.2 + y), Vector2(x + 1, 0.7 + y), Vector2(x + 2.9, 0.2 + y), Vector2(x + 1.5, -4 + y)], Color("2a2226"), o, 0.4)
			ci.draw_line(Vector2(x - 1.6, 0.5 + y), Vector2(x + 2.7, 0.5 + y), Color("d8d0bd"), 0.6, true)
		shape(ci, [Vector2(-3, -20), Vector2(-5.2 - wide, -3.4), Vector2(-2, -1.8), Vector2(0, -2.6), Vector2(2, -1.8), Vector2(5.2 + wide, -3.4), Vector2(3, -20)], gown, o, 0.5)
		for x: float in [-1.5, 0.2, 1.7]: brush(ci, [Vector2(x * 0.5, -18), Vector2(x, -10), Vector2(x * 1.5, -3)], gown.darkened(0.3), 0.8)
		for s: float in [-1.0, 1.0]:
			var w := s * wide + stride * 1.6
			var lift := maxf(0, -s * stride) * 1.6
			var side := [Vector2(s * (-0.4 if back else 0.6), -21), Vector2(s * 3.9, -21), Vector2(s * 5.6 + w * 0.5, -13), Vector2(s * 9 + w, -3.4 - lift), Vector2(s * 7.4 + w, -1.6 - lift), Vector2(s * 5 + w, -2.4 - lift), Vector2(s * (0.6 if back else 3.4) + w * 0.6, -1.2 - lift), Vector2(s * (0.2 if back else 1.6), -11)]
			shape(ci, side, c if s < 0 else c.darkened(0.14), o, 0.7)
			brush(ci, [Vector2(s * 3, -19), Vector2(s * 4.6 + w * 0.4, -11), Vector2(s * 6.4 + w, -3 - lift)], c.darkened(0.42), 1.1)
			brush(ci, [Vector2(s * 3.8, -19), Vector2(s * 5.6 + w * 0.5, -11), Vector2(s * 7.8 + w, -4 - lift)], c.lightened(0.3), 0.8)
			stroke(ci, [Vector2(s * 3.3 + w * 0.6, -1.9 - lift), Vector2(s * 5 + w, -3.1 - lift), Vector2(s * 7.4 + w, -2.3 - lift), Vector2(s * 8.8 + w, -4 - lift)], trim, 1.2)

	shape(ci, m.call([Vector2(-2.6, -32.6), Vector2(-5.4, -31), Vector2(-5.6, -27), Vector2(-4, -21), Vector2(4, -21), Vector2(5.6, -27), Vector2(5.4, -31), Vector2(2.6, -32.6)]), c, o, 0.7)
	if not back:
		Art.poly(ci, m.call([Vector2(-2.5, -33), Vector2(2.5, -33), Vector2(0.2, -25.6)]), Color("f1ebdc"))
		Art.poly(ci, m.call([Vector2(-1.2, -33), Vector2(1.2, -33), Vector2(0, -30.2)]), (t.skin as Color).darkened(0.1))
		ci.draw_line(Vector2(2.7, -32.6) + up, Vector2(-0.8, -25) + up, trim, 1.3, true)
		ci.draw_line(Vector2(-2.7, -32.6) + up, Vector2(2.6, -22.4) + up, trim, 1.6, true)
	shape(ci, m.call([Vector2(-4.1, -23), Vector2(4.1, -23), Vector2(4.3, -20), Vector2(-4.3, -20)]), trim, o, 0.5)
	ci.draw_line(Vector2(-4, -22.2) + up, Vector2(4, -22.2) + up, trim.lightened(0.35), 0.6, true)
	if back:
		for s: float in [-1.0, 1.0]: brush(ci, m.call([Vector2(0, -21), Vector2(s * 1.6, -15), Vector2(s * 1.2 + stride, -8)]), trim.lightened(0.2), 1.5)
	elif pose != "sit":
		brush(ci, m.call([Vector2(0.4, -20), Vector2(1.2 + stride, -14), Vector2(0.2 + stride, -8)]), trim.lightened(0.22), 1.4)
		ci.draw_circle(Vector2(-3.5 + stride, -15.4) + up, 1.2, Color("8fd9bd"), true, -1, true)
		ci.draw_line(Vector2(-3.5 + stride, -14.2) + up, Vector2(-3.8 + stride, -11) + up, Color("c8453a"), 1.0, true)

	if pose == "fight": _arms_fight(ci, c, trim, o, t.skin)
	elif stride != 0 or back: _arms_swing(ci, c, trim, o, t.skin, up, stride)
	else: _arms_calm(ci, c, trim, o, t.skin, up, pose == "sit")
	if d.get("focus", "") == "guard" and pose != "fight":
		if back:
			ci.draw_line(Vector2(6.4, -31) + up, Vector2(-7, -13) + up, o, 3.2, true)
			ci.draw_line(Vector2(6.4, -31) + up, Vector2(-7, -13) + up, Color("7a3326"), 2, true)
		ci.draw_line(Vector2(6.8, -31.6) + up, Vector2(9.2, -34.9) + up, Look.GOLD, 1.7, true)
		ci.draw_line(Vector2(8, -29.9) + up, Vector2(5.4, -31.8) + up, Look.GOLD, 1.0, true)
	if back: _head_back(ci, t, c, realm, up, mane)
	else: _head(ci, d, t, c, realm, up, pose == "sit")

static func _arms_swing(ci: CanvasItem, c: Color, trim: Color, o: Color, skin: Color, up: Vector2, stride: float) -> void:
	for s: float in [-1.0, 1.0]:
		var fwd := s * stride * 2.2
		var f := func(x: float, y: float) -> Vector2: return Vector2(s * x + fwd * 0.4, y - absf(fwd) * 0.3) + up
		Art.oval(ci, f.call(7.4, -12.6), Vector2(1.5, 1.6), skin)
		_sleeve(ci, [f.call(4, -31.6), f.call(6.6, -28.8), f.call(8.6, -21), f.call(10.4, -13.4), f.call(6.4, -12.4), f.call(4.6, -19), f.call(4.4, -25)], [f.call(10.2, -13.8), f.call(8.2, -12.6), f.call(6.4, -12.8)], c.lightened(0.06) if s < 0 else c.darkened(0.12), trim, o)
		brush(ci, [f.call(5.8, -27), f.call(6.8, -20), f.call(8, -14.4)], c.darkened(0.38), 1.0)

static func _head_back(ci: CanvasItem, t: Dictionary, c: Color, realm: int, up: Vector2, mane: Array) -> void:
	var o := Color("1a1416")
	var hair: Color = t.hair
	var m := func(p: Array) -> Array: return p.map(func(v: Vector2) -> Vector2: return v + up)
	for s: float in [-1.0, 1.0]: Art.oval(ci, Vector2(s * 4.1, -37) + up, Vector2(0.8, 1.2), t.skin)
	if t.style == 1: Art.poly(ci, m.call([Vector2(-1.6, -35), Vector2(1.6, -35), Vector2(1.8, -31.6), Vector2(-1.8, -31.6)]), (t.skin as Color).darkened(0.12))
	shape(ci, m.call([Vector2(-3.4, -34.6), Vector2(-4.7, -39), Vector2(-3.1, -43.6), Vector2(0, -44.8), Vector2(3.1, -43.6), Vector2(4.7, -39), Vector2(3.4, -34.6), Vector2(0, -33.4)]), hair, o, 0.6)
	if t.style != 1:
		shape(ci, m.call([Vector2(-3.6, -40), Vector2(-4.4, -33), Vector2(-4.2, -25), Vector2(-3, -17), Vector2(0, -14.6), Vector2(3, -17), Vector2(4.2, -25), Vector2(4.4, -33), Vector2(3.6, -40)]), hair, o, 0.6)
		ci.draw_line(Vector2(-3.4, -28) + up, Vector2(3.4, -28) + up, c.lightened(0.3), 1.2, true)
	for x: float in [-2, 0.6]: stroke(ci, m.call([Vector2(x * 0.5, -43.4), Vector2(x * 1.3, -39), Vector2(x * 1.4, -33)]), hair.lightened(0.3), 0.8)
	_topknot(ci, hair, c, realm, up)

static func _lap(ci: CanvasItem, c: Color, gown: Color, trim: Color, o: Color) -> void:
	shape(ci, [Vector2(-4, -11), Vector2(-9, -7), Vector2(-14, -2.4), Vector2(-11, 0.6), Vector2(-4, 0), Vector2(0, 1.2), Vector2(4, 0), Vector2(11, 0.6), Vector2(14, -2.4), Vector2(9, -7), Vector2(4, -11)], c, o, 0.8)
	shape(ci, [Vector2(-3, -7), Vector2(0, -8), Vector2(3, -7), Vector2(5, -2.4), Vector2(0, -0.6), Vector2(-5, -2.4)], gown, o, 0.4)
	for s: float in [-1.0, 1.0]:
		brush(ci, [Vector2(s * 4, -9), Vector2(s * 8, -5), Vector2(s * 11, -1.4)], c.darkened(0.36), 1.0)
		brush(ci, [Vector2(s * 3.4, -7), Vector2(s * 6, -3.6), Vector2(s * 8, -0.8)], c.darkened(0.3), 0.8)
		stroke(ci, [Vector2(s * 13.6, -2.4), Vector2(s * 10.8, -0.3), Vector2(s * 4.2, -0.9)], trim, 0.9)
		brush(ci, [Vector2(s * 6, -9), Vector2(s * 9, -6.4), Vector2(s * 12.4, -3)], c.lightened(0.24), 0.6)

static func _sleeve(ci: CanvasItem, pts: Array, cuff: Array, col: Color, trim: Color, o: Color) -> void:
	shape(ci, pts, col, o, 0.7)
	stroke(ci, cuff, trim, 1.1)

static func _arms_calm(ci: CanvasItem, c: Color, trim: Color, o: Color, skin: Color, up: Vector2, seated: bool) -> void:
	for s: float in [-1.0, 1.0]:
		var col := c.lightened(0.06) if s < 0 else c.darkened(0.14)
		var reach := 1.6 if not seated else 0.4
		var f := func(x: float, y: float) -> Vector2: return Vector2(s * x, y) + up
		_sleeve(ci, [f.call(4, -31.6), f.call(6.6, -28.6), f.call(8.2, -22), f.call(9, -14.6), f.call(7, -11.6), f.call(4.6, -14), f.call(reach, -19), f.call(1.8, -21), f.call(4.2, -23.4)], [f.call(8.4, -13.4), f.call(6.8, -12.2), f.call(4.7, -14.6), f.call(reach + 0.2, -18.8)], col, trim, o)
		brush(ci, [f.call(5.8, -27), f.call(6.4, -21), f.call(6.8, -14.6)], col.darkened(0.34), 0.9)
		brush(ci, [f.call(5, -24), f.call(4.8, -20), f.call(5.6, -15.4)], col.darkened(0.28), 0.6)
		brush(ci, [f.call(5.6, -30), f.call(7.4, -24), f.call(8.4, -17)], col.lightened(0.26), 0.5)
	if seated:
		Art.oval(ci, Vector2(0, -18.2) + up, Vector2(2.6, 1.2), skin)
		stroke(ci, [Vector2(-1.4, -18.7) + up, Vector2(0, -19.6) + up, Vector2(1.4, -18.7) + up], skin.darkened(0.35), 0.4)
	else:
		Art.oval(ci, Vector2(0, -19.6) + up, Vector2(2.1, 1.5), skin.darkened(0.3))
		Art.oval(ci, Vector2(0, -19.7) + up, Vector2(1.8, 1.2), skin)

static func _arms_fight(ci: CanvasItem, c: Color, trim: Color, o: Color, skin: Color) -> void:
	_sleeve(ci, [Vector2(-4, -31.6), Vector2(-7.6, -30), Vector2(-13, -27), Vector2(-14.6, -20), Vector2(-11.4, -19.6), Vector2(-9, -24), Vector2(-4.4, -25)], [Vector2(-13.2, -26.4), Vector2(-14.2, -22), Vector2(-13.6, -20)], c.lightened(0.06), trim, o)
	Art.oval(ci, Vector2(-14.4, -26.4), Vector2(1.4, 1.2), skin)
	# blade first, then the sword arm over the hilt
	Art.poly(ci, [Vector2(13.4, -29.4), Vector2(15.2, -28.4), Vector2(27, -46), Vector2(28.4, -49.6), Vector2(25.4, -47)], Color("e8f1f2"), o, 0.5)
	ci.draw_line(Vector2(14.6, -29.4), Vector2(26.6, -47), Color("9fb4bb"), 0.6, true)
	ci.draw_line(Vector2(12.4, -30.6), Vector2(16.4, -27.4), Look.GOLD, 1.4, true)
	ci.draw_line(Vector2(14, -29), Vector2(11.4, -25.4), Color("5b2520"), 1.5, true)
	brush(ci, [Vector2(11.4, -25), Vector2(9.6, -21), Vector2(11, -17)], Color("c8453a"), 1.2)
	_sleeve(ci, [Vector2(4, -31.6), Vector2(8, -31), Vector2(12.4, -29), Vector2(12, -24), Vector2(12.4, -17.6), Vector2(8.4, -19), Vector2(4.4, -25)], [Vector2(12.6, -28), Vector2(12, -23), Vector2(12, -18.4)], c.darkened(0.1), trim, o)
	Art.oval(ci, Vector2(12.8, -27.2), Vector2(1.5, 1.4), skin)

static func _head(ci: CanvasItem, d: Dictionary, t: Dictionary, c: Color, realm: int, up: Vector2, eyes_shut: bool) -> void:
	var o := Color("1a1416")
	var skin: Color = t.skin
	var hair: Color = t.hair
	var m := func(p: Array) -> Array: return p.map(func(v: Vector2) -> Vector2: return v + up)
	Art.poly(ci, m.call([Vector2(-1.3, -34), Vector2(1.3, -34), Vector2(1.5, -31.6), Vector2(0, -30.6), Vector2(-1.5, -31.6)]), skin.darkened(0.2))
	for s: float in [-1.0, 1.0]: Art.oval(ci, Vector2(s * 3.9, -37) + up, Vector2(0.7, 1.1), skin.darkened(0.14))
	shape(ci, m.call([Vector2(-3.8, -39.4), Vector2(-3.5, -36), Vector2(-1.9, -33.6), Vector2(0, -32.6), Vector2(1.9, -33.6), Vector2(3.5, -36), Vector2(3.8, -39.4), Vector2(2.6, -42), Vector2(-2.6, -42)]), skin, o, 0.6)
	shape(ci, m.call([Vector2(3.7, -39), Vector2(3.4, -36), Vector2(1.8, -33.8), Vector2(0.4, -33), Vector2(2, -35.4), Vector2(2.6, -38)]), Color(skin.darkened(0.28), 0.5))
	for s: float in [-1.0, 1.0]:
		Art.oval(ci, Vector2(s * 2.2, -35.5) + up, Vector2(0.9, 0.5), Color(0.85, 0.35, 0.3, 0.28))
		if eyes_shut: stroke(ci, m.call([Vector2(s * 0.9, -37), Vector2(s * 1.7, -36.6), Vector2(s * 2.6, -37.1)]), o, 0.45)
		else:
			Art.oval(ci, Vector2(s * 1.7, -37) + up, Vector2(0.95, 0.72), Color("f7f3ec"))
			Art.oval(ci, Vector2(s * 1.65, -36.95) + up, Vector2(0.52, 0.72), Color("2a1d1c"))
			stroke(ci, m.call([Vector2(s * 0.7, -37.4), Vector2(s * 1.7, -37.9), Vector2(s * 2.9, -37.5)]), o, 0.5)
		stroke(ci, m.call([Vector2(s * 0.8, -38.7), Vector2(s * 1.8, -39.1), Vector2(s * 2.9, -38.6)]), hair if hair.v < 0.6 else hair.darkened(0.4), 0.45)
	ci.draw_line(Vector2(0.2, -36.6) + up, Vector2(0.35, -35.5) + up, skin.darkened(0.32), 0.35, true)
	stroke(ci, m.call([Vector2(-0.8, -34.5), Vector2(0, -34.35), Vector2(0.8, -34.5)]), Color("a5443c"), 0.5)
	if t.beard: brush(ci, m.call([Vector2(0, -33.8), Vector2(0.2, -31), Vector2(0, -28.6)]), hair, 1.2)
	if t.mark == 0: ci.draw_circle(Vector2(0, -39.6) + up, 0.42, Color("c23b30"), true, -1, true)
	var part: float = [0.0, 0.0, 1.9, -0.8, -1.8][t.style]
	var low: float = [-41.2, -41.8, -40.8, -40.2, -41.4][t.style]
	shape(ci, m.call([Vector2(-4.3, -36), Vector2(-4.7, -40), Vector2(-3.1, -43.6), Vector2(0, -44.8), Vector2(3.1, -43.6), Vector2(4.7, -40), Vector2(4.3, -36), Vector2(3.4, -39.6), Vector2(part, low), Vector2(-3.4, -39.6)]), hair, o, 0.5)
	if t.style != 1:
		for s: float in [-1.0, 1.0]:
			brush(ci, m.call([Vector2(s * 4, -39), Vector2(s * 4.5, -34), Vector2(s * 3.9, -29), Vector2(s * 4.4, -25.6)]), hair, 1.3)
	for x: float in [-2.6, -1, 1, 2.6]: stroke(ci, m.call([Vector2(x * 0.3, -44.4), Vector2(x, -43), Vector2(x * 1.25, -41.2)]), Color(hair.lightened(0.28), 0.75), 0.35)
	_topknot(ci, hair, c, realm, up)

static func _topknot(ci: CanvasItem, hair: Color, c: Color, realm: int, up: Vector2) -> void:
	var o := Color("1a1416")
	var m := func(p: Array) -> Array: return p.map(func(v: Vector2) -> Vector2: return v + up)
	shape(ci, m.call([Vector2(-1.8, -44.4), Vector2(-2.1, -46.8), Vector2(-0.8, -48.4), Vector2(0.9, -48.4), Vector2(2.1, -46.8), Vector2(1.8, -44.4)]), hair, o, 0.5)
	stroke(ci, m.call([Vector2(-1.2, -46), Vector2(-0.5, -47.6), Vector2(0.5, -47.8)]), hair.lightened(0.35), 0.4)
	var metal: Color = [c.lightened(0.25), Color("dfe6e4"), Color("7fd0b6"), Color("f2c964")][realm]
	if realm == 0: ci.draw_line(Vector2(-2, -45) + up, Vector2(2, -45) + up, metal, 1.0, true)
	else:
		ci.draw_line(Vector2(-4.4, -45.4) + up, Vector2(4.6, -46.4) + up, o, 1.2, true)
		ci.draw_line(Vector2(-4.4, -45.4) + up, Vector2(4.6, -46.4) + up, metal, 0.7, true)
		Art.poly(ci, m.call([Vector2(-2.1, -44.3), Vector2(-2.3, -46.6), Vector2(-1, -47.4), Vector2(0, -48.8 - realm * 0.8), Vector2(1, -47.4), Vector2(2.3, -46.6), Vector2(2.1, -44.3)]), metal, o, 0.5)
		ci.draw_circle(Vector2(0, -46) + up, 0.6, c.lightened(0.2), true, -1, true)

# --- attackers, facing right ---

static func enemy(ci: CanvasItem, kind: String) -> void:
	var o := Color("15110f")
	if kind == "blade":
		body(ci, {"look": 126, "law": "", "stage": 0, "mood": 20, "scars": []})
		var iron := Color("4a4452")
		shape(ci, [Vector2(-4, -32), Vector2(-7, -22), Vector2(-10, -3), Vector2(0, -1.4), Vector2(10, -3), Vector2(7, -22), Vector2(4, -32)], iron, o, 0.9)
		for x: float in [-5, 0, 5]: brush(ci, [Vector2(x * 0.5, -24), Vector2(x * 0.9, -13), Vector2(x * 1.2, -3)], iron.darkened(0.4), 1.4)
		for s: float in [-1.0, 1.0]: shape(ci, [Vector2(s * 3, -32), Vector2(s * 9, -31), Vector2(s * 9.4, -26), Vector2(s * 4, -27)], Color("85808a"), o, 0.8)
		ci.draw_line(Vector2(-5, -21), Vector2(5, -21), Look.CINNABAR, 2.4, true)
		shape(ci, [Vector2(-4.4, -37), Vector2(4.4, -37), Vector2(3, -32), Vector2(-3, -32)], Color("7d2620"), o, 0.6)
		shape(ci, [Vector2(-8, -41), Vector2(0, -48), Vector2(8, -41), Vector2(0, -42.4)], Color("6d5a38"), o, 0.8)
		Art.poly(ci, [Vector2(9, -18), Vector2(11, -18.6), Vector2(20, -40), Vector2(17, -37)], Color("e4ecee"), o, 0.7)
		ci.draw_line(Vector2(8, -14), Vector2(10.6, -20), Color("6b2a22"), 2.4, true)
		return
	var c: Color = {"wolf": Color("6c6b72"), "boar": Color("6f543e"), "lynx": Color("a9b9b6")}[kind]
	var dark := c.darkened(0.4)
	var bulk := 3.4 if kind == "boar" else 0.0
	for leg: Array in [[-9.5, 1.5], [6.5, -1.5]]:
		shape(ci, [Vector2(leg[0] - 2, -10), Vector2(leg[0] - 2.6 + leg[1], -5), Vector2(leg[0] - 1, 0), Vector2(leg[0] + 2, 0), Vector2(leg[0] + 1.2, -5), Vector2(leg[0] + 3, -10)], dark, o, 0.7)
	if kind == "wolf": shape(ci, [Vector2(-12, -14), Vector2(-19, -13), Vector2(-25, -6), Vector2(-18, -7), Vector2(-12, -9)], c.darkened(0.12), o, 0.9)
	elif kind == "lynx": shape(ci, [Vector2(-12, -14), Vector2(-17, -18), Vector2(-16, -22), Vector2(-13, -18)], dark, o, 0.9)
	else: brush(ci, [Vector2(-13, -14), Vector2(-18, -12), Vector2(-17, -8)], dark, 2)
	shape(ci, [Vector2(-13, -13), Vector2(-10, -17 - bulk * 0.6), Vector2(0, -16.4 - bulk), Vector2(8, -19 - bulk * 1.3), Vector2(12, -15), Vector2(9, -8), Vector2(1, -7 + bulk * 0.4), Vector2(-7, -8.4), Vector2(-12, -8)], c, o, 1)
	shape(ci, [Vector2(-10, -9.4), Vector2(0, -8), Vector2(9, -9), Vector2(6, -11), Vector2(-6, -11.4)], c.darkened(0.25))
	for leg: Array in [[-7, -1.6], [9.5, 1.2]]:
		shape(ci, [Vector2(leg[0] - 3.2, -11), Vector2(leg[0] - 2.4 + leg[1], -5), Vector2(leg[0] - 1.4, 0.8), Vector2(leg[0] + 2.2, 0.8), Vector2(leg[0] + 1.2, -5), Vector2(leg[0] + 3, -11)], c.lightened(0.04), o, 0.8)
	for i in 9:
		var x := -8.0 + i * 2.1
		ci.draw_line(Vector2(x, -15.4 - bulk * 0.8), Vector2(x - 2, -12.6 - bulk * 0.6), c.lightened(0.24) if i % 2 else dark, 0.8, true)
	match kind:
		"wolf", "lynx":
			var lynx := kind == "lynx"
			for x: float in [10.5, 14.5]: Art.poly(ci, [Vector2(x - 2, -21), Vector2(x - 0.6, -29 if lynx else -27.4), Vector2(x + 2.2, -21)], c.darkened(0.2), o, 0.8)
			shape(ci, [Vector2(8, -20), Vector2(11, -23.4), Vector2(16, -22), Vector2(19 if lynx else 24, -17.6), Vector2(19 if lynx else 23.6, -15), Vector2(15, -13.6), Vector2(9, -13)], c.lightened(0.08), o, 0.9)
			shape(ci, [Vector2(8, -19), Vector2(10, -13), Vector2(7, -8), Vector2(3, -12)], c.lightened(0.2), o, 0.5)
			ci.draw_circle(Vector2(18.8 if lynx else 23.6, -17), 1.1, o)
			ci.draw_line(Vector2(16, -15.2), Vector2(18.6 if lynx else 22.6, -15.6), o, 0.8, true)
		"boar":
			Art.poly(ci, [Vector2(10, -23), Vector2(10, -29), Vector2(14, -23)], dark, o, 0.8)
			shape(ci, [Vector2(6, -22), Vector2(13, -24), Vector2(20, -17), Vector2(25, -12), Vector2(24, -8), Vector2(17, -8), Vector2(9, -9)], c.darkened(0.08), o, 1)
			Art.oval(ci, Vector2(24, -10.2), Vector2(1.8, 2.6), Color("a7796a"))
			brush(ci, [Vector2(19, -9), Vector2(23, -12), Vector2(23.6, -18)], Color("f1ead2"), 2.6)
			for i in 6: ci.draw_line(Vector2(-2 + i * 2.6, -20.4 - i * 0.6), Vector2(-3.4 + i * 2.6, -25 - i * 0.6), dark, 1.5, true)
	Art.oval(ci, Vector2(15.5, -18.6), Vector2(1.5, 1.1), Color("ffb03a"))
	Art.oval(ci, Vector2(15.8, -18.6), Vector2(0.6, 1), o)
