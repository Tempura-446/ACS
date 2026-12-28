class_name FormSketch
extends Control
## A formation seen from above, as a manual draws it: a dot for everyone, a line for every link. The front is up.

var form := ""
var many := 9
var ink := Look.GOLD

static func make(k: String, c: Color, n := 0, size_ := 84.0) -> FormSketch:
	var s := FormSketch.new()
	s.form = k
	s.ink = c
	s.many = n if n else (49 if k == "grand" else clampi(Forms.LIST[k].squad, Forms.LIST[k].need, 28 if k == "stars" else 9))
	s.custom_minimum_size = Vector2(size_, size_)
	s.size_flags_horizontal = Control.SIZE_SHRINK_END
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return s

func _draw() -> void:
	var at := PackedVector2Array()
	for i in many: at.append(Zhen.spot(form, i, many, Vector2.UP))
	var box := Rect2(at[0], Vector2.ZERO)
	for p in at: box = box.expand(p)
	var big := minf(size.x, size.y)
	var z := minf((big - 14) / maxf(1.0, maxf(box.size.x, box.size.y)), big * 0.19)
	for i in many: at[i] = size / 2 + (at[i] - box.get_center()) * z
	for l: Array in Zhen.links(form, many): draw_line(at[l[0]], at[l[1]], Color(ink, 0.5), 1.6, true)
	for i in many: draw_circle(at[i], (4.4 if i == 0 else 3.2) * (0.6 if many > 30 else 1.0) * clampf(big / 84.0, 0.8, 1.4), ink.lightened(0.3) if i == 0 else ink, true, -1, true)
