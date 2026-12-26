class_name BodyView
extends Control
## The body and its six parts, each with as many rings lit as it has ranks. A picture in art/pictures/body/figure takes
## the place of the drawn one.

signal picked(p: String)
const AT := {"skin": Vector2(-34, -44), "sinew": Vector2(36, -14), "bone": Vector2(-20, 66), "blood": Vector2(6, -30), "organs": Vector2(0, 8), "marrow": Vector2(18, 70)}
const TAG := {"skin": Vector2(-128, -84), "sinew": Vector2(128, -36), "bone": Vector2(-128, 78), "blood": Vector2(128, -100), "organs": Vector2(-128, 0), "marrow": Vector2(128, 62)}
var d: Dictionary
var on := ""

static func make(d_: Dictionary, on_: String) -> BodyView:
	var v := BodyView.new()
	v.d = d_
	v.on = on_
	v.custom_minimum_size = Vector2(300, 270)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return v

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	for p: String in TAG:
		if (size / 2 + TAG[p]).distance_to(e.position) > 46 and (size / 2 + AT[p]).distance_to(e.position) > 16: continue
		picked.emit(p)
		accept_event()
		return

func _draw() -> void:
	var c := size / 2
	var place := Flesh.place(d)
	var skin: Color = [Color("a9805f"), Color("b98646"), Color("8f98a0"), Color("8fc3a4"), Color("e6b94d"), Color("f7e6a6")][place]
	for i in 4: Art.oval(self, c, Vector2(78 - i * 12, 124 - i * 14), Color(skin, 0.04 + 0.012 * place))
	var made := Pictures.find("body/figure", Vector2i(140, 240))
	if made: draw_texture(made, c - Vector2(70, 120), skin.lightened(0.3))
	else: _figure(c, skin)
	var font := get_theme_default_font()
	for p: String in Flesh.PARTS:
		var at: Vector2 = c + AT[p]
		var tag: Vector2 = c + TAG[p]
		var n: int = d.flesh.ranks[p]
		var col: Color = Look.EL.get(Flesh.PARTS[p][1], Look.GOLD)
		draw_polyline(PackedVector2Array([at, Vector2(tag.x - signf(TAG[p].x) * 52, tag.y), Vector2(tag.x - signf(TAG[p].x) * 34, tag.y)]), Color(col, 0.75), 1.5, true)
		draw_circle(at, 6, Look.INK, true, -1, true)
		draw_circle(at, 4.5, col if n else Color(col, 0.35), true, -1, true)
		var text := Zh.of(Flesh.PARTS[p][0])
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		draw_string_outline(font, tag + Vector2(-w / 2, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 5, Look.INK)
		draw_string(font, tag + Vector2(-w / 2, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Look.GOLD if p == on else Look.TEXT)
		for i in Flesh.TOP:
			var o := tag + Vector2((i - 2) * 13, 14)
			draw_circle(o, 5, Look.INK, true, -1, true)
			draw_circle(o, 3.8, col if i < n else Color(Look.LINE, 0.3), true, -1, true)

func _figure(c: Vector2, col: Color) -> void:
	var o := Look.INK
	var cloth := Color("6b2f2a")
	for s: int in [-1, 1]:
		Art.poly(self, [c + Vector2(s * 4, 30), c + Vector2(s * 25, 30), c + Vector2(s * 25, 72), c + Vector2(s * 21, 112), c + Vector2(s * 28, 119), c + Vector2(s * 9, 119), c + Vector2(s * 8, 74)], col.darkened(0.08), o, 2)
		Art.poly(self, [c + Vector2(s * 26, -58), c + Vector2(s * 42, -48), c + Vector2(s * 50, -12), c + Vector2(s * 48, 22), c + Vector2(s * 39, 24), c + Vector2(s * 38, -8), c + Vector2(s * 28, -30)], col.darkened(0.04), o, 2)
		Art.oval(self, c + Vector2(s * 44, 29), Vector2(7, 8), col)
	Art.poly(self, [c + Vector2(-10, -72), c + Vector2(10, -72), c + Vector2(32, -58), c + Vector2(30, -24), c + Vector2(22, 8), c + Vector2(25, 34), c + Vector2(-25, 34), c + Vector2(-22, 8), c + Vector2(-30, -24), c + Vector2(-32, -58)], col, o, 2)
	for s: int in [-1, 1]:
		draw_arc(c + Vector2(s * 13, -44), 12, 0.3 if s > 0 else 0.9, 2.3 if s > 0 else 2.9, 10, col.darkened(0.3), 2, true)
		for y in 2: draw_line(c + Vector2(s * 3, -14 + y * 13), c + Vector2(s * 13, -16 + y * 13), col.darkened(0.25), 1.6, true)
	Art.poly(self, [c + Vector2(-26, 22), c + Vector2(26, 22), c + Vector2(31, 58), c + Vector2(8, 52), c + Vector2(0, 62), c + Vector2(-8, 52), c + Vector2(-31, 58)], cloth, o, 2)
	draw_line(c + Vector2(-26, 26), c + Vector2(26, 26), Look.GOLD, 4)
	Art.oval(self, c + Vector2(0, -91), Vector2(17, 21), o)
	Art.oval(self, c + Vector2(0, -90), Vector2(15, 19), col.lightened(0.06))
	Art.poly(self, [c + Vector2(-16, -88), c + Vector2(-17, -102), c + Vector2(-7, -113), c + Vector2(7, -113), c + Vector2(17, -102), c + Vector2(16, -88), c + Vector2(9, -101), c + Vector2(-9, -101)], Color("241a1c"), o, 1)
	Art.oval(self, c + Vector2(0, -117), Vector2(7, 6), Color("241a1c"))
	for s: int in [-1, 1]: draw_line(c + Vector2(s * 4, -89), c + Vector2(s * 10, -89), o, 2, true)
	draw_line(c + Vector2(-4, -79), c + Vector2(4, -79), col.darkened(0.45), 1.6, true)
