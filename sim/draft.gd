class_name Draft
## The drawing 蓝图. The master draws ways, courts and buildings for nothing, moves them about, and only then lets the builders begin. They
## follow the drawing in its order, one thing after another, as far as the stores reach. There are two sheets, so that two ideas can be
## held against each other. Nothing here is needed to build: whoever would rather build at once still does.
##
## g.draft: {sheets: [[item, …], [item, …]], at: which sheet lies on top, on: the builders follow it, kept: [pattern, …], next: number}
##       (a way may bring "off", old gravel that is taken up when it is done)
## item: {id, k: "room", type, mat, x, y} | {id, k: "move", room, type, mat, x, y} | {id, k: "court", kind, x, y, w, h}
##       | {id, k: "way", what: a floor or "wall", tiles: [Vector2i, …]}

const AHEAD := 2  ## how many buildings are under way at once; more in a large sect
const SPARE := 10  ## what the gatherers bring in beyond what the next thing costs
const BACK := 40  ## how many steps can be undone
const LAID := 12  ## tiles of a way that are laid at a time
const VIRTUAL := -1000  ## numbers of things that stand only in the drawing begin below this

static var _rev := 0
static var _undo := []
static var _seen := []  ## [the game, what it was made from, the sect as it will be]

static func fresh(g: Dictionary) -> void:
	if not g.has("draft"): g.draft = {"sheets": [[], []], "at": 0, "on": false, "kept": [], "next": 1}

static func open(g: Dictionary) -> bool: return g.goal > 0 and Precinct.home(g)

static func items(g: Dictionary, which := -1) -> Array: return g.draft.sheets[which if which >= 0 else g.draft.at]

static func find(g: Dictionary, id: int) -> Dictionary:
	for it: Dictionary in items(g): if it.id == id: return it
	return {}

static func size_of(it: Dictionary) -> Vector2i:
	return Vector2i(it.w, it.h) if it.k == "court" else Vector2i(Data.ROOMS[it.type].w, Data.ROOMS[it.type].h)

static func rect(it: Dictionary) -> Rect2i: return Rect2i(Vector2i(it.x, it.y), size_of(it))

static func number(it: Dictionary) -> int: return VIRTUAL - int(it.id)

## What is drawn on this tile: a building before a way, and a way before a court.
static func at(g: Dictionary, p: Vector2i) -> Dictionary:
	for it: Dictionary in items(g): if it.k in ["room", "move"] and rect(it).has_point(p): return it
	for it: Dictionary in items(g): if it.k == "way" and p in it.tiles: return it
	for it: Dictionary in items(g): if it.k == "court" and rect(it).has_point(p): return it
	return {}

# --- The sect as it will be ---

## A copy of the sect in which the drawing stands already, for looking and counting only. Whatever is not drawn is shared with the
## real one, so nobody may change anything in it.
static func seen(g: Dictionary, which := -1) -> Dictionary:
	if which < 0: which = g.draft.at
	var key := [_rev, g.edit_n, g.rooms.size(), g.walls.size(), g.floors.size(), which]
	if _seen and is_same(_seen[0], g) and _seen[1] == key: return _seen[2]
	World.reachable(g, 0, 0)  # the real ground is looked at first; both share it
	var v := g.duplicate()
	v.drawn = true
	v.rooms = g.rooms.duplicate()
	v.courts = g.courts.duplicate()
	v.floors = g.floors.duplicate()
	v.walls = g.walls.duplicate()
	for it: Dictionary in items(g, which):
		match it.k:
			"room": v.rooms.append({"id": number(it), "type": it.type, "mat": it.mat, "x": it.x, "y": it.y, "done": true, "progress": 1.0, "growth": -1.0, "cool": 0})
			"move":
				for i: int in v.rooms.size():
					if v.rooms[i].id == it.room: v.rooms[i] = v.rooms[i].merged({"x": it.x, "y": it.y, "done": true}, true)
			"way":
				for p: Vector2i in it.get("off", []): v.floors.erase(p)
				for p: Vector2i in it.tiles:
					if it.what == "wall": v.walls[p] = true
					else: v.floors[p] = it.what
	for it: Dictionary in items(g, which):
		if it.k != "court": continue
		var c := {"id": number(it), "kind": it.kind, "x": it.x, "y": it.y, "w": it.w, "h": it.h, "name": 0, "grade": 1, "gate": Precinct._gate(v, rect(it))}
		v.courts.append(c)
		for p: Vector2i in Precinct.ring(rect(it)): if not Precinct.opening(v, c, p) and World.reachable(g, p.x, p.y): v.walls[p] = true
	for r: Dictionary in v.rooms:
		var s := World.room_rect(r)
		for y in range(s.position.y, s.end.y): for x in range(s.position.x, s.end.x): v.walls.erase(Vector2i(x, y)); v.floors.erase(Vector2i(x, y))
	_seen = [g, key, v]
	return v

# --- Drawing ---

static func _begin(g: Dictionary) -> void:
	_undo.append([g.seed, g.draft.at, items(g).duplicate(true)])
	if _undo.size() > BACK: _undo.pop_front()
	_rev += 1

static func can_undo(g: Dictionary) -> bool: return not _undo.is_empty() and _undo[-1][0] == g.seed and _undo[-1][1] == g.draft.at

static func undo(g: Dictionary) -> bool:
	if not can_undo(g): return false
	g.draft.sheets[g.draft.at] = _undo.pop_back()[2]
	_rev += 1
	return true

static func forget() -> void:
	_undo = []
	_rev += 1

static func turn(g: Dictionary, which: int) -> void:
	g.draft.at = which
	forget()

static func _put(g: Dictionary, it: Dictionary) -> Dictionary:
	it.id = g.draft.next
	g.draft.next += 1
	items(g).append(it)
	_rev += 1
	return it

## What speaks against drawing a building here. `but`: a building that is about to move, or one of the drawing.
static func room_problem(g: Dictionary, type: String, x: int, y: int, but := -1) -> String:
	if not Goals.unlocked(g, type): return "Not learned yet"
	var v := seen(g)
	if type == "great" and v.rooms.any(func(r: Dictionary) -> bool: return r.type == "great" and r.id != but): return "A sect has only one great hall"
	var no := World.place_problem(v, type, x, y, but)
	if no: return no
	var s := Rect2i(x, y, Data.ROOMS[type].w, Data.ROOMS[type].h)
	return "It would stand in a court's wall" if Precinct.in_wall(v, s) else ""

static func add_room(g: Dictionary, type: String, mat: String, x: int, y: int) -> Dictionary:
	if room_problem(g, type, x, y): return {}
	_begin(g)
	return _put(g, {"k": "room", "type": type, "mat": mat, "x": x, "y": y})

## A building that stands is to go somewhere else. Drawn back to where it stands, the wish is dropped.
static func add_move(g: Dictionary, id: int, x: int, y: int) -> bool:
	var r := Brain.room(g, id)
	if r.is_empty(): return false
	var was: Array = items(g).filter(func(it: Dictionary) -> bool: return it.k == "move" and it.room == id)
	if r.x == x and r.y == y:
		if was.is_empty(): return false
		_begin(g)
		items(g).erase(was[0])
		_rev += 1
		return true
	if room_problem(g, r.type, x, y, id): return false
	_begin(g)
	if was: was[0].merge({"x": x, "y": y}, true)
	else: _put(g, {"k": "move", "room": id, "type": r.type, "mat": r.mat, "x": x, "y": y})
	return true

## Something drawn before goes elsewhere on the paper, and a court takes along what is drawn inside it.
static func shift(g: Dictionary, id: int, x: int, y: int, mat := "") -> bool:
	var it := find(g, id)
	if it.is_empty() or it.k == "way": return false
	if it.k == "move": return add_move(g, it.room, x, y)
	if it.k == "room":
		if room_problem(g, it.type, x, y, number(it)): return false
		_begin(g)
		it.merge({"x": x, "y": y, "mat": mat if mat else it.mat}, true)
		return true
	var by := Vector2i(x - it.x, y - it.y)
	var s := rect(it).grow(-1)
	var all: Array = [it] + items(g).filter(func(o: Dictionary) -> bool: return o.k in ["room", "move"] and s.encloses(rect(o)))
	_begin(g)
	for o: Dictionary in all: o.merge({"x": o.x + by.x, "y": o.y + by.y}, true)
	_rev += 1
	if sound(g): return true
	undo(g)
	return false

## Does everything on the sheet stand where it could be built?
static func sound(g: Dictionary) -> bool:
	return items(g).all(func(it: Dictionary) -> bool: return fault(g, it) == "")

static func fault(g: Dictionary, it: Dictionary) -> String:
	match it.k:
		"room": return room_problem(g, it.type, it.x, it.y, number(it))
		"move": return room_problem(g, it.type, it.x, it.y, it.room) if Brain.room(g, it.room) else "This building is gone"
		"court": return Precinct.problem(seen(g), rect(it), number(it))
	return ""

static func add_court(g: Dictionary, kind: String, s: Rect2i) -> Dictionary:
	if Precinct.problem(seen(g), s): return {}
	_begin(g)
	return _put(g, {"k": "court", "kind": kind, "x": s.position.x, "y": s.position.y, "w": s.size.x, "h": s.size.y})

static func add_way(g: Dictionary, what: String, tiles: Array) -> bool:
	var v := seen(g)
	var fit := tiles.filter(func(p: Vector2i) -> bool: return Sim._paintable(v, what, p))
	if fit.is_empty(): return false
	_begin(g)
	# What was drawn here before in another kind is rubbed out.
	for it: Dictionary in items(g): if it.k == "way": it.tiles = it.tiles.filter(func(p: Vector2i) -> bool: return p not in fit)
	g.draft.sheets[g.draft.at] = items(g).filter(func(it: Dictionary) -> bool: return it.k != "way" or not it.tiles.is_empty())
	_put(g, {"k": "way", "what": what, "tiles": fit})
	return true

## Rubs one thing out; with a court goes what is drawn inside it, if one wants that.
static func remove(g: Dictionary, id: int, with_all := false) -> void:
	var it := find(g, id)
	if it.is_empty(): return
	_begin(g)
	if with_all and it.k == "court":
		var s := rect(it).grow(-1)
		g.draft.sheets[g.draft.at] = items(g).filter(func(o: Dictionary) -> bool: return not (o.k in ["room", "move"] and s.encloses(rect(o))))
	items(g).erase(it)
	_rev += 1

static func erase(g: Dictionary, tiles: Array) -> bool:
	var hit := {}
	for p: Vector2i in tiles: hit[p] = true
	var ways: Array = items(g).filter(func(it: Dictionary) -> bool: return it.k == "way" and it.tiles.any(func(p: Vector2i) -> bool: return hit.has(p)))
	if ways.is_empty(): return false
	_begin(g)
	for it: Dictionary in ways: it.tiles = it.tiles.filter(func(p: Vector2i) -> bool: return not hit.has(p))
	g.draft.sheets[g.draft.at] = items(g).filter(func(it: Dictionary) -> bool: return it.k != "way" or not it.tiles.is_empty())
	_rev += 1
	return true

static func clear(g: Dictionary) -> void:
	_begin(g)
	g.draft.sheets[g.draft.at] = []
	g.draft.on = false
	_rev += 1

static func first(g: Dictionary, id: int) -> void:
	var it := find(g, id)
	if it.is_empty(): return
	_begin(g)
	items(g).erase(it)
	items(g).push_front(it)

# --- Courts in one go ---

## A building of this kind finds its own place inside a court, one that stands or one that is drawn.
static func add_in(g: Dictionary, court: int, type: String, mat: String) -> Dictionary:
	if not Goals.unlocked(g, type): return {}
	var p := Precinct.spot(seen(g), type, mat, -1, court)
	return {} if p.x < 0 else add_room(g, type, mat, p.x, p.y)

## Keeps a court of the drawing, or one that stands, with all that is in it.
static func keep(g: Dictionary, court: int) -> bool:
	var v := seen(g)
	var c := Precinct.find(v, court)
	if c.is_empty(): return false
	var inside := Precinct.rooms(v, c)
	g.draft.kept.append({"kind": c.kind, "w": c.w, "h": c.h, "rooms": inside.map(func(r: Dictionary) -> Dictionary: return {"type": r.type, "mat": r.mat, "x": r.x - c.x, "y": r.y - c.y})})
	if g.draft.kept.size() > 8: g.draft.kept.pop_front()
	return true

static func keep_problem(g: Dictionary, k: Dictionary, at_: Vector2i) -> String:
	var v := seen(g)
	var no := Precinct.problem(v, Rect2i(at_, Vector2i(k.w, k.h)))
	if no: return no
	for r: Dictionary in k.rooms:
		no = World.place_problem(v, r.type, at_.x + r.x, at_.y + r.y)
		if no: return no
	return ""

## Sets a kept court down again. Only one great hall, and nothing nobody has learned to build.
static func set_down(g: Dictionary, k: Dictionary, at_: Vector2i) -> bool:
	if keep_problem(g, k, at_): return false
	_begin(g)
	_put(g, {"k": "court", "kind": k.kind, "x": at_.x, "y": at_.y, "w": k.w, "h": k.h})
	for r: Dictionary in k.rooms:
		if r.type != "great" and Goals.unlocked(g, r.type): _put(g, {"k": "room", "type": r.type, "mat": r.mat, "x": at_.x + r.x, "y": at_.y + r.y})
	return true

# --- Tidying up 整顿 ---

## Draws one court for the kind of building that stands about most, and moves into it whatever gains by it or loses next to nothing.
## Gives the court, or {} when nothing is left to put in order.
static func tidy(g: Dictionary) -> Dictionary:
	var v := seen(g)
	var loud := {}
	for q: Array in Precinct.quarrels(v): for r: Dictionary in q: loud[r.id] = true
	var kinds := []
	for k: String in Precinct.KINDS:
		var them := _loose(v, k)
		if them.size() < 3: continue
		kinds.append([them.size() + 2 * them.filter(func(r: Dictionary) -> bool: return loud.has(r.id)).size(), k, them])
	kinds.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	for x: Array in kinds:
		var s := Precinct.site(v)
		if not s.has_area(): return {}
		var before := items(g).duplicate(true)
		var c := add_court(g, x[1], s)
		if c.is_empty(): continue
		var mid := Vector2(s.get_center())
		var them: Array = x[2]
		them.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return mid.distance_squared_to(Vector2(a.x, a.y)) < mid.distance_squared_to(Vector2(b.x, b.y)))
		for r: Dictionary in them.slice(0, 8):
			var to := Precinct.spot(seen(g), r.type, r.mat, r.id, number(c))
			if to.x >= 0: _put(g, {"k": "move", "room": r.id, "type": r.type, "mat": r.mat, "x": to.x, "y": to.y})
		# Whoever would be much worse off stays where it is.
		var now := seen(g)
		for it: Dictionary in items(g).duplicate():
			if it.k == "move" and rect(c).encloses(rect(it)) and FengShui.score(now, Brain.room(now, it.room)).score < FengShui.score(g, Brain.room(g, it.room)).score - 6: items(g).erase(it)
		_rev += 1
		if items(g).filter(func(it: Dictionary) -> bool: return it.k == "move" and rect(c).encloses(rect(it))).size() >= 2: return c
		_undo.pop_back()
		g.draft.sheets[g.draft.at] = before
		_rev += 1
	return {}

static func _loose(v: Dictionary, kind: String) -> Array:
	return v.rooms.filter(func(r: Dictionary) -> bool: return r.id >= 0 and r.type in Precinct.KINDS[kind].types and r.type not in Precinct.STAYS and r.done and Precinct.of(v, r).is_empty())

# --- What it costs and what it is worth ---

static func cost_of(g: Dictionary, it: Dictionary) -> Dictionary:
	match it.k:
		"room": return Sim.room_cost(it.type, it.mat)
		"court": return Precinct.cost(g, rect(it))
		"way": return Sim.plan_cost(it.what, it.tiles.size())
	return {}

static func cost(g: Dictionary, which := -1) -> Dictionary:
	var out := {}
	for it: Dictionary in items(g, which):
		var c := cost_of(g, it)
		for res: String in c: out[res] = out.get(res, 0) + c[res]
	return out

## What of it the stores do not hold yet.
static func lacking(g: Dictionary) -> Dictionary:
	var c := cost(g)
	var out := {}
	for res: String in c: if g.stock[res] < c[res]: out[res] = c[res] - int(g.stock[res])
	return out

## The numbers one holds against each other: how many buildings, feng shui on the average, and how many get in each other's way.
static func worth(v: Dictionary) -> Dictionary:
	var n: int = v.rooms.size()
	return {"rooms": n, "luck": v.rooms.reduce(func(t: int, r: Dictionary) -> int: return t + int(FengShui.score(v, r).score), 0) / float(maxi(1, n)),
		"quarrels": Precinct.quarrels(v).size(), "courts": v.courts.size()}

# --- The builders ---

## What keeps this from being begun now, apart from what it costs.
static func blocked(g: Dictionary, it: Dictionary) -> String:
	match it.k:
		"room":
			if not Goals.unlocked(g, it.type): return "Not learned yet"
			if it.type == "great" and Court.hall(g): return "A sect has only one great hall"
			return World.place_problem(g, it.type, it.x, it.y)
		"move":
			var r := Brain.room(g, it.room)
			if r.is_empty(): return "This building is gone"
			if not r.done or r.has("up") or r.has("remake"): return "Somebody is still at work on it"
			if r.type == "field" and r.growth > 0.35: return "The harvest has to come in first"
			# Nobody takes the roof off a second sleeping house while the people of the first lie in the open.
			var beds: bool = r.type in Events.SLEEP
			for o: Dictionary in g.rooms: if not o.done and (o.type == r.type or beds and o.type in Events.SLEEP): return "Another one like it is being put up first"
			return Works.move_problem(g, r, it.x, it.y)
		"court": return Precinct.problem(g, rect(it))
		"way":
			# Streets that were thought out with the houses are laid when the last house is out of the way.
			if it.has("off") and items(g).any(func(o: Dictionary) -> bool: return o.k == "move"): return "The houses move first"
	return ""

## A field that is about to be laid out elsewhere is not sown again here.
static func leaves(g: Dictionary, r: Dictionary) -> bool:
	return g.has("draft") and g.draft.on and items(g).any(func(it: Dictionary) -> bool: return it.k == "move" and it.room == r.id)

static func busy(g: Dictionary) -> bool:
	return g.rooms.filter(func(r: Dictionary) -> bool: return not r.done).size() >= maxi(AHEAD, g.disciples.size() / 20)

## The first thing that can be begun, or {}. What stands in its own way is passed over, not what is merely dear.
static func next(g: Dictionary) -> Dictionary:
	for it: Dictionary in items(g): if blocked(g, it) == "": return it
	return {}

## Ways are still to be laid as they are drawn: until then nobody treads a path of his own through the plan.
static func paving(g: Dictionary) -> bool: return g.has("draft") and g.draft.on and items(g).any(func(it: Dictionary) -> bool: return it.k == "way")

static func start(g: Dictionary, on: bool) -> void:
	g.draft.on = on and not items(g).is_empty()
	if g.draft.on: hourly(g)

static func hourly(g: Dictionary) -> void:
	if not g.has("draft") or not g.draft.on or not Precinct.home(g) or g.enemies: return
	var gone: Array = items(g).filter(func(it: Dictionary) -> bool: return it.k == "move" and Brain.room(g, it.room).is_empty())
	for it: Dictionary in gone: items(g).erase(it)
	for i in 4:
		var it := next(g)
		if it.is_empty() or it.k in ["room", "move"] and busy(g): break
		if not _do(g, it): break
	if items(g).is_empty():
		g.draft.on = false
		Sim.say(g, "The last line of the drawing is built. The builders roll it up and ask for the next one.", "good")
	if gone: _rev += 1

static func _do(g: Dictionary, it: Dictionary) -> bool:
	var ok := false
	match it.k:
		"room": ok = Sim.build(g, it.type, it.mat, it.x, it.y)
		"move": ok = Works.move(g, it.room, it.x, it.y)
		"court": ok = Sim.can_afford(g, Precinct.cost(g, rect(it))) and not Precinct.make(g, it.kind, rect(it)).is_empty()
		"way":
			var left: Array[Vector2i] = []
			left.assign(it.tiles.filter(func(p: Vector2i) -> bool: return Sim._paintable(g, it.what, p)))
			var some: Array[Vector2i] = left.slice(0, LAID)
			ok = left.is_empty() or Sim.paint(g, it.what, some)
			if ok and left.size() > some.size():
				it.tiles = left.slice(some.size())
				_rev += 1
				return true
			if ok and it.get("off", []):
				for p: Vector2i in it.off: if g.floors.get(p, "") == "gravel": g.floors.erase(p)
				g.edit_n += 1
	if ok:
		items(g).erase(it)
		_undo = []
		_rev += 1
	return ok

## How much of this the gatherers bring in for the drawing.
static func wants(g: Dictionary, res: String) -> int:
	if not g.has("draft") or not g.draft.on: return 0
	var it := next(g)
	if it.is_empty(): return 0
	var c := cost_of(g, it)
	return int(c[res]) + SPARE if c.has(res) else 0
