class_name RegionMap
extends Control
## The painted map of the lands around the valley. Tap a place to choose it.

const SIZE := Vector2(392, 430)
signal chosen(id: int)
var g: Dictionary
var picked := -1:
	set(v):
		picked = v
		queue_redraw()
var _press := Vector2.INF
static var _land: Texture2D

func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _ready() -> void:
	_fit()
	get_viewport().size_changed.connect(_fit)

## Shrinks to leave room for the panel below it.
func _fit() -> void:
	var view := get_viewport().get_visible_rect().size
	var k := minf(1.0, minf((view.x - 34) / SIZE.x, (view.y - 34 if view.x > view.y else view.y * 0.5) / SIZE.y))
	custom_minimum_size = SIZE * k
	queue_redraw()

func _k() -> float: return custom_minimum_size.x / SIZE.x

func _gui_input(e: InputEvent) -> void:
	if not e is InputEventMouseButton or e.button_index != MOUSE_BUTTON_LEFT: return
	if e.pressed:
		_press = e.position
		return
	if _press.distance_to(e.position) > 16: return
	var best := 34.0
	var got := -1
	for s: Dictionary in g.region.sites:
		var far := Vector2(s.x, s.y).distance_to(e.position / _k())
		if far < best:
			best = far
			got = s.id
	if got >= 0: chosen.emit(got)

func _process(_dt: float) -> void:
	if g and (g.region.trips or g.realm): queue_redraw()

func _draw() -> void:
	if g.is_empty(): return
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE * _k())
	draw_texture_rect(Studio.me.paint("land%d" % g.seed, Vector2i(SIZE), Vector2.ZERO, 1.0, func(ci: CanvasItem) -> void: _paint_land(ci), false), Rect2(Vector2.ZERO, SIZE), false)
	for t: Dictionary in g.region.trips:
		var s := Region.site(g, t.site)
		draw_dashed_line(Region.HOME, Vector2(s.x, s.y), Look.CINNABAR, 2.5, 7)
	var font := preload("res://fonts/alegreya-sans-latin-700-normal.woff2") as Font
	for s: Dictionary in g.region.sites:
		var at := Vector2(s.x, s.y)
		if Relics.here(g, s.id):
			for i in 3: draw_arc(at, 17 + i * 5, 0, TAU, 28, Color(Look.LEGEND, 0.9 - i * 0.28), 2.4)
		if g.realm and g.realm.site == s.id:
			for i in 4: draw_arc(at, 15 + fposmod(i * 6 + Time.get_ticks_msec() / 90.0, 24), 0, TAU, 28, Color(Look.EL[g.realm.el].lightened(0.3), 0.75 if g.realm.state != "near" else 0.35), 2)
		if s.id == picked: draw_arc(at, 20, 0, TAU, 28, Look.GOLD, 3)
		var bell: bool = s.sect != "" and s.sect == Demonic.sect(g)
		var lair := Pictures.find("sites/seat-demonic", Vector2i(44, 44)) if bell else null
		draw_texture(lair if lair else _site_picture(s.kind if s.known else "mist"), at - Vector2(22, 30))
		if s.known and s.owner:
			var flag := at + Vector2(11, -24)
			draw_line(flag, flag + Vector2(0, 20), Look.INK, 2.4)
			draw_rect(Rect2(flag, Vector2(13, 9)), Look.INK)
			draw_rect(Rect2(flag + Vector2(1, 1), Vector2(11, 7)), Look.GOLD if s.owner == "us" else Look.EL[Sects.ALL[s.owner].el])
		if s.threat and s.owner == "us": draw_arc(at, 23, 0, TAU, 28, Look.CINNABAR, 3)
		if s.kind == "seat":
			var st: Dictionary = g.sects[s.sect]
			draw_rect(Rect2(at + Vector2(8, -26), Vector2(12, 9)), Look.INK)
			draw_rect(Rect2(at + Vector2(9, -25), Vector2(10, 7)), Color("3a0d18") if bell else Look.EL[Sects.ALL[s.sect].el])
			if bell:
				draw_circle(at + Vector2(14, -21.5), 2.2, Look.CINNABAR)
				var cloth := Pictures.find("banners/demonic", Vector2i(24, 18))
				if cloth: draw_texture_rect(cloth, Rect2(at + Vector2(8, -26), Vector2(12, 9)), false)
			_label(font, at + Vector2(0, 26), s.name, Color("a9ecb4") if st.rel >= 25 else (Color("ffab95") if st.rel <= -15 else Look.TEXT))
		elif g.peak and g.peak.site == s.id: _label(font, at + Vector2(0, 24), g.peak.name, Look.GOLD)
		elif s.known and (s.id == picked or s.ready <= g.time): _label(font, at + Vector2(0, 24), Region.KIND[s.kind][0], Look.TEXT)
	draw_texture(_site_picture("home"), Region.HOME - Vector2(22, 30))
	_label(font, Region.HOME + Vector2(0, 25), g.sect, Look.GOLD)
	for t: Dictionary in g.region.trips:
		var s := Region.site(g, t.site)
		var u := clampf((g.time - t.start) / maxf(1.0, t.at - t.start), 0, 1)
		if t.stage == "kept": continue
		if t.stage == "back": u = 1 - u
		var at := Region.HOME.lerp(Vector2(s.x, s.y), u)
		draw_circle(at, 7, Look.INK)
		draw_circle(at, 5, Look.CINNABAR)
		draw_circle(at, 2, Look.GOLD)

func _label(font: Font, at: Vector2, text: String, col: Color) -> void:
	text = Zh.of(text)
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	var x := clampf(at.x - w / 2, 4, SIZE.x - w - 4)
	draw_string_outline(font, Vector2(x, at.y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 5, Look.INK)
	draw_string(font, Vector2(x, at.y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, col)

func _paint_land(ci: CanvasItem) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = g.seed
	ci.draw_rect(Rect2(Vector2.ZERO, SIZE), Color("66803a"))
	for i in 90: Art.oval(ci, Vector2(rng.randf() * SIZE.x, rng.randf() * SIZE.y), Vector2(rng.randf_range(16, 50), rng.randf_range(8, 24)), Color([Color("7d9444"), Color("56732f"), Color("8f8f48")][i % 3], 0.3))
	# a river from the northern hills to the sea
	var river := PackedVector2Array()
	var x := rng.randf_range(90, 300)
	for i in 24:
		river.append(Vector2(x, i * 19.0 - 4))
		x = clampf(x + rng.randf_range(-22, 22), 26, SIZE.x - 26)
	ci.draw_polyline(river, Color("3b5a3a"), 13)
	ci.draw_polyline(river, Color("2f6f96"), 9)
	ci.draw_polyline(river, Color("5f9fbe"), 3)
	var taken := func(p: Vector2, r: float) -> bool:
		if p.distance_to(Region.HOME) < r: return true
		return g.region.sites.any(func(s: Dictionary) -> bool: return Vector2(s.x, s.y + 4).distance_to(p) < r)
	var marks := []
	for i in 420:
		var p := Vector2(rng.randf_range(6, SIZE.x - 6), rng.randf_range(16, SIZE.y - 6))
		if taken.call(p, 27.0) or Array(river).any(func(q: Vector2) -> bool: return q.distance_to(p) < 17): continue
		marks.append([p, rng.randf() < 0.2 + 0.4 * absf(p.y - 215) / 215.0, rng.randf_range(0.8, 1.2)])
	marks.sort_custom(func(a: Array, b: Array) -> bool: return a[0].y < b[0].y)
	for m: Array in marks:
		var p: Vector2 = m[0]
		var k: float = m[2]
		if m[1]:
			Art.poly(ci, [p + Vector2(-13, 0) * k, p + Vector2(-4, -15) * k, p + Vector2(1, -21) * k, p + Vector2(6, -12) * k, p + Vector2(14, 0) * k], Color("8b8570"), Color("29251d"), 1.2)
			Art.poly(ci, [p + Vector2(1, -21) * k, p + Vector2(6, -12) * k, p + Vector2(14, 0) * k, p + Vector2(3, 0) * k], Color("575242"))
			Art.poly(ci, [p + Vector2(-3, -15) * k, p + Vector2(1, -21) * k, p + Vector2(4, -15) * k, p + Vector2(1, -13) * k], Color("e6e4d8"))
		else:
			Art.oval(ci, p + Vector2(1, 0), Vector2(6, 2.5) * k, Color(0, 0, 0, 0.25))
			Art.poly(ci, [p + Vector2(-5, 0) * k, p + Vector2(0, -13) * k, p + Vector2(5, 0) * k], Color("38592c") if int(p.x) % 3 else Color("8a7c2c"), Color("16210f"), 1)

func _site_picture(kind: String) -> Texture2D:
	var made := Pictures.find("sites/" + kind, Vector2i(44, 44))
	return made if made else Studio.me.paint("site/" + kind, Vector2i(44, 44), Vector2(22, 30), 1.0, func(ci: CanvasItem) -> void: _paint_site(ci, kind))

func _paint_site(ci: CanvasItem, kind: String) -> void:
	var o := Color("1c1210")
	Art.oval(ci, Vector2(0, 2), Vector2(17, 7), Color(0.1, 0.08, 0.04, 0.4))
	var house := func(at: Vector2, k: float, roof: Color) -> void:
		Art.poly(ci, [at + Vector2(-8, 0) * k, at + Vector2(-8, -8) * k, at + Vector2(8, -8) * k, at + Vector2(8, 0) * k], Color("e2d3ae"), o, 1)
		Art.poly(ci, [at + Vector2(-2, 0) * k, at + Vector2(-2, -6) * k, at + Vector2(2, -6) * k, at + Vector2(2, 0) * k], Color("7d2620"))
		Art.poly(ci, [at + Vector2(-13, -7) * k, at + Vector2(-6, -15) * k, at + Vector2(6, -15) * k, at + Vector2(13, -7) * k], roof, o, 1.2)
	match kind:
		"home":
			house.call(Vector2(0, 2), 1.25, Color("d8a537"))
			house.call(Vector2(0, -12), 0.7, Color("d8a537"))
		"seat":
			house.call(Vector2(0, 2), 1.05, Color("4c5a66"))
			house.call(Vector2(0, -10), 0.65, Color("4c5a66"))
		"village":
			house.call(Vector2(-7, -4), 0.62, Color("9a6b3a"))
			house.call(Vector2(8, -2), 0.62, Color("86552e"))
			house.call(Vector2(-1, 5), 0.7, Color("a87842"))
		"ruin":
			for p: Array in [[-11, -15], [-3, -20], [6, -9], [12, -16]]: Art.poly(ci, [Vector2(p[0] - 2.4, 3), Vector2(p[0] - 2.4, p[1]), Vector2(p[0] + 2.4, p[1] + 3), Vector2(p[0] + 2.4, 3)], Color("a39c87"), o, 1)
			Art.poly(ci, [Vector2(-13, -15), Vector2(-1, -21), Vector2(1, -18), Vector2(-12, -12)], Color("847d6a"), o, 1)
		"lair":
			Art.poly(ci, [Vector2(-16, 4), Vector2(-11, -13), Vector2(0, -20), Vector2(12, -12), Vector2(16, 4)], Color("6e6557"), o, 1.3)
			Art.poly(ci, [Vector2(-8, 4), Vector2(-6, -7), Vector2(0, -11), Vector2(6, -7), Vector2(8, 4)], Color("140c0c"))
			for x: float in [-2.6, 2.6]: ci.draw_circle(Vector2(x, -4), 1.5, Color("ffb03a"))
		"vale":
			for i in 7:
				var p := Vector2(-12 + i * 4, (i * 5) % 9 - 4)
				ci.draw_line(p, p - Vector2(0, 8), Color("3d6b2f"), 1.6)
				ci.draw_circle(p - Vector2(0, 9), 3.2, o)
				ci.draw_circle(p - Vector2(0, 9), 2.4, Color("8fdcf5"))
		"vein":
			for p: Array in [[-9, 13], [8, 15], [-1, 23]]: Art.poly(ci, [Vector2(p[0] - 4.5, 3), Vector2(p[0] - 3.5, -p[1] * 0.7), Vector2(p[0], -p[1]), Vector2(p[0] + 4, -p[1] * 0.65), Vector2(p[0] + 4.5, 3)], Color("62cfc6"), o, 1.2)
		"shrine":
			for x: float in [-9, 9]: ci.draw_line(Vector2(x, 4), Vector2(x, -15), Color("c23b28"), 3.6)
			ci.draw_line(Vector2(-14, -16), Vector2(14, -16), o, 6)
			ci.draw_line(Vector2(-13, -16), Vector2(13, -16), Color("d8452f"), 4)
			ci.draw_line(Vector2(-9, -9), Vector2(9, -9), Color("c23b28"), 2.6)
		"rift":
			Art.oval(ci, Vector2(0, -9), Vector2(11, 15), o)
			Art.oval(ci, Vector2(0, -9), Vector2(9, 13), Color("6a3fa0"))
			Art.oval(ci, Vector2(0, -9), Vector2(5.5, 9), Color("c79af0"))
			Art.oval(ci, Vector2(0, -9), Vector2(2, 5), Color("fff3ff"))
		"mist":
			for p: Array in [[-8, 0, 9], [8, 0, 9], [0, -5, 12]]: Art.oval(ci, Vector2(p[0], p[1]), Vector2(p[2], p[2] * 0.62), Color("8f9a94"))
			for p: Array in [[-7, -2, 6], [6, -2, 6], [0, -7, 8]]: Art.oval(ci, Vector2(p[0], p[1]), Vector2(p[2], p[2] * 0.55), Color("c9d1c8"))
