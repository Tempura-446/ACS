class_name LawTree
extends Control
## The tree of one law: two branches out of one root, and a crown over both. Marks that are set burn in the law's colour.

signal picked(k: String)
const AT := {"a1": Vector2(0.2, 0.75), "a2": Vector2(0.17, 0.48), "a3": Vector2(0.2, 0.21), "b1": Vector2(0.8, 0.75), "b2": Vector2(0.83, 0.48), "b3": Vector2(0.8, 0.21), "z": Vector2(0.5, 0.1)}
const R := 21.0
var d: Dictionary
var on := ""

static func make(d_: Dictionary, on_: String) -> LawTree:
	var t := LawTree.new()
	t.d = d_
	t.on = on_
	t.custom_minimum_size = Vector2(300, 350)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return t

func _at(k: String) -> Vector2:
	return Vector2(size.x * 0.5, size.y - 40) if k == "" else AT[k] * size

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	for k: String in Laws.ORDER:
		if _at(k).distance_to(e.position) > 40: continue
		picked.emit(k)
		accept_event()
		return

func _branch(a: String, b: String, col: Color) -> void:
	var from := _at(a)
	var to := _at(b)
	var pts := PackedVector2Array()
	var lean := Vector2(0, -50) if a == "" else (to - from).orthogonal() * 0.12 * (1 if a.begins_with("a") else -1)
	for i in 15: pts.append(from.lerp(to, i / 14.0) + lean * sin(i / 14.0 * PI) * 0.6)
	var set_: bool = d.tree.has(b)
	draw_polyline(pts, Color(col, 0.95) if set_ else Color(Look.LINE, 0.35), 6.0 if set_ else 3.0, true)

func _draw() -> void:
	var font := get_theme_default_font()
	var el: String = Data.LAWS[d.law].el
	var col: Color = Look.EL[el]
	for x: Array in [["", "a1"], ["a1", "a2"], ["a2", "a3"], ["a3", "z"], ["", "b1"], ["b1", "b2"], ["b2", "b3"], ["b3", "z"]]: _branch(x[0], x[1], col)
	var root := _at("")
	for i in 4: draw_circle(root, 34 - i * 2, Color(col, 0.1), true, -1, true)
	draw_circle(root, 27, Look.INK, true, -1, true)
	draw_arc(root, 27, 0, TAU, 40, col, 3, true)
	var w := font.get_string_size(Elements.HAN[el], HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x
	draw_string(font, root + Vector2(-w / 2, 10), Elements.HAN[el], HORIZONTAL_ALIGNMENT_LEFT, -1, 28, col)
	for k: String in Laws.ORDER:
		var c := _at(k)
		var r := R + (6 if k == "z" else 0)
		var set_: bool = d.tree.has(k)
		var free := Laws.may(d, k)
		if set_: for i in 4: draw_circle(c, r + 8 - i * 2, Color(col, 0.12), true, -1, true)
		draw_circle(c, r, col.darkened(0.25) if set_ else Look.INK, true, -1, true)
		draw_arc(c, r, 0, TAU, 40, Look.GOLD if free or k == on else (col if set_ else Color(Look.LINE, 0.55)), 3.5 if k == on or free else 2.0, true)
		if k == on: draw_arc(c, r + 5, 0, TAU, 40, Color(Look.GOLD, 0.6), 1.5, true)
		var n: int = Laws.COST[k]
		if set_: draw_polyline(PackedVector2Array([c + Vector2(-8, 0), c + Vector2(-2, 7), c + Vector2(9, -7)]), Look.TEXT, 3.5, true)
		else: for i in n: draw_circle(c + Vector2((i - (n - 1) / 2.0) * 11, 0), 4, Look.GOLD if free else Look.MUTED.darkened(0.25), true, -1, true)
		var wide := 118.0
		var ink: Color = Look.TEXT if set_ or free or k == on else Look.MUTED
		var text := Zh.of(Laws.TREE[d.law][k][0])
		var at := Vector2(clampf(c.x - wide / 2, 0, size.x - wide), c.y + r + 17)
		draw_multiline_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_CENTER, wide, 15, 3, 5, Look.INK)
		draw_multiline_string(font, at, text, HORIZONTAL_ALIGNMENT_CENTER, wide, 15, 3, ink)
