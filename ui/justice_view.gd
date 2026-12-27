class_name JusticeView
## The discipline hall 执法堂 from above (0.21.2):
## Stepped granite dais, three-panel screen with gilded scales emblem, magistrate's desk with
## gavel block & judgment tallies, twin discipline stave racks, braziers, and kneeling mats.

static func inside(ci: CanvasItem, w: float, d: float) -> void:
	var wood := Color("432b20")
	var wood_hi := Color("633f2d")
	var stone := Color("76756f")
	var slate := Color("3b4454")
	var crimson := Color("9c2920")
	var gold := Color("dfb55a")
	var cx := w * 0.5

	# 1. Solemn slate-and-gold processional runner down the center aisle
	House.quad(ci, House.p3(cx - 8, 32), House.p3(cx + 8, 32), House.p3(cx + 8, d - 5), House.p3(cx - 8, d - 5), slate)
	ci.draw_line(House.p3(cx - 6.5, 33), House.p3(cx - 6.5, d - 6), Color(gold, 0.7), 1.0)
	ci.draw_line(House.p3(cx + 6.5, 33), House.p3(cx + 6.5, d - 6), Color(gold, 0.7), 1.0)

	# Two woven kneeling mats (蒲团) with crimson trim before the dais
	for mx: float in [cx - 26.0, cx + 12.0]:
		House.quad(ci, House.p3(mx, d - 22), House.p3(mx + 14, d - 22), House.p3(mx + 14, d - 9), House.p3(mx, d - 9), crimson)
		House.quad(ci, House.p3(mx + 1.8, d - 20.4), House.p3(mx + 12.2, d - 20.4), House.p3(mx + 12.2, d - 10.6), House.p3(mx + 1.8, d - 10.6), Color("cfa95b"), false)

	# 2. Two-tier carved granite & slate magistrate dais + central entry step
	House.box(ci, cx - 34, 4, 0, 68, 28, 3.5, stone.darkened(0.14))
	House.box(ci, cx - 29, 5, 3.5, 58, 24, 4.0, stone.lightened(0.05))
	House.box(ci, cx - 10, 31, 0, 20, 4, 2.2, stone.lightened(0.08))
	# Crimson brocade dais carpet runner
	House.quad(ci, House.p3(cx - 24, 9, 7.6), House.p3(cx + 24, 9, 7.6), House.p3(cx + 24, 27, 7.6), House.p3(cx - 24, 27, 7.6), crimson.darkened(0.18), false)

	# 3. Three-panel rosewood magistrate screen (屏风) in strict isometric painter's order (left -> center -> right)
	House.box(ci, cx - 25, 7, 7.5, 11, 2.6, 24, wood)
	# Tall center panel rising cleanly above the arbiter's throne so the gilded balance scales read clearly
	House.box(ci, cx - 13, 6, 7.5, 26, 3.2, 31, wood_hi)
	House.quad(ci, House.p3(cx - 10.5, 9.3, 12.0), House.p3(cx + 10.5, 9.3, 12.0), House.p3(cx + 10.5, 9.3, 36.5), House.p3(cx - 10.5, 9.3, 36.5), Color("252c38"))
	ci.draw_polyline(PackedVector2Array([
		House.p3(cx - 10.5, 9.3, 12.0), House.p3(cx + 10.5, 9.3, 12.0),
		House.p3(cx + 10.5, 9.3, 36.5), House.p3(cx - 10.5, 9.3, 36.5), House.p3(cx - 10.5, 9.3, 12.0),
	]), gold, 1.1)
	# Abstract gilded balance-scales crest positioned high above the throne backrest (no words)
	ci.draw_line(House.p3(cx, 9.4, 23.5), House.p3(cx, 9.4, 34.5), gold, 1.6)
	ci.draw_line(House.p3(cx - 7.0, 9.4, 31.8), House.p3(cx + 7.0, 9.4, 31.8), gold, 1.5)
	ci.draw_circle(House.p3(cx, 9.4, 34.8), 1.8, Color("fff0b5"))
	for sx: float in [-6.5, 6.5]:
		ci.draw_line(House.p3(cx + sx, 9.4, 31.8), House.p3(cx + sx, 9.4, 27.2), Color(gold, 0.85), 0.9)
		ci.draw_line(House.p3(cx + sx - 2.4, 9.4, 27.2), House.p3(cx + sx + 2.4, 9.4, 27.2), gold, 1.6)
	# Right wing panel (drawn after center panel for proper +x isometric depth)
	House.box(ci, cx + 14, 7, 7.5, 11, 2.6, 24, wood)

	# 4. Carved arbiter throne (proportioned cleanly below the screen's gilded scales emblem)
	House.box(ci, cx - 7, 11, 7.5, 14, 6, 7.5, wood)
	House.box(ci, cx - 6, 11, 15.0, 12, 2.2, 8.5, wood_hi)
	House.quad(ci, House.p3(cx - 5.5, 12.5, 15.1), House.p3(cx + 5.5, 12.5, 15.1), House.p3(cx + 5.5, 16.5, 15.1), House.p3(cx - 5.5, 16.5, 15.1), crimson, false)

	# 5. Magistrate's hearing desk (公案) with crimson brocade cloth, scroll, gavel block & tally tube
	House.box(ci, cx - 21, 18.5, 7.5, 42, 9.5, 11.5, wood_hi)
	House.quad(ci, House.p3(cx - 17, 28.1, 8.5), House.p3(cx + 17, 28.1, 8.5), House.p3(cx + 17, 28.1, 18.5), House.p3(cx - 17, 28.1, 18.5), crimson)
	ci.draw_line(House.p3(cx - 16.5, 28.2, 9.5), House.p3(cx + 16.5, 28.2, 9.5), gold, 1.3)
	# Unrolled parchment ledger scroll (center-left)
	House.box(ci, cx - 10, 20.5, 19.0, 11, 5.5, 1.4, Color("f0e4c6"))
	# Carved hardwood gavel block (惊堂木, center-right)
	House.box(ci, cx + 3.5, 22.0, 19.0, 5.0, 2.6, 2.2, Color("2e1b14"))
	# Crimson judgment tally tube (签筒) with upright bamboo tallies
	House.box(ci, cx + 11.5, 20.0, 19.0, 4.4, 4.4, 6.2, crimson.lightened(0.08))
	for t: float in [-1.0, 0.0, 1.1]:
		House.rod(ci, Vector3(cx + 13.7 + t, 22.2, 24.5), Vector3(cx + 13.7 + t * 1.4, 22.2, 29.0), Color("e8d294"), 1.1)
	# Warm bronze desk candle (left corner)
	House.box(ci, cx - 17.5, 21.5, 19.0, 2.6, 2.6, 3.8, Color("b88b43"))
	var flame := House.p3(cx - 16.2, 22.8, 24.2)
	ci.draw_circle(flame, 3.6, Color("ffbe4f", 0.32))
	ci.draw_circle(flame, 1.6, Color("fff2a8"))

	# 6. Twin glowing bronze floor braziers positioned cleanly in front of the dais corners (y = 32.5)
	for bx: float in [cx - 32.5, cx + 27.0]:
		House.box(ci, bx, 32.5, 0, 5.5, 5.5, 6.5, Color("665038"))
		var glow := House.p3(bx + 2.75, 35.25, 8.2)
		ci.draw_circle(glow, 5.5, Color("ff8c38", 0.30))
		ci.draw_circle(glow, 2.6, Color("ffd972"))

	# 7. Twin ceremonial discipline stave & halberd racks (水火棍仪仗架) along side walls
	for rx: float in [6.0, w - 12.0]:
		House.box(ci, rx, 39, 0, 6, 30, 4.5, wood)
		House.box(ci, rx + 0.6, 39, 16, 4.8, 30, 2.0, wood_hi)
		for i in 5:
			var sy := 42.0 + i * 6.0
			var is_red := i % 2 == 0
			var col := crimson.lightened(0.1) if is_red else Color("2c2f38")
			House.rod(ci, Vector3(rx + 3.0, sy, 4.5), Vector3(rx + 3.0, sy, 35.0), col, 2.2)
			var tip := House.p3(rx + 3.0, sy, 36.8)
			ci.draw_circle(tip, 1.7, gold if is_red else Color("dce6f0"))
