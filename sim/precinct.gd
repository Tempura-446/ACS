class_name Precinct
## Courts 院落. A wall, a gate, and one purpose inside. Buildings of that purpose strengthen each other, more so as the court rises in grade,
## and what is loud, hot or smelly outside the wall no longer bothers whoever sleeps, studies or sits within it. Nobody has to draw one:
## buildings stand wherever the master likes, inside a court or out.
## g.courts: [{id, kind, x, y, w, h (the wall included), name (which of the kind's names), grade 1 to 3, gate: a tile of the wall}]

const KINDS := {
	"living": {"name": "Living court", "han": "居院", "types": ["dorm", "long", "kitchen", "infirmary", "cellar"], "text": "Beds, food, and somebody who looks at your tongue. People sleep deeper here.",
		"names": ["Court of Listening Bamboo", "Court of Late Risers", "Court of Three Kettles", "Court of the Warm Wall"]},
	"study": {"name": "Study court", "han": "学院", "types": ["hall", "library", "teach", "ancestral", "frost", "kiln", "stars", "altar"], "text": "Halls to sit in, books, and nobody who runs.",
		"names": ["Court of Falling Ink", "Court of the Quiet Crane", "Court of One Breath", "Court of Unasked Questions"]},
	"craft": {"name": "Craft court", "han": "工院", "types": ["alchemy", "forge", "loom", "workshop", "bank", "treasury", "depot"], "text": "Fire, metal, thread and smoke, all behind one wall.",
		"names": ["Court of a Hundred Hammers", "Court of the Ninth Furnace", "Court of Sparks", "Court of the Patient Thread"]},
	"fields": {"name": "Farm court", "han": "田庄", "types": ["field", "garden", "den", "outer", "depot"], "text": "Terraces, herbs and beasts, with a fence between them and the pots.",
		"names": ["Farm of Bent Backs", "Farm of the First Rain", "Farm of Frogs", "Farm of Full Baskets"]},
	"guard": {"name": "Guard court", "han": "武院", "types": ["yard", "tower", "law", "cell", "stage"], "text": "Whoever comes for trouble finds this court first.",
		"names": ["Court of Drawn Swords", "Court of the Iron Rooster", "Court of Short Tempers", "Court of the North Wind"]},
	"guests": {"name": "Welcome court", "han": "客院", "types": ["guest", "market", "relay", "great"], "text": "Where strangers see us at our best, and no further than we like.",
		"names": ["Court of Welcome Dust", "Court of the Two Teapots", "Court of Returning Geese", "Court of Good Manners"]},
}
const GRADES := [["Plain court", "素院"], ["Fine court", "雅院"], ["Famous court", "名院"]]
const EACH := 5  ## percent for every other building of the court's purpose
const MOST := 15
const BY_GRADE := [1.0, 1.6, 2.2]
const NEEDS := [0, 3, 5]  ## buildings of its purpose a court must hold for each grade
const FAME := [0, 4, 10]
const LEAST := 6
const LARGEST := 28
const NEAR := 3
## Who disturbs whom, and what one says about it.
const LOUD := {
	"forge": [["hall", "library", "teach", "ancestral", "dorm", "long", "infirmary"], "Hammering from the forge"],
	"yard": [["hall", "library", "ancestral", "infirmary"], "Shouting from the training yard"],
	"stage": [["hall", "library", "ancestral", "infirmary"], "Cheering from the contest stage"],
	"market": [["hall", "library", "ancestral"], "Haggling from the market"],
	"den": [["dorm", "long", "kitchen", "infirmary", "guest"], "The smell of the beast garden"],
	"alchemy": [["dorm", "long", "guest"], "Smoke from the furnace"],
	"cell": [["dorm", "long", "guest"], "Cursing from the cell"],
}
const HURT := -6
const WORST := -12

static func fresh(g: Dictionary) -> void:
	if not g.has("courts"): g.courts = []

static func home(g: Dictionary) -> bool: return g.has("courts") and not War.on(g) and not Roam.here(g)

static func rect(c: Dictionary) -> Rect2i: return Rect2i(c.x, c.y, c.w, c.h)

static func inner(c: Dictionary) -> Rect2i: return rect(c).grow(-1)

static func find(g: Dictionary, id: int) -> Dictionary:
	for c: Dictionary in g.get("courts", []): if c.id == id: return c
	return {}

static func at(g: Dictionary, p: Vector2i) -> Dictionary:
	for c: Dictionary in g.get("courts", []): if inner(c).has_point(p): return c
	return {}

## The court a building stands in, with all of it inside the wall.
static func of(g: Dictionary, r: Dictionary) -> Dictionary:
	if not home(g): return {}
	var s := World.room_rect(r)
	for c: Dictionary in g.courts: if inner(c).encloses(s): return c
	return {}

static func title(c: Dictionary) -> String: return KINDS[c.kind].names[c.name % KINDS[c.kind].names.size()]

static func fits(c: Dictionary, type: String) -> bool: return type in KINDS[c.kind].types

static func rooms(g: Dictionary, c: Dictionary) -> Array:
	var s := inner(c)
	return g.rooms.filter(func(r: Dictionary) -> bool: return s.encloses(World.room_rect(r)))

static func own(g: Dictionary, c: Dictionary) -> Array: return rooms(g, c).filter(func(r: Dictionary) -> bool: return fits(c, r.type))

# --- The wall and the gate ---

static func ring(s: Rect2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for x in range(s.position.x, s.end.x): for y: int in [s.position.y, s.end.y - 1]: out.append(Vector2i(x, y))
	for y in range(s.position.y + 1, s.end.y - 1): for x: int in [s.position.x, s.end.x - 1]: out.append(Vector2i(x, y))
	return out

## A paved way that crosses the line keeps its opening, and so does the mountain gate.
static func opening(g: Dictionary, c: Dictionary, p: Vector2i) -> bool:
	return p == Vector2i(c.gate) or g.floors.has(p) or Roads.gate_rect(g).has_point(p)

## What is still missing of the wall, and what of it could stand at all.
static func gaps(g: Dictionary, c: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for p: Vector2i in ring(rect(c)): if not opening(g, c, p) and Sim._paintable(g, "wall", p): out.append(p)
	return out

static var _shut := {}  ## court to [the court, changes made to the land, walls, floors, closed]

## Would a building here stand in the wall of a court?
static func in_wall(g: Dictionary, s: Rect2i) -> bool:
	for c: Dictionary in g.get("courts", []): if s.intersects(rect(c)) and not inner(c).encloses(s): return true
	return false

## Is this no place to suggest: in the wall of a court, or in a court that is meant for something else?
static func unfit(g: Dictionary, type: String, s: Rect2i) -> bool:
	for c: Dictionary in g.get("courts", []): if s.intersects(rect(c)) and (type not in KINDS[c.kind].types or not inner(c).encloses(s)): return true
	return false

static func closed(g: Dictionary, c: Dictionary) -> bool:
	var was: Array = _shut.get(c.id, [])
	var now := [g.edit_n, g.walls.size(), g.floors.size(), g.has("drawn")]
	if was and is_same(was[0], c) and was[1] == now: return was[2]
	var v := gaps(g, c).size() <= 2
	_shut[c.id] = [c, now, v]
	return v

static func problem(g: Dictionary, s: Rect2i, but := -1) -> String:
	if s.size.x < LEAST or s.size.y < LEAST: return "A court is at least %d steps wide" % LEAST
	if s.size.x > LARGEST or s.size.y > LARGEST: return "A court is at most %d steps wide" % LARGEST
	if s.position.x < 1 or s.position.y < 1 or s.end.x >= g.w or s.end.y >= g.h: return "Outside the valley"
	for c: Dictionary in g.courts:
		# Two courts may share a wall.
		if c.id != but and s.intersects(inner(c)): return "This would cut into another court"
	if Below.in_way(g, s): return "The town stands here already"
	var within := s.grow(-1)
	for r: Dictionary in g.rooms:
		var b := World.room_rect(r)
		if s.intersects(b) and not within.encloses(b): return "The wall would run through the %s" % Data.ROOMS[r.type].name.to_lower()
	if but == -1 and not Slope.level(g, s): return "The ground is not level here"
	var firm := ring(s).filter(func(p: Vector2i) -> bool: return World.reachable(g, p.x, p.y)).size()
	return "" if firm * 2 >= ring(s).size() else "There is not enough firm ground here"

## The way in: where a path crosses the line already, or else in the middle of the side that is nearest to the root of all ways.
static func _gate(g: Dictionary, s: Rect2i) -> Vector2i:
	var to := Roads.root(g)
	if s.grow(-1).has_point(to): to = Vector2i(s.position.x + s.size.x / 2, s.end.y + 6)
	var best := Vector2i(s.position.x + s.size.x / 2, s.end.y - 1)
	var top := 1e9
	for p: Vector2i in ring(s):
		var side := _out(s, p)
		if side == Vector2i.ZERO: continue
		var a := p + side
		var b := p - side
		if not World.reachable(g, a.x, a.y) or not World.reachable(g, p.x, p.y) or World.room_at(g, a) or World.room_at(g, b) or Sim.decor_at(g, p): continue
		var mid := Vector2(s.position) + Vector2(s.size - Vector2i.ONE) / 2.0
		var v := Vector2(p).distance_to(Vector2(to)) + 1.2 * (absf(p.x - mid.x) if side.x == 0 else absf(p.y - mid.y)) - (30.0 if g.floors.has(p) else 0.0) - (2.0 if side == Vector2i.DOWN else 0.0)
		if v < top:
			top = v
			best = p
	return best

## Which way is out at this point of the wall; nowhere at the corners.
static func _out(s: Rect2i, p: Vector2i) -> Vector2i:
	var x := -1 if p.x == s.position.x else int(p.x == s.end.x - 1)
	var y := -1 if p.y == s.position.y else int(p.y == s.end.y - 1)
	return Vector2i.ZERO if x and y else Vector2i(x, y)

static func facing(c: Dictionary) -> Vector2i: return _out(rect(c), Vector2i(c.gate))

static func cost(g: Dictionary, s: Rect2i) -> Dictionary:
	var c := {"x": s.position.x, "y": s.position.y, "w": s.size.x, "h": s.size.y, "gate": _gate(g, s)}
	return Sim.plan_cost("wall", gaps(g, c).size())

static func make(g: Dictionary, kind: String, s: Rect2i) -> Dictionary:
	if not home(g) or problem(g, s): return {}
	var used: Array = g.courts.filter(func(c: Dictionary) -> bool: return c.kind == kind).map(func(c: Dictionary) -> int: return c.name)
	var free: Array = range(KINDS[kind].names.size()).filter(func(i: int) -> bool: return i not in used)
	var c := {"id": g.next_id, "kind": kind, "x": s.position.x, "y": s.position.y, "w": s.size.x, "h": s.size.y, "name": free[0] if free else used.size(), "grade": 1, "gate": _gate(g, s)}
	g.next_id += 1
	g.courts.append(c)
	g.walls.erase(Vector2i(c.gate))
	for t: Dictionary in g.nodes.duplicate(): if Vector2i(t.x, t.y) == Vector2i(c.gate): Sim._clear_node(g, t)
	g.edit_n += 1
	mend(g, c)
	_lead(g, c)
	Sim.say(g, "%s has a gate now. Whoever goes in knows what for." % title(c), "good")
	return c

## Lays as much of the wall as there is stone for.
static func mend(g: Dictionary, c: Dictionary) -> int:
	var list := gaps(g, c)
	while list and not Sim.can_afford(g, Sim.plan_cost("wall", list.size())): list.resize(maxi(0, list.size() - Data.WALL_PER))
	if list.is_empty(): return 0
	Sim.paint(g, "wall", list)
	return list.size()

## A path from the gate to the nearest way, if paths are laid by themselves.
static func _lead(g: Dictionary, c: Dictionary) -> void:
	if not Roads.of(g).get("auto", false): return
	var on := Roads.net(g)
	var way := []
	for p: Vector2i in Roads._line(g, Vector2i(c.gate), Roads.root(g)):
		if on.has(p): break
		if not g.floors.has(p): way.append(p)
	if way.size() <= Roads.FAR and Sim.plan_cost("gravel", way.size()).get("stone", 0) <= g.stock.stone - Roads.KEEP: Roads._pave(g, way)
	for r: Dictionary in rooms(g, c): Roads.built(g, r)

static func take_down(g: Dictionary, c: Dictionary) -> void:
	let_grow(g, c)
	g.courts.erase(c)
	var kept := {}
	for o: Dictionary in g.courts: for p: Vector2i in ring(rect(o)): kept[p] = true
	for p: Vector2i in ring(rect(c)): if not kept.has(p): g.walls.erase(p)
	g.edit_n += 1

static func turn(g: Dictionary, c: Dictionary, kind: String) -> void:
	c.merge({"kind": kind, "name": 0, "grade": 1 if c.kind != kind else c.grade}, true)
	g.edit_n += 1

static func rename(g: Dictionary, c: Dictionary) -> void:
	c.name = (c.name + 1) % KINDS[c.kind].names.size()
	g.edit_n += 1

# --- Clearing the ground ---

const WILD := ["tree", "boulder"]  ## what is cleared away; herbs and crystals are left in peace
const NEVER := 1 << 40
const WALK := 40  ## how far people go to clear a court rather than cut something nearer

static var _plots := []  ## [the trees and stones, how many, changes made to the land, the ones in courts that want clearing]

static func plot(g: Dictionary) -> Array:
	var key := [g.nodes.size(), g.edit_n, g.courts.size()]
	if _plots and is_same(_plots[0], g.nodes) and _plots[1] == key: return _plots[2]
	var out := []
	for c: Dictionary in g.courts:
		if not c.get("clear", true): continue
		var s := inner(c)
		for n: Dictionary in g.nodes: if n.kind in WILD and s.has_point(Vector2i(n.x, n.y)): out.append(n)
	_plots = [g.nodes, key, out]
	return out

static func littered(g: Dictionary, res: String) -> bool:
	return home(g) and not g.courts.is_empty() and plot(g).any(func(n: Dictionary) -> bool: return n.regrow <= g.time and Data.NODES[n.kind].res == res)

static func to_clear(g: Dictionary, c: Dictionary) -> int:
	var s := inner(c)
	return g.nodes.filter(func(n: Dictionary) -> bool: return n.kind in WILD and n.regrow <= g.time and s.has_point(Vector2i(n.x, n.y))).size()

## Whoever cuts wood or stone does it in a court first, as long as something stands there that is in the way.
static func first(g: Dictionary, pos: Vector2, res: String, fits: Callable) -> Dictionary:
	if not home(g) or g.courts.is_empty(): return {}
	var best := {}
	var top := float(WALK * WALK)
	for n: Dictionary in plot(g):
		if n.regrow > g.time or Data.NODES[n.kind].res != res: continue
		var far := pos.distance_squared_to(Vector2(n.x, n.y))
		if far < top and fits.call(n):
			top = far
			best = n
	return best

## When something is cut down: does it grow again?
static func again(g: Dictionary, n: Dictionary) -> int:
	if home(g) and n.kind in WILD:
		var c := at(g, Vector2i(n.x, n.y))
		if c and c.get("clear", true): return NEVER
	return g.time + Data.NODES[n.kind].regrow * Data.DAY

static func let_grow(g: Dictionary, c: Dictionary) -> void:
	var s := inner(c)
	for n: Dictionary in g.nodes: if n.regrow == NEVER and s.has_point(Vector2i(n.x, n.y)): n.regrow = g.time + Data.NODES[n.kind].regrow * Data.DAY

static func set_clear(g: Dictionary, c: Dictionary, on: bool) -> void:
	c.clear = on
	if not on: let_grow(g, c)
	g.edit_n += 1

# --- Rising ---

static func rise_cost(c: Dictionary) -> Dictionary:
	var n: int = 2 * (c.w + c.h)
	return {} if c.grade >= GRADES.size() else ({"wood": n / 2, "stone": n / 2} if c.grade == 1 else {"stone": n, "spirit": maxi(6, n / 5)})

static func rise_problem(g: Dictionary, c: Dictionary) -> String:
	if c.grade >= GRADES.size(): return "There is no finer court"
	var done: Array = own(g, c).filter(func(r: Dictionary) -> bool: return r.done)
	if done.size() < NEEDS[c.grade]: return "Needs %d buildings that belong here, %d stand" % [NEEDS[c.grade], done.size()]
	if c.grade == 2:
		var good: int = done.filter(func(r: Dictionary) -> bool: return Works.grade(r) >= 2).size()
		if good * 2 < done.size(): return "Half of them must be raised first, %d are" % good
	if not closed(g, c): return "The wall has gaps"
	return "" if Sim.can_afford(g, rise_cost(c)) else "Costs %s" % Sim.cost_text(rise_cost(c))

static func rise(g: Dictionary, c: Dictionary) -> bool:
	if rise_problem(g, c): return false
	Sim.pay(g, rise_cost(c))
	c.grade += 1
	g.fame += FAME[c.grade - 1]
	g.edit_n += 1
	Sim.say(g, "%s is a %s now. People walk through its gate more slowly than they need to." % [title(c), GRADES[c.grade - 1][0].to_lower()], "good")
	return true

# --- What it is worth ---

## Reasons for a building's score, as FengShui lists them. `r` may be a building that is only being placed.
static func why(g: Dictionary, r: Dictionary) -> Array:
	if g.get("courts", []).is_empty() or not r.get("done", false) or g.has("drawn"): return _why(g, r)
	var was: Array = _whys.get(r.id, [])
	var now := [g.edit_n, g.rooms.size(), g.walls.size(), int(g.time / Data.HOUR), g.courts.size()]
	if was and is_same(was[0], r) and was[1] == now: return was[2]
	var v := _why(g, r)
	_whys[r.id] = [r, now, v]
	return v

static var _whys := {}  ## building to [the building, the state of the land, its reasons]

static func _why(g: Dictionary, r: Dictionary) -> Array:
	var out := []
	if not home(g): return out
	var c := of(g, r)
	if c and fits(c, r.type):
		var n: int = own(g, c).filter(func(o: Dictionary) -> bool: return o.id != r.get("id", -1) and o.done).size()
		var v := roundi(mini(MOST, n * EACH) * BY_GRADE[c.grade - 1])
		if v: out.append(["Among its own kind in the %s" % KINDS[c.kind].name.to_lower(), v])
	var bad := 0
	var mine := World.room_rect(r).grow(NEAR)
	for o: Dictionary in g.rooms:
		if o.id == r.get("id", -1) or not o.done or not LOUD.has(o.type) or r.type not in LOUD[o.type][0] or not mine.intersects(World.room_rect(o)) or apart(g, c, of(g, o)) or Slope.above(g, r, o): continue
		var v := maxi(WORST, bad + HURT)
		if v != bad: out.append([LOUD[o.type][1], v - bad])
		bad = v
	return out

## Is there a court's wall between the two?
static func apart(g: Dictionary, a: Dictionary, b: Dictionary) -> bool:
	if a.is_empty() and b.is_empty() or a and b and a.id == b.id: return false
	return a and closed(g, a) or b and closed(g, b)

## Pairs that get in each other's way: [who suffers, who is loud].
static func quarrels(g: Dictionary) -> Array:
	var out := []
	for r: Dictionary in g.rooms:
		for o: Dictionary in g.rooms:
			if o.id != r.id and LOUD.has(o.type) and r.type in LOUD[o.type][0] and World.room_rect(r).grow(NEAR).intersects(World.room_rect(o)) and not apart(g, of(g, r), of(g, o)) and not Slope.above(g, r, o): out.append([r, o])
	return out

## A free place for this building in a court of its kind, or (-1, -1). `but` is a building that is about to move, `only` the one court asked for.
static func spot(g: Dictionary, type: String, mat: String, but := -1, only := -1) -> Vector2i:
	var best := Vector2i(-1, -1)
	if not home(g): return best
	var top := -1e9
	var can: Array[Vector2i] = []
	for c: Dictionary in g.courts:
		if not fits(c, type) or only != -1 and c.id != only: continue
		var s := inner(c)
		var d: Dictionary = Data.ROOMS[type]
		for y in range(s.position.y, s.end.y - d.h + 1): for x in range(s.position.x, s.end.x - d.w + 1):
			# A step is left free along the wall and between the houses, so that every door can be reached.
			var b := Rect2i(x, y, d.w, d.h)
			if b.has_point(Vector2i(c.gate) - facing(c)): continue
			if g.rooms.any(func(r: Dictionary) -> bool: return r.id != but and b.grow(1).intersects(World.room_rect(r))) or World.place_problem(g, type, x, y, but): continue
			can.append(Vector2i(x, y))
	# In a wide court it is enough to look at some of the places.
	for i in range(0, can.size(), maxi(1, can.size() / 36)):
		var p: Vector2i = can[i]
		var v: float = FengShui.score(g, {"id": but, "type": type, "mat": mat, "x": p.x, "y": p.y}).score + Roads.ease_of(g, type, p, but)
		if v > top:
			top = v
			best = p
	return best

## Open ground for a new court, as near to the middle of the sect as it goes, or an empty one.
static func site(g: Dictionary, sizes := [Vector2i(18, 14), Vector2i(15, 12), Vector2i(12, 10)]) -> Rect2i:
	# How much of what is in the way lies above and to the left of each tile, so that any rectangle is counted in one step.
	var w: int = g.w + 1
	var bad := PackedInt32Array()
	bad.resize(w * (g.h + 1))
	var ley := PackedFloat64Array()
	ley.resize(w * (g.h + 1))
	var taken := {}
	for r: Dictionary in g.rooms: _mark(taken, World.room_rect(r).grow(1), 99)
	if Below.here(g): for f: Rect2i in g.below.fields: _mark(taken, f, 99)
	for c: Dictionary in g.courts: _mark(taken, rect(c), 99)
	_mark(taken, Roads.gate_rect(g), 99)
	for o: Dictionary in g.decor + g.wonders: taken[Vector2i(o.x, o.y)] = 99
	for o: Dictionary in Giants.of(g): _mark(taken, Giants.roots(o), 99)
	for p: Vector2i in g.floors: taken[p] = maxi(taken.get(p, 0), 2)
	for p: Vector2i in Slope.edges(g): taken[p] = 99
	for y in g.h: for x in g.w:
		var v: int = taken.get(Vector2i(x, y), 0 if World.reachable(g, x, y) else 1)
		bad[(y + 1) * w + x + 1] = v + bad[y * w + x + 1] + bad[(y + 1) * w + x] - bad[y * w + x]
		ley[(y + 1) * w + x + 1] = g.vein[y * g.w + x] + ley[y * w + x + 1] + ley[(y + 1) * w + x] - ley[y * w + x]
	var mid: Vector2 = Vector2(Roads.root(g)) if g.rooms.is_empty() else g.rooms.reduce(func(m: Vector2, r: Dictionary) -> Vector2: return m + Vector2(World.room_rect(r).get_center()), Vector2.ZERO) / g.rooms.size()
	for size: Vector2i in sizes:
		var best := Rect2i()
		var top := 1e9
		for y in range(1, g.h - size.y - 1): for x in range(1, g.w - size.x - 1):
			var n: int = bad[(y + size.y) * w + x + size.x] - bad[y * w + x + size.x] - bad[(y + size.y) * w + x] + bad[y * w + x]
			if n > size.x * size.y / 10: continue
			var v := mid.distance_to(Vector2(x, y) + Vector2(size) / 2.0) + n * 0.4
			# Good ground is worth a longer walk.
			v -= 45.0 * (ley[(y + size.y) * w + x + size.x] - ley[y * w + x + size.x] - ley[(y + size.y) * w + x] + ley[y * w + x]) / (size.x * size.y)
			if v < top and v < 60 and problem(g, Rect2i(x, y, size.x, size.y)) == "":
				top = v
				best = Rect2i(x, y, size.x, size.y)
		if best.has_area(): return best
	return Rect2i()

static func _mark(on: Dictionary, s: Rect2i, v: int) -> void:
	for y in range(s.position.y, s.end.y): for x in range(s.position.x, s.end.x): on[Vector2i(x, y)] = v

# --- Bringing together what already stands ---

const STAYS := ["great"]  ## nobody carries this one about

## Buildings that belong into this court and stand somewhere else, not in another court of their own.
static func strays(g: Dictionary, c: Dictionary) -> Array:
	return g.rooms.filter(func(r: Dictionary) -> bool:
		if not fits(c, r.type) or r.type in STAYS: return false
		var o := of(g, r)
		return o.is_empty() or o.id != c.id and not fits(o, r.type))

## The next one that could move in, and where to: [building, tile], or [].
static func next_move(g: Dictionary, c: Dictionary) -> Array:
	var gate := Vector2(Vector2i(c.gate))
	var them := strays(g, c)
	them.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return gate.distance_squared_to(Vector2(a.x, a.y)) < gate.distance_squared_to(Vector2(b.x, b.y)))
	for r: Dictionary in them:
		if r.type == "field" and r.growth >= 0.0: continue
		var to := spot(g, r.type, r.mat, r.id, c.id)
		if to.x >= 0 and Works.move_problem(g, r, to.x, to.y) == "": return [r, to]
	return []

## One building at a time is taken down and put up again inside, for every court that calls its own home.
static func hourly(g: Dictionary) -> void:
	if not home(g) or g.enemies or not g.courts.any(func(c: Dictionary) -> bool: return c.get("moving", false)): return
	if g.rooms.any(func(r: Dictionary) -> bool: return not r.done or r.has("up") or r.has("remake")): return
	for c: Dictionary in g.courts:
		if not c.get("moving", false): continue
		var m := next_move(g, c)
		if m and Works.move(g, m[0].id, m[1].x, m[1].y):
			Sim.say(g, "The builders carry the %s over to the %s, beam by beam." % [Data.ROOMS[m[0].type].name.to_lower(), title(c)])
			return
		# A rice field moves when its harvest is in; all others that could come are here.
		if not strays(g, c).any(func(r: Dictionary) -> bool: return r.type == "field" and r.growth >= 0.0): c.moving = false

## A court around buildings of this kind that already stand near each other: the best line for the wall, or an empty one.
static func propose(g: Dictionary, kind: String) -> Rect2i:
	var them: Array = g.rooms.filter(func(r: Dictionary) -> bool: return r.type in KINDS[kind].types and of(g, r).is_empty())
	var best := Rect2i()
	var top := 0.0
	for seed_: Dictionary in them:
		var s := _yard(seed_)
		var left := them.duplicate()
		left.erase(seed_)
		while true:
			var v := _judge(g, kind, s)
			if v > top:
				top = v
				best = s
			if left.is_empty(): break
			var mid := Vector2(s.get_center())
			left.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return mid.distance_to(Vector2(World.room_rect(a).get_center())) < mid.distance_to(Vector2(World.room_rect(b).get_center())))
			s = s.merge(_yard(left.pop_front()))
			if s.size.x > LARGEST or s.size.y > LARGEST: break
	return best

## A building with a step beside it, room for its door, and the wall.
static func _yard(r: Dictionary) -> Rect2i: return World.room_rect(r).grow(1).grow_side(SIDE_BOTTOM, 1)

static func _judge(g: Dictionary, kind: String, s: Rect2i) -> float:
	if problem(g, s): return 0.0
	var within := s.grow(-1)
	var good := 0
	var odd := 0
	for r: Dictionary in g.rooms:
		if not within.encloses(World.room_rect(r)): continue
		if r.type in KINDS[kind].types: good += 1
		else: odd += 1
	return 0.0 if good < 2 or odd >= good else good * 10.0 - odd * 12.0 - s.get_area() * 0.02
