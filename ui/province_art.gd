class_name ProvinceArt
## How the nine provinces look on the world map: subtle mineral watercolor washes,
## hand-inked cartographic borders, and imperial vermilion seal cartouches.
## Everything is drawn in the units of the map, over the land and under the roads.

const STEP := 4.0
const TITLE_FONT := preload("res://fonts/alegreya-latin-700-normal.woff2")
const SUB_FONT := preload("res://fonts/alegreya-sans-latin-700-normal.woff2")

## Subtle mineral pigment wash per province so each land carries its own Shan-Shui mood.
const TINTS := {
	"cloud": Color("88a68c", 0.08),
	"frost": Color("b8d2e2", 0.16),
	"night": Color("3f436b", 0.16),
	"marsh": Color("4e8a8d", 0.13),
	"brine": Color("32658e", 0.15),
	"flame": Color("c45a36", 0.13),
	"rouge": Color("c57182", 0.12),
	"iron":  Color("6e7580", 0.12),
	"crag":  Color("a9844e", 0.12),
}

static var _baked := false
static var _lines := PackedVector2Array()
static var _edge_segs := PackedVector2Array()
static var _wash_tex: ImageTexture

## Computes province washes and exact frontier segments once on a 4-unit grid.
static func _ensure_baked() -> void:
	if _baked:
		return
	_baked = true
	var cols := int(RegionMap.SIZE.x / STEP)
	var rows := int(RegionMap.SIZE.y / STEP)
	var grid: Array[String] = []
	grid.resize(cols * rows)
	for y in rows:
		var wy := (float(y) + 0.5) * STEP
		var row_off := y * cols
		for x in cols:
			var wx := (float(x) + 0.5) * STEP
			grid[row_off + x] = Nine.at(Vector2(wx, wy))

	var is_edge: Array[bool] = []
	is_edge.resize(cols * rows)
	is_edge.fill(false)

	# Extract smooth dual-grid Marching Squares boundary segments (zero stairsteps at high zoom).
	for y in rows - 1:
		var row0 := y * cols
		var row1 := (y + 1) * cols
		for x in cols - 1:
			var a: String = grid[row0 + x]
			var b: String = grid[row0 + x + 1]
			var c: String = grid[row1 + x]
			var d: String = grid[row1 + x + 1]
			if a == b and b == c and c == d:
				continue
			var pts: Array[Vector2] = []
			if a != b:
				is_edge[row0 + x] = true
				is_edge[row0 + x + 1] = true
				pts.append(Vector2(float(x + 1) * STEP, (float(y) + 0.5) * STEP))
			if c != d:
				is_edge[row1 + x] = true
				is_edge[row1 + x + 1] = true
				pts.append(Vector2(float(x + 1) * STEP, (float(y) + 1.5) * STEP))
			if a != c:
				is_edge[row0 + x] = true
				is_edge[row1 + x] = true
				pts.append(Vector2((float(x) + 0.5) * STEP, float(y + 1) * STEP))
			if b != d:
				is_edge[row0 + x + 1] = true
				is_edge[row1 + x + 1] = true
				pts.append(Vector2((float(x) + 1.5) * STEP, float(y + 1) * STEP))
			var center := Vector2(float(x + 1) * STEP, float(y + 1) * STEP)
			if pts.size() == 2:
				_edge_segs.append(pts[0])
				_edge_segs.append(pts[1])
			elif pts.size() >= 3:
				for pt: Vector2 in pts:
					_edge_segs.append(center)
					_edge_segs.append(pt)
			if (x + y) % 2 == 0:
				_lines.append(center)

	# Bake subtle province tint + soft antique frontier shading into one smooth GPU texture.
	var img := Image.create_empty(cols, rows, false, Image.FORMAT_RGBA8)
	var rim_col := Color("6e251a", 0.20)
	for y in rows:
		var row_off := y * cols
		for x in cols:
			var col: Color = TINTS.get(grid[row_off + x], Color(0, 0, 0, 0))
			if is_edge[row_off + x]:
				col = col.blend(rim_col)
			elif (x > 0 and is_edge[row_off + x - 1]) or (x + 1 < cols and is_edge[row_off + x + 1]) or (y > 0 and is_edge[row_off - cols + x]) or (y + 1 < rows and is_edge[row_off + cols + x]):
				col = col.blend(Color(rim_col.r, rim_col.g, rim_col.b, 0.08))
			img.set_pixel(x, y, col)
	img.generate_mipmaps()
	_wash_tex = ImageTexture.create_from_image(img)

## The borders, found once: wherever two neighbouring points belong to different provinces.
static func borders() -> PackedVector2Array:
	_ensure_baked()
	return _lines

static func draw(ci: CanvasItem, zoom: float) -> void:
	_ensure_baked()
	if _wash_tex:
		ci.draw_texture_rect(_wash_tex, Rect2(Vector2.ZERO, RegionMap.SIZE), false)

	# Hand-inked double-line cartographic frontier: warm parchment halo + cinnabar-umber ink border + subtle bronze junction studs.
	if _edge_segs.size() >= 2:
		var border_alpha := clampf(0.92 - maxf(0.0, zoom - 2.6) * 0.15, 0.42, 0.92)
		ci.draw_multiline(_edge_segs, Color("f6ebd0", 0.42 * border_alpha), 4.0, true)
		ci.draw_multiline(_edge_segs, Color("7c2218", 0.78 * border_alpha), 1.75, true)
		ci.draw_multiline(_edge_segs, Color("d4a44c", 0.32 * border_alpha), 0.75, true)

	# Imperial vermilion province cartouches, fading gently as the player zooms in close.
	var fade := clampf((3.6 - zoom) / 1.1, 0.0, 1.0)
	if fade <= 0.02:
		return
	var font := TITLE_FONT as Font
	var sub_font := SUB_FONT as Font
	var han_px := 26
	var sub_px := 13
	for k: String in Nine.LANDS:
		var land: Dictionary = Nine.LANDS[k]
		var at: Vector2 = land.heart + Vector2(0.0, -52.0)
		var han: String = land.han
		var tw := font.get_string_size(han, HORIZONTAL_ALIGNMENT_LEFT, -1, han_px).x
		var pad_x := 12.0
		var box_w := tw + pad_x * 2.0
		var box_h := 35.0
		var rect := Rect2(at.x - box_w * 0.5, at.y - box_h * 0.5, box_w, box_h)

		# Subtle lacquer drop halo + warm aged-silk stamp backing.
		ci.draw_rect(rect.grow(2.2), Color("1e120e", 0.20 * fade))
		ci.draw_rect(rect, Color("f5ebd2", 0.84 * fade))
		# Outer & inner vermilion imperial seal frame with delicate corner fretwork (回纹角).
		var seal_col := Color("8b1f16", 0.92 * fade)
		var seal_in := Color("b83c28", 0.54 * fade)
		var gold_in := Color("c99944", 0.58 * fade)
		ci.draw_rect(rect, seal_col, false, 2.1)
		ci.draw_rect(rect.grow(-3.4), seal_in, false, 0.95)
		for corner: Array in [
			[rect.position + Vector2(1.5, 1.5), Vector2(1, 1)],
			[Vector2(rect.end.x - 1.5, rect.position.y + 1.5), Vector2(-1, 1)],
			[Vector2(rect.position.x + 1.5, rect.end.y - 1.5), Vector2(1, -1)],
			[rect.end - Vector2(1.5, 1.5), Vector2(-1, -1)],
		]:
			var cp: Vector2 = corner[0]
			var cs: Vector2 = corner[1]
			ci.draw_polyline(PackedVector2Array([cp + Vector2(cs.x * 5.5, 0), cp, cp + Vector2(0, cs.y * 5.5)]), gold_in, 1.2)
		# Songti serif Han province title centered inside cartouche.
		var base_y := rect.position.y + box_h * 0.5 + han_px * 0.34
		ci.draw_string_outline(font, Vector2(at.x - tw * 0.5, base_y), han, HORIZONTAL_ALIGNMENT_LEFT, -1, han_px, 3, Color("fbf4e1", 0.78 * fade))
		ci.draw_string(font, Vector2(at.x - tw * 0.5, base_y), han, HORIZONTAL_ALIGNMENT_LEFT, -1, han_px, Color("7c1810", 0.96 * fade))

		# Refined English province tag tucked below the seal when playing in English.
		if not Zh.on:
			var en: String = (land.name as String).replace(" Province", "")
			var ew := sub_font.get_string_size(en, HORIZONTAL_ALIGNMENT_LEFT, -1, sub_px).x
			var ey := rect.end.y + 13.5
			ci.draw_string_outline(sub_font, Vector2(at.x - ew * 0.5, ey), en, HORIZONTAL_ALIGNMENT_LEFT, -1, sub_px, 4, Color("f6edd6", 0.88 * fade))
			ci.draw_string(sub_font, Vector2(at.x - ew * 0.5, ey), en, HORIZONTAL_ALIGNMENT_LEFT, -1, sub_px, Color("421e16", 0.94 * fade))
