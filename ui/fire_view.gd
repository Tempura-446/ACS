class_name FireView
extends Control
## The furnace or the anvil while somebody works it, with the heat beside it. Drawn here until there are pictures in
## art/pictures/furnace (pill, forge), art/pictures/simples and art/pictures/flames.

const SIZE := Vector2(372, 236)
var g: Dictionary
var scale_to := 1.0
var _heat := 3.5
var _band := 5.0
var _flash := 0.0

func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func fit(k: float) -> void:
	scale_to = k
	custom_minimum_size = SIZE * k

## Where the needle was before, so that it can be seen to move.
func from(heat: float, band: float) -> void:
	_heat = heat
	_band = band

func strike() -> void: _flash = 1.0

func heat_at() -> float: return _heat
func band_at() -> float: return _band

func _process(dt: float) -> void:
	if g.is_empty() or g.work.is_empty(): return
	_heat = lerpf(_heat, g.work.heat, 1 - exp(-dt * 7))
	_band = lerpf(_band, g.work.path[mini(g.work.breath + 1, Furnace.BREATHS)], 1 - exp(-dt * 7))
	_flash = maxf(0, _flash - dt * 1.6)
	queue_redraw()

static func flame_color(k: String) -> Color:
	return Color("ff9a3c") if k == "plain" else Look.EL[k].lightened(0.12)

func _draw() -> void:
	if g.is_empty() or g.work.is_empty(): return
	var w: Dictionary = g.work
	var t := Time.get_ticks_msec() / 1000.0
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE * scale_to)
	var hot := _heat / 10.0
	var fire := flame_color(w.flame)
	var on: bool = w.stage == "fire"
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color("170d0c"))
	for i in 6: Art.oval(self, Vector2(142, 176), Vector2(150 - i * 20, 118 - i * 16), Color(fire, (0.02 + 0.045 * hot) if on else 0.015))
	draw_rect(Rect2(0, 206, SIZE.x, 30), Color("2a1a16"))
	draw_line(Vector2(0, 206), Vector2(SIZE.x, 206), Color("4b2e25"), 2)
	if on: for i in 11: _tongue(Vector2(92 + i * 10, 210), 16 + hot * 46 * (0.7 + 0.3 * sin(i * 2.1)) + 6 * sin(t * 9 + i * 1.7), fire)
	var shake := Vector2(sin(t * 47), cos(t * 39)) * (clampf((w.crack - 35) / 30.0, 0, 1.6) if on else 0.0)
	draw_texture(pot("forge" if w.kind == "gear" else "pill"), Vector2(142 - 88, 26) + shake)
	if on: for i in 7:
		var up := fposmod(t * 0.35 + i / 7.0, 1.0)
		Art.oval(self, Vector2(142 + sin(i * 2.4 + t) * 14 * up + (i - 3) * 6, 50 - up * 46), Vector2(5 + 9 * up, 4 + 6 * up), Color(fire.lerp(Color.WHITE, 0.6), 0.2 * (1 - up) * (0.4 + w.essence / 90.0)))
	if w.stage == "storm":
		for i in 5: Art.oval(self, Vector2(40 + i * 52 + sin(t + i) * 5, 14 + i % 2 * 8), Vector2(38, 16), Color("3a3550", 0.92))
		if fposmod(t, 1.4) < 0.14: _bolt(Vector2(150, 22), Vector2(142, 62))
	if w.stage == "done" and not w.won.is_empty():
		var glow: Color = Look.GOLD
		for i in 5: Art.oval(self, Vector2(142, 58), Vector2(44 - i * 8, 32 - i * 6), Color(glow, 0.07 + 0.02 * sin(t * 3)))
		for i in mini(4, w.won.get("n", 1)): _pill(Vector2(142 + (i - (mini(4, w.won.get("n", 1)) - 1) / 2.0) * 20, 54 + sin(t * 2 + i) * 3), w.won.get("grade", 1)) if not w.won.has("item") else null
		if w.won.has("item"): _blade(Vector2(142, 58 + sin(t * 2) * 3), Look.TIER[2])
	if _flash > 0: draw_rect(Rect2(Vector2.ZERO, SIZE), Color(1, 1, 1, _flash * 0.8))
	_gauge(w, fire)

func _y(heat: float) -> float: return 214 - heat * 19.0

## The heat, the band the work wants next, and the lean of the flame.
func _gauge(w: Dictionary, fire: Color) -> void:
	var x := 306.0
	draw_rect(Rect2(x - 3, _y(10) - 3, 32, _y(0) - _y(10) + 6), Look.LINE)
	draw_rect(Rect2(x, _y(10), 26, _y(0) - _y(10)), Look.INK)
	for i in 10: draw_rect(Rect2(x, _y(i + 1), 26, 18), Color("2f5f8a").lerp(Color("c23a22"), i / 9.0) * Color(1, 1, 1, 0.42))
	if w.stage != "fire": return
	var room: float = Furnace.WIDE * (1.33 if w.flame == "earth" else 1.0) * (1.0 - 0.1 * maxi(0, w.breath + 1 - 4))
	var top := _y(minf(10, _band + room))
	var low := _y(maxf(0, _band - room))
	draw_rect(Rect2(x, top, 26, low - top), Color(Look.MALACHITE.lightened(0.15), 0.75))
	draw_rect(Rect2(x, top, 26, low - top), Look.GOLD, false, 2)
	var y := _y(_heat)
	draw_colored_polygon(PackedVector2Array([Vector2(x - 4, y), Vector2(x - 18, y - 8), Vector2(x - 18, y + 8)]), fire)
	draw_line(Vector2(x, y), Vector2(x + 26, y), Color.WHITE, 2.4)
	# Which way the flame leans, for those who look at pictures first.
	var lean: float = w.lean
	var c := Vector2(x + 46, y)
	if absf(lean) > 0.6:
		var up := -signf(lean)
		var bob := sin(Time.get_ticks_msec() / 160.0) * 2
		for i in 2: draw_polyline(PackedVector2Array([c + Vector2(-7, (8 + i * 8 + bob) * up - 7 * up), c + Vector2(0, (8 + i * 8 + bob) * up), c + Vector2(7, (8 + i * 8 + bob) * up - 7 * up)]), Look.CINNABAR.lightened(0.2) if lean > 0 else Look.EL.water.lightened(0.2), 3)
	else: draw_line(c + Vector2(-6, 0), c + Vector2(6, 0), Look.MUTED, 3)

func _tongue(p: Vector2, h: float, col: Color) -> void:
	for k: Array in [[1.0, col.darkened(0.35), 8.0], [0.72, col, 6.0], [0.4, col.lightened(0.55), 3.4]]:
		var top: float = h * k[0]
		draw_colored_polygon(PackedVector2Array([p + Vector2(-k[2], 0), p + Vector2(-k[2] * 0.7, -top * 0.45), p + Vector2(sin(p.x + Time.get_ticks_msec() / 130.0) * 3, -top), p + Vector2(k[2] * 0.7, -top * 0.45), p + Vector2(k[2], 0)]), Color(k[1], 0.9))

func _bolt(a: Vector2, b: Vector2) -> void:
	var pts := PackedVector2Array([a, a.lerp(b, 0.35) + Vector2(12, 0), a.lerp(b, 0.55) + Vector2(-9, 0), b])
	draw_polyline(pts, Color("cfe2ff"), 5)
	draw_polyline(pts, Color.WHITE, 2)

func _pill(p: Vector2, grade: int) -> void:
	var col: Color = [Color("a98f6a"), Color("7fb58a"), Color("6fa3e0"), Color("e0b04a"), Color("f6e6a8")][grade]
	draw_circle(p, 9, Look.INK)
	draw_circle(p, 7.6, col)
	draw_circle(p + Vector2(-2.4, -2.6), 2.4, Color(1, 1, 1, 0.75))
	if grade == 4: draw_polyline(PackedVector2Array([p + Vector2(-5, 3), p + Vector2(-1, -1), p + Vector2(1, 3), p + Vector2(5, -2)]), Color("7a4fc0"), 1.6)

func _blade(p: Vector2, col: Color) -> void:
	draw_line(p + Vector2(-26, 16), p + Vector2(26, -16), Look.INK, 9)
	draw_line(p + Vector2(-20, 12.5), p + Vector2(25, -15.5), Color("dfe7ea"), 5)
	draw_line(p + Vector2(-20, 4), p + Vector2(-12, 17), col, 5)

static func pot(kind: String) -> Texture2D:
	var made := Pictures.find("furnace/" + kind, Vector2i(176, 184))
	return made if made else Studio.me.paint("furnace/" + kind, Vector2i(176, 184), Vector2(88, 92), 1.0, func(ci: CanvasItem) -> void: _pot(ci, kind), false)

## A bronze tripod with a dragon lid, or an anvil before a brick mouth.
static func _pot(ci: CanvasItem, kind: String) -> void:
	var o := Color("120b0a")
	if kind == "forge":
		Art.poly(ci, [Vector2(-70, 88), Vector2(-70, -30), Vector2(-48, -58), Vector2(48, -58), Vector2(70, -30), Vector2(70, 88)], Color("6e4334"), o, 2)
		for y in 7: for x in 6: Art.poly(ci, [Vector2(-66 + x * 23 - y % 2 * 8, -30 + y * 16), Vector2(-46 + x * 23 - y % 2 * 8, -30 + y * 16), Vector2(-46 + x * 23 - y % 2 * 8, -17 + y * 16), Vector2(-66 + x * 23 - y % 2 * 8, -17 + y * 16)], Color("7d4d3b") if (x + y) % 3 else Color("8b5944")) if absf(-56 + x * 23 - y % 2 * 8) < 56 else null
		Art.oval(ci, Vector2(0, 0), Vector2(40, 34), o)
		Art.oval(ci, Vector2(0, 4), Vector2(33, 27), Color("d9571f"))
		Art.oval(ci, Vector2(0, 10), Vector2(24, 17), Color("ffc45a"))
		Art.poly(ci, [Vector2(-52, 40), Vector2(44, 40), Vector2(64, 46), Vector2(40, 58), Vector2(18, 60), Vector2(22, 80), Vector2(34, 90), Vector2(-34, 90), Vector2(-22, 80), Vector2(-18, 60), Vector2(-44, 56)], Color("59636b"), o, 2)
		ci.draw_line(Vector2(-48, 43), Vector2(46, 43), Color("a9b5bb"), 3)
		return
	var bronze := Color("8d6a35")
	for x: int in [-44, 0, 44]:
		Art.poly(ci, [Vector2(x - 9, 38), Vector2(x + 9, 38), Vector2(x + 6 + x * 0.12, 88), Vector2(x - 6 + x * 0.12, 88)], bronze.darkened(0.25 if x else 0.4), o, 2)
	for s: int in [-1, 1]:
		Art.poly(ci, [Vector2(s * 58, -14), Vector2(s * 78, -30), Vector2(s * 80, -52), Vector2(s * 70, -52), Vector2(s * 67, -36), Vector2(s * 54, -26)], bronze.lightened(0.05), o, 2)
	Art.poly(ci, [Vector2(-64, -20), Vector2(-68, 6), Vector2(-56, 34), Vector2(-30, 52), Vector2(30, 52), Vector2(56, 34), Vector2(68, 6), Vector2(64, -20)], bronze, o, 2.4)
	Art.poly(ci, [Vector2(-60, -12), Vector2(-62, 4), Vector2(-50, 30), Vector2(-34, 42), Vector2(-42, 14), Vector2(-42, -12)], bronze.lightened(0.2))
	Art.poly(ci, [Vector2(-68, -26), Vector2(68, -26), Vector2(70, -14), Vector2(-70, -14)], bronze.lightened(0.12), o, 2)
	for i in 9: Art.poly(ci, [Vector2(-60 + i * 14, -6), Vector2(-52 + i * 14, -6), Vector2(-52 + i * 14, 2), Vector2(-56 + i * 14, 2), Vector2(-56 + i * 14, -2), Vector2(-60 + i * 14, -2)], bronze.darkened(0.35))
	Art.oval(ci, Vector2(0, 24), Vector2(19, 15), o)
	Art.oval(ci, Vector2(0, 26), Vector2(14, 10), Color("e8772c"))
	Art.oval(ci, Vector2(0, 29), Vector2(8, 5), Color("ffd36a"))
	Art.poly(ci, [Vector2(-52, -26), Vector2(-40, -48), Vector2(-18, -60), Vector2(18, -60), Vector2(40, -48), Vector2(52, -26)], bronze.lightened(0.08), o, 2.2)
	Art.poly(ci, [Vector2(-42, -30), Vector2(-32, -46), Vector2(-16, -55), Vector2(-20, -40), Vector2(-26, -30)], bronze.lightened(0.28))
	Art.poly(ci, [Vector2(-9, -60), Vector2(-12, -70), Vector2(-4, -80), Vector2(8, -78), Vector2(13, -68), Vector2(9, -60)], Color("c9a14c"), o, 2)
	ci.draw_circle(Vector2(5, -71), 1.8, o)

## A small picture of a rare herb, a core, star iron or a flame.
static func thing(kind: String) -> Control:
	var r := TextureRect.new()
	var made := Pictures.find(("flames/" + kind.trim_prefix("flame_")) if kind.begins_with("flame_") else "simples/" + kind, Vector2i(32, 32))
	if made and not kind.begins_with("flame_"):
		var el: String = kind.trim_prefix("core_") if kind.begins_with("core_") else Furnace.SIMPLES[kind].el if Furnace.SIMPLES.has(kind) else "metal"
		return ItemArt.make(made, 44, Look.LINE, Look.EL[el])
	r.texture = made if made else Studio.me.paint("thing/" + kind, Vector2i(32, 32), Vector2(16, 16), 1.0, func(ci: CanvasItem) -> void: _thing(ci, kind), false)
	r.custom_minimum_size = Vector2(32, 32)
	r.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if made else CanvasItem.TEXTURE_FILTER_NEAREST
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

static func _thing(ci: CanvasItem, kind: String) -> void:
	var o := Color("140d0b")
	if kind.begins_with("flame_"):
		var c := flame_color(kind.trim_prefix("flame_"))
		Art.poly(ci, [Vector2(0, -15), Vector2(5, -6), Vector2(11, 2), Vector2(8, 12), Vector2(0, 15), Vector2(-8, 12), Vector2(-11, 2), Vector2(-4, -3)], c.darkened(0.15), o, 1.4)
		Art.poly(ci, [Vector2(1, -5), Vector2(6, 5), Vector2(3, 12), Vector2(-4, 12), Vector2(-6, 5)], c.lightened(0.5))
		return
	if kind == "star":
		Art.poly(ci, [Vector2(-13, 5), Vector2(-7, -7), Vector2(5, -10), Vector2(13, -1), Vector2(9, 9), Vector2(-5, 12)], Color("5c6684"), o, 1.4)
		for p: Vector2 in [Vector2(-4, -1), Vector2(4, -5), Vector2(5, 4), Vector2(-6, 6)]: ci.draw_circle(p, 1.5, Color("dfe9ff"))
		return
	if kind.begins_with("core_"):
		var c: Color = Look.EL[kind.trim_prefix("core_")]
		ci.draw_circle(Vector2.ZERO, 11, o)
		ci.draw_circle(Vector2.ZERO, 9.6, c.darkened(0.15))
		ci.draw_circle(Vector2(1, 1), 5.5, c.lightened(0.35))
		ci.draw_circle(Vector2(-4, -4), 2.2, Color(1, 1, 1, 0.85))
		return
	var it: Dictionary = Furnace.SIMPLES[kind]
	var col: Color = Look.EL[it.el]
	if it.power == 3:
		ci.draw_circle(Vector2(0, -3), 12, Color(col.lightened(0.4), 0.22))
	match kind:
		"ginseng", "yam", "marrow":
			var skin: Color = {"ginseng": Color("d9b27a"), "yam": Color("c98f3f"), "marrow": Color("d8d3c2")}[kind]
			Art.poly(ci, [Vector2(-5, -6), Vector2(5, -6), Vector2(7, 3), Vector2(11, 12), Vector2(3, 7), Vector2(-1, 14), Vector2(-3, 7), Vector2(-10, 11), Vector2(-7, 2)], skin, o, 1.4)
			for x: int in [-4, 0, 4]: ci.draw_line(Vector2(x * 0.5, -6), Vector2(x * 1.6, -14), Color("5a9a4c"), 2)
		"crow", "dew":
			for p: Vector2 in [Vector2(-5, 3), Vector2(5, 1), Vector2(0, 9)]:
				ci.draw_circle(p, 5.4, o)
				ci.draw_circle(p, 4.2, Color("e8822e") if kind == "crow" else Color("a9dcf0"))
				ci.draw_circle(p + Vector2(-1.3, -1.4), 1.3, Color(1, 1, 1, 0.85))
			ci.draw_line(Vector2(0, 2), Vector2(3, -13), Color("6a8a4a"), 2)
		"lotus", "orchid":
			var petal := Color("e4553d") if kind == "lotus" else Color("9cc4f2")
			for i in 5:
				var a := -PI / 2 + (i - 2) * 0.62
				Art.poly(ci, [Vector2(0, 7), Vector2.from_angle(a - 0.24) * 10, Vector2.from_angle(a) * 15, Vector2.from_angle(a + 0.24) * 10], petal.lightened(0.1 * (i % 2)), o, 1)
			ci.draw_circle(Vector2(0, 5), 3, Color("ffe08a"))
		_:
			for i in 5:
				var a := -PI / 2 + (i - 2) * 0.42
				var tip := Vector2.from_angle(a) * (17 if i == 2 else 14)
				Art.poly(ci, [Vector2(-2, 13), Vector2(0, 13), tip + Vector2(0, 6), tip + Vector2(-1.5, 4)] if kind == "vine" else [Vector2(-2.5, 13), Vector2(2.5, 13), tip * 0.6 + Vector2(2.5, 6), tip + Vector2(0, 5), tip * 0.6 + Vector2(-2.5, 6)], {"vine": Color("63b04f"), "frond": Color("cdd6d8"), "swordgrass": Color("a8bfd0")}[kind], o, 1)
