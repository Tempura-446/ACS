class_name ChartSeal
extends Control
## A mountain guarding formation as its chart draws it: a ring on old paper, its pillars, and in the middle what it does.

var kind := "plain"
var ink := Look.GOLD
var torn := false

static func make(c: Dictionary, tint: Color, px := Vector2(84, 76)) -> ChartSeal:
	var s := ChartSeal.new()
	s.kind = c.kind
	s.ink = tint
	s.torn = c.get("whole", 1) == 0 and Charts.KINDS[c.kind].tier > 0
	s.custom_minimum_size = px
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return s

func _ready() -> void: resized.connect(queue_redraw)

func _draw() -> void:
	var m := size / 2.0
	var r := minf(size.x, size.y) / 2.0 - 3.0
	var w := maxf(1.3, r / 26.0)
	var el: Color = Look.EL[Charts.KINDS[kind].el]
	draw_circle(m, r + 2.0, ink.darkened(0.25))
	draw_circle(m, r, Color("e9dcbc"))
	draw_circle(m, r * 0.97, Color("d9c79d"), false, w * 2.0, true)
	var dark := Color("3a2418")
	draw_arc(m, r * 0.86, 0, TAU, 40, dark, w, true)
	draw_arc(m, r * 0.66, 0, TAU, 36, Color(dark, 0.6), w, true)
	# The eight trigrams between the two rings.
	for i in 8:
		var a := i * TAU / 8.0 + PI / 8.0
		var out := Vector2.from_angle(a)
		var side := out.orthogonal() * r * 0.09
		for j in 3:
			var at := m + out * r * (0.71 + j * 0.05)
			if (i * 5 + 3) >> j & 1: draw_line(at - side, at + side, dark, w, true)
			else:
				draw_line(at - side, at - side * 0.25, dark, w, true)
				draw_line(at + side * 0.25, at + side, dark, w, true)
	# More pillars, the higher the tier.
	var n: int = 4 + Charts.KINDS[kind].tier * 2
	for i in n:
		var at := m + Vector2.from_angle(-PI / 2 + i * TAU / n) * r * 0.86
		draw_circle(at, r * 0.085, dark)
		draw_circle(at, r * 0.055, el.lightened(0.15))
	_heart(m, r * 0.52, w * 1.4, el.darkened(0.22), dark)
	if torn:
		var rip := PackedVector2Array([m + Vector2(r * 0.25, -r * 1.05), m + Vector2(r * 0.4, -r * 0.62), m + Vector2(r * 0.55, -r * 0.7), m + Vector2(r * 0.62, -r * 0.36), m + Vector2(r * 0.8, -r * 0.4), m + Vector2(r * 1.06, -r * 0.1), m + Vector2(r * 1.06, -r * 1.05)])
		# Only what lies on the paper itself is gone.
		var disc := PackedVector2Array()
		for i in 48: disc.append(m + Vector2.from_angle(i * TAU / 48) * (r + 3.0))
		for bit: PackedVector2Array in Geometry2D.intersect_polygons(rip, disc):
			draw_colored_polygon(bit, Color("4a2320"))
			draw_polyline(rip.slice(0, 6), Color("8a6a42"), w * 1.2, true)

func _sword(at: Vector2, way: Vector2, long: float, w: float, c: Color) -> void:
	var s := way.orthogonal() * long * 0.09
	draw_colored_polygon(PackedVector2Array([at + way * long * 0.5, at + way * long * 0.36 + s, at - way * long * 0.24 + s, at - way * long * 0.24 - s, at + way * long * 0.36 - s]), c)
	draw_line(at - way * long * 0.24 - s * 2.4, at - way * long * 0.24 + s * 2.4, c, w * 1.3, true)
	draw_line(at - way * long * 0.24, at - way * long * 0.48, c, w * 1.3, true)

func _bolt(at: Vector2, long: float, c: Color) -> void:
	draw_colored_polygon(PackedVector2Array([at + Vector2(0.12, -0.5) * long, at + Vector2(-0.24, 0.08) * long, at + Vector2(-0.02, 0.08) * long, at + Vector2(-0.12, 0.5) * long, at + Vector2(0.24, -0.1) * long, at + Vector2(0.02, -0.1) * long]), c)

func _heart(m: Vector2, r: float, w: float, c: Color, dark: Color) -> void:
	match kind:
		"mist":
			for i in 3:
				var y := m.y + (i - 1) * r * 0.55
				for j in 3: draw_arc(Vector2(m.x + (j - 1) * r * 0.5 + (i % 2) * r * 0.2, y), r * 0.3, PI, TAU, 10, c, w * 1.4, true)
		"ridge":
			for x: Array in [[-0.45, 0.75], [0.45, 0.8], [0.0, 1.25]]:
				var foot := m + Vector2(x[0] * r, r * 0.62)
				draw_colored_polygon(PackedVector2Array([foot + Vector2(-r * 0.5, 0), foot + Vector2(0, -r * x[1]), foot + Vector2(r * 0.5, 0)]), c if x[1] > 1.0 else c.lightened(0.2))
		"spring":
			draw_line(m + Vector2(0, r * 0.8), m + Vector2(0, -r * 0.4), dark, w * 1.4, true)
			for i in 5:
				var a := -PI / 2 + (i - 2) * 0.62
				var tip := m + Vector2(0, r * 0.1) + Vector2.from_angle(a) * r * 0.85
				draw_line(m + Vector2(0, r * 0.1), tip, dark, w, true)
				draw_circle(tip, r * 0.2, c)
		"swords": for i in 6: _sword(m + Vector2.from_angle(i * TAU / 6) * r * 0.55, Vector2.from_angle(i * TAU / 6), r * 0.85, w, c.darkened(0.35))
		"mirror":
			draw_circle(m, r * 0.72, c)
			draw_circle(m, r * 0.52, Color("eaf4fa"))
			draw_arc(m, r * 0.36, PI * 1.05, PI * 1.6, 10, c, w * 1.5, true)
			for i in 8: draw_circle(m + Vector2.from_angle(i * TAU / 8) * r * 0.88, r * 0.08, dark)
		"flame":
			for x: Array in [[-0.4, 0.8], [0.4, 0.8], [0.0, 1.35]]:
				var foot := m + Vector2(x[0] * r, r * 0.55)
				draw_circle(foot, r * 0.3, c)
				draw_colored_polygon(PackedVector2Array([foot + Vector2(-r * 0.29, -r * 0.05), foot + Vector2(r * 0.08, -r * x[1]), foot + Vector2(r * 0.29, -r * 0.05)]), c)
			draw_circle(m + Vector2(0, r * 0.5), r * 0.16, Color("f6cf6a"))
		"wheel":
			var five := ["wood", "fire", "earth", "metal", "water"]
			for i in 5: draw_line(m + Vector2.from_angle(-PI / 2 + i * TAU / 5) * r * 0.7, m + Vector2.from_angle(-PI / 2 + (i + 2) * TAU / 5) * r * 0.7, dark, w, true)
			for i in 5: draw_circle(m + Vector2.from_angle(-PI / 2 + i * TAU / 5) * r * 0.7, r * 0.24, Look.EL[five[i]].darkened(0.15))
		"stars":
			var dip: Array = [Vector2(-0.85, -0.5), Vector2(-0.45, -0.55), Vector2(-0.15, -0.3), Vector2(0.15, 0.0), Vector2(0.2, 0.45), Vector2(0.75, 0.5), Vector2(0.8, 0.05)]
			for i in dip.size():
				if i: draw_line(m + dip[i - 1] * r, m + dip[i] * r, dark, w, true)
			draw_line(m + dip[6] * r, m + dip[3] * r, dark, w, true)
			for p: Vector2 in dip: draw_circle(m + p * r, r * 0.13, c)
		"dragon":
			var body := PackedVector2Array()
			for i in 25:
				var t := i / 24.0
				body.append(m + Vector2(sin(t * TAU * 1.1) * r * 0.55, lerpf(-0.8, 0.8, t) * r))
			draw_polyline(body, dark, w * 5.0, true)
			draw_polyline(body, c, w * 3.0, true)
			draw_circle(body[0], r * 0.2, dark)
			draw_line(body[0], body[0] + Vector2(-0.3, -0.25) * r, dark, w * 1.2, true)
			draw_line(body[0], body[0] + Vector2(0.3, -0.25) * r, dark, w * 1.2, true)
		"thunder":
			_bolt(m, r * 1.7, c)
			_bolt(m + Vector2(-r * 0.6, r * 0.05), r * 0.9, c.lightened(0.15))
			_bolt(m + Vector2(r * 0.6, -r * 0.05), r * 0.9, c.lightened(0.15))
		"primal":
			draw_circle(m, r * 0.8, dark)
			var half := PackedVector2Array()
			for i in 17: half.append(m + Vector2.from_angle(-PI / 2 + i * PI / 16) * r * 0.8)
			draw_colored_polygon(half, c.lightened(0.45))
			draw_circle(m + Vector2(0, -r * 0.4), r * 0.4, c.lightened(0.45))
			draw_circle(m + Vector2(0, r * 0.4), r * 0.4, dark)
			draw_circle(m + Vector2(0, -r * 0.4), r * 0.12, dark)
			draw_circle(m + Vector2(0, r * 0.4), r * 0.12, c.lightened(0.45))
		"void":
			for i in 5: draw_arc(m, r * (0.3 + i * 0.13), i * 0.9, i * 0.9 + 3.6, 16, Color(dark, 0.55), w, true)
			_sword(m, Vector2.UP, r * 1.9, w, c.darkened(0.4))
		_:
			draw_arc(m, r * 0.6, 0, TAU, 28, c, w * 1.6, true)
			draw_circle(m, r * 0.2, c)
