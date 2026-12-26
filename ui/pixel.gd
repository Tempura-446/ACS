class_name Pixel
## Builds a viewport that paints `fn` large and shrinks it to pixel art, one pixel per world unit.

const K := 4

class Canvas extends Node2D:
	var fn: Callable
	func _draw() -> void: fn.call(self)

static func rig(px: Vector2i, origin: Vector2, scale: float, fn: Callable, edge := true, dither := 0.8, levels := 17.0) -> SubViewport:
	var big := SubViewport.new()
	big.size = px * K
	big.transparent_bg = true
	big.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var c := Canvas.new()
	c.fn = fn
	c.scale = Vector2.ONE * scale * K
	c.position = origin * K
	big.add_child(c)
	var small := SubViewport.new()
	small.size = px
	small.transparent_bg = true
	small.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	small.add_child(big)
	var r := ColorRect.new()
	r.size = px
	var m := ShaderMaterial.new()
	m.shader = preload("res://ui/pixel.gdshader")
	m.set_shader_parameter("src", big.get_texture())
	m.set_shader_parameter("edge", edge)
	m.set_shader_parameter("dither", dither)
	m.set_shader_parameter("levels", levels)
	r.material = m
	small.add_child(r)
	return small
