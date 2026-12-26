class_name Icon
extends Control
## Small drawn pictograms. All are designed on a 24x24 grid.

var kind := ""
var color := Look.TEXT

static func make(k: String, px := 24.0, c := Look.TEXT) -> Icon:
	var i := Icon.new()
	i.kind = k
	i.color = c
	i.custom_minimum_size = Vector2(px, px)
	i.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return i

func _draw() -> void:
	var s := minf(size.x, size.y) / 24.0
	draw_set_transform((size - Vector2(24, 24) * s) / 2, 0, Vector2(s, s))
	var made := Pictures.find("icons/" + kind, Vector2i(24, 24)) if kind in Pictures.ICONS else null
	if made:
		draw_texture(made, Vector2.ZERO)
		return
	var c := color
	match kind:
		"up": draw_polyline([Vector2(5, 15), Vector2(12, 8), Vector2(19, 15)], c, 2.6)
		"down": draw_polyline([Vector2(5, 9), Vector2(12, 16), Vector2(19, 9)], c, 2.6)
		"wood":
			for p: Vector2 in [Vector2(7, 16), Vector2(17, 16), Vector2(12, 8)]:
				draw_circle(p, 5, Color("a06d43"))
				draw_circle(p, 3, Color("d9ae78"))
				draw_circle(p, 1, Color("a06d43"))
		"stone": Art.poly(self, [Vector2(2, 19), Vector2(6, 9), Vector2(13, 5), Vector2(20, 11), Vector2(22, 19)], Color("93aeaa"), Color("5e7a79"), 1.5)
		"rice":
			draw_line(Vector2(9, 22), Vector2(14, 5), Look.GOLD, 1.8, true)
			for i in 5:
				Art.oval(self, Vector2(15.5 - i * 1.1, 6 + i * 3), Vector2(2.8, 1.7), Look.GOLD)
				Art.oval(self, Vector2(10.5 - i * 0.8, 6 + i * 3), Vector2(2.8, 1.7), Look.GOLD.lightened(0.2))
		"meals":
			draw_arc(Vector2(12, 12), 7, PI, TAU, 16, Color("f3efe0"), 5)
			Art.poly(self, [Vector2(2, 12), Vector2(22, 12), Vector2(17, 21), Vector2(7, 21)], Color("4f94d4"))
		"herbs":
			draw_line(Vector2(12, 22), Vector2(12, 9), Color("5fb878"), 2)
			Art.oval(self, Vector2(7, 15), Vector2(5, 2.6), Color("5fb878"))
			Art.oval(self, Vector2(17, 13), Vector2(5, 2.6), Color("5fb878"))
			for i in 5: draw_circle(Vector2(12, 7) + Vector2.from_angle(i * TAU / 5) * 3.4, 2.4, Color("8fdcf5"))
			draw_circle(Vector2(12, 7), 1.8, Look.GOLD)
		"spirit":
			Art.poly(self, [Vector2(12, 2), Vector2(19, 9), Vector2(12, 22), Vector2(5, 9)], Color("7fd8d2"), Color("e8fbf4"), 1.2)
			draw_line(Vector2(5, 9), Vector2(19, 9), Color("e8fbf4"), 1.2)
		"build":
			Art.poly(self, [Vector2(1, 10), Vector2(6, 8), Vector2(8, 3), Vector2(16, 3), Vector2(18, 8), Vector2(23, 10)], c)
			for x: float in [6, 18]: draw_line(Vector2(x, 11), Vector2(x, 21), c, 2.4)
			draw_line(Vector2(3, 21), Vector2(21, 21), c, 2.4)
		"people":
			draw_circle(Vector2(12, 7), 4, c)
			draw_circle(Vector2(12, 2.2), 1.8, c)
			Art.poly(self, [Vector2(9, 12), Vector2(15, 12), Vector2(20, 22), Vector2(4, 22)], c)
		"world":
			Art.poly(self, [Vector2(1, 19), Vector2(8, 6), Vector2(13, 14), Vector2(16, 9), Vector2(23, 19)], c)
			draw_circle(Vector2(18, 5), 2.6, c)
			draw_line(Vector2(3, 22), Vector2(21, 22), c, 2)
		"stores":
			Art.oval(self, Vector2(12, 15), Vector2(8, 7), c)
			draw_line(Vector2(8, 6), Vector2(16, 6), c, 3.4)
			draw_line(Vector2(12, 5), Vector2(12, 10), c, 5)
			draw_line(Vector2(7, 15), Vector2(17, 15), Look.LACQUER, 1.6)
		"qi":
			for i in 3: draw_arc(Vector2(12, 12), 3.2 + i * 3.3, i * 1.7, i * 1.7 + 4.4, 24, c, 2, true)
		"log":
			draw_rect(Rect2(5, 4, 14, 16), c)
			for y: float in [4, 20]: draw_line(Vector2(3, y), Vector2(21, y), c, 3)
			for x: float in [9, 12, 15]: draw_line(Vector2(x, 8), Vector2(x, 16), Look.LACQUER, 1.4)
		"board":
			for x: float in [5, 19]: draw_line(Vector2(x, 5), Vector2(x, 22), c, 2.4)
			Art.poly(self, [Vector2(1, 6), Vector2(6, 2), Vector2(18, 2), Vector2(23, 6)], c)
			draw_rect(Rect2(6, 8, 12, 9), c)
			for y: float in [10.5, 13]: draw_line(Vector2(8, y), Vector2(16, y), Look.LACQUER, 1.4)
		"sight":
			Art.oval(self, Vector2(12, 12), Vector2(10, 6), c)
			draw_circle(Vector2(12, 12), 4, Look.LACQUER)
			draw_circle(Vector2(12, 12), 2, c)
		"ore":
			Art.poly(self, [Vector2(3, 18), Vector2(6, 8), Vector2(13, 5), Vector2(21, 11), Vector2(20, 19)], Color("5b5f70"), Color("2f3240"), 1.5)
			for p: Vector2 in [Vector2(8, 13), Vector2(14, 10), Vector2(16, 15)]: draw_circle(p, 1.9, Color("e8a04c"))
		"hide":
			Art.poly(self, [Vector2(4, 4), Vector2(9, 6), Vector2(15, 6), Vector2(20, 4), Vector2(18, 11), Vector2(21, 20), Vector2(14, 18), Vector2(10, 18), Vector2(3, 20), Vector2(6, 11)], Color("a9764a"), Color("5c3a20"), 1.3)
		"pause":
			for x: float in [8, 16]: draw_line(Vector2(x, 5), Vector2(x, 19), c, 4)
		"play1", "play2", "play3":
			var n := int(kind[4])
			for i in n:
				var x := 12.0 + (i - (n - 1) / 2.0) * 7.0
				Art.poly(self, [Vector2(x - 3.5, 6), Vector2(x + 4, 12), Vector2(x - 3.5, 18)], c)
		"close":
			draw_line(Vector2(6, 6), Vector2(18, 18), c, 2.4, true)
			draw_line(Vector2(18, 6), Vector2(6, 18), c, 2.4, true)
		"gear":
			draw_arc(Vector2(12, 12), 5.5, 0, TAU, 24, c, 3.2, true)
			for i in 8: draw_line(Vector2(12, 12) + Vector2.from_angle(i * TAU / 8) * 7, Vector2(12, 12) + Vector2.from_angle(i * TAU / 8) * 10.5, c, 3)
