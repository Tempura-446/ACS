class_name Studio
extends Node
## Paints people and buildings once as pixel art and keeps the pictures.

static var me: Studio
static var way := ""  ## how the sect dresses, see Tenets.dress; the valley keeps it up to date
var _pictures := {}

func _enter_tree() -> void:
	me = self

func _exit_tree() -> void:
	if me == self:
		me = null

## Somebody who does not belong to the sect, so its robes are not theirs.
static func outsider(d: Dictionary) -> Dictionary:
	var out := d.duplicate()
	out.way = ""
	return out

static func look_key(d: Dictionary) -> String:
	var st_i: int = clampi(int(d.get("stage", 0)), 0, Data.STAGES.size() - 1)
	var scars: Variant = d.get("scars", [])
	return "%s/%d/%s/%d/%d/%s/%s" % [str(d.get("way", way)), int(d.get("look", 0)), str(d.get("law", "")), int(Data.STAGES[st_i].realm), int(float(d.get("mood", 60.0)) / 30.0), scars is Array and (scars as Array).size() > 0, str(d.get("focus", "")) == "guard"]

## `kind` is "bust" (320x400 painterly WebP) or a pose from Painter.body (192x160 for 96x80 on the map, feet on 48,72: draw it with `figure`).
func picture(d: Dictionary, kind: String) -> Texture2D:
	if kind == "bust":
		var face := Pictures.face(d)
		return face if face else Portraits.texture(Portraits.pick(d))
	var key := kind + look_key(d)
	if _pictures.has(key): return _again(key)
	var who := d.duplicate(true)
	if not who.has("way"): who.way = way  # painted a moment later, so it keeps the dress it was asked for
	return paint_smooth(key, FIGURE * 2, Vector2(96, 144), 2.5, func(ci: CanvasItem) -> void: Painter.body(ci, who, kind))

const FIGURE := Vector2i(96, 80)  ## the size of a figure on the map. It is painted twice as large, so that it stays sharp up close

## Puts a figure painted by `picture` on the map, its top left corner at `at`.
static func figure(ci: CanvasItem, tex: Texture2D, at: Vector2, tint := Color.WHITE) -> void:
	ci.draw_texture_rect(tex, Rect2(at, FIGURE), false, tint)

const FOES := {"wolf": 1.5, "boar": 1.6, "lynx": 1.4, "blade": 1.25, "reed_sword": 1.25, "cinder_adept": 1.25, "moss_monk": 1.25, "kite_duelist": 1.25}

## An attacker, painted as finely as our own people. What Painter has no figure for comes from the atlas.
func foe(ci: CanvasItem, kind: String) -> void:
	if not FOES.has(kind): return Art.sprite(ci, kind)
	var grow: float = FOES[kind] * 2
	ci.draw_texture_rect(paint_smooth("foe/" + kind, Art.CELL * 2, Art.FOOT * 2, grow, func(c: CanvasItem) -> void: Painter.enemy(c, kind)), Rect2(-Art.FOOT, Art.CELL), false)

const PAD := Vector2(24, 116)  ## room left of and above a building's top corner (fits upturned flying eaves)

static func room_size(r: Dictionary) -> Vector2i:
	var n: int = Data.ROOMS[r.type].w + Data.ROOMS[r.type].h
	return Vector2i(n * 32 + int(PAD.x) * 2, n * 16 + int(PAD.y) + 16)

static func room_origin(r: Dictionary) -> Vector2:
	return Vector2(Data.ROOMS[r.type].h * 32 + PAD.x, PAD.y)

func inside(r: Dictionary) -> Texture2D:
	var s := {"type": r.type, "mat": r.mat, "done": r.done, "growth": snappedf(r.growth, 0.2), "grade": Works.grade(r), "way": way if r.type == "great" else r.get("ware", "")}
	var made: Texture2D = null
	if r.done and r.type == "great" and way: made = Pictures.find("buildings/great-of-%s-inside" % way, room_size(r))
	if r.done and r.has("spec"): made = Pictures.find("buildings/spec-%s-inside" % r.spec.key, room_size(r))
	if r.done and not made and s.grade > 1: made = Pictures.find("buildings/%s-inside-g%d" % [r.type, s.grade], room_size(r))
	if r.done and not made: made = Pictures.find("buildings/%s-inside" % r.type, room_size(r))
	if made: return made
	if Marvels.is_one(r.type): return paint("marvel/%s/%d/%s" % [r.type, s.grade if r.done else 0, season if r.type == "seasons" else ""], room_size(r), room_origin(r), 1.0, func(ci: CanvasItem) -> void:
		MarvelArt.ground(ci, r.type, s.grade if s.done else 0, Data.ROOMS[r.type].w * 32.0, Data.ROOMS[r.type].h * 32.0, season), true, 0.4, 24.0)
	return paint("in/%s" % [s.values()], room_size(r), room_origin(r), 1.0, func(ci: CanvasItem) -> void:
		House.inside(ci, s)
		if r.type in ["cellar", "frost", "kiln"] and r.done: WarmView.inside(ci, r.type, Data.ROOMS[r.type].w * 32.0, Data.ROOMS[r.type].h * 32.0)
		if r.type == "bank" and r.done: CraftArt.vault(ci, Data.ROOMS[r.type].w * 32.0, Data.ROOMS[r.type].h * 32.0)
		if r.type == "workshop" and r.done: CraftArt.inside(ci, r.get("ware", ""), Data.ROOMS[r.type].w * 32.0, Data.ROOMS[r.type].h * 32.0)
		if r.type == "cell" and r.done: CellView.inside(ci, Data.ROOMS[r.type].w * 32.0, Data.ROOMS[r.type].h * 32.0)
		if r.type == "ancestral" and r.done: HallView.inside(ci, Data.ROOMS[r.type].w * 32.0, Data.ROOMS[r.type].h * 32.0)
		if r.type == "law" and r.done: JusticeView.inside(ci, Data.ROOMS[r.type].w * 32.0, Data.ROOMS[r.type].h * 32.0)
		if r.type == "teach" and r.done: LectureView.inside(ci, Data.ROOMS[r.type].w * 32.0, Data.ROOMS[r.type].h * 32.0)
		if r.type == "stars" and r.done: StarsView.inside(ci, Data.ROOMS[r.type].w * 32.0, Data.ROOMS[r.type].h * 32.0)
		if r.type == "great" and r.done: CourtView.inside(ci, Data.ROOMS[r.type].w * 32.0, Data.ROOMS[r.type].h * 32.0)
		if r.done: GradeView.inside(ci, s.grade, Data.ROOMS[r.type].w * 32.0, Data.ROOMS[r.type].h * 32.0), true, 0.4, 24.0)

func outside(r: Dictionary) -> Texture2D:
	var grade := Works.grade(r)
	var made: Texture2D = Pictures.find("buildings/%s-g%d" % [r.type, grade], room_size(r)) if grade > 1 else null
	if r.type == "great" and way:
		var ours := Pictures.find("buildings/great-of-" + way, room_size(r))
		if ours: made = ours
	if r.has("spec"):
		var own := Pictures.find("buildings/spec-" + r.spec.key, room_size(r))
		if own: made = own
	if not made: made = Pictures.find("buildings/%s-%s" % [r.type, r.mat], room_size(r))
	if not made: made = Pictures.find("buildings/" + r.type, room_size(r))
	if made: return made
	var def: Dictionary = Data.ROOMS[r.type]
	if Marvels.is_one(r.type): return paint("marvel-up/%s/%d" % [r.type, grade], room_size(r), room_origin(r), 1.0, func(ci: CanvasItem) -> void: MarvelArt.outside(ci, r.type, grade, def.w * 32.0, def.h * 32.0), true, 0.4, 24.0)
	var el := Essence.element(r)
	return paint("out/%s/%s/%s/%d/%s" % [r.type, r.mat, el, grade, way if r.type == "great" else ""], room_size(r), room_origin(r), 1.0, func(ci: CanvasItem) -> void:
		House.outside(ci, r.type, r.mat, el, def.w * 32.0, def.h * 32.0)
		if r.type == "great": CourtView.outside(ci, el, def.w * 32.0, def.h * 32.0)
		GradeView.outside(ci, grade, def.w * 32.0, def.h * 32.0), true, 0.4, 24.0)

static var season := "Spring"  ## for the garden that has all four

const ROOM := 176 * 1024 * 1024  ## bytes that finished pictures may take together

var _bytes := 0

static var holding: Variant = null  ## while a figure draws itself: the pictures it used

## A picture that is asked for again moves to the end of the line.
func _again(key: String) -> Texture2D:
	var tex: Texture2D = _pictures[key]
	_pictures.erase(key)
	_pictures[key] = tex
	if holding != null: holding.append(tex)
	return tex

## Puts a picture by. When there is no more room, those nobody asked for the longest go first, and never all at once:
## a hundred people in a fight need about eight hundred.
func _keep(key: String, tex: Texture2D, px: Vector2i) -> void:
	_pictures[key] = tex
	if holding != null: holding.append(tex)
	_bytes += px.x * px.y * 4
	while _bytes > ROOM and _pictures.size() > 1:
		var old: String = _pictures.keys()[0]
		_bytes -= int(_pictures[old].get_width() * _pictures[old].get_height()) * 4
		_pictures.erase(old)

func paint(key: String, px: Vector2i, origin: Vector2, scale: float, fn: Callable, edge := true, dither := 0.8, levels := 17.0) -> Texture2D:
	if _pictures.has(key): return _again(key)
	var tex := ImageTexture.create_from_image(Image.create_empty(px.x, px.y, true, Image.FORMAT_RGBA8))
	if not is_inside_tree(): return tex
	_keep(key, tex, px)
	var v := Pixel.rig(px, origin, scale, fn, edge, dither, levels)
	add_child(v)
	_develop(v, tex)
	return tex

## Paints smoothly at native resolution (e.g. 2x logical size) with mipmaps and no 4-bit VGA dither.
func paint_smooth(key: String, px: Vector2i, origin: Vector2, scale: float, fn: Callable) -> Texture2D:
	if _pictures.has(key): return _again(key)
	var tex := ImageTexture.create_from_image(Image.create_empty(px.x, px.y, true, Image.FORMAT_RGBA8))
	if not is_inside_tree(): return tex
	_keep(key, tex, px)
	var v := SubViewport.new()
	v.size = px
	v.transparent_bg = true
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var c := Pixel.Canvas.new()
	c.fn = fn
	c.position = origin
	c.scale = Vector2.ONE * scale
	v.add_child(c)
	add_child(v)
	_develop(v, tex)
	return tex

func _develop(v: SubViewport, tex: ImageTexture) -> void:
	if not is_inside_tree():
		v.queue_free()
		return
	await RenderingServer.frame_post_draw
	if not is_instance_valid(self) or not is_instance_valid(v): return
	await RenderingServer.frame_post_draw
	if not is_instance_valid(self) or not is_instance_valid(v): return
	var img := v.get_texture().get_image()
	if img != null:
		img.convert(Image.FORMAT_RGBA8)
		img.generate_mipmaps()
		tex.update(img)
	v.queue_free()
