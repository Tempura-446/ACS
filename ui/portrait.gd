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
	# What the demonic way does to a face, once everyone knows. Until there is a picture for it, a stain rises from below.
	var stained: bool = Demonic.openly(d)
	if stained:
		var deep := Demonic.deep(d)
		var mark := Pictures.find("marks/" + ["stain", "deep", "lost"][deep], Vector2i(128, 160))
		var at := Rect2(Vector2(2, 2), size - Vector2(4, 4))
		if mark: draw_texture_rect(mark, at, false)
		else:
			var up: float = at.size.y * [0.25, 0.45, 0.7][deep]
			var low: float = at.end.y - up
			draw_polygon(PackedVector2Array([Vector2(at.position.x, low), Vector2(at.end.x, low), at.end, Vector2(at.position.x, at.end.y)]), PackedColorArray([Color(0.35, 0.0, 0.08, 0.0), Color(0.35, 0.0, 0.08, 0.0), Color(0.35, 0.0, 0.08, 0.75), Color(0.35, 0.0, 0.08, 0.75)]))
	draw_rect(Rect2(Vector2(0.75, 0.75), size - Vector2(1.5, 1.5)), Look.CINNABAR if stained else frame if Data.STAGES[d.stage].realm >= 2 else Look.LINE, false, 1.5)
