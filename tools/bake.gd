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

	func bamboo(stalks: Array) -> void:
		shadow(11)
		for st: Array in stalks:
			var bx: float = st[0]
			var h: float = st[1]
			var lean: float = st[2]
			var col: Color = st[3]
			var segs := 5
			var prev := Vector2(bx, 0)
			for i in range(1, segs + 1):
				var u := i / float(segs)
				var nxt := Vector2(bx + lean * u * u, -h * u)
				ci.draw_line(prev, nxt, Color("142416"), 3.8)
				ci.draw_line(prev, nxt, col.darkened(0.18 * (1.0 - u)), 2.4)
				ci.draw_line(prev + Vector2(-0.5, 0), nxt + Vector2(-0.5, 0), col.lightened(0.24), 0.9)
				ci.draw_line(nxt + Vector2(-1.8, 0.2), nxt + Vector2(1.8, -0.2), Color("b7de94"), 1.0)
				if i >= 2:
					var dir := -1.0 if (i + int(absf(bx))) % 2 == 0 else 1.0
					for k in 3:
						var ang := (-0.55 - k * 0.34) if dir > 0 else (PI + 0.55 + k * 0.34)
						var len := rng.randf_range(5.5, 9.0)
						var tip := nxt + Vector2.from_angle(ang) * len
						var mid := nxt.lerp(tip, 0.5) + Vector2(0, -1.6)
						var lcol := col.lightened(0.16 if k == 0 else -0.06 * k)
						Art.poly(ci, [nxt, mid + Vector2(0, -1.1), tip, mid + Vector2(0, 1.1)], lcol, Color("142618"), 0.5)
				prev = nxt

	func pine_snow_tree(h: float, w: float) -> void:
		pine(h, w, Color("2f4f42"))
		var tiers := 5
		for i in tiers:
			var u := i / float(tiers)
			var y := -h * (0.18 + u * 0.70)
			var tw := w * (1.0 - u * 0.78)
			var pts := [Vector2(0, y - h * 0.23), Vector2(tw * 0.82, y - 0.5), Vector2(tw * 0.2, y - 2.6), Vector2(-tw * 0.3, y - 1.2), Vector2(-tw * 0.85, y - 0.8)]
			Art.poly(ci, pts, Color("e6eff5"), Color("8ca5b8"), 0.6)
			Art.poly(ci, [Vector2(0, y - h * 0.23), Vector2(tw * 0.35, y - 3.6), Vector2(-tw * 0.65, y - 1.8)], Color("f7fbff"))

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
			"pine0": pine(46, 13, Color("3e6632"))
			"pine1": pine(50, 11, Color("2f5938"))
			"pine2": pine(38, 14, Color("537330"))
			"pine_snow": pine_snow_tree(48, 13)
			"bamboo0":
				bamboo([
					[-6.0, 44.0, -4.5, Color("458a4f")],
					[-1.5, 50.0, 2.5, Color("5da65e")],
					[4.5, 42.0, 5.5, Color("3b7844")],
					[1.5, 34.0, -2.0, Color("6cb569")],
				])
			"bamboo1":
				bamboo([
					[-5.0, 48.0, -5.5, Color("569e58")],
					[0.5, 40.0, 1.5, Color("3a7846")],
					[5.5, 47.0, 4.8, Color("4c9152")],
				])
			"oak0", "oak1", "autumn", "pale", "maple", "oak_snow":
				var base: Color = {
					"oak0": Color("658c38"), "oak1": Color("4a7838"), "autumn": Color("c79b30"),
					"pale": Color("9ad4a8"), "maple": Color("c93d2b"), "oak_snow": Color("ccdbe6"),
				}[kind]
				shadow(13)
				Art.poly(ci, [Vector2(-2.4, 1), Vector2(2.4, 1), Vector2(1.6, -13), Vector2(-1.6, -13)], Color("4a3320"), Color("1d140c"), 0.8)
				ci.draw_line(Vector2(0, -8), Vector2(7, -16), Color("3a2817"), 1.8)
				ci.draw_line(Vector2(0, -10), Vector2(-6, -16), Color("3a2817"), 1.5)
				leafy(Vector2(-7, -16), 8.5, base, 90)
				leafy(Vector2(7, -18), 8.5, base, 90)
				leafy(Vector2(0, -25), 10, base, 130)
				if kind == "pale":
					var hubs := [[Vector2(-7, -16), 7.2], [Vector2(7, -18), 7.2], [Vector2(0, -25), 8.6]]
					for i in 28:
						var h: Array = hubs[i % 3]
						var ang := rng.randf() * TAU
						var rad := sqrt(rng.randf()) * float(h[1])
						var pt: Vector2 = h[0] + Vector2(cos(ang) * rad, sin(ang) * rad * 0.70)
						ci.draw_circle(pt, rng.randf_range(0.85, 1.25), Color("f7c0b6") if i % 3 == 0 else Color("ec9a92"))
				elif kind == "maple":
					for i in 22: ci.draw_circle(Vector2(rng.randf_range(-12, 11), rng.randf_range(-31, -13)), 1.1, Color("f29338") if i % 2 else Color("e85636"))
				elif kind == "oak_snow":
					for cap: Array in [[Vector2(-7, -18.5), 7.6], [Vector2(7, -20.5), 7.6], [Vector2(0, -28.0), 9.2]]:
						var cp: Vector2 = cap[0]
						var rw: float = float(cap[1])
						# Shaded blue-white underside drift + sunlit pure snow crest
						var drift := [
							cp + Vector2(-rw, 2.2), cp + Vector2(-rw * 0.65, -rw * 0.42),
							cp + Vector2(0.0, -rw * 0.56), cp + Vector2(rw * 0.68, -rw * 0.36),
							cp + Vector2(rw, 2.4), cp + Vector2(rw * 0.42, 0.8),
							cp + Vector2(-0.5, 2.0), cp + Vector2(-rw * 0.48, 0.7),
						]
						Art.poly(ci, drift, Color("d4e4f0"), Color("8ba4b8"), 0.5)
						var crest := [
							cp + Vector2(-rw * 0.82, 0.2), cp + Vector2(-rw * 0.48, -rw * 0.40),
							cp + Vector2(0.0, -rw * 0.54), cp + Vector2(rw * 0.52, -rw * 0.32),
							cp + Vector2(rw * 0.25, -0.4), cp + Vector2(-rw * 0.32, 0.2),
						]
						Art.poly(ci, crest, Color("f6fbff"))
			"bridge_deck":
				# Dressed warm-stone & timber isometric bridge decking matching fl_* diamond mask.
				var sq := func(x: float, y: float, w: float, d: float, col: Color) -> void:
					var x1 := minf(x + w, 16.4)
					var y1 := minf(y + d, 16.4)
					x = maxf(x, -16.4)
					y = maxf(y, -16.4)
					if x1 > x and y1 > y: House.quad(ci, House.p3(x, y), House.p3(x1, y), House.p3(x1, y1), House.p3(x, y1), col, false)
				sq.call(-18, -18, 36, 36, Color("665a4a"))
				for row in 4:
					var y0 := -16.0 + row * 8.0
					for col_i in 2:
						var x0 := -16.0 + col_i * 16.0 + (row % 2) * 4.0 - 2.0
						var tone := Color("b9a88a").lightened(((row * 3 + col_i * 5) % 3) * 0.04)
						sq.call(x0 + 0.5, y0 + 0.5, 15.0, 6.9, tone)
						ci.draw_line(House.p3(maxf(x0 + 1.0, -15.5), y0 + 0.8), House.p3(minf(x0 + 14.5, 15.5), y0 + 0.8), Color("dfd3b8"), 0.8)
			"bridge_post":
				shadow(5.5)
				stone_body([Vector2(-4.5, 1), Vector2(-4.0, -4), Vector2(4.0, -4), Vector2(4.5, 1)], Color("9c9483"))
				Art.poly(ci, [Vector2(-2.5, -4), Vector2(-2.2, -16), Vector2(2.2, -16), Vector2(2.5, -4)], Color("9c2e22"), Color("1e100d"), 0.9)
				ci.draw_line(Vector2(-0.8, -5), Vector2(-0.8, -15), Color("cc4d3b"), 0.9)
				Art.poly(ci, [Vector2(-3.8, -16), Vector2(-3.8, -18), Vector2(3.8, -18), Vector2(3.8, -16)], Color("d9ae58"), Color("1e100d"), 0.7)
				Art.oval(ci, Vector2(0, -21), Vector2(3.4, 3.6), Color("1e100d"))
				Art.oval(ci, Vector2(0, -21), Vector2(2.6, 2.8), Color("e66530"))
				Art.oval(ci, Vector2(-0.4, -21.3), Vector2(1.4, 1.8), Color("ffe084"))
				Art.poly(ci, [Vector2(-4.6, -24), Vector2(0, -27.5), Vector2(4.6, -24)], Color("476b63"), Color("16201e"), 0.8)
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
				leafy(Vector2(-9, -20), 9, Color("df8f98"), 110)
				leafy(Vector2(9, -23), 9.5, Color("e49ba2"), 120)
				leafy(Vector2(0, -31), 11, Color("f2b7ba"), 170)
			"lion":
				shadow(12)
				# Stepped carved lotus-petal stone pedestal
				stone_body([Vector2(-11, 2), Vector2(-10, -4.5), Vector2(10, -4.5), Vector2(11, 2)], Color("746f62"))
				stone_body([Vector2(-8.8, -4), Vector2(-8.4, -7.5), Vector2(8.4, -7.5), Vector2(8.8, -4)], Color("918b7b"))
				for lx: float in [-5.5, -1.8, 1.8, 5.5]:
					ci.draw_line(Vector2(lx, -7.0), Vector2(lx, -4.5), Color("585449"), 0.8)
				var s := Color("aba490")
				var k := Color("231e18")
				Art.poly(ci, [Vector2(-7.2, -7.5), Vector2(-8.4, -15.5), Vector2(-3.2, -21.5), Vector2(4.2, -18.5), Vector2(5.2, -7.5)], s.darkened(0.12), k, 1.0)
				ci.draw_polyline([Vector2(-7.2, -9.5), Vector2(-11.4, -13.5), Vector2(-9.2, -19.5)], s.darkened(0.22), 2.8)
				for x: float in [1.0, 5.2]: Art.poly(ci, [Vector2(x - 1.7, -16.5), Vector2(x + 1.9, -16.5), Vector2(x + 2.7, -7.5), Vector2(x - 1.7, -7.5)], s, k, 0.8)
				# Crimson-gold ceremonial collar & bronze bell
				ci.draw_line(Vector2(0.0, -17.0), Vector2(6.5, -16.0), Color("a83226"), 1.6)
				ci.draw_circle(Vector2(5.2, -15.4), 1.6, Color("e6bd5c"))
				for i in 11: Art.oval(ci, Vector2(2.2, -22.5) + Vector2.from_angle(i * TAU / 11) * 5.8, Vector2(2.7, 2.7), s.darkened(0.32 if i % 2 else 0.20))
				Art.oval(ci, Vector2(3.2, -22.5), Vector2(5.2, 4.9), s.lightened(0.14))
				Art.poly(ci, [Vector2(5.2, -23.5), Vector2(10.2, -22.0), Vector2(9.8, -18.8), Vector2(5.2, -18.4)], s, k, 0.8)
				ci.draw_line(Vector2(6.2, -20.2), Vector2(10.0, -20.4), k, 0.8)
				ci.draw_circle(Vector2(5.2, -24.5), 1.0, k)
			"spring":
				Art.oval(ci, Vector2(0, -2), Vector2(27, 13.5), Color("454138"))
				for i in 14: stone_body([Vector2(-4, 1), Vector2(-3, -4.5), Vector2(2, -5.2), Vector2(4.5, 0)].map(func(p: Vector2) -> Vector2: return p + Vector2.from_angle(i * TAU / 14) * Vector2(24.5, 11.8) + Vector2(0, -1)), Color("827d6e").darkened(0.14 if i % 2 else 0.0))
				Art.oval(ci, Vector2(0, -2.5), Vector2(20.5, 9.2), Color("267d8a"))
				Art.oval(ci, Vector2(-2.5, -3.5), Vector2(14, 5.5), Color("66cfc8"))
				Art.oval(ci, Vector2(-4, -4.2), Vector2(7, 2.6), Color("b8f6ee"))
				# Miniature carved stone garden lantern on the rim.
				stone_body([Vector2(15, -6), Vector2(15, -15), Vector2(19, -15), Vector2(19, -6)], Color("9b9586"))
				ci.draw_rect(Rect2(15.6, -19, 2.8, 3.6), Color("ffcf6a"))
				stone_body([Vector2(13, -19), Vector2(17, -23), Vector2(21, -19)], Color("737065"))
				# Delicate rising hot-spring steam wisps (soft pale-jade mist so Sel-Out frames them gently)
				for i in 4:
					var sx := -8.5 + i * 5.2
					var sy := -8.5 - (i % 2) * 3.5
					ci.draw_arc(Vector2(sx, sy), 3.4, PI * 0.65, PI * 1.55, 8, Color("bfeae4"), 1.35)
					ci.draw_arc(Vector2(sx + 1.8, sy - 4.8), 2.5, -PI * 0.45, PI * 0.45, 7, Color("e6faf7"), 1.05)
			"stele":
				shadow(14)
				stone_body([Vector2(-13, 1), Vector2(-11, -5.5), Vector2(11, -5.5), Vector2(13, 1)], Color("6b675c"))
				stone_body([Vector2(-8.2, -5), Vector2(-8.8, -31), Vector2(-5.5, -37), Vector2(5.5, -37), Vector2(8.6, -31), Vector2(7.8, -5)], Color("949082"))
				Art.poly(ci, [Vector2(4, -5), Vector2(4.6, -35), Vector2(8.6, -31), Vector2(7.8, -5)], Color("625e54"))
				# Carved dragon-scroll cap + golden Daoist seal glyphs.
				stone_body([Vector2(-10, -33), Vector2(-6, -40), Vector2(0, -42), Vector2(6, -40), Vector2(10, -33), Vector2(0, -31)], Color("7b7669"))
				ci.draw_circle(Vector2(0, -36.5), 2.0, Color("e6bd5c"))
				for i in 6:
					for x: float in [-4.8, -1.2, 2.2]:
						var col := Color("e6bd5c") if x == -1.2 else Color("3b382f")
						ci.draw_line(Vector2(x - 1, -28 + i * 3.6), Vector2(x + 1, -27.4 + i * 3.6 + (i % 2)), col, 1.0)
				leafy(Vector2(-8.5, -3), 4.2, Color("567a34"), 24)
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
				shadow(25)
				Art.poly(ci, [Vector2(-10, 2), Vector2(-4.5, -4), Vector2(-5.5, -19), Vector2(5.5, -19), Vector2(5.5, -4), Vector2(12, 1.4), Vector2(3, 0)], Color("5d4329"), Color("1d140c"), 1)
				for x: float in [-2.2, 1.8]: ci.draw_line(Vector2(x, -18), Vector2(x - 1, -2), Color("382616"), 1)
				for p: Array in [[-15, -24, 11.5], [15, -26, 11.5], [-7, -35, 12.5], [8, -38, 12.5], [0, -29, 13.5]]: leafy(Vector2(p[0], p[1]), p[2], Color("5f8b3c"), 135)
				for x: float in [-14, -8, -3, 4, 10, 15]:
					ci.draw_line(Vector2(x, -19), Vector2(x + 1.0, -9.5), Color("db3d2a"), 1.7)
					ci.draw_circle(Vector2(x + 1.0, -8.8), 1.2, Color("f2c64d"))
			"shrine":
				shadow(18)
				Art.poly(ci, [Vector2(-16, 0), Vector2(0, 5.5), Vector2(16, 0), Vector2(16, -4.5), Vector2(0, 1), Vector2(-16, -4.5)], Color("736e62"), Color("231e18"), 0.9)
				Art.poly(ci, [Vector2(-11.5, -3), Vector2(-11.5, -20), Vector2(11.5, -20), Vector2(11.5, -3), Vector2(0, 0)], Color("942f22"), Color("20100c"), 1)
				Art.poly(ci, [Vector2(-5.5, -2), Vector2(-5.5, -15.5), Vector2(5.5, -15.5), Vector2(5.5, -2)], Color("2a1512"))
				ci.draw_circle(Vector2(0, -8.5), 3.0, Color("ffd166"))
				# Sweeping upturned flying-eave roof + golden pearl finial.
				Art.poly(ci, [Vector2(-21, -21), Vector2(-16, -18), Vector2(-9, -27), Vector2(-7, -32), Vector2(7, -32), Vector2(9, -27), Vector2(16, -18), Vector2(21, -21), Vector2(18, -17.5), Vector2(0, -15.5), Vector2(-18, -17.5)], Color("396c64"), Color("15211e"), 1)
				ci.draw_circle(Vector2(0, -34.5), 2.4, Color("e6bd5c"))
				for i in 9: ci.draw_line(Vector2(-6 + i * 1.5, -31), Vector2(-14 + i * 3.5, -17.5), Color("264a44"), 0.8)
				for x: float in [-10, 10]:
					Art.oval(ci, Vector2(x, -14), Vector2(2.2, 2.8), Color("d64228"))
					ci.draw_circle(Vector2(x, -14.2), 1.3, Color("ffd97d"))
			"brazier":
				shadow(10)
				# Dressed stone tripod plinth + carved bronze courtyard fire-cauldron (青铜火盆)
				stone_body([Vector2(-9, 1.5), Vector2(-8, -2.5), Vector2(8, -2.5), Vector2(9, 1.5)], Color("7c7668"))
				for x: float in [-5.5, 0.0, 5.5]: ci.draw_line(Vector2(x * 0.75, -10.5), Vector2(x, -2.0), Color("3c2f20"), 2.4)
				Art.poly(ci, [Vector2(-9.5, -15.0), Vector2(9.5, -15.0), Vector2(6.5, -8.5), Vector2(-6.5, -8.5)], Color("7f6636"), Color("22190e"), 1.0)
				Art.poly(ci, [Vector2(-10.5, -15.2), Vector2(10.5, -15.2), Vector2(9.2, -13.2), Vector2(-9.2, -13.2)], Color("b08e48"), Color("22190e"), 0.8)
				ci.draw_line(Vector2(-6.2, -11.4), Vector2(6.2, -11.4), Color("d4ae5a"), 1.1)
				Art.oval(ci, Vector2(0, -15.2), Vector2(7.6, 2.8), Color("9a2a18"))
				Art.oval(ci, Vector2(0, -18.5), Vector2(6.5, 7.5), Color("ff8028", 0.30))
				blob(Vector2(0, -18.0), Vector2(5.4, 6.8), Color("e25824"))
				blob(Vector2(0, -17.0), Vector2(3.4, 4.6), Color("ffbe4a"))
				blob(Vector2(0, -16.0), Vector2(1.8, 2.6), Color("fff1a8"))
			"basin":
				shadow(15)
				# Carved octagonal white-granite courtyard lotus pool (荷花池) with ripples & twin blooming lotuses
				Art.oval(ci, Vector2(0, -3.5), Vector2(14.5, 9.5), Color("444038"))
				Art.oval(ci, Vector2(0, -5.6), Vector2(14.2, 9.0), Color("aba492"))
				Art.oval(ci, Vector2(0, -5.6), Vector2(11.4, 6.9), Color("246678"))
				Art.oval(ci, Vector2(-1.6, -6.2), Vector2(8.0, 4.4), Color("3c96a4"))
				Art.oval(ci, Vector2(-3.0, -6.8), Vector2(4.2, 2.0), Color("88dfd8", 0.55))
				for p: Array in [[-5.2, -5.6, 3.0], [4.8, -4.4, 2.8], [1.6, -8.4, 2.6], [-1.2, -3.0, 2.4]]:
					Art.oval(ci, Vector2(p[0], p[1]), Vector2(p[2], p[2] * 0.62), Color("3c7640"))
					Art.oval(ci, Vector2(p[0] - 0.3, p[1] - 0.3), Vector2(p[2] * 0.76, p[2] * 0.44), Color("5aa052"))
				for fl: Vector2 in [Vector2(-5.2, -6.8), Vector2(4.6, -5.6)]:
					for k in 5:
						Art.oval(ci, fl + Vector2.from_angle(k * TAU / 5.0) * 1.4, Vector2(1.4, 1.0), Color("f5c2ca"))
					ci.draw_circle(fl, 1.0, Color("f6d468"))

const GROW := {"stump": 1.6, "boulder0": 1.75, "boulder1": 1.75, "rubble": 1.75, "crystal": 1.7, "shard": 1.7, "bush0": 1.7, "bush1": 1.7, "bush2": 1.7,
	"tuft0": 1.7, "tuft1": 1.7, "tuft2": 1.7, "tuft3": 1.7, "reed": 1.7, "blossom": 2.1, "lion": 1.7, "spring": 1.6, "stele": 1.7, "elder": 1.75, "shrine": 1.7, "brazier": 1.6, "basin": 1.8, "post": 1.55, "crane": 1.25, "tortoise": 1.3, "wolf": 1.5, "boar": 1.6, "lynx": 1.4, "blade": 1.25, "reed_sword": 1.25, "cinder_adept": 1.25, "moss_monk": 1.25, "kite_duelist": 1.25,
	"bamboo0": 1.9, "bamboo1": 1.95, "maple": 1.95, "pine_snow": 1.95, "oak_snow": 1.95, "bridge_deck": 1.0, "bridge_post": 1.55}
const RAIDERS := ["blade", "reed_sword", "cinder_adept", "moss_monk", "kite_duelist", "wolf", "boar", "lynx"]
const SOFT_BAKE := ["pine0", "pine1", "pine2", "oak0", "oak1", "autumn", "pale", "blossom", "bamboo0", "bamboo1", "maple", "pine_snow", "oak_snow", "spring", "stele", "elder", "shrine", "bridge_deck", "bridge_post", "boulder0", "boulder1", "crystal", "lion", "brazier", "basin", "pagoda"]

func _initialize() -> void:
	var all := Art.cells()
	var sheet := Image.create_empty(Art.COLS * Art.CELL.x, ceili(all.size() / float(Art.COLS)) * Art.CELL.y, false, Image.FORMAT_RGBA8)
	var rigs := []
	for name in all:
		var c := Cell.new()
		c.kind = name
		var grow: float = GROW[name] if GROW.has(name) else (1.0 if "_" in name or name.begins_with("wall") or name in ["pagoda", "shadow"] else 1.95)
		var is_raider := name in RAIDERS
		var is_soft := name in SOFT_BAKE or name.begins_with("wall") or name.begins_with("fl_") or (name.length() > 2 and name[0] == "w" and "_" in name)
		var dither := 0.15 if is_raider else (0.4 if is_soft else 0.8)
		var levels := 36.0 if is_raider else (24.0 if is_soft else 17.0)
		var edge := not (name.begins_with("fl_") or name == "bridge_deck" or name.begins_with("tuft") or name == "reed")
		var v := Pixel.rig(Art.CELL, Art.FOOT, grow, func(ci: CanvasItem) -> void: c.paint(ci), edge, dither, levels)
		root.add_child(v)
		rigs.append(v)
	for i in 4: await process_frame
	for i in all.size():
		var img: Image = rigs[i].get_texture().get_image()
		img.convert(Image.FORMAT_RGBA8)
		if all[i].begins_with("fl_") or all[i] == "bridge_deck":
			# cut to an exact diamond so neighbouring tiles meet without a seam
			for y in Art.CELL.y:
				for x in Art.CELL.x:
					var p := Vector2(x + 0.5, y + 0.5) - Art.FOOT
					if absf(p.x) / 2 + absf(p.y) >= 16.3: img.set_pixel(x, y, Color.TRANSPARENT)
		sheet.blit_rect(img, Rect2i(Vector2i.ZERO, Art.CELL), Vector2i(i % Art.COLS * Art.CELL.x, i / Art.COLS * Art.CELL.y))
	sheet.save_png("res://art/atlas.png")
	quit()
