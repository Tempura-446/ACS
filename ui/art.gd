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
	return ISO * (tile * T) - Vector2(0, lift(tile) * RISE) if high else ISO * (tile * T)

const RISE := 20.0  ## one terrace, in pixels
## The heights of the land that is on show (see Slope). Everything that asks where a tile is on the screen is lifted with it.
static var high := PackedByteArray()
static var across := 0
static var ramps := {}  ## {tile with stairs: the way down}

static func stands(p: Vector2i) -> int:
	return high[p.y * across + p.x] if high and p.x >= 0 and p.y >= 0 and p.x < across and p.y * across + p.x < high.size() else 0

## How many terraces up. Half way down the stairs it is half of one.
static func lift(tile: Vector2) -> float:
	var p := Vector2i(tile.floor())
	var h := float(stands(p))
	if h == 0 or not ramps.has(p): return h
	var d: Vector2i = ramps[p]
	var u := tile - Vector2(p)
	return h - (u.x if d.x > 0 else (1 - u.x if d.x < 0 else (u.y if d.y > 0 else 1 - u.y)))

## The same place with the height given: for corners, which lie between tiles.
static func on_level(tile: Vector2, h: float) -> Vector2: return ISO * (tile * T) - Vector2(0, h * RISE)

## What piece of ground is seen at this point of the picture.
static func ground_at(at: Vector2) -> Vector2:
	if high:
		for h in range(3, 0, -1):
			var t := ISO.affine_inverse() * (at + Vector2(0, h * RISE)) / T
			if stands(Vector2i(t.floor())) >= h: return t
	return ISO.affine_inverse() * at / T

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
	if Woods.has(name):
		Woods.draw(ci, name, at)
		return
	var made := Pictures.find("sprites/" + name, CELL)
	if made:
		ci.draw_texture_rect(made, Rect2(at - FOOT, CELL), false)
		return
	if name == "blossom":  # the ornament is a young cherry, like those of the groves
		Woods.draw(ci, "w:cherry1", at)
		return
	var tex := atlas()
	ci.draw_texture_rect_region(tex, Rect2(at - FOOT, CELL), Rect2(_index[name], CELL))

## Which tree stands here. What grows where is decided by the ground, see Woods.kind: pines by the rock, willows and
## bamboo by the water, and whole groves of one sort rather than one of each.
static func tree_sprite(seed_: int, grown: bool, wood := "oak", season := "Spring") -> String:
	return Woods.tree(seed_, wood, season) if grown else "stump"

static func node(ci: CanvasItem, kind: String, seed_: int, grown: bool, wood := "oak", season := "Spring") -> void:
	match kind:
		"tree": sprite(ci, tree_sprite(seed_, grown, wood, season))
		"boulder": sprite(ci, Woods.stone(seed_, season) if grown else "rubble")
		"crystal": sprite(ci, "crystal" if grown else "shard")

