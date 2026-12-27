class_name Art
## Everything visible is drawn from shapes here, so the game ships no borrowed pictures. One tile = 32 units.

const T := 32.0
const OUT := Color("12303a")
const MAT := {"timber": Color("9c6b43"), "brick": Color("b05a42"), "stone": Color("8f9a93"), "bronze": Color("a98a4c"), "jade": Color("6fb79c")}

static func oval(ci: CanvasItem, c: Vector2, r: Vector2, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 20: pts.append(c + Vector2.from_angle(i * TAU / 20) * r)
	ci.draw_colored_polygon(pts, col)

static func poly(ci: CanvasItem, pts: Array, col: Color, line := Color.TRANSPARENT, w := 1.0) -> void:
	var p := PackedVector2Array(pts)
	ci.draw_colored_polygon(p, col)
	if line.a > 0:
		p.append(p[0])
		ci.draw_polyline(p, line, w, true)

## Flat ground coordinates (32 to a tile) to the slanted screen, one unit to a pixel.
const ISO := Transform2D(Vector2(1, 0.5), Vector2(-1, 0.5), Vector2.ZERO)

static func iso(tile: Vector2) -> Vector2:
	return ISO * (tile * T)

const SPRITES := ["pine0", "pine1", "pine2", "oak0", "oak1", "autumn", "pale", "stump",
	"boulder0", "boulder1", "rubble", "crystal", "shard", "bush0", "bush1", "bush2",
	"tuft0", "tuft1", "tuft2", "tuft3", "reed", "pagoda", "blossom", "lion",
	"brazier", "basin", "wolf", "boar", "lynx", "blade", "shadow", "spring", "stele", "elder", "shrine", "post", "crane", "tortoise",
	"reed_sword", "cinder_adept", "moss_monk", "kite_duelist",
	"bamboo0", "bamboo1", "maple", "pine_snow", "oak_snow", "bridge_deck", "bridge_post"]
const FLOORS := ["slate", "jade", "sand", "carpet", "timber", "brick", "stone", "bronze"]
const FOE := {
	"Ash wolf": "wolf", "Stone boar": "boar", "Mist lynx": "lynx",
	"Iron Lotus blade": "blade", "Reed Court sword": "reed_sword",
	"Cinder Hall adept": "cinder_adept", "Mossback monk": "moss_monk",
	"Kite Pavilion duellist": "kite_duelist",
	"Sword shade": "blade", "Star lynx": "lynx",
}
const FOE_EL := {"metal": "blade", "water": "reed_sword", "fire": "cinder_adept", "earth": "moss_monk", "wood": "kite_duelist"}
const CELL := Vector2i(96, 128)
const FOOT := Vector2(48, 112)  ## where a sprite stands inside its cell
const COLS := 10
static var _atlas: Texture2D
static var _index := {}

## Resolves an enemy's atlas sprite name safely even for Endless risen sects or translated fighter names.
static func foe_sprite(e: Dictionary) -> String:
	var kind: String = str(e.get("kind", ""))
	if FOE.has(kind):
		return FOE[kind]
	if e.get("human", false):
		var el: String = str(e.get("el", ""))
		if FOE_EL.has(el):
			return FOE_EL[el]
	return "blade"

## Every cell of art/atlas.png in order: sprites, paving, room walls, outer walls.
static func cells() -> Array[String]:
	var out: Array[String] = []
	out.assign(SPRITES)
	for f: String in FLOORS: out.append("fl_" + f)
	for m: String in MAT: for s: String in ["n", "w", "s", "e"]: out.append("w%s_%s" % [s, m])
	for i in 16: out.append("wall%d" % i)
	return out

static func atlas() -> Texture2D:
	if _atlas == null:
		_atlas = load("res://art/atlas.png")
		var all := cells()
		for i in all.size(): _index[all[i]] = Vector2(i % COLS * CELL.x, i / COLS * CELL.y)
	return _atlas

static func sprite(ci: CanvasItem, name: String, at := Vector2.ZERO) -> void:
	var made := Pictures.find("sprites/" + name, CELL)
	if made:
		ci.draw_texture_rect(made, Rect2(at - FOOT, CELL), false)
		return
	var tex := atlas()
	ci.draw_texture_rect_region(tex, Rect2(at - FOOT, CELL), Rect2(_index[name], CELL))

static func tree_sprite(seed_: int, grown: bool, lush: bool, pos := Vector2i.ZERO, season := "Spring") -> String:
	if not grown:
		return "stump"
	var h := absi(hash(seed_ * 7 + 3))
	# Eastern bamboo slope stays emerald even in Winter ("Three Friends of Winter").
	if pos.x > 54 and pos.y > 32 and h % 100 < 45:
		return "bamboo0" if (h / 100) % 2 == 0 else "bamboo1"
	if season == "Blossom": return "blossom" if h % 7 else "oak0"  # the orchard above the clouds
	if lush:
		return "pale"
	var pick := (h / 41) % 8
	var is_pine := pick in [0, 1, 2, 4, 7]
	if season == "Winter":
		return "pine_snow" if is_pine else "oak_snow"
	if season == "Autumn":
		if not is_pine:
			return "maple" if (h / 17) % 10 < 6 else "autumn"
		return ["pine0", "pine1", "pine2"][(h / 13) % 3]
	if season == "Spring" and not is_pine and pos.y > 58 and (h / 19) % 5 == 0:
		return "blossom"
	return ["pine0", "pine1", "pine2", "oak0", "pine0", "oak1", "autumn", "pine1"][pick]

static func node(ci: CanvasItem, kind: String, seed_: int, grown: bool, lush: bool, pos := Vector2i.ZERO, season := "Spring") -> void:
	var h := absi(hash(seed_ * 7 + 3))
	match kind:
		"tree": sprite(ci, tree_sprite(seed_, grown, lush, pos, season))
		"boulder": sprite(ci, ["boulder0", "boulder1"][h % 2] if grown else "rubble")
		"crystal": sprite(ci, "crystal" if grown else "shard")

