class_name Medal
extends Control
## A bronze medallion with a painted sign: one for each skill, with stars for talent and a bar for the level.

const SKY := {"combat": "5b88b8", "arts": "7a5cc0", "alchemy": "3f9a7c", "craft": "b05a35", "heal": "4fa3a5", "farm": "7da23e", "cook": "c98a3a", "build": "8f6a4a", "gather": "5d8f5a", "talk": "c0628a", "guard": "4a7f9e", "step": "6aa7a0", "qisense": "3f6fa8", "mine": "8a7a5c", "lore": "a8743e", "music": "9a6a9e", "beast": "a08a4a"}
var skill := ""
var d: Dictionary

static func make(who: Dictionary, k: String) -> Medal:
	var m := Medal.new()
	m.d = who
	m.skill = k
	m.custom_minimum_size = Vector2(66, 92)
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return m

func _draw() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	var mid := size.x / 2
	var made := Pictures.find("medals/" + skill, Vector2i(52, 52))
	draw_texture(made if made else Studio.me.paint("medal/" + skill, Vector2i(52, 52), Vector2(26, 26), 1.0, func(ci: CanvasItem) -> void: _paint(ci, skill), false), Vector2(mid - 26, 2))
	var font := get_theme_default_font()
	var stars: int = d.flair.get(skill, 0)
	for i in stars: _star(Vector2(mid - 19 + i * 13, 8))
	var text := Zh.skill(skill)
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
	draw_string_outline(font, Vector2(mid - w / 2, 63), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 6, Look.INK)
	draw_string(font, Vector2(mid - w / 2, 63), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Look.TEXT)
	var box := Rect2(mid - 31, 69, 62, 17)
	draw_rect(box, Look.INK)
	draw_rect(box.grow(-1.0), Color("281a14"))
	var lv: float = clampf(float(d.skills[skill]), 0.0, 20.0)
	var fill_w := 59.0 * lv / 20.0
	if fill_w > 0.5:
		var bar_col := Color("e4b244") if lv >= 15.0 else Color("c97a2c")
		draw_rect(Rect2(box.position + Vector2(1.5, 1.5), Vector2(fill_w, 14.0)), bar_col.darkened(0.16))
		draw_rect(Rect2(box.position + Vector2(1.5, 1.5), Vector2(fill_w, 7.0)), bar_col.lightened(0.14))
		draw_line(box.position + Vector2(1.5, 2.2), box.position + Vector2(1.5 + fill_w, 2.2), Color("fff1c2", 0.45), 1.0)
		if fill_w < 58.0:
			draw_line(box.position + Vector2(1.5 + fill_w, 1.5), box.position + Vector2(1.5 + fill_w, 15.5), Color("ffe9a6", 0.72), 1.2)
	draw_rect(box, Look.GOLD.darkened(0.28) if lv >= 15.0 else Look.LINE, false, 1.1)
	var num := str(int(d.skills[skill]))
	w = font.get_string_size(num, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	draw_string_outline(font, Vector2(mid - w / 2, 83), num, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 5, Look.INK)
	draw_string(font, Vector2(mid - w / 2, 83), num, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("fff3c4") if lv >= 15.0 else Look.TEXT)

func _star(at: Vector2) -> void:
	draw_circle(at, 8.6, Color("ffd24a", 0.22), true, -1, true)
	var pts := []
	for i in 10: pts.append(at + Vector2.from_angle(-PI / 2 + i * TAU / 10) * (8.0 if i % 2 == 0 else 3.5))
	Art.poly(self, pts, Color("ffd24a"), Look.INK, 1.3)
	draw_circle(at + Vector2(-1.2, -1.6), 1.6, Color("fff9dc", 0.85), true, -1, true)

static func _paint(ci: CanvasItem, k: String) -> void:
	var sky := Color(SKY[k])
	var L := Color("2b1614")
	var pale := Color("fdf3dc")
	# Cast-bronze Daoist medallion bezel with warm rim highlight, shadow arc & 8 compass studs
	ci.draw_circle(Vector2.ZERO, 25.2, L, true, -1, true)
	ci.draw_circle(Vector2.ZERO, 24.0, Color("b48442"), true, -1, true)
	ci.draw_arc(Vector2.ZERO, 23.0, PI * 0.9, TAU + 0.1, 30, Color("f4d48e"), 1.8, true)
	ci.draw_arc(Vector2.ZERO, 23.0, 0.1, PI * 0.9, 24, Color("6e4a1f"), 1.5, true)
	for i in 8:
		var sp := Vector2.from_angle(i * TAU / 8.0 + PI / 8.0) * 22.0
		ci.draw_circle(sp, 1.15, Color("6e4a1f"), true, -1, true)
		ci.draw_circle(sp + Vector2(-0.3, -0.3), 0.75, Color("fae0a0"), true, -1, true)
	ci.draw_circle(Vector2.ZERO, 20.6, L, true, -1, true)
	ci.draw_circle(Vector2.ZERO, 19.8, sky.darkened(0.38), true, -1, true)
	ci.draw_circle(Vector2(0, 0.8), 18.8, sky, true, -1, true)
	Painter.soft(ci, Vector2(-3.5, -7.5), Vector2(15.5, 11.5), sky.lightened(0.55), 0.72)
	ci.draw_arc(Vector2.ZERO, 19.3, 0.0, TAU, 32, Color("f0ce88", 0.32), 0.9, true)
	match k:
		"combat":
			for s: float in [-1.0, 1.0]:
				ci.draw_set_transform(Vector2(0, -1), s * 0.75)
				Art.poly(ci, [Vector2(-2.2, 8), Vector2(-2.2, -14), Vector2(0, -18), Vector2(2.2, -14), Vector2(2.2, 8)], Color("e3ebf2"), L, 1)
				ci.draw_rect(Rect2(-5, 7, 10, 2.6), Color("e0b153"))
				ci.draw_rect(Rect2(-1.5, 9.6, 3, 6), Color("7a3328"))
			ci.draw_set_transform(Vector2.ZERO)
		"arts":
			for i in 3:
				var a := i * TAU / 3 - 0.6
				Painter.brush(ci, [Vector2.from_angle(a) * 3, Vector2.from_angle(a + 0.8) * 9, Vector2.from_angle(a + 1.9) * 15], [Color("ffb35c"), Color("8fe6ff"), Color("ffe9f6")][i], 7)
			ci.draw_circle(Vector2.ZERO, 3.6, pale, true, -1, true)
		"alchemy":
			for x: float in [-7.0, 7.0]: ci.draw_line(Vector2(x, 8), Vector2(x * 1.2, 15), L, 3.4, true)
			Painter.shape(ci, [Vector2(-12, -1), Vector2(12, -1), Vector2(11, 7), Vector2(0, 11), Vector2(-11, 7)], Color("d79a45"), L, 1.3)
			ci.draw_rect(Rect2(-13, -3.4, 26, 3.4), Color("f5d48a"))
			for x: float in [-5.0, 1.0, 6.0]: Painter.brush(ci, [Vector2(x, -5), Vector2(x - 3, -10), Vector2(x + 1, -16)], pale, 3.4)
		"craft":
			Art.poly(ci, [Vector2(-14, 3), Vector2(13, 3), Vector2(7, 8), Vector2(8, 13), Vector2(-8, 13), Vector2(-6, 8)], Color("575f70"), L, 1.3)
			ci.draw_set_transform(Vector2(1, -5), -0.6)
			ci.draw_rect(Rect2(-1.6, -3, 3.2, 14), Color("8a5a38"))
			Art.poly(ci, [Vector2(-8, -9), Vector2(8, -9), Vector2(8, -2), Vector2(-8, -2)], Color("e2e6ec"), L, 1.2)
			ci.draw_set_transform(Vector2.ZERO)
			for p: Vector2 in [Vector2(-12, -2), Vector2(-9, -7), Vector2(11, 0)]: ci.draw_circle(p, 1.4, Color("ffe07a"), true, -1, true)
		"heal":
			Painter.shape(ci, [Vector2(-13, 0), Vector2(13, 0), Vector2(8, 11), Vector2(-8, 11)], pale, L, 1.3)
			for s: float in [-1.0, 1.0]: Painter.shape(ci, [Vector2(0, -1), Vector2(s * 6, -12), Vector2(s * 14, -11), Vector2(s * 8, -3)], Color("8fd66a"), L, 1.1)
			ci.draw_rect(Rect2(-1.4, 2.5, 2.8, 7), Color("d24a3a"))
			ci.draw_rect(Rect2(-3.5, 4.6, 7, 2.8), Color("d24a3a"))
		"farm":
			for s: float in [-1.0, 0.0, 1.0]:
				ci.draw_line(Vector2(0, 14), Vector2(s * 8, -10), Color("4c7a28"), 1.8, true)
				for i in 4: Art.oval(ci, Vector2(s * (3.4 + i * 1.8) + (1.8 if i % 2 else -1.8), 0 - i * 4), Vector2(2.3, 2.9), Color("ffe07a"))
			Painter.brush(ci, [Vector2(-15, 14), Vector2(0, 11), Vector2(15, 14)], Color("7a4e28"), 6)
		"cook":
			Painter.shape(ci, [Vector2(-14, 1), Vector2(14, 1), Vector2(8, 12), Vector2(-8, 12)], Color("4f86c4"), L, 1.3)
			Painter.shape(ci, [Vector2(-12, 1), Vector2(-7, -6), Vector2(0, -8), Vector2(7, -6), Vector2(12, 1)], pale, L, 1.1)
			ci.draw_line(Vector2(2, -4), Vector2(15, -15), Color("7a3328"), 2, true)
			ci.draw_line(Vector2(5, -2), Vector2(17, -11), Color("7a3328"), 2, true)
		"build":
			for x: float in [-8.0, 8.0]: ci.draw_rect(Rect2(x - 1.6, -3, 3.2, 15), Color("c0453a"))
			ci.draw_rect(Rect2(-5, 0, 10, 12), pale)
			Art.poly(ci, [Vector2(-17, -3), Vector2(-10, -7), Vector2(-6, -13), Vector2(6, -13), Vector2(10, -7), Vector2(17, -3)], Color("e5ae4e"), L, 1.3)
			ci.draw_rect(Rect2(-13, 12, 26, 3), Color("d8cfc0"))
		"gather":
			ci.draw_set_transform(Vector2.ZERO, 0.7)
			ci.draw_rect(Rect2(-1.8, -13, 3.6, 28), Color("8a5a38"))
			Painter.shape(ci, [Vector2(1, -14), Vector2(12, -15), Vector2(15, -7), Vector2(12, 0), Vector2(1, -4)], Color("e2e6ec"), L, 1.3)
			ci.draw_set_transform(Vector2.ZERO)
			Art.oval(ci, Vector2(-9, 10), Vector2(6, 4.6), Color("a0683c"))
			Art.oval(ci, Vector2(-9, 10), Vector2(3.4, 2.5), Color("e4bd84"))
		"talk":
			Painter.shape(ci, [Vector2(-14, -8), Vector2(-3, -13), Vector2(6, -8), Vector2(5, 1), Vector2(-5, 4), Vector2(-11, 9), Vector2(-10, 3), Vector2(-14, -1)], pale, L, 1.2)
			Painter.shape(ci, [Vector2(-1, 3), Vector2(8, 0), Vector2(15, 4), Vector2(13, 10), Vector2(15, 15), Vector2(8, 12), Vector2(1, 11)], Color("ffd27a"), L, 1.2)
			for i in 3: ci.draw_circle(Vector2(-8.5 + i * 4.5, -4.5), 1.3, L, true, -1, true)
		"guard":
			Painter.shape(ci, [Vector2(-12, -11), Vector2(0, -15), Vector2(12, -11), Vector2(10, 5), Vector2(0, 16), Vector2(-10, 5)], Color("c9d6de"), L, 1.4)
			Painter.shape(ci, [Vector2(-8, -8), Vector2(0, -11), Vector2(8, -8), Vector2(6.5, 3), Vector2(0, 11), Vector2(-6.5, 3)], Color("a8443a"), L, 0.9)
			Art.oval(ci, Vector2(0, -1), Vector2(3.4, 3.4), Color("ffd27a"))
		"step":
			for i in 3: Painter.brush(ci, [Vector2(-17, -5 + i * 7), Vector2(-9, -7 + i * 7), Vector2(-3, -4 + i * 7)], pale, 2.6)
			Painter.shape(ci, [Vector2(-1, -14), Vector2(8, -14), Vector2(8, 2), Vector2(16, 7), Vector2(16, 11), Vector2(-3, 11), Vector2(-2, 2)], Color("3a4f78"), L, 1.3)
			ci.draw_rect(Rect2(-3, 10.5, 19, 3.2), pale)
			ci.draw_line(Vector2(-1, -10), Vector2(8, -10), Color("ffd27a"), 2)
		"qisense":
			ci.draw_circle(Vector2.ZERO, 14, L, true, -1, true)
			ci.draw_circle(Vector2.ZERO, 13, pale, true, -1, true)
			var half := PackedVector2Array()
			for i in 17: half.append(Vector2.from_angle(-PI / 2 + PI * i / 16) * 13)
			ci.draw_colored_polygon(half, Color("27497c"))
			ci.draw_circle(Vector2(0, -6.5), 6.5, Color("27497c"), true, -1, true)
			ci.draw_circle(Vector2(0, 6.5), 6.5, pale, true, -1, true)
			ci.draw_circle(Vector2(0, -6.5), 2.1, pale, true, -1, true)
			ci.draw_circle(Vector2(0, 6.5), 2.1, Color("27497c"), true, -1, true)
		"mine":
			ci.draw_set_transform(Vector2(1, 0), 0.7)
			ci.draw_rect(Rect2(-1.8, -11, 3.6, 27), Color("8a5a38"))
			Painter.shape(ci, [Vector2(-16, -5), Vector2(-8, -12), Vector2(0, -14), Vector2(8, -12), Vector2(16, -5), Vector2(7, -8), Vector2(0, -9), Vector2(-7, -8)], Color("e2e6ec"), L, 1.3)
			ci.draw_set_transform(Vector2.ZERO)
			Art.poly(ci, [Vector2(6, 15), Vector2(7, 8), Vector2(11, 4), Vector2(15, 9), Vector2(14, 14)], Color("7fe3e0"), L, 1.1)
		"lore":
			Art.poly(ci, [Vector2(-15, -9), Vector2(-2, -7), Vector2(0, -5), Vector2(2, -7), Vector2(15, -9), Vector2(15, 9), Vector2(2, 11), Vector2(0, 13), Vector2(-2, 11), Vector2(-15, 9)], pale, L, 1.4)
			ci.draw_line(Vector2(0, -5), Vector2(0, 12), L, 1.3, true)
			for i in 4: for s: float in [-1.0, 1.0]: ci.draw_line(Vector2(s * 4, -3 + i * 3.4), Vector2(s * 12, -4.5 + i * 3.4), Color("8a5a48"), 1.3, true)
		"music":
			ci.draw_set_transform(Vector2(0, 2), -0.35)
			Painter.shape(ci, [Vector2(-18, -4), Vector2(12, -6), Vector2(18, -2), Vector2(18, 4), Vector2(12, 7), Vector2(-18, 5)], Color("7a3328"), L, 1.3)
			for i in 4: ci.draw_line(Vector2(-16, -2 + i * 1.8), Vector2(15, -2.6 + i * 1.9), Color("ffe9b0"), 0.8, true)
			for x: float in [-9.0, -1.0, 7.0]: ci.draw_circle(Vector2(x, -3.6), 1.1, Color("ffd27a"), true, -1, true)
			ci.draw_set_transform(Vector2.ZERO)
			ci.draw_circle(Vector2(6, -9), 2.6, pale, true, -1, true)
			ci.draw_line(Vector2(8.2, -9), Vector2(8.2, -17), pale, 1.5, true)
			ci.draw_line(Vector2(8.2, -17), Vector2(13, -14.5), pale, 2, true)
		"beast":
			Art.oval(ci, Vector2(0, 6), Vector2(8.4, 7), Color("5b3420"))
			for p: Vector2 in [Vector2(-10, -2), Vector2(-4, -9), Vector2(4, -9), Vector2(10, -2)]: Art.oval(ci, p, Vector2(3.5, 4.8), Color("5b3420"))
			Art.oval(ci, Vector2(0, 7), Vector2(4.8, 3.8), Color("e8a37c"))
			for p: Vector2 in [Vector2(-10, -1.4), Vector2(-4, -8.4), Vector2(4, -8.4), Vector2(10, -1.4)]: Art.oval(ci, p, Vector2(1.8, 2.7), Color("e8a37c"))
