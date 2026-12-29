class_name BastionMap
extends Control
## The sect from above, as somebody sees it who wants to get in, or keep others out: walls, gates, houses, and what the towers look down on.

const GROUND := Color("2c3a30")
const WATER := Color("33586b")
const ROCK := Color("474b4c")
const WALL := Color("d9c7a0")
const GATE := Color("7fc08a")
const BROKEN := Color("d8543c")
const SEEN := Color("e2bd62")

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
	# The same slant as the valley, so that left is left.
	var a := Vector2(box.position)
	var wide := float(box.size.x + box.size.y)
	var z := minf(size.x / wide, size.y / (wide * 0.5))
	var q := p - a
	return Vector2((q.x - q.y + box.size.y) * z + (size.x - wide * z) / 2, (q.x + q.y) * 0.5 * z + (size.y - wide * 0.5 * z) / 2)

func _tile(r: Rect2, c: Color, edge := Color.TRANSPARENT) -> void:
	var pts := PackedVector2Array([_spot(r.position), _spot(Vector2(r.end.x, r.position.y)), _spot(r.end), _spot(Vector2(r.position.x, r.end.y))])
	draw_colored_polygon(pts, c)
	if edge.a > 0:
		pts.append(pts[0])
		draw_polyline(pts, edge, 1.2, true)

func _draw() -> void:
	if g.is_empty() or size.x < 40: return
	_tile(Rect2(box), GROUND)
	for y in range(box.position.y, box.end.y):
		var x := box.position.x
		while x < box.end.x:
			var k := World.at(g, x, y)
			var from := x
			while x < box.end.x and World.at(g, x, y) == k: x += 1
			if k != World.GRASS: _tile(Rect2(from, y, x - from, 1), WATER if k == World.WATER else ROCK)
	for p: Vector2i in g.floors: if box.has_point(p): _tile(Rect2(p, Vector2.ONE), Color(1, 1, 1, 0.09))
	for c: Dictionary in g.get("courts", []): _tile(Rect2(Precinct.rect(c)), Color(PrecinctArt.TINT[c.kind], 0.12))
	var held := {}
	for r: Dictionary in Bastion.towers(g): for p: Vector2i in Bastion.view(g, r): held[p] = held.get(p, 0) + 1
	for p: Vector2i in held: if box.has_point(p): _tile(Rect2(p, Vector2.ONE), Color(SEEN, 0.18 if held[p] == 1 else 0.36))
	for r: Dictionary in g.rooms:
		var c := Color("a89a80")
		if r.type == "tower": c = SEEN
		elif Bastion.burns(r) and Bastion.TINDER.get(r.mat, 1.0) > 0.4 and Bastion.beside(g, r).any(func(o: Dictionary) -> bool: return Bastion.gap(r, o) < 1): c = Color("c9773f")
		_tile(Rect2(World.room_rect(r)).grow(-0.12), c if r.done else Color(c, 0.4), Color("1d1310"))
	for p: Vector2i in line: _tile(Rect2(p, Vector2.ONE).grow(-0.18), Color(WALL, 0.45))
	for p: Vector2i in g.walls: if box.has_point(p): _tile(Rect2(p, Vector2.ONE), WALL)
	for x: Dictionary in Bastion.survey(g).gates: for p: Vector2i in x.tiles: _tile(Rect2(p, Vector2.ONE), GATE)
	for p: Vector2i in g.keep.broken: _tile(Rect2(p, Vector2.ONE), BROKEN)
	var c := Bastion.last(g)
	if c:
		var b := Rect2(Precinct.rect(c))
		draw_polyline(PackedVector2Array([_spot(b.position), _spot(Vector2(b.end.x, b.position.y)), _spot(b.end), _spot(Vector2(b.position.x, b.end.y)), _spot(b.position)]), Look.GOLD, 2.2, true)
	for i in places.size():
		var at := _spot(places[i][1] + Vector2(0.5, 0.5))
		draw_circle(at, 13 if i == 0 else 10, Look.CINNABAR if i == 0 else Color("4b4038"), true, -1, true)
		draw_arc(at, 13 if i == 0 else 10, 0, TAU, 24, Look.GOLD, 1.6, true)
		draw_string(get_theme_default_font(), at + Vector2(-20, 6), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 40, 16, Color.WHITE)
