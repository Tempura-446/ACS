class_name PeakView
extends Control
## The daughter house as it looks from the mountain path: painterly seasonal vista, roofs, and yard.

const SIZE := Vector2(380, 196)
const LAND := {
	"vale": [Color("6da162"), Color("49774b")],
	"vein": [Color("6b8b7c"), Color("48665d")],
	"village": [Color("9aa056"), Color("70793f")],
	"shrine": [Color("789d58"), Color("527742")],
}
const TRADE := {"field": "garden", "vein": "forge", "books": "library", "watch": "tower"}
const LEAN_FLAG := {"field": Color("58a862"), "vein": Color("d49c3e"), "books": Color("4f89b8"), "watch": Color("c84434")}
var g: Dictionary

static func make(game: Dictionary) -> PeakView:
	var v := PeakView.new()
	v.g = game
	v.custom_minimum_size = SIZE
	v.clip_contents = true
	v.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v

static func sky_band(hour: float) -> String:
	var h := fposmod(hour, 24.0)
	if h >= 5.0 and h < 7.5: return "dawn"
	if h >= 7.5 and h < 17.5: return "day"
	if h >= 17.5 and h < 20.0: return "dusk"
	return "night"

var _tick := 0.0
func _process(dt: float) -> void:
	_tick -= dt
	if _tick > 0 or not is_visible_in_tree(): return
	_tick = 0.1
	queue_redraw()

func _draw() -> void:
	if g.is_empty() or g.get("peak", {}).is_empty() or not is_instance_valid(Studio.me) or size.x <= 0.0 or size.y <= 0.0: return
	var s := Region.site(g, g.peak.site)
	if s.is_empty(): return
	var season: String = Cultivation.season(g)[0]
	var h := Brain.hour(g)
	var band := sky_band(h)
	var lean: String = g.peak.get("lean", "field")
	var s_copy := s.duplicate()
	var tex := Studio.me.paint_smooth("peak2x_%d_%s_%s_%s" % [s.id, season, band, lean], Vector2i(SIZE * 2.0), Vector2.ZERO, 2.0, func(ci: CanvasItem) -> void: PeakView._land(ci, s_copy, season, band, lean))
	draw_texture_rect(tex, Rect2(Vector2.ZERO, size), false)

	var t := Time.get_ticks_msec() / 1000.0
	var sx := size.x / SIZE.x
	var sy := size.y / SIZE.y
	# Gently drifting translucent mountain cloud ribbons across the mid-peaks.
	var cloud_tint := Color(0.95, 0.86, 0.78, 0.24) if band == "dusk" else (Color(0.68, 0.78, 0.92, 0.16) if band == "night" else Color(0.96, 0.98, 0.95, 0.28))
	for i in 4:
		var cx := fposmod(i * 115.0 + t * (4.5 + i * 1.4), size.x + 140.0) - 70.0
		var cy := (58.0 + i * 11.0) * sy
		Art.oval(self, Vector2(cx, cy), Vector2(46.0 + i * 8.0, 7.5) * sx, cloud_tint)
		Art.oval(self, Vector2(cx + 16.0 * sx, cy - 3.0), Vector2(28.0, 5.5) * sx, Color(cloud_tint.r, cloud_tint.g, cloud_tint.b, cloud_tint.a * 0.85))

	var mid := size.x / 2.0
	var n: int = g.peak.people.size()
	var dark := clampf(1.0 - smoothstep(4.5, 7.0, h) + smoothstep(18.0, 21.0, h), 0.0, 1.0)

	# Fluttering Daughter Peak Banner rising into the open sky gap between main hall & trade hall (峰旗, zero text)
	_banner(Vector2(mid + 24.0, 128.0), lean, t, dark)

	var houses: Array = []
	if n >= 5: houses.append(["dorm", Vector2(mid - 118, 140), 0.46])
	houses.append(["hall", Vector2(mid - 28, 146), 0.60])
	houses.append([TRADE.get(lean, "garden"), Vector2(mid + 92, 158), 0.56])
	if n >= 7: houses.append(["dorm", Vector2(mid - 100, 176), 0.50])
	for hd: Array in houses:
		_house(hd[0], hd[1], hd[2])

	# Gentle curling hearth / incense smoke above the main hall.
	for i in 6:
		var u := fmod(t * 0.12 + i * 0.166, 1.0)
		draw_circle(Vector2(mid - 6 + sin(u * 5.0 + i) * 5.5 + u * 18.0, 78.0 - u * 56.0), 2.6 + u * 6.5, Color(0.94, 0.94, 0.90, 0.28 * (1.0 - u)))

	for i in mini(6, n):
		var d: Dictionary = g.peak.people[i]
		var ptex := Studio.me.picture(d, "stand")
		var x: float = mid + [-6, 38, -62, 74, -96, 118][i] + sin(t * 0.25 + i * 2.1) * 10
		var y: float = [186, 180, 188, 190, 184, 186][i]
		Studio.figure(self, ptex, Vector2(x - 48, y - 72))

	# Dim foreground yard/buildings at night BEFORE drawing warm glowing eave lanterns & beacons.
	if dark > 0.0:
		draw_rect(Rect2(Vector2(0, size.y * 0.52), Vector2(size.x, size.y * 0.48)), Color(0.05, 0.08, 0.20, dark * 0.28))
	if dark > 0.12 or band == "dusk":
		var glow_a := maxf(dark * 0.65, 0.36 if band == "dusk" else 0.0)
		for hd: Array in houses:
			if hd[0] not in Data.OPEN_AIR and hd[0] != "tower":
				var lp: Vector2 = hd[1] + Vector2(0, -18.0 * hd[2])
				Art.oval(self, lp, Vector2(30.0, 14.0) * hd[2], Color(1.0, 0.74, 0.34, glow_a * 0.55))
				draw_circle(lp + Vector2(-7.0 * hd[2], -4.0), 2.4, Color(1.0, 0.90, 0.58, glow_a))
				draw_circle(lp + Vector2(7.0 * hd[2], -4.0), 2.4, Color(1.0, 0.90, 0.58, glow_a))
		# Twin stone path lanterns flanking the lower flagstone approach
		for lx: float in [156.0, 238.0]:
			var gp := Vector2(lx * sx, 181.0 * sy)
			Art.oval(self, gp, Vector2(8.5, 6.0) * sx, Color(1.0, 0.76, 0.36, glow_a * 0.52))
			draw_circle(gp, 2.0, Color(1.0, 0.92, 0.64, glow_a))
		# Scholar lantern glow for book peaks
		if lean == "books":
			var slp := Vector2(332.0 * sx, 168.0 * sy)
			Art.oval(self, slp, Vector2(9.0, 6.5) * sx, Color(1.0, 0.80, 0.40, glow_a * 0.55))
			draw_circle(slp, 2.1, Color(1.0, 0.94, 0.68, glow_a))
		# Signal beacon glow for watch peaks
		if lean == "watch":
			var bp := Vector2(344.0 * sx, 168.0 * sy)
			Art.oval(self, bp, Vector2(15.0, 10.5) * sx, Color(1.0, 0.52, 0.20, glow_a * 0.68))
			draw_circle(bp, 2.8, Color(1.0, 0.88, 0.52, glow_a))

	# Gentle seasonal atmosphere particles (petals, autumn leaves, snow flurries, or night fireflies)
	_weather(season, band, t)

	# Gilded scroll border with subtle inner Daoist corner notches
	var bcol := Look.GOLD.darkened(0.24)
	draw_rect(Rect2(Vector2.ZERO, size), bcol, false, 2.0)
	draw_rect(Rect2(Vector2(2.5, 2.5), size - Vector2(5, 5)), Color(Look.INK, 0.68), false, 1.0)
	var cn := 9.0
	for ox: float in [1.0, -1.0]:
		for oy: float in [1.0, -1.0]:
			var cx := 4.5 if ox > 0 else size.x - 4.5
			var cy := 4.5 if oy > 0 else size.y - 4.5
			draw_line(Vector2(cx, cy + oy * cn), Vector2(cx + ox * cn, cy + oy * cn), Color(Look.GOLD, 0.48), 1.1)
			draw_line(Vector2(cx + ox * cn, cy), Vector2(cx + ox * cn, cy + oy * cn), Color(Look.GOLD, 0.48), 1.1)

func _banner(base: Vector2, lean: String, t: float, dark: float) -> void:
	var pole_top := base + Vector2(0, -44.0)
	var col: Color = LEAN_FLAG.get(lean, Look.GOLD).darkened(dark * 0.28)
	var gold := Look.GOLD.darkened(dark * 0.25)
	draw_line(base, pole_top, Color("20120e"), 3.2)
	draw_line(base, pole_top, Color("7e3624"), 1.6)
	draw_circle(pole_top + Vector2(0, -1.5), 2.3, gold)
	var w1 := sin(t * 2.8) * 2.0
	var w2 := sin(t * 2.8 - 1.1) * 2.8
	var pts := PackedVector2Array([
		pole_top + Vector2(1.0, 2.0),
		pole_top + Vector2(11.0, 3.0 + w1),
		pole_top + Vector2(19.0, 5.0 + w2),
		pole_top + Vector2(15.0, 8.5 + w1 * 0.8),
		pole_top + Vector2(19.0, 12.0 + w2),
		pole_top + Vector2(10.0, 11.5 + w1),
		pole_top + Vector2(1.0, 13.0),
	])
	draw_colored_polygon(pts, col)
	draw_polyline(pts, Color(gold, 0.85), 1.0, true)

func _weather(season: String, band: String, t: float) -> void:
	if band == "night" and season != "Winter":
		for i in 8:
			var fx := fposmod(i * 49.0 + sin(t * 0.6 + i * 1.9) * 18.0, size.x)
			var fy := size.y * 0.58 + sin(t * 0.9 + i * 2.3) * 26.0 + (i % 3) * 14.0
			var pulse := 0.35 + 0.65 * (0.5 + 0.5 * sin(t * 2.8 + i * 1.7))
			draw_circle(Vector2(fx, fy), 3.2, Color(0.75, 0.96, 0.62, 0.22 * pulse))
			draw_circle(Vector2(fx, fy), 1.3, Color(0.92, 1.0, 0.78, 0.82 * pulse))
		return
	if season not in ["Spring", "Autumn", "Winter"]: return
	var col := Color("f6c2cc", 0.78) if season == "Spring" else (Color("e08a38", 0.78) if season == "Autumn" else Color("eef6fc", 0.80))
	var count := 14 if season == "Winter" else 9
	for i in count:
		var u := fposmod(t * (0.14 if season == "Winter" else 0.10) + i * 0.137, 1.0)
		var px := fposmod(i * 39.0 + u * 54.0 + sin(u * 6.0 + i) * 12.0, size.x)
		var py := u * size.y
		if season == "Winter":
			draw_circle(Vector2(px, py), 1.4 + float(i % 2) * 0.6, col)
		else:
			Art.oval(self, Vector2(px, py), Vector2(2.6, 1.4), col)

func _house(type: String, foot: Vector2, k: float) -> void:
	var r := {"type": type, "mat": "timber", "done": true, "growth": 0.8, "x": 0, "y": 0}
	var tex := Studio.me.inside(r) if type in Data.OPEN_AIR else Studio.me.outside(r)
	var px := tex.get_size() * k
	draw_texture_rect(tex, Rect2(foot - Vector2(px.x / 2, px.y - 8), px), false)

static func _land(ci: CanvasItem, s: Dictionary, season: String, band: String, lean := "field") -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = s.id * 77 + 5
	var c: Array = LAND.get(s.kind, LAND.vale)
	var tint: Color = {"Autumn": Color("cf8a38"), "Winter": Color("e2ebf0"), "Late summer": Color("bfa74a")}.get(season, Color("72a464"))
	var much: float = {"Autumn": 0.42, "Winter": 0.68, "Late summer": 0.22}.get(season, 0.0)

	# Smooth 32-band seasonal & time-of-day sky gradient.
	var sky_top := Color("4f89a8")
	var sky_bot := Color("f0e2c0")
	match band:
		"dawn":
			sky_top = Color("466082")
			sky_bot = Color("f2bd94")
		"dusk":
			sky_top = Color("2e3459")
			sky_bot = Color("e88b54")
		"night":
			sky_top = Color("11182c")
			sky_bot = Color("2a3a58")
		_:
			if season == "Winter":
				sky_top = Color("7b9cb2")
				sky_bot = Color("e6eef2")
			elif season == "Autumn":
				sky_top = Color("557ea0")
				sky_bot = Color("f2cfa0")
			elif season == "Spring":
				sky_top = Color("5896a4")
				sky_bot = Color("eee6c8")
	for i in 32:
		var u := i / 31.0
		ci.draw_rect(Rect2(0, i * 4.0, SIZE.x, 4.5), sky_top.lerp(sky_bot, pow(u, 0.85)))

	# Twinkling stars & luminous crescent moon on night / late dusk skies.
	if band == "night":
		for i in 28:
			var sp := Vector2(rng.randf_range(12, SIZE.x - 12), rng.randf_range(8, 66))
			ci.draw_circle(sp, rng.randf_range(0.6, 1.3), Color(0.95, 0.97, 1.0, rng.randf_range(0.45, 0.9)))
		var moon := Vector2(SIZE.x - 58.0, 32.0)
		ci.draw_circle(moon, 16.0, Color(0.86, 0.93, 1.0, 0.14))
		ci.draw_circle(moon, 9.5, Color("f6f3dc"))
		ci.draw_circle(moon + Vector2(3.6, -2.2), 8.2, sky_top.lerp(sky_bot, 0.25))
	elif band == "dusk" or band == "dawn":
		var sun := Vector2(SIZE.x * (0.76 if band == "dusk" else 0.24), 76.0)
		ci.draw_circle(sun, 26.0, Color(1.0, 0.78, 0.48, 0.22))
		ci.draw_circle(sun, 13.0, Color(1.0, 0.90, 0.68, 0.55))

	# 4 layered blue-green Shan-Shui mountain silhouettes with intervening mist bands.
	var fog_col := sky_bot.lerp(Color("e6ece8"), 0.35)
	for layer in 4:
		var pts := PackedVector2Array([Vector2(-6, 136)])
		var x := -6.0
		while x < SIZE.x + 30.0:
			pts.append(Vector2(x, 66.0 + layer * 13.5 - rng.randf_range(8.0, 48.0 - layer * 9.5)))
			x += rng.randf_range(15.0, 34.0)
			pts.append(Vector2(x, 78.0 + layer * 12.5 + rng.randf_range(-7.0, 5.0)))
			x += rng.randf_range(11.0, 24.0)
		pts.append(Vector2(SIZE.x + 40.0, 136))
		var mcol := Color("6a8fa0").lerp(Color("34665d"), layer / 3.0).lerp(c[1], layer * 0.24).lerp(tint, much * 0.42)
		if band == "night": mcol = mcol.lerp(Color("162136"), 0.52)
		elif band == "dusk": mcol = mcol.lerp(Color("68424d"), 0.28)
		ci.draw_colored_polygon(pts, mcol)
		# Distant mountain waterfall cascade tumbling down the open right ridge
		if layer == 2:
			var wf := Color("d6ecee", 0.62) if band != "night" else Color("7292b2", 0.48)
			if band == "dusk": wf = Color("ecc6b4", 0.54)
			Art.poly(ci, [Vector2(342, 74), Vector2(346, 74), Vector2(349, 112), Vector2(339, 112)], wf)
			ci.draw_line(Vector2(344, 75), Vector2(344, 110), Color(wf.lightened(0.35), 0.76), 1.5, true)
			Art.oval(ci, Vector2(344, 111), Vector2(13, 4.0), Color(fog_col, 0.48))
		# Soft mist band tucking between mountain layers.
		if layer < 3:
			var my := 86.0 + layer * 11.0
			ci.draw_rect(Rect2(0, my, SIZE.x, 12.0), Color(fog_col.r, fog_col.g, fog_col.b, 0.22 - layer * 0.04))

	# Meadow clearing with painterly seasonal ground washes.
	var ground_col := (c[0] as Color).lerp(tint, much)
	if band == "night": ground_col = ground_col.darkened(0.32)
	ci.draw_rect(Rect2(0, 108, SIZE.x, 90), ground_col)
	for i in 52:
		var patch_c := (c[1] as Color).lerp(tint, much * 0.65)
		if band == "night": patch_c = patch_c.darkened(0.32)
		Art.oval(ci, Vector2(rng.randf() * SIZE.x, 112.0 + rng.randf() * 84.0), Vector2(rng.randf_range(10, 34), rng.randf_range(2.5, 6.5)), Color(patch_c, 0.36))

	# Curved flagstone-stepped mountain approach path with flanking carved stone lanterns.
	var path_col := Color("d0bc92").lerp(Color("cfd9e0"), 0.55 if season == "Winter" else 0.0)
	if band == "night": path_col = path_col.darkened(0.32)
	Art.poly(ci, [Vector2(162, 196), Vector2(174, 172), Vector2(180, 150), Vector2(198, 150), Vector2(208, 172), Vector2(236, 196)], path_col)
	for step_i in 5:
		var sy := 156.0 + step_i * 8.0
		var hw := 9.0 + step_i * 4.5
		ci.draw_line(Vector2(189.0 - hw, sy), Vector2(189.0 + hw, sy), path_col.darkened(0.28), 1.0, true)

	var gate_ink := Color("1c120f")
	var roof_c := Color("40525e").darkened(0.32 if band == "night" else 0.0)
	var stone_c := Color("9e9a8e").darkened(0.32 if band == "night" else 0.0)
	for lx: float in [156.0, 238.0]:
		Art.poly(ci, [Vector2(lx - 3.5, 191), Vector2(lx + 3.5, 191), Vector2(lx + 2.4, 181), Vector2(lx - 2.4, 181)], stone_c, gate_ink, 0.9)
		Art.poly(ci, [Vector2(lx - 5.0, 181), Vector2(lx, 176), Vector2(lx + 5.0, 181)], roof_c, gate_ink, 0.9)

	# Peak-lean environmental accents placed cleanly in the unobstructed far-right yard (x = 324..370)
	var n_dim := 0.30 if band == "night" else 0.0
	match lean:
		"field":
			for row in 3:
				var ry := 162.0 + row * 9.0
				Art.poly(ci, [Vector2(326, ry), Vector2(368, ry), Vector2(372, ry + 5.5), Vector2(323, ry + 5.5)], Color("5a442d").darkened(n_dim))
				for k in 5:
					Art.oval(ci, Vector2(330 + k * 8.5, ry + 1.0), Vector2(3.4, 2.0), Color("589e4c").lerp(tint, much * 0.5).darkened(n_dim))
		"books":
			# Scholar bamboo grove & stone lantern clear of library wall
			for bx: float in [346.0, 353.0, 361.0]:
				ci.draw_line(Vector2(bx, 180), Vector2(bx + 2.5, 146), Color("3c6e46").darkened(n_dim), 2.0, true)
				Art.oval(ci, Vector2(bx + 3.5, 148), Vector2(5.5, 2.4), Color("588e56").darkened(n_dim))
				Art.oval(ci, Vector2(bx - 1.5, 158), Vector2(4.5, 2.0), Color("4f844e").darkened(n_dim))
			Art.poly(ci, [Vector2(329, 180), Vector2(335, 180), Vector2(334, 168), Vector2(330, 168)], stone_c, gate_ink, 0.9)
			Art.poly(ci, [Vector2(327, 168), Vector2(332, 163), Vector2(337, 168)], roof_c, gate_ink, 0.9)
		"watch":
			# Stone signal-beacon brazier overlooking the approach
			Art.poly(ci, [Vector2(338, 182), Vector2(350, 182), Vector2(348, 170), Vector2(340, 170)], stone_c, gate_ink, 1.0)
			Art.oval(ci, Vector2(344, 170), Vector2(5.5, 2.4), Color("3d2218"))
			Art.oval(ci, Vector2(344, 169.5), Vector2(3.5, 1.6), Color("e86424"))

	# Spirit crystals on vein peaks or vein-leaning houses
	if s.kind == "vein" or lean == "vein":
		var cry_main := Color("56cfc6").darkened(0.22 if band == "night" else 0.0)
		var cry_hi := Color("aef7ee", 0.7).darkened(0.18 if band == "night" else 0.0)
		for p: Array in [[24, 150, 26], [36, 156, 18], [356, 156, 24]]:
			Art.poly(ci, [Vector2(p[0] - 6, p[1]), Vector2(p[0] - 3, p[1] - p[2]), Vector2(p[0] + 5, p[1] - p[2] * 0.6), Vector2(p[0] + 7, p[1])], cry_main, Color("182422"), 1.2)
			Art.poly(ci, [Vector2(p[0] - 5, p[1]), Vector2(p[0] - 3, p[1] - p[2]), Vector2(p[0] + 1, p[1] - 2)], cry_hi)

	# Framing seasonal trees (pines, crimson autumn maples, spring blossoms, snowy boughs).
	for i in 18:
		var tx := rng.randf_range(4, SIZE.x - 4)
		if absf(tx - SIZE.x * 0.5) < 42.0: continue
		var p := Vector2(tx, rng.randf_range(108, 128))
		var k := rng.randf_range(0.85, 1.45)
		if season == "Autumn" and i % 2 == 0:
			ci.draw_line(p, p + Vector2(0, -10 * k), Color("3c2618"), 2.0)
			var mcol := (Color("c43b28") if i % 4 else Color("d69e2e")).darkened(0.32 if band == "night" else 0.0)
			Art.oval(ci, p + Vector2(0, -14 * k), Vector2(8.5, 6.5) * k, mcol)
		elif season == "Spring" and i % 3 == 0:
			ci.draw_line(p, p + Vector2(0, -10 * k), Color("462d20"), 2.0)
			var bcol := Color("eab0b8").darkened(0.32 if band == "night" else 0.0)
			Art.oval(ci, p + Vector2(0, -14 * k), Vector2(8.5, 6.2) * k, bcol)
		else:
			var tcol := (c[1] as Color).darkened(rng.randf_range(0.15, 0.32)).lerp(tint, much * 0.6)
			if band == "night": tcol = tcol.darkened(0.32)
			Art.poly(ci, [p + Vector2(-7.5, 0) * k, p + Vector2(0, -24) * k, p + Vector2(7.5, 0) * k], tcol, Color("172315", 0.75), 0.9)
			if season == "Winter":
				var scol := Color("eef5fa", 0.85).darkened(0.28 if band == "night" else 0.0)
				Art.poly(ci, [p + Vector2(-4.5, -11) * k, p + Vector2(0, -24) * k, p + Vector2(4.5, -11) * k], scol)
