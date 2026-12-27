class_name LectureView
## The teaching hall from above, in plain form: a low step with a mat and a scroll stand, a wooden fish, and rows of cushions.
## A picture named buildings/teach-inside takes its place.

static func inside(ci: CanvasItem, w: float, d: float) -> void:
	var dark := Color("6b4429")
	House.box(ci, w / 2 - 34, 5, 0, 68, 22, 5, Color("a87a4a"))
	House.quad(ci, House.p3(w / 2 - 12, 9, 5), House.p3(w / 2 + 12, 9, 5), House.p3(w / 2 + 12, 23, 5), House.p3(w / 2 - 12, 23, 5), Color("a8382a"))
	House.box(ci, w / 2 - 14, 2, 5, 28, 2, 30, Color("efe3c4"))
	for i in 4: House.box(ci, w / 2 - 9 + i * 5, 4.2, 10, 1.6, 0.6, 21, Color("3a2f28"), false)
	House.box(ci, w / 2 + 18, 10, 5, 10, 8, 9, dark)
	ci.draw_circle(House.p3(w / 2 + 23, 14, 18), 4.4, Color("c2452f"))
	for y in 3: for x in 5:
		var at := House.p3(w / 2 - 48 + x * 24, 42 + y * 17)
		Art.oval(ci, at, Vector2(9, 5.4), Color("2b1c14"))
		Art.oval(ci, at + Vector2(0, -1.4), Vector2(8, 4.6), [Color("cda95a"), Color("b98f45")][(x + y) % 2])
