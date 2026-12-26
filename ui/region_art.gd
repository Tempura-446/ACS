class_name RegionArt
## How the world map looks. Everything here is Gemini's to repaint; `ui/region_map.gd` decides what is shown and where, and
## looks after fingers. No rules are asked here: what a place is stands in the facts that `RegionMap.facts` makes.
##
## The map is SIZE units large however far it is zoomed. Every function draws in those units.
## Signs, roads and names are drawn afresh each time, so they must be cheap. The land is painted once and kept.

const SIZE := RegionMap.SIZE
const DETAIL := 3.0  ## pixels of the painted land for each unit; the map can be drawn RegionMap.NEAR times as large
const GOOD := Color("a9ecb4")
const BAD := Color("ffab95")

## The land under everything. f holds all the facts.
static func land(ci: CanvasItem, f: Dictionary) -> void:
	var made := Pictures.find("region/land", Vector2i(SIZE))
	var tex: Texture2D = made if made else Studio.me.paint_smooth("land3x_%d" % f.seed, Vector2i(SIZE * DETAIL), Vector2.ZERO, DETAIL, func(c: CanvasItem) -> void: _paint_land(c, f.seed, f.places.map(func(p: Dictionary) -> Vector2: return p.at + Vector2(0, 4))))
	ci.draw_texture_rect(tex, Rect2(Vector2.ZERO, SIZE), false)
	for p: Dictionary in f.places:
		var patch := Pictures.find("lands/" + p.land, Vector2i(72, 56)) if p.land else null
		if patch: ci.draw_texture_rect(patch, Rect2(p.at - Vector2(36, 28), Vector2(72, 56)), false)

## The way somebody has taken. r: {"from", "to", "walk": is it the master's own journey, "at": how far along, 0 to 1}
static func road(ci: CanvasItem, r: Dictionary) -> void:
	var pts := RegionMap.trail_points(r.from, r.to, 16)
	for i in range(pts.size() - 1):
		if i % 2 == 0:
			ci.draw_line(pts[i], pts[i + 1], Color(Look.INK, 0.55), 3.6, true)
			ci.draw_line(pts[i], pts[i + 1], Look.CINNABAR, 2.0, true)

## The people on that road, at 0, 0.
static func party(ci: CanvasItem, r: Dictionary) -> void:
	var made := Pictures.find("region/walk" if r.walk else "region/party", Vector2i(32, 32))
	if made:
		ci.draw_texture_rect(made, Rect2(-16, -26, 32, 32), false)
		return
	ci.draw_circle(Vector2.ZERO, 10.0, Color(1.0, 0.78, 0.35, 0.28))
	ci.draw_circle(Vector2.ZERO, 6.5, Look.INK)
	ci.draw_circle(Vector2.ZERO, 4.8, Look.CINNABAR)
	ci.draw_circle(Vector2.ZERO, 2.2, Color("ffe89a"))

## One place with all its signs, at 0, 0. p is one of the facts; now is a clock in seconds for what moves.
static func place(ci: CanvasItem, p: Dictionary, now: float) -> void:
	if p.treasure:
		for i in 3: ci.draw_arc(Vector2.ZERO, 17 + i * 5, 0, TAU, 32, Color(Look.LEGEND, 0.85 - i * 0.25), 2.2, true)
	if p.gate:
		for i in 4: ci.draw_arc(Vector2.ZERO, 15 + fposmod(i * 6 + now * 11.0, 24), 0, TAU, 28, Color(Look.EL[p.gate].lightened(0.3), 0.75 if p.gate_open else 0.35), 2.0, true)
	if p.picked:
		ci.draw_arc(Vector2.ZERO, 21.5, 0, TAU, 32, Color(Look.INK, 0.7), 4.6, true)
		ci.draw_arc(Vector2.ZERO, 21.5, 0, TAU, 32, Look.GOLD, 2.4, true)
	ci.draw_texture_rect(_sign(p), Rect2(Vector2(-22, -30), Vector2(44, 44)), false)
	if p.owner:
		var flag := Vector2(11, -24)
		ci.draw_line(flag, flag + Vector2(0, 20), Look.INK, 2.2, true)
		ci.draw_rect(Rect2(flag, Vector2(13, 9)), Look.INK)
		ci.draw_rect(Rect2(flag + Vector2(1, 1), Vector2(11, 7)), Look.GOLD if p.owner == "us" else Look.EL[p.owner_el])
	if p.threat: ci.draw_arc(Vector2.ZERO, 23, 0, TAU, 32, Look.CINNABAR, 2.8, true)
	if p.sect:
		ci.draw_rect(Rect2(Vector2(8, -26), Vector2(12, 9)), Look.INK)
		ci.draw_rect(Rect2(Vector2(9, -25), Vector2(10, 7)), Color("3a0d18") if p.demonic else Look.EL[p.el])
		if p.demonic:
			ci.draw_circle(Vector2(14, -21.5), 2.2, Look.CINNABAR)
			var cloth := Pictures.find("banners/demonic", Vector2i(24, 18))
			if cloth: ci.draw_texture_rect(cloth, Rect2(Vector2(8, -26), Vector2(12, 9)), false)

## The name under a place, at 0, 0. room is how far the map goes on to the left and to the right.
static func label(ci: CanvasItem, p: Dictionary, room: Vector2) -> void:
	var font := preload("res://fonts/alegreya-sans-latin-700-normal.woff2") as Font
	var text := Zh.of(p.label)
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	var at := Vector2(clampf(-w / 2, 4 - room.x, maxf(4 - room.x, room.y - w - 4)), 26 if p.sect else 24)
	ci.draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 5, Look.INK)
	ci.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, {"good": GOOD, "bad": BAD, "gold": Look.GOLD}.get(p.tone, Look.TEXT))

## The drawn sign of a place. Each sect may have a seat of its own, and a finished picture always comes first.
static func _sign(p: Dictionary) -> Texture2D:
	for name: String in (["seat-demonic"] if p.demonic else []) + (["seat-" + p.sect] if p.sect else []) + [p.kind]:
		var made := Pictures.find("sites/" + name, Vector2i(44, 44))
		if made: return made
	return Studio.me.paint_smooth("site3x/" + p.kind, Vector2i(132, 132), Vector2(66, 90), 3.0, func(ci: CanvasItem) -> void: _paint_site(ci, p.kind))

static func _paint_land(ci: CanvasItem, seed_val: int, site_pts: Array) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	# Warm aged silk-parchment scroll gradient.
	for i in 24:
		var u := i / 23.0
		var band := Color("dfd2ae").lerp(Color("c6b488"), u)
		ci.draw_rect(Rect2(0, i * (SIZE.y / 24.0), SIZE.x, SIZE.y / 24.0 + 1.0), band)
	# Subtle mineral-celadon and warm ochre Shan-Shui ink washes.
	for i in 75:
		var wash: Color = [Color("8eaa82"), Color("6c9175"), Color("c8b07b"), Color("9ab08e")][i % 4]
		Art.oval(ci, Vector2(rng.randf() * SIZE.x, rng.randf() * SIZE.y), Vector2(rng.randf_range(26, 74), rng.randf_range(12, 34)), Color(wash, rng.randf_range(0.14, 0.28)))
	# Delicate silk-scroll grain lines.
	for y in range(6, int(SIZE.y), 12):
		ci.draw_line(Vector2(0, y), Vector2(SIZE.x, y), Color(0.32, 0.25, 0.16, 0.045), 0.7)

	# Winding blue-green Shan-Shui river flowing from the northern ranges to a southern misty lake.
	var river := PackedVector2Array()
	var rx := rng.randf_range(105, 290)
	for i in 26:
		river.append(Vector2(rx, i * 17.5 - 6.0))
		rx = clampf(rx + rng.randf_range(-20, 20), 34, SIZE.x - 34)
	# Southern misty estuary / lotus lake widening.
	var lake := Vector2(clampf(river[21].x, 70, SIZE.x - 70), SIZE.y - 54.0)
	Art.oval(ci, lake, Vector2(44, 18), Color("b8a87e", 0.7))
	Art.oval(ci, lake, Vector2(36, 13), Color("3c7c8c", 0.85))
	Art.oval(ci, lake + Vector2(-4, -1), Vector2(24, 7), Color("68aeb2", 0.65))
	ci.draw_polyline(river, Color("b8a67c", 0.75), 16.0, true)
	ci.draw_polyline(river, Color("295a69"), 11.0, true)
	ci.draw_polyline(river, Color("468a96"), 7.5, true)
	ci.draw_polyline(river, Color("84c6c4", 0.75), 2.4, true)
	for i in range(2, river.size() - 2, 3):
		var rp := river[i]
		ci.draw_line(rp + Vector2(-3, 0), rp + Vector2(3, 0), Color(0.88, 0.96, 0.94, 0.45), 0.8)

	var taken := func(p: Vector2, r: float) -> bool:
		if p.distance_to(Region.HOME) < r: return true
		return site_pts.any(func(sp: Vector2) -> bool: return sp.distance_to(p) < r)

	# Layered blue-green Shan-Shui (青绿山水) mountain peaks, foothills, and ink pine clusters.
	var marks := []
	for i in 440:
		var p := Vector2(rng.randf_range(14, SIZE.x - 14), rng.randf_range(20, SIZE.y - 14))
		if taken.call(p, 26.5) or Array(river).any(func(q: Vector2) -> bool: return q.distance_to(p) < 16.5): continue
		var edge_bias := maxf(absf(p.x - SIZE.x * 0.5) / (SIZE.x * 0.5), absf(p.y - SIZE.y * 0.5) / (SIZE.y * 0.5))
		var is_peak := rng.randf() < (0.18 + 0.45 * edge_bias)
		marks.append([p, is_peak, rng.randf_range(0.85, 1.35)])
	marks.sort_custom(func(a: Array, b: Array) -> bool: return a[0].y < b[0].y)
	for m: Array in marks:
		var p: Vector2 = m[0]
		var k: float = m[2]
		if m[1]:
			var ink := Color("27332f", 0.85)
			var lit_col := Color("a89c6d").lerp(Color("6c9a83"), 0.52)
			var shade_col := Color("2d5e66").lerp(Color("3f7a6d"), rng.randf() * 0.4)
			# Main peak silhouette with mineral-malachite & azurite shading.
			Art.poly(ci, [p + Vector2(-15, 0) * k, p + Vector2(-6, -15) * k, p + Vector2(0, -23) * k, p + Vector2(7, -13) * k, p + Vector2(16, 0) * k], lit_col, ink, 0.9)
			Art.poly(ci, [p + Vector2(0, -23) * k, p + Vector2(7, -13) * k, p + Vector2(16, 0) * k, p + Vector2(2, 0) * k], shade_col)
			# Mineral-blue upper ridge cap & sunlit mist highlight.
			Art.poly(ci, [p + Vector2(-4, -15) * k, p + Vector2(0, -23) * k, p + Vector2(4, -15) * k, p + Vector2(0, -12) * k], Color("4d8c86", 0.72))
			ci.draw_line(p + Vector2(-6, -15) * k, p + Vector2(0, -23) * k, Color("e6dec4", 0.65), 1.0, true)
			# Soft white mountain cloud ribbon curling across peak feet.
			if rng.randf() < 0.32:
				Art.oval(ci, p + Vector2(rng.randf_range(-4, 4), 1.0) * k, Vector2(16, 4.2) * k, Color(0.95, 0.94, 0.89, 0.55))
		else:
			Art.oval(ci, p + Vector2(0.8, 0.5), Vector2(5.2, 2.2) * k, Color(0.15, 0.18, 0.12, 0.22))
			var tcol := Color("366348") if int(p.x) % 3 else (Color("567d46") if int(p.y) % 2 else Color("9e853c"))
			Art.poly(ci, [p + Vector2(-4.5, 0) * k, p + Vector2(0, -11.5) * k, p + Vector2(4.5, 0) * k], tcol, Color("1d2b1e", 0.75), 0.7)

	# Drifting translucent scroll cloud-sea corners.
	for c_pt: Array in [[24, 24, 46, 16], [SIZE.x - 28, 30, 48, 16], [30, SIZE.y - 26, 44, 15], [SIZE.x - 32, SIZE.y - 24, 52, 18]]:
		Art.oval(ci, Vector2(c_pt[0], c_pt[1]), Vector2(c_pt[2], c_pt[3]), Color(0.95, 0.93, 0.87, 0.42))
		Art.oval(ci, Vector2(c_pt[0] + 8, c_pt[1] - 4), Vector2(c_pt[2] * 0.6, c_pt[3] * 0.65), Color(0.98, 0.97, 0.93, 0.35))

	# Antique lacquer & gold double scroll frame with traditional fret corners.
	ci.draw_rect(Rect2(Vector2(2, 2), SIZE - Vector2(4, 4)), Color("3a2219"), false, 4.0)
	ci.draw_rect(Rect2(Vector2(6, 6), SIZE - Vector2(12, 12)), Color("b88b43"), false, 1.4)
	ci.draw_rect(Rect2(Vector2(9, 9), SIZE - Vector2(18, 18)), Color("5c3926", 0.65), false, 0.8)
	for corner: Vector2 in [Vector2(10, 10), Vector2(SIZE.x - 10, 10), Vector2(10, SIZE.y - 10), Vector2(SIZE.x - 10, SIZE.y - 10)]:
		var sx := 1.0 if corner.x < 100.0 else -1.0
		var sy := 1.0 if corner.y < 100.0 else -1.0
		ci.draw_polyline(PackedVector2Array([corner + Vector2(sx * 14, 0), corner, corner + Vector2(0, sy * 14)]), Color("d8aa54"), 1.6)
	# Miniature vermilion & gold geometric compass seal in lower-left corner (no text).
	var seal := Vector2(26, SIZE.y - 26)
	ci.draw_circle(seal, 10.0, Color("a63124", 0.88))
	ci.draw_arc(seal, 10.0, 0, TAU, 24, Color("e6bd64"), 1.2, true)
	Art.poly(ci, [seal + Vector2(0, -7.5), seal + Vector2(2.2, -1.5), seal + Vector2(0, 1.0), seal + Vector2(-2.2, -1.5)], Color("f7e4b2"))
	Art.poly(ci, [seal + Vector2(0, 7.5), seal + Vector2(2.0, 1.5), seal + Vector2(0, -1.0), seal + Vector2(-2.0, 1.5)], Color("5a1c14"))
	ci.draw_line(seal + Vector2(-6.5, 0), seal + Vector2(6.5, 0), Color("f2d28b"), 1.0, true)

static func _paint_site(ci: CanvasItem, kind: String) -> void:
	var o := Color("1f1411")
	Art.oval(ci, Vector2(0, 2.5), Vector2(17.5, 6.8), Color(0.10, 0.08, 0.05, 0.36))
	var pavilion := func(at: Vector2, k: float, roof: Color) -> void:
		Art.poly(ci, [at + Vector2(-9, 1) * k, at + Vector2(-9, -8) * k, at + Vector2(9, -8) * k, at + Vector2(9, 1) * k], Color("eadcc0"), o, 0.9)
		Art.poly(ci, [at + Vector2(-2.4, 1) * k, at + Vector2(-2.4, -6) * k, at + Vector2(2.4, -6) * k, at + Vector2(2.4, 1) * k], Color("8c2b20"))
		# Sweeping upturned flying-eave roof silhouette.
		Art.poly(ci, [at + Vector2(-15, -9) * k, at + Vector2(-12, -7) * k, at + Vector2(-6, -15) * k, at + Vector2(6, -15) * k, at + Vector2(12, -7) * k, at + Vector2(15, -9) * k, at + Vector2(13, -6) * k, at + Vector2(-13, -6) * k], roof, o, 1.0)
	match kind:
		"home":
			pavilion.call(Vector2(0, 2), 1.25, Color("d9a438"))
			pavilion.call(Vector2(0, -12), 0.72, Color("e6b84c"))
			ci.draw_circle(Vector2(0, -24.5), 2.0, Color("ffe894"))
		"seat":
			pavilion.call(Vector2(0, 2), 1.08, Color("3c626e"))
			pavilion.call(Vector2(0, -10.5), 0.68, Color("4d7a84"))
		"village":
			pavilion.call(Vector2(-7.5, -4), 0.62, Color("9c6c3b"))
			pavilion.call(Vector2(8, -2), 0.62, Color("84542d"))
			pavilion.call(Vector2(-0.5, 5), 0.72, Color("b27e46"))
		"ruin":
			for p: Array in [[-11, -15], [-3, -20], [6, -10], [12, -16]]:
				Art.poly(ci, [Vector2(p[0] - 2.4, 3), Vector2(p[0] - 2.4, p[1]), Vector2(p[0] + 2.4, p[1] + 2.6), Vector2(p[0] + 2.4, 3)], Color("aba48e"), o, 0.9)
			Art.poly(ci, [Vector2(-13, -15), Vector2(-1, -21), Vector2(1, -18), Vector2(-12, -12)], Color("8c846f"), o, 0.9)
			Art.oval(ci, Vector2(-6, 1), Vector2(5, 2.5), Color("537d4a", 0.75))
		"lair":
			Art.poly(ci, [Vector2(-16, 4), Vector2(-11, -13), Vector2(0, -20), Vector2(12, -12), Vector2(16, 4)], Color("635e54"), o, 1.1)
			Art.poly(ci, [Vector2(-8, 4), Vector2(-6, -7), Vector2(0, -11.5), Vector2(6, -7), Vector2(8, 4)], Color("140c0c"))
			for x: float in [-2.6, 2.6]: ci.draw_circle(Vector2(x, -4), 1.5, Color("ffb53d"))
		"vale":
			Art.oval(ci, Vector2(0, 0), Vector2(14, 5), Color("4e8a62", 0.55))
			for i in 7:
				var p := Vector2(-12 + i * 4, (i * 5) % 9 - 4)
				ci.draw_line(p, p - Vector2(0, 8.5), Color("366b3a"), 1.5, true)
				ci.draw_circle(p - Vector2(0, 9.5), 3.0, o)
				ci.draw_circle(p - Vector2(0, 9.5), 2.3, Color("94e2f6") if i % 2 else Color("f2b8c4"))
		"vein":
			for p: Array in [[-9, 13], [8, 15], [-1, 23]]:
				Art.poly(ci, [Vector2(p[0] - 4.5, 3), Vector2(p[0] - 3.5, -p[1] * 0.7), Vector2(p[0], -p[1]), Vector2(p[0] + 4, -p[1] * 0.65), Vector2(p[0] + 4.5, 3)], Color("54c7c0"), o, 1.0)
				Art.poly(ci, [Vector2(p[0] - 3.5, -p[1] * 0.7), Vector2(p[0], -p[1]), Vector2(p[0] + 0.5, 2), Vector2(p[0] - 4.0, 2)], Color("aef5ec", 0.7))
		"shrine":
			for x: float in [-9, 9]: ci.draw_line(Vector2(x, 4), Vector2(x, -15), Color("b83424"), 3.4, true)
			Art.poly(ci, [Vector2(-16, -18), Vector2(-12, -15), Vector2(12, -15), Vector2(16, -18), Vector2(13, -13), Vector2(-13, -13)], Color("3c6e66"), o, 1.0)
			ci.draw_line(Vector2(-10, -10), Vector2(10, -10), Color("c93a28"), 2.4, true)
			ci.draw_circle(Vector2(0, -10), 1.8, Color("f0c45c"))
		"rift":
			Art.oval(ci, Vector2(0, -9), Vector2(12, 15.5), Color(0.55, 0.34, 0.85, 0.35))
			Art.oval(ci, Vector2(0, -9), Vector2(10, 14), o)
			Art.oval(ci, Vector2(0, -9), Vector2(8.5, 12.5), Color("6a3fa0"))
			Art.oval(ci, Vector2(0, -9), Vector2(5.4, 8.8), Color("c79af0"))
			Art.oval(ci, Vector2(0, -9), Vector2(2.2, 5.0), Color("fff6ff"))
		"mist":
			# Soft swirling Shan-Shui ink clouds veiling unknown sites.
			for p: Array in [[-9, 1, 10], [9, 1, 10], [0, -4, 13]]:
				Art.oval(ci, Vector2(p[0], p[1]), Vector2(p[2], p[2] * 0.58), Color(0.58, 0.65, 0.62, 0.78))
			for p: Array in [[-7, -1, 7], [7, -1, 7], [0, -6, 9.5]]:
				Art.oval(ci, Vector2(p[0], p[1]), Vector2(p[2], p[2] * 0.52), Color(0.86, 0.89, 0.84, 0.88))
			for p: Array in [[-4, -3, 4], [4, -3, 4.5]]:
				Art.oval(ci, Vector2(p[0], p[1]), Vector2(p[2], p[2] * 0.45), Color(0.96, 0.96, 0.92, 0.75))
