class_name ItemArt
extends Control
## The picture of a thing we can own, on a dark ground with a frame in the colour of its rank. The pictures are painted
## by tools/items/paint.py into art/pictures/items, and anyone may put a better one in their place.

const PX := Vector2i(80, 80)
const EXTRA := ["bundle", "map", "page", "ration", "satchel"]

var tex: Texture2D
var rim := Look.LINE
var tint := Look.GOLD

## Every picture there is to paint.
static func names() -> Array:
	var out: Array = EXTRA.duplicate()
	for slot: String in ["weapon"] + Arms.BODY: for k: String in Data.GEAR[slot]: for e: String in ["plain"] + Data.ELS: out.append("%s-%s" % [k, e])
	out.append_array(Data.GEAR.charm.keys())
	for p: String in Data.PILLS.keys() + Furnace.ELIXIRS.keys() + ["slag"]: if "pill-" + p not in out: out.append("pill-" + p)
	for e: String in Data.ELS: out.append_array(["heart-" + e, "form-" + e])
	for k: String in Talisman.KINDS: out.append("talisman-" + k)
	return out

static func picture(name: String) -> Texture2D:
	return Pictures.find("items/" + name, PX)

## What stands for an item: weapons and armour by their element, treasures by what they are, manuals by their law.
static func texture(g: Dictionary, it: Dictionary) -> Texture2D:
	if it.get("hidden", false): return picture("bundle")
	if it.slot == "manual":
		var a: Dictionary = g.arts[it.art]
		return book(a)
	if Fabao.is_one(it): return _woken(it)
	if it.slot == "charm": return picture(it.kind)
	return _gear(it.kind, Items.element(it))

static func _gear(kind: String, el: String) -> Texture2D:
	return picture("%s-%s" % [kind, el if Data.ELS.has(el) else "plain"])

## A treasure still looks like what it was before it woke.
static func _woken(it: Dictionary) -> Texture2D:
	var key: String = it.fab.key
	if key.begins_with("core_"): return Pictures.find("simples/" + key, Vector2i(32, 32))
	if key.begins_with("herb_"): return Pictures.find("simples/" + key.trim_prefix("herb_"), Vector2i(32, 32))
	if Fabao.THINGS.has(key): return Pictures.find("things/" + key, Vector2i(64, 64))
	var was: String = it.fab.get("form", "")
	return (picture(was) if Data.GEAR.charm.has(was) else _gear(was, it.get("el", ""))) if was else picture("bell")

static func make(t: Texture2D, px: float, frame: Color, ground := Look.GOLD) -> ItemArt:
	var i := ItemArt.new()
	i.tex = t
	i.rim = frame
	i.tint = ground
	i.custom_minimum_size = Vector2(px, px)
	i.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return i

static func of(g: Dictionary, it: Dictionary, px := 56.0) -> Control:
	if it.get("hidden", false): return make(picture("bundle"), px, Look.LINE, Look.MUTED)
	if it.get("unique", ""): return RelicArt.make(g, it.unique, px)
	if Zodiac.is_jade(it): return SignSeal.jade(it.jade, int(px))
	if Essence.is_one(it): return AnchorPage.picture(it, int(px))
	if it.slot == "beast": return BeastView.make(it, int(px * 1.2))
	var el: String = Items.element(it) if it.slot != "manual" else g.arts[it.art].el
	return make(texture(g, it), px, Look.item(it), Look.EL.get(el, Look.MUTED))

## A named book by its own picture, a form by its school, and everything else by its element.
static func book(a: Dictionary) -> Texture2D:
	for k: String in [a.get("canon", ""), Arts.school(a) if a.type == "form" else ""]:
		var t := Pictures.find("arts/" + k, Vector2i(64, 64)) if k else null
		if t: return t
	return picture("%s-%s" % [a.type, a.el])

static func art(a: Dictionary, px := 56.0) -> ItemArt:
	return make(book(a), px, Look.TIER[a.tier], Look.EL.get(a.el, Look.MUTED))

static func pill(kind: String, tier: int, px := 52.0) -> ItemArt:
	return make(picture("pill-" + kind), px, Look.TIER[clampi(tier, 0, 4)] if kind != "slag" else Look.LINE)

static func talisman(kind: String, px := 56.0) -> ItemArt:
	return make(picture("talisman-" + kind), px, Look.LINE, Look.EL[Talisman.KINDS[kind].el])

## Whatever a merchant has on the shelf. See Town.
static func good(g: Dictionary, o: Dictionary, px := 48.0) -> Control:
	match o.k:
		"item": return of(g, o.item, px)
		"pill": return pill(o.what, Data.PILLS[o.what].tier, px)
		"res": return make(Pictures.find("icons/" + o.what, Vector2i(24, 24)), px, Look.LINE)
		"simple": return make(Pictures.find("simples/" + o.what, Vector2i(32, 32)), px, Look.LINE, Look.EL[Furnace.SIMPLES[o.what].el])
		"core": return make(Pictures.find("simples/core_" + o.what, Vector2i(32, 32)), px, Look.LINE, Look.EL[o.what])
		"star": return make(Pictures.find("simples/star", Vector2i(32, 32)), px, Look.LINE)
		"egg": return make(Pictures.find("eggs/" + (o.what if Data.ELS.has(o.get("what", "")) else "earth"), Vector2i(32, 32)), px, Look.LINE)
	return make(picture({"pack": "ration", "map": "map", "page": "page", "cure": "satchel"}.get(o.k, "bundle")), px, Look.LINE)

func _draw() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, Look.INK)
	var top := Look.INK.lerp(tint, 0.10)
	var low := Look.INK.lerp(tint, 0.34)
	var q := r.grow(-2)
	draw_polygon([q.position, Vector2(q.end.x, q.position.y), q.end, Vector2(q.position.x, q.end.y)], [top, top, low, low])
	if tex: draw_texture_rect(tex, r.grow(-size.x * 0.06), false)
	draw_rect(r.grow(-1), rim, false, 1.6)
	# Small corners, like the brass on a chest.
	var n := size.x * 0.13
	for c: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
		var at := Vector2(2.4, 2.4) + c * (size - Vector2(4.8, 4.8))
		var d := Vector2(1 - c.x * 2, 1 - c.y * 2)
		draw_polyline([at + Vector2(d.x * n, 0), at, at + Vector2(0, d.y * n)], rim.lightened(0.25), 2.0)
