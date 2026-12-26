class_name JusticeView
## The discipline hall from above, in plain form: a judge's table on a step, two racks of staves, and two mats before a bare wall.

static func inside(ci: CanvasItem, w: float, d: float) -> void:
	var dark := Color("4a3528")
	House.box(ci, w / 2 - 28, 5, 0, 56, 24, 5, Color("77736a"))
	House.box(ci, w / 2 - 9, 7, 5, 18, 5, 24, dark)
	House.box(ci, w / 2 - 20, 17, 5, 40, 9, 12, dark.lightened(0.08))
	House.box(ci, w / 2 - 5, 19, 17, 9, 5, 2, Color("efe3c4"))
	House.box(ci, w / 2 + 9, 19, 17, 4, 4, 6, Color("a8382a"))
	for x: float in [7.0, w - 13]:
		House.box(ci, x, 34, 0, 5, 24, 4, dark)
		for i in 4: House.rod(ci, Vector3(x + 2.5, 37 + i * 6, 4), Vector3(x + 2.5, 37 + i * 6, 34), Color("a8382a") if i % 2 else Color("2f2f36"), 2.2)
	House.quad(ci, House.p3(w / 2 - 6, 33), House.p3(w / 2 + 6, 33), House.p3(w / 2 + 6, d - 6), House.p3(w / 2 - 6, d - 6), Color("3d4a5c"))
	for x: float in [22.0, w - 36]: House.quad(ci, House.p3(x, d - 20), House.p3(x + 14, d - 20), House.p3(x + 14, d - 8), House.p3(x, d - 8), Color("cda95a"))
