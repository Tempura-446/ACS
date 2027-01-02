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

## Poses: stand, sit, fight, fight_open (empty-hand weapon stance), hurt, down, walk0, walk1.
## Add "back_" to stand or walk to see them from behind.
static func body(ci: CanvasItem, d: Dictionary, pose := "stand") -> void:
	var back := pose.begins_with("back_")
	if back: pose = pose.substr(5)
	var stride: float = {"walk0": 1.0, "walk1": -1.0}.get(pose, 0.0)
	var t := map_traits(d)
	var soft: bool = bool(t.soft)
	var way := _way_key(d)
	var stage_i: int = clampi(int(d.get("stage", 0)), 0, Data.STAGES.size() - 1)
	var full_realm: int = int(Data.STAGES[stage_i].realm)
	var realm: int = mini(3, full_realm)
	var is_folk := (not d.has("id")) and str(d.get("law", "")) == "" and stage_i == 0 and way == ""
	var c := robe(d)
	var el_col := _el_tint(d)
	var o := Color("1a1416")
	var trim: Color = c.darkened(0.42) if realm < 2 else Color("dfb458")
	var rib: Color = t.ribbon
	var gown := c.darkened(0.22) if realm < 1 else c.lerp(Color("f2ead8"), 0.72)
	if is_folk:
		var folk_pal := [Color("a6967a"), Color("566a82"), Color("6f8064"), Color("9a684a"), Color("7d606c")]
		c = folk_pal[posmod(int(d.get("look", 0)), folk_pal.size())]
		gown = Color("dfd4bc") if posmod(int(d.get("look", 0)) / 5, 2) == 0 else c.darkened(0.28)
		trim = c.darkened(0.36)
		rib = c.darkened(0.25)
	var up := Vector2(0, 11) if pose == "sit" else (Vector2(-2.2, 2.0) if pose == "hurt" else Vector2(stride * 0.45, -absf(stride) * 1.1))
	var m := func(p: Array) -> Array: return p.map(func(v: Vector2) -> Vector2: return v + up)
	if way != "":
		var wd: Dictionary = WAY_DRESS[way]
		c = c.lerp(wd.tint as Color, float(wd.mix))
		gown = (wd.gown as Color).lerp(c, 0.16 if realm >= 1 else 0.40)
		trim = (wd.trim as Color) if realm < 2 else (wd.trim as Color).lerp(Color("e6c264"), 0.50)
		rib = (wd.rib as Color).lerp(rib, 0.25)
	if back: gown = c.darkened(0.06)
	var c_lit := c.lightened(0.18)
	var c_sh := c.darkened(0.30).lerp(Color("221c34"), 0.18)
	if pose == "down":
		_body_down(ci, d, t, c, c_lit, c_sh, gown, trim, o, realm, is_folk)
		return
	var hair: Color = t.hair
	var style: int = t.style
	var mane := [
		Vector2(-1, -43), Vector2(-5.4, -38), Vector2(-6.6, -29),
		Vector2(-8.2 - absf(stride) * 1.4, -19), Vector2(-6.4 - absf(stride) * 1.4, -13.5),
		Vector2(-3.4, -17.5), Vector2(-0.6, -13.2), Vector2(2.6, -17.5),
		Vector2(5.4, -14.2), Vector2(5.6, -29), Vector2(4.4, -39)
	]

	# High-realm celestial cues behind the figure (100% opaque for crisp pixel & smooth baking)
	var sash_col := Color("f6d67a").lerp(el_col, 0.24)
	var sash_hi := Color("fffbe4")
	var sash_sh := sash_col.darkened(0.36)
	if full_realm >= 4:
		# Back layer of Dunhuang / Sword & Fairy Feitian celestial silk ribbon (飞天仙帛)
		var upper: Array = m.call([
			Vector2(-17.8, -16.2), Vector2(-16.2, -28.0), Vector2(-10.4, -35.8),
			Vector2(-3.6, -34.2), Vector2(4.0, -34.6), Vector2(11.2, -36.8),
			Vector2(16.6, -29.2), Vector2(17.4, -17.8)
		])
		brush(ci, upper, sash_sh, 2.8)
		brush(ci, upper, sash_col, 2.0)
		stroke(ci, m.call([Vector2(-15.8, -28.4), Vector2(-10.2, -36.2), Vector2(-3.6, -34.6), Vector2(4.0, -35.0), Vector2(11.2, -37.2), Vector2(16.4, -29.6)]), sash_hi, 0.95)
		var tuck := Vector2(0, -6.5) if pose == "sit" else Vector2.ZERO
		var tail_l: Array = m.call([Vector2(-17.4, -17.0), Vector2(-20.2, -10.8) + tuck * 0.45, Vector2(-16.8, -5.4) + tuck * 0.85, Vector2(-19.2, -2.4) + tuck])
		brush(ci, tail_l, sash_sh, 2.5)
		brush(ci, tail_l, sash_col, 1.6)
		stroke(ci, m.call([Vector2(-17.4, -17.2), Vector2(-19.8, -11.0) + tuck * 0.45, Vector2(-17.0, -5.6) + tuck * 0.85]), sash_hi, 0.75)
		var tail_r: Array = m.call([Vector2(17.2, -18.4), Vector2(15.0, -11.8) + tuck * 0.45, Vector2(18.6, -7.8) + tuck * 0.85])
		brush(ci, tail_r, sash_sh, 2.3)
		brush(ci, tail_r, sash_col, 1.5)
		stroke(ci, m.call([Vector2(17.0, -18.6), Vector2(15.0, -12.0) + tuck * 0.45, Vector2(18.2, -8.2) + tuck * 0.85]), sash_hi, 0.7)
	if full_realm >= 3 and pose not in ["fight", "fight_open", "hurt"]:
		# Crisp beveled spirit sword hovering diagonally behind shoulder
		var blade_lit := el_col.lerp(Color("f8fdff"), 0.74)
		var blade_core := el_col.lerp(Color("3e5a74"), 0.38)
		Art.poly(ci, m.call([Vector2(-9.6, -19.8), Vector2(-8.0, -18.4), Vector2(12.4, -40.8), Vector2(14.6, -45.2), Vector2(10.6, -42.2)]), blade_lit, o, 0.85)
		ci.draw_line(Vector2(-8.8, -19.0) + up, Vector2(12.6, -42.8) + up, blade_core, 0.95, true)
		ci.draw_line(Vector2(-8.2, -18.6) + up, Vector2(13.6, -43.8) + up, Color.WHITE, 0.5, true)
		ci.draw_line(Vector2(-11.2, -21.2) + up, Vector2(-6.6, -17.4) + up, o, 2.5, true)
		ci.draw_line(Vector2(-11.0, -21.0) + up, Vector2(-6.8, -17.6) + up, Look.GOLD, 1.5, true)
		ci.draw_line(Vector2(-9.2, -19.2) + up, Vector2(-12.4, -15.8) + up, Color("6c2820"), 1.6, true)
		ci.draw_circle(Vector2(-12.6, -15.6) + up, 0.95, Color("8fd9bd"), true, -1, true)
		brush(ci, m.call([Vector2(-12.6, -15.4), Vector2(-14.6, -12.2), Vector2(-13.4, -9.0)]), Color("c83e32"), 1.3)
	if way != "":
		_way_behind_accent(ci, way, back, pose, d, up, o, el_col)

	if not back:
		# Trailing waist ribbons behind body (hidden cleanly during lotus sit or plain townsfolk clothes)
		if pose != "sit" and not is_folk:
			var sw := stride * 1.4 + (-3.2 if pose == "hurt" else 0.0)
			for r: Array in [[Vector2(-2, -24), Vector2(-8.5 - sw, -19.5), Vector2(-10.8 - sw, -11), Vector2(-15.2 - sw, -5.5)], [Vector2(-2, -24), Vector2(-7.0 - sw * 0.7, -17.5), Vector2(-7.8 - sw * 0.7, -9.5), Vector2(-10.6 - sw * 0.7, -3.2)]]:
				brush(ci, m.call(r), rib.lerp(trim, 0.35), 1.75)
		_hair_behind_front(ci, t, style, hair, rib, o, stride, up, mane)

	if pose == "sit":
		_lap(ci, c, c_lit, c_sh, gown, trim, o, soft)
	else:
		var wide := 3.2 if pose in ["fight", "fight_open"] else (2.4 if pose == "hurt" else 0.0)
		var flare := 1.1 if soft else 0.0
		# Grounded boots with lively stride step & heel lift
		for s: float in [-1.0, 1.0]:
			var x := s * 2.9 + s * wide + stride * 1.1
			var y := s * stride * 2.2
			shape(ci, [Vector2(x - 1.7, -4.2 + y), Vector2(x - 1.8, 0.2 + y), Vector2(x + 1.1, 0.8 + y), Vector2(x + 2.9, 0.2 + y), Vector2(x + 1.6, -4.2 + y)], Color("2a2226"), o, 0.5)
			ci.draw_line(Vector2(x - 1.6, 0.5 + y), Vector2(x + 2.7, 0.5 + y), Color("e0d7c4"), 0.7, true)
		# Inner pleated silk underskirt
		shape(ci, [Vector2(-3.2, -20), Vector2(-6.0 - wide - flare * 0.6 + stride * 1.2, -2.8), Vector2(-2, -1.4), Vector2(0, -2.1), Vector2(2, -1.4), Vector2(6.0 + wide + flare * 0.6 + stride * 1.2, -2.8), Vector2(3.2, -20)], gown, o, 0.55)
		for x: float in [-1.7, 0.2, 1.9]:
			brush(ci, [Vector2(x * 0.5, -18), Vector2(x + stride * 0.5, -10), Vector2(x * 1.5 + stride * 1.1, -2.8)], gown.darkened(0.24), 0.75)
		# Layered sweeping outer robe panels with sunlit left rim & cool right shadow folds
		for s: float in [-1.0, 1.0]:
			var w := s * (wide + flare * 0.85) + stride * 2.4
			var lift := maxf(0, -s * stride) * 2.0
			var side := [
				Vector2(s * (-0.4 if back else 0.5), -21), Vector2(s * (3.7 if soft else 4.3), -21),
				Vector2(s * (6.3 if soft else 5.9) + w * 0.55, -12.4), Vector2(s * (10.0 if soft else 9.3) + w, -2.8 - lift),
				Vector2(s * (8.1 if soft else 7.6) + w, -1.1 - lift), Vector2(s * 5.2 + w, -2.0 - lift),
				Vector2(s * (0.6 if back else 3.2) + w * 0.6, -0.9 - lift), Vector2(s * (0.2 if back else 1.5), -11)
			]
			shape(ci, side, c if s < 0 else c.darkened(0.14), o, 0.75)
			if s < 0:
				# Warm sunlit outer edge highlight on left skirt panel
				stroke(ci, [Vector2(-4.0, -19.5), Vector2(-6.0 + w * 0.5, -12.0), Vector2(-9.2 + w, -3.6 - lift)], c_lit, 1.05)
			brush(ci, [Vector2(s * 3.0, -19), Vector2(s * 4.8 + w * 0.45, -11), Vector2(s * 6.5 + w, -2.8 - lift)], c_sh, 1.15)
			brush(ci, [Vector2(s * 4.0, -19), Vector2(s * 6.0 + w * 0.55, -11), Vector2(s * 8.2 + w, -3.6 - lift)], c_lit, 0.75)
			stroke(ci, [Vector2(s * 3.2 + w * 0.6, -1.5 - lift), Vector2(s * 5.2 + w, -2.6 - lift), Vector2(s * 7.8 + w, -1.8 - lift), Vector2(s * (9.5 if soft else 8.9) + w, -3.5 - lift)], trim, 1.3)
		# Core+ embroidered ceremonial front tabard (蔽膝) hanging down center
		if realm >= 2 and not back:
			var tw := 2.4 if soft else 2.8
			var tb := [Vector2(-tw, -20.2), Vector2(tw, -20.2), Vector2(tw + 0.6 + stride * 1.1, -6.2), Vector2(stride * 1.2, -3.4), Vector2(-tw - 0.6 + stride * 1.1, -6.2)]
			shape(ci, tb, c.darkened(0.10), o, 0.6)
			stroke(ci, [Vector2(-tw - 0.2 + stride * 1.0, -6.8), Vector2(stride * 1.2, -4.4), Vector2(tw + 0.2 + stride * 1.0, -6.8)], trim, 1.05)
			ci.draw_line(Vector2(stride * 0.4, -18.4), Vector2(stride * 1.0, -7.2), trim.lightened(0.28), 0.65, true)

	# Upper torso with layered crossover collar (交领), sunlit left chest & cool right shadow
	var sh_w := 4.9 if soft else 5.8
	var wst_w := 3.6 if soft else 4.4
	shape(ci, m.call([
		Vector2(-2.5, -32.6), Vector2(-sh_w, -31.0), Vector2(-sh_w - 0.1, -27.2),
		Vector2(-wst_w, -21.0), Vector2(wst_w, -21.0), Vector2(sh_w + 0.1, -27.2),
		Vector2(sh_w, -31.0), Vector2(2.5, -32.6)
	]), c, o, 0.75)
	shape(ci, m.call([Vector2(-2.2, -32.0), Vector2(-sh_w + 0.5, -30.5), Vector2(-wst_w + 0.4, -21.4), Vector2(-0.8, -21.4)]), c_lit)
	shape(ci, m.call([Vector2(1.4, -31.6), Vector2(sh_w - 0.3, -30.4), Vector2(wst_w - 0.2, -21.4), Vector2(1.2, -21.4)]), Color(c_sh, 0.55))
	# Core+ scalloped Cloud-Shoulder Capelet (金边云肩) framing the shoulders cleanly behind the collar V
	if realm >= 2:
		var cape := gown.lerp(Color("f7f1e0"), 0.62)
		shape(ci, m.call([
			Vector2(-2.6, -32.6), Vector2(-sh_w - 0.6, -30.8), Vector2(-sh_w - 1.2, -27.4),
			Vector2(-3.4, -27.0), Vector2(0.0, -25.8 if not back else -26.0), Vector2(3.4, -27.0),
			Vector2(sh_w + 1.2, -27.4), Vector2(sh_w + 0.6, -30.8), Vector2(2.6, -32.6)
		]), cape, o, 0.65)
		stroke(ci, m.call([Vector2(-sh_w - 0.9, -27.8), Vector2(-3.4, -27.4), Vector2(0.0, -26.2 if not back else -26.4), Vector2(3.4, -27.4), Vector2(sh_w + 0.9, -27.8)]), trim, 1.05)
	if not back:
		Art.poly(ci, m.call([Vector2(-2.5, -33.0), Vector2(2.5, -33.0), Vector2(0.2, -24.8)]), Color("f8f3e6"))
		Art.poly(ci, m.call([Vector2(-1.1, -33.0), Vector2(1.1, -33.0), Vector2(0.0, -30.2)]), (t.skin as Color).darkened(0.1))
		ci.draw_line(Vector2(2.6, -32.5) + up, Vector2(-0.8, -24.6) + up, trim, 1.35, true)
		ci.draw_line(Vector2(-2.6, -32.5) + up, Vector2(2.4, -22.0) + up, trim, 1.65, true)
		if realm >= 1:
			ci.draw_line(Vector2(-2.0, -32.2) + up, Vector2(1.8, -23.0) + up, Color("fff7e0"), 0.55, true)
	# Layered waist sash + gilded belt clasp + jade pendant
	var sash_w := wst_w + 0.45
	shape(ci, m.call([Vector2(-sash_w, -23.2), Vector2(sash_w, -23.2), Vector2(sash_w + 0.3, -19.8), Vector2(-sash_w - 0.3, -19.8)]), trim, o, 0.55)
	ci.draw_line(Vector2(-sash_w + 0.3, -22.2) + up, Vector2(sash_w - 0.3, -22.2) + up, trim.lightened(0.38), 0.75, true)
	if realm >= 2 and not back:
		Art.poly(ci, m.call([Vector2(-1.3, -22.7), Vector2(1.3, -22.7), Vector2(1.6, -20.3), Vector2(-1.6, -20.3)]), Look.GOLD, o, 0.45)
		ci.draw_circle(Vector2(0, -21.5) + up, 0.55, el_col.lightened(0.25), true, -1, true)
	if back:
		for s: float in [-1.0, 1.0]: brush(ci, m.call([Vector2(0, -21), Vector2(s * 1.8, -14.5), Vector2(s * 1.4 + stride, -7.2)]), rib.lerp(trim, 0.3), 1.6)
	elif pose != "sit":
		brush(ci, m.call([Vector2(0.4, -20), Vector2(1.4 + stride, -13.5), Vector2(0.4 + stride, -7.2)]), rib.lerp(trim, 0.35), 1.45)
		if realm >= 1:
			ci.draw_circle(Vector2(-3.4 + stride * 0.8, -15.4) + up, 1.35, Color("8fd9bd"), true, -1, true)
			ci.draw_circle(Vector2(-3.7 + stride * 0.8, -15.7) + up, 0.45, Color("e8fff5"), true, -1, true)
			ci.draw_line(Vector2(-3.4 + stride * 0.8, -14.2) + up, Vector2(-3.8 + stride * 0.9, -10.8) + up, Color("c8453a"), 1.05, true)
	if way != "":
		_way_torso_accent(ci, way, back, pose, up, stride, o)

	if pose == "fight": _arms_fight(ci, c, c_lit, c_sh, trim, gown, o, t.skin, el_col, realm)
	elif pose == "fight_open": _arms_fight_open(ci, c, c_lit, c_sh, trim, gown, o, t.skin, realm)
	elif pose == "hurt": _arms_hurt(ci, c, c_lit, c_sh, trim, gown, o, t.skin, up, realm)
	elif stride != 0 or back: _arms_swing(ci, c, c_lit, c_sh, trim, gown, o, t.skin, up, stride, realm)
	else: _arms_calm(ci, c, c_lit, c_sh, trim, gown, o, t.skin, up, pose == "sit", realm)
	if way != "":
		_way_over_accent(ci, way, back, pose, d, up, o, trim, el_col)
	# Foreground 3D wrap-around Feitian celestial ribbon loops across the forearms/elbows (Nascent+)
	if full_realm >= 4:
		_feitian_front(ci, pose, back, up, sash_col, sash_hi, sash_sh)
	if str(d.get("focus", "")) == "guard" and pose not in ["fight", "fight_open", "hurt"]:
		if back:
			ci.draw_line(Vector2(6.4, -31) + up, Vector2(-7, -13) + up, o, 3.2, true)
			ci.draw_line(Vector2(6.4, -31) + up, Vector2(-7, -13) + up, c.darkened(0.4), 2.0, true)
		ci.draw_line(Vector2(6.8, -31.6) + up, Vector2(9.2, -34.9) + up, Look.GOLD, 1.7, true)
		ci.draw_line(Vector2(8, -29.9) + up, Vector2(5.4, -31.8) + up, el_col.lerp(Look.GOLD, 0.5), 1.1, true)
	if back: _head_back(ci, t, c, realm, up, stride, mane)
	else: _head(ci, d, t, c, realm, up, pose in ["sit", "hurt"])

## Foreground 3D silk ribbon wraps curving continuously from the outer back loop across the forearms/elbows.
static func _feitian_front(ci: CanvasItem, pose: String, back: bool, up: Vector2, sash_col: Color, sash_hi: Color, sash_sh: Color) -> void:
	var m := func(p: Array) -> Array: return p.map(func(v: Vector2) -> Vector2: return v + up)
	if pose == "fight" and not back:
		var fl: Array = m.call([Vector2(-15.6, -18.2), Vector2(-10.8, -20.8), Vector2(-6.2, -19.0)])
		brush(ci, fl, sash_sh, 2.3)
		brush(ci, fl, sash_col, 1.5)
		stroke(ci, m.call([Vector2(-15.2, -18.6), Vector2(-10.8, -21.2), Vector2(-6.6, -19.4)]), sash_hi, 0.7)
		var fr: Array = m.call([Vector2(7.6, -21.0), Vector2(12.2, -23.0), Vector2(16.2, -19.4)])
		brush(ci, fr, sash_sh, 2.2)
		brush(ci, fr, sash_col, 1.45)
		stroke(ci, m.call([Vector2(7.8, -21.4), Vector2(12.0, -23.4), Vector2(15.8, -19.8)]), sash_hi, 0.65)
		return
	for s: float in [-1.0, 1.0]:
		var y0 := -17.4 if pose == "sit" else -16.8
		var wrap: Array = m.call([Vector2(s * 15.8, y0 - 0.8), Vector2(s * 10.6, y0 + 1.4), Vector2(s * 5.6, y0 - 0.4)])
		brush(ci, wrap, sash_sh, 2.3)
		brush(ci, wrap, sash_col, 1.5)
		stroke(ci, m.call([Vector2(s * 15.4, y0 - 1.2), Vector2(s * 10.6, y0 + 1.0), Vector2(s * 5.8, y0 - 0.8)]), sash_hi, 0.7)

## Back-layer hair drawn behind the shoulders on front-facing poses for all 6 styles.
static func _hair_behind_front(ci: CanvasItem, _t: Dictionary, style: int, hair: Color, rib: Color, o: Color, stride: float, up: Vector2, mane: Array) -> void:
	var m := func(p: Array) -> Array: return p.map(func(v: Vector2) -> Vector2: return v + up)
	match style:
		0:
			shape(ci, m.call([Vector2(1.5, -45), Vector2(6.5, -41), Vector2(9.8 + absf(stride), -30), Vector2(7.6 + absf(stride), -22.5), Vector2(4.2, -29), Vector2(2.6, -38)]), hair, o, 0.65)
			brush(ci, m.call([Vector2(3.8, -42), Vector2(9.5, -38), Vector2(12.2 + absf(stride), -31)]), rib, 1.6)
			brush(ci, m.call([Vector2(3.6, -41), Vector2(8.0, -35), Vector2(10.0 + absf(stride), -27)]), rib.darkened(0.15), 1.3)
		2, 4:
			shape(ci, m.call(mane), hair, o, 0.65)
			if style == 4:
				brush(ci, m.call([Vector2(4.5, -39), Vector2(7.8, -31), Vector2(9.0, -22.5)]), rib, 1.35)
		3:
			for s: float in [-1.0, 1.0]:
				brush(ci, m.call([Vector2(s * 5.2, -41), Vector2(s * 7.8, -33), Vector2(s * 8.4, -24)]), rib, 1.45)
		5:
			shape(ci, m.call([Vector2(2.8, -40), Vector2(6.6, -34), Vector2(7.6 + stride * 0.6, -24), Vector2(5.2 + stride * 0.6, -17.5), Vector2(2.8, -24), Vector2(2.2, -34)]), hair, o, 0.65)
			brush(ci, m.call([Vector2(5.4, -36), Vector2(8.6, -30), Vector2(9.6, -24)]), rib, 1.35)

static func _arms_swing(ci: CanvasItem, c: Color, c_lit: Color, c_sh: Color, trim: Color, gown: Color, o: Color, skin: Color, up: Vector2, stride: float, realm: int) -> void:
	for s: float in [-1.0, 1.0]:
		var fwd := s * stride * 3.1
		var f := func(x: float, y: float) -> Vector2: return Vector2(s * x + fwd * 0.48, y - absf(fwd) * 0.36) + up
		Art.oval(ci, f.call(7.4, -12.4), Vector2(1.5, 1.55), skin)
		var col := c_lit.lerp(c, 0.55) if s < 0 else c.darkened(0.12)
		_sleeve(ci, [f.call(4, -31.6), f.call(7.0, -28.6), f.call(9.2, -20.8), f.call(11.0, -13.0), f.call(6.4, -12.0), f.call(4.6, -19.0), f.call(4.4, -25.0)], [f.call(10.8, -13.4), f.call(8.4, -12.2), f.call(6.4, -12.4)], col, trim, o)
		if realm >= 1:
			stroke(ci, [f.call(10.2, -14.2), f.call(8.2, -13.2), f.call(6.6, -13.4)], gown, 0.85)
		brush(ci, [f.call(5.8, -27), f.call(6.8, -20), f.call(8.0, -14.4)], c_sh, 1.0)
		if s < 0: stroke(ci, [f.call(6.6, -28.2), f.call(8.8, -20.8), f.call(10.2, -14.2)], c_lit, 0.7)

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
			ci.draw_line(Vector2(-4.4, -40.2) + up, Vector2(4.4, -40.2) + up, rib, 1.6, true)
			shape(ci, m.call([Vector2(-1.8, -45), Vector2(1.8, -45), Vector2(3.4 + stride, -32), Vector2(1.0 + stride, -22.5), Vector2(-1.8 + stride, -24.5), Vector2(-2.6, -35)]), hair, o, 0.65)
			brush(ci, m.call([Vector2(0, -41), Vector2(4.2, -35), Vector2(6.5 + stride, -26)]), rib, 1.45)
			brush(ci, m.call([Vector2(0, -41), Vector2(-3.2, -34), Vector2(-4.5 + stride, -25)]), rib.darkened(0.14), 1.35)
		2, 4:
			shape(ci, m.call([
				Vector2(-3.8, -40), Vector2(-5.2, -31), Vector2(-5.4 + stride * 0.4, -22),
				Vector2(-4.4 + stride * 0.6, -14.2), Vector2(-2.0 + stride * 0.5, -17.0),
				Vector2(0.0 + stride * 0.6, -12.4), Vector2(2.2 + stride * 0.5, -16.8),
				Vector2(4.4 + stride * 0.6, -14.2), Vector2(5.4 + stride * 0.4, -22),
				Vector2(5.2, -31), Vector2(3.8, -40)
			]), hair, o, 0.65)
			for lx: float in [-2.2, 2.2]:
				stroke(ci, m.call([Vector2(lx * 0.8, -36), Vector2(lx * 1.1, -26), Vector2(lx + stride * 0.4, -17)]), hair.darkened(0.34), 0.8)
			ci.draw_line(Vector2(-3.6, -29) + up, Vector2(3.6, -29) + up, rib if style == 4 else c.lightened(0.3), 1.3, true)
			brush(ci, m.call([Vector2(0, -29), Vector2(-2.2, -23), Vector2(-3.2 + stride * 0.4, -18)]), rib if style == 4 else c.lightened(0.24), 1.0)
			if style == 4:
				ci.draw_circle(Vector2(3.2, -40.5) + up, 1.5, rib.lightened(0.25))
		3:
			for s: float in [-1.0, 1.0]:
				Art.oval(ci, Vector2(s * 4.3, -44.2) + up, Vector2(2.3, 2.2), o)
				Art.oval(ci, Vector2(s * 4.3, -44.2) + up, Vector2(1.8, 1.7), hair)
				brush(ci, m.call([Vector2(s * 4.5, -42.2), Vector2(s * 6.2, -34), Vector2(s * 5.8 + stride * 0.5, -26)]), rib, 1.35)
		5:
			shape(ci, m.call([Vector2(-2.2, -38), Vector2(3.6, -38), Vector2(5.4, -30), Vector2(4.8 + stride * 0.5, -19), Vector2(2.0 + stride * 0.5, -15.5), Vector2(0.4, -25)]), hair, o, 0.65)
			ci.draw_circle(Vector2(4.0, -37.5) + up, 1.4, rib)
	# Silky crown sheen arc on back of head
	stroke(ci, m.call([Vector2(-2.8, -41.4), Vector2(-0.8, -42.6), Vector2(1.8, -41.6)]), hair.lightened(0.34), 0.9)
	for x: float in [-2.0, 0.8]: stroke(ci, m.call([Vector2(x * 0.5, -43.4), Vector2(x * 1.3, -39), Vector2(x * 1.4, -33)]), hair.lightened(0.26), 0.75)
	if style != 3:
		_topknot(ci, hair, c, realm, up)

static func _lap(ci: CanvasItem, c: Color, c_lit: Color, c_sh: Color, gown: Color, trim: Color, o: Color, soft := false) -> void:
	# Sculpted lotus-seated knees (盘膝打坐) with layered drapery folds and tucked cloth boots
	var spread := 13.8 if soft else 13.2
	shape(ci, [
		Vector2(-4.5, -10.5), Vector2(-10.5, -7.8), Vector2(-spread, -2.6),
		Vector2(-10.5, 1.0), Vector2(-3.5, 0.6), Vector2(0.0, 1.4),
		Vector2(3.5, 0.6), Vector2(10.5, 1.0), Vector2(spread, -2.6),
		Vector2(10.5, -7.8), Vector2(4.5, -10.5)
	], c.darkened(0.10), o, 0.85)
	for s: float in [-1.0, 1.0]:
		var kcol := c.lightened(0.08) if s < 0 else c.darkened(0.14)
		shape(ci, [
			Vector2(s * 2.4, -9.8), Vector2(s * 8.2, -8.4), Vector2(s * 12.2, -4.4),
			Vector2(s * 10.0, -0.8), Vector2(s * 3.8, -1.6), Vector2(s * 1.2, -5.2)
		], kcol, o, 0.65)
		if s < 0: stroke(ci, [Vector2(-3.2, -8.8), Vector2(-8.2, -7.6), Vector2(-11.4, -4.6)], c_lit, 0.9)
		stroke(ci, [Vector2(s * 4.2, -4.8), Vector2(s * 8.6, -3.4)], c_sh, 0.8)
		stroke(ci, [Vector2(s * 12.6, -2.8), Vector2(s * 9.8, -0.2), Vector2(s * 3.6, -0.8)], trim, 1.1)
	shape(ci, [Vector2(-3.4, -8.2), Vector2(0.0, -9.0), Vector2(3.4, -8.2), Vector2(4.6, -2.4), Vector2(0.0, -0.4), Vector2(-4.6, -2.4)], gown, o, 0.45)
	for s: float in [-1.0, 1.0]:
		Art.oval(ci, Vector2(s * 3.6, -1.5), Vector2(2.2, 1.0), Color("2a2226"))

static func _sleeve(ci: CanvasItem, pts: Array, cuff: Array, col: Color, trim: Color, o: Color) -> void:
	shape(ci, pts, col, o, 0.75)
	stroke(ci, cuff, trim, 1.2)

static func _arms_calm(ci: CanvasItem, c: Color, c_lit: Color, c_sh: Color, trim: Color, gown: Color, o: Color, skin: Color, up: Vector2, seated: bool, realm: int) -> void:
	for s: float in [-1.0, 1.0]:
		var col := c.lightened(0.08) if s < 0 else c.darkened(0.14)
		var reach := 1.4 if not seated else 0.4
		var f := func(x: float, y: float) -> Vector2: return Vector2(s * x, y) + up
		_sleeve(ci, [f.call(4, -31.6), f.call(6.8, -28.6), f.call(8.6, -21.8), f.call(9.4, -14.2), f.call(7.2, -11.2), f.call(4.6, -13.8), f.call(reach, -19), f.call(1.8, -21), f.call(4.2, -23.4)], [f.call(8.8, -13.0), f.call(7.0, -11.8), f.call(4.7, -14.4), f.call(reach + 0.2, -18.8)], col, trim, o)
		if realm >= 1:
			stroke(ci, [f.call(8.4, -13.8), f.call(6.8, -12.8), f.call(5.0, -15.0)], gown, 0.85)
		brush(ci, [f.call(5.8, -27), f.call(6.4, -21), f.call(6.8, -14.6)], c_sh, 0.95)
		brush(ci, [f.call(5.0, -24), f.call(4.8, -20), f.call(5.6, -15.4)], c_sh, 0.6)
		brush(ci, [f.call(5.8, -30), f.call(7.8, -24), f.call(8.8, -17)], c_lit if s < 0 else col.lightened(0.22), 0.7)
	if seated:
		Art.oval(ci, Vector2(0, -18.4) + up, Vector2(2.8, 1.35), skin.darkened(0.15))
		Art.oval(ci, Vector2(0, -18.7) + up, Vector2(2.3, 1.05), skin)
		stroke(ci, [Vector2(-1.4, -18.7) + up, Vector2(0, -19.5) + up, Vector2(1.4, -18.7) + up], skin.darkened(0.36), 0.45)
	else:
		Art.oval(ci, Vector2(0, -19.6) + up, Vector2(2.1, 1.5), skin.darkened(0.3))
		Art.oval(ci, Vector2(0, -19.7) + up, Vector2(1.8, 1.2), skin)

static func _arms_fight(ci: CanvasItem, c: Color, c_lit: Color, c_sh: Color, trim: Color, gown: Color, o: Color, skin: Color, el_col := Color("e8f1f2"), realm := 0) -> void:
	# Off-hand raised in graceful Daoist two-finger sword-seal (剑指) guard
	_sleeve(ci, [
		Vector2(-3.8, -31.6), Vector2(-8.0, -29.2), Vector2(-10.8, -23.0),
		Vector2(-9.6, -16.8), Vector2(-6.0, -17.6), Vector2(-6.4, -22.2),
		Vector2(-3.6, -25.4), Vector2(-4.4, -27.4)
	], [Vector2(-10.2, -22.6), Vector2(-9.2, -17.4), Vector2(-6.4, -18.0)], c.lightened(0.08), trim, o)
	if realm >= 1: stroke(ci, [Vector2(-9.6, -22.2), Vector2(-8.8, -18.2), Vector2(-6.6, -18.6)], gown, 0.8)
	stroke(ci, [Vector2(-7.6, -28.6), Vector2(-10.0, -22.8)], c_lit, 0.75)
	# Raised sword-seal fingers held cleanly beside left shoulder
	Art.oval(ci, Vector2(-3.4, -26.2), Vector2(1.45, 1.35), skin)
	ci.draw_line(Vector2(-3.0, -26.8), Vector2(-1.4, -29.8), skin, 1.15, true)
	# Crisp opaque beveled spirit sword gripped in right hand
	var blade_lit := el_col.lerp(Color("f8fdff"), 0.76)
	var blade_core := el_col.lerp(Color("3a546e"), 0.38)
	Art.poly(ci, [Vector2(12.2, -28.4), Vector2(14.2, -27.2), Vector2(26.4, -45.4), Vector2(28.2, -49.4), Vector2(24.6, -46.6)], blade_lit, o, 0.85)
	ci.draw_line(Vector2(13.4, -28.2), Vector2(26.0, -46.8), blade_core, 0.95, true)
	ci.draw_line(Vector2(14.0, -27.6), Vector2(26.6, -46.0), Color.WHITE, 0.55, true)
	ci.draw_line(Vector2(10.8, -29.6), Vector2(15.6, -26.4), o, 2.6, true)
	ci.draw_line(Vector2(11.0, -29.4), Vector2(15.4, -26.6), Look.GOLD, 1.55, true)
	ci.draw_line(Vector2(12.8, -28.0), Vector2(10.0, -24.0), Color("5b2520"), 1.6, true)
	brush(ci, [Vector2(10.0, -23.8), Vector2(8.4, -19.8), Vector2(9.8, -15.8)], Color("c83e32"), 1.25)
	# Sweeping sword-arm sleeve & gripping hand over hilt
	_sleeve(ci, [
		Vector2(3.8, -31.6), Vector2(8.0, -30.6), Vector2(12.2, -28.2),
		Vector2(11.8, -23.0), Vector2(12.2, -16.8), Vector2(8.0, -18.4), Vector2(4.2, -24.8)
	], [Vector2(12.2, -27.4), Vector2(11.6, -22.2), Vector2(11.6, -17.6)], c.darkened(0.10), trim, o)
	if realm >= 1: stroke(ci, [Vector2(11.4, -26.8), Vector2(10.8, -22.2), Vector2(10.8, -18.2)], gown, 0.8)
	brush(ci, [Vector2(6.4, -27.8), Vector2(8.8, -23.4), Vector2(10.4, -18.8)], c_sh, 0.9)
	Art.oval(ci, Vector2(12.0, -26.8), Vector2(1.55, 1.45), skin)

## Empty-hand martial combat stance for non-sword weapons (spear, halberd, staff, fan, flute, bow, zither).
static func _arms_fight_open(ci: CanvasItem, c: Color, c_lit: Color, c_sh: Color, trim: Color, gown: Color, o: Color, skin: Color, realm := 0) -> void:
	# Left off-hand raised in open Daoist palm-ward
	_sleeve(ci, [
		Vector2(-3.8, -31.6), Vector2(-8.2, -29.0), Vector2(-11.0, -22.6),
		Vector2(-9.6, -16.6), Vector2(-6.0, -17.6), Vector2(-6.4, -22.2),
		Vector2(-3.6, -25.4), Vector2(-4.4, -27.4)
	], [Vector2(-10.4, -22.2), Vector2(-9.2, -17.2), Vector2(-6.4, -18.0)], c.lightened(0.08), trim, o)
	if realm >= 1: stroke(ci, [Vector2(-9.6, -22.0), Vector2(-8.8, -18.0), Vector2(-6.6, -18.4)], gown, 0.8)
	stroke(ci, [Vector2(-7.8, -28.4), Vector2(-10.2, -22.6)], c_lit, 0.75)
	Art.oval(ci, Vector2(-3.4, -26.4), Vector2(1.5, 1.4), skin)
	# Right weapon-bearing arm extended cleanly with gripping fist (no baked sword)
	_sleeve(ci, [
		Vector2(3.8, -31.6), Vector2(8.2, -30.4), Vector2(12.0, -28.0),
		Vector2(11.6, -22.6), Vector2(11.8, -16.6), Vector2(7.8, -18.4), Vector2(4.2, -24.8)
	], [Vector2(11.8, -27.2), Vector2(11.2, -22.0), Vector2(11.4, -17.4)], c.darkened(0.10), trim, o)
	if realm >= 1: stroke(ci, [Vector2(11.2, -26.6), Vector2(10.6, -22.0), Vector2(10.6, -18.0)], gown, 0.8)
	brush(ci, [Vector2(6.4, -27.8), Vector2(8.8, -23.4), Vector2(10.2, -18.8)], c_sh, 0.9)
	Art.oval(ci, Vector2(11.8, -26.8), Vector2(1.6, 1.5), o)
	Art.oval(ci, Vector2(11.8, -26.8), Vector2(1.25, 1.15), skin)

## Struck recoil guard: left forearm braced across chest, right sleeve whipped backward.
static func _arms_hurt(ci: CanvasItem, c: Color, c_lit: Color, c_sh: Color, trim: Color, gown: Color, o: Color, skin: Color, up: Vector2, realm := 0) -> void:
	var m := func(p: Array) -> Array: return p.map(func(v: Vector2) -> Vector2: return v + up)
	# Right sleeve flung back by blow momentum
	_sleeve(ci, m.call([
		Vector2(3.8, -31.0), Vector2(8.4, -31.8), Vector2(13.0, -29.8),
		Vector2(14.2, -24.4), Vector2(10.6, -22.4), Vector2(7.2, -24.8), Vector2(4.2, -26.8)
	]), m.call([Vector2(13.4, -29.0), Vector2(13.8, -24.8), Vector2(10.8, -23.0)]), c.darkened(0.14), trim, o)
	Art.oval(ci, Vector2(13.2, -27.2) + up, Vector2(1.45, 1.35), skin)
	# Left forearm thrown defensively across chest
	_sleeve(ci, m.call([
		Vector2(-3.8, -31.0), Vector2(-7.8, -27.8), Vector2(-8.6, -21.2),
		Vector2(-2.2, -20.0), Vector2(3.2, -23.0), Vector2(1.8, -26.4), Vector2(-3.6, -26.2)
	]), m.call([Vector2(-7.8, -21.6), Vector2(-2.2, -20.6), Vector2(2.6, -23.2)]), c.lightened(0.06), trim, o)
	if realm >= 1: stroke(ci, m.call([Vector2(-7.2, -22.2), Vector2(-2.0, -21.2), Vector2(2.0, -23.6)]), gown, 0.8)
	brush(ci, m.call([Vector2(-6.2, -26.6), Vector2(-4.4, -22.6), Vector2(0.8, -23.4)]), c_sh, 0.85)
	stroke(ci, m.call([Vector2(-7.4, -27.2), Vector2(-7.8, -22.2)]), c_lit, 0.7)
	Art.oval(ci, Vector2(3.4, -24.6) + up, Vector2(1.5, 1.35), skin)

## Fallen defeated pose: cultivator collapsed low onto the ground with sprawled robes and eyes shut.
static func _body_down(ci: CanvasItem, d: Dictionary, t: Dictionary, c: Color, c_lit: Color, c_sh: Color, gown: Color, trim: Color, o: Color, realm: int, is_folk: bool) -> void:
	var hair: Color = t.hair
	var skin: Color = t.skin
	# Grounded soft shadow beneath fallen form
	Art.oval(ci, Vector2(0, 1.2), Vector2(20.0, 5.4), Color(0, 0, 0, 0.34))
	# Spilled dark hair cushion beneath head on left
	shape(ci, [Vector2(-18.5, -5.5), Vector2(-22.0, -2.5), Vector2(-20.2, 1.2), Vector2(-13.5, 1.6), Vector2(-11.0, -3.5)], hair, o, 0.65)
	# Sprawled lower robes & bent boots extending rightward along the ground
	shape(ci, [Vector2(10.5, -5.0), Vector2(19.0, -3.6), Vector2(20.4, -0.4), Vector2(16.0, 1.8), Vector2(8.5, 0.6)], Color("2a2226"), o, 0.55)
	shape(ci, [Vector2(-2.0, -8.2), Vector2(11.5, -7.2), Vector2(15.6, -2.4), Vector2(12.2, 1.8), Vector2(-3.2, 1.4)], gown, o, 0.6)
	shape(ci, [Vector2(-10.2, -9.8), Vector2(6.5, -9.2), Vector2(12.6, -4.6), Vector2(10.2, 0.8), Vector2(-9.5, 0.4), Vector2(-12.2, -4.8)], c, o, 0.8)
	shape(ci, [Vector2(-9.4, -9.2), Vector2(5.4, -8.6), Vector2(9.2, -5.4), Vector2(-8.6, -6.2)], c_lit)
	brush(ci, [Vector2(-8.0, -2.6), Vector2(1.5, -2.0), Vector2(9.6, -1.0)], c_sh, 1.5)
	stroke(ci, [Vector2(9.8, -6.6), Vector2(11.8, -3.6), Vector2(9.8, 0.4)], trim, 1.25)
	# Waist sash & thrown-out foreground arm
	ci.draw_line(Vector2(-1.2, -9.2), Vector2(-0.6, 0.4), trim, 2.2, true)
	_sleeve(ci, [
		Vector2(-7.8, -8.4), Vector2(-2.6, -5.6), Vector2(4.2, -3.8),
		Vector2(6.4, 0.2), Vector2(1.4, 1.8), Vector2(-5.4, -1.2), Vector2(-9.0, -4.4)
	], [Vector2(4.6, -3.4), Vector2(5.8, -0.2), Vector2(1.8, 1.2)], c.darkened(0.08), trim, o)
	Art.oval(ci, Vector2(6.8, -1.0), Vector2(1.5, 1.25), skin)
	# Resting head tilted on the ground with eyes shut
	Art.oval(ci, Vector2(-13.8, -5.6), Vector2(4.3, 3.6), o)
	Art.oval(ci, Vector2(-13.8, -5.6), Vector2(3.7, 3.0), skin)
	shape(ci, [Vector2(-17.8, -6.4), Vector2(-16.0, -9.2), Vector2(-11.8, -9.0), Vector2(-10.4, -6.4), Vector2(-13.2, -7.2), Vector2(-16.2, -6.8)], hair, o, 0.5)
	# Closed eyes & calm/grimacing mouth
	stroke(ci, [Vector2(-15.8, -5.6), Vector2(-14.6, -5.2), Vector2(-13.4, -5.7)], o, 0.55)
	stroke(ci, [Vector2(-12.8, -5.4), Vector2(-11.6, -5.0), Vector2(-10.8, -5.5)], o, 0.55)
	if not is_folk and realm >= 1:
		ci.draw_circle(Vector2(-16.8, -8.6), 1.3, Color("f5cc62") if realm >= 3 else Color("7fd4b8"))

static func _head(ci: CanvasItem, _d: Dictionary, t: Dictionary, c: Color, realm: int, up: Vector2, eyes_shut: bool) -> void:
	var o := Color("1a1416")
	var skin: Color = t.skin
	var hair: Color = t.hair
	var rib: Color = t.ribbon
	var style: int = t.style
	var m := func(p: Array) -> Array: return p.map(func(v: Vector2) -> Vector2: return v + up)
	Art.poly(ci, m.call([Vector2(-1.3, -34), Vector2(1.3, -34), Vector2(1.5, -31.6), Vector2(0, -30.6), Vector2(-1.5, -31.6)]), skin.darkened(0.22))
	for s: float in [-1.0, 1.0]: Art.oval(ci, Vector2(s * 3.9, -37) + up, Vector2(0.7, 1.1), skin.darkened(0.14))
	# Sculpted face with sunlit left cheek & cool shaded right jaw
	shape(ci, m.call([Vector2(-3.8, -39.4), Vector2(-3.5, -36), Vector2(-1.9, -33.6), Vector2(0, -32.6), Vector2(1.9, -33.6), Vector2(3.5, -36), Vector2(3.8, -39.4), Vector2(2.6, -42), Vector2(-2.6, -42)]), skin, o, 0.65)
	Art.oval(ci, Vector2(-1.8, -36.0) + up, Vector2(1.4, 1.6), skin.lightened(0.08))
	shape(ci, m.call([Vector2(3.7, -39), Vector2(3.4, -36), Vector2(1.8, -33.8), Vector2(0.4, -33), Vector2(2.0, -35.4), Vector2(2.6, -38)]), Color(skin.darkened(0.24), 0.56))
	for s: float in [-1.0, 1.0]:
		Art.oval(ci, Vector2(s * 2.2, -35.4) + up, Vector2(0.95, 0.52), Color(0.88, 0.38, 0.34, 0.28))
		if eyes_shut:
			stroke(ci, m.call([Vector2(s * 0.85, -37.0), Vector2(s * 1.75, -36.5), Vector2(s * 2.65, -37.1)]), o, 0.55)
		else:
			Art.oval(ci, Vector2(s * 1.75, -37.0) + up, Vector2(1.02, 0.78), Color("fbf7f0"))
			Art.oval(ci, Vector2(s * 1.72, -36.95) + up, Vector2(0.58, 0.74), Color("221518"))
			ci.draw_circle(Vector2(s * 1.72 - 0.24, -37.24) + up, 0.28, Color.WHITE, true, -1, true)
			stroke(ci, m.call([Vector2(s * 0.65, -37.4), Vector2(s * 1.75, -38.05), Vector2(s * 2.95, -37.55)]), o, 0.6)
		stroke(ci, m.call([Vector2(s * 0.8, -38.8), Vector2(s * 1.8, -39.25), Vector2(s * 2.9, -38.75)]), hair if hair.v < 0.6 else hair.darkened(0.4), 0.5)
	ci.draw_line(Vector2(0.2, -36.6) + up, Vector2(0.35, -35.4) + up, skin.darkened(0.32), 0.38, true)
	stroke(ci, m.call([Vector2(-0.85, -34.45), Vector2(0, -34.25), Vector2(0.85, -34.45)]), Color("b2463d"), 0.58)
	if t.beard:
		shape(ci, m.call([Vector2(-1.8, -34.2), Vector2(0, -33.6), Vector2(1.8, -34.2), Vector2(1.4, -29.0), Vector2(0, -26.4), Vector2(-1.4, -29.0)]), hair, o, 0.4)
		stroke(ci, m.call([Vector2(-1.6, -34.8), Vector2(0, -35.2), Vector2(1.6, -34.8)]), hair.darkened(0.15), 0.7)
		ci.draw_line(Vector2(-0.3, -32.6) + up, Vector2(-0.2, -28.0) + up, hair.lightened(0.28), 0.45, true)
	if t.mark == 0 and style != 0: ci.draw_circle(Vector2(0, -39.6) + up, 0.48, Color("cf3b30"), true, -1, true)
	var part: float = [0.0, 0.0, 1.9, 0.0, -0.9, -1.9][clampi(style, 0, 5)]
	var low: float = [-41.2, -41.8, -40.8, -40.2, -40.8, -41.2][clampi(style, 0, 5)]
	shape(ci, m.call([Vector2(-4.3, -36), Vector2(-4.7, -40), Vector2(-3.1, -43.6), Vector2(0, -44.8), Vector2(3.1, -43.6), Vector2(4.7, -40), Vector2(4.3, -36), Vector2(3.4, -39.6), Vector2(part, low), Vector2(-3.4, -39.6)]), hair, o, 0.55)
	# Side locks framing the face
	if style in [2, 3, 4, 5]:
		for s: float in [-1.0, 1.0]:
			brush(ci, m.call([Vector2(s * 4.0, -39), Vector2(s * 4.6, -33.5), Vector2(s * 4.0, -28.2), Vector2(s * 4.5, -24.5)]), hair, 1.35)
	# Glossy silky hair sheen crescent across crown
	stroke(ci, m.call([Vector2(-3.0, -41.6), Vector2(-1.2, -43.0), Vector2(1.4, -42.6), Vector2(2.8, -41.4)]), hair.lightened(0.36), 0.72)
	for x: float in [-2.4, -0.9, 0.9, 2.4]: stroke(ci, m.call([Vector2(x * 0.3, -44.4), Vector2(x, -43), Vector2(x * 1.25, -41.2)]), Color(hair.lightened(0.28), 0.75), 0.38)
	# Style-specific front ornaments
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
	var metal: Color = [c.lightened(0.25), Color("e2eae8"), Color("7fd4b8"), Color("f5cc62")][realm]
	if realm == 0:
		ci.draw_line(Vector2(-2.1, -45) + up, Vector2(2.1, -45) + up, metal, 1.1, true)
	else:
		ci.draw_line(Vector2(-4.6, -45.4) + up, Vector2(4.8, -46.4) + up, o, 1.25, true)
		ci.draw_line(Vector2(-4.6, -45.4) + up, Vector2(4.8, -46.4) + up, metal, 0.8, true)
		# Three-pronged sculpted xianxia crown (发冠) scaling in majesty with realm
		var crown_h := -48.8 - realm * 0.9
		Art.poly(ci, m.call([Vector2(-2.2, -44.3), Vector2(-2.5, -46.8), Vector2(-1.2, -47.8), Vector2(0, crown_h), Vector2(1.2, -47.8), Vector2(2.5, -46.8), Vector2(2.2, -44.3)]), metal, o, 0.55)
		ci.draw_line(Vector2(-1.6, -45.4) + up, Vector2(0, crown_h + 0.8) + up, Color("fffbe0"), 0.5, true)
		ci.draw_circle(Vector2(0, -46.0) + up, 0.72, c.lightened(0.25), true, -1, true)
		ci.draw_circle(Vector2(-0.2, -46.2) + up, 0.25, Color.WHITE, true, -1, true)


# --- attackers, facing right ---

static func _raider_boots(ci: CanvasItem, o: Color, boot_col: Color, sole_col: Color, back_x := -6.6, front_x := 6.6) -> void:
	# Dynamic 3/4 martial stance: rear foot braced back-left, lead foot lunging forward-right
	shape(ci, [Vector2(back_x - 2.0, -5.6), Vector2(back_x - 2.4, -0.4), Vector2(back_x + 0.8, 0.2), Vector2(back_x + 3.0, -0.4), Vector2(back_x + 1.8, -5.6)], boot_col.darkened(0.16), o, 0.55)
	ci.draw_line(Vector2(back_x - 2.2, 0.0), Vector2(back_x + 2.8, -0.1), sole_col.darkened(0.12), 0.7, true)
	shape(ci, [Vector2(front_x - 2.0, -5.2), Vector2(front_x - 1.8, 0.4), Vector2(front_x + 1.6, 1.0), Vector2(front_x + 3.8, 0.3), Vector2(front_x + 2.0, -5.0)], boot_col, o, 0.55)
	ci.draw_line(Vector2(front_x - 1.6, 0.7), Vector2(front_x + 3.5, 0.6), sole_col, 0.75, true)

static func _raider_head(ci: CanvasItem, o: Color, skin: Color, hair: Color, off := Vector2.ZERO, brow_tilt := 0.55, veil := Color.TRANSPARENT) -> void:
	var m := func(p: Array) -> Array: return p.map(func(v: Vector2) -> Vector2: return v + off)
	# Neck & ears angled slightly in 3/4 turn facing right
	Art.poly(ci, m.call([Vector2(-1.6, -34.2), Vector2(1.4, -34.2), Vector2(1.6, -31.2), Vector2(-0.1, -30.4), Vector2(-1.8, -31.4)]), skin.darkened(0.24))
	Art.oval(ci, Vector2(-3.8, -37.2) + off, Vector2(0.82, 1.18), skin.darkened(0.10))
	Art.oval(ci, Vector2(3.6, -37.2) + off, Vector2(0.58, 1.05), skin.darkened(0.22))
	# Sculpted 3/4 face with sunlit left cheek & cool shaded right jaw
	shape(ci, m.call([Vector2(-3.9, -39.6), Vector2(-3.5, -36.0), Vector2(-1.7, -33.6), Vector2(0.3, -32.6), Vector2(2.2, -33.6), Vector2(3.6, -36.0), Vector2(3.9, -39.6), Vector2(2.6, -42.2), Vector2(-2.7, -42.2)]), skin, o, 0.65)
	Art.oval(ci, Vector2(-1.5, -36.2) + off, Vector2(1.45, 1.65), skin.lightened(0.09))
	shape(ci, m.call([Vector2(3.7, -39.2), Vector2(3.4, -36.0), Vector2(2.0, -33.8), Vector2(0.6, -33.0), Vector2(2.2, -35.4), Vector2(2.7, -38.0)]), skin.darkened(0.18))
	# Fierce eyes shifted slightly right for 3/4 martial gaze
	for pair: Array in [[-1.3, 1.0], [2.1, 0.88]]:
		var ex: float = pair[0]
		var ew: float = pair[1]
		var sg: float = -1.0 if ex < 0.0 else 1.0
		Art.oval(ci, Vector2(ex, -37.1) + off, Vector2(ew, 0.72), Color("fbf7f0"))
		Art.oval(ci, Vector2(ex + 0.18, -37.05) + off, Vector2(0.52, 0.68), Color("1f1416"))
		ci.draw_circle(Vector2(ex - 0.05, -37.3) + off, 0.25, Color.WHITE, true, -1, true)
		stroke(ci, m.call([Vector2(ex - ew, -37.45), Vector2(ex, -38.05), Vector2(ex + ew, -37.5)]), o, 0.58)
		stroke(ci, m.call([Vector2(ex - ew * 0.9, -38.4 - sg * brow_tilt * 0.4), Vector2(ex, -39.15), Vector2(ex + ew * 0.95, -39.2 + sg * brow_tilt * 0.35)]), hair if hair.v < 0.55 else hair.darkened(0.45), 0.62)
	if veil.a > 0.0:
		shape(ci, m.call([Vector2(-4.0, -36.1), Vector2(0.3, -35.4), Vector2(3.9, -36.1), Vector2(3.3, -32.8), Vector2(0.3, -31.8), Vector2(-3.2, -32.8)]), veil, o, 0.6)
		stroke(ci, m.call([Vector2(-3.3, -35.1), Vector2(0.3, -34.6), Vector2(3.3, -35.1)]), veil.lightened(0.28), 0.6)
		stroke(ci, m.call([Vector2(-2.2, -33.6), Vector2(0.4, -33.2), Vector2(2.4, -33.6)]), veil.darkened(0.28), 0.5)
	else:
		ci.draw_line(Vector2(0.5, -36.6) + off, Vector2(0.8, -35.3) + off, skin.darkened(0.34), 0.38, true)
		stroke(ci, m.call([Vector2(-0.6, -34.3), Vector2(0.4, -34.55), Vector2(1.4, -34.3)]), Color("8f3a32"), 0.58)

static func enemy(ci: CanvasItem, kind: String) -> void:
	var o := Color("15110f")
	if kind.ends_with("_down"):
		_enemy_down(ci, kind.substr(0, kind.length() - 5), o)
		return
	if kind.ends_with("_hurt"):
		var base_k := kind.substr(0, kind.length() - 5)
		ci.draw_set_transform(Vector2(-2.4, 1.4), -0.14, Vector2(0.96, 1.04))
		enemy(ci, base_k)
		ci.draw_set_transform(Vector2.ZERO)
		return
	match kind:
		"blade":
			# Iron Lotus blade (Metal): 3/4 low cleaving lunge, bamboo wuxia hat, crimson veil, lamellar iron armor, flared Dadao
			var iron := Color("494f5c")
			var iron_hi := Color("949dad")
			var iron_sh := Color("282c36")
			var steel := Color("eaf2f6")
			var crim := Color("b02e24")
			var under := Color("242832")
			var skin := Color("e6c5a3")
			var off := Vector2(1.2, 1.0)
			# Whipping crimson battle-sash & dark iron cloak tail streaming left
			shape(ci, [Vector2(-4.0, -29.0), Vector2(-11.8, -21.0), Vector2(-17.8, -6.2), Vector2(-11.4, -4.4), Vector2(-6.4, -14.0), Vector2(-2.0, -21.0)], under.darkened(0.16), o, 0.7)
			brush(ci, [Vector2(-4.0, -20.0), Vector2(-11.8, -15.6), Vector2(-18.2, -9.2)], o, 3.0)
			brush(ci, [Vector2(-4.0, -20.0), Vector2(-11.8, -15.6), Vector2(-18.2, -9.2)], crim, 1.9)
			stroke(ci, [Vector2(-4.8, -20.0), Vector2(-11.8, -16.0), Vector2(-17.6, -9.8)], crim.lightened(0.28), 0.7)
			_raider_boots(ci, o, Color("262226"), Color("d6ceb8"), -7.0, 6.8)
			# Dark under-hakama + split lamellar iron tassets angled with lunge
			shape(ci, [Vector2(-4.4, -20.2), Vector2(-9.8, -3.4), Vector2(-0.5, -2.2), Vector2(10.2, -2.6), Vector2(5.4, -20.2)], under, o, 0.7)
			# Rear tasset (left, sunlit steel) & lead tasset (right, angled over bent front knee)
			shape(ci, [Vector2(-4.8, -20.4), Vector2(-0.4, -20.4), Vector2(-2.2, -5.0), Vector2(-6.8, -3.8), Vector2(-10.8, -5.8)], iron, o, 0.75)
			shape(ci, [Vector2(0.8, -20.4), Vector2(5.4, -20.4), Vector2(10.8, -4.8), Vector2(6.4, -3.2), Vector2(2.2, -4.8)], iron.darkened(0.14), o, 0.75)
			for k in 3:
				var yy := -16.2 + k * 4.0
				ci.draw_line(Vector2(-4.6 - k * 1.1, yy), Vector2(-1.4 - k * 0.4, yy + 0.6), iron_hi, 0.85, true)
				ci.draw_line(Vector2(1.8 + k * 0.3, yy), Vector2(5.8 + k * 1.2, yy + 0.8), iron_sh, 0.8, true)
			# Angled lamellar iron breastplate with warm steel rim & cool shadow
			shape(ci, [Vector2(-2.4, -31.6), Vector2(-5.8, -29.8), Vector2(-4.8, -20.0), Vector2(5.8, -20.0), Vector2(7.0, -29.4), Vector2(3.8, -31.6)], iron, o, 0.8)
			shape(ci, [Vector2(-4.6, -29.2), Vector2(0.4, -27.8), Vector2(5.2, -29.0), Vector2(4.6, -22.2), Vector2(-3.8, -22.2)], iron.lightened(0.14), o, 0.55)
			stroke(ci, [Vector2(-4.8, -29.6), Vector2(-3.8, -22.6)], steel, 0.8)
			for yy: float in [-27.0, -24.6]: ci.draw_line(Vector2(-3.6, yy), Vector2(4.6, yy), iron_sh, 0.75, true)
			# Crimson waist sash + forged silver clasp
			shape(ci, [Vector2(-5.2, -21.8), Vector2(5.8, -21.8), Vector2(6.2, -18.8), Vector2(-5.6, -18.8)], crim, o, 0.6)
			Art.poly(ci, [Vector2(-0.8, -21.5), Vector2(2.2, -21.5), Vector2(2.2, -19.2), Vector2(-0.8, -19.2)], iron_hi, o, 0.45)
			# Left martial guard arm drawn back with iron vambrace
			_sleeve(ci, [Vector2(-4.6, -29.6), Vector2(-9.6, -26.8), Vector2(-12.4, -20.2), Vector2(-9.6, -15.8), Vector2(-6.6, -17.6), Vector2(-6.8, -23.0)], [Vector2(-11.8, -20.0), Vector2(-9.4, -16.4)], under.lightened(0.10), iron_hi, o)
			Art.oval(ci, Vector2(-8.0, -16.6), Vector2(1.5, 1.45), skin)
			# Broad-backed Iron Lotus Dadao sabre (鬼头大刀) held in powerful diagonal slash
			Art.poly(ci, [Vector2(11.6, -22.8), Vector2(14.0, -21.0), Vector2(27.2, -41.4), Vector2(23.0, -45.2), Vector2(18.8, -38.8)], steel, o, 0.9)
			Art.poly(ci, [Vector2(11.6, -22.8), Vector2(12.6, -22.0), Vector2(23.0, -42.4), Vector2(18.8, -38.8)], iron_hi)
			ci.draw_line(Vector2(13.8, -21.4), Vector2(26.4, -41.0), Color.WHITE, 1.0, true)
			# Classic Dadao spine rings (刀背环)
			for rp: Vector2 in [Vector2(17.4, -36.2), Vector2(19.6, -39.6)]:
				ci.draw_arc(rp, 1.0, 0, TAU, 8, Look.GOLD, 0.75, true)
			ci.draw_line(Vector2(9.8, -24.2), Vector2(15.4, -20.2), o, 2.7, true)
			ci.draw_line(Vector2(10.0, -24.0), Vector2(15.2, -20.4), Look.GOLD, 1.6, true)
			ci.draw_line(Vector2(12.2, -22.0), Vector2(8.6, -16.8), Color("5d221c"), 2.0, true)
			ci.draw_arc(Vector2(8.0, -16.0), 1.45, 0, TAU, 10, Look.GOLD, 1.0, true)
			brush(ci, [Vector2(7.6, -14.8), Vector2(5.6, -10.8), Vector2(7.0, -7.2)], crim, 1.45)
			# Right sword-arm + gripping hand + sculpted forged pauldrons with gold rivets
			_sleeve(ci, [Vector2(5.2, -29.6), Vector2(9.6, -27.8), Vector2(12.4, -23.6), Vector2(11.4, -18.8), Vector2(8.0, -19.8), Vector2(5.6, -24.2)], [Vector2(12.2, -22.8), Vector2(11.0, -19.2)], under.lightened(0.06), iron_hi, o)
			Art.oval(ci, Vector2(11.2, -20.6), Vector2(1.65, 1.5), skin)
			for s: float in [-1.0, 1.0]:
				var px := 0.8 + s * 3.2
				shape(ci, [Vector2(px, -31.2), Vector2(px + s * 6.0, -29.6), Vector2(px + s * 6.6, -25.0), Vector2(px + s * 1.4, -26.2)], iron_hi if s < 0 else iron.lightened(0.10), o, 0.75)
				ci.draw_line(Vector2(px + s * 0.8, -30.2), Vector2(px + s * 5.4, -28.8), steel, 0.8, true)
				ci.draw_circle(Vector2(px + s * 3.6, -27.4), 0.55, Look.GOLD, true, -1, true)
			# Head leaning slightly forward with crimson veil + tilted conical woven bamboo hat (斗笠)
			_raider_head(ci, o, skin, Color("201b1d"), off, 0.9, crim)
			Art.oval(ci, Vector2(0.4, -40.2) + off, Vector2(11.6, 2.6), Color("282018"))
			var hat := Color("846b40")
			shape(ci, [Vector2(-12.8, -40.6) + off, Vector2(-6.0, -45.4) + off, Vector2(0.4, -49.4) + off, Vector2(6.8, -45.0) + off, Vector2(13.2, -39.8) + off, Vector2(0.4, -42.2) + off], hat, o, 0.85)
			shape(ci, [Vector2(-12.2, -40.8) + off, Vector2(-5.8, -45.2) + off, Vector2(0.4, -49.0) + off, Vector2(0.4, -42.2) + off], hat.lightened(0.20))
			for rx: float in [-7.8, -3.6, 0.4, 4.2, 8.2]:
				ci.draw_line(Vector2(0.4, -48.8) + off, Vector2(rx, -41.2) + off, hat.darkened(0.36), 0.65, true)
			ci.draw_circle(Vector2(0.4, -49.6) + off, 1.15, Look.GOLD, true, -1, true)
			return

		"reed_sword":
			# Reed Court sword (Water): poised 3/4 Jiangnan scholar-swordsman with wave-hem silk overcoat & azure Jian
			var ivory := Color("e8f0f6")
			var ivory_sh := Color("b4c8d8")
			var mist := Color("3672a6")
			var azure := Color("78c8f0")
			var hair := Color("1f2128")
			var skin := Color("f0d5be")
			var off := Vector2(0.8, 0.2)
			# Billowing windward cerulean hair-streamer & silk waist ribbon
			brush(ci, [Vector2(-1.6, -42.0) + off, Vector2(-10.8, -38.0), Vector2(-17.4, -31.0)], o, 2.5)
			brush(ci, [Vector2(-1.6, -42.0) + off, Vector2(-10.8, -38.0), Vector2(-17.4, -31.0)], azure, 1.55)
			stroke(ci, [Vector2(-2.2, -42.2) + off, Vector2(-10.6, -38.4), Vector2(-16.8, -31.6)], Color("dff8ff"), 0.6)
			brush(ci, [Vector2(-2.6, -21.0), Vector2(-10.8, -15.2), Vector2(-16.4, -7.8)], o, 2.6)
			brush(ci, [Vector2(-2.6, -21.0), Vector2(-10.8, -15.2), Vector2(-16.4, -7.8)], mist, 1.7)
			_raider_boots(ci, o, Color("25303c"), Color("edf2f6"), -6.0, 6.2)
			# Flowing white silk robe & sweeping 3/4 cerulean wave-bordered overskirt
			shape(ci, [Vector2(-3.4, -20.8), Vector2(-8.8, -3.0), Vector2(0.4, -1.6), Vector2(8.8, -2.6), Vector2(4.4, -20.8)], ivory, o, 0.65)
			shape(ci, [Vector2(-4.4, -20.8), Vector2(0.2, -20.8), Vector2(-1.6, -2.4), Vector2(-7.8, -2.2), Vector2(-11.4, -4.0)], ivory.lightened(0.06), o, 0.75)
			shape(ci, [Vector2(0.8, -20.8), Vector2(4.8, -20.8), Vector2(11.0, -3.4), Vector2(7.8, -1.6), Vector2(2.6, -2.0)], ivory_sh.lerp(ivory, 0.55), o, 0.75)
			stroke(ci, [Vector2(-10.6, -4.6), Vector2(-6.6, -3.2), Vector2(-2.4, -3.0)], mist, 1.45)
			stroke(ci, [Vector2(3.0, -2.6), Vector2(6.8, -3.2), Vector2(10.2, -4.2)], mist, 1.45)
			brush(ci, [Vector2(-3.6, -18.8), Vector2(-6.2, -11.0), Vector2(-8.6, -4.6)], ivory_sh, 0.9)
			# Scholar's crossover collar torso + Jiangnan cerulean cloud-collar (鹤氅青边)
			shape(ci, [Vector2(-2.2, -32.2), Vector2(-5.2, -30.6), Vector2(-4.2, -20.8), Vector2(4.8, -20.8), Vector2(5.8, -30.6), Vector2(3.2, -32.2)], ivory, o, 0.75)
			Art.poly(ci, [Vector2(-2.0, -32.2), Vector2(3.0, -32.2), Vector2(0.6, -24.2)], azure.lerp(ivory, 0.45))
			ci.draw_line(Vector2(3.0, -32.0), Vector2(-0.4, -24.4), mist, 1.35, true)
			ci.draw_line(Vector2(-2.0, -32.0), Vector2(2.8, -21.8), mist, 1.6, true)
			shape(ci, [Vector2(-4.6, -22.6), Vector2(5.2, -22.6), Vector2(5.5, -19.6), Vector2(-4.9, -19.6)], mist, o, 0.55)
			ci.draw_line(Vector2(-4.2, -21.6), Vector2(4.8, -21.6), azure, 0.9, true)
			# Left sleeve raised in poised Daoist sword-seal (剑指)
			_sleeve(ci, [Vector2(-3.8, -31.2), Vector2(-8.4, -28.4), Vector2(-11.2, -21.0), Vector2(-9.4, -14.4), Vector2(-5.6, -15.8), Vector2(-5.8, -21.6), Vector2(-1.6, -25.2)], [Vector2(-10.6, -20.6), Vector2(-9.0, -15.0), Vector2(-6.0, -16.2)], ivory, mist, o)
			stroke(ci, [Vector2(-8.0, -27.8), Vector2(-10.4, -21.0)], Color.WHITE, 0.75)
			Art.oval(ci, Vector2(-1.2, -26.0), Vector2(1.4, 1.3), skin)
			ci.draw_line(Vector2(-0.8, -26.6), Vector2(1.4, -29.4), skin, 1.15, true)
			# Single slender Azure Water-Pattern Jian (秋水长剑) extended forward-up
			Art.poly(ci, [Vector2(12.2, -27.0), Vector2(14.0, -25.8), Vector2(26.8, -45.4), Vector2(28.6, -49.4), Vector2(25.0, -46.6)], Color("e4f8ff"), o, 0.85)
			ci.draw_line(Vector2(13.2, -26.6), Vector2(26.2, -46.6), mist, 0.95, true)
			ci.draw_line(Vector2(13.8, -26.2), Vector2(27.0, -46.0), Color.WHITE, 0.6, true)
			ci.draw_line(Vector2(10.6, -28.2), Vector2(15.6, -24.8), o, 2.5, true)
			ci.draw_line(Vector2(10.8, -28.0), Vector2(15.4, -25.0), Color("d8eaf2"), 1.5, true)
			ci.draw_line(Vector2(12.8, -26.6), Vector2(10.0, -22.4), Color("264c6c"), 1.6, true)
			brush(ci, [Vector2(10.0, -22.2), Vector2(8.2, -18.0), Vector2(10.0, -13.6)], azure, 1.35)
			# Right flowing azure-lined sleeve & gripping hand
			_sleeve(ci, [Vector2(4.6, -31.2), Vector2(9.0, -30.0), Vector2(12.8, -27.4), Vector2(12.4, -21.4), Vector2(13.2, -14.8), Vector2(8.4, -17.2), Vector2(5.0, -24.2)], [Vector2(12.8, -26.4), Vector2(12.2, -20.6), Vector2(12.6, -15.6)], ivory_sh.lerp(ivory, 0.65), mist, o)
			brush(ci, [Vector2(7.0, -27.2), Vector2(9.4, -22.0), Vector2(11.0, -16.8)], ivory_sh, 0.95)
			Art.oval(ci, Vector2(12.2, -25.8), Vector2(1.55, 1.45), skin)
			# Scholar head + glossy hair + silver crescent topknot
			_raider_head(ci, o, skin, hair, off, 0.45)
			shape(ci, [Vector2(-4.3, -36.2) + off, Vector2(-4.7, -40.2) + off, Vector2(-3.1, -43.8) + off, Vector2(0, -45.0) + off, Vector2(3.1, -43.8) + off, Vector2(4.7, -40.2) + off, Vector2(4.2, -36.2) + off, Vector2(3.4, -39.8) + off, Vector2(0.4, -41.4) + off, Vector2(-3.4, -39.8) + off], hair, o, 0.55)
			stroke(ci, [Vector2(-3.0, -41.8) + off, Vector2(-0.6, -43.2) + off, Vector2(2.2, -42.2) + off], hair.lightened(0.36), 0.75)
			for s: float in [-1.0, 1.0]: brush(ci, [Vector2(s * 4.0, -39.2) + off, Vector2(s * 4.5, -33.6) + off, Vector2(s * 4.0, -28.8) + off], hair, 1.2)
			_topknot(ci, hair, azure, 1, off)
			return

		"cinder_adept":
			# Cinder Hall adept (Fire): aggressive 3/4 lunging pyromancer, crimson-gold flame surcoat, roaring palm flame & serrated flame sabre
			var coal := Color("2e2022")
			var coal_hi := Color("4e3a3c")
			var crim := Color("bf3422")
			var crim_hi := Color("eb5a34")
			var gold := Color("ebc056")
			var hair := Color("281814")
			var skin := Color("e8c4a0")
			var off := Vector2(1.6, 0.8)
			# Swept hair & fluttering crimson-gold headband tails whipping left
			brush(ci, [Vector2(-3.2, -40.6) + off, Vector2(-11.2, -38.0), Vector2(-17.4, -31.8)], o, 2.8)
			brush(ci, [Vector2(-3.2, -40.6) + off, Vector2(-11.2, -38.0), Vector2(-17.4, -31.8)], crim, 1.75)
			brush(ci, [Vector2(-2.6, -40.0) + off, Vector2(-8.8, -35.4), Vector2(-13.4, -28.2)], gold, 1.25)
			_raider_boots(ci, o, Color("241818"), Color("d8b87c"), -7.0, 7.0)
			# Charcoal combat robe sweeping back + jagged crimson-gold front flame tabard
			shape(ci, [Vector2(-4.0, -20.6), Vector2(-11.4, -3.2), Vector2(-0.4, -1.8), Vector2(10.6, -2.6), Vector2(5.2, -20.6)], coal, o, 0.8)
			stroke(ci, [Vector2(-4.2, -19.2), Vector2(-10.2, -4.4)], coal_hi, 0.9)
			shape(ci, [Vector2(-3.2, -20.6), Vector2(4.4, -20.6), Vector2(6.4, -8.8), Vector2(1.0, -3.2), Vector2(-4.6, -8.8)], crim, o, 0.65)
			stroke(ci, [Vector2(-3.8, -9.8), Vector2(1.0, -4.4), Vector2(5.6, -9.8)], gold, 1.25)
			# Leaning upper torso + notched crimson-lacquer flame surcoat
			shape(ci, [Vector2(-2.0, -31.8), Vector2(-5.4, -30.2), Vector2(-4.4, -20.4), Vector2(5.4, -20.4), Vector2(6.6, -29.8), Vector2(3.6, -31.8)], coal, o, 0.75)
			shape(ci, [Vector2(-4.2, -31.4), Vector2(0.8, -23.6), Vector2(5.4, -31.4), Vector2(7.6, -26.6), Vector2(5.4, -20.4), Vector2(-4.2, -20.4), Vector2(-6.4, -26.6)], crim, o, 0.65)
			shape(ci, [Vector2(-4.0, -30.6), Vector2(-5.6, -26.4), Vector2(-3.6, -21.2), Vector2(-1.4, -21.2)], crim_hi)
			ci.draw_line(Vector2(-3.8, -30.8), Vector2(0.8, -23.8), gold, 1.25, true)
			ci.draw_line(Vector2(5.0, -30.8), Vector2(0.8, -23.8), gold, 1.25, true)
			shape(ci, [Vector2(-4.8, -22.2), Vector2(5.8, -22.2), Vector2(6.0, -19.2), Vector2(-5.0, -19.2)], gold, o, 0.6)
			ci.draw_circle(Vector2(0.6, -20.7), 1.4, crim, true, -1, true)
			# Left arm thrust back channeling crisp opaque multi-layered roaring palm flame
			_sleeve(ci, [Vector2(-4.2, -30.2), Vector2(-9.2, -27.2), Vector2(-12.2, -20.6), Vector2(-9.8, -16.2), Vector2(-6.8, -17.8), Vector2(-6.4, -23.4)], [Vector2(-11.6, -20.6), Vector2(-9.4, -16.8)], coal_hi, gold, o)
			Art.oval(ci, Vector2(-8.8, -16.6), Vector2(1.45, 1.4), skin)
			Art.poly(ci, [Vector2(-10.2, -16.8), Vector2(-14.6, -19.6), Vector2(-12.6, -26.2), Vector2(-10.4, -22.4), Vector2(-9.4, -25.4), Vector2(-8.4, -18.0)], Color("df3b1c"), o, 0.7)
			Art.poly(ci, [Vector2(-10.4, -17.4), Vector2(-13.2, -19.8), Vector2(-12.0, -23.8), Vector2(-9.8, -20.0)], Color("ff8c26"))
			Art.poly(ci, [Vector2(-10.4, -17.8), Vector2(-11.8, -19.6), Vector2(-11.2, -21.8), Vector2(-9.8, -19.2)], Color("fff4a8"))
			# Opaque Flame-Forged Serrated Sabre (赤炎锯刀) gripped in forward right hand
			Art.poly(ci, [Vector2(11.6, -24.0), Vector2(14.0, -22.4), Vector2(26.8, -43.0), Vector2(22.6, -46.0), Vector2(21.2, -40.8), Vector2(18.0, -40.0), Vector2(17.6, -34.8), Vector2(14.8, -33.2)], Color("d9341c"), o, 0.9)
			Art.poly(ci, [Vector2(12.4, -23.6), Vector2(14.0, -22.6), Vector2(26.0, -42.8), Vector2(22.8, -42.4), Vector2(17.6, -32.6)], Color("ff8c2c"))
			ci.draw_line(Vector2(13.6, -23.0), Vector2(25.8, -42.6), Color("fff6b4"), 1.3, true)
			ci.draw_line(Vector2(10.0, -25.2), Vector2(15.4, -21.4), o, 2.7, true)
			ci.draw_line(Vector2(10.2, -25.0), Vector2(15.2, -21.6), gold, 1.6, true)
			ci.draw_line(Vector2(12.4, -23.0), Vector2(9.2, -18.2), Color("4e1b18"), 1.9, true)
			# Right arm + bronze bracer + gripping hand over hilt
			_sleeve(ci, [Vector2(5.2, -30.0), Vector2(9.6, -28.4), Vector2(12.6, -24.4), Vector2(11.8, -19.4), Vector2(8.4, -20.6), Vector2(5.6, -24.6)], [Vector2(12.4, -23.8), Vector2(11.4, -20.0)], coal.lightened(0.08), gold, o)
			Art.oval(ci, Vector2(11.6, -21.8), Vector2(1.6, 1.5), skin)
			# Fierce head + wild swept dark hair + crimson-gold headband
			_raider_head(ci, o, skin, hair, off, 0.95)
			shape(ci, [Vector2(-4.4, -36.4) + off, Vector2(-5.4, -41.2) + off, Vector2(-3.2, -44.8) + off, Vector2(0.2, -46.2) + off, Vector2(3.6, -44.4) + off, Vector2(5.2, -40.6) + off, Vector2(4.4, -36.4) + off, Vector2(3.4, -39.8) + off, Vector2(0.4, -41.0) + off, Vector2(-3.4, -39.8) + off], hair, o, 0.6)
			stroke(ci, [Vector2(-3.4, -42.4) + off, Vector2(-0.6, -44.2) + off, Vector2(2.4, -43.0) + off], hair.lightened(0.32), 0.7)
			ci.draw_line(Vector2(-4.6, -40.4) + off, Vector2(4.6, -40.4) + off, o, 2.2, true)
			ci.draw_line(Vector2(-4.5, -40.4) + off, Vector2(4.5, -40.4) + off, crim, 1.45, true)
			ci.draw_circle(Vector2(0.4, -40.4) + off, 1.0, gold, true, -1, true)
			return

		"moss_monk":
			# Mossback monk (Earth): grounded 3/4 mountain horse-stance, ochre robe, patchwork moss kasaya, beads, Khakkhara staff
			var ochre := Color("c49040")
			var ochre_hi := Color("e2b45c")
			var ochre_sh := Color("825c24")
			var moss := Color("486c3a")
			var moss_hi := Color("6e9454")
			var wood := Color("6e4828")
			var bead := Color("4e2b18")
			var skin := Color("dfb68c")
			var gold := Color("ecc258")
			var off := Vector2(1.0, 1.6)
			_raider_boots(ci, o, Color("3c3328"), Color("dcd2bc"), -7.2, 7.0)
			# Wide grounded ochre monastic skirts in low horse-stance
			shape(ci, [Vector2(-4.6, -19.8), Vector2(-11.2, -3.2), Vector2(0.2, -1.6), Vector2(10.8, -2.8), Vector2(5.4, -19.8)], ochre, o, 0.8)
			shape(ci, [Vector2(-4.2, -19.0), Vector2(-9.6, -4.0), Vector2(-5.4, -3.0), Vector2(-2.2, -18.8)], ochre_hi)
			for x: float in [-4.0, 0.8, 5.2]:
				brush(ci, [Vector2(x * 0.5, -18.2), Vector2(x * 0.9, -10.6), Vector2(x * 1.25, -3.4)], ochre_sh, 1.05)
			# Massive broad-shouldered torso + patchwork moss-green draped kasaya (袈裟)
			shape(ci, [Vector2(-2.6, -31.0), Vector2(-6.4, -29.2), Vector2(-5.4, -19.6), Vector2(5.8, -19.6), Vector2(7.0, -29.0), Vector2(3.6, -31.0)], ochre, o, 0.8)
			shape(ci, [Vector2(-5.4, -30.4), Vector2(2.8, -30.4), Vector2(7.2, -16.4), Vector2(-5.6, -10.2), Vector2(-7.8, -20.6)], moss, o, 0.75)
			stroke(ci, [Vector2(-5.0, -11.8), Vector2(6.2, -17.2)], moss_hi, 1.2)
			stroke(ci, [Vector2(-4.4, -28.0), Vector2(-1.6, -15.6)], moss.darkened(0.32), 0.75)
			# Braided hempen monk belt
			shape(ci, [Vector2(-5.4, -21.2), Vector2(5.8, -21.2), Vector2(6.2, -18.4), Vector2(-5.8, -18.4)], Color("5a442c"), o, 0.55)
			# Polished mahogany prayer beads (念珠) loop
			for i in 9:
				var a := PI * (0.10 + i * 0.10)
				var bp := Vector2(0.8 + cos(a) * 4.4, -28.8 + sin(a) * 4.8)
				ci.draw_circle(bp, 1.2, o)
				ci.draw_circle(bp, 0.88, bead.lightened(0.20 if i % 2 == 0 else 0.0))
			# Imposing iron-shod golden-ringed Khakkhara monk staff (降魔锡杖) angled dynamically
			var s_bot := Vector2(8.2, 0.8)
			var s_top := Vector2(16.6, -44.6)
			ci.draw_line(s_bot, s_top, o, 3.9, true)
			ci.draw_line(s_bot, s_top, wood, 2.3, true)
			ci.draw_line(s_bot.lerp(s_top, 0.05), s_bot.lerp(s_top, 0.96), wood.lightened(0.26), 0.65, true)
			ci.draw_line(s_bot.lerp(s_top, 0.09), s_bot, Color("848c94"), 2.5, true)
			# Ornate golden Khakkhara finial hoop + rattle rings + crimson tassel
			var fin := s_top + Vector2(0.6, -3.2)
			ci.draw_arc(fin, 3.8, 0, TAU, 16, o, 2.3, true)
			ci.draw_arc(fin, 3.8, 0, TAU, 16, gold, 1.35, true)
			ci.draw_line(fin + Vector2(0, -3.6), fin + Vector2(0, 3.6), gold, 1.15, true)
			for rs: float in [-1.0, 1.0]:
				ci.draw_arc(fin + Vector2(rs * 4.0, 1.2), 1.4, 0, TAU, 10, gold.lightened(0.24), 0.95, true)
			brush(ci, [s_top + Vector2(-0.6, 1.0), s_top + Vector2(-4.4, 5.4), s_top + Vector2(-3.2, 9.8)], Color("bc3426"), 1.5)
			# Left muscular arm (warm sunlit ochre sleeve + cloth wrist wrap) crossing kasaya to grip lower shaft
			_sleeve(ci, [Vector2(-4.8, -29.0), Vector2(-8.8, -25.0), Vector2(-6.2, -18.2), Vector2(4.0, -17.0), Vector2(11.4, -16.8), Vector2(11.2, -20.2), Vector2(2.8, -21.0), Vector2(-4.2, -23.4)], [Vector2(8.8, -20.0), Vector2(8.8, -17.0)], ochre_hi.lerp(ochre, 0.45), Color("eee4cc"), o)
			Art.oval(ci, Vector2(11.6, -18.4), Vector2(1.8, 1.6), skin)
			# Right muscular arm raised to brace upper shaft
			_sleeve(ci, [Vector2(5.2, -29.0), Vector2(9.6, -28.8), Vector2(14.0, -27.8), Vector2(13.4, -23.8), Vector2(8.2, -24.2), Vector2(5.4, -25.0)], [Vector2(12.2, -27.8), Vector2(12.0, -24.0)], ochre.darkened(0.06), Color("eee4cc"), o)
			Art.oval(ci, Vector2(13.8, -26.0), Vector2(1.8, 1.6), skin)
			# Clean-shaven monastic head with sunlit scalp & incense dots
			_raider_head(ci, o, skin, Color("3c2a1e"), off, 0.55)
			shape(ci, [Vector2(-3.9, -39.6) + off, Vector2(-3.4, -42.8) + off, Vector2(0.1, -44.6) + off, Vector2(3.5, -42.8) + off, Vector2(3.9, -39.6) + off, Vector2(2.6, -41.4) + off, Vector2(-2.6, -41.4) + off], skin.lightened(0.08), o, 0.55)
			Art.oval(ci, Vector2(-1.2, -42.4) + off, Vector2(1.4, 0.9), skin.lightened(0.20))
			for dx: float in [-0.9, 0.3, 1.5]:
				ci.draw_circle(Vector2(dx, -40.8) + off, 0.34, Color("6c4428"), true, -1, true)
			return

		"kite_duelist":
			# Kite Pavilion duelist (Wood): agile 3/4 fencing lunge, malachite swallows-tail vest, billowing ribbons & willow-leaf jade Jian
			var cream := Color("f2ebd8")
			var cream_sh := Color("c6beaa")
			var jade := Color("3b8658")
			var jade_hi := Color("7ee09c")
			var jade_sh := Color("225236")
			var gold := Color("ebc258")
			var hair := Color("201c22")
			var skin := Color("f2d5bc")
			var off := Vector2(1.4, 0.6)
			# High windswept martial ponytail + twin fluttering gold & jade silk ribbons whipping far left
			shape(ci, [Vector2(-1.4, -44.0) + off, Vector2(-8.6, -41.2) + off, Vector2(-15.0, -32.4), Vector2(-11.8, -26.8), Vector2(-6.8, -34.0), Vector2(-2.2, -39.4) + off], hair, o, 0.65)
			stroke(ci, [Vector2(-2.8, -42.4) + off, Vector2(-8.6, -39.8) + off, Vector2(-12.6, -33.6)], hair.lightened(0.32), 0.7)
			brush(ci, [Vector2(-2.6, -42.0) + off, Vector2(-11.6, -38.4), Vector2(-18.6, -31.2)], o, 2.6)
			brush(ci, [Vector2(-2.6, -42.0) + off, Vector2(-11.6, -38.4), Vector2(-18.6, -31.2)], gold, 1.55)
			stroke(ci, [Vector2(-3.2, -42.2) + off, Vector2(-11.4, -38.8), Vector2(-18.0, -31.8)], Color("fff9d4"), 0.6)
			brush(ci, [Vector2(-3.2, -20.8), Vector2(-12.0, -15.4), Vector2(-18.8, -9.2)], o, 2.8)
			brush(ci, [Vector2(-3.2, -20.8), Vector2(-12.0, -15.4), Vector2(-18.8, -9.2)], jade_hi, 1.8)
			stroke(ci, [Vector2(-3.8, -21.0), Vector2(-11.8, -15.8), Vector2(-18.2, -9.8)], Color("d8ffe2"), 0.65)
			_raider_boots(ci, o, Color("293a30"), Color("efe8d6"), -6.4, 6.8)
			# Flared cream silk pleated skirt swept backward + jade swallows-tail overskirt panels
			shape(ci, [Vector2(-3.4, -20.6), Vector2(-10.2, -3.4), Vector2(0.2, -1.8), Vector2(9.4, -2.6), Vector2(4.4, -20.6)], cream, o, 0.7)
			brush(ci, [Vector2(-2.0, -18.8), Vector2(-5.4, -10.8), Vector2(-7.8, -4.0)], cream_sh, 0.9)
			shape(ci, [Vector2(-3.8, -20.6), Vector2(0.2, -20.6), Vector2(-2.0, -5.8), Vector2(-7.2, -8.2)], jade, o, 0.65)
			shape(ci, [Vector2(1.0, -20.6), Vector2(4.8, -20.6), Vector2(8.0, -7.4), Vector2(3.4, -5.2)], jade_sh.lerp(jade, 0.65), o, 0.65)
			stroke(ci, [Vector2(-6.8, -8.6), Vector2(-2.2, -6.4)], gold, 1.1)
			stroke(ci, [Vector2(3.6, -5.8), Vector2(7.6, -7.8)], gold, 1.1)
			# Agile leaning malachite martial vest over cream tunic
			shape(ci, [Vector2(-1.8, -31.8), Vector2(-4.6, -30.2), Vector2(-3.6, -20.6), Vector2(4.6, -20.6), Vector2(5.8, -30.0), Vector2(3.2, -31.8)], jade, o, 0.75)
			shape(ci, [Vector2(-4.0, -29.6), Vector2(-3.0, -21.0), Vector2(-0.8, -21.0), Vector2(-1.2, -30.8)], jade_hi.lerp(jade, 0.55))
			Art.poly(ci, [Vector2(-1.6, -31.8), Vector2(3.0, -31.8), Vector2(0.8, -24.8)], cream)
			ci.draw_line(Vector2(-1.8, -31.6), Vector2(2.6, -21.8), gold, 1.3, true)
			ci.draw_line(Vector2(3.0, -31.6), Vector2(-0.2, -24.6), gold, 1.15, true)
			shape(ci, [Vector2(-4.2, -22.2), Vector2(5.0, -22.2), Vector2(5.2, -19.4), Vector2(-4.4, -19.4)], gold, o, 0.55)
			ci.draw_circle(Vector2(0.6, -20.8), 1.25, jade_hi, true, -1, true)
			# Agile left balancing arm swept cleanly back
			_sleeve(ci, [Vector2(-3.6, -30.6), Vector2(-8.6, -27.8), Vector2(-12.2, -21.8), Vector2(-10.4, -18.6), Vector2(-7.0, -21.2), Vector2(-4.0, -25.0)], [Vector2(-11.8, -21.8), Vector2(-10.2, -19.0)], cream, jade, o)
			Art.oval(ci, Vector2(-11.6, -19.8), Vector2(1.4, 1.3), skin)
			# Single slender Willow-Leaf Jade Jian (青锋柳叶剑) thrust briskly up-right
			Art.poly(ci, [Vector2(12.2, -26.8), Vector2(14.0, -25.6), Vector2(27.2, -46.2), Vector2(29.0, -50.0), Vector2(25.4, -47.2)], Color("d8fce0"), o, 0.85)
			ci.draw_line(Vector2(13.2, -26.4), Vector2(26.6, -47.2), jade, 0.95, true)
			ci.draw_line(Vector2(13.8, -26.0), Vector2(27.4, -46.6), Color.WHITE, 0.6, true)
			ci.draw_line(Vector2(10.6, -28.0), Vector2(15.6, -24.6), o, 2.5, true)
			ci.draw_line(Vector2(10.8, -27.8), Vector2(15.4, -24.8), gold, 1.55, true)
			ci.draw_line(Vector2(12.8, -26.4), Vector2(10.0, -22.2), Color("265238"), 1.6, true)
			brush(ci, [Vector2(10.0, -22.0), Vector2(8.2, -17.6), Vector2(10.2, -13.4)], gold, 1.3)
			# Agile right fencing arm + jade cuff + gripping hand
			_sleeve(ci, [Vector2(4.4, -30.6), Vector2(8.8, -29.4), Vector2(12.8, -27.0), Vector2(12.4, -22.4), Vector2(8.8, -23.2), Vector2(5.0, -25.2)], [Vector2(12.6, -26.4), Vector2(12.0, -22.8)], cream.darkened(0.06), jade, o)
			Art.oval(ci, Vector2(12.4, -25.4), Vector2(1.5, 1.4), skin)
			# Expressive duelist head + swept bangs + jade-gold feather crown
			_raider_head(ci, o, skin, hair, off, 0.45)
			shape(ci, [Vector2(-4.3, -36.4) + off, Vector2(-4.7, -40.2) + off, Vector2(-3.1, -43.8) + off, Vector2(0, -45.0) + off, Vector2(3.1, -43.8) + off, Vector2(4.7, -40.2) + off, Vector2(4.2, -36.4) + off, Vector2(3.4, -39.6) + off, Vector2(-0.8, -41.0) + off, Vector2(-3.4, -39.6) + off], hair, o, 0.55)
			stroke(ci, [Vector2(-2.8, -42.0) + off, Vector2(-0.4, -43.2) + off, Vector2(2.2, -42.2) + off], hair.lightened(0.36), 0.72)
			_topknot(ci, hair, jade_hi, 2, off)
			return

		"wolf":
			# Ash Wolf (灰狼): dynamic low predatory stride, multi-tone silver-ash pelt, spiky ruff, gleaming fang, amber eye
			var coat := Color("6e7380")
			var hi := Color("bcc3ce")
			var rim := Color("dde3eb")
			var dark := Color("3b3f4a")
			var paw := Color("24262e")
			# Far legs stretched in dynamic predatory stride
			shape(ci, [Vector2(-10.8, -10.8), Vector2(-13.8, -5.2), Vector2(-12.6, 0.0), Vector2(-9.8, 0.0), Vector2(-10.0, -5.0), Vector2(-6.8, -10.0)], dark, o, 0.7)
			shape(ci, [Vector2(5.4, -10.8), Vector2(6.6, -5.2), Vector2(8.6, 0.0), Vector2(11.4, 0.0), Vector2(9.8, -5.4), Vector2(9.4, -10.2)], dark, o, 0.7)
			# Sweeping bushy ash-silver tail streamed behind stride with charcoal tip
			shape(ci, [Vector2(-11.4, -15.4), Vector2(-18.6, -16.8), Vector2(-26.2, -11.4), Vector2(-23.4, -7.2), Vector2(-16.8, -9.4), Vector2(-11.0, -11.0)], coat.darkened(0.08), o, 0.85)
			shape(ci, [Vector2(-20.2, -15.2), Vector2(-26.0, -11.4), Vector2(-23.2, -7.6), Vector2(-19.2, -9.0)], dark)
			stroke(ci, [Vector2(-12.4, -14.6), Vector2(-18.4, -15.6), Vector2(-22.2, -12.6)], rim, 1.05)
			# Muscular arched lunging wolf torso + sunlit spine rim + cool flank shadow + silver belly
			shape(ci, [Vector2(-13.6, -14.8), Vector2(-8.8, -18.4), Vector2(-0.4, -17.4), Vector2(8.4, -20.2), Vector2(12.8, -15.8), Vector2(10.2, -8.4), Vector2(2.6, -8.2), Vector2(-5.4, -10.2), Vector2(-12.2, -9.8)], coat, o, 0.9)
			shape(ci, [Vector2(-10.4, -10.4), Vector2(-1.8, -10.2), Vector2(8.4, -9.2), Vector2(6.8, -12.6), Vector2(-7.8, -12.8)], hi)
			shape(ci, [Vector2(-8.2, -16.8), Vector2(-0.8, -16.4), Vector2(6.6, -18.6), Vector2(5.4, -14.6), Vector2(-7.4, -14.0)], coat.lightened(0.14))
			stroke(ci, [Vector2(-11.0, -16.2), Vector2(-2.2, -16.4), Vector2(6.4, -18.6)], rim, 1.0)
			# Muscular near hind haunch + forward-lunging foreleg
			shape(ci, [Vector2(-10.8, -14.0), Vector2(-5.2, -13.0), Vector2(-4.4, -6.2), Vector2(-6.6, 0.6), Vector2(-3.2, 0.6), Vector2(-2.8, -5.8), Vector2(-3.4, -11.4)], coat.lightened(0.08), o, 0.8)
			shape(ci, [Vector2(7.6, -12.6), Vector2(11.6, -12.4), Vector2(13.2, -5.6), Vector2(15.2, 0.6), Vector2(11.6, 0.6), Vector2(10.2, -5.4), Vector2(7.4, -10.4)], coat.lightened(0.10), o, 0.8)
			for px: float in [-4.8, 13.4]: Art.oval(ci, Vector2(px, 0.4), Vector2(2.0, 0.85), paw)
			# Spiky layered silver-ash neck ruff (鬃毛)
			shape(ci, [Vector2(5.0, -20.2), Vector2(11.0, -21.6), Vector2(12.6, -13.6), Vector2(8.8, -9.0), Vector2(5.2, -12.2), Vector2(2.4, -16.4)], hi, o, 0.7)
			stroke(ci, [Vector2(5.8, -19.8), Vector2(10.2, -20.4)], rim, 0.9)
			for i in 3: ci.draw_line(Vector2(5.8 + i * 1.6, -18.2 + i * 1.4), Vector2(3.4 + i * 1.4, -15.2 + i * 1.4), dark, 0.8, true)
			# Pointed erect wolf ears with pale inner triangles
			for ex: float in [10.8, 14.8]:
				Art.poly(ci, [Vector2(ex - 2.0, -21.2), Vector2(ex - 0.8, -28.4), Vector2(ex + 2.2, -21.2)], dark, o, 0.8)
				Art.poly(ci, [Vector2(ex - 1.0, -22.0), Vector2(ex - 0.5, -26.2), Vector2(ex + 1.0, -22.0)], hi)
			# Snarling tapered wolf head, dark nose, crimson mouth hint & gleaming white fangs
			shape(ci, [Vector2(8.2, -20.8), Vector2(11.8, -24.0), Vector2(17.0, -22.4), Vector2(25.2, -18.4), Vector2(24.6, -15.2), Vector2(16.2, -14.0), Vector2(9.4, -13.8)], coat.lightened(0.12), o, 0.9)
			shape(ci, [Vector2(15.4, -17.6), Vector2(24.4, -16.8), Vector2(24.0, -15.2), Vector2(15.6, -14.6)], hi)
			stroke(ci, [Vector2(11.6, -23.0), Vector2(16.8, -21.6), Vector2(23.2, -18.6)], rim, 0.8)
			ci.draw_circle(Vector2(24.8, -17.4), 1.3, o)
			ci.draw_line(Vector2(16.4, -15.6), Vector2(23.6, -16.0), Color("88302c"), 1.2, true)
			ci.draw_line(Vector2(16.4, -16.0), Vector2(23.6, -16.4), o, 0.8, true)
			Art.poly(ci, [Vector2(20.6, -16.0), Vector2(21.8, -16.0), Vector2(21.2, -13.8)], Color.WHITE, o, 0.4)
			# Glowing amber predator eye + sunlit brow ridge
			Art.oval(ci, Vector2(15.6, -19.4), Vector2(1.6, 1.05), Color("ffba38"))
			Art.oval(ci, Vector2(15.9, -19.4), Vector2(0.55, 0.95), o)
			ci.draw_circle(Vector2(15.1, -19.7), 0.28, Color.WHITE, true, -1, true)
			ci.draw_line(Vector2(13.4, -21.2), Vector2(17.6, -20.0), dark, 0.95, true)
			return

		"boar":
			# Stone Boar (石野猪): head-down barreling charge, jagged dorsal bristle crest, armored hide plates & twin curved ivory tusks
			var hide := Color("6e5542")
			var hi := Color("a4866c")
			var rim := Color("c8ac8e")
			var dark := Color("38291f")
			var hoof := Color("1e1612")
			# Far charging legs kicking back + hooves
			shape(ci, [Vector2(-10.4, -10.4), Vector2(-13.4, -4.8), Vector2(-12.2, 0.0), Vector2(-9.2, 0.0), Vector2(-9.2, -4.8), Vector2(-6.6, -10.2)], dark, o, 0.75)
			shape(ci, [Vector2(5.8, -10.4), Vector2(6.6, -4.8), Vector2(8.2, 0.0), Vector2(11.0, 0.0), Vector2(9.8, -5.0), Vector2(9.8, -10.2)], dark, o, 0.75)
			# Flicked bristly boar tail raised high in charge
			brush(ci, [Vector2(-12.8, -15.4), Vector2(-18.2, -16.2), Vector2(-19.6, -11.4)], o, 2.8)
			brush(ci, [Vector2(-12.8, -15.4), Vector2(-18.2, -16.2), Vector2(-19.6, -11.4)], dark, 1.65)
			# Jagged bristling dorsal mane crest (背鬃)
			shape(ci, [Vector2(-10.0, -18.4), Vector2(-7.6, -22.8), Vector2(-3.2, -21.0), Vector2(0.4, -25.4), Vector2(4.4, -23.0), Vector2(8.6, -27.4), Vector2(12.4, -23.2), Vector2(11.0, -18.0), Vector2(-9.4, -16.2)], dark, o, 0.85)
			# Massive barrel-chested stone-hide torso with sunlit ridge & rough armored plates
			shape(ci, [Vector2(-13.8, -14.2), Vector2(-10.4, -19.6), Vector2(0.4, -21.0), Vector2(9.8, -23.8), Vector2(14.0, -17.6), Vector2(11.6, -8.0), Vector2(1.8, -6.2), Vector2(-7.6, -8.0), Vector2(-13.0, -9.0)], hide, o, 0.95)
			shape(ci, [Vector2(-10.4, -18.0), Vector2(-0.2, -19.6), Vector2(8.4, -21.8), Vector2(7.2, -16.0), Vector2(-9.2, -14.8)], hi)
			stroke(ci, [Vector2(-9.8, -18.4), Vector2(0.0, -20.0), Vector2(8.4, -22.2)], rim, 0.95)
			shape(ci, [Vector2(-10.6, -9.4), Vector2(1.0, -7.2), Vector2(9.8, -8.8), Vector2(7.4, -11.6), Vector2(-7.4, -11.8)], dark)
			for i in 5: ci.draw_line(Vector2(-7.6 + i * 3.4, -17.6 - i * 0.5), Vector2(-9.6 + i * 3.4, -13.6 - i * 0.4), dark, 0.9, true)
			# Sturdy muscular near legs + dark cloven hooves
			shape(ci, [Vector2(-9.8, -13.4), Vector2(-4.4, -13.0), Vector2(-3.8, -5.2), Vector2(-5.2, 0.6), Vector2(-1.6, 0.6), Vector2(-1.8, -5.2), Vector2(-2.2, -11.6)], hide.lightened(0.08), o, 0.8)
			shape(ci, [Vector2(7.8, -12.6), Vector2(12.0, -12.4), Vector2(13.2, -5.0), Vector2(14.6, 0.6), Vector2(10.8, 0.6), Vector2(9.8, -5.2), Vector2(7.6, -11.0)], hide.lightened(0.10), o, 0.8)
			for hx: float in [-3.4, 12.7]: Art.poly(ci, [Vector2(hx - 1.8, -1.6), Vector2(hx + 1.8, -1.6), Vector2(hx + 2.1, 0.8), Vector2(hx - 1.9, 0.8)], hoof, o, 0.5)
			# Far ivory tusk peeking behind snout for 3D depth!
			shape(ci, [Vector2(21.4, -11.6), Vector2(24.6, -12.6), Vector2(26.4, -17.6), Vector2(23.8, -14.6)], Color("dcd2ba"), o, 0.7)
			# Pointed bristly boar ear
			Art.poly(ci, [Vector2(9.4, -22.8), Vector2(9.8, -28.8), Vector2(14.2, -23.0)], dark, o, 0.8)
			# Heavy head-down charging boar snout + nose disc + gleaming near curved ivory tusk (獠牙)
			shape(ci, [Vector2(6.4, -22.4), Vector2(13.6, -23.8), Vector2(19.8, -17.4), Vector2(24.8, -12.8), Vector2(24.0, -8.2), Vector2(16.6, -8.0), Vector2(8.8, -9.2)], hide.darkened(0.05), o, 0.95)
			stroke(ci, [Vector2(10.4, -22.4), Vector2(14.4, -22.6), Vector2(19.4, -17.6)], rim, 0.8)
			Art.oval(ci, Vector2(24.0, -10.6), Vector2(1.95, 2.75), Color("bc8674"))
			for ny: float in [-11.4, -9.8]: ci.draw_circle(Vector2(24.4, ny), 0.55, dark)
			shape(ci, [Vector2(17.8, -9.6), Vector2(22.2, -11.2), Vector2(24.8, -19.2), Vector2(21.8, -15.0), Vector2(18.0, -12.0)], Color("faf4e2"), o, 0.85)
			ci.draw_line(Vector2(19.2, -10.6), Vector2(23.8, -17.4), Color.WHITE, 0.85, true)
			# Fierce fiery-amber eye under heavy craggy brow
			Art.oval(ci, Vector2(15.2, -18.2), Vector2(1.5, 1.05), Color("ffa22c"))
			Art.oval(ci, Vector2(15.5, -18.2), Vector2(0.55, 0.95), o)
			ci.draw_circle(Vector2(14.7, -18.5), 0.25, Color.WHITE, true, -1, true)
			ci.draw_line(Vector2(12.6, -20.2), Vector2(17.2, -19.0), dark, 1.1, true)
			return

		_:
			# Mist Lynx (雾猞猁): coiled pouncing spirit feline with frost-white rim, rosette spots, fluffy cheek-ruff & black ear-tufts
			var mist := Color("b6c8c6")
			var hi := Color("eaf4f2")
			var mid_sh := Color("768c90")
			var dark := Color("49595c")
			var tuft := Color("1a1e24")
			# Far agile feline legs coiled for pounce
			shape(ci, [Vector2(-10.4, -10.8), Vector2(-12.6, -5.0), Vector2(-11.2, 0.0), Vector2(-8.2, 0.0), Vector2(-8.6, -5.0), Vector2(-6.4, -10.4)], dark, o, 0.7)
			shape(ci, [Vector2(5.6, -10.2), Vector2(6.6, -4.8), Vector2(8.4, 0.0), Vector2(11.2, 0.0), Vector2(9.6, -5.0), Vector2(9.4, -10.0)], dark, o, 0.7)
			# Upright bobbed lynx tail with crisp charcoal-black tip
			shape(ci, [Vector2(-11.8, -15.2), Vector2(-17.0, -19.8), Vector2(-16.2, -24.8), Vector2(-12.6, -23.4), Vector2(-10.8, -17.0)], mist, o, 0.85)
			shape(ci, [Vector2(-16.6, -20.2), Vector2(-16.2, -24.8), Vector2(-12.8, -23.6), Vector2(-13.8, -19.6)], tuft)
			stroke(ci, [Vector2(-12.0, -16.4), Vector2(-14.6, -19.2)], hi, 0.85)
			# Coiled arched feline torso (raised hindquarters, sleek low chest) + frost-white belly + slate rosettes
			shape(ci, [Vector2(-13.2, -14.6), Vector2(-9.6, -19.0), Vector2(-0.8, -17.2), Vector2(8.0, -18.6), Vector2(12.2, -14.6), Vector2(9.8, -8.4), Vector2(2.2, -8.4), Vector2(-5.4, -10.2), Vector2(-11.8, -10.2)], mist, o, 0.9)
			shape(ci, [Vector2(-10.0, -10.6), Vector2(0.0, -9.0), Vector2(8.8, -9.4), Vector2(7.0, -12.2), Vector2(-7.8, -12.6)], hi)
			stroke(ci, [Vector2(-10.4, -17.8), Vector2(-1.4, -16.6), Vector2(6.8, -17.6)], Color.WHITE, 0.9)
			for sp_p: Vector2 in [Vector2(-7.6, -15.6), Vector2(-3.2, -14.0), Vector2(1.4, -14.8), Vector2(5.2, -13.4), Vector2(-5.4, -12.8), Vector2(-0.6, -12.2)]:
				Art.oval(ci, sp_p, Vector2(1.25, 0.85), mid_sh)
			# Coiled muscular near haunch + agile outstretched foreleg
			shape(ci, [Vector2(-9.8, -13.8), Vector2(-5.2, -13.0), Vector2(-4.4, -6.0), Vector2(-5.8, 0.6), Vector2(-2.2, 0.6), Vector2(-2.4, -5.6), Vector2(-3.6, -11.4)], mist.lightened(0.08), o, 0.8)
			shape(ci, [Vector2(7.4, -12.2), Vector2(11.0, -12.0), Vector2(12.4, -5.4), Vector2(14.2, 0.6), Vector2(10.6, 0.6), Vector2(9.4, -5.4), Vector2(7.0, -10.2)], mist.lightened(0.10), o, 0.8)
			for px: float in [-4.0, 12.4]: Art.oval(ci, Vector2(px, 0.4), Vector2(2.0, 0.85), hi)
			# Tall pointed lynx ears tipped with iconic black ear-tufts (黑耳簇)
			for ex: float in [10.4, 14.6]:
				Art.poly(ci, [Vector2(ex - 2.0, -21.2), Vector2(ex - 0.6, -28.6), Vector2(ex + 2.2, -21.2)], mist.darkened(0.12), o, 0.8)
				Art.poly(ci, [Vector2(ex - 0.8, -22.0), Vector2(ex - 0.4, -26.4), Vector2(ex + 1.0, -22.0)], Color("edd4d4"))
				ci.draw_line(Vector2(ex - 0.6, -28.4), Vector2(ex - 1.3, -31.4), tuft, 1.55, true)
			# Broad feline head + fluffy snow-white cheek ruff + delicate whiskers
			shape(ci, [Vector2(8.0, -20.4), Vector2(11.6, -23.6), Vector2(16.8, -22.2), Vector2(21.0, -18.2), Vector2(20.6, -15.2), Vector2(15.8, -14.0), Vector2(9.2, -13.8)], mist.lightened(0.12), o, 0.9)
			stroke(ci, [Vector2(11.4, -22.6), Vector2(16.2, -21.6)], Color.WHITE, 0.8)
			shape(ci, [Vector2(8.0, -19.2), Vector2(11.8, -16.8), Vector2(10.8, -12.0), Vector2(6.4, -12.2), Vector2(4.4, -15.6)], hi, o, 0.65)
			ci.draw_circle(Vector2(20.4, -17.0), 1.05, Color("725458"))
			ci.draw_line(Vector2(17.4, -15.4), Vector2(20.0, -15.8), o, 0.75, true)
			for wy: float in [-16.0, -14.8]: ci.draw_line(Vector2(18.6, wy), Vector2(22.4, wy + 0.4), hi, 0.5, true)
			# Luminous jade-gold spirit feline eye with vertical slit pupil + white sparkle
			Art.oval(ci, Vector2(15.6, -19.0), Vector2(1.6, 1.15), Color("98f4b2"))
			Art.oval(ci, Vector2(15.8, -19.0), Vector2(0.5, 1.05), o)
			ci.draw_circle(Vector2(15.1, -19.4), 0.32, Color.WHITE, true, -1, true)

## Collapsed defeated enemy pose: beasts slump low on folded legs; raiders collapse in their signature armor/robes.
static func _enemy_down(ci: CanvasItem, kind: String, o: Color) -> void:
	Art.oval(ci, Vector2(0, 1.4), Vector2(19.0, 5.2), Color(0, 0, 0, 0.34))
	if kind in ["wolf", "boar", "lynx"]:
		var coat: Color = {"wolf": Color("7d828c"), "boar": Color("6b4938"), "lynx": Color("c9d8d4")}[kind]
		var coat_hi := coat.lightened(0.18)
		var coat_sh := coat.darkened(0.32)
		# Slumped furry torso resting low on tucked paws
		shape(ci, [Vector2(-15.5, -3.2), Vector2(-12.0, -9.8), Vector2(-2.0, -11.4), Vector2(8.5, -9.4), Vector2(13.0, -3.8), Vector2(10.5, 0.8), Vector2(-13.5, 0.6)], coat, o, 0.85)
		shape(ci, [Vector2(-11.0, -8.8), Vector2(-1.5, -10.4), Vector2(7.0, -8.4), Vector2(4.0, -5.2), Vector2(-9.5, -5.8)], coat_hi)
		brush(ci, [Vector2(-11.5, -1.5), Vector2(0.0, -0.8), Vector2(9.5, -1.2)], coat_sh, 1.6)
		# Tucked forepaws & resting snout with closed eye
		for px: float in [-8.5, 7.5]: Art.oval(ci, Vector2(px, 0.4), Vector2(3.2, 1.2), coat_sh)
		shape(ci, [Vector2(9.0, -6.8), Vector2(14.5, -7.2), Vector2(19.2, -3.6), Vector2(18.0, -0.8), Vector2(11.0, -0.8)], coat_hi, o, 0.8)
		if kind == "boar":
			Art.poly(ci, [Vector2(16.0, -2.0), Vector2(19.8, -4.6), Vector2(17.6, -0.8)], Color("f4ecd8"), o, 0.6)
			Art.poly(ci, [Vector2(10.0, -7.2), Vector2(11.4, -10.0), Vector2(13.2, -7.2)], coat_sh, o, 0.6)
			stroke(ci, [Vector2(-10.0, -9.8), Vector2(-2.0, -11.8), Vector2(6.5, -9.8)], coat_sh, 1.3)
		elif kind == "wolf":
			for ex: float in [10.4, 13.0]:
				Art.poly(ci, [Vector2(ex - 1.3, -6.8), Vector2(ex - 0.6, -10.8), Vector2(ex + 1.3, -6.8)], coat, o, 0.65)
			shape(ci, [Vector2(-14.8, -4.0), Vector2(-19.2, -2.6), Vector2(-18.2, 0.8), Vector2(-12.8, 0.4)], coat_sh, o, 0.65)
		elif kind == "lynx":
			for ex: float in [10.6, 13.4]:
				Art.poly(ci, [Vector2(ex - 1.4, -7.0), Vector2(ex - 0.4, -11.2), Vector2(ex + 1.4, -7.0)], coat, o, 0.65)
		stroke(ci, [Vector2(12.2, -4.6), Vector2(13.8, -4.2), Vector2(15.2, -4.8)], o, 0.65)
		return
	var pal: Array = {
		"blade": [Color("494f5c"), Color("242832"), Color("b02e24")],
		"reed_sword": [Color("6a98b8"), Color("dceef6"), Color("4a7a9e")],
		"cinder_adept": [Color("9c2e24"), Color("2a1a1c"), Color("e8a63c")],
		"moss_monk": [Color("b28b3c"), Color("567a44"), Color("8f3224")],
		"kite_duelist": [Color("468a64"), Color("eef2e8"), Color("d8b24c")],
	}.get(kind, [Color("5a5652"), Color("2e2a28"), Color("a8382c")])
	var c: Color = pal[0]
	var gown: Color = pal[1]
	var trim: Color = pal[2]
	# Fallen raider silhouette sprawled sideways with signature tunic & trim
	shape(ci, [Vector2(10.0, -4.8), Vector2(18.6, -3.4), Vector2(19.8, -0.2), Vector2(15.2, 1.8), Vector2(8.0, 0.6)], Color("262226"), o, 0.55)
	shape(ci, [Vector2(-10.5, -9.6), Vector2(7.0, -9.0), Vector2(13.2, -4.2), Vector2(10.5, 0.8), Vector2(-9.6, 0.4), Vector2(-12.4, -4.8)], c, o, 0.8)
	shape(ci, [Vector2(-9.2, -9.0), Vector2(5.6, -8.4), Vector2(9.2, -5.2), Vector2(-8.4, -6.0)], c.lightened(0.16))
	ci.draw_line(Vector2(-1.0, -9.0), Vector2(-0.4, 0.4), trim, 2.2, true)
	stroke(ci, [Vector2(9.8, -6.6), Vector2(12.2, -3.4), Vector2(9.8, 0.4)], gown, 1.2)
	Art.oval(ci, Vector2(-13.8, -5.4), Vector2(4.2, 3.5), o)
	Art.oval(ci, Vector2(-13.8, -5.4), Vector2(3.6, 2.9), Color("e6c5a3"))
	stroke(ci, [Vector2(-15.6, -5.4), Vector2(-14.2, -5.0), Vector2(-12.8, -5.5)], o, 0.6)
	stroke(ci, [Vector2(-12.4, -5.2), Vector2(-11.2, -4.8), Vector2(-10.4, -5.3)], o, 0.6)



