class_name TalismanView
extends Control
## The yellow paper under the master's brush. It shows the figure, takes the strokes of a finger, and hands them over once
## there are as many as the figure has.

signal done(strokes: Array, pauses: Array)
var kind := "ward"
var guide := true
var result := {}  ## once it has been judged
var strokes: Array = []
var pauses: Array = []
var _now := PackedVector2Array()
var _when := 0.0
var _born := 0.0

static func make(k: String, guide_: bool, tall: float) -> TalismanView:
	var v := TalismanView.new()
	v.kind = k
	v.guide = guide_
	v.custom_minimum_size = Vector2(tall / Talisman.TALL, tall)
	v.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v._born = Time.get_ticks_msec() / 1000.0
	return v

func _px(p: Vector2) -> Vector2: return p * size.x
func _sec() -> float: return Time.get_ticks_msec() / 1000.0

func _process(_dt: float) -> void: queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if not result.is_empty(): return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			if strokes: pauses.append(_sec() - _when)
			_now = PackedVector2Array([e.position / size.x])
		elif _now.size():
			# A touch that goes nowhere is a slip, not a stroke.
			if Talisman.length(_now) < 0.04:
				if strokes: pauses.pop_back()
			else:
				strokes.append(_now)
				_when = _sec()
			_now = PackedVector2Array()
			if strokes.size() >= Talisman.KINDS[kind].strokes.size(): done.emit(strokes, pauses)
		accept_event()
	elif e is InputEventMouseMotion and _now.size():
		var p: Vector2 = e.position / size.x
		if p.distance_to(_now[-1]) > 0.008: _now.append(p.clamp(Vector2.ZERO, Vector2(1, Talisman.TALL)))
		accept_event()

## A stroke of a loaded brush: full where the hand was slow, thin where it flew, and pointed at the end.
func _ink(pts: PackedVector2Array, col: Color, wide := 0.034) -> void:
	if pts.size() < 2: return
	var line := Talisman.even(pts, maxi(12, int(Talisman.length(pts) * 70)))
	for i in line.size():
		var t := i / float(line.size() - 1)
		var w := wide * (0.62 + 0.38 * sin(t * PI)) * (1.0 - 0.55 * maxf(0, t - 0.85) / 0.15) * (1.12 if i < 2 else 1.0)
		if i: draw_line(_px(line[i - 1]), _px(line[i]), col, w * size.x * 1.5, true)
		draw_circle(_px(line[i]), w * size.x * 0.75, col)

func _draw() -> void:
	var made := Pictures.find("talismans/paper", Vector2i(320, 480))
	if made: draw_texture_rect(made, Rect2(Vector2.ZERO, size), false)
	else: _paper()
	var all: Array = Talisman.KINDS[kind].strokes
	var next := strokes.size()
	if guide or not result.is_empty():
		for i in all.size():
			var pts := Talisman.line(all[i])
			# Opaque, so that the joints of a bent stroke do not show.
			var col := Color("e2b84a").lerp(Color("8a5a1c"), 0.32 if result.is_empty() and i >= next else 0.15)
			var wide := size.x * 0.045
			for k in pts.size():
				if k: draw_line(_px(pts[k - 1]), _px(pts[k]), col, wide)
				draw_circle(_px(pts[k]), wide / 2, col, true, -1, true)
	var red := Color("b3231a")
	if result.get("grade", 0) < 0: red = Color("6b4a3a")
	for s: PackedVector2Array in strokes: _ink(s, red)
	_ink(_now, red)
	var font := get_theme_default_font()
	if result.is_empty() and next < all.size() and _now.is_empty():
		# Where the next stroke begins, and a spark that shows the way it goes.
		var pts := Talisman.even(Talisman.line(all[next]), 40)
		if guide:
			var t := fposmod((_sec() - _born) * 0.75, 1.35)
			if t < 1: draw_circle(_px(pts[int(t * 39)]), size.x * 0.024, Color(red, 0.75), true, -1, true)
			draw_circle(_px(pts[0]), size.x * 0.045, Color(red, 0.9), true, -1, true)
			var n := str(next + 1)
			var w := font.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
			draw_string(font, _px(pts[0]) + Vector2(-w / 2, 6), n, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("fff0cf"))
	if result.is_empty() and strokes and _now.is_empty():
		var dry := clampf((_sec() - _when) / Talisman.DRY, 0, 1)
		draw_rect(Rect2(Vector2.ZERO, size).grow(-2), Color(red, 0.75 * (1 - dry)), false, 5)
	if result.get("grade", -1) >= 0:
		var g := 0.5 + 0.5 * sin(_sec() * 3)
		draw_rect(Rect2(Vector2.ZERO, size).grow(-2), Color(Look.GOLD, 0.45 + 0.4 * g), false, 3 + result.grade * 1.5)
		var at := Vector2(size.x * 0.72, size.y * 0.86)
		draw_rect(Rect2(at, Vector2(size.x, size.x) * 0.2), red)
		var han: String = Data.GRADES[result.grade][1]
		var px := int(size.x * 0.085)
		var w := font.get_string_size(han, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		draw_string(font, at + Vector2(size.x * 0.1 - w / 2, size.x * 0.13), han, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color("fbe3b0"))

func _paper() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("e2b84a"))
	for i in 26: draw_line(Vector2(0, size.y * (i * 0.0389 + 0.01)), Vector2(size.x, size.y * (i * 0.0389 + 0.004 + 0.012 * sin(i * 2.7))), Color("c99a35", 0.28 + 0.16 * sin(i * 1.9)), 1.4)
	draw_rect(Rect2(Vector2.ZERO, size).grow(-size.x * 0.035), Color("a8551f", 0.75), false, 2)
	draw_rect(Rect2(Vector2.ZERO, size).grow(-size.x * 0.055), Color("a8551f", 0.45), false, 1)
