class_name Figure
extends Node2D
## One drawn thing in the valley. Redraws only when `key` changes; movement is just its transform.

var draw_fn: Callable
var key: Variant
var target := Vector2.ZERO
var bob := 0.0
var away := false  ## walking up the screen, so seen from behind

static func make(fn: Callable) -> Figure:
	var f := Figure.new()
	f.draw_fn = fn
	return f

func show_as(k: Variant) -> void:
	if key != k:
		key = k
		queue_redraw()

func _draw() -> void:
	draw_fn.call(self)
