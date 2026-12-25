class_name Studio
extends Node
## Renders each person once at high resolution and keeps the picture, so faces are smooth at any size.

static var me: Studio
var _pictures := {}

class Canvas extends Node2D:
	var fn: Callable
	func _draw() -> void: fn.call(self)

func _enter_tree() -> void:
	me = self

static func look_key(d: Dictionary) -> String:
	return "%d/%s/%d/%d/%s/%s" % [d.look, d.law, Data.STAGES[d.stage].realm, int(d.mood / 30), d.scars.size() > 0, d.focus == "guard"]

## `kind` is "bust" (256x320) or a pose: "stand", "sit", "fight" (64x64, standing on 32,58).
func picture(d: Dictionary, kind: String) -> Texture2D:
	var key := kind + look_key(d)
	if _pictures.has(key): return _pictures[key]
	if _pictures.size() > 120: _pictures.clear()
	var bust := kind == "bust"
	var px := Vector2i(512, 640) if bust else Vector2i(320, 320)
	var blank := Image.create_empty(px.x, px.y, true, Image.FORMAT_RGBA8)
	var tex := ImageTexture.create_from_image(blank)
	_pictures[key] = tex
	var who := d.duplicate(true)
	var v := SubViewport.new()
	v.size = px
	v.transparent_bg = true
	v.render_target_update_mode = SubViewport.UPDATE_ONCE
	var c := Canvas.new()
	if bust:
		c.scale = Vector2(2, 2)
		c.fn = func(ci: CanvasItem) -> void: Painter.bust(ci, who)
	else:
		c.scale = Vector2(5, 5)
		c.position = Vector2(160, 290)
		c.fn = func(ci: CanvasItem) -> void: Painter.body(ci, who, kind)
	v.add_child(c)
	add_child(v)
	_develop(v, tex)
	return tex

func _develop(v: SubViewport, tex: ImageTexture) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := v.get_texture().get_image()
	img.convert(Image.FORMAT_RGBA8)
	img.fix_alpha_edges()
	img.generate_mipmaps()
	tex.update(img)
	v.queue_free()
