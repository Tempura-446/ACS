class_name BastionArt
## Painterly guofeng defence visuals (1.7.0 山门防务): iron-bound shut gate leaves, grade-matched rubble
## with tied-bamboo repair scaffolding, roaring building fires, and arcing fire-bucket water splashes.
## Everything is drawn round (0, 0), the middle of one step of ground.

const INK := Color("1d1310")
const LEAF := Color("6e3b22")
const IRON := Color("3a3634")
const EARTH := [Color("a98f6a"), Color("a8705a"), Color("8b9490")]  ## by the grade of the walls (rammed earth, brick, bluestone)
const BRASS := Color("d9b35c")
const SPLINTER := Color("c9a068")

static func _at(along_x: bool, a: float, y: float, z := 0.0) -> Vector2:
	return Art.iso(Vector2(a, z) if along_x else Vector2(z, a)) - Vector2(0, y)

## One step of a shut gate. `left` is how much of its strength is left (0..1).
static func leaf(ci: CanvasItem, along_x: bool, left: float) -> void:
	var hp := clampf(left, 0.0, 1.0)
	var wood := LEAF if along_x else LEAF.darkened(0.16)
	var wood_dk := wood.darkened(0.28)
	var wood_lt := wood.lightened(0.16)
	var iron_hi := IRON.lightened(0.24)
	var th := 0.075
	var top_y := 27.5

	# 1. Grounded threshold shadow
	Art.poly(ci, [
		_at(along_x, -0.52, 0.0, -0.18),
		_at(along_x, 0.52, 0.0, -0.18),
		_at(along_x, 0.52, 0.0, 0.24),
		_at(along_x, -0.52, 0.0, 0.24),
	], Color(0.06, 0.04, 0.03, 0.26))

	# 2. 3D thickness: narrow camera-facing end edge (+a) and sunlit top beam cap
	Art.poly(ci, [
		_at(along_x, 0.5, 0.0, -th),
		_at(along_x, 0.5, 0.0, th),
		_at(along_x, 0.5, top_y, th),
		_at(along_x, 0.5, top_y, -th),
	], wood_dk.darkened(0.12), INK, 1.0)
	Art.poly(ci, [
		_at(along_x, -0.5, top_y, -th),
		_at(along_x, 0.5, top_y, -th),
		_at(along_x, 0.5, top_y, th),
		_at(along_x, -0.5, top_y, th),
	], wood_lt, INK, 1.0)

	# 3. Main vertical lacquered timber gate leaf face with 5 bevelled planks
	Art.poly(ci, [
		_at(along_x, -0.5, 0.0, th),
		_at(along_x, 0.5, 0.0, th),
		_at(along_x, 0.5, top_y, th),
		_at(along_x, -0.5, top_y, th),
	], wood, INK, 1.2)
	for i in 5:
		var a0 := -0.5 + i * 0.2
		var a1 := a0 + 0.2
		var pcol := wood.lightened(0.05) if i % 2 == 0 else wood.darkened(0.06)
		Art.poly(ci, [
			_at(along_x, a0 + 0.01, 1.2, th),
			_at(along_x, a1 - 0.01, 1.2, th),
			_at(along_x, a1 - 0.01, top_y - 1.2, th),
			_at(along_x, a0 + 0.01, top_y - 1.2, th),
		], pcol)
		if i > 0:
			ci.draw_line(_at(along_x, a0, 1.0, th), _at(along_x, a0, top_y - 1.0, th), wood_dk, 1.05, true)
			ci.draw_line(_at(along_x, a0 + 0.025, 2.0, th), _at(along_x, a0 + 0.025, top_y - 2.0, th), Color(wood_lt, 0.35), 0.75, true)

	# Heavy timber stiles & bottom kick-plinth
	Art.poly(ci, [_at(along_x, -0.5, 0.0, th), _at(along_x, 0.5, 0.0, th), _at(along_x, 0.5, 2.8, th), _at(along_x, -0.5, 2.8, th)], wood_dk, INK, 0.85)
	Art.poly(ci, [_at(along_x, -0.5, top_y - 2.4, th), _at(along_x, 0.5, top_y - 2.4, th), _at(along_x, 0.5, top_y, th), _at(along_x, -0.5, top_y, th)], wood_dk, INK, 0.85)

	# 4. Three wrought-iron reinforcing bands with gilded brass door studs (门钉)
	for band_y: float in [4.8, 14.0, 22.8]:
		var sag := -1.8 if (hp <= 0.35 and band_y == 14.0) else 0.0
		var p_l := _at(along_x, -0.49, band_y, th)
		var p_m := _at(along_x, 0.0, band_y + sag, th)
		var p_r := _at(along_x, 0.49, band_y, th)
		ci.draw_polyline(PackedVector2Array([p_l, p_m, p_r]), INK, 3.6, true)
		ci.draw_polyline(PackedVector2Array([p_l, p_m, p_r]), IRON, 2.3, true)
		ci.draw_polyline(PackedVector2Array([p_l + Vector2(0, -0.7), p_m + Vector2(0, -0.7), p_r + Vector2(0, -0.7)]), iron_hi, 0.85, true)
		for i in 4:
			var sa := -0.375 + i * 0.25
			var sy := band_y + (sag * (1.0 - absf(sa) * 2.0))
			var sp := _at(along_x, sa, sy, th)
			ci.draw_circle(sp, 1.55, INK)
			ci.draw_circle(sp, 1.05, BRASS)
			ci.draw_circle(sp + Vector2(-0.3, -0.3), 0.4, Color("fff2c6"))

	# 5. Bronze taotie gate ring knocker (铺首衔环) centered on middle rail
	var ring_c := _at(along_x, 0.0, 14.0 if hp > 0.35 else 12.2, th)
	ci.draw_circle(ring_c, 2.6, INK)
	ci.draw_circle(ring_c, 1.9, BRASS.darkened(0.12))
	ci.draw_arc(ring_c + Vector2(0, 2.4), 2.3, 0.0, TAU, 12, INK, 2.2, true)
	ci.draw_arc(ring_c + Vector2(0, 2.4), 2.3, 0.0, TAU, 12, BRASS, 1.2, true)

	if hp > 0.7: return

	# 6. Progressive battle damage: splintered timber gashes & gaping center breach below 35%
	var cracks := 3 if hp > 0.35 else 6
	for i in cracks:
		var a := fmod(i * 0.37 + 0.14, 0.84) - 0.42
		var y := 5.5 + fmod(i * 9.7, 15.5)
		var zig := PackedVector2Array([
			_at(along_x, a, y + 4.8, th),
			_at(along_x, a + 0.06, y + 1.2, th),
			_at(along_x, a - 0.04, y - 1.2, th),
			_at(along_x, a + 0.05, y - 4.6, th),
		])
		# Pale raw exposed heartwood along crack edge, then deep dark gash
		ci.draw_polyline(zig, SPLINTER, 3.0, true)
		ci.draw_polyline(zig, Color("180e0a"), 1.6, true)

	if hp <= 0.35:
		# Jagged dark breach hole near center with protruding pale wood splinters & scorch haze
		var hole := [
			_at(along_x, -0.18, 9.5, th),
			_at(along_x, -0.05, 17.5, th),
			_at(along_x, 0.16, 15.8, th),
			_at(along_x, 0.20, 8.8, th),
			_at(along_x, 0.02, 6.8, th),
		]
		Art.poly(ci, hole, Color("160d09"), SPLINTER, 1.35)
		for sp_a: float in [-0.14, 0.04, 0.15]:
			ci.draw_line(_at(along_x, sp_a, 16.5, th), _at(along_x, sp_a + 0.03, 12.8, th), SPLINTER, 1.3, true)

## A piece of wall or gate that has fallen, and the bamboo scaffolding of whoever is mending it.
static func rubble(ci: CanvasItem, what: String, grade: int, luck: int, mending: bool) -> void:
	var g := clampi(grade, 0, 2)
	var base: Color = LEAF if what == "gate" else (EARTH[g] as Color)
	var seed_f := float(absi(luck))

	# 1. Grounded rubble dust apron & soft shadow
	Art.oval(ci, Vector2(0, 2.0), Vector2(27.0, 13.0), Color(0.07, 0.05, 0.04, 0.28))
	Art.oval(ci, Vector2(0, 1.0), Vector2(21.0, 9.5), Color(base.darkened(0.28), 0.36))

	# 2. Grade-authentic fallen masonry / shattered timber gate debris
	if what == "gate":
		# Shattered gate planks with pale splintered heartwood tips & bent iron hinge strap
		for i in 6:
			var px := fmod(seed_f * 7.3 + i * 13.7, 34.0) - 17.0
			var py := fmod(seed_f * 3.1 + i * 5.9, 13.0) - 6.0
			var ang := -0.55 + fmod(seed_f * 0.7 + i * 1.15, 1.1)
			var dir := Vector2.from_angle(ang)
			var side := dir.orthogonal() * (2.4 + fmod(i * 1.3, 1.4))
			var half_l := 6.5 + fmod(seed_f + i * 2.1, 4.5)
			var p := Vector2(px, py)
			var pcol := LEAF.lightened(0.06 * (i % 3)) if i % 2 == 0 else LEAF.darkened(0.10)
			Art.poly(ci, [p - dir * half_l - side, p + dir * half_l - side, p + dir * half_l + side, p - dir * half_l + side], pcol, INK, 0.95)
			# Pale raw splinter end
			ci.draw_line(p + dir * (half_l - 1.2) - side * 0.7, p + dir * (half_l + 1.4), SPLINTER, 1.3, true)
		# Snapped wrought-iron band & fallen brass knocker ring in the foreground
		var strap := PackedVector2Array([Vector2(-9.0, 3.0), Vector2(-1.0, -1.5), Vector2(7.5, 1.5)])
		ci.draw_polyline(strap, INK, 3.2, true)
		ci.draw_polyline(strap, IRON, 1.9, true)
		ci.draw_circle(Vector2(-1.0, -1.5), 1.3, BRASS)
		ci.draw_arc(Vector2(6.5, 4.0), 2.4, 0.0, TAU, 10, INK, 2.0, true)
		ci.draw_arc(Vector2(6.5, 4.0), 2.4, 0.0, TAU, 10, BRASS, 1.1, true)
	else:
		# Wall debris: rammed earth clods (0), kiln-fired terracotta bricks (1), or dressed bluestone blocks (2)
		var count := 9
		for i in count:
			var px := fmod(seed_f * 7.1 + i * 13.7, 36.0) - 18.0
			var py := fmod(seed_f * 3.7 + i * 5.9, 14.0) - 6.5
			var s := 3.4 + fmod(seed_f + i * 2.3, 3.4)
			var p := Vector2(px, py)
			var shade := i % 3
			var col := base.lightened(0.08) if shade == 0 else (base if shade == 1 else base.darkened(0.14))
			if g == 0:
				# Irregular compacted earth clods
				Art.poly(ci, [p + Vector2(-s, 1.2), p + Vector2(-s * 0.5, -s * 0.9), p + Vector2(s * 0.6, -s * 0.7), p + Vector2(s, 0.6), p + Vector2(0.2, s * 0.75)], col, INK, 0.9)
				ci.draw_line(p + Vector2(-s * 0.4, -s * 0.4), p + Vector2(s * 0.4, -s * 0.3), col.lightened(0.2), 0.85, true)
			elif g == 1:
				# Rectangular terracotta bricks + occasional grey roof-tile coping shard
				if i % 4 == 3:
					Art.poly(ci, [p + Vector2(-s * 1.1, 0.8), p + Vector2(-s * 0.2, -s * 0.7), p + Vector2(s * 1.1, -0.2), p + Vector2(s * 0.3, s * 0.7)], Color("4f6270"), INK, 0.85)
				else:
					Art.poly(ci, [p + Vector2(-s, 0.4), p + Vector2(0.0, -s * 0.65), p + Vector2(s, 0.0), p + Vector2(0.0, s * 0.65)], col.lightened(0.12), INK, 0.85)
					Art.poly(ci, [p + Vector2(-s, 0.4), p + Vector2(0.0, s * 0.65), p + Vector2(0.0, s * 1.15), p + Vector2(-s, 0.95)], col.darkened(0.18), INK, 0.8)
			else:
				# Heavy fractured bluestone granite ashlar blocks with sunlit top facets
				Art.poly(ci, [p + Vector2(-s * 1.05, 0.0), p + Vector2(-s * 0.2, -s * 0.85), p + Vector2(s * 1.05, -s * 0.25), p + Vector2(s * 0.15, s * 0.6)], col.lightened(0.18), INK, 0.9)
				Art.poly(ci, [p + Vector2(-s * 1.05, 0.0), p + Vector2(s * 0.15, s * 0.6), p + Vector2(s * 0.15, s * 1.25), p + Vector2(-s * 1.05, s * 0.65)], col.darkened(0.22), INK, 0.85)
				Art.poly(ci, [p + Vector2(s * 0.15, s * 0.6), p + Vector2(s * 1.05, -s * 0.25), p + Vector2(s * 1.05, s * 0.45), p + Vector2(s * 0.15, s * 1.25)], col.darkened(0.36), INK, 0.85)

	if not mending: return

	# 3. Authentic tied-bamboo repair scaffolding (竹脚手架) with segmented nodes & hemp rope lashings
	var bamboo := Color("c8ae68")
	var bamboo_dk := Color("947c44")
	var rope := Color("4f3622")
	# Back bamboo posts (slightly recessed up-left for 3D depth)
	for bx: float in [-13.0, 14.0]:
		ci.draw_line(Vector2(bx, -2.0), Vector2(bx, -35.0), INK, 3.6, true)
		ci.draw_line(Vector2(bx, -2.0), Vector2(bx, -35.0), bamboo_dk, 2.0, true)
	# Diagonal cross-brace behind front poles
	ci.draw_line(Vector2(-17.0, 2.0), Vector2(17.0, -28.0), INK, 3.0, true)
	ci.draw_line(Vector2(-17.0, 2.0), Vector2(17.0, -28.0), bamboo_dk.lightened(0.08), 1.6, true)
	# Mason's wooden catwalk plank resting on middle ledger
	Art.poly(ci, [Vector2(-19.5, -14.0), Vector2(19.5, -14.0), Vector2(16.5, -17.2), Vector2(-16.5, -17.2)], Color("a37644"), INK, 0.9)
	# Small supply stack / mortar tub on catwalk
	Art.poly(ci, [Vector2(4.0, -16.0), Vector2(11.0, -16.0), Vector2(11.0, -21.0), Vector2(4.0, -21.0)], base.lightened(0.1), INK, 0.85)
	# Front bamboo vertical standards with dark bamboo joint rings (竹节)
	for fx: float in [-17.5, 17.5]:
		ci.draw_line(Vector2(fx, 5.5), Vector2(fx, -34.0), INK, 4.2, true)
		ci.draw_line(Vector2(fx, 5.5), Vector2(fx, -34.0), bamboo, 2.4, true)
		for ny: float in [-3.0, -12.0, -21.0, -30.0]:
			ci.draw_line(Vector2(fx - 1.5, ny), Vector2(fx + 1.5, ny), bamboo_dk.darkened(0.35), 1.1, true)
	# Horizontal bamboo ledgers & hemp rope cross-lashings
	for ly: float in [-14.0, -27.5]:
		ci.draw_line(Vector2(-21.0, ly), Vector2(21.0, ly), INK, 3.6, true)
		ci.draw_line(Vector2(-21.0, ly), Vector2(21.0, ly), bamboo.lightened(0.06), 2.0, true)
		for fx: float in [-17.5, 17.5]:
			ci.draw_line(Vector2(fx - 2.4, ly - 2.0), Vector2(fx + 2.4, ly + 2.0), rope, 1.8, true)
			ci.draw_line(Vector2(fx - 2.4, ly + 2.0), Vector2(fx + 2.4, ly - 2.0), rope, 1.8, true)

## Fire on a house. `size` is half its width in dots; `heat` runs 0..1.
static func fire(ci: CanvasItem, at: Vector2, size: float, heat: float, t: float) -> void:
	var h_cl := clampf(heat, 0.0, 1.0)
	if h_cl <= 0.01 or size <= 1.0: return
	var n := 4 + int(h_cl * 5.0)

	# 1. Warm flickering firelight halo over the burning roof
	var pulse := 0.88 + 0.12 * sin(t * 11.0)
	Art.oval(ci, at + Vector2(0, -18.0), Vector2(size * 1.08, size * 0.52), Color("ff6a18", 0.16 * h_cl * pulse))
	Art.oval(ci, at + Vector2(0, -22.0), Vector2(size * 0.72, size * 0.34), Color("ffaa33", 0.18 * h_cl * pulse))

	# 2. Billowing charcoal & warm-ash smoke plumes drifting upward downwind
	for i in n + 2:
		var u := fposmod(t * 0.58 + i * 0.37, 1.0)
		var sx := sin(i * 2.4 + u * 2.0) * size * 0.46 + u * 20.0
		var sy := -28.0 - u * (54.0 + h_cl * 30.0)
		var sr := (6.5 + u * 16.0) * (0.75 + 0.35 * h_cl)
		var smoke_c := Color(0.14, 0.12, 0.12).lerp(Color(0.28, 0.24, 0.22), u)
		ci.draw_circle(at + Vector2(sx, sy), sr, Color(smoke_c, 0.38 * h_cl * sin(u * PI)))

	# 3. Glowing ember bed & organically clustered roaring flames (crimson outer, tangerine mid, gold-ivory core)
	Art.oval(ci, at + Vector2(0, -14.0), Vector2(size * 0.62, 9.5 + h_cl * 4.5), Color("e64a12", 0.55 * h_cl * pulse))
	var tongues := 5 + int(h_cl * 6.0)
	for i in tongues:
		var u_x := (i + 0.5) / float(tongues) * 2.0 - 1.0
		var jitter_x := sin(i * 4.7 + 1.3) * 0.16
		var x := clampf(u_x * 0.88 + jitter_x, -0.92, 0.92)
		var depth_y := sin(i * 3.1 + 0.8) * 9.0
		var center_boost := 1.08 - absf(x) * 0.42
		var size_var := 0.78 + 0.44 * fposmod(sin(i * 6.3) * 4.1, 1.0)
		var fh := (20.0 + h_cl * 42.0) * center_boost * size_var * (0.76 + 0.24 * sin(t * 9.5 + i * 2.1))
		var fw := (8.5 + h_cl * 4.5) * center_boost * (0.85 + 0.30 * (i % 2))
		var p := at + Vector2(x * size * 0.64, -10.0 - (1.0 - absf(x)) * 12.0 + depth_y)
		var lean := sin(t * 6.0 + i * 1.7) * 4.6 + 2.8
		# Deep crimson-vermilion outer flame tongue with curved organic waist
		ci.draw_colored_polygon(PackedVector2Array([
			p + Vector2(-fw, 2.0),
			p + Vector2(-fw * 0.88 + lean * 0.2, -fh * 0.34),
			p + Vector2(-fw * 0.45 + lean * 0.55, -fh * 0.72),
			p + Vector2(lean, -fh),
			p + Vector2(fw * 0.52 + lean * 0.5, -fh * 0.66),
			p + Vector2(fw * 0.86 + lean * 0.2, -fh * 0.30),
			p + Vector2(fw, 2.0),
		]), Color("cc2e14", 0.88))
		# Vibrant tangerine mid-flame
		ci.draw_colored_polygon(PackedVector2Array([
			p + Vector2(-fw * 0.72, 1.0),
			p + Vector2(-fw * 0.50 + lean * 0.24, -fh * 0.40),
			p + Vector2(lean * 0.74, -fh * 0.78),
			p + Vector2(fw * 0.54 + lean * 0.28, -fh * 0.36),
			p + Vector2(fw * 0.72, 1.0),
		]), Color("f4721d", 0.92))
		# Luminous golden-ivory inner flame core
		ci.draw_colored_polygon(PackedVector2Array([
			p + Vector2(-fw * 0.42, 0.5),
			p + Vector2(lean * 0.42, -fh * 0.52),
			p + Vector2(fw * 0.42, 0.5),
		]), Color("ffe67d", 0.96))

	# 4. Spiraling glowing embers & sparks lifting above the flames
	var embers := 4 + int(h_cl * 6.0)
	for k in embers:
		var eu := fposmod(t * 0.95 + k * 0.29, 1.0)
		var ex := sin(k * 3.7 + eu * 5.2) * size * 0.55 + eu * 16.0
		var ey := -22.0 - eu * (52.0 + h_cl * 36.0)
		var ea := sin(eu * PI) * h_cl
		ci.draw_circle(at + Vector2(ex, ey), 2.2, Color("ff8c2e", 0.42 * ea))
		ci.draw_circle(at + Vector2(ex, ey), 1.1, Color("fff3b0", 0.95 * ea))

## A bucket of water arcing through the air onto a fire, bursting into spray & hissing steam.
static func splash(ci: CanvasItem, from: Vector2, to: Vector2, t: float) -> void:
	var u := fposmod(t, 1.0)
	var arc_h := 26.0
	var head_v := clampf(u * 1.56, 0.0, 1.0)

	# 1. Translucent arcing water ribbon & sparkling droplets in flight
	if head_v > 0.05 and head_v < 0.98:
		var pts := PackedVector2Array()
		for i in 7:
			var v := clampf(head_v - i * 0.048, 0.0, 1.0)
			if v <= 0.0: break
			pts.append(from.lerp(to, v) - Vector2(0, sin(v * PI) * arc_h))
		if pts.size() >= 2:
			ci.draw_polyline(pts, Color("5eb8e0", 0.45), 6.2, true)
			ci.draw_polyline(pts, Color("b4e6fa", 0.82), 3.0, true)
			ci.draw_polyline(pts.slice(0, mini(3, pts.size())), Color("eefaff", 0.94), 1.5, true)
		# Leading fan spray droplets
		for i in 5:
			var v := clampf(head_v - i * 0.055, 0.02, 0.99)
			var spread := Vector2(sin(i * 2.7 + u * 6.0) * 3.5, cos(i * 3.1) * 2.5) * (0.4 + v * 0.6)
			var dp := from.lerp(to, v) - Vector2(0, sin(v * PI) * arc_h) + spread
			var r := maxf(1.0, 3.0 - i * 0.42)
			ci.draw_circle(dp, r, Color("8fd6f2", 0.84))
			ci.draw_circle(dp + Vector2(-0.5, -0.5), r * 0.45, Color("f0fbff", 0.92))

	# 2. Impact water burst & rising white hissing steam wisps where the water hits the fire
	if u > 0.62:
		var imp := clampf((u - 0.62) / 0.38, 0.0, 1.0)
		var fade := 1.0 - imp
		# Scattering white-blue spray droplets at impact
		for k in 6:
			var ang := -PI * 0.1 - k * (PI * 0.8 / 5.0)
			var dist := (5.0 + imp * 16.0)
			var sp := to + Vector2.from_angle(ang) * Vector2(dist, dist * 0.72) + Vector2(0, imp * imp * 6.0)
			ci.draw_circle(sp, 2.2 * fade + 0.5, Color("b8ecff", 0.85 * fade))
		# Soft rising white steam puffs
		for k in 3:
			var st_p := to + Vector2((k - 1) * 7.5 + imp * 4.0, -4.0 - imp * (18.0 + k * 4.0))
			ci.draw_circle(st_p, 4.0 + imp * 6.5, Color(0.93, 0.97, 1.0, 0.42 * fade))
