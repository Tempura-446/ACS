class_name StatureArt
## The five forms of a sect 宗门五境: Qinglü Shan-Shui mountain vistas from the foot of the hill,
## embroidered main-way pennants, circling immortal cranes, sea of clouds, and levitating spirit islands.
## A picture `stature/N.png` (396 by 150) takes the place of `scene`.

const SCENE := Vector2i(396, 150)
const INK := Color("1d1310")
const FAR := Color("5d7f86")
const NEAR := Color("35564f")
const ROOF: Array[Color] = [Color("a98a55"), Color("56707c"), Color("3f7d8c"), Color("2f8f8a"), Color("e0b04a")]
const CLOTH: Array[Color] = [Color("b33a2a"), Color("b33a2a"), Color("2f7f86"), Color("d49a34"), Color("7a4aa0")]

const SKY_TOP: Array[Color] = [Color("8aa6a6"), Color("7ba6ae"), Color("5f98a6"), Color("4a889e"), Color("3e7a98")]
const SKY_BOT: Array[Color] = [Color("dfd4b4"), Color("e4d5aa"), Color("ebd9a4"), Color("f2dd9d"), Color("f8e3a2")]
const GOLD := Color("e6bf64")
const JADE := Color("76d4c4")

## The mountain as one sees it from its foot, in form `n` (1 to 5).
static func scene(ci: CanvasItem, size: Vector2, n: int) -> void:
	if size.x <= 6.0 or size.y <= 6.0: return
	var form := clampi(n, 1, 5)
	var painted := Pictures.find("stature/%d" % form, SCENE)
	if painted:
		ci.draw_texture_rect(painted, Rect2(Vector2.ZERO, size), false)
		return
	var w := size.x
	var h := size.y
	# 1. Smooth atmospheric Qinglü Shan-Shui sky wash.
	var sky_a: Color = SKY_TOP[form - 1]
	var sky_b: Color = SKY_BOT[form - 1]
	const BANDS := 20
	for i in BANDS:
		var u := float(i) / float(BANDS - 1)
		ci.draw_rect(Rect2(0.0, h * float(i) / float(BANDS), w, h / float(BANDS) + 1.0), sky_a.lerp(sky_b, pow(u, 0.85)))
	# 2. Luminous morning sun / immortal orb with layered atmospheric glow (clamped cleanly inside size).
	var sun := Vector2(w * 0.82, h * (0.27 - 0.01 * float(form - 1)))
	var max_sun_r := minf(sun.y - 2.0, w - sun.x - 2.0)
	ci.draw_circle(sun, minf(h * 0.25, max_sun_r), Color(1.0, 0.92, 0.72, 0.14 + 0.03 * float(form)))
	ci.draw_circle(sun, minf(h * 0.16, max_sun_r * 0.72), Color(1.0, 0.95, 0.80, 0.24 + 0.03 * float(form)))
	ci.draw_circle(sun, minf(h * 0.095, max_sun_r * 0.45), Color(1.0, 0.97, 0.86, 0.92))
	# Form 5 celestial dawn rays radiating gently from behind the sacred summit (clamped inside top margin).
	var top := Vector2(w * 0.46, h * (0.14 + 0.028 * float(form)))
	if form == 5:
		ci.draw_circle(top + Vector2(0, 8.0), minf(h * 0.30, top.y + 4.0), Color(1.0, 0.92, 0.62, 0.16))
		for i in 9:
			var ang := -PI * (0.10 + 0.10 * float(i))
			var dir := Vector2.from_angle(ang)
			var perp := Vector2(-dir.y, dir.x)
			var p0 := top + Vector2(0, -2.0)
			var max_len := (p0.y - 3.0) / maxf(0.15, -dir.y)
			var ray_len := minf(h * (0.38 + 0.06 * float(i % 2)), max_len)
			var p1 := p0 + dir * ray_len
			ci.draw_colored_polygon(PackedVector2Array([p0 - perp * 1.1, p0 + perp * 1.1, p1 + perp * 5.2, p1 - perp * 5.2]), Color(1.0, 0.93, 0.65, 0.13))
	# 3. Three layered distant Qinglü mountain ranges with valley mist bands between them.
	for k in 3:
		var far_pts := PackedVector2Array([Vector2(0.0, h)])
		for i in 33:
			var ux := float(i) / 32.0
			var ridge := h * (0.47 + 0.11 * float(k))
			var wave := h * (0.16 - 0.035 * float(k)) * (0.55 * absf(sin(ux * PI * (2.6 + 0.7 * float(k)) + float(k) * 1.9)) + 0.45 * absf(cos(ux * PI * (4.1 - 0.5 * float(k)) + float(k))))
			far_pts.append(Vector2(w * ux, ridge - wave))
		far_pts.append(Vector2(w, h))
		var r_col := FAR.lightened(0.28 - 0.11 * float(k)) if k < 2 else FAR.darkened(0.08)
		ci.draw_colored_polygon(far_pts, Color(r_col, 0.78 + 0.06 * float(k)))
		ci.draw_rect(Rect2(0.0, h * (0.54 + 0.10 * float(k)), w, h * 0.12), Color(sky_b.lightened(0.22), 0.24 - 0.04 * float(k)))
	# 4. The sacred main mountain massif with sunlit left slope & shaded eastern crag!
	var side := func(u: float, left: bool) -> Vector2:
		return Vector2(lerpf(top.x, w * (0.04 if left else 0.92), pow(u, 0.82)), lerpf(top.y, h, u))
	var left_edge: Array[Vector2] = []
	var right_edge: Array[Vector2] = []
	for i in 15:
		var u := float(i) / 14.0
		left_edge.append(side.call(u, true) + Vector2(0.0, 2.8 * sin(float(i) * 2.1)))
		right_edge.append(side.call(u, false) + Vector2(0.0, 2.6 * cos(float(i) * 1.8)))
	var hill := PackedVector2Array()
	for i in range(14, -1, -1): hill.append(left_edge[i])
	for i in range(1, 15): hill.append(right_edge[i])
	ci.draw_colored_polygon(hill, NEAR)
	var lit_face := PackedVector2Array()
	for i in range(14, -1, -1): lit_face.append(left_edge[i])
	for i in range(1, 15):
		var u := float(i) / 14.0
		var spine := top.lerp(Vector2(top.x + w * 0.05, h), u) + Vector2(sin(u * 6.0) * 5.0, 0.0)
		lit_face.append(spine)
	ci.draw_colored_polygon(lit_face, NEAR.lightened(0.14))
	for s_i in 5:
		var u0 := 0.16 + float(s_i) * 0.14
		var p_top := top.lerp(right_edge[14], u0) + Vector2(-8.0, 0.0)
		var p_bot := p_top + Vector2(18.0 + float(s_i) * 3.0, 24.0)
		ci.draw_line(p_top, p_bot, NEAR.darkened(0.28), 1.4, true)
	ci.draw_polyline(hill, INK, 1.5, true)
	# Cascading white mountain waterfall thread on Forms 3-5 (tucked cleanly inside the eastern slope).
	if form >= 3:
		var wf_x := top.x + w * 0.095
		var wf_top := Vector2(wf_x, h * 0.46)
		var wf_bot := Vector2(wf_x + 7.0, h * 0.94)
		var wf_mid := wf_top.lerp(wf_bot, 0.5) + Vector2(3.5, 0.0)
		ci.draw_polyline(PackedVector2Array([wf_top, wf_mid, wf_bot]), Color(0.84, 0.95, 0.96, 0.52), 4.2, true)
		ci.draw_polyline(PackedVector2Array([wf_top, wf_mid, wf_bot]), Color(0.98, 1.0, 0.99, 0.82), 1.6, true)
	for i in 42:
		var u := 0.30 + fposmod(float(i) * 0.381, 0.67)
		var p: Vector2 = (side.call(u, true) as Vector2).lerp(side.call(u, false), fposmod(float(i) * 0.618, 1.0))
		var r_fol := 3.2 + float(i % 3) * 1.1
		var f_col := NEAR.lightened(0.16 + 0.05 * float(i % 3)) if p.x < top.x + 8.0 else NEAR.darkened(0.06 + 0.04 * float(i % 2))
		ci.draw_circle(p, r_fol, f_col)
		if form >= 3 and i % 9 == 0:
			ci.draw_circle(p + Vector2(-0.8, -0.8), r_fol * 0.72, Color("e6a6b8" if i % 18 == 0 else "d89b52", 0.85))
	# 5. Winding stone stairway (登山石阶) climbing up from the Mountain Gate.
	if form >= 2:
		var way := PackedVector2Array()
		var way_top_y := h * (0.64 - 0.085 * float(form))
		for i in 19:
			var frac := float(i) / 18.0
			var wx := top.x + sin(frac * PI * 2.4) * (15.0 * (1.0 - frac * 0.45))
			way.append(Vector2(wx, lerpf(h * 0.98, way_top_y, frac)))
		ci.draw_polyline(way, INK, 5.2, true)
		ci.draw_polyline(way, Color("d8cba8"), 3.0, true)
		ci.draw_polyline(way, Color("efe6cc"), 1.0, true)
	# 6. Tiered sect architecture drawn back-to-front (top summit row first -> foreground base row last),
	# with horizontal span computed at each row's exact mountain-slope elevation so huts never overhang air!
	var row_counts: Array[int] = [1, 2, 3, 4, 5]
	var base_counts: Array[int] = [3, 4, 5, 7, 7]
	var rows: int = row_counts[form - 1]
	var roof_col: Color = ROOF[form - 1]
	for r in range(rows - 1, -1, -1):
		var u := 0.86 - float(r) * (0.15 if form < 5 else 0.132)
		var row_y := h * u + 6.0
		var u_slope := clampf((row_y - top.y) / maxf(1.0, h - top.y), 0.10, 1.0)
		var many := maxi(1, base_counts[form - 1] - r)
		var lx: float = (side.call(u_slope, true) as Vector2).x + 15.0
		var rx: float = (side.call(u_slope, false) as Vector2).x - 15.0
		if rx < lx:
			var mid_x := (lx + rx) * 0.5
			lx = mid_x
			rx = mid_x
		for i in many:
			var frac := (float(i) + 0.5) / float(many)
			var bx := lerpf(lx, rx, frac) + (7.0 if form == 1 and i % 2 == 1 else 0.0)
			var is_crown := r == rows - 1 and (many == 1 or i == floori(many * 0.5))
			var hk := (0.60 + 0.06 * float(form)) if not is_crown else (0.86 + 0.08 * float(form))
			var floors := 1
			if is_crown and form >= 3: floors = 2 if form < 5 else 3
			elif form >= 4 and i % 3 == 1: floors = 2
			var rc := roof_col if (i % 2 == 0 or is_crown) else roof_col.darkened(0.10)
			if form == 5 and is_crown: rc = GOLD
			hut(ci, Vector2(bx, row_y), hk, rc, floors)
	# 7. Ceremonial Mountain Gate (山门) at the foot of the stairway (Form 2+).
	if form >= 2:
		_scene_gate(ci, Vector2(top.x, h * 0.96), form, roof_col)
	# 8. Sea of auspicious clouds & wheeling immortal cranes (kept cleanly inside horizontal margins).
	if form == 3:
		for i in 5:
			var cr := 17.0
			var cx := lerpf(cr * 1.5, w - cr * 1.5, float(i) / 4.0)
			cloud(ci, Vector2(cx, h * 0.91 + 2.5 * sin(float(i) * 2.1)), cr, 0.34)
	if form >= 4:
		for i in 9:
			var cr := 19.0 + 4.0 * float(i % 3)
			var cx := lerpf(cr * 1.45, w - cr * 1.45, float(i) / 8.0)
			cloud(ci, Vector2(cx, h * 0.89 + 4.0 * sin(float(i) * 2.0)), cr, 0.72 if form == 5 else 0.58)
		for i in (3 if form == 4 else 5):
			crane(ci, Vector2(w * (0.17 + 0.085 * float(i)), h * (0.20 + 0.07 * float(i % 2))), 4.8 + float(i % 2) * 0.8)
	# 9. Floating Immortal Spirit Islands & drifting golden Qi motes (Form 5).
	if form == 5:
		rock(ci, Vector2(w * 0.16, h * 0.42), 0.36)
		rock(ci, Vector2(w * 0.75, h * 0.49), 0.29)
		for i in 14:
			var mx := w * (0.12 + fposmod(float(i) * 0.273, 0.76))
			var my := h * (0.10 + fposmod(float(i) * 0.419, 0.52))
			ci.draw_circle(Vector2(mx, my), 1.3, Color(1.0, 0.94, 0.70, 0.65))
	# 10. Crisp antique scroll hairline border framing the vista cleanly.
	ci.draw_rect(Rect2(Vector2.ZERO, size), Color("2b1e16"), false, 2.0)
	ci.draw_rect(Rect2(Vector2(2.5, 2.5), size - Vector2(5.0, 5.0)), Color(GOLD, 0.45), false, 1.0)

static func _scene_gate(ci: CanvasItem, gate: Vector2, form: int, roof_col: Color) -> void:
	var gw := 11.0 + float(form) * 1.4
	var gh := 14.0 + float(form) * 1.6
	ci.draw_rect(Rect2(gate + Vector2(-gw - 3.0, -2.5), Vector2((gw + 3.0) * 2.0, 3.5)), Color("cfc8b4"))
	var posts: Array = [-gw, gw] if form < 4 else [-gw, -gw * 0.45, gw * 0.45, gw]
	for item in posts:
		var px: float = item
		ci.draw_line(gate + Vector2(px, 0.0), gate + Vector2(px, -gh), INK, 3.8)
		ci.draw_line(gate + Vector2(px, 0.0), gate + Vector2(px, -gh + 0.5), Color("962f22"), 2.2)
	# Sweeping upturned gate roof (and double tier at Forms 4-5).
	var rw := gw + 6.0
	var r1 := PackedVector2Array([
		gate + Vector2(-rw - 2.0, -gh - 2.0), gate + Vector2(-rw, -gh + 1.0),
		gate + Vector2(rw, -gh + 1.0), gate + Vector2(rw + 2.0, -gh - 2.0),
		gate + Vector2(rw * 0.45, -gh - 6.0), gate + Vector2(-rw * 0.45, -gh - 6.0),
	])
	ci.draw_colored_polygon(r1, roof_col)
	r1.append(r1[0])
	ci.draw_polyline(r1, INK, 1.1, true)
	if form >= 4:
		var uw := gw * 0.65
		var r2 := PackedVector2Array([
			gate + Vector2(-uw - 1.5, -gh - 6.5), gate + Vector2(-uw, -gh - 4.5),
			gate + Vector2(uw, -gh - 4.5), gate + Vector2(uw + 1.5, -gh - 6.5),
			gate + Vector2(uw * 0.35, -gh - 10.0), gate + Vector2(-uw * 0.35, -gh - 10.0),
		])
		ci.draw_colored_polygon(r2, GOLD if form == 5 else roof_col.lightened(0.12))
		r2.append(r2[0])
		ci.draw_polyline(r2, INK, 1.0, true)

## Miniature classical Chinese pavilion/hall with stone terrace, pillars, sweeping upturned eaves & finial.
static func hut(ci: CanvasItem, at: Vector2, k: float, roof: Color, floors: int) -> void:
	if k <= 0.01 or floors <= 0: return
	ci.draw_rect(Rect2(at.x - 10.5 * k, at.y - 1.6 * k, 21.0 * k, 2.8 * k), Color("cfc8b4"))
	ci.draw_rect(Rect2(at.x - 10.5 * k, at.y - 1.6 * k, 21.0 * k, 2.8 * k), INK, false, maxf(0.7, 0.8 * k))
	var top_y := at.y
	for f in floors:
		var y := at.y - float(f) * 10.5 * k
		var s := k * (1.0 - 0.17 * float(f))
		var wall := Rect2(at.x - 8.2 * s, y - 8.2 * k, 16.4 * s, 8.2 * k)
		ci.draw_rect(wall, Color("e8dbb8"))
		ci.draw_rect(Rect2(at.x + 2.5 * s, y - 8.2 * k, 5.7 * s, 8.2 * k), Color("cfc09b"))
		for px: float in [-7.6, 7.6]:
			ci.draw_line(Vector2(at.x + px * s, y), Vector2(at.x + px * s, y - 8.0 * k), Color("8e2f22"), maxf(1.0, 1.4 * k))
		if f == 0:
			ci.draw_rect(Rect2(at.x - 2.0 * s, y - 5.2 * k, 4.0 * s, 5.2 * k), Color("362018"))
		else:
			for wx: float in [-3.4, 0.0, 3.4]:
				ci.draw_rect(Rect2(at.x + (wx - 0.9) * s, y - 5.6 * k, 1.8 * s, 2.8 * k), Color("5a2e22"))
		ci.draw_rect(wall, INK, false, maxf(0.8, 0.9 * k))
		var r_poly := PackedVector2Array([
			Vector2(at.x - 15.2 * s, y - 8.2 * k),
			Vector2(at.x - 13.0 * s, y - 6.0 * k),
			Vector2(at.x + 13.0 * s, y - 6.0 * k),
			Vector2(at.x + 15.2 * s, y - 8.2 * k),
			Vector2(at.x + 5.2 * s, y - 14.2 * k),
			Vector2(at.x - 5.2 * s, y - 14.2 * k),
		])
		ci.draw_colored_polygon(r_poly, roof)
		ci.draw_colored_polygon(PackedVector2Array([
			Vector2(at.x - 12.8 * s, y - 6.4 * k),
			Vector2(at.x, y - 6.4 * k),
			Vector2(at.x - 1.0 * s, y - 13.8 * k),
			Vector2(at.x - 5.0 * s, y - 13.8 * k),
		]), roof.lightened(0.14))
		r_poly.append(r_poly[0])
		ci.draw_polyline(r_poly, INK, maxf(0.9, 1.05 * k), true)
		top_y = y - 14.2 * k
	if floors >= 2:
		ci.draw_line(Vector2(at.x, top_y), Vector2(at.x, top_y - 4.2 * k), INK, maxf(1.2, 1.8 * k))
		ci.draw_circle(Vector2(at.x, top_y - 4.2 * k), maxf(1.2, 1.7 * k), GOLD)

## Layered auspicious Shan-Shui scroll cloud bank (祥云).
static func cloud(ci: CanvasItem, at: Vector2, r: float, a: float) -> void:
	if r <= 0.5 or a <= 0.01: return
	Art.oval(ci, at + Vector2(0.0, r * 0.12), Vector2(r * 1.45, r * 0.28), Color(0.74, 0.84, 0.86, a * 0.42))
	var puffs: Array[Array] = [
		[Vector2(-r * 0.92, 0.04 * r), Vector2(r * 0.62, r * 0.26)],
		[Vector2(-r * 0.34, -0.14 * r), Vector2(r * 0.78, r * 0.34)],
		[Vector2(r * 0.32, -0.10 * r), Vector2(r * 0.72, r * 0.30)],
		[Vector2(r * 0.90, 0.05 * r), Vector2(r * 0.56, r * 0.24)],
	]
	for pf: Array in puffs:
		var pos := at + (pf[0] as Vector2)
		var rad := pf[1] as Vector2
		Art.oval(ci, pos, rad, Color(0.95, 0.97, 0.94, a * 0.58))
		Art.oval(ci, pos + Vector2(-rad.x * 0.12, -rad.y * 0.18), rad * 0.68, Color(1.0, 0.99, 0.95, a * 0.48))

## Graceful soaring white Immortal Crane (仙鹤) with black wingtips & crimson crown.
static func crane(ci: CanvasItem, at: Vector2, s: float) -> void:
	if s <= 0.2: return
	var wings := PackedVector2Array([
		at + Vector2(-s * 1.8, -s * 0.75),
		at + Vector2(-s * 0.75, -s * 0.35),
		at,
		at + Vector2(s * 0.75, -s * 0.35),
		at + Vector2(s * 1.8, -s * 0.75),
	])
	ci.draw_polyline(wings, INK, maxf(1.8, s * 0.52), true)
	ci.draw_polyline(wings, Color("f7f4ec"), maxf(1.2, s * 0.36), true)
	ci.draw_line(at + Vector2(-s * 1.35, -s * 0.56), at + Vector2(-s * 1.85, -s * 0.77), INK, maxf(1.1, s * 0.32), true)
	ci.draw_line(at + Vector2(s * 1.35, -s * 0.56), at + Vector2(s * 1.85, -s * 0.77), INK, maxf(1.1, s * 0.32), true)
	var head := at + Vector2(s * 0.55, s * 0.25)
	ci.draw_line(at, head, Color("f7f4ec"), maxf(1.0, s * 0.24), true)
	ci.draw_circle(head, maxf(0.7, s * 0.16), Color("d43628"))
	ci.draw_line(at, at + Vector2(-s * 0.4, s * 0.45), INK, maxf(0.8, s * 0.18), true)

## A levitating Immortal Spirit Island (浮空仙岛) with faceted crag, jade Qi veins, blossom trees, pavilion & waterfall.
## About 170 wide at `k` = 1.
static func rock(ci: CanvasItem, at: Vector2, k: float) -> void:
	if k <= 0.02: return
	Art.oval(ci, at + Vector2(-2.0, 74.0) * k, Vector2(36.0, 12.0) * k, Color(JADE, 0.18))
	Art.oval(ci, at + Vector2(-2.0, 56.0) * k, Vector2(54.0, 16.0) * k, Color(JADE, 0.11))
	for sat: Array in [[Vector2(-88.0, 34.0), 9.0], [Vector2(82.0, 24.0), 7.5]]:
		var sp := at + (sat[0] as Vector2) * k
		var sr: float = (sat[1] as float) * k
		var s_poly := PackedVector2Array([sp + Vector2(-sr, -sr * 0.2), sp + Vector2(0, -sr * 0.7), sp + Vector2(sr, -sr * 0.1), sp + Vector2(sr * 0.2, sr * 1.1), sp + Vector2(-sr * 0.5, sr * 0.6)])
		ci.draw_colored_polygon(s_poly, Color("66716f"))
		s_poly.append(s_poly[0])
		ci.draw_polyline(s_poly, INK, maxf(0.8, 1.4 * k), true)
	var under := PackedVector2Array()
	for q: Vector2 in [Vector2(-84, 0), Vector2(-62, 24), Vector2(-40, 32), Vector2(-24, 62), Vector2(-4, 90), Vector2(12, 58), Vector2(36, 44), Vector2(60, 22), Vector2(84, 0)]:
		under.append(at + q * k)
	ci.draw_colored_polygon(under, Color("68706e"))
	Art.poly(ci, [at + Vector2(-84, 0) * k, at + Vector2(-62, 24) * k, at + Vector2(-40, 32) * k, at + Vector2(-24, 62) * k, at + Vector2(-4, 90) * k, at + Vector2(-12, 4) * k], Color("818b86"))
	Art.poly(ci, [at + Vector2(-4, 90) * k, at + Vector2(12, 58) * k, at + Vector2(36, 44) * k, at + Vector2(60, 22) * k, at + Vector2(84, 0) * k, at + Vector2(16, 4) * k], Color("4d5454"))
	for i in 5:
		var a_pt := at + Vector2(-54.0 + float(i) * 26.0, 6.0) * k
		var b_pt := at + Vector2(-34.0 + float(i) * 16.0, 28.0 + float(i % 3) * 14.0) * k
		ci.draw_line(a_pt, b_pt, Color("3c4343"), maxf(0.8, 2.4 * k), true)
	ci.draw_polyline(PackedVector2Array([at + Vector2(-20, 42) * k, at + Vector2(-4, 72) * k, at + Vector2(12, 46) * k]), Color(JADE, 0.55), maxf(0.8, 2.0 * k), true)
	under.append(under[0])
	ci.draw_polyline(under, INK, maxf(1.0, 2.0 * k), true)
	Art.oval(ci, at, Vector2(86.0, 25.0) * k, INK)
	Art.oval(ci, at, Vector2(84.0, 23.0) * k, Color("5c8d52"))
	Art.oval(ci, at + Vector2(-6.0, -3.5) * k, Vector2(68.0, 16.0) * k, Color("77ab62"))
	Art.oval(ci, at + Vector2(-12.0, -5.0) * k, Vector2(44.0, 10.0) * k, Color("90c072"))
	# Hanging verdant moss tendrils anchored cleanly to the lower oval rim.
	for vx: float in [-56.0, -28.0, 14.0, 58.0]:
		var rim_y := 23.0 * sqrt(maxf(0.0, 1.0 - pow(vx / 84.0, 2.0))) - 1.5
		var vp := at + Vector2(vx, rim_y) * k
		ci.draw_line(vp, vp + Vector2(0.0, 12.0 * k), Color("457242"), maxf(1.0, 2.2 * k), true)
	var wf0 := at + Vector2(46.0, 17.5) * k
	var wf1 := at + Vector2(48.0, 104.0) * k
	ci.draw_line(wf0, wf1, Color(0.76, 0.93, 0.97, 0.72), maxf(1.5, 7.2 * k), true)
	ci.draw_line(wf0, wf1, Color(0.96, 1.0, 1.0, 0.85), maxf(0.8, 2.6 * k), true)
	Art.oval(ci, wf0 + Vector2(0.0, 2.0 * k), Vector2(7.5, 3.2) * k, Color(0.96, 1.0, 1.0, 0.85))
	Art.oval(ci, wf1, Vector2(14.0, 6.0) * k, Color(0.92, 0.98, 1.0, 0.42))
	for q: Vector2 in [Vector2(-52.0, -4.0), Vector2(-38.0, 5.0), Vector2(28.0, -8.0)]:
		var tp := at + q * k
		ci.draw_line(tp, tp + Vector2(0.0, -14.0 * k), INK, maxf(1.2, 3.6 * k))
		ci.draw_line(tp, tp + Vector2(0.0, -13.5 * k), Color("6b4a30"), maxf(0.8, 2.2 * k))
		ci.draw_circle(tp + Vector2(0.0, -18.0 * k), 11.5 * k, Color("d8829e"))
		ci.draw_circle(tp + Vector2(-3.0, -21.0 * k), 8.2 * k, Color("efadc2"))
		ci.draw_circle(tp + Vector2(-5.0, -23.0 * k), 4.5 * k, Color("fae0e8"))
	hut(ci, at + Vector2(-4.0, 2.0) * k, 2.25 * k, Color("2f8f8a"), 2)

## An embroidered swallowtail sect banner on a lacquered pole beside the main way. `wave` runs from 0 to 1.
static func pennant(ci: CanvasItem, n: int, wave: float) -> void:
	var form := clampi(n, 1, 5)
	var col: Color = CLOTH[form - 1]
	Art.oval(ci, Vector2(0, 1.5), Vector2(9.0, 3.6), Color(0, 0, 0, 0.26))
	Art.poly(ci, [Vector2(-5.0, 1.5), Vector2(-3.8, -4.8), Vector2(3.8, -4.8), Vector2(5.0, 1.5)], Color("8f8a7d"), INK, 0.9)
	Art.poly(ci, [Vector2(-3.8, -4.8), Vector2(0.0, -6.0), Vector2(3.8, -4.8), Vector2(0.0, -3.5)], Color("bdb6a4"), INK, 0.7)
	ci.draw_line(Vector2(0, -4.5), Vector2(0, -70.0), INK, 4.0)
	ci.draw_line(Vector2(0, -4.5), Vector2(0, -69.0), WorkArt.WOOD.lightened(0.08), 2.3)
	for band_y: float in [-24.0, -48.0, -64.0]:
		ci.draw_line(Vector2(-2.0, band_y), Vector2(2.0, band_y), GOLD, 1.5)
	Art.poly(ci, [Vector2(-2.4, -69.0), Vector2(0.0, -76.0), Vector2(2.4, -69.0), Vector2(0.0, -67.0)], GOLD, INK, 0.9)
	ci.draw_line(Vector2(-1.5, -64.0), Vector2(16.5, -64.0), INK, 3.2)
	ci.draw_line(Vector2(-1.0, -64.0), Vector2(16.0, -64.0), GOLD, 1.6)
	var t_sway := sin(wave * TAU + 0.6) * 1.6
	ci.draw_line(Vector2(16.0, -63.5), Vector2(16.0 + t_sway, -57.0), Color("d9452c"), 1.3, true)
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for i in 8:
		var u := float(i) / 7.0
		var x_off := sin(wave * TAU - u * 3.6) * 2.8 * u
		left.append(Vector2(2.0 + x_off, -63.0 + u * 41.0))
		right.append(Vector2(14.5 + x_off, -63.0 + u * 41.0))
	var notch := left[7].lerp(right[7], 0.5) + Vector2(0.0, -6.5)
	var cloth_pts := PackedVector2Array(left)
	cloth_pts.append(notch)
	for i in range(7, -1, -1): cloth_pts.append(right[i])
	ci.draw_colored_polygon(cloth_pts, col)
	# Subtle sunlit ripple fold stopping strictly above the swallowtail cutout.
	var fold_pts := PackedVector2Array()
	for i in 6: fold_pts.append(left[i])
	for i in range(5, -1, -1): fold_pts.append(left[i].lerp(right[i], 0.45))
	ci.draw_colored_polygon(fold_pts, col.lightened(0.14))
	cloth_pts.append(cloth_pts[0])
	ci.draw_polyline(cloth_pts, INK, 1.1, true)
	# Gold brocade edge trim inset cleanly inside the INK border so it gleams visibly!
	var trim_l := PackedVector2Array()
	var trim_r := PackedVector2Array()
	for i in 7:
		trim_l.append(left[i] + Vector2(1.2, 0.5 if i == 0 else 0.0))
		trim_r.append(right[i] + Vector2(-1.2, 0.5 if i == 0 else 0.0))
	ci.draw_polyline(trim_l, GOLD, 1.1, true)
	ci.draw_polyline(trim_r, GOLD.darkened(0.12), 1.0, true)
	var crest := left[2].lerp(right[2], 0.5)
	ci.draw_circle(crest, 4.0, GOLD)
	ci.draw_circle(crest, 2.5, col.darkened(0.28))
	ci.draw_circle(crest, 1.2, Color("fff0b4"))
	var st_wave := sin(wave * TAU - 4.2) * 3.0
	ci.draw_line(left[7], left[7] + Vector2(st_wave, 7.5), GOLD, 1.2, true)
	ci.draw_line(right[7], right[7] + Vector2(st_wave * 0.9, 7.5), GOLD, 1.2, true)

const BEATS := 12  ## pictures of one wing beat
const SPAN := Vector2i(104, 104)

## Five cranes, feather by feather, took longer to draw than the whole valley: each picture of a wing beat is painted once and kept.
static func _crane(ci: CanvasItem, at: Vector2, facing: float, flap: float) -> void:
	if Studio.me == null or not Studio.me.is_inside_tree():
		TravelArt.bird(ci, "crane", at, facing, flap, 17.0, false)
		TravelArt.near_wing(ci, "crane", at, facing, flap, 17.0)
		return
	var n := clampi(roundi((flap + 1) / 2 * (BEATS - 1)), 0, BEATS - 1)
	var tex: Texture2D = Studio.me.paint_smooth("crane%d" % n, SPAN * 2, Vector2(SPAN), 2.0, func(c: CanvasItem) -> void:
		var f := n / float(BEATS - 1) * 2 - 1
		TravelArt.bird(c, "crane", Vector2.ZERO, 1.0, f, 17.0, false)
		TravelArt.near_wing(c, "crane", Vector2.ZERO, 1.0, f, 17.0))
	ci.draw_set_transform(at, 0, Vector2(facing, 1))
	ci.draw_texture_rect(tex, Rect2(-Vector2(SPAN) / 2, SPAN), false)
	ci.draw_set_transform(Vector2.ZERO)

## Over the roofs, in the slanted space of the valley: `mid` is above the great hall, `wide` how far the houses reach on the screen.
static func sky(ci: CanvasItem, mid: Vector2, wide: float, now: float, n: int, far: bool, soft: Texture2D) -> void:
	var form := clampi(n, 1, 5)
	var span := maxf(120.0, wide)
	if form >= 4:
		var birds := 3 if form == 4 else 5
		for i in birds:
			var a := now * 0.11 + float(i) * TAU / 5.0
			var at := mid + Vector2(cos(a) * span * (0.55 + 0.07 * float(i)), sin(a) * span * 0.20 - 210.0 - 34.0 * float(i))
			var facing := -signf(sin(a)) if absf(sin(a)) > 0.05 else 1.0
			var flap := sin(now * 3.1 + float(i) * 1.7)
			_crane(ci, at, facing, flap)
	if form >= 5:
		for i in 2:
			var bob := sin(now * 0.45 + float(i) * 2.0) * 9.0
			var at := mid + Vector2((-0.62 if i == 0 else 0.66) * span, -0.34 * span - 250.0 + 60.0 * float(i) + bob)
			rock(ci, at, 1.25 - 0.30 * float(i))
	if far and form >= 3 and soft != null:
		# From far away, a luminous layered sea of clouds rings the sacred mountain.
		var many := 18 + 6 * form
		for i in many:
			var a := float(i) * TAU / float(many) + sin(now * 0.05 + float(i)) * 0.035
			var r := span * (0.96 + 0.14 * sin(float(i) * 2.7))
			var s := Vector2(span * 0.54, span * 0.23) * (0.8 + 0.3 * absf(sin(float(i) * 1.3)))
			var tint := Color(0.96, 0.97, 0.93, 0.28 + 0.09 * float(form - 3)) if i % 2 == 0 else Color(0.84, 0.92, 0.94, 0.24 + 0.08 * float(form - 3))
			ci.draw_texture_rect(soft, Rect2(mid + Vector2(cos(a) * r, sin(a) * r * 0.56) - s * 0.5, s), false, tint)
