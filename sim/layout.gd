class_name Layout
## A sect that is laid out 宗门布局图. The master chooses one of a few plans, and it lies on the ground as faint outlines: a gate, a
## way, a square, the great hall at the end of it, and wings that answer each other. Buildings put up on their outline, ways that are
## paved and walls that close a court make order, and order is worth something. A sect without a plan loses nothing.
##
## g.layout: {} or {kind, x, y (the middle of the great hall's front), since, moving}; g.grounds: what order is worth now; g.admired: the best step ever reached

## A pair is [y, how far from the middle line, left, right]. A mid stands on the middle line: [type, y].
## edge: [[y, how wide], …] where the outer wall is not a plain rectangle; inner: walls inside it; lanes: paths besides those in front of
## every row; pond: ground that is never paved; basins, trees, lamps, lions: ornaments. All of these are given for the right side
## as [x0, y0, x1, y1] or [x, y], and the left side answers them.
const PLANS := {
	"axis": {"name": "One long way", "han": "中轴九进", "text": "From the gate straight up to the great hall, court after court. The oldest plan there is, and nobody has ever walked up it slouching.",
		"mid": [["great", -4], ["ancestral", -9]],
		"pairs": [[-4, 5, "teach", "guest"], [-8, 5, "library", "law"], [-4, 11, "treasury", "cell"],
			[7, 3, "library", "alchemy"], [7, 8, "garden", "forge"], [11, 3, "hall", "hall"], [11, 8, "infirmary", "loom"],
			[15, 3, "long", "long"], [15, 10, "yard", "yard"], [19, 3, "dorm", "dorm"], [19, 7, "dorm", "dorm"], [19, 11, "kitchen", "kitchen"],
			[23, 3, "market", "market"], [23, 8, "outer", "den"],
			[-4, 18, "field", "field"], [0, 18, "field", "field"], [4, 18, "field", "field"], [8, 18, "field", "field"], [12, 18, "garden", "garden"]],
		"gate": 27, "half": 15, "top": -11, "doors": [5, 13],
		"square": [-7, 1, 7, 5], "lamps": [[4, 2], [4, 4]], "lions": [[2, 28], [3, 0]]},
	"courts": {"name": "Three courts side by side", "han": "三院并立", "text": "Work on one side, study on the other, and the great hall between them where it can hear both.",
		"mid": [["great", -4], ["ancestral", -8]],
		"pairs": [[-4, 5, "hall", "hall"], [-8, 5, "library", "law"], [-8, 11, "teach", "alchemy"], [-4, 11, "library", "forge"], [-4, 15, "loom", "infirmary"],
			[0, 11, "garden", "garden"], [0, 15, "hall", "hall"], [7, 3, "long", "long"], [7, 10, "kitchen", "kitchen"], [7, 14, "yard", "yard"], [11, 3, "dorm", "dorm"], [11, 7, "dorm", "dorm"],
			[11, 11, "outer", "den"], [15, 3, "market", "guest"], [15, 9, "infirmary", "infirmary"],
			[-8, 21, "field", "field"], [-4, 21, "field", "field"], [0, 21, "field", "field"], [4, 21, "field", "field"], [8, 21, "field", "field"]],
		"gate": 19, "half": 19, "top": -10, "doors": [5],
		"square": [-9, 1, 9, 5], "lamps": [[5, 2], [5, 4]], "lions": [[2, 20], [3, 0]]},
	"close": {"name": "The walled garden", "han": "深院小筑", "text": "Everything within a few steps of everything else. For narrow valleys, and for people who like to hear dinner being cooked.",
		"mid": [["great", -4]],
		"pairs": [[-4, 4, "library", "alchemy"], [-4, 8, "teach", "forge"], [0, 8, "hall", "hall"], [5, 3, "long", "long"], [5, 9, "infirmary", "kitchen"],
			[9, 3, "dorm", "dorm"], [9, 7, "garden", "yard"], [13, 3, "market", "law"], [13, 7, "ancestral", "den"],
			[-4, 14, "field", "field"], [0, 14, "field", "field"], [4, 14, "field", "field"], [8, 14, "field", "field"]],
		"gate": 17, "half": 12, "top": -6, "doors": [3],
		"square": [-6, 1, 6, 3], "lamps": [[4, 2]], "lions": [[2, 18], [3, 0]]},
	"ring": {"name": "The ring of eight signs", "han": "八卦环山", "text": "A wall with eight sides, and the halls standing round the great hall like people round a fire. No corner for a wind, or a secret, to sit in.",
		"mid": [["great", -4], ["ancestral", -12]],
		"pairs": [[-11, 4, "library", "library"], [-8, 9, "hall", "hall"], [-3, 12, "teach", "alchemy"], [2, 12, "law", "forge"], [7, 9, "guest", "market"], [-4, 5, "treasury", "cell"], [4, 4, "infirmary", "loom"],
			[10, 4, "yard", "yard"], [14, 3, "long", "long"], [14, 10, "kitchen", "kitchen"], [18, 3, "dorm", "dorm"], [18, 7, "dorm", "dorm"], [18, 11, "outer", "den"],
			[-4, 20, "field", "field"], [0, 20, "field", "field"], [4, 20, "field", "field"], [8, 20, "field", "field"], [12, 20, "field", "field"]],
		"gate": 26, "half": 17, "top": -14, "doors": [1, 11], "edge": [[-14, 8], [-6, 17], [20, 17], [26, 10]],
		"square": [-7, 1, 7, 6], "lanes": [[8, -5, 8, 13], [0, -5, 11, -5], [9, 1, 16, 1]], "lamps": [[4, 2], [3, 8]], "lions": [[2, 27], [3, 0]]},
	"steps": {"name": "Terraces up the slope", "han": "依山叠院", "text": "Four terraces, each narrower than the one below it. New people start at the bottom, and can see from there how far it is.",
		"mid": [["great", -4], ["ancestral", -9]],
		"pairs": [[-4, 4, "law", "library"], [-8, 4, "treasury", "cell"], [7, 3, "hall", "hall"], [7, 7, "library", "alchemy"], [11, 3, "teach", "guest"], [11, 8, "infirmary", "infirmary"],
			[16, 3, "long", "long"], [16, 10, "yard", "yard"], [20, 3, "dorm", "dorm"], [20, 7, "dorm", "dorm"], [20, 11, "forge", "alchemy"],
			[25, 3, "market", "market"], [25, 8, "outer", "den"], [25, 13, "kitchen", "loom"],
			[-1, 16, "field", "field"], [3, 16, "field", "field"], [7, 16, "field", "field"], [11, 16, "garden", "garden"], [16, 20, "field", "field"], [20, 20, "field", "field"]],
		"gate": 30, "half": 17, "top": -11, "doors": [10, 22], "edge": [[-11, 9], [5, 9], [6, 13], [14, 13], [15, 17], [30, 17]],
		"inner": [[2, 6, 8, 6], [2, 15, 12, 15], [2, 24, 16, 24]],
		"square": [-6, 1, 6, 4], "lamps": [[4, 2], [2, 5], [2, 14], [2, 23]], "lions": [[2, 31], [3, 0]]},
	"lake": {"name": "Halls round the water", "han": "曲水环园", "text": "The way to the great hall runs between two lotus ponds, and the halls look at each other across them. Quarrels sound foolish over water.",
		"mid": [["great", -4], ["ancestral", -9]],
		"pairs": [[-4, 5, "guest", "guest"], [-8, 5, "library", "teach"], [-4, 11, "hall", "hall"], [-8, 11, "treasury", "cell"], [1, 12, "library", "law"], [5, 12, "alchemy", "forge"], [9, 12, "infirmary", "loom"],
			[8, 7, "garden", "garden"], [15, 3, "long", "long"], [15, 10, "yard", "market"], [19, 3, "dorm", "dorm"], [19, 7, "dorm", "dorm"], [19, 11, "outer", "den"], [23, 3, "kitchen", "kitchen"],
			[-4, 20, "field", "field"], [0, 20, "field", "field"], [4, 20, "field", "field"], [8, 20, "field", "field"], [12, 20, "field", "field"]],
		"gate": 27, "half": 17, "top": -11, "doors": [4, 14], "edge": [[-11, 13], [-7, 17], [22, 17], [27, 12]],
		"square": [-8, 1, 8, 5], "lanes": [[11, 1, 11, 14], [2, 14, 11, 14], [2, 6, 11, 6]], "pond": [3, 7, 10, 13],
		"lamps": [[4, 2], [2, 6], [2, 14]], "lions": [[2, 28], [3, 0]], "basins": [[3, 8], [5, 9], [3, 10], [5, 11], [3, 12]], "trees": [[10, 13], [10, 7]]},
	"fort": {"name": "The mountain fortress", "han": "四象雄关", "text": "A wall inside a wall, and a tower at every corner. It says who may come in, and it says it before anyone has knocked.",
		"mid": [["great", -4], ["ancestral", -11]],
		"pairs": [[-4, 5, "treasury", "cell"], [-1, 5, "treasury", "treasury"], [-11, 14, "tower", "tower"], [9, 14, "tower", "tower"], [22, 14, "tower", "tower"], [22, 3, "tower", "tower"],
			[-11, 4, "library", "law"], [-7, 10, "library", "teach"], [-3, 10, "hall", "hall"], [1, 10, "forge", "alchemy"], [8, 3, "yard", "yard"], [8, 8, "outer", "guest"],
			[12, 3, "long", "long"], [12, 10, "dorm", "dorm"], [16, 3, "dorm", "dorm"], [16, 7, "dorm", "dorm"], [16, 11, "market", "den"], [20, 6, "kitchen", "infirmary"], [20, 10, "kitchen", "loom"],
			[-4, 19, "field", "field"], [0, 19, "field", "field"], [4, 19, "field", "field"], [8, 19, "field", "field"], [12, 19, "field", "field"]],
		"gate": 25, "half": 17, "top": -13, "doors": [6], "inner": [[0, -7, 8, -7], [8, -6, 8, 5], [2, 6, 8, 6]],
		"square": [-6, 1, 6, 4], "lamps": [[4, 2], [2, 7]], "lions": [[2, 26], [3, 0]]},
	"wings": {"name": "The phoenix spreads its wings", "han": "丹凤展翅", "text": "The great hall is the heart, the halls rise to either side of it like feathers, and the way down to the gate is the tail.",
		"mid": [["great", -4], ["ancestral", -10]],
		"pairs": [[-4, 4, "library", "alchemy"], [-7, 8, "hall", "hall"], [-10, 12, "library", "law"], [-13, 16, "teach", "guest"], [0, 8, "forge", "forge"], [-3, 12, "hall", "hall"], [-6, 16, "loom", "infirmary"], [1, 12, "garden", "garden"], [-8, 4, "treasury", "cell"],
			[7, 3, "long", "long"], [11, 3, "dorm", "dorm"], [11, 7, "dorm", "dorm"], [15, 3, "yard", "yard"], [15, 8, "kitchen", "kitchen"], [19, 3, "market", "outer"],
			[8, 17, "field", "field"], [12, 16, "field", "field"], [16, 15, "field", "field"], [20, 14, "field", "field"]],
		"gate": 24, "half": 21, "top": -15, "doors": [-8], "edge": [[-15, 21], [-4, 21], [10, 13], [24, 9]],
		"square": [-7, 1, 7, 5], "lanes": [[7, -4, 7, 6], [7, -4, 11, -4], [11, -7, 11, 3], [11, -7, 15, -7], [15, -10, 15, 0], [15, -10, 20, -10]],
		"lamps": [[4, 2], [2, 6], [2, 18]], "lions": [[2, 25], [3, 0]], "trees": [[17, -2], [6, -10]]},
	"nine": {"name": "Nine courts", "han": "九宫连院", "text": "Three times three courts, each with a wall and a door of its own, and the great hall in the one all the others lean on. Get lost once, and you know everybody.",
		"mid": [["great", -4], ["ancestral", -13]],
		"pairs": [[-14, 9, "library", "library"], [-14, 13, "library", "law"], [-10, 9, "teach", "guest"], [-10, 14, "treasury", "cell"], [-4, 9, "hall", "hall"], [-4, 13, "hall", "hall"], [0, 9, "alchemy", "forge"], [0, 13, "garden", "garden"], [5, 9, "infirmary", "loom"], [5, 13, "kitchen", "kitchen"],
			[11, 3, "yard", "yard"], [15, 3, "market", "guest"], [11, 9, "long", "long"], [11, 16, "dorm", "dorm"], [15, 9, "dorm", "dorm"], [15, 13, "dorm", "dorm"], [19, 9, "outer", "den"],
			[-4, 22, "field", "field"], [0, 22, "field", "field"], [4, 22, "field", "field"], [8, 22, "field", "field"], [12, 22, "field", "field"]],
		"gate": 23, "half": 19, "top": -15, "doors": [4, 18],
		"inner": [[0, -6, 3, -6], [6, -6, 18, -6], [2, 10, 18, 10], [7, -14, 7, -12], [7, -10, 7, 2], [7, 5, 7, 13], [7, 15, 7, 17], [7, 19, 7, 22]],
		"square": [-6, 1, 6, 5], "lanes": [[7, 3, 18, 4], [2, -11, 18, -11], [4, -10, 5, 0]], "lamps": [[4, 2], [2, 9], [2, 11]], "lions": [[2, 24], [3, 0]]},
}

## What order is worth, step by step. The first step costs nothing and gives nothing.
const STEPS := [[0, "Grown as it came", "随地而建"], [25, "Laid out", "初具规模"], [50, "In good order", "井然有序"], [72, "A great sect's grounds", "大派气象"], [90, "Seen from the clouds", "云上可观"]]
const LUCK := [0, 2, 4, 7, 10]  ## feng shui for whatever stands in the plan
const JOY := [0, 1, 2, 3, 5]
const DRAW := [0.0, 0.2, 0.4, 0.7, 1.0]  ## more people at the gate
const NAME := [0, 2, 4, 6, 10]  ## fame, once for each step
const FIELD := ["field", "garden"]
const OWN_WAY := 9.0
const NEAR := 0.012  ## what a step away from where we live takes off the worth of a place for the whole plan
const CLOSE := 6.0  ## so many steps make no difference: good ground is worth them

## The master's own design: no outlines at all. What was built is looked at as it stands.
const OWN := {"name": "Our own design", "han": "自成一格", "text": "Build wherever you please. No lines on the ground, and order is seen in what you make of it: halls in line, wings that match, paved doorsteps, walls and lamps."}

static func info(kind: String) -> Dictionary: return OWN if kind == "own" else PLANS[kind]

## Is there a plan with outlines to follow?
static func drawn(g: Dictionary) -> bool: return on(g) and g.layout.kind != "own"

static func open(g: Dictionary) -> bool: return g.goal > 0 and not War.on(g) and not Roam.here(g)

static func on(g: Dictionary) -> bool: return not g.get("layout", {}).is_empty()

static func mid(g: Dictionary) -> Vector2i: return Vector2i(g.layout.x, g.layout.y)

static func choose(g: Dictionary, kind: String) -> void:
	var at: Vector2i = World.center(g) if kind == "own" else seat(g, kind)[0]
	g.layout = {"kind": kind, "x": at.x, "y": at.y, "since": g.time, "moving": false}
	reckon(g)
	Sim.say(g, "The plan of the sect is drawn 宗门布局图: %s." % info(kind).name.to_lower(), "good")

static func give_up(g: Dictionary) -> void:
	g.layout = {}
	g.grounds = {}

static func _size(type: String) -> Vector2i: return Vector2i(Data.ROOMS[type].w, Data.ROOMS[type].h)

static func rect(s: Dictionary) -> Rect2i: return Rect2i(Vector2i(s.x, s.y), _size(s.type))

## The building that fills an outline. Anything of the same size will do: a plan is a plan and not a law.
static func filled(g: Dictionary, s: Dictionary) -> Dictionary:
	for r: Dictionary in g.rooms: if r.x == s.x and r.y == s.y and _size(r.type) == _size(s.type): return r
	return {}

## The middle of what stands already, or `or_` while next to nothing does. A sect grows outward from its beds: nobody walks forty steps
## from bed to work gladly.
static func heart(g: Dictionary, or_: Vector2i) -> Vector2i:
	if g.rooms.size() < 3: return or_
	var all := Vector2.ZERO
	for r: Dictionary in g.rooms: all += Vector2(World.room_rect(r).get_center())
	return Vector2i((all / g.rooms.size()).round())

## Outlines nobody has built on, and which nothing stands in the way of.
static func empty(g: Dictionary, but := -1) -> Array:
	return outlines(g, g.layout.kind, mid(g)).filter(func(s: Dictionary) -> bool: return World.place_problem(g, s.type, s.x, s.y, but) == "") if drawn(g) else []

## Where the plan would have this building: near what stands already. Its own outline is worth a walk of OWN_WAY steps more than one as
## large that was meant for something else.
static func spot(g: Dictionary, type: String, but := -1) -> Vector2i:
	var c := heart(g, mid(g))
	var best := Vector2i(-1, -1)
	var top := INF
	for s: Dictionary in empty(g, but):
		if s.type != type and (_size(s.type) != _size(type) or s.type in FIELD or type in FIELD): continue
		var far := Vector2(s.x - c.x, s.y - c.y).length() + (0.0 if s.type == type else OWN_WAY)
		if far < top:
			top = far
			best = Vector2i(s.x, s.y)
	return best

## The outline a building carried by hand should fall into, if one is near.
static func snap(g: Dictionary, type: String, at: Vector2i) -> Vector2i:
	for s: Dictionary in empty(g):
		if _size(s.type) == _size(type) and maxi(absi(s.x - at.x), absi(s.y - at.y)) <= 1: return Vector2i(s.x, s.y)
	return at

# --- ways, walls, lamps ---

## Every rectangle the plan keeps for a building, whether the ground is good or not.
static func _kept(kind: String, at: Vector2i) -> Array:
	var out := []
	for m: Array in PLANS[kind].mid: out.append(Rect2i(Vector2i(at.x - Data.ROOMS[m[0]].w / 2, at.y + m[1]), _size(m[0])))
	for q: Array in PLANS[kind].pairs:
		out.append(Rect2i(Vector2i(at.x - q[1] - Data.ROOMS[q[2]].w + 1, at.y + q[0]), _size(q[2])))
		out.append(Rect2i(Vector2i(at.x + q[1], at.y + q[0]), _size(q[3])))
	return out

static func _clear(g: Dictionary, p: Vector2i) -> bool:
	return World.reachable(g, p.x, p.y) and not World.room_at(g, p) and World.wonder_at(g, p).is_empty() and g.post != p

## How far the wall stands from the middle line at this height; -1 beyond the gate or the back wall.
static func reach(p: Dictionary, y: int) -> int:
	if y < p.top or y > p.gate: return -1
	var e: Array = p.get("edge", [])
	for i: int in range(1, e.size()):
		if y <= e[i][0]: return roundi(remap(y, e[i - 1][0], e[i][0], e[i - 1][1], e[i][1]))
	return p.half

static func _within(q: Array, x: int, y: int) -> bool: return absi(x) >= q[0] and absi(x) <= q[2] and y >= q[1] and y <= q[3]

## Every tile the walls of a plan would stand on, seen from its middle. The gate and the doors are left open.
static func walls(kind: String) -> Array[Vector2i]:
	var p: Dictionary = PLANS[kind]
	var out: Array[Vector2i] = []
	for y in range(p.top, p.gate + 1):
		var wide := reach(p, y)
		# A tile belongs to the wall when anything around it lies outside, so nobody slips through a corner.
		var hem := mini(wide, mini(reach(p, y - 1), reach(p, y + 1)) + 1)
		for x in range(-wide, wide + 1):
			var outer := absi(x) >= hem or absi(x) == wide
			if outer and (y == p.gate and absi(x) <= 2 or absi(x) == wide and (y in p.doors or y - 1 in p.doors)): continue
			if outer or p.get("inner", []).any(func(q: Array) -> bool: return _within(q, x, y)): out.append(Vector2i(x, y))
	return out

## {tile: floor}, seen from the middle: the long way from the gate, the square before the great hall, a lane along the front of every
## row, and the paths of the plan itself.
static func paths(kind: String) -> Dictionary:
	var p: Dictionary = PLANS[kind]
	var out := {}
	var shut := {}
	for t: Vector2i in walls(kind): shut[t] = true
	for r: Rect2i in _kept(kind, Vector2i.ZERO): for y in range(r.position.y, r.end.y): for x in range(r.position.x, r.end.x): shut[Vector2i(x, y)] = true
	var lay_ := func(x: int, y: int, floor_: String) -> void:
		var t := Vector2i(x, y)
		if not out.has(t) and not shut.has(t): out[t] = floor_
	for y in range(0, p.gate + 3): for x in [-1, 0, 1]: lay_.call(x, y, "jade" if y < 1 else "slate")
	for y in range(p.square[1], p.square[3] + 1): for x in range(p.square[0], p.square[2] + 1): lay_.call(x, y, "sand")
	for q: Array in p.get("lanes", []): for y in range(q[1], q[3] + 1): for x in range(q[0], q[2] + 1): for side: int in [-1, 1]: lay_.call(x * side, y, "slate")
	var rows := {}
	for q: Array in p.pairs: if q[2] not in FIELD: rows[q[0] + _size(q[2]).y] = true
	for y: int in rows:
		if y <= p.square[3]: continue
		for x in range(-reach(p, y) + 1, reach(p, y)): if not (p.has("pond") and _within(p.pond, x, y)): lay_.call(x, y, "slate")
	return out

static func ways(g: Dictionary) -> Dictionary:
	var out := {}
	var plan := paths(g.layout.kind)
	for t: Vector2i in plan: if _clear(g, mid(g) + t) and Sim.decor_at(g, mid(g) + t).is_empty(): out[mid(g) + t] = plan[t]
	return out

static func wall(g: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for t: Vector2i in walls(g.layout.kind): if _clear(g, mid(g) + t) and Sim.decor_at(g, mid(g) + t).is_empty(): out.append(mid(g) + t)
	return out

## Ornaments beside the way: [kind, tile].
static func dress(g: Dictionary) -> Array:
	var p: Dictionary = PLANS[g.layout.kind]
	var out := []
	for k: Array in [["brazier", "lamps"], ["lion", "lions"], ["basin", "basins"], ["blossom", "trees"]]:
		for v: Array in p.get(k[1], []):
			for side: int in [-1, 1]:
				var t := mid(g) + Vector2i(v[0] * side, v[1])
				if _clear(g, t): out.append([k[0], t])
	return out

## What is still missing of one part, as tiles: "ways", "wall", "dress".
static func missing(g: Dictionary, part: String) -> Array:
	if not drawn(g): return []
	match part:
		"ways":
			var w := ways(g)
			return w.keys().filter(func(t: Vector2i) -> bool: return not g.floors.has(t) and Sim._paintable(g, w[t], t))
		"wall": return wall(g).filter(func(t: Vector2i) -> bool: return not g.walls.has(t) and Sim._paintable(g, "wall", t))
	return dress(g).filter(func(k: Array) -> bool: return Sim._paintable(g, k[0], k[1]))

## What a part would cost from here on.
static func cost(g: Dictionary, part: String) -> Dictionary:
	var by := _by_tool(g, part)
	var out := {}
	for tool: String in by:
		var c := Sim.plan_cost(tool, by[tool].size())
		for res: String in c: out[res] = out.get(res, 0) + c[res]
	return out

static func _by_tool(g: Dictionary, part: String) -> Dictionary:
	var by := {}
	if not drawn(g): return by
	var w := ways(g) if part == "ways" else {}
	for t: Variant in missing(g, part):
		var tool: String = "wall" if part == "wall" else (w[t] if part == "ways" else t[0])
		var tiles: Array[Vector2i] = by.get(tool, [] as Array[Vector2i])
		tiles.append(t if t is Vector2i else t[1])
		by[tool] = tiles
	return by

## Lays as much of a part as the stores allow, nearest to the great hall first. Returns how many tiles.
static func lay(g: Dictionary, part: String) -> int:
	var done := 0
	var by := _by_tool(g, part)
	for tool: String in by:
		var tiles: Array[Vector2i] = by[tool]
		tiles.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.distance_squared_to(mid(g)) < b.distance_squared_to(mid(g)))
		var n := tiles.size()
		while n > 0 and not Sim.can_afford(g, Sim.plan_cost(tool, n)): n = n - 1 if n < 24 else n * 9 / 10
		if n > 0 and Sim.paint(g, tool, tiles.slice(0, n)): done += n
	if done: reckon(g)
	return done

# --- order ---

## {total, step, why: [[text, points, of]]}. Kept in g.grounds and reckoned again every hour, and when something is laid.
static func reckon(g: Dictionary) -> Dictionary:
	if not on(g):
		g.grounds = {}
		return g.grounds
	if not drawn(g): return _own(g)
	var outs := outlines(g, g.layout.kind, mid(g))
	var stands := {}
	var pairs := {}
	var filled_n := 0
	var hall := false
	var need := 0
	for s: Dictionary in outs:
		var r := filled(g, s)
		if s.pair >= 0 and s.type not in FIELD: need += 1
		if r.is_empty() or not r.done: continue
		stands[r.id] = true
		if s.type == "great": hall = r.type == "great"
		if s.pair >= 0 and s.type not in FIELD:
			pairs[s.pair] = pairs.get(s.pair, 0) + 1
			filled_n += 1
	var even: int = pairs.values().count(2)
	var goal := maxi(1, need / 2)
	var share := func(all: Array, has: Callable) -> float: return all.filter(has).size() / float(maxi(1, all.size()))
	var why := [
		["The great hall at the end of the way", 15 if hall else 0, 15],
		["Buildings where the plan has them", mini(25, roundi(25.0 * filled_n / maxi(1, need) * 1.25)), 25],
		["Wings that answer each other", mini(20, roundi(20.0 * even / goal * 1.25)), 20],
		["Paved ways", roundi(20 * share.call(ways(g).keys(), func(t: Vector2i) -> bool: return g.floors.has(t))), 20],
		["A closed court", roundi(12 * share.call(wall(g), func(t: Vector2i) -> bool: return g.walls.has(t))), 12],
		["Lamps and lions beside the way", roundi(8 * share.call(dress(g), func(k: Array) -> bool: return not Sim.decor_at(g, k[1]).is_empty())), 8]]
	return _weigh(g, why, stands)

## The master's own hand: every building is judged by its neighbours and not by a drawing.
static func _own(g: Dictionary) -> Dictionary:
	var done: Array = g.rooms.filter(func(r: Dictionary) -> bool: return r.done)
	var houses := done.filter(func(r: Dictionary) -> bool: return r.type not in FIELD)
	var hall := Court.hall(g)
	var axis: float = World.room_rect(hall).position.x * 2 + World.room_rect(hall).size.x if hall else 0.0
	var stands := {}
	var even := 0
	var reached := 0
	for r: Dictionary in done:
		var a := World.room_rect(r)
		if done.any(func(o: Dictionary) -> bool: return o.id != r.id and _in_line(a, World.room_rect(o))): stands[r.id] = true
		if r.type in FIELD: continue
		if hall and (r.id == hall.id or a.position.x * 2 + a.size.x == axis or done.any(func(o: Dictionary) -> bool: return _mirrors(a, World.room_rect(o), axis))): even += 1
		var step_ := a.grow(1)
		var paved := false
		for x in range(step_.position.x, step_.end.x): if g.floors.has(Vector2i(x, a.end.y)): paved = true
		for y in range(step_.position.y, step_.end.y): if g.floors.has(Vector2i(a.end.x, y)): paved = true
		if paved: reached += 1
	# Three huts in a row are not a great sect yet.
	var of := float(maxi(10, houses.size()))
	var lined: int = houses.filter(func(r: Dictionary) -> bool: return stands.has(r.id)).size()
	return _weigh(g, [
		["A great hall to look up to", 15 if hall and hall.done else 0, 15],
		["Halls in line with their neighbours", mini(25, roundi(25 * lined / of * 1.25)), 25],
		["Wings that answer each other", mini(20, roundi(20 * even / of * 1.6)), 20],
		["Paved doorsteps", mini(20, roundi(20 * reached / of * 1.1)), 20],
		["Walls round the grounds", mini(12, g.walls.size() / 6), 12],
		["Lamps, lions and other ornaments", mini(8, g.decor.size()), 8]], stands)

## Side by side with their fronts in one line, or one behind the other with an edge in common.
static func _in_line(a: Rect2i, b: Rect2i) -> bool:
	var gap_x := maxi(a.position.x, b.position.x) - mini(a.end.x, b.end.x)
	var gap_y := maxi(a.position.y, b.position.y) - mini(a.end.y, b.end.y)
	return a.end.y == b.end.y and gap_x >= 0 and gap_x <= 6 or a.position.x == b.position.x and gap_y >= 0 and gap_y <= 5

static func _mirrors(a: Rect2i, b: Rect2i, axis: float) -> bool:
	return a.size == b.size and a.position.y == b.position.y and a.position.x + b.end.x == axis and a.position.x != b.position.x

static func _weigh(g: Dictionary, why: Array, stands: Dictionary) -> Dictionary:
	var total: int = why.reduce(func(v: int, w: Array) -> int: return v + w[1], 0)
	var step := 0
	for i: int in STEPS.size(): if total >= STEPS[i][0]: step = i
	g.grounds = {"total": total, "step": step, "why": why, "stands": stands}
	# What was once admired is not admired twice, whatever plan is drawn next.
	if step > g.get("admired", 0):
		for i in range(g.get("admired", 0) + 1, step + 1): g.fame += NAME[i]
		g.admired = step
		Sim.say(g, "Whoever comes up the way slows down and looks. The grounds of the sect: %s." % STEPS[step][1].to_lower(), "good")
	return g.grounds

static func step(g: Dictionary) -> int: return g.get("grounds", {}).get("step", 0)

## What a building gains by standing where the plan has it.
static func luck(g: Dictionary, r: Dictionary) -> int:
	return LUCK[step(g)] if g.get("grounds", {}).get("stands", {}).has(r.get("id", -1)) else 0

static func mood(g: Dictionary) -> Array: return [["The grounds are a joy to walk", JOY[step(g)]]] if step(g) else []

# --- moving what already stands ---

## The next building that could move into the plan, and where to: [room, tile], or [].
static func next_move(g: Dictionary) -> Array:
	if not drawn(g) or g.enemies or g.rooms.any(func(r: Dictionary) -> bool: return not r.done or r.has("up") or r.has("remake")): return []
	var stands := {}
	for s: Dictionary in outlines(g, g.layout.kind, mid(g)):
		var r := filled(g, s)
		if r: stands[r.id] = true
	for r: Dictionary in g.rooms:
		if stands.has(r.id) or r.type == "field" and r.growth >= 0.0: continue
		var to := spot(g, r.type, r.id)
		if to.x >= 0 and Works.move_problem(g, r, to.x, to.y) == "": return [r, to]
	return []

static func hourly(g: Dictionary) -> void:
	if not on(g) or War.on(g) or Roam.here(g): return
	reckon(g)
	if not g.layout.moving: return
	var m := next_move(g)
	if m.is_empty():
		# Nothing is under the hammer and nothing is left to move.
		if g.enemies.is_empty() and g.rooms.all(func(r: Dictionary) -> bool: return r.done and not r.has("up") and not r.has("remake") and (r.type != "field" or r.growth < 0.0)): g.layout.moving = false
		return
	if Works.move(g, m[0].id, m[1].x, m[1].y): Sim.say(g, "The builders take down the %s, to put it up again where the plan has it." % Data.ROOMS[m[0].type].name.to_lower())

## Every outline of a plan whose middle is at `at`: {type, x, y}. Those that do not lie on good ground are left out, and so is
## whatever would answer them on the other side, unless that is a field.
static func outlines(g: Dictionary, kind: String, at: Vector2i) -> Array:
	var out := []
	var p: Dictionary = PLANS[kind]
	for m: Array in p.mid:
		var w: int = Data.ROOMS[m[0]].w
		var s := {"type": m[0], "x": at.x - w / 2, "y": at.y + m[1], "pair": -1}
		if sound(g, s): out.append(s)
	for i: int in p.pairs.size():
		var q: Array = p.pairs[i]
		var left := {"type": q[2], "x": at.x - q[1] - Data.ROOMS[q[2]].w + 1, "y": at.y + q[0], "pair": i}
		var right := {"type": q[3], "x": at.x + q[1], "y": at.y + q[0], "pair": i}
		var good := [sound(g, left), sound(g, right)]
		var loose: bool = q[2] in ["field", "garden"] and q[3] in ["field", "garden"]
		if good[0] and (good[1] or loose): out.append(left)
		if good[1] and (good[0] or loose): out.append(right)
	return out

## Could it stand here if nothing of ours were in the way?
static func sound(g: Dictionary, s: Dictionary) -> bool:
	var d: Dictionary = Data.ROOMS[s.type]
	if Rect2i(s.x, s.y, d.w, d.h).has_point(g.post) or not Slope.level(g, Rect2i(s.x, s.y, d.w, d.h)): return false
	for y in range(s.y, s.y + d.h): for x in range(s.x, s.x + d.w):
		if not World.reachable(g, x, y) or not World.wonder_at(g, Vector2i(x, y)).is_empty(): return false
	return true

## The best middle for a plan, and how much of it would lie on good ground there: [at, 0..1]. The great hall and the way up to
## it count most: a way that ends in a river leads nowhere. Where a great hall stands already it stays, unless its ground is far worse.
static func seat(g: Dictionary, kind: String) -> Array:
	var c := heart(g, World.center(g))
	var hall := Court.hall(g)
	var stands := Vector2i(hall.x + 2, hall.y + 4) if hall else Vector2i(-99, -99)
	var best := stands if hall else c
	var top := _worth(g, kind, stands) + 0.2 if hall else -1.0
	var tries := []
	for y in range(c.y - 44, c.y + 36, 4): for x in range(c.x - 44, c.x + 45, 4): tries.append(Vector2i(x, y))
	for turn in 2:
		for at: Vector2i in tries:
			var far := maxf(0, Vector2(at - c).length() - CLOSE) * NEAR
			if 1.0 - far <= top: continue
			var v := _worth(g, kind, at) - far
			if v > top:
				top = v
				best = at
		if best == stands: break
		# Roughly first, then step by step around the best of it.
		tries.clear()
		for y in range(-3, 4): for x in range(-3, 4): tries.append(best + Vector2i(x, y))
	return [best, _worth(g, kind, best)]

static func _worth(g: Dictionary, kind: String, at: Vector2i) -> float:
	var p: Dictionary = PLANS[kind]
	if not sound(g, {"type": "great", "x": at.x - 2, "y": at.y - 4}): return 0.0
	var dry := 0
	for y in range(0, p.gate + 1): if World.reachable(g, at.x, at.y + y): dry += 1
	var way := dry / float(p.gate + 1)
	if way < 0.8: return way * 0.3
	# Three tiles of river across the way weigh more than a missing shed or two.
	return pow(way, 4) * 0.4 + 0.6 * outlines(g, kind, at).size() / float(p.mid.size() + p.pairs.size() * 2)
