class_name Woods
## Everything that grows, drawn from one picture: art/woods.png, made by tools/trees/grow.py. A PNG in art/pictures/woods
## with the name of a cell takes its place.

const CELL := Vector2i(112, 128)
const FOOT := Vector2(56, 112)
const COLS := 12
const GREAT := Vector2i(416, 352)  ## a great tree, and where it stands in its picture
const GREAT_FOOT := Vector2(208, 330)
const CARPET := Vector2i(400, 200)  ## what it has dropped

static var _index := {}
static var _sheet: Texture2D

static func cells() -> Array[String]:
	var out: Array[String] = []
	for s: String in ["", "_autumn", "_snow"]:
		for k: Array in [["oak", 4], ["pale", 3], ["willow", 2], ["shrub", 5], ["grass", 6]]:
			for i: int in k[1]: out.append("%s%s%d" % [k[0], s, i])
	for s: String in ["", "_snow"]:
		for k: Array in [["cherry", 3], ["maple", 3], ["pine", 5], ["bamboo", 3], ["stone", 4]]:
			for i: int in k[1]: out.append("%s%s%d" % [k[0], s, i])
	for i in 4: out.append("lotus%d" % i)
	return out

static func _ready() -> void:
	if _index: return
	var all := cells()
	for i in all.size(): _index["w:" + all[i]] = Vector2(i % COLS * CELL.x, i / COLS * CELL.y)
	_sheet = load("res://art/woods.png")

static func has(name: String) -> bool:
	_ready()
	return _index.has(name)

static func draw(ci: CanvasItem, name: String, at := Vector2.ZERO) -> void:
	_ready()
	var made := Pictures.find("woods/" + name.trim_prefix("w:"), CELL)
	if made: ci.draw_texture_rect(made, Rect2(at - FOOT, CELL), false)
	else: ci.draw_texture_rect_region(_sheet, Rect2(at - FOOT, CELL), Rect2(_index[name], CELL))

const MANY := {"oak": 4, "pale": 3, "willow": 2, "cherry": 3, "maple": 3, "pine": 5, "bamboo": 3}

static func tree(seed_: int, wood: String, season: String) -> String:
	var h := absi(hash(seed_ * 7 + 3))
	var dress := "_snow" if season == "Winter" else "_autumn" if season == "Autumn" and wood in ["oak", "pale", "willow"] else ""
	return "w:%s%s%d" % [wood, dress, h % int(MANY[wood])]

static func stone(seed_: int, season: String) -> String:
	return "w:stone%s%d" % ["_snow" if season == "Winter" else "", absi(hash(seed_ * 7 + 3)) % 4]

static func great(ci: CanvasItem, k: String, season: String) -> void:
	var tex := Pictures.find("trees/%s%s" % [k, "-snow" if season == "Winter" else ""], GREAT)
	if tex: ci.draw_texture_rect(tex, Rect2(-GREAT_FOOT, GREAT), false)

static func carpet(ci: CanvasItem, k: String, at: Vector2) -> void:
	var tex := Pictures.find("trees/%s-ground" % k, CARPET)
	if tex: ci.draw_texture_rect(tex, Rect2(at - Vector2(CARPET) / 2, CARPET), false)

# --- what grows where ---

const FALL := {"cherry": [Color("f3bfc9"), Color("fde4e4")], "maple": [Color("c9462a"), Color("f08d52")], "ginkgo": [Color("d9a732"), Color("f8dc77")], "wisteria": [Color("9179c2"), Color("d2c4ee")]}
static var _slow := FastNoiseLite.new()
static var _of := -1

## A number from -1 to 1 that changes slowly from place to place, the same whenever it is asked.
static func drift(g: Dictionary, x: float, y: float, layer := 0) -> float:
	var s := absi(int(g.get("seed", 0))) % 100000
	if _of != s:
		_of = s
		_slow.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		_slow.fractal_octaves = 2
		_slow.frequency = 0.055
		_slow.seed = s
	return _slow.get_noise_2d(x + layer * 997, y - layer * 613)

static func _near(g: Dictionary, x: int, y: int, kind: int, far: int) -> bool:
	for j in range(-far, far + 1): for i in range(-far, far + 1):
		if World.at(g, x + i, y + j) == kind and x + i > 0 and y + j > 0 and x + i < g.w - 1 and y + j < g.h - 1: return true
	return false

static func kind(g: Dictionary, x: int, y: int, biome := "") -> String:
	if biome == "peach": return "cherry"
	if biome == "bamboo": return "bamboo" if drift(g, x, y) > -0.25 else "willow"
	if biome == "pass": return "pine"
	# The young ones round a great tree are its children.
	for t: Dictionary in Giants.of(g):
		var far := Vector2(t.x - x, t.y - y).length()
		if t.k in ["cherry", "maple"] and far < 8.5 + drift(g, x, y, 3) * 5: return t.k
	if _near(g, x, y, World.WATER, 2): return "willow" if drift(g, x, y, 1) > 0.12 else "bamboo" if drift(g, x, y, 1) < -0.05 else "oak"
	if _near(g, x, y, World.ROCK, 2): return "pine"
	var n := drift(g, x, y, 2)
	if n > 0.2: return "pine"
	if n < -0.24: return "pale"
	if drift(g, x, y, 4) < -0.34: return "bamboo"
	return "oak"

## The undergrowth of one tile: [[name, where], …]. Grass in drifts with bare meadow between, bushes where the trees are.
static func floor_of(g: Dictionary, x: int, y: int, h: int, shade: bool, season: String) -> Array:
	var out := []
	var dress := "_snow" if season == "Winter" else "_autumn" if season == "Autumn" else ""
	var n := drift(g, x * 1.6, y * 1.6, 5)
	if h % 1000 < 560 * smoothstep(-0.12, 0.3, n) + 45: out.append("w:grass%s%d" % [dress, h / 1000 % 6])
	if h / 7 % 1000 < (150 if shade else 14): out.append("w:shrub%s%d" % [dress, h / 6000 % 5])
	return out

## Lotus on still water near a shore, in rafts.
static func lotus(g: Dictionary, x: int, y: int, h: int, season: String) -> String:
	if season == "Winter" or drift(g, x * 1.5, y * 1.5, 6) < 0.1 or h % 100 > 62: return ""
	var wet := 0
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(3, 0), Vector2i(-3, 0), Vector2i(0, 3), Vector2i(0, -3)]: wet += int(World.at(g, x + d.x, y + d.y) == World.WATER)
	return "" if wet < 6 else "w:lotus%d" % (h / 100 % 4 if season in ["Summer", "Late summer"] else 0)
