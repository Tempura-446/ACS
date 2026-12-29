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

## A stroke of a loaded cinnabar brush: soft paper-bleed halo beneath a rich tapered pigment core.
func _ink(pts: PackedVector2Array, col: Color, wide := 0.034) -> void:
	if pts.size() < 2: return
	var line := Talisman.even(pts, maxi(12, int(Talisman.length(pts) * 70)))
	var bleed := Color(col.r, col.g, col.b, 0.22)
	for i in line.size():
		var t := i / float(line.size() - 1)
		var w := wide * (0.62 + 0.38 * sin(t * PI)) * (1.0 - 0.55 * maxf(0, t - 0.85) / 0.15) * (1.12 if i < 2 else 1.0)
		if i: draw_line(_px(line[i - 1]), _px(line[i]), bleed, w * size.x * 2.15, true)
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
			var col := Color("e2b84a").lerp(Color("8a5a1c"), 0.34 if result.is_empty() and i >= next else 0.16)
			var wide := size.x * 0.045
			for k in pts.size():
				if k: draw_line(_px(pts[k - 1]), _px(pts[k]), col, wide)
				draw_circle(_px(pts[k]), wide / 2, col, true, -1, true)
	var red := Color("b62218")
	if result.get("grade", 0) < 0: red = Color("6b4a3a")
	for s: PackedVector2Array in strokes: _ink(s, red)
	_ink(_now, red)
	var font := get_theme_default_font()
	if result.is_empty() and next < all.size() and _now.is_empty():
		# Where the next stroke begins, and a luminous cinnabar spark showing stroke direction.
		var pts := Talisman.even(Talisman.line(all[next]), 40)
		if guide:
			var t := fposmod((_sec() - _born) * 0.75, 1.35)
			if t < 1:
				var sp := _px(pts[int(t * 39)])
				draw_circle(sp, size.x * 0.036, Color(red, 0.25), true, -1, true)
				draw_circle(sp, size.x * 0.022, Color(red, 0.85), true, -1, true)
			draw_circle(_px(pts[0]), size.x * 0.052, Color(Look.GOLD, 0.45), true, -1, true)
			draw_circle(_px(pts[0]), size.x * 0.044, Color(red, 0.94), true, -1, true)
			var n := str(next + 1)
			var w := font.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
			draw_string(font, _px(pts[0]) + Vector2(-w / 2, 6), n, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("fff0cf"))
	if result.is_empty() and strokes and _now.is_empty():
		var dry := clampf((_sec() - _when) / Talisman.DRY, 0, 1)
		draw_rect(Rect2(Vector2.ZERO, size).grow(-2), Color(red, 0.75 * (1 - dry)), false, 5)
	if result.get("grade", -1) >= 0:
		var g := 0.5 + 0.5 * sin(_sec() * 3)
		var glow_w := 3.0 + float(result.grade) * 1.5
		draw_rect(Rect2(Vector2.ZERO, size).grow(-2), Color(Look.GOLD, 0.48 + 0.4 * g), false, glow_w)
		draw_rect(Rect2(Vector2.ZERO, size).grow(-6), Color("fff3c4", 0.25 + 0.2 * g), false, 1.5)
		# Carved square imperial vermilion grade seal stamp (印章)
		var at := Vector2(size.x * 0.72, size.y * 0.86)
		var stamp := Rect2(at, Vector2(size.x, size.x) * 0.2)
		draw_rect(stamp.grow(1.5), Color(red, 0.28))
		draw_rect(stamp, red)
		draw_rect(stamp.grow(-2.2), Color("f5dc9c", 0.78), false, 1.1)
		var han: String = Data.GRADES[result.grade][1]
		var px := int(size.x * 0.085)
		var w := font.get_string_size(han, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		draw_string(font, at + Vector2(size.x * 0.1 - w / 2, size.x * 0.13), han, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color("fbe3b0"))

## Handcrafted imperial yellow mulberry talisman paper (撒金黄符) with fiber grain, gold leaf flecks & cloud corners.
func _paper() -> void:
	var base := Color("e2b648")
	var edge_col := Color("b67824")
	var ink_border := Color("9a4218")
	draw_rect(Rect2(Vector2.ZERO, size), base)

	# Warm aged parchment radial warmth & darkened deckled edge vignette
	for i in 5:
		var m := float(i) * size.x * 0.022
		draw_rect(Rect2(Vector2.ZERO, size).grow(-m), Color(edge_col, 0.08 * (1.0 - float(i) / 5.0)), false, size.x * 0.025)
	Art.oval(self, size * 0.5, size * 0.42, Color("f6d67a", 0.22))

	# Organic horizontal & subtle vertical mulberry paper fibers
	for i in 30:
		var y := size.y * (float(i) * 0.0335 + 0.01)
		draw_line(Vector2(0, y), Vector2(size.x, y + size.y * 0.008 * sin(float(i) * 2.7)), Color("c48f2a", 0.24 + 0.14 * sin(float(i) * 1.9)), 1.3)
	for i in 12:
		var x := size.x * (float(i) * 0.084 + 0.03)
		draw_line(Vector2(x, 0), Vector2(x + size.x * 0.012 * cos(float(i) * 2.1), size.y), Color("c48f2a", 0.10), 1.0)

	# Scattered gold-leaf flecks (撒金笺)
	for i in 22:
		var fx := fmod(sin(float(i) * 12.9898) * 43758.5453, 1.0)
		var fy := fmod(sin(float(i) * 78.233 + 1.3) * 43758.5453, 1.0)
		var p := Vector2(absf(fx) * 0.86 + 0.07, absf(fy) * 0.90 + 0.05) * size
		var sz := size.x * (0.010 + float(i % 3) * 0.004)
		draw_rect(Rect2(p, Vector2(sz, sz * 0.65)), Color("fff0a8", 0.36 + float(i % 2) * 0.16))

	# Double cinnabar-ochre talisman border with Daoist scroll corner brackets
	var outer := Rect2(Vector2.ZERO, size).grow(-size.x * 0.036)
	var inner := Rect2(Vector2.ZERO, size).grow(-size.x * 0.058)
	draw_rect(outer, Color(ink_border, 0.82), false, 2.2)
	draw_rect(inner, Color(ink_border, 0.52), false, 1.1)
	var br := size.x * 0.068
	for sx: float in [1.0, -1.0]:
		for sy: float in [1.0, -1.0]:
			var cx := inner.position.x if sx > 0 else inner.end.x
			var cy := inner.position.y if sy > 0 else inner.end.y
			draw_line(Vector2(cx, cy + sy * br), Vector2(cx + sx * br, cy + sy * br), Color(ink_border, 0.65), 1.2)
			draw_line(Vector2(cx + sx * br, cy), Vector2(cx + sx * br, cy + sy * br), Color(ink_border, 0.65), 1.2)
			draw_circle(Vector2(cx + sx * br * 0.5, cy + sy * br * 0.5), size.x * 0.011, Color("b8381c", 0.68))

	# Symbolic Daoist Triple-Star header (三清点, purely geometric dots, zero text)
	var hy := inner.position.y + size.x * 0.030
	for dx: float in [-0.14, 0.0, 0.14]:
		draw_circle(Vector2(size.x * (0.5 + dx), hy), size.x * (0.013 if dx == 0.0 else 0.010), Color("a8341c", 0.62))
	draw_line(Vector2(size.x * 0.24, hy + size.x * 0.026), Vector2(size.x * 0.76, hy + size.x * 0.026), Color(ink_border, 0.42), 1.1)
