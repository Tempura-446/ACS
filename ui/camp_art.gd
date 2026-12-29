class_name CampArt
## A camp in the field: tents of undyed cloth, a rack of spears, a banner. Drawn simply, until somebody paints it better.

const CLOTH := Color("d9cba6")
const SHADE := Color("a8966c")
const DARK := Color("4a3a28")
const INK := Color("241a14")

## what: "tent", "banner" or "rack". flag: the colour of the cloth on the pole.
static func draw(ci: CanvasItem, what: String, flag: Color, t := 0.0) -> void:
	ci.draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.45))
	ci.draw_circle(Vector2.ZERO, 34 if what == "tent" else 12, Color(0, 0, 0, 0.28))
	ci.draw_set_transform(Vector2.ZERO)
	match what:
		"tent":
			var top := Vector2(-4, -44)
			var back := Vector2(20, -50)
			ci.draw_colored_polygon(PackedVector2Array([top, back, Vector2(38, -10), Vector2(16, 6)]), SHADE)
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-34, -4), top, Vector2(16, 6)]), CLOTH)
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-14, 0.5), top + Vector2(0, 9), Vector2(0, 3)]), DARK)
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-14, 0.5), top + Vector2(0, 9), Vector2(-19, 0)]), CLOTH.lightened(0.18))
			for i in 3:
				var k := 0.25 + i * 0.25
				ci.draw_line(top.lerp(back, k), Vector2(16, 6).lerp(Vector2(38, -10), k), Color(DARK, 0.25), 1, true)
			ci.draw_polyline(PackedVector2Array([Vector2(-34, -4), top, back, Vector2(38, -10), Vector2(16, 6), Vector2(-34, -4)]), INK, 1.4, true)
			ci.draw_line(top, Vector2(16, 6), INK, 1.2, true)
			ci.draw_line(top, top + Vector2(-5, -8), DARK, 2, true)
			ci.draw_line(Vector2(38, -10), Vector2(47, -4), Color(DARK, 0.7), 1, true)
			ci.draw_line(Vector2(-34, -4), Vector2(-43, 1), Color(DARK, 0.7), 1, true)
		"banner":
			ci.draw_line(Vector2.ZERO, Vector2(0, -92), INK, 4, true)
			ci.draw_line(Vector2.ZERO, Vector2(0, -92), Color("8a6a42"), 2.2, true)
			ci.draw_circle(Vector2(0, -94), 3, Color("e2bd62"))
			var upper := PackedVector2Array()
			var lower := PackedVector2Array()
			for i in 7:
				var sway := sin(t * 2.4 - i * 0.8) * i * 0.7
				upper.append(Vector2(i * 6, -88 + sway))
				lower.append(Vector2(i * 6, -52 + sway + (0 if i < 6 else 7)))
			lower.reverse()
			ci.draw_colored_polygon(upper + lower, flag)
			ci.draw_polyline(upper + lower + PackedVector2Array([upper[0]]), INK, 1.2, true)
			ci.draw_arc(Vector2(18, -70 + sin(t * 2.4 - 2.4) * 2), 7, 0, TAU, 18, Color("e2bd62"), 1.8, true)
		"rack":
			for x: int in [-14, 14]: ci.draw_line(Vector2(x, 0), Vector2(x, -22), DARK, 3, true)
			ci.draw_line(Vector2(-18, -18), Vector2(18, -18), DARK, 3, true)
			for i in 5:
				var x := -12.0 + i * 6
				ci.draw_line(Vector2(x - 2, 2), Vector2(x + 2, -40), Color("8a6a42"), 1.8, true)
				ci.draw_colored_polygon(PackedVector2Array([Vector2(x + 0.2, -40), Vector2(x + 2.2, -50), Vector2(x + 4, -40)]), Color("c9d1d3"))
