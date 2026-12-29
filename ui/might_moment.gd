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
	var a := minf(clampf(_t / 0.18, 0, 1), clampf((LONG - _t) / 0.25, 0, 1))
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.02, 0.04, 0.62 * a))
	var mid := size * Vector2(0.5, 0.42)
	var tall := minf(size.y * 0.3, 260.0)
	# One stroke of a very wide brush from side to side, with ragged ends of its hairs.
	var run := smoothstep(0.0, 0.32, _t)
	for i in 26:
		var y := mid.y + (i / 25.0 - 0.5) * tall
		var off := 60.0 * absf(sin(i * 12.9898))
		var bow := sin(i * 0.9) * 5
		draw_line(Vector2(-10, y + bow), Vector2((size.x + 90) * run - off, y - bow), Color(Look.INK.lerp(ink, 0.1 + 0.025 * sin(i * 3.3)), 0.92 * a), tall / 18.0)
	draw_line(Vector2(0, mid.y - tall * 0.53), Vector2(size.x * run, mid.y - tall * 0.53), Color(ink, a), 2)
	draw_line(Vector2(size.x * (1 - run), mid.y + tall * 0.53), Vector2(size.x, mid.y + tall * 0.53), Color(ink, a), 2)
	var han: String = k.han
	var em := roundi(minf(size.x * 0.86 / han.length(), tall * 0.62))
	for i in han.length():
		var u := smoothstep(0.12 + i * 0.11, 0.3 + i * 0.11, _t)
		if u <= 0: continue
		var s := int(em * lerpf(1.7, 1.0, u))
		var w := _big.get_string_size(han[i], HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
		var at := Vector2(mid.x + (i - (han.length() - 1) / 2.0) * em * 1.02 - w / 2, mid.y + s * 0.3)
		draw_string_outline(_big, at, han[i], HORIZONTAL_ALIGNMENT_LEFT, -1, s, 10, Color(ink, 0.55 * u * a))
		draw_string(_big, at, han[i], HORIZONTAL_ALIGNMENT_LEFT, -1, s, Color(Color("fff6de"), u * a))
	var late := smoothstep(0.55, 0.8, _t) * a
	var wide := minf(size.x - 40, 620.0)
	if foe: _line(Zh.of("The captain of the enemy: %s") % Zh.of(k.name), Vector2(mid.x - wide / 2, mid.y + tall * 0.53 + 44), 24, Color(ink.lightened(0.4), late), wide)
	else:
		_line(Zh.of("%s: %s") % [_who.get("name", ""), Zh.of(k.name)] if not Zh.on else _who.get("name", ""), Vector2(mid.x - wide / 2, mid.y + tall * 0.53 + 44), 24, Color(ink.lightened(0.4), late), wide)
		_line(Zh.of(k.line + "."), Vector2(mid.x - wide / 2, mid.y + tall * 0.53 + 80), 19, Color(Color("fff6de"), late), wide)
	if _face:
		_face.position = Vector2(mid.x - 66, mid.y - tall * 0.53 - 172)
		_face.modulate.a = smoothstep(0.05, 0.3, _t) * a
