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
	var law: String = str(d.get("law", ""))
	if not Data.LAWS.has(law): return Color("8f9a92")
	return {"wood": Color("3c7d5c"), "fire": Color("a23c30"), "earth": Color("a77b3a"), "metal": Color("7d8798"), "water": Color("2f6699")}[Data.LAWS[law].el]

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

## Syncs the valley figure's hair, skin, style, beard, and accent ribbon directly from its displayed painted portrait.
static func map_traits(d: Dictionary) -> Dictionary:
	var p := Portraits.visual_entry(Portraits.pick(d))
	return {
		"skin": p.skin,
		"hair": p.hair,
		"style": int(p.style),
		"soft": bool(p.soft),
		"beard": bool(p.beard),
		"ribbon": p.ribbon,
		"mark": (int(d.get("look", 0)) / 13) % 5,
	}

static func _el_tint(d: Dictionary) -> Color:
	var law: String = str(d.get("law", ""))
	if Data.LAWS.has(law):
		return Look.EL[Data.LAWS[law].el]
	return Color("dbe4ea")

## 0.26.0 Ways of a Sect (道统): ceremonial livery palette & signature attire accents read from Studio.way.
## Keys: robe tint, blend weight, under-gown tint, trim accent, ribbon accent.
const WAY_DRESS := {
	"sword":    {"tint": Color("c9d6e2"), "mix": 0.36, "gown": Color("e8eff5"), "trim": Color("b8ccd8"), "rib": Color("6da0cc")},
	"mercy":    {"tint": Color("9ad0b4"), "mix": 0.38, "gown": Color("eef5ee"), "trim": Color("58a882"), "rib": Color("7ed0a6")},
	"kin":      {"tint": Color("6a9864"), "mix": 0.34, "gown": Color("e2d6bc"), "trim": Color("c48a4a"), "rib": Color("d67b3c")},
	"incense":  {"tint": Color("d49238"), "mix": 0.42, "gown": Color("f2e4c2"), "trim": Color("c43e2a"), "rib": Color("e4b046")},
	"silence":  {"tint": Color("869cb0"), "mix": 0.38, "gown": Color("e5ebf0"), "trim": Color("a9bcc8"), "rib": Color("c6d4de")},
	"hearth":   {"tint": Color("b65c3c"), "mix": 0.36, "gown": Color("f0e2cc"), "trim": Color("d69d46"), "rib": Color("d04b38")},
	"coin":     {"tint": Color("8a4864"), "mix": 0.38, "gown": Color("eedfc4"), "trim": Color("e0b24a"), "rib": Color("c83e36")},
	"cauldron": {"tint": Color("bf5a36"), "mix": 0.36, "gown": Color("efe5d2"), "trim": Color("cf8a3c"), "rib": Color("e06838")},
	"fang":     {"tint": Color("6e2228"), "mix": 0.42, "gown": Color("382428"), "trim": Color("c43a34"), "rib": Color("d64838")},
	"elders":   {"tint": Color("5a4c3e"), "mix": 0.38, "gown": Color("e6dec8"), "trim": Color("c8a45c"), "rib": Color("b49658")},
	"letters":  {"tint": Color("3c5276"), "mix": 0.38, "gown": Color("eef0ec"), "trim": Color("d4d8dc"), "rib": Color("5b84b4")},
	"road":     {"tint": Color("587450"), "mix": 0.34, "gown": Color("ddd4be"), "trim": Color("a67c46"), "rib": Color("c69244")},
	"dark":     {"tint": Color("361a30"), "mix": 0.48, "gown": Color("241422"), "trim": Color("b82c3e"), "rib": Color("c42c44")},
}

static func _way_key(d: Dictionary) -> String:
	var w: String = str(d.get("way", Studio.way))
	return w if WAY_DRESS.has(w) else ""

## Behind-body sect dress pieces rendered behind the torso/shoulders.
static func _way_behind_accent(ci: CanvasItem, way: String, back: bool, pose: String, d: Dictionary, up: Vector2, o: Color, el_col: Color) -> void:
	match way:
		"sword":
			if not back and str(d.get("focus", "")) != "guard" and pose != "fight":
				# Pommel and crossguard peeking diagonally behind shoulder on front poses.
				ci.draw_line(Vector2(6.0, -30.5) + up, Vector2(-6.5, -13.5) + up, o, 2.8, true)
				ci.draw_line(Vector2(6.0, -30.5) + up, Vector2(-6.5, -13.5) + up, Color("4b5c6e"), 1.6, true)
				ci.draw_line(Vector2(6.4, -31.0) + up, Vector2(8.8, -34.2) + up, Color("dce6ee"), 1.5, true)
				ci.draw_line(Vector2(7.6, -29.6) + up, Vector2(5.2, -31.4) + up, el_col.lerp(Look.GOLD, 0.55), 1.1, true)
		"road":
			if not back:
				# Edge of woven bamboo conical hat (斗笠) peeking behind shoulders on front poses.
				var hc := Vector2(0.0, -25.5) + up
				Art.oval(ci, hc, Vector2(9.2, 6.2), o)
				Art.oval(ci, hc, Vector2(8.4, 5.5), Color("b89656"))
		"dark":
			# Drifting twin blood-cinnabar demonic spirit ribbons (opaque for crisp edge=true baking).
			for s: float in [-1.0, 1.0]:
				brush(ci, [Vector2(s * 3.2, -29.0) + up, Vector2(s * 9.5, -24.0) + up, Vector2(s * 12.2, -15.0) + up], Color("b8243a"), 1.7)

## Torso & waist sect accents rendered under arms so folded hands remain in front.
static func _way_torso_accent(ci: CanvasItem, way: String, back: bool, pose: String, up: Vector2, stride: float, o: Color) -> void:
	var m := func(p: Array) -> Array: return p.map(func(v: Vector2) -> Vector2: return v + up)
	match way:
		"mercy":
			# Emerald medicine gourd at hip + lotus jade collar clasp.
			if not back:
				ci.draw_circle(Vector2(0.0, -27.2) + up, 1.3, Color("66c496"))
			if pose != "sit":
				var gp := Vector2(4.2 + stride * 0.5, -16.8) + up
				ci.draw_circle(gp + Vector2(0, -1.6), 1.4, o)
				ci.draw_circle(gp + Vector2(0, 0.4), 2.1, o)
				ci.draw_circle(gp + Vector2(0, -1.6), 1.0, Color("56b888"))
				ci.draw_circle(gp + Vector2(0, 0.4), 1.65, Color("48a478"))
				ci.draw_line(gp + Vector2(-0.8, -0.5), gp + Vector2(0.8, -0.5), Color("d04a38"), 0.8, true)
		"incense":
			# Diagonal vermilion-gold temple kasaya sash across chest/back.
			if back:
				Art.poly(ci, m.call([Vector2(3.6, -32.2), Vector2(5.4, -30.8), Vector2(-3.2, -20.6), Vector2(-4.6, -22.2)]), Color("c63d28"), o, 0.5)
			else:
				Art.poly(ci, m.call([Vector2(-4.8, -31.4), Vector2(-2.6, -32.6), Vector2(4.6, -21.8), Vector2(3.0, -20.2)]), Color("c63d28"), o, 0.5)
				ci.draw_line(Vector2(-3.8, -31.6) + up, Vector2(3.8, -21.0) + up, Look.GOLD, 0.85, true)
				ci.draw_circle(Vector2(-2.6, -29.8) + up, 1.35, Look.GOLD)
		"hearth":
			# Warm cinnabar-gold clan knot pendant & woven waist cord.
			ci.draw_line(Vector2(-4.4, -21.4) + up, Vector2(4.4, -21.4) + up, Color("c83e2e"), 1.2, true)
			if not back and pose != "sit":
				ci.draw_circle(Vector2(0.0, -19.8) + up, 1.5, Color("d84634"))
				ci.draw_circle(Vector2(0.0, -19.8) + up, 0.7, Look.GOLD)
		"coin":
			# Gleaming gilded brass coin medallion belt-clasp.
			if not back:
				ci.draw_circle(Vector2(0.0, -21.5) + up, 2.2, o)
				ci.draw_circle(Vector2(0.0, -21.5) + up, 1.7, Color("ecc254"))
				ci.draw_rect(Rect2(Vector2(-0.6, -22.1) + up, Vector2(1.2, 1.2)), Color("4a2c16"))
		"cauldron":
			# Warm apothecary cream-copper waist apron over lower robe.
			if not back and pose != "sit":
				Art.poly(ci, m.call([Vector2(-3.2, -20.0), Vector2(3.2, -20.0), Vector2(4.0, -9.8), Vector2(0.0, -8.4), Vector2(-4.0, -9.8)]), Color("ede2cc"), Color("a86832"), 0.65)
				ci.draw_line(Vector2(-2.6, -11.2) + up, Vector2(2.6, -11.2) + up, Color("c86832"), 0.85, true)
		"fang":
			# Crimson beast-fang belt stud.
			if not back:
				ci.draw_circle(Vector2(0.0, -21.5) + up, 1.5, Color("d83830"))
		"elders":
			# Solemn ivory-and-gold ancestral ceremonial stole down both lapels.
			if not back:
				for s: float in [-1.0, 1.0]:
					Art.poly(ci, m.call([Vector2(s * 1.4, -32.4), Vector2(s * 3.2, -32.0), Vector2(s * 2.8, -22.2), Vector2(s * 1.2, -22.2)]), Color("e8dec4"), Color("9e7e42"), 0.5)
		"letters":
			# Crisp scholar's wide ivory lapel collar & ink-jade hanging brush-case.
			if not back:
				ci.draw_line(Vector2(-2.9, -32.5) + up, Vector2(2.2, -22.6) + up, Color("f0f2ec"), 1.9, true)
				ci.draw_line(Vector2(2.9, -32.5) + up, Vector2(-0.6, -25.4) + up, Color("f0f2ec"), 1.6, true)
				if pose != "sit":
					ci.draw_line(Vector2(3.8 + stride * 0.4, -20.0) + up, Vector2(4.2 + stride * 0.5, -13.0) + up, Color("2e3c4c"), 1.5, true)
					ci.draw_circle(Vector2(4.2 + stride * 0.5, -12.8) + up, 0.9, Color("d8e2e8"))
		"dark":
			# Blood-jade chest charm on front poses.
			if not back:
				Art.poly(ci, m.call([Vector2(0.0, -29.6), Vector2(1.4, -27.4), Vector2(0.0, -25.2), Vector2(-1.4, -27.4)]), Color("d8324a"), o, 0.45)

## Shoulder mantles, pauldrons, and back-worn gear rendered over sleeve tops (before the head).
static func _way_over_accent(ci: CanvasItem, way: String, back: bool, pose: String, d: Dictionary, up: Vector2, o: Color, trim: Color, el_col: Color) -> void:
	var m := func(p: Array) -> Array: return p.map(func(v: Vector2) -> Vector2: return v + up)
	match way:
		"sword":
			# Forged silver-steel sword-sect shoulder guards.
			for s: float in [-1.0, 1.0]:
				Art.poly(ci, m.call([Vector2(s * 3.0, -32.4), Vector2(s * 6.8, -30.8), Vector2(s * 6.8, -27.4), Vector2(s * 3.8, -28.2)]), Color("cfdbe4"), o, 0.55)
				ci.draw_line(Vector2(s * 3.6, -30.8) + up, Vector2(s * 6.2, -29.6) + up, Look.GOLD, 0.8, true)
			if back and str(d.get("focus", "")) != "guard" and pose != "fight":
				# Slung sword-sect scabbard visibly worn across the back.
				ci.draw_line(Vector2(6.0, -30.5) + up, Vector2(-6.5, -13.5) + up, o, 2.8, true)
				ci.draw_line(Vector2(6.0, -30.5) + up, Vector2(-6.5, -13.5) + up, Color("4b5c6e"), 1.6, true)
				ci.draw_line(Vector2(6.4, -31.0) + up, Vector2(8.8, -34.2) + up, Color("dce6ee"), 1.5, true)
				ci.draw_line(Vector2(7.6, -29.6) + up, Vector2(5.2, -31.4) + up, el_col.lerp(Look.GOLD, 0.55), 1.1, true)
		"kin":
			# Warm russet-ivory spirit-fur shoulder mantle framing the collar.
			shape(ci, m.call([Vector2(-6.2, -30.2), Vector2(-4.4, -33.2), Vector2(0.0, -31.8), Vector2(4.4, -33.2), Vector2(6.2, -30.2), Vector2(4.8, -27.4), Vector2(0.0, -28.8), Vector2(-4.8, -27.4)]), Color("e2cca8"), o, 0.55)
			for fx: float in [-3.6, -1.2, 1.2, 3.6]:
				ci.draw_line(Vector2(fx, -31.8) + up, Vector2(fx * 1.08, -28.6) + up, Color("a47644"), 0.7, true)
		"silence":
			# Airy pale cloud-silver Daoist shoulder stole (云肩).
			Art.poly(ci, m.call([Vector2(-6.6, -29.2), Vector2(-4.4, -32.6), Vector2(0.0, -31.4), Vector2(4.4, -32.6), Vector2(6.6, -29.2), Vector2(3.6, -27.2), Vector2(0.0, -28.6), Vector2(-3.6, -27.2)]), Color("d8e2e8"), Color("708698"), 0.55)
		"fang":
			# Sharp dark-iron & scarlet war pauldrons over upper shoulders.
			for s: float in [-1.0, 1.0]:
				Art.poly(ci, m.call([Vector2(s * 2.8, -32.6), Vector2(s * 7.4, -31.4), Vector2(s * 6.6, -27.2), Vector2(s * 3.4, -28.6)]), Color("3e3034"), o, 0.6)
				ci.draw_line(Vector2(s * 3.4, -31.8) + up, Vector2(s * 6.9, -30.6) + up, Color("cc3830"), 1.0, true)
		"road":
			# Weather-worn traveler's shoulder capelet (披风), plus slung bamboo hat on back poses.
			Art.poly(ci, m.call([Vector2(-6.5, -29.6), Vector2(-4.4, -32.6), Vector2(4.4, -32.6), Vector2(6.5, -29.6), Vector2(5.6, -25.6), Vector2(0.0, -26.8), Vector2(-5.6, -25.6)]), Color("6b563c"), o, 0.55)
			ci.draw_line(Vector2(-5.2, -26.4) + up, Vector2(5.2, -26.4) + up, trim, 0.75, true)
			if back:
				var hc := Vector2(0.0, -24.5) + up
				Art.oval(ci, hc, Vector2(8.8, 6.0), o)
				Art.oval(ci, hc, Vector2(8.0, 5.3), Color("b89656"))
				Art.oval(ci, hc + Vector2(0, -0.6), Vector2(5.2, 3.2), Color("cfa968"))
				ci.draw_circle(hc + Vector2(0, -1.0), 1.5, Color("8a6632"))
				for k in 5:
					var ang := float(k) * PI / 5.0
					ci.draw_line(hc + Vector2(cos(ang) * 7.2, sin(ang) * 4.5), hc - Vector2(cos(ang) * 7.2, sin(ang) * 4.5), Color("8a6632", 0.55), 0.7, true)
		"dark":
			# Flared obsidian-crimson demonic shoulder mantle over upper sleeves.
			for s: float in [-1.0, 1.0]:
				Art.poly(ci, m.call([Vector2(s * 2.4, -32.6), Vector2(s * 7.8, -32.0), Vector2(s * 6.6, -26.6), Vector2(s * 3.0, -28.4)]), Color("2b1224"), o, 0.65)
				ci.draw_line(Vector2(s * 3.2, -31.8) + up, Vector2(s * 7.2, -31.2) + up, Color("d02e46"), 1.05, true)

## Poses: stand, sit, fight, walk0, walk1. Add "back_" to stand or walk to see them from behind.
static func body(ci: CanvasItem, d: Dictionary, pose := "stand") -> void:
	var back := pose.begins_with("back_")
	if back: pose = pose.substr(5)
	var stride: float = {"walk0": 1.0, "walk1": -1.0}.get(pose, 0.0)
	var t := map_traits(d)
	var soft: bool = bool(t.soft)
	var way := _way_key(d)
	var c := robe(d)
	var el_col := _el_tint(d)
	var stage_i: int = clampi(int(d.get("stage", 0)), 0, Data.STAGES.size() - 1)
	var full_realm: int = int(Data.STAGES[stage_i].realm)
	var realm: int = mini(3, full_realm)
	var o := Color("1a1416")
	var trim: Color = c.darkened(0.45) if realm < 2 else Color("d8ae58")
	var rib: Color = t.ribbon
	var up := Vector2(0, 11) if pose == "sit" else Vector2(0, -absf(stride) * 0.9)
	var m := func(p: Array) -> Array: return p.map(func(v: Vector2) -> Vector2: return v + up)
	var gown := c.darkened(0.22) if realm < 1 else c.lerp(Color("ece4d2"), 0.66)
	if way != "":
		var wd: Dictionary = WAY_DRESS[way]
		c = c.lerp(wd.tint as Color, float(wd.mix))
		gown = (wd.gown as Color).lerp(c, 0.18 if realm >= 1 else 0.42)
		trim = (wd.trim as Color) if realm < 2 else (wd.trim as Color).lerp(Color("e2be62"), 0.48)
		rib = (wd.rib as Color).lerp(rib, 0.25)
	if back: gown = c.darkened(0.06)
	var hair: Color = t.hair
	var style: int = t.style
	var mane := [
		Vector2(-1, -43), Vector2(-5.4, -38), Vector2(-6.6, -29),
		Vector2(-8.2 - absf(stride), -19), Vector2(-6.4 - absf(stride), -13.5),
		Vector2(-3.4, -17.5), Vector2(-0.6, -13.2), Vector2(2.6, -17.5),
		Vector2(5.4, -14.2), Vector2(5.6, -29), Vector2(4.4, -39)
	]

	# High-realm celestial cues behind the figure (100% opaque for crisp edge=true baking!)
	if full_realm >= 4:
		# Flowing Dunhuang / Sword & Fairy Feitian celestial silk ribbon (飞天仙帛)
		# Drapes wide behind shoulders & elbows in a weightless S-wave (never a rigid ring over the head!)
		var sash_col := Color("f6d67a").lerp(el_col, 0.24)
		var sash_hi := Color("fff9de")
		var sash_sh := sash_col.darkened(0.32)
		# Upper sweeping shoulder-arch (rises gently behind shoulders/neck, flares wide past elbows)
		var upper: Array = m.call([
			Vector2(-18.2, -16.5), Vector2(-16.0, -28.0), Vector2(-10.2, -35.8),
			Vector2(-3.5, -34.2), Vector2(4.2, -34.6), Vector2(11.4, -36.8),
			Vector2(16.8, -29.2), Vector2(17.6, -18.0)
		])
		brush(ci, upper, sash_sh, 2.7)
		brush(ci, upper, sash_col, 1.9)
		stroke(ci, m.call([Vector2(-15.8, -28.4), Vector2(-10.0, -36.2), Vector2(-3.5, -34.6), Vector2(4.2, -35.0), Vector2(11.4, -37.2), Vector2(16.5, -29.6)]), sash_hi, 0.9)
		# Asymmetrical fluttering windward & leeward trailing silk tails (lifted slightly while seated)
		var tuck := Vector2(0, -6.5) if pose == "sit" else Vector2.ZERO
		var tail_l: Array = m.call([Vector2(-17.8, -17.2), Vector2(-20.4, -11.0) + tuck * 0.45, Vector2(-17.2, -5.6) + tuck * 0.85, Vector2(-19.6, -2.6) + tuck])
		brush(ci, tail_l, sash_sh, 2.4)
		brush(ci, tail_l, sash_col, 1.55)
		stroke(ci, m.call([Vector2(-17.8, -17.4), Vector2(-20.0, -11.2) + tuck * 0.45, Vector2(-17.4, -5.8) + tuck * 0.85]), sash_hi, 0.7)
		var tail_r: Array = m.call([Vector2(17.4, -18.6), Vector2(15.2, -12.0) + tuck * 0.45, Vector2(18.8, -8.0) + tuck * 0.85])
		brush(ci, tail_r, sash_sh, 2.2)
		brush(ci, tail_r, sash_col, 1.45)
		stroke(ci, m.call([Vector2(17.2, -18.8), Vector2(15.2, -12.2) + tuck * 0.45, Vector2(18.4, -8.4) + tuck * 0.85]), sash_hi, 0.65)
	if full_realm >= 3 and pose != "fight":
		# Crisp beveled spirit sword hovering diagonally behind shoulder (opaque metallic sheen)
		var blade_lit := el_col.lerp(Color("f7fcff"), 0.72)
		var blade_core := el_col.lerp(Color("4c6880"), 0.35)
		Art.poly(ci, m.call([Vector2(-9.6, -19.8), Vector2(-8.0, -18.4), Vector2(12.4, -40.8), Vector2(14.6, -45.2), Vector2(10.6, -42.2)]), blade_lit, o, 0.9)
		ci.draw_line(Vector2(-8.8, -19.0) + up, Vector2(12.6, -42.8) + up, blade_core, 0.95, true)
		ci.draw_line(Vector2(-11.2, -21.2) + up, Vector2(-6.6, -17.4) + up, o, 2.5, true)
		ci.draw_line(Vector2(-11.0, -21.0) + up, Vector2(-6.8, -17.6) + up, Look.GOLD, 1.5, true)
		ci.draw_line(Vector2(-9.2, -19.2) + up, Vector2(-12.4, -15.8) + up, Color("6c2820"), 1.6, true)
		brush(ci, m.call([Vector2(-12.4, -15.8), Vector2(-14.5, -12.5), Vector2(-13.2, -9.2)]), Color("c83e32"), 1.3)
	if way != "":
		_way_behind_accent(ci, way, back, pose, d, up, o, el_col)

	if not back:
		# Flowing trailing sash ribbons behind waist (tucked neatly away during lotus sit!)
		if pose != "sit":
			for r: Array in [[Vector2(-2, -24), Vector2(-8.5, -19.5), Vector2(-10.5, -11), Vector2(-15.0, -5.5)], [Vector2(-2, -24), Vector2(-7.0, -17.5), Vector2(-7.8, -9.5), Vector2(-10.6, -3.2)]]:
				brush(ci, m.call(r), rib.lerp(trim, 0.35), 1.8)
		_hair_behind_front(ci, t, style, hair, rib, o, stride, up, mane)

	if pose == "sit":
		_lap(ci, c, gown, trim, o, soft)
	else:
		var wide := 2.8 if pose == "fight" else 0.0
		var flare := 1.0 if soft else 0.0
		for s: float in [-1.0, 1.0]:
			var x := s * 2.8 + s * wide
			var y := s * stride * 1.8
			shape(ci, [Vector2(x - 1.6, -4 + y), Vector2(x - 1.7, 0.2 + y), Vector2(x + 1, 0.7 + y), Vector2(x + 2.8, 0.2 + y), Vector2(x + 1.5, -4 + y)], Color("2a2226"), o, 0.45)
			ci.draw_line(Vector2(x - 1.6, 0.5 + y), Vector2(x + 2.6, 0.5 + y), Color("d8d0bd"), 0.65, true)
		shape(ci, [Vector2(-3.1, -20), Vector2(-5.8 - wide - flare * 0.6, -3.0), Vector2(-2, -1.5), Vector2(0, -2.2), Vector2(2, -1.5), Vector2(5.8 + wide + flare * 0.6, -3.0), Vector2(3.1, -20)], gown, o, 0.55)
		for x: float in [-1.6, 0.2, 1.8]: brush(ci, [Vector2(x * 0.5, -18), Vector2(x, -10), Vector2(x * 1.5, -3)], gown.darkened(0.28), 0.8)
		for s: float in [-1.0, 1.0]:
			var w := s * (wide + flare * 0.8) + stride * 1.7
			var lift := maxf(0, -s * stride) * 1.6
			var side := [
				Vector2(s * (-0.4 if back else 0.5), -21), Vector2(s * (3.6 if soft else 4.2), -21),
				Vector2(s * (6.2 if soft else 5.8) + w * 0.5, -12.5), Vector2(s * (9.8 if soft else 9.2) + w, -3.0 - lift),
				Vector2(s * (8.0 if soft else 7.6) + w, -1.2 - lift), Vector2(s * 5.2 + w, -2.1 - lift),
				Vector2(s * (0.6 if back else 3.2) + w * 0.6, -1.0 - lift), Vector2(s * (0.2 if back else 1.5), -11)
			]
			shape(ci, side, c if s < 0 else c.darkened(0.15), o, 0.75)
			brush(ci, [Vector2(s * 3.0, -19), Vector2(s * 4.8 + w * 0.4, -11), Vector2(s * 6.5 + w, -3 - lift)], c.darkened(0.42), 1.1)
			brush(ci, [Vector2(s * 3.9, -19), Vector2(s * 6.0 + w * 0.5, -11), Vector2(s * 8.2 + w, -3.8 - lift)], c.lightened(0.26), 0.8)
			stroke(ci, [Vector2(s * 3.2 + w * 0.6, -1.6 - lift), Vector2(s * 5.2 + w, -2.7 - lift), Vector2(s * 7.8 + w, -1.9 - lift), Vector2(s * (9.4 if soft else 8.9) + w, -3.6 - lift)], trim, 1.25)

	# Upper torso with Sword & Fairy layered crossover collar (交领), tailored by build (soft vs martial)
	var sh_w := 4.9 if soft else 5.7
	var wst_w := 3.6 if soft else 4.3
	shape(ci, m.call([
		Vector2(-2.5, -32.6), Vector2(-sh_w, -31.0), Vector2(-sh_w - 0.1, -27.2),
		Vector2(-wst_w, -21.0), Vector2(wst_w, -21.0), Vector2(sh_w + 0.1, -27.2),
		Vector2(sh_w, -31.0), Vector2(2.5, -32.6)
	]), c, o, 0.75)
	if not back:
		# Subtle sunlit left chest panel & crisp layered crossover collar
		Art.poly(ci, m.call([Vector2(-2.5, -33.0), Vector2(2.5, -33.0), Vector2(0.2, -25.0)]), Color("f6f1e4"))
		Art.poly(ci, m.call([Vector2(-1.1, -33.0), Vector2(1.1, -33.0), Vector2(0.0, -30.2)]), (t.skin as Color).darkened(0.1))
		ci.draw_line(Vector2(2.6, -32.5) + up, Vector2(-0.8, -24.8) + up, trim, 1.25, true)
		ci.draw_line(Vector2(-2.6, -32.5) + up, Vector2(2.4, -22.2) + up, trim, 1.55, true)
	# Layered waist sash + jade pendant
	var sash_w := wst_w + 0.4
	shape(ci, m.call([Vector2(-sash_w, -23.2), Vector2(sash_w, -23.2), Vector2(sash_w + 0.3, -19.8), Vector2(-sash_w - 0.3, -19.8)]), trim, o, 0.55)
	ci.draw_line(Vector2(-sash_w + 0.3, -22.2) + up, Vector2(sash_w - 0.3, -22.2) + up, trim.lightened(0.35), 0.7, true)
	if back:
		for s: float in [-1.0, 1.0]: brush(ci, m.call([Vector2(0, -21), Vector2(s * 1.8, -14.5), Vector2(s * 1.4 + stride, -7.2)]), rib.lerp(trim, 0.3), 1.6)
	elif pose != "sit":
		brush(ci, m.call([Vector2(0.4, -20), Vector2(1.4 + stride, -13.5), Vector2(0.4 + stride, -7.2)]), rib.lerp(trim, 0.35), 1.5)
		ci.draw_circle(Vector2(-3.3 + stride, -15.4) + up, 1.3, Color("8fd9bd"), true, -1, true)
		ci.draw_line(Vector2(-3.3 + stride, -14.2) + up, Vector2(-3.6 + stride, -10.8) + up, Color("c8453a"), 1.05, true)
	if way != "":
		_way_torso_accent(ci, way, back, pose, up, stride, o)

	if pose == "fight": _arms_fight(ci, c, trim, o, t.skin, el_col)
	elif stride != 0 or back: _arms_swing(ci, c, trim, o, t.skin, up, stride)
	else: _arms_calm(ci, c, trim, o, t.skin, up, pose == "sit")
	if way != "":
		_way_over_accent(ci, way, back, pose, d, up, o, trim, el_col)
	if str(d.get("focus", "")) == "guard" and pose != "fight":
		if back:
			ci.draw_line(Vector2(6.4, -31) + up, Vector2(-7, -13) + up, o, 3.2, true)
			ci.draw_line(Vector2(6.4, -31) + up, Vector2(-7, -13) + up, c.darkened(0.4), 2.0, true)
		ci.draw_line(Vector2(6.8, -31.6) + up, Vector2(9.2, -34.9) + up, Look.GOLD, 1.7, true)
		ci.draw_line(Vector2(8, -29.9) + up, Vector2(5.4, -31.8) + up, el_col.lerp(Look.GOLD, 0.5), 1.1, true)
	if back: _head_back(ci, t, c, realm, up, stride, mane)
	else: _head(ci, d, t, c, realm, up, pose == "sit")

## Back-layer hair drawn behind the shoulders on front-facing poses for all 6 styles.
static func _hair_behind_front(ci: CanvasItem, _t: Dictionary, style: int, hair: Color, rib: Color, o: Color, stride: float, up: Vector2, mane: Array) -> void:
	var m := func(p: Array) -> Array: return p.map(func(v: Vector2) -> Vector2: return v + up)
	match style:
		0:
			# High martial ponytail + fluttering headband ribbons
			shape(ci, m.call([Vector2(1.5, -45), Vector2(6.5, -41), Vector2(9.8 + absf(stride), -30), Vector2(7.6 + absf(stride), -22.5), Vector2(4.2, -29), Vector2(2.6, -38)]), hair, o, 0.65)
			brush(ci, m.call([Vector2(3.8, -42), Vector2(9.5, -38), Vector2(12.2 + absf(stride), -31)]), rib, 1.6)
			brush(ci, m.call([Vector2(3.6, -41), Vector2(8.0, -35), Vector2(10.0 + absf(stride), -27)]), rib.darkened(0.15), 1.3)
		2, 4:
			# Long cascading hair behind shoulders with natural layered tips
			shape(ci, m.call(mane), hair, o, 0.65)
			if style == 4:
				brush(ci, m.call([Vector2(4.5, -39), Vector2(7.8, -31), Vector2(9.0, -22.5)]), rib, 1.35)
		3:
			# Twin buns trailing silk ribbons behind ears
			for s: float in [-1.0, 1.0]:
				brush(ci, m.call([Vector2(s * 5.2, -41), Vector2(s * 7.8, -33), Vector2(s * 8.4, -24)]), rib, 1.45)
		5:
			# Swept side-tail / braid draped over shoulder
			shape(ci, m.call([Vector2(2.8, -40), Vector2(6.6, -34), Vector2(7.6 + stride * 0.6, -24), Vector2(5.2 + stride * 0.6, -17.5), Vector2(2.8, -24), Vector2(2.2, -34)]), hair, o, 0.65)
			brush(ci, m.call([Vector2(5.4, -36), Vector2(8.6, -30), Vector2(9.6, -24)]), rib, 1.35)

static func _arms_swing(ci: CanvasItem, c: Color, trim: Color, o: Color, skin: Color, up: Vector2, stride: float) -> void:
	for s: float in [-1.0, 1.0]:
		var fwd := s * stride * 2.3
		var f := func(x: float, y: float) -> Vector2: return Vector2(s * x + fwd * 0.42, y - absf(fwd) * 0.32) + up
		Art.oval(ci, f.call(7.4, -12.6), Vector2(1.5, 1.6), skin)
		_sleeve(ci, [f.call(4, -31.6), f.call(6.8, -28.8), f.call(9.0, -21), f.call(10.8, -13.2), f.call(6.4, -12.2), f.call(4.6, -19), f.call(4.4, -25)], [f.call(10.6, -13.6), f.call(8.4, -12.4), f.call(6.4, -12.6)], c.lightened(0.06) if s < 0 else c.darkened(0.12), trim, o)
		brush(ci, [f.call(5.8, -27), f.call(6.8, -20), f.call(8, -14.4)], c.darkened(0.38), 1.0)

static func _head_back(ci: CanvasItem, t: Dictionary, c: Color, realm: int, up: Vector2, stride: float, _mane: Array) -> void:
	var o := Color("1a1416")
	var hair: Color = t.hair
	var rib: Color = t.ribbon
	var style: int = t.style
	var m := func(p: Array) -> Array: return p.map(func(v: Vector2) -> Vector2: return v + up)
	for s: float in [-1.0, 1.0]: Art.oval(ci, Vector2(s * 4.1, -37) + up, Vector2(0.8, 1.2), t.skin)
	if style in [0, 1, 3]: Art.poly(ci, m.call([Vector2(-1.6, -35), Vector2(1.6, -35), Vector2(1.8, -31.6), Vector2(-1.8, -31.6)]), (t.skin as Color).darkened(0.12))
	shape(ci, m.call([Vector2(-3.4, -34.6), Vector2(-4.7, -39), Vector2(-3.1, -43.6), Vector2(0, -44.8), Vector2(3.1, -43.6), Vector2(4.7, -39), Vector2(3.4, -34.6), Vector2(0, -33.4)]), hair, o, 0.65)
	match style:
		0:
			# High ponytail + headband ribbon tails
			ci.draw_line(Vector2(-4.4, -40.2) + up, Vector2(4.4, -40.2) + up, rib, 1.6, true)
			shape(ci, m.call([Vector2(-1.8, -45), Vector2(1.8, -45), Vector2(3.4 + stride, -32), Vector2(1.0 + stride, -22.5), Vector2(-1.8 + stride, -24.5), Vector2(-2.6, -35)]), hair, o, 0.65)
			brush(ci, m.call([Vector2(0, -41), Vector2(4.2, -35), Vector2(6.5 + stride, -26)]), rib, 1.45)
			brush(ci, m.call([Vector2(0, -41), Vector2(-3.2, -34), Vector2(-4.5 + stride, -25)]), rib.darkened(0.14), 1.35)
		2, 4:
			# Cascading layered long back hair tapering into 3 natural locks (not a flat tube!)
			shape(ci, m.call([
				Vector2(-3.8, -40), Vector2(-5.2, -31), Vector2(-5.4 + stride * 0.4, -22),
				Vector2(-4.4 + stride * 0.6, -14.2), Vector2(-2.0 + stride * 0.5, -17.0),
				Vector2(0.0 + stride * 0.6, -12.4), Vector2(2.2 + stride * 0.5, -16.8),
				Vector2(4.4 + stride * 0.6, -14.2), Vector2(5.4 + stride * 0.4, -22),
				Vector2(5.2, -31), Vector2(3.8, -40)
			]), hair, o, 0.65)
			# Hair strand depth lines & silk hair tie ribbon
			for lx: float in [-2.2, 2.2]:
				stroke(ci, m.call([Vector2(lx * 0.8, -36), Vector2(lx * 1.1, -26), Vector2(lx + stride * 0.4, -17)]), hair.darkened(0.34), 0.8)
			ci.draw_line(Vector2(-3.6, -29) + up, Vector2(3.6, -29) + up, rib if style == 4 else c.lightened(0.3), 1.3, true)
			brush(ci, m.call([Vector2(0, -29), Vector2(-2.2, -23), Vector2(-3.2 + stride * 0.4, -18)]), rib if style == 4 else c.lightened(0.24), 1.0)
			if style == 4:
				ci.draw_circle(Vector2(3.2, -40.5) + up, 1.5, rib.lightened(0.25))
		3:
			# Twin buns on back view
			for s: float in [-1.0, 1.0]:
				Art.oval(ci, Vector2(s * 4.3, -44.2) + up, Vector2(2.3, 2.2), o)
				Art.oval(ci, Vector2(s * 4.3, -44.2) + up, Vector2(1.8, 1.7), hair)
				brush(ci, m.call([Vector2(s * 4.5, -42.2), Vector2(s * 6.2, -34), Vector2(s * 5.8 + stride * 0.5, -26)]), rib, 1.35)
		5:
			# Swept side-braid / tail on back view
			shape(ci, m.call([Vector2(-2.2, -38), Vector2(3.6, -38), Vector2(5.4, -30), Vector2(4.8 + stride * 0.5, -19), Vector2(2.0 + stride * 0.5, -15.5), Vector2(0.4, -25)]), hair, o, 0.65)
			ci.draw_circle(Vector2(4.0, -37.5) + up, 1.4, rib)
	for x: float in [-2.0, 0.8]: stroke(ci, m.call([Vector2(x * 0.5, -43.4), Vector2(x * 1.3, -39), Vector2(x * 1.4, -33)]), hair.lightened(0.32), 0.85)
	if style != 3:
		_topknot(ci, hair, c, realm, up)

static func _lap(ci: CanvasItem, c: Color, gown: Color, trim: Color, o: Color, soft := false) -> void:
	# Sculpted lotus-seated knees (盘膝打坐) with layered hem drape and tucked cloth boots
	var spread := 13.8 if soft else 13.2
	# Grounded lower robe base
	shape(ci, [
		Vector2(-4.5, -10.5), Vector2(-10.5, -7.8), Vector2(-spread, -2.6),
		Vector2(-10.5, 1.0), Vector2(-3.5, 0.6), Vector2(0.0, 1.4),
		Vector2(3.5, 0.6), Vector2(10.5, 1.0), Vector2(spread, -2.6),
		Vector2(10.5, -7.8), Vector2(4.5, -10.5)
	], c.darkened(0.08), o, 0.85)
	# Overlapping raised lotus knees (left sunlit, right shaded)
	for s: float in [-1.0, 1.0]:
		var kcol := c.lightened(0.06) if s < 0 else c.darkened(0.14)
		shape(ci, [
			Vector2(s * 2.4, -9.8), Vector2(s * 8.2, -8.4), Vector2(s * 12.2, -4.4),
			Vector2(s * 10.0, -0.8), Vector2(s * 3.8, -1.6), Vector2(s * 1.2, -5.2)
		], kcol, o, 0.65)
		stroke(ci, [Vector2(s * 12.6, -2.8), Vector2(s * 9.8, -0.2), Vector2(s * 3.6, -0.8)], trim, 1.05)
	# Central inner gown fold & tucked boot soles
	shape(ci, [Vector2(-3.4, -8.2), Vector2(0.0, -9.0), Vector2(3.4, -8.2), Vector2(4.6, -2.4), Vector2(0.0, -0.4), Vector2(-4.6, -2.4)], gown, o, 0.45)
	for s: float in [-1.0, 1.0]:
		Art.oval(ci, Vector2(s * 3.6, -1.5), Vector2(2.2, 1.0), Color("2a2226"))

static func _sleeve(ci: CanvasItem, pts: Array, cuff: Array, col: Color, trim: Color, o: Color) -> void:
	shape(ci, pts, col, o, 0.75)
	stroke(ci, cuff, trim, 1.15)

static func _arms_calm(ci: CanvasItem, c: Color, trim: Color, o: Color, skin: Color, up: Vector2, seated: bool) -> void:
	for s: float in [-1.0, 1.0]:
		var col := c.lightened(0.06) if s < 0 else c.darkened(0.14)
		var reach := 1.4 if not seated else 0.4
		var f := func(x: float, y: float) -> Vector2: return Vector2(s * x, y) + up
		_sleeve(ci, [f.call(4, -31.6), f.call(6.8, -28.6), f.call(8.6, -21.8), f.call(9.4, -14.2), f.call(7.2, -11.2), f.call(4.6, -13.8), f.call(reach, -19), f.call(1.8, -21), f.call(4.2, -23.4)], [f.call(8.8, -13.0), f.call(7.0, -11.8), f.call(4.7, -14.4), f.call(reach + 0.2, -18.8)], col, trim, o)
		brush(ci, [f.call(5.8, -27), f.call(6.4, -21), f.call(6.8, -14.6)], col.darkened(0.34), 0.9)
		brush(ci, [f.call(5, -24), f.call(4.8, -20), f.call(5.6, -15.4)], col.darkened(0.28), 0.6)
		brush(ci, [f.call(5.6, -30), f.call(7.6, -24), f.call(8.6, -17)], col.lightened(0.26), 0.5)
	if seated:
		# Hands resting calmly in Daoist dantian meditation mudra (结印)
		Art.oval(ci, Vector2(0, -18.4) + up, Vector2(2.8, 1.35), skin.darkened(0.15))
		Art.oval(ci, Vector2(0, -18.7) + up, Vector2(2.3, 1.05), skin)
		stroke(ci, [Vector2(-1.4, -18.7) + up, Vector2(0, -19.5) + up, Vector2(1.4, -18.7) + up], skin.darkened(0.36), 0.45)
	else:
		Art.oval(ci, Vector2(0, -19.6) + up, Vector2(2.1, 1.5), skin.darkened(0.3))
		Art.oval(ci, Vector2(0, -19.7) + up, Vector2(1.8, 1.2), skin)

static func _arms_fight(ci: CanvasItem, c: Color, trim: Color, o: Color, skin: Color, el_col := Color("e8f1f2")) -> void:
	# Off-hand raised in graceful Daoist two-finger sword-seal (剑指) guard — no stiff T-pose!
	_sleeve(ci, [
		Vector2(-3.8, -31.6), Vector2(-8.0, -29.2), Vector2(-10.8, -23.0),
		Vector2(-9.6, -16.8), Vector2(-6.0, -17.6), Vector2(-6.4, -22.2),
		Vector2(-3.6, -25.4), Vector2(-4.4, -27.4)
	], [Vector2(-10.2, -22.6), Vector2(-9.2, -17.4), Vector2(-6.4, -18.0)], c.lightened(0.08), trim, o)
	# Raised sword-seal fingers held cleanly beside left shoulder
	Art.oval(ci, Vector2(-3.4, -26.2), Vector2(1.45, 1.35), skin)
	ci.draw_line(Vector2(-3.0, -26.8), Vector2(-1.4, -29.8), skin, 1.15, true)
	# Crisp opaque beveled spirit sword gripped in right hand (ZERO muddy translucent halo!)
	var blade_lit := el_col.lerp(Color("f7fcff"), 0.72)
	var blade_core := el_col.lerp(Color("3f5a72"), 0.35)
	Art.poly(ci, [Vector2(12.2, -28.4), Vector2(14.2, -27.2), Vector2(26.2, -45.2), Vector2(28.0, -49.2), Vector2(24.4, -46.4)], blade_lit, o, 0.9)
	ci.draw_line(Vector2(13.4, -28.2), Vector2(25.8, -46.6), blade_core, 0.95, true)
	ci.draw_line(Vector2(10.8, -29.6), Vector2(15.6, -26.4), o, 2.6, true)
	ci.draw_line(Vector2(11.0, -29.4), Vector2(15.4, -26.6), Look.GOLD, 1.5, true)
	ci.draw_line(Vector2(12.8, -28.0), Vector2(10.0, -24.0), Color("5b2520"), 1.6, true)
	brush(ci, [Vector2(10.0, -23.8), Vector2(8.4, -19.8), Vector2(9.8, -15.8)], Color("c83e32"), 1.25)
	# Sweeping sword-arm sleeve & gripping hand over hilt
	_sleeve(ci, [
		Vector2(3.8, -31.6), Vector2(8.0, -30.6), Vector2(12.2, -28.2),
		Vector2(11.8, -23.0), Vector2(12.2, -16.8), Vector2(8.0, -18.4), Vector2(4.2, -24.8)
	], [Vector2(12.2, -27.4), Vector2(11.6, -22.2), Vector2(11.6, -17.6)], c.darkened(0.1), trim, o)
	Art.oval(ci, Vector2(12.0, -26.8), Vector2(1.55, 1.45), skin)

static func _head(ci: CanvasItem, _d: Dictionary, t: Dictionary, c: Color, realm: int, up: Vector2, eyes_shut: bool) -> void:
	var o := Color("1a1416")
	var skin: Color = t.skin
	var hair: Color = t.hair
	var rib: Color = t.ribbon
	var style: int = t.style
	var m := func(p: Array) -> Array: return p.map(func(v: Vector2) -> Vector2: return v + up)
	Art.poly(ci, m.call([Vector2(-1.3, -34), Vector2(1.3, -34), Vector2(1.5, -31.6), Vector2(0, -30.6), Vector2(-1.5, -31.6)]), skin.darkened(0.2))
	for s: float in [-1.0, 1.0]: Art.oval(ci, Vector2(s * 3.9, -37) + up, Vector2(0.7, 1.1), skin.darkened(0.14))
	shape(ci, m.call([Vector2(-3.8, -39.4), Vector2(-3.5, -36), Vector2(-1.9, -33.6), Vector2(0, -32.6), Vector2(1.9, -33.6), Vector2(3.5, -36), Vector2(3.8, -39.4), Vector2(2.6, -42), Vector2(-2.6, -42)]), skin, o, 0.65)
	shape(ci, m.call([Vector2(3.7, -39), Vector2(3.4, -36), Vector2(1.8, -33.8), Vector2(0.4, -33), Vector2(2, -35.4), Vector2(2.6, -38)]), Color(skin.darkened(0.26), 0.48))
	for s: float in [-1.0, 1.0]:
		Art.oval(ci, Vector2(s * 2.2, -35.5) + up, Vector2(0.9, 0.5), Color(0.86, 0.36, 0.32, 0.28))
		if eyes_shut:
			stroke(ci, m.call([Vector2(s * 0.85, -37.0), Vector2(s * 1.75, -36.5), Vector2(s * 2.65, -37.1)]), o, 0.5)
		else:
			Art.oval(ci, Vector2(s * 1.75, -37.0) + up, Vector2(1.0, 0.78), Color("f9f5ee"))
			Art.oval(ci, Vector2(s * 1.7, -36.95) + up, Vector2(0.56, 0.74), Color("241718"))
			ci.draw_circle(Vector2(s * 1.7 - 0.25, -37.25) + up, 0.28, Color.WHITE, true, -1, true)
			stroke(ci, m.call([Vector2(s * 0.7, -37.45), Vector2(s * 1.75, -38.0), Vector2(s * 2.9, -37.55)]), o, 0.55)
		stroke(ci, m.call([Vector2(s * 0.8, -38.8), Vector2(s * 1.8, -39.2), Vector2(s * 2.9, -38.7)]), hair if hair.v < 0.6 else hair.darkened(0.4), 0.48)
	ci.draw_line(Vector2(0.2, -36.6) + up, Vector2(0.35, -35.5) + up, skin.darkened(0.32), 0.35, true)
	stroke(ci, m.call([Vector2(-0.85, -34.5), Vector2(0, -34.3), Vector2(0.85, -34.5)]), Color("a8423a"), 0.55)
	if t.beard:
		shape(ci, m.call([Vector2(-1.8, -34.2), Vector2(0, -33.6), Vector2(1.8, -34.2), Vector2(1.4, -29.0), Vector2(0, -26.4), Vector2(-1.4, -29.0)]), hair, o, 0.4)
		stroke(ci, m.call([Vector2(-1.6, -34.8), Vector2(0, -35.2), Vector2(1.6, -34.8)]), hair.darkened(0.15), 0.7)
		ci.draw_line(Vector2(-0.3, -32.6) + up, Vector2(-0.2, -28.0) + up, hair.lightened(0.26), 0.45, true)
	if t.mark == 0 and style != 0: ci.draw_circle(Vector2(0, -39.6) + up, 0.45, Color("c83b30"), true, -1, true)
	var part: float = [0.0, 0.0, 1.9, 0.0, -0.9, -1.9][clampi(style, 0, 5)]
	var low: float = [-41.2, -41.8, -40.8, -40.2, -40.8, -41.2][clampi(style, 0, 5)]
	shape(ci, m.call([Vector2(-4.3, -36), Vector2(-4.7, -40), Vector2(-3.1, -43.6), Vector2(0, -44.8), Vector2(3.1, -43.6), Vector2(4.7, -40), Vector2(4.3, -36), Vector2(3.4, -39.6), Vector2(part, low), Vector2(-3.4, -39.6)]), hair, o, 0.55)
	# Side locks framing the face
	if style in [2, 3, 4, 5]:
		for s: float in [-1.0, 1.0]:
			brush(ci, m.call([Vector2(s * 4.0, -39), Vector2(s * 4.6, -33.5), Vector2(s * 4.0, -28.2), Vector2(s * 4.5, -24.5)]), hair, 1.35)
	for x: float in [-2.6, -1, 1, 2.6]: stroke(ci, m.call([Vector2(x * 0.3, -44.4), Vector2(x, -43), Vector2(x * 1.25, -41.2)]), Color(hair.lightened(0.32), 0.8), 0.4)
	# Style-specific front ornaments (0 headband, 3 twin buns, 4 floral pin, else topknot/crown)
	match style:
		0:
			ci.draw_line(Vector2(-4.4, -40.4) + up, Vector2(4.4, -40.4) + up, o, 2.0, true)
			ci.draw_line(Vector2(-4.3, -40.4) + up, Vector2(4.3, -40.4) + up, rib, 1.3, true)
			_topknot(ci, hair, c, realm, up)
		3:
			for s: float in [-1.0, 1.0]:
				Art.oval(ci, Vector2(s * 4.2, -44.0) + up, Vector2(2.3, 2.2), o)
				Art.oval(ci, Vector2(s * 4.2, -44.0) + up, Vector2(1.8, 1.7), hair)
				ci.draw_line(Vector2(s * 3.0, -42.5) + up, Vector2(s * 5.2, -42.5) + up, rib, 1.1, true)
		4:
			_topknot(ci, hair, c, realm, up)
			ci.draw_circle(Vector2(3.8, -41.6) + up, 1.7, o)
			ci.draw_circle(Vector2(3.8, -41.6) + up, 1.3, rib.lightened(0.25))
			ci.draw_circle(Vector2(3.8, -41.6) + up, 0.5, Look.GOLD)
		_:
			_topknot(ci, hair, c, realm, up)

static func _topknot(ci: CanvasItem, hair: Color, c: Color, realm: int, up: Vector2) -> void:
	var o := Color("1a1416")
	var m := func(p: Array) -> Array: return p.map(func(v: Vector2) -> Vector2: return v + up)
	shape(ci, m.call([Vector2(-1.8, -44.4), Vector2(-2.1, -46.8), Vector2(-0.8, -48.4), Vector2(0.9, -48.4), Vector2(2.1, -46.8), Vector2(1.8, -44.4)]), hair, o, 0.55)
	stroke(ci, m.call([Vector2(-1.2, -46), Vector2(-0.5, -47.6), Vector2(0.5, -47.8)]), hair.lightened(0.35), 0.45)
	var metal: Color = [c.lightened(0.25), Color("dfe6e4"), Color("7fd0b6"), Color("f2c964")][realm]
	if realm == 0: ci.draw_line(Vector2(-2, -45) + up, Vector2(2, -45) + up, metal, 1.0, true)
	else:
		ci.draw_line(Vector2(-4.4, -45.4) + up, Vector2(4.6, -46.4) + up, o, 1.2, true)
		ci.draw_line(Vector2(-4.4, -45.4) + up, Vector2(4.6, -46.4) + up, metal, 0.75, true)
		Art.poly(ci, m.call([Vector2(-2.1, -44.3), Vector2(-2.3, -46.6), Vector2(-1, -47.4), Vector2(0, -48.8 - realm * 0.8), Vector2(1, -47.4), Vector2(2.3, -46.6), Vector2(2.1, -44.3)]), metal, o, 0.55)
		ci.draw_circle(Vector2(0, -46) + up, 0.65, c.lightened(0.2), true, -1, true)

# --- attackers, facing right ---

static func _raider_boots(ci: CanvasItem, o: Color, boot_col: Color, sole_col: Color, spread := 5.4) -> void:
	for s: float in [-1.0, 1.0]:
		var x := s * spread
		shape(ci, [Vector2(x - 2.0, -5.0), Vector2(x - 2.1, 0.2), Vector2(x + 1.2, 0.8), Vector2(x + 3.2, 0.2), Vector2(x + 1.8, -5.0)], boot_col, o, 0.55)
		ci.draw_line(Vector2(x - 1.9, 0.5), Vector2(x + 3.0, 0.5), sole_col, 0.7, true)

static func _raider_head(ci: CanvasItem, o: Color, skin: Color, hair: Color, brow_tilt := 0.55, veil := Color.TRANSPARENT) -> void:
	# Neck & ears
	Art.poly(ci, [Vector2(-1.5, -34.2), Vector2(1.5, -34.2), Vector2(1.7, -31.4), Vector2(0, -30.5), Vector2(-1.7, -31.4)], skin.darkened(0.22))
	for s: float in [-1.0, 1.0]: Art.oval(ci, Vector2(s * 3.9, -37.2), Vector2(0.75, 1.15), skin.darkened(0.14))
	# Sculpted face
	shape(ci, [Vector2(-3.9, -39.6), Vector2(-3.5, -36.0), Vector2(-1.9, -33.6), Vector2(0, -32.6), Vector2(1.9, -33.6), Vector2(3.5, -36.0), Vector2(3.9, -39.6), Vector2(2.7, -42.2), Vector2(-2.7, -42.2)], skin, o, 0.65)
	shape(ci, [Vector2(3.8, -39.2), Vector2(3.4, -36.0), Vector2(1.8, -33.8), Vector2(0.4, -33.0), Vector2(2.0, -35.4), Vector2(2.6, -38.0)], skin.darkened(0.16))
	# Fierce eyes + angled brows
	for s: float in [-1.0, 1.0]:
		Art.oval(ci, Vector2(s * 1.75, -37.1), Vector2(1.0, 0.72), Color("f9f5ee"))
		Art.oval(ci, Vector2(s * 1.85, -37.05), Vector2(0.55, 0.68), Color("201416"))
		ci.draw_circle(Vector2(s * 1.65, -37.3), 0.26, Color.WHITE, true, -1, true)
		stroke(ci, [Vector2(s * 0.7, -37.5), Vector2(s * 1.8, -38.0), Vector2(s * 2.9, -37.5)], o, 0.55)
		stroke(ci, [Vector2(s * 0.65, -38.4 + brow_tilt * 0.35), Vector2(s * 1.85, -39.2), Vector2(s * 3.0, -39.4 - brow_tilt * 0.45)], hair if hair.v < 0.55 else hair.darkened(0.45), 0.6)
	if veil.a > 0.0:
		# Taut martial face-veil across nose & chin
		shape(ci, [Vector2(-4.0, -36.1), Vector2(0, -35.5), Vector2(4.0, -36.1), Vector2(3.3, -32.8), Vector2(0, -31.8), Vector2(-3.3, -32.8)], veil, o, 0.6)
		stroke(ci, [Vector2(-3.4, -35.2), Vector2(0, -34.7), Vector2(3.4, -35.2)], veil.lightened(0.24), 0.55)
	else:
		ci.draw_line(Vector2(0.2, -36.5), Vector2(0.35, -35.4), skin.darkened(0.32), 0.35, true)
		stroke(ci, [Vector2(-0.9, -34.4), Vector2(0.0, -34.6), Vector2(0.9, -34.4)], Color("8f3a32"), 0.55)

static func enemy(ci: CanvasItem, kind: String) -> void:
	var o := Color("15110f")
	match kind:
		"blade":
			# Iron Lotus blade (Metal): bamboo wuxia hat, crimson veil, slate-iron lamellar armor, Dadao sabre
			var iron := Color("494f5c")
			var iron_hi := Color("8b93a2")
			var steel := Color("e6eef2")
			var crim := Color("a62c24")
			var under := Color("242730")
			var skin := Color("e6c5a3")
			# Fluttering crimson sash tails behind waist
			brush(ci, [Vector2(-3.5, -21), Vector2(-10.5, -16), Vector2(-15.5, -9.5)], o, 3.0)
			brush(ci, [Vector2(-3.5, -21), Vector2(-10.5, -16), Vector2(-15.5, -9.5)], crim, 1.9)
			brush(ci, [Vector2(-3.0, -21), Vector2(-8.2, -13), Vector2(-11.2, -5.8)], crim.darkened(0.18), 1.5)
			_raider_boots(ci, o, Color("262226"), Color("cfc7b4"), 5.6)
			# Dark under-hakama + layered iron tassets (战裙铁片)
			shape(ci, [Vector2(-4.4, -21), Vector2(-8.6, -3.2), Vector2(0, -1.6), Vector2(8.6, -3.2), Vector2(4.4, -21)], under, o, 0.7)
			for s: float in [-1.0, 1.0]:
				shape(ci, [Vector2(s * 0.8, -21), Vector2(s * 5.0, -21), Vector2(s * 9.8, -5.2), Vector2(s * 5.2, -3.2), Vector2(s * 1.4, -4.6)], iron if s < 0 else iron.darkened(0.16), o, 0.75)
				for k in 3:
					var yy := -16.5 + k * 4.2
					ci.draw_line(Vector2(s * (1.8 + k * 0.4), yy), Vector2(s * (5.6 + k * 1.1), yy + 0.8), iron_hi if s < 0 else iron.darkened(0.36), 0.75, true)
			# Iron lamellar breastplate & forged silver pauldrons
			shape(ci, [Vector2(-3.0, -32.4), Vector2(-6.4, -30.6), Vector2(-5.4, -21.0), Vector2(5.4, -21.0), Vector2(6.4, -30.6), Vector2(3.0, -32.4)], iron, o, 0.8)
			shape(ci, [Vector2(-4.8, -29.8), Vector2(0, -28.4), Vector2(4.8, -29.8), Vector2(4.2, -23.0), Vector2(-4.2, -23.0)], iron.lightened(0.12), o, 0.55)
			for yy: float in [-27.8, -25.4]: ci.draw_line(Vector2(-4.2, yy), Vector2(4.2, yy), iron.darkened(0.38), 0.7, true)
			# Crimson waist sash + iron belt buckle
			shape(ci, [Vector2(-5.4, -22.8), Vector2(5.4, -22.8), Vector2(5.8, -19.6), Vector2(-5.8, -19.6)], crim, o, 0.6)
			ci.draw_rect(Rect2(-1.4, -22.2, 2.8, 2.0), iron_hi)
			# Left martial guard arm with iron vambrace
			_sleeve(ci, [Vector2(-5.0, -30.6), Vector2(-9.2, -27.4), Vector2(-11.4, -20.6), Vector2(-8.6, -16.2), Vector2(-5.8, -18.2), Vector2(-6.6, -23.6)], [Vector2(-10.8, -20.4), Vector2(-8.4, -16.8)], under.lightened(0.08), iron_hi, o)
			Art.oval(ci, Vector2(-7.0, -16.8), Vector2(1.5, 1.45), skin)
			# Broad-backed Dadao sabre (大刀) gripped in right hand — 100% opaque flared steel
			Art.poly(ci, [Vector2(10.8, -23.6), Vector2(13.2, -22.0), Vector2(26.0, -42.2), Vector2(22.0, -45.6), Vector2(18.0, -39.4)], steel, o, 0.9)
			Art.poly(ci, [Vector2(10.8, -23.6), Vector2(11.8, -23.0), Vector2(22.0, -43.0), Vector2(18.0, -39.4)], iron_hi)
			ci.draw_line(Vector2(13.0, -22.4), Vector2(25.2, -41.8), Color.WHITE, 0.9, true)
			ci.draw_line(Vector2(9.2, -24.8), Vector2(14.6, -21.2), o, 2.6, true)
			ci.draw_line(Vector2(9.4, -24.6), Vector2(14.4, -21.4), Look.GOLD, 1.5, true)
			ci.draw_line(Vector2(11.4, -22.6), Vector2(8.0, -17.6), Color("5d221c"), 2.0, true)
			ci.draw_arc(Vector2(7.4, -16.8), 1.4, 0, TAU, 10, Look.GOLD, 0.95, true)
			brush(ci, [Vector2(7.0, -15.6), Vector2(5.4, -11.6), Vector2(6.8, -8.2)], crim, 1.4)
			# Right sword-arm + gripping hand over Dadao hilt + forged pauldrons
			_sleeve(ci, [Vector2(4.6, -30.6), Vector2(8.8, -28.8), Vector2(11.6, -24.4), Vector2(10.6, -19.6), Vector2(7.4, -20.6), Vector2(5.0, -25.0)], [Vector2(11.4, -23.6), Vector2(10.2, -20.0)], under.lightened(0.05), iron_hi, o)
			Art.oval(ci, Vector2(10.4, -21.4), Vector2(1.65, 1.5), skin)
			for s: float in [-1.0, 1.0]:
				shape(ci, [Vector2(s * 3.4, -32.2), Vector2(s * 9.2, -30.8), Vector2(s * 9.8, -26.2), Vector2(s * 4.6, -27.2)], iron_hi if s < 0 else iron.lightened(0.08), o, 0.75)
				ci.draw_line(Vector2(s * 4.2, -31.2), Vector2(s * 8.6, -29.8), steel, 0.75, true)
			# Head with crimson veil + wide conical woven bamboo hat (斗笠)
			_raider_head(ci, o, skin, Color("201b1d"), 0.85, crim)
			# Dark inner brim shadow
			Art.oval(ci, Vector2(0, -40.2), Vector2(11.2, 2.5), Color("282018"))
			# Conical woven bamboo hat
			var hat := Color("7e673e")
			shape(ci, [Vector2(-12.6, -40.4), Vector2(-6.2, -45.2), Vector2(0, -49.2), Vector2(6.2, -45.2), Vector2(12.6, -40.4), Vector2(0, -42.4)], hat, o, 0.85)
			shape(ci, [Vector2(-12.0, -40.6), Vector2(-5.8, -45.0), Vector2(0, -48.8), Vector2(0, -42.4)], hat.lightened(0.18))
			for rx: float in [-7.5, -3.6, 0.0, 3.6, 7.5]:
				ci.draw_line(Vector2(0, -48.6), Vector2(rx, -41.4), hat.darkened(0.34), 0.65, true)
			ci.draw_circle(Vector2(0, -49.4), 1.1, Look.GOLD, true, -1, true)
			return

		"reed_sword":
			# Reed Court sword (Water): lakeside ivory & cerulean scholar-swordsman with single azure Jian
			var ivory := Color("e4edf4")
			var mist := Color("3b76a8")
			var azure := Color("78c2e8")
			var hair := Color("1f2128")
			var skin := Color("f0d5be")
			# Trailing cerulean ribbon & hair locks behind shoulders
			brush(ci, [Vector2(-2.0, -42.0), Vector2(-10.5, -37.5), Vector2(-15.5, -30.5)], o, 2.5)
			brush(ci, [Vector2(-2.0, -42.0), Vector2(-10.5, -37.5), Vector2(-15.5, -30.5)], azure, 1.5)
			brush(ci, [Vector2(-2.4, -21.0), Vector2(-9.5, -15.5), Vector2(-13.8, -8.5)], mist, 1.7)
			_raider_boots(ci, o, Color("25303c"), Color("e8edf2"), 5.0)
			# Flowing white silk robe & cerulean wave-bordered overskirt
			shape(ci, [Vector2(-3.6, -21), Vector2(-7.8, -2.8), Vector2(0, -1.6), Vector2(7.8, -2.8), Vector2(3.6, -21)], ivory, o, 0.65)
			for s: float in [-1.0, 1.0]:
				shape(ci, [Vector2(s * 0.6, -21.0), Vector2(s * 4.4, -21.0), Vector2(s * 10.6, -3.6), Vector2(s * 7.6, -1.8), Vector2(s * 2.4, -2.2)], ivory.lightened(0.05) if s < 0 else ivory.darkened(0.1), o, 0.75)
				stroke(ci, [Vector2(s * 2.8, -2.6), Vector2(s * 6.4, -3.4), Vector2(s * 9.8, -4.4)], mist, 1.35)
				brush(ci, [Vector2(s * 3.4, -19.0), Vector2(s * 5.8, -11.0), Vector2(s * 7.8, -4.6)], mist.lerp(ivory, 0.55), 0.9)
			# Scholar's crossover collar torso + azure sash
			shape(ci, [Vector2(-2.6, -32.4), Vector2(-5.4, -30.8), Vector2(-4.4, -21.0), Vector2(4.4, -21.0), Vector2(5.4, -30.8), Vector2(2.6, -32.4)], ivory, o, 0.75)
			Art.poly(ci, [Vector2(-2.6, -32.4), Vector2(2.6, -32.4), Vector2(0.0, -24.5)], mist.lightened(0.25))
			ci.draw_line(Vector2(2.6, -32.2), Vector2(-0.8, -24.6), mist, 1.3, true)
			ci.draw_line(Vector2(-2.6, -32.2), Vector2(2.4, -22.0), mist, 1.55, true)
			shape(ci, [Vector2(-4.8, -22.8), Vector2(4.8, -22.8), Vector2(5.1, -19.8), Vector2(-5.1, -19.8)], mist, o, 0.55)
			ci.draw_line(Vector2(-4.4, -21.8), Vector2(4.4, -21.8), azure, 0.85, true)
			# Left sleeve raised in graceful Daoist two-finger sword-seal (剑指)
			_sleeve(ci, [Vector2(-4.0, -31.4), Vector2(-8.4, -28.6), Vector2(-10.8, -21.4), Vector2(-9.0, -14.8), Vector2(-5.4, -16.2), Vector2(-5.6, -21.8), Vector2(-2.0, -25.4)], [Vector2(-10.2, -21.0), Vector2(-8.6, -15.4), Vector2(-5.8, -16.6)], ivory, mist, o)
			Art.oval(ci, Vector2(-1.6, -26.2), Vector2(1.4, 1.3), skin)
			ci.draw_line(Vector2(-1.2, -26.8), Vector2(1.0, -29.4), skin, 1.1, true)
			# Single slender azure-fuller Jian sword (水纹长剑) gripped in right hand
			Art.poly(ci, [Vector2(11.4, -27.2), Vector2(13.2, -26.0), Vector2(25.8, -45.6), Vector2(27.6, -49.6), Vector2(24.0, -46.8)], Color("dff6ff"), o, 0.85)
			ci.draw_line(Vector2(12.4, -26.8), Vector2(25.2, -46.8), mist, 0.95, true)
			ci.draw_line(Vector2(9.8, -28.4), Vector2(14.8, -25.0), o, 2.5, true)
			ci.draw_line(Vector2(10.0, -28.2), Vector2(14.6, -25.2), Color("d6e6ee"), 1.45, true)
			ci.draw_line(Vector2(12.0, -26.8), Vector2(9.2, -22.6), Color("284e6e"), 1.6, true)
			brush(ci, [Vector2(9.2, -22.4), Vector2(7.6, -18.2), Vector2(9.4, -14.0)], azure, 1.3)
			# Right flowing azure-lined sleeve & gripping hand
			_sleeve(ci, [Vector2(4.0, -31.4), Vector2(8.4, -30.2), Vector2(12.0, -27.6), Vector2(11.6, -21.8), Vector2(12.4, -15.2), Vector2(7.8, -17.4), Vector2(4.4, -24.4)], [Vector2(12.0, -26.6), Vector2(11.4, -20.8), Vector2(11.8, -16.0)], ivory.darkened(0.08), mist, o)
			Art.oval(ci, Vector2(11.4, -26.0), Vector2(1.55, 1.45), skin)
			# Scholar head + sleek hair + topknot with silver hairpin
			_raider_head(ci, o, skin, hair, 0.45)
			shape(ci, [Vector2(-4.3, -36.2), Vector2(-4.7, -40.2), Vector2(-3.1, -43.8), Vector2(0, -45.0), Vector2(3.1, -43.8), Vector2(4.7, -40.2), Vector2(4.3, -36.2), Vector2(3.4, -39.8), Vector2(0.0, -41.4), Vector2(-3.4, -39.8)], hair, o, 0.55)
			for s: float in [-1.0, 1.0]: brush(ci, [Vector2(s * 4.0, -39.2), Vector2(s * 4.5, -33.6), Vector2(s * 4.0, -28.8)], hair, 1.2)
			_topknot(ci, hair, azure, 1, Vector2.ZERO)
			return

		"cinder_adept":
			# Cinder Hall adept (Fire): charcoal robe, crimson-gold flame surcoat, bronze bracers, opaque flame sabre
			var coal := Color("2e2022")
			var crim := Color("b83222")
			var gold := Color("e6b852")
			var hair := Color("281814")
			var skin := Color("e8c4a0")
			# Swept hair & crimson headband tails behind shoulders
			brush(ci, [Vector2(-3.6, -40.8), Vector2(-10.8, -38.4), Vector2(-15.6, -32.6)], o, 2.8)
			brush(ci, [Vector2(-3.6, -40.8), Vector2(-10.8, -38.4), Vector2(-15.6, -32.6)], crim, 1.7)
			brush(ci, [Vector2(-3.0, -40.2), Vector2(-8.6, -35.8), Vector2(-12.2, -28.8)], gold, 1.2)
			_raider_boots(ci, o, Color("241818"), Color("d2b47c"), 5.5)
			# Charcoal combat robe + fiery crimson-and-gold front tabard
			shape(ci, [Vector2(-4.2, -21), Vector2(-9.6, -3.0), Vector2(0, -1.6), Vector2(9.6, -3.0), Vector2(4.2, -21)], coal, o, 0.8)
			shape(ci, [Vector2(-3.8, -21), Vector2(3.8, -21), Vector2(5.4, -9.0), Vector2(0, -3.6), Vector2(-5.4, -9.0)], crim, o, 0.65)
			stroke(ci, [Vector2(-4.6, -10.0), Vector2(0, -4.8), Vector2(4.6, -10.0)], gold, 1.2)
			# Upper torso + notched crimson-lacquer flame surcoat
			shape(ci, [Vector2(-2.8, -32.4), Vector2(-5.8, -30.8), Vector2(-4.8, -21.0), Vector2(4.8, -21.0), Vector2(5.8, -30.8), Vector2(2.8, -32.4)], coal, o, 0.75)
			shape(ci, [Vector2(-4.8, -32.0), Vector2(0, -24.2), Vector2(4.8, -32.0), Vector2(6.8, -27.2), Vector2(4.8, -21.0), Vector2(-4.8, -21.0), Vector2(-6.8, -27.2)], crim, o, 0.65)
			ci.draw_line(Vector2(-4.4, -31.4), Vector2(0, -24.4), gold, 1.2, true)
			ci.draw_line(Vector2(4.4, -31.4), Vector2(0, -24.4), gold, 1.2, true)
			shape(ci, [Vector2(-5.2, -22.8), Vector2(5.2, -22.8), Vector2(5.4, -19.8), Vector2(-5.4, -19.8)], gold, o, 0.6)
			ci.draw_circle(Vector2(0, -21.3), 1.35, crim, true, -1, true)
			# Left arm with bronze bracer & crisp opaque flame-wisp palm
			_sleeve(ci, [Vector2(-4.6, -30.8), Vector2(-9.0, -27.6), Vector2(-11.4, -21.0), Vector2(-9.2, -16.6), Vector2(-6.4, -18.2), Vector2(-6.2, -24.0)], [Vector2(-10.8, -21.0), Vector2(-8.8, -17.2)], coal.lightened(0.08), gold, o)
			Art.oval(ci, Vector2(-8.2, -17.0), Vector2(1.45, 1.4), skin)
			# Crisp opaque flame curl rising off left palm (zero translucent halo!)
			Art.poly(ci, [Vector2(-9.8, -17.2), Vector2(-13.2, -19.8), Vector2(-11.6, -24.6), Vector2(-9.6, -21.2), Vector2(-8.4, -18.2)], Color("f06424"), o, 0.7)
			Art.poly(ci, [Vector2(-9.8, -17.8), Vector2(-11.8, -19.8), Vector2(-11.0, -22.6), Vector2(-9.4, -19.6)], Color("ffd864"))
			# Opaque Flame-Forged Sabre (赤炎刀) gripped in right hand — bold serrated molten layers
			Art.poly(ci, [Vector2(10.8, -24.4), Vector2(13.2, -23.0), Vector2(25.8, -43.4), Vector2(21.8, -46.2), Vector2(20.4, -41.0), Vector2(17.2, -40.2), Vector2(17.0, -35.2), Vector2(14.0, -33.6)], Color("d9381e"), o, 0.9)
			Art.poly(ci, [Vector2(11.6, -24.0), Vector2(13.2, -23.2), Vector2(25.0, -43.2), Vector2(22.0, -42.8), Vector2(16.8, -33.0)], Color("ff8c2e"))
			ci.draw_line(Vector2(12.8, -23.6), Vector2(24.8, -43.0), Color("fff2a6"), 1.2, true)
			ci.draw_line(Vector2(9.2, -25.6), Vector2(14.6, -22.0), o, 2.6, true)
			ci.draw_line(Vector2(9.4, -25.4), Vector2(14.4, -22.2), gold, 1.5, true)
			ci.draw_line(Vector2(11.6, -23.6), Vector2(8.6, -18.8), Color("4e1b18"), 1.9, true)
			# Right arm + bronze bracer + gripping hand over hilt
			_sleeve(ci, [Vector2(4.4, -30.8), Vector2(8.8, -29.2), Vector2(11.8, -25.0), Vector2(11.0, -20.0), Vector2(7.6, -21.2), Vector2(4.8, -25.2)], [Vector2(11.6, -24.4), Vector2(10.6, -20.6)], coal.lightened(0.06), gold, o)
			Art.oval(ci, Vector2(10.8, -22.4), Vector2(1.6, 1.5), skin)
			# Fierce head + wild swept dark hair + crimson-gold headband
			_raider_head(ci, o, skin, hair, 0.9)
			shape(ci, [Vector2(-4.4, -36.4), Vector2(-5.2, -41.0), Vector2(-3.2, -44.6), Vector2(0, -46.0), Vector2(3.4, -44.4), Vector2(5.2, -40.6), Vector2(4.4, -36.4), Vector2(3.4, -39.8), Vector2(0.0, -41.0), Vector2(-3.4, -39.8)], hair, o, 0.6)
			ci.draw_line(Vector2(-4.6, -40.4), Vector2(4.6, -40.4), o, 2.2, true)
			ci.draw_line(Vector2(-4.5, -40.4), Vector2(4.5, -40.4), crim, 1.4, true)
			ci.draw_circle(Vector2(0, -40.4), 0.95, gold, true, -1, true)
			return

		"moss_monk":
			# Mossback monk (Earth): ochre monk robes, draped moss-green kasaya, prayer beads, two-handed Khakkhara staff
			var ochre := Color("be8d3e")
			var moss := Color("496b3b")
			var wood := Color("6e4828")
			var bead := Color("4e2b18")
			var skin := Color("ddb48a")
			var gold := Color("e6bd56")
			_raider_boots(ci, o, Color("3c3328"), Color("d8cfb8"), 5.8)
			# Wide ochre monastic robe skirts
			shape(ci, [Vector2(-4.4, -21), Vector2(-9.8, -3.0), Vector2(0, -1.6), Vector2(9.8, -3.0), Vector2(4.4, -21)], ochre, o, 0.8)
			for x: float in [-4.5, 0.0, 4.5]:
				brush(ci, [Vector2(x * 0.5, -19), Vector2(x * 0.9, -11), Vector2(x * 1.2, -3.5)], ochre.darkened(0.32), 1.0)
			# Broad-shouldered torso + moss-green draped kasaya (袈裟)
			shape(ci, [Vector2(-3.0, -32.4), Vector2(-6.4, -30.6), Vector2(-5.4, -21.0), Vector2(5.4, -21.0), Vector2(6.4, -30.6), Vector2(3.0, -32.4)], ochre, o, 0.8)
			shape(ci, [Vector2(-5.4, -31.8), Vector2(2.6, -31.8), Vector2(6.6, -17.4), Vector2(-5.8, -11.4), Vector2(-7.8, -21.8)], moss, o, 0.75)
			stroke(ci, [Vector2(-5.2, -13.0), Vector2(5.8, -18.2)], moss.lightened(0.28), 1.1)
			# Braided hempen monk belt
			shape(ci, [Vector2(-5.4, -22.6), Vector2(5.4, -22.6), Vector2(5.7, -19.8), Vector2(-5.7, -19.8)], Color("5a442c"), o, 0.55)
			# Polished mahogany prayer beads (念珠) loop
			for i in 9:
				var a := PI * (0.10 + i * 0.10)
				var bp := Vector2(cos(a) * 4.3, -30.2 + sin(a) * 4.8)
				ci.draw_circle(bp, 1.15, o)
				ci.draw_circle(bp, 0.85, bead.lightened(0.18 if i % 2 == 0 else 0.0))
			# Tall iron-shod golden-ringed Khakkhara monk staff (锡杖) gripped firmly by BOTH hands!
			var s_bot := Vector2(8.8, 0.6)
			var s_top := Vector2(15.2, -45.6)
			ci.draw_line(s_bot, s_top, o, 3.8, true)
			ci.draw_line(s_bot, s_top, wood, 2.2, true)
			ci.draw_line(s_bot.lerp(s_top, 0.08), s_bot, Color("7e848c"), 2.4, true)
			# Ornate golden Khakkhara finial hoop + rattle rings + crimson tassel
			var fin := s_top + Vector2(0.4, -3.2)
			ci.draw_arc(fin, 3.6, 0, TAU, 16, o, 2.2, true)
			ci.draw_arc(fin, 3.6, 0, TAU, 16, gold, 1.25, true)
			ci.draw_line(fin + Vector2(0, -3.4), fin + Vector2(0, 3.4), gold, 1.1, true)
			for rs: float in [-1.0, 1.0]:
				ci.draw_arc(fin + Vector2(rs * 3.8, 1.2), 1.35, 0, TAU, 10, gold.lightened(0.2), 0.9, true)
			brush(ci, [s_top + Vector2(-0.5, 1.0), s_top + Vector2(-3.8, 5.2), s_top + Vector2(-2.6, 9.5)], Color("b63226"), 1.4)
			# Left warrior-monk arm (warm ochre sleeve + cloth wrist wrap) crossing kasaya to grip lower shaft
			_sleeve(ci, [Vector2(-5.0, -30.4), Vector2(-8.6, -26.4), Vector2(-6.2, -19.6), Vector2(3.6, -18.2), Vector2(10.8, -17.8), Vector2(10.6, -21.2), Vector2(2.6, -22.2), Vector2(-4.4, -24.6)], [Vector2(8.4, -21.0), Vector2(8.4, -18.0)], ochre.lightened(0.06), Color("e6dcc4"), o)
			Art.oval(ci, Vector2(11.1, -19.4), Vector2(1.75, 1.6), skin)
			# Right warrior-monk arm raised to grip upper shaft
			_sleeve(ci, [Vector2(4.6, -30.4), Vector2(8.8, -30.2), Vector2(13.2, -29.2), Vector2(12.6, -25.2), Vector2(7.6, -25.6), Vector2(4.8, -26.4)], [Vector2(11.4, -29.2), Vector2(11.2, -25.4)], ochre.darkened(0.06), Color("e6dcc4"), o)
			Art.oval(ci, Vector2(12.9, -27.4), Vector2(1.75, 1.6), skin)
			# Clean-shaven monastic head with incense dots
			_raider_head(ci, o, skin, Color("3c2a1e"), 0.5)
			shape(ci, [Vector2(-3.9, -39.6), Vector2(-3.4, -42.8), Vector2(0, -44.6), Vector2(3.4, -42.8), Vector2(3.9, -39.6), Vector2(2.6, -41.4), Vector2(-2.6, -41.4)], skin.lightened(0.06), o, 0.55)
			for dx: float in [-1.2, 0.0, 1.2]:
				ci.draw_circle(Vector2(dx, -40.8), 0.32, Color("6c4428"), true, -1, true)
			return

		"kite_duelist":
			# Kite Pavilion duelist (Wood): agile malachite & cream vest, fluttering ribbons, single willow-leaf jade Jian
			var cream := Color("f0e8d4")
			var jade := Color("3b8456")
			var jade_hi := Color("7cd898")
			var gold := Color("e6bd56")
			var hair := Color("201c22")
			var skin := Color("f2d5bc")
			# Windswept high ponytail + twin fluttering emerald & gold silk ribbons
			shape(ci, [Vector2(-1.6, -44.2), Vector2(-8.2, -41.2), Vector2(-13.8, -32.6), Vector2(-10.8, -27.2), Vector2(-6.4, -34.2), Vector2(-2.4, -39.6)], hair, o, 0.65)
			brush(ci, [Vector2(-3.0, -42.2), Vector2(-11.2, -38.8), Vector2(-17.4, -31.8)], o, 2.6)
			brush(ci, [Vector2(-3.0, -42.2), Vector2(-11.2, -38.8), Vector2(-17.4, -31.8)], gold, 1.5)
			brush(ci, [Vector2(-3.4, -21.2), Vector2(-11.4, -15.8), Vector2(-17.6, -9.8)], o, 2.8)
			brush(ci, [Vector2(-3.4, -21.2), Vector2(-11.4, -15.8), Vector2(-17.6, -9.8)], jade_hi, 1.8)
			_raider_boots(ci, o, Color("29382e"), Color("ebe4d2"), 5.2)
			# Flared cream silk martial skirt + jade overskirt panels
			shape(ci, [Vector2(-3.6, -21), Vector2(-8.6, -3.2), Vector2(0, -2.0), Vector2(8.6, -3.2), Vector2(3.6, -21)], cream, o, 0.7)
			for s: float in [-1.0, 1.0]:
				shape(ci, [Vector2(s * 0.8, -21), Vector2(s * 4.4, -21), Vector2(s * 6.8, -7.8), Vector2(s * 2.2, -5.4)], jade if s < 0 else jade.darkened(0.14), o, 0.65)
				stroke(ci, [Vector2(s * 2.4, -6.0), Vector2(s * 6.4, -8.2)], gold, 1.05)
			# Fitted agile malachite martial vest over cream tunic
			shape(ci, [Vector2(-2.4, -32.4), Vector2(-5.0, -30.8), Vector2(-4.0, -21.0), Vector2(4.0, -21.0), Vector2(5.0, -30.8), Vector2(2.4, -32.4)], jade, o, 0.75)
			Art.poly(ci, [Vector2(-2.2, -32.4), Vector2(2.2, -32.4), Vector2(0.0, -25.4)], cream)
			ci.draw_line(Vector2(-2.4, -32.2), Vector2(2.0, -22.2), gold, 1.25, true)
			ci.draw_line(Vector2(2.4, -32.2), Vector2(-0.8, -25.2), gold, 1.1, true)
			shape(ci, [Vector2(-4.5, -22.8), Vector2(4.5, -22.8), Vector2(4.8, -19.8), Vector2(-4.8, -19.8)], gold, o, 0.55)
			ci.draw_circle(Vector2(0, -21.3), 1.2, jade_hi, true, -1, true)
			# Agile left balancing arm (ivory sleeve + jade cuff)
			_sleeve(ci, [Vector2(-4.0, -31.2), Vector2(-8.2, -28.4), Vector2(-11.4, -22.4), Vector2(-9.6, -19.2), Vector2(-6.6, -21.8), Vector2(-4.4, -25.6)], [Vector2(-11.0, -22.4), Vector2(-9.4, -19.6)], cream, jade, o)
			Art.oval(ci, Vector2(-10.8, -20.4), Vector2(1.4, 1.3), skin)
			# Single slender Willow-Leaf Jade Jian (青锋柳叶剑) gripped in right hand
			Art.poly(ci, [Vector2(11.2, -27.0), Vector2(13.0, -25.8), Vector2(26.0, -46.2), Vector2(27.8, -50.0), Vector2(24.2, -47.2)], Color("d4f8dd"), o, 0.85)
			ci.draw_line(Vector2(12.2, -26.6), Vector2(25.4, -47.2), jade, 0.95, true)
			ci.draw_line(Vector2(9.6, -28.2), Vector2(14.6, -24.8), o, 2.5, true)
			ci.draw_line(Vector2(9.8, -28.0), Vector2(14.4, -25.0), gold, 1.5, true)
			ci.draw_line(Vector2(11.8, -26.6), Vector2(9.0, -22.4), Color("28543a"), 1.6, true)
			brush(ci, [Vector2(9.0, -22.2), Vector2(7.4, -17.8), Vector2(9.4, -13.8)], gold, 1.25)
			# Agile right sword arm + gripping hand
			_sleeve(ci, [Vector2(3.8, -31.2), Vector2(8.0, -30.0), Vector2(11.8, -27.4), Vector2(11.4, -22.8), Vector2(8.0, -23.6), Vector2(4.4, -25.8)], [Vector2(11.6, -26.8), Vector2(11.0, -23.2)], cream.darkened(0.06), jade, o)
			Art.oval(ci, Vector2(11.4, -25.8), Vector2(1.5, 1.4), skin)
			# Expressive duelist head + swept bangs + jade-gold topknot pin
			_raider_head(ci, o, skin, hair, 0.4)
			shape(ci, [Vector2(-4.3, -36.4), Vector2(-4.7, -40.2), Vector2(-3.1, -43.8), Vector2(0, -45.0), Vector2(3.1, -43.8), Vector2(4.7, -40.2), Vector2(4.3, -36.4), Vector2(3.4, -39.6), Vector2(-1.2, -41.0), Vector2(-3.4, -39.6)], hair, o, 0.55)
			_topknot(ci, hair, jade_hi, 2, Vector2.ZERO)
			return

		"wolf":
			# Ash Wolf (灰狼): prowling dire wolf with silver ruff, bushy dark-tipped tail, white fang, amber eye
			var coat := Color("6e727c")
			var hi := Color("aeb4be")
			var dark := Color("3b3e46")
			var paw := Color("2b2d34")
			# Far legs in dynamic prowling stride
			shape(ci, [Vector2(-10.5, -10.5), Vector2(-12.2, -5.2), Vector2(-10.6, 0.0), Vector2(-7.8, 0.0), Vector2(-8.6, -5.0), Vector2(-6.5, -10.0)], dark, o, 0.7)
			shape(ci, [Vector2(5.2, -10.5), Vector2(4.2, -5.0), Vector2(5.0, 0.0), Vector2(7.8, 0.0), Vector2(7.4, -5.2), Vector2(8.8, -10.2)], dark, o, 0.7)
			# Sweeping bushy ash-silver tail with dark charcoal tip
			shape(ci, [Vector2(-11.5, -14.8), Vector2(-17.8, -15.6), Vector2(-24.8, -10.6), Vector2(-22.4, -6.4), Vector2(-16.2, -8.8), Vector2(-11.0, -10.6)], coat.darkened(0.08), o, 0.85)
			shape(ci, [Vector2(-19.5, -14.2), Vector2(-24.6, -10.6), Vector2(-22.2, -6.8), Vector2(-18.6, -8.4)], dark)
			stroke(ci, [Vector2(-12.5, -14.0), Vector2(-17.6, -14.4), Vector2(-21.2, -11.6)], hi, 1.0)
			# Lean muscular prowling wolf torso & pale belly
			shape(ci, [Vector2(-13.2, -14.4), Vector2(-9.2, -17.6), Vector2(-0.8, -17.0), Vector2(8.2, -19.8), Vector2(12.4, -15.6), Vector2(10.0, -8.4), Vector2(2.4, -7.8), Vector2(-5.4, -9.6), Vector2(-12.0, -9.4)], coat, o, 0.9)
			shape(ci, [Vector2(-10.2, -10.0), Vector2(-2.0, -9.8), Vector2(8.2, -9.0), Vector2(6.6, -12.2), Vector2(-7.6, -12.4)], hi)
			stroke(ci, [Vector2(-10.6, -15.8), Vector2(-2.2, -15.6), Vector2(6.2, -17.6)], hi, 0.95)
			# Near muscular haunch + striding foreleg
			shape(ci, [Vector2(-10.4, -13.4), Vector2(-5.4, -12.8), Vector2(-4.4, -6.2), Vector2(-6.0, 0.6), Vector2(-2.6, 0.6), Vector2(-3.0, -5.8), Vector2(-3.4, -11.4)], coat.lightened(0.06), o, 0.8)
			shape(ci, [Vector2(7.6, -12.4), Vector2(11.4, -12.4), Vector2(11.8, -5.6), Vector2(13.2, 0.6), Vector2(9.6, 0.6), Vector2(8.8, -5.4), Vector2(7.2, -10.4)], coat.lightened(0.08), o, 0.8)
			for px: float in [-4.3, 11.4]: Art.oval(ci, Vector2(px, 0.4), Vector2(1.9, 0.85), paw)
			# Spiky silver-ash neck ruff (鬃毛)
			shape(ci, [Vector2(5.2, -19.8), Vector2(10.6, -21.2), Vector2(12.2, -13.6), Vector2(8.6, -9.2), Vector2(5.2, -12.4), Vector2(2.8, -16.4)], hi, o, 0.7)
			for i in 3: ci.draw_line(Vector2(5.6 + i * 1.6, -18.0 + i * 1.4), Vector2(3.4 + i * 1.4, -15.0 + i * 1.4), dark, 0.75, true)
			# Pointed erect wolf ears with pale inner triangles
			for ex: float in [10.4, 14.4]:
				Art.poly(ci, [Vector2(ex - 2.0, -21.0), Vector2(ex - 0.8, -28.0), Vector2(ex + 2.2, -21.0)], dark, o, 0.8)
				Art.poly(ci, [Vector2(ex - 1.0, -21.8), Vector2(ex - 0.5, -26.0), Vector2(ex + 1.0, -21.8)], hi)
			# Tapered wolf head, dark nose, fierce jaw & gleaming white fang
			shape(ci, [Vector2(8.0, -20.6), Vector2(11.6, -23.8), Vector2(16.6, -22.2), Vector2(24.6, -18.2), Vector2(24.2, -15.4), Vector2(16.0, -14.2), Vector2(9.2, -13.8)], coat.lightened(0.1), o, 0.9)
			shape(ci, [Vector2(15.2, -17.6), Vector2(24.0, -16.8), Vector2(23.6, -15.4), Vector2(15.4, -14.6)], hi)
			ci.draw_circle(Vector2(24.2, -17.4), 1.25, o)
			ci.draw_line(Vector2(16.2, -15.8), Vector2(23.0, -16.2), o, 0.85, true)
			Art.poly(ci, [Vector2(20.2, -16.0), Vector2(21.4, -16.0), Vector2(20.8, -14.0)], Color.WHITE, o, 0.4)
			# Glowing amber predator eye + fierce brow
			Art.oval(ci, Vector2(15.2, -19.2), Vector2(1.55, 1.05), Color("ffb636"))
			Art.oval(ci, Vector2(15.5, -19.2), Vector2(0.55, 0.95), o)
			ci.draw_line(Vector2(13.2, -21.0), Vector2(17.2, -19.8), dark, 0.9, true)
			return

		"boar":
			# Stone Boar (石野猪): barreling heavy boar with jagged dorsal bristle crest, split hooves, curved ivory tusks
			var hide := Color("6e5542")
			var hi := Color("967a62")
			var dark := Color("3b2c22")
			var hoof := Color("201814")
			# Sturdy far legs + hooves
			shape(ci, [Vector2(-10.0, -10.2), Vector2(-11.6, -4.6), Vector2(-10.2, 0.0), Vector2(-7.2, 0.0), Vector2(-7.6, -4.8), Vector2(-6.2, -10.2)], dark, o, 0.75)
			shape(ci, [Vector2(5.6, -10.2), Vector2(4.8, -4.6), Vector2(5.8, 0.0), Vector2(8.8, 0.0), Vector2(8.6, -4.8), Vector2(9.6, -10.2)], dark, o, 0.75)
			# Flicked tufted boar tail
			brush(ci, [Vector2(-12.6, -14.6), Vector2(-17.8, -13.2), Vector2(-18.8, -9.2)], o, 2.8)
			brush(ci, [Vector2(-12.6, -14.6), Vector2(-17.8, -13.2), Vector2(-18.8, -9.2)], dark, 1.6)
			# Jagged bristling dorsal mane crest (背鬃)
			shape(ci, [Vector2(-9.6, -18.2), Vector2(-7.2, -22.2), Vector2(-3.2, -20.6), Vector2(0.2, -24.8), Vector2(4.2, -22.6), Vector2(8.4, -26.8), Vector2(12.2, -23.0), Vector2(11.0, -18.0), Vector2(-9.0, -16.0)], dark, o, 0.8)
			# Heavy barrel-chested stone-hide body
			shape(ci, [Vector2(-13.6, -13.8), Vector2(-10.4, -19.2), Vector2(0.4, -20.6), Vector2(9.6, -23.4), Vector2(13.8, -17.6), Vector2(11.4, -8.0), Vector2(1.8, -6.2), Vector2(-7.4, -7.8), Vector2(-12.8, -8.8)], hide, o, 0.95)
			shape(ci, [Vector2(-10.4, -17.6), Vector2(-0.2, -19.2), Vector2(8.2, -21.4), Vector2(7.0, -16.0), Vector2(-9.0, -14.6)], hi)
			shape(ci, [Vector2(-10.4, -9.4), Vector2(1.0, -7.2), Vector2(9.6, -8.8), Vector2(7.2, -11.4), Vector2(-7.2, -11.6)], dark)
			for i in 5: ci.draw_line(Vector2(-7.5 + i * 3.4, -17.4 - i * 0.5), Vector2(-9.5 + i * 3.4, -13.6 - i * 0.4), dark, 0.85, true)
			# Sturdy near legs + dark hooves
			shape(ci, [Vector2(-9.6, -13.2), Vector2(-4.4, -13.0), Vector2(-3.6, -5.2), Vector2(-4.8, 0.6), Vector2(-1.4, 0.6), Vector2(-1.6, -5.2), Vector2(-2.2, -11.6)], hide.lightened(0.06), o, 0.8)
			shape(ci, [Vector2(7.8, -12.4), Vector2(11.8, -12.4), Vector2(12.4, -5.0), Vector2(13.4, 0.6), Vector2(9.8, 0.6), Vector2(9.2, -5.2), Vector2(7.6, -11.0)], hide.lightened(0.08), o, 0.8)
			for hx: float in [-3.1, 11.6]: Art.poly(ci, [Vector2(hx - 1.7, -1.6), Vector2(hx + 1.7, -1.6), Vector2(hx + 2.0, 0.8), Vector2(hx - 1.8, 0.8)], hoof, o, 0.5)
			# Pointed bristly boar ear
			Art.poly(ci, [Vector2(9.4, -22.8), Vector2(9.8, -28.6), Vector2(14.0, -23.0)], dark, o, 0.8)
			# Heavy charging boar head + snout disc + gleaming curved ivory tusks (獠牙)
			shape(ci, [Vector2(6.4, -22.2), Vector2(13.4, -23.8), Vector2(19.6, -17.6), Vector2(24.6, -13.2), Vector2(23.8, -8.6), Vector2(16.6, -8.2), Vector2(8.8, -9.2)], hide.darkened(0.06), o, 0.95)
			Art.oval(ci, Vector2(23.8, -11.0), Vector2(1.9, 2.7), Color("b58272"))
			for ny: float in [-11.8, -10.2]: ci.draw_circle(Vector2(24.2, ny), 0.55, dark)
			# Sweeping curved ivory tusk with crisp dark ink outline
			shape(ci, [Vector2(17.8, -9.8), Vector2(22.0, -11.4), Vector2(24.4, -18.6), Vector2(21.6, -14.8), Vector2(18.0, -12.0)], Color("f6efda"), o, 0.85)
			ci.draw_line(Vector2(19.2, -10.8), Vector2(23.4, -16.8), Color.WHITE, 0.75, true)
			# Fierce fiery-amber eye under heavy brow
			Art.oval(ci, Vector2(15.0, -18.4), Vector2(1.45, 1.05), Color("ff9e2c"))
			Art.oval(ci, Vector2(15.3, -18.4), Vector2(0.55, 0.95), o)
			ci.draw_line(Vector2(12.6, -20.2), Vector2(17.0, -19.2), dark, 1.05, true)
			return

		_:
			# Mist Lynx (雾猞猁): lithe crouching frost-silver spirit feline with spotted coat, cheek ruff & black ear-tufts
			var mist := Color("b4c4c2")
			var hi := Color("e2eeec")
			var dark := Color("4f5e60")
			var tuft := Color("1c2024")
			# Far agile feline legs
			shape(ci, [Vector2(-10.2, -10.2), Vector2(-11.8, -4.8), Vector2(-10.0, 0.0), Vector2(-7.2, 0.0), Vector2(-7.8, -4.8), Vector2(-6.2, -10.0)], dark, o, 0.7)
			shape(ci, [Vector2(5.4, -10.2), Vector2(4.6, -4.8), Vector2(5.6, 0.0), Vector2(8.4, 0.0), Vector2(8.0, -4.8), Vector2(9.2, -10.0)], dark, o, 0.7)
			# Upright bobbed lynx tail with crisp charcoal-black tip
			shape(ci, [Vector2(-11.8, -14.2), Vector2(-16.6, -18.8), Vector2(-16.0, -23.6), Vector2(-12.6, -22.2), Vector2(-10.8, -16.2)], mist, o, 0.85)
			shape(ci, [Vector2(-16.4, -19.4), Vector2(-16.0, -23.6), Vector2(-12.8, -22.4), Vector2(-13.8, -18.8)], tuft)
			# Lithe arched feline torso + frost-white belly + subtle slate spots
			shape(ci, [Vector2(-12.8, -13.6), Vector2(-9.6, -17.6), Vector2(-0.6, -16.8), Vector2(7.8, -18.8), Vector2(11.8, -14.8), Vector2(9.6, -8.4), Vector2(2.0, -8.2), Vector2(-5.4, -9.8), Vector2(-11.6, -9.6)], mist, o, 0.9)
			shape(ci, [Vector2(-9.8, -10.2), Vector2(0.0, -8.8), Vector2(8.6, -9.2), Vector2(6.8, -12.0), Vector2(-7.6, -12.2)], hi)
			for sp_p: Vector2 in [Vector2(-7.4, -14.8), Vector2(-3.2, -13.6), Vector2(1.4, -14.8), Vector2(5.2, -13.4), Vector2(-5.4, -12.4)]:
				Art.oval(ci, sp_p, Vector2(1.25, 0.85), dark)
			# Coiled muscular near haunch + poised foreleg
			shape(ci, [Vector2(-9.2, -12.8), Vector2(-5.6, -12.6), Vector2(-4.8, -5.8), Vector2(-5.8, 0.6), Vector2(-2.4, 0.6), Vector2(-2.8, -5.6), Vector2(-4.0, -11.4)], mist.lightened(0.08), o, 0.8)
			shape(ci, [Vector2(7.2, -12.0), Vector2(10.8, -12.0), Vector2(11.2, -5.4), Vector2(12.8, 0.6), Vector2(9.2, 0.6), Vector2(8.6, -5.4), Vector2(6.8, -10.2)], mist.lightened(0.1), o, 0.8)
			for px: float in [-4.0, 11.0]: Art.oval(ci, Vector2(px, 0.4), Vector2(1.9, 0.8), hi)
			# Tall pointed lynx ears tipped with iconic black ear-tufts (黑耳簇)
			for ex: float in [10.2, 14.4]:
				Art.poly(ci, [Vector2(ex - 2.0, -21.2), Vector2(ex - 0.6, -28.4), Vector2(ex + 2.2, -21.2)], mist.darkened(0.12), o, 0.8)
				Art.poly(ci, [Vector2(ex - 0.8, -22.0), Vector2(ex - 0.4, -26.2), Vector2(ex + 1.0, -22.0)], Color("e8d2d2"))
				ci.draw_line(Vector2(ex - 0.6, -28.2), Vector2(ex - 1.2, -31.0), tuft, 1.5, true)
			# Broad feline head + fluffy cheek ruff + compact snout
			shape(ci, [Vector2(7.8, -20.4), Vector2(11.4, -23.6), Vector2(16.6, -22.2), Vector2(20.6, -18.2), Vector2(20.2, -15.4), Vector2(15.6, -14.0), Vector2(9.2, -13.8)], mist.lightened(0.1), o, 0.9)
			# Tufted white cheek ruff (腮毛)
			shape(ci, [Vector2(7.8, -19.2), Vector2(11.4, -16.8), Vector2(10.4, -12.4), Vector2(6.4, -12.6), Vector2(4.6, -15.6)], hi, o, 0.65)
			ci.draw_circle(Vector2(20.0, -17.2), 1.05, Color("725458"))
			ci.draw_line(Vector2(17.2, -15.6), Vector2(19.6, -16.0), o, 0.75, true)
			# Luminous jade-gold spirit feline eye with vertical slit pupil
			Art.oval(ci, Vector2(15.4, -19.0), Vector2(1.55, 1.15), Color("96f0b0"))
			Art.oval(ci, Vector2(15.6, -19.0), Vector2(0.5, 1.05), o)
			ci.draw_circle(Vector2(15.0, -19.4), 0.3, Color.WHITE, true, -1, true)

