class_name Art
## Everything visible is drawn from shapes here, so the game ships no borrowed pictures. One tile = 32 units.

const T := 32.0
const OUT := Color("12303a")
const SKIN := [Color("f2d3b3"), Color("e3b78f"), Color("c99468"), Color("a87650")]
const HAIR := [Color("1d1b22"), Color("33262a"), Color("54382b"), Color("8d9196")]
const MAT := {"timber": Color("9c6b43"), "brick": Color("b05a42"), "stone": Color("8f9a93"), "bronze": Color("a98a4c"), "jade": Color("6fb79c")}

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

## Names of the atlas cells, in order. Each cell is 64x64 units at 3 pixels per unit, standing on (32, 54).
const CELLS := ["pine0", "pine1", "pine2", "oak0", "oak1", "autumn", "pale", "stump",
	"boulder0", "boulder1", "rubble", "crystal", "shard", "bush0", "bush1", "bush2",
	"tuft0", "tuft1", "tuft2", "tuft3", "reed", "pagoda", "blossom", "lion",
	"brazier", "basin", "fl_slate", "fl_jadeway", "fl_sand", "fl_carpet", "fl_timber", "fl_brick",
	"fl_stone", "fl_bronze", "fl_jade"]
const ATLAS_PATH := "res://art/atlas.png"
static var _atlas: Texture2D
static var _index := {}

static func atlas() -> Texture2D:
	if _atlas == null:
		_atlas = load(ATLAS_PATH)
		for i in CELLS.size(): _index[CELLS[i]] = Vector2(i % 8, i / 8) * 192.0
	return _atlas

static func sprite(ci: CanvasItem, name: String, at := Vector2.ZERO, k := 1.0, tint := Color.WHITE) -> void:
	var tex := atlas()
	ci.draw_texture_rect_region(tex, Rect2(at - Vector2(32, 54) * k, Vector2(64, 64) * k), Rect2(_index[name], Vector2(192, 192)), tint)

## One 32-unit floor tile with its top-left corner at `at`.
static func tile(ci: CanvasItem, name: String, at: Vector2) -> void:
	var tex := atlas()
	ci.draw_texture_rect_region(tex, Rect2(at, Vector2(T, T)), Rect2(_index[name] + Vector2(48, 48), Vector2(96, 96)))

static func node(ci: CanvasItem, kind: String, seed_: int, grown: bool, lush: bool) -> void:
	var h := hash(seed_ * 7 + 3)
	var k := 0.85 + (h % 40) / 100.0
	match kind:
		"tree":
			if not grown: sprite(ci, "stump")
			elif lush: sprite(ci, "pale", Vector2.ZERO, k)
			else: sprite(ci, ["pine0", "pine1", "pine2", "oak0", "pine0", "oak1", "autumn", "pine1"][h / 41 % 8], Vector2.ZERO, k)
		"boulder": sprite(ci, ["boulder0", "boulder1"][h % 2] if grown else "rubble")
		"crystal": sprite(ci, "crystal" if grown else "shard")

const CAP := {"wood": Color("5f7d4a"), "fire": Color("9a4038"), "earth": Color("94795a"), "metal": Color("8a7a9c"), "water": Color("4c7a94")}

## A wall seen from above and slightly south: lit cap, dark outline, face below when `face` > 0.
static func wall(ci: CanvasItem, r: Rect2, cap: Color, face := 0.0) -> void:
	if face > 0:
		ci.draw_rect(Rect2(r.position + Vector2(0, r.size.y), Vector2(r.size.x, face)), cap.darkened(0.58))
		for x in range(int(r.position.x) + 8, int(r.end.x), 16): ci.draw_rect(Rect2(x, r.end.y + 1, 1.5, face - 2), cap.darkened(0.72))
		ci.draw_rect(Rect2(r.position.x, r.end.y + face - 1.5, r.size.x, 1.5), Color("17110d"))
	ci.draw_rect(r, Color("1d1622"))
	var i := r.grow(-1.2)
	ci.draw_rect(i, cap)
	if r.size.x > r.size.y: ci.draw_rect(Rect2(i.position, Vector2(i.size.x, 1.8)), cap.lightened(0.38))
	else: ci.draw_rect(Rect2(i.position, Vector2(1.8, i.size.y)), cap.lightened(0.38))

## Draws a room with its top-left tile corner on the origin.
static func room(ci: CanvasItem, r: Dictionary, ghost := false) -> void:
	var def: Dictionary = Data.ROOMS[r.type]
	var w: float = def.w * T
	var h: float = def.h * T
	var mat: Color = MAT[r.mat]
	var cap: Color = CAP[FengShui.element(r.type, r.mat)]
	if not r.done and not ghost:
		ci.draw_rect(Rect2(3, 3, w - 6, h - 6), Color("8a6a3c", 0.55))
		for i in range(1, int(def.w)): ci.draw_line(Vector2(i * T, 4), Vector2(i * T, h - 4), Color(mat, 0.7), 2)
		for i in range(1, int(def.h)): ci.draw_line(Vector2(4, i * T), Vector2(w - 4, i * T), Color(mat, 0.4), 1.5)
		for p: Vector2 in [Vector2(5, 6), Vector2(w - 5, 6), Vector2(5, h - 5), Vector2(w - 5, h - 5)]: ci.draw_line(p, p - Vector2(0, 12), mat, 4)
		return
	if r.type in ["field", "garden"]:
		_plot(ci, r, w, h)
		return
	for y in def.h:
		for x in def.w: tile(ci, "fl_" + r.mat, Vector2(x, y) * T)
	if r.type in ["yard", "altar", "tower"]:
		ci.draw_rect(Rect2(1, 1, w - 2, h - 2), Color("1d1622"), false, 2)
		ci.draw_rect(Rect2(3, 3, w - 6, h - 6), cap, false, 3)
		_furniture(ci, r.type, w, h)
		return
	for i in 4: ci.draw_rect(Rect2(6, 16, w - 12, 3 + i * 3), Color(0, 0, 0, 0.09))
	_furniture(ci, r.type, w, h)
	wall(ci, Rect2(0, -3, w, 8), cap, 12)
	wall(ci, Rect2(0, 4, 7, h - 4), cap)
	wall(ci, Rect2(w - 7, 4, 7, h - 4), cap)
	var door := 26.0
	wall(ci, Rect2(0, h - 8, (w - door) / 2, 8), cap)
	wall(ci, Rect2((w + door) / 2, h - 8, (w - door) / 2, 8), cap)
	for x: float in [(w - door) / 2, (w + door) / 2]:
		ci.draw_rect(Rect2(x - 3, h - 11, 6, 12), Color("1d1622"))
		ci.draw_rect(Rect2(x - 2, h - 10, 4, 9), Color("c0903f"))

static func _plot(ci: CanvasItem, r: Dictionary, w: float, h: float) -> void:
	var field: bool = r.type == "field"
	ci.draw_rect(Rect2(1, 1, w - 2, h - 2), (MAT[r.mat] as Color).darkened(0.25))
	ci.draw_rect(Rect2(4, 4, w - 8, h - 8), Color("3f6470") if field else Color("4a3522"))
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
