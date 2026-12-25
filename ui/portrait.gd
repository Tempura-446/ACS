class_name Portrait
extends Control
## A framed painting of a disciple.
var d: Dictionary
var frame := Look.GOLD

static func make(who: Dictionary, px := 56.0) -> Portrait:
	var p := Portrait.new()
	p.d = who
	p.custom_minimum_size = Vector2(px, px * 1.25)
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p

func _draw() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	draw_rect(Rect2(Vector2.ZERO, size), Look.INK)
	draw_texture_rect(Studio.me.picture(d, "bust"), Rect2(Vector2(2, 2), size - Vector2(4, 4)), false)
	draw_rect(Rect2(Vector2(0.75, 0.75), size - Vector2(1.5, 1.5)), frame if Data.STAGES[d.stage].realm >= 2 else Look.LINE, false, 1.5)
