class_name PrecinctArt
## Courts with a purpose 院落: distinct architectural grounds per purpose, wall tints, and three-grade court gates.
## The gate stands with its threshold centered at (0, 0) spanning one tile; `along_x` means the wall runs west-to-east.

const INK := Color("1d1310")
const GOLD := Color("e4be62")
const LANTERN_RED := Color("d93f28")
const TINT := {
	"living": Color("ffe9c9"),
	"study": Color("cee0ff"),
	"craft": Color("bab4ae"),
	"fields": Color("e9d798"),
	"guard": Color("ffb29a"),
	"guests": Color("fff1a6"),
}
const TILE := {
	"living": Color("824d30"),
	"study": Color("355c8c"),
	"craft": Color("3a3d46"),
	"fields": Color("806f36"),
	"guard": Color("9c3026"),
	"guests": Color("c49234"),
}
const GROUND := {
	"living": Color("be9062"),
	"study": Color("d5d7cd"),
	"craft": Color("67605c"),
	"fields": Color("977b42"),
	"guard": Color("cba16a"),
	"guests": Color("ccc7ad"),
}

static func _p(p: Vector2i, x: float, y: float) -> Vector2:
	return Art.iso(Vector2(p) + Vector2(x, y))

static func _diamond(ci: CanvasItem, center: Vector2, rx: float, ry: float, col: Color) -> void:
	ci.draw_colored_polygon(PackedVector2Array([
		center + Vector2(0, -ry),
		center + Vector2(rx, 0),
		center + Vector2(0, ry),
		center + Vector2(-rx, 0),
	]), col)

## One tile of open ground inside a court, immediately distinguishable even from the far view.
static func ground(ci: CanvasItem, kind: String, p: Vector2i) -> void:
	var c: Color = GROUND.get(kind, GROUND["living"])
	var h := absi(hash(p * 37 + Vector2i(13, 29)))
	var shade := float(h % 5) * 0.015 - 0.025
	var base := c.lightened(shade) if shade >= 0.0 else c.darkened(-shade)
	ci.draw_colored_polygon(PackedVector2Array([_p(p, 0, 0), _p(p, 1, 0), _p(p, 1, 1), _p(p, 0, 1)]), Color(base, 0.86))
	var dark := Color(c.darkened(0.34), 0.58)
	var lit := Color(c.lightened(0.28), 0.50)
	match kind:
		"living":
			# Warm alternating basket-weave courtyard brick (人字砖) with sunlit seams.
			var horiz := (p.x + p.y) % 2 == 0
			for k: float in [0.25, 0.5, 0.75]:
				if horiz:
					ci.draw_line(_p(p, 0.0, k), _p(p, 1.0, k), dark, 1.0)
					ci.draw_line(_p(p, 0.04, k + 0.05), _p(p, 0.96, k + 0.05), lit, 0.7)
				else:
					ci.draw_line(_p(p, k, 0.0), _p(p, k, 1.0), dark, 1.0)
					ci.draw_line(_p(p, k + 0.05, 0.04), _p(p, k + 0.05, 0.96), lit, 0.7)
			if h % 4 == 0:
				_diamond(ci, _p(p, 0.5, 0.5), 2.4, 1.2, Color("668049", 0.42))
		"study":
			# Pale zen-garden raked sand ridges (枯山水) batched via draw_multiline + river-slate stepping stones.
			var hi_pts := PackedVector2Array()
			var lo_pts := PackedVector2Array()
			for k in 4:
				var y := 0.14 + k * 0.24
				hi_pts.append(_p(p, 0.0, y))
				hi_pts.append(_p(p, 1.0, y))
				lo_pts.append(_p(p, 0.0, y + 0.07))
				lo_pts.append(_p(p, 1.0, y + 0.07))
			ci.draw_multiline(hi_pts, Color(c.lightened(0.42), 0.65), 1.0)
			ci.draw_multiline(lo_pts, Color(c.darkened(0.20), 0.36), 0.9)
			if h % 5 == 0:
				var sc := _p(p, 0.5, 0.5)
				_diamond(ci, sc, 7.6, 4.0, Color("636c70", 0.72))
				_diamond(ci, sc + Vector2(-0.5, -0.5), 6.2, 3.1, Color("8d989c", 0.85))
		"craft":
			# Heavy hammered basalt forge slabs with dark soot mortar & subtle iron-ember flecks.
			ci.draw_line(_p(p, 0.0, 0.5), _p(p, 1.0, 0.5), Color("2b2624", 0.60), 1.1)
			var mid_x := 0.5 if (p.x + p.y) % 2 == 0 else 0.25
			ci.draw_line(_p(p, mid_x, 0.0), _p(p, mid_x, 0.5), Color("2b2624", 0.55), 1.0)
			ci.draw_line(_p(p, 1.0 - mid_x, 0.5), _p(p, 1.0 - mid_x, 1.0), Color("2b2624", 0.55), 1.0)
			for k in 3:
				var fx := float((h >> (k * 3)) % 7 + 1) * 0.11 + 0.08
				var fy := float((h >> (k * 4 + 2)) % 7 + 1) * 0.11 + 0.08
				var fc: Color = Color("c26234", 0.62) if k == 0 and h % 3 == 0 else Color("342e2c", 0.52)
				_diamond(ci, _p(p, fx, fy), 2.1, 1.2, fc)
		"fields":
			# Deep tilled golden-ochre loam furrows with sunlit ridge crests & stray straw flecks.
			for k: float in [0.18, 0.50, 0.82]:
				ci.draw_line(_p(p, k, 0.0), _p(p, k, 1.0), Color("5d4924", 0.62), 2.1)
				ci.draw_line(_p(p, k - 0.08, 0.02), _p(p, k - 0.08, 0.98), Color("c4a866", 0.45), 1.0)
			if h % 3 == 0:
				_diamond(ci, _p(p, 0.35, 0.62), 2.2, 1.1, Color("6c8d42", 0.55))
		"guard":
			# Packed martial drill-ground ochre sand with swept arena texture & stance marks.
			if (p.x + p.y) % 2 == 0:
				ci.draw_line(_p(p, 0.1, 0.25), _p(p, 0.9, 0.25), Color(c.lightened(0.22), 0.35), 1.0)
				ci.draw_line(_p(p, 0.1, 0.75), _p(p, 0.9, 0.75), Color(c.darkened(0.18), 0.30), 1.0)
			if h % 3 == 0:
				ci.draw_line(_p(p, 0.28, 0.40), _p(p, 0.44, 0.40), dark, 1.8)
				ci.draw_line(_p(p, 0.54, 0.62), _p(p, 0.70, 0.62), dark, 1.8)
		"guests":
			# Dressed pale jade-limestone palace slabs with beveled highlights & inlaid bronze diamond knot.
			ci.draw_polyline(PackedVector2Array([_p(p, 0, 0), _p(p, 1, 0), _p(p, 1, 1), _p(p, 0, 1), _p(p, 0, 0)]), Color("7a7662", 0.62), 1.1)
			ci.draw_line(_p(p, 0.06, 0.06), _p(p, 0.94, 0.06), Color("ece8d4", 0.55), 0.9)
			ci.draw_line(_p(p, 0.06, 0.06), _p(p, 0.06, 0.94), Color("ece8d4", 0.42), 0.9)
			if (p.x + p.y) % 2 == 0:
				_diamond(ci, _p(p, 0.5, 0.5), 4.2, 2.1, Color("b39656", 0.52))
				_diamond(ci, _p(p, 0.5, 0.5), 2.1, 1.05, Color("dfd8be", 0.65))

static func _gate_at(a: float, y: float, z: float, along_x: bool) -> Vector2:
	return Art.iso(Vector2(a, z) if along_x else Vector2(z, a)) - Vector2(0, y)

static func _gate_roof(ci: CanvasItem, a0: float, a1: float, y: float, high: float, col: Color, grade: int, along_x: bool, deep := 0.30) -> void:
	var wing := 0.13 if grade >= 2 else 0.07
	var lift := 4.0 if grade == 3 else (2.8 if grade == 2 else 1.6)
	var ridge_in := 0.12
	var front_col := col if along_x else col.darkened(0.18)
	var side_col := col.darkened(0.28) if along_x else col.darkened(0.06)
	var eave_l := _gate_at(a0 - wing, y + lift, deep, along_x)
	var eave_r := _gate_at(a1 + wing, y + lift, deep, along_x)
	var rear_l := _gate_at(a0 - wing * 0.35, y + lift * 0.5, -deep, along_x)
	var rear_r := _gate_at(a1 + wing * 0.35, y + lift * 0.5, -deep, along_x)
	var ridge_l := _gate_at(a0 + ridge_in, y + high, 0.0, along_x)
	var ridge_r := _gate_at(a1 - ridge_in, y + high, 0.0, along_x)
	# Rear roof slope (z < 0).
	Art.poly(ci, [rear_l, rear_r, ridge_r, ridge_l], front_col.darkened(0.38), INK, 0.95)
	# Closed +a side hip slope connecting eave_r, rear_r, and ridge_r cleanly over the side wall return.
	Art.poly(ci, [eave_r, rear_r, ridge_r], side_col, INK, 1.0)
	# Dark eave underside shadow along the front overhang.
	Art.poly(ci, [
		_gate_at(a0 - wing, y + lift - 1.1, deep, along_x),
		_gate_at(a0 + 0.08, y - 1.8, deep, along_x),
		_gate_at(a1 - 0.08, y - 1.8, deep, along_x),
		_gate_at(a1 + wing, y + lift - 1.1, deep, along_x),
		_gate_at(a1 + wing * 0.35, y + lift + 0.9, deep * 0.65, along_x),
		_gate_at(a0 - wing * 0.35, y + lift + 0.9, deep * 0.65, along_x),
	], INK)
	# Sweeping concave front slope with upturned flying eaves (飞檐).
	var front := PackedVector2Array([
		eave_l,
		_gate_at(a0 + 0.08, y - 0.8, deep, along_x),
		_gate_at(lerpf(a0, a1, 0.5), y - 1.5, deep, along_x),
		_gate_at(a1 - 0.08, y - 0.8, deep, along_x),
		eave_r,
		ridge_r,
		ridge_l,
	])
	ci.draw_colored_polygon(front, front_col)
	var rib_off := Vector2(-0.7, -0.3) if along_x else Vector2(0.7, -0.3)
	var n := 7 if (a1 - a0) > 1.1 else 5
	for i in range(1, n):
		var u := i / float(n)
		var sag := sin(u * PI) * 1.0
		var bot := _gate_at(lerpf(a0 + 0.04, a1 - 0.04, u), y - 0.6 - sag, deep, along_x)
		var top := _gate_at(lerpf(a0 + ridge_in, a1 - ridge_in, u), y + high - 0.5, 0.0, along_x)
		ci.draw_line(bot, top, front_col.darkened(0.32), 0.95, true)
		ci.draw_line(bot + rib_off, top + rib_off, front_col.lightened(0.22), 0.65, true)
		ci.draw_circle(bot + Vector2(0, 0.45), 1.0, GOLD if grade == 3 else front_col.lightened(0.28))
	var outline := PackedVector2Array(front)
	outline.append(front[0])
	ci.draw_polyline(outline, INK, 1.1, true)
	# Ridge beam (正脊) and upturned finials (鸱吻).
	var ra := _gate_at(a0 + ridge_in - 0.02, y + high, 0.0, along_x)
	var rb := _gate_at(a1 - ridge_in + 0.02, y + high, 0.0, along_x)
	var rcol: Color = GOLD if grade == 3 else (Color("c8a964") if grade == 2 else front_col.darkened(0.45))
	ci.draw_line(ra, rb, INK, 3.6, true)
	ci.draw_line(ra, rb, rcol, 2.1, true)
	if grade >= 2:
		var sx := 1.0 if along_x else -1.0
		for end: Array in [[ra, -sx], [rb, sx]]:
			var ep: Vector2 = end[0]
			var s: float = end[1]
			var fin := PackedVector2Array([ep, ep + Vector2(s * 2.1, -2.5), ep + Vector2(s * 0.9, -4.6 if grade == 3 else -3.5)])
			ci.draw_polyline(fin, INK, 2.7, true)
			ci.draw_polyline(fin, GOLD if grade == 3 else Color("ccb47d"), 1.35, true)

static func _lantern(ci: CanvasItem, p: Vector2) -> void:
	ci.draw_line(p + Vector2(0, -4.0), p + Vector2(0, -1.0), INK, 1.0, true)
	ci.draw_circle(p + Vector2(0, 2.2), 6.2, Color("ffb84d", 0.25))
	ci.draw_circle(p + Vector2(0, 2.2), 3.6, Color("ffd47a", 0.24))
	Art.oval(ci, p + Vector2(0, 2.2), Vector2(3.0, 3.8), INK)
	Art.oval(ci, p + Vector2(0, 2.2), Vector2(2.3, 3.1), LANTERN_RED)
	Art.oval(ci, p + Vector2(-0.4, 1.7), Vector2(1.0, 1.7), Color("ffa852", 0.82))
	ci.draw_line(p + Vector2(-1.8, -1.0), p + Vector2(1.8, -1.0), GOLD, 1.2, true)
	ci.draw_line(p + Vector2(-1.6, 5.2), p + Vector2(1.6, 5.2), GOLD, 1.1, true)
	ci.draw_line(p + Vector2(0, 5.5), p + Vector2(0, 8.6), LANTERN_RED, 1.0, true)

## Three grades: tiled courtyard doorway; carved moon gate (月洞门); double-eave imperial moon gate with lanterns.
static func gate(ci: CanvasItem, kind: String, grade: int, along_x: bool) -> void:
	var g := clampi(grade, 1, 3)
	var tint: Color = TINT.get(kind, TINT["living"])
	var tile: Color = TILE.get(kind, TILE["living"])
	var ground_col: Color = GROUND.get(kind, Color("c4b494"))
	var wall_lit := Color("e2d8c0") * tint
	var wall_front := wall_lit if along_x else wall_lit.darkened(0.20)
	var wall_side := wall_lit.darkened(0.24) if along_x else wall_lit.lightened(0.04)
	var stone_front := Color("8f8b7e") if along_x else Color("777368")
	var stone_side := Color("737065") if along_x else Color("949083")
	var high := 41.0 if g == 1 else (43.5 if g == 2 else 44.0)
	var face := 0.14
	# Ground shadow & dressed stone threshold sill.
	Art.poly(ci, [_gate_at(-0.62, 0, -0.32, along_x), _gate_at(0.62, 0, -0.32, along_x), _gate_at(0.62, 0, 0.40, along_x), _gate_at(-0.62, 0, 0.40, along_x)], Color(0, 0, 0, 0.22))
	Art.poly(ci, [_gate_at(-0.52, 0, -0.20, along_x), _gate_at(0.52, 0, -0.20, along_x), _gate_at(0.52, 0, 0.22, along_x), _gate_at(-0.52, 0, 0.22, along_x)], Color("b8b3a2"), INK, 0.85)
	# 3D wall slab: shaded side return (a = +0.5) + stone molding, front plaster wall + stone molding.
	Art.poly(ci, [_gate_at(0.5, 0, -face, along_x), _gate_at(0.5, 0, face, along_x), _gate_at(0.5, high, face, along_x), _gate_at(0.5, high, -face, along_x)], wall_side, INK, 1.0)
	Art.poly(ci, [_gate_at(0.5, 0, -face, along_x), _gate_at(0.5, 0, face, along_x), _gate_at(0.5, 5.8, face, along_x), _gate_at(0.5, 5.8, -face, along_x)], stone_side, INK, 0.8)
	Art.poly(ci, [_gate_at(-0.5, 0, face, along_x), _gate_at(0.5, 0, face, along_x), _gate_at(0.5, high, face, along_x), _gate_at(-0.5, high, face, along_x)], wall_front, INK, 1.0)
	Art.poly(ci, [_gate_at(-0.5, 0, face + 0.005, along_x), _gate_at(0.5, 0, face + 0.005, along_x), _gate_at(0.5, 5.8, face + 0.005, along_x), _gate_at(-0.5, 5.8, face + 0.005, along_x)], stone_front, INK, 0.8)
	# Doorway / Moon Gate opening with 3D recessed reveal & interior threshold glimpse.
	var hole := PackedVector2Array()
	if g == 1:
		for q: Vector2 in [Vector2(-0.26, 0.5), Vector2(0.26, 0.5), Vector2(0.26, 29.0), Vector2(-0.26, 29.0)]:
			hole.append(_gate_at(q.x, q.y, face + 0.01, along_x))
		ci.draw_colored_polygon(hole, Color("262d28"))
		# Recessed inner lintel & symmetric open cedar door leaves glimpsed inside the passage.
		Art.poly(ci, [_gate_at(-0.26, 25.5, face + 0.01, along_x), _gate_at(0.26, 25.5, face + 0.01, along_x), _gate_at(0.26, 29.0, face + 0.01, along_x), _gate_at(-0.26, 29.0, face + 0.01, along_x)], Color("5a3622"), INK, 0.7)
		Art.poly(ci, [_gate_at(-0.25, 1.0, face + 0.01, along_x), _gate_at(-0.17, 2.2, face + 0.01, along_x), _gate_at(-0.17, 25.5, face + 0.01, along_x), _gate_at(-0.25, 25.5, face + 0.01, along_x)], Color("733b24"), INK, 0.7)
		Art.poly(ci, [_gate_at(0.17, 2.2, face + 0.01, along_x), _gate_at(0.25, 1.0, face + 0.01, along_x), _gate_at(0.25, 25.5, face + 0.01, along_x), _gate_at(0.17, 25.5, face + 0.01, along_x)], Color("63321e"), INK, 0.7)
		ci.draw_polyline(PackedVector2Array([hole[0], hole[3], hole[2], hole[1]]), tile.lightened(0.16), 2.1, true)
		ci.draw_line(_gate_at(-0.27, 1.4, face + 0.02, along_x), _gate_at(0.27, 1.4, face + 0.02, along_x), Color("6e3a20"), 2.4, true)
	else:
		# Circular Moon Gate (月洞门) with perspective-aligned -a inner arch reveal & glazed-brick collar.
		for i in 24:
			var ang := i * TAU / 24.0
			hole.append(_gate_at(cos(ang) * 0.35, 16.5 + sin(ang) * 14.5, face + 0.01, along_x))
		var outer := PackedVector2Array()
		for i in 24:
			var ang := i * TAU / 24.0
			outer.append(_gate_at(cos(ang) * 0.40, 16.5 + sin(ang) * 16.4, face + 0.01, along_x))
		ci.draw_colored_polygon(outer, tile.lightened(0.14) if g == 2 else Color("b8944a"))
		var outer_ol := PackedVector2Array(outer)
		outer_ol.append(outer[0])
		ci.draw_polyline(outer_ol, INK, 0.95, true)
		ci.draw_colored_polygon(hole, Color("242b26"))
		# Inner stone arch depth visible on the -a (far) jamb as the camera looks in (-a, -z).
		var reveal := PackedVector2Array()
		for i in range(0, 14):
			var ang := lerpf(PI * 0.35, PI * 1.45, i / 13.0)
			reveal.append(_gate_at(cos(ang) * 0.35, 16.5 + sin(ang) * 14.5, face + 0.01, along_x))
		for i in range(13, -1, -1):
			var ang := lerpf(PI * 0.35, PI * 1.45, i / 13.0)
			reveal.append(_gate_at(cos(ang) * 0.28 + 0.05, 15.8 + sin(ang) * 12.6, face + 0.01, along_x))
		ci.draw_colored_polygon(reveal, Color("5c584e", 0.75))
		# Warm sunlit courtyard path sliver strictly contained inside the lower moon gate arc.
		Art.poly(ci, [_gate_at(-0.14, 3.6, face + 0.01, along_x), _gate_at(0.14, 3.6, face + 0.01, along_x), _gate_at(0.08, 2.5, face + 0.01, along_x), _gate_at(-0.08, 2.5, face + 0.01, along_x)], ground_col.darkened(0.16))
		var hole_ol := PackedVector2Array(hole)
		hole_ol.append(hole[0])
		ci.draw_polyline(hole_ol, GOLD if g == 3 else tile.lightened(0.22), 1.5, true)
	# Flanking lacquered corner pilasters with Grade 3 gilded collars.
	var pilaster := Color("8f281e") if g == 3 else Color("6e2a1e")
	for s: float in [-0.49, 0.49]:
		ci.draw_line(_gate_at(s, 0.0, face + 0.01, along_x), _gate_at(s, high, face + 0.01, along_x), INK, 4.2, true)
		ci.draw_line(_gate_at(s, 0.5, face + 0.01, along_x), _gate_at(s, high - 0.5, face + 0.01, along_x), pilaster, 2.7, true)
		if g == 3:
			ci.draw_line(_gate_at(s - 0.03, 6.8, face + 0.02, along_x), _gate_at(s + 0.03, 6.8, face + 0.02, along_x), GOLD, 1.7, true)
			ci.draw_line(_gate_at(s - 0.03, high - 5.5, face + 0.02, along_x), _gate_at(s + 0.03, high - 5.5, face + 0.02, along_x), GOLD, 1.7, true)
	# Sweeping single or double-tier glazed roofs (飞檐), staying cleanly below Claude's y = -66 court label.
	if g == 3:
		_gate_roof(ci, -0.66, 0.66, high - 1.5, 9.0, tile, 3, along_x, 0.30)
		_gate_roof(ci, -0.48, 0.48, high + 6.5, 9.2, tile, 3, along_x, 0.26)
		var apex := _gate_at(0.0, high + 17.0, 0.0, along_x)
		ci.draw_circle(apex, 4.6, Color("ffda73", 0.25))
		ci.draw_circle(apex, 2.7, INK)
		ci.draw_circle(apex, 1.8, GOLD)
	else:
		_gate_roof(ci, -0.64, 0.64, high - 1.5, 10.5 if g == 1 else 11.8, tile, g, along_x, 0.30)
	# Decorative court plaque (门额匾) mounted visibly beneath the front eave fascia (zero text; title floats above).
	var pb := high - 9.2
	var pt := high - 2.4
	Art.poly(ci, [_gate_at(-0.24, pb, 0.31, along_x), _gate_at(0.24, pb, 0.31, along_x), _gate_at(0.24, pt, 0.31, along_x), _gate_at(-0.24, pt, 0.31, along_x)], Color("1d2b36") if g >= 2 else Color("2b211a"), GOLD if g >= 2 else Color("b89146"), 1.4)
	ci.draw_line(_gate_at(-0.14, (pb + pt) * 0.5, 0.315, along_x), _gate_at(0.14, (pb + pt) * 0.5, 0.315, along_x), Color(GOLD, 0.80), 1.25, true)
	ci.draw_circle(_gate_at(0.0, (pb + pt) * 0.5, 0.315, along_x), 1.5, GOLD)
	# Glowing palace lanterns hanging cleanly beneath Grade 3's outer flying-eave tips (clear of Moon Gate rim).
	if g == 3:
		_lantern(ci, _gate_at(-0.56, high - 4.0, 0.24, along_x))
		_lantern(ci, _gate_at(0.60, high - 4.0, 0.24, along_x))

