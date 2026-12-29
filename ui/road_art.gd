class_name RoadArt
## Worn earth trails, flagstone-gravel sect ways, and the three-grade Mountain Gate 山门.
## Road tiles draw on the ground layer; the gate stands with its threshold centered at (0, 0) spanning three tiles west-to-east.

const INK := Color("1d1310")
const GOLD := Color("e4be63")
const GOLD_DARK := Color("9a742c")
const STONE := Color("b4b0a2")
const STONE_DARK := Color("7d7a6e")
const LANTERN_RED := Color("d63f2a")

static func _joins(all: Dictionary, p: Vector2i) -> Array:
	return [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].filter(func(v: Vector2i) -> bool: return all.has(p + v))

static func _band_with(ci: CanvasItem, mid: Vector2, joins: Array, wide: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 12: pts.append(Art.iso(mid + Vector2.from_angle(i * TAU / 12) * wide))
	ci.draw_colored_polygon(pts, col)
	for v: Vector2i in joins:
		var side := Vector2(v).orthogonal() * wide
		var end := mid + Vector2(v) * 0.52
		ci.draw_colored_polygon(PackedVector2Array([Art.iso(mid + side), Art.iso(end + side), Art.iso(end - side), Art.iso(mid - side)]), col)

static func _pebble(ci: CanvasItem, pos: Vector2, rx: float, ry: float, col: Color) -> void:
	ci.draw_colored_polygon(PackedVector2Array([pos + Vector2(0, -ry), pos + Vector2(rx, 0), pos + Vector2(0, ry), pos + Vector2(-rx, 0)]), col)

## A band of ground from the middle of the tile to each neighbour that is a way too, so that corners and crossings come by themselves.
static func band(ci: CanvasItem, p: Vector2i, ways: Dictionary, wide: float, col: Color) -> void:
	_band_with(ci, Vector2(p) + Vector2(0.5, 0.5), _joins(ways, p), wide, col)

static func trail(ci: CanvasItem, p: Vector2i, ways: Dictionary) -> void:
	var mid := Vector2(p) + Vector2(0.5, 0.5)
	var joins := _joins(ways, p)
	_band_with(ci, mid, joins, 0.36, Color(0.43, 0.33, 0.21, 0.32))
	_band_with(ci, mid, joins, 0.27, Color(0.54, 0.42, 0.27, 0.54))
	_band_with(ci, mid, joins, 0.16, Color(0.67, 0.55, 0.36, 0.60))
	var h0 := absi(hash(p * 43 + Vector2i(17, 29)))
	for k in 5:
		var h := absi(hash(p * 37 + Vector2i(k * 13, k * 7 + 5)))
		var off := Vector2((h % 44) - 22, ((h / 47) % 44) - 22) / 100.0
		var pos := Art.iso(mid + off)
		var col: Color = Color("bfa577", 0.55) if k % 2 == 0 else Color("6b5436", 0.48)
		_pebble(ci, pos, 1.5 + float(h % 2) * 0.5, 0.9, col)
	# Subtle grass tufts tucked on unjoined edges so footpaths blend into valley turf.
	for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if ways.has(p + d): continue
		if (h0 + d.x * 3 + d.y * 5) % 3 != 0: continue
		var edge := Art.iso(mid + Vector2(d) * 0.33)
		var tuft := Color("55733e", 0.62)
		ci.draw_line(edge, edge + Vector2(-2.2, -3.2), tuft, 1.1)
		ci.draw_line(edge, edge + Vector2(0.4, -3.8), tuft.lightened(0.1), 1.1)
		ci.draw_line(edge, edge + Vector2(2.4, -2.8), tuft, 1.0)

static func gravel(ci: CanvasItem, p: Vector2i, ways: Dictionary) -> void:
	var mid := Vector2(p) + Vector2(0.5, 0.5)
	var joins := _joins(ways, p)
	_band_with(ci, mid, joins, 0.47, Color("5a5141"))
	_band_with(ci, mid, joins, 0.41, Color("aba084"))
	_band_with(ci, mid, joins, 0.25, Color("c1b59a", 0.52))
	# Dressed stepping stones inlaid along straight runs; single centered slab on corners/junctions/ends.
	var h0 := absi(hash(p * 53 + Vector2i(11, 19)))
	var stones: Array = [Vector2.ZERO]
	if joins.size() == 2 and (joins[0] as Vector2i) + (joins[1] as Vector2i) == Vector2i.ZERO:
		var axis := Vector2(joins[0] as Vector2i)
		stones = [axis * -0.24, axis * 0.24]
	for si in stones.size():
		var sc: Vector2 = mid + (stones[si] as Vector2) + Vector2(float((h0 + si * 7) % 5 - 2) * 0.014, float((h0 / 5 + si * 3) % 5 - 2) * 0.014)
		var rx := 0.14
		var ry := 0.14
		var slab := PackedVector2Array([
			Art.iso(sc + Vector2(-rx, -ry)),
			Art.iso(sc + Vector2(rx, -ry)),
			Art.iso(sc + Vector2(rx, ry)),
			Art.iso(sc + Vector2(-rx, ry)),
		])
		var scol: Color = Color("cbc0a4") if (h0 + si) % 2 == 0 else Color("bfb496")
		ci.draw_colored_polygon(slab, scol)
		ci.draw_polyline(PackedVector2Array([slab[0], slab[1], slab[2], slab[3], slab[0]]), Color("6d6350", 0.72), 0.9)
		ci.draw_line(slab[0] + Vector2(0, 0.8), slab[1] + Vector2(-0.8, 0.5), Color("e5dcc4", 0.55), 0.9)
	# Fine gravel pebbles scattered across the verge and bed.
	var pcols: Array[Color] = [Color("d2c6aa"), Color("877a61"), Color("dfd6be"), Color("6c624e")]
	for k in 8:
		var h := absi(hash(p * 31 + Vector2i(k * 11 + 3, k * 7 + 1)))
		var off := Vector2((h % 66) - 33, ((h / 67) % 66) - 33) / 100.0
		_pebble(ci, Art.iso(mid + off), 1.5 + float(h % 3) * 0.45, 1.0, pcols[k % pcols.size()])

static func _gate_at(x: float, y: float, z := 0.0) -> Vector2:
	return Art.iso(Vector2(x, z)) - Vector2(0, y)

static func _gate_box(ci: CanvasItem, x0: float, x1: float, y0: float, y1: float, deep: float, col: Color, outline := 1.0) -> void:
	# East shaded side, south lit front, sunlit top.
	Art.poly(ci, [_gate_at(x1, y0, -deep), _gate_at(x1, y0, deep), _gate_at(x1, y1, deep), _gate_at(x1, y1, -deep)], col.darkened(0.28), INK, outline)
	Art.poly(ci, [_gate_at(x0, y0, deep), _gate_at(x1, y0, deep), _gate_at(x1, y1, deep), _gate_at(x0, y1, deep)], col, INK, outline)
	Art.poly(ci, [_gate_at(x0, y1, -deep), _gate_at(x1, y1, -deep), _gate_at(x1, y1, deep), _gate_at(x0, y1, deep)], col.lightened(0.18), INK, outline * 0.85)

static func _gate_box_z(ci: CanvasItem, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, col: Color, outline := 1.0) -> void:
	Art.poly(ci, [_gate_at(x1, y0, z0), _gate_at(x1, y0, z1), _gate_at(x1, y1, z1), _gate_at(x1, y1, z0)], col.darkened(0.28), INK, outline)
	Art.poly(ci, [_gate_at(x0, y0, z1), _gate_at(x1, y0, z1), _gate_at(x1, y1, z1), _gate_at(x0, y1, z1)], col, INK, outline)
	Art.poly(ci, [_gate_at(x0, y1, z0), _gate_at(x1, y1, z0), _gate_at(x1, y1, z1), _gate_at(x0, y1, z1)], col.lightened(0.18), INK, outline * 0.85)

static func _gate_roof(ci: CanvasItem, x0: float, x1: float, y: float, high: float, col: Color, grade: int, deep := 0.44) -> void:
	var wing := 0.16 if grade > 1 else 0.08
	var lift := 5.5 if grade == 3 else (3.8 if grade == 2 else 2.2)
	var ridge_in := 0.16
	# Shaded rear slope.
	Art.poly(ci, [
		_gate_at(x0 - wing * 0.4, y + lift * 0.5, -deep),
		_gate_at(x1 + wing * 0.4, y + lift * 0.5, -deep),
		_gate_at(x1 - ridge_in, y + high, 0.0),
		_gate_at(x0 + ridge_in, y + high, 0.0),
	], col.darkened(0.36), INK, 1.0)
	# Dark underside shadow strip under the front eaves.
	Art.poly(ci, [
		_gate_at(x0 - wing, y + lift - 1.5, deep),
		_gate_at(x0 + 0.12, y - 2.6, deep),
		_gate_at(x1 - 0.12, y - 2.6, deep),
		_gate_at(x1 + wing, y + lift - 1.5, deep),
		_gate_at(x1 + wing * 0.5, y + lift + 1.5, deep * 0.7),
		_gate_at(x0 - wing * 0.5, y + lift + 1.5, deep * 0.7),
	], INK)
	# Sweeping concave front roof slope with upturned flying eaves (飞檐).
	var front := PackedVector2Array([
		_gate_at(x0 - wing, y + lift, deep),
		_gate_at(x0 + 0.10, y - 1.2, deep),
		_gate_at(lerpf(x0, x1, 0.5), y - 2.0, deep),
		_gate_at(x1 - 0.10, y - 1.2, deep),
		_gate_at(x1 + wing, y + lift, deep),
		_gate_at(x1 - ridge_in, y + high, 0.0),
		_gate_at(x0 + ridge_in, y + high, 0.0),
	])
	ci.draw_colored_polygon(front, col)
	# Glazed tile rib flutes and sunlit sheen bands.
	var n := maxi(4, int((x1 - x0) * 6.5))
	for i in range(1, n):
		var u := i / float(n)
		var sag := sin(u * PI) * 1.4
		var bot := _gate_at(lerpf(x0 + 0.04, x1 - 0.04, u), y - 0.8 - sag, deep)
		var top := _gate_at(lerpf(x0 + ridge_in, x1 - ridge_in, u), y + high - 0.8, 0.0)
		ci.draw_line(bot, top, col.darkened(0.32), 1.05, true)
		ci.draw_line(bot + Vector2(-0.9, -0.4), top + Vector2(-0.9, -0.4), col.lightened(0.22), 0.75, true)
		# Eave drip tile boss (瓦当).
		ci.draw_circle(bot + Vector2(0, 0.6), 1.25, GOLD if grade == 3 else col.lightened(0.28))
	# Crisp roof outline.
	var outline := PackedVector2Array(front)
	outline.append(front[0])
	ci.draw_polyline(outline, INK, 1.2, true)
	# Ridge beam (正脊) and upturned finials (鸱吻).
	var ra := _gate_at(x0 + ridge_in - 0.03, y + high, 0.0)
	var rb := _gate_at(x1 - ridge_in + 0.03, y + high, 0.0)
	var rcol: Color = GOLD if grade == 3 else (Color("c8a964") if grade == 2 else col.darkened(0.45))
	ci.draw_line(ra, rb, INK, 4.4, true)
	ci.draw_line(ra, rb, rcol, 2.5, true)
	ci.draw_line(ra + Vector2(0, -1.0), rb + Vector2(0, -1.0), rcol.lightened(0.3), 0.9, true)
	if grade >= 2:
		for end: Array in [[ra, -1.0], [rb, 1.0]]:
			var ep: Vector2 = end[0]
			var s: float = end[1]
			var fin := PackedVector2Array([ep, ep + Vector2(s * 2.8, -3.4), ep + Vector2(s * 1.4, -6.5 if grade == 3 else -4.8)])
			ci.draw_polyline(fin, INK, 3.4, true)
			ci.draw_polyline(fin, GOLD if grade == 3 else Color("c9b179"), 1.7, true)
		# Sweeping gilded flying-eave tips.
		for etip: Array in [[_gate_at(x0 - wing, y + lift, deep), Vector2(-3.2, -3.2)], [_gate_at(x1 + wing, y + lift, deep), Vector2(3.2, -2.2)]]:
			var tp0: Vector2 = etip[0]
			var tp1: Vector2 = tp0 + (etip[1] as Vector2) * (1.0 if grade == 3 else 0.72)
			ci.draw_line(tp0, tp1, INK, 2.8, true)
			ci.draw_line(tp0, tp1, GOLD if grade == 3 else col.lightened(0.28), 1.4, true)

static func _gate_lantern(ci: CanvasItem, x: float, y: float, z: float, scale := 1.0) -> void:
	var p := _gate_at(x, y, z)
	ci.draw_line(p + Vector2(0, -5.0 * scale), p + Vector2(0, -1.5 * scale), INK, 1.1, true)
	ci.draw_circle(p + Vector2(0, 2.2 * scale), 7.5 * scale, Color("ffb84d", 0.24))
	ci.draw_circle(p + Vector2(0, 2.2 * scale), 4.6 * scale, Color("ffcf70", 0.22))
	Art.oval(ci, p + Vector2(0, 2.2 * scale), Vector2(3.4, 4.3) * scale, INK)
	Art.oval(ci, p + Vector2(0, 2.2 * scale), Vector2(2.7, 3.6) * scale, LANTERN_RED)
	Art.oval(ci, p + Vector2(-0.5 * scale, 1.6 * scale), Vector2(1.2, 2.2) * scale, Color("ff9e4a", 0.78))
	ci.draw_line(p + Vector2(-2.2 * scale, -1.5 * scale), p + Vector2(2.2 * scale, -1.5 * scale), GOLD, 1.4 * scale, true)
	ci.draw_line(p + Vector2(-2.0 * scale, 5.8 * scale), p + Vector2(2.0 * scale, 5.8 * scale), GOLD, 1.3 * scale, true)
	ci.draw_line(p + Vector2(0, 6.2 * scale), p + Vector2(0, 10.2 * scale), LANTERN_RED, 1.1 * scale, true)

static func _gate_lion_pedestal(ci: CanvasItem, x: float) -> void:
	# Compact carved marble guardian plinth flanking Grade 3's outer piers.
	_gate_box(ci, x - 0.16, x + 0.16, 0.0, 7.5, 0.17, Color("c8c5b8"), 0.9)
	_gate_box(ci, x - 0.12, x + 0.12, 7.5, 11.0, 0.13, Color("d9d6ca"), 0.85)
	var top := _gate_at(x, 14.5, 0.02)
	Art.oval(ci, top + Vector2(0, 1.5), Vector2(4.2, 3.4), INK)
	Art.oval(ci, top + Vector2(0, 1.5), Vector2(3.4, 2.7), Color("dddad0"))
	ci.draw_circle(top + Vector2(0, -1.6), 2.7, INK)
	ci.draw_circle(top + Vector2(0, -1.6), 2.0, Color("e6e2d6"))
	ci.draw_circle(top + Vector2(-0.5, -2.1), 0.7, Color("ffffff", 0.6))

static func _gate_wing(ci: CanvasItem, s: float, high: float, post: Color, beam: Color, tile: Color, g: int) -> void:
	var x0 := minf(s * 1.4, s * 0.72)
	var x1 := maxf(s * 1.4, s * 0.72)
	_gate_box(ci, x0, x1, high - 34.0, high - 29.5, 0.06, post.darkened(0.08), 0.9)
	_gate_box(ci, x0 - 0.04, x1 + 0.04, high - 26.5, high - 21.0, 0.08, beam, 0.95)
	if g == 3:
		Art.poly(ci, [_gate_at(x0 + 0.06, high - 29.5, 0.07), _gate_at(x1 - 0.06, high - 29.5, 0.07), _gate_at(x1 - 0.06, high - 26.5, 0.07), _gate_at(x0 + 0.06, high - 26.5, 0.07)], Color("214a48"), INK, 0.75)
		ci.draw_line(_gate_at(x0 + 0.08, high - 28.0, 0.08), _gate_at(x1 - 0.08, high - 28.0, 0.08), GOLD, 1.1, true)
	_gate_box(ci, x0 - 0.06, x1 + 0.06, high - 21.0, high - 17.5, 0.11, Color("8c271d") if g == 3 else Color("6e746d"), 0.85)
	_gate_roof(ci, x0 - 0.18, x1 + 0.18, high - 17.5, 13.0, tile, g, 0.40)

## Three grades: timber gate; carved stone single-eave paifang; triple-tier glazed-tile immortal gate.
static func gate(ci: CanvasItem, grade: int, name_: String) -> void:
	var g := clampi(grade, 1, 3)
	var post: Color = [Color("7e452a"), Color("b7b9ae"), Color("9e2c22")][g - 1]
	var beam: Color = [Color("915333"), Color("c6c7bc"), Color("b5372a")][g - 1]
	var tile: Color = [Color("5e503d"), Color("42656d"), Color("237872")][g - 1]
	var high: float = [64.0, 78.0, 88.0][g - 1]
	# Ground shadow & dressed stone threshold apron.
	Art.poly(ci, [_gate_at(-1.72, 0, -0.44), _gate_at(1.72, 0, -0.44), _gate_at(1.72, 0, 0.56), _gate_at(-1.72, 0, 0.56)], Color(0, 0, 0, 0.22))
	if g >= 2:
		var apron: Color = Color("cbc6b6") if g == 3 else Color("a9a494")
		Art.poly(ci, [_gate_at(-1.55, 0, -0.26), _gate_at(1.55, 0, -0.26), _gate_at(1.55, 0, 0.28), _gate_at(-1.55, 0, 0.28)], apron, INK, 0.85)
		for sx: float in [-0.72, 0.0, 0.72]:
			ci.draw_line(_gate_at(sx, 0, -0.24), _gate_at(sx, 0, 0.26), Color("7b7667", 0.55), 0.8, true)
	# Pillars & carved stone plinths, strictly left-to-right (back-to-front in iso).
	var xs: Array = [-1.3, 1.3] if g == 1 else [-1.4, -0.72, 0.72, 1.4]
	if g == 3: _gate_lion_pedestal(ci, -1.66)
	for x: float in xs:
		var inner := absf(x) < 1.0
		var ph := high if inner or g == 1 else high - 18.0
		if g == 1:
			_gate_box(ci, x - 0.14, x + 0.14, 0.0, 5.5, 0.14, STONE_DARK, 0.9)
		else:
			var pcol: Color = Color("cbc8bc") if g == 3 else Color("989b91")
			# Rear drum-stone cheek behind plinth, then two-tier plinth, then front drum-stone cheek (抱鼓石).
			_gate_box_z(ci, x - 0.06, x + 0.06, 0.0, 9.5, -0.26, -0.16, pcol.darkened(0.06), 0.8)
			_gate_box(ci, x - 0.19, x + 0.19, 0.0, 6.0, 0.21, pcol.darkened(0.12), 0.95)
			_gate_box(ci, x - 0.15, x + 0.15, 6.0, 11.5, 0.16, pcol, 0.9)
			_gate_box_z(ci, x - 0.06, x + 0.06, 0.0, 9.5, 0.16, 0.26, pcol.lightened(0.06), 0.8)
		var base_y := 5.5 if g == 1 else 11.5
		_gate_box(ci, x - 0.09, x + 0.09, base_y, ph, 0.09, post, 1.0)
		# Pillar highlight edge & Grade 3 gilded collars.
		ci.draw_line(_gate_at(x - 0.05, base_y + 1.0, 0.095), _gate_at(x - 0.05, ph - 2.0, 0.095), post.lightened(0.24), 1.0, true)
		if g == 3:
			for cy: float in [base_y + 2.5, ph - 16.0]:
				ci.draw_line(_gate_at(x - 0.10, cy, 0.10), _gate_at(x + 0.10, cy, 0.10), GOLD, 2.0, true)
	if g == 3: _gate_lion_pedestal(ci, 1.66)
	# Beams, decorative brackets (雀替 / 斗拱), and roofs in strict back-to-front (-x to +x) order.
	if g == 1:
		_gate_box(ci, -1.36, 1.36, high - 21.0, high - 17.5, 0.06, post.darkened(0.06), 0.9)
		_gate_box(ci, -1.52, 1.52, high - 11.5, high - 5.5, 0.09, beam, 1.0)
		for s: float in [-1.0, 1.0]:
			var bx := s * 1.18
			Art.poly(ci, [_gate_at(bx, high - 21.0, 0.08), _gate_at(bx - s * 0.24, high - 21.0, 0.08), _gate_at(bx, high - 28.0, 0.08)], post.darkened(0.15), INK, 0.8)
		for qx: float in [-0.46, 0.46]:
			_gate_box(ci, qx - 0.04, qx + 0.04, high - 17.5, high - 11.5, 0.06, post, 0.8)
		_gate_roof(ci, -1.60, 1.60, high - 2.0, 11.5, tile, 1)
	else:
		# 1) Left wing (-x, back in iso)
		_gate_wing(ci, -1.0, high, post, beam, tile, g)
		# 2) Center bay beams, carved transom, and dougong frieze
		_gate_box(ci, -0.74, 0.74, high - 25.0, high - 20.5, 0.07, post.darkened(0.06), 0.95)
		_gate_box(ci, -0.82, 0.82, high - 14.5, high - 7.5, 0.09, beam, 1.0)
		if g == 3:
			Art.poly(ci, [_gate_at(-0.68, high - 20.5, 0.08), _gate_at(0.68, high - 20.5, 0.08), _gate_at(0.68, high - 14.5, 0.08), _gate_at(-0.68, high - 14.5, 0.08)], Color("1d4543"), INK, 0.8)
			for lx: float in [-0.46, -0.22, 0.22, 0.46]:
				ci.draw_line(_gate_at(lx, high - 20.5, 0.09), _gate_at(lx, high - 14.5, 0.09), GOLD, 1.1, true)
		_gate_box(ci, -0.86, 0.86, high - 7.5, high - 2.5, 0.12, Color("8c271d") if g == 3 else Color("6f766f"), 0.9)
		# 3) Right wing (+x, front in iso)
		_gate_wing(ci, 1.0, high, post, beam, tile, g)
		# 4) Hanging imperial palace lanterns positioned clear of the name plaque below the transom
		if g == 2:
			_gate_lantern(ci, -0.60, high - 30.5, 0.20, 0.92)
			_gate_lantern(ci, 0.60, high - 30.5, 0.20, 0.92)
		else:
			_gate_lantern(ci, -1.24, high - 28.5, 0.24, 0.88)
			_gate_lantern(ci, -0.62, high - 31.0, 0.22, 0.96)
			_gate_lantern(ci, 0.62, high - 31.0, 0.22, 0.96)
			_gate_lantern(ci, 1.24, high - 28.5, 0.24, 0.88)
		# 5) Central single or double-tier crown roof above the wings
		if g == 3:
			_gate_roof(ci, -1.04, 1.04, high - 2.0, 12.5, tile, 3, 0.44)
			_gate_box(ci, -0.62, 0.62, high + 7.5, high + 12.5, 0.10, Color("8c271d"), 0.85)
			_gate_roof(ci, -0.88, 0.88, high + 11.5, 16.0, tile, 3, 0.44)
			# Radiant golden lotus pearl (宝珠) at the apex.
			var apex := _gate_at(0.0, high + 29.0, 0.0)
			ci.draw_circle(apex, 6.2, Color("ffda73", 0.25))
			ci.draw_circle(apex, 3.6, INK)
			ci.draw_circle(apex, 2.5, GOLD)
			ci.draw_circle(apex + Vector2(-0.6, -0.7), 0.9, Color("fff6cf"))
		else:
			_gate_roof(ci, -0.92, 0.92, high - 2.0, 15.5, tile, 2, 0.44)
	# Mounted gilded name plaque (牌匾) framed across the central transom.
	var py := high - (16.0 if g == 1 else (18.5 if g == 2 else 19.0))
	var base_xf: Transform2D = ci.get_meta("base", Transform2D.IDENTITY)
	ci.draw_set_transform_matrix(base_xf * Transform2D(Vector2(1.0, 0.5), Vector2(0.0, 1.0), _gate_at(0.0, py, 0.14)))
	var pw := 44.0 if g == 1 else (48.0 if g == 2 else 52.0)
	var ph := 17.0 if g == 1 else 19.0
	var r := Rect2(-pw * 0.5, -ph * 0.5, pw, ph)
	ci.draw_rect(r.grow(1.4), INK)
	ci.draw_rect(r, GOLD if g >= 2 else Color("b89146"))
	ci.draw_rect(r.grow(-1.8), Color("182633") if g == 3 else (Color("21303b") if g == 2 else Color("2b211a")))
	if g >= 2:
		ci.draw_rect(r.grow(-3.2), Color(GOLD, 0.65), false, 0.85)
		for cx: float in [-pw * 0.5 + 2.4, pw * 0.5 - 2.4]:
			for cy: float in [-ph * 0.5 + 2.4, ph * 0.5 - 2.4]:
				ci.draw_circle(Vector2(cx, cy), 1.2, GOLD)
	if g == 3:
		# Crimson silk side tassels on the imperial plaque.
		for sx: float in [-pw * 0.5 - 1.5, pw * 0.5 + 1.5]:
			ci.draw_line(Vector2(sx, -2.0), Vector2(sx, 8.5), LANTERN_RED, 1.6, true)
			ci.draw_circle(Vector2(sx, -2.0), 1.4, GOLD)
	ci.draw_string(preload("res://fonts/alegreya-sans-latin-700-normal.woff2") as Font, Vector2(-pw * 0.5 + 2.0, 4.2), name_, HORIZONTAL_ALIGNMENT_CENTER, pw - 4.0, 10, Color("f8e5a8") if g >= 2 else Color("efe0b4"))
	ci.draw_set_transform_matrix(base_xf)

## Fallen/shattered Mountain Gate for a defeated sect (1.1.0), ready to wire in place of gate().
static func broken_gate(ci: CanvasItem, grade: int, name_: String) -> void:
	var g := clampi(grade, 1, 3)
	var post: Color = [Color("6b3b24"), Color("989a90"), Color("7f261e")][g - 1]
	var tile: Color = [Color("524637"), Color("3b585f"), Color("1e635e")][g - 1]
	# Scorched rubble shadow.
	Art.poly(ci, [_gate_at(-1.7, 0, -0.45), _gate_at(1.7, 0, -0.45), _gate_at(1.7, 0, 0.58), _gate_at(-1.7, 0, 0.58)], Color(0.06, 0.05, 0.04, 0.34))
	# Rear rubble chunks (z < 0) drawn behind the standing stumps and fallen beam.
	var rear_rubble: Array = [[-1.25, -0.18, STONE_DARK], [-0.45, -0.22, STONE_DARK], [0.42, -0.24, tile]]
	for rb: Array in rear_rubble:
		var rp := _gate_at(rb[0] as float, 0.0, rb[1] as float)
		var rc: Color = rb[2]
		Art.poly(ci, [rp + Vector2(-5.5, 1.0), rp + Vector2(-1.5, -3.2), rp + Vector2(5.2, -1.2), rp + Vector2(2.6, 2.8)], rc, INK, 0.85)
	# Left pier broken short with jagged timber/stone splinters; right pier half-standing.
	var xs: Array = [-1.3, 1.3] if g == 1 else [-1.4, -0.72, 0.72, 1.4]
	var heights: Array = [24.0, 38.0] if g == 1 else [22.0, 32.0, 16.0, 42.0]
	for i in xs.size():
		var x: float = xs[i]
		var h: float = heights[i]
		if g >= 2:
			_gate_box(ci, x - 0.18, x + 0.18, 0.0, 8.5, 0.19, Color("8a8c82"), 0.9)
		_gate_box(ci, x - 0.09, x + 0.09, 8.5 if g >= 2 else 0.0, h, 0.09, post, 0.95)
		Art.poly(ci, [_gate_at(x - 0.09, h, 0.09), _gate_at(x - 0.02, h + 6.0, 0.05), _gate_at(x + 0.05, h + 2.5, 0.08), _gate_at(x + 0.09, h, 0.09)], post.lightened(0.15), INK, 0.8)
	# Fallen snapped crossbeam leaning diagonally across the threshold.
	Art.poly(ci, [
		_gate_at(-1.15, 2.0, 0.25),
		_gate_at(0.75, 16.0, -0.05),
		_gate_at(0.82, 22.0, -0.05),
		_gate_at(-1.08, 8.0, 0.25),
	], post.darkened(0.1), INK, 1.0)
	# Foreground broken roof tiles & masonry rubble chunks (z > 0).
	var front_rubble: Array = [[-0.95, 0.34, tile], [-0.12, 0.16, tile.darkened(0.2)], [0.18, 0.38, tile], [0.62, 0.24, STONE], [1.05, 0.34, tile]]
	for rb: Array in front_rubble:
		var rp := _gate_at(rb[0] as float, 0.0, rb[1] as float)
		var rc: Color = rb[2]
		Art.poly(ci, [rp + Vector2(-5.5, 1.0), rp + Vector2(-1.5, -3.2), rp + Vector2(5.2, -1.2), rp + Vector2(2.6, 2.8)], rc, INK, 0.85)
	# Cracked, tilted gilded plaque resting against the fallen beam.
	var base_xf: Transform2D = ci.get_meta("base", Transform2D.IDENTITY)
	ci.draw_set_transform_matrix(base_xf * Transform2D(Vector2(0.94, 0.68), Vector2(-0.18, 0.96), _gate_at(-0.15, 10.5, 0.32)))
	var r := Rect2(-22.0, -8.5, 44.0, 17.0)
	ci.draw_rect(r.grow(1.2), INK)
	ci.draw_rect(r, GOLD_DARK)
	ci.draw_rect(r.grow(-1.6), Color("24262b"))
	ci.draw_string(preload("res://fonts/alegreya-sans-latin-700-normal.woff2") as Font, Vector2(-20.0, 4.0), name_, HORIZONTAL_ALIGNMENT_CENTER, 40.0, 10, Color("cbb889"))
	ci.draw_polyline(PackedVector2Array([Vector2(-3.0, -8.5), Vector2(1.0, -1.0), Vector2(-1.5, 3.5), Vector2(3.5, 8.5)]), INK, 1.5, true)
	ci.draw_set_transform_matrix(base_xf)
	# Faint wisps of lingering dust/smoke over the ruin.
	for k in 3:
		var sp := _gate_at(-0.6 + k * 0.62, 18.0 + k * 7.0, 0.05)
		ci.draw_circle(sp, 5.5 + k * 1.6, Color(0.28, 0.25, 0.23, 0.22 - k * 0.04))

