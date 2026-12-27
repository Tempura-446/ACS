class_name LectureView
## The teaching hall 传功堂 from above: ceremonial carpet, carved sandalwood dais,
## three-panel mountain-calligraphy screen, bronze incense censer, lacquered wooden fish,
## scripture lectern, scroll rack, standing palace lanterns, and rows of woven cushions.
## A picture named buildings/teach-inside takes its place.

const WOOD_DARK := Color("4f2918")
const WOOD_MID := Color("7d4c2c")
const WOOD_WARM := Color("a36e3f")
const GOLD := Color("e2b659")
const GOLD_DIM := Color("a8813c")
const CINNABAR := Color("b43626")
const JADE_CARPET := Color("2b474d")
const IVORY := Color("efe1c1")

static func inside(ci: CanvasItem, w: float, d: float) -> void:
	if w < 64.0 or d < 64.0:
		return
	var cx := w * 0.5
	_carpet(ci, cx, w, d)
	_scroll_rack(ci, 12.0, 21.0)
	_dais(ci, cx)
	_screen(ci, cx)
	_censer(ci, cx - 27.0, 25.5, 6.0)
	_master_cushion(ci, cx, 25.2, 6.0)
	_wooden_fish(ci, cx + 22.0, 24.5, 6.0)
	_lectern(ci, cx, 29.8, 6.0)
	_lantern(ci, w - 15.0, 22.0, 15.0)
	_cushions(ci, cx, d)
	_lantern(ci, 13.0, d - 13.0, 12.5)
	_lantern(ci, w - 13.0, d - 13.0, 12.5)

static func _carpet(ci: CanvasItem, cx: float, w: float, d: float) -> void:
	var x0 := 10.0
	var x1 := w - 10.0
	var y0 := 12.0
	var y1 := d - 8.0
	# Outer indigo-jade ceremonial hall mat with antique bronze trim.
	House.quad(ci, House.p3(x0, y0), House.p3(x1, y0), House.p3(x1, y1), House.p3(x0, y1), JADE_CARPET, true)
	House.quad(ci, House.p3(x0 + 2.5, y0 + 2.5), House.p3(x1 - 2.5, y0 + 2.5), House.p3(x1 - 2.5, y1 - 2.5), House.p3(x0 + 2.5, y1 - 2.5), JADE_CARPET.lightened(0.08), false)
	ci.draw_polyline(PackedVector2Array([
		House.p3(x0 + 3.0, y0 + 3.0), House.p3(x1 - 3.0, y0 + 3.0),
		House.p3(x1 - 3.0, y1 - 3.0), House.p3(x0 + 3.0, y1 - 3.0), House.p3(x0 + 3.0, y0 + 3.0),
	]), GOLD_DIM, 1.0)
	# Central vermilion-lacquer ceremonial aisle runner from dais steps to south entrance.
	var ax0 := cx - 11.0
	var ax1 := cx + 11.0
	House.quad(ci, House.p3(ax0, 38.0), House.p3(ax1, 38.0), House.p3(ax1, y1 - 1.5), House.p3(ax0, y1 - 1.5), CINNABAR.darkened(0.24), false)
	for sx: float in [ax0 + 1.5, ax1 - 1.5]:
		ci.draw_line(House.p3(sx, 39.0), House.p3(sx, y1 - 2.5), GOLD_DIM, 0.9)
	# Subtle golden diamond lotus inlays down the aisle.
	for gy: float in [48.0, 64.0, 80.0]:
		if gy + 4.0 > y1:
			continue
		var pts := PackedVector2Array([
			House.p3(cx, gy - 3.2), House.p3(cx + 3.8, gy), House.p3(cx, gy + 3.2), House.p3(cx - 3.8, gy),
		])
		ci.draw_colored_polygon(pts, Color(GOLD, 0.32))

static func _dais(ci: CanvasItem, cx: float) -> void:
	# Soft isometric drop shadow south-east of the platform.
	House.quad(ci, House.p3(cx - 40.0, 38.0), House.p3(cx + 44.0, 38.0), House.p3(cx + 44.0, 42.0), House.p3(cx - 36.0, 42.0), Color(0.08, 0.03, 0.02, 0.30), false)
	# Lower carved sandalwood tier (y=14..38, z=0..3 -> strictly clear of north cutaway wall).
	House.box(ci, cx - 41.0, 14.0, 0.0, 82.0, 24.0, 3.0, WOOD_MID)
	# Upper raised lecture platform (y=16..35, z=3..6).
	House.box(ci, cx - 37.0, 16.0, 3.0, 74.0, 19.0, 3.0, WOOD_WARM)
	# Decorative gold inlay lines along the dais front riser.
	ci.draw_line(House.p3(cx - 35.0, 35.0, 4.5), House.p3(cx + 35.0, 35.0, 4.5), GOLD_DIM, 1.0)
	# Embroidered cinnabar brocade dais rug with gold double trim.
	House.quad(ci, House.p3(cx - 31.0, 18.0, 6.1), House.p3(cx + 31.0, 18.0, 6.1), House.p3(cx + 31.0, 33.0, 6.1), House.p3(cx - 31.0, 33.0, 6.1), CINNABAR.darkened(0.14), false)
	ci.draw_polyline(PackedVector2Array([
		House.p3(cx - 30.0, 19.0, 6.2), House.p3(cx + 30.0, 19.0, 6.2),
		House.p3(cx + 30.0, 32.0, 6.2), House.p3(cx - 30.0, 32.0, 6.2), House.p3(cx - 30.0, 19.0, 6.2),
	]), GOLD, 0.9)
	# Central carved timber front steps leading onto the dais.
	House.box(ci, cx - 10.0, 35.0, 0.0, 20.0, 5.0, 2.8, WOOD_WARM.darkened(0.08))
	House.quad(ci, House.p3(cx - 7.5, 35.0, 2.9), House.p3(cx + 7.5, 35.0, 2.9), House.p3(cx + 7.5, 40.0, 2.9), House.p3(cx - 7.5, 40.0, 2.9), CINNABAR.darkened(0.22), false)
	ci.draw_line(House.p3(cx - 7.5, 40.0, 1.5), House.p3(cx + 7.5, 40.0, 1.5), GOLD_DIM, 0.9)

static func _screen_wing(ci: CanvasItem, cx: float, side: float, z0: float) -> void:
	var x_in := cx + side * 12.5
	var x_out := cx + side * 23.0
	var y_in := 18.6
	var y_out := 21.4
	var h := 9.2
	var a := House.p3(x_in, y_in, z0)
	var b := House.p3(x_out, y_out, z0)
	var c := House.p3(x_out, y_out, z0 + h)
	var e := House.p3(x_in, y_in, z0 + h)
	House.quad(ci, a, b, c, e, WOOD_DARK)
	var sa := House.p3(lerpf(x_in, x_out, 0.12), lerpf(y_in, y_out, 0.12), z0 + 1.2)
	var sb := House.p3(lerpf(x_in, x_out, 0.88), lerpf(y_in, y_out, 0.88), z0 + 1.2)
	var sc := House.p3(lerpf(x_in, x_out, 0.88), lerpf(y_in, y_out, 0.88), z0 + h - 1.2)
	var se := House.p3(lerpf(x_in, x_out, 0.12), lerpf(y_in, y_out, 0.12), z0 + h - 1.2)
	House.quad(ci, sa, sb, sc, se, IVORY.darkened(0.07 if side < 0.0 else 0.14), false)
	for k in 2:
		var t := 0.36 + k * 0.28
		var bx := lerpf(x_in, x_out, t)
		var by := lerpf(y_in, y_out, t)
		ci.draw_line(House.p3(bx, by, z0 + 2.2), House.p3(bx, by, z0 + h - 2.0), Color("465a52"), 1.0)

static func _screen(ci: CanvasItem, cx: float) -> void:
	# Three-panel low folding Daoist mountain-and-calligraphy screen in exact back-to-front painter's order.
	# Placed at y=17.8..19.6 with top z=16.0 (crest z=16.2) so y > z strictly clears the north cutaway wall wn.
	var z0 := 6.0
	_screen_wing(ci, cx, -1.0, z0)
	# Central rosewood frame panel (y=17.8..19.6, z=6.0..16.0).
	House.box(ci, cx - 12.5, 17.8, z0, 25.0, 1.8, 10.0, WOOD_DARK)
	var sy := 19.65
	House.quad(ci, House.p3(cx - 10.6, sy, z0 + 1.2), House.p3(cx + 10.6, sy, z0 + 1.2), House.p3(cx + 10.6, sy, z0 + 8.8), House.p3(cx - 10.6, sy, z0 + 8.8), IVORY, false)
	# Misty blue-green mountain wash silhouette across the bottom of the silk.
	var mtn := PackedVector2Array([
		House.p3(cx - 10.2, sy, z0 + 1.3),
		House.p3(cx - 6.0, sy, z0 + 4.4),
		House.p3(cx - 1.5, sy, z0 + 2.9),
		House.p3(cx + 3.5, sy, z0 + 5.4),
		House.p3(cx + 10.2, sy, z0 + 2.4),
		House.p3(cx + 10.2, sy, z0 + 1.3),
	])
	ci.draw_colored_polygon(mtn, Color("63827e", 0.55))
	# Vertical classical ink-calligraphy strokes + tiny vermilion chop seal.
	for i in 4:
		var kx := cx - 7.5 + i * 5.0
		ci.draw_line(House.p3(kx, sy, z0 + 3.2 + (i % 2) * 0.9), House.p3(kx, sy, z0 + 7.9), Color("2e241f"), 1.2)
	ci.draw_circle(House.p3(cx - 8.2, sy, z0 + 2.5), 1.0, CINNABAR)
	# Gold crest rail along the top of the center panel (y=18.7 > z=16.2 -> 100% unobstructed).
	ci.draw_line(House.p3(cx - 12.0, 18.7, z0 + 10.2), House.p3(cx + 12.0, 18.7, z0 + 10.2), GOLD, 1.3)
	_screen_wing(ci, cx, 1.0, z0)

static func _master_cushion(ci: CanvasItem, cx: float, y: float, z: float) -> void:
	# Square dark-lacquer kneeling mat under the master's brocade cushion.
	House.quad(ci, House.p3(cx - 10.0, y - 4.2, z + 0.1), House.p3(cx + 10.0, y - 4.2, z + 0.1), House.p3(cx + 10.0, y + 4.2, z + 0.1), House.p3(cx - 10.0, y + 4.2, z + 0.1), WOOD_DARK, true)
	var at := House.p3(cx, y, z + 0.4)
	Art.oval(ci, at + Vector2(0, 1.0), Vector2(9.0, 5.0), Color("24120e"))
	Art.oval(ci, at + Vector2(0, -0.6), Vector2(8.2, 4.4), CINNABAR)
	Art.oval(ci, at + Vector2(0, -1.2), Vector2(5.8, 3.0), CINNABAR.lightened(0.14))
	Art.oval(ci, at + Vector2(0, -1.2), Vector2(2.0, 1.1), GOLD)

static func _censer(ci: CanvasItem, x: float, y: float, z: float) -> void:
	# Low carved rosewood stand + patinated bronze tripod incense censer.
	House.box(ci, x - 4.0, y - 4.0, z, 8.0, 8.0, 4.5, WOOD_DARK)
	var base := House.p3(x, y, z + 5.6)
	Art.oval(ci, base + Vector2(0, 1.2), Vector2(4.4, 2.5), House.O)
	Art.oval(ci, base, Vector2(4.0, 2.3), Color("677d6d"))
	Art.oval(ci, base + Vector2(0, -1.6), Vector2(3.6, 2.0), Color("889e8c"))
	Art.oval(ci, base + Vector2(0, -2.0), Vector2(2.3, 1.2), Color("df5a2d"))
	# Three curling sandalwood incense wisps rising gently above the embers.
	for i in 3:
		var ox := (i - 1) * 1.6
		var p0 := base + Vector2(ox, -2.5)
		var p1 := base + Vector2(ox + (1.4 if i % 2 == 0 else -1.2), -6.5)
		var p2 := base + Vector2(ox + 0.5, -10.5)
		ci.draw_polyline(PackedVector2Array([p0, p1, p2]), Color(0.95, 0.92, 0.84, 0.45), 1.1)

static func _wooden_fish(ci: CanvasItem, x: float, y: float, z: float) -> void:
	# Carved rosewood stand holding the ceremonial vermilion wooden fish (木鱼) and mallet.
	House.box(ci, x - 4.5, y - 4.0, z, 9.0, 8.0, 5.2, WOOD_DARK)
	var at := House.p3(x, y, z + 7.2)
	Art.oval(ci, at + Vector2(0, 2.0), Vector2(4.6, 2.4), GOLD_DIM)
	ci.draw_circle(at, 4.4, House.O)
	ci.draw_circle(at, 3.6, CINNABAR.lightened(0.06))
	ci.draw_arc(at + Vector2(-0.4, 0.4), 2.4, 0.25, 2.6, 8, House.O, 1.3)
	ci.draw_circle(at + Vector2(-1.2, -1.2), 1.1, Color("f08a62"))
	ci.draw_line(at + Vector2(2.2, 1.8), at + Vector2(6.5, 4.2), House.O, 2.4)
	ci.draw_line(at + Vector2(2.2, 1.8), at + Vector2(6.5, 4.2), WOOD_WARM.lightened(0.18), 1.2)
	ci.draw_circle(at + Vector2(2.0, 1.6), 1.3, IVORY)

static func _lectern(ci: CanvasItem, cx: float, y: float, z: float) -> void:
	# Carved low scripture lectern (经案) flush on the upper dais (y=29.8..34.6 <= 35.0).
	House.box(ci, cx - 13.5, y, z, 27.0, 4.8, 5.4, WOOD_DARK)
	ci.draw_line(House.p3(cx - 12.0, y + 4.8, z + 3.2), House.p3(cx + 12.0, y + 4.8, z + 3.2), GOLD_DIM, 0.9)
	var tz := z + 5.6
	House.quad(ci, House.p3(cx - 9.0, y + 0.9, tz), House.p3(cx + 6.5, y + 0.9, tz), House.p3(cx + 6.5, y + 3.9, tz), House.p3(cx - 9.0, y + 3.9, tz), IVORY, true)
	for rx: float in [cx - 9.2, cx + 6.7]:
		ci.draw_line(House.p3(rx, y + 0.6, tz + 0.2), House.p3(rx, y + 4.2, tz + 0.2), Color("5da882"), 2.0)
	for i in 4:
		var ix := cx - 6.8 + i * 3.4
		ci.draw_line(House.p3(ix, y + 1.5, tz + 0.1), House.p3(ix, y + 3.3, tz + 0.1), Color("3c3028"), 0.8)
	House.box(ci, cx + 8.5, y + 1.3, tz - 0.1, 3.0, 2.2, 0.9, Color("2e3136"))
	ci.draw_circle(House.p3(cx + 10.0, y + 2.4, tz + 1.0), 0.9, CINNABAR)

static func _scroll_rack(ci: CanvasItem, x: float, y: float) -> void:
	# Compact west-side scholar's scroll chest (x=12..21, y=21..35, z=0..10 -> strictly clear of west/north walls).
	House.box(ci, x, y, 0.0, 9.0, 14.0, 8.5, WOOD_MID)
	House.box(ci, x + 0.6, y + 0.6, 8.5, 7.8, 12.8, 1.4, WOOD_DARK)
	var scroll_cols: Array[Color] = [IVORY, Color("7eb397"), Color("d8b263"), Color("c87a58")]
	for i in 4:
		var sy := y + 2.2 + i * 2.8
		var a := House.p3(x + 1.6, sy, 10.6)
		var b := House.p3(x + 7.4, sy, 10.6)
		ci.draw_line(a, b, House.O, 3.2)
		ci.draw_line(a, b, scroll_cols[i], 1.9)
		ci.draw_circle(a.lerp(b, 0.5), 0.9, CINNABAR)

static func _lantern(ci: CanvasItem, x: float, y: float, h: float) -> void:
	# Standing palace lantern (落地宫灯) with warm glowing parchment panes and floor pool.
	Art.oval(ci, House.p3(x, y, 0.1), Vector2(12.0, 6.2), Color(1.0, 0.82, 0.42, 0.16))
	House.box(ci, x - 3.0, y - 3.0, 0.0, 6.0, 6.0, 2.0, WOOD_DARK)
	House.rod(ci, Vector3(x, y, 2.0), Vector3(x, y, h - 4.0), WOOD_DARK, 1.8)
	House.box(ci, x - 2.6, y - 2.6, h - 4.0, 5.2, 5.2, 5.0, Color("f6d47a"))
	var core := House.p3(x, y, h - 1.4)
	ci.draw_circle(core, 2.2, Color("fff3c8"))
	House.box(ci, x - 3.4, y - 3.4, h + 1.0, 6.8, 6.8, 1.4, WOOD_DARK)
	ci.draw_circle(House.p3(x, y, h + 3.0), 1.3, GOLD)

static func _cushions(ci: CanvasItem, cx: float, d: float) -> void:
	# Three rows of five woven rush meditation cushions (蒲团), drawn back-to-front.
	# Column spacing 20.0 keeps outer mats at x=[17..31] and [97..111], cleanly clear of south corner lanterns.
	var row_start := 49.0
	var row_step := clampf((d - 16.0 - row_start) * 0.5, 10.0, 16.0)
	for row in 3:
		var ry := row_start + row * row_step
		for col in 5:
			var rx := cx - 40.0 + col * 20.0
			House.quad(ci, House.p3(rx - 6.8, ry - 4.8), House.p3(rx + 6.8, ry - 4.8), House.p3(rx + 6.8, ry + 4.8), House.p3(rx - 6.8, ry + 4.8), Color("7a623c"), false)
			var at := House.p3(rx, ry, 0.3)
			Art.oval(ci, at + Vector2(0, 0.9), Vector2(7.6, 4.4), Color("281811"))
			var honor := row == 0 and col >= 1 and col <= 3
			var rush_col: Color = Color("cfa858") if (row + col) % 2 == 0 else Color("ba9044")
			var fill: Color = Color("5f9278") if honor else rush_col
			Art.oval(ci, at + Vector2(0, -0.7), Vector2(7.0, 3.8), fill)
			Art.oval(ci, at + Vector2(0, -1.2), Vector2(4.6, 2.4), fill.lightened(0.16))
			Art.oval(ci, at + Vector2(0, -1.2), Vector2(1.4, 0.8), GOLD if honor else Color("7d5426"))
			if honor and col != 2:
				var sa := House.p3(rx + 4.2, ry - 3.4, 0.5)
				var sb := House.p3(rx + 6.2, ry - 1.0, 0.5)
				ci.draw_line(sa, sb, House.O, 2.2)
				ci.draw_line(sa, sb, IVORY, 1.2)
