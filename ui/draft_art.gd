class_name DraftArt
## The drawing on the ground 蓝图, plainly, for Gemini to paint over: ink lines and washed colours on whatever lies below. And the layers
## one can lay over it: where people walk, how far it is to the stores, noise, and Qi.

const LINE := Color("dff1ff")
const WASH := Color(0.32, 0.62, 0.92, 0.26)
const HOUSE := Color(0.62, 0.84, 1.0, 0.72)
const LAYERS := {"walk": "Where people walk", "reach": "How far to the stores", "noise": "Where it is loud", "qi": "Where Qi gathers"}

static func shape(s: Rect2i) -> PackedVector2Array:
	var a := Vector2(s.position)
	var b := Vector2(s.end)
	return PackedVector2Array([Art.iso(a), Art.iso(Vector2(b.x, a.y)), Art.iso(b), Art.iso(Vector2(a.x, b.y)), Art.iso(a)])

static func building(ci: CanvasItem, it: Dictionary, chosen: bool) -> void:
	var s := Draft.rect(it)
	ci.draw_colored_polygon(shape(s).slice(0, 4), WASH)
	var r := {"type": it.type, "mat": it.mat, "x": it.x, "y": it.y, "done": true, "growth": 0.6}
	ci.draw_texture(Studio.me.inside(r) if it.type in Data.OPEN_AIR else Studio.me.outside(r), Art.iso(Vector2(it.x, it.y)) - Studio.room_origin(r), HOUSE)
	ci.draw_polyline(shape(s), Look.GOLD if chosen else LINE, 3.0 if chosen else 1.8, true)

static func court(ci: CanvasItem, it: Dictionary, chosen: bool) -> void:
	var s := Draft.rect(it)
	var tint: Color = PrecinctArt.TILE[it.kind]
	ci.draw_colored_polygon(shape(s).slice(0, 4), Color(tint.lightened(0.3), 0.22))
	ci.draw_polyline(shape(s), Look.GOLD if chosen else LINE, 3.0, true)
	ci.draw_polyline(shape(s.grow(-1)), Color(LINE, 0.6), 1.4, true)

static func way(ci: CanvasItem, it: Dictionary, chosen: bool) -> void:
	for p: Vector2i in it.tiles:
		ci.draw_colored_polygon(shape(Rect2i(p, Vector2i.ONE)).slice(0, 4), Color(Look.GOLD if chosen else LINE, 0.62 if it.what == "wall" else 0.36))

## From where a building stands to where it will stand.
static func arrow(ci: CanvasItem, from: Vector2, to: Vector2) -> void:
	var a := Art.iso(from)
	var b := Art.iso(to)
	if a.distance_to(b) < 20: return
	var v := (b - a).normalized()
	var mid := (a + b) / 2 - Vector2(0, a.distance_to(b) * 0.12)
	var pts := PackedVector2Array()
	for i in 13: pts.append(a.lerp(mid, i / 12.0).lerp(mid.lerp(b, i / 12.0), i / 12.0))
	ci.draw_polyline(pts, Color(LINE, 0.8), 2.4, true)
	v = (pts[12] - pts[11]).normalized()
	ci.draw_colored_polygon(PackedVector2Array([b, b - v * 13 + v.orthogonal() * 6, b - v * 13 - v.orthogonal() * 6]), LINE)

## What a layer shows: {tile: colour}. `v` is the sect as it will be.
static func layer(g: Dictionary, v: Dictionary, kind: String) -> Dictionary:
	var out := {}
	match kind:
		"walk":
			var feet: Dictionary = g.ways.feet
			var most := 1.0
			for p: Vector2i in feet: most = maxf(most, feet[p])
			for p: Vector2i in g.ways.trail: out[p] = Color(1.0, 0.72, 0.25, 0.3)
			for p: Vector2i in feet: if feet[p] > most * 0.04: out[p] = Color(1.0, 0.72 - 0.5 * sqrt(feet[p] / most), 0.2, 0.25 + 0.5 * sqrt(feet[p] / most))
		"reach":
			var far := steps(v)
			for p: Vector2i in far: out[p] = Color(Color("4fc36a").lerp(Color("e8c14a"), far[p] / 14.0) if far[p] < 14 else Color("e8c14a").lerp(Color("d0452f"), (far[p] - 14) / 20.0), 0.42)
		"noise":
			for r: Dictionary in v.rooms:
				if not Precinct.LOUD.has(r.type) or not r.done: continue
				var c := Precinct.of(v, r)
				var s := World.room_rect(r).grow(Precinct.NEAR)
				if c and Precinct.closed(v, c): s = s.intersection(Precinct.inner(c))
				for y in range(s.position.y, s.end.y): for x in range(s.position.x, s.end.x):
					var o := Precinct.at(v, Vector2i(x, y))
					if o and (c.is_empty() or o.id != c.id) and Precinct.closed(v, o): continue
					out[Vector2i(x, y)] = Color(0.9, 0.25, 0.2, minf(0.6, out.get(Vector2i(x, y), Color(0, 0, 0, 0.12)).a + 0.16))
		"qi":
			for i: int in g.vein.size(): if g.vein[i] > 0.15: out[Vector2i(i % g.w, i / g.w)] = Color(0.3, 0.95, 0.85, clampf(g.vein[i] * 0.55, 0.1, 0.6))
	return out

## Steps to the nearest place where goods are set down, through gates and round houses.
static func steps(v: Dictionary, most := 34) -> Dictionary:
	var far := {}
	var queue: Array[Vector2i] = []
	var shut := {}
	for r: Dictionary in v.rooms:
		var s := World.room_rect(r)
		for y in range(s.position.y, s.end.y): for x in range(s.position.x, s.end.x): shut[Vector2i(x, y)] = true
		if r.type in ["treasury", "great", "kitchen"]:
			far[Roads.door(r)] = 0
			queue.append(Roads.door(r))
	var k := 0
	while k < queue.size():
		var p := queue[k]
		k += 1
		if far[p] >= most: continue
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var q := p + d
			if far.has(q) or shut.has(q) or v.walls.has(q) or World.at(v, q.x, q.y) != World.GRASS: continue
			far[q] = far[p] + 1
			queue.append(q)
	return far
