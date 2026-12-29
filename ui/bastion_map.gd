class_name BastionMap
extends Control
## The sect from above, styled as a silk-and-ink military defence chart (山门布防舆图):
## mountain terraces, rivers, crags, walls, gates, tower sight crossfire, fire-risk roofs, and battle decision seals.

const GROUND := Color("2c3a30")
const WATER := Color("33586b")
const ROCK := Color("474b4c")
const WALL := Color("d9c7a0")
const GATE := Color("7fc08a")
const BROKEN := Color("d8543c")
const SEEN := Color("e2bd62")
const INK := Color("1d1310")
const FIRE_RISK := Color("c9773f")

var g: Dictionary
var line: Array[Vector2i] = []  ## an outer wall that is only thought of
var places: Array = []  ## of a battle: [name, where, dealt, taken, fell, down]
var box := Rect2i()

static func make(land: Dictionary, wall: Array[Vector2i] = [], marks: Array = []) -> BastionMap:
	var m := BastionMap.new()
	m.g = land
	m.line = wall
	m.places = marks
	m.box = m._box()
	m.custom_minimum_size = Vector2(0, 220)
	m.resized.connect(func() -> void: m.custom_minimum_size.y = roundf(m.size.x * 0.5))
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return m

func _box() -> Rect2i:
	var b := Rect2i(World.center(g), Vector2i.ONE)
	for r: Dictionary in g.rooms: b = b.merge(World.room_rect(r))
	for p: Vector2i in line: b = b.expand(p)
	for p: Vector2i in g.keep.ring: b = b.expand(p)
	if g.ways.gate: b = b.expand(Vector2i(g.ways.gate.x, g.ways.gate.y))
	for x: Array in places: b = b.expand(Vector2i(x[1]))
	return b.grow(4).intersection(Rect2i(0, 0, g.w, g.h))

func _spot(p: Vector2) -> Vector2:
	# The same slant as the valley, so that left is left, padded slightly inside the silk-scroll frame.
	var a := Vector2(box.position)
	var wide := maxf(1.0, float(box.size.x + box.size.y))
	var pad := 10.0
	var avail_w := maxf(20.0, size.x - pad * 2.0)
	var avail_h := maxf(10.0, size.y - pad * 2.0)
	var z := minf(avail_w / wide, avail_h / (wide * 0.5))
	var q := p - a
	return Vector2((q.x - q.y + box.size.y) * z + (size.x - wide * z) * 0.5, (q.x + q.y) * 0.5 * z + (size.y - wide * 0.5 * z) * 0.5)

func _tile(r: Rect2, c: Color, edge := Color.TRANSPARENT, edge_w := 1.1) -> void:
	var pts := PackedVector2Array([_spot(r.position), _spot(Vector2(r.end.x, r.position.y)), _spot(r.end), _spot(Vector2(r.position.x, r.end.y))])
	draw_colored_polygon(pts, c)
	if edge.a > 0:
		pts.append(pts[0])
		draw_polyline(pts, edge, edge_w, true)

func _poly_outline(r: Rect2, c: Color, w := 1.4) -> void:
	draw_polyline(PackedVector2Array([
		_spot(r.position),
		_spot(Vector2(r.end.x, r.position.y)),
		_spot(r.end),
		_spot(Vector2(r.position.x, r.end.y)),
		_spot(r.position),
	]), c, w, true)

func _draw_compass() -> void:
	# Miniature compass rose in top-left corner indicating isometric valley axes (zero text).
	var cc := Vector2(22.0, 22.0)
	var r := 10.0
	draw_circle(cc, r + 2.0, Color(0.08, 0.09, 0.08, 0.72))
	draw_arc(cc, r, 0.0, TAU, 24, Color(Look.GOLD, 0.50), 1.0, true)
	# Upward-pointing crimson/gold cardinal needle (north-west / mountain-head bearing)
	draw_colored_polygon(PackedVector2Array([cc + Vector2(0, -r + 1.5), cc + Vector2(2.6, 0.0), cc + Vector2(-2.6, 0.0)]), Color(Look.CINNABAR, 0.90))
	draw_colored_polygon(PackedVector2Array([cc + Vector2(0, r - 1.5), cc + Vector2(2.2, 0.0), cc + Vector2(-2.2, 0.0)]), Color(WALL, 0.65))
	draw_line(cc + Vector2(-r + 2.5, 0), cc + Vector2(r - 2.5, 0), Color(Look.GOLD, 0.45), 0.9, true)
	draw_circle(cc, 1.6, Look.GOLD)

func _draw() -> void:
	if g.is_empty() or not box.has_area() or size.x < 40.0 or size.y < 20.0: return

	# 1. Aged ink-slate scroll table backdrop with classical double border & gilded corner brackets (回纹角)
	var outer := Rect2(Vector2.ZERO, size)
	draw_rect(outer, Color("151916"), true)
	draw_rect(outer.grow(-1.5), Color(Look.GOLD, 0.34), false, 1.2)
	draw_rect(outer.grow(-4.5), Color(Look.GOLD, 0.14), false, 0.8)
	var cl := minf(10.0, minf(size.x, size.y) * 0.22)
	var brk := Color(Look.GOLD, 0.62)
	for corner: Array in [
		[Vector2(2, 2), Vector2(1, 0), Vector2(0, 1)],
		[Vector2(size.x - 2, 2), Vector2(-1, 0), Vector2(0, 1)],
		[Vector2(2, size.y - 2), Vector2(1, 0), Vector2(0, -1)],
		[Vector2(size.x - 2, size.y - 2), Vector2(-1, 0), Vector2(0, -1)],
	]:
		var cp: Vector2 = corner[0]
		draw_line(cp, cp + (corner[1] as Vector2) * cl, brk, 1.5, true)
		draw_line(cp, cp + (corner[2] as Vector2) * cl, brk, 1.5, true)

	# 2. Ground diamond with subtle drop shadow & crisp ink rim
	var map_rect := Rect2(box)
	var shadow_pts := PackedVector2Array([
		_spot(map_rect.position) + Vector2(0, 4),
		_spot(Vector2(map_rect.end.x, map_rect.position.y)) + Vector2(0, 4),
		_spot(map_rect.end) + Vector2(0, 4),
		_spot(Vector2(map_rect.position.x, map_rect.end.y)) + Vector2(0, 4),
	])
	draw_colored_polygon(shadow_pts, Color(0.03, 0.04, 0.03, 0.55))
	_tile(map_rect, GROUND, Color(WALL, 0.25), 1.2)

	# 3. Mountain terraces (gentle altitude tinting so high ground for ward towers reads immediately)
	var high: PackedByteArray = g.get("high", PackedByteArray())
	var gw: int = int(g.get("w", 0))
	var gh: int = int(g.get("h", 0))
	if gw > 0 and gh > 0 and high.size() >= gw * gh:
		var hb := box.intersection(Rect2i(0, 0, gw, gh))
		for y in range(hb.position.y, hb.end.y):
			var x := hb.position.x
			while x < hb.end.x:
				var lv: int = high[y * gw + x]
				var from := x
				while x < hb.end.x and high[y * gw + x] == lv: x += 1
				if lv > 0:
					_tile(Rect2(from, y, x - from, 1), Color(1.0, 0.98, 0.90, minf(0.055 * lv, 0.35)))
					# Subtle south/east terrace cliff rim ticks on elevated ledges
					if y + 1 < hb.end.y:
						for tx in range(from, x):
							if high[(y + 1) * gw + tx] < lv:
								draw_line(_spot(Vector2(tx, y + 1)), _spot(Vector2(tx + 1, y + 1)), Color(INK, 0.48), 1.2, true)
					if x < hb.end.x and high[y * gw + x] < lv:
						draw_line(_spot(Vector2(x, y)), _spot(Vector2(x, y + 1)), Color(INK, 0.52), 1.2, true)

	# 4. Rivers/lakes & sculpted mountain crags
	for y in range(box.position.y, box.end.y):
		var x := box.position.x
		while x < box.end.x:
			var k := World.at(g, x, y)
			var from := x
			while x < box.end.x and World.at(g, x, y) == k: x += 1
			if k == World.WATER:
				_tile(Rect2(from, y, x - from, 1), WATER)
				# Delicate water sheen line down the channel
				draw_line(_spot(Vector2(from + 0.15, y + 0.45)), _spot(Vector2(x - 0.15, y + 0.45)), Color("6ca8be", 0.28), 0.9, true)
			elif k == World.ROCK:
				_tile(Rect2(from, y, x - from, 1), ROCK, Color("2e3234", 0.55), 0.8)

	# 5. Roads/pavements & Sect Courts (clipped safely inside `box`)
	for p: Vector2i in g.floors:
		if box.has_point(p): _tile(Rect2(p, Vector2.ONE), Color(0.88, 0.82, 0.68, 0.14))
	for c: Dictionary in g.get("courts", []):
		var ci := Precinct.rect(c).intersection(box)
		if not ci.has_area(): continue
		var cr := Rect2(ci)
		var ctint: Color = PrecinctArt.TINT.get(c.kind, WALL)
		_tile(cr, Color(ctint, 0.13), Color(ctint, 0.34), 0.9)

	# 6. Ward Tower sight & overlapping crossfire kill-zones (SEEN)
	var held := {}
	for r: Dictionary in Bastion.towers(g):
		for p: Vector2i in Bastion.view(g, r):
			held[p] = held.get(p, 0) + 1
	for p: Vector2i in held:
		if not box.has_point(p): continue
		var multi: bool = held[p] >= 2
		_tile(Rect2(p, Vector2.ONE), Color(SEEN, 0.36 if multi else 0.17))
		if multi:
			# Subtle golden crossfire highlight along the tile center
			draw_line(_spot(Vector2(p) + Vector2(0.22, 0.5)), _spot(Vector2(p) + Vector2(0.78, 0.5)), Color(SEEN.lightened(0.35), 0.42), 0.85, true)

	# 7. Sect buildings, fire-spread risk roofs, and ward tower beacons
	for r: Dictionary in g.rooms:
		var rr := Rect2(World.room_rect(r)).grow(-0.12)
		var is_tower: bool = r.type == "tower"
		var fire_risk := false
		var c := Color("a89a80")
		if is_tower:
			c = SEEN
		elif Bastion.burns(r) and Bastion.TINDER.get(r.mat, 1.0) > 0.4 and Bastion.beside(g, r).any(func(o: Dictionary) -> bool: return Bastion.gap(r, o) < 1):
			c = FIRE_RISK
			fire_risk = true
		var col := c if r.done else Color(c, 0.42)
		# Tiny grounded roof shadow
		var sh := PackedVector2Array([
			_spot(rr.position) + Vector2(0, 2.0),
			_spot(Vector2(rr.end.x, rr.position.y)) + Vector2(0, 2.0),
			_spot(rr.end) + Vector2(0, 2.0),
			_spot(Vector2(rr.position.x, rr.end.y)) + Vector2(0, 2.0),
		])
		draw_colored_polygon(sh, Color(0.05, 0.04, 0.03, 0.38 if r.done else 0.18))
		_tile(rr, col, INK, 1.15)
		if r.done:
			# Sunlit upper roof ridge highlight
			draw_line(_spot(rr.position), _spot(Vector2(rr.end.x, rr.position.y)), Color(col.lightened(0.35), 0.65), 1.0, true)
			if is_tower:
				var tc := _spot(rr.get_center())
				draw_circle(tc, 3.6, INK)
				draw_circle(tc, 2.4, SEEN.lightened(0.45))
				draw_circle(tc, 1.1, Color.WHITE)
			elif fire_risk:
				draw_line(_spot(rr.position + Vector2(0.18, 0.18)), _spot(rr.end - Vector2(0.18, 0.18)), Color("ffd399", 0.55), 0.9, true)

	# 8. Proposed outer wall blueprint (`line`), built walls (`g.walls`), gates (`GATE`), and breaches (`BROKEN`)
	for p: Vector2i in line:
		if box.has_point(p):
			_tile(Rect2(p, Vector2.ONE).grow(-0.20), Color(WALL, 0.45), Color(WALL.lightened(0.25), 0.65), 0.85)
	for p: Vector2i in g.walls:
		if box.has_point(p):
			_tile(Rect2(p, Vector2.ONE).grow(-0.04), WALL, Color(INK, 0.72), 0.95)
	for x: Dictionary in Bastion.survey(g).gates:
		for p: Vector2i in x.tiles:
			if not box.has_point(p): continue
			_tile(Rect2(p, Vector2.ONE).grow(-0.02), GATE, INK, 1.0)
			# Bright jade gate threshold bar
			var gc := _spot(Vector2(p) + Vector2(0.5, 0.5))
			draw_circle(gc, 1.8, GATE.lightened(0.45))
	for p: Vector2i in g.keep.broken:
		if not box.has_point(p): continue
		var br := Rect2(p, Vector2.ONE)
		_tile(br, BROKEN, INK, 1.1)
		# Crisp dark fracture X across each broken tile
		draw_line(_spot(br.position + Vector2(0.18, 0.18)), _spot(br.end - Vector2(0.18, 0.18)), INK, 1.25, true)
		draw_line(_spot(Vector2(br.end.x - 0.18, br.position.y + 0.18)), _spot(Vector2(br.position.x + 0.18, br.end.y - 0.18)), INK, 1.25, true)

	# 9. The Last Court (退守之院) highlighted with a glowing double golden sanctuary frame
	var last_c := Bastion.last(g)
	if last_c:
		var li := Precinct.rect(last_c).intersection(box)
		if li.has_area():
			var lb := Rect2(li)
			_poly_outline(lb, Color(Look.GOLD, 0.30), 5.0)
			_poly_outline(lb, Look.GOLD, 2.1)
			_poly_outline(lb.grow(-0.14), Color(Look.GOLD.lightened(0.35), 0.65), 1.0)

	# 10. Battle Decision Seals (`places` in Battle Account): crimson primary seal & bronze secondary medallions
	var font := get_theme_default_font()
	for i in range(places.size() - 1, -1, -1):
		var at := _spot(Vector2(places[i][1]) + Vector2(0.5, 0.5))
		var primary := i == 0
		var rad := 13.0 if primary else 10.5
		if primary:
			draw_circle(at, rad + 4.5, Color(Look.CINNABAR, 0.25))
		draw_circle(at + Vector2(0, 1.8), rad + 0.6, Color(0.04, 0.03, 0.02, 0.62))
		draw_circle(at, rad, Look.CINNABAR if primary else Color("4b4038"), true, -1, true)
		draw_arc(at, rad, 0.0, TAU, 28, Look.GOLD, 1.8 if primary else 1.4, true)
		draw_arc(at, rad - 2.3, 0.0, TAU, 24, Color(Look.GOLD.lightened(0.3), 0.48), 0.8, true)
		if font:
			draw_string(font, at + Vector2(-20, 5.5), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 40, 15 if primary else 13, Color("fff7e2"))

	# 11. Classical military chart compass rose in the top-left corner when control is tall enough
	if size.x >= 90.0 and size.y >= 60.0:
		_draw_compass()
