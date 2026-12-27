class_name TeachersView
extends Control
## Who taught whom, one row for each generation, the founder at the top. Touch a face to see that person.

signal picked(id: int)
const HIGH := 116.0
const MOST := 7
var g: Dictionary
var _rows: Array = []
var _at := {}

static func make(g_: Dictionary, line: int) -> TeachersView:
	var t := TeachersView.new()
	t.g = g_
	var by := {}
	for e: Dictionary in g_.lineage.book.values(): if e.line == line: by[e.gen] = by.get(e.gen, []) + [e]
	var gens: Array = by.keys()
	gens.sort()
	# A long line shows its founder and the last generations.
	if gens.size() > 5: gens = [gens[0]] + gens.slice(-4)
	for n: int in gens:
		var r: Array = by[n]
		r.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.master > b.master or a.master == b.master and a.id < b.id)
		if r.size() > MOST:
			r.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.end < b.end)
			r = r.slice(0, MOST)
		t._rows.append(r)
	t.custom_minimum_size = Vector2(320, t._rows.size() * HIGH)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return t

func _ready() -> void:
	for r: Array in _rows: for e: Dictionary in r:
		var p: Portrait = Portrait.make(e.face, 44)
		if e.end: p.modulate = Color(0.62, 0.6, 0.6)
		p.set_meta("id", e.id)
		add_child(p)
	resized.connect(_lay)
	_lay()

func _lay() -> void:
	_at = {}
	for y in _rows.size(): for x in _rows[y].size(): _at[_rows[y][x].id] = Vector2(size.x * (x + 0.5) / _rows[y].size(), y * HIGH + 34)
	for c: Control in get_children():
		c.size = c.custom_minimum_size
		c.position = _at[c.get_meta("id")] - c.size / 2
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	for k: int in _at:
		if absf(_at[k].x - e.position.x) > 26 or absf(_at[k].y - e.position.y) > 44: continue
		picked.emit(k)
		accept_event()
		return

func _draw() -> void:
	var font := get_theme_default_font()
	for r: Array in _rows: for e: Dictionary in r:
		if _at.has(e.master):
			var a: Vector2 = _at[e.master] + Vector2(0, 62)
			var b: Vector2 = _at[e.id] - Vector2(0, 24)
			draw_polyline(PackedVector2Array([a, Vector2(a.x, (a.y + b.y) / 2), Vector2(b.x, (a.y + b.y) / 2), b]), Color(TiesPage.TONE.teach), 2, true)
	for r: Array in _rows: for e: Dictionary in r:
		var name: String = "You" if Lineage.is_me(g, e.id) else e.name.get_slice(" ", 1) if e.name.contains(" ") else e.name
		for l: Array in [[name, 43, 15, Look.TEXT], [Lineage.MANNERS[e.manner].han if e.manner else "", 60, 15, Look.GOLD]]:
			var s: String = Zh.of(l[0])
			var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, l[2]).x
			draw_string_outline(font, _at[e.id] + Vector2(-w / 2, l[1]), s, HORIZONTAL_ALIGNMENT_LEFT, -1, l[2], 5, Look.LACQUER)
			draw_string(font, _at[e.id] + Vector2(-w / 2, l[1]), s, HORIZONTAL_ALIGNMENT_LEFT, -1, l[2], l[3])
