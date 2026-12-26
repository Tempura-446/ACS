class_name Studio
extends Node
## Paints people and buildings once as pixel art and keeps the pictures.

static var me: Studio
var _pictures := {}

func _enter_tree() -> void:
	me = self

static func look_key(d: Dictionary) -> String:
	var st_i: int = clampi(int(d.get("stage", 0)), 0, Data.STAGES.size() - 1)
	var scars: Variant = d.get("scars", [])
	return "%d/%s/%d/%d/%s/%s" % [int(d.get("look", 0)), str(d.get("law", "")), int(Data.STAGES[st_i].realm), int(float(d.get("mood", 60.0)) / 30.0), scars is Array and (scars as Array).size() > 0, str(d.get("focus", "")) == "guard"]

## `kind` is "bust" (320x400 painterly WebP) or a pose from Painter.body (96x80, feet on 48,72).
func picture(d: Dictionary, kind: String) -> Texture2D:
	if kind == "bust":
		var face := Pictures.face(d)
		return face if face else Portraits.texture(Portraits.pick(d))
	var who := d.duplicate(true)
	return paint(kind + look_key(d), Vector2i(96, 80), Vector2(48, 72), 1.25, func(ci: CanvasItem) -> void: Painter.body(ci, who, kind), true, 0.35, 24.0)

const PAD := Vector2(12, 112)  ## room left of and above a building's top corner

static func room_size(r: Dictionary) -> Vector2i:
	var n: int = Data.ROOMS[r.type].w + Data.ROOMS[r.type].h
	return Vector2i(n * 32 + int(PAD.x) * 2, n * 16 + int(PAD.y) + 16)

static func room_origin(r: Dictionary) -> Vector2:
	return Vector2(Data.ROOMS[r.type].h * 32 + PAD.x, PAD.y)

func inside(r: Dictionary) -> Texture2D:
	var s := {"type": r.type, "mat": r.mat, "done": r.done, "growth": snappedf(r.growth, 0.2)}
	var made := Pictures.find("buildings/%s-inside" % r.type, room_size(r)) if r.done else null
	if made: return made
	return paint("in/%s" % [s.values()], room_size(r), room_origin(r), 1.0, func(ci: CanvasItem) -> void:
		House.inside(ci, s)
		if r.type in ["cellar", "frost", "kiln"] and r.done: WarmView.inside(ci, r.type, Data.ROOMS[r.type].w * 32.0, Data.ROOMS[r.type].h * 32.0)
		if r.type == "cell" and r.done: CellView.inside(ci, Data.ROOMS[r.type].w * 32.0, Data.ROOMS[r.type].h * 32.0)
		if r.type == "ancestral" and r.done: HallView.inside(ci, Data.ROOMS[r.type].w * 32.0, Data.ROOMS[r.type].h * 32.0))

func outside(r: Dictionary) -> Texture2D:
	var made := Pictures.find("buildings/%s-%s" % [r.type, r.mat], room_size(r))
	if not made: made = Pictures.find("buildings/" + r.type, room_size(r))
	if made: return made
	var def: Dictionary = Data.ROOMS[r.type]
	var el := FengShui.element(r.type, r.mat)
	return paint("out/%s/%s/%s" % [r.type, r.mat, el], room_size(r), room_origin(r), 1.0, func(ci: CanvasItem) -> void: House.outside(ci, r.type, r.mat, el, def.w * 32.0, def.h * 32.0))

func paint(key: String, px: Vector2i, origin: Vector2, scale: float, fn: Callable, edge := true, dither := 0.8, levels := 17.0) -> Texture2D:
	if _pictures.has(key): return _pictures[key]
	if _pictures.size() > 400: _pictures.clear()
	var tex := ImageTexture.create_from_image(Image.create_empty(px.x, px.y, true, Image.FORMAT_RGBA8))
	_pictures[key] = tex
	var v := Pixel.rig(px, origin, scale, fn, edge, dither, levels)
	add_child(v)
	_develop(v, tex)
	return tex

func _develop(v: SubViewport, tex: ImageTexture) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := v.get_texture().get_image()
	img.convert(Image.FORMAT_RGBA8)
	img.generate_mipmaps()
	tex.update(img)
	v.queue_free()
