class_name StallArt
## A stall on market evening: `art/sprites/stall0.png` to `stall3.png` when there are such pictures, and a plain one until then.

const CLOTH := ["8e2f2a", "2f5d62", "8a6a2c", "4d3f72"]

static func draw(ci: CanvasItem, i: int) -> void:
	var made := Pictures.find("sprites/stall%d" % (i % 4), Art.CELL)
	if made:
		ci.draw_texture_rect(made, Rect2(-Art.FOOT, Art.CELL), false)
		return
	var cloth := Color(CLOTH[i % 4])
	var wood := Color("5a3d26")
	var ink := Color("2a1c14")
	var shape := func(c: Color, pts: Array) -> void:
		ci.draw_colored_polygon(PackedVector2Array(pts), c)
		ci.draw_polyline(PackedVector2Array(pts + [pts[0]]), ink, 1.0)
	for p: Vector2 in [Vector2(-26, -6), Vector2(26, -6), Vector2(-26, -14), Vector2(26, -14)]: ci.draw_line(p, p - Vector2(0, 46), wood, 2.5)
	# The table with its cloth, and three heaps of goods.
	shape.call(wood.lightened(0.15), [Vector2(-28, -18), Vector2(0, -8), Vector2(28, -18), Vector2(0, -28)])
	shape.call(cloth.darkened(0.15), [Vector2(-28, -18), Vector2(0, -8), Vector2(0, 6), Vector2(-28, -4)])
	shape.call(cloth.darkened(0.35), [Vector2(28, -18), Vector2(0, -8), Vector2(0, 6), Vector2(28, -4)])
	for x: Array in [[Vector2(-12, -21), "d9b45a"], [Vector2(2, -17), "6f9e6a"], [Vector2(13, -22), "c9c3b4"]]:
		ci.draw_circle(x[0], 5, ink)
		ci.draw_circle(x[0], 4, Color(x[1]))
	# The awning, and a lantern that hangs from it.
	shape.call(cloth, [Vector2(-34, -52), Vector2(0, -40), Vector2(0, -62), Vector2(-22, -68)])
	shape.call(cloth.lightened(0.12), [Vector2(34, -52), Vector2(0, -40), Vector2(0, -62), Vector2(22, -68)])
	ci.draw_line(Vector2(27, -52), Vector2(27, -44), ink, 1.0)
	ci.draw_circle(Vector2(27, -39), 6, ink)
	ci.draw_circle(Vector2(27, -39), 5, Color("e8a03c"))
