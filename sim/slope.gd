class_name Slope
## Slopes and water 依山傍水. The ground has height: up to three terraces above the valley floor. The outermost tile of a terrace is its
## edge, held by a retaining wall. Nobody builds there, and one climbs it only slowly, unless there are stairs. Water can be bridged and led.
##
## g.high: a level for every tile, or empty while all is flat. It is replaced, never changed in place, so that others notice.
## g.stairs, g.spans, g.streams: {tile: true}

const MOST := 3
const TOOLS := {
	"raise": {"name": "Raise a terrace", "res": "stone", "per": 2, "hint": "Drag out a terrace. Its outer edge is its wall; build further in."},
	"lower": {"name": "Take a terrace down", "res": "stone", "per": 6, "hint": "Drag over a terrace to take off its top level."},
	"stairs": {"name": "Stairs", "res": "stone", "per": 1, "hint": "Tap the edge of a terrace. Without stairs, climbing it takes ages."},
	"span": {"name": "Bridge", "res": "wood", "per": 0.5, "hint": "Drag across the water. People walk over it at once."},
	"stream": {"name": "Lead water", "res": "wood", "per": 2, "hint": "Start at water, and drag to where it should run."},
	"fill": {"name": "Fill in water", "res": "stone", "per": 1, "hint": "Takes away your own streams and bridges."},
}
const CLIMB := 14.0  ## how much longer it takes over the edge of a terrace
const STEP := 1.5  ## and up a flight of stairs
const SIDES: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]

static func fresh(g: Dictionary) -> void:
	if not g.has("high"): g.high = PackedByteArray()
	for k: String in ["stairs", "spans", "streams"]: if not g.has(k): g[k] = {}

static func at(g: Dictionary, p: Vector2i) -> int:
	var h: PackedByteArray = g.get("high", PackedByteArray())
	if h.is_empty() or p.x < 0 or p.y < 0 or p.x >= g.w or p.y >= g.h: return 0
	return h[p.y * int(g.w) + p.x]

## The way down from here: the first side that lies lower, or ZERO.
static func down(g: Dictionary, p: Vector2i) -> Vector2i:
	var h := at(g, p)
	if h:
		for d: Vector2i in [Vector2i.DOWN, Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP]: if at(g, p + d) < h: return d
	return Vector2i.ZERO

static var _edge := []  ## [the heights, the stairs, {tile: true}, when, what they looked like]

## The edges of all terraces, where there are no stairs.
static func edges(g: Dictionary) -> Dictionary:
	var h: PackedByteArray = g.get("high", PackedByteArray())
	if h.is_empty(): return {}
	var stairs: Dictionary = g.stairs
	if _edge and is_same(_edge[0], h) and is_same(_edge[1], stairs) and _edge[3] == [stairs.size(), g.get("edit_n", 0)]: return _edge[2]
	var look := [g.w, g.h, hash(h), hash(stairs), hash(g.terrain)]
	var out := {}
	if _edge and _edge[4] == look: out = _edge[2]  # something else was built
	else:
		var w: int = g.w
		for i in h.size():
			if h[i] == 0: continue
			var p := Vector2i(i % w, i / w)
			if not stairs.has(p) and down(g, p) != Vector2i.ZERO: out[p] = true
	_edge = [h, stairs, out, [stairs.size(), g.get("edit_n", 0)], look]
	return out

static func edge(g: Dictionary, p: Vector2i) -> bool: return at(g, p) > 0 and edges(g).has(p)

## Is all of it on one level, and none of it at an edge?
static func level(g: Dictionary, rect: Rect2i) -> bool:
	if g.get("high", PackedByteArray()).is_empty(): return true
	var h := at(g, rect.position)
	for y in range(rect.position.y, rect.end.y): for x in range(rect.position.x, rect.end.x):
		var p := Vector2i(x, y)
		if at(g, p) != h or h and (edge(g, p) or g.stairs.has(p)): return false
	return true

static func problem(g: Dictionary, rect: Rect2i) -> String:
	return "" if level(g, rect) else "The ground is not level here"

# --- What it is good for ---

const QUIET := ["hall", "library", "teach", "ancestral", "stars", "altar", "frost"]  ## those that gain by standing high
const LIFT := 6  ## and how much, for each level
const BACKED := 8

## What height does for a building, for its Feng Shui.
static func why(g: Dictionary, r: Dictionary) -> Array:
	var out := []
	if g.get("high", PackedByteArray()).is_empty(): return out
	var d: Dictionary = Data.ROOMS[r.type]
	var h := at(g, Vector2i(r.x, r.y))
	if h and r.type in QUIET: out.append(["High up, where it is quiet and the Qi is clear", h * LIFT])
	# A terrace wall behind is as good as a cliff, for whoever has none.
	if not FengShui._has(g, r, r.y - 4, r.y - 1, World.ROCK):
		for y in range(r.y - 3, r.y):
			if at(g, Vector2i(r.x + d.w / 2, y)) > h:
				out.append(["A terrace at its back (north)", BACKED])
				break
	return out

## Does the first stand higher than the second? Then it does not hear it.
static func above(g: Dictionary, r: Dictionary, o: Dictionary) -> bool:
	return at(g, Vector2i(r.x, r.y)) > at(g, Vector2i(o.x, o.y))

# --- How the land lies 地势 ---

const LAYS := {
	"steps": ["Steps to the sky", "登云阶", "Behind the ridge the land climbs north in three broad steps."],
	"bluff": ["The leaning bluff", "倚天崖", "On one side the valley floor rises into a high bluff, close to home."],
	"waters": ["The land of streams", "水云乡", "Flat land, with streams running up from the river on both sides of home."],
	"mesa": ["The lone height", "孤云台", "One round height stands by itself in the valley."],
}

static func lay(g: Dictionary) -> String: return g.get("lay", "")

## Gives a new valley its shape. The shelf in the middle stays level, so everybody has somewhere to begin.
static func lay_out(g: Dictionary) -> void:
	fresh(g)
	var c := RandomNumberGenerator.new()
	c.seed = hash([g.seed, "lay"])
	g.lay = LAYS.keys()[c.randi_range(0, LAYS.size() - 1)]
	var mid := World.center(g)
	var wave := Wide._noise(c, 0.06)
	var side := -1 if c.randf() < 0.5 else 1
	var top := Vector2(mid) + Vector2(side * 26, c.randf_range(-6, 0))
	var h := PackedByteArray()
	h.resize(int(g.w) * int(g.h))
	var home := Rect2i(mid - Vector2i(46, 46), Vector2i(92, 92))
	for y in range(home.position.y, home.end.y): for x in range(home.position.x, home.end.x):
		var v := Vector2i(x, y) - mid
		var n := wave.get_noise_2d(x, y) * 3.0
		var u := 0.0  # how far in, in steps of one level
		match g.lay:
			"steps": if absf(v.x) + n < 32: u = (-v.y - 19 + n) / 8.0
			"bluff": if v.y + n > -15 and v.y + n < 9: u = (v.x * side - 18 + n) / 8.0
			"mesa": u = (17 - Vector2(x, y).distance_to(top) + n) / 5.0
		if u > 0 and Vector2(v.x / 16.0, v.y / 13.0).length() > 1: h[y * int(g.w) + x] = clampi(int(ceilf(u)), 0, MOST)
	# The peaks of the high terrace and of the hills stand on a level of their own.
	for o: Dictionary in g.get("peaks", []):
		if o.land not in ["terrace", "hills"]: continue
		for y in range(o.y - 10, o.y + 11): for x in range(o.x - 13, o.x + 14):
			if x > 2 and y > 2 and x < g.w - 3 and y < g.h - 3 and Vector2((x - o.x) / 12.0, (y - o.y) / 9.4).length() < 1: h[y * int(g.w) + x] = 1
	if g.lay == "waters": _brooks(g, c, mid)
	_soften(g, h)
	g.high = h
	g.edit_n = g.get("edit_n", 0) + 1
	World.forget()
	_flights(g, Vector2(mid))
	g.edit_n += 1

## The numbers of all tiles that are not on the valley floor. None of them lies at the border of the map.
static func _tall(h: PackedByteArray) -> PackedInt32Array:
	var out := PackedInt32Array()
	for i in h.size(): if h[i]: out.append(i)
	return out

## Water lies at the bottom, and nowhere does the ground rise by more than one level at once.
static func _soften(g: Dictionary, h: PackedByteArray) -> void:
	var w: int = g.w
	var tall := _tall(h)
	for i in tall: if g.terrain[i] == World.WATER: h[i] = 0
	var again := true
	while again:
		again = false
		for i in tall:
			if h[i] == 0: continue
			var least := mini(mini(h[i - 1], h[i + 1]), mini(h[i - w], h[i + w]))
			if h[i] > least + 1:
				h[i] = least + 1
				again = true

## Two streams up from the river, east and west of home, with places to cross. Between them there is room for a whole sect.
static func _brooks(g: Dictionary, c: RandomNumberGenerator, mid: Vector2i) -> void:
	var t: PackedByteArray = g.terrain.duplicate()
	var w: int = g.w
	for side: int in [-1, 1]:
		var x := float(mid.x + side * c.randi_range(25, 28))
		var turn := 0.0
		var from := mid.y + 20
		while from > mid.y and t[from * w + int(x)] != World.WATER: from -= 1
		if from == mid.y: continue
		var cross := c.randi_range(3, 5)
		var up := c.randi_range(24, 32)
		for k in range(1, up):
			var y := from - k
			turn = clampf(turn + c.randf_range(-0.25, 0.25), -0.6, 0.6)
			x = clampf(x + turn, mid.x + side * 27 - 4, mid.x + side * 27 + 4)
			if k % 9 in [cross, cross + 1]: continue
			for dx in 2: t[y * w + int(x) + dx] = World.WATER
	g.terrain = t
	g.edit_n = g.get("edit_n", 0) + 1
	World.forget()
	g.nodes = g.nodes.filter(func(n: Dictionary) -> bool: return World.reachable(g, n.x, n.y))

## Old stairs, worn into every height, on the side that looks towards home, and more where a height is large.
static func _flights(g: Dictionary, home: Vector2) -> void:
	var h: PackedByteArray = g.high
	var w: int = g.w
	var tall := _tall(h)
	for l in range(1, MOST + 1):
		var seen := {}
		for i in tall:
			if h[i] < l or seen.has(i): continue
			var queue := PackedInt32Array([i])
			seen[i] = true
			var doors: Array[Vector2i] = []
			var k := 0
			while k < queue.size():
				var j := queue[k]
				k += 1
				var p := Vector2i(j % w, j / w)
				if h[j] == l and _door(g, p): doors.append(p)
				for d: int in [-1, 1, -w, w]:
					if j + d >= 0 and j + d < h.size() and h[j + d] >= l and not seen.has(j + d):
						seen[j + d] = true
						queue.append(j + d)
			doors.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return home.distance_squared_to(a) < home.distance_squared_to(b))
			var made: Array[Vector2i] = []
			for p: Vector2i in doors:
				if made.size() >= 1 + k / 260 or made.any(func(o: Vector2i) -> bool: return Vector2(o).distance_to(p) < 14): continue
				made.append(p)
				g.stairs[p] = true
				var d := down(g, p)
				for q: Vector2i in [p + Vector2i(d.y, d.x), p - Vector2i(d.y, d.x)]:
					if h[q.y * w + q.x] == l and _door(g, q) and down(g, q) == d:
						g.stairs[q] = true
						break

## Could stairs lead down here? Only straight off one side, with firm ground at both ends.
static func _door(g: Dictionary, p: Vector2i) -> bool:
	if World.at(g, p.x, p.y) != World.GRASS: return false
	var l := at(g, p)
	var d := down(g, p)
	if d == Vector2i.ZERO or SIDES.any(func(s: Vector2i) -> bool: return s != d and at(g, p + s) < l): return false
	return World.reachable(g, p.x + d.x, p.y + d.y) and World.at(g, p.x - d.x, p.y - d.y) == World.GRASS

# --- Building it ---

static func paintable(g: Dictionary, tool: String, p: Vector2i) -> bool:
	if p.x < 1 or p.y < 1 or p.x >= g.w - 1 or p.y >= g.h - 1: return false
	var kind := World.at(g, p.x, p.y)
	match tool:
		"span": return kind == World.WATER
		"fill": return g.streams.has(p) or g.spans.has(p)
		"stairs": return kind == World.GRASS and not g.stairs.has(p) and edge(g, p) and not g.walls.has(p)
	if kind != World.GRASS or not Precinct.home(g) or g.post == p or not World.wonder_at(g, p).is_empty(): return false
	match tool:
		"stream": return at(g, p) == 0 and not g.floors.has(p) and not g.walls.has(p) and not g.spans.has(p) and not World.room_at(g, p) and Sim.decor_at(g, p).is_empty() and Flags.at(g, p).is_empty() and Aegis.at(g, p).is_empty() and not Roads.gate_rect(g).has_point(p)
		"raise": return at(g, p) < MOST and not g.spans.has(p)
		"lower": return at(g, p) > 0
	return false

## Which tiles of a dragged square can really be done. Steps are never higher than one level, water has to come from somewhere, and
## whatever stands there has to keep standing on level ground.
static func plan(g: Dictionary, tool: String, rect: Rect2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in range(rect.position.y, rect.end.y + 1): for x in range(rect.position.x, rect.end.x + 1):
		if paintable(g, tool, Vector2i(x, y)): out.append(Vector2i(x, y))
	if tool == "raise" and out:
		# One step at a time: the lowest part of what was drawn comes up first.
		var low: int = out.map(func(p: Vector2i) -> int: return at(g, p)).min()
		out = out.filter(func(p: Vector2i) -> bool: return at(g, p) == low)
	if tool == "lower" and out:
		var top: int = out.map(func(p: Vector2i) -> int: return at(g, p)).max()
		out = out.filter(func(p: Vector2i) -> bool: return at(g, p) == top)
	if tool in ["raise", "lower"]: return _steady(g, out, 1 if tool == "raise" else -1)
	if tool == "stream": return _fed(g, out)
	return out

static func _steady(g: Dictionary, them: Array[Vector2i], by: int) -> Array[Vector2i]:
	var set_ := {}
	for p: Vector2i in them: set_[p] = true
	var after := func(p: Vector2i) -> int: return at(g, p) + (by if set_.has(p) else 0)
	var again := true
	while again and set_:
		again = false
		for p: Vector2i in set_.keys():
			for d: Vector2i in SIDES:
				var q := p + d
				if World.at(g, q.x, q.y) == World.GRASS and absi(after.call(p) - after.call(q)) > 1:
					set_.erase(p)
					again = true
					break
		for r: Dictionary in g.rooms:
			var s := World.room_rect(r)
			var near := false
			for p: Vector2i in set_: if s.grow(1).has_point(p): near = true; break
			if not near: continue
			var h: int = after.call(s.position)
			var fine := true
			for y in range(s.position.y, s.end.y): for x in range(s.position.x, s.end.x):
				var p := Vector2i(x, y)
				if after.call(p) != h or SIDES.any(func(d: Vector2i) -> bool: return after.call(p + d) < h): fine = false
			if fine: continue
			for y in range(s.position.y - 1, s.end.y + 1): for x in range(s.position.x - 1, s.end.x + 1): if set_.erase(Vector2i(x, y)): again = true
	return them.filter(func(p: Vector2i) -> bool: return set_.has(p))

## Only what is joined to water that is already there.
static func _fed(g: Dictionary, them: Array[Vector2i]) -> Array[Vector2i]:
	var left := {}
	for p: Vector2i in them: left[p] = true
	var out: Array[Vector2i] = []
	var row: Array[Vector2i] = them.filter(func(p: Vector2i) -> bool: return SIDES.any(func(d: Vector2i) -> bool: return World.at(g, p.x + d.x, p.y + d.y) == World.WATER))
	while row:
		var p: Vector2i = row.pop_back()
		if not left.erase(p): continue
		out.append(p)
		for d: Vector2i in SIDES: if left.has(p + d): row.append(p + d)
	return out

static func cost(tool: String, n: int) -> Dictionary: return {TOOLS[tool].res: ceili(n / float(TOOLS[tool].per))} if n else {}

## Does the work. Refuses water that would cut a building off.
static func paint(g: Dictionary, tool: String, tiles: Array[Vector2i]) -> bool:
	if tiles.is_empty(): return false
	var land: PackedByteArray = g.terrain
	var t := land.duplicate()
	var h: PackedByteArray = g.high.duplicate()
	if tool in ["raise", "lower"] and h.is_empty(): h.resize(int(g.w) * int(g.h))
	for p: Vector2i in tiles:
		var i := p.y * int(g.w) + p.x
		match tool:
			"raise": h[i] += 1
			"lower": h[i] -= 1
			"stairs": g.stairs[p] = true
			"span": t[i] = World.GRASS
			"stream": t[i] = World.WATER
			"fill": t[i] = World.WATER if g.spans.has(p) else World.GRASS
	if tool in ["span", "stream", "fill"]:
		var doors: Array = g.rooms.map(func(r: Dictionary) -> Vector2i: return Vector2i(r.x, r.y)).filter(func(p: Vector2i) -> bool: return World.reachable(g, p.x, p.y))
		g.terrain = t
		g.edit_n += 1
		if doors.any(func(p: Vector2i) -> bool: return not World.reachable(g, p.x, p.y)):
			g.terrain = land
			g.edit_n += 1
			return false
	for p: Vector2i in tiles:
		match tool:
			"span": g.spans[p] = true
			"stream": g.streams[p] = true
			"fill":
				if not g.spans.erase(p): g.streams.erase(p)
	g.high = h
	for p: Vector2i in g.stairs.keys(): if down(g, p) == Vector2i.ZERO: g.stairs.erase(p)
	g.edit_n += 1
	return true
