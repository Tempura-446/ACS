extends SceneTree
## Paints every small sprite and floor tile into art/atlas.png, so the phone draws them in one batch.
## Run: godot --rendering-driver opengl3 -s tools/bake.gd
class Cell extends Node2D:
	var kind := ""
	var rng := RandomNumberGenerator.new()

	func blob(c: Vector2, r: Vector2, col: Color) -> void:
		var pts := PackedVector2Array()
		var ph := rng.randf() * 6
		for i in 18:
			var a := i * TAU / 18
			pts.append(c + Vector2.from_angle(a) * r * (1 + sin(a * 5 + ph) * 0.09 + sin(a * 9 + ph) * 0.05))
		draw_colored_polygon(pts, col)

	func shadow(w: float, h := 0.36) -> void:
		for i in 3: Art.oval(self, Vector2(1.5, 0), Vector2(w - i * 2, (w - i * 2) * h), Color(0.05, 0.04, 0.02, 0.17))

	func leafy(c: Vector2, r: float, base: Color, n: int, flat := 0.72) -> void:
		blob(c + Vector2(0, 1.5), Vector2(r + 1.4, (r + 1.4) * flat), base.darkened(0.62))
		blob(c, Vector2(r, r * flat), base.darkened(0.28))
		for i in n:
			var a := rng.randf() * TAU
			var d := sqrt(rng.randf()) * r * 0.86
			var p := c + Vector2(cos(a) * d, sin(a) * d * flat)
			var lit := clampf(0.5 - (p.y - c.y) / (r * flat) * 0.5 - (p.x - c.x) / r * 0.18, 0, 1)
			var col := base.darkened(0.42).lerp(base.lightened(0.22), lit)
			Art.oval(self, p, Vector2(rng.randf_range(1.0, 1.9), rng.randf_range(0.7, 1.2)), Color(col, 0.95))

	func pine(h: float, w: float, base: Color) -> void:
		shadow(w * 0.85)
		draw_line(Vector2(0, 0), Vector2(0, -h * 0.4), Color("2e2014"), 3)
		var tiers := 5
		for i in tiers:
			var u := i / float(tiers)
			var y := -h * (0.16 + u * 0.72)
			var tw := w * (1 - u * 0.8)
			var pts := [Vector2(rng.randf_range(-1, 1), y - h * 0.24)]
			var teeth := 6 - i
			for k in teeth + 1:
				var x := lerpf(tw, -tw, k / float(teeth))
				var dip := 2.4 * (1 - absf(x) / tw) + rng.randf_range(-0.3, 0.3)
				pts.append(Vector2(x, y + dip))
				if k < teeth: pts.append(Vector2(x - tw / teeth, y - 1.6 + dip * 0.5))
			var dark := base.darkened(0.45 - u * 0.25)
			Art.poly(self, pts, dark, base.darkened(0.72), 0.8)
			for k in int(tw * 1.7):
				var x := rng.randf_range(-tw * 0.8, tw * 0.6)
				var top := y - h * 0.22 * (1 - absf(x) / tw)
				var yy := lerpf(top, y, rng.randf())
				draw_line(Vector2(x, yy), Vector2(x + signf(x) * 1.6, yy + 1.7), base.lightened(0.16 if x < 0 else -0.05), 0.7)

	func floor_tile() -> void:
		var name := kind.substr(3)
		var pal: Dictionary = {"slate": ["6b6f8c", 16], "jadeway": ["2f7f78", 32], "sand": ["c9bb92", 16], "carpet": ["8a1f1c", 32], "timber": ["7a5233", 32], "brick": ["8f4a36", 16], "stone": ["7f7d72", 16], "bronze": ["85703e", 32], "jade": ["3f8f86", 16]}
		var c := Color(pal[name][0])
		var n: int = pal[name][1]
		draw_rect(Rect2(-32, -54, 64, 64), c.darkened(0.35))
		for y in range(-54 - 16, 26, n):
			for x in range(-32 - 16, 48, n):
				var h := float(hash(Vector2i(posmod(x + 48, 32) / n, posmod(y + 70, 32) / n)) % 100) / 100
				var o := Vector2(x, y)
				match name:
					"timber":
						for k in 4:
							draw_rect(Rect2(o + Vector2(0, k * 8 + 0.4), Vector2(32, 7.2)), c.lightened(((k * 7) % 4) * 0.035))
							draw_line(o + Vector2(0, k * 8 + 3), o + Vector2(32, k * 8 + 3.4), c.darkened(0.12), 0.5)
							draw_line(o + Vector2(6 + k * 11 % 26, k * 8), o + Vector2(6 + k * 11 % 26, k * 8 + 8), c.darkened(0.45), 0.7)
					"brick":
						for k in 2:
							for j in 2: draw_rect(Rect2(o + Vector2(j * 8 + 0.4, k * 8 + 0.4), Vector2(7.2, 7.2)), c.lightened(((j + k) % 2) * 0.09 + h * 0.05))
					"carpet":
						draw_rect(Rect2(o, Vector2(32, 32)), c)
						for k in 16: draw_line(o + Vector2(k * 2, 0), o + Vector2(k * 2, 32), c.lightened(0.05 if k % 2 else -0.0), 0.8)
						Art.poly(self, [o + Vector2(16, 8), o + Vector2(24, 16), o + Vector2(16, 24), o + Vector2(8, 16)], c.darkened(0.14), Color("b98a3a", 0.55), 0.8)
					"jadeway", "bronze":
						draw_rect(Rect2(o + Vector2(0.6, 0.6), Vector2(30.8, 30.8)), c)
						draw_rect(Rect2(o + Vector2(4, 4), Vector2(24, 24)), c.darkened(0.16), false, 1.4)
						draw_rect(Rect2(o + Vector2(10, 10), Vector2(12, 12)), c.lightened(0.12))
						draw_rect(Rect2(o + Vector2(10, 10), Vector2(12, 12)), c.darkened(0.3), false, 0.8)
						draw_line(o + Vector2(1, 1), o + Vector2(31, 1), c.lightened(0.25), 0.8)
					_:
						draw_rect(Rect2(o + Vector2(0.5, 0.5), Vector2(15, 15)), c.lightened(h * 0.09))
						draw_line(o + Vector2(1, 1), o + Vector2(15, 1), c.lightened(0.24), 0.7)
						draw_line(o + Vector2(1, 1), o + Vector2(1, 15), c.lightened(0.16), 0.7)
						for k in 3: draw_circle(o + Vector2(3 + (k * 29 + int(h * 50)) % 11, 3 + (k * 17 + int(h * 90)) % 11), 0.6, c.darkened(0.2))

	func stone_body(pts: Array, col: Color) -> void:
		Art.poly(self, pts, col, Color("1c1712"), 1.2)

	func _draw() -> void:
		draw_set_transform(Vector2(96, 162), 0, Vector2(3, 3))
		rng.seed = hash(kind)
		if kind.begins_with("fl_"):
			floor_tile()
			return
		match kind:
			"pine0": pine(46, 13, Color("44562a"))
			"pine1": pine(50, 11, Color("3a4c2c"))
			"pine2": pine(38, 14, Color("566127"))
			"oak0", "oak1", "autumn", "pale":
				var base: Color = {"oak0": Color("56682a"), "oak1": Color("47592c"), "autumn": Color("a08626"), "pale": Color("b9d6b4")}[kind]
				shadow(13)
				Art.poly(self, [Vector2(-2.4, 1), Vector2(2.4, 1), Vector2(1.6, -13), Vector2(-1.6, -13)], Color("4a3320"), Color("1d140c"), 0.8)
				draw_line(Vector2(0, -8), Vector2(7, -16), Color("3a2817"), 1.8)
				leafy(Vector2(-7, -16), 8.5, base, 90)
				leafy(Vector2(7, -18), 8.5, base, 90)
				leafy(Vector2(0, -25), 10, base, 130)
				if kind == "pale": for i in 26: draw_circle(Vector2(rng.randf_range(-14, 14), rng.randf_range(-33, -11)), 0.9, Color("f0a69a"))
			"wolf", "boar", "lynx", "blade":
				shadow(13)
				Painter.enemy(self, kind)
			"stump":
				shadow(5)
				Art.oval(self, Vector2(0, -1), Vector2(4, 3.4), Color("3d2a19"))
				Art.oval(self, Vector2(0, -3), Vector2(3.6, 2.3), Color("a67f4f"))
				draw_arc(Vector2(0, -3), 1.6, 0, TAU, 12, Color("6d4c2c"), 0.6)
			"boulder0", "boulder1", "rubble":
				var k := 0.42 if kind == "rubble" else (1.0 if kind == "boulder0" else 0.86)
				shadow(12 * k)
				stone_body([Vector2(-11, 0) * k, Vector2(-9, -9) * k, Vector2(-2, -15) * k, Vector2(7, -12) * k, Vector2(12, -3) * k, Vector2(9, 1.5) * k], Color("6b675c"))
				Art.poly(self, [Vector2(-9, -9) * k, Vector2(-2, -15) * k, Vector2(7, -12) * k, Vector2(1, -8) * k], Color("99937f"))
				Art.poly(self, [Vector2(1, -8) * k, Vector2(7, -12) * k, Vector2(12, -3) * k, Vector2(9, 1.5) * k, Vector2(3, 1) * k], Color("49463f"))
				for i in 9: draw_circle(Vector2(rng.randf_range(-8, 6), rng.randf_range(-11, -1)) * k, 0.7, Color("55603a", 0.8))
			"crystal", "shard":
				var k := 0.35 if kind == "shard" else 1.0
				shadow(11 * k)
				for p: Array in [[-7, 11, -3], [7, 13, 3], [-2, 22, -1], [3, 17, 2]]:
					var x: float = p[0] * k
					var h: float = p[1] * k
					var l: float = p[2] * k
					Art.poly(self, [Vector2(x - 3 * k, 0), Vector2(x - 3 * k + l * 0.6, -h * 0.75), Vector2(x + l, -h), Vector2(x + 3 * k + l * 0.6, -h * 0.72), Vector2(x + 3 * k, 0)], Color("54c4bd"), Color("134a4c"), 0.9)
					Art.poly(self, [Vector2(x - 3 * k, 0), Vector2(x - 3 * k + l * 0.6, -h * 0.75), Vector2(x + l, -h), Vector2(x, 0)], Color("a9f1e2"))
			"bush0", "bush1", "bush2":
				shadow(8)
				leafy(Vector2(0, -4), 7.5, [Color("5d6426"), Color("8b7d22"), Color("4a5526")][int(kind[4])], 70, 0.7)
			"tuft0", "tuft1", "tuft2", "tuft3", "reed":
				var c: Color = {"tuft0": Color("6e6a2a"), "tuft1": Color("4f5526"), "tuft2": Color("8a7a2c"), "tuft3": Color("5c4520"), "reed": Color("8fe0cf")}[kind]
				for i in 11:
					var x := rng.randf_range(-8, 8)
					var y := rng.randf_range(-4, 2)
					var h := rng.randf_range(3, 7)
					draw_line(Vector2(x, y), Vector2(x + rng.randf_range(-2, 2), y - h), c.darkened(rng.randf() * 0.35), 0.9)
				if kind == "reed": for i in 4: draw_circle(Vector2(rng.randf_range(-7, 7), rng.randf_range(-9, -3)), 1.2, Color("f4e9d8"))
			"pagoda":
				shadow(19)
				for i in 5:
					var y := -4.0 - i * 8.6
					var w := 14.0 - i * 2.1
					draw_rect(Rect2(-w * 0.62, y - 7, w * 1.24, 8), Color("b8a26c"))
					draw_rect(Rect2(-w * 0.62, y - 7, w * 1.24, 8), Color("2b2115"), false, 0.8)
					for d in [-0.3, 0.3]: draw_rect(Rect2(w * d - 1, y - 5, 2, 5), Color("3a2415"))
					Art.poly(self, [Vector2(-w - 3, y - 4), Vector2(-w * 0.55, y - 10), Vector2(w * 0.55, y - 10), Vector2(w + 3, y - 4), Vector2(w * 0.6, y - 5.4), Vector2(-w * 0.6, y - 5.4)], Color("4f7a72"), Color("16211f"), 0.8)
					draw_line(Vector2(-w * 0.55, y - 9.6), Vector2(w * 0.55, y - 9.6), Color("9cc7b4"), 0.9)
				draw_line(Vector2(0, -47), Vector2(0, -53), Color("e0b85f"), 1.6)
				draw_rect(Rect2(-13, -3, 26, 4), Color("8a8271"))
			"blossom":
				shadow(15)
				draw_polyline([Vector2(-1, 1), Vector2(-3, -9), Vector2(2, -17), Vector2(0, -24)], Color("4b3022"), 4)
				draw_line(Vector2(-2, -11), Vector2(-10, -18), Color("4b3022"), 2.4)
				leafy(Vector2(-9, -20), 9, Color("d98d92"), 110)
				leafy(Vector2(9, -23), 9.5, Color("d98d92"), 120)
				leafy(Vector2(0, -31), 11, Color("e6a3a2"), 170)
			"lion":
				shadow(11)
				draw_rect(Rect2(-9, -6, 18, 7), Color("6f6a5e"))
				draw_rect(Rect2(-9, -6, 18, 7), Color("231e18"), false, 1)
				var s := Color("a39c87")
				var k := Color("231e18")
				Art.poly(self, [Vector2(-7, -6), Vector2(-8, -14), Vector2(-3, -20), Vector2(4, -17), Vector2(5, -6)], s.darkened(0.12), k, 1)
				draw_polyline([Vector2(-7, -8), Vector2(-11, -12), Vector2(-9, -18)], s.darkened(0.2), 2.6)
				for x: float in [1, 5]: Art.poly(self, [Vector2(x - 1.6, -15), Vector2(x + 1.8, -15), Vector2(x + 2.6, -6), Vector2(x - 1.6, -6)], s, k, 0.8)
				for i in 11: Art.oval(self, Vector2(2, -21) + Vector2.from_angle(i * TAU / 11) * 5.6, Vector2(2.6, 2.6), s.darkened(0.34 if i % 2 else 0.24))
				Art.oval(self, Vector2(3, -21), Vector2(5, 4.8), s.lightened(0.12))
				Art.poly(self, [Vector2(5, -22), Vector2(10, -20.5), Vector2(9.6, -17.4), Vector2(5, -17)], s, k, 0.8)
				draw_line(Vector2(6, -18.8), Vector2(9.8, -19), k, 0.8)
				draw_circle(Vector2(5, -23), 0.9, k)
			"brazier":
				shadow(9)
				for x: float in [-5, 5]: draw_line(Vector2(x * 0.7, -9), Vector2(x, 0), Color("3a2f22"), 2)
				Art.poly(self, [Vector2(-8, -13), Vector2(8, -13), Vector2(5, -7), Vector2(-5, -7)], Color("7a6434"), Color("20180e"), 1)
				blob(Vector2(0, -16), Vector2(5, 6), Color("e2602a"))
				blob(Vector2(0, -15), Vector2(3, 4), Color("ffc55a"))
			"basin":
				shadow(14)
				Art.oval(self, Vector2(0, -4), Vector2(13, 8.6), Color("3b372f"))
				Art.oval(self, Vector2(0, -5.4), Vector2(12.6, 8), Color("9a937f"))
				Art.oval(self, Vector2(0, -5.4), Vector2(10, 6), Color("2c6f80"))
				for p: Vector2 in [Vector2(-4, -6), Vector2(4, -4), Vector2(1, -8)]: Art.oval(self, p, Vector2(2.6, 1.6), Color("4f8a4a"))
				draw_circle(Vector2(-4, -7), 1.4, Color("f2b8c0"))

func _initialize() -> void:
	var cols := 8
	var v := SubViewport.new()
	v.size = Vector2i(192 * cols, 192 * ceili(Art.CELLS.size() / float(cols)))
	v.transparent_bg = true
	v.msaa_2d = Viewport.MSAA_4X
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for i in Art.CELLS.size():
		var clip := Control.new()
		clip.clip_contents = true
		clip.position = Vector2(i % cols, i / cols) * 192
		clip.size = Vector2(192, 192)
		var c := Cell.new()
		c.kind = Art.CELLS[i]
		clip.add_child(c)
		v.add_child(clip)
	root.add_child(v)
	for i in 4: await process_frame
	var img := v.get_texture().get_image()
	img.save_png("res://art/atlas.png")
	quit()
