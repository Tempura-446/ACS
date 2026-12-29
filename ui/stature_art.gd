class_name StatureArt
## The five forms of a sect 宗门五境, plain first versions: the picture on the page, banners along the main way, and what hangs in the sky over
## a mountain that has become one: cranes, clouds, and at last rocks that float. A picture `stature/N.png` (396 by 150) takes the place of `scene`.

const SCENE := Vector2i(396, 150)
const INK := Color("1d1310")
const FAR := Color("5d7f86")
const NEAR := Color("35564f")
const ROOF := [Color("a98a55"), Color("56707c"), Color("3f7d8c"), Color("2f8f8a"), Color("e0b04a")]
const CLOTH := [Color("b33a2a"), Color("b33a2a"), Color("2f7f86"), Color("d49a34"), Color("7a4aa0")]

## The mountain as one sees it from its foot, in form `n`.
static func scene(ci: CanvasItem, size: Vector2, n: int) -> void:
	var painted := Pictures.find("stature/%d" % n, SCENE)
	if painted:
		ci.draw_texture_rect(painted, Rect2(Vector2.ZERO, size), false)
		return
	var w := size.x
	var h := size.y
	for i in 12: ci.draw_rect(Rect2(0, h * i / 12.0, w, h / 12.0 + 1), Color("d9c79a").lerp(Color("8fb4b2"), 1.0 - i / 11.0))
	ci.draw_circle(Vector2(w * 0.83, h * 0.24), h * 0.11, Color(1.0, 0.95, 0.78, 0.85))
	for k in 2:
		var far := PackedVector2Array([Vector2(0, h)])
		for i in 25: far.append(Vector2(w * i / 24.0, h * (0.5 + 0.13 * k) - h * (0.17 - 0.05 * k) * absf(sin(i * (0.55 + 0.21 * k) + k * 2.0))))
		far.append(Vector2(w, h))
		ci.draw_colored_polygon(far, Color(FAR.lightened(0.25 - 0.13 * k), 0.8))
	# The mountain itself, with a step for every row of houses.
	var top := Vector2(w * 0.46, h * (0.14 + 0.03 * n))
	var side := func(u: float, left: bool) -> Vector2: return Vector2(lerpf(top.x, w * (0.06 if left else 0.9), pow(u, 0.8)), lerpf(top.y, h, u))
	var hill := PackedVector2Array()
	for i in 13: hill.append(side.call(1.0 - i / 12.0, true) + Vector2(0, 3.0 * sin(i * 2.1)))
	for i in 13: hill.append(side.call(i / 12.0, false) + Vector2(0, 3.0 * cos(i * 1.7)))
	ci.draw_colored_polygon(hill, NEAR)
	ci.draw_polyline(hill, INK, 1.6, true)
	for i in 34:
		var u := 0.35 + fposmod(i * 0.381, 0.62)
		var p := (side.call(u, true) as Vector2).lerp(side.call(u, false), fposmod(i * 0.618, 1.0))
		ci.draw_circle(p, 3.4 + i % 3, NEAR.lightened(0.10 + 0.05 * (i % 3)))
	# The way up.
	if n >= 2:
		var way := PackedVector2Array()
		for i in 15: way.append(Vector2(top.x + sin(i * 0.8) * 13.0 * i / 14.0, lerpf(h * 0.99, h * (0.62 - 0.09 * n), 1.0 - i / 14.0)))
		ci.draw_polyline(way, INK, 5.0, true)
		ci.draw_polyline(way, Color("d8cba8"), 3.0, true)
	var rows: int = [1, 2, 3, 4, 5][n - 1]
	for r in rows:
		var u := 0.88 - r * (0.155 if n < 5 else 0.135)
		var many: int = [3, 4, 5, 7, 7][n - 1] - r
		for i in maxi(1, many):
			var x := lerpf((side.call(u, true) as Vector2).x + 16, (side.call(u, false) as Vector2).x - 16, (i + 0.5) / maxi(1, many)) + (7.0 if n == 1 and i % 2 else 0.0)
			hut(ci, Vector2(x, h * u + 6), 0.62 + 0.07 * n if r < rows - 1 else 0.8 + 0.09 * n, ROOF[n - 1].darkened(0.08 * (i % 2)), 1 + int(n >= 4 and i % 3 == 1) + int(n == 5 and r == rows - 1 and i == 1))
	if n >= 2:
		var gate := Vector2(top.x, h * 0.97)
		for x: float in [-11.0, 11.0]: ci.draw_line(gate + Vector2(x, 0), gate + Vector2(x, -17), Color("8f2f22"), 3.4)
		ci.draw_line(gate + Vector2(-16, -17), gate + Vector2(16, -17), INK, 5.5)
		ci.draw_line(gate + Vector2(-15, -17), gate + Vector2(15, -17), ROOF[n - 1], 3.6)
	if n >= 4:
		for i in 9: cloud(ci, Vector2(w * (0.04 + 0.12 * i), h * (0.90 + 0.05 * sin(i * 2.0))), 21.0 + 6.0 * (i % 3), 0.62)
		for i in 3: crane(ci, Vector2(w * (0.2 + 0.09 * i), h * (0.22 + 0.06 * (i % 2))), 5.0)
	if n == 5:
		for x: Array in [[0.16, 0.42, 0.9], [0.73, 0.5, 0.7]]:
			rock(ci, Vector2(w * x[0], h * x[1]), x[2] * 0.42)
		for i in 7: ci.draw_line(top + Vector2(0, -6), top + Vector2.from_angle(-PI * (0.14 + 0.12 * i)) * h * 0.34, Color(1.0, 0.92, 0.6, 0.35), 2.0, true)

static func hut(ci: CanvasItem, at: Vector2, k: float, roof: Color, floors: int) -> void:
	for f in floors:
		var y := at.y - f * 11.0 * k
		var s := k * (1.0 - 0.18 * f)
		ci.draw_rect(Rect2(at.x - 8 * s, y - 8 * k, 16 * s, 8 * k), Color("e6d7b4"))
		ci.draw_rect(Rect2(at.x - 8 * s, y - 8 * k, 16 * s, 8 * k), INK, false, 1.0)
		var r := PackedVector2Array([Vector2(at.x - 14 * s, y - 6.5 * k), Vector2(at.x - 5 * s, y - 14 * k), Vector2(at.x + 5 * s, y - 14 * k), Vector2(at.x + 14 * s, y - 6.5 * k)])
		ci.draw_colored_polygon(r, roof)
		r.append(r[0])
		ci.draw_polyline(r, INK, 1.1, true)

static func cloud(ci: CanvasItem, at: Vector2, r: float, a: float) -> void:
	for i in 4: Art.oval(ci, at + Vector2((i - 1.5) * r * 0.62, -r * 0.16 * (i % 2)), Vector2(r * 0.7, r * 0.34), Color(0.95, 0.97, 0.94, a * 0.6))

static func crane(ci: CanvasItem, at: Vector2, s: float) -> void:
	ci.draw_polyline(PackedVector2Array([at + Vector2(-s * 1.5, -s * 0.6), at + Vector2(-s * 0.5, -s * 0.2), at, at + Vector2(s * 0.5, -s * 0.2), at + Vector2(s * 1.5, -s * 0.6)]), Color("f5f3ea"), 2.0, true)
	ci.draw_line(at, at + Vector2(s * 0.5, s * 0.4), INK, 1.2, true)

## A rock that floats, with grass on it, a pavilion and a thread of water. About 170 wide at `k` = 1.
static func rock(ci: CanvasItem, at: Vector2, k: float) -> void:
	var under := PackedVector2Array()
	for q: Vector2 in [Vector2(-84, 0), Vector2(-60, 24), Vector2(-38, 30), Vector2(-22, 62), Vector2(-4, 88), Vector2(10, 58), Vector2(34, 42), Vector2(58, 20), Vector2(84, 0)]: under.append(at + q * k)
	ci.draw_colored_polygon(under, Color("6f6a66"))
	for i in 5: ci.draw_line(at + Vector2(-52 + i * 25, 6) * k, at + Vector2(-32 + i * 15, 26 + (i % 3) * 13) * k, Color("565250"), 3.0 * k, true)
	under.append(under[0])
	ci.draw_polyline(under, INK, maxf(1.0, 2.0 * k), true)
	Art.oval(ci, at, Vector2(86, 25) * k, INK)
	Art.oval(ci, at, Vector2(84, 23) * k, Color("6fa05e"))
	Art.oval(ci, at + Vector2(-8, -4) * k, Vector2(60, 13) * k, Color("86b56c"))
	ci.draw_line(at + Vector2(46, 15) * k, at + Vector2(47, 104) * k, Color(0.82, 0.94, 0.98, 0.75), 7.0 * k, true)
	ci.draw_line(at + Vector2(46, 15) * k, at + Vector2(47, 104) * k, Color(1, 1, 1, 0.8), 2.6 * k, true)
	for q: Vector2 in [Vector2(-52, -4), Vector2(-40, 5), Vector2(28, -8)]:
		ci.draw_line(at + q * k, at + (q + Vector2(0, -13)) * k, Color("6b4a30"), 3.0 * k)
		ci.draw_circle(at + (q + Vector2(0, -19)) * k, 12 * k, Color("e79bb0"))
		ci.draw_circle(at + (q + Vector2(-4, -22)) * k, 6 * k, Color("f6c3cf"))
	hut(ci, at + Vector2(-4, 2) * k, 2.3 * k, Color("2f8f8a"), 2)

## A long banner on a pole beside the main way. `wave` runs from 0 to 1.
static func pennant(ci: CanvasItem, n: int, wave: float) -> void:
	Art.oval(ci, Vector2(0, 1), Vector2(8, 3.2), Color(0, 0, 0, 0.25))
	ci.draw_line(Vector2.ZERO, Vector2(0, -68), INK, 3.8)
	ci.draw_line(Vector2.ZERO, Vector2(0, -67), WorkArt.WOOD, 2.2)
	ci.draw_line(Vector2(-1, -64), Vector2(15, -64), INK, 2.6)
	ci.draw_circle(Vector2(0, -69), 2.6, WorkArt.GOLD)
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for i in 7:
		var u := i / 6.0
		var x := sin(wave * TAU - u * 3.4) * 2.6 * u
		left.append(Vector2(2 + x, -63 + u * 40))
		right.append(Vector2(14 + x, -63 + u * 40 - (4.0 if i == 6 else 0.0)))
	var tip := PackedVector2Array(left)
	right.reverse()
	tip.append_array(right)
	ci.draw_colored_polygon(tip, CLOTH[n - 1])
	tip.append(tip[0])
	ci.draw_polyline(tip, INK, 1.2, true)
	ci.draw_circle((left[2] + right[4]) / 2.0, 3.6, WorkArt.GOLD)
	ci.draw_circle((left[2] + right[4]) / 2.0, 1.8, CLOTH[n - 1].darkened(0.25))

## Over the roofs, in the slanted space of the valley: `mid` is above the great hall, `wide` how far the houses reach on the screen.
static func sky(ci: CanvasItem, mid: Vector2, wide: float, now: float, n: int, far: bool, soft: Texture2D) -> void:
	if n >= 4:
		for i in 3 if n == 4 else 5:
			var a := now * 0.11 + i * TAU / 5.0
			var at := mid + Vector2(cos(a) * wide * (0.55 + 0.07 * i), sin(a) * wide * 0.2 - 210 - 34 * i)
			TravelArt.bird(ci, "crane", at, -signf(sin(a)) if absf(sin(a)) > 0.05 else 1.0, sin(now * 3.1 + i * 1.7), 17.0, false)
			TravelArt.near_wing(ci, "crane", at, -signf(sin(a)) if absf(sin(a)) > 0.05 else 1.0, sin(now * 3.1 + i * 1.7), 17.0)
	if n >= 5:
		for i in 2:
			rock(ci, mid + Vector2((-0.62 if i == 0 else 0.66) * wide, -0.34 * wide - 250 + 60 * i + sin(now * 0.45 + i * 2.0) * 9.0), 1.25 - 0.3 * i)
	if far and n >= 3:
		# From far away the clouds lie round the mountain like a sea.
		var many := 16 + 6 * n
		for i in many:
			var a := i * TAU / many + sin(now * 0.05 + i) * 0.03
			var r := wide * (0.98 + 0.13 * sin(i * 2.7))
			var s := Vector2(wide * 0.52, wide * 0.22) * (0.8 + 0.3 * absf(sin(i * 1.3)))
			ci.draw_texture_rect(soft, Rect2(mid + Vector2(cos(a) * r, sin(a) * r * 0.56) - s / 2.0, s), false, Color(0.93, 0.96, 0.95, 0.30 + 0.1 * (n - 3)))
