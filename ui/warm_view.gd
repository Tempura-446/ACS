class_name WarmView
## The rooms of heat and cold from above: an ice cellar (冰窖) of cut ice blocks and straw,
## a frost chamber (寒玉室) of crystal veins and frost-jade cultivation beds, and a fire chamber
## (地火室) over a glowing volcanic earth-fire hearth.

const ICE_LIGHT := Color("d6f4fc")
const ICE_MID := Color("97d8ed")
const ICE_DEEP := Color("5ca5c4")
const FROST_FLOOR := Color("273e4c")
const BASALT := Color("332322")
const BASALT_HI := Color("543832")
const EMBER_HOT := Color("ffe58a")
const EMBER_MID := Color("ff7a28")
const EMBER_DEEP := Color("b8321a")
const GOLD_TRIM := Color("d9aa52")
const WOOD_CHEST := Color("6e472b")

static func inside(ci: CanvasItem, type: String, w: float, d: float) -> void:
	if w < 32.0 or d < 32.0:
		return
	match type:
		"cellar": _cellar(ci, w, d)
		"frost": _frost(ci, w, d)
		"kiln": _kiln(ci, w, d)

static func _cellar(ci: CanvasItem, w: float, d: float) -> void:
	# Sunken cold-stone cellar floor with pale frost sheen.
	House.quad(ci, House.p3(5.0, 5.0), House.p3(w - 5.0, 5.0), House.p3(w - 5.0, d - 5.0), House.p3(5.0, d - 5.0), Color("3c5059"), true)
	Art.oval(ci, House.p3(w * 0.5, d * 0.44, 0.1), Vector2(w * 0.46, d * 0.24), Color("b8ebfa", 0.14))
	# Insulating golden straw spread beneath the ice stacks.
	var straw_cols: Array[Color] = [Color("d4b56a"), Color("b08c46")]
	for i in 16:
		var sx := 8.0 + float((i * 23) % maxi(1, int(w - 18.0)))
		var sy := 12.0 + float((i * 17) % maxi(1, int(d - 22.0)))
		ci.draw_line(House.p3(sx, sy), House.p3(sx + 4.5, sy + 2.2), straw_cols[i % 2], 1.2)
	# Back-to-front cut glacial ice blocks (y=14..35, heights 8.5..11.0 -> strictly clear of wn/ww).
	var blocks := [
		[13.5, 14.0, 12.5, 10.0, 10.0, ICE_LIGHT],
		[28.0, 14.0, 13.0, 10.0, 10.8, ICE_MID],
		[43.0, 14.0, 12.0, 10.0, 9.5, ICE_LIGHT],
		[14.0, 25.5, 13.0, 10.0, 9.0, ICE_MID],
		[30.0, 25.5, 14.0, 10.0, 11.5, ICE_LIGHT],
		[46.0, 25.5, 10.0, 10.0, 8.5, ICE_MID],
	]
	for b: Array in blocks:
		var bx: float = b[0]
		var by: float = b[1]
		var bw: float = b[2]
		var bd: float = b[3]
		var bh: float = b[4]
		var col: Color = b[5]
		House.box(ci, bx, by, 0.0, bw, bd, bh, col)
		# Crisp specular crystal sheen along top edge and subtle internal fracture line.
		ci.draw_line(House.p3(bx + 1.5, by + 1.5, bh + 0.1), House.p3(bx + bw - 2.0, by + 1.5, bh + 0.1), Color("f2fdff"), 1.0)
		ci.draw_line(House.p3(bx + 2.5, by + bd, bh * 0.65), House.p3(bx + bw * 0.6, by + bd, bh * 0.25), Color("e6fbff", 0.55), 0.8)
	# Front-west cedar preservation chest with iron hoops & brass clasp (x=12.5, h=8.5 -> 4px clear of ww).
	House.box(ci, 12.5, d - 20.0, 0.0, 13.5, 11.0, 8.5, WOOD_CHEST)
	ci.draw_line(House.p3(12.5, d - 9.0, 5.4), House.p3(26.0, d - 9.0, 5.4), Color("3c3f42"), 1.2)
	ci.draw_circle(House.p3(19.2, d - 9.0, 5.4), 1.3, GOLD_TRIM)
	# Front-east provisions crate holding sealed ceramic pickle jars & herb bundles.
	House.box(ci, w - 23.0, d - 20.0, 0.0, 14.0, 11.0, 8.5, WOOD_CHEST.lightened(0.08))
	for jx: float in [w - 19.0, w - 13.0]:
		var jp := House.p3(jx, d - 14.5, 9.6)
		ci.draw_circle(jp, 2.8, House.O)
		ci.draw_circle(jp, 2.1, Color("8a5539"))
		ci.draw_circle(jp + Vector2(0, -0.6), 1.1, Color("b83828"))
	# Soft drifting chill vapor wisps above the ice stack.
	for i in 3:
		var vp := House.p3(20.0 + float(i) * 14.0, 22.0 + float(i % 2) * 8.0, 13.5)
		ci.draw_polyline(PackedVector2Array([vp, vp + Vector2(3.5, -2.5), vp + Vector2(7.0, -1.5)]), Color("e8fbff", 0.35), 1.1)

static func _frost(ci: CanvasItem, w: float, d: float) -> void:
	var cx := w * 0.5
	var cy := d * 0.54
	# Deep glacial slate floor inlaid with a hexagonal Frost-Jade formation (玄冰阵), inset cleanly inside y<=58.5.
	House.quad(ci, House.p3(5.0, 5.0), House.p3(w - 5.0, 5.0), House.p3(w - 5.0, d - 5.0), House.p3(5.0, d - 5.0), FROST_FLOOR, true)
	Art.oval(ci, House.p3(cx, cy, 0.1), Vector2(36.0, 19.0), Color("88e4ff", 0.14))
	House.ring(ci, cx, cy, 0.1, 22.5, Color("9fe4ff", 0.72), 1.5)
	House.ring(ci, cx, cy, 0.1, 16.5, Color("6cc2e6", 0.55), 1.0)
	# Six-pointed frost-crystal star spokes on the stone floor.
	var hex := PackedVector2Array()
	for i in 7:
		var ang := float(i) * TAU / 6.0
		var pt := House.p3(cx + cos(ang) * 16.5, cy + sin(ang) * 16.5, 0.15)
		hex.append(pt)
		if i < 6:
			ci.draw_line(House.p3(cx, cy, 0.15), House.p3(cx + cos(ang) * 22.5, cy + sin(ang) * 22.5, 0.15), Color("b8f0ff", 0.32), 0.9)
	ci.draw_polyline(hex, Color("c4f4ff", 0.55), 1.0)
	# Faceted translucent ice-crystal spires along the rear edge (y=15..18, top z=11..13.5 -> strictly y > z).
	var spires := [
		[17.0, 15.5, 11.5, 3.6], [26.0, 16.5, 9.0, 3.0], [36.0, 15.5, 12.8, 3.8],
		[60.0, 15.5, 12.5, 3.8], [70.0, 16.5, 9.5, 3.0], [79.0, 15.5, 11.8, 3.6],
	]
	for s: Array in spires:
		_crystal(ci, float(s[0]), float(s[1]), float(s[2]), float(s[3]))
	# Central glacial lotus spirit pedestal between the beds (y=21, z=0..10.5 -> strictly clear).
	House.box(ci, cx - 5.0, 18.0, 0.0, 10.0, 8.0, 4.2, ICE_DEEP)
	var orb := House.p3(cx, 22.0, 8.2)
	ci.draw_circle(orb, 6.2, Color("8ae8ff", 0.22))
	ci.draw_circle(orb, 3.8, House.O)
	ci.draw_circle(orb, 3.0, ICE_LIGHT)
	ci.draw_circle(orb + Vector2(-1.0, -1.0), 1.2, Color.WHITE)
	# Twin sculpted Frost-Jade Cultivation Beds (寒玉床) drawn back-to-front.
	for bx: float in [w * 0.28, w * 0.72]:
		var by := d * 0.56
		House.quad(ci, House.p3(bx - 12.0, by + 9.0), House.p3(bx + 13.0, by + 9.0), House.p3(bx + 13.0, by + 11.5), House.p3(bx - 10.0, by + 11.5), Color(0.05, 0.12, 0.18, 0.35), false)
		House.box(ci, bx - 11.5, by - 8.5, 0.0, 23.0, 17.0, 4.8, ICE_DEEP)
		House.box(ci, bx - 10.2, by - 7.4, 4.8, 20.4, 14.8, 2.0, ICE_MID)
		# Carved lotus frost-jade headrest at the north side of the bed.
		House.box(ci, bx - 4.5, by - 6.6, 6.8, 9.0, 3.0, 2.2, ICE_LIGHT)
		# Glowing white-jade meditation cushion disc.
		var mat_pt := House.p3(bx, by + 0.6, 7.2)
		Art.oval(ci, mat_pt + Vector2(0, 0.7), Vector2(7.0, 3.9), ICE_DEEP.darkened(0.25))
		Art.oval(ci, mat_pt, Vector2(6.2, 3.4), Color("e6fbff"))
		Art.oval(ci, mat_pt + Vector2(0, -0.4), Vector2(2.6, 1.4), Color("88d8f2"))
	# Small corner frost crystal clusters near the south edge.
	_crystal(ci, 13.0, d - 12.0, 8.5, 2.8)
	_crystal(ci, w - 13.0, d - 12.0, 8.5, 2.8)

static func _crystal(ci: CanvasItem, x: float, y: float, tall: float, r: float) -> void:
	var left := House.p3(x - r, y)
	var mid := House.p3(x, y + r * 0.45)
	var right := House.p3(x + r, y)
	var tip := House.p3(x, y, tall)
	ci.draw_colored_polygon(PackedVector2Array([left, mid, tip]), ICE_LIGHT)
	ci.draw_colored_polygon(PackedVector2Array([mid, right, tip]), ICE_DEEP)
	ci.draw_polyline(PackedVector2Array([left, tip, right]), House.O, 0.9)
	ci.draw_line(tip, mid, Color.WHITE, 1.0)

static func _kiln(ci: CanvasItem, w: float, d: float) -> void:
	var cx := w * 0.5
	var cy := d * 0.57
	# Scorched volcanic basalt chamber floor laced with glowing earth-fire fissures (地火脉), cleanly inside y<=58.5.
	House.quad(ci, House.p3(5.0, 5.0), House.p3(w - 5.0, 5.0), House.p3(w - 5.0, d - 5.0), House.p3(5.0, d - 5.0), BASALT, true)
	Art.oval(ci, House.p3(cx, cy, 0.1), Vector2(34.0, 17.0), Color("ff6e24", 0.16))
	# Glowing magma channels branching from the north hearth pit into the floor formation.
	for fx: float in [-20.0, 0.0, 20.0]:
		var a := House.p3(cx + fx * 0.7, 23.0, 0.1)
		var b := House.p3(cx + fx * 0.9, cy, 0.1)
		ci.draw_line(a, b, Color(EMBER_DEEP, 0.8), 2.6)
		ci.draw_line(a, b, Color(EMBER_MID, 0.85), 1.2)
	House.ring(ci, cx, cy, 0.15, 21.0, Color("ff9a42", 0.74), 1.5)
	House.ring(ci, cx, cy, 0.15, 15.0, Color("d95026", 0.58), 1.0)
	# Sunken carved basalt earth-fire hearth pit along the north side (x=13..w-13, y=13..24, z=0..6 -> strictly y > z, x > z).
	var hx0 := 13.0
	var hw := w - 26.0
	House.box(ci, hx0, 13.0, 0.0, hw, 11.5, 5.5, BASALT_HI)
	# Glowing recessed coal bed inside the basalt rim.
	House.quad(ci, House.p3(hx0 + 2.5, 14.8, 5.6), House.p3(hx0 + hw - 2.5, 14.8, 5.6), House.p3(hx0 + hw - 2.5, 22.5, 5.6), House.p3(hx0 + 2.5, 22.5, 5.6), Color("5e1a12"), false)
	# Layered incandescent spirit coals & golden flame tongues across the hearth pit.
	for i in 11:
		var tx := hx0 + 6.0 + float(i) * ((hw - 12.0) / 10.0)
		var ty := 17.0 + float(i % 3) * 1.9
		var at := House.p3(tx, ty, 6.2)
		ci.draw_circle(at, 4.4, Color(EMBER_MID, 0.25))
		ci.draw_circle(at, 2.8, EMBER_MID if i % 2 == 0 else EMBER_DEEP)
		ci.draw_circle(at + Vector2(0, -0.6), 1.5, EMBER_HOT)
		if i % 2 == 1:
			var flame := PackedVector2Array([at + Vector2(-1.8, -0.5), at + Vector2(0.0, -5.2), at + Vector2(1.8, -0.5)])
			ci.draw_colored_polygon(flame, Color("ffb84a", 0.85))
	# Copper grille bars across the front of the hearth.
	for i in 5:
		var gx := hx0 + 8.0 + float(i) * ((hw - 16.0) / 4.0)
		ci.draw_line(House.p3(gx, 24.5, 1.2), House.p3(gx, 24.5, 4.8), GOLD_TRIM, 1.0)
	# Twin carved Fire-Jade Cultivation Platforms (炽玉台).
	for bx: float in [w * 0.28, w * 0.72]:
		var by := d * 0.62
		House.quad(ci, House.p3(bx - 12.0, by + 9.0), House.p3(bx + 13.0, by + 9.0), House.p3(bx + 13.0, by + 11.5), House.p3(bx - 10.0, by + 11.5), Color(0.08, 0.02, 0.02, 0.38), false)
		House.box(ci, bx - 11.5, by - 8.5, 0.0, 23.0, 17.0, 4.8, Color("663326"))
		House.box(ci, bx - 10.2, by - 7.4, 4.8, 20.4, 14.8, 1.8, Color("8c4330"))
		# Gold-bronze corner trims on platform top.
		ci.draw_polyline(PackedVector2Array([
			House.p3(bx - 9.5, by - 6.8, 6.7), House.p3(bx + 9.5, by - 6.8, 6.7),
			House.p3(bx + 9.5, by + 6.8, 6.7), House.p3(bx - 9.5, by + 6.8, 6.7), House.p3(bx - 9.5, by - 6.8, 6.7),
		]), GOLD_TRIM, 0.9)
		# Glowing cinnabar-jade meditation cushion.
		var mat_pt := House.p3(bx, by + 0.2, 7.1)
		Art.oval(ci, mat_pt + Vector2(0, 0.8), Vector2(7.0, 3.9), Color("36140e"))
		Art.oval(ci, mat_pt, Vector2(6.2, 3.4), Color("d9552d"))
		Art.oval(ci, mat_pt + Vector2(0, -0.4), Vector2(2.8, 1.5), Color("ffbf59"))
	# Twin small bronze vent braziers near the south corners.
	for vx: float in [13.0, w - 13.0]:
		var vy := d - 12.0
		House.box(ci, vx - 3.0, vy - 3.0, 0.0, 6.0, 6.0, 4.5, Color("5c4832"))
		var coal := House.p3(vx, vy, 5.2)
		ci.draw_circle(coal, 3.6, Color(EMBER_MID, 0.28))
		ci.draw_circle(coal, 1.8, EMBER_HOT)
