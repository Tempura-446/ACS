class_name Streets
## Streets and lanes 街巷. Between two houses a lane stays free, and before every door two steps of street, so that a road can lead there
## and one roof does not hide the next. Whoever wants houses wall to wall can still build them so by hand.
##
## A sect that grew without lanes can be set in order in one go: `lay` draws a broad way from the gate to the great hall, streets
## across it, and every house with its door on a street. It only draws, on the sheet of Draft; the builders do the rest.

const LANE := 1  ## free tiles beside and behind a house
const FRONT := 2  ## free tiles before its door
const ROW := 5  ## from one street to the next: a house of three, and its front
const FAR := 34  ## no house is sent further than this from the hall
const GOOD := 6  ## feng shui of a house on a street
const NEARER := 2.4  ## what a step away from the hall weighs
const LUCK := 0.7  ## against a point of feng shui
const BROAD := 1  ## the broad way: so many tiles to each side of its middle

static func house(type: String) -> bool: return type not in Layout.FIELD

static func size(type: String) -> Vector2i: return Vector2i(Data.ROOMS[type].w, Data.ROOMS[type].h)

## The ground a house needs for itself, with its lanes and its front.
static func room_for(type: String, at: Vector2i) -> Rect2i:
	var s := Rect2i(at, size(type)).grow(LANE)
	return s.grow_side(SIDE_BOTTOM, FRONT - LANE) if house(type) else s

## Whoever stands too close to a house of this kind here: a lane between them is missing. Fields may touch each other.
static func close(g: Dictionary, type: String, at: Vector2i, but := -1) -> Array:
	var s := Rect2i(at, size(type))
	return g.rooms.filter(func(r: Dictionary) -> bool:
		if r.id == but or not house(type) and not house(r.type): return false
		var o := World.room_rect(r)
		return s.grow(LANE).intersects(o) or house(type) and _front(s).intersects(o) or house(r.type) and _front(o).intersects(s))

static func _front(s: Rect2i) -> Rect2i: return Rect2i(s.position.x, s.end.y, s.size.x, FRONT)

## The nearest place that leaves the lanes free, no further than `far` tiles; otherwise the same place again.
static func snap(g: Dictionary, type: String, at: Vector2i, but := -1, far := 3) -> Vector2i:
	if close(g, type, at, but).is_empty(): return at
	var best := at
	var near := far * far + 1
	for y in range(-far, far + 1): for x in range(-far, far + 1):
		var p := at + Vector2i(x, y)
		if x * x + y * y >= near or World.place_problem(g, type, p.x, p.y, but) or close(g, type, p, but): continue
		best = p
		near = x * x + y * y
	return best

## A house with its lanes free and its door on a road breathes: feng shui.
static func why(g: Dictionary, r: Dictionary) -> Array:
	if not house(r.type) or not g.floors.has(Roads.door(r)): return []
	return [] if walled(g, r) else [["Its door opens on a street", GOOD]]

## Stands another house wall to wall with it?
static func walled(g: Dictionary, r: Dictionary) -> bool:
	var s := World.room_rect(r).grow(LANE)
	return g.rooms.any(func(o: Dictionary) -> bool: return o.id != r.get("id", -1) and house(o.type) and s.intersects(World.room_rect(o)))

## The houses without a lane to the next one, courts and the outlines of a plan left out: their masters know what they do.
static func tight(g: Dictionary) -> Array:
	return g.rooms.filter(func(r: Dictionary) -> bool: return house(r.type) and Precinct.of(g, r).is_empty() and walled(g, r))

# --- Setting a grown sect in order 重整街巷 ---

## Ground that is taken, counted so that any rectangle is looked up in one step.
class Ground:
	var w: int
	var h: int
	var cell: PackedInt32Array
	var sum: PackedInt32Array

	func _init(w_: int, h_: int) -> void:
		w = w_
		h = h_
		cell.resize(w * h)

	func mark(s: Rect2i, v := 1) -> void:
		s = s.intersection(Rect2i(0, 0, w, h))
		for y in range(s.position.y, s.end.y): for x in range(s.position.x, s.end.x): cell[y * w + x] += v

	func count() -> void:
		sum.resize((w + 1) * (h + 1))
		for y in h:
			var line := 0
			for x in w:
				line += cell[y * w + x]
				sum[(y + 1) * (w + 1) + x + 1] = sum[y * (w + 1) + x + 1] + line

	func empty(s: Rect2i) -> bool:
		if s.position.x < 0 or s.position.y < 0 or s.end.x > w or s.end.y > h: return false
		var a := s.position.y * (w + 1)
		var b := s.end.y * (w + 1)
		return sum[b + s.end.x] - sum[a + s.end.x] - sum[b + s.position.x] + sum[a + s.position.x] == 0

## Who stays where it is: the great hall, whatever stands in a court or on its outline of the plan, and what is still being built.
static func stays(g: Dictionary, r: Dictionary, kept: Dictionary) -> bool:
	return r.type in Precinct.STAYS or not r.done or r.has("up") or r.has("remake") or kept.has(r.id) or not Precinct.of(g, r).is_empty()

static func problem(g: Dictionary) -> String:
	if not Draft.open(g): return "Not out here"
	if g.rooms.filter(func(r: Dictionary) -> bool: return house(r.type)).size() < 4: return "There are not enough houses for a street yet"
	return ""

## Where the streets lie: x is the middle of the broad way, y the first street, that before the great hall.
static func middle(g: Dictionary) -> Vector2i:
	var h := Court.hall(g)
	if h: return Roads.door(h)
	return World.center(g)

## Draws it. Gives {moved, tiles}, or {} when nothing would change.
static func lay(g: Dictionary) -> Dictionary:
	if problem(g): return {}
	var before := Draft.items(g).duplicate(true)
	Draft._begin(g)
	# Whatever was drawn stays on the sheet, only the moves are thought out anew.
	g.draft.sheets[g.draft.at] = Draft.items(g).filter(func(it: Dictionary) -> bool: return it.k != "move")
	Draft._rev += 1
	var v := Draft.seen(g)
	var mid := middle(v)
	var moves := _moves(v, mid)
	for m: Array in moves:
		var r: Dictionary = m[0]
		Draft._put(g, {"k": "move", "room": r.id, "type": r.type, "mat": r.mat, "x": m[1].x, "y": m[1].y})
	Draft._rev += 1
	# The streets are thought out as if there were no gravel yet; whatever of the old then leads nowhere is taken up.
	var u := Draft.seen(g).duplicate()
	var old := {}
	u.floors = u.floors.duplicate()
	for p: Vector2i in u.floors.keys(): if u.floors[p] == "gravel" and Precinct.at(u, p).is_empty(): old[p] = true
	for p: Vector2i in old: u.floors.erase(p)
	var want := _ways(u, mid)
	var ways := want.filter(func(p: Vector2i) -> bool: return not old.has(p))
	var on := {}
	for p: Vector2i in want: on[p] = true
	var off := old.keys().filter(func(p: Vector2i) -> bool: return not on.has(p) and g.floors.has(p))
	if ways or off: Draft._put(g, {"k": "way", "what": "gravel", "tiles": ways, "off": off})
	if moves.is_empty() and ways.is_empty():
		Draft._undo.pop_back()
		g.draft.sheets[g.draft.at] = before
		Draft._rev += 1
		return {}
	return {"moved": moves.size(), "tiles": ways.size()}

## [[building, where to], …] in an order in which every one finds its new ground empty.
static func _moves(v: Dictionary, mid: Vector2i) -> Array:
	var kept := {}
	var ground := Ground.new(v.w, v.h)
	if Layout.drawn(v):
		for s: Dictionary in Layout.outlines(v, v.layout.kind, Layout.mid(v)):
			var in_it := Layout.filled(v, s)
			if in_it: kept[in_it.id] = true
			else: ground.mark(Layout.rect(s))
	for y in v.h: for x in v.w: if not World.reachable(v, x, y): ground.cell[y * v.w + x] += 1
	for o: Dictionary in v.decor + v.wonders + v.get("flags", []) + v.get("aegis", {}).get("pillars", []): ground.mark(Rect2i(o.x, o.y, 1, 1))
	ground.mark(Rect2i(v.get("post", Vector2i(-9, -9)), Vector2i.ONE))
	ground.mark(Roads.gate_rect(v))
	for t: Dictionary in Giants.of(v): ground.mark(Giants.roots(t))
	if Below.here(v): for f: Rect2i in v.below.fields: ground.mark(f)
	for p: Vector2i in Slope.edges(v): ground.mark(Rect2i(p, Vector2i.ONE))
	for c: Dictionary in v.courts: ground.mark(Precinct.rect(c).grow(1))
	var fixed: Array = v.rooms.filter(func(r: Dictionary) -> bool: return r.id < 0 or stays(v, r, kept))
	# The broad way from the gate is kept free over its whole length.
	var way := Rect2i(mid, Vector2i.ONE).grow(BROAD)
	var gate := Roads.root(v)
	var to := maxi(mid.y + ROW * 3, gate.y) if gate.y > mid.y else mid.y + ROW * 3
	ground.mark(Rect2i(way.position.x - 1, mid.y, way.size.x + 2, to - mid.y))
	var loose: Array = v.rooms.filter(func(r: Dictionary) -> bool: return r not in fixed)
	# Halls first, near the middle; then where people live; the fields take what is left outside.
	loose.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var x := [int(not house(a.type)), Vector2(a.x, a.y).distance_squared_to(mid), a.id]
		var y := [int(not house(b.type)), Vector2(b.x, b.y).distance_squared_to(mid), b.id]
		return x < y)
	var done := fixed.duplicate()
	var goal := {}
	for r: Dictionary in fixed: ground.mark(World.room_rect(r))
	ground.count()
	for r: Dictionary in loose:
		var at := _seat(v, ground, done, r, mid)
		if at.x < 0: at = Vector2i(r.x, r.y)
		goal[r.id] = at
		done.append(r.merged({"x": at.x, "y": at.y}, true))
		ground.mark(Rect2i(at, size(r.type)))
		ground.count()
	return _order(v, ground, loose, goal, done, mid)

## The best place for this one among all that are free: near where it stands, near the hall, with its door on a street.
static func _seat(v: Dictionary, ground: Ground, done: Array, r: Dictionary, mid: Vector2i, now := {}) -> Vector2i:
	var s := size(r.type)
	var is_house := house(r.type)
	var best := Vector2i(-1, -1)
	var top := 1e9
	var was := Vector2(r.x, r.y)
	var near := {"rooms": done}
	var tries := []
	for y in range(mid.y - FAR, mid.y + FAR + 1):
		if is_house and posmod(y + s.y - mid.y, ROW) != 0: continue
		for x in range(mid.x - FAR, mid.x + FAR + 1):
			var at := Vector2i(x, y)
			if not ground.empty(room_for(r.type, at) if is_house else Rect2i(at, s)): continue
			var c := Vector2(at) + Vector2(s) / 2.0
			var d := c.distance_to(mid)
			var cost := d * NEARER + was.distance_to(at) * 0.15
			if not is_house and d < 14: cost += (14 - d) * 2.0
			tries.append([cost, at])
	tries.sort()
	var seen := 0
	for t: Array in tries:
		if t[0] >= top or seen >= 14: break
		var at: Vector2i = t[1]
		if close(near, r.type, at, r.id): continue
		var s2 := Rect2i(at, s)
		if now and now.keys().any(func(id: int) -> bool: return id != r.id and s2.intersects(now[id])): continue
		seen += 1
		var bad := 0.0
		for o: Dictionary in done:
			var ro := World.room_rect(o)
			if s2.grow(Precinct.NEAR).intersects(ro):
				if Precinct.LOUD.has(o.type) and r.type in Precinct.LOUD[o.type][0] or Precinct.LOUD.has(r.type) and o.type in Precinct.LOUD[r.type][0]: bad += 9
				if not is_house and o.type == r.type: bad -= 2.5
		var cost: float = t[0] + bad
		if is_house: cost -= LUCK * FengShui.score(v, r.merged({"x": at.x, "y": at.y}, true)).score
		if cost < top:
			top = cost
			best = at
	return best

## An order of moving in which nobody waits for somebody who waits for him.
static func _order(v: Dictionary, ground: Ground, loose: Array, goal: Dictionary, done: Array, mid: Vector2i) -> Array:
	var now := {}
	for r: Dictionary in v.rooms: now[r.id] = World.room_rect(r)
	var left: Array = loose.filter(func(r: Dictionary) -> bool: return goal[r.id] != Vector2i(r.x, r.y))
	var out := []
	while left:
		var one := {}
		for r: Dictionary in left:
			var s := Rect2i(goal[r.id], size(r.type))
			if now.keys().all(func(id: int) -> bool: return id == r.id or not s.intersects(now[id])):
				one = r
				break
		if one.is_empty():
			# They stand in each other's way in a ring. One of them takes a place that is free already.
			for r: Dictionary in left:
				var rest := done.filter(func(o: Dictionary) -> bool: return o.id != r.id)
				ground.mark(Rect2i(goal[r.id], size(r.type)), -1)
				ground.count()
				var at := _seat(v, ground, rest, r, mid, now)
				if at.x < 0: at = goal[r.id]
				else: one = r
				goal[r.id] = at
				ground.mark(Rect2i(at, size(r.type)))
				ground.count()
				if one:
					done.assign(rest + [r.merged({"x": at.x, "y": at.y}, true)])
					break
			if one.is_empty(): return out
		left.erase(one)
		now[one.id] = Rect2i(goal[one.id], size(one.type))
		if goal[one.id] != Vector2i(one.x, one.y): out.append([one, goal[one.id]])
	return out

## The broad way, and from every door the shortest path to what is paved, along the streets.
static func _ways(v: Dictionary, mid: Vector2i) -> Array:
	var out := {}
	var u := v.duplicate()
	u.floors = v.floors.duplicate()
	for p: Vector2i in Roads.main_way(u): out[p] = true
	# Without a gate it runs down past the last street.
	if out.is_empty():
		var last := mid.y
		for r: Dictionary in v.rooms: if house(r.type) and absi(r.x - mid.x) < 14: last = maxi(last, Roads.door(r).y)
		for y in range(mid.y, mini(last, mid.y + FAR) + 1): for x in range(mid.x - BROAD, mid.x + BROAD + 1):
			var p := Vector2i(x, y)
			if not v.floors.has(p) and Sim._paintable(v, "gravel", p): out[p] = true
	for p: Vector2i in out: u.floors[p] = "gravel"
	# Every street runs from the broad way to the last door on it.
	var ends := {}
	for r: Dictionary in v.rooms:
		if not house(r.type) or Precinct.of(v, r): continue
		var d := Roads.door(r)
		if posmod(d.y - mid.y, ROW) != 0: continue
		var e: Array = ends.get_or_add(d.y, [mid.x, mid.x])
		e[0] = mini(e[0], d.x)
		e[1] = maxi(e[1], d.x)
	for y: int in ends:
		for x in range(ends[y][0], ends[y][1] + 1):
			var p := Vector2i(x, y)
			if not u.floors.has(p) and Sim._paintable(v, "gravel", p):
				out[p] = true
				u.floors[p] = "gravel"
	for r: Dictionary in v.rooms:
		if not house(r.type): continue
		u.edit_n = u.get("edit_n", 0) + 1
		for p: Vector2i in Roads.path_for(u, r) if not Roads.joined(u, r) else []:
			out[p] = true
			u.floors[p] = "gravel"
	return out.keys()
