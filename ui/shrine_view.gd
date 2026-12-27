class_name ShrineView
extends Control
## Villages at the foot of the mountain (香火神龛), their wayside shrines and temples,
## and curls of incense smoke rising through twilight mist to the venerated immortal above.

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
	if is_visible_in_tree():
		queue_redraw()

func _draw() -> void:
	var w := size.x
	var tall := size.y
	if w < 24.0 or tall < 24.0:
		return
	var t := Time.get_ticks_msec() / 1000.0
	_draw_sky_and_mountains(w, tall, t)
	var top := Vector2(w * 0.5, 60.0)
	var count := places.size()
	if count > 0:
		var font := get_theme_default_font()
		var px := roundi(14 * Look.scale)
		var wide := w / float(count)
		for n in count:
			var at := Vector2(w * (float(n) + 0.5) / float(count), tall - 34.0)
			var p: Array = places[n]
			var faith_v := float(p[2])
			if not who.is_empty() and faith_v > 0.0:
				_draw_incense_ribbon(at - Vector2(0.0, 16.0), top + Vector2(0.0, 44.0), faith_v, t, n)
			_shrine(at, int(p[1]), t, n)
			var vname := tr(str(p[0]))
			var text_pos := Vector2(at.x - wide * 0.5, tall - 8.0)
			draw_string_outline(font, text_pos, vname, HORIZONTAL_ALIGNMENT_CENTER, wide, px, 4, Look.INK)
			draw_string(font, text_pos, vname, HORIZONTAL_ALIGNMENT_CENTER, wide, px, Look.TEXT)
	if not who.is_empty():
		_draw_immortal(top, t)
	# Antique bronze vignette frame tying the vista cleanly into FaithPage.
	draw_rect(Rect2(Vector2.ZERO, size), Color(Look.LINE, 0.82), false, 2.0)
	draw_rect(Rect2(Vector2(3.0, 3.0), size - Vector2(6.0, 6.0)), Color(Look.GOLD, 0.22), false, 1.0)

func _draw_sky_and_mountains(w: float, tall: float, t: float) -> void:
	# Smooth 24-band guofeng dusk sky: deep indigo zenith -> plum twilight -> warm amber horizon.
	var sky_top := Color("162238")
	var sky_mid := Color("433f59")
	var sky_low := Color("c98654")
	var bands := 24
	for i in bands:
		var u := float(i) / float(bands - 1)
		var col := sky_top.lerp(sky_mid, u * 2.0) if u < 0.5 else sky_mid.lerp(sky_low, (u - 0.5) * 2.0)
		draw_rect(Rect2(0.0, tall * float(i) / float(bands), w, tall / float(bands) + 1.0), col)
	# Subtle twinkling dusk stars in the upper twilight band.
	for s in 14:
		var sx := fposmod(float(s) * 97.3 + 23.0, w - 16.0) + 8.0
		var sy := 10.0 + fposmod(float(s) * 41.7, tall * 0.34)
		var tw := 0.25 + 0.35 * (0.5 + 0.5 * sin(t * 2.2 + float(s) * 1.7))
		draw_circle(Vector2(sx, sy), 1.3 if s % 3 == 0 else 0.9, Color("fff3d4", tw), true, -1, true)
	# Delicate pale-gold crescent moon in upper-left sky.
	var moon := Vector2(maxf(34.0, w * 0.14), 30.0)
	draw_circle(moon, 15.0, Color("f6e4b8", 0.08), true, -1, true)
	draw_circle(moon, 8.5, Color("f7e9c4", 0.92), true, -1, true)
	draw_circle(moon + Vector2(3.4, -1.8), 7.6, sky_top.lerp(sky_mid, 0.24), true, -1, true)
	# Three layered ink-wash mountain ranges separated by drifting translucent mist bands.
	var ridge_cols: Array[Color] = [Color("34495e"), Color("263b42"), Color("1b2c25")]
	for layer in 3:
		var pts := PackedVector2Array([Vector2(0.0, tall)])
		var base_y := tall * (0.50 + float(layer) * 0.13)
		for i in 29:
			var u := float(i) / 28.0
			var ridge := (sin(u * 19.0 + float(layer) * 2.2) + 0.65 * sin(u * 8.5 + float(layer) * 1.1)) * (17.0 - float(layer) * 4.0)
			pts.append(Vector2(w * u, base_y - ridge))
		pts.append(Vector2(w, tall))
		draw_colored_polygon(pts, ridge_cols[layer])
		# Soft horizontal ink-wash mist veil dissolving between mountain ridges.
		if layer < 2:
			var mist_y := base_y + 4.0
			for band in 4:
				var ba := 0.032 * (1.0 - float(band) * 0.22)
				draw_rect(Rect2(0.0, mist_y + float(band) * 4.5, w, 6.0), Color("e6ded0", ba))
	# Tiny pine tree silhouettes along the foothills ridge.
	for i in 12:
		var px := w * (float(i) + 0.3) / 12.0
		var py := tall * 0.77 + sin(float(i) * 1.6) * 5.0
		var tri := PackedVector2Array([Vector2(px, py - 10.0), Vector2(px - 4.0, py), Vector2(px + 4.0, py)])
		draw_colored_polygon(tri, Color("14221c"))

func _draw_incense_ribbon(from: Vector2, to: Vector2, faith_v: float, t: float, seed_i: int) -> void:
	var strength := clampf(faith_v / 100.0, 0.05, 1.0)
	for k in 3:
		var line := PackedVector2Array()
		for i in 24:
			var u := float(i) / 23.0
			var ease_u := u * u * (3.0 - 2.0 * u)
			var sway := sin(u * 6.8 + t * 0.95 + float(k) * 2.1 + float(seed_i)) * (2.5 + 8.5 * sin(u * PI))
			line.append(from.lerp(to, ease_u) + Vector2(sway, 0.0))
		var col := Color("f8ebd2") if k == 0 else Color("f2cb7a")
		var alpha := (0.10 + strength * 0.26) * (1.0 - float(k) * 0.22)
		draw_polyline(line, Color(col, alpha), 3.4 - float(k) * 0.8, true)
	# Floating golden incense prayer-motes ascending along the ribbon.
	for m in 3:
		var u := fposmod(t * 0.22 + float(m) * 0.33 + float(seed_i) * 0.19, 1.0)
		var ease_u := u * u * (3.0 - 2.0 * u)
		var sway := sin(u * 6.8 + t * 0.95 + float(seed_i)) * (2.5 + 8.5 * sin(u * PI))
		var mp := from.lerp(to, ease_u) + Vector2(sway, 0.0)
		draw_circle(mp, 1.6, Color("ffe394", sin(u * PI) * (0.35 + 0.55 * strength)), true, -1, true)

func _draw_immortal(top: Vector2, t: float) -> void:
	var faith := 0.0
	for p: Array in places:
		faith += float(p[2])
	faith = clampf(faith / 300.0, 0.0, 1.4)
	# Radiant Daoist sun-mandala halo (神光背轮) behind the venerated immortal.
	var halo_r := 49.0 + faith * 6.0
	draw_circle(top, halo_r, Color(1.0, 0.85, 0.50, 0.12 + 0.16 * faith), true, -1, true)
	for ray in 12:
		var ang := float(ray) * TAU / 12.0 + t * 0.12
		var dir := Vector2.from_angle(ang)
		draw_line(top + dir * 36.0, top + dir * (halo_r + 8.0 + sin(t * 2.0 + float(ray)) * 2.0), Color("f7d47c", 0.14 + 0.24 * faith), 1.6, true)
	for i in 4:
		var r := 46.0 + float(i) * 3.8 + sin(t * 1.5 + float(i)) * 1.1
		var alpha := (0.14 + 0.42 * faith) * (1.0 - float(i) * 0.22)
		draw_arc(top, r, 0.0, TAU, 56, Color("f6ce72", alpha), 2.2 - float(i) * 0.35, true)
	# Framed immortal portrait floating above auspicious clouds.
	var pr := Rect2(top - Vector2(36.0, 45.0), Vector2(72.0, 90.0))
	draw_rect(pr.grow(3.0), Look.INK)
	draw_texture_rect(Studio.me.picture(who, "bust"), pr, false)
	draw_rect(pr.grow(1.5), Color(Look.GOLD, 0.82), false, 1.6)
	# Layered painterly auspicious ruyi clouds (祥云) cradling the portrait base.
	var cloud_base := top + Vector2(0.0, 45.0)
	for i in 9:
		var dx := float(i - 4) * 12.0
		var dy := absf(float(i - 4)) * -1.1 + sin(t * 1.1 + float(i)) * 1.0
		var rad := 11.5 - absf(float(i - 4)) * 1.35
		draw_circle(cloud_base + Vector2(dx, dy + 2.0), rad, Color("c7b8a3", 0.82), true, -1, true)
		draw_circle(cloud_base + Vector2(dx, dy), rad * 0.88, Color("f2ece0", 0.94), true, -1, true)
	draw_arc(cloud_base + Vector2(-28.0, 1.0), 5.5, 0.5, PI * 1.6, 14, Color(Look.GOLD, 0.45), 1.2, true)
	draw_arc(cloud_base + Vector2(28.0, 1.0), 5.5, -0.6, PI * 0.65, 14, Color(Look.GOLD, 0.45), 1.2, true)

func _shrine(at: Vector2, n: int, t: float, seed_i: int) -> void:
	var red := Color("a83c2a")
	var roof := Color("334c59")
	var stone := Color("8d8575")
	var s := 0.78 + 0.24 * float(mini(n, 3))
	# Ground contact shadow.
	Art.oval(self, at + Vector2(0.0, 3.0), Vector2(16.0 * s, 5.0 * s), Color(0.0, 0.0, 0.0, 0.28))
	if n <= 0:
		# Wayside carved stone tablet shrine & clay incense bowl.
		draw_rect(Rect2(at - Vector2(9.0, 5.0), Vector2(18.0, 7.0)), stone)
		draw_rect(Rect2(at - Vector2(9.0, 5.0), Vector2(18.0, 7.0)), Look.INK, false, 1.0)
		draw_rect(Rect2(at - Vector2(5.0, 15.0), Vector2(10.0, 11.0)), stone.lightened(0.12))
		draw_circle(at - Vector2(0.0, 15.0), 5.0, stone.lightened(0.12), true, -1, true)
		draw_arc(at - Vector2(0.0, 15.0), 5.0, PI, TAU, 16, Look.INK, 1.0, true)
		draw_polyline(PackedVector2Array([at + Vector2(-5.0, -15.0), at + Vector2(-5.0, -4.0), at + Vector2(5.0, -4.0), at + Vector2(5.0, -15.0)]), Look.INK, 1.0)
	else:
		# Stepped stone terrace & vermilion hall walls.
		draw_rect(Rect2(at + Vector2(-14.0, -3.0) * s, Vector2(28.0, 5.5) * s), stone)
		draw_rect(Rect2(at + Vector2(-6.0, -1.0) * s, Vector2(12.0, 4.0) * s), stone.lightened(0.14))
		draw_rect(Rect2(at + Vector2(-10.5, -17.0) * s, Vector2(21.0, 14.0) * s), red)
		draw_rect(Rect2(at + Vector2(-10.5, -17.0) * s, Vector2(21.0, 14.0) * s), Look.INK, false, 1.0)
		# Dark interior sanctuary doorway & warm interior altar glow.
		draw_rect(Rect2(at + Vector2(-3.5, -12.5) * s, Vector2(7.0, 9.5) * s), Color("261513"))
		draw_circle(at + Vector2(0.0, -8.0) * s, 2.2 * s, Color("ffb85c", 0.55), true, -1, true)
		# Sweeping upturned flying-eave roof (飞檐) with gold cornice trim.
		var eave := PackedVector2Array([
			at + Vector2(-18.5, -18.0) * s,
			at + Vector2(-15.5, -15.5) * s,
			at + Vector2(15.5, -15.5) * s,
			at + Vector2(18.5, -18.0) * s,
			at + Vector2(9.0, -25.0) * s,
			at + Vector2(-9.0, -25.0) * s,
		])
		draw_colored_polygon(eave, roof)
		draw_polyline(eave + PackedVector2Array([eave[0]]), Look.INK, 1.0)
		draw_line(at + Vector2(-15.5, -15.8) * s, at + Vector2(15.5, -15.8) * s, Look.GOLD, 1.4)
		# Hanging glowing red paper lanterns flanking the sanctuary eaves.
		var glow := 0.85 + 0.15 * sin(t * 4.5 + float(seed_i))
		for side: float in ([-1.0, 1.0] if n >= 2 else [1.0]):
			var lp := at + Vector2(side * 12.5, -13.0) * s
			draw_circle(lp, 5.2 * s, Color("ff9e3d", 0.22 * glow), true, -1, true)
			draw_circle(lp, 2.2 * s, Color("e0442a"), true, -1, true)
			draw_circle(lp, 1.1 * s, Color("ffe28a"), true, -1, true)
		# Second-tier immortal pavilion crown & golden spire pearl at level 3+.
		if n >= 3:
			draw_rect(Rect2(at + Vector2(-6.5, -33.0) * s, Vector2(13.0, 8.5) * s), red)
			draw_rect(Rect2(at + Vector2(-6.5, -33.0) * s, Vector2(13.0, 8.5) * s), Look.INK, false, 1.0)
			var top_roof := PackedVector2Array([
				at + Vector2(-12.5, -33.5) * s,
				at + Vector2(-10.0, -31.5) * s,
				at + Vector2(10.0, -31.5) * s,
				at + Vector2(12.5, -33.5) * s,
				at + Vector2(0.0, -42.0) * s,
			])
			draw_colored_polygon(top_roof, roof.lightened(0.08))
			draw_polyline(top_roof + PackedVector2Array([top_roof[0]]), Look.INK, 1.0)
			draw_circle(at + Vector2(0.0, -43.5) * s, 2.2 * s, Look.GOLD, true, -1, true)
	# Foreground bronze incense burner & 3 glowing incense sticks.
	draw_rect(Rect2(at + Vector2(-4.5, 0.0), Vector2(9.0, 3.8)), Color("5c4a34"))
	for k in 3:
		var ix := at.x - 2.6 + float(k) * 2.6
		draw_line(Vector2(ix, at.y + 0.5), Vector2(ix, at.y - 4.5), Color("b86842"), 1.1)
		draw_circle(Vector2(ix, at.y - 4.8), 1.1, Color("ff9e42"), true, -1, true)
