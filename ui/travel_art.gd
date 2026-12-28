class_name TravelArt
## Whoever is on the road, in motion: walking, riding, rolling, or standing on a sword. Everything is drawn round 0, 0, which is where
## they touch the ground, on about 40 units; `now` is a clock in seconds. Drawn plainly, for Gemini to paint over.
## r: {ride, n (people), left, walk (the master's own journey), robe: [colours]}

const INK := Color("1d1310")
const SKIN := Color("f3d8bc")

static func party(ci: CanvasItem, r: Dictionary, now: float) -> void:
	var face := -1.0 if r.get("left", false) else 1.0
	var robes: Array = r.get("robe", [Color("b83828"), Color("3c6e68"), Color("c9a04e")])
	var glow := Color(1.0, 0.82, 0.36, 0.26) if r.get("walk", false) else Color(0.95, 0.35, 0.22, 0.2)
	ci.draw_circle(Vector2(0, -5), 12.5, glow)
	match r.get("ride", "foot"):
		"horse": for i: int in mini(3, r.n): horse(ci, Vector2(-face * (i * 9 - (mini(3, r.n) - 1) * 4.5), i % 2 * 2.5), face, now + i * 0.21, robes[i % robes.size()])
		"carriage": carriage(ci, face, now, robes[0])
		"sword": for i: int in mini(3, r.n): flier(ci, Vector2(-face * (i * 9 - (mini(3, r.n) - 1) * 4.5), -i % 2 * 5), face, now + i * 0.7, [robes[i % robes.size()]])
		"pair": flier(ci, Vector2.ZERO, face, now, robes.slice(0, 2))
		"roc": carried(ci, "roc", Vector2.ZERO, face, now)
		"crane": for i: int in ceili(mini(4, r.n) / 2.0): carried(ci, "crane", Vector2(-face * i * 15, -i * 6), face, now + i * 0.4)
		_: for i: int in mini(3, r.n): walker(ci, Vector2(-face * (i * 7 - (mini(3, r.n) - 1) * 3.5), i % 2 * 2), face, now + i * 0.17, robes[i % robes.size()])

static func _person(ci: CanvasItem, at: Vector2, face: float, robe: Color, lean := 0.0, blow := 0.0) -> void:
	var top := at + Vector2(face * lean, -9)
	Art.poly(ci, [at + Vector2(-3.0 - (blow if face > 0 else 0.0), 0), at + Vector2(3.0 + (blow if face < 0 else 0.0), 0), top + Vector2(1.9, 0), top + Vector2(-1.9, 0)], robe, INK, 0.8)
	ci.draw_line(at + Vector2(-2.2, -4.5), at + Vector2(2.2, -4.5), robe.lightened(0.45), 1.0, true)
	var head := top + Vector2(face * 0.3, -2.4)
	ci.draw_circle(head, 2.9, INK)
	ci.draw_circle(head + Vector2(face * 0.5, 0.4), 2.0, SKIN)
	ci.draw_circle(head + Vector2(-face * 0.6, -2.7), 1.2, INK)

static func walker(ci: CanvasItem, at: Vector2, face: float, now: float, robe: Color) -> void:
	var s := sin(now * 9.0)
	Art.oval(ci, at + Vector2(0, 1), Vector2(4.6, 1.7), Color(0, 0, 0, 0.32))
	for k: float in [-1.0, 1.0]: ci.draw_line(at + Vector2(k * 0.8, -3), at + Vector2(k * s * 2.6, 0.6), INK, 1.7, true)
	_person(ci, at + Vector2(0, -2.0 - absf(s) * 1.1), face, robe)
	# A bundle on a stick.
	var hand := at + Vector2(-face * 2, -10 - absf(s))
	ci.draw_line(hand + Vector2(face * 3, 3), hand + Vector2(-face * 4, -2), Color("7a5a36"), 1.1, true)
	ci.draw_circle(hand + Vector2(-face * 4.4, -0.6), 1.9, Color("cbb58a"))

static func horse(ci: CanvasItem, at: Vector2, face: float, now: float, robe: Color, rider := true) -> void:
	var t := now * 11.0
	var up := -absf(sin(t * 0.5)) * 1.8
	var hide := Color("7d4a2b") if int(at.y * 2) % 2 == 0 else Color("4d3527")
	Art.oval(ci, at + Vector2(0, 1), Vector2(8, 2.0), Color(0, 0, 0, 0.32))
	# Dust behind the hooves.
	for k in 3:
		var u := fposmod(now * 1.7 + k / 3.0, 1.0)
		ci.draw_circle(at + Vector2(-face * (6 + u * 9), -u * 3), 1.2 + u * 1.8, Color(0.85, 0.76, 0.58, 0.45 * (1 - u)))
	for k in 4:
		var root := at + Vector2(face * [-4.6, -3.4, 3.2, 4.4][k], -5 + up)
		var a := sin(t + [0.0, 0.7, 2.4, 3.1][k]) * 0.85
		var knee := root + Vector2(sin(a) * 2.7, 2.6)
		var hoof := knee + Vector2(sin(a - face * 0.6) * 2.6, 2.7)
		ci.draw_polyline([root, knee, hoof], INK, 2.4, true)
		ci.draw_polyline([root, knee, hoof], hide.darkened(0.15 if k % 2 else 0.0), 1.3, true)
	var body := at + Vector2(0, -7 + up)
	var wave := sin(t * 0.8) * 1.6
	ci.draw_polyline([body + Vector2(-face * 6, -1), body + Vector2(-face * 9, -1.5 + wave), body + Vector2(-face * 12, 1 + wave)], INK, 2.2, true)
	Art.oval(ci, body, Vector2(7.2, 3.6), INK)
	Art.oval(ci, body, Vector2(6.4, 2.9), hide)
	var nod := sin(t * 0.5) * 0.9
	Art.poly(ci, [body + Vector2(face * 3.4, -2.2), body + Vector2(face * 6.4, 0.4), body + Vector2(face * 9.4, -5.6 + nod), body + Vector2(face * 7.2, -7.4 + nod)], hide, INK, 0.8)
	Art.poly(ci, [body + Vector2(face * 7.0, -7.8 + nod), body + Vector2(face * 8.6, -8.4 + nod), body + Vector2(face * 12.4, -4.6 + nod), body + Vector2(face * 11.0, -3.6 + nod)], hide, INK, 0.8)
	ci.draw_polyline([body + Vector2(face * 7.2, -8.4 + nod), body + Vector2(face * 4.6, -5.0), body + Vector2(face * 2.8, -2.4)], INK, 1.8, true)
	if rider: _person(ci, body + Vector2(-face * 0.4, -1.6), face, robe, 1.2, 1.8)

static func carriage(ci: CanvasItem, face: float, now: float, robe: Color) -> void:
	horse(ci, Vector2(face * 10, 0), face, now, robe, false)
	var jolt := sin(now * 13.0) * 0.45
	var c := Vector2(-face * 6, -5 + jolt)
	Art.oval(ci, Vector2(-face * 6, 1), Vector2(9.5, 2.2), Color(0, 0, 0, 0.32))
	ci.draw_line(c + Vector2(face * 6, 0), Vector2(face * 11, -7), Color("6b4a2c"), 1.4, true)
	Art.poly(ci, [c + Vector2(-7.4, 0), c + Vector2(7.4, 0), c + Vector2(6.8, -9), c + Vector2(-6.8, -9)], Color("7c2f24"), INK, 0.9)
	Art.poly(ci, [c + Vector2(-2.8, -1.6), c + Vector2(2.8, -1.6), c + Vector2(2.8, -7.6), c + Vector2(-2.8, -7.6)], Color("f0c966"), INK, 0.7)
	for x: float in [-1.0, 1.0]: ci.draw_line(c + Vector2(x, -1.6), c + Vector2(x, -7.6), Color("7a4b24"), 0.7, true)
	Art.poly(ci, [c + Vector2(-10, -8.4), c + Vector2(-5, -13), c + Vector2(5, -13), c + Vector2(10, -8.4)], Color("2e6e78"), INK, 0.9)
	ci.draw_line(c + Vector2(-9, -8.8), c + Vector2(9, -8.8), Look.GOLD, 0.9, true)
	for side: float in [-1.0, 1.0]:
		var swing := sin(now * 6.0 + side) * 0.7
		ci.draw_circle(c + Vector2(side * 8.6 + swing, -6.4), 1.3, Look.CINNABAR)
	for x: float in [-4.6, 4.6]:
		var hub := Vector2(c.x + x, -2.6)
		ci.draw_circle(hub, 4.0, INK)
		ci.draw_circle(hub, 3.0, Color("b98d56"))
		for k in 4: ci.draw_line(hub, hub + Vector2.from_angle(face * now * 9.0 + k * TAU / 4) * 3.4, INK, 0.8, true)
		ci.draw_circle(hub, 0.9, Look.GOLD)

## One blade in the air, with one or two people on it. The shadow stays on the ground.
static func flier(ci: CanvasItem, at: Vector2, face: float, now: float, robes: Array) -> void:
	Art.oval(ci, at + Vector2(0, 2), Vector2(6, 1.8), Color(0, 0, 0, 0.22))
	var c := at + Vector2(0, -12 + sin(now * 2.6) * 1.6)
	var tilt := face * (0.10 + sin(now * 1.7) * 0.05)
	streaks(ci, c, face, now, 1.0)
	blade(ci, c, face, tilt, 12.0)
	var n := robes.size()
	for i in n:
		var x := -face * (i * 6.5 - (n - 1) * 3.2)
		_person(ci, c + Vector2(x, x * tan(tilt) - 0.8), face, robes[i], 1.0, 2.4 + sin(now * 8.0 + i) * 1.1)

## The wind a flying blade leaves behind.
static func streaks(ci: CanvasItem, c: Vector2, face: float, now: float, size: float) -> void:
	for k in 4:
		var u := fposmod(now * 1.5 + k * 0.27, 1.0)
		var from := c + Vector2(-face * (8 + u * 15), [-3.5, 0.6, 2.8, -7.0][k]) * size
		ci.draw_line(from, from + Vector2(-face * (4 + 5 * u), 0.6) * size, Color(0.75, 0.95, 1.0, 0.75 * (1 - u)), 1.2 * size, true)

static func blade(ci: CanvasItem, c: Vector2, face: float, tilt: float, long: float) -> void:
	var on := Vector2(face, 0).rotated(tilt)
	var up := on.orthogonal() * face
	var k := long / 12.0
	ci.draw_line(c - on * long, c + on * long, Color(0.55, 0.9, 1.0, 0.35), 6.0 * k, true)
	Art.poly(ci, [c - on * long * 0.55 + up * 1.6 * k, c + on * long * 0.75 + up * 1.4 * k, c + on * long * 1.1, c + on * long * 0.75 - up * 1.4 * k, c - on * long * 0.55 - up * 1.6 * k], Color("dff3f6"), INK, 0.8 * k)
	ci.draw_line(c - on * long * 0.5, c + on * long * 0.95, Color("8fc4cf"), 0.7 * k, true)
	ci.draw_line(c - on * long * 0.58 + up * 3.4 * k, c - on * long * 0.58 - up * 3.4 * k, Look.GOLD, 1.9 * k, true)
	ci.draw_line(c - on * long * 0.62, c - on * long * 0.98, Color("5c3420"), 2.2 * k, true)
	ci.draw_line(c - on * long, c - on * long * 1.35 - up * 1.5 * k, Look.CINNABAR, 1.2 * k, true)

## A great bird, seen from the side: `flap` from -1 (wings down) to 1 (wings up), `long` half its length. On the ground its wings are folded.
static func bird(ci: CanvasItem, kind: String, c: Vector2, face: float, flap: float, long: float, down := false) -> void:
	var k := long / 30.0
	var roc := kind == "roc"
	var body := Color("b9793a") if roc else Color("f4f3ea")
	var dark := Color("6b3f1e") if roc else Color("2b3038")
	var pale := Color("e8bf78") if roc else Color("dfe6e4")
	var at := func(x: float, y: float) -> Vector2: return c + Vector2(x * face, y) * k
	var line := maxf(0.8, 1.1 * k)
	if down:
		for s: float in [-3.0, 4.0]:
			if roc: Art.oval(ci, at.call(s, 9), Vector2(3.4, 5.5) * k, body.darkened(0.12))
			ci.draw_line(at.call(s, 6), at.call(s + 1, 20), dark if not roc else Color("d9a441"), 1.8 * k, true)
			ci.draw_line(at.call(s + 1, 20), at.call(s + 6, 20.5), dark if not roc else Color("d9a441"), 1.6 * k, true)
	else:
		for s: float in [1.5, 4.0]: ci.draw_line(at.call(-14, s), at.call(-33, s + 3), dark if not roc else Color("d9a441"), 1.6 * k, true)
	# The far wing, the tail, the body, the neck and the head.
	if not down: _wing(ci, at, flap * 0.85, 0.82, body.darkened(0.22), dark.darkened(0.15), pale.darkened(0.2), line)
	for i in 4: Art.poly(ci, [at.call(-14, -3), at.call(-14, 3), at.call(-29 - i % 2 * 4, 6 - i * 3.6), at.call(-30 - i % 2 * 4, 3 - i * 3.6)], dark if i % 2 == 0 else body, INK, line * 0.7)
	Art.oval(ci, at.call(0, 0), Vector2(18, 8.6) * k, INK)
	Art.oval(ci, at.call(0, 0), Vector2(17, 7.6) * k, body)
	Art.oval(ci, at.call(1, 3), Vector2(13, 4) * k, pale)
	var bend: Vector2 = at.call(20, -9 if down else -4)
	var head: Vector2 = at.call(23, -21) if down else at.call(33, -8)
	ci.draw_polyline([at.call(12, -2), bend, head], INK, (9.0 if roc else 6.2) * k, true)
	ci.draw_polyline([at.call(12, -2), bend, head], body if roc else dark, (7.2 if roc else 4.4) * k, true)
	ci.draw_circle(head, (6.2 if roc else 4.6) * k, INK)
	ci.draw_circle(head, (5.3 if roc else 3.8) * k, body)
	if roc:
		Art.poly(ci, [head + Vector2(3 * face, -3.4) * k, head + Vector2(10 * face, -1.6) * k, head + Vector2(12.5 * face, 2) * k, head + Vector2(11.4 * face, 6) * k, head + Vector2(8.6 * face, 2.6) * k, head + Vector2(3 * face, 3) * k], Color("e2b24a"), INK, line * 0.7)
		ci.draw_line(head + Vector2(-1 * face, -3.2) * k, head + Vector2(4 * face, -1.7) * k, INK, 1.5 * k, true)
	else: Art.poly(ci, [head + Vector2(3 * face, -1.6) * k, head + Vector2(15 * face, 1.4) * k, head + Vector2(3 * face, 2.2) * k], Color("e2b24a"), INK, line * 0.7)
	if roc: for i in 3: ci.draw_line(head + Vector2(-2 * face, -4) * k, head + Vector2((-9 - i * 2) * face, -8 + i * 3.6) * k, Look.GOLD, 1.8 * k, true)
	else: Art.oval(ci, head + Vector2(0, -3) * k, Vector2(3.2, 1.8) * k, Look.CINNABAR)
	ci.draw_circle(head + Vector2(1.6 * face, -0.8) * k, 1.0 * k, INK)
	_cabin(ci, at, k, roc, line)
	# Folded wings: three rows of feathers along the flank.
	if down:
		for i in 5: _feather(ci, at, Vector2(-4 - i * 1.5, 4 - i * 1.9), Vector2(-1, 0.10), 23, 2.4, dark, line)
		for i in 5: _feather(ci, at, Vector2(4 - i, 4.4 - i * 2.1), Vector2(-1, 0.14).normalized(), 17, 2.3, body.darkened(0.08), line * 0.8)
		for i in 4: _feather(ci, at, Vector2(9 - i, 3.6 - i * 2.2), Vector2(-1, 0.2).normalized(), 10, 2.2, pale, line * 0.6)

## Where the riders sit, out of the wind 轿厢: a small house with a tiled roof on the roc, a curtained chair on the crane.
static func _cabin(ci: CanvasItem, at: Callable, k: float, roc: bool, line: float) -> void:
	var a := -16.0 if roc else -8.0
	var b := 12.0 if roc else 8.0
	var top := -23.0 if roc else -20.0
	var wall := Color("9c3a2a") if roc else Color("8d5a34")
	# Straps round the body, the floor, the walls.
	for x: float in [a + 4, b - 4]: ci.draw_line(at.call(x, -6), at.call(x, 7), Color("5c2a1c"), 1.7 * k, true)
	Art.poly(ci, [at.call(a - 2, -8), at.call(b + 2, -8), at.call(b, -4.5), at.call(a, -4.5)], Color("6e3c22"), INK, line * 0.7)
	Art.poly(ci, [at.call(a, top), at.call(b, top), at.call(b, -8), at.call(a, -8)], wall, INK, line * 0.7)
	# Windows with a light behind the paper, or a curtain.
	var n := 4 if roc else 1
	var wide := (b - a) / n
	for i in n:
		var x := a + wide * i + wide * 0.16
		var e := x + wide * 0.68
		Art.poly(ci, [at.call(x, top + 3), at.call(e, top + 3), at.call(e, -10.5), at.call(x, -10.5)], Color("ffd98a") if roc else Color("c94a3a"), Color("5c2a1c"), line * 0.6)
		if roc:
			ci.draw_line(at.call((x + e) / 2, top + 3), at.call((x + e) / 2, -10.5), Color("8a4a26"), 0.7 * k, true)
			ci.draw_line(at.call(x, (top - 7.5) / 2), at.call(e, (top - 7.5) / 2), Color("8a4a26"), 0.7 * k, true)
		else: for q in 3: ci.draw_line(at.call(x + 2.2 + q * 2.8, top + 3.5), at.call(x + 2.0 + q * 2.8, -11), Color("8d2a22"), 0.8 * k, true)
	for x: float in [a, b]: ci.draw_line(at.call(x, top), at.call(x, -8), Look.GOLD, 1.1 * k, true)
	# The roof, with its corners turned up.
	var h := 9.0 if roc else 7.0
	var tile := Color("2f6b62") if roc else Color("35506e")
	Art.poly(ci, [at.call(a - 6, top - 1.5), at.call(a - 1, top - 2.6), at.call(a + 4, top - h), at.call(b - 4, top - h), at.call(b + 1, top - 2.6), at.call(b + 6, top - 1.5), at.call(b + 1, top + 1), at.call(a - 1, top + 1)], tile, INK, line * 0.8)
	for i in (7 if roc else 4):
		var u := (i + 0.5) / (7.0 if roc else 4.0)
		ci.draw_line(at.call(lerpf(a + 4, b - 4, u), top - h + 0.8), at.call(lerpf(a - 1, b + 1, u), top), tile.lightened(0.22), 0.8 * k, true)
	ci.draw_line(at.call(a + 4, top - h), at.call(b - 4, top - h), Look.GOLD, 1.8 * k, true)
	for x: float in ([a - 5, b + 5] if roc else [b + 5]):
		ci.draw_line(at.call(x, top - 1), at.call(x, top + 3), Color("5c2a1c"), 0.7 * k, true)
		Art.oval(ci, at.call(x, top + 5), Vector2(1.8, 2.4) * k, Color("e0502e"))

## The near wing goes over the cabin's wall, so it is drawn by itself after it.
static func near_wing(ci: CanvasItem, kind: String, c: Vector2, face: float, flap: float, long: float) -> void:
	var k := long / 30.0
	var roc := kind == "roc"
	_wing(ci, func(x: float, y: float) -> Vector2: return c + Vector2(x * face, y) * k, flap, 1.0, Color("b9793a") if roc else Color("f4f3ea"), Color("6b3f1e") if roc else Color("2b3038"), Color("e8bf78") if roc else Color("dfe6e4"), maxf(0.8, 1.1 * k))

static func _wing(ci: CanvasItem, at: Callable, flap: float, size: float, body: Color, dark: Color, pale: Color, line: float) -> void:
	# The leading edge is a bow from the shoulder over the wrist to the tip; every feather hangs from it, so the wing folds like a fan.
	var root := Vector2(9, -2)
	var wrist := root + Vector2(4 - 5 * absf(flap), -24 * flap - 3) * size
	var tip := root + Vector2(-15, -47 * flap + 3 * (1 - absf(flap))) * size
	var edge := PackedVector2Array()
	for i in 13:
		var u := i / 12.0
		edge.append(root * (1 - u) * (1 - u) + wrist * 2 * u * (1 - u) + tip * u * u)
	var on := func(u: float) -> Vector2: return edge[clampi(roundi(u * 12), 0, 12)]
	for i in range(12, -1, -1):
		var u := i / 12.0
		var way := Vector2(-1, 0.42 - 0.75 * flap * u * u).normalized()
		_feather(ci, at, on.call(u), way, lerpf(17, 27, u) * size, 3.1 * size, dark if u > 0.45 else body.darkened(0.16), line)
	for i in range(11, -1, -1):
		var u := i / 12.0
		_feather(ci, at, on.call(u), Vector2(-1, 0.5 - 0.6 * flap * u).normalized(), lerpf(12, 15, u) * size, 2.9 * size, body, line * 0.8)
	for i in range(10, -1, -1):
		var u := i / 12.0
		_feather(ci, at, on.call(u), Vector2(-1, 0.6 - 0.5 * flap * u).normalized(), 7.5 * size, 2.6 * size, pale, 0.0)
	var pts := PackedVector2Array()
	for p: Vector2 in edge: pts.append(at.call(p.x, p.y))
	ci.draw_polyline(pts, INK, line * 4.6 * size, true)
	ci.draw_polyline(pts, body.lightened(0.12), line * 2.9 * size, true)

static func _feather(ci: CanvasItem, at: Callable, from: Vector2, way: Vector2, long: float, wide: float, col: Color, line: float) -> void:
	var side := way.orthogonal() * wide
	var pts := []
	for q: Array in [[0.0, 0.7], [0.75, 1.0], [0.95, 0.55], [1.0, 0.0], [0.95, -0.55], [0.75, -1.0], [0.0, -0.7]]:
		var p: Vector2 = from + way * long * q[0] + side * q[1]
		pts.append(at.call(p.x, p.y))
	Art.poly(ci, pts, col, INK if line > 0 else Color(col, 0), maxf(line, 0.1) * 0.6)

## A bird with its cabin on the wide map.
static func carried(ci: CanvasItem, kind: String, at: Vector2, face: float, now: float) -> void:
	var roc := kind == "roc"
	var long := 17.0 if roc else 12.0
	Art.oval(ci, at + Vector2(0, 3), Vector2(long * 0.6, 2.2), Color(0, 0, 0, 0.22))
	var c := at + Vector2(0, -15 + sin(now * 3.0) * 1.8)
	var flap := sin(now * (5.0 if roc else 7.0))
	bird(ci, kind, c, face, flap, long)
	near_wing(ci, kind, c, face, flap, long)

## The small flag of a relay station beside a place on the wide map.
static func post(ci: CanvasItem, now: float) -> void:
	var at := Vector2(-15, 3)
	ci.draw_line(at, at + Vector2(0, -17), INK, 2.4, true)
	ci.draw_line(at, at + Vector2(0, -17), Color("7d4d2c"), 1.4, true)
	var w := sin(now * 3.0) * 1.2
	Art.poly(ci, [at + Vector2(0, -17), at + Vector2(-10, -16 + w), at + Vector2(-7.5, -13 + w), at + Vector2(-10, -10 + w), at + Vector2(0, -10)], Color("a8322a"), Color("e3b85c"), 0.8)
