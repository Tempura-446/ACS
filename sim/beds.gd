class_name Beds
## Where people sleep: every bed a room counts stands in it, and whoever lies down takes one of them for the night.

const LONG := 42.0  ## a bed, in units of which a tile has 32

## Bed number i of n in a room of this kind: two rows, heads to the back.
static func place(type: String, n: int, i: int) -> Rect2:
	var w: float = Data.ROOMS[type].w * 32.0
	var cols := ceili(n / 2.0)
	var step := (w - 6) / cols
	var wide := minf(26, step - 2)
	return Rect2(3 + step * (i % cols) + (step - wide) / 2, 4 if i < cols else 50, wide, LONG)

static func tile(r: Dictionary, i: int) -> Vector2i:
	return Vector2i(r.x, r.y) + Vector2i(place(r.type, Works.seats(r), i).get_center() / 32.0)

## The first bed nobody has taken, or -1.
static func spare(g: Dictionary, r: Dictionary, but: int) -> int:
	var taken := Crowd.inside(g, r.id).filter(func(o: Dictionary) -> bool: return o.id != but and o.task.kind == "sleep").map(func(o: Dictionary) -> int: return int(o.task.get("bed", -1)))
	for i in Works.seats(r): if not taken.has(i): return i
	return -1

## The nearest room with a free bed: [room, bed], or nothing.
static func find(g: Dictionary, d: Dictionary) -> Array:
	var rooms: Array = g.rooms.filter(func(r: Dictionary) -> bool: return r.done and r.type in ["dorm", "long"])
	rooms.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Brain._near(d, a) < Brain._near(d, b))
	for r: Dictionary in rooms:
		var i := spare(g, r, d.id)
		if i >= 0: return [r, i]
	return []

## Lies down in a bed, or on a mat when there is none.
static func go(g: Dictionary, d: Dictionary) -> void:
	var b := find(g, d)
	if b: Brain._start(g, d, "sleep", tile(b[0], b[1]), 400, {"room": b[0].id, "bed": b[1]})
	else: Brain._start(g, d, "sleep", World.center(g) + Vector2i(d.id % 5 - 2, d.id % 3 - 1), 400)

## Whoever lies on the ground gets up as soon as a bed is free.
static func better(g: Dictionary, d: Dictionary) -> void:
	if d.task.room < 0 and d.rest < 85 and find(g, d): go(g, d)

## Sleepers of an older version have no bed of their own yet. They choose one at once.
static func fresh(g: Dictionary) -> void:
	for d: Dictionary in Person.everyone(g):
		if d.task.get("kind", "") == "sleep" and d.task.get("room", -1) >= 0 and not d.task.has("bed"): d.task = {}
