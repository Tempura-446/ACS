class_name LifeArt
## A lived-in mountain 人间烟火, plain first versions: people practising together, lanterns, scaffolding, the litter, and what the skill
## of a master adds to common work. Feet at 0, 0 and hands near 8, -24, as in WorkArt; `t` runs from 0 to 1.

const INK := Color("1d1310")
const PLANK := Color("b98a55")
const RED := Color("c23a26")

static func body(a: String, t: float) -> Transform2D:
	match a:
		"fist": return Transform2D(sin(t * TAU) * 0.07, Vector2(signf(sin(t * TAU)) * smoothstep(0.0, 0.4, absf(sin(t * TAU))) * 2.5, 1.2 * absf(cos(t * TAU))))
		"cheer": return Transform2D(sin(t * TAU) * 0.03, Vector2(0, -1.5 * absf(sin(t * TAU))))
	return Transform2D.IDENTITY

static func draw(ci: CanvasItem, a: String, t: float, tint := Color("e9e2d0")) -> void:
	match a:
		"fist":
			# Horse stance, one fist out, then the other.
			var out := smoothstep(0.0, 0.45, sin(t * TAU))
			var other := smoothstep(0.0, 0.45, -sin(t * TAU))
			for x: Array in [[Vector2(7, -27), Vector2(24, -29), out], [Vector2(-7, -27), Vector2(-24, -29), other]]:
				var hand: Vector2 = (x[0] as Vector2).lerp(x[1], x[2])
				ci.draw_line(x[0], hand, INK, 5.2, true)
				ci.draw_line(x[0], hand, tint.lerp(Color("e9e2d0"), 0.55), 3.4, true)
				ci.draw_circle(hand, 3.0, INK)
				ci.draw_circle(hand, 2.1, WorkArt.SKIN)
				if x[2] > 0.9: ci.draw_arc(hand, 6.0, -0.9 if x[1].x > 0 else PI - 0.9, 0.9 if x[1].x > 0 else PI + 0.9, 8, Color("f4f8f0", 0.7), 1.4, true)
		"cheer":
			lantern(ci, Vector2(17, -30 + sin(t * TAU) * 1.5), 0.8, true)

static func lantern(ci: CanvasItem, at: Vector2, k: float, stick := false) -> void:
	if stick:
		ci.draw_line(Vector2(7, -24), at + Vector2(0, -8 * k), INK, 2.4, true)
		ci.draw_line(Vector2(7, -24), at + Vector2(0, -8 * k), WorkArt.WOOD, 1.3, true)
	Art.oval(ci, at, Vector2(6.6, 6.0) * k, INK)
	Art.oval(ci, at, Vector2(5.6, 5.0) * k, RED)
	Art.oval(ci, at, Vector2(2.6, 4.8) * k, Color("ff8a4a"))
	Art.oval(ci, at, Vector2(1.4, 3.0) * k, Color("ffe39a"))
	for y: float in [-5.4, 5.4]: ci.draw_line(at + Vector2(-2.8, y) * k, at + Vector2(2.8, y) * k, WorkArt.GOLD, 1.8 * k)
	ci.draw_line(at + Vector2(0, 6) * k, at + Vector2(0, 11) * k, WorkArt.GOLD, 1.2)

## A pole with three lanterns on it, put up for one evening.
static func pole(ci: CanvasItem, now: float) -> void:
	Art.oval(ci, Vector2(0, 1), Vector2(9, 3.5), Color(0, 0, 0, 0.25))
	ci.draw_line(Vector2.ZERO, Vector2(0, -62), INK, 4.0)
	ci.draw_line(Vector2.ZERO, Vector2(0, -61), WorkArt.WOOD, 2.4)
	ci.draw_line(Vector2(-14, -56), Vector2(14, -56), INK, 3.0)
	for k in 3: lantern(ci, Vector2(-13 + k * 13, -46 + (k % 2) * 6) + Vector2(sin(now * 1.7 + k) * 0.8, 0), 0.9)

## Lanterns let go into the night, from the square upwards.
static func sky(ci: CanvasItem, from: Vector2, now: float, k: float) -> void:
	for i in 16:
		var u := fposmod(now / 26.0 + i * 0.0625 * 3.0, 1.0)
		var p := from + Vector2(sin(i * 2.4) * 150 + sin(now * 0.5 + i) * 14 + u * 60, cos(i * 1.7) * 60 - u * 430)
		var a := k * smoothstep(0.0, 0.08, u) * (1.0 - smoothstep(0.7, 1.0, u))
		var s := 1.0 - u * 0.45
		ci.draw_circle(p, 13 * s, Color(1.0, 0.66, 0.3, 0.13 * a))
		ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-5, 6) * s, p + Vector2(-6, -5) * s, p + Vector2(0, -9) * s, p + Vector2(6, -5) * s, p + Vector2(5, 6) * s]), Color(1.0, 0.72, 0.38, 0.92 * a))
		ci.draw_circle(p + Vector2(0, 4) * s, 2.4 * s, Color(1.0, 0.94, 0.7, a))

## Bamboo poles and planks round a plot of w by d tiles, as high as the work has come: the two near sides with the front corner at
## 0, 0, or the two far ones with the back corner there.
static func scaffold(ci: CanvasItem, w: int, d: int, high: float, front: bool) -> void:
	var o := Vector2(w, d) * 32.0 if front else Vector2.ZERO
	var o2 := Vector2(w, d) * 32.0
	var at := func(x: float, y: float, z: float) -> Vector2: return House.p3(x - o.x, y - o.y, z)
	var runs := [[Vector2(-3, o2.y + 3), Vector2(o2.x + 3, o2.y + 3), w], [Vector2(o2.x + 3, o2.y + 3), Vector2(o2.x + 3, -3), d]] if front else [[Vector2(-3, -3), Vector2(o2.x + 3, -3), w], [Vector2(-3, o2.y + 3), Vector2(-3, -3), d]]
	var levels := maxi(1, int(high / 24.0))
	for r: Array in runs:
		var a: Vector2 = r[0]
		var b: Vector2 = r[1]
		var n: int = r[2]
		for k in n + 1:
			var p := a.lerp(b, k / float(n))
			ci.draw_line(at.call(p.x, p.y, 0), at.call(p.x, p.y, high + 5), INK, 3.0)
			ci.draw_line(at.call(p.x, p.y, 0), at.call(p.x, p.y, high + 4), Color("c9b45e") if k % 2 else Color("b39c4c"), 1.7)
		for l in levels:
			var z := high * (l + 1) / float(levels)
			ci.draw_line(at.call(a.x, a.y, z), at.call(b.x, b.y, z), INK, 4.4)
			ci.draw_line(at.call(a.x, a.y, z), at.call(b.x, b.y, z), PLANK.darkened(0.12 * (l % 2)), 2.8)
			var p := a.lerp(b, (l % n) / float(n))
			var q := a.lerp(b, (l % n + 1) / float(n))
			ci.draw_line(at.call(p.x, p.y, z - high / levels), at.call(q.x, q.y, z), Color("8f7a3c"), 1.4)
	if not front: return
	# What is still to be put up lies in front of it.
	for k in 4: ci.draw_line(Vector2(-22 + k * 3, 8 - k * 3), Vector2(-2 + k * 3, 14 - k * 3), PLANK.lightened(0.05 * k), 3.0)
	for k in 3: House.box(ci, 8 + k * 7, 8, 0, 6, 6, 5, Color("9c958a"))

## Two shafts and a cloth, drawn along the ground by whoever has them in hand.
static func litter(ci: CanvasItem) -> void:
	for y: float in [-4.0, 5.0]:
		ci.draw_line(Vector2(-30, y + 3), Vector2(34, y - 7), INK, 3.2)
		ci.draw_line(Vector2(-30, y + 3), Vector2(34, y - 7), WorkArt.WOOD, 1.8)
	Art.poly(ci, [Vector2(-24, -1), Vector2(22, -8), Vector2(22, 1), Vector2(-24, 8)], Color("d9ceb0"), INK, 1.0)

## What common work looks like in the hands of a master. `level` runs from 1 to 3.
static func master(ci: CanvasItem, a: String, t: float, level: int, tint: Color) -> void:
	match a:
		"smith":
			var u := fposmod(t - 0.67, 1.0) / 0.5
			if u > 1.0: return
			for k in 7 * level:
				var way := Vector2.from_angle(-PI * (0.06 + 0.88 * fposmod(k * 0.618, 1.0)))
				var far := (18.0 + 13.0 * level) * (0.5 + 0.5 * fposmod(k * 0.37, 1.0))
				var p := Vector2(25, -16) + way * far * u + Vector2(0, 26.0 * u * u)
				ci.draw_line(p, p - way * 5.0 * (1.0 - u), Color(1.0, 0.86 - 0.4 * u, 0.42, 1.0 - u), 1.3, true)
		"heal":
			var pts := PackedVector2Array()
			var r := 20.0 + 14.0 * level * fposmod(t, 1.0)
			for k in 33: pts.append(Vector2(cos(k * TAU / 32) * r, sin(k * TAU / 32) * r * 0.5))
			ci.draw_polyline(pts, Color(0.6, 1.0, 0.74, 0.75 * (1.0 - t)), 2.0, true)
		"brew", "cook":
			for k in 2 * level:
				var u := fposmod(t + k / (2.0 * level), 1.0)
				ci.draw_circle(Vector2(22 + sin(u * 6 + k) * 7, -26 - u * 34), 1.5, Color(tint.lightened(0.4) if a == "brew" else Color("ffe9b0"), 1.0 - u))
		"sword", "fist":
			ci.draw_arc(Vector2(0, -24), 22 + 5 * level, t * TAU, t * TAU + 1.5, 12, Color(tint.lightened(0.4), 0.4), 1.6, true)
		"hoe", "reap", "pick":
			for k in level * 2:
				var u := fposmod(t + k * 0.29, 1.0)
				ci.draw_circle(Vector2(12 + k * 5, -2 - u * 14), 1.4, Color(0.66, 0.95, 0.52, 1.0 - u))
