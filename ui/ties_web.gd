class_name TiesWeb
extends Control
## One face in the middle, and the people closest to them around it. Warm lines hold, red ones pull.

signal picked(i: int)
var mid: Dictionary
var ties: Array = []

func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_face(mid, 74, -1)
	for i in ties.size(): _face(ties[i].who, 54, i)
	resized.connect(_lay)
	_lay()

func _face(d: Dictionary, px: int, i: int) -> void:
	var p: Control = Portrait.make(d, px)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.set_meta("i", i)
	add_child(p)

func _at(i: int) -> Vector2:
	var hub := size / 2 - Vector2(0, 8)
	if i < 0: return hub
	var way := Vector2.from_angle(-PI / 2 + (i + (0.5 if ties.size() in [2, 4] else 0.0)) * TAU / ties.size())
	# The closer two people are, the closer they stand.
	var far := lerpf(1.0, 0.86, clampf(absf(ties[i].v) / 100.0, 0, 1))
	return hub + way * Vector2(size.x / 2 - 34, size.y / 2 - 50) * far

func _lay() -> void:
	for c: Control in get_children():
		c.size = c.custom_minimum_size
		c.position = _at(c.get_meta("i")) - c.size / 2
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	for i in ties.size():
		if _at(i).distance_to(e.position) > 42: continue
		picked.emit(i)
		accept_event()
		return

func _draw() -> void:
	var font := get_theme_default_font()
	var hub := _at(-1)
	for i in 3: draw_arc(hub, 52 + i * 34, 0, TAU, 60, Color(Look.LINE, 0.22 - i * 0.05), 1, true)
	for i in ties.size():
		var c := Color(TiesPage.TONE[ties[i].kind])
		var to := _at(i)
		var w := 2.0 + absf(ties[i].v) * 0.05
		if ties[i].kind == "foe":
			# A quarrel does not run straight.
			var side := (to - hub).orthogonal().normalized()
			var pts := PackedVector2Array()
			for k in 13: pts.append(hub.lerp(to, k / 12.0) + side * (0 if k in [0, 12] else (4 if k % 2 else -4)))
			draw_polyline(pts, c, w, true)
		else: draw_line(hub, to, c, w, true)
	for i in ties.size():
		var c := Color(TiesPage.TONE[ties[i].kind])
		var text := Zh.of(Lives.short(ties[i].who))
		var x := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		var at := _at(i) + Vector2(-x / 2, 51)
		draw_rect(Rect2(_at(i) - Vector2(29, 36), Vector2(58, 72)), c, false, 2)
		draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 6, Look.INK)
		draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, c.lightened(0.25))
