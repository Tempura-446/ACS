class_name GoodsArt
## Heaps of goods and the ox cart, plainly, for Gemini to paint over. Origin: the middle of the tile, y grows downwards.

const COLS := {"wood": Color("8a5a33"), "stone": Color("9a9890"), "rice": Color("d9c27a"), "herbs": Color("5f9a55"), "ore": Color("6b6f86"), "hide": Color("a77850"), "spirit": Color("7fd6e0")}
const EDGE := Color("2a1a12")

## A heap: `what` lies on top, `size` 0 to 3.
static func heap(ci: CanvasItem, what: String, size: int) -> void:
	var col: Color = COLS.get(what, COLS.wood)
	ci.draw_circle(Vector2(0, 2), 13 + size * 2, Color(0, 0, 0, 0.18))
	for row in size + 1:
		var n := size + 2 - row
		for i in n:
			var at := Vector2((i - (n - 1) / 2.0) * 9.0, -row * 6.5)
			match what:
				"wood":
					ci.draw_circle(at, 5.0, EDGE)
					ci.draw_circle(at, 4.0, col.lightened(0.15))
					ci.draw_arc(at, 2.0, 0, TAU, 8, col.darkened(0.3), 0.8)
				"stone", "ore", "spirit":
					var pts := PackedVector2Array([at + Vector2(-5, 2), at + Vector2(-3, -4), at + Vector2(3, -5), at + Vector2(5.5, 1), at + Vector2(2, 4)])
					ci.draw_colored_polygon(pts, col.lightened(0.08 * (i % 3)))
					ci.draw_polyline(pts + PackedVector2Array([pts[0]]), EDGE, 1.0, true)
				_:
					ci.draw_circle(at, 5.4, EDGE)
					ci.draw_circle(at, 4.5, col)
					ci.draw_line(at + Vector2(-1.5, -4.5), at + Vector2(1.5, -4.5), EDGE, 1.4)

## An ox before a cart. `face` 1 to the right, -1 to the left; `now` runs while it walks.
static func cart(ci: CanvasItem, what: String, face: float, now: float) -> void:
	var f := func(x: float, y: float) -> Vector2: return Vector2(x * face, y)
	ci.draw_circle(Vector2(0, 3), 22, Color(0, 0, 0, 0.16))
	# The cart.
	ci.draw_colored_polygon(PackedVector2Array([f.call(-28, -10), f.call(-4, -10), f.call(-5, -4), f.call(-27, -4)]), Color("7a4f2c"))
	ci.draw_line(f.call(-5, -7), f.call(8, -9), Color("5a3a20"), 2.0, true)
	var col: Color = COLS.get(what, COLS.wood)
	for i in 5:
		var at: Vector2 = f.call(-24 + (i % 3) * 7.5 + (3.5 if i > 2 else 0.0), -13 - (5 if i > 2 else 0))
		ci.draw_circle(at, 4.6, EDGE)
		ci.draw_circle(at, 3.8, col.lightened(0.1 * (i % 2)))
	var wheel: Vector2 = f.call(-16, -2)
	ci.draw_circle(wheel, 7.5, EDGE)
	ci.draw_circle(wheel, 5.8, Color("a87a48"))
	for k in 4: ci.draw_line(wheel - Vector2.from_angle(now * 2.0 + k * PI / 4) * 6.0, wheel + Vector2.from_angle(now * 2.0 + k * PI / 4) * 6.0, EDGE, 1.0)
	# The ox.
	var hide := Color("6d5140")
	for k in 4: ci.draw_line(f.call(10 + k * 4.2, -7), f.call(10 + k * 4.2 + sin(now * 6.0 + k * 2.1) * 2.0, 1), hide.darkened(0.25), 2.6)
	ci.draw_set_transform(f.call(16, -10), 0, Vector2(1.7, 1))
	ci.draw_circle(Vector2.ZERO, 6.2, hide)
	ci.draw_set_transform(Vector2.ZERO)
	ci.draw_circle(f.call(27, -12), 4.4, hide.lightened(0.08))
	ci.draw_arc(f.call(27, -17), 4.0, PI * 0.1, PI * 0.9, 8, Color("e6d8b8"), 1.8, true)
