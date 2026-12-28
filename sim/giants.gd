class_name Giants
## The great trees 古木: a few in the whole land, each older than any sect. Nobody fells them and nothing is built on their
## roots. Whoever sits under one gets up lighter, and a house in its shade is a better house.

const LIST := {
	"cherry": {"name": "The thousand-year cherry", "han": "千年樱", "text": "It has been in flower since before anyone wrote things down. The petals fall and there are never fewer of them.", "el": "wood"},
	"maple": {"name": "The red maple", "han": "丹枫", "text": "It is red in spring too. An immortal is said to have spilled wine on its roots.", "el": "fire"},
	"ginkgo": {"name": "The golden ginkgo", "han": "金叶银杏", "text": "A founder planted it with their own hands. The sect is gone. The tree is not.", "el": "metal"},
	"pine": {"name": "The welcoming pine", "han": "迎客松", "text": "It holds one arm out over the slope, as if somebody were expected.", "el": "wood"},
	"wisteria": {"name": "The old wisteria", "han": "古藤", "text": "Two stems have been winding round each other for eight hundred years, and neither has won.", "el": "water"},
}
const LAKES := [["Moon-mirror Lake", "映月湖"], ["Sword-washing Lake", "洗剑湖"], ["Lake of Mist and Rain", "烟雨湖"], ["Lotus Heart Lake", "莲心湖"], ["Lake of Fallen Stars", "落星湖"]]
const SHADE := 5  ## how far from the trunk a house still has something of it
const GOOD := 6  ## what that is worth in feng shui

static func of(g: Dictionary) -> Array: return g.get("giants", [])

## The tree whose roots are here: its own tile and the eight around it.
static func at(g: Dictionary, p: Vector2i) -> Dictionary:
	for t: Dictionary in of(g): if absi(t.x - p.x) <= 1 and absi(t.y - p.y) <= 1: return t
	return {}

static func roots(t: Dictionary) -> Rect2i: return Rect2i(t.x - 1, t.y - 1, 3, 3)

static func in_way(g: Dictionary, rect: Rect2i) -> String:
	for t: Dictionary in of(g): if rect.intersects(roots(t)): return "%s stands here" % LIST[t.k].name
	return ""

static func why(g: Dictionary, r: Dictionary) -> Array:
	var rect := World.room_rect(r).grow(SHADE)
	for t: Dictionary in of(g): if rect.has_point(Vector2i(t.x, t.y)): return [["In the shade of a great tree", GOOD]]
	return []

# --- where they stand ---

## Once for every land: when it is made, or the first time a land from before 1.6.3 is opened.
static func fresh(g: Dictionary) -> void:
	if g.has("giants"): return
	g.giants = []
	if g.away: return  # home is not under our feet; see War.restore
	var c := RandomNumberGenerator.new()
	c.seed = hash([int(g.seed), "giants"])
	var mid := Vector2(World.center(g))
	var full := _soil(g, c, mid)
	var bright := ["cherry", "maple"]
	if c.randf() < 0.5: bright.reverse()
	# One behind the first halls, where the eye falls on it before anything else.
	_plant(g, c, bright[0], full, func(p: Vector2) -> float:
		var v := p - mid
		return -99.0 if v.length() < 10 or v.length() > 22 else -absf(angle_difference(v.angle(), -PI * 0.75)) * 6 - absf(v.length() - 12))
	# One by the water: on the island, if there is a lake with one.
	if g.get("lake", {}):
		var isle := Vector2(g.lake.x, g.lake.y)
		_plant(g, c, bright[1], full, func(p: Vector2) -> float: return -p.distance_to(isle) if p.distance_to(isle) < 3 else -99.0)
	else: _plant(g, c, bright[1], full, func(p: Vector2) -> float: return -absf(p.distance_to(mid) - 20) - absf(_to(g, p, World.WATER, 6) - 3) * 3 if p.distance_to(mid) > 12 else -99.0)
	_plant(g, c, "pine", full, func(p: Vector2) -> float: return -absf(p.distance_to(mid) - 24) * 0.5 - _to(g, p, World.ROCK, 6) * 3 if p.distance_to(mid) > 14 else -99.0)
	_plant(g, c, "wisteria" if c.randf() < 0.5 else "ginkgo", full, func(p: Vector2) -> float: return -absf(p.distance_to(mid) - 28) * 0.5)
	if not Wide.on(g): return
	for land: Array in [["forest", "maple"], ["forest", "ginkgo"], ["lake", "wisteria"], ["lake", "cherry"], ["terrace", "pine"], ["hills", "ginkgo"], ["hills", "cherry"]]:
		_plant(g, c, land[1], full, func(p: Vector2) -> float: return -absf(p.distance_to(mid) - 58) * 0.2 if Wide.land(g, p) == land[0] else -99.0, 24)

## One tree for the ground of somebody else: a mountain, or a wild place. It stands where nothing else does.
static func lend(land: Dictionary, luck: int) -> void:
	land.giants = []
	var c := RandomNumberGenerator.new()
	c.seed = hash([luck, "giant"])
	var full := _full(land)
	var tries := []
	for i in 260:
		var p := Vector2i(c.randi_range(5, land.w - 6), c.randi_range(5, land.h - 6))
		if _fits(land, p, full): tries.append(p)
	if tries.is_empty(): return
	var mid := Vector2(land.w, land.h) / 2.0
	tries.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return Vector2(a).distance_to(mid) < Vector2(b).distance_to(mid))
	_root(land, ["cherry", "maple", "ginkgo", "pine", "wisteria"][c.randi() % 5], tries[mini(2, tries.size() - 1)])

static func _full(g: Dictionary) -> Dictionary:
	var out := {}
	for r: Dictionary in g.rooms: _mark(out, World.room_rect(r).grow(1))
	for c: Dictionary in g.get("courts", []): _mark(out, Rect2i(c.x, c.y, c.w, c.h))
	for p: Vector2i in g.floors.keys() + g.walls.keys() + Array(g.get("stairs", {}).keys()): out[p] = true
	for k: String in ["decor", "flags", "wonders"]: if g.get(k) is Array: for o: Dictionary in g[k]: out[Vector2i(o.x, o.y)] = true
	for o: Dictionary in g.get("aegis", {}).get("pillars", []): out[Vector2i(o.x, o.y)] = true
	if g.has("post"): _mark(out, Rect2i(g.post, Vector2i.ONE).grow(1))
	if g.has("ways"): _mark(out, Roads.gate_rect(g))
	for o: Dictionary in Wide.peaks(g): _mark(out, Rect2i(o.x - 3, o.y - 3, 7, 7))
	return out

static func _mark(out: Dictionary, r: Rect2i) -> void:
	for y in range(r.position.y, r.end.y): for x in range(r.position.x, r.end.x): out[Vector2i(x, y)] = true

static func _fits(g: Dictionary, p: Vector2i, full: Dictionary) -> bool:
	var high: PackedByteArray = g.get("high", PackedByteArray())
	for y in range(p.y - 1, p.y + 2): for x in range(p.x - 1, p.x + 2):
		if World.at(g, x, y) != World.GRASS or full.has(Vector2i(x, y)): return false
		if high and high[y * g.w + x] != high[p.y * g.w + p.x]: return false
	return true

static func _to(g: Dictionary, p: Vector2, kind: int, far: int) -> int:
	for d in range(1, far):
		for v: Vector2i in [Vector2i(d, 0), Vector2i(-d, 0), Vector2i(0, d), Vector2i(0, -d), Vector2i(d, d), Vector2i(-d, -d)]:
			if World.at(g, int(p.x) + v.x, int(p.y) + v.y) == kind: return d
	return far

## Every place where one could stand: all of them near the first halls and on the island, further out a sample.
static func _soil(g: Dictionary, c: RandomNumberGenerator, mid: Vector2) -> Array:
	var full := _full(g)
	var out := []
	var isle := Vector2(g.lake.x, g.lake.y) if g.get("lake", {}) else Vector2(-99, -99)
	for y in range(4, g.h - 4): for x in range(4, g.w - 4):
		var p := Vector2i(x, y)
		if c.randf() > 0.14 and mid.distance_squared_to(p) > 500 and isle.distance_squared_to(p) > 9: continue
		if absi(x - int(mid.x)) <= 3 and y > mid.y: continue  # the way up from the gate stays open
		if _fits(g, p, full) and World.reachable(g, x + 1, y + 1): out.append(p)
	return out

static func _plant(g: Dictionary, c: RandomNumberGenerator, k: String, soil: Array, worth: Callable, apart := 11) -> void:
	var best := -90.0
	var where := Vector2i(-1, -1)
	for p: Vector2i in soil:
		var v: float = worth.call(Vector2(p))
		if v <= -90 or v + 3 <= best: continue
		v += c.randf() * 3
		if v <= best or of(g).any(func(t: Dictionary) -> bool: return Vector2(t.x - p.x, t.y - p.y).length() < apart): continue
		best = v
		where = p
	if where.x >= 0: _root(g, k, where)

static func _root(g: Dictionary, k: String, p: Vector2i) -> void:
	g.giants.append({"k": k, "x": p.x, "y": p.y})
	g.nodes = g.nodes.filter(func(n: Dictionary) -> bool: return absi(n.x - p.x) > 1 or absi(n.y - p.y) > 1)
	g.edit_n = g.get("edit_n", 0) + 1
