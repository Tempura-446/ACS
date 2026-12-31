class_name CampMap
extends Control
## Their mountain as our scouts have drawn it: the wall, the gate, the ways up, our tents, and where most of them wait.

const GROUND := Color("2f3d33")
const WATER := Color("35596c")
const ROCK := Color("454a4c")
const ROOF := Color("8d7a5b")
const WALL := Color("d9c7a0")

static var _kept := {}  ## the last mountain drawn: {key, land, row, gate}

var c: Dictionary
var land: Dictionary
var row := 39
var gate: Array = []
var spots := {}

static func make(g: Dictionary, now: Dictionary) -> CampMap:
	var m := CampMap.new()
	var key := "%s %d %d" % [now.foe, g.sects[now.foe].get("gen", 0), int(g.seed)]
	if _kept.get("key", "") != key:
		var own := War.ground(g, now.foe)
		var cut := Siege.fortify(own, now.foe)
		_kept = {"key": key, "land": own, "row": cut[0], "gate": cut[1]}
	m.c = now
	m.land = _kept.land
	m.row = _kept.row
	m.gate = _kept.gate
	m.spots = {"tower": Mounts.mark(now.foe, "path"), "road": Vector2(9, m.row - 6), "spring": m._water(Mounts.mark(now.foe, "hall")), "hall": Mounts.mark(now.foe, "hall"), "camp": Vector2(m.gate[1].x, mini(m.land.h - 5, m.row + 7))}
	m.custom_minimum_size = Vector2(0, 230)
	m.resized.connect(func() -> void: m.custom_minimum_size.y = roundf(m.size.x * 0.56))
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return m

## The nearest water to their great hall, or a place beside it.
func _water(hall: Vector2) -> Vector2:
	var best := hall + Vector2(-9, 3)
	var far := 1e9
	for y in range(4, row - 2): for x in range(3, land.w - 3):
		if land.terrain[y * land.w + x] == World.WATER and hall.distance_to(Vector2(x, y)) < far:
			far = hall.distance_to(Vector2(x, y))
			best = Vector2(x, y)
	return best

func _spot(p: Vector2) -> Vector2:
	var wide := float(land.w + land.h)
	var z := minf((size.x - 16) / wide, (size.y - 16) / (wide * 0.5))
	return Vector2((p.x - p.y + land.h) * z + (size.x - wide * z) * 0.5, (p.x + p.y) * 0.5 * z + (size.y - wide * 0.5 * z) * 0.5)

func _tile(r: Rect2, color: Color, up := 0.0) -> void:
	var d := Vector2(0, -up)
	draw_colored_polygon(PackedVector2Array([_spot(r.position) + d, _spot(Vector2(r.end.x, r.position.y)) + d, _spot(r.end) + d, _spot(Vector2(r.position.x, r.end.y)) + d]), color)

func _draw() -> void:
	if land.is_empty() or size.x < 60: return
	draw_rect(Rect2(Vector2.ZERO, size), Color("151916"))
	draw_rect(Rect2(Vector2.ZERO, size).grow(-2), Color(Look.GOLD, 0.35), false, 1.2)
	_tile(Rect2(0, 0, land.w, land.h), GROUND)
	for y: int in land.h:
		var x := 0
		while x < land.w:
			var what: int = land.terrain[y * land.w + x]
			var from := x
			while x < land.w and land.terrain[y * land.w + x] == what: x += 1
			if what != World.GRASS: _tile(Rect2(from, y, x - from, 1), WATER if what == World.WATER else ROCK)
	for r: Dictionary in land.rooms:
		var box := Rect2(World.room_rect(r)).grow(-0.2)
		_tile(box, ROOF.darkened(0.45))
		_tile(box, ROOF, 4)
	for p: Vector2i in land.walls: if p.y == row and p not in gate: _tile(Rect2(p, Vector2.ONE), WALL, 3)
	# The gate as it stands today.
	var left: float = c.get("gate", 1.0)
	for i in 3: if left > 0.05: _tile(Rect2(Vector2(gate[i]), Vector2.ONE), Color("a8402f").lerp(WALL, left * 0.5), 5)
	# The two ways in.
	var tents := _spot(spots.camp)
	var front := _spot(Vector2(gate[1]) + Vector2(0.5, 1))
	_way([tents, front], Look.GOLD)
	var back := _spot(spots.tower)
	_way([tents, _spot(Vector2(land.w - 3, row)), _spot(Vector2(land.w - 3, spots.tower.y)), back], Look.GOLD if c.seen.has("cliff") else Color(Look.GOLD, 0.45))
	for k: String in Campaign.POSTS:
		var mine: bool = c.posts.has(k)
		_flag(_spot(spots[k]), Look.tone("good") if mine else Look.tone("bad"), 9)
	if c.seen.has("watch"): draw_arc(_spot(spots.hall if c.watch == "cliff" else Vector2(gate[1]) - Vector2(0, 2)), 17, 0, TAU, 28, Look.tone("bad"), 2.5, true)
	for i in clampi(c.teams.size(), 1, 7):
		var at := tents + Vector2((i - (mini(7, c.teams.size()) - 1) / 2.0) * 17, 5 * (i % 2))
		draw_colored_polygon(PackedVector2Array([at + Vector2(-8, 5), at + Vector2(0, -9), at + Vector2(8, 5)]), Color("e6d9b8"))
		draw_colored_polygon(PackedVector2Array([at + Vector2(-2, 5), at + Vector2(0, -4), at + Vector2(2, 5)]), Color("5d4732"))
	_flag(tents + Vector2(0, -10), Look.CINNABAR, 13)

func _way(points: Array, color: Color) -> void:
	for i in points.size() - 1: draw_dashed_line(points[i], points[i + 1], color, 2.0, 6.0, true, true)

func _flag(at: Vector2, color: Color, tall: float) -> void:
	draw_circle(at, 3.0, Color("151916"))
	draw_line(at, at - Vector2(0, tall + 6), Color("e6d9b8"), 1.6, true)
	draw_colored_polygon(PackedVector2Array([at - Vector2(0, tall + 6), at + Vector2(tall, -tall - 2), at - Vector2(0, tall - 2)]), color)
