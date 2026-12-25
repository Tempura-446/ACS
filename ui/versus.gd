class_name Versus
extends Control
## One number for two people: gold grows to the left, blue to the right, and the better one is bright.

var text := ""
var a := 0.0
var b := 0.0
var most := 20.0

static func make(name_: String, one: float, two: float, most_: float) -> Versus:
	var v := Versus.new()
	v.text = Zh.of(name_)
	v.a = one
	v.b = two
	v.most = most_
	v.custom_minimum_size = Vector2(300, 26)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v

func _draw() -> void:
	var font := get_theme_default_font()
	var mid := size.x / 2
	var room := mid - 48 - 30
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
	draw_string(font, Vector2(mid - w / 2, 18), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Look.TEXT)
	for s: float in [-1.0, 1.0]:
		var v := a if s < 0 else b
		var best := roundi(v) >= roundi(b if s < 0 else a)
		var c: Color = Look.GOLD if s < 0 else WebChart.COOL
		var long := room * clampf(v / most, 0, 1)
		var from := mid + s * 48
		draw_rect(Rect2(from if s > 0 else from - room, 7, room, 12), Look.INK)
		draw_rect(Rect2(from if s > 0 else from - long, 7, long, 12), c if best else c.darkened(0.5))
		var num := str(roundi(v))
		var wide := font.get_string_size(num, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		draw_string(font, Vector2(from + s * (room + 4) - (wide if s < 0 else 0.0), 18), num, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Look.TEXT if best else Look.MUTED)
