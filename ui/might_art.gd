class_name MightArt
## How the great powers look on the valley 大神通. A plain first version: `burst` is the moment itself, `lasting` what stays while
## it works, `scar` what is left on the ground, `banner` the writing that fills the screen. Everything is in the slanted space
## of the valley, with `u` from 0 to 1.

const LONG := {"giant": 1.4, "swords": 2.0, "beans": 1.0, "sleeve": 1.3, "stars": 1.5, "ice": 1.6, "skyfire": 1.8, "mountain": 1.8, "flowers": 2.6, "double": 1.2, "return": 2.6, "gold": 1.6, "road": 1.8, "sun": 2.8}
const BLADE := Color("eef4ff")
const GOLD := Color("ffd873")

static func _r(i: int, k: int) -> float: return fposmod(sin(i * 127.1 + k * 311.7) * 43758.5453, 1.0)

static func _ring(ci: CanvasItem, at: Vector2, wide: float, col: Color, w := 3.0) -> void:
	var pts := PackedVector2Array()
	for i in 41: pts.append(at + Vector2.from_angle(i * TAU / 40) * Vector2(1, 0.5) * wide)
	ci.draw_polyline(pts, col, w, true)

## A straight sword, point down.
static func _sword(ci: CanvasItem, tip: Vector2, k: float, a: float, ink: Color) -> void:
	var q := func(x: float, y: float) -> Vector2: return tip + Vector2(x, y) * k
	ci.draw_colored_polygon(PackedVector2Array([q.call(0, 4), q.call(-6.5, -8), q.call(-6.5, -46), q.call(6.5, -46), q.call(6.5, -8)]), Color(ink, 0.35 * a))
	ci.draw_colored_polygon(PackedVector2Array([q.call(0, 0), q.call(-3.4, -8), q.call(-3.4, -44), q.call(3.4, -44), q.call(3.4, -8)]), Color(BLADE, a))
	ci.draw_colored_polygon(PackedVector2Array([q.call(0, 0), q.call(0, -44), q.call(3.4, -44), q.call(3.4, -8)]), Color(0.62, 0.7, 0.82, a))
	ci.draw_colored_polygon(PackedVector2Array([q.call(-9, -44), q.call(-7, -48), q.call(7, -48), q.call(9, -44)]), Color(GOLD, a))
	ci.draw_line(q.call(0, -48), q.call(0, -60), Color(0.42, 0.14, 0.12, a), 3.6 * k)
	ci.draw_circle(q.call(0, -62), 2.8 * k, Color(GOLD, a))

static func _glow(ci: CanvasItem, tex: Texture2D, at: Vector2, wide: Vector2, col: Color) -> void:
	ci.draw_texture_rect(tex, Rect2(at - wide / 2, wide), false, col)

static func burst(ci: CanvasItem, tex: Texture2D, k: String, at: Vector2, to: Vector2, u: float, foe: bool) -> void:
	var a := clampf(minf(u * 6, (1 - u) * 3), 0, 1)
	var ink := WarLight.ink(Might.LIST[k].el, foe)
	match k:
		"swords":
			# They rise together, stand still for a breath, and come down.
			for i in 46:
				var x := (_r(i, 1) - 0.5) * 620
				var y := (_r(i, 2) - 0.5) * 300
				var up := smoothstep(0.0, 0.3, u)
				var down := clampf((u - 0.46 - _r(i, 3) * 0.2) / 0.16, 0, 1)
				if down >= 1: continue
				var tip := at + Vector2(x, y - (260 + _r(i, 4) * 90) * up * (1 - down * down))
				if down > 0: ci.draw_colored_polygon(PackedVector2Array([tip + Vector2(-5, -40), tip + Vector2(0, -260), tip + Vector2(5, -40), tip]), Color(ink, 0.4 * a))
				_sword(ci, tip, 1.0 + 0.5 * _r(i, 5), a, ink)
			var hit := clampf((u - 0.6) / 0.4, 0, 1)
			if hit > 0: for i in 3: _ring(ci, at, 330 * sqrt(clampf(hit * 1.4 - i * 0.2, 0, 1)), Color(GOLD, (1 - hit) * 0.8), 5 - i)
		"giant", "stars":
			for i in 3: _ring(ci, at, 60 + 300 * fposmod(u + i / 3.0, 1.0), Color(ink, a * (1 - fposmod(u + i / 3.0, 1.0))), 5)
			_glow(ci, tex, at - Vector2(0, 80), Vector2(260, 420), Color(ink, 0.5 * a))
			if k == "stars": for i in 7:
				var p := at + Vector2.from_angle(i * TAU / 7 + u * 5) * Vector2(1, 0.5) * 130 - Vector2(0, 110)
				ci.draw_circle(p, 5, Color(BLADE, a))
				ci.draw_line(p, at + Vector2.from_angle((i + 1) * TAU / 7 + u * 5) * Vector2(1, 0.5) * 130 - Vector2(0, 110), Color(BLADE, 0.4 * a), 1.4)
		"beans", "double": for i in 14:
			var p := at + Vector2.from_angle(i * TAU / 14) * Vector2(1, 0.5) * 90 * sqrt(u) - Vector2(0, sin(u * PI) * 50)
			ci.draw_circle(p, 9 * (1 - u) + 2, Color(ink, a))
		"sleeve":
			# A wide sleeve comes out of the air over them, swallows, and is drawn in again.
			var open := sin(minf(1, u * 2.2) * PI * 0.5) * (1 - smoothstep(0.62, 0.95, u))
			var from := at - Vector2(0, 62)
			var mouth := to - Vector2(0, 44)
			var way := (mouth - from).normalized()
			var side := way.orthogonal()
			var tip := from.lerp(mouth, open)
			var bow := Vector2(0, -70 * open)
			var one := PackedVector2Array()
			var two := PackedVector2Array()
			for i in 17:
				var t := i / 16.0
				var c := from.lerp(tip, t) + bow * sin(t * PI)
				var w := lerpf(7, 62, t * t) * open + sin(t * 9 - u * 16) * 4 * t
				one.append(c + side * w)
				two.append(c - side * w)
			var cloth := one.duplicate()
			var back := two.duplicate()
			back.reverse()
			cloth.append_array(back)
			if open > 0.08:
				ci.draw_colored_polygon(cloth, Color(Color("1d2f52"), 0.93 * a))
				for k_ in 5:
					var fold := PackedVector2Array()
					for i in 17: fold.append(one[i].lerp(two[i], (k_ + 0.5) / 5.0))
					ci.draw_polyline(fold, Color(Color("5f86c8") if k_ % 2 else Color("0e1830"), 0.6 * a), 2, true)
				ci.draw_polyline(one, Color(GOLD, a), 2.5, true)
				ci.draw_polyline(two, Color(GOLD, a), 2.5, true)
				ci.draw_set_transform(tip, way.angle(), Vector2(0.34, 1))
				ci.draw_circle(Vector2.ZERO, 62 * open, Color(GOLD, a))
				ci.draw_circle(Vector2.ZERO, 56 * open, Color(0.02, 0.02, 0.08, a))
				for i in 12: ci.draw_circle(Vector2.from_angle(i * 2.4 + u * 9) * 46 * open * _r(i, 1), 2.4, Color(1, 1, 1, 0.8 * a))
				ci.draw_set_transform(Vector2.ZERO)
		"ice":
			_glow(ci, tex, at, Vector2(1500, 760) * sqrt(u), Color(0.72, 0.9, 1, 0.55 * a))
			for i in 22:
				var p := at + Vector2.from_angle(i * 2.4) * Vector2(1, 0.5) * (40 + i * 20)
				if u * 520 < 40 + i * 20: continue
				var high := 34 + _r(i, 1) * 44
				ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-9, 0), p + Vector2(0, -high), p + Vector2(8, 1)]), Color(0.8, 0.95, 1, 0.85 * a))
				ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -high), p + Vector2(8, 1), p + Vector2(1, 3)]), Color(0.5, 0.75, 0.95, 0.85 * a))
		"skyfire":
			var fall := clampf(u / 0.45, 0, 1)
			var p := to - Vector2(-160, 460) * (1 - fall * fall)
			if fall < 1:
				for i in 9: ci.draw_circle(p - Vector2(-160, 460).normalized() * i * 17, 26 - i * 2.6, Color(ink.lerp(GOLD, 0.5 - i * 0.05), 0.8 - i * 0.08))
			else:
				var v := (u - 0.45) / 0.55
				_glow(ci, tex, to, Vector2(620, 360) * sqrt(v), Color(1, 0.62, 0.25, 0.9 * (1 - v)))
				_ring(ci, to, 260 * sqrt(v), Color(GOLD, 1 - v), 6)
		"mountain":
			for i in 40:
				var p := to + Vector2((_r(i, 1) - 0.5) * 320, (_r(i, 2) - 0.5) * 160)
				ci.draw_circle(p - Vector2(0, u * (60 + 90 * _r(i, 3))), 8 + 22 * u * _r(i, 4), Color(0.72, 0.64, 0.5, 0.45 * a))
		"flowers":
			for i in 90:
				var p := at + Vector2((_r(i, 1) - 0.5) * 1300, (_r(i, 2) - 0.5) * 760 - 120 * (1 - u))
				p.x += sin(u * 7 + i) * 26
				ci.draw_set_transform(p, u * 6 + i, Vector2(1, 0.5))
				ci.draw_circle(Vector2.ZERO, 5.5, Color(Color("ffb7cf") if i % 3 else Color("fff2d6"), a))
			ci.draw_set_transform(Vector2.ZERO)
		"return":
			_glow(ci, tex, at - Vector2(0, 140), Vector2(120, 520), Color(1, 0.96, 0.8, 0.8 * a))
			for i in 24: ci.draw_circle(at + Vector2(sin(i * 2.1 + u * 4) * 46, -u * 260 * _r(i, 1) - 10), 3, Color(0.7, 1, 0.75, a))
		"gold": for i in 36:
			var p := at + Vector2((_r(i, 1) - 0.5) * 220, -absf(sin((u + _r(i, 2) * 0.4) * PI)) * (60 + 110 * _r(i, 3)))
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -6), p + Vector2(5, 0), p + Vector2(0, 6), p + Vector2(-5, 0)]), Color(GOLD.lerp(Color("9fe6c8"), _r(i, 4)), a))
		"road": for i in 6:
			var t := clampf(u * 1.6 - i * 0.08, 0, 1)
			var pts := PackedVector2Array()
			for j in 24: pts.append(at + Vector2(-900 + 1800 * t * j / 23.0, -60 - i * 11 - sin(j / 23.0 * t * PI) * 170))
			ci.draw_polyline(pts, Color(GOLD, a * (0.9 - i * 0.13)), 5 - i * 0.6, true)
		"sun":
			var p := at + Vector2(cos(PI * (0.12 + 0.76 * u)) * 420, -sin(PI * (0.12 + 0.76 * u)) * 380)
			_glow(ci, tex, p, Vector2(520, 520), Color(1, 0.8, 0.45, 0.9 * a))
			ci.draw_circle(p, 44, Color(1, 0.94, 0.76, a))
			_glow(ci, tex, at, Vector2(1900, 1100), Color(1, 0.84, 0.5, 0.35 * a))

## Two powers against each other: a line of light with a knot in the middle that both push at.
static func clash(ci: CanvasItem, tex: Texture2D, a: Vector2, b: Vector2, one: String, two: String, u: float) -> void:
	var mid := a.lerp(b, 0.5 + 0.12 * sin(u * 22))
	var k := clampf(minf(u * 6, (1 - u) * 3), 0, 1)
	for i in 3:
		ci.draw_line(a, mid, Color(WarLight.ink(one), k * 0.5), 16 - i * 6, true)
		ci.draw_line(b, mid, Color(WarLight.ink(two, true), k * 0.5), 16 - i * 6, true)
	_glow(ci, tex, mid, Vector2(220, 220) * (1 + 0.3 * sin(u * 40)), Color(1, 1, 0.9, k))
	_ring(ci, mid, 50 + 240 * u, Color(1, 1, 0.9, 1 - u), 4)

## Someone draws a great power together: the light of the whole valley runs to them. `u` is how far they are.
static func gather(ci: CanvasItem, tex: Texture2D, at: Vector2, el: String, u: float, now: float) -> void:
	var ink := WarLight.ink(el, true)
	_glow(ci, tex, at - Vector2(0, 60), Vector2(130, 180) * (0.7 + u), Color(ink, 0.35 + 0.4 * u))
	for i in 18:
		var t := fposmod(now * 0.9 + _r(i, 1), 1.0)
		var way := Vector2.from_angle(i * 2.4) * Vector2(1, 0.55)
		ci.draw_line(at + way * 150 * (1 - t) - Vector2(0, 30), at + way * 150 * (1 - minf(1, t + 0.12)) - Vector2(0, 30), Color(ink.lightened(0.3), t), 2.4)
	_ring(ci, at, 46, Color(ink, 0.4), 3)
	var pts := PackedVector2Array()
	for i in 41: if i / 40.0 <= u: pts.append(at + Vector2.from_angle(i * TAU / 40 - PI / 2) * Vector2(1, 0.5) * 46)
	if pts.size() > 1: ci.draw_polyline(pts, ink.lightened(0.4), 6, true)

static func burning(ci: CanvasItem, tex: Texture2D, at: Vector2, now: float) -> void:
	_glow(ci, tex, at, Vector2(330, 180), Color(1, 0.5, 0.2, 0.55))
	for i in 26:
		var p := at + Vector2.from_angle(i * 2.4) * Vector2(1, 0.5) * (16 + i * 5)
		var t := fposmod(now * (1.1 + _r(i, 1)) + _r(i, 2), 1.0)
		var high := (26 + 20 * _r(i, 3)) * (1 - t * 0.4)
		ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-6, 0), p + Vector2(sin(now * 9 + i) * 4, -high), p + Vector2(6, 0)]), Color(1, 0.45 + 0.4 * _r(i, 4), 0.16, 0.75 * (1 - t * 0.6)))

## Nobody strikes one of ours while this turns.
static func turning(ci: CanvasItem, at: Vector2, col: Color, now: float) -> void:
	for i in 7:
		var p := at + Vector2.from_angle(i * TAU / 7 + now * 1.6) * Vector2(1, 0.5) * 34
		ci.draw_circle(p, 2.6, Color(col, 0.9))
		ci.draw_line(p, at + Vector2.from_angle((i + 1) * TAU / 7 + now * 1.6) * Vector2(1, 0.5) * 34, Color(col, 0.35), 1.2)

## A soldier who was a bean a moment ago.
static func soldier(ci: CanvasItem, at: Vector2, face: float, now: float, i: int) -> void:
	var hop := absf(sin(now * 9 + i)) * 3
	var p := at - Vector2(0, hop)
	Art.oval(ci, at, Vector2(12, 5), Color(0, 0, 0, 0.25))
	Art.poly(ci, [p + Vector2(-8, 0), p + Vector2(-6, -22), p + Vector2(6, -22), p + Vector2(8, 0)], Color("7fae4a"), Color("26371a"), 1.4)
	Art.poly(ci, [p + Vector2(-9, -10), p + Vector2(9, -10), p + Vector2(8, -5), p + Vector2(-8, -5)], Color("d8b354"))
	Art.oval(ci, p + Vector2(0, -28), Vector2(7.4, 8.2), Color("26371a"))
	Art.oval(ci, p + Vector2(0, -28), Vector2(6.2, 7), Color("c8dc8a"))
	Art.poly(ci, [p + Vector2(-9, -31), p + Vector2(0, -42), p + Vector2(9, -31)], Color("9a5b34"), Color("26371a"), 1.2)
	var jab := maxf(0, sin(now * 9 + i)) * 7
	ci.draw_line(p + Vector2(-6 * face, -13), p + Vector2((24 + jab) * face, -19), Color("5a3d22"), 2.6)
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2((23 + jab) * face, -23), p + Vector2((34 + jab) * face, -20), p + Vector2((23 + jab) * face, -16)]), BLADE)

## What it left behind, on the flat ground. `fade` is 1 on the first day.
static func scar(ci: CanvasItem, k: String, at: Vector2, fade: float) -> void:
	match k:
		"swords":
			Art.oval(ci, at, Vector2(9, 4), Color(0.12, 0.1, 0.08, 0.5 * fade))
			ci.draw_set_transform(at, 0.18)
			_sword(ci, Vector2(0, 6), 0.8, fade, Color(BLADE, 0))
			Art.oval(ci, Vector2(0, 2), Vector2(6, 3), Color(0.2, 0.16, 0.12, fade))
			ci.draw_set_transform(Vector2.ZERO)
		"ice": for i in 26:
			var p := at + Vector2.from_angle(i * 2.4) * Vector2(1, 0.5) * i * 11
			Art.oval(ci, p, Vector2(30, 14) * (0.6 + _r(i, 1)), Color(0.86, 0.95, 1, 0.3 * fade))
		"fire":
			for i in 14:
				var p := at + Vector2.from_angle(i * 2.4) * Vector2(1, 0.5) * i * 9
				Art.oval(ci, p, Vector2(40, 20) * (0.6 + 0.6 * _r(i, 1)), Color(0.08, 0.06, 0.05, 0.28 * fade))
			for i in 9: ci.draw_circle(at + Vector2.from_angle(i * 1.7) * Vector2(1, 0.5) * i * 12, 1.8, Color(1, 0.5, 0.2, 0.8 * fade))
		"rock": for i in 12:
			var p := at + Vector2.from_angle(i * 2.4) * Vector2(1, 0.5) * i * 12
			Art.poly(ci, [p + Vector2(-6, 0), p + Vector2(-3, -6), p + Vector2(4, -5), p + Vector2(7, 1)], Color(0.55, 0.52, 0.47, fade), Color(0.2, 0.18, 0.16, fade), 1)
