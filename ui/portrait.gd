class_name Portrait
extends Control
var d: Dictionary
var full := false

static func make(who: Dictionary, px := 56.0, full_ := false) -> Portrait:
	var p := Portrait.new()
	p.d = who
	p.full = full_
	p.custom_minimum_size = Vector2(px, px * (1.25 if full_ else 1.0))
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.clip_contents = true
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Look.INK)
	draw_circle(Vector2(size.x * 0.7, size.y * 0.3), size.x * 0.24, Color(Look.GOLD, 0.28))
	draw_colored_polygon([Vector2(0, size.y), Vector2(0, size.y * 0.72), Vector2(size.x * 0.3, size.y * 0.5), Vector2(size.x * 0.62, size.y * 0.8), Vector2(size.x, size.y * 0.6), size], Color("1f6f63", 0.8))
	var s := size.x / (30.0 if full else 21.0)
	draw_set_transform(Vector2(size.x / 2, size.y * 0.95 if full else size.y * 0.62 + 20.5 * s))
	Art.person(self, d, s)
