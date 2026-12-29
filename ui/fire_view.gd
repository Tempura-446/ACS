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
	clip_contents = true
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
	var hot := clampf(_heat / 10.0, 0.0, 1.0)
	var fire := flame_color(w.flame)
	var on: bool = w.stage == "fire"

	# 1. Alchemy / Forge chamber stone vault backdrop
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color("160e0d"))
	# Recessed masonry courses behind the hearth
	for row in 7:
		var y := 10.0 + row * 28.0
		draw_line(Vector2(6, y), Vector2(284, y), Color("281a17", 0.55), 1.0)
		for col in 6:
			var bx := 14.0 + col * 48.0 + (22.0 if row % 2 else 0.0)
			if bx < 280.0:
				draw_line(Vector2(bx, y), Vector2(bx, y + 28.0), Color("241714", 0.45), 1.0)
	# Stone vault archway framing the cauldron/forge
	draw_arc(Vector2(142, 204), 124.0, PI, TAU, 36, Color("3c261f", 0.72), 6.0, true)
	draw_arc(Vector2(142, 204), 119.0, PI, TAU, 36, Color(Look.GOLD, 0.20), 1.2, true)
	# Warm volumetric radiant hearth light
	for i in 6:
		Art.oval(self, Vector2(142, 174), Vector2(148 - i * 19, 118 - i * 16), Color(fire, (0.025 + 0.052 * hot) if on else 0.018))

	# 2. Flagstone hearth floor & inscribed Daoist furnace dais (八卦丹台)
	draw_rect(Rect2(0, 204, SIZE.x, 32), Color("281915"))
	draw_rect(Rect2(0, 204, SIZE.x, 5), Color("3c261f"))
	draw_line(Vector2(0, 204), Vector2(SIZE.x, 204), Color("5b3a2e"), 1.8)
	# Dais oval + glowing elemental formation ring beneath cauldron/anvil
	Art.oval(self, Vector2(142, 213), Vector2(88, 12), Color("1c120f"))
	Art.oval(self, Vector2(142, 212), Vector2(84, 10), Color("38241d"))
	var ring_pts := PackedVector2Array()
	for i in 33:
		ring_pts.append(Vector2(142, 212) + Vector2.from_angle(i * TAU / 32.0) * Vector2(78, 8.8))
	draw_polyline(ring_pts, Color(fire if on else Look.GOLD, 0.55 if on else 0.25), 1.4, true)
	for k in 8:
		var ang := k * TAU / 8.0
		var p0 := Vector2(142, 212) + Vector2.from_angle(ang) * Vector2(64, 7.2)
		var p1 := Vector2(142, 212) + Vector2.from_angle(ang) * Vector2(78, 8.8)
		draw_line(p0, p1, Color(fire if on else Look.GOLD, 0.42 if on else 0.20), 1.1, true)

	# 3. Animated flame tongues & cauldron/forge centerpiece
	if on:
		for i in 11:
			var fh := 18.0 + hot * 48.0 * (0.68 + 0.32 * sin(i * 2.1)) + 6.0 * sin(t * 9.0 + i * 1.7)
			_tongue(Vector2(92 + i * 10, 211), fh, fire)
	var shake := Vector2(sin(t * 47.0), cos(t * 39.0)) * (clampf((w.crack - 35.0) / 30.0, 0.0, 1.6) if on else 0.0)
	draw_texture(pot("forge" if w.kind == "gear" else "pill"), Vector2(142 - 88, 26) + shake)

	# 4. Rising spiritual vapor & incandescent embers while firing
	if on:
		for i in 7:
			var up := fposmod(t * 0.35 + i / 7.0, 1.0)
			var vp := Vector2(142 + sin(i * 2.4 + t) * 14.0 * up + (i - 3) * 6.0, 50.0 - up * 46.0)
			Art.oval(self, vp, Vector2(5.0 + 9.0 * up, 4.0 + 6.0 * up), Color(fire.lerp(Color.WHITE, 0.6), 0.22 * (1.0 - up) * (0.4 + w.essence / 90.0)))
		# Floating incandescent sparks drifting up past the cauldron
		var spark_n := 8 + int(hot * 8.0)
		for i in spark_n:
			var u := fposmod(t * (0.55 + (i % 3) * 0.18) + i * 0.137, 1.0)
			var sx := 142.0 + sin(i * 3.7 + u * 5.0) * (58.0 + (i % 4) * 12.0)
			var sy := 206.0 - u * 182.0
			var sr := 1.2 + (1.0 - u) * 1.3
			draw_circle(Vector2(sx, sy), sr * 2.0, Color(fire, 0.22 * (1.0 - u)))
			draw_circle(Vector2(sx, sy), sr, Color(fire.lerp(Color("fff6cc"), 0.72), 0.85 * (1.0 - u)))

	# 5. Pill Tribulation Thunderclouds & Lightning (丹雷)
	if w.stage == "storm":
		for i in 6:
			var cp := Vector2(28 + i * 48 + sin(t * 1.3 + i) * 5.0, 14 + (i % 2) * 9)
			Art.oval(self, cp, Vector2(40, 17), Color("28243d", 0.94))
			Art.oval(self, cp + Vector2(0, 4), Vector2(32, 10), Color("4f4678", 0.52))
		if fposmod(t, 1.4) < 0.18:
			_bolt(Vector2(150, 20), Vector2(142, 62))
			_bolt(Vector2(118, 22), Vector2(138, 60))

	# 6. Completion Radiance, Floating Elixirs or Forged Spirit Blade
	if w.stage == "done" and not w.won.is_empty():
		var glow: Color = Look.GOLD
		var pulse := 0.5 + 0.5 * sin(t * 3.0)
		for i in 8:
			var ang := t * 0.45 + i * TAU / 8.0
			draw_line(Vector2(142, 56), Vector2(142, 56) + Vector2.from_angle(ang) * (38.0 + 6.0 * pulse), Color(glow, 0.18 + 0.10 * pulse), 2.2, true)
		for i in 5:
			Art.oval(self, Vector2(142, 56), Vector2(46 - i * 8, 34 - i * 6), Color(glow, 0.08 + 0.025 * pulse))
		if w.won.has("item"):
			_blade(Vector2(142, 56 + sin(t * 2.0) * 3.0), Look.TIER[2])
		else:
			var count := mini(4, int(w.won.get("n", 1)))
			for i in count:
				_pill(Vector2(142 + (i - (count - 1) / 2.0) * 22.0, 54 + sin(t * 2.0 + i) * 3.0), int(w.won.get("grade", 1)))

	if _flash > 0:
		draw_rect(Rect2(Vector2.ZERO, SIZE), Color(1.0, 0.96, 0.86, _flash * 0.78))

	_gauge(w, fire)

	# 7. Subtle gilded chamber scroll border
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color(Look.GOLD, 0.36), false, 1.6)
	draw_rect(Rect2(Vector2(2.5, 2.5), SIZE - Vector2(5, 5)), Color(Look.INK, 0.65), false, 1.0)

func _y(heat: float) -> float: return 214.0 - heat * 19.0

## The heat, the band the work wants next, and the lean of the flame.
func _gauge(w: Dictionary, fire: Color) -> void:
	var x := 306.0
	var top_y := _y(10.0)
	var bot_y := _y(0.0)
	var h := bot_y - top_y

	# Ornate bronze Daoist heat-pillar housing (火候柱)
	draw_rect(Rect2(x - 5, top_y - 6, 36, h + 12), Color("241512"))
	draw_rect(Rect2(x - 4, top_y - 5, 34, h + 10), Color("8c6632"), false, 2.0)
	draw_rect(Rect2(x - 6, top_y - 8, 38, 4), Color("c49b4a"))
	draw_rect(Rect2(x - 6, bot_y + 4, 38, 4), Color("c49b4a"))
	draw_rect(Rect2(x, top_y, 26, h), Look.INK)

	# 10-band smooth cool-to-incandescent heat column with side graduation ticks
	for i in 10:
		var ty := _y(i + 1)
		var band_col := Color("2b5d8c").lerp(Color("d43e1e"), i / 9.0)
		draw_rect(Rect2(x + 1, ty + 0.5, 24, 18.0), Color(band_col, 0.48))
		draw_line(Vector2(x, ty), Vector2(x + 4, ty), Color(Look.GOLD, 0.35), 1.0)
		draw_line(Vector2(x + 22, ty), Vector2(x + 26, ty), Color(Look.GOLD, 0.35), 1.0)

	if w.stage != "fire": return

	# Target sweet-spot window with jade glow & gilded corner brackets
	var room: float = Furnace.WIDE * (1.33 if w.flame == "earth" else 1.0) * (1.0 - 0.1 * maxi(0, w.breath + 1 - 4))
	var top := _y(minf(10.0, _band + room))
	var low := _y(maxf(0.0, _band - room))
	draw_rect(Rect2(x, top, 26, low - top), Color(Look.MALACHITE.lightened(0.18), 0.72))
	draw_rect(Rect2(x + 3, top + 2, 20, maxf(0.0, low - top - 4)), Color("d8ffea", 0.20))
	draw_rect(Rect2(x, top, 26, low - top), Look.GOLD, false, 2.0)

	# Luminous flame-heat pointer needle
	var y := _y(_heat)
	draw_colored_polygon(PackedVector2Array([Vector2(x - 2, y), Vector2(x - 16, y - 8), Vector2(x - 20, y), Vector2(x - 16, y + 8)]), Look.INK)
	draw_colored_polygon(PackedVector2Array([Vector2(x - 4, y), Vector2(x - 15, y - 6.5), Vector2(x - 18, y), Vector2(x - 15, y + 6.5)]), fire)
	draw_circle(Vector2(x - 12.5, y), 2.3, Color("fff6d2"))
	draw_line(Vector2(x, y), Vector2(x + 26, y), Color(fire, 0.65), 4.2)
	draw_line(Vector2(x, y), Vector2(x + 26, y), Color.WHITE, 2.0)

	# Which way the flame leans, for those who look at pictures first.
	var lean: float = w.lean
	var c := Vector2(x + 48, y)
	if absf(lean) > 0.6:
		var up := -signf(lean)
		var bob := sin(Time.get_ticks_msec() / 160.0) * 2.0
		var lcol: Color = Look.CINNABAR.lightened(0.24) if lean > 0 else (Look.EL.water as Color).lightened(0.24)
		for i in 2:
			var pts := PackedVector2Array([
				c + Vector2(-7, (8 + i * 8 + bob) * up - 7 * up),
				c + Vector2(0, (8 + i * 8 + bob) * up),
				c + Vector2(7, (8 + i * 8 + bob) * up - 7 * up),
			])
			draw_polyline(pts, Look.INK, 5.2, true)
			draw_polyline(pts, lcol, 2.8, true)
	else:
		draw_line(c + Vector2(-7, 0), c + Vector2(7, 0), Look.INK, 5.0, true)
		draw_line(c + Vector2(-6, 0), c + Vector2(6, 0), Look.GOLD.darkened(0.2), 2.6, true)

func _tongue(p: Vector2, h: float, col: Color) -> void:
	var sway := sin(p.x * 0.14 + Time.get_ticks_msec() / 130.0) * 3.5
	for k: Array in [[1.0, col.darkened(0.35), 8.2], [0.74, col, 6.2], [0.44, col.lightened(0.58), 3.4]]:
		var top: float = h * k[0]
		var w: float = k[2]
		draw_colored_polygon(PackedVector2Array([
			p + Vector2(-w, 0),
			p + Vector2(-w * 0.72, -top * 0.45),
			p + Vector2(sway, -top),
			p + Vector2(w * 0.72, -top * 0.45),
			p + Vector2(w, 0),
		]), Color(k[1], 0.90))

func _bolt(a: Vector2, b: Vector2) -> void:
	var mid1 := a.lerp(b, 0.35) + Vector2(12, 0)
	var mid2 := a.lerp(b, 0.60) + Vector2(-9, 0)
	var pts := PackedVector2Array([a, mid1, mid2, b])
	draw_polyline(pts, Color("8eb8ff", 0.42), 9.0, true)
	draw_polyline(pts, Color("d4e6ff"), 4.6, true)
	draw_polyline(pts, Color.WHITE, 2.0, true)
	# Fine forked lightning spur
	draw_line(mid1, mid1 + Vector2(14, 12), Color("d4e6ff", 0.8), 1.6, true)

func _pill(p: Vector2, grade: int) -> void:
	var idx := clampi(grade, 0, 4)
	var col: Color = [Color("a98f6a"), Color("76b886"), Color("68a4e4"), Color("e8b448"), Color("f8eac0")][idx]
	if idx >= 2:
		draw_circle(p, 12.5, Color(col, 0.24), true, -1, true)
	draw_circle(p, 9.2, Look.INK, true, -1, true)
	draw_circle(p, 7.8, col.darkened(0.14), true, -1, true)
	draw_circle(p + Vector2(-0.8, -0.8), 6.4, col, true, -1, true)
	draw_circle(p + Vector2(-2.5, -2.7), 2.3, Color(1, 1, 0.96, 0.82), true, -1, true)
	if idx >= 3:
		# Luminous Dan-wen spirit veins (丹纹) on top-grade & thunder-struck elixirs
		var vc := Color("8b56d8") if idx == 4 else Color("fff0b8", 0.85)
		draw_polyline(PackedVector2Array([p + Vector2(-5, 2.5), p + Vector2(-1, -1.5), p + Vector2(1.5, 2.5), p + Vector2(5, -2)]), vc, 1.6, true)

func _blade(p: Vector2, col: Color) -> void:
	var dir := Vector2(26, -16).normalized()
	var perp := Vector2(-dir.y, dir.x)
	var tip := p + dir * 32.0
	var hilt_base := p - dir * 18.0
	var pommel := p - dir * 30.0
	# Outer aura glow & crisp tapered double-edged spirit sword (飞剑)
	draw_line(hilt_base, tip, Color(col, 0.30), 14.0, true)
	Art.poly(self, [hilt_base + perp * 4.5, tip - dir * 6.0 + perp * 2.4, tip, tip - dir * 6.0 - perp * 2.4, hilt_base - perp * 4.5], Color("d4e2ea"), Look.INK, 2.0)
	draw_line(hilt_base + dir * 2.0, tip - dir * 3.0, Color("f6fbff"), 2.0, true)
	# Ornate gilded cloud crossguard (护手)
	Art.poly(self, [
		hilt_base + perp * 11.0 - dir * 2.0,
		hilt_base + perp * 5.0 + dir * 3.0,
		hilt_base - perp * 5.0 + dir * 3.0,
		hilt_base - perp * 11.0 - dir * 2.0,
		hilt_base - perp * 7.0 - dir * 4.5,
		hilt_base + perp * 7.0 - dir * 4.5,
	], col, Look.INK, 1.6)
	# Cord-wrapped hilt, gilded pommel & fluttering crimson sword tassel
	draw_line(hilt_base - dir * 2.0, pommel, Look.INK, 6.4)
	draw_line(hilt_base - dir * 2.0, pommel, Color("7e2820"), 3.6)
	draw_circle(pommel, 4.0, Look.INK, true, -1, true)
	draw_circle(pommel, 2.6, Look.GOLD, true, -1, true)
	draw_polyline(PackedVector2Array([pommel, pommel + Vector2(-7, 7), pommel + Vector2(-12, 15)]), Color("d23c2c"), 2.0, true)

static func pot(kind: String) -> Texture2D:
	var made := Pictures.find("furnace/" + kind, Vector2i(176, 184))
	return made if made else Studio.me.paint("furnace/" + kind, Vector2i(176, 184), Vector2(88, 92), 1.0, func(ci: CanvasItem) -> void: _pot(ci, kind), false)

## An ornate bronze alchemy cauldron with a dragon-pearl lid, or a spirit forge & anvil.
static func _pot(ci: CanvasItem, kind: String) -> void:
	var o := Color("120b0a")
	if kind == "forge":
		# Tapered master cultivator's brick-and-stone forge hearth
		Art.poly(ci, [Vector2(-72, 88), Vector2(-72, -26), Vector2(-46, -64), Vector2(46, -64), Vector2(72, -26), Vector2(72, 88)], Color("5a362b"), o, 2.2)
		# Chimney crown stone cornice
		Art.poly(ci, [Vector2(-52, -64), Vector2(-50, -72), Vector2(50, -72), Vector2(52, -64)], Color("7e6e62"), o, 1.8)
		# Staggered warm kiln brickwork with soot shading
		for y in 7:
			for x in 6:
				var bx := -66.0 + x * 23.0 - (y % 2) * 8.0
				var by := -28.0 + y * 16.0
				if absf(bx + 10.0) < 56.0:
					var bcol := Color("764838") if (x + y) % 3 else Color("8a5743")
					if y < 2: bcol = bcol.darkened(0.20)
					Art.poly(ci, [Vector2(bx, by), Vector2(bx + 20, by), Vector2(bx + 20, by + 13), Vector2(bx, by + 13)], bcol)
		# Arched stone keystone hearth mouth & incandescent molten core
		Art.oval(ci, Vector2(0, -1), Vector2(45, 39), Color("7d6f64"))
		Art.oval(ci, Vector2(0, 0), Vector2(40, 34), o)
		Art.oval(ci, Vector2(0, 4), Vector2(33, 27), Color("d94c1a"))
		Art.oval(ci, Vector2(0, 9), Vector2(25, 19), Color("ff9d34"))
		Art.oval(ci, Vector2(0, 14), Vector2(16, 11), Color("fff0a8"))
		# Hanging forge tongs on the masonry pier
		ci.draw_line(Vector2(-56, -12), Vector2(-56, 28), o, 4.0)
		ci.draw_line(Vector2(-56, -12), Vector2(-56, 28), Color("7b8590"), 2.0)
		ci.draw_circle(Vector2(-56, -12), 3.6, Color("c49b4a"))
		# Heavy banded oak stump beneath anvil
		Art.poly(ci, [Vector2(-32, 62), Vector2(32, 62), Vector2(38, 90), Vector2(-38, 90)], Color("4f2d1d"), o, 1.8)
		ci.draw_line(Vector2(-34, 72), Vector2(34, 72), Color("8c6632"), 2.6)
		# Beveled dark-steel Spirit Anvil (玄铁灵砧) with sharp metallic sheen
		Art.poly(ci, [
			Vector2(-54, 38), Vector2(44, 38), Vector2(66, 45), Vector2(42, 57),
			Vector2(18, 59), Vector2(22, 78), Vector2(32, 86), Vector2(-32, 86),
			Vector2(-22, 78), Vector2(-18, 59), Vector2(-46, 54),
		], Color("4d5762"), o, 2.2)
		Art.poly(ci, [Vector2(-50, 39), Vector2(44, 39), Vector2(61, 45), Vector2(40, 48), Vector2(-46, 47)], Color("7e8b96"))
		ci.draw_line(Vector2(-48, 41), Vector2(46, 41), Color("d6e2ea"), 2.6, true)
		return

	# Ornate Tang/Ming bronze alchemy tripod cauldron (八卦炼丹炉)
	var bronze := Color("8b6936")
	var dark_br := bronze.darkened(0.32)
	var hi_br := bronze.lightened(0.22)
	var gold := Color("d6ad52")
	var patina := Color("4f7465")

	# Three sculpted beast-claw tripod legs with gilded collars
	for x: int in [-44, 0, 44]:
		var leg_col := bronze.darkened(0.18 if x else 0.36)
		Art.poly(ci, [
			Vector2(x - 10, 34), Vector2(x + 10, 34),
			Vector2(x + 8 + x * 0.12, 82), Vector2(x + 11 + x * 0.14, 88),
			Vector2(x - 11 + x * 0.10, 88), Vector2(x - 8 + x * 0.12, 82),
		], leg_col, o, 2.0)
		ci.draw_line(Vector2(x - 9, 44), Vector2(x + 9, 44), gold, 2.2)

	# Flared dragon-ear side handles (双耳) with inner cutout & gold highlight
	for s: int in [-1, 1]:
		Art.poly(ci, [
			Vector2(s * 56, -12), Vector2(s * 78, -28), Vector2(s * 82, -52),
			Vector2(s * 68, -55), Vector2(s * 65, -36), Vector2(s * 52, -26),
		], bronze.lightened(0.06), o, 2.0)
		ci.draw_line(Vector2(s * 76, -31), Vector2(s * 78, -49), gold, 1.8, true)

	# Volumetric cauldron belly with patina shadow & left metallic specular highlight
	Art.poly(ci, [
		Vector2(-65, -20), Vector2(-69, 6), Vector2(-57, 35), Vector2(-31, 53),
		Vector2(31, 53), Vector2(57, 35), Vector2(69, 6), Vector2(65, -20),
	], bronze, o, 2.4)
	# Subtle right-side patina shadow & left bright bronze sheen
	Art.poly(ci, [Vector2(36, -16), Vector2(64, -14), Vector2(64, 6), Vector2(53, 33), Vector2(28, 49), Vector2(42, 18)], Color(patina, 0.36))
	Art.poly(ci, [Vector2(-60, -12), Vector2(-62, 5), Vector2(-50, 31), Vector2(-34, 43), Vector2(-42, 14), Vector2(-42, -12)], hi_br)
	# Embossed horizontal belly belt & cloud-thunder meander (云雷纹)
	Art.poly(ci, [Vector2(-69, -27), Vector2(69, -27), Vector2(71, -13), Vector2(-71, -13)], bronze.lightened(0.14), o, 2.0)
	ci.draw_line(Vector2(-68, -23), Vector2(68, -23), gold, 1.6)
	ci.draw_line(Vector2(-66, -16), Vector2(66, -16), dark_br, 1.4)
	for i in 9:
		var mx := -60.0 + i * 14.0
		Art.poly(ci, [Vector2(mx, -7), Vector2(mx + 9, -7), Vector2(mx + 9, 2), Vector2(mx + 4, 2), Vector2(mx + 4, -2), Vector2(mx, -2)], dark_br)
		ci.draw_line(Vector2(mx + 1, -6), Vector2(mx + 8, -6), Color(gold, 0.52), 1.0)
	# Recessed fiery hearth mouth with glowing molten window & bronze grate
	Art.oval(ci, Vector2(0, 25), Vector2(21, 16), gold.darkened(0.25))
	Art.oval(ci, Vector2(0, 25), Vector2(18, 13.5), o)
	Art.oval(ci, Vector2(0, 27), Vector2(14, 10), Color("e86a22"))
	Art.oval(ci, Vector2(0, 29.5), Vector2(8.5, 5.5), Color("ffe07d"))
	for gx: float in [-7.0, 0.0, 7.0]:
		ci.draw_line(Vector2(gx, 14), Vector2(gx, 36), Color("281812", 0.72), 1.6)

	# Domed tiered bronze lid with jade-patina ribs
	Art.poly(ci, [Vector2(-54, -27), Vector2(-42, -49), Vector2(-19, -62), Vector2(19, -62), Vector2(42, -49), Vector2(54, -27)], bronze.lightened(0.08), o, 2.2)
	Art.poly(ci, [Vector2(-43, -31), Vector2(-33, -47), Vector2(-17, -56), Vector2(-21, -40), Vector2(-27, -31)], bronze.lightened(0.30))
	ci.draw_line(Vector2(-43, -47), Vector2(43, -47), gold, 1.6, true)
	for rx: float in [-24.0, 0.0, 24.0]:
		ci.draw_line(Vector2(rx * 0.45, -60), Vector2(rx * 1.45, -28), Color(patina, 0.45), 1.6, true)

	# Coiled gilded dragon-pearl lid finial (金龙戏珠)
	Art.poly(ci, [Vector2(-10, -61), Vector2(-14, -71), Vector2(-5, -82), Vector2(9, -80), Vector2(14, -69), Vector2(10, -61)], gold, o, 2.0)
	Art.poly(ci, [Vector2(-7, -64), Vector2(-9, -71), Vector2(-3, -77), Vector2(3, -75), Vector2(-2, -67)], Color("f6dc88"))
	ci.draw_circle(Vector2(4.5, -72), 2.4, o)
	ci.draw_circle(Vector2(4.5, -72), 1.4, Color("ff783a"))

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
		# Layered luminous spirit lotus flame (异火)
		var c := flame_color(kind.trim_prefix("flame_"))
		ci.draw_circle(Vector2(0, 2), 13.5, Color(c, 0.24), true, -1, true)
		# Outer dancing lotus flame petals
		Art.poly(ci, [
			Vector2(0, -14), Vector2(5, -6), Vector2(11.5, -2), Vector2(10, 7),
			Vector2(5, 13.5), Vector2(-5, 13.5), Vector2(-10, 7), Vector2(-11.5, -2), Vector2(-5, -6),
		], c.darkened(0.22), o, 1.3)
		Art.poly(ci, [
			Vector2(0, -11), Vector2(4.5, -3), Vector2(8, 3), Vector2(5, 11.5),
			Vector2(-5, 11.5), Vector2(-8, 3), Vector2(-4.5, -3),
		], c)
		# Incandescent inner core
		Art.poly(ci, [Vector2(0, -5), Vector2(4.2, 4), Vector2(2.5, 10.5), Vector2(-2.5, 10.5), Vector2(-4.2, 4)], c.lightened(0.62))
		ci.draw_circle(Vector2(0, 6.5), 2.4, Color("fffbe6"))
		# Two rising spirit embers
		ci.draw_circle(Vector2(-7.5, -9.5), 1.5, c.lightened(0.45))
		ci.draw_circle(Vector2(8.0, -7.5), 1.2, Color("fff6d0"))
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
