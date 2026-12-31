class_name Crowd
## What would otherwise be asked again and again when many people live together: who is in which room, who has claimed which
## tree, who stands near whom, and where the next tree is. In a small sect everything goes as if this file were not here.

const MANY := 24  ## from this many people on, bodies are counted every fourth step and only a few make up their minds at once
const MINDS := 3  ## how many may do so in one step
const COMPANY := 10  ## how many people somebody thinks of when they would like company
const CELL := 8  ## tiles to one square of the map of trees and stones

static var _rooms := {}  ## room to the people whose task is there
static var _nodes := {}  ## tree or stone to who has claimed it
static var _with := {}  ## kind of care to the people who already get it
static var _on := false
static var _step := -1
static var _chosen := 0
static var _map := {}  ## square and goods to the trees and stones in it
static var _by := {}  ## number to tree or stone
static var _grow := {}  ## square to the places of its trees and stones in the list
static var _gives := {}  ## goods to every tree and stone that gives them, also along with something else
static var _of: Array = []
static var _key := []

static func many(g: Dictionary) -> bool: return g.disciples.size() > MANY

## Whether there is still time in this step for somebody to make up their mind.
static func turn(g: Dictionary) -> bool:
	if not many(g): return true
	if _step != g.time:
		_step = g.time
		_chosen = 0
	_chosen += 1
	return _chosen <= MINDS

## Looks around once, for as long as one person thinks. Nobody else moves meanwhile.
static func look(g: Dictionary) -> void:
	_rooms = {}
	_nodes = {}
	_with = {"tend": {}, "nurse": {}, "treat": {}, "bear": {}}
	for d: Dictionary in g.disciples:
		var t: Dictionary = d.task
		if t.is_empty(): continue
		var r: int = t.get("room", -1)
		if r >= 0:
			if not _rooms.has(r): _rooms[r] = []
			_rooms[r].append(d)
		if t.has("node"): _nodes[t.node] = d.id
		if _with.has(t.kind): _with[t.kind][t.with] = d.id
	_on = true

static func done() -> void: _on = false

## Whether somebody is making up their mind right now.
static func thinking() -> bool: return _on

## Everybody whose task is in a room.
static func inside(g: Dictionary, id: int) -> Array:
	return _rooms.get(id, []) if _on else g.disciples.filter(func(d: Dictionary) -> bool: return d.task.get("room", -1) == id)

static func claimed(g: Dictionary, node: int, but: int) -> bool:
	if _on: return _nodes.get(node, but) != but
	return g.disciples.any(func(o: Dictionary) -> bool: return o.id != but and o.task.get("node", -1) == node)

static func cared(g: Dictionary, id: int, kind: String, but := -1) -> bool:
	if _on: return _with[kind].get(id, but) != but
	return g.disciples.any(func(x: Dictionary) -> bool: return x.id != but and x.task.get("kind", "") == kind and x.task.with == id)

## Whom somebody thinks of when they would like company: everyone in a small sect, otherwise those who mean something to them
## and whoever is closest by.
static func company(g: Dictionary, d: Dictionary) -> Array:
	if not many(g): return g.disciples
	var out := []
	var near := []
	var dear := {d.partner: true, d.student: true, d.master: true, d.wish.get("with", -1): true}
	for o: Dictionary in g.disciples:
		if o.id == d.id: continue
		if o.downed or dear.has(o.id) or o.master == d.id: out.append(o)
		else:
			var far: float = d.pos.distance_squared_to(o.pos)
			if far < 484: near.append([far - clampf(d.bonds.get(o.id, 0.0), -40, 60) * 3.0, o.id, o])
	near.sort()
	for x: Array in near.slice(0, COMPANY): out.append(x[2])
	return out

## Everybody within `far` steps of each other, as pairs, in the order of the list.
static func pairs(g: Dictionary, far: float) -> Array:
	var all: Array = g.disciples
	var cells := {}
	var out := []
	for i in all.size():
		var c := Vector2i((all[i].pos / far).floor())
		if not cells.has(c): cells[c] = []
		cells[c].append(i)
	for i in all.size():
		var c := Vector2i((all[i].pos / far).floor())
		var js := []
		for y in 3: for x in 3: for j: int in cells.get(c + Vector2i(x - 1, y - 1), []): if j > i and all[i].pos.distance_to(all[j].pos) <= far: js.append(j)
		js.sort()
		for j: int in js: out.append([all[i], all[j]])
	return out

static func _chart(g: Dictionary) -> void:
	var key := [g.nodes.size(), g.nodes[-1].id if g.nodes else -1, g.nodes[0].id if g.nodes else -1]
	if is_same(_of, g.nodes) and key == _key: return
	_of = g.nodes
	_key = key
	_map = {}
	_by = {}
	_gives = {}
	_grow = {}
	for i in g.nodes.size():
		var n: Dictionary = g.nodes[i]
		_by[n.id] = n
		var res: String = Data.NODES[n.kind].res
		if not _map.has(res): _map[res] = {}
		var c := Vector2i(n.x / CELL, n.y / CELL)
		if not _grow.has(c): _grow[c] = PackedInt32Array()
		_grow[c].append(i)
		if not _map[res].has(c): _map[res][c] = []
		_map[res][c].append([i, n])

## Every tree and stone that gives something, also along with something else, in the order of the valley's list.
static func sources(g: Dictionary, res: String) -> Array:
	_chart(g)
	if not _gives.has(res): _gives[res] = g.nodes.filter(func(n: Dictionary) -> bool: return Data.NODES[n.kind].res == res or Data.NODES[n.kind].has(res))
	return _gives[res]

## All trees and stones in a piece of land, in the order of the valley's list.
static func within(g: Dictionary, s: Rect2i) -> Array:
	_chart(g)
	var at := PackedInt32Array()
	for y in range(s.position.y / CELL, (s.end.y - 1) / CELL + 1): for x in range(s.position.x / CELL, (s.end.x - 1) / CELL + 1):
		for i: int in _grow.get(Vector2i(x, y), PackedInt32Array()): if s.has_point(Vector2i(g.nodes[i].x, g.nodes[i].y)): at.append(i)
	at.sort()
	return Array(at).map(func(i: int) -> Dictionary: return g.nodes[i])

## The tree or stone with a number, or nothing.
static func node(g: Dictionary, id: int) -> Dictionary:
	_chart(g)
	return _by.get(id, {})

## Everything that can be gathered in the valley, in the order in which it is first met.
static func goods(g: Dictionary) -> Array:
	_chart(g)
	return _map.keys()

## The nearest tree or stone that gives something, that is ready, and that `fits`. Searches outwards, square by square.
static func nearest(g: Dictionary, pos: Vector2, res: String, fits: Callable) -> Dictionary:
	var court := Precinct.first(g, pos, res, fits)
	if court: return court
	_chart(g)
	var squares: Dictionary = _map.get(res, {})
	if squares.is_empty(): return {}
	var c := Vector2i(pos) / CELL
	var best := {}
	var top := pow(Wide.FAR, 2)  # further than that nobody walks for it
	var which := -1
	for ring in maxi(g.w, g.h) / CELL + 2:
		# Whatever lies in this ring or beyond it is at least this far away.
		if pow(maxf(0, (ring - 1) * CELL), 2) > top: break
		for y in range(-ring, ring + 1):
			var edge: bool = absi(y) == ring
			for x: int in (range(-ring, ring + 1) if edge else [-ring, ring]):
				for e: Array in squares.get(c + Vector2i(x, y), []):
					var n: Dictionary = e[1]
					if n.regrow > g.time: continue
					var far: float = pos.distance_squared_to(Vector2(n.x, n.y))
					if far > top or far == top and e[0] > which or not fits.call(n): continue
					top = far
					which = e[0]
					best = n
	return best
