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
	if form or key[3]:
		var c: Color = GLOW.get(form, Color.WHITE)
		for i in 4: _oval(ci, Vector2(0, -2), Vector2(38 - i * 6, 15 - i * 2.4), Color(c, 0.13))
	if key[3] == "blood": _ring(ci, Vector2(0, -2), Vector2(38, 14), Color("e0523c"))
	elif key[3] == "mind": _ring(ci, Vector2(0, -2), Vector2(38, 14), Color("ffe9a8"))
	var pic := made(form if form else key[0])
	if pic:
		ci.draw_texture(pic, Vector2(-64, -84))
		return
	(ci as CanvasItem).self_modulate = TINT.get(form, Color.WHITE)
	Art.sprite(ci, key[0])
	if not form: return
	for i in 5:
		var at := Vector2(-22 + i * 11, -30 - (i * 13 % 17))
		ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -4), at + Vector2(2, 0), at + Vector2(0, 4), at + Vector2(-2, 0)]), Color(GLOW[form], 0.85))

static func _oval(ci: CanvasItem, at: Vector2, r: Vector2, c: Color) -> void:
	ci.draw_colored_polygon(PackedVector2Array(range(24).map(func(i: int) -> Vector2: return at + Vector2.from_angle(i * TAU / 24) * r)), c)

static func _ring(ci: CanvasItem, at: Vector2, r: Vector2, c: Color) -> void:
	ci.draw_polyline(PackedVector2Array(range(25).map(func(i: int) -> Vector2: return at + Vector2.from_angle(i * TAU / 24) * r)), c, 1.6, true)

static func egg(el: String) -> Control:
	var pic := Pictures.find("eggs/" + el, Vector2i(32, 32))
	if pic: return ItemArt.make(pic, 48, Look.LINE, Look.EL[el])
	return _rect(Studio.me.paint("egg/" + el, Vector2i(32, 32), Vector2(16, 16), 1.0, func(ci: CanvasItem) -> void: _egg(ci, Look.EL[el]), false), Vector2(32, 32))

static func _rect(tex: Texture2D, px: Vector2) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tex
	r.custom_minimum_size = px
	r.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

static func _egg(ci: CanvasItem, c: Color) -> void:
	var shell: Array = range(20).map(func(i: int) -> Vector2:
		var p := Vector2.from_angle(i * TAU / 20)
		return Vector2(p.x * (9.5 if p.y > 0 else 9.5 - absf(p.y) * 1.8), p.y * (11 if p.y > 0 else 13.5)) + Vector2(0, 2))
	Art.poly(ci, shell, c.darkened(0.1), Color("140d0b"), 1.4)
	_oval(ci, Vector2(-3, -3), Vector2(3, 5), Color(c.lightened(0.55), 0.8))
	for p: Vector2 in [Vector2(4, 1), Vector2(-4, 7), Vector2(2, 8), Vector2(3, -6)]: ci.draw_circle(p, 1.6, c.darkened(0.4))

static func flag(el: String) -> TextureRect:
	return _rect(flag_picture(el), Vector2(FLAG))

static func flag_picture(el: String) -> Texture2D:
	var pic := Pictures.find("flags/" + el, FLAG)
	return pic if pic else Studio.me.paint("flag/" + el, FLAG, Vector2(24, 66), 1.0, func(ci: CanvasItem) -> void: _flag(ci, Look.EL[el], el))

static func _flag(ci: CanvasItem, c: Color, el: String) -> void:
	var o := Color("140d0b")
	_oval(ci, Vector2(0, 0), Vector2(11, 4), Color(0, 0, 0, 0.35))
	Art.poly(ci, [Vector2(-6, 0), Vector2(-4, -5), Vector2(4, -5), Vector2(6, 0), Vector2(0, 3)], Color("8f9a93"), o, 1.2)
	ci.draw_line(Vector2(0, -3), Vector2(0, -60), o, 4)
	ci.draw_line(Vector2(0, -3), Vector2(0, -60), Color("b98a4c"), 2)
	Art.poly(ci, [Vector2(0, -65), Vector2(3, -60), Vector2(0, -56), Vector2(-3, -60)], Color("f3cf72"), o, 1.0)
	Art.poly(ci, [Vector2(1, -56), Vector2(21, -50), Vector2(16, -42), Vector2(21, -31), Vector2(1, -26)], c.darkened(0.12), o, 1.3)
	Art.poly(ci, [Vector2(3, -52), Vector2(13, -49), Vector2(11, -42), Vector2(13, -34), Vector2(3, -31)], c.lightened(0.35))
	match el:
		"wood": ci.draw_line(Vector2(7, -33), Vector2(7, -49), o, 1.6)
		"fire": Art.poly(ci, [Vector2(7, -49), Vector2(10, -38), Vector2(4, -38)], o)
		"earth": ci.draw_rect(Rect2(4, -45, 6, 6), o)
		"metal": ci.draw_arc(Vector2(7, -41), 3, 0, TAU, 12, o, 1.6)
		"water": ci.draw_polyline(PackedVector2Array([Vector2(3, -43), Vector2(6, -46), Vector2(8, -41), Vector2(11, -44)]), o, 1.6)
