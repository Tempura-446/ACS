class_name CellView
## The holding cell from above: straw, a bench, a bucket and a row of bars.

static func inside(ci: CanvasItem, w: float, d: float) -> void:
	for i in 26:
		var at := Vector2(9 + (i * 37) % int(w - 18), 9 + (i * 23) % int(d - 26))
		ci.draw_line(House.p3(at.x, at.y), House.p3(at.x + 5 - i % 3 * 3, at.y + 3 - i % 4), Color("cda95a") if i % 2 else Color("a9843c"), 1.4)
	House.box(ci, 6, 6, 0, w - 26, 9, 9, Color("6b4a30"))
	House.box(ci, w - 16, 8, 0, 9, 9, 10, Color("5d6a70"))
	House.disc(ci, w - 11.5, 12.5, 10, 3.6, Color("7fa9b5"))
	for k in int(w / 7): House.rod(ci, Vector3(5 + k * 7.2, d - 9, 0), Vector3(5 + k * 7.2, d - 9, 25), Color("3f4448"), 1.8)
	House.rod(ci, Vector3(4, d - 9, 25), Vector3(w - 4, d - 9, 25), Color("4e555a"), 2.4)
	House.rod(ci, Vector3(4, d - 9, 9), Vector3(w - 4, d - 9, 9), Color("4e555a"), 1.6)
