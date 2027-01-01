class_name Tile
extends Control
## A picture to press, with as few words under it as will do: houses to build, faces of the sect, things on a shelf.
## What there is to say about it is said where the press leads.

## What somebody is at, as a thing they hold. Without a slash it is one of the small signs of ui/icon.gd.
const WORK := {
	"build": "things/brick", "mend": "things/tile", "farm": "things/hoe", "cook": "things/wok", "tea": "things/bowl", "eat": "things/bowl", "feast": "things/bowl", "nurse": "things/bowl",
	"gather": "wood", "forage": "herbs", "haul": "stores", "port": "stores", "alchemy": "things/pestle", "forge": "things/tongs", "make": "things/shuttle",
	"study": "things/inkstone", "copy": "things/inkstone", "write": "things/inkstone", "letters": "things/inkstone", "record": "things/inkstone", "chart": "things/inkstone", "inscribe": "things/inkstone",
	"row": "things/gong", "lesson": "things/inkstone", "teach": "things/inkstone", "tutor": "things/inkstone", "read": "board",
	"train": "things/dummy", "drill": "things/dummy", "spar": "things/dummy", "arena": "things/dummy", "fight": "things/dummy", "watch": "things/gong", "vigil": "things/censer",
	"meditate": "qi", "uphold": "qi", "array": "qi", "sleep": "things/pillow", "rest": "things/pillow", "linger": "things/pillow",
	"treat": "things/needles", "tend": "things/needles", "bear": "things/needles", "mourn": "things/censer", "witness": "things/censer", "divine": "things/censer",
	"trade": "things/abacus", "stall": "things/abacus", "vault": "things/abacus", "douse": "things/can", "penance": "things/broom", "muster": "things/gong", "thaw": "things/umbrella", "shade": "things/umbrella",
	"wander": "things/shoe", "visit": "things/shoe", "browse": "things/shoe", "depart": "things/shoe", "hunt": "things/shoe", "flee": "things/shoe",
	"chat": "people", "tell": "people", "settle": "people", "match": "people", "court": "people",
}
## The face of every page: a house of ours ("room/…"), a sign of ui/icon.gd ("icon/…"), or one of the pictures in art/pictures.
const PAGE := {
	"bar": "room/great", "plan": "items/map", "scene": "trees/cherry", "folk": "room/dorm", "way": "room/library", "craft": "room/forge", "beast": "guards/tiger", "trade": "items/satchel",
	"guard": "room/tower", "world": "items/compass", "rule": "room/great", "tale": "story/chapter-1", "game": "heavens/steady",
	"build": "icon/build", "people": "icon/people", "stores": "icon/stores", "board": "icon/board", "log": "icon/log", "settings": "icon/gear",
	"me": "items/seal", "handbook": "items/page", "stature": "trees/pine", "goals": "tenets/road", "roads": "things/brick", "battle": "banners/sword", "courts": "room/guest", "qi": "things/censer",
	"story": "story/chapter-2", "cast": "items/lantern", "lines": "banners/book", "clans": "tenets/kin", "bank": "room/bank", "wares": "room/workshop", "below": "room/outer", "hearth": "tenets/hearth", "mart": "room/market",
	"oath": "tenets/incense", "commons": "trees/maple", "draft": "items/pen-plain", "land": "items/map", "bastion": "room/tower", "teams": "items/twins-plain", "goods": "items/bundle",
	"furnace": "room/alchemy", "lore": "room/library", "talisman": "items/talisman-flame", "arms": "items/sword-plain", "life": "tenets/coin", "outer": "things/broom", "roam": "items/shoes-plain", "peers": "items/fan-plain",
	"nine": "items/compass", "signs": "signs/dragon", "aegis": "items/mirror", "flags": "banners/field", "charts": "items/scale", "court": "room/great", "teach": "room/teach", "refine": "items/great-fire",
	"faith": "things/censer", "beasts": "room/den", "treasures": "relics/cauldron", "anchors": "anchors/crow", "core": "items/pill-gold", "mights": "items/pill-thunder", "stars": "room/stars", "concord": "tenets/elders",
	"campaign": "items/halberd-plain", "grand": "heavens/9", "beasts_guard": "guards/tortoise", "relay": "room/relay", "souls": "room/ancestral", "justice": "room/law", "cell": "room/cell", "dark": "story/foe-demon",
	"peak": "tenets/road", "annals": "things/inkstone", "saves": "things/padlock", "heaven": "heavens/fickle", "updates": "icon/repeat",
}
## At most one new painting a frame: a wall of them at once would hold the phone up.
static var _last := -1

var paint: Callable
var tex: Texture2D
var dim := false
var fill := 0.92

## A picture that is only painted once it comes into sight.
static func pic(fn: Callable, px: Vector2, dark := false) -> Tile:
	var t := Tile.new()
	t.paint = fn
	t.dim = dark
	t.custom_minimum_size = px
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

## A house as it will stand in the valley.
static func room(type: String, mat := "timber", px := Vector2(96, 84), dark := false, grade := 1) -> Tile:
	return pic(func() -> Texture2D:
		var r := {"type": type, "mat": mat, "done": true, "growth": 0.6, "grade": grade}
		return Studio.me.inside(r) if type in Data.OPEN_AIR else Studio.me.outside(r), px, dark)

## A place in the land, by the sign it has on the map.
static func place(s: Dictionary, px := Vector2(72, 52)) -> Tile:
	return pic(func() -> Texture2D: return RegionArt._sign({"demonic": false, "sect": "", "sort": s.get("sort", ""), "kind": s.kind}), px)

## What stands for a page, or for a heading over several.
static func page(k: String, px := Vector2(96, 72)) -> Control:
	var p: String = PAGE.get(k, "icon/log")
	var what := p.get_slice("/", 1)
	if p.begins_with("icon/"):
		var i := Icon.make(what, minf(px.x, px.y) * 0.62, Look.GOLD)
		i.custom_minimum_size = px
		return i
	if p.begins_with("room/"): return room(what, "timber", px)
	return pic(func() -> Texture2D: return picture(p), px)

## A picture by its name, whatever size it was painted in.
static func picture(p: String) -> Texture2D:
	var at := "res://art/pictures/%s.png" % p
	return load(at) if ResourceLoader.exists(at) else null

static func work(d: Dictionary) -> String:
	if d.downed: return "things/needles"
	return WORK.get(d.task.get("kind", ""), "") if d.task else ""

## The sign for what somebody does, on a dark disc.
static func sign_of(k: String, px := 26.0) -> Control:
	var disc := PanelContainer.new()
	disc.add_theme_stylebox_override("panel", Look.box(Color(Look.LACQUER.darkened(0.35), 0.92), int(px / 2.0) + 3, 3, Look.GOLD.darkened(0.25), 1))
	disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if "/" in k: disc.add_child(pic(func() -> Texture2D: return picture(k), Vector2(px, px)))
	elif k: disc.add_child(Icon.make(k, px, Look.GOLD))
	else: disc.custom_minimum_size = Vector2(px + 6, px + 6)
	return disc

func _process(_d: float) -> void:
	if not is_visible_in_tree(): return
	var now := Engine.get_process_frames()
	if now == _last or not get_viewport_rect().grow(80).intersects(get_global_rect()): return
	_last = now
	tex = paint.call()
	queue_redraw()
	set_process(false)

func _draw() -> void:
	if not tex: return
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var of := tex.get_size()
	var by := minf(size.x / of.x, size.y / of.y) * fill
	draw_texture_rect(tex, Rect2((size - of * by) / 2.0, of * by), false, Color(0.12, 0.09, 0.1, 0.75) if dim else Color.WHITE)
