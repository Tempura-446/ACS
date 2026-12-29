class_name GoodsArt
## Painterly guofeng heaps of goods and yoked ox carts. Origin: middle of the tile, y grows downwards.

const COLS := {"wood": Color("8a5a33"), "stone": Color("9a9890"), "rice": Color("d9c27a"), "herbs": Color("5f9a55"), "ore": Color("6b6f86"), "hide": Color("a77850"), "spirit": Color("7fd6e0")}
const EDGE := Color("2a1a12")
const ROPE := Color("c49f66")
const MAT := Color("b89a64")

## A heap: `what` lies on top, `size` 0 to 3.
static func heap(ci: CanvasItem, what: String, size: int) -> void:
	var s := clampi(size, 0, 3)
	var col: Color = COLS.get(what, COLS.wood)
	# Soft grounded elliptical shadow
	Art.oval(ci, Vector2(0, 3.5), Vector2(14.0 + s * 3.4, 7.2 + s * 1.6), Color(0.06, 0.04, 0.02, 0.24))
	# Ground cradle: timber dunnage skids for logs/stone/ore, woven reed mat for grain/herbs/hide/spirit
	if what in ["wood", "stone", "ore"]:
		var sw := 11.0 + s * 3.0
		for dy: float in [-2.0, 3.5]:
			ci.draw_line(Vector2(-sw, dy), Vector2(sw, dy), EDGE, 3.2, true)
			ci.draw_line(Vector2(-sw, dy), Vector2(sw, dy), Color("684426"), 1.8, true)
	else:
		var mw := 12.5 + s * 3.2
		var mh := 5.8 + s * 1.3
		Art.poly(ci, [Vector2(0, -mh + 2.5), Vector2(mw, 2.5), Vector2(0, mh + 2.5), Vector2(-mw, 2.5)], MAT.darkened(0.12), EDGE, 1.0)
		Art.poly(ci, [Vector2(0, -mh + 3.8), Vector2(mw - 2.2, 2.5), Vector2(0, mh + 1.2), Vector2(-mw + 2.2, 2.5)], MAT.lightened(0.08))
		# Subtle reed weave lines
		for k in range(-1, 2):
			var u := k * 0.42
			ci.draw_line(Vector2(-mw * 0.55, 2.5 + u * mh), Vector2(mw * 0.55, 2.5 + u * mh), MAT.darkened(0.28), 0.7)

	# Spirit-stone soft cyan ground halo
	if what == "spirit":
		Art.oval(ci, Vector2(0, -2.0 - s * 2.5), Vector2(13.0 + s * 3.2, 8.5 + s * 2.2), Color("7fd6e0", 0.20))

	match what:
		"wood":
			_heap_wood(ci, s, col)
		"stone":
			_heap_stone(ci, s, col)
		"ore":
			_heap_ore(ci, s, col)
		"rice":
			_heap_rice(ci, s, col)
		"herbs":
			_heap_herbs(ci, s, col)
		"hide":
			_heap_hide(ci, s, col)
		"spirit":
			_heap_spirit(ci, s, col)
		_:
			_heap_rice(ci, s, col)

static func _heap_wood(ci: CanvasItem, s: int, col: Color) -> void:
	# Stacked isometric cedar logs: cylindrical bark body extending up-right + ringed cut end facing lower-left
	var bark := col.darkened(0.16)
	var cut := Color("dfc08e")
	var len_v := Vector2(11.5, -5.8)
	for row in s + 1:
		var n := s + 2 - row
		for i in n:
			var at := Vector2((i - (n - 1) * 0.5) * 7.8 - 4.2, 1.5 - row * 5.6 + (i - (n - 1) * 0.5) * 1.1)
			var back := at + len_v
			# Cylindrical bark side
			Art.poly(ci, [at + Vector2(-2.2, -3.4), back + Vector2(-2.2, -3.4), back + Vector2(2.6, 2.8), at + Vector2(2.6, 2.8)], bark.lightened(0.06 * (i % 2)), EDGE, 1.0)
			# Lit upper bark highlight along log length
			ci.draw_line(at + Vector2(-1.4, -2.1), back + Vector2(-1.4, -2.1), col.lightened(0.22), 1.3, true)
			# Cut heartwood face with concentric annual ring
			ci.draw_circle(at, 4.1, EDGE)
			ci.draw_circle(at, 3.3, cut.darkened(0.05 * (row % 2)))
			ci.draw_arc(at, 1.9, 0.0, TAU, 10, col.darkened(0.18), 0.75, true)
			ci.draw_circle(at, 0.7, col.darkened(0.32))
	# Taut hemp lashing strap wrapping cleanly around the bark barrels (mid-log, clear of front cut faces)
	if s >= 1:
		var mid := len_v * 0.48
		var span := 5.5 + s * 3.4
		var top_y := -s * 5.4 - 2.6
		var strap := PackedVector2Array([
			mid + Vector2(-span - 2.0, 2.2),
			mid + Vector2(-2.2, top_y),
			mid + Vector2(span * 0.85, 0.2)
		])
		ci.draw_polyline(strap, EDGE, 2.6, true)
		ci.draw_polyline(strap, ROPE, 1.35, true)

static func _heap_stone(ci: CanvasItem, s: int, col: Color) -> void:
	# Faceted blue-grey dressed & quarried stone blocks
	for row in s + 1:
		var n := s + 2 - row
		for i in n:
			var at := Vector2((i - (n - 1) * 0.5) * 9.2, 0.5 - row * 6.0 + ((i + row) % 2) * 0.8)
			var step := (i + row) % 3
			var tone := col.darkened(0.04) if step == 0 else col.lightened(0.04 * step)
			var w := 5.6
			var h := 4.4
			# Top sunlit bevel
			Art.poly(ci, [at + Vector2(-w + 1.0, -h), at + Vector2(w - 1.2, -h - 0.6), at + Vector2(w + 0.4, -0.6), at + Vector2(-w + 0.6, 0.2)], tone.lightened(0.18), EDGE, 0.9)
			# Front-left midtone face
			Art.poly(ci, [at + Vector2(-w + 0.6, 0.2), at + Vector2(0.8, 0.6), at + Vector2(0.8, h), at + Vector2(-w + 0.4, h - 1.0)], tone, EDGE, 0.9)
			# Front-right shaded face
			Art.poly(ci, [at + Vector2(0.8, 0.6), at + Vector2(w + 0.4, -0.6), at + Vector2(w - 0.4, h - 1.2), at + Vector2(0.8, h)], tone.darkened(0.24), EDGE, 0.9)
			# Subtle sunlit chisel edge highlight
			ci.draw_line(at + Vector2(-w + 1.6, -h + 0.6), at + Vector2(w - 1.6, -h), tone.lightened(0.36), 0.85, true)

static func _heap_ore(ci: CanvasItem, s: int, col: Color) -> void:
	# Jagged dark spirit-iron mineral chunks with glinting copper/gold & steel ore veins
	var vein_gold := Color("e2b85c")
	var vein_steel := Color("b8cbe0")
	for row in s + 1:
		var n := s + 2 - row
		for i in n:
			var at := Vector2((i - (n - 1) * 0.5) * 8.8, 0.5 - row * 6.0)
			var dark := col.darkened(0.14 + 0.05 * ((i + row) % 2))
			var body := [
				at + Vector2(-5.4, 2.2), at + Vector2(-4.4, -3.2), at + Vector2(-0.6, -5.6),
				at + Vector2(4.2, -3.8), at + Vector2(5.6, 1.2), at + Vector2(1.4, 4.0)
			]
			Art.poly(ci, body, dark, EDGE, 1.0)
			# Lit upper-left facet
			Art.poly(ci, [at + Vector2(-4.2, -2.8), at + Vector2(-0.6, -5.0), at + Vector2(2.6, -1.8), at + Vector2(-1.4, 0.4)], col.lightened(0.14))
			# Shaded right facet
			Art.poly(ci, [at + Vector2(2.6, -1.8), at + Vector2(5.0, 1.0), at + Vector2(1.4, 3.4), at + Vector2(-0.4, 0.6)], dark.darkened(0.24))
			# Glinting mineral vein
			var vcol := vein_gold if (i + row) % 2 == 0 else vein_steel
			ci.draw_line(at + Vector2(-2.2, -2.6), at + Vector2(1.4, -0.4), vcol, 1.3, true)
			ci.draw_circle(at + Vector2(-1.6, -2.8), 1.0, Color.WHITE)

static func _heap_rice(ci: CanvasItem, s: int, col: Color) -> void:
	# Plump cinched burlap grain sacks (米袋) with tied neck & tiny cinnabar seal mark
	var tie_col := Color("a8382b")
	for row in s + 1:
		var n := s + 2 - row
		for i in n:
			var at := Vector2((i - (n - 1) * 0.5) * 9.0, 0.5 - row * 6.4)
			var tone := col.darkened(0.05 * ((i + row) % 3))
			# Plump sack belly
			Art.oval(ci, at + Vector2(0, 0.6), Vector2(5.6, 4.8), EDGE)
			Art.oval(ci, at + Vector2(0, 0.6), Vector2(4.7, 3.9), tone)
			# Shaded lower-right curve & sunlit upper-left sheen
			Art.oval(ci, at + Vector2(-1.4, -0.8), Vector2(2.2, 1.6), tone.lightened(0.22))
			# Ruffled tied sack mouth ears
			Art.poly(ci, [at + Vector2(-2.4, -4.4), at + Vector2(-0.6, -6.2), at + Vector2(1.0, -5.8), at + Vector2(2.5, -4.4), at + Vector2(1.2, -3.2), at + Vector2(-1.2, -3.2)], tone.lightened(0.1), EDGE, 0.85)
			# Red hemp cinch cord around neck
			ci.draw_line(at + Vector2(-2.2, -3.4), at + Vector2(2.2, -3.4), EDGE, 2.2, true)
			ci.draw_line(at + Vector2(-2.0, -3.4), at + Vector2(2.0, -3.4), tie_col, 1.1, true)
			# Small stitched red seal diamond on front-row sacks
			if row == 0 and i == floori(n * 0.5):
				Art.poly(ci, [at + Vector2(0, -1.0), at + Vector2(1.5, 0.6), at + Vector2(0, 2.2), at + Vector2(-1.5, 0.6)], Color(tie_col, 0.72))
	# Spilled golden rice grains near front of large heaps
	if s >= 2:
		for g_at: Vector2 in [Vector2(-7.5, 5.0), Vector2(-4.5, 5.8), Vector2(5.5, 5.4), Vector2(8.0, 4.6)]:
			ci.draw_circle(g_at, 1.0, Color("f0dc98"))

static func _heap_herbs(ci: CanvasItem, s: int, col: Color) -> void:
	# Woven bamboo baskets & tied bundles overflowing with jade medicinal leaves and blossoms
	var basket := Color("b88b4c")
	var leaf_hi := col.lightened(0.26)
	var leaf_dk := col.darkened(0.24)
	for row in s + 1:
		var n := s + 2 - row
		for i in n:
			var at := Vector2((i - (n - 1) * 0.5) * 9.0, 0.8 - row * 6.0)
			# Low woven bamboo basket rim
			Art.poly(ci, [at + Vector2(-4.8, -0.8), at + Vector2(4.8, -0.8), at + Vector2(3.8, 3.6), at + Vector2(-3.8, 3.6)], basket.darkened(0.08 * (i % 2)), EDGE, 0.95)
			ci.draw_line(at + Vector2(-4.2, 1.2), at + Vector2(4.2, 1.2), basket.darkened(0.32), 0.8)
			# Overflowing bundled herb foliage (three angled leaf sprays)
			for a_i in 3:
				var dx := (a_i - 1) * 2.8
				var tip := at + Vector2(dx * 1.3, -5.6 + absf(dx) * 0.35)
				Art.poly(ci, [at + Vector2(dx - 2.0, -0.8), tip, at + Vector2(dx + 2.0, -0.8), at + Vector2(dx, 0.6)], leaf_hi if a_i == 1 else (col if a_i == 0 else leaf_dk), EDGE, 0.85)
			# Tiny medicinal coral/ivory blossom dot on top
			var bloom := Color("e86b58") if (i + row) % 2 == 0 else Color("f4ecd2")
			ci.draw_circle(at + Vector2(((i % 3) - 1) * 1.5, -3.4), 1.35, bloom)

static func _heap_hide(ci: CanvasItem, s: int, col: Color) -> void:
	# Stacked folded & draped cured leather pelts (兽皮) with soft cream fleece underside & binding strap
	var suede := Color("efe1c2")
	var fur_dk := col.darkened(0.22)
	var fur_lt := col.lightened(0.18)
	var thong := Color("4f2d18")
	var layers := s + 2
	for k in layers:
		var y := 2.2 - k * 4.4
		var spread := 10.5 + (layers - 1 - k) * 1.4
		var sway := -1.2 if k % 2 == 0 else 1.2
		var pelt_col := col.lightened(0.08 * (k % 2)) if k < layers - 1 else fur_lt
		# Soft cream underside folded edge peeking beneath the pelt
		Art.poly(ci, [
			Vector2(-spread + sway, y + 1.0),
			Vector2(0.0 + sway * 0.4, y + 3.6),
			Vector2(spread + sway, y + 0.6),
			Vector2(spread - 1.2 + sway, y - 1.2),
			Vector2(-spread + 1.2 + sway, y - 1.0)
		], suede, EDGE, 0.9)
		# Draped cured leather pelt body with organic curved corners
		Art.poly(ci, [
			Vector2(-spread + 1.2 + sway, y - 2.6),
			Vector2(-spread * 0.35 + sway, y - 4.4),
			Vector2(spread * 0.35 + sway, y - 4.2),
			Vector2(spread - 1.0 + sway, y - 2.4),
			Vector2(spread + sway, y + 0.2),
			Vector2(0.0 + sway * 0.4, y + 2.0),
			Vector2(-spread + sway, y + 0.4)
		], pelt_col, EDGE, 1.0)
		# Subtle darker dorsal fur stripe across top pelt
		if k == layers - 1:
			Art.poly(ci, [
				Vector2(-spread * 0.42 + sway, y - 3.0),
				Vector2(spread * 0.42 + sway, y - 2.8),
				Vector2(spread * 0.26 + sway, y + 0.2),
				Vector2(-spread * 0.26 + sway, y + 0.2)
			], fur_dk.lightened(0.06))
			# Draped pelt tail tab hanging over front-left corner
			Art.poly(ci, [
				Vector2(-spread * 0.55 + sway, y + 0.8),
				Vector2(-spread * 0.15 + sway, y + 1.5),
				Vector2(-spread * 0.32 + sway, y + 5.2),
				Vector2(-spread * 0.72 + sway, y + 4.0)
			], pelt_col.darkened(0.06), EDGE, 0.9)
	# Twin leather tie thongs cinching the stacked pelts
	var top_y := 2.2 - (layers - 1) * 4.4 - 4.0
	for tx: float in [-3.4, 3.6]:
		ci.draw_line(Vector2(tx, top_y), Vector2(tx, 3.4), EDGE, 2.4, true)
		ci.draw_line(Vector2(tx, top_y), Vector2(tx, 3.4), thong, 1.25, true)

static func _heap_spirit(ci: CanvasItem, s: int, col: Color) -> void:
	# Prismatic cyan-jade spirit crystal spires rising from a low dark-wood cradle
	if s >= 1:
		Art.poly(ci, [Vector2(-10.0 - s * 1.5, 2.0), Vector2(10.0 + s * 1.5, 2.0), Vector2(8.0 + s * 1.2, 5.2), Vector2(-8.0 - s * 1.2, 5.2)], Color("563c28"), EDGE, 0.9)
	for row in s + 1:
		var n := s + 2 - row
		for i in n:
			var at := Vector2((i - (n - 1) * 0.5) * 7.6, 1.5 - row * 5.2)
			var tilt := (i - (n - 1) * 0.5) * 1.4
			var h := 9.2 + ((i + row) % 2) * 2.4
			var tip := at + Vector2(tilt, -h)
			var l_mid := at + Vector2(-3.2 + tilt * 0.3, -h * 0.42)
			var r_mid := at + Vector2(3.2 + tilt * 0.3, -h * 0.36)
			# Left lit crystal facet & right shaded facet
			Art.poly(ci, [at + Vector2(-2.6, 1.4), l_mid, tip, at + Vector2(0.0, 2.2)], col.lightened(0.24), EDGE, 0.9)
			Art.poly(ci, [at + Vector2(0.0, 2.2), tip, r_mid, at + Vector2(2.6, 1.0)], col.darkened(0.14), EDGE, 0.9)
			# Luminous specular ridge down the crystal spine
			ci.draw_line(tip + Vector2(-0.3, 1.6), at + Vector2(-0.4, 0.8), Color("eefcff", 0.9), 1.1, true)
	# Floating qi sparkles around rich spirit heaps
	if s >= 2:
		for sp: Vector2 in [Vector2(-11.0, -9.0 - s * 2.0), Vector2(10.5, -12.0 - s * 1.5), Vector2(1.5, -16.0 - s * 2.5)]:
			ci.draw_circle(sp, 2.2, Color("a8f6ff", 0.34))
			ci.draw_circle(sp, 1.0, Color.WHITE)

## An ox before a cart. `face` 1 to the right, -1 to the left; `now` runs while it walks.
static func cart(ci: CanvasItem, what: String, face: float, now: float) -> void:
	var dir := 1.0 if face >= 0.0 else -1.0
	var f := func(x: float, y: float) -> Vector2: return Vector2(x * dir, y)
	var t := maxf(now, 0.0)
	var moving := t > 0.001
	var bob := absf(sin(t * 6.0)) * 1.1 if moving else 0.0

	# Soft grounded shadow under cart & ox
	Art.oval(ci, f.call(-14, 3.6), Vector2(16.5, 5.2), Color(0.05, 0.03, 0.02, 0.22))
	Art.oval(ci, f.call(17, 3.2), Vector2(14.5, 4.8), Color(0.05, 0.03, 0.02, 0.20))

	# Trailing light dust puffs behind the wheel when walking
	if moving:
		for k in 3:
			var ph := fmod(t * 2.4 + k * 0.33, 1.0)
			var dp: Vector2 = f.call(-24.0 - ph * 11.0, 2.2 - ph * 4.5)
			ci.draw_circle(dp, 2.0 + ph * 2.4, Color(0.76, 0.68, 0.54, (1.0 - ph) * 0.32))

	var wood := Color("84542f")
	var wood_dk := Color("59361c")
	var wood_lt := Color("a87444")
	var iron := Color("434750")

	# 1. Far wheel tucked behind cart bed for 3D depth
	var far_w: Vector2 = f.call(-13.5, -5.2)
	ci.draw_circle(far_w, 6.4, EDGE)
	ci.draw_circle(far_w, 5.0, wood_dk)
	ci.draw_circle(far_w, 2.2, iron.darkened(0.2))

	# 2. Far-side wooden shaft connecting cart to ox yoke
	ci.draw_line(f.call(-6.0, -9.8 - bob), f.call(11.0, -13.0 - bob * 0.6), EDGE, 3.0, true)
	ci.draw_line(f.call(-6.0, -9.8 - bob), f.call(11.0, -13.0 - bob * 0.6), wood_dk, 1.6, true)

	# 3. Cart bed back rail & floor deck
	Art.poly(ci, [f.call(-30.0, -15.5 - bob), f.call(-4.0, -15.5 - bob), f.call(-4.0, -10.5 - bob), f.call(-30.0, -10.5 - bob)], wood_dk, EDGE, 0.9)

	# 4. Loaded cargo inside the cart bed (or folded empty tarp if `what == ""`)
	_cart_cargo(ci, what, dir, bob)

	# 5. Near slatted cart side-frame, stakes & iron corner brackets
	Art.poly(ci, [f.call(-30.5, -10.8 - bob), f.call(-3.5, -10.8 - bob), f.call(-4.8, -4.6 - bob), f.call(-29.2, -4.6 - bob)], wood, EDGE, 1.1)
	ci.draw_line(f.call(-29.5, -8.2 - bob), f.call(-4.2, -8.2 - bob), wood_lt, 1.1, true)
	# Vertical stake posts & upper retaining rail
	for sx: float in [-28.5, -20.5, -12.5, -5.2]:
		ci.draw_line(f.call(sx, -15.2 - bob), f.call(sx, -5.2 - bob), EDGE, 2.6, true)
		ci.draw_line(f.call(sx, -15.2 - bob), f.call(sx, -5.2 - bob), wood_lt, 1.4, true)
	ci.draw_line(f.call(-30.0, -14.2 - bob), f.call(-4.2, -14.2 - bob), EDGE, 2.6, true)
	ci.draw_line(f.call(-30.0, -14.2 - bob), f.call(-4.2, -14.2 - bob), wood_lt, 1.4, true)
	# Iron corner strap accents
	for ix: float in [-29.0, -5.5]:
		ci.draw_line(f.call(ix, -10.5 - bob), f.call(ix, -5.2 - bob), iron, 1.4)

	# 6. Near wooden shaft curving up to the ox shoulder yoke
	var sh0: Vector2 = f.call(-4.5, -8.2 - bob)
	var sh1: Vector2 = f.call(4.0, -9.2 - bob * 0.8)
	var sh2: Vector2 = f.call(14.5, -12.8 - bob * 0.5)
	ci.draw_polyline(PackedVector2Array([sh0, sh1, sh2]), EDGE, 3.6, true)
	ci.draw_polyline(PackedVector2Array([sh0, sh1, sh2]), wood, 2.0, true)

	# 7. Near spoked wooden wheel with iron tire, 8 spokes & bronze hubcap
	var wheel: Vector2 = f.call(-16.5, -2.2)
	ci.draw_circle(wheel, 8.2, EDGE)
	ci.draw_circle(wheel, 7.2, iron)
	ci.draw_circle(wheel, 6.2, wood_lt)
	ci.draw_circle(wheel, 4.6, Color(0.16, 0.11, 0.08, 0.55))
	var spin := t * 2.4 * dir
	for k in 4:
		var ang := spin + k * PI * 0.25
		var dv := Vector2.from_angle(ang) * 5.6
		ci.draw_line(wheel - dv, wheel + dv, EDGE, 2.0, true)
		ci.draw_line(wheel - dv, wheel + dv, wood_lt.lightened(0.12), 1.0, true)
	ci.draw_circle(wheel, 2.4, EDGE)
	ci.draw_circle(wheel, 1.6, Color("d8ab54"))

	# 8. Yoked Draft Ox (黄牛)
	var hide := Color("7c573c")
	var hide_dk := Color("563a26")
	var hide_lt := Color("9d7350")
	var belly := Color("bfa078")
	var hoof := Color("281d18")
	var ox_bob := bob * 0.7

	# Far legs (rear-far & front-far)
	var gait0 := sin(t * 6.0) * 2.6 if moving else 0.0
	var gait1 := sin(t * 6.0 + PI) * 2.6 if moving else 0.0
	_ox_leg(ci, f, 8.5, -7.0 - ox_bob, 8.5 + gait1, 1.8, hide_dk, hoof)
	_ox_leg(ci, f, 20.5, -7.0 - ox_bob, 20.5 + gait0, 1.8, hide_dk, hoof)

	# Swishing tufted tail behind rump
	var sway := sin(t * 4.5) * 1.6 if moving else 0.0
	var t0: Vector2 = f.call(5.2, -13.8 - ox_bob)
	var t1: Vector2 = f.call(2.4, -9.8 - ox_bob + sway * 0.4)
	var t2: Vector2 = f.call(1.8 + sway * 0.5, -5.8 - ox_bob)
	ci.draw_polyline(PackedVector2Array([t0, t1, t2]), EDGE, 2.2, true)
	ci.draw_polyline(PackedVector2Array([t0, t1, t2]), hide_dk, 1.2, true)
	ci.draw_circle(t2, 1.6, hoof)

	# Sculpted muscular barrel torso with shoulder hump (肩峰)
	var body_pts := [
		f.call(5.0, -14.2 - ox_bob),
		f.call(10.5, -16.6 - ox_bob),
		f.call(17.5, -17.6 - ox_bob),
		f.call(23.5, -16.2 - ox_bob),
		f.call(25.8, -11.6 - ox_bob),
		f.call(23.0, -6.2 - ox_bob),
		f.call(15.0, -5.4 - ox_bob),
		f.call(7.8, -6.4 - ox_bob),
		f.call(4.8, -10.2 - ox_bob)
	]
	Art.poly(ci, body_pts, hide, EDGE, 1.2)
	# Warm cream belly highlight & sunlit back highlight
	Art.poly(ci, [f.call(9.0, -7.2 - ox_bob), f.call(21.2, -7.2 - ox_bob), f.call(19.5, -5.8 - ox_bob), f.call(10.5, -5.8 - ox_bob)], belly)
	Art.poly(ci, [f.call(8.0, -15.2 - ox_bob), f.call(17.5, -16.8 - ox_bob), f.call(22.0, -15.2 - ox_bob), f.call(17.0, -13.6 - ox_bob), f.call(9.0, -13.2 - ox_bob)], hide_lt)

	# Near legs (rear-near & front-near)
	_ox_leg(ci, f, 10.5, -6.8 - ox_bob, 10.5 + gait0, 2.4, hide, hoof)
	_ox_leg(ci, f, 22.0, -6.8 - ox_bob, 22.0 + gait1, 2.4, hide, hoof)

	# Carved wooden shoulder yoke (牛轭) with red harness collar & brass throat bell
	var y_top: Vector2 = f.call(20.0, -18.0 - ox_bob)
	var y_mid: Vector2 = f.call(21.8, -12.6 - ox_bob)
	var y_bot: Vector2 = f.call(23.0, -8.4 - ox_bob)
	ci.draw_polyline(PackedVector2Array([y_top, y_mid, y_bot]), EDGE, 4.0, true)
	ci.draw_polyline(PackedVector2Array([y_top, y_mid, y_bot]), wood_lt, 2.3, true)
	ci.draw_line(f.call(14.5, -12.8 - bob * 0.5), y_mid, Color("a8322a"), 1.6, true)
	ci.draw_circle(y_bot + f.call(1.0, 1.5), 1.9, EDGE)
	ci.draw_circle(y_bot + f.call(1.0, 1.5), 1.3, Color("e6bd56"))

	# Ox head, alert ear, sculpted snout, and sweeping ivory crescent horns
	# Far horn (slightly behind brow)
	var fh := PackedVector2Array([f.call(26.2, -16.4 - ox_bob), f.call(28.0, -19.8 - ox_bob), f.call(26.4, -22.2 - ox_bob)])
	ci.draw_polyline(fh, EDGE, 3.0, true)
	ci.draw_polyline(fh, Color("cfc09e"), 1.6, true)
	# Head & muzzle polygon
	var head_pts := [
		f.call(23.6, -16.2 - ox_bob),
		f.call(28.4, -16.8 - ox_bob),
		f.call(32.8, -13.6 - ox_bob),
		f.call(32.2, -10.2 - ox_bob),
		f.call(28.2, -9.6 - ox_bob),
		f.call(23.8, -11.4 - ox_bob)
	]
	Art.poly(ci, head_pts, hide.lightened(0.06), EDGE, 1.1)
	# Dark velvety snout & pale nostril
	Art.poly(ci, [f.call(30.4, -13.6 - ox_bob), f.call(32.8, -13.4 - ox_bob), f.call(32.2, -10.4 - ox_bob), f.call(29.8, -10.4 - ox_bob)], Color("4a3832"), EDGE, 0.8)
	ci.draw_circle(f.call(31.4, -11.8 - ox_bob), 0.75, Color("201614"))
	# Alert ear tucked beside horn
	Art.poly(ci, [f.call(24.6, -15.6 - ox_bob), f.call(22.2, -14.8 - ox_bob), f.call(23.6, -13.2 - ox_bob)], hide_dk, EDGE, 0.85)
	# Dark expressive eye with catchlight
	ci.draw_circle(f.call(27.8, -13.8 - ox_bob), 1.35, Color("1a120e"))
	ci.draw_circle(f.call(27.5, -14.1 - ox_bob), 0.45, Color.WHITE)
	# Near sweeping ivory horn
	var nh := PackedVector2Array([f.call(25.4, -16.2 - ox_bob), f.call(25.8, -20.2 - ox_bob), f.call(28.6, -22.4 - ox_bob)])
	ci.draw_polyline(nh, EDGE, 3.2, true)
	ci.draw_polyline(nh, Color("efe3c4"), 1.8, true)

static func _ox_leg(ci: CanvasItem, f: Callable, x0: float, y0: float, x1: float, y1: float, col: Color, hoof: Color) -> void:
	var p0: Vector2 = f.call(x0, y0)
	var pm: Vector2 = f.call((x0 + x1) * 0.5 + 0.6, (y0 + y1) * 0.5)
	var p1: Vector2 = f.call(x1, y1)
	ci.draw_polyline(PackedVector2Array([p0, pm, p1]), EDGE, 4.0, true)
	ci.draw_polyline(PackedVector2Array([p0, pm, p1]), col, 2.5, true)
	ci.draw_line(p1 + f.call(-1.0, 0.0), p1 + f.call(1.6, 0.2), hoof, 2.4, true)

static func _cart_cargo(ci: CanvasItem, what: String, dir: float, bob: float) -> void:
	var f := func(x: float, y: float) -> Vector2: return Vector2(x * dir, y - bob)
	if what == "":
		# Empty cart: folded burlap cloth & coiled hemp rope resting on deck
		Art.poly(ci, [f.call(-24.0, -13.2), f.call(-11.0, -13.2), f.call(-12.5, -10.5), f.call(-25.0, -10.5)], Color("cbb485"), EDGE, 0.85)
		ci.draw_arc(f.call(-14.0, -12.6), 2.5, 0.0, TAU, 10, ROPE, 1.3, true)
		return
	var col: Color = COLS.get(what, COLS.wood)
	match what:
		"wood":
			# Stacked cut timber logs mounding above the rail and projecting cleanly past the rear tailgate
			for row in 2:
				var n := 3 - row
				for i in n:
					var y := -14.8 - row * 4.0
					var x0 := -32.8 + i * 2.0
					var x1 := -6.2 - i * 0.8
					Art.poly(ci, [f.call(x0, y - 2.2), f.call(x1, y - 2.2), f.call(x1, y + 1.8), f.call(x0, y + 1.8)], col.darkened(0.08 * (i % 2)), EDGE, 0.9)
					ci.draw_circle(f.call(x0, y - 0.2), 2.2, Color("dfc08e"))
		"stone", "ore":
			var glint := what == "ore"
			for i in 5:
				var bx := -25.0 + (i % 3) * 7.8 + (3.8 if i > 2 else 0.0)
				var by := -13.5 - (4.6 if i > 2 else 0.0)
				var step := i % 3
				var tone := col.darkened(0.04) if step == 0 else col.lightened(0.05 * step)
				Art.poly(ci, [f.call(bx - 4.4, by + 2.0), f.call(bx - 3.0, by - 3.2), f.call(bx + 2.4, by - 3.6), f.call(bx + 4.4, by + 1.6)], tone, EDGE, 0.9)
				if glint:
					ci.draw_circle(f.call(bx - 0.6, by - 1.2), 1.1, Color("e8c468") if i % 2 == 0 else Color("cde2f5"))
		"herbs":
			# Overflowing emerald herb bundles with tiny red/white blooms
			for i in 5:
				var bx := -25.0 + (i % 3) * 7.6 + (3.8 if i > 2 else 0.0)
				var by := -13.8 - (4.2 if i > 2 else 0.0)
				Art.oval(ci, f.call(bx, by), Vector2(4.8, 3.6), EDGE)
				Art.oval(ci, f.call(bx, by), Vector2(4.0, 2.9), col.lightened(0.12 * (i % 2)))
				ci.draw_circle(f.call(bx + 1.0, by - 1.4), 1.2, Color("e86b58") if i % 2 == 0 else Color("f4ecd2"))
		"spirit":
			# Glowing cyan spirit crystals mounded in the cart
			Art.oval(ci, f.call(-17.0, -16.5), Vector2(12.5, 6.2), Color("7fd6e0", 0.28))
			for i in 5:
				var bx := -25.0 + (i % 3) * 7.4 + (3.6 if i > 2 else 0.0)
				var by := -12.8 - (3.6 if i > 2 else 0.0)
				var h := 7.2 + (i % 2) * 2.2
				Art.poly(ci, [f.call(bx - 2.6, by + 1.2), f.call(bx - 1.0, by - h), f.call(bx + 2.6, by + 1.0)], col.lightened(0.18 if i > 2 else 0.06), EDGE, 0.9)
				ci.draw_line(f.call(bx - 0.8, by - h + 1.4), f.call(bx - 0.4, by), Color("eefcff", 0.85), 0.9, true)
		_:
			# Plump tied grain sacks (rice) or rolled pelts (hide)
			var is_hide := what == "hide"
			for i in 5:
				var bx := -25.0 + (i % 3) * 7.8 + (3.8 if i > 2 else 0.0)
				var by := -13.6 - (4.6 if i > 2 else 0.0)
				Art.oval(ci, f.call(bx, by), Vector2(4.8, 3.8), EDGE)
				Art.oval(ci, f.call(bx, by), Vector2(4.0, 3.0), col.lightened(0.08 * (i % 2)))
				if is_hide:
					ci.draw_circle(f.call(bx - 2.0, by), 1.6, Color("dfd0b0"))
				else:
					ci.draw_line(f.call(bx - 1.8, by - 3.2), f.call(bx + 1.8, by - 3.2), Color("a8382b"), 1.2, true)
	# Diagonal hemp cargo lashing ropes across the stacked load
	ci.draw_line(f.call(-27.0, -11.0), f.call(-15.0, -19.2), ROPE, 1.2, true)
	ci.draw_line(f.call(-15.0, -19.2), f.call(-7.0, -11.0), ROPE, 1.2, true)
