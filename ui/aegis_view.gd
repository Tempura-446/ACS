class_name AegisView
## The great formation in plain form, until Gemini paints it: stone pillars, and a bowl of light over what they enclose.

const RIBS := 30
const RINGS := 7

static func pillar(ci: CanvasItem, down: bool, lit: bool) -> void:
	var stone := Color("8d93a3")
	House.box(ci, -9, -9, 0, 18, 18, 5, stone.darkened(0.15))
	if down:
		House.box(ci, -5, -5, 5, 10, 10, 9, stone.darkened(0.25))
		House.box(ci, 7, -2, 0, 9, 7, 5, stone.darkened(0.2))
		return
	House.box(ci, -5.5, -5.5, 5, 11, 11, 40, stone)
	House.box(ci, -7.5, -7.5, 45, 15, 15, 4, stone.lightened(0.1))
	var glow := Color("ffe7a0") if lit else Color("c9a75a")
	for i in 3:
		var z := 13.0 + i * 11
		ci.draw_line(House.p3(-3, 5.5, z), House.p3(3, 5.5, z), glow, 1.8)
		ci.draw_line(House.p3(0, 5.5, z - 3), House.p3(0, 5.5, z + 4), glow, 1.8)
	ci.draw_circle(House.p3(0, 0, 56), 5.5, Look.INK)
	ci.draw_circle(House.p3(0, 0, 56), 4.4, glow)

const SIGNS := [7, 3, 5, 1, 6, 2, 4, 0]  ## the eight trigrams, one bit for each unbroken line

static func _sign(over: CanvasItem, at: Vector2, i: int, ink: Color, thick: float) -> void:
	for r in 3:
		var y := at.y - 8 + r * 8
		if SIGNS[i] >> r & 1: over.draw_line(Vector2(at.x - 11, y), Vector2(at.x + 11, y), ink, 3 * thick)
		else:
			over.draw_line(Vector2(at.x - 11, y), Vector2(at.x - 3, y), ink, 3 * thick)
			over.draw_line(Vector2(at.x + 3, y), Vector2(at.x + 11, y), ink, 3 * thick)

## Points along the outline, evenly spread.
static func _rim(pts: PackedVector2Array) -> PackedVector2Array:
	var long := 0.0
	for i in pts.size(): long += pts[i].distance_to(pts[(i + 1) % pts.size()])
	var out := PackedVector2Array()
	for i in pts.size():
		var a := pts[i]
		var b := pts[(i + 1) % pts.size()]
		var n := maxi(1, roundi(a.distance_to(b) / long * RIBS))
		for k in n: out.append(a.lerp(b, k / float(n)))
	return out

static func dome(over: CanvasItem, g: Dictionary, planting: bool) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	# Its colour is that of its element, and a plain one is gold.
	var chart := Charts.now(g)
	var gold: Color = Color("ffc94d") if Charts.tier(chart) == 0 else Look.EL[Charts.KINDS[chart.kind].el].lerp(Color("ffc94d"), 0.25)
	var thick := maxf(1.0, 0.7 / maxf(0.2, over.get_canvas_transform().get_scale().x))
	if planting:
		var c := Aegis.heart(g)
		var ring := PackedVector2Array()
		for i in 49: ring.append(Art.iso(c + Vector2.from_angle(i * TAU / 48) * Aegis.far(g) + Vector2(0.5, 0.5)))
		over.draw_polyline(ring, Color(Look.TEXT, 0.75), 2.2 * thick, true)
	var pts := Aegis.shape(g)
	if pts.is_empty(): return
	var tall := 17.0 * sqrt(Aegis.area(pts))
	var rim := _rim(pts)
	var mid := Vector2.ZERO
	for p in rim: mid += p / rim.size()
	var foot := PackedVector2Array()
	for p in rim: foot.append(Art.iso(p + Vector2(0.5, 0.5)))
	foot.append(foot[0])
	if not g.aegis.up:
		over.draw_polyline(foot, Color(gold, 0.95), 3 * thick, true)
		return
	var full: float = g.aegis.power
	# Thin and flickering when little is left in it.
	var firm := 0.45 + 0.55 * full
	if full < 0.3: firm *= 0.8 + 0.2 * sin(now * 13.0)
	var ink := Color("ff7a45").lerp(gold, clampf(full * 2.2, 0, 1))
	# A soft shade on the ground first, so that the light can be seen on snow too.
	over.draw_colored_polygon(foot.slice(0, -1), Color(0.16, 0.1, 0.02, 0.1 * firm))
	var spots := PackedVector2Array()
	var inks := PackedColorArray()
	var idx := PackedInt32Array()
	var n := rim.size()
	for r in RINGS + 1:
		var up := r / float(RINGS)
		var wide := sqrt(maxf(0, 1.0 - up * up))
		for i in n:
			spots.append(Art.iso(mid + (rim[i] - mid) * wide + Vector2(0.5, 0.5)) - Vector2(0, tall * up))
			var wave := 0.5 + 0.5 * sin(now * 1.4 + i * TAU * 3 / n - up * 5.0)
			inks.append(Color(ink, (0.36 * pow(1.0 - up, 1.5) + 0.12 + 0.10 * wave) * firm))
	for r in RINGS: for i in n:
		var a := r * n + i
		var b := r * n + (i + 1) % n
		idx.append_array([a, b, a + n, b, b + n, a + n])
	RenderingServer.canvas_item_add_triangle_array(over.get_canvas_item(), idx, spots, inks)
	over.draw_polyline(foot, Color(ink, 0.4 * firm), 9 * thick, true)
	over.draw_polyline(foot, Color(ink.lightened(0.55), 0.95 * firm), 3 * thick, true)
	# The outline of the bowl against the sky: the highest it reaches on either side.
	var bowl := Geometry2D.convex_hull(spots)
	over.draw_polyline(bowl, Color(ink, 0.35 * firm), 7 * thick, true)
	over.draw_polyline(bowl, Color(ink.lightened(0.55), 0.8 * firm), 2.2 * thick, true)
	for i in pts.size():
		var rib := PackedVector2Array()
		for r in 13:
			var up := r / 12.0
			rib.append(Art.iso(mid + (pts[i] - mid) * sqrt(maxf(0, 1.0 - up * up)) + Vector2(0.5, 0.5)) - Vector2(0, tall * up))
		over.draw_polyline(rib, Color(ink.lightened(0.5), 0.6 * firm), 2 * thick, true)
	# Signs of the eight directions going round the wall.
	for i in 8:
		var k := fposmod(i / 8.0 + now * 0.012, 1.0) * n
		var p := rim[int(k) % n].lerp(rim[(int(k) + 1) % n], fposmod(k, 1.0))
		var at := Art.iso(mid + (p - mid) * 0.93 + Vector2(0.5, 0.5)) - Vector2(0, tall * 0.36)
		_sign(over, at, i, Color(ink.lightened(0.6), 0.85 * firm), thick)
	# Rings where it was struck.
	for x: Array in g.aegis.hits:
		var age: float = (g.time - x[1]) / 12.0
		if age < 0 or age > 1: continue
		var at := Art.iso(x[0] + Vector2(0.5, 0.5)) - Vector2(0, 22)
		over.draw_arc(at, 8 + age * 34, 0, TAU, 24, Color(1, 0.97, 0.85, 0.8 * (1 - age)), 2.4, true)
		over.draw_circle(at, 9 * (1 - age), Color(1, 0.95, 0.75, 0.5 * (1 - age)))
