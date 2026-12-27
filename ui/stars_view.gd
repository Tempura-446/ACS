class_name StarsView
## Plain starting drawings for the star terrace 观星台: the floor of the room, and the chart of the sky on its page.
## Pictures named buildings/stars, buildings/stars-inside and sky/<sign> take their place.

const NIGHT := Color("131a33")
const GOLD := Color("e7c264")
const PALE := Color("cfe0f2")
const BAD := Color("e8705a")

static func inside(ci: CanvasItem, w: float, d: float) -> void:
	for k in 2: House.box(ci, 8 + k * 9, 8 + k * 9, k * 5, w - 16 - k * 18, d - 16 - k * 18, 5, Color("8f979f").lightened(k * 0.1))
	House.disc(ci, w / 2, d / 2, 10.4, 26, NIGHT)
	House.ring(ci, w / 2, d / 2, 10.4, 26, GOLD, 1.6)
	House.ring(ci, w / 2, d / 2, 10.4, 17, Color(GOLD, 0.6), 1.0)
	var last := Vector2.ZERO
	for i in 7:
		var at := House.p3(w / 2 + [-17, -10, -4, 2, 4, 13, 14][i], d / 2 + [-3, -7, -5, -2, 5, 6, -2][i], 10.6)
		if i: ci.draw_line(last, at, Color(PALE, 0.5), 0.8, true)
		ci.draw_circle(at, 1.7, PALE)
		last = at
	# The armillary sphere on its foot.
	var c := House.p3(w / 2, d / 2 - 30, 32)
	House.box(ci, w / 2 - 6, d / 2 - 36, 5, 12, 12, 14, Color("7a5a3a"))
	for a: float in [0.0, 1.05, 2.1]:
		ci.draw_set_transform(c, a, Vector2(1, 0.42))
		ci.draw_arc(Vector2.ZERO, 12, 0, TAU, 28, GOLD, 1.7, true)
	ci.draw_set_transform(Vector2.ZERO)
	ci.draw_circle(c, 3, Color("9fd8ee"))

## The sky over us: what lies over the valley in the middle, and what is on its way around it, the nearer the sooner.
class Chart extends Control:
	var g: Dictionary
	var pick := -1
	var picked: Callable
	var _at := {}

	func _init(game: Dictionary, chosen: int, cb: Callable) -> void:
		g = game
		pick = chosen
		picked = cb
		custom_minimum_size = Vector2(0, 250)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mouse_filter = Control.MOUSE_FILTER_PASS

	func _gui_input(e: InputEvent) -> void:
		if not (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed): return
		for id: int in _at:
			if _at[id].distance_to(e.position) < 34:
				accept_event()
				picked.call(id)
				return

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var made := Pictures.find("sky/chart", Vector2i(size))
		if made: draw_texture_rect(made, r, false)
		else:
			draw_style_box(Look.box(NIGHT, 10, 0, Color(GOLD, 0.6), 1), r)
			var luck := RandomNumberGenerator.new()
			luck.seed = int(g.seed)
			for i in 70: draw_circle(Vector2(luck.randf_range(8, size.x - 8), luck.randf_range(8, size.y - 8)), luck.randf_range(0.5, 1.5), Color(PALE, luck.randf_range(0.25, 0.8)))
		var mid := Vector2(size.x / 2, size.y / 2)
		for k in [1, 2, 3]:
			draw_set_transform(mid, 0, Vector2(1, 0.56))
			draw_arc(Vector2.ZERO, 62 * k * size.x / 400.0, 0, TAU, 64, Color(GOLD, 0.24), 1.0, true)
		draw_set_transform(Vector2.ZERO)
		_at.clear()
		var on: Dictionary = g.stars.on
		_sign(mid, on.get("id", ""), true, false)
		var n := 0
		for x: Dictionary in g.stars.list:
			var far := clampf((x.at - g.time) / (22.0 * Data.DAY), 0.0, 1.0)
			var a := -2.5 + n * 1.9
			var p := mid + Vector2(cos(a), sin(a) * 0.56) * lerpf(92, 172, far) * size.x / 400.0
			p = p.clamp(Vector2(34, 30), size - Vector2(34, 44))
			_at[x.id] = p
			_sign(p, x.id_ if x.known else "?", false, x.id == pick)
			var days := maxi(1, ceili((x.at - g.time) / float(Data.DAY)))
			_word(p + Vector2(0, 37), Zh.of("%d days" % days) if days > 1 else Zh.of("Tomorrow"), 14, Color(PALE, 0.85))
			n += 1

	func _word(at: Vector2, text: String, px: int, ink: Color) -> void:
		var f := get_theme_default_font()
		draw_string(f, at - Vector2(100, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 200, px, ink)

	func _sign(at: Vector2, id: String, big: bool, chosen: bool) -> void:
		var r := 30.0 if big else 21.0
		var k: Dictionary = Stars.SIGNS.get(id, {})
		var ink: Color = Color(PALE, 0.6) if k.is_empty() else (GOLD if k.good else BAD)
		draw_circle(at, r + 5, Color(ink, 0.16), true, -1, true)
		draw_circle(at, r, Color("0d1226"), true, -1, true)
		draw_arc(at, r, 0, TAU, 40, ink, 2.6 if chosen else 1.4, true)
		if chosen: draw_arc(at, r + 5, 0, TAU, 40, Color(ink, 0.7), 1.2, true)
		var made := Pictures.find("sky/" + id, Vector2i(64, 64)) if k else null
		if made: draw_texture_rect(made, Rect2(at - Vector2(r, r) * 0.9, Vector2(r, r) * 1.8), false)
		elif k: _word(at + Vector2(0, 7 if big else 5), k.han.substr(0, 2), 21 if big else 15, ink.lightened(0.2))
		elif id == "?": _word(at + Vector2(0, 7), "?", 20, ink)
