class_name Figure
extends Node2D
## One drawn thing in the valley. Redraws only when `key` changes; movement is just its transform.

var draw_fn: Callable
var key: Variant
var target := Vector2.ZERO
var bob := 0.0
var nudge := Vector2.ZERO  ## what a blow adds for a moment, see Impact
var tilt := 0.0
var squash := Vector2.ONE
var moved := false
var away := false  ## walking up the screen, so seen from behind

static func make(fn: Callable) -> Figure:
	var f := Figure.new()
	f.draw_fn = fn
	return f

func show_as(k: Variant) -> void:
	if key != k:
		key = k
		queue_redraw()

var _held := []  ## the pictures it shows, so that none is thrown away while it can be seen

func _draw() -> void:
	Studio.holding = []
	draw_fn.call(self)
	_held = Studio.holding
	Studio.holding = null
