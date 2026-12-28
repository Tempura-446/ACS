class_name RoadArt
## Worn earth, gravel and the mountain gate 山门, drawn plainly for Gemini to paint over. Tiles are drawn on the ground layer with
## the middle of the tile at `at`; the gate stands with the middle of its threshold at 0, 0 and spans three tiles from west to east.

const INK := Color("1d1310")

static func _joins(all: Dictionary, p: Vector2i) -> Array:
	return [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].filter(func(v: Vector2i) -> bool: return all.has(p + v))

## A band of ground from the middle of the tile to each neighbour that is a way too, so that corners and crossings come by themselves.
static func band(ci: CanvasItem, p: Vector2i, ways: Dictionary, wide: float, col: Color) -> void:
	var mid := Vector2(p) + Vector2(0.5, 0.5)
	var pts := PackedVector2Array()
	for i in 14: pts.append(Art.iso(mid + Vector2.from_angle(i * TAU / 14) * wide))
	ci.draw_colored_polygon(pts, col)
	for v: Vector2i in _joins(ways, p):
		var side := Vector2(v).orthogonal() * wide
		var end := mid + Vector2(v) * 0.52
		ci.draw_colored_polygon(PackedVector2Array([Art.iso(mid + side), Art.iso(end + side), Art.iso(end - side), Art.iso(mid - side)]), col)

static func trail(ci: CanvasItem, p: Vector2i, ways: Dictionary) -> void:
	band(ci, p, ways, 0.34, Color(0.52, 0.41, 0.26, 0.42))
	band(ci, p, ways, 0.22, Color(0.62, 0.50, 0.33, 0.6))

static func gravel(ci: CanvasItem, p: Vector2i, ways: Dictionary) -> void:
	band(ci, p, ways, 0.46, Color("5d5341"))
	band(ci, p, ways, 0.40, Color("a89a7c"))
	for k in 11:
		var n := hash(p * 31 + Vector2i(k, k * 7))
		var at := Vector2(p) + Vector2(0.5, 0.5) + Vector2(n % 60 - 30, n / 64 % 60 - 30) / 100.0
		Art.oval(ci, Art.iso(at), Vector2(1.7 + n % 3 * 0.5, 1.1), [Color("c9bd9f"), Color("8a7d62"), Color("d8cfb6")][k % 3])

## Three grades: two posts and a beam; carved stone with one roof; three roofs of glazed tile.
static func gate(ci: CanvasItem, grade: int, name_: String) -> void:
	# x runs along the gate, y up, z towards the one who enters.
	var at := func(x: float, y: float, z := 0.0) -> Vector2: return Art.iso(Vector2(x, z)) - Vector2(0, y)
	var box := func(x0: float, x1: float, y0: float, y1: float, deep: float, col: Color) -> void:
		Art.poly(ci, [at.call(x1, y0, -deep), at.call(x1, y0, deep), at.call(x1, y1, deep), at.call(x1, y1, -deep)], col.darkened(0.25), INK, 1.0)
		Art.poly(ci, [at.call(x0, y0, deep), at.call(x1, y0, deep), at.call(x1, y1, deep), at.call(x0, y1, deep)], col, INK, 1.0)
		Art.poly(ci, [at.call(x0, y1, -deep), at.call(x1, y1, -deep), at.call(x1, y1, deep), at.call(x0, y1, deep)], col.lightened(0.2), INK, 0.8)
	var roof := func(x0: float, x1: float, y: float, high: float, col: Color) -> void:
		var d := 0.42
		Art.poly(ci, [at.call(x0, y, -d), at.call(x1, y, -d), at.call(x1 - 0.12, y + high, 0), at.call(x0 + 0.12, y + high, 0)], col.darkened(0.3), INK, 1.0)
		Art.poly(ci, [at.call(x0 - 0.1, y + 3, d), at.call(x0 + 0.15, y - 1, d), at.call(x1 - 0.15, y - 1, d), at.call(x1 + 0.1, y + 3, d), at.call(x1 - 0.12, y + high, 0), at.call(x0 + 0.12, y + high, 0)], col, INK, 1.2)
		var n := int((x1 - x0) * 5)
		for i in range(1, n): ci.draw_line(at.call(lerpf(x0, x1, i / float(n)), y - 0.5, d), at.call(lerpf(x0 + 0.12, x1 - 0.12, i / float(n)), y + high - 1, 0), col.darkened(0.28), 0.9, true)
		ci.draw_line(at.call(x0 + 0.1, y + high, 0), at.call(x1 - 0.1, y + high, 0), Color("e0b95c") if grade > 2 else col.darkened(0.45), 3.0, true)
	var post := [Color("8a4b2f"), Color("b9bdb3"), Color("a5372a")][grade - 1] as Color
	var tile := [Color("6d5a41"), Color("4e6b72"), Color("2f7d78")][grade - 1] as Color
	var high: float = [62.0, 76.0, 84.0][grade - 1]
	Art.poly(ci, [at.call(-1.6, 0, -0.4), at.call(1.6, 0, -0.4), at.call(1.6, 0, 0.5), at.call(-1.6, 0, 0.5)], Color(0, 0, 0, 0.22))
	var xs: Array = [-1.3, 1.3] if grade == 1 else [-1.4, -0.72, 0.72, 1.4]
	for x: float in xs:
		var inner := absf(x) < 1.0
		if grade > 1: box.call(x - 0.17, x + 0.17, 0, 9, 0.2, Color("8f9a93"))
		box.call(x - 0.09, x + 0.09, 9 if grade > 1 else 0, high if inner or grade == 1 else high - 18, 0.09, post)
	if grade == 1:
		box.call(-1.5, 1.5, high - 12, high - 6, 0.08, post.lightened(0.08))
		roof.call(-1.55, 1.55, high, 9, tile)
	else:
		for s: float in [-1.0, 1.0]:
			var x0 := minf(s * 1.4, s * 0.72)
			box.call(x0, x0 + 0.68, high - 31, high - 24, 0.07, post.lightened(0.1))
			roof.call(x0 - 0.18, x0 + 0.86, high - 17, 13, tile)
		box.call(-0.75, 0.75, high - 17, high - 8, 0.08, post.lightened(0.1))
		if grade == 3: roof.call(-1.0, 1.0, high + 1, 11, tile)
		roof.call(-0.86, 0.86, high + (13 if grade == 3 else 1), 15, tile)
	# The board with our name.
	var y := high - (30.0 if grade == 1 else 32.0)
	ci.draw_set_transform_matrix(ci.get_meta("base", Transform2D.IDENTITY) * Transform2D(Vector2(1, 0.5), Vector2(0, 1), at.call(0, y, 0.12)))
	ci.draw_rect(Rect2(-22, -9, 44, 17), Look.GOLD)
	ci.draw_rect(Rect2(-20.5, -7.5, 41, 14), Color("26353f"))
	ci.draw_string(preload("res://fonts/alegreya-sans-latin-700-normal.woff2") as Font, Vector2(-20, 4), name_, HORIZONTAL_ALIGNMENT_CENTER, 40, 10, Color("f6e2a4"))
	ci.draw_set_transform_matrix(ci.get_meta("base", Transform2D.IDENTITY))
