class_name TreeView
extends Control
## A family in five rows (宗族谱), rendered as an heirloom lacquer-and-gold kinship scroll,
## oldest at the top. Touch a face to view the family from that person.

signal picked(id: int)
const HIGH := 128.0
const MOST := 6
const PAD_TOP := 22.0
const PAD_BOT := 16.0

var g: Dictionary
var id := -1
var rows: Array = []
var _at := {}
var _px_by_id := {}
var _pitch_by_id := {}

static func make(g_: Dictionary, id_: int) -> TreeView:
	var t := TreeView.new()
	t.g = g_
	t.id = id_
	t.rows = Kin.tree(g_, id_).filter(func(r: Array) -> bool: return not r.is_empty()).map(func(r: Array) -> Array: return _trim(r, id_))
	t.custom_minimum_size = Vector2(320, PAD_TOP + maxf(1.0, float(t.rows.size())) * HIGH + PAD_BOT)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return t

## Never leaves out the person the tree is about.
static func _trim(r: Array, keep: int) -> Array:
	if r.size() <= MOST:
		return r
	var i := maxi(0, r.find(keep) - 2)
	return r.slice(mini(i, r.size() - MOST), mini(i, r.size() - MOST) + MOST)

func _ready() -> void:
	for r: Array in rows:
		for k: int in r:
			var p: Portrait = Portrait.make(Kin.entry(g, k).face, 48 if k == id else 42)
			if Kin.entry(g, k).end:
				p.modulate = Color(0.62, 0.6, 0.62)
			p.set_meta("id", k)
			add_child(p)
	resized.connect(_lay)
	_lay()

func _lay() -> void:
	_at = {}
	_px_by_id = {}
	_pitch_by_id = {}
	var inner_x := 12.0
	var inner_w := maxf(120.0, size.x - inner_x * 2.0)
	for y in rows.size():
		var count: int = rows[y].size()
		var pitch := inner_w / float(maxi(1, count))
		for x in count:
			var kid: int = rows[y][x]
			var base_px := 48.0 if kid == id else 42.0
			var px := clampf(pitch - 10.0, 32.0, base_px)
			_at[kid] = Vector2(inner_x + inner_w * (float(x) + 0.5) / float(count), PAD_TOP + float(y) * HIGH + 38.0)
			_px_by_id[kid] = px
			_pitch_by_id[kid] = pitch
	for c: Control in get_children():
		var cid: int = c.get_meta("id")
		var px: float = float(_px_by_id.get(cid, 42.0))
		c.custom_minimum_size = Vector2(px, px * 1.25)
		c.size = c.custom_minimum_size
		c.position = _at[cid] - c.size * 0.5
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		return
	var best := -1
	var best_dist := INF
	for k: int in _at:
		var pitch: float = float(_pitch_by_id.get(k, 56.0))
		var rx := minf(30.0, pitch * 0.5)
		var dx := absf(_at[k].x - e.position.x)
		var dy := absf(_at[k].y - e.position.y)
		if dx > rx or dy > 46.0:
			continue
		var d2 := dx * dx + dy * dy
		if d2 < best_dist:
			best_dist = d2
			best = k
	if best != -1:
		picked.emit(best)
		accept_event()

func _draw() -> void:
	if size.x < 24.0 or size.y < 24.0:
		return
	var font := get_theme_default_font()
	_draw_scroll_frame()
	_draw_ties()
	for k: int in _at:
		_draw_member(font, k)

func _draw_scroll_frame() -> void:
	var outer := Rect2(Vector2.ZERO, size)
	draw_rect(outer, Look.INK.lerp(Look.LACQUER, 0.45))
	draw_rect(outer.grow(-3.0), Look.LACQUER.darkened(0.18))
	# Top & bottom lacquered wood scroll rollers with bronze end-caps.
	for ry: float in [0.0, size.y - 6.0]:
		draw_rect(Rect2(0.0, ry, size.x, 6.0), Color("4a2417"))
		draw_line(Vector2(0.0, ry + 1.0), Vector2(size.x, ry + 1.0), Color("8c5732"), 1.0)
		draw_rect(Rect2(0.0, ry, 10.0, 6.0), Look.LINE)
		draw_rect(Rect2(size.x - 10.0, ry, 10.0, 6.0), Look.LINE)
	draw_rect(Rect2(4.0, 8.0, size.x - 8.0, size.y - 16.0), Look.LINE, false, 1.5)
	draw_rect(Rect2(8.0, 12.0, size.x - 16.0, size.y - 24.0), Color(Look.GOLD, 0.35), false, 1.0)
	var corners := [
		[Vector2(8.0, 12.0), Vector2(1.0, 1.0)],
		[Vector2(size.x - 8.0, 12.0), Vector2(-1.0, 1.0)],
		[Vector2(8.0, size.y - 12.0), Vector2(1.0, -1.0)],
		[Vector2(size.x - 8.0, size.y - 12.0), Vector2(-1.0, -1.0)],
	]
	for c: Array in corners:
		var p: Vector2 = c[0]
		var s: Vector2 = c[1]
		draw_polyline(PackedVector2Array([
			p + Vector2(s.x * 12.0, 0.0), p, p + Vector2(0.0, s.y * 12.0),
		]), Look.GOLD, 1.6)
		draw_circle(p + Vector2(s.x * 5.0, s.y * 5.0), 1.5, Color(Look.GOLD, 0.7))
	for row_i in rows.size():
		var band_top := PAD_TOP + float(row_i) * HIGH - 4.0
		if row_i % 2 == 1:
			draw_rect(Rect2(10.0, band_top, size.x - 20.0, HIGH), Color(Look.RAISED, 0.14))
		if row_i > 0:
			draw_line(Vector2(18.0, band_top), Vector2(size.x - 18.0, band_top), Color(Look.LINE, 0.22), 1.0)

func _draw_ties() -> void:
	# 1. Crimson-gold marriage silk threads (红线) with central knot medallion.
	var love_col := Color(TiesPage.TONE.love)
	for k: int in _at:
		for w: int in Kin.partners(g, k):
			if _at.has(w) and w > k and absf(_at[w].y - _at[k].y) < 1.0:
				var a: Vector2 = _at[k]
				var b: Vector2 = _at[w]
				draw_line(a, b, Look.INK, 5.2, true)
				draw_line(a, b, love_col, 2.4, true)
				var mid := a.lerp(b, 0.5)
				var knot := PackedVector2Array([
					mid + Vector2(0, -4.0), mid + Vector2(4.0, 0),
					mid + Vector2(0, 4.0), mid + Vector2(-4.0, 0),
				])
				draw_colored_polygon(knot, love_col.lightened(0.15))
				draw_polyline(knot + PackedVector2Array([knot[0]]), Look.GOLD, 1.0)
	# 2. Two-pass descent branches (ink casing first, then weathered bronze for deceased, gold for living).
	var dead_paths: Array = []
	var live_paths: Array = []
	for k: int in _at:
		var child_e := Kin.entry(g, k)
		var up: Array = child_e.parents.filter(func(p: int) -> bool: return _at.has(p) and _at[p].y < _at[k].y)
		if up.is_empty():
			continue
		var x := 0.0
		var any_alive := not bool(child_e.end)
		for p: int in up:
			x += float(_at[p].x) / float(up.size())
			if not bool(Kin.entry(g, p).end):
				any_alive = true
		var from := Vector2(x, float(_at[up[0]].y) + 72.0)
		var cpx: float = float(_px_by_id.get(k, 42.0))
		var top_y: float = float(_at[k].y) - cpx * 0.625 - 4.5
		var bend := (from.y + 4.0 + top_y) * 0.5
		var bucket: Array = live_paths if any_alive else dead_paths
		for p: int in up:
			bucket.append(PackedVector2Array([
				Vector2(_at[p].x, from.y - 4.0),
				Vector2(_at[p].x, from.y + 4.0),
				Vector2(x, from.y + 4.0),
			]))
		bucket.append(PackedVector2Array([
			Vector2(x, from.y + 4.0),
			Vector2(x, bend),
			Vector2(_at[k].x, bend),
			Vector2(_at[k].x, top_y),
		]))
	for pts: PackedVector2Array in dead_paths + live_paths:
		draw_polyline(pts, Look.INK, 4.4, true)
	for pair: Array in [[dead_paths, Color("7d6f5d")], [live_paths, Color("d8b25a")]]:
		var paths: Array = pair[0]
		var col: Color = pair[1]
		for pts: PackedVector2Array in paths:
			draw_polyline(pts, col, 2.0, true)

func _draw_member(font: Font, k: int) -> void:
	var at: Vector2 = _at[k]
	var e := Kin.entry(g, k)
	var px: float = float(_px_by_id.get(k, 42.0))
	var pitch: float = float(_pitch_by_id.get(k, 64.0))
	var gone := bool(e.end)
	var is_focus := k == id
	var is_me := k == Kin.ME
	var half := Vector2(px * 0.5, px * 0.625)
	var frame := Rect2(at - half - Vector2(3.0, 3.0), half * 2.0 + Vector2(6.0, 6.0))
	if is_focus:
		var halo_r := maxf(half.x, half.y) + 6.0
		draw_circle(at, halo_r + 1.5, Color(Look.GOLD, 0.12 if not gone else 0.05))
		draw_arc(at, halo_r, 0.0, TAU, 36, Color(Look.GOLD, 0.52 if not gone else 0.25), 1.4, true)
	draw_rect(Rect2(frame.position + Vector2(2.0, 2.5), frame.size), Color(0.0, 0.0, 0.0, 0.36))
	draw_rect(frame, Look.INK)
	var rim := Look.GOLD if is_focus and not gone else (Color("6e6760") if gone else Look.LINE)
	draw_rect(frame, rim, false, 2.0 if is_focus else 1.4)
	if is_me:
		draw_rect(frame.grow(2.2), Color(Look.EL.wood as Color, 0.65), false, 1.2)
	var name_sz := 12 if pitch < 52.0 else 14
	var raw_name: String = "You" if is_me else (e.name.get_slice(" ", 1) if e.name.contains(" ") else e.name)
	var years_txt: String = "" if is_me else Kin.years(g, e)
	var lines := [
		[Zh.of(raw_name), 47.0, name_sz, Look.GOLD if (is_focus or is_me) else (Look.MUTED if gone else Look.TEXT)],
		[Zh.of(years_txt), 61.0, 12, Look.MUTED],
	]
	for l: Array in lines:
		var s: String = l[0]
		if s == "":
			continue
		var dy: float = l[1]
		var fsz: int = l[2]
		var col: Color = l[3]
		var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
		draw_string_outline(font, at + Vector2(-w * 0.5, dy), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, 5, Look.INK)
		draw_string(font, at + Vector2(-w * 0.5, dy), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, col)
