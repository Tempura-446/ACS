class_name CoreView
extends Control
## A core that is not there yet, inside nine rings. The rings light up to the grade it would have now, and faintly to the
## one it could have if the lightning is embraced.

const HAN := "一二三四五六七八九"
var low := 9
var high := 9
var el := "earth"

static func make(low_: int, high_: int, el_: String) -> CoreView:
	var v := CoreView.new()
	v.low = low_
	v.high = high_
	v.el = el_
	v.custom_minimum_size = Vector2(300, 176)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v

static func tint(n: int) -> Color:
	return [Color("fff3b8"), Color("e3b6ff"), Color("ffd257"), Color("f2b84a"), Color("d8a54a"), Color("bf9350"), Color("a08058"), Color("86705c"), Color("6e6056")][clampi(n - 1, 0, 8)]

func _process(_dt: float) -> void: queue_redraw()

func _draw() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var c := Vector2(size.x / 2, 80)
	var col := tint(low)
	for i in 6: draw_circle(c, 78 - i * 8, Color(col, 0.035 + 0.01 * (9 - low) / 2.0), true, -1, true)
	for i in 9:
		var a := -PI / 2 + (i - 4) * 0.38
		var n := 9 - i
		var p := c + Vector2.from_angle(a) * 72
		var lit := n >= low
		var may := n >= high
		draw_circle(p, 13, Look.INK, true, -1, true)
		draw_arc(p, 12, 0, TAU, 28, tint(n) if lit else Color(tint(n), 0.6 if may else 0.2), 2.6 if lit else 1.6, true)
		var font := get_theme_default_font()
		var w := font.get_string_size(HAN[n - 1], HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		draw_string(font, p + Vector2(-w / 2, 5.5), HAN[n - 1], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, tint(n) if lit else Color(Look.MUTED, 0.8 if may else 0.35))
	var made := Pictures.find("cores/%d" % low, Vector2i(96, 96))
	if made:
		draw_texture(made, c - Vector2(48, 40))
		return
	c.y += 8
	for i in 5: draw_arc(c, 33 + i * 2.2, t * (0.7 + i * 0.13) + i, t * (0.7 + i * 0.13) + i + 2.0 + 0.4 * sin(t + i), 24, Color(Look.EL[el], 0.55 - i * 0.09), 2, true)
	draw_circle(c, 27, Look.INK, true, -1, true)
	for i in 8: draw_circle(c + Vector2(-1.1, -1.3) * i, 25 - i * 2.6, col.darkened(0.42).lerp(col.lightened(0.35), i / 7.0), true, -1, true)
	draw_circle(c + Vector2(-9, -10), 4.5, Color(1, 1, 1, 0.7), true, -1, true)
	if low >= 8: for x: float in [-6.0, 7.0]: draw_polyline(PackedVector2Array([c + Vector2(x, -20), c + Vector2(x + 5, -6), c + Vector2(x - 3, 4), c + Vector2(x + 4, 19)]), Color(Look.INK, 0.8), 1.8, true)
