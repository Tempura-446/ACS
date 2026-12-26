class_name ShrineView
extends Control
## Villages at the foot of the mountain, what each has built, and the smoke rising to the one they burn it for.

var who := {}
var places := []  ## [name, shrines, faith]

static func make(person: Dictionary, them: Array) -> ShrineView:
	var v := ShrineView.new()
	v.who = person
	v.places = them
	v.custom_minimum_size = Vector2(0, 236)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.clip_contents = true
	return v

func _process(_dt: float) -> void:
	if is_visible_in_tree(): queue_redraw()

func _draw() -> void:
	var w := size.x
	var tall := size.y
	var t := Time.get_ticks_msec() / 1000.0
	for i in 12: draw_rect(Rect2(0, tall * i / 12.0, w, tall / 12.0 + 1), Color("1d2b3f").lerp(Color("c98a5a"), pow(i / 11.0, 1.7) * 0.75))
	for layer in 3:
		var pts := PackedVector2Array([Vector2(0, tall)])
		for i in 25: pts.append(Vector2(w * i / 24.0, tall * (0.52 + layer * 0.13) - (sin(i * 0.9 + layer * 2.1) + sin(i * 0.37 + layer)) * (17 - layer * 4)))
		pts.append(Vector2(w, tall))
		draw_colored_polygon(pts, Color("33485a").lerp(Color("22352e"), layer / 2.0))
	var top := Vector2(w / 2, 58)
	for n in places.size():
		var at := Vector2(w * (n + 0.5) / places.size(), tall - 34)
		var p: Array = places[n]
		if who and p[2] > 0:
			var from := at - Vector2(0, 14)
			for k in 3:
				var line := PackedVector2Array()
				for i in 22:
					var u := i / 21.0
					line.append(from.lerp(top + Vector2(0, 40), u * u * (3 - 2 * u)) + Vector2(sin(u * 7 + t * 0.9 + k * 2 + n) * (3 + 9 * sin(u * PI)), 0))
				draw_polyline(line, Color(0.95, 0.92, 0.85, (0.1 + p[2] * 0.0022)), 3.5 - k, true)
		_shrine(at, p[1])
		var f := get_theme_default_font()
		var px := roundi(15 * Look.scale)
		var wide := w / places.size()
		draw_string(f, Vector2(at.x - wide / 2, tall - 8), tr(p[0]), HORIZONTAL_ALIGNMENT_CENTER, wide, px, Look.TEXT)
	# the one it is burnt for, on a cloud, with a ring of light that grows with what is believed
	if who.is_empty(): return
	var faith: float = places.reduce(func(v: float, p: Array) -> float: return v + p[2], 0.0) / 300.0
	for i in 5: draw_arc(top, 50 + i * 3.0 + sin(t * 1.5 + i) * 1.2, 0, TAU, 56, Color(1.0, 0.84, 0.5, (0.12 + 0.5 * faith) * (1.0 - i / 5.0)), 2.5, true)
	draw_circle(top, 48, Color(1, 0.86, 0.55, 0.12 + 0.2 * faith))
	draw_texture_rect(Studio.me.picture(who, "bust"), Rect2(top - Vector2(36, 45), Vector2(72, 90)), false)
	for i in 7: draw_circle(top + Vector2((i - 3) * 14, 47 + absf(i - 3) * -1.5 + sin(t + i) * 1.0), 10.0 - absf(i - 3) * 1.4, Color(0.93, 0.93, 0.95, 0.92))

func _shrine(at: Vector2, n: int) -> void:
	var red := Color("a8432f")
	var roof := Color("38505c")
	var s := 0.75 + 0.28 * n
	draw_circle(at + Vector2(0, 2), 15 * s, Color(0, 0, 0, 0.22))
	if n == 0:
		draw_rect(Rect2(at - Vector2(8, 5), Vector2(16, 7)), Color("8a8272"))
		draw_circle(at - Vector2(0, 7), 3.4, Color("d8c9a4"))
	else:
		draw_rect(Rect2(at + Vector2(-13, -3) * s, Vector2(26, 5) * s), Color("8a8272"))
		draw_rect(Rect2(at + Vector2(-10, -17) * s, Vector2(20, 14) * s), red)
		draw_rect(Rect2(at + Vector2(-3, -12) * s, Vector2(6, 9) * s), Color("2b1a18"))
		draw_colored_polygon(PackedVector2Array([at + Vector2(-17, -16) * s, at + Vector2(-8, -25) * s, at + Vector2(8, -25) * s, at + Vector2(17, -16) * s]), roof)
		draw_line(at + Vector2(-17, -16) * s, at + Vector2(17, -16) * s, Look.GOLD, 1.5)
		if n == 3:
			draw_rect(Rect2(at + Vector2(-6, -33) * s, Vector2(12, 8) * s), red)
			draw_colored_polygon(PackedVector2Array([at + Vector2(-11, -32) * s, at + Vector2(0, -41) * s, at + Vector2(11, -32) * s]), roof)
	for k in 3: draw_line(at + Vector2(-3 + k * 3, 3), at + Vector2(-3 + k * 3, -3), Color("e07a4a"), 1.2)
