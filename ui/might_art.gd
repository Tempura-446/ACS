class_name MightArt
## How the fourteen great powers look on the valley 大神通:
## `burst` is the moment itself, `clash` two powers colliding, `gather` an enemy master charging,
## `burning` / `turning` / `soldier` lasting effects on the field, and `scar` what stays on the ground.
## Everything is drawn in the slanted isometric space of the valley, with `u` from 0 to 1.

const LONG := {"giant": 1.4, "swords": 2.0, "beans": 1.0, "sleeve": 1.3, "stars": 1.5, "ice": 1.6, "skyfire": 1.8, "mountain": 1.8, "flowers": 2.6, "double": 1.2, "return": 2.6, "gold": 1.6, "road": 1.8, "sun": 2.8}
const BLADE := Color("eef6ff")
const GOLD := Color("ffd873")
const GOLD_HI := Color("fff5cc")
const INK := Color("1a1416")
const FLAT := Vector2(1.0, 0.5)

static func _r(i: int, k: int) -> float: return fposmod(sin(i * 127.1 + k * 311.7) * 43758.5453, 1.0)

static func _ring(ci: CanvasItem, at: Vector2, wide: float, col: Color, w := 3.0) -> void:
	if wide <= 0.5 or col.a <= 0.004: return
	var pts := PackedVector2Array()
	for i in 41: pts.append(at + Vector2.from_angle(i * TAU / 40.0) * FLAT * wide)
	ci.draw_polyline(pts, col, w, true)

## Rotating Daoist Bagua / Eight-Trigram celestial formation circle on the ground plane.
static func _mandala(ci: CanvasItem, at: Vector2, radius: float, rot: float, col: Color, w := 2.4, spokes := 8) -> void:
	if radius <= 2.0 or col.a <= 0.004: return
	_ring(ci, at, radius, col, w)
	_ring(ci, at, radius * 0.78, Color(col, col.a * 0.7), w * 0.65)
	var poly := PackedVector2Array()
	for i in spokes + 1:
		var a := rot + float(i) * TAU / float(spokes)
		var p := at + Vector2.from_angle(a) * FLAT * radius * 0.94
		poly.append(p)
		if i < spokes:
			var p_in := at + Vector2.from_angle(a) * FLAT * radius * 0.74
			var p_out := at + Vector2.from_angle(a) * FLAT * radius * 1.04
			ci.draw_line(p_in, p_out, Color(col, col.a * 0.75), w * 0.6, true)
	ci.draw_polyline(poly, Color(col, col.a * 0.65), w * 0.6, true)
	# Inner inscribed rotating square/star connecting alternating vertices
	if spokes >= 6:
		var inner := PackedVector2Array()
		var step := 2 if spokes % 2 == 0 else 3
		for i in spokes + 1:
			var a := rot + float((i * step) % spokes) * TAU / float(spokes)
			inner.append(at + Vector2.from_angle(a) * FLAT * radius * 0.76)
		ci.draw_polyline(inner, Color(col, col.a * 0.45), w * 0.55, true)

## Crisp 4-point celestial star flare.
static func _star(ci: CanvasItem, at: Vector2, r: float, col: Color, core_a := 1.0) -> void:
	if r <= 0.5 or col.a <= 0.004: return
	var n := r * 0.24
	ci.draw_colored_polygon(PackedVector2Array([
		at + Vector2(0, -r), at + Vector2(n, -n), at + Vector2(r, 0), at + Vector2(n, n),
		at + Vector2(0, r), at + Vector2(-n, n), at + Vector2(-r, 0), at + Vector2(-n, -n)
	]), col)
	ci.draw_circle(at, r * 0.34, Color(1, 0.98, 0.92, col.a * core_a))

## Sculpted beveled spirit sword pointing downward (for 万剑归宗 & lingering sword scars).
static func _sword(ci: CanvasItem, tip: Vector2, k: float, a: float, ink: Color, trail := false, rot := 0.0) -> void:
	var q := func(x: float, y: float) -> Vector2:
		var v := Vector2(x, y) * k
		if rot != 0.0: v = v.rotated(rot)
		return tip + v
	if ink.a > 0.01:
		ci.draw_colored_polygon(PackedVector2Array([q.call(0, 6), q.call(-7.5, -8), q.call(-6.8, -46), q.call(6.8, -46), q.call(7.5, -8)]), Color(ink, 0.28 * a))
	# Beveled double-edged Jian blade (sunlit silver-white left, cool steel-blue right, bright fuller ridge)
	ci.draw_colored_polygon(PackedVector2Array([q.call(0, 0), q.call(-3.8, -9), q.call(-3.4, -44), q.call(3.4, -44), q.call(3.8, -9)]), Color(BLADE, a))
	ci.draw_colored_polygon(PackedVector2Array([q.call(0, 0), q.call(0, -44), q.call(3.4, -44), q.call(3.8, -9)]), Color(0.56, 0.66, 0.82, a))
	ci.draw_line(q.call(0, -2), q.call(0, -43), Color(1, 1, 1, 0.85 * a), maxf(1.0, 1.3 * k), true)
	# Sculpted golden cloud-wing crossguard (云纹剑格)
	ci.draw_colored_polygon(PackedVector2Array([q.call(-10.5, -43), q.call(-7.5, -48.5), q.call(0, -46.5), q.call(7.5, -48.5), q.call(10.5, -43), q.call(0, -44.2)]), Color(GOLD, a))
	ci.draw_line(q.call(-9.5, -44.2), q.call(9.5, -44.2), Color(GOLD_HI, 0.8 * a), maxf(0.8, 1.1 * k), true)
	# Wrapped crimson hilt + gilded pommel + trailing silk tassel
	ci.draw_line(q.call(0, -47.5), q.call(0, -61), Color(0.46, 0.14, 0.12, a), 3.6 * k, true)
	ci.draw_circle(q.call(0, -62.5), 3.0 * k, Color(GOLD, a))
	ci.draw_circle(q.call(0, -62.5), 1.4 * k, Color(ink if ink.a > 0.01 else Color("7fd8b8"), a))
	if trail:
		ci.draw_polyline(PackedVector2Array([q.call(0, -63), q.call(-4.5, -72), q.call(2.0, -82)]), Color(0.86, 0.26, 0.22, 0.85 * a), 1.8 * k, true)

## Sculpted multifaceted glacial ice spire (寒冰剑柱).
static func _ice_spire(ci: CanvasItem, base: Vector2, h: float, w: float, a: float) -> void:
	if h <= 2.0 or a <= 0.01: return
	var tip := base + Vector2(0, -h)
	ci.draw_colored_polygon(PackedVector2Array([base + Vector2(-w, 0), base + Vector2(-w * 0.45, -h * 0.72), tip, base + Vector2(w * 0.15, 2.5)]), Color(0.82, 0.96, 1.0, 0.9 * a))
	ci.draw_colored_polygon(PackedVector2Array([tip, base + Vector2(w * 0.5, -h * 0.68), base + Vector2(w, 0.8), base + Vector2(w * 0.15, 2.5)]), Color(0.38, 0.66, 0.92, 0.9 * a))
	ci.draw_line(base + Vector2(-w * 0.35, -h * 0.68), tip, Color(1, 1, 1, 0.92 * a), 1.6, true)
	ci.draw_line(tip, base + Vector2(w * 0.12, 1.5), Color(0.92, 0.99, 1.0, 0.65 * a), 1.1, true)

## Layered 3-tone xianxia flame tongue (outer crimson -> mid tangerine -> white-gold core).
static func _flame_tongue(ci: CanvasItem, base: Vector2, h: float, w: float, sway: float, a: float) -> void:
	if h <= 2.0 or a <= 0.01: return
	var tip := base + Vector2(sway, -h)
	ci.draw_colored_polygon(PackedVector2Array([
		base + Vector2(-w, 0), base + Vector2(-w * 0.85 + sway * 0.3, -h * 0.45), tip,
		base + Vector2(w * 0.85 + sway * 0.3, -h * 0.45), base + Vector2(w, 0)
	]), Color(0.92, 0.24, 0.10, 0.82 * a))
	ci.draw_colored_polygon(PackedVector2Array([
		base + Vector2(-w * 0.62, 0), base + Vector2(-w * 0.45 + sway * 0.25, -h * 0.42), base + Vector2(sway * 0.85, -h * 0.78),
		base + Vector2(w * 0.45 + sway * 0.25, -h * 0.42), base + Vector2(w * 0.62, 0)
	]), Color(1.0, 0.62, 0.18, 0.9 * a))
	ci.draw_colored_polygon(PackedVector2Array([
		base + Vector2(-w * 0.3, 0), base + Vector2(sway * 0.55, -h * 0.5), base + Vector2(w * 0.3, 0)
	]), Color(1.0, 0.96, 0.74, 0.95 * a))

## Sculpted 5-petal peach blossom (桃花瓣).
static func _blossom(ci: CanvasItem, at: Vector2, r: float, rot: float, col: Color) -> void:
	for p in 5:
		var ang := rot + float(p) * TAU / 5.0
		var c := at + Vector2.from_angle(ang) * r * 0.65
		ci.draw_circle(c, r * 0.48, col)
	ci.draw_circle(at, r * 0.28, Color(GOLD_HI, col.a))

static func _glow(ci: CanvasItem, tex: Texture2D, at: Vector2, wide: Vector2, col: Color) -> void:
	if col.a <= 0.004: return
	ci.draw_texture_rect(tex, Rect2(at - wide / 2.0, wide), false, col)

static func burst(ci: CanvasItem, tex: Texture2D, k: String, at: Vector2, to: Vector2, u: float, foe: bool) -> void:
	var a := clampf(minf(u * 6.0, (1.0 - u) * 3.0), 0.0, 1.0)
	var ink := WarLight.ink(Might.LIST[k].el, foe)
	match k:
		"giant":
			# 法天象地 — Golden Dharma Sovereign Avatar surges skyward over an expanding seismic Bagua mandala!
			var rise := smoothstep(0.0, 0.38, u)
			var ground_r := 70.0 + 275.0 * sqrt(u)
			_glow(ci, tex, at, Vector2(460, 230) * (0.6 + 0.5 * rise), Color(ink, 0.50 * a))
			_mandala(ci, at, ground_r, u * 1.6, Color(GOLD if not foe else ink, 0.85 * a), 3.4, 8)
			# Radial ground cracks splitting outward under the titan's weight
			for i in 8:
				var dir := Vector2.from_angle(i * TAU / 8.0 + 0.22) * FLAT
				var len_c := (45.0 + 170.0 * rise) * (0.7 + 0.3 * _r(i, 1))
				var mid_c := at + dir * len_c * 0.52 + Vector2((_r(i, 2) - 0.5) * 18.0, (_r(i, 3) - 0.5) * 9.0)
				ci.draw_polyline(PackedVector2Array([at + dir * 24.0, mid_c, at + dir * len_c]), Color(0.24, 0.16, 0.10, 0.72 * a), 3.2, true)
				ci.draw_polyline(PackedVector2Array([at + dir * 24.0, mid_c, at + dir * len_c]), Color(GOLD_HI, 0.65 * a), 1.2, true)
			# Towering translucent Golden Dharma Sovereign silhouette (法相金身)
			var bh := 295.0 * rise
			var col_body := (GOLD if not foe else ink).lerp(Color("fff0ba"), 0.35)
			var col_rim := GOLD_HI if not foe else ink.lightened(0.45)
			_glow(ci, tex, at - Vector2(0, bh * 0.54), Vector2(260, 440), Color(ink, 0.54 * a))
			# Radiant behind-head celestial halo with 12 golden Dharma sun-rays
			var hc := at - Vector2(0, bh * 0.83)
			ci.draw_arc(hc, 58.0 * rise, 0, TAU, 40, Color(col_rim, 0.78 * a), 3.6, true)
			ci.draw_arc(hc, 44.0 * rise, 0, TAU, 32, Color(ink, 0.52 * a), 1.8, true)
			for r_i in 12:
				var ra := float(r_i) * TAU / 12.0 + u * 0.9
				ci.draw_line(hc + Vector2.from_angle(ra) * 44.0 * rise, hc + Vector2.from_angle(ra) * (72.0 if r_i % 2 == 0 else 60.0) * rise, Color(col_rim, 0.68 * a), 2.2 if r_i % 2 == 0 else 1.3, true)
			# Fluttering golden Feitian silk ribbon (飞天仙帛) arcing behind shoulders
			var rib := PackedVector2Array()
			for s in 17:
				var f := float(s) / 16.0 - 0.5
				var rx := f * 240.0 * rise
				var ry := -bh * 0.72 - cos(f * PI) * 58.0 * rise + sin(f * 10.0 - u * 8.0) * 8.0
				rib.append(at + Vector2(rx, ry))
			ci.draw_polyline(rib, Color(col_rim, 0.74 * a), 6.5, true)
			ci.draw_polyline(rib, Color(1, 0.98, 0.90, 0.55 * a), 2.2, true)
			# Broad celestial Daoist robes & draped wide sleeves
			var robe := PackedVector2Array([
				at + Vector2(-46 * rise, -8), at + Vector2(-78 * rise, -bh * 0.36), at + Vector2(-84 * rise, -bh * 0.62),
				at + Vector2(-56 * rise, -bh * 0.72), at + Vector2(-24 * rise, -bh * 0.74), at + Vector2(24 * rise, -bh * 0.74),
				at + Vector2(56 * rise, -bh * 0.72), at + Vector2(84 * rise, -bh * 0.62), at + Vector2(78 * rise, -bh * 0.36),
				at + Vector2(46 * rise, -8)
			])
			ci.draw_colored_polygon(robe, Color(col_body, 0.34 * a))
			ci.draw_polyline(robe, Color(col_rim, 0.78 * a), 2.4, true)
			# Chest luminous golden Daoist seal / lotus emblem + crossed lapels
			ci.draw_line(at + Vector2(-26 * rise, -bh * 0.73), at + Vector2(18 * rise, -bh * 0.44), Color(col_rim, 0.68 * a), 2.4, true)
			ci.draw_line(at + Vector2(26 * rise, -bh * 0.73), at + Vector2(-18 * rise, -bh * 0.44), Color(col_rim, 0.68 * a), 2.4, true)
			_star(ci, at - Vector2(0, bh * 0.56), 18.0 * rise, Color(col_rim, 0.85 * a))
			# Sculpted sovereign head + tall Daoist lotus crown (莲花冠)
			ci.draw_circle(hc, 21.0 * rise, Color(col_body, 0.56 * a))
			ci.draw_arc(hc, 21.0 * rise, 0, TAU, 28, Color(col_rim, 0.88 * a), 2.2, true)
			var crown := PackedVector2Array([
				hc + Vector2(-14 * rise, -16 * rise), hc + Vector2(-10 * rise, -36 * rise),
				hc + Vector2(0, -45 * rise), hc + Vector2(10 * rise, -36 * rise), hc + Vector2(14 * rise, -16 * rise)
			])
			ci.draw_colored_polygon(crown, Color(col_rim, 0.65 * a))
			ci.draw_polyline(crown, Color(1, 0.99, 0.92, 0.9 * a), 1.8, true)
			# Rising celestial shockwave rings
			for i in 3:
				var ru := fposmod(u * 1.4 + i / 3.0, 1.0)
				_ring(ci, at - Vector2(0, ru * 220.0), 65.0 + 180.0 * ru, Color(col_rim, (1.0 - ru) * 0.72 * a), 4.0 - ru * 2.0)

		"swords":
			# 万剑归宗 — Celestial sword mandala opens overhead, 56 beveled spirit blades gather, pause, and rain down!
			var sky_c := at - Vector2(0, 290)
			var array_a := clampf(minf(u * 5.0, (0.78 - u) * 3.5), 0.0, 1.0)
			if array_a > 0.01:
				_glow(ci, tex, sky_c, Vector2(620, 280), Color(ink, 0.45 * array_a))
				_mandala(ci, sky_c, 240.0 * smoothstep(0.0, 0.28, u), u * 2.4, Color(GOLD if not foe else ink, 0.85 * array_a), 3.0, 8)
				_mandala(ci, sky_c, 130.0 * smoothstep(0.0, 0.22, u), -u * 3.6, Color(BLADE, 0.75 * array_a), 2.0, 6)
			for i in 56:
				var ring_i := i % 3
				var ang := float(i) * 2.39996 + ring_i * 0.4
				var dist := (55.0 + _r(i, 1) * 275.0)
				var x := cos(ang) * dist
				var y := sin(ang) * dist * 0.48
				var up := smoothstep(0.0, 0.30, u)
				var down := clampf((u - 0.44 - _r(i, 3) * 0.22) / 0.16, 0.0, 1.0)
				if down >= 1.0:
					# Brief impact flash ring right when blade pierces earth
					var imp := clampf((u - (0.60 + _r(i, 3) * 0.22)) / 0.22, 0.0, 1.0)
					if imp > 0.0 and imp < 1.0:
						var gp := at + Vector2(x, y)
						_ring(ci, gp, 12.0 + 38.0 * imp, Color(GOLD_HI, (1.0 - imp) * 0.75), 2.2)
					continue
				var hover := sin(u * 18.0 + i) * 5.0 * (1.0 - down)
				var tip := at + Vector2(x, y - (265.0 + _r(i, 4) * 95.0) * up * (1.0 - down * down) + hover)
				if down > 0.0:
					# Razor-sharp falling sword-light streak
					ci.draw_colored_polygon(PackedVector2Array([tip + Vector2(-6.5, -36), tip + Vector2(0, -290), tip + Vector2(6.5, -36), tip]), Color(ink, 0.45 * a))
					ci.draw_line(tip, tip + Vector2(0, -220), Color(1, 1, 1, 0.65 * a), 2.0, true)
				_sword(ci, tip, 0.92 + 0.52 * _r(i, 5), a, ink, i % 4 == 0)
			var hit := clampf((u - 0.56) / 0.44, 0.0, 1.0)
			if hit > 0.0:
				_glow(ci, tex, at, Vector2(680, 340) * sqrt(hit), Color(ink, 0.42 * (1.0 - hit)))
				for i in 3:
					var h_u := clampf(hit * 1.4 - i * 0.18, 0.0, 1.0)
					_ring(ci, at, 360.0 * sqrt(h_u), Color(GOLD if not foe else ink, (1.0 - hit) * 0.85), 5.5 - i * 1.4)

		"beans":
			# 撒豆成兵 — Glowing golden-jade spirit beans arc out from hand and burst into emerald talisman smoke!
			var hand := at - Vector2(0, 46)
			_mandala(ci, at, 70.0 + 75.0 * sqrt(u), u * 3.0, Color(Color("7ee89c") if not foe else ink, 0.65 * a), 2.2, 6)
			for i in 12:
				var ang := float(i) * TAU / 12.0 + 0.25
				var target := at + Vector2.from_angle(ang) * FLAT * (75.0 + 55.0 * _r(i, 1))
				var land_u := clampf(u / 0.52, 0.0, 1.0)
				if land_u < 1.0:
					var bp := hand.lerp(target, land_u) - Vector2(0, sin(land_u * PI) * (58.0 + 26.0 * _r(i, 2)))
					var prev := hand.lerp(target, maxf(0.0, land_u - 0.14)) - Vector2(0, sin(maxf(0.0, land_u - 0.14) * PI) * (58.0 + 26.0 * _r(i, 2)))
					ci.draw_line(prev, bp, Color(GOLD, 0.72 * a), 3.0, true)
					Art.oval(ci, bp, Vector2(5.5, 4.0), Color("283e1c"))
					Art.oval(ci, bp, Vector2(4.2, 2.9), Color("d6ec86"))
					ci.draw_circle(bp + Vector2(-1.2, -0.8), 1.3, Color.WHITE)
				else:
					var poof := clampf((u - 0.52) / 0.48, 0.0, 1.0)
					var pa := (1.0 - poof) * a
					_ring(ci, target, 10.0 + 36.0 * poof, Color(GOLD, pa * 0.85), 2.4)
					for c_i in 5:
						var ca := float(c_i) * TAU / 5.0 + poof * 2.5
						var cp := target + Vector2(cos(ca) * 18.0 * poof, -14.0 - poof * 34.0 + sin(ca) * 8.0)
						ci.draw_circle(cp, (11.0 - 4.0 * poof) * (0.7 + 0.3 * _r(i + c_i, 3)), Color(0.76, 0.96, 0.82, 0.65 * pa))
					_star(ci, target - Vector2(0, 18.0 + poof * 22.0), 11.0 * (1.0 - poof * 0.6), Color(GOLD_HI, pa))

		"sleeve":
			# 袖里乾坤 — Colossal brocade immortal sleeve unfurls with gold cloud-scroll trim & cosmic starry vortex!
			var open := sin(minf(1.0, u * 2.2) * PI * 0.5) * (1.0 - smoothstep(0.62, 0.96, u))
			var from := at - Vector2(0, 62)
			var mouth := to - Vector2(0, 44)
			var way := (mouth - from).normalized()
			if way.length_squared() < 0.01: way = Vector2.RIGHT
			var side := way.orthogonal()
			var tip := from.lerp(mouth, open)
			var bow := Vector2(0, -68.0 * open)
			var one := PackedVector2Array()
			var two := PackedVector2Array()
			for i in 19:
				var t := i / 18.0
				var c := from.lerp(tip, t) + bow * sin(t * PI)
				var w := lerpf(12.0, 74.0, pow(t, 0.85)) * open + sin(t * 10.0 - u * 18.0) * 4.5 * t
				one.append(c + side * w)
				two.append(c - side * w)
			var cloth := one.duplicate()
			var back := two.duplicate()
			back.reverse()
			cloth.append_array(back)
			if open > 0.08:
				var sleeve_col := Color("1a2d54") if not foe else Color("3c1622")
				var fold_hi := Color("5e8ad4") if not foe else Color("c84a42")
				ci.draw_colored_polygon(cloth, Color(sleeve_col, 0.96 * a))
				for k_ in 6:
					var fold := PackedVector2Array()
					for i in 19: fold.append(one[i].lerp(two[i], (k_ + 0.5) / 6.0))
					ci.draw_polyline(fold, Color(fold_hi if k_ % 2 == 0 else Color("0a1226"), 0.58 * a), 2.4, true)
				# Double gilded brocade edge borders
				ci.draw_polyline(one, Color(GOLD, a), 3.6, true)
				ci.draw_polyline(two, Color(GOLD, a), 3.6, true)
				# Transform-independent cosmic starry galaxy vortex inside the gaping cuff mouth
				var cuff_ang := way.angle()
				var cuff_pt := func(lx: float, ly: float) -> Vector2:
					return tip + Vector2(lx * 0.42, ly).rotated(cuff_ang)
				var rim_out := PackedVector2Array()
				var rim_in := PackedVector2Array()
				for i in 32:
					var ca := float(i) * TAU / 32.0
					rim_out.append(cuff_pt.call(cos(ca) * 74.0 * open, sin(ca) * 74.0 * open))
					rim_in.append(cuff_pt.call(cos(ca) * 66.0 * open, sin(ca) * 66.0 * open))
				ci.draw_colored_polygon(rim_out, Color(GOLD, a))
				ci.draw_colored_polygon(rim_in, Color(0.03, 0.04, 0.14, a))
				_glow(ci, tex, tip, Vector2(150, 190) * open, Color(Color("5fa8ff") if not foe else Color("ff7854"), 0.55 * a))
				for arm in 3:
					var sp := PackedVector2Array()
					for s_i in 15:
						var f := float(s_i) / 14.0
						var sa := float(arm) * TAU / 3.0 + f * 4.0 + u * 9.0
						sp.append(cuff_pt.call(cos(sa) * 58.0 * open * f, sin(sa) * 58.0 * open * f))
					ci.draw_polyline(sp, Color(Color("78c8ff") if not foe else Color("ff9270"), 0.78 * a), 3.4, true)
				for i in 20:
					var sa := i * 2.4 + u * 10.0
					var sr := 56.0 * open * (0.16 + 0.84 * _r(i, 1))
					ci.draw_circle(cuff_pt.call(cos(sa) * sr, sin(sa) * sr), 1.6 + 1.5 * _r(i, 2), Color(1, 0.97, 0.90, 0.92 * a))
				# Converging suction wind-streaks pulling toward the cosmic cuff
				for i in 12:
					var wt := fposmod(u * 2.6 + _r(i, 4), 1.0)
					var w_ang := float(i) * TAU / 12.0 + u * 2.0
					var p0 := tip + Vector2.from_angle(w_ang) * Vector2(1.0, 0.65) * lerpf(155.0, 22.0, wt)
					var p1 := tip + Vector2.from_angle(w_ang) * Vector2(1.0, 0.65) * lerpf(155.0, 22.0, minf(1.0, wt + 0.24))
					ci.draw_line(p0, p1, Color(GOLD_HI, (1.0 - wt) * 0.82 * a), 2.5, true)

		"stars":
			# 斗转星移 — Rotating Big Dipper (北斗七星) & Twenty-Eight Mansions cosmic astrolabe!
			var sky_at := at - Vector2(0, 95)
			_glow(ci, tex, sky_at, Vector2(460, 270), Color(Color("223a7a") if not foe else ink, 0.52 * a))
			_glow(ci, tex, sky_at, Vector2(280, 180), Color(ink, 0.45 * a))
			_mandala(ci, at, 90.0 + 190.0 * smoothstep(0.0, 0.45, u), u * 2.2, Color(ink, 0.78 * a), 2.8, 8)
			_mandala(ci, sky_at, 155.0 * smoothstep(0.0, 0.35, u), -u * 3.0, Color(GOLD_HI, 0.78 * a), 2.2, 12)
			# Big Dipper 7-star ladle geometry rotating overhead
			var dipper := [Vector2(-115, -18), Vector2(-68, -28), Vector2(-24, -14), Vector2(18, -6), Vector2(28, 32), Vector2(82, 28), Vector2(92, -16)]
			var rot := u * 2.6
			var pts := PackedVector2Array()
			for i in dipper.size():
				var v: Vector2 = (dipper[i] as Vector2).rotated(rot)
				var p := sky_at + Vector2(v.x, v.y * 0.56) * (0.7 + 0.45 * smoothstep(0.0, 0.35, u))
				pts.append(p)
			ci.draw_polyline(pts, Color(BLADE, 0.85 * a), 2.4, true)
			ci.draw_line(pts[3], pts[6], Color(BLADE, 0.50 * a), 1.5, true)
			for p: Vector2 in pts:
				_star(ci, p, 14.0, Color(BLADE, a))
				_star(ci, p, 8.0, Color(GOLD_HI, a))
			for i in 3:
				var ru := fposmod(u + i / 3.0, 1.0)
				_ring(ci, at, 55.0 + 280.0 * ru, Color(BLADE, (1.0 - ru) * 0.65 * a), 3.2)

		"ice":
			# 冰封千里 — Six-fold hexagonal frost-flower mandala + 30 multifaceted glacial spires + snowflakes!
			var reach := smoothstep(0.0, 0.55, u)
			_glow(ci, tex, at, Vector2(1480, 740) * sqrt(u), Color(0.70, 0.92, 1.0, 0.55 * a))
			_mandala(ci, at, 480.0 * reach, u * 0.7, Color(0.84, 0.97, 1.0, 0.85 * a), 3.2, 6)
			# Six radiating frost-crystal fern branches across the valley
			for arm in 6:
				var dir := Vector2.from_angle(float(arm) * TAU / 6.0 + 0.2) * FLAT
				var end_p := at + dir * 450.0 * reach
				ci.draw_line(at, end_p, Color(0.90, 0.98, 1.0, 0.82 * a), 3.0, true)
				for b in 3:
					var bp := at + dir * (105.0 + b * 110.0) * reach
					for s: float in [-1.0, 1.0]:
						var bd := Vector2.from_angle(float(arm) * TAU / 6.0 + 0.2 + s * 0.65) * FLAT
						ci.draw_line(bp, bp + bd * 54.0 * reach, Color(0.82, 0.96, 1.0, 0.72 * a), 2.0, true)
			# 30 sculpted multifaceted ice spires bursting upward in rings
			for i in 30:
				var dist := 42.0 + float(i) * 15.5
				if u * 560.0 < dist: continue
				var grow := clampf((u * 560.0 - dist) / 70.0, 0.0, 1.0)
				var p := at + Vector2.from_angle(float(i) * 2.39996) * FLAT * dist
				var high := (34.0 + _r(i, 1) * 54.0) * grow
				_ice_spire(ci, p, high, 8.5 + _r(i, 2) * 5.0, a)
				if grow > 0.7: _star(ci, p + Vector2(0, -high), 6.5, Color(1, 1, 1, 0.85 * a))
			# Drifting diamond-dust ice crystals
			for i in 24:
				var dp := at + Vector2((_r(i, 4) - 0.5) * 860.0, (_r(i, 5) - 0.5) * 420.0 - 40.0 - u * 50.0)
				_star(ci, dp, 5.0 + 3.0 * _r(i, 6), Color(0.92, 0.99, 1.0, 0.75 * a))

		"skyfire":
			# 天火焚野 — Blazing crimson-gold celestial rift tears open, hurling a roaring solar meteor into a lotus firestorm!
			var sky_p := to - Vector2(-165, 460)
			var fall := clampf(u / 0.44, 0.0, 1.0)
			var rift_a := clampf(minf(u * 8.0, (0.65 - u) * 3.0), 0.0, 1.0)
			if rift_a > 0.01:
				_glow(ci, tex, sky_p, Vector2(280, 130), Color(1.0, 0.48, 0.16, 0.85 * rift_a))
				_mandala(ci, sky_p, 88.0, u * 4.0, Color(GOLD, 0.9 * rift_a), 2.8, 6)
			if fall < 1.0:
				var p := sky_p.lerp(to, fall * fall)
				var dir := (to - sky_p).normalized()
				_glow(ci, tex, p, Vector2(210, 210), Color(1.0, 0.52, 0.18, 0.82))
				for i in 12:
					var tp := p - dir * float(i) * 18.0 + Vector2(sin(u * 30.0 + i) * 6.0, cos(u * 26.0 + i) * 4.0)
					var col := Color("ff4818").lerp(GOLD_HI, clampf(1.0 - i / 8.0, 0.0, 1.0))
					ci.draw_circle(tp, maxf(4.0, 30.0 - i * 2.2), Color(col, 0.88 - i * 0.06))
				ci.draw_circle(p, 22.0, Color(GOLD_HI, 0.96))
				ci.draw_circle(p, 13.0, Color.WHITE)
				_mandala(ci, to, 120.0 * fall, -u * 5.0, Color(1.0, 0.35, 0.14, 0.72 * fall), 2.4, 8)
			else:
				var v := (u - 0.44) / 0.56
				var fa := 1.0 - v
				_glow(ci, tex, to - Vector2(0, 35.0), Vector2(780, 480) * sqrt(v), Color(1.0, 0.52, 0.16, 0.92 * fa))
				# Blazing impact shockwave dome + central white-hot fire pillar
				var dome_r := 175.0 * sqrt(v)
				ci.draw_arc(to, dome_r, PI, TAU, 36, Color(GOLD_HI, 0.78 * fa), 4.5, true)
				_glow(ci, tex, to - Vector2(0, 95.0 * sqrt(v)), Vector2(160, 320 * sqrt(v)), Color(1.0, 0.78, 0.30, 0.85 * fa))
				# Expanding firestorm lotus shockwave rings
				for i in 3:
					var rv := clampf(v * 1.35 - i * 0.15, 0.0, 1.0)
					_ring(ci, to, 340.0 * sqrt(rv), Color(GOLD if i == 0 else Color("ff541e"), fa * (0.95 - i * 0.2)), 6.5 - i * 1.6)
				# Towering multi-layered lotus fire tongues erupting across crater
				for i in 22:
					var ang := float(i) * TAU / 22.0
					var fp := to + Vector2.from_angle(ang) * FLAT * (25.0 + 230.0 * sqrt(v) * _r(i, 1))
					var fh := (68.0 + 135.0 * _r(i, 2)) * sin(minf(1.0, v * 1.3) * PI * 0.75) * fa
					_flame_tongue(ci, fp, fh, 13.0 + 9.0 * _r(i, 3), sin(v * 16.0 + i) * 10.0, fa)
				# Rising incandescent embers
				for i in 28:
					var ep := to + Vector2((_r(i, 4) - 0.5) * 420.0 * sqrt(v), (_r(i, 5) - 0.5) * 190.0 * sqrt(v) - v * (110.0 + 165.0 * _r(i, 6)))
					ci.draw_circle(ep, 2.4 + 2.2 * _r(i, 7), Color(GOLD_HI, fa))

		"mountain":
			# 移山 — Monumental jagged spirit peak lifts out of a golden earth-seal, coiled in Daoist Qi ribbons!
			var lift_u := smoothstep(0.0, 0.45, u)
			_glow(ci, tex, to - Vector2(0, 50.0 * lift_u), Vector2(520, 320), Color(Color("e6b858"), 0.48 * a))
			_mandala(ci, to, 210.0 * smoothstep(0.0, 0.35, u), u * 1.4, Color(GOLD, 0.88 * a), 3.2, 8)
			# Towering central levitating mountain crag (神山巨峰)
			var m_base := to - Vector2(0, 35.0 + 95.0 * lift_u)
			var mh := 175.0 * (0.75 + 0.25 * lift_u)
			var mw := 115.0 * (0.8 + 0.2 * lift_u)
			var crag := PackedVector2Array([
				m_base + Vector2(-mw, 12), m_base + Vector2(-mw * 0.72, -mh * 0.55), m_base + Vector2(-mw * 0.36, -mh * 0.42),
				m_base + Vector2(-mw * 0.08, -mh), m_base + Vector2(mw * 0.24, -mh * 0.62), m_base + Vector2(mw * 0.56, -mh * 0.74),
				m_base + Vector2(mw * 0.92, -mh * 0.16), m_base + Vector2(mw * 0.62, 26), m_base + Vector2(0, 42), m_base + Vector2(-mw * 0.58, 28)
			])
			ci.draw_colored_polygon(crag, Color(0.46, 0.43, 0.38, 0.92 * a))
			# Sunlit left ridge facets + warm golden rim
			ci.draw_colored_polygon(PackedVector2Array([
				m_base + Vector2(-mw, 12), m_base + Vector2(-mw * 0.72, -mh * 0.55), m_base + Vector2(-mw * 0.36, -mh * 0.42),
				m_base + Vector2(-mw * 0.08, -mh), m_base + Vector2(mw * 0.06, -mh * 0.18), m_base + Vector2(-mw * 0.45, 18)
			]), Color(0.76, 0.72, 0.64, 0.90 * a))
			ci.draw_colored_polygon(PackedVector2Array([
				m_base + Vector2(mw * 0.24, -mh * 0.62), m_base + Vector2(mw * 0.56, -mh * 0.74), m_base + Vector2(mw * 0.42, -mh * 0.22), m_base + Vector2(mw * 0.18, -mh * 0.28)
			]), Color(0.68, 0.64, 0.56, 0.85 * a))
			ci.draw_polyline(crag, Color(GOLD, 0.78 * a), 2.2, true)
			# Golden earth-lifting Qi ribbons coiling around the rising mountain
			for i in 4:
				var pts := PackedVector2Array()
				for s in 16:
					var f := float(s) / 15.0
					var ang := float(i) * TAU / 4.0 + f * 3.4 + u * 4.0
					pts.append(to + Vector2(cos(ang) * (165.0 - f * 52.0), sin(ang) * (82.0 - f * 26.0) - f * 220.0 * lift_u))
				ci.draw_polyline(pts, Color(GOLD_HI, 0.80 * a), 3.0, true)
			# Orbiting granite boulders & warm drifting cloud-dust puffs
			for i in 22:
				var lift := u * (65.0 + 145.0 * _r(i, 3))
				var p := to + Vector2((_r(i, 1) - 0.5) * 340.0, (_r(i, 2) - 0.5) * 165.0 - lift)
				var sz := (8.5 + 15.0 * _r(i, 4)) * (1.0 - 0.3 * u)
				if i % 3 == 0:
					ci.draw_circle(p, sz * 1.7, Color(0.86, 0.80, 0.68, 0.44 * a))
				else:
					Art.poly(ci, [p + Vector2(-sz, sz * 0.2), p + Vector2(-sz * 0.5, -sz * 0.85), p + Vector2(sz * 0.6, -sz * 0.7), p + Vector2(sz, sz * 0.25), p + Vector2(0, sz * 0.65)], Color(0.58, 0.54, 0.48, 0.92 * a), Color(0.24, 0.20, 0.16, 0.88 * a), 1.3)
					Art.poly(ci, [p + Vector2(-sz * 0.5, -sz * 0.85), p + Vector2(sz * 0.6, -sz * 0.7), p + Vector2(0, -sz * 0.1)], Color(0.84, 0.80, 0.72, 0.88 * a))

		"flowers":
			# 花开顷刻 — Expanding emerald-pink spring life wave blooms into lush 5-petal peach blossoms & leaves!
			var wave := smoothstep(0.0, 0.65, u)
			_glow(ci, tex, at, Vector2(1280, 640) * wave, Color(0.96, 0.76, 0.86, 0.36 * a))
			_ring(ci, at, 580.0 * wave, Color(Color("ffb0cb"), (1.0 - wave * 0.65) * 0.90 * a), 5.0)
			_ring(ci, at, 440.0 * wave, Color(Color("7ee89c"), (1.0 - wave * 0.55) * 0.80 * a), 3.4)
			# Swirling spring breeze ribbons
			for r_i in 4:
				var pts := PackedVector2Array()
				for s in 16:
					var f := float(s) / 15.0
					var ang := float(r_i) * TAU / 4.0 + f * 2.4 + u * 2.2
					pts.append(at + Vector2.from_angle(ang) * FLAT * (80.0 + 340.0 * f * wave) - Vector2(0, 20.0 + sin(f * PI) * 55.0))
				ci.draw_polyline(pts, Color(1.0, 0.86, 0.92, 0.62 * a), 2.8, true)
			# 108 lush 5-petal peach blossoms, emerald leaves & willow-gold pollen motes
			for i in 108:
				var p := at + Vector2((_r(i, 1) - 0.5) * 1080.0, (_r(i, 2) - 0.5) * 600.0 - 95.0 * (1.0 - u))
				p.x += sin(u * 6.5 + i) * 32.0
				p.y += cos(u * 4.2 + i * 0.7) * 14.0
				if i % 6 == 0:
					ci.draw_circle(p, 3.2, Color(GOLD_HI, 0.88 * a))
				elif i % 6 == 1:
					var ldir := Vector2.from_angle(u * 3.0 + i) * 7.5
					var lside := ldir.orthogonal() * 0.45
					ci.draw_colored_polygon(PackedVector2Array([p - ldir, p + lside, p + ldir, p - lside]), Color(0.42, 0.86, 0.54, 0.85 * a))
				else:
					var bcol := Color("ff9ebe") if i % 3 == 0 else (Color("ffc2d8") if i % 3 == 1 else Color("fff2e0"))
					_blossom(ci, p, 6.4 + 3.6 * _r(i, 3), u * 4.2 + i, Color(bcol, 0.94 * a))

		"double":
			# 身外化身 — Luminous Yin-Yang Taiji mirror splits twin graceful immortal mirages apart!
			var split := smoothstep(0.12, 0.78, u)
			_glow(ci, tex, at - Vector2(0, 38), Vector2(280, 240), Color(ink, 0.58 * a))
			_mandala(ci, at, 64.0 + 68.0 * split, u * 4.2, Color(Color("78e2ff"), 0.88 * a), 2.6, 8)
			# Subtle swirling Yin-Yang Taiji S-curve inside the mirror
			var tai_r := 46.0 + 44.0 * split
			var t_pts := PackedVector2Array()
			for s in 17:
				var f := float(s) / 16.0
				var ang := f * PI + u * 4.2
				var r_off := sin(f * PI) * tai_r * 0.45
				t_pts.append(at + Vector2(cos(ang) * tai_r * 0.85, sin(ang) * tai_r * 0.42) + Vector2(r_off * 0.3, 0))
			ci.draw_polyline(t_pts, Color(Color("d8fbff"), 0.72 * a), 2.2, true)
			# Twin separating graceful immortal silhouettes (flowing wide sleeves & Daoist topknot)
			for s: float in [-1.0, 1.0]:
				var sp := at + Vector2(s * 58.0 * split, -sin(split * PI) * 18.0)
				_ring(ci, sp, 16.0 + 30.0 * split, Color(Color("9ff0ff"), (1.0 - split * 0.5) * 0.82 * a), 2.2)
				# Flowing immortal robe with flared wide sleeves
				var fig := PackedVector2Array([
					sp + Vector2(-13, 0), sp + Vector2(-18, -22), sp + Vector2(-24, -36),
					sp + Vector2(-13, -48), sp + Vector2(-6, -53), sp + Vector2(6, -53),
					sp + Vector2(13, -48), sp + Vector2(24, -36), sp + Vector2(18, -22), sp + Vector2(13, 0)
				])
				ci.draw_colored_polygon(fig, Color(0.62, 0.94, 1.0, 0.54 * a))
				ci.draw_polyline(fig, Color(0.90, 0.99, 1.0, 0.82 * a), 1.6, true)
				# Head + Daoist hair-bun topknot + fluttering mirage sash
				ci.draw_circle(sp + Vector2(0, -61), 7.8, Color(0.86, 0.99, 1.0, 0.78 * a))
				ci.draw_circle(sp + Vector2(0, -70), 3.6, Color(0.92, 1.0, 1.0, 0.88 * a))
				ci.draw_polyline(PackedVector2Array([sp + Vector2(-8 * s, -44), sp + Vector2(-22 * s, -36), sp + Vector2(-30 * s, -22)]), Color(Color("b8f8ff"), 0.75 * a), 2.2, true)
				_star(ci, sp + Vector2(0, -34), 10.0 * (1.0 - split * 0.35), Color(Color("e8ffff"), a))

		"return":
			# 起死回生 — Radiant Celestial Jade Lotus Pillar descends from heaven, blooming a nine-petal lotus underfoot!
			var bloom := smoothstep(0.0, 0.42, u)
			_glow(ci, tex, at - Vector2(0, 180), Vector2(180, 620), Color(0.86, 1.0, 0.86, 0.78 * a))
			_glow(ci, tex, at - Vector2(0, 180), Vector2(72, 580), Color(GOLD_HI, 0.82 * a))
			# Blooming radiant multi-petal celestial lotus on the ground (九品青莲)
			_mandala(ci, at, 92.0 * bloom, u * 1.4, Color(GOLD, 0.82 * a), 2.4, 8)
			for p_i in 9:
				var ang := float(p_i) * TAU / 9.0 + u * 0.8
				var tip := at + Vector2.from_angle(ang) * FLAT * (74.0 * bloom)
				var side := Vector2.from_angle(ang + PI * 0.5) * FLAT * (18.0 * bloom)
				var pcol := Color("9cf0be").lerp(Color("fff6da"), 0.45 if p_i % 2 == 0 else 0.15)
				ci.draw_colored_polygon(PackedVector2Array([at, at + (tip - at) * 0.55 + side, tip, at + (tip - at) * 0.55 - side]), Color(pcol, 0.72 * a))
				ci.draw_polyline(PackedVector2Array([at, at + (tip - at) * 0.55 + side, tip, at + (tip - at) * 0.55 - side, at]), Color(GOLD_HI, 0.75 * a), 1.4, true)
			# Ascending golden halo ring rising up the celestial beam
			_ring(ci, at - Vector2(0, 260.0 * u), 48.0 + 28.0 * sin(u * PI), Color(GOLD_HI, 0.72 * a), 2.4)
			# Ascending golden-emerald soul wisps spiraling heavenward
			for i in 30:
				var wu := fposmod(u * 1.3 + _r(i, 2), 1.0)
				var ang := float(i) * 2.1 + u * 4.5
				var rad := (16.0 + 48.0 * _r(i, 3)) * (1.0 - wu * 0.4)
				var wp := at + Vector2(cos(ang) * rad, sin(ang) * rad * 0.5 - wu * 310.0)
				_star(ci, wp, 4.5 + 3.5 * _r(i, 4), Color(Color("a6ffb8") if i % 2 == 0 else GOLD_HI, (1.0 - wu) * a))

		"gold":
			# 点石成玉 — Alchemical Transmutation Seal erupts into 44 sparkling emerald-jade & gold Spirit Crystals!
			_glow(ci, tex, at - Vector2(0, 45), Vector2(360, 260), Color(GOLD, 0.52 * a))
			_mandala(ci, at, 145.0 * smoothstep(0.0, 0.35, u), u * 2.5, Color(GOLD, 0.88 * a), 2.8, 8)
			for i in 44:
				var arc := sin(clampf((u - _r(i, 2) * 0.25) / 0.75, 0.0, 1.0) * PI)
				if arc <= 0.01: continue
				var p := at + Vector2((_r(i, 1) - 0.5) * 260.0, (_r(i, 5) - 0.5) * 90.0 - arc * (65.0 + 125.0 * _r(i, 3)))
				var ccol := GOLD.lerp(Color("6ce8b8"), _r(i, 4))
				var sz := 6.8 + 5.0 * _r(i, 6)
				ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -sz), p + Vector2(sz * 0.72, -sz * 0.25), p + Vector2(sz * 0.55, sz * 0.75), p + Vector2(0, sz), p + Vector2(-sz * 0.55, sz * 0.75), p + Vector2(-sz * 0.72, -sz * 0.25)]), Color(ccol, a))
				ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -sz), p + Vector2(sz * 0.72, -sz * 0.25), p, p + Vector2(-sz * 0.72, -sz * 0.25)]), Color(1, 1, 0.94, 0.75 * a))
				if i % 4 == 0: _star(ci, p + Vector2(0, -sz * 0.5), 9.0 * arc, Color(GOLD_HI, a))

		"road":
			# 纵地金光 — Blazing Daoist Golden Light Highway streaks across the horizon with auspicious cloud wakes!
			var sweep := smoothstep(0.0, 0.72, u)
			_glow(ci, tex, at - Vector2(0, 90), Vector2(1400 * sweep, 220), Color(GOLD, 0.36 * a))
			for i in 7:
				var t := clampf(u * 1.55 - float(i) * 0.06, 0.0, 1.0)
				var pts := PackedVector2Array()
				for j in 28:
					var fj := float(j) / 27.0
					pts.append(at + Vector2(-920.0 + 1840.0 * t * fj, -55.0 - float(i) * 11.0 - sin(fj * t * PI) * 175.0))
				var col := GOLD_HI if i == 0 else GOLD.lerp(Color("ffae42"), float(i) / 6.0)
				ci.draw_polyline(pts, Color(col, a * (0.95 - float(i) * 0.11)), 6.5 - float(i) * 0.75, true)
			var lead_x := -920.0 + 1840.0 * clampf(u * 1.55, 0.0, 1.0)
			var lead_p := at + Vector2(lead_x, -55.0 - sin(clampf(u * 1.55, 0.0, 1.0) * PI) * 175.0)
			_star(ci, lead_p, 32.0 * a, Color(GOLD_HI, a))
			for i in 22:
				var sx := lead_x - _r(i, 1) * 460.0
				var sy := -55.0 - sin(clampf((sx + 920.0) / 1840.0, 0.0, 1.0) * PI) * 175.0 + (_r(i, 2) - 0.5) * 65.0
				_star(ci, at + Vector2(sx, sy), 5.0 + 5.0 * _r(i, 3), Color(GOLD_HI, 0.85 * a))

		"sun":
			# 回天返日 — Monumental Golden Sun Wheel & zodiac sundial arcs backward across the sky!
			var arc_a := PI * (0.12 + 0.76 * u)
			var p := at + Vector2(cos(arc_a) * 420.0, -sin(arc_a) * 375.0)
			_glow(ci, tex, at, Vector2(1900, 1100), Color(1.0, 0.84, 0.48, 0.36 * a))
			_glow(ci, tex, p, Vector2(680, 680), Color(1.0, 0.78, 0.36, 0.94 * a))
			# Grand reversing celestial sundial & zodiac octagon wheel (日晷倒转)
			ci.draw_arc(p, 138.0, 0, TAU, 56, Color(GOLD, 0.68 * a), 3.0, true)
			ci.draw_arc(p, 108.0, 0, TAU, 48, Color(GOLD_HI, 0.78 * a), 2.2, true)
			ci.draw_arc(p, 78.0, 0, TAU, 40, Color(GOLD, 0.60 * a), 1.6, true)
			var oct := PackedVector2Array()
			for o_i in 9:
				var oa := float(o_i) * TAU / 8.0 - u * 2.4
				oct.append(p + Vector2.from_angle(oa) * 124.0)
			ci.draw_polyline(oct, Color(GOLD_HI, 0.62 * a), 2.0, true)
			for r_i in 16:
				var ra := float(r_i) * TAU / 16.0 - u * 3.8
				var r_in := p + Vector2.from_angle(ra) * 56.0
				var r_out := p + Vector2.from_angle(ra) * (162.0 if r_i % 2 == 0 else 124.0)
				ci.draw_line(r_in, r_out, Color(GOLD_HI, 0.88 * a), 3.4 if r_i % 2 == 0 else 1.8, true)
			# Blazing Golden Sun Disc + sculpted Three-Legged Golden Crow (金乌) crest
			ci.draw_circle(p, 52.0, Color(1.0, 0.86, 0.46, a))
			ci.draw_circle(p, 42.0, Color(1.0, 0.97, 0.84, a))
			ci.draw_colored_polygon(PackedVector2Array([
				p + Vector2(-30, -6), p + Vector2(-18, -18), p + Vector2(-6, -8), p + Vector2(0, -18),
				p + Vector2(6, -8), p + Vector2(18, -18), p + Vector2(30, -6),
				p + Vector2(16, 4), p + Vector2(6, 16), p + Vector2(0, 8), p + Vector2(-6, 16), p + Vector2(-16, 4)
			]), Color(0.92, 0.42, 0.12, 0.56 * a))
			# Golden sundial arc tracing the sun's reversed path
			var trail := PackedVector2Array()
			for j in 24:
				var ja := PI * (0.12 + 0.76 * u * float(j) / 23.0)
				trail.append(at + Vector2(cos(ja) * 420.0, -sin(ja) * 375.0))
			if trail.size() > 1: ci.draw_polyline(trail, Color(GOLD_HI, 0.68 * a), 3.6, true)

## Two powers against each other: braided elemental beams colliding in a blinding shockwave knot!
static func clash(ci: CanvasItem, tex: Texture2D, a: Vector2, b: Vector2, one: String, two: String, u: float) -> void:
	var mid := a.lerp(b, 0.5 + 0.13 * sin(u * 24.0))
	var k := clampf(minf(u * 6.0, (1.0 - u) * 3.0), 0.0, 1.0)
	var c1 := WarLight.ink(one)
	var c2 := WarLight.ink(two, true)
	# Layered glowing beams + braided white-hot core
	for i in 3:
		ci.draw_line(a, mid, Color(c1, k * (0.35 + i * 0.25)), 20.0 - i * 6.5, true)
		ci.draw_line(b, mid, Color(c2, k * (0.35 + i * 0.25)), 20.0 - i * 6.5, true)
	ci.draw_line(a, mid, Color(1, 0.98, 0.92, k * 0.85), 3.2, true)
	ci.draw_line(b, mid, Color(1, 0.95, 0.92, k * 0.85), 3.2, true)
	# Crackling lightning arcs leaping off the clash knot
	for i in 8:
		var ang := float(i) * TAU / 8.0 + u * 14.0
		var p1 := mid + Vector2.from_angle(ang) * (35.0 + 30.0 * _r(i, int(u * 20.0)))
		var p2 := p1 + Vector2.from_angle(ang + (_r(i, 3) - 0.5) * 1.4) * 32.0
		ci.draw_polyline(PackedVector2Array([mid, p1, p2]), Color(GOLD_HI, k * 0.85), 2.0, true)
	_glow(ci, tex, mid, Vector2(260, 260) * (1.0 + 0.28 * sin(u * 40.0)), Color(1, 0.98, 0.88, k))
	_star(ci, mid, 36.0 * k * (1.0 + 0.2 * sin(u * 35.0)), Color(1, 1, 0.95, k))
	_ring(ci, mid, 45.0 + 260.0 * u, Color(GOLD_HI, (1.0 - u) * 0.9), 4.5)
	_ring(ci, mid, 30.0 + 180.0 * u, Color(c1.lerp(c2, 0.5), (1.0 - u) * 0.7), 2.8)

## Someone draws a great power together: rotating Bagua warning seal & inward-spiraling valley Qi!
static func gather(ci: CanvasItem, tex: Texture2D, at: Vector2, el: String, u: float, now: float) -> void:
	var ink := WarLight.ink(el, true)
	_glow(ci, tex, at - Vector2(0, 60), Vector2(145, 210) * (0.7 + u), Color(ink, 0.35 + 0.45 * u))
	# Rotating ominous formation mandala under the charging master
	_mandala(ci, at, 54.0 + 14.0 * u, now * (1.2 + u * 2.5), Color(ink, 0.48 + 0.38 * u), 2.4, 8)
	# Sweeping radial convergence streaks pulling valley Qi inward
	for i in 20:
		var t := fposmod(now * 1.05 + _r(i, 1), 1.0)
		var ang := float(i) * 2.39996 + now * 0.6
		var way := Vector2.from_angle(ang) * Vector2(1.0, 0.52)
		var p0 := at + way * 165.0 * (1.0 - t) - Vector2(0, 32.0)
		var p1 := at + way * 165.0 * (1.0 - minf(1.0, t + 0.14)) - Vector2(0, 32.0)
		ci.draw_line(p0, p1, Color(ink.lightened(0.35), t * (0.65 + 0.35 * u)), 2.6, true)
	# Crisp progress gauge ring showing exact charge remaining before unleashing
	var pts := PackedVector2Array()
	for i in 41:
		if float(i) / 40.0 <= u:
			pts.append(at + Vector2.from_angle(float(i) * TAU / 40.0 - PI * 0.5) * FLAT * 54.0)
	if pts.size() > 1:
		ci.draw_polyline(pts, Color(GOLD_HI, 0.92), 6.2, true)
		ci.draw_polyline(pts, ink.lightened(0.45), 3.4, true)

## Ongoing celestial skyfire burning on the battlefield.
static func burning(ci: CanvasItem, tex: Texture2D, at: Vector2, now: float) -> void:
	# Dark scorched ember bed underfoot so flames feel rooted in the valley earth
	Art.oval(ci, at, Vector2(126.0, 62.0), Color(0.08, 0.05, 0.04, 0.42))
	_glow(ci, tex, at, Vector2(360, 195), Color(1.0, 0.48, 0.18, 0.64))
	_ring(ci, at, 118.0, Color(1.0, 0.42, 0.14, 0.48), 2.8)
	for i in 24:
		var p := at + Vector2.from_angle(float(i) * 2.39996) * FLAT * (14.0 + float(i) * 5.2)
		var t := fposmod(now * (1.2 + _r(i, 1) * 0.6) + _r(i, 2), 1.0)
		var high := (24.0 + 26.0 * _r(i, 3)) * (1.0 - t * 0.35)
		_flame_tongue(ci, p, high, 6.2 + 3.0 * _r(i, 4), sin(now * 9.5 + i) * 5.0, 0.88 * (1.0 - t * 0.45))
	for i in 12:
		var et := fposmod(now * 0.95 + _r(i, 5), 1.0)
		var ep := at + Vector2((_r(i, 6) - 0.5) * 195.0 + sin(now * 5.0 + i) * 10.0, (_r(i, 7) - 0.5) * 90.0 - et * 85.0)
		ci.draw_circle(ep, 2.2 * (1.0 - et * 0.5), Color(GOLD_HI, (1.0 - et) * 0.9))

## Rotating Big Dipper reflection shield (斗转星移) protecting a fighter.
static func turning(ci: CanvasItem, at: Vector2, col: Color, now: float) -> void:
	_ring(ci, at, 36.0, Color(col, 0.42), 1.8)
	var pts := PackedVector2Array()
	for i in 7:
		var p := at + Vector2.from_angle(float(i) * TAU / 7.0 + now * 1.8) * FLAT * 36.0
		pts.append(p)
	for i in 7:
		var p := pts[i]
		ci.draw_line(p, pts[(i + 1) % 7], Color(col, 0.52), 1.5, true)
		_star(ci, p, 5.6, Color(col.lightened(0.28), 0.94))

## Bean Soldier (撒豆成兵): lively jade-bean armored spirit warrior with woven war-helm, buckler & red-tasseled spear!
static func soldier(ci: CanvasItem, at: Vector2, face: float, now: float, i: int) -> void:
	var hop := absf(sin(now * 9.0 + i)) * 3.8
	var p := at - Vector2(0, hop)
	var f := 1.0 if face >= 0.0 else -1.0
	var jab := maxf(0.0, sin(now * 9.0 + i)) * 8.5
	Art.oval(ci, at, Vector2(13.0, 5.4), Color(0, 0, 0, 0.28))
	# Fluttering red battle ribbon trailing behind shoulders
	var rib_pts := PackedVector2Array([p + Vector2(-4 * f, -22), p + Vector2(-12 * f, -18 + sin(now * 12 + i) * 2.5), p + Vector2(-18 * f, -13)])
	ci.draw_polyline(rib_pts, Color("1f2818"), 3.2, true)
	ci.draw_polyline(rib_pts, Color("c83a2c"), 1.9, true)
	# Hopping cloth-wrapped boots
	var stride := sin(now * 9.0 + i) * 3.0
	for s: float in [-1.0, 1.0]:
		Art.oval(ci, p + Vector2(s * 4.5 + s * stride * 0.4, -1.2), Vector2(3.2, 2.2), Color("28341c"))
	# Jade-green lamellar armor tunic with sunlit left edge & gilded waist sash
	Art.poly(ci, [p + Vector2(-9.5, -2.0), p + Vector2(-7.5, -22.5), p + Vector2(7.5, -22.5), p + Vector2(9.5, -2.0), p + Vector2(0, 0.5)], Color("6ca242"), Color("1f3016"), 1.4)
	Art.poly(ci, [p + Vector2(-7.2, -21.5), p + Vector2(-2.0, -21.5), p + Vector2(-2.6, -2.5), p + Vector2(-8.2, -2.8)], Color("98c860"))
	for yy: float in [-17.0, -13.0]: ci.draw_line(p + Vector2(-6.5, yy), p + Vector2(6.5, yy), Color("3c5c26"), 1.0, true)
	Art.poly(ci, [p + Vector2(-9.2, -10.8), p + Vector2(9.2, -10.8), p + Vector2(8.8, -6.2), p + Vector2(-8.8, -6.2)], Color("dfb654"), Color("2a2012"), 1.0)
	ci.draw_circle(p + Vector2(0, -8.5), 2.1, Color("b83426"))
	# Round bean-spirit head with sunlit jade skin & determined slanted warrior eyes
	Art.oval(ci, p + Vector2(0, -28.0), Vector2(7.8, 8.2), Color("1f3016"))
	Art.oval(ci, p + Vector2(0, -28.0), Vector2(6.5, 6.9), Color("cae08a"))
	Art.oval(ci, p + Vector2(-2.0, -29.2), Vector2(2.6, 3.0), Color("e2f2ae"))
	# Fierce slanted warrior brow + glowing amber glints (no bug-eyed dots)
	ci.draw_line(p + Vector2(0.0 * f, -29.4), p + Vector2(5.4 * f, -28.0), Color("1f1812"), 1.6, true)
	ci.draw_line(p + Vector2(0.8 * f, -26.8), p + Vector2(2.4 * f, -26.8), Color("1f1812"), 1.5, true)
	ci.draw_line(p + Vector2(3.6 * f, -26.8), p + Vector2(5.2 * f, -26.8), Color("1f1812"), 1.5, true)
	ci.draw_circle(p + Vector2(1.6 * f, -26.8), 0.75, Color("ffd458"))
	ci.draw_circle(p + Vector2(4.4 * f, -26.8), 0.75, Color("ffd458"))
	# Woven conical bronze-bamboo war helm (战笠) with gold finial
	Art.poly(ci, [p + Vector2(-11.5, -31.5), p + Vector2(0, -43.5), p + Vector2(11.5, -31.5), p + Vector2(0, -33.2)], Color("8c5c30"), Color("24180e"), 1.3)
	Art.poly(ci, [p + Vector2(-10.5, -31.8), p + Vector2(0, -43.0), p + Vector2(0, -33.2)], Color("b68248"))
	ci.draw_circle(p + Vector2(0, -44.2), 2.2, GOLD)
	# Gleaming red-tasseled bronze spear (红缨枪) jabbing forward with dark outline!
	var s0 := p + Vector2(-6.5 * f, -12.5)
	var s1 := p + Vector2((22.0 + jab) * f, -18.5)
	ci.draw_line(s0, s1, Color("1e140c"), 4.2, true)
	ci.draw_line(s0, s1, Color("6e4826"), 2.4, true)
	ci.draw_colored_polygon(PackedVector2Array([s1 - Vector2(2.5 * f, 0), s1 + Vector2(-7.5 * f, 5.5), s1 + Vector2(-1.5 * f, 6.2)]), Color("d43628"))
	Art.poly(ci, [s1 + Vector2(0, -4.0), s1 + Vector2(13.0 * f, -1.2), s1 + Vector2(0, 3.0)], BLADE, Color("1f2a38"), 1.1)
	ci.draw_line(s1 + Vector2(0.5 * f, -0.5), s1 + Vector2(11.8 * f, -1.2), Color.WHITE, 1.0, true)
	# Wooden jade-rimmed buckler shield held neatly at near flank
	var sh := p + Vector2(-7.2 * f, -14.8)
	Art.oval(ci, sh, Vector2(4.2, 5.8), Color("241c12"))
	Art.oval(ci, sh, Vector2(3.2, 4.7), Color("946636"))
	ci.draw_circle(sh, 1.4, GOLD)

## What a great power left behind on the valley floor (`fade` goes 1 -> 0.15 over 7 days).
static func scar(ci: CanvasItem, k: String, at: Vector2, fade: float) -> void:
	match k:
		"swords":
			# Cracked earth crater with a tilted gleaming spirit sword embedded hilt-high (zero draw_set_transform)!
			Art.oval(ci, at, Vector2(14.5, 6.8), Color(0.14, 0.11, 0.08, 0.54 * fade))
			for i in 5:
				var d := Vector2.from_angle(float(i) * TAU / 5.0 + 0.3) * FLAT * 17.0
				ci.draw_line(at, at + d, Color(0.18, 0.14, 0.10, 0.68 * fade), 1.4, true)
			_sword(ci, at + Vector2(0, 7.0), 0.85, fade, Color(BLADE, 0.0), true, 0.18)
			Art.oval(ci, at + Vector2(0, 2.5), Vector2(7.5, 3.6), Color(0.24, 0.19, 0.14, fade))
		"ice":
			# Jagged crystalline frost sheet with irregular faceted ice plates, hoarfrost veins & ice shards
			for layer in 2:
				var poly := PackedVector2Array()
				var rad := 155.0 if layer == 0 else 96.0
				for i in 18:
					var ang := float(i) * TAU / 18.0 + float(layer) * 0.2
					var rr := rad * (0.72 + 0.38 * _r(i + layer * 20, 1))
					poly.append(at + Vector2.from_angle(ang) * FLAT * rr)
				ci.draw_colored_polygon(poly, Color(0.78, 0.94, 1.0, (0.24 if layer == 0 else 0.34) * fade))
				ci.draw_polyline(poly, Color(0.92, 0.99, 1.0, 0.42 * fade), 1.4, true)
			for i in 6:
				var d := Vector2.from_angle(float(i) * TAU / 6.0 + 0.25) * FLAT * 145.0
				ci.draw_line(at, at + d, Color(0.94, 0.99, 1.0, 0.56 * fade), 1.6, true)
				var mid_p := at + d * 0.55
				for s: float in [-1.0, 1.0]:
					var bd := Vector2.from_angle(float(i) * TAU / 6.0 + 0.25 + s * 0.65) * FLAT * 34.0
					ci.draw_line(mid_p, mid_p + bd, Color(0.90, 0.98, 1.0, 0.44 * fade), 1.2, true)
			for i in 9:
				var sp := at + Vector2.from_angle(float(i) * 2.4 + 0.5) * FLAT * (22.0 + float(i) * 14.0)
				_ice_spire(ci, sp, 11.0 + 14.0 * _r(i, 2), 4.0, 0.80 * fade)
		"fire":
			# Irregular jagged scorched volcanic crater with glowing molten lava fissures & warm embers
			for layer in 2:
				var poly := PackedVector2Array()
				var rad := 135.0 if layer == 0 else 84.0
				for i in 18:
					var ang := float(i) * TAU / 18.0 + float(layer) * 0.3
					var rr := rad * (0.70 + 0.42 * _r(i + layer * 30, 2))
					poly.append(at + Vector2.from_angle(ang) * FLAT * rr)
				ci.draw_colored_polygon(poly, Color(0.08, 0.06, 0.05, (0.34 if layer == 0 else 0.44) * fade))
			for i in 7:
				var d := Vector2.from_angle(float(i) * TAU / 7.0 + 0.2) * FLAT * (60.0 + 55.0 * _r(i, 2))
				var m := at + d * 0.5 + Vector2((_r(i, 3) - 0.5) * 16.0, (_r(i, 4) - 0.5) * 8.0)
				ci.draw_polyline(PackedVector2Array([at, m, at + d]), Color(1.0, 0.36, 0.10, 0.62 * fade), 3.4, true)
				ci.draw_polyline(PackedVector2Array([at, m, at + d]), Color(1.0, 0.78, 0.30, 0.78 * fade), 1.3, true)
			for i in 14:
				var ep := at + Vector2.from_angle(float(i) * 1.7) * FLAT * (14.0 + float(i) * 8.5)
				ci.draw_circle(ep, 2.2, Color(1.0, 0.66, 0.24, 0.88 * fade))
		"rock":
			# Layered faceted granite rubble left behind by Move a Mountain (移山)
			for i in 14:
				var p := at + Vector2.from_angle(float(i) * 2.39996) * FLAT * float(i) * 11.5
				var s := 0.75 + 0.65 * _r(i, 1)
				Art.oval(ci, p + Vector2(1.5, 1.5), Vector2(8.0, 4.0) * s, Color(0, 0, 0, 0.24 * fade))
				Art.poly(ci, [p + Vector2(-7, 1) * s, p + Vector2(-4, -6.5) * s, p + Vector2(4, -5.5) * s, p + Vector2(7.5, 1.5) * s, p + Vector2(0, 3) * s], Color(0.56, 0.53, 0.47, fade), Color(0.22, 0.19, 0.16, fade), 1.1)
				Art.poly(ci, [p + Vector2(-4, -6.5) * s, p + Vector2(4, -5.5) * s, p + Vector2(0.5, -1) * s, p + Vector2(-5.5, -1.5) * s], Color(0.76, 0.73, 0.66, fade))
