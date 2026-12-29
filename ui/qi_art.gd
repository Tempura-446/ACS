class_name QiArt
## The flow of Qi as Qi sight shows it 气脉: springs, currents to every door, and doors that have none.
## Plain on purpose. Gemini may draw all of it anew; `draw` is called once a frame while the sight is on.

const LOW := Color("2f8f9c")
const HIGH := Color("35e0c0")
const DRY := Color("8d8f98")

static var _lines := {}  ## what was worked out for this state of the land

static func _mid(p: Vector2i) -> Vector2: return Art.iso(Vector2(p) + Vector2(0.5, 0.5))

static func _work(g: Dictionary) -> Dictionary:
	var f := QiFlow.field(g)
	if _lines and is_same(_lines.of, f): return _lines
	var bands := [PackedVector2Array(), PackedVector2Array(), PackedVector2Array()]
	var seen := {}
	var ways := []
	var dry := PackedVector2Array()
	var springs := {}
	for r: Dictionary in g.rooms:
		if r.type in Data.OPEN_AIR or not r.done: continue
		var door := Roads.door(r)
		var way := QiFlow.course(g, door)
		if way.is_empty() or QiFlow.at(g, door) * QiFlow.FULL < QiFlow.DRY:
			dry.append(_mid(door))
			continue
		springs[way[0]] = true
		var pts := PackedVector2Array()
		for i in way.size():
			pts.append(_mid(way[i]))
			if i == 0 or seen.has(way[i]): continue
			seen[way[i]] = true
			var much := QiFlow.at(g, way[i])
			var band: PackedVector2Array = bands[2 if much >= 0.6 else (1 if much >= 0.3 else 0)]
			band.append(pts[i - 1])
			band.append(pts[i])
			bands[2 if much >= 0.6 else (1 if much >= 0.3 else 0)] = band
		ways.append(pts)
	_lines = {"of": f, "bands": bands, "ways": ways, "dry": dry, "springs": springs.keys()}
	return _lines

static func draw(ci: CanvasItem, g: Dictionary, t: float, sight: float) -> void:
	if not QiFlow.home(g): return
	var w := _work(g)
	for i in 3:
		if w.bands[i].is_empty(): continue
		var c := LOW.lerp(HIGH, i / 2.0)
		ci.draw_multiline(w.bands[i], Color(c, 0.34 * sight), 18.0 + i * 5)
		ci.draw_multiline(w.bands[i], Color(c, (0.6 + i * 0.17) * sight), 4.0 + i * 1.5)
	# Lights that run with it.
	for pts: PackedVector2Array in w.ways:
		var n := pts.size()
		var at := fposmod(t * 5.0, 9.0)
		while at < n - 1:
			var i := int(at)
			ci.draw_circle(pts[i].lerp(pts[i + 1], at - i), 4.6, Color(0.94, 1, 0.96, 0.95 * sight))
			at += 9.0
	for s: Vector2i in w.springs:
		var p := _mid(s)
		for k in 2:
			var a := fposmod(t * 0.6 + k * 0.5, 1.0)
			ci.draw_arc(p, 5 + a * 20, 0, TAU, 20, Color(HIGH, (1 - a) * 0.8 * sight), 2.0, true)
	for p: Vector2 in w.dry:
		ci.draw_circle(p, 9, Color(0.1, 0.1, 0.13, 0.6 * sight))
		ci.draw_line(p + Vector2(-5, -5), p + Vector2(5, 5), Color(DRY, sight), 2.5)
		ci.draw_line(p + Vector2(5, -5), p + Vector2(-5, 5), Color(DRY, sight), 2.5)
