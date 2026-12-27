class_name StallArt
## Four distinct stalls on market evening: `art/pictures/sprites/stall0.png` to `stall3.png` when there are such
## pictures, and crafted procedural night-market stalls until then (foot at Vector2.ZERO, inside 96 x 128).

const CLOTH := ["8e2f2a", "2f5d62", "8a6a2c", "4d3f72"]
const STRIPE := ["e8d4a6", "d8ece6", "f2dfae", "d8cee8"]

static func draw(ci: CanvasItem, i: int) -> void:
	var kind := posmod(i, 4)
	var made := Pictures.find("sprites/stall%d" % kind, Art.CELL)
	if made:
		ci.draw_texture_rect(made, Rect2(-Art.FOOT, Art.CELL), false)
		return
	var cloth := Color(CLOTH[kind])
	var stripe := Color(STRIPE[kind])
	var wood := Color("623e24")
	var dark_w := wood.darkened(0.32)
	var gold := Color("e2b958")
	var ink := Color("20130f")

	var poly := func(c: Color, pts: Array) -> void:
		ci.draw_colored_polygon(PackedVector2Array(pts), c)
		ci.draw_polyline(PackedVector2Array(pts + [pts[0]]), ink, 1.0, true)

	# 1. Grounded stall shadow & warm evening lantern spill pool
	Art.oval(ci, Vector2(0, 2), Vector2(34, 13), Color(0.05, 0.03, 0.02, 0.34))
	Art.oval(ci, Vector2(18, -2), Vector2(20, 8), Color("ffaa3c", 0.16))

	# 2. Back timber frame posts (drawn behind the counter)
	for bp: Vector2 in [Vector2(-25, -14), Vector2(25, -14)]:
		ci.draw_line(bp, bp - Vector2(0, 48), ink, 4.4)
		ci.draw_line(bp, bp - Vector2(0, 48), dark_w, 2.4)

	# 3. Carved wooden market counter with draped brocade tablecloth & gilded hem trim
	poly.call(cloth.darkened(0.16), [Vector2(-28, -18), Vector2(0, -7), Vector2(0, 8), Vector2(-28, -3)])
	poly.call(cloth.darkened(0.34), [Vector2(28, -18), Vector2(0, -7), Vector2(0, 8), Vector2(28, -3)])
	# Subtle gilded cloth hem trim & vertical cloth pleats strictly within cloth bounds
	ci.draw_line(Vector2(-27, -6), Vector2(-1, 5), Color(gold, 0.72), 1.2, true)
	ci.draw_line(Vector2(27, -6), Vector2(1, 5), Color(gold, 0.52), 1.2, true)
	for px: float in [-18.0, -9.0]:
		var dy := (px + 28.0) * (11.0 / 28.0)
		ci.draw_line(Vector2(px, -16.5 + dy), Vector2(px, -4.5 + dy), Color(cloth.darkened(0.45), 0.5), 1.0)
	# Wooden counter top with lit tabletop bevel
	poly.call(wood.lightened(0.16), [Vector2(-29, -18), Vector2(0, -7), Vector2(29, -18), Vector2(0, -29)])
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-25, -18), Vector2(0, -9), Vector2(25, -18), Vector2(0, -27)]), wood.lightened(0.24))

	# 4. Distinct stall wares arranged neatly on the counter (zero text)
	_wares(ci, kind, ink, gold)

	# 5. Front timber corner posts grounded cleanly to counter foot & diagonal knee-braces
	for fp: Vector2 in [Vector2(-26, -1.5), Vector2(26, -1.5)]:
		ci.draw_line(fp, fp - Vector2(0, 51.5), ink, 4.4)
		ci.draw_line(fp, fp - Vector2(0, 51.5), wood.lightened(0.06), 2.4)
	ci.draw_line(Vector2(-26, -42), Vector2(-18, -49), dark_w, 1.8, true)
	ci.draw_line(Vector2(26, -42), Vector2(18, -49), dark_w, 1.8, true)

	# 6. Pitched striped silk canopy with scalloped front valance & wooden ridge pole
	var left_roof := [Vector2(-35, -51), Vector2(0, -39), Vector2(0, -64), Vector2(-24, -71)]
	var right_roof := [Vector2(35, -51), Vector2(0, -39), Vector2(0, -64), Vector2(24, -71)]
	poly.call(cloth, left_roof)
	poly.call(cloth.lightened(0.12), right_roof)
	# Symmetric woven silk canopy stripes on both roof slopes (outer -> center)
	for k in 2:
		var u0 := 0.22 + k * 0.40
		var u1 := u0 + 0.16
		var la := Vector2(-35, -51).lerp(Vector2(0, -39), u0)
		var lb := Vector2(-35, -51).lerp(Vector2(0, -39), u1)
		var lt0 := Vector2(-24, -71).lerp(Vector2(0, -64), u0)
		var lt1 := Vector2(-24, -71).lerp(Vector2(0, -64), u1)
		ci.draw_colored_polygon(PackedVector2Array([la, lb, lt1, lt0]), Color(stripe, 0.72))
		var ra := Vector2(35, -51).lerp(Vector2(0, -39), u0)
		var rb := Vector2(35, -51).lerp(Vector2(0, -39), u1)
		var rt0 := Vector2(24, -71).lerp(Vector2(0, -64), u0)
		var rt1 := Vector2(24, -71).lerp(Vector2(0, -64), u1)
		ci.draw_colored_polygon(PackedVector2Array([ra, rb, rt1, rt0]), Color(stripe, 0.82))
	# Ridge pole with twin gilded finial tips
	ci.draw_line(Vector2(-25, -71), Vector2(0, -64), ink, 3.2, true)
	ci.draw_line(Vector2(25, -71), Vector2(0, -64), ink, 3.2, true)
	ci.draw_line(Vector2(-25, -71), Vector2(0, -64), gold, 1.5, true)
	ci.draw_line(Vector2(25, -71), Vector2(0, -64), gold, 1.5, true)
	ci.draw_circle(Vector2(0, -64.5), 2.2, gold)
	# Scalloped gilded valance fringe along front eave edges
	for k in 5:
		var t := (float(k) + 0.5) / 5.0
		var lp := Vector2(-34, -50).lerp(Vector2(-1, -39), t)
		var rp := Vector2(1, -39).lerp(Vector2(34, -50), t)
		ci.draw_circle(lp + Vector2(0, 2.2), 2.5, cloth.darkened(0.22))
		ci.draw_circle(rp + Vector2(0, 2.2), 2.5, cloth.darkened(0.08))
	ci.draw_line(Vector2(-35, -51), Vector2(0, -39), Color(gold, 0.85), 1.3, true)
	ci.draw_line(Vector2(0, -39), Vector2(35, -51), Color(gold, 0.85), 1.3, true)

	# 7. Hanging yellow talisman strips on Stall 1 anchored along front V-eave (drawn after valance)
	if kind == 1:
		for hx: float in [-13.0, 0.0, 13.0]:
			var hy := -39.0 - absf(hx) * (12.0 / 35.0) + 2.4
			ci.draw_rect(Rect2(hx - 2.0, hy - 0.5, 4.0, 7.5), ink)
			ci.draw_rect(Rect2(hx - 1.4, hy, 2.8, 6.4), Color("e8be4a"))
			ci.draw_line(Vector2(hx, hy + 1.4), Vector2(hx, hy + 5.0), Color("b6241a"), 1.0)

	# 8. Glowing evening paper lanterns hanging cleanly from the front eaves
	_lantern(ci, Vector2(27, -40), 5.4, Color("f09c38"), ink, gold)
	_lantern(ci, Vector2(-26, -42), 4.0, Color("e67834"), ink, gold)

static func _lantern(ci: CanvasItem, at: Vector2, r: float, col: Color, ink: Color, gold: Color) -> void:
	ci.draw_line(at + Vector2(0, -r - 2.6), at + Vector2(0, -r), ink, 1.1)
	ci.draw_circle(at, r * 2.1, Color(col, 0.16))
	ci.draw_circle(at, r * 1.4, Color(col, 0.28))
	Art.oval(ci, at, Vector2(r * 0.92, r * 1.05), ink)
	Art.oval(ci, at, Vector2(r * 0.78, r * 0.92), col)
	Art.oval(ci, at + Vector2(-r * 0.15, -r * 0.1), Vector2(r * 0.42, r * 0.58), Color("fff0b4"))
	ci.draw_line(at + Vector2(-r * 0.55, -r * 0.88), at + Vector2(r * 0.55, -r * 0.88), gold, 1.4)
	ci.draw_line(at + Vector2(-r * 0.50, r * 0.88), at + Vector2(r * 0.50, r * 0.88), gold, 1.4)
	ci.draw_line(at + Vector2(0, r * 0.95), at + Vector2(0, r * 0.95 + 4.5), Color("c83426"), 1.3)

static func _wares(ci: CanvasItem, kind: int, ink: Color, gold: Color) -> void:
	match kind:
		0:
			# Pills & Herbs Apothecary Stall: elixir gourds, celadon pill bottles & bundled herbs
			for g_at: Vector2 in [Vector2(-13, -19), Vector2(-6, -22)]:
				ci.draw_circle(g_at, 3.6, ink)
				ci.draw_circle(g_at, 2.7, Color("d8923a"))
				ci.draw_circle(g_at + Vector2(0, -3.5), 2.3, ink)
				ci.draw_circle(g_at + Vector2(0, -3.5), 1.6, Color("e6aa4c"))
			for jp: Array in [[Vector2(3, -16), Color("6eb89c")], [Vector2(10, -19), Color("e8e2ce")], [Vector2(15, -21), Color("6eb89c")]]:
				var p: Vector2 = jp[0]
				ci.draw_rect(Rect2(p + Vector2(-2.6, -5.5), Vector2(5.2, 6.0)), ink)
				ci.draw_rect(Rect2(p + Vector2(-1.8, -4.7), Vector2(3.6, 4.4)), jp[1])
				ci.draw_circle(p + Vector2(0, -5.6), 1.2, Color("c43828"))
			Art.oval(ci, Vector2(-3, -14), Vector2(5.2, 2.6), Color("56984c"))
			ci.draw_line(Vector2(-6, -14), Vector2(0, -14), Color("b84430"), 1.2)
		1:
			# Talismans & Spirit Blades Stall: yellow talisman stacks + gleaming dagger on wooden rack
			for tp: Vector2 in [Vector2(-13, -18), Vector2(-6, -15)]:
				Art.poly(ci, [tp + Vector2(-4.5, 0), tp + Vector2(0.5, -2.5), tp + Vector2(5.5, 0), tp + Vector2(0.5, 2.5)], Color("e8be4a"), ink, 0.9)
				ci.draw_line(tp + Vector2(-2.2, 0), tp + Vector2(3.0, 0), Color("b6241a"), 1.1)
			ci.draw_line(Vector2(2, -16), Vector2(18, -24), ink, 4.2, true)
			ci.draw_line(Vector2(5, -17.5), Vector2(17, -23.5), Color("e4f2fa"), 2.0, true)
			ci.draw_line(Vector2(3.5, -14.5), Vector2(7.5, -19.5), gold, 1.8, true)
		2:
			# Scrolls, Manuals & Jade Curios Stall: rolled silk scrolls, jade bi-disc & spirit crystal
			for sp: Array in [[Vector2(-15, -19), Color("3c6e98")], [Vector2(-10, -16.5), Color("ede2c6")], [Vector2(-5, -14), Color("a23e2e")]]:
				var p: Vector2 = sp[0]
				ci.draw_line(p + Vector2(-4, 2), p + Vector2(5, -2.5), ink, 4.4, true)
				ci.draw_line(p + Vector2(-3.5, 1.8), p + Vector2(4.5, -2.2), sp[1], 2.6, true)
				ci.draw_circle(p + Vector2(-4, 2), 1.2, gold)
				ci.draw_circle(p + Vector2(5, -2.5), 1.2, gold)
			ci.draw_circle(Vector2(6, -21), 5.2, ink)
			ci.draw_circle(Vector2(6, -21), 4.2, Color("66c8a2"))
			ci.draw_circle(Vector2(6, -21), 1.6, Color("3c281c"))
			Art.poly(ci, [Vector2(14, -17), Vector2(16, -25), Vector2(19, -18), Vector2(16.5, -15.5)], Color("80d8f2"), ink, 1.0)
		3:
			# Night Tea, Snacks & Curios Stall: clay teapot, porcelain cups & bamboo steamer basket
			ci.draw_circle(Vector2(-10, -19), 4.6, ink)
			ci.draw_circle(Vector2(-10, -19), 3.6, Color("7e3a28"))
			ci.draw_circle(Vector2(-10, -22.2), 1.4, Color("a8543a"))
			ci.draw_line(Vector2(-10, -25), Vector2(-9, -30), Color("f4f2ea", 0.45), 1.1, true)
			for cp: Vector2 in [Vector2(-1, -15), Vector2(4, -17), Vector2(-3, -18)]:
				ci.draw_circle(cp, 2.1, ink)
				ci.draw_circle(cp, 1.4, Color("f5efe0"))
			Art.oval(ci, Vector2(12, -19), Vector2(6.5, 3.6), ink)
			Art.oval(ci, Vector2(12, -19.5), Vector2(5.6, 3.0), Color("c49a52"))
			for bp: Vector2 in [Vector2(10, -20.5), Vector2(14, -20.5), Vector2(12, -18.8)]:
				ci.draw_circle(bp, 1.8, Color("f6e4b4"))
