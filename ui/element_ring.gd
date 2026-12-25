class_name ElementRing
extends Control
## The five elements in a ring. The star inside shows which beats which. One of them can be marked, with what it beats and what beats it.

var mark := ""

static func make(mark_ := "", px := Vector2(300, 250)) -> ElementRing:
	var r := ElementRing.new()
	r.mark = mark_
	r.custom_minimum_size = px
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

func _at(i: int) -> Vector2:
	return size / 2 + Vector2(0, 10) + Vector2.from_angle(-PI / 2 + i * TAU / 5) * (size.y / 2 - 34)

func _draw() -> void:
	var font := get_theme_default_font()
	draw_arc(size / 2 + Vector2(0, 10), size.y / 2 - 34, 0, TAU, 64, Color(Look.LINE, 0.4), 1.5, true)
	for i in 5:
		var el: String = Data.ELS[i]
		var to := Data.ELS.find(Data.CONTROLS[el])
		var lit: bool = mark == "" or mark == el or Data.CONTROLS[el] == mark
		var way := (_at(to) - _at(i)).normalized()
		var a := _at(i) + way * 28
		var b := _at(to) - way * 30
		var c := Color(Look.EL[el], 1.0 if lit else 0.22)
		draw_line(a, b - way * 8, c, 4.0 if lit else 2.0, true)
		draw_colored_polygon(PackedVector2Array([b, b - way * 13 + way.orthogonal() * 7, b - way * 13 - way.orthogonal() * 7]), c)
	for i in 5:
		var el: String = Data.ELS[i]
		draw_circle(_at(i), 24, Look.INK)
		draw_arc(_at(i), 24, 0, TAU, 40, Look.GOLD if el == mark else Look.EL[el], 3, true)
		var w := font.get_string_size(Elements.HAN[el], HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
		draw_string(font, _at(i) + Vector2(-w / 2, 8), Elements.HAN[el], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Look.EL[el])
