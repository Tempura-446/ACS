class_name RelicArt
extends Control
## Paintings of the things there is only one of. Each is drawn round (0, 0), about fifty units each way.

const L := Color("2b1614")
const GLOW := {"snowless": "a9d4ff", "argument": "ffb066", "lastgate": "ffd987", "borrowed": "9ff0cf", "riversong": "86e0d8", "ninefold": "ffd0c8", "eelskin": "8fa8ff", "nobody": "a7a0c0", "firstbell": "ffd46a", "unfinished": "c9b6ff", "drunkard": "ffb26b", "boneglass": "c4f0ff",
	"dragonling": "8fd0ff", "ninetail": "ffc7a0", "embers": "ff8a5a", "cauldron": "ffb45e", "banner": "dfe6f5", "waterclock": "8fe6ff", "seed": "a8f08c", "blankbook": "fff2c4"}
const FORMS := {"dragon": "dragonling", "fox": "ninetail", "bird": "embers"}

var id := ""
var kind := ""
var age := 0
var dim := false

static func make(g: Dictionary, what: String, px := 72.0, shade := false) -> RelicArt:
	var r := RelicArt.new()
	r.id = what
	r.kind = Relics.def(g, what).get("kind", "sword")
	r.age = Relics.grade_of(Relics.entry(g, what))
	r.dim = shade
	r.custom_minimum_size = Vector2(px, px)
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

static func picture(what: String, form: String, step: int) -> Texture2D:
	var made := Pictures.find("relics/" + (what if what not in FORMS.values() else "%s-%d" % [what, step]), Vector2i(112, 112)) if GLOW.has(what) else null
	if made: return made
	if not GLOW.has(what):
		made = Pictures.find("relics/made-" + form, Vector2i(112, 112))
		if made: return made
	var key := "relic/%s/%s/%d" % [what if GLOW.has(what) else "made", form, step]
	return Studio.me.paint(key, Vector2i(112, 112), Vector2(56, 56), 1.0, func(ci: CanvasItem) -> void: scene(ci, what, form, step), false)

## A legendary beast as it walks on the map.
static func walker(form: String, step: int) -> Texture2D:
	var made := Pictures.find("beasts/%s-%d" % [form, step], Vector2i(128, 96))
	if made: return made
	return Studio.me.paint("greatbeast/%s/%d" % [form, step], Vector2i(128, 96), Vector2(58, 82), 0.5 + 0.085 * step, func(ci: CanvasItem) -> void:
		Art.oval(ci, Vector2(2, 1), Vector2(32, 9.5), Color(0.05, 0.03, 0.05, 0.42))
		ci.draw_set_transform(Vector2(0, -34))
		beast(ci, form, step))

func _draw() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	draw_rect(Rect2(Vector2.ZERO, size), Look.INK)
	draw_texture_rect(picture(id, kind, age), Rect2(Vector2(2, 2), size - Vector2(4, 4)), false, Color(0.34, 0.32, 0.4) if dim else Color.WHITE)
	var myth := Relics.is_myth(id)
	var edge := Look.LINE if dim else (Look.MYTH if myth else Look.GOLD)
	draw_rect(Rect2(Vector2(0.75, 0.75), size - Vector2(1.5, 1.5)), edge, false, 1.5)
	if not dim and size.x >= 44.0:
		draw_rect(Rect2(Vector2(3.0, 3.0), size - Vector2(6.0, 6.0)), Color(edge, 0.38), false, 0.9)
		var arm := clampf(size.x * 0.13, 5.0, 11.0)
		for corner: Array in [
			[Vector2(2.0, 2.0), Vector2(1, 1)],
			[Vector2(size.x - 2.0, 2.0), Vector2(-1, 1)],
			[Vector2(2.0, size.y - 2.0), Vector2(1, -1)],
			[Vector2(size.x - 2.0, size.y - 2.0), Vector2(-1, -1)]
		]:
			var p: Vector2 = corner[0]
			var s: Vector2 = corner[1]
			draw_polyline(PackedVector2Array([p + Vector2(s.x * arm, 0), p, p + Vector2(0, s.y * arm)]), edge, 1.8)
			if myth:
				var q := p + Vector2(s.x * 4.5, s.y * 4.5)
				Art.poly(self, [q + Vector2(0, -1.8), q + Vector2(1.8, 0), q + Vector2(0, 1.8), q + Vector2(-1.8, 0)], Color("fff7cf"))

static func scene(ci: CanvasItem, what: String, form: String, step: int) -> void:
	var glow := Color(GLOW.get(what, "ffcf8a"))
	var deep := Color("120e1a").lerp(glow.darkened(0.68), 0.25)
	ci.draw_rect(Rect2(-56, -56, 112, 112), deep)
	# Layered twilight wash & radiant spiritual halo
	for i in 6:
		var band_y := -56.0 + float(i) * 18.8
		ci.draw_rect(Rect2(-56, band_y, 112, 19.5), deep.lerp(glow.darkened(0.45), float(i) / 6.0 * 0.35))
	Painter.soft(ci, Vector2(0, -2), Vector2(60, 60), glow.darkened(0.22), 0.58)
	Painter.soft(ci, Vector2(0, 2), Vector2(38, 38), glow, 0.44)
	if GLOW.has(what) and Relics.is_myth(what):
		for i in 24:
			var a := i * TAU / 24.0
			ci.draw_line(Vector2.from_angle(a) * 35.0, Vector2.from_angle(a) * (51.0 if i % 2 else 46.0), Color(glow, 0.48), 1.4, true)
		ci.draw_arc(Vector2.ZERO, 44.5, 0, TAU, 56, Color(glow, 0.56), 1.4, true)
		ci.draw_arc(Vector2.ZERO, 40.5, 0, TAU, 48, Color(glow.lightened(0.35), 0.30), 0.9, true)
	elif what in FORMS.values():
		# Delicate celestial cloud-compass ring behind the Great Beast portrait
		ci.draw_arc(Vector2(0, 2), 43.0, 0, TAU, 48, Color(glow, 0.34), 1.1, true)
		for i in 12:
			var a := i * TAU / 12.0
			ci.draw_line(Vector2(0, 2) + Vector2.from_angle(a) * 40.5, Vector2(0, 2) + Vector2.from_angle(a) * 45.5, Color(glow.lightened(0.3), 0.38), 1.1, true)
	# Drifting Shan-Shui cloud bands along the foot.
	for i in 4:
		Painter.soft(ci, Vector2(-42 + i * 28, 49 + (i % 2) * 5), Vector2(27, 9), glow.lightened(0.32), 0.38)
	match what:
		"snowless": _sword(ci, Color("c3d2e2"), Color("6f8197"), Color("38425a"), 7.5, true)
		"argument": _hammer(ci)
		"lastgate": _spear(ci, Color("d9dee6"), Color("b4412f"))
		"borrowed": _fan(ci, Color("e9f4ec"), Color("3f9c86"))
		"riversong": _flute(ci)
		"ninefold": _robe(ci, Color("f0ece6"), Color("c3b9b6"), "tears")
		"eelskin": _robe(ci, Color("2d3560"), Color("171a35"), "scales")
		"nobody": _robe(ci, Color("6d6877"), Color("3f3c4b"), "hood")
		"firstbell": _bell(ci)
		"unfinished": _brush(ci)
		"drunkard": _gourd(ci)
		"boneglass": _mirror(ci)
		"dragonling", "ninetail", "embers":
			var sc := 0.90 + step * 0.045
			ci.draw_set_transform(Vector2(0, 8), 0, Vector2(sc, sc))
			beast(ci, form, step)
			ci.draw_set_transform(Vector2.ZERO)
		"cauldron": _cauldron(ci)
		"banner": _banner(ci)
		"waterclock": _clock(ci)
		"seed": _seed(ci)
		"blankbook": _book(ci)
		_:
			match form:
				"sword": _sword(ci, Color("ffe2b0"), Color("b98a4a"), Color("6e2f26"), 7, false)
				"hammer": _hammer(ci)
				"spear": _spear(ci, Color("ffe2b0"), Color("4d7fb0"))
				"fan": _fan(ci, Color("fbe8cd"), Color("b4522f"))
				"robe": _robe(ci, Color("b4632f"), Color("7a3a20"), "")
				"mail": _robe(ci, Color("a98a55"), Color("63492c"), "scales")
				_: _robe(ci, Color("3d5a78"), Color("22354d"), "hood")
	for i in 9:
		var p := Vector2.from_angle(i * 2.4) * (35 + (i * 7) % 15)
		ci.draw_circle(p, 0.9 + (i % 3) * 0.35, Color(glow.lightened(0.5), 0.78), true, -1, true)

static func _tilt(ci: CanvasItem, deg: float, at := Vector2.ZERO) -> void:
	ci.draw_set_transform(at, deg_to_rad(deg))

static func _sword(ci: CanvasItem, steel: Color, shade: Color, grip: Color, w: float, plain: bool) -> void:
	_tilt(ci, 38)
	Art.poly(ci, [Vector2(-w / 2, 16), Vector2(-w / 2, -40), Vector2(0, -52), Vector2(w / 2, -40), Vector2(w / 2, 16)], steel, L, 1.4)
	Art.poly(ci, [Vector2(0, 16), Vector2(0, -51), Vector2(w / 2 - 0.4, -40), Vector2(w / 2 - 0.4, 16)], shade)
	ci.draw_line(Vector2(-1.4, 12), Vector2(-1.4, -42), Color(1, 1, 1, 0.75), 1.2, true)
	if plain: for y: int in [-30, -14, 4]: ci.draw_line(Vector2(-3, y), Vector2(3, y - 4), Color(shade.darkened(0.2), 0.7), 0.9, true)
	Painter.shape(ci, [Vector2(-13, 15), Vector2(0, 18), Vector2(13, 15), Vector2(11, 21), Vector2(0, 22), Vector2(-11, 21)], Color("d9a950") if not plain else Color("8d949e"), L, 1.3)
	ci.draw_rect(Rect2(-2.6, 21, 5.2, 20), grip)
	for y in range(23, 41, 4): ci.draw_line(Vector2(-2.6, y), Vector2(2.6, y + 2.5), grip.lightened(0.35), 1.1, true)
	Art.oval(ci, Vector2(0, 43), Vector2(4.4, 3.6), Color("d9a950") if not plain else Color("8d949e"))
	Painter.brush(ci, [Vector2(0, 45), Vector2(-7, 50), Vector2(-3, 57), Vector2(-10, 62)], Color("c23f34") if not plain else Color("dfe9f5"), 3)
	_tilt(ci, 0)
	if plain:
		for i in 6: _flake(ci, Vector2(-38 + i * 15, -34 + (i * 23) % 58), 2.6 + i % 2)

static func _flake(ci: CanvasItem, p: Vector2, r: float) -> void:
	for i in 3: ci.draw_line(p - Vector2.from_angle(i * PI / 3) * r, p + Vector2.from_angle(i * PI / 3) * r, Color(1, 1, 1, 0.85), 0.9, true)

static func _hammer(ci: CanvasItem) -> void:
	_tilt(ci, 32)
	ci.draw_rect(Rect2(-3.6, -20, 7.2, 68), Color("5a3622"))
	ci.draw_rect(Rect2(-3.6, -20, 2.2, 68), Color("8a5a38"))
	for y: int in [14, 22, 30]: ci.draw_rect(Rect2(-4.4, y, 8.8, 3), Color("c4913f"))
	Art.poly(ci, [Vector2(-30, -42), Vector2(-3, -44), Vector2(-3, -16), Vector2(-30, -18), Vector2(-34, -30)], Color("6d737e"), L, 1.5)
	Art.poly(ci, [Vector2(3, -44), Vector2(28, -40), Vector2(33, -30), Vector2(28, -20), Vector2(3, -16)], Color("b0582e"), L, 1.5)
	Art.poly(ci, [Vector2(-28, -40), Vector2(-4, -42), Vector2(-4, -34), Vector2(-31, -33)], Color("a5adba"))
	Art.poly(ci, [Vector2(4, -42), Vector2(26, -38), Vector2(30, -33), Vector2(4, -34)], Color("ec9150"))
	Art.poly(ci, [Vector2(-4, -46), Vector2(4, -46), Vector2(4, -14), Vector2(-4, -14)], Color("e0b055"), L, 1.2)
	ci.draw_arc(Vector2(-17, -27), 4, 0.4, 5.4, 12, Color("363b45"), 1.6, true)
	ci.draw_arc(Vector2(16, -27), 4, 3.5, 8.6, 12, Color("5c2413"), 1.6, true)
	_tilt(ci, 0)

static func _spear(ci: CanvasItem, steel: Color, tassel: Color) -> void:
	# The gate it kept, far off in the haze.
	for x: float in [-41.0, 34.0]:
		ci.draw_rect(Rect2(x, -30, 7, 78), Color("4d2e28"))
		ci.draw_rect(Rect2(x, -30, 2.4, 78), Color("8a5545"))
	ci.draw_rect(Rect2(-46, -24, 92, 5), Color("6b4034"))
	Art.poly(ci, [Vector2(-54, -31), Vector2(-46, -36), Vector2(-34, -45), Vector2(34, -45), Vector2(46, -36), Vector2(54, -31), Vector2(40, -30), Vector2(-40, -30)], Color("3d5266"), L, 1.2)
	for i in 11: ci.draw_line(Vector2(-33 + i * 6.6, -44), Vector2(-42 + i * 8.4, -31), Color("668199"), 1, true)
	_tilt(ci, 24)
	ci.draw_rect(Rect2(-2, -22, 4, 82), Color("6a4028"))
	ci.draw_rect(Rect2(-2, -22, 1.4, 82), Color("a87650"))
	ci.draw_rect(Rect2(-2.6, 8, 5.2, 14), Color("40261a"))
	for s: float in [-1.0, 1.0]: for i in 3: Painter.brush(ci, [Vector2(0, -20), Vector2(s * (5 + i * 3), -13 + i), Vector2(s * (7 + i * 3), -2 + i * 3)], tassel.lightened(0.1 * i), 4)
	Painter.shape(ci, [Vector2(0, -54), Vector2(6.5, -36), Vector2(4, -24), Vector2(-4, -24), Vector2(-6.5, -36)], steel, L, 1.4)
	Art.poly(ci, [Vector2(0, -52), Vector2(5.4, -36), Vector2(3.4, -25), Vector2(0, -25)], steel.darkened(0.28))
	ci.draw_rect(Rect2(-4, -25, 8, 4), Color("d8a94c"))
	_tilt(ci, 0)

static func _fan(ci: CanvasItem, paper: Color, ink: Color) -> void:
	var foot := Vector2(0, 34)
	var a0 := -PI + 0.42
	var step := (PI - 0.84) / 8.0
	for i in 8:
		var a := a0 + i * step
		var pts := [foot + Vector2.from_angle(a) * 24, foot + Vector2.from_angle(a) * 66, foot + Vector2.from_angle(a + step / 2) * 68, foot + Vector2.from_angle(a + step) * 66, foot + Vector2.from_angle(a + step) * 24]
		Art.poly(ci, pts, paper if i % 2 else paper.darkened(0.1), L, 0.9)
	for k in 3:
		var arc := PackedVector2Array()
		for i in 30: arc.append(foot + Vector2.from_angle(a0 + 0.1 + (PI - 1.04) * i / 29.0) * (40 + k * 8 + sin(i * 0.8 + k) * 2.4))
		ci.draw_polyline(arc, Color(ink, 0.85 - k * 0.18), 2.2 - k * 0.4, true)
	for i in 9: ci.draw_line(foot, foot + Vector2.from_angle(a0 + i * step) * 26, Color("6b3a24"), 2.6, true)
	ci.draw_circle(foot, 3.6, Color("e4b557"), true, -1, true)
	for i in 3: Painter.brush(ci, [Vector2(-52 + i * 8, -34 + i * 9), Vector2(-30, -42 + i * 9), Vector2(-22 + i * 4, -36 + i * 7), Vector2(-28, -34 + i * 8)], Color(1, 1, 1, 0.5), 2)

static func _flute(ci: CanvasItem) -> void:
	for i in 4: ci.draw_arc(Vector2(0, 40), 16 + i * 12, PI + 0.25, TAU - 0.25, 30, Color("9be8e0", 0.5 - i * 0.1), 1.6, true)
	_tilt(ci, -28)
	Painter.shape(ci, [Vector2(-50, -4), Vector2(-20, -5), Vector2(20, -5), Vector2(50, -4), Vector2(50, 4), Vector2(20, 5), Vector2(-20, 5), Vector2(-50, 4)], Color("5fae9c"), L, 1.4)
	ci.draw_line(Vector2(-47, -2.4), Vector2(47, -2.4), Color("c6f3e2"), 1.7, true)
	ci.draw_line(Vector2(-47, 3), Vector2(47, 3), Color("2f7168"), 1.7, true)
	for x: int in [-38, -14, 24, 40]: ci.draw_rect(Rect2(x, -5.2, 3.4, 10.4), Color("d9b45a"))
	for i in 6: Art.oval(ci, Vector2(-6 + i * 5.4 if i else -28.0, 0), Vector2(1.5, 1.8), Color("123632"))
	Painter.brush(ci, [Vector2(46, 4), Vector2(50, 14), Vector2(44, 22), Vector2(50, 34)], Color("e6e2c8"), 3)
	_tilt(ci, 0)

static func _robe(ci: CanvasItem, col: Color, shade: Color, how: String) -> void:
	ci.draw_line(Vector2(-46, -28), Vector2(46, -28), Color("7c4c30"), 3, true)
	var body := [Vector2(-14, -34), Vector2(-46, -27), Vector2(-49, 6), Vector2(-34, 8), Vector2(-26, -8), Vector2(-24, 22), Vector2(-31, 47), Vector2(0, 50), Vector2(31, 47), Vector2(24, 22), Vector2(26, -8), Vector2(34, 8), Vector2(49, 6), Vector2(46, -27), Vector2(14, -34)]
	Art.poly(ci, body, col, L, 1.5)
	Art.poly(ci, [Vector2(4, -30), Vector2(26, -26), Vector2(26, -8), Vector2(24, 22), Vector2(31, 46), Vector2(8, 49)], shade.lerp(col, 0.45))
	for x: float in [-17.0, -8.0, 14.0, 20.0]: Painter.brush(ci, [Vector2(x * 0.8, 10), Vector2(x, 28), Vector2(x * 1.25, 46)], Color(shade, 0.85), 2)
	for s: float in [-1.0, 1.0]: Painter.brush(ci, [Vector2(s * 44, -22), Vector2(s * 38, -8), Vector2(s * 40, 4)], Color(shade, 0.8), 2)
	if how == "scales":
		for y in 9:
			for x in 7:
				var p := Vector2(-21 + x * 7 + (y % 2) * 3.5, -24 + y * 7.6)
				if absf(p.x) < 23 + maxf(0, p.y - 20) * 0.2: ci.draw_arc(p, 3.7, 0.1, PI - 0.1, 8, col.lightened(0.3 if (x + y) % 3 else 0.6), 1.2, true)
	Painter.brush(ci, [Vector2(-9, -34), Vector2(0, -12), Vector2(6, 4)], col.lightened(0.5), 5)
	Painter.brush(ci, [Vector2(9, -34), Vector2(2, -16), Vector2(-5, 4)], col.lightened(0.35), 5)
	Art.poly(ci, [Vector2(-25, 3), Vector2(25, 3), Vector2(24, 11), Vector2(-24, 11)], Color("a3352c") if how == "tears" else (Color("d7ac52") if how == "scales" else Color("5c3d30")), L, 1)
	if how == "tears":
		for p: Vector2 in [Vector2(-38, -14), Vector2(37, -8), Vector2(-16, -20), Vector2(17, -14), Vector2(-15, 21), Vector2(4, 28), Vector2(18, 24), Vector2(-20, 39), Vector2(12, 41)]:
			ci.draw_line(p + Vector2(-3, -3.6), p + Vector2(3, 3.6), Color("b92f2a"), 1.7, true)
			for k: float in [-0.7, 0.0, 0.7]: ci.draw_line(p + Vector2(3, 3.6) * k + Vector2(-1.9, 1.5), p + Vector2(3, 3.6) * k + Vector2(1.9, -1.5), Color("d6504a"), 1, true)
	elif how == "scales":
		Painter.stroke(ci, [Vector2(-50, 24), Vector2(-40, 18), Vector2(-42, 30), Vector2(-32, 22)], Color("bcd0ff"), 1.7)
		Painter.stroke(ci, [Vector2(50, -40), Vector2(41, -34), Vector2(45, -46), Vector2(34, -40)], Color("bcd0ff"), 1.7)
	elif how == "hood":
		Painter.shape(ci, [Vector2(0, -52), Vector2(17, -42), Vector2(16, -26), Vector2(0, -20), Vector2(-16, -26), Vector2(-17, -42)], col.darkened(0.08), L, 1.5)
		Painter.shape(ci, [Vector2(0, -46), Vector2(11, -38), Vector2(10, -27), Vector2(0, -23), Vector2(-10, -27), Vector2(-11, -38)], Color("120f18"))

static func _bell(ci: CanvasItem) -> void:
	ci.draw_arc(Vector2(0, -36), 7, 0, TAU, 20, Color("e8b850"), 3.4, true)
	Painter.shape(ci, [Vector2(0, -32), Vector2(16, -27), Vector2(21, -4), Vector2(25, 22), Vector2(31, 32), Vector2(0, 37), Vector2(-31, 32), Vector2(-25, 22), Vector2(-21, -4), Vector2(-16, -27)], Color("b9832e"), L, 1.6)
	Painter.shape(ci, [Vector2(-3, -29), Vector2(-14, -24), Vector2(-17, -2), Vector2(-21, 23), Vector2(-10, 31), Vector2(-6, 0)], Color("f0c561"))
	Painter.shape(ci, [Vector2(8, -28), Vector2(15, -24), Vector2(19, -2), Vector2(24, 28), Vector2(14, 31), Vector2(12, 0)], Color("83551d"))
	for y: int in [-15, 14]: Painter.stroke(ci, [Vector2(-19 - (y + 15) * 0.13, y), Vector2(0, y + 5), Vector2(19 + (y + 15) * 0.13, y)], Color("6a4015"), 1.8)
	for i in 5: ci.draw_circle(Vector2(-14 + i * 7, 4 - absf(i - 2) * 1.2), 2, Color("ffe49a"), true, -1, true)
	Art.oval(ci, Vector2(0, 34), Vector2(28, 4.5), Color("3a1f0c"))
	for s: float in [-1.0, 1.0]: for i in 3: ci.draw_arc(Vector2(s * 26, 6), 10 + i * 6, -0.6 if s > 0 else PI - 0.6, 0.6 if s > 0 else PI + 0.6, 12, Color("ffe49a", 0.8 - i * 0.2), 1.8, true)

static func _brush(ci: CanvasItem) -> void:
	Painter.brush(ci, [Vector2(-48, 34), Vector2(-30, 22), Vector2(-16, 40), Vector2(2, 26), Vector2(12, 34)], Color("201a34"), 9)
	Painter.brush(ci, [Vector2(-46, 32), Vector2(-30, 21), Vector2(-16, 37), Vector2(0, 26)], Color("7d63c4", 0.7), 3)
	_tilt(ci, 34, Vector2(8, 4))
	ci.draw_rect(Rect2(-3, -48, 6, 56), Color("5f7d4d"))
	ci.draw_rect(Rect2(-3, -48, 2, 56), Color("a9c97e"))
	for y: int in [-34, -16]: ci.draw_rect(Rect2(-3.6, y, 7.2, 2.4), Color("3f5733"))
	ci.draw_rect(Rect2(-4.4, 6, 8.8, 5), Color("e0b153"))
	Painter.shape(ci, [Vector2(-4.4, 11), Vector2(4.4, 11), Vector2(6, 21), Vector2(1, 36), Vector2(-5, 21)], Color("f2ead8"), L, 1.2)
	Painter.shape(ci, [Vector2(-4, 24), Vector2(5, 23), Vector2(1, 37)], Color("251d3d"))
	ci.draw_arc(Vector2(0, -51), 3.4, 0, TAU, 14, Color("c2403a"), 1.6, true)
	_tilt(ci, 0)

static func _gourd(ci: CanvasItem) -> void:
	Painter.shape(ci, [Vector2(0, -34), Vector2(12, -29), Vector2(14, -17), Vector2(9, -7), Vector2(24, 6), Vector2(27, 26), Vector2(14, 42), Vector2(-14, 42), Vector2(-27, 26), Vector2(-24, 6), Vector2(-9, -7), Vector2(-14, -17), Vector2(-12, -29)], Color("c4702c"), L, 1.6)
	Painter.shape(ci, [Vector2(-3, -31), Vector2(-10, -26), Vector2(-10, -15), Vector2(-5, -13), Vector2(-4, -24)], Color("ffc877"))
	Painter.shape(ci, [Vector2(-8, 0), Vector2(-20, 10), Vector2(-21, 26), Vector2(-14, 32), Vector2(-12, 14)], Color("ffbd66"))
	Painter.shape(ci, [Vector2(16, 6), Vector2(24, 14), Vector2(23, 30), Vector2(12, 39), Vector2(16, 24)], Color("8d4417"))
	Art.poly(ci, [Vector2(-4, -42), Vector2(4, -42), Vector2(5, -33), Vector2(-5, -33)], Color("7a3b22"), L, 1.2)
	Painter.brush(ci, [Vector2(-14, -8), Vector2(0, -4), Vector2(14, -8)], Color("b52f2a"), 5)
	Painter.brush(ci, [Vector2(10, -6), Vector2(20, 2), Vector2(17, 14), Vector2(25, 24)], Color("d8473d"), 3)
	for i in 3: Painter.brush(ci, [Vector2(3 + i, -42), Vector2(12 + i * 5, -48 + i * 4), Vector2(20 + i * 7, -44 + i * 5), Vector2(28 + i * 5, -50 + i * 8)], Color(1, 0.93, 0.8, 0.55), 2.4)

static func _mirror(ci: CanvasItem) -> void:
	for i in 8: ci.draw_circle(Vector2.from_angle(i * TAU / 8) * 33 + Vector2(0, -4), 5.4, Color("7b8f8a"), true, -1, true)
	ci.draw_circle(Vector2(0, -4), 33, Color("4d615d"), true, -1, true)
	ci.draw_circle(Vector2(0, -4), 29, Color("9ab1a7"), true, -1, true)
	ci.draw_circle(Vector2(0, -4), 25, Color("20384c"), true, -1, true)
	Painter.soft(ci, Vector2(-5, -8), Vector2(22, 22), Color("d7f6ff"), 0.9)
	# A face, not quite yours.
	Painter.shape(ci, [Vector2(0, -20), Vector2(9, -13), Vector2(8, 0), Vector2(0, 8), Vector2(-8, 0), Vector2(-9, -13)], Color("eefaff", 0.55))
	for s: float in [-1.0, 1.0]: Painter.stroke(ci, [Vector2(s * 2, -7), Vector2(s * 4.4, -8.4), Vector2(s * 7, -7)], Color("183044", 0.85), 1.3)
	Painter.stroke(ci, [Vector2(-3, 1.6), Vector2(0, 2.6), Vector2(3, 1.6)], Color("183044", 0.75), 1.1)
	ci.draw_line(Vector2(9, -26), Vector2(20, -12), Color(1, 1, 1, 0.8), 2, true)
	ci.draw_rect(Rect2(-4, 28, 8, 20), Color("4d615d"))
	Painter.brush(ci, [Vector2(0, 47), Vector2(-5, 52), Vector2(1, 58)], Color("c23f34"), 4)

static func _cauldron(ci: CanvasItem) -> void:
	for x: float in [-21.0, 0.0, 21.0]: Painter.shape(ci, [Vector2(x - 5, 20), Vector2(x + 5, 20), Vector2(x + 3, 38), Vector2(x + 6, 45), Vector2(x - 6, 45), Vector2(x - 3, 38)], Color("3c5a4c"), L, 1.3)
	Painter.shape(ci, [Vector2(-32, -8), Vector2(32, -8), Vector2(34, 8), Vector2(24, 26), Vector2(0, 30), Vector2(-24, 26), Vector2(-34, 8)], Color("5a7f68"), L, 1.6)
	Painter.shape(ci, [Vector2(-29, -4), Vector2(-18, -4), Vector2(-19, 16), Vector2(-24, 20), Vector2(-31, 8)], Color("a5cda6"))
	Painter.shape(ci, [Vector2(20, -4), Vector2(30, -4), Vector2(31, 8), Vector2(22, 23), Vector2(14, 25)], Color("34513f"))
	for s: float in [-1.0, 1.0]: ci.draw_arc(Vector2(s * 26, -16), 8, PI, TAU, 14, Color("8fb091"), 4, true)
	Art.poly(ci, [Vector2(-36, -12), Vector2(36, -12), Vector2(34, -5), Vector2(-34, -5)], Color("d6a94e"), L, 1.3)
	# A patient old face in the bronze.
	for s: float in [-1.0, 1.0]:
		Painter.stroke(ci, [Vector2(s * 4, 5), Vector2(s * 9, 2.4), Vector2(s * 14, 5)], Color("16251d"), 2)
		Painter.stroke(ci, [Vector2(s * 3, -1), Vector2(s * 9, -3), Vector2(s * 15, 0)], Color("cfe6c0"), 1.4)
	Painter.stroke(ci, [Vector2(-8, 14), Vector2(0, 18), Vector2(8, 14)], Color("16251d"), 1.8)
	for i in 4: Painter.brush(ci, [Vector2(-15 + i * 10, -14), Vector2(-20 + i * 11, -26), Vector2(-9 + i * 10, -36), Vector2(-16 + i * 11, -49)], Color(1, 0.9, 0.7, 0.55), 5)

static func _banner(ci: CanvasItem) -> void:
	for i in 3: Painter.shape(ci, [Vector2(-54 + i * 30, 44), Vector2(-40 + i * 34, 8 - i * 7), Vector2(-24 + i * 36, 44)], Color("8d98b4", 0.35 + i * 0.12))
	ci.draw_rect(Rect2(-27, -50, 4, 98), Color("5e4636"))
	ci.draw_rect(Rect2(-27, -50, 1.4, 98), Color("a98364"))
	ci.draw_circle(Vector2(-25, -51), 4, Color("d9b45a"), true, -1, true)
	Painter.shape(ci, [Vector2(-23, -44), Vector2(-2, -48), Vector2(18, -41), Vector2(40, -45), Vector2(35, -24), Vector2(42, -4), Vector2(38, 10), Vector2(18, 13), Vector2(-3, 6), Vector2(-23, 10)], Color("edeae0"), L, 1.5)
	for i in 3: Painter.brush(ci, [Vector2(-6 + i * 17, -44), Vector2(-9 + i * 17, -22), Vector2(-3 + i * 17, 8)], Color("aeb0bd", 0.9), 3.5)
	# What is behind it: nothing, very precisely.
	ci.draw_arc(Vector2(9, -18), 12, 0.5, TAU - 0.2, 26, Color("6a708c"), 2.2, true)

static func _clock(ci: CanvasItem) -> void:
	for i in 3:
		var y := 26 - i * 21
		var w := 27 - i * 5
		Painter.shape(ci, [Vector2(-w, y - 9), Vector2(w, y - 9), Vector2(w - 4, y + 8), Vector2(-w + 4, y + 8)], Color("37708c").lightened(i * 0.08), L, 1.4)
		Painter.shape(ci, [Vector2(-w + 3, y - 6), Vector2(-w + 9, y - 6), Vector2(-w + 9, y + 5), Vector2(-w + 6, y + 5)], Color("9fdcee"))
		Art.oval(ci, Vector2(0, y - 9), Vector2(w, 5), Color("d6b25c"))
		Art.oval(ci, Vector2(0, y - 9), Vector2(w - 3, 3.4), Color("c9f6ff"))
	for i in 5: Painter.shape(ci, [Vector2(20 - (i % 2) * 40, -26 + i * 14 - 5), Vector2(23 - (i % 2) * 40, -26 + i * 14 + 1), Vector2(20 - (i % 2) * 40, -26 + i * 14 + 4), Vector2(17 - (i % 2) * 40, -26 + i * 14 + 1)], Color("e8fcff"))
	ci.draw_circle(Vector2(0, -40), 8, Color("fdf6d8"), true, -1, true)
	ci.draw_line(Vector2(0, -40), Vector2(0, -46), Color("37505e"), 1.6, true)
	ci.draw_line(Vector2(0, -40), Vector2(4, -38), Color("37505e"), 1.6, true)
	ci.draw_arc(Vector2(0, -40), 8, 0, TAU, 20, Color("d6b25c"), 1.8, true)

static func _seed(ci: CanvasItem) -> void:
	for i in 7:
		var s := -1.0 if i % 2 else 1.0
		Painter.brush(ci, [Vector2(0, 22), Vector2(s * (10 + i * 3), 32), Vector2(s * (18 + i * 5), 34 + i * 2), Vector2(s * (28 + i * 4), 46 + i)], Color("6b4a2a"), 4)
	Painter.shape(ci, [Vector2(0, -30), Vector2(17, -14), Vector2(21, 8), Vector2(11, 25), Vector2(-11, 25), Vector2(-21, 8), Vector2(-17, -14)], Color("8a5a2c"), L, 1.6)
	Painter.shape(ci, [Vector2(-3, -24), Vector2(-13, -11), Vector2(-16, 7), Vector2(-10, 17), Vector2(-7, -4)], Color("d8a45c"))
	Painter.stroke(ci, [Vector2(3, -26), Vector2(-2, -10), Vector2(5, 4), Vector2(0, 22)], Color("ccff9c"), 2.6)
	Painter.stroke(ci, [Vector2(3, -26), Vector2(-2, -10), Vector2(5, 4), Vector2(0, 22)], Color.WHITE, 1)
	Painter.brush(ci, [Vector2(2, -28), Vector2(4, -38), Vector2(1, -46)], Color("77b84e"), 4)
	for s: float in [-1.0, 1.0]: Painter.shape(ci, [Vector2(2, -43), Vector2(2 + s * 9, -53), Vector2(2 + s * 20, -49), Vector2(2 + s * 12, -41)], Color("93d65f") if s > 0 else Color("6fae46"), L, 1.1)

static func _book(ci: CanvasItem) -> void:
	Art.poly(ci, [Vector2(-48, -14), Vector2(0, -4), Vector2(48, -14), Vector2(48, 28), Vector2(0, 40), Vector2(-48, 28)], Color("27406b"), L, 1.6)
	for s: float in [-1.0, 1.0]:
		for i in 3: Painter.shape(ci, [Vector2(0, -4 - i * 2), Vector2(s * 22, -17 - i * 2), Vector2(s * 44, -16 - i * 2), Vector2(s * 44, 23 - i * 2), Vector2(s * 22, 23 - i * 2), Vector2(0, 35 - i * 2)], Color("fffbe9") if s < 0 else Color("efe6cb"), Color("b9a98a"), 0.8)
	ci.draw_line(Vector2(0, -8), Vector2(0, 32), Color("a3937a"), 1.6, true)
	for i in 7:
		var x := -30.0 + i * 10
		Painter.brush(ci, [Vector2(x, -18 - absf(i - 3) * 1.5), Vector2(x * 1.15 + 3, -32), Vector2(x * 1.25 - 2, -48)], Color(1, 0.97, 0.8, 0.5), 3)

# --- beasts ---

## Stands on the line y = 34, looking left. Five ages each.
static func beast(ci: CanvasItem, form: String, step: int) -> void:
	match form:
		"fox": _fox(ci, step)
		"bird": _bird(ci, step)
		_: _dragon(ci, step)

static func _fox(ci: CanvasItem, step: int) -> void:
	var fur := Color("fcf5ef")
	var lit := Color("ffffff")
	var shade := Color("d6bdc2")
	var deep := Color("b4959c")
	var edge := Color("6e3936")
	var flame := Color("eb6f3d")
	var flame_hi := Color("ffb469")
	var gold := Color("ebc05a")
	var tails := 1 + step * 2
	# Fan of 1..9 sculpted plumed spirit tails behind the fox, ordered back-to-front.
	for i in tails:
		var u := 0.5 if tails == 1 else i / float(tails - 1)
		var a := lerpf(-2.05, 0.22, u)
		var reach := 32.0 + sin(u * PI) * 7.5 + step * 1.1
		var base := Vector2(14, 18)
		var tip := base + Vector2.from_angle(a) * reach
		var mid := base + Vector2.from_angle(a + 0.22) * (reach * 0.58)
		var side: Vector2 = Vector2.from_angle(a + PI * 0.5) * (7.2 if tails > 5 else (8.6 if tails > 1 else 10.6))
		var t_col := fur if i % 2 == 0 else Color("f3e5e0")
		Painter.shape(ci, [base + Vector2(-2, -1), mid - side, tip, mid + side * 0.85, base + Vector2(2, 2)], t_col, edge, 1.15)
		# Soft lower-side rose shadow along each plume
		Painter.shape(ci, [base + Vector2(0, 1), mid + side * 0.2, tip.lerp(mid + side * 0.8, 0.5), mid + side * 0.82], shade)
		# Fiery peach-vermilion spirit-flame tail tip (狐尾火尖)
		Painter.shape(ci, [tip.lerp(mid - side, 0.44), tip, tip.lerp(mid + side * 0.82, 0.44), tip.lerp(mid, 0.28)], flame)
		Painter.shape(ci, [tip.lerp(mid - side * 0.5, 0.26), tip, tip.lerp(mid + side * 0.4, 0.26), tip.lerp(mid, 0.16)], flame_hi)
	# Far hind leg tucked behind haunch
	Painter.shape(ci, [Vector2(2, 16), Vector2(12, 18), Vector2(14, 33), Vector2(3, 34), Vector2(0, 26)], deep, edge, 1.0)
	# Supple seated/striding fox torso & haunch
	Painter.shape(ci, [Vector2(-13, -3), Vector2(4, -1), Vector2(18, 12), Vector2(19, 32), Vector2(6, 34), Vector2(-13, 34), Vector2(-16, 13)], fur, edge, 1.35)
	# Rose-silver haunch shadow & curled thigh highlight
	Painter.shape(ci, [Vector2(4, 7), Vector2(16, 13), Vector2(17.5, 31), Vector2(6, 33), Vector2(7, 19)], shade)
	Painter.shape(ci, [Vector2(-12, 1), Vector2(2, 2), Vector2(8, 11), Vector2(-4, 14), Vector2(-13, 10)], lit)
	# Slender forelegs planted firmly on y = 34 with delicate dark-tipped paws
	for idx in 2:
		var x: float = -13.0 if idx == 0 else -5.5
		var leg_c := fur if idx == 1 else Color("efe3df")
		Painter.shape(ci, [Vector2(x - 2.6, 12), Vector2(x + 2.8, 12), Vector2(x + 2.5, 33.5), Vector2(x - 4.0, 33.5), Vector2(x - 3.0, 24)], leg_c, edge, 1.05)
		Art.oval(ci, Vector2(x - 1.2, 33.2), Vector2(3.1, 1.6), Color("593230"))
	# Plush scalloped white chest ruff
	Painter.shape(ci, [Vector2(-22, -1), Vector2(-8, -4), Vector2(1, 3), Vector2(-4, 13), Vector2(-11, 15), Vector2(-18, 11)], lit, edge, 1.0)
	Painter.stroke(ci, [Vector2(-16, 8), Vector2(-10, 12), Vector2(-4, 9)], shade, 1.2)
	# Crimson silk spirit collar & golden bell / jade drop from step 2+
	if step >= 2:
		Painter.stroke(ci, [Vector2(-18, 0), Vector2(-10, 4.5), Vector2(-1, 1.5)], Color("b82d26"), 3.2)
		Painter.stroke(ci, [Vector2(-17, -0.5), Vector2(-10, 3.8), Vector2(-2, 1.2)], Color("e34b3b"), 1.4)
		ci.draw_circle(Vector2(-11.5, 6.2), 2.8, edge, true, -1, true)
		ci.draw_circle(Vector2(-11.5, 6.2), 2.1, gold, true, -1, true)
		ci.draw_circle(Vector2(-12.1, 5.5), 0.7, Color("fff6cf"), true, -1, true)
		if step >= 3:
			Art.poly(ci, [Vector2(-11.5, 8.6), Vector2(-9.8, 11.4), Vector2(-11.5, 14.0), Vector2(-13.2, 11.4)], Color("5fc9b8"), edge, 0.8)
	# Back ear
	Art.poly(ci, [Vector2(-11.5, -19), Vector2(-6.0, -37.5), Vector2(0.5, -19)], Color("efe2de"), edge, 1.2)
	Art.poly(ci, [Vector2(-8.8, -20), Vector2(-5.5, -32.0), Vector2(-1.8, -20)], Color("e8867c"))
	# Noble vulpine head with tapered muzzle & fluffy cheek tufts
	Painter.shape(ci, [Vector2(-21, -21.5), Vector2(-8, -24.5), Vector2(2, -16), Vector2(1, -5), Vector2(-8, 2), Vector2(-21, 1), Vector2(-33.5, -3.5), Vector2(-26.5, -11.5)], fur, edge, 1.35)
	Painter.shape(ci, [Vector2(-11, -21), Vector2(0, -15), Vector2(0, -6), Vector2(-9, 0.5), Vector2(-13, -7)], shade)
	Painter.shape(ci, [Vector2(-24, -10), Vector2(-15, -17), Vector2(-9, -15), Vector2(-14, -7), Vector2(-23, -5)], lit)
	# Front ear with coral inner fur & pale tuft
	Art.poly(ci, [Vector2(-24.5, -19), Vector2(-20.0, -38.5), Vector2(-13.0, -19.5)], fur, edge, 1.25)
	Art.poly(ci, [Vector2(-21.8, -20.5), Vector2(-19.6, -32.8), Vector2(-15.5, -20.5)], Color("f08e84"))
	ci.draw_line(Vector2(-20.0, -21.5), Vector2(-18.2, -25.0), lit, 1.3, true)
	# Expressive xianxia almond eye with vermilion eyeliner, amber iris, slit pupil & glint
	Painter.stroke(ci, [Vector2(-24.5, -9.2), Vector2(-18.5, -12.8), Vector2(-11.5, -10.4)], Color("7c1f22"), 2.3)
	Art.oval(ci, Vector2(-18.2, -9.8), Vector2(3.6, 2.3), Color("f09c32"))
	Art.oval(ci, Vector2(-18.6, -9.8), Vector2(1.2, 2.0), Color("281214"))
	ci.draw_circle(Vector2(-19.5, -10.5), 0.9, lit, true, -1, true)
	# Dainty nose & serene mouth smile
	Art.oval(ci, Vector2(-32.8, -3.8), Vector2(2.1, 1.5), Color("331719"))
	ci.draw_circle(Vector2(-33.3, -4.3), 0.6, Color("a88a8c"), true, -1, true)
	Painter.stroke(ci, [Vector2(-30.5, -1.2), Vector2(-26.0, -0.2), Vector2(-22.5, -1.6)], edge, 1.1)
	# Cinnabar lotus forehead mark (花钿), blossoming into 3 petals at step >= 2
	Painter.shape(ci, [Vector2(-15.2, -19.8), Vector2(-12.5, -23.6), Vector2(-9.8, -19.8), Vector2(-12.5, -14.2)], Color("d93d2b"))
	if step >= 2:
		for s_dir: float in [-1.0, 1.0]:
			Art.poly(ci, [Vector2(-12.5 + s_dir * 3.0, -18.8), Vector2(-12.5 + s_dir * 6.2, -20.8), Vector2(-12.5 + s_dir * 5.0, -16.8)], Color("e8563c"))
		ci.draw_circle(Vector2(-12.5, -19.2), 1.0, gold, true, -1, true)

static func _bird(ci: CanvasItem, step: int) -> void:
	var red := Color("dc4624")
	var deep := Color("942216")
	var lit_red := Color("f26835")
	var gold := Color("f7bc4f")
	var pale_gold := Color("ffe89c")
	var jade := Color("2e8f86")
	var teal := Color("7be0d0")
	# 1. Cascading Phoenix tail train (2..6 flowing plumes; jade eye-ocelli from step 1+)
	var n_tail := 2 + step
	for i in n_tail:
		var u := 0.5 if n_tail == 1 else i / float(n_tail - 1)
		var a := lerpf(-0.54, 0.68, u)
		var dist := 26.0 + step * 3.1 + sin(u * PI) * 4.2
		var start := Vector2(10, 12)
		var mid := start + Vector2.from_angle(a - 0.24) * (dist * 0.56)
		var end := start + Vector2.from_angle(a) * dist
		Painter.brush(ci, [start, mid, end], L, 7.6)
		Painter.brush(ci, [start, mid, end], red if i % 2 == 0 else lit_red, 5.4)
		Painter.brush(ci, [start.lerp(mid, 0.3), mid, end], gold, 2.0)
		if step >= 1:
			ci.draw_circle(end, 4.3, L, true, -1, true)
			ci.draw_circle(end, 3.5, gold, true, -1, true)
			ci.draw_circle(end, 2.2, jade, true, -1, true)
			ci.draw_circle(end + Vector2(-0.4, -0.4), 1.0, teal, true, -1, true)
			ci.draw_circle(end + Vector2(-0.8, -0.8), 0.5, pale_gold, true, -1, true)
	# 2. Far wing behind shoulders for 3D silhouette depth
	var up := 18.0 + step * 5.0
	Painter.shape(ci, [Vector2(-10, -4), Vector2(-3, -up * 0.75), Vector2(8 + up * 0.25, -up * 1.02), Vector2(10 + up * 0.15, -up * 0.4), Vector2(4, 2)], deep, L, 1.2)
	# 3. Golden talons planted squarely on y = 34
	for idx in 2:
		var x: float = -8.0 if idx == 0 else 2.5
		var tc := gold.darkened(0.22) if idx == 0 else gold
		ci.draw_line(Vector2(x, 22), Vector2(x - 1.2, 32.5), L, 4.2, true)
		ci.draw_line(Vector2(x, 22), Vector2(x - 1.2, 32.5), tc, 2.4, true)
		for t: float in [-5.5, -1.2, 3.5]:
			ci.draw_line(Vector2(x - 1.2, 32.5), Vector2(x - 1.2 + t, 34.4), L, 3.0, true)
			ci.draw_line(Vector2(x - 1.2, 32.5), Vector2(x - 1.2 + t, 34.4), tc, 1.6, true)
	# 4. Proud sculpted Fenghuang body with scalloped golden breast plumage
	Painter.shape(ci, [Vector2(-11, -9), Vector2(8, -6), Vector2(20, 8), Vector2(15, 22), Vector2(-4, 26.5), Vector2(-17.5, 18), Vector2(-19, 2)], red, L, 1.45)
	Painter.shape(ci, [Vector2(2, 10), Vector2(17, 10), Vector2(14, 21), Vector2(-3, 25.5), Vector2(-9, 20)], deep)
	Painter.shape(ci, [Vector2(-16.5, 1), Vector2(-6.5, 4), Vector2(-2.5, 22), Vector2(-13, 19.5)], gold)
	for row in 3:
		var sy := 6.0 + row * 5.0
		ci.draw_arc(Vector2(-10.5 + row * 1.0, sy), 3.6, 0.2, PI - 0.2, 10, pale_gold, 1.2, true)
	# 5. Sweeping multi-tier near wing with gilded primary & secondary feathers
	var w_pts := [Vector2(-5, -1), Vector2(7, -up * 0.52), Vector2(14 + up * 0.56, -up), Vector2(18 + up * 0.44, -up * 0.42), Vector2(18 + up * 0.22, 3), Vector2(11, 14.5), Vector2(-1, 14.5)]
	Painter.shape(ci, w_pts, deep, L, 1.4)
	# Upper golden wing covert shoulder band
	Painter.shape(ci, [Vector2(-4, 0), Vector2(6, -up * 0.44), Vector2(12 + up * 0.25, -up * 0.52), Vector2(9, 6), Vector2(0, 8)], lit_red, L, 0.9)
	for i in 4:
		var fi := float(i)
		var a0 := Vector2(1 + fi * 3.0, 9.0 - fi * 1.1)
		var a1 := Vector2(9 + fi * 3.2, -up * 0.26 + fi * 2.5)
		var a2 := Vector2(13 + up * 0.52 - fi * 2.2, -up * 0.88 + fi * up * 0.26)
		Painter.brush(ci, [a0, a1, a2], gold.lerp(lit_red, fi * 0.16), 3.2)
		Painter.brush(ci, [a1.lerp(a2, 0.45), a2], pale_gold, 1.4)
	if step >= 3:
		# Jade pinion accents on mature phoenix wing
		for j in 2:
			var jp := Vector2(8.0 + j * 4.5, 4.0 - j * 3.5)
			ci.draw_circle(jp, 2.2, jade, true, -1, true)
			ci.draw_circle(jp + Vector2(-0.4, -0.4), 0.9, teal, true, -1, true)
	# 6. Arched neck, noble crested head, hooked golden beak & imperial crown plumes
	var n_crest := 2 + mini(3, step)
	for i in n_crest:
		var fi := float(i)
		var tip := Vector2(-2 + fi * 5.2, -38.5 - (n_crest - i) * 1.4 + fi * 2.2)
		Painter.brush(ci, [Vector2(-12.5, -24.0), Vector2(-9.5 + fi * 3.2, -33.5 - fi * 0.5), tip], L, 5.2)
		Painter.brush(ci, [Vector2(-12.5, -24.0), Vector2(-9.5 + fi * 3.2, -33.5 - fi * 0.5), tip], gold if i % 2 == 0 else lit_red, 3.2)
		ci.draw_circle(tip, 2.0, L, true, -1, true)
		ci.draw_circle(tip, 1.3, pale_gold, true, -1, true)
	Painter.shape(ci, [Vector2(-16, -26.5), Vector2(-5.5, -22.5), Vector2(-2.5, -11), Vector2(-8.5, -2.5), Vector2(-19.5, -3.5), Vector2(-24.5, -14.5)], lit_red, L, 1.4)
	Painter.shape(ci, [Vector2(-14, -24.5), Vector2(-7, -21), Vector2(-6, -13), Vector2(-13, -10), Vector2(-18, -16)], Color("ff8a4c"))
	# Swept crimson-gold cheek plume
	Painter.brush(ci, [Vector2(-12, -11), Vector2(-4, -10), Vector2(3, -13)], gold, 2.4)
	# Hooked golden phoenix beak
	Art.poly(ci, [Vector2(-22.5, -17.5), Vector2(-34.5, -11.8), Vector2(-31.5, -9.2), Vector2(-22.0, -9.2)], gold, L, 1.2)
	Art.poly(ci, [Vector2(-23.0, -16.2), Vector2(-32.0, -11.6), Vector2(-23.0, -12.6)], pale_gold)
	ci.draw_line(Vector2(-22.5, -12.0), Vector2(-31.0, -10.8), L, 1.0, true)
	# Fierce luminous phoenix eye
	Painter.stroke(ci, [Vector2(-21.2, -16.8), Vector2(-16.2, -17.8), Vector2(-11.8, -15.5)], L, 1.8)
	ci.draw_circle(Vector2(-16.5, -15.2), 3.1, Color("fff2bd"), true, -1, true)
	ci.draw_circle(Vector2(-17.3, -15.1), 1.7, Color("2a1010"), true, -1, true)
	ci.draw_circle(Vector2(-17.9, -15.8), 0.7, Color.WHITE, true, -1, true)

static func _dragon(ci: CanvasItem, step: int) -> void:
	var back := Color("246c98")
	var lit_back := Color("439bb8")
	var deep_back := Color("164466")
	var belly := Color("d6efe0")
	var belly_line := Color("6fa394")
	var gold := Color("f0b94f")
	var gold_hi := Color("fff0a8")
	var horn := Color("efe2bc")
	var c := Painter.sp([
		Vector2(-16, -12), Vector2(-3, -4), Vector2(-2, 13), Vector2(-14, 23),
		Vector2(-2, 30), Vector2(15, 24), Vector2(21, 8), Vector2(12, -5),
		Vector2(23, -19), Vector2(38, -15)
	], false, 10)
	var n := c.size()
	var wide := 11.4 - step * 0.35
	# Opaque stylized auspicious cloud curls under coils from step 2+ (edge=true safe!)
	if step >= 2:
		for cl: Array in [[Vector2(-18, 28), 7.0], [Vector2(24, 18), 6.5]]:
			var cp: Vector2 = cl[0]
			var cr: float = cl[1]
			Art.oval(ci, cp, Vector2(cr * 1.5, cr * 0.62), Color("d9ebe2"))
			Art.oval(ci, cp + Vector2(-cr * 0.55, -cr * 0.28), Vector2(cr * 0.72, cr * 0.48), Color("eef7f2"))
			Art.oval(ci, cp + Vector2(cr * 0.45, -cr * 0.18), Vector2(cr * 0.65, cr * 0.44), Color("eef7f2"))
			ci.draw_arc(cp, cr * 0.52, PI * 0.9, TAU * 0.95, 10, Color("6ca39e"), 1.0, true)
	# 1. Dragon sinuous coil: outline, azure-jade scaled back, sunlit crest, ribbed belly plates & gilded dorsal fins
	for pass_ in 4:
		for i in n - 1:
			var u := i / float(n - 1)
			var w := wide * (1.0 - pow(u, 2.15) * 0.84)
			var seg := (c[i + 1] - c[i])
			if seg.length_squared() < 0.0001: continue
			var tang := seg.normalized()
			var side := tang.orthogonal()
			match pass_:
				0:
					ci.draw_circle(c[i], w * 0.5 + 1.4, L, true, -1, true)
				1:
					var tone := back.lerp(deep_back, 0.35 * sin(u * 14.0) + 0.15)
					ci.draw_circle(c[i], w * 0.5, tone, true, -1, true)
				2:
					# Sunlit upper ridge & jade dorsal scale chevrons
					ci.draw_circle(c[i] - side * w * 0.18, w * 0.24, lit_back, true, -1, true)
					if i % 3 == 0 and w > 3.8:
						var sc_p := c[i] - side * w * 0.08
						ci.draw_line(sc_p - tang * 1.8 - side * 1.6, sc_p + tang * 1.2, deep_back, 0.95, true)
					# Ribbed pale jade belly plates
					var bp := c[i] + side * w * 0.24
					ci.draw_circle(bp, w * 0.23, belly, true, -1, true)
					if i % 3 == 0 and w > 3.2:
						ci.draw_line(bp - side * (w * 0.2), bp + side * (w * 0.2), belly_line, 0.85, true)
				3:
					# Serrated gilded dorsal spine fins growing sharper & taller with step
					if i % 4 == 0 and w > 2.8:
						var fin_h := 3.2 + step * 0.72
						var base_a := c[i] - side * w * 0.44 - tang * 2.5
						var base_b := c[i] - side * w * 0.44 + tang * 2.5
						var tip := c[i] - side * (w * 0.44 + fin_h) - tang * 1.2
						Art.poly(ci, [base_a, tip, base_b], gold, L, 0.85)
						ci.draw_line(base_a.lerp(base_b, 0.5), tip, gold_hi, 0.8, true)
	# 2. Muscled fore & hind dragon legs with ivory talons on y = 33..34 and fiery elbow tufts
	for leg_p: Vector2 in [Vector2(-9, 24), Vector2(16, 23)]:
		Painter.brush(ci, [leg_p + Vector2(-4, -3), leg_p + Vector2(6, -5), leg_p + Vector2(11, -1)], gold, 2.8)
		Painter.shape(ci, [leg_p + Vector2(-3.5, -3), leg_p + Vector2(3.5, -2), leg_p + Vector2(4.0, 5), leg_p + Vector2(-3.5, 5)], back, L, 1.1)
		for t: float in [-4.5, -0.5, 3.8]:
			Painter.brush(ci, [leg_p + Vector2(t * 0.4, 4), leg_p + Vector2(t * 1.0, 7.5), leg_p + Vector2(t * 1.45, 10.5)], L, 3.6)
			Painter.brush(ci, [leg_p + Vector2(t * 0.4, 4), leg_p + Vector2(t * 1.0, 7.5), leg_p + Vector2(t * 1.45, 10.5)], horn, 2.1)
	# 3. Flame-cloud tail tuft bursting in gold & vermilion plumes
	for i in 4:
		var tp := Vector2(38, -15)
		var te := Vector2(47 - (i % 2) * 3, -25 + i * 6.8)
		Painter.brush(ci, [tp, Vector2(43, -21 + i * 4.2), te], L, 4.6)
		Painter.brush(ci, [tp, Vector2(43, -21 + i * 4.2), te], gold if i % 2 == 0 else Color("e86438"), 2.9)
	# 4. Heroic dragon head: lush golden mane, branching ivory antlers, sculpted snout, fangs & sweeping whiskers
	var k := 1.12 - step * 0.035
	var h := func(x: float, y: float) -> Vector2: return Vector2(-19, -19) + Vector2(x, y) * k
	# Flowing golden-amber mane behind head
	for i in 3 + step:
		var fi := float(i)
		var m_end: Vector2 = h.call(23 + (i % 2) * 3, -9 + fi * 5.2)
		Painter.brush(ci, [h.call(5, -5 + fi * 2.8), h.call(15 + fi, -8 + fi * 3.8), m_end], L, 6.2)
		Painter.brush(ci, [h.call(5, -5 + fi * 2.8), h.call(15 + fi, -8 + fi * 3.8), m_end], gold if i % 2 == 0 else Color("e08538"), 4.2)
	# Branching deer antlers (鹿角), gaining tines at step >= 2
	for s_off: float in [0.0, 6.2]:
		var a0: Vector2 = h.call(1.5 + s_off, -10.5)
		var a1: Vector2 = h.call(6.5 + s_off, -18.5 - step * 1.4)
		var a2: Vector2 = h.call(13.0 + s_off + step * 0.8, -23.0 - step * 2.0)
		Painter.brush(ci, [a0, a1, a2], L, 5.2)
		Painter.brush(ci, [a0, a1, a2], horn, 3.2)
		if step >= 1:
			var tine: Vector2 = a1 + Vector2(-4.5, -5.5 - step * 0.8) * k
			Painter.brush(ci, [a1, tine], L, 3.8)
			Painter.brush(ci, [a1, tine], horn, 2.2)
	# Armored sculpted dragon cranium & snout
	Painter.shape(ci, [h.call(-2, -13.5), h.call(9.5, -10.5), h.call(12.5, 0), h.call(5, 9), h.call(-7.5, 9), h.call(-18.5, 6), h.call(-23, 0), h.call(-18, -5.5), h.call(-9.5, -7.5)], lit_back, L, 1.45)
	# Shaded cheek & sunlit brow crest
	Painter.shape(ci, [h.call(1, -9), h.call(10.5, -7), h.call(11, 2), h.call(3, 6), h.call(-2, -1)], back)
	Painter.stroke(ci, [h.call(-9, -8.5), h.call(-2, -11.5), h.call(5, -9)], gold_hi, 1.5)
	# Pale jade lower jaw & mouth line with tiny gleaming fangs
	Painter.shape(ci, [h.call(-20.5, 2.2), h.call(-8, 3.2), h.call(4.5, 6), h.call(-6.5, 9), h.call(-17.5, 6.5)], belly)
	Painter.stroke(ci, [h.call(-21, 2.3), h.call(-10, 3.4), h.call(-1, 1.8)], L, 1.5)
	Art.poly(ci, [h.call(-17.5, 2.5), h.call(-16.0, 5.2), h.call(-14.5, 2.8)], Color.WHITE)
	Art.poly(ci, [h.call(-11.0, 3.2), h.call(-9.8, 5.2), h.call(-8.6, 3.1)], Color.WHITE)
	# Fierce golden dragon eye with crimson socket rim, slit pupil & glint
	ci.draw_circle(h.call(-3.2, -4.5), 4.4, Color("a62e24"), true, -1, true)
	ci.draw_circle(h.call(-3.2, -4.5), 3.6, Color("fff0a8"), true, -1, true)
	Art.oval(ci, h.call(-3.9, -4.4), Vector2(1.4, 2.5), Color("1e1016"))
	ci.draw_circle(h.call(-4.5, -5.4), 0.95, Color.WHITE, true, -1, true)
	# Upturned flared nostril & sweeping twin golden dragon whiskers (龙须)
	ci.draw_circle(h.call(-18.5, -2.2), 1.3, L, true, -1, true)
	for wy: float in [0.0, 1.0]:
		var w0: Vector2 = h.call(-18.5, 0.2 + wy * 2.8)
		var w1: Vector2 = h.call(-27.0, -6.5 + wy * 14.5)
		var w2: Vector2 = h.call(-32.5 - step * 0.9, -2.5 + wy * 16.5)
		Painter.brush(ci, [w0, w1, w2], L, 3.2)
		Painter.brush(ci, [w0, w1, w2], gold_hi, 1.8)
