class_name LifeArt
## A lived-in mountain 人间烟火: morning practice in rows, festival lanterns & Kongming sky lanterns,
## bamboo scaffolding, wounded stretchers, and mastery flourishes for skilled craft & martial arts.
## Feet at 0, 0 and hands near 8, -24, as in WorkArt; `t` runs from 0 to 1.

const INK := Color("1d1310")
const PLANK := Color("b98a55")
const RED := Color("c23a26")

const BAMBOO_A := Color("c8b25c")
const BAMBOO_B := Color("a89446")
const BAMBOO_NODE := Color("6e5d28")
const ROPE := Color("9a7c4b")
const SILK_GOLD := Color("f2cf6c")
const EMERALD := Color("5fe394")

static func body(a: String, t: float) -> Transform2D:
	match a:
		"fist":
			var s := sin(t * TAU)
			var thrust := signf(s) * smoothstep(0.0, 0.38, absf(s))
			var dip := 1.4 * absf(cos(t * TAU))
			return Transform2D(s * 0.08, Vector2(thrust * 2.8, dip))
		"cheer":
			return Transform2D(sin(t * TAU) * 0.035, Vector2(sin(t * TAU) * 0.6, -1.6 * absf(sin(t * TAU))))
	return Transform2D.IDENTITY

## The sleeve from shoulder to hand. The cuff never falls behind the shoulder: an outline that crosses itself cannot be filled.
static func sleeve_shape(sh: Vector2, hand: Vector2, ext: float, side: float) -> Array:
	var far := absf(hand.x - sh.x)
	var elbow := sh.lerp(hand, 0.55) + Vector2(0.0, 2.2 * (1.0 - ext))
	return [sh + Vector2(0.0, -2.2), Vector2(sh.x + side * maxf(far - 1.0, 1.6), hand.y - 1.9), Vector2(sh.x + side * maxf(far - 2.2, 1.0), hand.y + 2.4), elbow + Vector2(0.0, 4.4), sh + Vector2(0.0, 2.6)]

static func draw(ci: CanvasItem, a: String, t: float, tint := Color("e9e2d0")) -> void:
	match a:
		"fist":
			# Horse stance morning drill (晨课): rhythmic alternating punches with fluttering sect sleeves & Qi-wind crescent.
			var out := smoothstep(0.0, 0.42, sin(t * TAU))
			var other := smoothstep(0.0, 0.42, -sin(t * TAU))
			var sleeve := tint.lerp(Color("ece4d2"), 0.5)
			var cuff := tint.darkened(0.26)
			# Grounded horse-stance Qi pulse at full strike extension.
			var peak := maxf(out, other)
			if peak > 0.78:
				var pa := (peak - 0.78) / 0.22
				Art.oval(ci, Vector2(0, 0.5), Vector2(12.0 + pa * 6.0, 4.5 + pa * 2.0), Color("e6f6ec", 0.28 * (1.0 - pa * 0.4)))
			var fists: Array[Array] = [[Vector2(7.0, -27.0), Vector2(25.0, -29.0), out, 1.0], [Vector2(-7.0, -27.0), Vector2(-25.0, -29.0), other, -1.0]]
			for x: Array in fists:
				var sh: Vector2 = x[0]
				var tgt: Vector2 = x[1]
				var ext: float = x[2]
				var side: float = x[3]
				var hand := sh.lerp(tgt, ext)
				# Graceful draped Hanfu sleeve + contrasting cuff trim.
				Art.poly(ci, sleeve_shape(sh, hand, ext, side), sleeve, INK, 1.1)
				ci.draw_line(sh.lerp(hand, 0.78) + Vector2(0, -1.5), sh.lerp(hand, 0.78) + Vector2(0, 2.1), cuff, 2.6, true)
				# Clenched fist with highlight.
				ci.draw_circle(hand, 3.0, INK)
				ci.draw_circle(hand, 2.1, WorkArt.SKIN)
				ci.draw_circle(hand + Vector2(-0.4 * side, -0.6), 0.9, WorkArt.SKIN.lightened(0.22))
				# Crisp fist-wind crescent & Qi motion streaks at peak extension!
				if ext > 0.74:
					var wa := (ext - 0.74) / 0.26
					var base_a := 0.0 if side > 0.0 else PI
					var q_col := tint.lightened(0.45)
					ci.draw_arc(hand, 5.2 + wa * 2.2, base_a - 0.95, base_a + 0.95, 10, Color(q_col, 0.45 * wa), 2.6, true)
					ci.draw_arc(hand, 6.2 + wa * 2.0, base_a - 0.8, base_a + 0.8, 10, Color("f6fbf4", 0.82 * wa), 1.4, true)
					for st: float in [-2.2, 2.2]:
						var s0 := hand + Vector2(-side * 4.0, st)
						var s1 := hand + Vector2(-side * (10.0 + wa * 4.0), st)
						ci.draw_line(s0, s1, Color("f4f8f0", 0.45 * wa), 1.0, true)
		"cheer":
			var sway := sin(t * TAU)
			lantern(ci, Vector2(18.0 + sway * 1.4, -30.0 + cos(t * TAU) * 1.4), 0.84, true)

## Ribbed palace red lantern (红灯笼) with warm candlelight glow, gold caps & crimson tassel.
static func lantern(ci: CanvasItem, at: Vector2, k: float, stick := false) -> void:
	if stick:
		var hand := Vector2(7.0, -24.0)
		var tip := at + Vector2(0.0, -9.2 * k)
		var mid := hand.lerp(tip, 0.55) + Vector2(-1.5, -2.5)
		ci.draw_polyline(PackedVector2Array([hand, mid, tip]), INK, 2.6, true)
		ci.draw_polyline(PackedVector2Array([hand, mid, tip]), WorkArt.WOOD.lightened(0.1), 1.4, true)
		# Red silk hanging cord from pole tip to lantern crown.
		ci.draw_line(tip, at + Vector2(0.0, -5.6 * k), RED, 1.1, true)
	# Warm ambient lantern aura (live CanvasItem, smooth alpha).
	ci.draw_circle(at, 13.5 * k, Color(1.0, 0.56, 0.20, 0.16))
	ci.draw_circle(at, 8.8 * k, Color(1.0, 0.72, 0.30, 0.22))
	# Oblate silk lantern body.
	Art.oval(ci, at, Vector2(7.0, 6.2) * k, INK)
	Art.oval(ci, at, Vector2(6.0, 5.2) * k, RED)
	Art.oval(ci, at, Vector2(4.1, 5.0) * k, Color("e6592e"))
	Art.oval(ci, at, Vector2(2.6, 4.6) * k, Color("ff9e48"))
	Art.oval(ci, at, Vector2(1.4, 3.0) * k, Color("fff0ad"))
	# Subtle curved vertical bamboo lantern ribs (灯骨).
	var rib_col := Color("6e1e14", 0.55)
	for rx: float in [-3.2, 3.2]:
		var pts := PackedVector2Array([
			at + Vector2(rx * 0.55, -5.0) * k,
			at + Vector2(rx * 1.05, 0.0) * k,
			at + Vector2(rx * 0.55, 5.0) * k,
		])
		ci.draw_polyline(pts, rib_col, 0.9 * k, true)
	# Ornate gilded top & bottom collars (灯盖/灯座).
	for y: float in [-5.4, 5.4]:
		ci.draw_line(at + Vector2(-3.4, y) * k, at + Vector2(3.4, y) * k, INK, 2.8 * k)
		ci.draw_line(at + Vector2(-2.9, y) * k, at + Vector2(2.9, y) * k, SILK_GOLD, 1.7 * k)
	# Gold bead & crimson silk tassel (流苏).
	ci.draw_circle(at + Vector2(0.0, 7.0) * k, 1.2 * k, SILK_GOLD)
	ci.draw_line(at + Vector2(0.0, 7.4) * k, at + Vector2(-0.7, 12.2) * k, RED.lightened(0.1), 1.2 * k, true)
	ci.draw_line(at + Vector2(0.0, 7.4) * k, at + Vector2(0.8, 12.0) * k, RED.darkened(0.15), 1.0 * k, true)

## A lacquered festival lantern pole with upturned crossbar, fluttering ribbons & three lanterns, put up for one evening.
static func pole(ci: CanvasItem, now: float) -> void:
	# Warm ground light pool & contact shadow.
	Art.oval(ci, Vector2(0, 1.5), Vector2(22.0, 9.5), Color(1.0, 0.66, 0.28, 0.16))
	Art.oval(ci, Vector2(0, 1.0), Vector2(10.0, 4.0), Color(0, 0, 0, 0.26))
	# Carved bluestone plinth socket (石墩).
	Art.poly(ci, [Vector2(-6.0, 1.5), Vector2(-4.5, -5.0), Vector2(4.5, -5.0), Vector2(6.0, 1.5)], Color("8f8a7d"), INK, 1.0)
	Art.poly(ci, [Vector2(-4.5, -5.0), Vector2(0.0, -6.5), Vector2(4.5, -5.0), Vector2(0.0, -3.6)], Color("bbb5a4"), INK, 0.8)
	# Vermilion lacquered timber mast with gilded ferrule bands & finial cap.
	ci.draw_line(Vector2(0, -4.5), Vector2(0, -65.0), INK, 4.6)
	ci.draw_line(Vector2(0, -4.5), Vector2(0, -64.0), RED.darkened(0.12), 2.8)
	ci.draw_line(Vector2(-0.6, -5.5), Vector2(-0.6, -63.0), RED.lightened(0.18), 0.9)
	for band_y: float in [-18.0, -38.0, -56.0]:
		ci.draw_line(Vector2(-2.2, band_y), Vector2(2.2, band_y), SILK_GOLD, 1.6)
	ci.draw_circle(Vector2(0, -66.0), 2.6, INK)
	ci.draw_circle(Vector2(0, -66.0), 1.8, SILK_GOLD)
	# Graceful upturned crossbar (飞檐灯梁) with curved scroll ends.
	var bar := PackedVector2Array([Vector2(-19.5, -58.5), Vector2(-15.0, -55.5), Vector2(15.0, -55.5), Vector2(19.5, -58.5)])
	ci.draw_polyline(bar, INK, 4.2, true)
	ci.draw_polyline(bar, RED.darkened(0.06), 2.4, true)
	ci.draw_line(Vector2(-14.0, -56.2), Vector2(14.0, -56.2), SILK_GOLD, 0.9)
	# Fluttering red silk festival streamers hanging from crossbar ends.
	for side: float in [-1.0, 1.0]:
		var anchor := Vector2(side * 18.2, -57.2)
		var wave1 := sin(now * 2.6 + side) * 2.4
		var wave2 := sin(now * 2.6 + side + 1.2) * 4.2
		var rib := PackedVector2Array([anchor, anchor + Vector2(wave1, 8.5), anchor + Vector2(wave2, 17.0)])
		ci.draw_polyline(rib, Color("d43928", 0.85), 1.8, true)
	# Three swaying palace lanterns suspended on gold cords.
	var xs: Array[float] = [-14.0, 0.0, 14.0]
	var ys: Array[float] = [-44.5, -49.5, -44.5]
	var scales: Array[float] = [0.86, 0.98, 0.86]
	for k in 3:
		var sway := sin(now * 1.8 + float(k) * 1.3) * 1.1
		var lp := Vector2(xs[k] + sway, ys[k])
		ci.draw_line(Vector2(xs[k], -55.5), lp + Vector2(0.0, -5.2 * scales[k]), SILK_GOLD, 1.1, true)
		lantern(ci, lp, scales[k])

## Kongming sky lanterns (孔明灯) let go into the night, rising gently from the square upwards.
static func sky(ci: CanvasItem, from: Vector2, now: float, k: float) -> void:
	if k <= 0.005: return
	const COUNT := 22
	for i in COUNT:
		var spd := 24.0 + float(i % 5) * 3.5
		var u := fposmod(now / spd + float(i) * 0.1731, 1.0)
		var depth := 0.72 + 0.38 * fposmod(float(i) * 0.618, 1.0)
		var x_spread := sin(float(i) * 2.43) * 175.0 + cos(float(i) * 1.17) * 45.0
		var drift := sin(now * 0.55 + float(i) * 1.3) * 16.0 + u * (54.0 + float(i % 3) * 14.0)
		var y_base := cos(float(i) * 1.73) * 68.0
		var p := from + Vector2(x_spread + drift, y_base - u * (410.0 + 70.0 * depth))
		var a := k * smoothstep(0.0, 0.09, u) * (1.0 - smoothstep(0.72, 1.0, u))
		if a <= 0.01: continue
		var s := (1.05 - u * 0.48) * depth
		var flick := 0.92 + 0.08 * sin(now * 6.5 + float(i) * 2.7)
		ci.draw_circle(p, 19.0 * s, Color(1.0, 0.58, 0.22, 0.09 * a * flick))
		ci.draw_circle(p, 11.5 * s, Color(1.0, 0.72, 0.32, 0.18 * a * flick))
		var dome := PackedVector2Array([
			p + Vector2(-4.2, 6.2) * s,
			p + Vector2(-6.4, -1.5) * s,
			p + Vector2(-5.4, -6.5) * s,
			p + Vector2(0.0, -9.6) * s,
			p + Vector2(5.4, -6.5) * s,
			p + Vector2(6.4, -1.5) * s,
			p + Vector2(4.2, 6.2) * s,
		])
		ci.draw_colored_polygon(dome, Color(1.0, 0.68, 0.32, 0.90 * a))
		var inner := PackedVector2Array([
			p + Vector2(-3.2, 5.4) * s,
			p + Vector2(-4.6, -0.5) * s,
			p + Vector2(0.0, -5.8) * s,
			p + Vector2(4.6, -0.5) * s,
			p + Vector2(3.2, 5.4) * s,
		])
		ci.draw_colored_polygon(inner, Color(1.0, 0.84, 0.50, 0.85 * a * flick))
		ci.draw_line(p + Vector2(0.0, -9.2) * s, p + Vector2(0.0, 5.8) * s, Color(0.65, 0.32, 0.12, 0.32 * a), maxf(0.6, 0.8 * s), true)
		ci.draw_line(p + Vector2(-4.2, 6.2) * s, p + Vector2(4.2, 6.2) * s, Color(0.32, 0.18, 0.10, 0.65 * a), maxf(0.8, 1.2 * s), true)
		ci.draw_circle(p + Vector2(0.0, 3.8) * s, 2.5 * s * flick, Color(1.0, 0.96, 0.78, a))

## Bamboo poles, lashings, catwalk planks & ladders round a plot of w by d tiles, as high as the work has come:
## the two near sides with the front corner at 0, 0, or the two far ones with the back corner there.
static func scaffold(ci: CanvasItem, w: int, d: int, high: float, front: bool) -> void:
	if high <= 0.0: return
	var o := Vector2(w, d) * 32.0 if front else Vector2.ZERO
	var o2 := Vector2(w, d) * 32.0
	var at := func(x: float, y: float, z: float) -> Vector2: return House.p3(x - o.x, y - o.y, z)
	var runs: Array = [[Vector2(-3.0, o2.y + 3.0), Vector2(o2.x + 3.0, o2.y + 3.0), maxi(1, w)], [Vector2(o2.x + 3.0, o2.y + 3.0), Vector2(o2.x + 3.0, -3.0), maxi(1, d)]] if front else [[Vector2(-3.0, -3.0), Vector2(o2.x + 3.0, -3.0), maxi(1, w)], [Vector2(-3.0, o2.y + 3.0), Vector2(-3.0, -3.0), maxi(1, d)]]
	var levels := maxi(1, int(high / 22.0))
	var step_z := high / float(levels)
	for r_idx in runs.size():
		var r: Array = runs[r_idx]
		var a: Vector2 = r[0]
		var b: Vector2 = r[1]
		var n: int = r[2]
		# 1. Diagonal bamboo X-braces behind horizontal planks.
		for l in levels:
			var z0 := step_z * float(l)
			var z1 := step_z * float(l + 1)
			for bay in n:
				if (bay + l) % 2 != 0: continue
				var p0 := a.lerp(b, float(bay) / float(n))
				var p1 := a.lerp(b, float(bay + 1) / float(n))
				var q0: Vector2 = at.call(p0.x, p0.y, z0)
				var q1: Vector2 = at.call(p1.x, p1.y, z1)
				ci.draw_line(q0, q1, INK, 2.4)
				ci.draw_line(q0, q1, BAMBOO_B, 1.3)
		# 2. Vertical segmented bamboo uprights (毛竹) rising above the top guardrail, with bamboo nodes (竹节).
		for k in n + 1:
			var p := a.lerp(b, float(k) / float(n))
			var pole_top := high + 9.5 + float((k + r_idx) % 2) * 2.2
			var bot_pt: Vector2 = at.call(p.x, p.y, 0.0)
			var top_pt: Vector2 = at.call(p.x, p.y, pole_top)
			ci.draw_line(bot_pt, top_pt, INK, 3.4)
			ci.draw_line(bot_pt, top_pt, BAMBOO_A if k % 2 == 0 else BAMBOO_B, 1.9)
			var nodes := maxi(1, int(pole_top / 13.0))
			for nd in range(1, nodes):
				var np: Vector2 = at.call(p.x, p.y, float(nd) * 13.0)
				ci.draw_line(np + Vector2(-1.4, 0), np + Vector2(1.4, 0), BAMBOO_NODE, 1.2)
			# Small crimson construction blessing pennant on each of the 4 unique corners (no duplicates).
			var corner_flag := (front and ((r_idx == 0 and (k == 0 or k == n)) or (r_idx == 1 and k == n))) or (not front and r_idx == 0 and k == 0)
			if high >= 44.0 and corner_flag:
				var flag := PackedVector2Array([top_pt + Vector2(0, 1.0), top_pt + Vector2(8.5, 3.2), top_pt + Vector2(0, 6.2)])
				ci.draw_colored_polygon(flag, RED)
				ci.draw_polyline(flag, INK, 0.8)
		# 3. Horizontal catwalk planks (跳板), guardrails & hemp-rope lashings (麻绳绑扎).
		for l in levels:
			var z := step_z * float(l + 1)
			var la: Vector2 = at.call(a.x, a.y, z)
			var lb: Vector2 = at.call(b.x, b.y, z)
			if high > 28.0:
				var ga: Vector2 = at.call(a.x, a.y, z + 7.2)
				var gb: Vector2 = at.call(b.x, b.y, z + 7.2)
				ci.draw_line(ga, gb, INK, 2.2)
				ci.draw_line(ga, gb, BAMBOO_A.darkened(0.08), 1.1)
			ci.draw_line(la + Vector2(0, 1.0), lb + Vector2(0, 1.0), INK, 5.2)
			ci.draw_line(la, lb, PLANK.darkened(0.14 if l % 2 == 1 else 0.0), 3.4)
			ci.draw_line(la + Vector2(0, -1.1), lb + Vector2(0, -1.1), PLANK.lightened(0.18), 1.0)
			for k in n + 1:
				var p := a.lerp(b, float(k) / float(n))
				var lp: Vector2 = at.call(p.x, p.y, z)
				ci.draw_circle(lp, 1.9, INK)
				ci.draw_circle(lp, 1.2, ROPE)
		# 4. Tied bamboo builder's ladder (竹梯) leaning up the first bay of the front south face!
		if front and r_idx == 0 and high >= 16.0:
			var u0 := 0.22 / float(n)
			var u1 := 0.62 / float(n)
			var lp0 := a.lerp(b, u0)
			var lp1 := a.lerp(b, u1)
			var l_top := high + 3.0
			for rail_p: Vector2 in [lp0, lp1]:
				var rb: Vector2 = at.call(rail_p.x, rail_p.y + 4.5, 0.0)
				var rt: Vector2 = at.call(rail_p.x, rail_p.y + 0.5, l_top)
				ci.draw_line(rb, rt, INK, 2.6)
				ci.draw_line(rb, rt, BAMBOO_A.lightened(0.08), 1.4)
			var rungs := maxi(3, int(l_top / 8.5))
			for rg in range(1, rungs):
				var frac := float(rg) / float(rungs)
				var ry := lerpf(4.5, 0.5, frac)
				var rz := l_top * frac
				var r0: Vector2 = at.call(lp0.x, lp0.y + ry, rz)
				var r1: Vector2 = at.call(lp1.x, lp1.y + ry, rz)
				ci.draw_line(r0, r1, INK, 2.2)
				ci.draw_line(r0, r1, BAMBOO_B, 1.1)
	if not front: return
	# Staged building materials neatly stacked beside the front corner: cedar beams, dressed ashlar blocks & mortar bucket.
	Art.oval(ci, Vector2(-12.0, 12.0), Vector2(18.0, 6.5), Color(0, 0, 0, 0.18))
	for k in 4:
		var p0 := Vector2(-24.0 + float(k) * 3.0, 10.0 - float(k) * 2.6)
		var p1 := Vector2(-3.0 + float(k) * 3.0, 16.5 - float(k) * 2.6)
		ci.draw_line(p0, p1, INK, 4.4)
		ci.draw_line(p0, p1, PLANK.lightened(0.05 * k), 2.8)
		ci.draw_circle(p1, 1.4, PLANK.darkened(0.18))
	for k in 3:
		House.box(ci, 8.0 + float(k) * 7.2, 8.5, 0.0, 6.4, 6.2, 4.8, Color("9d9688").lightened(0.04 * k))
	House.box(ci, 11.5, 8.8, 4.8, 6.4, 5.8, 4.5, Color("b2ab9c"))
	var bp := Vector2(-2.0, 21.0)
	Art.oval(ci, bp + Vector2(0, 1.5), Vector2(4.5, 2.0), Color(0, 0, 0, 0.25))
	Art.poly(ci, [bp + Vector2(-3.4, 1.0), bp + Vector2(-4.0, -4.5), bp + Vector2(4.0, -4.5), bp + Vector2(3.4, 1.0)], WorkArt.WOOD, INK, 1.0)
	Art.oval(ci, bp + Vector2(0, -4.5), Vector2(3.8, 1.5), Color("dfd8c4"))

## Two bamboo shafts, crossbars, woven cloth & head bolster, drawn along the ground by whoever carries the wounded.
static func litter(ci: CanvasItem) -> void:
	Art.poly(ci, [Vector2(-28.0, 6.5), Vector2(26.0, -2.5), Vector2(26.0, 4.5), Vector2(-28.0, 13.5)], Color(0, 0, 0, 0.22))
	for y: float in [-4.5, 5.5]:
		var p0 := Vector2(-32.0, y + 3.4)
		var p1 := Vector2(35.0, y - 7.4)
		ci.draw_line(p0, p1, INK, 3.6, true)
		ci.draw_line(p0, p1, WorkArt.WOOD.lightened(0.08), 2.1, true)
		ci.draw_line(p0, p0.lerp(p1, 0.12), Color("4a2d1d"), 2.4, true)
		ci.draw_line(p1.lerp(p0, 0.12), p1, Color("4a2d1d"), 2.4, true)
		for u: float in [0.16, 0.84]:
			ci.draw_circle(p0.lerp(p1, u), 1.4, ROPE)
	ci.draw_line(Vector2(-23.0, -2.5), Vector2(-23.0, 7.5), WorkArt.WOOD.darkened(0.2), 2.2)
	ci.draw_line(Vector2(22.0, -9.5), Vector2(22.0, 0.5), WorkArt.WOOD.darkened(0.2), 2.2)
	Art.poly(ci, [Vector2(-24.0, -1.6), Vector2(22.5, -8.8), Vector2(22.5, 1.2), Vector2(-24.0, 8.4)], Color("dcd2b4"), INK, 1.0)
	ci.draw_line(Vector2(-22.5, 0.0), Vector2(21.0, -7.0), Color("bfb392"), 0.9)
	ci.draw_line(Vector2(-22.5, 6.2), Vector2(21.0, -0.8), Color("bfb392"), 0.9)
	Art.poly(ci, [Vector2(-10.0, -3.5), Vector2(12.0, -7.0), Vector2(12.0, 2.4), Vector2(-10.0, 5.9)], Color("5a7b84"), INK, 0.85)
	ci.draw_line(Vector2(-8.5, -1.2), Vector2(10.5, -4.4), Color("7da0a8"), 1.0)
	# Rolled linen head bolster cushion (枕垫) centered cleanly along the shaft midline.
	Art.oval(ci, Vector2(-19.0, 1.8), Vector2(3.1, 4.2), INK)
	Art.oval(ci, Vector2(-19.0, 1.8), Vector2(2.3, 3.4), Color("efe8d6"))

## What common work looks like in the hands of a master. `level` runs from 1 to 3.
static func master(ci: CanvasItem, a: String, t: float, level: int, tint: Color) -> void:
	if level <= 0: return
	var lvl := mini(level, 3)
	match a:
		"smith":
			var u := fposmod(t - 0.67, 1.0) / 0.52
			if u > 1.0: return
			var anvil := Vector2(25.0, -16.0)
			if u < 0.35:
				var fa := 1.0 - u / 0.35
				ci.draw_circle(anvil, (7.0 + float(lvl) * 3.5) * fa, Color(1.0, 0.72, 0.28, 0.45 * fa))
				ci.draw_circle(anvil, (3.2 + float(lvl) * 1.4) * fa, Color(1.0, 0.96, 0.78, 0.85 * fa))
				if lvl >= 3:
					for ray in 4:
						var rd := Vector2.from_angle(float(ray) * PI * 0.25 + 0.2) * (12.0 * fa)
						ci.draw_line(anvil - rd, anvil + rd, Color(1.0, 0.94, 0.72, 0.75 * fa), 1.3, true)
			var count := 8 * lvl
			for k in count:
				var ang := -PI * (0.04 + 0.92 * fposmod(float(k) * 0.618, 1.0))
				var speed := (20.0 + 13.0 * float(lvl)) * (0.45 + 0.55 * fposmod(float(k) * 0.37, 1.0))
				var v0 := Vector2.from_angle(ang) * speed
				var p := anvil + v0 * u + Vector2(0.0, 30.0 * u * u)
				var vel := (v0 + Vector2(0.0, 60.0 * u)).normalized()
				var tail := (4.5 + float(lvl) * 1.4) * (1.0 - u * 0.65)
				var fade := (1.0 - u) * (1.0 - u * 0.3)
				var col := Color(1.0, clampf(0.95 - 0.55 * u, 0.28, 1.0), clampf(0.68 - 0.58 * u, 0.12, 1.0), fade)
				ci.draw_line(p, p - vel * tail, col, 1.5 if k % 3 == 0 else 1.1, true)
				if u < 0.45 and k % 3 == 0:
					ci.draw_circle(p, 1.1, Color(1.0, 0.98, 0.85, fade))
		"heal":
			var waves := 1 if lvl == 1 else 2
			for w_i in waves:
				var u := fposmod(t + float(w_i) * 0.5, 1.0)
				var r := 18.0 + (15.0 * float(lvl) + 6.0) * u
				var fade := sin(u * PI)
				var pts := PackedVector2Array()
				for k in 37:
					var ang := float(k) * TAU / 36.0
					pts.append(Vector2(cos(ang) * r, sin(ang) * r * 0.5))
				ci.draw_polyline(pts, Color(EMERALD, 0.28 * fade), 4.2, true)
				ci.draw_polyline(pts, Color("c8ffdc", 0.78 * fade), 1.6, true)
				if lvl >= 2:
					for c_i in 4:
						var ca := float(c_i) * PI * 0.5 + u * 0.9
						var cp := Vector2(cos(ca) * r, sin(ca) * r * 0.5)
						ci.draw_circle(cp, 2.0, Color(SILK_GOLD, 0.8 * fade))
			for k in 3 + lvl * 2:
				var mu := fposmod(t + float(k) * 0.23, 1.0)
				var ang := float(k) * 1.9 + mu * 1.5
				var rad := 10.0 + float(k % 3) * 7.0 * float(lvl) * 0.45
				var mp := Vector2(cos(ang) * rad, sin(ang) * rad * 0.45 - mu * 28.0)
				var mf := sin(mu * PI)
				ci.draw_circle(mp, 2.6, Color(EMERALD, 0.25 * mf))
				ci.draw_circle(mp, 1.3, Color("e8fff0" if k % 2 == 0 else "ffeaa0", 0.9 * mf))
		"brew", "cook":
			var base_col := tint.lightened(0.38) if a == "brew" else Color("ffdfa0")
			var strands := 2 + lvl
			for k in strands:
				var u := fposmod(t + float(k) / float(strands), 1.0)
				var fade := smoothstep(0.0, 0.18, u) * (1.0 - smoothstep(0.55, 1.0, u))
				if fade <= 0.01: continue
				var pts := PackedVector2Array()
				for seg in 5:
					var su := clampf(u - float(seg) * 0.055, 0.0, 1.0)
					var sx := 22.0 + sin(su * 7.5 + float(k) * 2.1) * (6.5 + su * 5.0)
					var sy := -24.0 - su * (30.0 + float(lvl) * 6.0)
					pts.append(Vector2(sx, sy))
				ci.draw_polyline(pts, Color(base_col, 0.38 * fade), 2.8, true)
				ci.draw_polyline(pts, Color(1.0, 0.96, 0.86, 0.72 * fade), 1.1, true)
				if lvl >= 2:
					ci.draw_circle(pts[0], 1.5, Color(SILK_GOLD if a == "brew" else Color("fff4cf"), 0.88 * fade))
		"sword", "fist":
			var col := tint.lightened(0.42)
			var arcs := 1 if lvl == 1 else 2
			for a_i in arcs:
				var dir := 1.0 if a_i == 0 else -1.0
				var rad := 21.0 + 4.5 * float(lvl) + float(a_i) * 4.5
				var head := (t * TAU * dir) + float(a_i) * PI
				var span := (1.35 + 0.25 * float(lvl)) * dir
				var segs := 14
				var pts := PackedVector2Array()
				for s_i in segs + 1:
					var frac := float(s_i) / float(segs)
					var ang := head - span * (1.0 - frac)
					pts.append(Vector2(0.0, -24.0) + Vector2(cos(ang) * rad, sin(ang) * rad * 0.72))
				ci.draw_polyline(pts, Color(col, 0.24), 4.6, true)
				for s_i in segs:
					var frac := float(s_i + 1) / float(segs)
					ci.draw_line(pts[s_i], pts[s_i + 1], Color(col.lightened(0.25), 0.72 * frac), 0.7 + 1.8 * frac, true)
				ci.draw_circle(pts[segs], 2.2, Color("f6fffc", 0.9))
			if lvl >= 3:
				# Isometric 2:1 ground martial wind-swirl beneath the grandmaster's feet.
				var wr := 16.0 + 3.5 * sin(t * TAU)
				var gpts := PackedVector2Array()
				for gi in 15:
					var ga := t * TAU + float(gi) * (2.4 / 14.0)
					gpts.append(Vector2(cos(ga) * wr, sin(ga) * wr * 0.48))
				ci.draw_polyline(gpts, Color(col, 0.46), 1.7, true)
		"hoe", "reap", "pick":
			if lvl >= 2:
				var pu := fposmod(t, 1.0)
				var pr := 8.0 + 12.0 * pu
				Art.oval(ci, Vector2(18.0, -1.0), Vector2(pr, pr * 0.45), Color(0.58, 0.92, 0.48, 0.22 * (1.0 - pu)))
			for k in 2 + lvl * 2:
				var u := fposmod(t + float(k) * 0.27, 1.0)
				var fade := sin(u * PI)
				var px := 10.0 + float(k) * 4.5 + sin(u * 5.0 + float(k)) * 3.0
				var py := -2.0 - u * (15.0 + float(lvl) * 4.0)
				var col := Color("a8f078") if k % 2 == 0 else Color("ffe88a")
				ci.draw_circle(Vector2(px, py), 2.4, Color(col, 0.25 * fade))
				ci.draw_circle(Vector2(px, py), 1.3, Color(col, 0.92 * fade))
