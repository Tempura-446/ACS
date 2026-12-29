class_name MightMoment
extends Control
## The breath before a great power falls 神通现世: the world stands still, and its name is written across the sky. A tap lets it go on.

const LONG := 1.5
var on: bool:
	get: return visible
var _t := 0.0
var _x := {}
var _who := {}
var _face: Control
var _big: Font = preload("res://fonts/alegreya-latin-700-normal.woff2")

func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	hide()

func begin(x: Dictionary, who: Dictionary) -> void:
	_x = x
	_who = who
	_t = 0.0
	if _face: _face.queue_free()
	_face = null
	if who:
		_face = Portrait.make(who, 132)
		_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_face)
	show()
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if (e is InputEventMouseButton or e is InputEventScreenTouch) and e.pressed and _t > 0.15: _t = maxf(_t, LONG - 0.2)
	accept_event()

func _process(dt: float) -> void:
	if not visible: return
	_t += minf(dt, 0.05)
	if _t >= LONG:
		hide()
		return
	queue_redraw()

func _line(text: String, at: Vector2, size_: int, col: Color, wide: float) -> void:
	var font: Font = get_theme_default_font()
	draw_multiline_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_CENTER, wide, size_, 3, 8, Color(Look.INK, col.a * 0.9))
	draw_multiline_string(font, at, text, HORIZONTAL_ALIGNMENT_CENTER, wide, size_, 3, col)

func _draw() -> void:
	if not _x: return
	var foe: bool = _x.foe
	var k: Dictionary = Might.LIST[_x.k]
	var ink := WarLight.ink(k.el, foe)
	var gold := Color("ffd873") if not foe else Color("ff7a5c")
	var a := minf(clampf(_t / 0.16, 0.0, 1.0), clampf((LONG - _t) / 0.25, 0.0, 1.0))
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.02, 0.04, 0.68 * a))
	var mid := size * Vector2(0.5, 0.43)
	var tall := minf(size.y * 0.30, 260.0)
	var run := smoothstep(0.0, 0.30, _t)

	# Rotating translucent celestial Bagua mandala behind the ink slash
	var mand_r := tall * 0.92 * smoothstep(0.0, 0.34, _t)
	if mand_r > 8.0:
		var rot := _t * (0.55 if not foe else -0.65)
		draw_arc(mid, mand_r, 0, TAU, 48, Color(ink, 0.28 * a), 2.6, true)
		draw_arc(mid, mand_r * 0.78, 0, TAU, 40, Color(gold, 0.22 * a), 1.6, true)
		var oct := PackedVector2Array()
		for i in 9:
			var ang := rot + float(i) * TAU / 8.0
			oct.append(mid + Vector2.from_angle(ang) * mand_r * 0.92)
			if i < 8:
				draw_line(mid + Vector2.from_angle(ang) * mand_r * 0.74, mid + Vector2.from_angle(ang) * mand_r * 1.06, Color(ink, 0.24 * a), 1.8, true)
		draw_polyline(oct, Color(gold, 0.22 * a), 1.6, true)

	# Solid rich Sumi-e ink brush slash with organic ragged bristle edges (no horizontal striping)
	var slash_w := (size.x + 60.0) * run
	var top_y := mid.y - tall * 0.50
	var bot_y := mid.y + tall * 0.50
	var ink_base := Look.INK.lerp(ink, 0.14)
	# Core lush ink wash body
	draw_rect(Rect2(Vector2(-10.0, top_y + 4.0), Vector2(slash_w, tall - 8.0)), Color(ink_base, 0.90 * a))
	# Soft inner elemental Qi band glow through center of the slash
	draw_rect(Rect2(Vector2(-10.0, mid.y - tall * 0.28), Vector2(slash_w * 0.96, tall * 0.56)), Color(ink, 0.14 * a))
	# Organic ragged dry-brush bristle tails (飞白) along top, bottom, and trailing tip
	for i in 12:
		var fi := float(i) / 11.0
		var y_br := mid.y + (fi - 0.5) * tall * 0.92
		var tail_len := (48.0 + 72.0 * absf(sin(float(i) * 7.3 + 0.9))) * run
		draw_line(Vector2(slash_w - 28.0, y_br), Vector2(slash_w + tail_len, y_br + sin(float(i) * 2.1) * 4.0), Color(ink_base, 0.72 * a), tall / 14.0)
	for i in 7:
		var qy := mid.y + (float(i) - 3.0) * (tall * 0.13)
		var qx0 := size.x * 0.05 * float(i % 3)
		var qx1 := size.x * (0.38 + 0.62 * run)
		draw_line(Vector2(qx0, qy), Vector2(qx1, qy - 4.0), Color(ink.lightened(0.42), (0.12 - 0.01 * float(i)) * a), 2.4, true)

	# Ink splatter droplets & rising elemental sparks along the slash
	for i in 18:
		var sx := fposmod(sin(float(i) * 78.233) * 43758.5453, 1.0)
		var sy := fposmod(sin(float(i) * 19.191) * 19283.123, 1.0)
		if sx > run * 1.05: continue
		var sp := Vector2(sx * size.x, mid.y + (sy - 0.5) * tall * 1.38 - _t * (18.0 + float(i % 4) * 10.0))
		if i % 3 == 0:
			draw_circle(sp, 2.0 + float(i % 3) * 1.4, Color(Look.INK, 0.72 * a))
		else:
			draw_circle(sp, 1.8 + float(i % 2) * 1.2, Color(gold if i % 2 == 0 else ink.lightened(0.4), 0.80 * a))

	# Crisp double gilded-and-elemental scroll fillets framing the brush slash
	var fil_top := mid.y - tall * 0.53
	var fil_bot := mid.y + tall * 0.53
	draw_line(Vector2(0, fil_top), Vector2(size.x * run, fil_top), Color(gold, 0.94 * a), 2.6, true)
	draw_line(Vector2(0, fil_top + 5.0), Vector2(size.x * run * 0.94, fil_top + 5.0), Color(ink, 0.65 * a), 1.3, true)
	draw_line(Vector2(size.x * (1.0 - run), fil_bot), Vector2(size.x, fil_bot), Color(gold, 0.94 * a), 2.6, true)
	draw_line(Vector2(size.x * (1.0 - run * 0.94), fil_bot - 5.0), Vector2(size.x, fil_bot - 5.0), Color(ink, 0.65 * a), 1.3, true)

	# Giant dramatic calligraphy characters slamming onto the brush slash
	var han: String = k.han
	var em := roundi(minf(size.x * 0.76 / float(han.length()), tall * 0.60))
	var last_x := mid.x
	for i in han.length():
		var u := smoothstep(0.11 + float(i) * 0.10, 0.28 + float(i) * 0.10, _t)
		if u <= 0.0: continue
		var s := int(float(em) * lerpf(1.72, 1.0, u))
		var w := _big.get_string_size(han[i], HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
		var cx := mid.x - 10.0 + (float(i) - float(han.length() - 1) / 2.0) * float(em) * 1.02
		last_x = cx + float(em) * 0.56
		var at := Vector2(cx - w / 2.0, mid.y + float(s) * 0.31)
		draw_string_outline(_big, at + Vector2(3, 4), han[i], HORIZONTAL_ALIGNMENT_LEFT, -1, s, 12, Color(Look.INK, 0.72 * u * a))
		draw_string_outline(_big, at, han[i], HORIZONTAL_ALIGNMENT_LEFT, -1, s, 9, Color(ink, 0.62 * u * a))
		draw_string(_big, at, han[i], HORIZONTAL_ALIGNMENT_LEFT, -1, s, Color(Color("fff8e4"), u * a))

	# Decorative vermilion Cinnabar Seal Stamp (朱文印章) cleanly beside the final character
	var seal_u := smoothstep(0.46, 0.58, _t)
	if seal_u > 0.0:
		var sr := minf(float(em) * 0.22, 22.0) * lerpf(1.5, 1.0, seal_u)
		var sc := Vector2(minf(size.x - sr - 14.0, last_x + sr * 1.05), mid.y + tall * 0.22)
		var srect := Rect2(sc - Vector2(sr, sr), Vector2(sr * 2.0, sr * 2.0))
		var seal_col := Color("c83428") if not foe else Color("e03c2c")
		draw_rect(srect, Color(seal_col, 0.90 * seal_u * a), true)
		draw_rect(srect.grow(-2.2), Color(Color("fff2d4"), 0.84 * seal_u * a), false, 1.5)
		# Stylized geometric seal-carving strokes inside (no text!)
		draw_line(sc + Vector2(-sr * 0.44, -sr * 0.34), sc + Vector2(sr * 0.44, -sr * 0.34), Color(Color("fff2d4"), 0.84 * seal_u * a), 1.5)
		draw_line(sc + Vector2(0, -sr * 0.54), sc + Vector2(0, sr * 0.54), Color(Color("fff2d4"), 0.84 * seal_u * a), 1.5)
		draw_line(sc + Vector2(-sr * 0.38, sr * 0.28), sc + Vector2(sr * 0.38, sr * 0.28), Color(Color("fff2d4"), 0.84 * seal_u * a), 1.5)

	var late := smoothstep(0.52, 0.78, _t) * a
	var wide := minf(size.x - 40.0, 620.0)
	if foe: _line(Zh.of("The captain of the enemy: %s") % Zh.of(k.name), Vector2(mid.x - wide / 2.0, fil_bot + 44.0), 24, Color(ink.lightened(0.42), late), wide)
	else:
		_line(Zh.of("%s: %s") % [_who.get("name", ""), Zh.of(k.name)] if not Zh.on else _who.get("name", ""), Vector2(mid.x - wide / 2.0, fil_bot + 44.0), 24, Color(ink.lightened(0.42), late), wide)
		_line(Zh.of(k.line + "."), Vector2(mid.x - wide / 2.0, fil_bot + 80.0), 19, Color(Color("fff6de"), late), wide)
	if _face:
		var fa := smoothstep(0.05, 0.28, _t) * a
		var fpos := Vector2(mid.x - 66.0, maxf(18.0, fil_top - 180.0))
		var frect := Rect2(fpos, Vector2(132.0, 165.0))
		# Soft elemental shrine halo & double-gilded corner-bracket frame hugging the rectangular portrait
		draw_rect(frect.grow(10.0), Color(ink, 0.16 * fa))
		draw_rect(frect.grow(5.5), Color(gold, 0.86 * fa), false, 2.2)
		draw_rect(frect.grow(9.5), Color(ink.lightened(0.35), 0.50 * fa), false, 1.3)
		# Four crisp gilded corner ornaments & top diamond jewel
		var cl := 14.0
		for cx_s: float in [-1.0, 1.0]:
			for cy_s: float in [-1.0, 1.0]:
				var corner := frect.get_center() + Vector2(cx_s * (frect.size.x * 0.5 + 8.0), cy_s * (frect.size.y * 0.5 + 8.0))
				draw_line(corner, corner - Vector2(cx_s * cl, 0), Color(gold, 0.95 * fa), 2.8, true)
				draw_line(corner, corner - Vector2(0, cy_s * cl), Color(gold, 0.95 * fa), 2.8, true)
		var top_mid := Vector2(mid.x, frect.position.y - 8.5)
		draw_colored_polygon(PackedVector2Array([top_mid + Vector2(0, -6), top_mid + Vector2(6, 0), top_mid + Vector2(0, 6), top_mid + Vector2(-6, 0)]), Color(gold, 0.95 * fa))
		_face.position = fpos
		_face.modulate.a = fa

