extends SceneTree
## Paints every small sprite, wall piece and paving tile into art/atlas.png as pixel art.
## Run: godot --rendering-driver opengl3 -s tools/bake.gd
class Cell extends RefCounted:
	var kind := ""
	var ci: CanvasItem
	var rng := RandomNumberGenerator.new()

	func blob(c: Vector2, r: Vector2, col: Color) -> void:
		var pts := PackedVector2Array()
		var ph := rng.randf() * 6
		for i in 18:
			var a := i * TAU / 18
			pts.append(c + Vector2.from_angle(a) * r * (1 + sin(a * 5 + ph) * 0.09 + sin(a * 9 + ph) * 0.05))
		ci.draw_colored_polygon(pts, col)

	func shadow(w: float, h := 0.36) -> void:
		for i in 3: Art.oval(ci, Vector2(1.5, 0), Vector2(w - i * 2, (w - i * 2) * h), Color(0.05, 0.04, 0.02, 0.17))

	func leafy(c: Vector2, r: float, base: Color, n: int, flat := 0.72) -> void:
		blob(c + Vector2(0, 1.5), Vector2(r + 1.4, (r + 1.4) * flat), base.darkened(0.62))
		blob(c, Vector2(r, r * flat), base.darkened(0.28))
		for i in n:
			var a := rng.randf() * TAU
			var d := sqrt(rng.randf()) * r * 0.86
			var p := c + Vector2(cos(a) * d, sin(a) * d * flat)
			var lit := clampf(0.5 - (p.y - c.y) / (r * flat) * 0.5 - (p.x - c.x) / r * 0.18, 0, 1)
			var col := base.darkened(0.42).lerp(base.lightened(0.22), lit)
			Art.oval(ci, p, Vector2(rng.randf_range(1.0, 1.9), rng.randf_range(0.7, 1.2)), Color(col, 0.95))

	func pine(h: float, w: float, base: Color) -> void:
		shadow(w * 0.85)
		ci.draw_line(Vector2(0, 0), Vector2(0, -h * 0.4), Color("2e2014"), 3)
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
			Art.poly(ci, pts, dark, base.darkened(0.72), 0.8)
			for k in int(tw * 1.7):
				var x := rng.randf_range(-tw * 0.8, tw * 0.6)
				var top := y - h * 0.22 * (1 - absf(x) / tw)
				var yy := lerpf(top, y, rng.randf())
				ci.draw_line(Vector2(x, yy), Vector2(x + signf(x) * 1.6, yy + 1.7), base.lightened(0.16 if x < 0 else -0.05), 0.7)

	func stone_body(pts: Array, col: Color) -> void:
		Art.poly(ci, pts, col, Color("1c1712"), 1.2)

	func paint(on: CanvasItem) -> void:
		ci = on
		rng.seed = hash(kind)
		if kind.begins_with("fl_"):
			House.paving(ci, kind.substr(3))
			return
		if kind.begins_with("wall"):
			House.rampart(ci, int(kind.substr(4)))
			return
		if kind[0] == "w" and "_" in kind:
			House.segment(ci, kind[1], kind.substr(3))
			return
		match kind:
			"pine0": pine(46, 13, Color("4a6b2c"))
			"pine1": pine(50, 11, Color("3a5f34"))
			"pine2": pine(38, 14, Color("667a2a"))
			"oak0", "oak1", "autumn", "pale":
				var base: Color = {"oak0": Color("6b8f33"), "oak1": Color("4f7c35"), "autumn": Color("b89a2c"), "pale": Color("9fd0a0")}[kind]
				shadow(13)
				Art.poly(ci, [Vector2(-2.4, 1), Vector2(2.4, 1), Vector2(1.6, -13), Vector2(-1.6, -13)], Color("4a3320"), Color("1d140c"), 0.8)
				ci.draw_line(Vector2(0, -8), Vector2(7, -16), Color("3a2817"), 1.8)
				leafy(Vector2(-7, -16), 8.5, base, 90)
				leafy(Vector2(7, -18), 8.5, base, 90)
				leafy(Vector2(0, -25), 10, base, 130)
				if kind == "pale": for i in 26: ci.draw_circle(Vector2(rng.randf_range(-14, 14), rng.randf_range(-33, -11)), 0.9, Color("f0a69a"))
			"wolf", "boar", "lynx", "blade", "reed_sword", "cinder_adept", "moss_monk", "kite_duelist":
				shadow(13)
				Painter.enemy(ci, kind)
			"stump":
				shadow(5)
				Art.oval(ci, Vector2(0, -1), Vector2(4, 3.4), Color("3d2a19"))
				Art.oval(ci, Vector2(0, -3), Vector2(3.6, 2.3), Color("a67f4f"))
				ci.draw_arc(Vector2(0, -3), 1.6, 0, TAU, 12, Color("6d4c2c"), 0.6)
			"boulder0", "boulder1", "rubble":
				var k := 0.42 if kind == "rubble" else (1.0 if kind == "boulder0" else 0.86)
				shadow(12 * k)
				stone_body([Vector2(-11, 0) * k, Vector2(-9, -9) * k, Vector2(-2, -15) * k, Vector2(7, -12) * k, Vector2(12, -3) * k, Vector2(9, 1.5) * k], Color("6b675c"))
				Art.poly(ci, [Vector2(-9, -9) * k, Vector2(-2, -15) * k, Vector2(7, -12) * k, Vector2(1, -8) * k], Color("99937f"))
				Art.poly(ci, [Vector2(1, -8) * k, Vector2(7, -12) * k, Vector2(12, -3) * k, Vector2(9, 1.5) * k, Vector2(3, 1) * k], Color("49463f"))
				for i in 9: ci.draw_circle(Vector2(rng.randf_range(-8, 6), rng.randf_range(-11, -1)) * k, 0.7, Color("55603a", 0.8))
			"crystal", "shard":
				var k := 0.35 if kind == "shard" else 1.0
				shadow(11 * k)
				for p: Array in [[-7, 11, -3], [7, 13, 3], [-2, 22, -1], [3, 17, 2]]:
					var x: float = p[0] * k
					var h: float = p[1] * k
					var l: float = p[2] * k
					Art.poly(ci, [Vector2(x - 3 * k, 0), Vector2(x - 3 * k + l * 0.6, -h * 0.75), Vector2(x + l, -h), Vector2(x + 3 * k + l * 0.6, -h * 0.72), Vector2(x + 3 * k, 0)], Color("54c4bd"), Color("134a4c"), 0.9)
					Art.poly(ci, [Vector2(x - 3 * k, 0), Vector2(x - 3 * k + l * 0.6, -h * 0.75), Vector2(x + l, -h), Vector2(x, 0)], Color("a9f1e2"))
			"bush0", "bush1", "bush2":
				shadow(8)
				leafy(Vector2(0, -4), 7.5, [Color("6f8a30"), Color("94902c"), Color("557a30")][int(kind[4])], 70, 0.7)
			"tuft0", "tuft1", "tuft2", "tuft3", "reed":
				var c: Color = {"tuft0": Color("8a9438"), "tuft1": Color("5f7a2c"), "tuft2": Color("a8a040"), "tuft3": Color("6d6a2c"), "reed": Color("8fe0cf")}[kind]
				for i in 11:
					var x := rng.randf_range(-8, 8)
					var y := rng.randf_range(-4, 2)
					var h := rng.randf_range(3, 7)
					ci.draw_line(Vector2(x, y), Vector2(x + rng.randf_range(-2, 2), y - h), c.darkened(rng.randf() * 0.35), 0.9)
				if kind == "reed": for i in 4: ci.draw_circle(Vector2(rng.randf_range(-7, 7), rng.randf_range(-9, -3)), 1.2, Color("f4e9d8"))
			"pagoda": House.pagoda(ci)
			"shadow": Art.oval(ci, Vector2.ZERO, Vector2(13, 5.5), Color(0, 0, 0, 0.4))
			"blossom":
				shadow(15)
				ci.draw_polyline([Vector2(-1, 1), Vector2(-3, -9), Vector2(2, -17), Vector2(0, -24)], Color("4b3022"), 4)
				ci.draw_line(Vector2(-2, -11), Vector2(-10, -18), Color("4b3022"), 2.4)
				leafy(Vector2(-9, -20), 9, Color("d98d92"), 110)
				leafy(Vector2(9, -23), 9.5, Color("d98d92"), 120)
				leafy(Vector2(0, -31), 11, Color("e6a3a2"), 170)
			"lion":
				shadow(11)
				ci.draw_rect(Rect2(-9, -6, 18, 7), Color("6f6a5e"))
				ci.draw_rect(Rect2(-9, -6, 18, 7), Color("231e18"), false, 1)
				var s := Color("a39c87")
				var k := Color("231e18")
				Art.poly(ci, [Vector2(-7, -6), Vector2(-8, -14), Vector2(-3, -20), Vector2(4, -17), Vector2(5, -6)], s.darkened(0.12), k, 1)
				ci.draw_polyline([Vector2(-7, -8), Vector2(-11, -12), Vector2(-9, -18)], s.darkened(0.2), 2.6)
				for x: float in [1, 5]: Art.poly(ci, [Vector2(x - 1.6, -15), Vector2(x + 1.8, -15), Vector2(x + 2.6, -6), Vector2(x - 1.6, -6)], s, k, 0.8)
				for i in 11: Art.oval(ci, Vector2(2, -21) + Vector2.from_angle(i * TAU / 11) * 5.6, Vector2(2.6, 2.6), s.darkened(0.34 if i % 2 else 0.24))
				Art.oval(ci, Vector2(3, -21), Vector2(5, 4.8), s.lightened(0.12))
				Art.poly(ci, [Vector2(5, -22), Vector2(10, -20.5), Vector2(9.6, -17.4), Vector2(5, -17)], s, k, 0.8)
				ci.draw_line(Vector2(6, -18.8), Vector2(9.8, -19), k, 0.8)
				ci.draw_circle(Vector2(5, -23), 0.9, k)
			"spring":
				Art.oval(ci, Vector2(0, -2), Vector2(26, 13), Color("4a453c"))
				for i in 13: stone_body([Vector2(-4, 1), Vector2(-3, -4), Vector2(2, -5), Vector2(4.5, 0)].map(func(p: Vector2) -> Vector2: return p + Vector2.from_angle(i * TAU / 13) * Vector2(24, 11.5) + Vector2(0, -1)), Color("7d786a").darkened(0.12 if i % 2 else 0.0))
				Art.oval(ci, Vector2(0, -2.5), Vector2(20, 9), Color("2f8f98"))
				Art.oval(ci, Vector2(-3, -3.5), Vector2(13, 5), Color("6fd0c8"))
				for i in 5: ci.draw_arc(Vector2(-10 + i * 5, -12 - (i % 3) * 5), 3.4, PI * 0.6, PI * 1.7, 8, Color(0.93, 0.98, 0.96, 0.8), 1.8)
			"stele":
				shadow(13)
				stone_body([Vector2(-12, 1), Vector2(-10, -5), Vector2(10, -5), Vector2(12, 1)], Color("6b675c"))
				stone_body([Vector2(-8, -5), Vector2(-8.6, -30), Vector2(-4, -36), Vector2(5, -35), Vector2(8.4, -29), Vector2(7.6, -5)], Color("8d897c"))
				Art.poly(ci, [Vector2(4, -5), Vector2(4.6, -34), Vector2(8.4, -29), Vector2(7.6, -5)], Color("605c52"))
				for i in 6: for x: float in [-5, -1.4, 2]: ci.draw_line(Vector2(x - 1, -28 + i * 3.6), Vector2(x + 1, -27.4 + i * 3.6 + (i % 2)), Color("3b382f"), 0.9)
				leafy(Vector2(-8, -3), 4, Color("5f7a34"), 24)
			"post":
				shadow(19)
				for x: float in [-15, 15]: Art.poly(ci, [Vector2(x - 2, 1), Vector2(x - 2, -34), Vector2(x + 2, -34), Vector2(x + 2, 1)], Color("7d2620"), Color("20100c"), 1)
				Art.poly(ci, [Vector2(-14, -9), Vector2(-14, -31), Vector2(14, -31), Vector2(14, -9)], Color("8a5c34"), Color("20100c"), 1)
				for p: Array in [[-11, -28, 8, 9, 0], [-1, -29, 9, 7, 1], [-9, -17, 7, 6, 2], [1, -20, 10, 9, 0]]:
					ci.draw_rect(Rect2(p[0] + 0.8, p[1] + 0.8, p[2], p[3]), Color(0, 0, 0, 0.35))
					ci.draw_rect(Rect2(p[0], p[1], p[2], p[3]), [Color("f3e6c2"), Color("e8d3a0"), Color("f6eedb")][p[4]])
					for i in 3: ci.draw_line(Vector2(p[0] + 1.5, p[1] + 2 + i * 2), Vector2(p[0] + p[2] - 1.5, p[1] + 2 + i * 2), Color("5a4634"), 0.7)
				ci.draw_circle(Vector2(8, -13), 1.4, Color("d0432c"))
				Art.poly(ci, [Vector2(-22, -33), Vector2(-13, -41), Vector2(13, -41), Vector2(22, -33), Vector2(0, -31)], Color("3f6b62"), Color("15211e"), 1)
				for i in 9: ci.draw_line(Vector2(-10 + i * 2.5, -40), Vector2(-17 + i * 4.2, -33), Color("2b4b45"), 0.8)
			"crane":
				shadow(9)
				for x: float in [-2, 2]: ci.draw_line(Vector2(x, 0), Vector2(x * 0.6, -13), Color("3a3230"), 1.3)
				Art.poly(ci, [Vector2(-13, -13), Vector2(-6, -21), Vector2(4, -21), Vector2(8, -15), Vector2(0, -11)], Color("f1f1ea"), Color("2a2624"), 1)
				Art.poly(ci, [Vector2(-15, -11), Vector2(-9, -18), Vector2(-2, -14), Vector2(-8, -10)], Color("2f2c30"))
				ci.draw_polyline(PackedVector2Array([Vector2(5, -18), Vector2(10, -24), Vector2(7, -30), Vector2(10, -34)]), Color("2a2624"), 4.4, true)
				ci.draw_polyline(PackedVector2Array([Vector2(5, -18), Vector2(10, -24), Vector2(7, -30), Vector2(10, -34)]), Color("f1f1ea"), 2.8, true)
				ci.draw_line(Vector2(11, -34), Vector2(18, -32.6), Color("c08a3a"), 1.6, true)
				ci.draw_circle(Vector2(10, -36), 1.7, Color("d0432c"))
			"tortoise":
				shadow(13)
				for x: float in [-8, 6]: Art.oval(ci, Vector2(x, -1), Vector2(3.4, 2.4), Color("5e6b42"))
				Art.oval(ci, Vector2(13, -6), Vector2(4.4, 3.4), Color("6f7d4e"))
				ci.draw_circle(Vector2(14.6, -7), 0.9, Color("1a1512"))
				Art.poly(ci, [Vector2(-13, -2), Vector2(-11, -10), Vector2(-4, -15), Vector2(4, -15), Vector2(10, -10), Vector2(12, -2)], Color("36424f"), Color("171c22"), 1.1)
				for p: Vector2 in [Vector2(-6, -8), Vector2(1, -10), Vector2(7, -7)]: Art.poly(ci, [p + Vector2(-3, 0), p + Vector2(-1, -3), p + Vector2(2, -3), p + Vector2(3, 0), p + Vector2(0, 2.4)], Color("56687a"), Color("222b34"), 0.8)
			"elder":
				shadow(24)
				Art.poly(ci, [Vector2(-9, 2), Vector2(-4, -4), Vector2(-5, -18), Vector2(5, -18), Vector2(5, -4), Vector2(11, 1.4), Vector2(3, 0)], Color("5d4329"), Color("1d140c"), 1)
				for x: float in [-2, 1.6]: ci.draw_line(Vector2(x, -17), Vector2(x - 1, -2), Color("382616"), 1)
				for p: Array in [[-14, -24, 11], [14, -26, 11], [-7, -34, 12], [8, -37, 12], [0, -28, 13]]: leafy(Vector2(p[0], p[1]), p[2], Color("6a8f3a"), 130)
				for x: float in [-13, -5, 6, 14]:
					ci.draw_line(Vector2(x, -19), Vector2(x + 0.6, -11), Color("d8412f"), 1.6)
					ci.draw_circle(Vector2(x + 0.6, -10.4), 1.1, Color("e9b93f"))
			"shrine":
				shadow(17)
				Art.poly(ci, [Vector2(-15, 0), Vector2(0, 5), Vector2(15, 0), Vector2(15, -4), Vector2(0, 1), Vector2(-15, -4)], Color("6b675c"), Color("231e18"), 0.9)
				Art.poly(ci, [Vector2(-11, -3), Vector2(-11, -19), Vector2(11, -19), Vector2(11, -3), Vector2(0, 0)], Color("8a2f22"), Color("20100c"), 1)
				Art.poly(ci, [Vector2(-5, -2), Vector2(-5, -15), Vector2(5, -15), Vector2(5, -2)], Color("2a1512"))
				ci.draw_circle(Vector2(0, -8), 2.6, Color("e9b93f"))
				Art.poly(ci, [Vector2(-18, -18), Vector2(-9, -26), Vector2(-7, -31), Vector2(7, -31), Vector2(9, -26), Vector2(18, -18), Vector2(0, -15.5)], Color("3f6b62"), Color("15211e"), 1)
				for i in 9: ci.draw_line(Vector2(-6 + i * 1.5, -30), Vector2(-14 + i * 3.5, -17.5), Color("2b4b45"), 0.8)
				for x: float in [-9, 9]: ci.draw_circle(Vector2(x, -14), 1.8, Color("ffb95a"))
			"brazier":
				shadow(9)
				for x: float in [-5, 5]: ci.draw_line(Vector2(x * 0.7, -9), Vector2(x, 0), Color("3a2f22"), 2)
				Art.poly(ci, [Vector2(-8, -13), Vector2(8, -13), Vector2(5, -7), Vector2(-5, -7)], Color("7a6434"), Color("20180e"), 1)
				blob(Vector2(0, -16), Vector2(5, 6), Color("e2602a"))
				blob(Vector2(0, -15), Vector2(3, 4), Color("ffc55a"))
			"basin":
				shadow(14)
				Art.oval(ci, Vector2(0, -4), Vector2(13, 8.6), Color("3b372f"))
				Art.oval(ci, Vector2(0, -5.4), Vector2(12.6, 8), Color("9a937f"))
				Art.oval(ci, Vector2(0, -5.4), Vector2(10, 6), Color("2c6f80"))
				for p: Vector2 in [Vector2(-4, -6), Vector2(4, -4), Vector2(1, -8)]: Art.oval(ci, p, Vector2(2.6, 1.6), Color("4f8a4a"))
				ci.draw_circle(Vector2(-4, -7), 1.4, Color("f2b8c0"))

const GROW := {"stump": 1.6, "boulder0": 1.75, "boulder1": 1.75, "rubble": 1.75, "crystal": 1.7, "shard": 1.7, "bush0": 1.7, "bush1": 1.7, "bush2": 1.7,
	"tuft0": 1.7, "tuft1": 1.7, "tuft2": 1.7, "tuft3": 1.7, "reed": 1.7, "blossom": 2.1, "lion": 1.7, "spring": 1.6, "stele": 1.7, "elder": 1.75, "shrine": 1.7, "brazier": 1.6, "basin": 1.8, "post": 1.55, "crane": 1.25, "tortoise": 1.3, "wolf": 1.5, "boar": 1.6, "lynx": 1.4, "blade": 1.25, "reed_sword": 1.25, "cinder_adept": 1.25, "moss_monk": 1.25, "kite_duelist": 1.25}
const RAIDERS := ["blade", "reed_sword", "cinder_adept", "moss_monk", "kite_duelist"]

func _initialize() -> void:
	var all := Art.cells()
	var sheet := Image.create_empty(Art.COLS * Art.CELL.x, ceili(all.size() / float(Art.COLS)) * Art.CELL.y, false, Image.FORMAT_RGBA8)
	var rigs := []
	for name in all:
		var c := Cell.new()
		c.kind = name
		var grow: float = GROW[name] if GROW.has(name) else (1.0 if "_" in name or name.begins_with("wall") or name in ["pagoda", "shadow"] else 1.95)
		var is_raider := name in RAIDERS
		var v := Pixel.rig(Art.CELL, Art.FOOT, grow, func(ci: CanvasItem) -> void: c.paint(ci), not (name.begins_with("fl_") or name.begins_with("tuft") or name == "reed"), 0.35 if is_raider else 0.8, 24.0 if is_raider else 17.0)
		root.add_child(v)
		rigs.append(v)
	for i in 4: await process_frame
	for i in all.size():
		var img: Image = rigs[i].get_texture().get_image()
		img.convert(Image.FORMAT_RGBA8)
		if all[i].begins_with("fl_"):
			# cut to an exact diamond so neighbouring tiles meet without a seam
			for y in Art.CELL.y:
				for x in Art.CELL.x:
					var p := Vector2(x + 0.5, y + 0.5) - Art.FOOT
					if absf(p.x) / 2 + absf(p.y) >= 16.3: img.set_pixel(x, y, Color.TRANSPARENT)
		sheet.blit_rect(img, Rect2i(Vector2i.ZERO, Art.CELL), Vector2i(i % Art.COLS * Art.CELL.x, i / Art.COLS * Art.CELL.y))
	sheet.save_png("res://art/atlas.png")
	quit()
