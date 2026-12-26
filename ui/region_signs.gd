class_name RegionSigns
## Who is on the roads of the world map, and the weather above it. Plain signs, waiting for Gemini to paint them anew:
## like `region_art.gd`, this file only paints what `RegionMap.facts` says and knows no rules.

const INKED := 2.4
const FLAG := {"cart": Color("d9a441"), "envoy": Color("f3e6c0"), "army": Color("8f3a2c"), "tide": Color("4a3a2c"), "raid": Color("dd4a30"), "threat": Color("dd4a30")}
const SKY := {"rain": Color("4d6f8c"), "storm": Color("33395c"), "snow": Color("eef4fa"), "fog": Color("dcdccc")}

## Somebody on the road, standing at 0, 0. m: {"kind", "el" of their sect or "", "trouble", "picked", "left": are they walking left}
static func mover(ci: CanvasItem, m: Dictionary, now: float) -> void:
	if m.picked:
		ci.draw_arc(Vector2(0, -5), 15, 0, TAU, 28, Look.INK, 4.4, true)
		ci.draw_arc(Vector2(0, -5), 15, 0, TAU, 28, Look.GOLD, 2.2, true)
	if m.trouble or m.kind in ["raid", "threat"]:
		var u := fposmod(now * 0.7, 1.0)
		ci.draw_arc(Vector2(0, -5), 10 + u * 9, 0, TAU, 28, Color(Look.CINNABAR, 1.0 - u), 2.4, true)
	var made := Pictures.find("region/" + {"raid": "tide" if m.el == "" else "army", "threat": "army"}.get(m.kind, m.kind), Vector2i(32, 32))
	if made:
		ci.draw_texture_rect(made, Rect2(16, -26, -32, 32) if m.left else Rect2(-16, -26, 32, 32), false)
		return
	var way := -1.0 if m.left else 1.0
	var hop := absf(sin(now * 5.0)) * 0.8
	var at := func(pts: Array) -> PackedVector2Array: return PackedVector2Array(pts.map(func(p: Vector2) -> Vector2: return Vector2(p.x * way, p.y - hop)))
	ci.draw_colored_polygon(_oval(Vector2(0, 1), Vector2(11, 3)), Color(Look.INK, 0.35))
	match "tide" if m.kind == "raid" and m.el == "" else ("cart" if m.kind == "cart" else ("envoy" if m.kind == "envoy" else ("tide" if m.kind == "tide" else "army"))):
		"cart":
			_shape(ci, at.call([Vector2(-10, -4), Vector2(-9, -12), Vector2(-3, -15), Vector2(4, -12), Vector2(5, -4)]), FLAG.cart)
			_shape(ci, at.call([Vector2(7, -3), Vector2(7, -8), Vector2(12, -10), Vector2(13, -7), Vector2(11, -3)]), Color("7b5a3c"))
			for x: float in [-6.0, 2.0]:
				ci.draw_circle(Vector2(x * way, -1.5), 3.4, Look.INK)
				ci.draw_circle(Vector2(x * way, -1.5), 1.6, FLAG.cart)
		"envoy":
			_shape(ci, at.call([Vector2(-8, -1), Vector2(-7, -8), Vector2(4, -8), Vector2(8, -13), Vector2(11, -11), Vector2(7, -1)]), Color("8a5b3a"))
			_shape(ci, at.call([Vector2(-4, -8), Vector2(-2, -17), Vector2(2, -17), Vector2(3, -8)]), Look.EL.get(m.el, FLAG.envoy))
			ci.draw_circle(Vector2(0, -19 - hop), 2.8, Look.INK)
			ci.draw_circle(Vector2(0, -19 - hop), 1.8, FLAG.envoy)
		"army":
			for x: float in [-7.0, 0.0, 7.0]:
				_shape(ci, at.call([Vector2(x - 3, 0), Vector2(x - 2, -9), Vector2(x + 2, -9), Vector2(x + 3, 0)]), FLAG.army)
				ci.draw_line(Vector2(x * way, -4 - hop), Vector2((x + 1) * way, -20 - hop), Look.INK, 1.8, true)
				_shape(ci, at.call([Vector2(x + 1, -20), Vector2(x - 6, -18), Vector2(x + 1, -14)]), Look.EL.get(m.el, FLAG.army))
		"tide":
			for i in 5:
				var c := Vector2((-10 + i * 5) * way, -3 - (i % 2) * 4 - absf(sin(now * 6.0 + i)) * 1.6)
				_shape(ci, PackedVector2Array([c + Vector2(-5 * way, 2), c + Vector2(-3 * way, -4), c + Vector2(3 * way, -5), c + Vector2(6 * way, -2), c + Vector2(3 * way, 2)]), FLAG.tide.lightened(0.12 * (i % 3)))
				ci.draw_circle(c + Vector2(3.4 * way, -3), 0.9, Color("ffd36a"))

## The way they still have to go, for the one that is chosen.
static func way(ci: CanvasItem, from: Vector2, to: Vector2, at: float) -> void:
	for i in 24:
		var u := (i + 0.5) / 24.0
		if u > at: ci.draw_circle(Lands.trail(from, to, u), 1.8, Look.GOLD)

## One stretch of bad weather, drawn over the land in the units of the world. s: {"kind", "at", "size", "heavy"}
static func sky(ci: CanvasItem, s: Dictionary, now: float) -> void:
	var made := Pictures.find("region/sky-" + s.kind, Vector2i(128, 128))
	if made:
		ci.draw_texture_rect(made, Rect2(s.at - Vector2.ONE * s.size, Vector2.ONE * s.size * 2), false, Color(1, 1, 1, s.heavy))
		return
	var tint: Color = SKY[s.kind]
	for i in 9:
		var h := absi(hash("%s %d" % [s.kind, i]))
		var off: Vector2 = Vector2.from_angle(i * TAU / 9 + 0.3) * s.size * (0.3 + 0.32 * (h % 100) / 100.0) * Vector2(1, 0.72)
		ci.draw_colored_polygon(_oval(s.at + off, Vector2(s.size * 0.5, s.size * 0.3)), Color(tint, (0.2 if s.kind in ["snow", "fog"] else 0.15) * s.heavy))
	if s.kind == "fog": return
	for i in 40:
		var h := absi(hash("%s drop %d" % [s.kind, i]))
		var p: Vector2 = Vector2.from_angle(i * 2.4) * sqrt((i + 0.5) / 40.0) * s.size * 0.85 * Vector2(1, 0.75)
		p.y += fposmod(now * (7.0 if s.kind == "snow" else 26.0) + h % 40, 12.0) - 6
		if s.kind == "snow": ci.draw_circle(s.at + p, 1.5, Color(1, 1, 1, 0.9 * s.heavy))
		else: ci.draw_line(s.at + p, s.at + p + Vector2(-1.6, 5), Color(0.86, 0.93, 1.0, 0.85 * s.heavy), 1.2, true)
	if s.kind == "storm" and fposmod(now + s.at.x, 3.4) < 0.16:
		var c: Vector2 = s.at + Vector2(-4, -10)
		ci.draw_polyline(PackedVector2Array([c, c + Vector2(5, 9), c + Vector2(0, 10), c + Vector2(6, 22)]), Color(1, 1, 0.85, s.heavy), 2.0, true)

static func _oval(c: Vector2, r: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 24: out.append(c + Vector2.from_angle(i * TAU / 24) * r)
	return out

static func _shape(ci: CanvasItem, pts: PackedVector2Array, c: Color) -> void:
	ci.draw_polyline(pts + PackedVector2Array([pts[0], pts[1]]), Look.INK, INKED, true)
	ci.draw_colored_polygon(pts, c)
