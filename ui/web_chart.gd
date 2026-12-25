class_name WebChart
extends Control
## A web with one spoke for each value, and someone sitting in the middle of it.

signal picked(i: int)
var names: Array = []
var values: Array = []
var colors: Array = []
var most := 20.0
var even := 0.0  ## where an ordinary person stands, drawn as a brighter ring
var fill := Color("ff9a2e")
var rival: Array = []  ## a second person laid over the first
const COOL := Color("5fb8e8")

static func make(px: Vector2, names_: Array, values_: Array, most_: float, even_ := 0.0, colors_ := []) -> WebChart:
	var w := WebChart.new()
	w.custom_minimum_size = px
	w.names = names_
	w.values = values_
	w.most = most_
	w.even = even_
	w.colors = colors_
	w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return w

func _spoke(i: int) -> Vector2:
	return Vector2.from_angle(-PI / 2 + i * TAU / values.size())

func _hub() -> Vector2:
	return size / 2 + Vector2(0, 4 if values.size() % 2 == 0 else 9)

func _reach() -> float:
	return minf(size.x / 2 - 26, size.y / 2 - 30)

func _ring(r: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in values.size() + 1: out.append(_hub() + _spoke(i % values.size()) * r)
	return out

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	var way: Vector2 = e.position - _hub()
	if way.length() < 8: return
	var best := 0
	for i in values.size(): if _spoke(i).dot(way) > _spoke(best).dot(way): best = i
	picked.emit(best)
	accept_event()

func _draw() -> void:
	var hub := _hub()
	var r := _reach()
	draw_colored_polygon(_ring(r).slice(0, values.size()), Color("241213"))
	# Someone in meditation, only just there.
	var k := r / 80.0
	var ghost := Color(Look.LINE, 0.2)
	Art.oval(self, hub + Vector2(0, -36) * k, Vector2(11, 13) * k, ghost)
	draw_circle(hub + Vector2(0, -52) * k, 5 * k, ghost)
	Painter.shape(self, [hub + Vector2(0, -24) * k, hub + Vector2(20, -14) * k, hub + Vector2(27, 14) * k, hub + Vector2(46, 30) * k, hub + Vector2(30, 42) * k, hub + Vector2(-30, 42) * k, hub + Vector2(-46, 30) * k, hub + Vector2(-27, 14) * k, hub + Vector2(-20, -14) * k], ghost)
	for i in range(1, 5): draw_polyline(_ring(r * i / 4.0), Color(Look.LINE, 0.95 if i == 4 else 0.32), 2.0 if i == 4 else 1.0, true)
	for i in values.size(): draw_line(hub, hub + _spoke(i) * r, Color(Look.LINE, 0.32), 1, true)
	if even: draw_polyline(_ring(r * even / most), Color(Look.TEXT, 0.4), 1.2, true)
	var pts := PackedVector2Array()
	for i in values.size(): pts.append(hub + _spoke(i) * r * clampf(values[i] / most, 0.06, 1.0))
	for i in values.size():
		var j := (i + 1) % values.size()
		var a: Color = colors[i] if colors else fill
		var b: Color = colors[j] if colors else fill
		draw_primitive(PackedVector2Array([hub, pts[i], pts[j]]), PackedColorArray([Color(a.lerp(b, 0.5).darkened(0.35), 0.75), Color(a, 0.85), Color(b, 0.85)]), PackedVector2Array())
	pts.append(pts[0])
	draw_polyline(pts, Color("ffe0a0"), 2, true)
	if rival:
		var other := PackedVector2Array()
		for i in rival.size(): other.append(hub + _spoke(i) * r * clampf(rival[i] / most, 0.06, 1.0))
		draw_colored_polygon(other, Color(COOL, 0.3))
		other.append(other[0])
		draw_polyline(other, COOL, 2.4, true)
	var font := get_theme_default_font()
	for i in values.size():
		draw_circle(pts[i], 3.4, Color("ffe0a0"), true, -1, true)
		var c: Color = colors[i] if colors else Look.GOLD
		var way := _spoke(i)
		var at := hub + way * (r + 15)
		var name_ := Zh.of(names[i])
		var num := str(roundi(values[i])) + (" / %d" % roundi(rival[i]) if rival else "")
		var wn := font.get_string_size(name_, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		var wv := font.get_string_size(num, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		var wide := maxf(wn, wv)
		at.x = clampf(at.x + way.x * wide * 0.3, wide / 2 + 1, size.x - wide / 2 - 1)
		if absf(way.x) < 0.1:
			# Top and bottom: name and number side by side.
			var all := wn + 5 + wv
			at.y += 5 if way.y > 0 else 4
			_put(font, Vector2(at.x - all / 2, at.y), name_, 15, c)
			_put(font, Vector2(at.x - all / 2 + wn + 5, at.y), num, 17, Look.TEXT)
		else:
			_put(font, at + Vector2(-wn / 2, 0), name_, 15, c)
			_put(font, at + Vector2(-wv / 2, 17), num, 17, Look.TEXT)

func _put(font: Font, at: Vector2, text: String, px: int, c: Color) -> void:
	draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 6, Look.INK)
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, c)
