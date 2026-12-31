class_name CraftArt
## What stands in a workshop 工坊, by its craft. A plain first drawing: a long bench, shelves, and the one thing by which each
## craft is known.

const WOOD := Color("7a5236")
const DARK := Color("4a3024")

static func inside(ci: CanvasItem, ware: String, w: float, d: float) -> void:
	# A shelf along the back wall, with what is finished.
	House.box(ci, 12, 10, 0, w - 24, 9, 16, DARK)
	var hue: Color = {"tea": Color("5f8f56"), "wine": Color("a8623a"), "silk": Color("4f79b8"), "paper": Color("f0e6cc"), "incense": Color("b9803e"), "tools": Color("aab6bf"), "china": Color("cfe3ec")}.get(ware, WOOD)
	for i in 6:
		House.disc(ci, 19 + i * (w - 38) / 5.0, 15, 16.5, 3.4, hue.darkened(0.12 * (i % 2)))
		House.disc(ci, 19 + i * (w - 38) / 5.0, 15, 20.0, 2.6, hue.lightened(0.15))
	# The bench in front.
	House.box(ci, 14, d - 34, 0, w * 0.45, 13, 9, WOOD)
	match ware:
		"tea":
			for i in 3: _tray(ci, w - 30, 34 + i * 17, Color("6f9c55").darkened(i * 0.08))
			for i in 2: House.disc(ci, 22 + i * 14, d - 27, 9.5, 4.6, Color("86ad5e"))
		"wine":
			for i in 4:
				var x := w - 34 + (i % 2) * 16.0
				var y := 38 + (i / 2) * 22.0
				House.disc(ci, x, y, 0, 6.5, Color("6b3b26"))
				House.disc(ci, x, y, 6, 7.4, Color("834a2d"))
				House.disc(ci, x, y, 12, 5.0, Color("b5402e"))
			House.disc(ci, 26, d - 27, 9.5, 5.0, Color("efe3c0"))
		"silk":
			House.box(ci, w - 42, 34, 0, 28, 30, 7, WOOD)
			for x: float in [w - 41.0, w - 15.0]: House.rod(ci, Vector3(x, 38, 7), Vector3(x, 38, 28), WOOD.lightened(0.1), 2.4)
			House.quad(ci, House.p3(w - 40, 38, 9), House.p3(w - 16, 38, 9), House.p3(w - 16, 38, 26), House.p3(w - 40, 38, 26), Color("4f79b8"))
			for i in 5: ci.draw_line(House.p3(w - 37 + i * 4.5, 38, 9), House.p3(w - 37 + i * 4.5, 38, 26), Color("e8cf8f"), 1.0)
			for i in 2: House.rod(ci, Vector3(18 + i * 16, d - 30, 11), Vector3(28 + i * 16, d - 24, 11), [Color("c0504a"), Color("5f9f82")][i], 4.0)
		"paper":
			House.box(ci, w - 42, 36, 0, 28, 20, 8, Color("5b5f62"))
			House.quad(ci, House.p3(w - 39, 39, 8.4), House.p3(w - 17, 39, 8.4), House.p3(w - 17, 53, 8.4), House.p3(w - 39, 53, 8.4), Color("dfe7e2"), false)
			for i in 4: House.quad(ci, House.p3(17 + i, d - 32, 9.4 + i), House.p3(40 + i, d - 32, 9.4 + i), House.p3(40 + i, d - 23, 9.4 + i), House.p3(17 + i, d - 23, 9.4 + i), Color("f4ecd4").darkened(i * 0.03), false)
		"incense":
			for i in 3: _tray(ci, w - 30, 34 + i * 17, Color("c08a4a"))
			House.disc(ci, 28, d - 27, 9.5, 5.5, Color("8c6a34"))
			House.disc(ci, 28, d - 27, 13, 4.0, Color("d8b25c"))
			for i in 3: ci.draw_circle(House.p3(28 + i * 1.5, d - 27, 20 + i * 6), 3.0 + i, Color(1, 1, 1, 0.16 - i * 0.04))
		"tools":
			House.box(ci, w - 40, 32, 0, 26, 18, 12, Color("7d4334"))
			House.quad(ci, House.p3(w - 36, 50.2, 3), House.p3(w - 18, 50.2, 3), House.p3(w - 18, 50.2, 9), House.p3(w - 36, 50.2, 9), Color("ff9a3c"), false)
			House.box(ci, w - 34, 60, 0, 14, 8, 7, Color("50555c"))
			for i in 3: House.rod(ci, Vector3(20 + i * 10, d - 31, 10), Vector3(24 + i * 10, d - 23, 10), Color("c4ced4"), 2.2)
		_:
			House.disc(ci, w - 28, 44, 0, 15, Color("9a5a3c"))
			House.disc(ci, w - 28, 44, 9, 13, Color("ab6845"))
			House.disc(ci, w - 28, 44, 17, 8, Color("8a4d33"))
			House.disc(ci, w - 28, 44, 18, 4, Color("ff9a3c"))
			House.disc(ci, 26, d - 27, 9.5, 6.0, Color("8d8478"))
			House.disc(ci, 26, d - 27, 12, 3.6, Color("d9d2c2"))

static func _tray(ci: CanvasItem, x: float, y: float, hue: Color) -> void:
	House.disc(ci, x, y, 0, 11, Color("b08a50"))
	House.disc(ci, x, y, 1.6, 9.4, hue)

## The spirit vault 灵石庄: shelves of stones behind a counter, and a small array on the floor that keeps them quiet.
static func vault(ci: CanvasItem, w: float, d: float) -> void:
	House.disc(ci, w * 0.52, d * 0.56, 0.2, 21, Color("8fd8d0", 0.16))
	House.disc(ci, w * 0.52, d * 0.56, 0.4, 14, Color("8fd8d0", 0.18))
	for x: float in [12.0, w * 0.53]:
		House.box(ci, x, 10, 0, w * 0.37, 9, 24, DARK)
		for k in 2: for i in 4:
			var at := House.p3(x + 6 + i * 7.6, 19.4, 5 + k * 11)
			ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-2.6, 0), at + Vector2(0, -6.5), at + Vector2(2.6, 0), at + Vector2(0, 2)]), Color("7fd6e0").lightened(0.12 * ((i + k) % 3)))
	House.box(ci, 14, d - 30, 0, w - 46, 11, 11, WOOD)
	House.quad(ci, House.p3(20, d - 28, 11.4), House.p3(38, d - 28, 11.4), House.p3(38, d - 21, 11.4), House.p3(20, d - 21, 11.4), Color("f2dfa2"), false)
	House.quad(ci, House.p3(24, d - 26, 11.6), House.p3(29, d - 26, 11.6), House.p3(29, d - 22.5, 11.6), House.p3(24, d - 22.5, 11.6), Color("b8392e"), false)
	House.disc(ci, 52, d - 25, 11.4, 4.2, Color("6b5a3a"))
	House.disc(ci, 52, d - 25, 13, 3, Color("a8ece8"))
