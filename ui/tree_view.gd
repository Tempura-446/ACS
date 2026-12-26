class_name TreeView
extends Control
## A family in five rows, oldest at the top. Touch a face to see the family from there.

signal picked(id: int)
const HIGH := 128.0
const MOST := 6
var g: Dictionary
var id := -1
var rows: Array = []
var _at := {}

static func make(g_: Dictionary, id_: int) -> TreeView:
	var t := TreeView.new()
	t.g = g_
	t.id = id_
	t.rows = Kin.tree(g_, id_).filter(func(r: Array) -> bool: return not r.is_empty()).map(func(r: Array) -> Array: return _trim(r, id_))
	t.custom_minimum_size = Vector2(320, t.rows.size() * HIGH)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return t

## Never leaves out the person the tree is about.
static func _trim(r: Array, keep: int) -> Array:
	if r.size() <= MOST: return r
	var i := maxi(0, r.find(keep) - 2)
	return r.slice(mini(i, r.size() - MOST), mini(i, r.size() - MOST) + MOST)

func _ready() -> void:
	for r: Array in rows: for k: int in r:
		var p: Portrait = Portrait.make(Kin.entry(g, k).face, 50 if k == id else 42)
		if Kin.entry(g, k).end: p.modulate = Color(0.62, 0.6, 0.6)
		p.set_meta("id", k)
		add_child(p)
	resized.connect(_lay)
	_lay()

func _lay() -> void:
	_at = {}
	for y in rows.size(): for x in rows[y].size(): _at[rows[y][x]] = Vector2(size.x * (x + 0.5) / rows[y].size(), y * HIGH + 36)
	for c: Control in get_children():
		c.size = c.custom_minimum_size
		c.position = _at[c.get_meta("id")] - c.size / 2
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	for k: int in _at:
		if absf(_at[k].x - e.position.x) > 30 or absf(_at[k].y - e.position.y) > 44: continue
		picked.emit(k)
		accept_event()
		return

func _draw() -> void:
	var font := get_theme_default_font()
	for k: int in _at:
		for w: int in Kin.partners(g, k): if _at.has(w) and w > k and _at[w].y == _at[k].y: draw_line(_at[k], _at[w], Color(TiesPage.TONE.love), 3, true)
		var up: Array = Kin.entry(g, k).parents.filter(func(p: int) -> bool: return _at.has(p) and _at[p].y < _at[k].y)
		if up.is_empty(): continue
		var x := 0.0
		for p: int in up: x += _at[p].x / up.size()
		var from := Vector2(x, _at[up[0]].y + 72)
		var bend: float = _at[k].y - 32
		for p: int in up: draw_polyline(PackedVector2Array([Vector2(_at[p].x, from.y - 6), Vector2(_at[p].x, from.y + 4), Vector2(x, from.y + 4)]), Look.LINE, 2, true)
		draw_polyline(PackedVector2Array([Vector2(x, from.y + 4), Vector2(x, bend), Vector2(_at[k].x, bend), Vector2(_at[k].x, _at[k].y - 20)]), Look.LINE, 2, true)
	for k: int in _at:
		var e := Kin.entry(g, k)
		if k == id: draw_rect(Rect2(_at[k] - Vector2(28, 34), Vector2(56, 68)), Look.GOLD, false, 2)
		for l: Array in [["You" if k == Kin.ME else e.name.get_slice(" ", 1), 47, 15, Look.GOLD if k == id else Look.TEXT], ["" if k == Kin.ME else Kin.years(g, e), 61, 13, Look.MUTED]]:
			l[0] = Zh.of(l[0])
			var w := font.get_string_size(l[0], HORIZONTAL_ALIGNMENT_LEFT, -1, l[2]).x
			draw_string_outline(font, _at[k] + Vector2(-w / 2, l[1]), l[0], HORIZONTAL_ALIGNMENT_LEFT, -1, l[2], 5, Look.LACQUER)
			draw_string(font, _at[k] + Vector2(-w / 2, l[1]), l[0], HORIZONTAL_ALIGNMENT_LEFT, -1, l[2], l[3])
