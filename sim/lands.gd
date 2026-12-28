class_name Lands
## The ground of the places beyond the valley, for those who walk there themselves: bamboo valleys, snowy passes,
## ravines, forests, ruins, misty lakes and towns. A place has the same ground at every visit; what lies on it changes.

const SIZE := 44
const TOWN := 36
## What each kind of place looks like: how much of it is rock and water, how thick the trees stand, and what is found there.
const BIOMES := {
	"wood": {"name": "A dark forest", "rock": 0.36, "water": -0.42, "trees": 0.46, "stock": {"herb": 2.0, "den": 2.0, "chest": 0.6, "traveller": 0.8, "cave": 0.5, "grave": 0.4, "spring": 0.4}},
	"bamboo": {"name": "A valley of bamboo", "rock": 0.42, "water": -0.3, "trees": 0.4, "stock": {"herb": 4.0, "den": 0.8, "traveller": 1.2, "spring": 0.7, "cave": 0.35, "stele": 0.3}},
	"ruin": {"name": "Old ruins", "rock": 0.34, "water": -0.5, "trees": 0.16, "stock": {"chest": 2.4, "stele": 1.0, "den": 0.8, "grave": 1.0, "cave": 0.8, "traveller": 0.6}},
	"gorge": {"name": "A ravine", "rock": 0.1, "water": -0.44, "trees": 0.07, "stock": {"ore": 4.0, "den": 1.0, "cave": 0.7, "traveller": 0.7, "chest": 0.4}},
	"pass": {"name": "A snowy pass", "rock": 0.16, "water": -0.52, "trees": 0.2, "stock": {"shrine": 1.0, "herb": 1.4, "traveller": 1.0, "den": 0.7, "stele": 0.7, "cave": 0.6, "grave": 0.4}},
	"mist": {"name": "A lake in the mist", "rock": 0.4, "water": -0.06, "trees": 0.12, "stock": {"herb": 1.6, "chest": 1.0, "cave": 1.0, "den": 1.4, "spring": 0.6, "traveller": 0.6}},
	"wayside": {"name": "Beside the road", "rock": 0.42, "water": -0.5, "trees": 0.3, "stock": {}},
	# Above the clouds, see Upper. What is water below is cloud up there.
	"cloud": {"name": "Islands in the cloud", "rock": 0.46, "water": -0.12, "trees": 0.1, "stock": {"herb": 1.4, "den": 1.0, "chest": 0.6, "spring": 0.5, "cave": 0.4}},
	"peach": {"name": "An orchard in flower", "rock": 0.5, "water": -0.3, "trees": 0.34, "stock": {"herb": 3.4, "den": 0.8, "spring": 0.8, "shrine": 0.4}},
	"star": {"name": "A field of fallen stars", "rock": 0.26, "water": -0.24, "trees": 0.05, "stock": {"ore": 3.4, "den": 1.4, "chest": 0.6, "cave": 0.6}},
	"court": {"name": "A court nobody holds", "rock": 0.44, "water": -0.34, "trees": 0.08, "stock": {"chest": 1.8, "stele": 1.0, "den": 1.2, "shrine": 0.5}},
	"void": {"name": "The edge of everything", "rock": 0.4, "water": -0.02, "trees": 0.03, "stock": {"chest": 1.2, "den": 1.6, "ore": 1.2, "herb": 1.2, "cave": 0.6}},
	"town": {"name": "A town", "rock": 9.0, "water": -9.0, "trees": 0.0, "stock": {}},
}
const OF := {"ruin": "ruin", "lair": "wood", "vale": "bamboo", "vein": "gorge", "village": "town", "shrine": "pass", "rift": "mist", "seat": "town"}

static func biome(s: Dictionary) -> String:
	return s.get("ground", OF.get(s.get("kind", ""), "wayside"))

# --- the roads between places ---

static func spot(g: Dictionary, id: int) -> Vector2:
	var s := Region.site(g, id)
	return Vector2(s.x, s.y) if s else Region.HOME

## A point on the way from one spot to another. Roads swing around things.
static func trail(a: Vector2, b: Vector2, u: float) -> Vector2:
	var d := b - a
	var dist := d.length()
	var perp := Vector2(-d.y, d.x).normalized() if dist > 0.001 else Vector2.ZERO
	if perp.y > 0.0: perp = -perp
	var ctrl := a.lerp(b, 0.5) + perp * clampf(dist * 0.16, 10.0, 32.0)
	var t := clampf(u, 0.0, 1.0)
	return a.lerp(ctrl, t).lerp(ctrl.lerp(b, t), t)

static func hours(g: Dictionary, a: int, b: int) -> int:
	if Upper.is_place(maxi(a, b)): return Upper.hours(g, a, b)
	var far := spot(g, a).distance_to(spot(g, b))
	return maxi(3, roundi(minf(far, Nine.CLOSE) * 0.16 + maxf(0, far - Nine.CLOSE) * 0.06))

## The next place on the way home: the nearest one that lies closer to it than this does. -1 is home itself.
static func homeward(g: Dictionary, id: int) -> int:
	var at := spot(g, id)
	var best := -1
	var far := at.distance_to(Region.HOME)
	for s: Dictionary in g.region.sites:
		var p := Vector2(s.x, s.y)
		if s.id != id and p.distance_to(Region.HOME) < at.distance_to(Region.HOME) - 1 and p.distance_to(at) < far:
			far = p.distance_to(at)
			best = s.id
	return best

static func _nearest(g: Dictionary, id: int) -> int:
	var best := -1
	for s: Dictionary in g.region.sites:
		if s.id != id and (best < 0 or spot(g, s.id).distance_to(spot(g, id)) < spot(g, best).distance_to(spot(g, id))): best = s.id
	return best

## Where the roads out of a place lead. Every place can be reached from every other.
static func roads(g: Dictionary, id: int) -> Array:
	if Upper.is_place(id): return Upper.roads(g, id)
	var spots := PackedVector2Array()
	for s: Dictionary in g.region.sites: spots.append(Vector2(s.x, s.y))
	if spots != _spots:
		_spots = spots
		_web = {-1: {}}
		if spots: _web[-1][_nearest(g, -1)] = true
		for i in spots.size(): _web[i] = {}
		for i in spots.size():
			if homeward(g, i) < 0: _web[-1][i] = true
			for to: int in [homeward(g, i), _nearest(g, i)]: if to >= 0:
				_web[i][to] = true
				_web[to][i] = true
	var out: Array = _web.get(id, {}).keys()
	out.sort()
	if homeward(g, id) < 0: out.push_front(-1)
	return out
static var _spots := PackedVector2Array()  ## the places the roads were last drawn between
static var _web := {}

## Which way something lies on the ground, for a direction on the map. The ground is seen from a corner.
static func toward(dir: Vector2) -> Vector2:
	return Vector2(dir.x + dir.y * 2, dir.y * 2 - dir.x).normalized()

## What a direction on the ground is called by someone looking at the screen.
static func compass(step: Vector2) -> String:
	var on := Vector2(step.x - step.y, (step.x + step.y) * 0.5)
	return ["east", "south-east", "south", "south-west", "west", "north-west", "north", "north-east"][posmod(roundi(on.angle() / (PI / 4)), 8)]

# --- the ground ---

static func _luck(g: Dictionary, what: String) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = hash("%d %s" % [int(g.seed), what])
	return r

static func _empty(size: int) -> Dictionary:
	return {"w": size, "h": size, "terrain": PackedByteArray(), "vein": PackedFloat32Array(), "nodes": [], "rooms": [], "floors": {}, "walls": {}, "decor": [], "flags": [], "wonders": [], "giants": [], "post": Vector2i(-99, -99), "guests": [], "children": []}

## Where the road to each neighbour leaves the map: {place: tile}.
static func exits(g: Dictionary, id: int) -> Dictionary:
	if peak(Region.site(g, id)):
		# A mountain is climbed from its foot: every road ends there, side by side, in the order of where they come from.
		var from := roads(g, id)
		from.sort_custom(func(a: int, b: int) -> bool: return spot(g, a).x < spot(g, b).x)
		var foot := {}
		for i: int in from.size(): foot[from[i]] = Vector2i(roundi(remap(i, -1, from.size(), 9, 43)), 47 if i % 2 else 48)
		return foot
	var size := TOWN if biome(Region.site(g, id)) == "town" else SIZE
	var mid := Vector2(size / 2.0, size / 2.0)
	var out := {}
	for n: int in roads(g, id):
		var at := toward(spot(g, n) - spot(g, id)).angle()
		# Two roads never share a gate.
		for i in 24:
			var p := mid + Vector2.from_angle(at) * (size / 2.0 - 3)
			if not out.values().any(func(o: Vector2i) -> bool: return Vector2(o).distance_to(p) < 6):
				out[n] = Vector2i(p.round())
				break
			at += 0.26 * (1 if i % 2 else -1) * (i + 1)
	return out

## The mountain that is drawn for this place, or "". See Mounts.
static func peak(s: Dictionary) -> String:
	var id: String = s.get("small", s.get("sect", ""))
	return id if Mounts.has(id) else ""

## How this mountain looks today, as a word: it changes when another sect moves in or halls are built, and the doors change with it.
static func look(g: Dictionary, s: Dictionary) -> String:
	if not peak(s): return ""
	return "%s %d %d" % [peak(s), g.sects[s.sect].get("gen", 0) if s.sect else 0, Mounts.standing(peak(s), Sects.built(g, s.sect) if s.sect else 0.7)]

static func ground(g: Dictionary, id: int) -> Dictionary:
	var s := Region.site(g, id)
	if peak(s): return _mount(g, s)
	if biome(s) == "town": return _town(g, s)
	return _wild(g, biome(s), exits(g, id), "roam %d" % id)

## A stretch of road where something happened. A different one every time.
static func wayside(g: Dictionary) -> Dictionary:
	return _wild(g, "wayside", {-1: Vector2i(3, 22), -2: Vector2i(40, 22)}, "road %d" % int(g.time))

static func _mount(g: Dictionary, s: Dictionary) -> Dictionary:
	var out := _empty(0)
	out.merge(War.ground(g, s.sect) if s.sect else Mounts.ground(s.small, Concord.SMALL[s.small].el, 0.7, hash("%s %d" % [s.small, int(g.seed)])), true)
	# The roads run in along the foot, so that nobody starts in a bush.
	var ways := exits(g, s.id)
	for to: int in ways:
		var at := Vector2(ways[to])
		while at.distance_to(Mounts.mark(peak(s), "camp")) > 1.5:
			for d: Vector2i in [Vector2i.ZERO, Vector2i.RIGHT]:
				var t := Vector2i(at.round()) + d
				out.terrain[t.y * out.w + t.x] = World.GRASS
				if not out.floors.has(t): out.floors[t] = "sand"
			at = at.move_toward(Mounts.mark(peak(s), "camp"), 0.7)
	out.nodes = out.nodes.filter(func(n: Dictionary) -> bool: return not out.floors.has(Vector2i(n.x, n.y)))
	var doors := Mounts.doors(out.rooms)
	for i: int in doors: out.rooms[i].door = doors[i]
	out.post = Vector2i(Mounts.mark(peak(s), "square")) + Vector2i(2, 0)
	for d: Vector2i in [Vector2i(2, 0), Vector2i(-2, 0), Vector2i(2, 1), Vector2i(-2, 1), Vector2i(1, 1), Vector2i(0, 1)]:
		var t := Vector2i(Mounts.mark(peak(s), "square")) + d
		if out.terrain[t.y * out.w + t.x] == World.GRASS and not out.walls.has(t) and not World.room_at(out, t) and out.decor.all(func(o: Dictionary) -> bool: return Vector2i(o.x, o.y) != t):
			out.post = t
			break
	return out

static func _wild(g: Dictionary, kind: String, ways: Dictionary, name: String) -> Dictionary:
	var b: Dictionary = BIOMES[kind]
	var luck := _luck(g, name)
	var out := _empty(SIZE)
	var n := FastNoiseLite.new()
	n.seed = luck.randi() % 100000
	n.frequency = 0.085
	var mid := Vector2(SIZE / 2.0, SIZE / 2.0)
	# The roads: from the middle to every gate, with a bend in each.
	var lines := []
	for to: int in ways:
		var end := Vector2(ways[to])
		var side := (end - mid).orthogonal().normalized() * luck.randf_range(-5, 5)
		lines.append([mid, mid.lerp(end, 0.36) + side, mid.lerp(end, 0.7) + side * 0.6, end])
	var near := func(p: Vector2) -> float:
		var d := 99.0
		for l: Array in lines: for i in l.size() - 1: d = minf(d, Geometry2D.get_closest_point_to_segment(p, l[i], l[i + 1]).distance_to(p))
		return d
	var wet := luck.randf_range(0.3, 0.7) * SIZE
	# Some places have a lake that nobody told anyone about.
	var lake := {}
	var spot_ := absi(hash([name, int(g.seed), "lake"]))
	if kind in ["wood", "bamboo", "ruin", "wayside", "pass"] and spot_ % 100 < 28:
		lake = {"at": mid + Vector2.from_angle(spot_ / 100 % 628 / 100.0) * 13, "size": Vector2(7.5 + spot_ / 7 % 30 / 10.0, 6.0 + spot_ / 11 % 20 / 10.0)}
	var terrain := PackedByteArray()
	var vein := PackedFloat32Array()
	for y in SIZE:
		for x in SIZE:
			var p := Vector2(x, y)
			var v := n.get_noise_2d(x, y)
			var road: float = near.call(p)
			var edge := mini(mini(x, y), mini(SIZE - 1 - x, SIZE - 1 - y))
			var t := World.GRASS
			if edge < 1 or v > b.rock + minf(0, (edge - 5) * 0.035): t = World.ROCK
			elif v < b.water or lake and ((p - lake.at) / lake.size).length() + v * 0.5 < 1: t = World.WATER
			# A stream crosses the valleys and the ravines. Where a road meets it, it is narrow enough for a bridge.
			if kind in ["bamboo", "gorge", "wood"] and absf(x - wet - sin(y * 0.21 + n.seed) * 4) < 1.3 and edge > 0: t = World.WATER
			if edge > 0 and (road < 1.7 or p.distance_to(mid) < 4.5): t = World.GRASS
			terrain.append(t)
			vein.append(clampf(n.get_noise_2d(x * 1.7 + 90, y * 1.7) * 1.6, 0, 1))
			if t == World.GRASS and road < 0.62 and edge > 1: out.floors[Vector2i(x, y)] = "sand" if kind not in ["ruin", "court"] else "slate"
			elif t == World.GRASS and road > 1.5 and p.distance_to(mid) > 3.5 and luck.randf() < b.trees * (1.3 if v > 0 else 0.8):
				out.nodes.append({"id": -1 - out.nodes.size(), "kind": "boulder" if kind == "gorge" and luck.randf() < 0.6 or luck.randf() < 0.04 else "tree", "x": x, "y": y, "regrow": 0})
	out.terrain = terrain
	out.vein = vein
	if kind in ["ruin", "court"]: _fallen(out, luck, near)
	if kind not in ["gorge", "star", "void"] and hash([name, int(g.seed), "old"]) % 5 < 2: Giants.lend(out, hash([name, int(g.seed)]))
	return out

## What is left of the halls: a few corners of wall, paving with grass in it, and stone beasts nobody has fed for centuries.
static func _fallen(out: Dictionary, luck: RandomNumberGenerator, near: Callable) -> void:
	for i in 7:
		var c := Vector2i(luck.randi_range(7, SIZE - 14), luck.randi_range(7, SIZE - 14))
		var w := luck.randi_range(4, 7)
		var h := luck.randi_range(4, 6)
		for x in w + 1: for y in h + 1:
			var p := c + Vector2i(x, y)
			if out.terrain[p.y * SIZE + p.x] != World.GRASS or near.call(Vector2(p)) < 1.4: continue
			if (x in [0, w] or y in [0, h]) and luck.randf() < 0.55: out.walls[p] = true
			elif luck.randf() < 0.5: out.floors[p] = "slate"
		var post := c + Vector2i(w / 2, h / 2)
		if out.terrain[post.y * SIZE + post.x] == World.GRASS and near.call(Vector2(post)) > 1.5: out.decor.append({"kind": ["pagoda", "lion", "lion", "brazier"][luck.randi() % 4], "x": post.x, "y": post.y})
	out.nodes = out.nodes.filter(func(n: Dictionary) -> bool: return not out.walls.has(Vector2i(n.x, n.y)) and not out.decor.any(func(o: Dictionary) -> bool: return o.x == n.x and o.y == n.y))

## Two streets that cross at a square, with the shops around it and houses behind. `doors` says who is found where.
const PLOTS := [["inn", "dorm", 12, 11], ["store", "market", 21, 11], ["herbs", "infirmary", 21, 21], ["smith", "forge", 12, 21], ["house", "kitchen", 6, 12], ["house", "loom", 27, 21], ["house", "dorm", 6, 21], ["house", "dorm", 27, 12], ["sale", "library", 12, 26], ["house", "kitchen", 22, 26], ["house", "dorm", 13, 5], ["house", "loom", 21, 5]]

static func _town(g: Dictionary, s: Dictionary) -> Dictionary:
	var luck := _luck(g, "town %d" % s.id)
	var out := _empty(TOWN)
	var ways := exits(g, s.id)
	var mid := Vector2(TOWN / 2.0, TOWN / 2.0)
	var n := FastNoiseLite.new()
	n.seed = luck.randi() % 100000
	n.frequency = 0.09
	var wet := luck.randi_range(0, 3)
	for y in TOWN:
		for x in TOWN:
			var p := Vector2(x, y)
			var road := 99.0
			for to: int in ways: road = minf(road, Geometry2D.get_closest_point_to_segment(p, mid, Vector2(ways[to])).distance_to(p))
			var t := World.GRASS
			var edge := mini(mini(x, y), mini(TOWN - 1 - x, TOWN - 1 - y))
			# A river runs along one side of town.
			var bank: float = [x, y, TOWN - 1 - x, TOWN - 1 - y][wet] + n.get_noise_2d(x * 2, y * 2) * 2
			if bank > 0.6 and bank < 3.4 and road > 1.6: t = World.WATER
			elif edge < 1: t = World.ROCK
			out.terrain.append(t)
			out.vein.append(0.0)
			var paved := (absi(x - 18) <= 1 or absi(y - 17) <= 1) and x > 4 and x < 31 and y > 4 and y < 31 or absi(x - 18) < 4 and absi(y - 17) < 3
			if t == World.GRASS and (paved or road < 0.8 and edge > 0): out.floors[Vector2i(x, y)] = "slate" if paved else "sand"
	var mat: String = War.MAT[Sects.ALL[s.sect].el] if s.sect else ["timber", "brick", "stone"][luck.randi() % 3]
	for p: Array in PLOTS:
		if p[0] == "house" and luck.randf() < (0.45 if s.sect else 0.12): continue
		var def: Dictionary = Data.ROOMS[p[1]]
		var fits := true
		for y in range(p[3], p[3] + def.h): for x in range(p[2], p[2] + def.w): fits = fits and out.terrain[y * TOWN + x] == World.GRASS
		if not fits and p[0] == "house": continue
		for y in range(p[3], p[3] + def.h):
			for x in range(p[2], p[2] + def.w):
				out.terrain[y * TOWN + x] = World.GRASS
				out.floors.erase(Vector2i(x, y))
		out.rooms.append({"id": -1 - out.rooms.size(), "type": p[1], "mat": mat if p[0] != "house" else ["timber", "brick", "timber"][luck.randi() % 3], "x": p[2], "y": p[3], "progress": 1.0, "done": true, "growth": -1.0, "cool": 0, "door": p[0]})
	out.post = Vector2i(16, 15)
	out.decor = [{"kind": "basin", "x": 18, "y": 17}, {"kind": "blossom", "x": 20, "y": 19}, {"kind": "blossom", "x": 16, "y": 19}, {"kind": "brazier", "x": 20, "y": 15}]
	for y in TOWN:
		for x in TOWN:
			var p := Vector2i(x, y)
			if out.terrain[y * TOWN + x] != World.GRASS or out.floors.has(p) or x > 4 and x < 31 and y > 3 and y < 31 and luck.randf() < 0.93 or luck.randf() < 0.6 or World.room_at(out, p): continue
			out.nodes.append({"id": -1 - out.nodes.size(), "kind": "tree", "x": x, "y": y, "regrow": 0})
	return out

## A free tile somebody can walk to, between so many steps from a point, and away from everything in `taken`. (-1, -1) if there is none.
static func clearing(g: Dictionary, land: Dictionary, from: Vector2, near: float, far: float, taken: Array) -> Vector2i:
	for i in 260:
		var p := Vector2i(Rng.i(g, 3, land.w - 4), Rng.i(g, 3, land.h - 4))
		var d := Vector2(p).distance_to(from)
		if d < near or d > far or land.walls.has(p) or land.floors.has(p) and i < 160 or not World.reachable(land, p.x, p.y) or World.room_at(land, p): continue
		if land.decor.any(func(o: Dictionary) -> bool: return Vector2i(o.x, o.y) == p): continue
		if taken.all(func(o: Vector2i) -> bool: return o.distance_to(p) > (4.0 if i < 200 else 1.5)): return p
	return Vector2i(-1, -1)
