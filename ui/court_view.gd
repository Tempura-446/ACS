class_name CourtView
## The great hall in plain form, until Gemini paints it: a second roof above the first, and inside the master's seat on
## its steps, a carpet and red pillars. Pictures named `buildings/great...` take its place.

static func outside(ci: CanvasItem, el: String, w: float, d: float) -> void:
	var x := w * 0.2
	var y := d * 0.2
	var z := House.TALL + 27.0
	House.box(ci, x, y, z, w - x * 2, d - y * 2, 17, House.POST)
	for i in 5:
		var a := x + 7 + i * (w - x * 2 - 14) / 5.0
		House.quad(ci, House.p3(a + 2, d - y, z + 4), House.p3(a + 13, d - y, z + 4), House.p3(a + 13, d - y, z + 13), House.p3(a + 2, d - y, z + 13), Color("ffd98a"))
	for i in 3:
		var a := y + 7 + i * (d - y * 2 - 14) / 3.0
		House.quad(ci, House.p3(w - x, a + 13, z + 4), House.p3(w - x, a + 2, z + 4), House.p3(w - x, a + 2, z + 13), House.p3(w - x, a + 13, z + 13), Color("d9a456"))
	House.roof(ci, x, y, w - x * 2, d - y * 2, z + 17, 32, House.ROOF[el], 10)

static func inside(ci: CanvasItem, w: float, d: float) -> void:
	var carpet := Color("9c2f26")
	for c: Array in [[13.0, Color("d9ae58")], [11.0, carpet]]:
		House.quad(ci, House.p3(w / 2 - c[0], 30), House.p3(w / 2 + c[0], 30), House.p3(w / 2 + c[0], d - 3), House.p3(w / 2 - c[0], d - 3), c[1])
	for i in 3: House.box(ci, w / 2 - 44 + i * 7, 4, i * 4, 88 - i * 14, 27 - i * 6, 4, Color("8f8776").lightened(0.07 * i))
	House.box(ci, w / 2 - 15, 6, 12, 30, 4, 30, Color("7a2a20"))
	House.box(ci, w / 2 - 11, 9.5, 18, 22, 1.5, 20, Color("e3b85c"))
	House.box(ci, w / 2 - 13, 10, 12, 26, 9, 8, Color("8f3226"))
	for x: float in [w / 2 - 38, w / 2 + 31]:
		House.box(ci, x, 14, 4, 7, 7, 10, Color("6d5a3a"))
		ci.draw_circle(House.p3(x + 3.5, 17.5, 18), 3.4, Color("ffcf6a"))
	for y: float in [36.0, d - 26]:
		for x: float in [12.0, w - 19]: House.box(ci, x, y, 0, 7, 7, 40, Color("a8382a"))
