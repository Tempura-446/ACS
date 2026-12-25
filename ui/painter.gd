class_name Painter
## Paints people and beasts from smooth curves. Studio turns the result into textures.

const SKIN := [Color("f6dcc3"), Color("ecc6a2"), Color("d3a077"), Color("a8734e")]
const HAIR := [Color("17161d"), Color("2a1f22"), Color("4a2f26"), Color("c9ccd0"), Color("1c2430")]
const LINE := Color("241a1c")

## A smooth curve through the points (Catmull-Rom).
static func sp(p: Array, closed := true, steps := 8) -> PackedVector2Array:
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

static func traits(d: Dictionary) -> Dictionary:
	var l: int = d.look
	return {"skin": SKIN[l % 4], "hair": HAIR[(l / 4) % 5], "style": (l / 20) % 5, "slim": ((l / 100) % 10) / 9.0, "eye": (l / 7) % 3, "beard": (l / 11) % 7 == 0, "mark": (l / 13) % 5}

static func robe(d: Dictionary) -> Color:
	if not d.get("law", ""): return Color("8f9a92")
	return {"wood": Color("3c7d5c"), "fire": Color("a23c30"), "earth": Color("a77b3a"), "metal": Color("7d8798"), "water": Color("2f6699")}[Data.LAWS[d.law].el]

# --- portrait, 256 x 320 ---

static func bust(ci: CanvasItem, d: Dictionary) -> void:
	var t := traits(d)
	var skin: Color = t.skin
	var hair: Color = t.hair
	var c := robe(d)
	var shade := skin.darkened(0.2).lerp(Color("9b5b52"), 0.22)
	var realm: int = Data.STAGES[d.stage].realm
	_backdrop(ci, c, realm)

	# hair behind the shoulders
	var long: bool = t.style != 1
	if long:
		shape(ci, [Vector2(128, 52), Vector2(80, 70), Vector2(66, 120), Vector2(66, 180), Vector2(54, 240), Vector2(58, 318), Vector2(128, 326), Vector2(198, 318), Vector2(202, 240), Vector2(190, 180), Vector2(190, 120), Vector2(176, 70)], hair.darkened(0.25), LINE, 1.6)
	else:
		shape(ci, [Vector2(128, 54), Vector2(84, 72), Vector2(74, 118), Vector2(84, 164), Vector2(128, 178), Vector2(172, 164), Vector2(182, 118), Vector2(172, 72)], hair.darkened(0.25), LINE, 1.6)

	# neck
	shape(ci, [Vector2(108, 168), Vector2(110, 204), Vector2(96, 226), Vector2(128, 250), Vector2(160, 226), Vector2(146, 204), Vector2(148, 168)], skin.darkened(0.06), LINE, 1.2)
	shape(ci, [Vector2(109, 178), Vector2(112, 206), Vector2(128, 216), Vector2(145, 203), Vector2(147, 178)], Color(shade, 0.75))

	_clothes(ci, c, realm)

	# ears
	for ear: Array in [[Vector2(86, 132), Vector2(78, 130), Vector2(80, 148), Vector2(88, 160), Vector2(92, 150)]]:
		for p: Array in [ear, flip(ear)]: shape(ci, p, skin.darkened(0.08), LINE, 1.3)
	if t.mark == 2: for x: float in [84, 172]: ci.draw_line(Vector2(x, 162), Vector2(x, 176), Look.GOLD, 2, true)

	# face
	var j: float = lerpf(5, -3, t.slim)
	var face := [Vector2(85, 118), Vector2(87, 146), Vector2(95 - j * 0.6, 170), Vector2(111 - j, 190), Vector2(128, 200 + t.slim * 3), Vector2(145 + j, 190), Vector2(161 + j * 0.6, 170), Vector2(169, 146), Vector2(171, 118), Vector2(160, 86), Vector2(128, 74), Vector2(96, 86)]
	shape(ci, face, skin, LINE, 1.8)
	shape(ci, [Vector2(170, 118), Vector2(168, 146), Vector2(160 + j * 0.6, 170), Vector2(144 + j, 189), Vector2(130, 198), Vector2(146, 180), Vector2(156, 156), Vector2(160, 126)], Color(shade, 0.4))
	for x: float in [103, 153]: for i in 4: Art.oval(ci, Vector2(x, 161), Vector2(13 - i * 2.6, 7 - i * 1.4), Color(0.86, 0.38, 0.34, 0.055))

	_eyes(ci, d, t, hair, skin)

	# nose and mouth
	stroke(ci, [Vector2(131, 143), Vector2(132.5, 154), Vector2(133, 161), Vector2(129, 165), Vector2(125.5, 163.5)], shade.darkened(0.18), 1.6)
	ci.draw_line(Vector2(127, 146), Vector2(126.6, 157), Color(1, 1, 1, 0.22), 2.2, true)
	var glad: float = clampf((d.mood - 45) / 40.0, -1, 1)
	var lip := skin.lerp(Color("b2453f"), 0.52)
	shape(ci, [Vector2(117, 178 - glad * 1.6), Vector2(124, 176), Vector2(128, 177.2), Vector2(132, 176), Vector2(139, 178 - glad * 1.6), Vector2(128, 184.5 + glad)], lip)
	stroke(ci, [Vector2(115.5, 177.6 - glad * 2.4), Vector2(123, 179), Vector2(128, 179 + glad * 0.6), Vector2(133, 179), Vector2(140.5, 177.6 - glad * 2.4)], lip.darkened(0.5), 1.6)
	if t.beard:
		for m: Array in [[Vector2(127, 170), Vector2(116, 173), Vector2(109, 186)], [Vector2(125, 189), Vector2(124, 206), Vector2(128, 224)]]:
			brush(ci, m, hair, 5)
			brush(ci, flip(m), hair, 5)
	if t.mark == 0: shape(ci, [Vector2(128, 99), Vector2(131, 105), Vector2(128, 111), Vector2(125, 105)], Color("c23b30"))
	if d.get("scars", []):
		stroke(ci, [Vector2(148, 152), Vector2(154, 160), Vector2(157, 170)], Color("b1564b"), 2.2)

	_front_hair(ci, t, hair)
	_crown(ci, realm, hair, c)
	if realm == 3:
		for i in 22:
			var a := i * 2.4
			ci.draw_circle(Vector2(128, 130) + Vector2.from_angle(a) * (92 + (i * 37) % 28), 1.4 + (i % 3) * 0.7, Color(1, 0.86, 0.5, 0.8))

static func _backdrop(ci: CanvasItem, c: Color, realm: int) -> void:
	var top := c.lerp(Color("132b38"), 0.72)
	var low := c.lerp(Color("cfd8c4"), 0.55)
	for y in range(0, 320, 4): ci.draw_rect(Rect2(0, y, 256, 4.5), top.lerp(low, smoothstep(0, 1, y / 300.0)))
	for i in 16: ci.draw_circle(Vector2(188, 78), 66 - i * 1.5, Color(0.98, 0.9, 0.68, 0.075), true, -1, true)
	if realm == 3: for i in 3: ci.draw_arc(Vector2(128, 130), 106 + i * 6, 0, TAU, 72, Color(1, 0.83, 0.42, 0.7 - i * 0.2), 2.4, true)
	var far := top.lerp(low, 0.42)
	shape(ci, [Vector2(-30, 340), Vector2(-20, 200), Vector2(22, 150), Vector2(44, 176), Vector2(74, 132), Vector2(110, 210), Vector2(130, 340)], far)
	shape(ci, [Vector2(130, 340), Vector2(160, 220), Vector2(206, 166), Vector2(228, 196), Vector2(262, 160), Vector2(290, 340)], far.darkened(0.1))
	for i in 5: Art.oval(ci, Vector2(40 + i * 52, 246 + (i % 2) * 16), Vector2(64, 15), Color(0.93, 0.95, 0.9, 0.17))

static func _clothes(ci: CanvasItem, c: Color, realm: int) -> void:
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
	Art.poly(ci, [Vector2(93, 217), Vector2(76, 226), Vector2(142, 326), Vector2(168, 326)], trim, LINE, 1.6)
	ci.draw_line(Vector2(88, 222), Vector2(157, 326), trim.lightened(0.4), 1.5, true)
	if realm >= 1:
		for x: float in [44, 212]:
			for i in 3: ci.draw_arc(Vector2(x + (i - 1) * 11, 276 - (i % 2) * 7), 7, PI, TAU + 0.8, 16, Color(trim.lightened(0.3), 0.85), 1.7, true)

static func _eyes(ci: CanvasItem, d: Dictionary, t: Dictionary, hair: Color, skin: Color) -> void:
	var iris: Color = Look.EL[Data.LAWS[d.law].el].darkened(0.35) if d.get("law", "") else Color("5a3d2b")
	var tilt: float = [2.6, 0.8, 4.2][t.eye]
	var open: float = [6.6, 7.8, 5.6][t.eye]
	var tired: bool = d.mood < 30
	if tired: open -= 1.6
	for s: float in [-1.0, 1.0]:
		var at := func(x: float, y: float) -> Vector2: return Vector2(128 + s * x, y)
		var inner: Vector2 = at.call(11.5, 142)
		var outer: Vector2 = at.call(35, 141 - tilt)
		var white := [inner, at.call(17, 142 - open * 0.8), at.call(25, 141.5 - open), at.call(32, 140 - open * 0.55), outer, at.call(28, 146), at.call(18, 146.5)]
		shape(ci, white, Color("f7f3ec"))
		ci.draw_circle(at.call(23, 141.2), 6.0, iris.darkened(0.45), true, -1, true)
		ci.draw_circle(at.call(23, 142), 4.6, iris.lightened(0.12), true, -1, true)
		ci.draw_circle(at.call(23, 141), 2.7, Color("120d10"), true, -1, true)
		ci.draw_circle(Vector2(128 + s * 23 - 2, 138.6), 1.6, Color.WHITE, true, -1, true)
		# the lid covers the top of the iris
		shape(ci, [inner, at.call(17, 141.4 - open * 0.8), at.call(25, 140.8 - open), at.call(32, 139.4 - open * 0.55), outer, at.call(33, 133 - open * 0.6), at.call(23, 129.5), at.call(13, 135)], skin.darkened(0.045))
		brush(ci, [inner, at.call(17, 141.6 - open * 0.8), at.call(25, 141 - open), at.call(32, 139.8 - open * 0.5), at.call(38.5, 138.4 - tilt * 1.3)], Color("1b1214"), 4.2)
		stroke(ci, [at.call(15, 136.5 - open * 0.55), at.call(24, 135 - open * 0.75), at.call(33, 135 - open * 0.3)], Color(skin.darkened(0.42), 0.75), 1.1)
		stroke(ci, [at.call(17, 147), at.call(24, 147.6), at.call(31, 145)], Color(skin.darkened(0.5), 0.8), 1.1)
		var worry := 2.6 if tired else 0.0
		brush(ci, [at.call(10, 126.5 - worry), at.call(22, 121 - t.eye), at.call(33, 121), at.call(40, 126 + worry)], hair.darkened(0.1) if hair.v < 0.6 else hair.darkened(0.4), 5.4 if t.beard else 4.2)

static func _front_hair(ci: CanvasItem, t: Dictionary, hair: Color) -> void:
	var sheen := hair.lightened(0.22)
	var cap: Array
	match int(t.style):
		0: # centre part, long curtains
			cap = [Vector2(76, 150), Vector2(74, 104), Vector2(92, 62), Vector2(128, 48), Vector2(164, 62), Vector2(182, 104), Vector2(180, 150), Vector2(170, 116), Vector2(152, 96), Vector2(128, 82), Vector2(104, 96), Vector2(86, 116)]
		1: # drawn back tight, widow's peak
			cap = [Vector2(84, 134), Vector2(77, 104), Vector2(94, 64), Vector2(128, 51), Vector2(162, 64), Vector2(179, 104), Vector2(172, 134), Vector2(166, 104), Vector2(148, 88), Vector2(128, 95), Vector2(108, 88), Vector2(90, 104)]
		2: # side sweep
			cap = [Vector2(78, 146), Vector2(74, 102), Vector2(94, 60), Vector2(132, 47), Vector2(166, 64), Vector2(183, 106), Vector2(178, 150), Vector2(170, 118), Vector2(158, 92), Vector2(136, 104), Vector2(112, 114), Vector2(90, 118)]
		3: # soft fringe
			cap = [Vector2(77, 148), Vector2(74, 102), Vector2(94, 60), Vector2(128, 47), Vector2(162, 60), Vector2(182, 102), Vector2(179, 148), Vector2(168, 112), Vector2(154, 117), Vector2(143, 104), Vector2(130, 118), Vector2(117, 104), Vector2(103, 118), Vector2(90, 112)]
		_: # high part, swept to one side
			cap = [Vector2(79, 140), Vector2(75, 102), Vector2(92, 62), Vector2(126, 48), Vector2(164, 60), Vector2(182, 104), Vector2(178, 146), Vector2(168, 118), Vector2(146, 104), Vector2(112, 84), Vector2(98, 100), Vector2(88, 116)]
	shape(ci, cap, hair, LINE, 1.6)
	for i in 5:
		var x := 92.0 + i * 18
		stroke(ci, [Vector2(128 + (x - 128) * 0.35, 54), Vector2(x, 70), Vector2(x + (x - 128) * 0.2, 92 - absf(x - 128) * 0.05)], Color(sheen, 0.5), 1.5)
	stroke(ci, [Vector2(92, 78), Vector2(108, 66), Vector2(124, 62)], Color(sheen.lightened(0.25), 0.55), 3)
	if t.style != 1:
		var lock := [Vector2(80, 118), Vector2(74, 150), Vector2(80, 186), Vector2(74, 226), Vector2(82, 262), Vector2(90, 222), Vector2(90, 182), Vector2(87, 146)]
		for p: Array in [lock, flip(lock)]:
			shape(ci, p, hair, LINE, 1.3)
			stroke(ci, [p[0] + Vector2(1, 8), p[1] + Vector2(5 if p == lock else -5, 0), p[2], p[3] + Vector2(5 if p == lock else -5, 0)], Color(sheen, 0.6), 1.3)
	else:
		for p: Array in [[Vector2(86, 112), Vector2(82, 138), Vector2(88, 166)], [Vector2(170, 112), Vector2(175, 140), Vector2(169, 162)]]: brush(ci, p, hair, 4)

static func _crown(ci: CanvasItem, realm: int, hair: Color, c: Color) -> void:
	shape(ci, [Vector2(110, 54), Vector2(106, 36), Vector2(118, 20), Vector2(138, 20), Vector2(150, 36), Vector2(146, 54), Vector2(128, 58)], hair, LINE, 1.6)
	stroke(ci, [Vector2(115, 42), Vector2(121, 28), Vector2(134, 25)], Color(hair.lightened(0.3), 0.7), 2.4)
	var metal: Color = [c.lightened(0.1), Color("d9e0de"), Color("7fd0b6"), Color("efc461")][realm]
	if realm == 0:
		shape(ci, [Vector2(107, 48), Vector2(128, 54), Vector2(149, 48), Vector2(149, 56), Vector2(128, 62), Vector2(107, 56)], metal, LINE, 1.2)
		brush(ci, [Vector2(148, 52), Vector2(166, 60), Vector2(172, 84)], metal, 6)
		return
	ci.draw_line(Vector2(88, 40), Vector2(170, 34), LINE, 5.4, true)
	ci.draw_line(Vector2(89, 40), Vector2(169, 34), metal.darkened(0.1), 3.4, true)
	ci.draw_circle(Vector2(171, 34), 4.6, metal, true, -1, true)
	var top := 24.0 - realm * 5
	Art.poly(ci, [Vector2(108, 56), Vector2(104, 38), Vector2(113, 42), Vector2(118, top + 6), Vector2(128, top), Vector2(138, top + 6), Vector2(143, 42), Vector2(152, 38), Vector2(148, 56), Vector2(128, 61)], metal, LINE, 1.6)
	stroke(ci, [Vector2(112, 52), Vector2(128, 56), Vector2(144, 52)], metal.darkened(0.4), 1.6)
	ci.draw_circle(Vector2(128, 42), 4.8, LINE, true, -1, true)
	ci.draw_circle(Vector2(128, 42), 3.8, c.lightened(0.25), true, -1, true)
	if realm >= 2:
		for x: float in [106, 150]:
			ci.draw_line(Vector2(x, 56), Vector2(x, 72), metal, 1.4, true)
			ci.draw_circle(Vector2(x, 74), 2.6, metal, true, -1, true)

# --- figure on the map, feet on the origin, about 48 tall. pose: stand, sit, fight ---

static func body(ci: CanvasItem, d: Dictionary, pose := "stand") -> void:
	var t := traits(d)
	var c := robe(d)
	var realm: int = Data.STAGES[d.stage].realm
	var o := Color("1a1416")
	var trim: Color = c.darkened(0.5) if realm < 2 else Color("d3a857")
	var up := Vector2(0, 11) if pose == "sit" else Vector2.ZERO
	var m := func(p: Array) -> Array: return p.map(func(v: Vector2) -> Vector2: return v + up)
	var gown := c.darkened(0.22) if realm < 1 else c.lerp(Color("ded6c2"), 0.62)

	# trailing ribbons and long hair
	for r: Array in [[Vector2(-2, -24), Vector2(-8, -20), Vector2(-9.4, -12), Vector2(-14, -7)], [Vector2(-2, -24), Vector2(-7, -18), Vector2(-7.6, -10), Vector2(-10.5, -4)]]: brush(ci, m.call(r), trim.lightened(0.18), 1.8)
	var hair: Color = t.hair
	if t.style != 1:
		shape(ci, m.call([Vector2(-1, -43), Vector2(-5, -38), Vector2(-5.8, -30), Vector2(-7.4, -21), Vector2(-6, -16), Vector2(-3.6, -19), Vector2(-1.4, -15.6), Vector2(1.4, -20), Vector2(4, -31), Vector2(3.6, -39)]), hair, o, 0.6)
		for x: float in [-5.4, -3.6]: stroke(ci, m.call([Vector2(x + 1, -34), Vector2(x, -26), Vector2(x - 0.4, -19)]), hair.lightened(0.2), 0.4)

	if pose == "sit":
		_lap(ci, c, gown, trim, o)
	else:
		var wide := 2.6 if pose == "fight" else 0.0
		for x: float in [-2.8 - wide, 3 + wide]:
			shape(ci, [Vector2(x - 1.6, -3), Vector2(x - 1.7, 0.2), Vector2(x + 1, 0.7), Vector2(x + 2.9, 0.2), Vector2(x + 1.5, -3)], Color("2a2226"), o, 0.4)
			ci.draw_line(Vector2(x - 1.6, 0.5), Vector2(x + 2.7, 0.5), Color("d8d0bd"), 0.6, true)
		# inner gown, seen where the outer robe parts
		shape(ci, [Vector2(-3, -20), Vector2(-5.2 - wide, -3.4), Vector2(-2, -1.8), Vector2(0, -2.6), Vector2(2, -1.8), Vector2(5.2 + wide, -3.4), Vector2(3, -20)], gown, o, 0.5)
		for x: float in [-1.5, 0.2, 1.7]: brush(ci, [Vector2(x * 0.5, -18), Vector2(x, -10), Vector2(x * 1.5, -3)], gown.darkened(0.3), 0.6)
		for s: float in [-1.0, 1.0]:
			var w := s * wide
			var side := [Vector2(s * 0.6, -21), Vector2(s * 3.9, -21), Vector2(s * 5.6 + w * 0.5, -13), Vector2(s * 9 + w, -3.4), Vector2(s * 7.4 + w, -1.6), Vector2(s * 5 + w, -2.4), Vector2(s * 3.4 + w * 0.6, -1.2), Vector2(s * 1.6, -11)]
			shape(ci, side, c if s < 0 else c.darkened(0.1), o, 0.7)
			brush(ci, [Vector2(s * 3, -19), Vector2(s * 4.6 + w * 0.4, -11), Vector2(s * 6.4 + w, -3)], c.darkened(0.38), 0.9)
			brush(ci, [Vector2(s * 2.2, -18), Vector2(s * 3.2 + w * 0.3, -10), Vector2(s * 4.4 + w, -3)], c.darkened(0.3), 0.7)
			brush(ci, [Vector2(s * 3.8, -19), Vector2(s * 5.6 + w * 0.5, -11), Vector2(s * 7.8 + w, -4)], c.lightened(0.24), 0.5)
			stroke(ci, [Vector2(s * 1.6, -11), Vector2(s * 3.3 + w * 0.6, -1.9), Vector2(s * 5 + w, -3.1), Vector2(s * 7.4 + w, -2.3), Vector2(s * 8.8 + w, -4)], trim, 1.0)
			stroke(ci, [Vector2(s * 4 + w, -4.4), Vector2(s * 6 + w, -4.6), Vector2(s * 8 + w, -5.2)], Color(trim.lightened(0.25), 0.8), 0.4)

	# torso
	shape(ci, m.call([Vector2(-2.6, -32.6), Vector2(-5.4, -31), Vector2(-5.6, -27), Vector2(-4, -21), Vector2(4, -21), Vector2(5.6, -27), Vector2(5.4, -31), Vector2(2.6, -32.6)]), c, o, 0.7)
	brush(ci, m.call([Vector2(-4.8, -29), Vector2(-4.4, -25), Vector2(-3.4, -22)]), c.lightened(0.25), 0.8)
	brush(ci, m.call([Vector2(4.6, -29), Vector2(4.4, -25), Vector2(3.4, -22)]), c.darkened(0.35), 1.0)
	Art.poly(ci, m.call([Vector2(-2.5, -33), Vector2(2.5, -33), Vector2(0.2, -25.6)]), Color("f1ebdc"))
	Art.poly(ci, m.call([Vector2(-1.2, -33), Vector2(1.2, -33), Vector2(0, -30.2)]), (t.skin as Color).darkened(0.1))
	ci.draw_line(Vector2(2.7, -32.6) + up, Vector2(-0.8, -25) + up, trim, 1.3, true)
	ci.draw_line(Vector2(-2.7, -32.6) + up, Vector2(2.6, -22.4) + up, trim, 1.5, true)
	ci.draw_line(Vector2(-3.2, -32) + up, Vector2(1.9, -22.4) + up, trim.lightened(0.4), 0.35, true)
	if realm >= 1: for s: float in [-1.0, 1.0]: ci.draw_arc(Vector2(s * 4, -29) + up, 1.1, PI, TAU, 8, trim.lightened(0.35), 0.45, true)
	# sash, knot and pendant
	shape(ci, m.call([Vector2(-4.1, -23), Vector2(4.1, -23), Vector2(4.3, -20), Vector2(-4.3, -20)]), trim, o, 0.5)
	ci.draw_line(Vector2(-4, -22.2) + up, Vector2(4, -22.2) + up, trim.lightened(0.35), 0.4, true)
	ci.draw_circle(Vector2(0, -21.5) + up, 1.1, Look.GOLD if realm >= 2 else trim.lightened(0.3), true, -1, true)
	if pose != "sit":
		brush(ci, [Vector2(0.4, -20), Vector2(1.2, -14), Vector2(0.2, -8)], trim.lightened(0.22), 1.3)
		ci.draw_line(Vector2(-3, -20), Vector2(-3.4, -16.4), Color("c8453a"), 0.5, true)
		ci.draw_circle(Vector2(-3.5, -15.4), 1.2, Color("8fd9bd"), true, -1, true)
		ci.draw_line(Vector2(-3.5, -14.2), Vector2(-3.8, -11), Color("c8453a"), 0.9, true)

	match pose:
		"fight": _arms_fight(ci, c, trim, o, t.skin)
		_: _arms_calm(ci, c, trim, o, t.skin, up, pose == "sit")
	if d.get("focus", "") == "guard" and pose != "fight":
		ci.draw_line(Vector2(7.4, -31.4) + up, Vector2(9.6, -34.6) + up, Look.GOLD, 1.5, true)
		ci.draw_line(Vector2(8, -29.9) + up, Vector2(5.9, -31.6) + up, Look.GOLD, 0.9, true)
	_head(ci, d, t, c, realm, up, pose == "sit")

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
