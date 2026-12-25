class_name Seal
extends Control
## A round seal for one obsession. It fills from below as it pulls harder, and burns once it has taken hold.

var key := ""
var pull := 0.0
var ruling := false

static func make(k: String, v: float, on: bool) -> Seal:
	var s := Seal.new()
	s.key = k
	s.pull = v
	s.ruling = on
	s.custom_minimum_size = Vector2(76, 88)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return s

func _draw() -> void:
	var c := Vector2(size.x / 2, 32)
	var ink := Look.CINNABAR if ruling else Color("7c4a3c")
	if ruling: for i in 4: draw_circle(c, 30 + i * 2, Color(Look.CINNABAR, 0.13), true, -1, true)
	draw_circle(c, 29, Color("b98a48") if ruling else Color("6d5136"), true, -1, true)
	draw_circle(c, 26, Color("1d100f"), true, -1, true)
	var top := 26 - 52 * clampf(pull / 100.0, 0, 1)
	var pts := PackedVector2Array()
	var a := asin(clampf(top / 26.0, -1, 1))
	for i in 25: pts.append(c + Vector2.from_angle(lerpf(a, PI - a, i / 24.0)) * 25.5)
	if pull > 3: draw_colored_polygon(pts, ink)
	var font := get_theme_default_font()
	var han: String = Stats.OBSESS[key].han
	var w := font.get_string_size(han, HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x
	draw_string(font, c + Vector2(-w / 2, 10), han, HORIZONTAL_ALIGNMENT_LEFT, -1, 27, Look.TEXT if ruling or pull > 25 else Look.MUTED.darkened(0.2))
	var text: String = Stats.OBSESS[key].name
	w = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
	draw_string(font, Vector2(c.x - w / 2, 80), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Look.tone("bad") if ruling else Look.MUTED)
