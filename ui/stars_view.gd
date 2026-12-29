class_name StarsView
## The star terrace 观星台: carved marble observatory floor with bronze armillary sphere, and the celestial star chart.
## Pictures named buildings/stars, buildings/stars-inside and sky/<sign> take their place.

const NIGHT := Color("10172e")
const GOLD := Color("e7c264")
const PALE := Color("cfe0f2")
const BAD := Color("e8705a")

static func inside(ci: CanvasItem, w: float, d: float) -> void:
	var marble := Color("a8aeb6")
	var dark_m := Color("767e8a")
	var bronze := Color("b88c42")
	var ink := House.O

	# 1. Two-tier carved white-marble & blue-slate celestial observatory terrace (玉阶观星台)
	House.box(ci, 6, 6, 0, w - 12, d - 12, 4.5, dark_m)
	House.box(ci, 13, 13, 4.5, w - 26, d - 26, 5.5, marble)
	House.quad(ci, House.p3(14.5, 14.5, 10.1), House.p3(w - 14.5, 14.5, 10.1), House.p3(w - 14.5, d - 14.5, 10.1), House.p3(14.5, d - 14.5, 10.1), Color("c4cbd2"), false)

	# 2. Deep midnight-indigo inlaid celestial planisphere disc (浑天星盘), cleanly south of pedestal
	var cx := w * 0.5
	var cy := d * 0.56
	House.disc(ci, cx, cy, 10.2, 26.0, Color("5a4424"))
	House.disc(ci, cx, cy, 10.4, 24.4, NIGHT)
	Art.oval(ci, House.p3(cx, cy, 10.45), Vector2(20.0, 5.8), Color("3c629c", 0.30))
	House.ring(ci, cx, cy, 10.45, 24.4, GOLD, 1.7)
	House.ring(ci, cx, cy, 10.45, 18.0, Color(GOLD, 0.55), 1.0)
	House.ring(ci, cx, cy, 10.45, 10.5, Color(GOLD, 0.38), 0.9)
	for k in 8:
		var ang := k * TAU / 8.0
		ci.draw_line(House.p3(cx + cos(ang) * 18.0, cy + sin(ang) * 18.0, 10.5), House.p3(cx + cos(ang) * 24.4, cy + sin(ang) * 24.4, 10.5), Color(GOLD, 0.65), 1.1, true)
	# Luminous Big Dipper (北斗七星) engraved across the sky disc
	var last := Vector2.ZERO
	for i in 7:
		var at := House.p3(cx + [-15, -9, -3.5, 1.8, 3.6, 11.5, 12.5][i], cy + [-2.5, -6.2, -4.5, -1.8, 4.5, 5.4, -1.8][i], 10.6)
		if i: ci.draw_line(last, at, Color(PALE, 0.55), 0.9, true)
		ci.draw_circle(at, 2.8, Color(PALE, 0.22))
		ci.draw_circle(at, 1.6, Color("f6fbff"))
		last = at

	# 3. Back marble balustrade posts + carved bronze Armillary Sphere on north edge (浑天仪)
	var post_fn := func(px: float, py: float) -> void:
		House.box(ci, px, py, 10.0, 4.5, 4.5, 8.5, marble.lightened(0.08))
		ci.draw_circle(House.p3(px + 2.25, py + 2.25, 20.0), 2.2, ink)
		ci.draw_circle(House.p3(px + 2.25, py + 2.25, 20.0), 1.5, GOLD)
	post_fn.call(13.5, 13.5)

	var ax := cx
	var ay := 19.0
	House.box(ci, ax - 6.0, ay - 6.0, 10.0, 12.0, 12.0, 3.2, dark_m)
	House.box(ci, ax - 4.6, ay - 4.6, 13.2, 9.2, 9.2, 10.0, Color("6b492c"))
	House.box(ci, ax - 5.4, ay - 5.4, 23.2, 10.8, 10.8, 2.0, bronze)
	var c := House.p3(ax, ay, 37.5)
	ci.draw_line(House.p3(ax, ay, 25.2), c, ink, 3.4)
	ci.draw_line(House.p3(ax, ay, 25.2), c, bronze.lightened(0.15), 1.8)
	ci.draw_circle(c, 15.5, Color("6ea8e8", 0.16))
	ci.draw_arc(c, 13.0, 0.0, TAU, 36, ink, 3.0, true)
	ci.draw_arc(c, 13.0, 0.0, TAU, 36, bronze.lightened(0.15), 1.6, true)
	for a: float in [0.0, 1.05, 2.1]:
		ci.draw_set_transform(c, a, Vector2(1.0, 0.42))
		ci.draw_arc(Vector2.ZERO, 12.5, 0.0, TAU, 30, GOLD, 1.6, true)
	ci.draw_set_transform(Vector2.ZERO)
	ci.draw_line(c + Vector2(-8.5, -10.5), c + Vector2(8.5, 10.5), Color(GOLD, 0.85), 1.2, true)
	ci.draw_circle(c, 5.0, Color("86d8f8", 0.32))
	ci.draw_circle(c, 3.1, Color("c4f0ff"))
	ci.draw_circle(c + Vector2(-0.9, -0.9), 1.1, Color.WHITE)

	# Front balustrade posts (east, west, south) drawn strictly after planisphere & armillary
	post_fn.call(w - 18.0, 13.5)
	post_fn.call(13.5, d - 18.0)
	post_fn.call(w - 18.0, d - 18.0)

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
		clip_contents = true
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
		var mid := Vector2(size.x * 0.5, size.y * 0.5)
		var made := Pictures.find("sky/chart", Vector2i(size))
		if made:
			draw_texture_rect(made, r, false)
		else:
			# Deep celestial night scroll backdrop with Milky Way nebula & constellations
			draw_style_box(Look.box(NIGHT, 10, 0, Color(GOLD, 0.65), 1), r)
			# Radial indigo-to-zenith nebula glow
			for i in 5:
				var f := 1.0 - float(i) / 5.0
				Art.oval(self, mid, Vector2(size.x * 0.48 * f, size.y * 0.48 * f), Color("24386e", 0.14))
			# Diagonal Milky Way stardust wash (银河)
			for i in 7:
				var t := float(i) / 6.0
				var mp := Vector2(lerpf(size.x * 0.10, size.x * 0.90, t), lerpf(size.y * 0.84, size.y * 0.16, t))
				var nc := Color("466ea8", 0.11) if i % 2 == 0 else Color("6a5296", 0.09)
				Art.oval(self, mp, Vector2(size.x * 0.17, size.y * 0.13), nc)
			# Background starfield with delicate 4-point glints & faint constellation threads
			var luck := RandomNumberGenerator.new()
			luck.seed = int(g.seed)
			var anchors: Array[Vector2] = []
			for i in 90:
				var sp := Vector2(luck.randf_range(10, size.x - 10), luck.randf_range(10, size.y - 10))
				var sr := luck.randf_range(0.5, 1.7)
				var sc := Color(PALE if i % 5 else Color("ffe8b2"), luck.randf_range(0.28, 0.88))
				draw_circle(sp, sr, sc)
				if sr > 1.45:
					draw_line(sp - Vector2(3.2, 0), sp + Vector2(3.2, 0), Color(sc, sc.a * 0.65), 0.9, true)
					draw_line(sp - Vector2(0, 3.2), sp + Vector2(0, 3.2), Color(sc, sc.a * 0.65), 0.9, true)
					if anchors.size() < 8: anchors.append(sp)
			for i in range(1, anchors.size()):
				if anchors[i - 1].distance_to(anchors[i]) < size.x * 0.38:
					draw_line(anchors[i - 1], anchors[i], Color(PALE, 0.12), 0.8, true)
			# Delicate gilded inner celestial corner notches
			var cn := 10.0
			for ox: float in [1.0, -1.0]:
				for oy: float in [1.0, -1.0]:
					var cx := 6.0 if ox > 0 else size.x - 6.0
					var cy := 6.0 if oy > 0 else size.y - 6.0
					draw_line(Vector2(cx, cy + oy * cn), Vector2(cx + ox * cn, cy + oy * cn), Color(GOLD, 0.45), 1.0)
					draw_line(Vector2(cx + ox * cn, cy), Vector2(cx + ox * cn, cy + oy * cn), Color(GOLD, 0.45), 1.0)

		# Concentric astrolabe orbital rings with 12-hour degree tick marks
		var scale_x := size.x / 400.0
		for k in [1, 2, 3]:
			draw_set_transform(mid, 0, Vector2(1.0, 0.56))
			draw_arc(Vector2.ZERO, 62.0 * k * scale_x, 0.0, TAU, 64, Color(GOLD, 0.30 if k == 1 else 0.20), 1.2 if k == 1 else 1.0, true)
		draw_set_transform(Vector2.ZERO)
		for h in 12:
			var ang := h * TAU / 12.0
			var d := Vector2(cos(ang), sin(ang) * 0.56)
			draw_line(mid + d * (180.0 * scale_x), mid + d * (188.0 * scale_x), Color(GOLD, 0.28), 1.0, true)

		_at.clear()
		var n := 0
		for x: Dictionary in g.stars.list:
			var far := clampf((x.at - g.time) / (22.0 * Data.DAY), 0.0, 1.0)
			var a := -2.5 + n * 1.9
			var p := mid + Vector2(cos(a), sin(a) * 0.56) * lerpf(92, 172, far) * scale_x
			p = p.clamp(Vector2(34, 30), size - Vector2(34, 44))
			_at[x.id] = p
			# Faint sight-line linking incoming star sign to the central zenith (drawn under medallions)
			draw_line(mid, p, Color(GOLD if x.known and Stars.SIGNS.get(x.id_, {}).get("good", false) else PALE, 0.12), 1.0, true)
			_sign(p, x.id_ if x.known else "?", false, x.id == pick)
			var days := maxi(1, ceili((x.at - g.time) / float(Data.DAY)))
			_word(p + Vector2(0, 37), Zh.of("%d days" % days) if days > 1 else Zh.of("Tomorrow"), 14, Color(PALE, 0.88))
			n += 1
		var on: Dictionary = g.stars.on
		_sign(mid, on.get("id", ""), true, false)

	func _word(at: Vector2, text: String, px: int, ink: Color) -> void:
		var f := get_theme_default_font()
		draw_string_outline(f, at - Vector2(100, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 200, px, 4, Color("080b18", 0.9))
		draw_string(f, at - Vector2(100, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 200, px, ink)

	func _sign(at: Vector2, id: String, big: bool, chosen: bool) -> void:
		var r := 31.0 if big else 21.5
		var k: Dictionary = Stars.SIGNS.get(id, {})
		var ink: Color = Color(PALE, 0.65) if k.is_empty() else (GOLD if k.good else BAD)
		# Layered celestial aura & double-rimmed astrolabe medallion
		draw_circle(at, r + 7.0, Color(ink, 0.12 if chosen else 0.08), true, -1, true)
		draw_circle(at, r + 4.0, Color(ink, 0.22 if chosen else 0.14), true, -1, true)
		draw_circle(at, r, Color("0b1024"), true, -1, true)
		draw_arc(at, r, 0.0, TAU, 44, ink, 2.6 if chosen else 1.5, true)
		draw_arc(at, r - 3.0, 0.0, TAU, 36, Color(ink, 0.36), 0.9, true)
		for q in 4:
			var cp := at + Vector2.from_angle(q * PI * 0.5) * r
			draw_circle(cp, 1.5 if big else 1.2, Color(ink.lightened(0.35), 0.85))
		if chosen:
			draw_arc(at, r + 5.5, 0.0, TAU, 44, Color(ink.lightened(0.25), 0.78), 1.3, true)
		var made := Pictures.find("sky/" + id, Vector2i(64, 64)) if k else null
		if made:
			draw_texture_rect(made, Rect2(at - Vector2(r, r) * 0.9, Vector2(r, r) * 1.8), false)
			return
		if k:
			_emblem(at, id, r * 0.74, ink)
			_word(at + Vector2(0, 7 if big else 5), k.han.substr(0, 2), 20 if big else 14, ink.lightened(0.28))
		elif id == "?":
			draw_arc(at, r * 0.58, 0.0, TAU, 24, Color(PALE, 0.22), 1.0, true)
			_word(at + Vector2(0, 7), "?", 20, ink)

	## Subtle symbolic geometric star motif behind each of the 14 celestial signs (zero text).
	func _emblem(at: Vector2, id: String, rad: float, ink: Color) -> void:
		var c := Color(ink, 0.26)
		var hi := Color(ink.lightened(0.35), 0.34)
		match id:
			"pearls":
				for i in 5:
					var dx := (i - 2) * rad * 0.38
					draw_circle(at + Vector2(dx, -dx * 0.35), rad * 0.14, hi)
			"scholar":
				for q in 8:
					var ang := q * TAU / 8.0
					draw_line(at + Vector2.from_angle(ang) * (rad * 0.35), at + Vector2.from_angle(ang) * rad, c, 1.3, true)
			"phoenix":
				draw_arc(at + Vector2(0, rad * 0.2), rad * 0.78, PI * 1.1, PI * 1.9, 16, hi, 2.0, true)
				draw_arc(at + Vector2(0, -rad * 0.1), rad * 0.55, PI * 1.15, PI * 1.85, 14, c, 1.4, true)
			"shower":
				for i in 3:
					var o := Vector2((i - 1) * rad * 0.48, (i % 2) * rad * 0.2)
					draw_line(at + o + Vector2(rad * 0.3, -rad * 0.45), at + o + Vector2(-rad * 0.3, rad * 0.45), hi, 1.5, true)
			"wealth":
				draw_arc(at, rad * 0.76, 0.0, TAU, 24, hi, 1.8, true)
				draw_rect(Rect2(at - Vector2.ONE * (rad * 0.34), Vector2.ONE * (rad * 0.68)), c, false, 1.4)
			"crown":
				var pts := PackedVector2Array([at + Vector2(-rad * 0.65, rad * 0.35), at + Vector2(-rad * 0.5, -rad * 0.35), at + Vector2(-rad * 0.16, 0), at + Vector2(0, -rad * 0.6), at + Vector2(rad * 0.16, 0), at + Vector2(rad * 0.5, -rad * 0.35), at + Vector2(rad * 0.65, rad * 0.35)])
				draw_polyline(pts, hi, 1.8, true)
			"jupiter":
				draw_circle(at, rad * 0.46, c)
				draw_set_transform(at, -0.35, Vector2(1.0, 0.42))
				draw_arc(Vector2.ZERO, rad * 0.92, 0.0, TAU, 24, hi, 1.6, true)
				draw_set_transform(Vector2.ZERO)
			"comet":
				draw_line(at + Vector2(-rad * 0.75, rad * 0.5), at + Vector2(rad * 0.55, -rad * 0.4), hi, 2.4, true)
				draw_circle(at + Vector2(rad * 0.45, -rad * 0.32), rad * 0.24, hi)
			"mars":
				draw_circle(at, rad * 0.55, c)
				draw_arc(at, rad * 0.80, 0.0, TAU, 24, hi, 1.4, true)
			"dog":
				draw_circle(at, rad * 0.64, hi)
				draw_circle(at + Vector2(rad * 0.28, -rad * 0.16), rad * 0.54, Color("0b1024"))
			"wolf":
				for s: float in [-1.0, 1.0]:
					draw_polyline(PackedVector2Array([at + Vector2(s * rad * 0.55, -rad * 0.45), at + Vector2(s * rad * 0.22, rad * 0.45), at + Vector2(s * rad * 0.05, -rad * 0.1)]), hi, 1.6, true)
			"moon":
				draw_arc(at, rad * 0.68, 0.4, PI * 1.6, 20, hi, 2.2, true)
				draw_line(at + Vector2(-rad * 0.7, 0), at + Vector2(rad * 0.7, 0), c, 1.6, true)
			"killer":
				for i in 7:
					var ang := i * TAU / 7.0 - PI * 0.5
					draw_circle(at + Vector2.from_angle(ang) * (rad * 0.68), rad * 0.11, hi)
			"venus":
				for q in 2:
					var ang := q * PI * 0.5
					draw_line(at + Vector2.from_angle(ang) * (-rad * 0.9), at + Vector2.from_angle(ang) * (rad * 0.9), hi, 1.6, true)
				draw_circle(at, rad * 0.28, hi)
