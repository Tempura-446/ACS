class_name BeastView
extends Control
## Spirit beasts, their eggs and the flags of a formation, as they are shown on pages and in the valley. Pictures from
## art/pictures/beasts, eggs and flags are used where there are any; until then the code draws them.

const PX := Vector2i(128, 96)
const FLAG := Vector2i(48, 72)
const TINT := {"flame": Color("ffb48a"), "moon": Color("cfdcff"), "shadow": Color("8f86ac"), "mist": Color("d8fff4"), "iron": Color("b9bcc8"), "nose": Color("ffe39a"), "blade": Color("e4f1ff"), "cloud": Color("c4f3ff"), "shell": Color("8fb0a2"), "chart": Color("ffe9b0")}
const GLOW := {"flame": Color("ff7a3a"), "moon": Color("a8c4ff"), "shadow": Color("7a5cc0"), "mist": Color("9fe8d8"), "iron": Color("c8ccd8"), "nose": Color("ffd257"), "blade": Color("dfeaff"), "cloud": Color("a8ecff"), "shell": Color("5fae8e"), "chart": Color("ffd98a")}

var b: Dictionary

static func made(form: String) -> Texture2D:
	return Pictures.find("beasts/" + form, PX)

static func make(beast: Dictionary, wide := 96) -> BeastView:
	var v := BeastView.new()
	v.b = beast
	v.custom_minimum_size = Vector2(wide, wide * 0.8)
	v.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return v

func _draw() -> void:
	var k := size.x / 104.0
	draw_set_transform(Vector2(size.x * 0.5, size.y * 0.88), 0, Vector2(k, k))
	paint(self, [b.kind, 4, b.form, b.rise])

## `key` is [kind, order, form, rise]; the feet are at the origin.
static func paint(ci: CanvasItem, key: Array) -> void:
	var form: String = key[2]
	var rise: String = key[3]
	if form or rise:
		var c: Color = GLOW.get(form, Color("ffe9a8") if rise == "mind" else Color("e0523c"))
		for i in 5:
			_oval(ci, Vector2(0, -2), Vector2(40 - i * 6.5, 15.5 - i * 2.5), Color(c, 0.12))
	if rise == "blood":
		# Fierce bloodline awakening double crimson-amber rune ring
		_ring(ci, Vector2(0, -2), Vector2(39, 14.5), Color("e04a34", 0.85))
		_ring(ci, Vector2(0, -2), Vector2(33, 11.8), Color("ff9e58", 0.55))
	elif rise == "mind":
		# Enlightened Daoist double golden halo behind the beast
		_ring(ci, Vector2(0, -2), Vector2(39, 14.5), Color("ffe69a", 0.82))
		_ring(ci, Vector2(0, -34), Vector2(22, 22), Color("ffe9a8", 0.34))
		_ring(ci, Vector2(0, -34), Vector2(18, 18), Color("fff8dc", 0.24))
	var pic := made(form if form else key[0])
	if pic:
		ci.draw_texture(pic, Vector2(-64, -84))
		return
	(ci as CanvasItem).self_modulate = TINT.get(form, Color.WHITE)
	Art.sprite(ci, key[0])
	if not form: return
	# Luminous four-point spirit stars & ascending motes matching evolved form
	var gc: Color = GLOW[form]
	for i in 6:
		var at := Vector2(-24 + i * 9.5, -24 - (i * 17 % 24))
		var r := 4.4 if i % 2 == 0 else 3.0
		ci.draw_circle(at, r * 1.15, Color(gc, 0.25))
		ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -r), at + Vector2(r * 0.45, 0), at + Vector2(0, r), at + Vector2(-r * 0.45, 0)]), Color(gc.lightened(0.35), 0.9))
		ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-r * 0.8, 0), at + Vector2(0, -r * 0.35), at + Vector2(r * 0.8, 0), at + Vector2(0, r * 0.35)]), Color(Color.WHITE, 0.72))

static func _oval(ci: CanvasItem, at: Vector2, r: Vector2, c: Color) -> void:
	ci.draw_colored_polygon(PackedVector2Array(range(24).map(func(i: int) -> Vector2: return at + Vector2.from_angle(i * TAU / 24) * r)), c)

static func _ring(ci: CanvasItem, at: Vector2, r: Vector2, c: Color) -> void:
	ci.draw_polyline(PackedVector2Array(range(25).map(func(i: int) -> Vector2: return at + Vector2.from_angle(i * TAU / 24) * r)), c, 1.6, true)

static func egg(el: String) -> Control:
	var pic := Pictures.find("eggs/" + el, Vector2i(32, 32))
	if pic: return ItemArt.make(pic, 48, Look.LINE, Look.EL[el])
	return _rect(Studio.me.paint("egg/" + el, Vector2i(32, 32), Vector2(16, 16), 1.0, func(ci: CanvasItem) -> void: _egg(ci, Look.EL[el], el), false, 0.4, 24.0), Vector2(32, 32))

static func _rect(tex: Texture2D, px: Vector2) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tex
	r.custom_minimum_size = px
	r.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

## Volumetric Five-Element Spirit Beast Egg (灵兽蛋) with elemental shell veining & mineral sheen.
static func _egg(ci: CanvasItem, c: Color, el := "") -> void:
	if el.is_empty():
		for k: String in Look.EL:
			if Look.EL[k].is_equal_approx(c):
				el = k
				break
		if el.is_empty(): el = "wood"
	var o := Color("18100d")
	_oval(ci, Vector2(0.5, 11.5), Vector2(8.5, 2.8), Color(0, 0, 0, 0.38))
	var shell: Array = range(22).map(func(i: int) -> Vector2:
		var p := Vector2.from_angle(i * TAU / 22.0)
		return Vector2(p.x * (9.6 if p.y > 0 else 9.6 - absf(p.y) * 2.0), p.y * (10.6 if p.y > 0 else 13.4)) + Vector2(0, 1.5))
	Art.poly(ci, shell, c.darkened(0.16), o, 1.3)
	# Warm volumetric shading & upper-left lit dome
	_oval(ci, Vector2(-1.4, -0.5), Vector2(7.0, 9.2), Color(c.lightened(0.12), 0.72))
	_oval(ci, Vector2(-3.2, -4.0), Vector2(3.6, 5.2), Color(c.lightened(0.45), 0.76))
	# Elemental shell filigree
	var vein := c.lightened(0.65)
	var deep := c.darkened(0.45)
	match el:
		"wood":
			ci.draw_polyline(PackedVector2Array([Vector2(-4, 7), Vector2(-1, 1), Vector2(3, -5)]), deep, 1.3, true)
			ci.draw_polyline(PackedVector2Array([Vector2(-1, 1), Vector2(4, 2)]), deep, 1.0, true)
			ci.draw_circle(Vector2(3, -5), 1.6, vein)
		"fire":
			ci.draw_polyline(PackedVector2Array([Vector2(-5, 5), Vector2(-1, 2), Vector2(1, 5), Vector2(5, -1)]), Color("ffe488"), 1.3, true)
			ci.draw_polyline(PackedVector2Array([Vector2(-2, -6), Vector2(2, -3), Vector2(0, 1)]), Color("ffbe54"), 1.1, true)
		"earth":
			ci.draw_line(Vector2(-8, 1), Vector2(8, -1), deep, 1.4, true)
			ci.draw_line(Vector2(-7, 5), Vector2(7, 3.5), Color("f2d078", 0.78), 1.3, true)
		"metal":
			ci.draw_polyline(PackedVector2Array([Vector2(-5, -4), Vector2(0, -1), Vector2(5, -5)]), vein, 1.3, true)
			ci.draw_polyline(PackedVector2Array([Vector2(-6, 4), Vector2(0, 7), Vector2(6, 3)]), deep, 1.3, true)
		"water":
			ci.draw_arc(Vector2(0, 2), 5.0, 0.2, PI + 0.6, 12, vein, 1.3, true)
			ci.draw_arc(Vector2(0, -2), 3.6, PI * 0.9, TAU + 0.2, 10, deep, 1.1, true)
	# Crisp specular jewel glint
	ci.draw_circle(Vector2(-4.0, -5.8), 1.4, Color(1, 1, 0.95, 0.90))

static func flag(el: String) -> TextureRect:
	return _rect(flag_picture(el), Vector2(FLAG))

static func flag_picture(el: String) -> Texture2D:
	var pic := Pictures.find("flags/" + el, FLAG)
	return pic if pic else Studio.me.paint("flag/" + el, FLAG, Vector2(24, 66), 1.0, func(ci: CanvasItem) -> void: _flag(ci, Look.EL[el], el), true, 0.4, 24.0)

## Ornate Five-Element Formation Banner Flag (五行阵旗) with carved lotus socket, spear finial & silk pennant.
static func _flag(ci: CanvasItem, c: Color, el: String) -> void:
	var o := Color("160e0b")
	var gold := Color("e6bd5c")
	_oval(ci, Vector2(0, 0.5), Vector2(12, 4.4), Color(0, 0, 0, 0.36))
	# Carved granite-and-bronze lotus socket base
	Art.poly(ci, [Vector2(-7, 0), Vector2(-5.5, -5), Vector2(5.5, -5), Vector2(7, 0), Vector2(0, 3.2)], Color("8f948c"), o, 1.2)
	Art.poly(ci, [Vector2(-4.2, -5), Vector2(-3.4, -8.5), Vector2(3.4, -8.5), Vector2(4.2, -5)], Color("b68c44"), o, 1.0)
	# Lacquered pole with bronze ferrule rings
	ci.draw_line(Vector2(0, -7), Vector2(0, -58), o, 4.2)
	ci.draw_line(Vector2(0, -7), Vector2(0, -58), Color("7d3422"), 2.2)
	for ry: float in [-24.0, -55.0]:
		ci.draw_line(Vector2(-2.2, ry), Vector2(2.2, ry), gold, 1.8)
	# Gilded spearhead finial + fluttering crimson tassel
	Art.poly(ci, [Vector2(0, -64), Vector2(3.2, -58.5), Vector2(0, -54.5), Vector2(-3.2, -58.5)], gold, o, 1.0)
	ci.draw_line(Vector2(0, -56), Vector2(-4.5, -50), Color("cc3828"), 1.6, true)
	# Flowing swallowtail silk pennant with gilded cloud trim
	Art.poly(ci, [Vector2(1, -56), Vector2(21.5, -50.5), Vector2(16.5, -41.5), Vector2(21.5, -30.5), Vector2(1, -25.5)], c.darkened(0.14), o, 1.3)
	Art.poly(ci, [Vector2(2.5, -53.8), Vector2(18.0, -49.2), Vector2(14.2, -41.5), Vector2(18.0, -32.2), Vector2(2.5, -28.0)], c, Color(gold, 0.85), 0.9)
	Art.poly(ci, [Vector2(3.5, -51.5), Vector2(13.0, -48.5), Vector2(10.8, -41.5), Vector2(13.0, -34.2), Vector2(3.5, -31.0)], c.lightened(0.28))
	# Refined elemental crest (zero text)
	var crest := Color("fff2c4")
	match el:
		"wood":
			ci.draw_line(Vector2(7.5, -34), Vector2(7.5, -48), crest, 1.6, true)
			ci.draw_line(Vector2(7.5, -42), Vector2(11.5, -46), crest, 1.2, true)
			ci.draw_line(Vector2(7.5, -39), Vector2(4.2, -43), crest, 1.2, true)
		"fire":
			Art.poly(ci, [Vector2(7.5, -48.5), Vector2(11.2, -39), Vector2(7.5, -35), Vector2(3.8, -39)], crest, o, 0.7)
		"earth":
			Art.poly(ci, [Vector2(3.5, -36), Vector2(7.5, -47), Vector2(11.5, -36)], crest, o, 0.7)
		"metal":
			ci.draw_line(Vector2(4.2, -46), Vector2(10.8, -36), o, 2.8, true)
			ci.draw_line(Vector2(10.8, -46), Vector2(4.2, -36), o, 2.8, true)
			ci.draw_line(Vector2(4.2, -46), Vector2(10.8, -36), gold, 1.5, true)
			ci.draw_line(Vector2(10.8, -46), Vector2(4.2, -36), gold, 1.5, true)
			ci.draw_circle(Vector2(7.5, -41), 1.8, o)
			ci.draw_circle(Vector2(7.5, -41), 1.1, crest)
		"water":
			ci.draw_polyline(PackedVector2Array([Vector2(3.2, -43.5), Vector2(5.8, -46), Vector2(8.5, -41.5), Vector2(11.5, -44)]), crest, 1.6, true)
			ci.draw_polyline(PackedVector2Array([Vector2(3.5, -39), Vector2(6.0, -41), Vector2(8.5, -37), Vector2(11.2, -39)]), Color(crest, 0.75), 1.3, true)
