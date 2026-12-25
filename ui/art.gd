class_name Art
## Everything visible is drawn from shapes here, so the game ships no borrowed pictures. One tile = 32 units.

const T := 32.0
const OUT := Color("12303a")
const SKIN := [Color("f2d3b3"), Color("e3b78f"), Color("c99468"), Color("a87650")]
const HAIR := [Color("1d1b22"), Color("33262a"), Color("54382b"), Color("8d9196")]
const MAT := {"timber": Color("9c6b43"), "brick": Color("b05a42"), "stone": Color("8f9a93"), "bronze": Color("a98a4c"), "jade": Color("6fb79c")}
const ROOF := {"wood": Color("2f7f63"), "fire": Color("a8442f"), "earth": Color("a9823f"), "metal": Color("66798a"), "water": Color("2b6398")}

static func oval(ci: CanvasItem, c: Vector2, r: Vector2, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 20: pts.append(c + Vector2.from_angle(i * TAU / 20) * r)
	ci.draw_colored_polygon(pts, col)

static func poly(ci: CanvasItem, pts: Array, col: Color, line := Color.TRANSPARENT, w := 1.0) -> void:
	var p := PackedVector2Array(pts)
	ci.draw_colored_polygon(p, col)
	if line.a > 0:
		p.append(p[0])
		ci.draw_polyline(p, line, w, true)

static func robe(d: Dictionary) -> Color:
	return Look.EL[Data.LAWS[d.law].el].lerp(Color("1f3e55"), 0.25) if d.get("law", "") else Color("b9c3b4")

## A robed figure standing on the origin, about 30 units tall.
static func person(ci: CanvasItem, d: Dictionary, s := 1.0) -> void:
	var look: int = d.look
	var col := robe(d)
	var skin: Color = SKIN[look % 4]
	var hair: Color = HAIR[(look / 4) % 4]
	var style := (look / 16) % 4
	var o := Vector2(0, 0)
	var at := func(x: float, y: float) -> Vector2: return o + Vector2(x, y) * s
	if style == 1: oval(ci, at.call(0, -17), Vector2(7, 11) * s, hair)
	poly(ci, [at.call(-4, -17), at.call(4, -17), at.call(8.5, 0), at.call(4, 1.5), at.call(-4, 1.5), at.call(-8.5, 0)], col, OUT, 1.1 * s)
	poly(ci, [at.call(-4, -16), at.call(-10, -7), at.call(-6.5, -5.5), at.call(-2, -11)], col.lightened(0.1), OUT, 0.9 * s)
	poly(ci, [at.call(4, -16), at.call(10, -7), at.call(6.5, -5.5), at.call(2, -11)], col.lightened(0.1), OUT, 0.9 * s)
	poly(ci, [at.call(-2.6, -17), at.call(2.6, -17), at.call(0, -11)], Color("f3efe0"))
	ci.draw_line(at.call(-5.6, -9), at.call(5.6, -9), Look.GOLD if d.stage >= 4 else OUT, 2.0 * s)
	ci.draw_line(at.call(0, -8), at.call(0, 0), col.darkened(0.25), 0.9 * s)
	oval(ci, at.call(0, -22.5), Vector2(5.7, 6.2) * s, OUT)
	oval(ci, at.call(0, -22.3), Vector2(5.0, 5.6) * s, skin)
	# hair cap and topknot
	var cap := []
	for i in 13: cap.append(at.call(cos(PI + i * PI / 12) * 5.8, -23.2 + sin(PI + i * PI / 12) * 5.8))
	if style == 2: cap.append_array([at.call(4.6, -21), at.call(1, -24), at.call(-4.6, -20.5)])
	else: cap.append_array([at.call(4.4, -23), at.call(0, -25.6), at.call(-4.4, -23)])
	poly(ci, cap, hair)
	if style != 3: oval(ci, at.call(0, -30), Vector2(2.6, 2.4) * s, hair)
	ci.draw_line(at.call(-3.8, -29), at.call(3.8, -30.2), Look.GOLD, 0.9 * s)
	for x: float in [-1.9, 1.9]: oval(ci, at.call(x, -21.8), Vector2(0.65, 0.95) * s, OUT)
	ci.draw_line(at.call(-0.9, -18.9), at.call(0.9, -18.9 - (0.3 if d.mood > 50 else -0.2)), skin.darkened(0.45), 0.6 * s)
	if d.stage >= 7: ci.draw_arc(at.call(0, -22), 10 * s, 0, TAU, 32, Look.GOLD, 0.9 * s, true)

static func enemy(ci: CanvasItem, kind: String) -> void:
	if kind == "Iron Lotus blade":
		person(ci, {"look": 37, "law": "", "stage": 0, "mood": 20})
		poly(ci, [Vector2(-5, -17), Vector2(5, -17), Vector2(9, 0), Vector2(-9, 0)], Color("4a4650"), OUT)
		ci.draw_line(Vector2(9, -4), Vector2(17, -22), Color("dfe6e8"), 2.0)
		oval(ci, Vector2(0, -21), Vector2(5, 3), Look.CINNABAR.darkened(0.3))
		return
	var c: Color = {"Ash wolf": Color("7a7c86"), "Stone boar": Color("8a6f58"), "Mist lynx": Color("c2d3d6")}[kind]
	var big := 1.25 if kind == "Stone boar" else 1.0
	for x: float in [-8, -4, 5, 9]: ci.draw_line(Vector2(x, -6), Vector2(x, 0), c.darkened(0.35), 2.6)
	oval(ci, Vector2(0, -9), Vector2(12, 7) * big, OUT)
	oval(ci, Vector2(0, -9), Vector2(11, 6) * big, c)
	oval(ci, Vector2(11, -14), Vector2(6.5, 5.5), OUT)
	oval(ci, Vector2(11, -14), Vector2(5.6, 4.6), c.lightened(0.08))
	poly(ci, [Vector2(8, -18), Vector2(9, -24), Vector2(12, -18)], c.darkened(0.15), OUT)
	ci.draw_polyline([Vector2(-11, -10), Vector2(-17, -15), Vector2(-19, -21)], c.darkened(0.1), 3.0, true)
	oval(ci, Vector2(13, -15), Vector2(1.3, 1.3), Look.CINNABAR)
	if kind == "Stone boar": ci.draw_line(Vector2(15, -11), Vector2(19, -16), Color("f3efe0"), 1.8)

static func node(ci: CanvasItem, kind: String, seed_: int, grown: bool) -> void:
	var k := float(seed_ * 37 % 100) / 100.0
	oval(ci, Vector2(0, 1), Vector2(11, 4), Color(0, 0.08, 0.1, 0.28))
	match kind:
		"tree":
			if not grown:
				oval(ci, Vector2(0, -2), Vector2(4, 3), Color("6d5138"))
				oval(ci, Vector2(0, -3), Vector2(3, 2), Color("b08a5c"))
				return
			ci.draw_line(Vector2(0, 0), Vector2(2 - k * 4, -16), Color("4d3b30"), 3.4)
			var base := Color("1f6f63").lerp(Color("2c5f86"), k)
			for b: Array in [[-7, -17, 9], [7, -19, 9], [0, -26, 10.5]]:
				var c := Vector2(b[0] + k * 2, b[1])
				oval(ci, c, Vector2(b[2] + 1.0, b[2] * 0.72 + 1.0), Color("c9a75a", 0.85))
				oval(ci, c, Vector2(b[2], b[2] * 0.72), base)
				oval(ci, c + Vector2(-1.5, -2), Vector2(b[2] * 0.62, b[2] * 0.36), base.lightened(0.2))
		"boulder":
			var h := 14.0 if grown else 4.0
			poly(ci, [Vector2(-10, 0), Vector2(-7, -h * 0.75), Vector2(-1, -h), Vector2(6, -h * 0.8), Vector2(11, 0)], Color("6d8a8a"), Color("c9a75a", 0.8), 1.0)
			if grown: poly(ci, [Vector2(-7, -10), Vector2(-1, -14), Vector2(1, -5), Vector2(-4, 0)], Color("93aeaa"))
		"crystal":
			for p: Array in [[-5, 9], [1, 18], [6, 11]]:
				var h: float = p[1] if grown else 3.0
				poly(ci, [Vector2(p[0] - 3, 0), Vector2(p[0] - 3, -h * 0.7), Vector2(p[0], -h), Vector2(p[0] + 3, -h * 0.7), Vector2(p[0] + 3, 0)], Color("7fd8d2"), Color("e8fbf4"), 0.9)

## Draws a room with its top-left tile corner on the origin.
static func room(ci: CanvasItem, r: Dictionary, ghost := false) -> void:
	var def: Dictionary = Data.ROOMS[r.type]
	var w: float = def.w * T
	var h: float = def.h * T
	var mat: Color = MAT[r.mat]
	var el := FengShui.element(r.type, r.mat)
	var open: bool = r.type in ["field", "garden", "yard", "altar", "tower"]
	if not r.done and not ghost:
		ci.draw_rect(Rect2(3, 3, w - 6, h - 6), Color("b99a63", 0.45))
		for i in int(def.w) + 1: ci.draw_line(Vector2(i * T, 4), Vector2(i * T, h - 4), Color(mat, 0.7), 2)
		for p: Vector2 in [Vector2(5, 5), Vector2(w - 5, 5), Vector2(5, h - 5), Vector2(w - 5, h - 5)]: ci.draw_line(p, p - Vector2(0, 14), mat, 4)
		return
	if r.type in ["field", "garden"]:
		_plot(ci, r, w, h)
		return
	ci.draw_rect(Rect2(2, 6, w - 4, h - 2), Color(0, 0.08, 0.1, 0.3))
	ci.draw_rect(Rect2(1, 1, w - 2, h - 2), mat.darkened(0.45))
	ci.draw_rect(Rect2(3, 3, w - 6, h - 9), mat.lightened(0.12))
	var rows := int(h / 11)
	for i in range(1, rows):
		var y := 3 + i * (h - 9) / rows
		ci.draw_line(Vector2(3, y), Vector2(w - 3, y), mat.darkened(0.12), 1)
		if r.mat != "timber":
			for x in range(int(8 + (i % 2) * 11), int(w - 4), 22): ci.draw_line(Vector2(x, y), Vector2(x, y + (h - 9) / rows), mat.darkened(0.12), 1)
	_furniture(ci, r.type, w, h)
	if not open: _roof(ci, w, ROOF[el])
	for p: Vector2 in [Vector2(5, h - 5), Vector2(w - 5, h - 5)]:
		ci.draw_line(p, p - Vector2(0, 15), Color("7d2f26") if not open else mat.darkened(0.4), 5)
		oval(ci, p - Vector2(0, 16), Vector2(3.4, 2.4), Look.GOLD)

static func _roof(ci: CanvasItem, w: float, col: Color) -> void:
	var top := []
	for i in 13:
		var u := i / 12.0
		top.append(Vector2(lerpf(-2, w + 2, u) * 1.0, 12 - pow(absf(u - 0.5) * 2, 3) * 6))
	var pts := [Vector2(w - 12, -16), Vector2(12, -16)]
	pts.append_array(top)
	poly(ci, pts, col, OUT, 1.4)
	for i in range(1, int(w / 9)):
		var u := i / (w / 9)
		ci.draw_line(Vector2(lerpf(14, w - 14, u), -15), Vector2(lerpf(2, w - 2, u), 11 - pow(absf(u - 0.5) * 2, 3) * 6), col.darkened(0.22), 1.4)
	ci.draw_line(Vector2(9, -16.5), Vector2(w - 9, -16.5), Look.GOLD, 3)
	ci.draw_polyline(PackedVector2Array(top), Look.GOLD, 1.6, true)

static func _plot(ci: CanvasItem, r: Dictionary, w: float, h: float) -> void:
	var field: bool = r.type == "field"
	ci.draw_rect(Rect2(1, 1, w - 2, h - 2), (MAT[r.mat] as Color).darkened(0.25))
	ci.draw_rect(Rect2(4, 4, w - 8, h - 8), Color("3b7f93") if field else Color("6a4f3a"))
	var g: float = r.growth
	for y in range(12, int(h - 3), 13):
		if field: ci.draw_line(Vector2(4, y + 5), Vector2(w - 4, y + 5), Color("9b8456"), 2)
		for x in range(11, int(w - 4), 11):
			if g < 0:
				if not field: oval(ci, Vector2(x, y), Vector2(2, 1), Color("4a3527"))
				continue
			var tall := 2.0 + g * 8
			var c := Color("5fae58").lerp(Look.GOLD if field else Color("6fd0d8"), g * g)
			ci.draw_line(Vector2(x, y + 2), Vector2(x - 2, y + 2 - tall), c, 1.8)
			ci.draw_line(Vector2(x, y + 2), Vector2(x + 2, y + 2 - tall), c, 1.8)
			if not field and g > 0.7: oval(ci, Vector2(x, y - tall + 1), Vector2(2.4, 2.4), Color("a9e4ff"))

static func _furniture(ci: CanvasItem, type: String, w: float, h: float) -> void:
	var c := Vector2(w / 2, h / 2)
	var wood := Color("6b4630")
	match type:
		"dorm":
			for x: float in [6, w - 34]:
				ci.draw_rect(Rect2(x, 30, 28, 46), wood)
				ci.draw_rect(Rect2(x + 2, 40, 24, 34), Color("2b6398"))
				ci.draw_rect(Rect2(x + 4, 32, 20, 8), Color("eee6d0"))
		"kitchen":
			ci.draw_rect(Rect2(w - 40, 22, 32, 20), Color("6c7473"))
			oval(ci, Vector2(w - 24, 27), Vector2(11, 6), Color("22282b"))
			oval(ci, Vector2(w - 24, 26), Vector2(8, 4), Color("efe7cf"))
			ci.draw_rect(Rect2(w - 30, 36, 12, 6), Color("f0a33f"))
			ci.draw_rect(Rect2(10, 26, 30, 14), wood)
		"hall":
			for r2: float in [30, 21, 12]: ci.draw_arc(c + Vector2(0, 6), r2, 0, TAU, 40, Color(Look.GOLD, 0.75), 1.5, true)
			for x: float in [-26, 26]: oval(ci, c + Vector2(x, 6), Vector2(9, 6), Color("8b3b30"))
			ci.draw_line(c + Vector2(0, 6), c + Vector2(0, -4), Color("f3efe0"), 1.4)
		"alchemy":
			oval(ci, c + Vector2(0, 12), Vector2(17, 7), Color(0, 0, 0, 0.3))
			for x: float in [-10, 10]: ci.draw_line(c + Vector2(x, 2), c + Vector2(x * 1.2, 14), Color("6d5a2c"), 4)
			oval(ci, c, Vector2(17, 13), Color("a98a4c"))
			oval(ci, c + Vector2(0, -7), Vector2(14, 5), Color("f0a33f"))
			oval(ci, c + Vector2(0, -8), Vector2(10, 3), Color("ffe08a"))
		"library":
			for x: float in [8, w - 36]:
				ci.draw_rect(Rect2(x, 18, 28, 26), wood)
				for i in 8: ci.draw_circle(Vector2(x + 5 + (i % 4) * 6, 25 + (i / 4) * 11), 2.6, Color("f0e6c8"))
			ci.draw_rect(Rect2(c.x - 18, h - 38, 36, 14), wood.lightened(0.1))
			ci.draw_rect(Rect2(c.x - 9, h - 36, 18, 9), Color("f0e6c8"))
		"yard":
			for x: float in [30, w - 30]:
				ci.draw_line(Vector2(x, 48), Vector2(x, 18), wood, 5)
				ci.draw_line(Vector2(x - 10, 27), Vector2(x + 10, 27), wood, 4)
				ci.draw_circle(Vector2(x, 15), 5, Color("d8c08a"))
			for i in 4: ci.draw_line(Vector2(c.x - 9 + i * 6, 14), Vector2(c.x - 11 + i * 6, 36), Color("dfe6e8"), 1.6)
		"tower":
			poly(ci, [Vector2(14, h - 8), Vector2(w - 14, h - 8), Vector2(w - 20, -12), Vector2(20, -12)], Color("66798a"), OUT, 1.4)
			poly(ci, [Vector2(8, -10), Vector2(w - 8, -10), Vector2(w / 2, -34)], Color("2b6398"), Look.GOLD, 1.6)
			ci.draw_circle(Vector2(w / 2, 6), 6, Color("8ff0ea"))
			ci.draw_circle(Vector2(w / 2, 6), 3, Color.WHITE)
		"altar":
			for i in 3:
				var q := 12.0 + i * 12
				ci.draw_rect(Rect2(q, q, w - q * 2, h - q * 2), Color("7f8d93").lightened(i * 0.09))
				ci.draw_rect(Rect2(q, q, w - q * 2, h - q * 2), Color(Look.GOLD, 0.7), false, 1.4)
			ci.draw_arc(c, 17, 0, TAU, 40, Color("2b6398"), 3, true)
			ci.draw_circle(c, 5, Look.CINNABAR)
			for p: Vector2 in [Vector2(8, 8), Vector2(w - 8, 8)]:
				ci.draw_line(p + Vector2(0, 8), p - Vector2(0, 20), Color("a98a4c"), 5)
				ci.draw_circle(p - Vector2(0, 22), 4, Color("8ff0ea"))

## A mineral-pigment peak: ochre foot, malachite flank, azurite crown, gold edge.
static func peak(ci: CanvasItem, k: int) -> void:
	var r := func(n: int) -> float: return float(hash(k * 31 + n) % 100) / 100.0
	var w: float = 21 + r.call(1) * 13
	var h: float = 34 + r.call(2) * 34
	var lean: float = (r.call(3) - 0.5) * 12
	var left := [Vector2(-w, 4), Vector2(-w * 0.72, -h * 0.34), Vector2(-w * 0.42, -h * 0.58), Vector2(-w * 0.2 + lean, -h * 0.93)]
	var right := [Vector2(lean + w * 0.12, -h), Vector2(w * 0.38, -h * 0.66), Vector2(w * 0.68, -h * 0.3), Vector2(w, 4)]
	var pts := PackedVector2Array(left + right)
	var cols := PackedColorArray()
	var crown := Color("1f5a93").lerp(Color("2a7f86"), r.call(4))
	for p in pts:
		var u := clampf(-p.y / h, 0, 1)
		cols.append(Color("b39a62").lerp(Color("37876a"), smoothstep(0.0, 0.4, u)).lerp(crown, smoothstep(0.5, 0.95, u)))
	ci.draw_polygon(pts, cols)
	poly(ci, [right[0], right[1], right[2], right[3], Vector2(w * 0.3, 4), Vector2(lean * 0.6 + w * 0.05, -h * 0.5)], Color(0.03, 0.16, 0.24, 0.32))
	pts.append(pts[0])
	ci.draw_polyline(pts.slice(0, 8), Color("dcb866"), 1.5, true)
	for i in 2:
		var x := -w * 0.35 + i * w * 0.32
		ci.draw_polyline([Vector2(x, 0), Vector2(x + 3, -h * 0.28), Vector2(x + 1 + lean * 0.4, -h * (0.5 + i * 0.12))], Color("dcb866", 0.55), 1.0, true)
