class_name WarmView
## The rooms of heat and cold from above: a cellar of straw and ice, a chamber of frost, and one over a coal bed.

static func inside(ci: CanvasItem, type: String, w: float, d: float) -> void:
	match type:
		"cellar":
			for i in 7:
				var x := 6.0 + i % 3 * (w - 22) / 2.0
				var y := 6.0 + i / 3 * 15.0
				House.box(ci, x, y, 0, 13, 11, 10 + i % 2 * 5, Color("a9dcee") if i % 2 else Color("c9ecf5"))
			for i in 16: ci.draw_line(House.p3(5 + i * 29 % int(w - 12), 5 + i * 17 % int(d - 12)), House.p3(9 + i * 29 % int(w - 12), 7 + i * 17 % int(d - 12)), Color("d2b468"), 1.3)
			House.box(ci, w - 20, d - 20, 0, 13, 12, 12, Color("6b4a30"))
		"frost":
			for q: Array in [[30.0, 1.6], [20.0, 1.0]]: House.ring(ci, w / 2, d / 2, 0, q[0], Color("9fe4ff"), q[1])
			for x: float in [w * 0.3, w * 0.7]:
				House.box(ci, x - 11, d / 2 - 8, 0, 22, 17, 6, Color("8fd0ea"))
				House.disc(ci, x, d / 2, 7, 6.5, Color("e8faff"))
			for i in 9:
				var at := Vector2(7 + i * 41 % int(w - 14), 6 if i % 2 else 11)
				var tall := 16.0 + i * 7 % 15
				ci.draw_colored_polygon(PackedVector2Array([House.p3(at.x - 4, at.y), House.p3(at.x, at.y, tall), House.p3(at.x + 4, at.y)]), Color("b9ecfb") if i % 2 else Color("7cc4e6"))
				ci.draw_line(House.p3(at.x, at.y, tall), House.p3(at.x + 1, at.y, 2), Color("f2fdff"), 1.2)
		"kiln":
			House.box(ci, 6, 5, 0, w - 12, 13, 7, Color("4a3230"))
			for i in 13:
				var at := House.p3(11 + i * 31 % int(w - 22), 9 + i % 3 * 3, 8)
				ci.draw_circle(at, 3.2, Color("ff7a2a") if i % 2 else Color("c23c1c"))
				ci.draw_circle(at, 1.5, Color("ffe08a"))
			for x: float in [w * 0.3, w * 0.7]:
				House.box(ci, x - 11, d / 2 + 1, 0, 22, 17, 6, Color("7a4433"))
				House.disc(ci, x, d / 2 + 9, 7, 6.5, Color("d85a34"))
			for q: Array in [[30.0, 1.6], [20.0, 1.0]]: House.ring(ci, w / 2, d / 2 + 6, 0, q[0], Color("ffa04a"), q[1])
