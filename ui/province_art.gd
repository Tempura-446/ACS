class_name ProvinceArt
## How the nine provinces look on the world map: their names, and the borders between them. Gemini's to repaint.
## Everything is drawn in the units of the map, over the land and under the roads.

static var _lines := PackedVector2Array()

## The borders, found once: wherever two neighbouring points belong to different provinces.
static func borders() -> PackedVector2Array:
	if _lines: return _lines
	var step := 7.0
	for y in int(RegionMap.SIZE.y / step):
		for x in int(RegionMap.SIZE.x / step):
			var p := Vector2(x, y) * step + Vector2.ONE * step / 2
			var here := Nine.at(p)
			if (x + y) % 2 and (Nine.at(p + Vector2(step, 0)) != here or Nine.at(p + Vector2(0, step)) != here): _lines.append(p)
	return _lines

static func draw(ci: CanvasItem, zoom: float) -> void:
	for p: Vector2 in borders(): ci.draw_circle(p, 1.7, Color(0.55, 0.13, 0.08, 0.6))
	if zoom > 3.2: return
	var font := preload("res://fonts/alegreya-sans-latin-700-normal.woff2") as Font
	for k: String in Nine.LANDS:
		var at: Vector2 = Nine.LANDS[k].heart
		var size := 30
		var text: String = Nine.LANDS[k].han
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		ci.draw_string_outline(font, at + Vector2(-w / 2, -40), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 9, Color(0.98, 0.94, 0.82, 0.6))
		ci.draw_string(font, at + Vector2(-w / 2, -40), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0.58, 0.12, 0.08, 0.82))
