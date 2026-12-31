class_name Goods
## Goods on the way 物流. What is cut, dug and harvested far from a store is set down where it was made, and the one who made it goes on
## working, where there is a way and an ox cart to come for it: one trip of a cart saves seven on foot. It runs by itself: nobody gives an order. A storehouse 货仓 brings the store to the work, and a workshop close to one has its material at hand.
##
## g.goods: {heaps: [{id, x, y, res: {what: how much}, since}], carts: how many, next: number, brought: units fetched so far}

const ROOM := "depot"
const FAR := 12.0  ## steps to the nearest store from which on goods are left lying
const JOIN := 3.0  ## what is set down this close together makes one heap
const YOKE := 40  ## what one carries on a shoulder pole
const CART := 120  ## what an ox cart holds
const CART_COST := {"wood": 30, "rice": 10}
const LOST := 4  ## days after which somebody has brought it in, whatever stood in the way
const MOST := 30.0  ## how far the ways from the stores are followed
const NEEDY := ["forge", "alchemy", "loom"]  ## workshops that wait for material
const AT_HAND := [1.15, 0.9]  ## how fast they work beside a store, and far from any
const BESIDE := 8.0
const AWAY := 24.0
const HOMEWARD := ["eat", "sleep", "rest", "meditate", "cook", "study", "train", "read", "forge", "alchemy"]  ## on the way to these one can carry something
const LARDERS := ["kitchen", "depot"]  ## where one can eat
const ENOUGH := 14.0  ## a storehouse that brings less close than this is not worth its timber
const BY := 5  ## how far beside a way a cart still goes
const REACH := 5.0  ## how far aside one steps for it
const HOT := 26  ## further than this from bed or work to the kitchen, and a meal is a journey

static func fresh(g: Dictionary) -> void:
	if not g.has("goods"): g.goods = {"heaps": [], "carts": 0, "next": 1, "brought": 0}

static func open(g: Dictionary) -> bool: return g.has("goods") and g.goal >= 3 and g.disciples.size() >= 8 and Precinct.home(g)

static func units(res: Dictionary) -> int: return res.values().reduce(func(a: int, b: int) -> int: return a + b, 0)

static func waiting(g: Dictionary) -> int: return g.goods.heaps.reduce(func(n: int, h: Dictionary) -> int: return n + units(h.res), 0) if g.has("goods") else 0

static func lying(g: Dictionary, res: String) -> int:
	return g.goods.heaps.reduce(func(n: int, h: Dictionary) -> int: return n + int(h.res.get(res, 0)), 0) if g.has("goods") else 0

static func find(g: Dictionary, id: int) -> Dictionary:
	for h: Dictionary in g.goods.heaps: if h.id == id: return h
	return {}

static func depots(g: Dictionary) -> Array: return g.rooms.filter(func(r: Dictionary) -> bool: return r.type == ROOM and r.done)

# --- How far it is ---

static var _plain := []  ## [the land, what a step on it costs before anything is built, where nobody can stand]
static var _reach := []  ## [the rooms, what it was made from, twentieths of a step for every tile, the stores, what each step costs]

## Steps from every tile to the nearest store, the way people really walk (World.path): straight through houses, over a wall only when
## there is no gate. A step on a way counts for less, as it takes less time.
static func reach(g: Dictionary) -> PackedInt32Array:
	var at := []
	for r: Dictionary in g.rooms: if r.done and r.type in Haul.STORES: at.append(Roads.door(r))
	var key := [g.get("edit_n", 0), g.rooms.size(), g.floors.size(), g.walls.size(), g.has("drawn"), Roads.of(g).get("trail", {}).size(), at]
	if _reach and is_same(_reach[0], g.rooms) and _reach[1] == key: return _reach[2]
	# Twentieths of a step. A tile nobody can stand on costs 0.
	World.reachable(g, 0, 0)
	var w: int = g.w
	var land := hash(World._reach)
	if _plain.is_empty() or _plain[0] != land:
		var bare := PackedInt32Array()
		bare.resize(World._reach.size())
		var shut := PackedInt32Array()
		for i in bare.size():
			bare[i] = 20 * World._reach[i]
			if World._reach[i] != 1: shut.append(i)
		_plain = [land, bare, shut]
	var cost: PackedInt32Array = _plain[1].duplicate()
	for p: Vector2i in Roads.of(g).get("trail", {}): cost[p.y * w + p.x] = 15
	for p: Vector2i in g.floors: cost[p.y * w + p.x] = int(20.0 / Roads.pace(g, p))
	if g.get("high", PackedByteArray()):
		for p: Vector2i in g.stairs: cost[p.y * w + p.x] = int(20 * Slope.STEP)
		for p: Vector2i in Slope.edges(g): cost[p.y * w + p.x] = int(20 * Slope.CLIMB)
	for p: Vector2i in g.walls: cost[p.y * w + p.x] = 500
	for i: int in _plain[2]: cost[i] = 0
	if _reach and _reach[3] == at and _reach[4] == cost:  # whatever was built does not stand in anybody's way
		_reach[0] = g.rooms
		_reach[1] = key
		return _reach[2]
	var last := int(MOST * 20)
	var far := PackedInt32Array()
	far.resize(cost.size())
	far.fill(last)
	var rows: Array[PackedInt32Array] = []
	rows.resize(last)
	if at.is_empty(): at = [World.center(g) + Vector2i(0, 2)]
	for p: Vector2i in at:
		far[p.y * w + p.x] = 0
		rows[0].append(p.y * w + p.x)
	for c in last:
		for i: int in rows[c]:
			if far[i] != c: continue
			for j: int in [i - 1, i + 1, i - w, i + w]:
				if j < 0 or j >= cost.size() or far[j] <= c or cost[j] == 0: continue
				var n := c + cost[j]
				if n >= far[j]: continue
				far[j] = n
				rows[n].append(j)
	_reach = [g.rooms, key, far, at, cost]
	return far

static func steps(g: Dictionary, p: Vector2i) -> float:
	var all := reach(g)
	var best := int(MOST * 20)
	for q: Vector2i in [p, p + Vector2i.DOWN, p + Vector2i.LEFT, p + Vector2i.RIGHT, p + Vector2i.UP]:
		if q.x >= 0 and q.y >= 0 and q.x < g.w and q.y < g.h: best = mini(best, all[q.y * g.w + q.x])
	return best / 20.0

## Is the material at hand? 1 for whoever needs none.
static func at_hand(g: Dictionary, r: Dictionary) -> float:
	if r.type not in NEEDY or not Precinct.home(g): return 1.0
	return remap(clampf(steps(g, Roads.door(r)), BESIDE, AWAY), BESIDE, AWAY, AT_HAND[0], AT_HAND[1])

## How far somebody would go to eat here. For a warm meal they gladly take a few more steps.
static func table(d: Dictionary, r: Dictionary) -> float: return Brain._near(d, r) + (6.0 if r.type == ROOM else 0.0)

# --- Setting down and fetching ---

## Whoever has their arms full far from a store sets it down and goes on, if a cart can come for it. Without carts, or away from the ways,
## everybody carries their own home: a second person on foot would only walk there and back for nothing.
static func leave(g: Dictionary, d: Dictionary) -> bool:
	if not d.has("load") or d.get("porting", false) or not open(g): return false
	var p := Vector2i(d.pos.round())
	if g.goods.carts < 1 or not by_way(g, p) or steps(g, p) < FAR or waiting(g) > g.goods.carts * CART * 1.5: return false
	var h := {}
	for o: Dictionary in g.goods.heaps: if Vector2(o.x, o.y).distance_to(d.pos) <= JOIN: h = o
	if h.is_empty():
		h = {"id": g.goods.next, "x": p.x, "y": p.y, "res": {}, "since": g.time}
		g.goods.next += 1
		g.goods.heaps.append(h)
	for res: String in d.load: h.res[res] = int(h.res.get(res, 0)) + int(d.load[res])
	Haul.clear(d)
	return true

static func out_with(g: Dictionary) -> int: return g.disciples.filter(func(d: Dictionary) -> bool: return d.get("cart", false)).size()

## An ox walks on a way, or a few steps beside one.
static func by_cart(g: Dictionary, h: Dictionary) -> bool:
	if g.goods.carts <= out_with(g) or units(h.res) <= YOKE: return false
	return by_way(g, Vector2i(h.x, h.y))

static func by_way(g: Dictionary, p: Vector2i) -> bool:
	for y in range(-BY, BY + 1): for x in range(-BY, BY + 1): if g.floors.has(p + Vector2i(x, y)): return true
	return false

## The heap this person would fetch, as something to do, or {}.
static func task(g: Dictionary, d: Dictionary) -> Dictionary:
	if not open(g) or d.has("load"): return {}
	var best := {}
	var top := 0.0
	for h: Dictionary in g.goods.heaps:
		var n := units(h.res)
		var by: int = g.disciples.filter(func(o: Dictionary) -> bool: return o.id != d.id and o.task.get("heap", -1) == h.id).size()
		n -= by * YOKE
		if n <= 0: continue
		var v: float = minf(n, YOKE) + (g.time - h.since) / 20.0 - d.pos.distance_to(Vector2(h.x, h.y)) * 0.6 + (25.0 if h.res.has("rice") else 0.0)
		if best.is_empty() or v > top:
			top = v
			best = h
	# Small heaps wait for whoever comes by. A special trip has to be worth it.
	if best.is_empty() or (units(best.res) < YOKE * 1.5 or not by_cart(g, best)) and g.time - best.since < Data.DAY * 1.5: return {}
	var full := clampf(units(best.res) / float(YOKE), 0.0, 1.0)
	return {"kind": "port", "prio": 1.6 + full, "note": "it lies out there and somebody has to fetch it", "pos": Vector2i(best.x, best.y), "left": 5, "extra": {"heap": best.id}}

static func pick(g: Dictionary, d: Dictionary, id: int) -> void:
	var h := find(g, id)
	if h.is_empty(): return
	var cart: bool = d.task.get("kind", "") == "port" and by_cart(g, h)
	var room := CART if cart else (YOKE if d.task.get("kind", "") == "port" else YOKE / 2)
	for res: String in h.res.keys():
		var n := mini(room, h.res[res])
		if n <= 0: continue
		Haul.take(g, d, res, n)
		h.res[res] -= n
		room -= n
		if h.res[res] <= 0: h.res.erase(res)
	if d.has("load"):
		d.loads = Haul.FULL
		d.porting = true
		if cart: d.cart = true
		g.goods.brought += units(d.load)
	if h.res.is_empty(): g.goods.heaps.erase(h)

## Whoever goes home empty-handed past a heap takes a load along.
static func along(g: Dictionary, d: Dictionary) -> void:
	if g.goods.heaps.is_empty() or d.has("load") or d.task.get("kind", "") not in HOMEWARD or d.task.path.size() < 8 or not open(g): return
	for h: Dictionary in g.goods.heaps:
		if absf(h.x - d.pos.x) + absf(h.y - d.pos.y) > REACH: continue
		if steps(g, Vector2i(d.task.pos)) > steps(g, Vector2i(h.x, h.y)): continue
		pick(g, d, h.id)
		return

## An ox off the way is slower than whoever leads it would like.
static func drag(g: Dictionary, d: Dictionary) -> float:
	return 1.0 if not d.has("cart") or g.floors.has(Vector2i(d.pos.round())) else 0.6

static func most_carts(g: Dictionary) -> int: return depots(g).reduce(func(n: int, r: Dictionary) -> int: return n + 1 + Works.grade(r), 0)

static func cart_problem(g: Dictionary) -> String:
	if depots(g).is_empty(): return "An ox needs a storehouse to stand beside"
	if g.goods.carts >= most_carts(g): return "Every storehouse has its carts"
	return "" if Sim.can_afford(g, CART_COST) else "Costs %s" % Sim.cost_text(CART_COST)

static func buy_cart(g: Dictionary) -> bool:
	if cart_problem(g): return false
	Sim.pay(g, CART_COST)
	g.goods.carts += 1
	return true

# --- Where the hours go ---

## Looks around once an hour: who is walking, and what for. Older days count for less and less.
static func hourly(g: Dictionary) -> void:
	if not g.has("goods") or not Precinct.home(g) or g.enemies: return
	if not g.goods.has("feet"): g.goods.feet = {"all": 0.0}
	var f: Dictionary = g.goods.feet
	for k: String in f: f[k] *= 0.985
	for d: Dictionary in g.disciples:
		var kind: String = d.task.get("kind", "")
		if d.downed or kind == "" or kind == "sleep" and d.task.path.is_empty(): continue
		f.all += 1.0
		if not d.task.path.is_empty(): f[kind] = f.get(kind, 0.0) + 1.0

## {share: how much of their waking hours people walk, -1 before anybody has counted; most: [[what for, share], …]}
static func walking(g: Dictionary) -> Dictionary:
	var f: Dictionary = g.goods.get("feet", {})
	if f.get("all", 0.0) < 40: return {"share": -1.0, "most": []}
	var most := []
	var sum := 0.0
	for k: String in f:
		if k == "all": continue
		sum += f[k]
		most.append([k, f[k] / f.all])
	most.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
	return {"share": sum / f.all, "most": most}

static func daily(g: Dictionary) -> void:
	if not Precinct.home(g) or not g.has("goods"): return
	for h: Dictionary in g.goods.heaps.duplicate():
		if g.time - h.since < LOST * Data.DAY: continue
		for res: String in h.res: g.stock[res] += h.res[res]
		g.goods.heaps.erase(h)

# --- Where a storehouse helps ---

## What a storehouse could bring closer: most of all food for whoever lives and works around it, then workshops, fields and what lies
## about. [[where, how far it is now, closer than this is no use, weight, detour], …]
static func needs(g: Dictionary) -> Array:
	var out := []
	var food: Array = g.rooms.filter(func(r: Dictionary) -> bool: return r.done and r.type in LARDERS).map(func(r: Dictionary) -> Vector2: return Vector2(r.x + 1, r.y + 1))
	for r: Dictionary in g.rooms:
		if not r.done or r.type in LARDERS or r.type in ["treasury", "altar", "stars", "relay"]: continue
		var at := Vector2(r.x + 1, r.y + 1)
		var was := MOST
		for f: Vector2 in food: was = minf(was, f.distance_to(at))
		out.append([at, was, 6.0, Works.seats(r) * 0.25 if r.type in ["dorm", "long"] else 0.4, 1.0])
		if r.type in NEEDY or r.type in ["field", "garden"]: out.append([Vector2(Roads.door(r)), steps(g, Roads.door(r)), BESIDE, 1.0 if r.type in NEEDY else 0.7, 1.2])
	for h: Dictionary in g.goods.heaps: out.append([Vector2(h.x, h.y), steps(g, Vector2i(h.x, h.y)), 4.0, minf(1.0, units(h.res) / 60.0), 1.2])
	return out.filter(func(n: Array) -> bool: return n[1] > n[2])

## A few steps less are no gain for anybody.
static func gain(them: Array, p: Vector2i) -> float:
	var v := 0.0
	for n: Array in them: v += clampf(n[1] - maxf(n[0].distance_to(Vector2(p)) * n[4], n[2]) - 4.0, 0, 20) * n[3]
	return v

static var _best := []  ## [the rooms, what it was made from, where]

## The best ground for one, or (-1, -1) when none would help much.
static func suggest(g: Dictionary) -> Vector2i:
	var key := [g.get("edit_n", 0), g.rooms.size(), g.goods.heaps.size(), int(g.time / Data.DAY), g.has("drawn")]
	if _best and is_same(_best[0], g.rooms) and _best[1] == key: return _best[2]
	var them := needs(g)
	var spots := {}
	for n: Array in them: for y in range(-8, 9, 4): for x in range(-8, 9, 4): spots[(Vector2i(n[0]) + Vector2i(x, y)) / 4 * 4] = true
	var ranked := []
	for p: Vector2i in spots:
		var v := gain(them, p)
		if v > maxf(ENOUGH, g.disciples.size() * 0.25): ranked.append([v, p])
	ranked.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0] or a[0] == b[0] and a[1] < b[1])
	var size := Vector2i(Data.ROOMS[ROOM].w, Data.ROOMS[ROOM].h)
	var out := Vector2i(-1, -1)
	for q: Array in ranked.slice(0, 40):
		for d: Vector2i in [Vector2i.ZERO, Vector2i(2, 0), Vector2i(0, 2), Vector2i(-2, 0), Vector2i(0, -2), Vector2i(2, 2), Vector2i(-2, -2)]:
			var p: Vector2i = q[1] + d
			if out.x < 0 and World.place_problem(g, ROOM, p.x, p.y) == "" and not Precinct.unfit(g, ROOM, Rect2i(p, size)): out = p
		if out.x >= 0: break
	_best = [g.rooms, key, out]
	return out
