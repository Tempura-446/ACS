class_name TeachersView
extends Control
## Who taught whom (师承谱), rendered as an heirloom lacquer-and-gold lineage scroll,
## one row per generation with the founder crowned at the top. Touch a face to inspect that person.

signal picked(id: int)
const HIGH := 128.0
const MOST := 7
const PAD_TOP := 24.0
const PAD_BOT := 18.0
const HAN_GEN := ["一", "二", "三", "四", "五", "六", "七", "八", "九", "十"]

var g: Dictionary
var _rows: Array = []
var _gen_nums: Array[int] = []
var _skipped := false
var _by_id := {}
var _at := {}
var _px_by_id := {}
var _pitch_by_id := {}

static func make(g_: Dictionary, line: int) -> TeachersView:
	var t := TeachersView.new()
	t.g = g_
	var by := {}
	for e: Dictionary in g_.lineage.book.values():
		if e.line == line:
			by[e.gen] = by.get(e.gen, []) + [e]
	var gens: Array = by.keys()
	gens.sort()
	# A long line shows its founder and the last four generations.
	if gens.size() > 5:
		t._skipped = true
		gens = [gens[0]] + gens.slice(-4)
	for n: int in gens:
		var r: Array = by[n]
		r.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.master > b.master or a.master == b.master and a.id < b.id)
		if r.size() > MOST:
			r.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.end < b.end)
			r = r.slice(0, MOST)
		t._rows.append(r)
		t._gen_nums.append(n)
		for e: Dictionary in r:
			t._by_id[e.id] = e
	t.custom_minimum_size = Vector2(320, PAD_TOP + maxf(1.0, float(t._rows.size())) * HIGH + PAD_BOT)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return t

func _ready() -> void:
	for r: Array in _rows:
		for e: Dictionary in r:
			var p: Portrait = Portrait.make(e.face, 44)
			if e.end:
				p.modulate = Color(0.62, 0.6, 0.62)
			p.set_meta("id", e.id)
			add_child(p)
	resized.connect(_lay)
	_lay()

func _lay() -> void:
	_at = {}
	_px_by_id = {}
	_pitch_by_id = {}
	var inner_x := 12.0
	var inner_w := maxf(120.0, size.x - inner_x * 2.0)
	for y in _rows.size():
		var count: int = _rows[y].size()
		var pitch := inner_w / float(maxi(1, count))
		# Shrink portrait width smoothly on crowded rows (6-7 people on narrow phones) so frames never collide.
		var px := clampf(pitch - 10.0, 32.0, 44.0)
		for x in count:
			var eid: int = _rows[y][x].id
			_at[eid] = Vector2(inner_x + inner_w * (x + 0.5) / float(count), PAD_TOP + y * HIGH + 36.0)
			_px_by_id[eid] = px
			_pitch_by_id[eid] = pitch
	for c: Control in get_children():
		var cid: int = c.get_meta("id")
		var px: float = float(_px_by_id.get(cid, 44.0))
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
		var rx := minf(28.0, pitch * 0.5)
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
	_draw_scroll_frame(font)
	_draw_branches()
	for row_i in _rows.size():
		for e: Dictionary in _rows[row_i]:
			_draw_node(font, e, row_i == 0)

func _draw_scroll_frame(font: Font) -> void:
	var outer := Rect2(Vector2.ZERO, size)
	# Recessed dark-lacquer scroll body with subtle antique parchment warmth.
	draw_rect(outer, Look.INK.lerp(Look.LACQUER, 0.45))
	draw_rect(outer.grow(-3.0), Look.LACQUER.darkened(0.18))
	# Top and bottom lacquered wood scroll rollers with bronze end-caps.
	for ry: float in [0.0, size.y - 6.0]:
		draw_rect(Rect2(0.0, ry, size.x, 6.0), Color("4a2417"))
		draw_line(Vector2(0.0, ry + 1.0), Vector2(size.x, ry + 1.0), Color("8c5732"), 1.0)
		draw_rect(Rect2(0.0, ry, 10.0, 6.0), Look.LINE)
		draw_rect(Rect2(size.x - 10.0, ry, 10.0, 6.0), Look.LINE)
	# Fine antique bronze outer and inner filigree borders.
	draw_rect(Rect2(4.0, 8.0, size.x - 8.0, size.y - 16.0), Look.LINE, false, 1.5)
	draw_rect(Rect2(8.0, 12.0, size.x - 16.0, size.y - 24.0), Color(Look.GOLD, 0.35), false, 1.0)
	# Corner key-fret (回纹) gold accents.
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
	# Subtle alternating generation bands + delicate divider rules.
	for row_i in _rows.size():
		var band_top := PAD_TOP + row_i * HIGH - 4.0
		if row_i % 2 == 1:
			draw_rect(Rect2(10.0, band_top, size.x - 20.0, HIGH), Color(Look.RAISED, 0.14))
		if row_i > 0:
			var sep_y := band_top
			draw_line(Vector2(18.0, sep_y), Vector2(size.x - 18.0, sep_y), Color(Look.LINE, 0.22), 1.0)
			# If middle generations were omitted between Founder and recent gens, draw golden ellipsis bridge.
			if _skipped and row_i == 1:
				var cx := size.x * 0.5
				for k in 3:
					draw_circle(Vector2(cx + (k - 1) * 9.0, sep_y), 2.1, Look.GOLD)
		# Left-margin generation numeral only when leftmost portrait frame clears x=30 cleanly.
		if row_i < _gen_nums.size() and not _rows[row_i].is_empty():
			var first_id: int = _rows[row_i][0].id
			var first_left := float(_at[first_id].x) - float(_px_by_id.get(first_id, 44.0)) * 0.5 - 4.0
			if first_left >= 30.0:
				var gn: int = _gen_nums[row_i]
				var glabel: String = HAN_GEN[gn - 1] if gn >= 1 and gn <= HAN_GEN.size() else str(gn)
				draw_string(font, Vector2(14.0, PAD_TOP + row_i * HIGH + 40.0), glabel, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(Look.GOLD, 0.42))

func _branch_pts(a: Vector2, b: Vector2) -> PackedVector2Array:
	var mid_y := (a.y + b.y) * 0.5
	var dx := b.x - a.x
	if absf(dx) < 3.0:
		return PackedVector2Array([a, b])
	var bend := minf(7.0, minf(absf(dx) * 0.45, absf(b.y - a.y) * 0.28))
	var sgn := signf(dx)
	return PackedVector2Array([
		a,
		Vector2(a.x, mid_y - bend),
		Vector2(a.x + sgn * bend, mid_y),
		Vector2(b.x - sgn * bend, mid_y),
		Vector2(b.x, mid_y + bend),
		b,
	])

func _draw_branches() -> void:
	# Collect branches and render two passes (all ink casings first, then dead cores, then living gold cores)
	# so a deceased sibling's shared stem never overwrites a living sibling's gold lineage line.
	var dead_edges: Array = []
	var live_edges: Array = []
	for r: Array in _rows:
		for e: Dictionary in r:
			if not _at.has(e.master):
				continue
			var child_px: float = float(_px_by_id.get(e.id, 44.0))
			var a: Vector2 = _at[e.master] + Vector2(0.0, 69.5)
			var b: Vector2 = _at[e.id] - Vector2(0.0, child_px * 0.625 + 4.5)
			var pts := _branch_pts(a, b)
			var parent_e: Dictionary = _by_id.get(e.master, {})
			var alive_chain: bool = (not bool(e.end)) and (not bool(parent_e.get("end", false)))
			var item := [a, b, pts]
			if alive_chain:
				live_edges.append(item)
			else:
				dead_edges.append(item)
	# Pass 1: all dark ink casings.
	for item: Array in dead_edges + live_edges:
		draw_polyline(item[2], Look.INK, 4.6, true)
	# Pass 2: weathered bronze cores for passed chains, then luminous antique gold for living chains.
	for pair: Array in [[dead_edges, Color("7d6f5d")], [live_edges, Color("d8b25a")]]:
		var edges: Array = pair[0]
		var col: Color = pair[1]
		for item: Array in edges:
			var a: Vector2 = item[0]
			var b: Vector2 = item[1]
			draw_polyline(item[2], col, 2.0, true)
			var knot := PackedVector2Array([
				a + Vector2(0.0, -2.5), a + Vector2(2.5, 0.0), a + Vector2(0.0, 2.5), a + Vector2(-2.5, 0.0),
			])
			draw_colored_polygon(knot, col)
			draw_circle(b + Vector2(0.0, -1.0), 2.4, Look.INK)
			draw_circle(b + Vector2(0.0, -1.0), 1.5, col.lightened(0.22))

func _draw_node(font: Font, e: Dictionary, is_top: bool) -> void:
	var at: Vector2 = _at[e.id]
	var px: float = float(_px_by_id.get(e.id, 44.0))
	var pitch: float = float(_pitch_by_id.get(e.id, 64.0))
	var gone: bool = bool(e.end)
	var is_me: bool = Lineage.is_me(g, e.id)
	var is_founder: bool = is_top and int(e.get("gen", 0)) == 1
	var half := Vector2(px * 0.5, px * 0.625)
	var frame := Rect2(at - half - Vector2(3.0, 3.0), half * 2.0 + Vector2(6.0, 6.0))
	# Founder golden crest halo behind portrait.
	if is_founder:
		var halo_r := maxf(half.x, half.y) + 6.0
		draw_circle(at, halo_r + 1.5, Color(Look.GOLD, 0.11 if not gone else 0.05))
		draw_arc(at, halo_r, 0.0, TAU, 36, Color(Look.GOLD, 0.50 if not gone else 0.25), 1.4, true)
		var crown := at + Vector2(0.0, -(half.y + 6.5))
		var gem := PackedVector2Array([
			crown + Vector2(0.0, -4.0), crown + Vector2(4.2, 0.0),
			crown + Vector2(0.0, 3.0), crown + Vector2(-4.2, 0.0),
		])
		draw_colored_polygon(gem, Look.GOLD if not gone else Look.MUTED)
		draw_polyline(gem + PackedVector2Array([gem[0]]), Look.INK, 1.0)
	# Subtle drop shadow & portrait lacquer frame.
	draw_rect(Rect2(frame.position + Vector2(2.0, 2.5), frame.size), Color(0.0, 0.0, 0.0, 0.36))
	draw_rect(frame, Look.INK)
	var rim := Look.GOLD if (is_founder or is_me) and not gone else (Color("6e6760") if gone else Look.LINE)
	draw_rect(frame, rim, false, 2.0 if (is_founder or is_me) else 1.4)
	if is_me:
		draw_rect(frame.grow(2.2), Color(Look.EL.wood as Color, 0.65), false, 1.2)
	# Name plate cleanly centered beneath the portrait (scales slightly down on very crowded rows).
	var short_name: String = "You" if is_me else (e.name.get_slice(" ", 1) if e.name.contains(" ") else e.name)
	var label := Zh.of(short_name)
	var name_sz := 12 if pitch < 52.0 else 14
	var nw := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, name_sz).x
	var name_col := Look.GOLD if is_me else (Look.MUTED if gone else Look.TEXT)
	draw_string_outline(font, at + Vector2(-nw * 0.5, 43.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, name_sz, 5, Look.INK)
	draw_string(font, at + Vector2(-nw * 0.5, 43.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, name_sz, name_col)
	# Carved elemental manner seal stamp (印章) below the name.
	if e.manner and Lineage.MANNERS.has(e.manner):
		var m_info: Dictionary = Lineage.MANNERS[e.manner]
		var el_col: Color = Look.EL.get(m_info.el, Look.GOLD)
		var seal_mid := at + Vector2(0.0, 59.0)
		var seal_r := Rect2(seal_mid - Vector2(9.5, 9.5), Vector2(19.0, 19.0))
		var bg := el_col.darkened(0.62) if not gone else Color("2a2626")
		var border := el_col.lerp(Look.GOLD, 0.35) if not gone else Color("6e6760")
		draw_rect(seal_r, Look.INK)
		draw_rect(seal_r.grow(-1.0), bg)
		draw_rect(seal_r.grow(-1.0), border, false, 1.3)
		var han: String = m_info.han
		var hw := font.get_string_size(han, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		var glyph_col := el_col.lightened(0.52) if not gone else Color("9e9892")
		draw_string(font, seal_mid + Vector2(-hw * 0.5, 5.0), han, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, glyph_col)
