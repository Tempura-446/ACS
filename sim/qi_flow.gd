class_name QiFlow
## Feng shui of the whole mountain 风水大局. Qi rises where a ley line comes out of the rock, and runs on from there: easily along
## ways, ley lines and the edge of water, hardly over bare ground and uphill, never through a house or a closed wall. Each step uses
## some of it up. A house has what arrives at its door, keeps it if something stands around, and suffers if a long way runs straight at it.

const FULL := 1000
const OPEN := 24  ## what a step over bare ground uses up
const WAY := 8
const VEIN := 12
const BANK := 13  ## along water
const CLIMB := 30
const REACH := 14  ## how far around the houses we look
const RICH := 600
const SOME := 300
const DRY := 60
const LONG := 9  ## steps of straight way before a door that are too many
const KEEP := 6

static var _kept := []  ## the last two lands looked at: the one that stands and the one on paper

static func home(g: Dictionary) -> bool: return not War.on(g) and not Roam.here(g)

static var _land := []  ## [the ground, what a step on it costs before anything is built, its springs]
static var _way := []  ## [what the last field was made from, its qi, where that came from]

static func _key(g: Dictionary) -> Array: return [g.seed, g.edit_n, g.rooms.size(), g.walls.size(), g.floors.size(), int(g.time) / (8 * Data.HOUR)]

## {box, qi: how much arrives at each step of the box, from: the step it came from, springs}
static func field(g: Dictionary) -> Dictionary:
	var key := _key(g)
	for x: Dictionary in _kept: if x.key == key and is_same(x.rooms, g.rooms): return x
	var c := World.center(g)
	var box := Rect2i(c, Vector2i.ONE).expand(c - Vector2i(0, 17))
	for r: Dictionary in g.rooms: if Vector2(c).distance_to(Vector2(r.x, r.y)) < 60: box = box.merge(World.room_rect(r))
	box = box.grow(REACH).intersection(Rect2i(1, 1, g.w - 2, g.h - 2))
	var f := {"key": key, "rooms": g.rooms, "box": box, "qi": PackedInt32Array(), "from": PackedInt32Array(), "springs": [], "house": {}}
	_kept.push_front(f)
	_kept.resize(mini(_kept.size(), 2))
	var w := box.size.x
	var n := w * box.size.y
	f.qi.resize(n)
	f.from.resize(n)
	f.from.fill(-1)
	# What each step costs; 0 lets nothing through.
	var land := [box, g.w, hash(g.terrain), hash(g.vein)]
	if _land.is_empty() or _land[0] != land:
		var bare := PackedInt32Array()
		var from: Array[Vector2i] = []
		bare.resize(n)
		for y in box.size.y: for x in w:
			var p := box.position + Vector2i(x, y)
			var i := p.y * int(g.w) + p.x
			if g.terrain[i] != World.GRASS: continue
			var t := OPEN
			if g.vein[i] > 0.4: t = VEIN
			if t > BANK and (g.terrain[i - 1] == World.WATER or g.terrain[i + 1] == World.WATER or g.terrain[i - g.w] == World.WATER or g.terrain[i + g.w] == World.WATER): t = BANK
			bare[y * w + x] = t
			if g.vein[i] > 0.5 and (g.terrain[i - 1] == World.ROCK or g.terrain[i + 1] == World.ROCK or g.terrain[i - g.w] == World.ROCK): from.append(p)
		_land = [land, bare, from]
	var toll: PackedInt32Array = _land[1].duplicate()
	f.springs.append_array(_land[2])
	for p: Vector2i in g.floors: if box.has_point(p) and toll[_at(box, p)]: toll[_at(box, p)] = mini(toll[_at(box, p)], WAY)
	for p: Vector2i in g.walls: if box.has_point(p): toll[_at(box, p)] = 0
	for r: Dictionary in g.rooms:
		if r.type in Data.OPEN_AIR: continue
		var b := World.room_rect(r).intersection(box)
		for y in range(b.position.y, b.end.y): for x in range(b.position.x, b.end.x):
			toll[_at(box, Vector2i(x, y))] = 0
			f.house[Vector2i(x, y)] = r.id
	# A valley without such a place has its spring where the ley line is strongest under the ridge.
	if f.springs.is_empty():
		var best := -1.0
		var at := c
		for y in range(maxi(box.position.y, c.y - 17), c.y - 6): for x in range(maxi(box.position.x, c.x - 14), mini(box.end.x, c.x + 15)):
			if toll[_at(box, Vector2i(x, y))] and g.vein[y * g.w + x] > best:
				best = g.vein[y * g.w + x]
				at = Vector2i(x, y)
		f.springs.append(at)
	var way := [box, g.w, f.springs, toll, hash(g.get("high", PackedByteArray()))]
	if _way and _way[0] == way:  # nothing stands in the way of the qi that did not before
		f.qi = _way[1]
		f.from = _way[2]
		return f
	# Outward from the springs, the fullest step first: one heap of steps for every amount.
	var heaps: Array[PackedInt32Array] = []
	heaps.resize(FULL + 1)
	for p: Vector2i in f.springs:
		f.qi[_at(box, p)] = FULL
		heaps[FULL].append(_at(box, p))
	var high := PackedByteArray(g.get("high", PackedByteArray()))
	for much in range(FULL, 0, -1):
		var heap := heaps[much]
		var k := 0
		while k < heap.size():
			var i := heap[k]
			k += 1
			if f.qi[i] != much: continue
			var x := i % w
			for d: int in [-1, 1, -w, w]:
				var j := i + d
				if j < 0 or j >= n or d == -1 and x == 0 or d == 1 and x == w - 1 or toll[j] == 0: continue
				var left := much - toll[j]
				if left <= f.qi[j]: continue
				if high:
					var a := box.position + Vector2i(x, i / w)
					var b := box.position + Vector2i(j % w, j / w)
					if high[b.y * g.w + b.x] > high[a.y * g.w + a.x]: left -= CLIMB
				if left <= f.qi[j]: continue
				f.qi[j] = left
				f.from[j] = i
				heaps[left].append(j)
	_way = [way, f.qi, f.from]
	return f

static func _at(box: Rect2i, p: Vector2i) -> int: return (p.y - box.position.y) * box.size.x + p.x - box.position.x

## How much Qi arrives here, from 0 to 1.
static func at(g: Dictionary, p: Vector2i) -> float:
	var f := field(g)
	return f.qi[_at(f.box, p)] / float(FULL) if f.box.has_point(p) else 0.0

## The steps it took to get here, from the spring.
static func course(g: Dictionary, p: Vector2i) -> Array[Vector2i]:
	var f := field(g)
	var out: Array[Vector2i] = []
	if not f.box.has_point(p) or f.qi[_at(f.box, p)] <= 0: return out
	var i := _at(f.box, p)
	while i >= 0:
		out.append(f.box.position + Vector2i(i % f.box.size.x, i / f.box.size.x))
		i = f.from[i]
	out.reverse()
	return out

## Doors whose Qi runs over this ground today, those of the house itself left out.
static func crossed(g: Dictionary, area: Rect2i, but := -1) -> int:
	var f := field(g)
	if not f.has("courses"):
		f.courses = {}
		for r: Dictionary in g.rooms:
			if r.type in Data.OPEN_AIR or not r.done or at(g, Roads.door(r)) * FULL < SOME: continue
			f.courses[r.id] = course(g, Roads.door(r))
	var n := 0
	for id: int in f.courses: if id != but and f.courses[id].any(func(p: Vector2i) -> bool: return area.has_point(p)): n += 1
	return n

## On how many of its four sides something keeps the Qi of this spot from running off: rock, water, a wall, a house, a great tree.
static func sheltered(g: Dictionary, p: Vector2i) -> int:
	var house: Dictionary = field(g).house
	var n := 0
	for way: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		for k in range(1, KEEP + 1):
			var q := p + way * k
			if World.at(g, q.x, q.y) != World.GRASS or g.walls.has(q) or house.has(q) or Giants.at(g, q):
				n += 1
				break
	return n

# --- The five elements of the courts ---

const BESIDE := 10  ## steps between two courts that still feel each other
const FED := 5
const HARMED := -4

## The element of a court: the one most of its own houses have, or "".
static func court_el(g: Dictionary, c: Dictionary) -> String:
	var n := {}
	for r: Dictionary in Precinct.own(g, c):
		var el := Essence.element(r)
		n[el] = n.get(el, 0) + 1
	var best := ""
	for el: String in Data.ELS: if n.get(el, 0) > n.get(best, 0): best = el
	return best

## Which court feeds or harms which: [from, to, 1 or -1].
static func ties(g: Dictionary) -> Array:
	var f := field(g)
	if f.has("ties"): return f.ties
	var out := []
	var all: Array = g.get("courts", [])
	for a: Dictionary in all: for b: Dictionary in all:
		if a.id == b.id or not Precinct.rect(a).grow(BESIDE).intersects(Precinct.rect(b)): continue
		var x := court_el(g, a)
		var y := court_el(g, b)
		if x == "" or y == "": continue
		if Data.GENERATES[x] == y: out.append([a, b, 1])
		elif Data.CONTROLS[x] == y: out.append([a, b, -1])
	f.ties = out
	return out

static func _court_why(g: Dictionary, r: Dictionary) -> Array:
	var out := []
	var c := Precinct.of(g, r)
	if c.is_empty() or not Precinct.fits(c, r.type): return out
	var mine := ties(g).filter(func(t: Array) -> bool: return t[1].id == c.id)
	if mine.any(func(t: Array) -> bool: return t[2] > 0): out.append(["A court beside its own feeds it", FED])
	if mine.any(func(t: Array) -> bool: return t[2] < 0): out.append(["A court beside its own stifles it", HARMED])
	return out

# --- The great formation follows the ground ---

const PILLAR := 0.03
const PLAN := 0.04

## What the lie of the pillars adds to the great formation, as shares of its strength.
static func formation(g: Dictionary) -> Array:
	var out := []
	if not home(g): return out
	var n: int = g.aegis.pillars.filter(func(x: Dictionary) -> bool: return not x.down and at(g, Vector2i(x.x, x.y)) * FULL >= RICH).size()
	if n: out.append(["Pillars that stand in the flow of Qi", mini(n, 6) * PILLAR])
	if Layout.step(g): out.append(["It follows the ground plan", Layout.step(g) * PLAN])
	return out

## Steps of way that run straight at a door.
static func rush(g: Dictionary, door: Vector2i) -> int:
	var n := 0
	while n < 40 and g.floors.has(door + Vector2i.DOWN * n) and not g.walls.has(door + Vector2i.DOWN * n): n += 1
	return n

static func why(g: Dictionary, r: Dictionary) -> Array:
	var out := []
	if not home(g) or r.type in Data.OPEN_AIR: return out
	var door := Roads.door(r)
	var f := field(g)
	if not f.box.has_point(door): return out
	var much: int = f.qi[_at(f.box, door)]
	if much >= RICH: out.append(["Qi runs right to its door", 8])
	elif much >= SOME: out.append(["Some Qi finds its door", 4])
	elif f.house.has(door) or g.walls.has(door): out.append(["Its door opens on a wall, and no Qi comes in", -6])
	elif much < DRY: out.append(["No Qi finds its door", -4])
	# There has to be something to keep.
	if much >= SOME and sheltered(g, door) == 4: out.append(["What stands around it keeps the Qi in", 5])
	# The great hall alone is meant to lie at the end of a long way.
	if r.type != "great" and rush(g, door) >= LONG: out.append(["A long straight way runs at its door", -6])
	out.append_array(_court_why(g, r))
	return out
