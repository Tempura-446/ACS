class_name GradeView
## Visual elevation for Spirit Grade 灵阶 (grade 2) and Immortal Grade 仙阶 (grade 3) buildings (0.21.0).
## Grade 2: carved malachite-jade foundation trim & twin jade-silk spirit banners in stone sockets.
## Grade 3: gilded cornice trim framing the doorway, south-east corner boss, twin imperial
## cinnabar-gold banners with floating spirit lanterns, and gilded interior floor border.
## Pictures named `<type>-g2` and `<type>-g3` take its place when present.

const CLOTH := ["", "", "37947e", "ad2b22"]
const TRIM := ["", "", "8ee0c4", "f0c85e"]
const GOLD := Color("e8c057")

static func outside(ci: CanvasItem, grade: int, w: float, d: float) -> void:
	if grade < 2: return
	var idx := clampi(grade, 2, 3)
	var trim_col := Color(TRIM[idx])
	# Foundation cornice trim along south & east plinth edges, interrupted around the central entrance
	# so front steps, braziers, and Great Hall cauldrons are never sliced across.
	var cx := w * 0.5
	var gap := minf(w * 0.36, 40.0)
	var south_l := PackedVector2Array([House.p3(2.0, d, 4.4), House.p3(maxf(2.0, cx - gap), d, 4.4)])
	var south_r_east := PackedVector2Array([House.p3(minf(w, cx + gap), d, 4.4), House.p3(w, d, 4.4), House.p3(w, 2.0, 4.4)])
	if idx == 2:
		for seg: PackedVector2Array in [south_l, south_r_east]:
			ci.draw_polyline(seg, House.O, 3.0)
			ci.draw_polyline(seg, trim_col, 1.5)
	else:
		for seg: PackedVector2Array in [south_l, south_r_east]:
			ci.draw_polyline(seg, House.O, 4.2)
			ci.draw_polyline(seg, GOLD, 2.2)
		# Gilded corner fretwork boss on the exposed south-east corner
		var se := House.p3(w, d, 4.8)
		ci.draw_circle(se, 3.2, House.O)
		ci.draw_circle(se, 2.0, Color("fff0b2"))

	# Twin ceremonial grade banners anchored cleanly at the front-west and front-east corners
	for at: Vector2 in [Vector2(2.0, d - 1.0), Vector2(w - 1.0, 2.0)]:
		_pennant(ci, at, idx)

static func inside(ci: CanvasItem, grade: int, w: float, d: float) -> void:
	if grade < 2: return
	var idx := clampi(grade, 2, 3)
	var col := Color(CLOTH[idx])
	var trim := Color(TRIM[idx])
	# Clean outer floor inlay strictly along the 1.8-unit perimeter so interior furniture & open-air pillars stay unobstructed
	var edge := PackedVector2Array([House.p3(1.8, 1.8), House.p3(w - 1.8, 1.8), House.p3(w - 1.8, d - 1.8), House.p3(1.8, d - 1.8), House.p3(1.8, 1.8)])
	ci.draw_polyline(edge, col, 3.0)
	ci.draw_polyline(edge, GOLD if idx >= 3 else Color(trim, 0.8), 1.2)

static func _pennant(ci: CanvasItem, at: Vector2, grade: int) -> void:
	var idx := clampi(grade, 2, 3)
	var cloth_col := Color(CLOTH[idx])
	var trim_col := Color(TRIM[idx])
	var foot := House.p3(at.x, at.y, 0.0)
	var tall := 56.0 if idx >= 3 else 50.0
	var top := foot - Vector2(0, tall)

	# Carved stone / gilded banner socket plinth at pole foot
	House.box(ci, at.x - 2.6, at.y - 2.6, 0, 5.2, 5.2, 4.5, Color("8d877a") if idx == 2 else Color("b59044"))
	# Lacquered pole + gilded collar
	ci.draw_line(foot - Vector2(0, 3), top, Color("241510"), 3.6)
	ci.draw_line(foot - Vector2(0.5, 3), top - Vector2(0.5, 0), GOLD if idx >= 3 else Color("9e6b3b"), 1.6)
	# Crossbar holding the silk swallowtail banner
	ci.draw_line(top + Vector2(-1, 3.5), top + Vector2(14.5, 5.5), Color("241510"), 2.4)
	ci.draw_line(top + Vector2(-1, 3.5), top + Vector2(14.5, 5.5), GOLD, 1.1)

	# Swallowtail silk banner with brocade hem
	var blen := 31.0 if idx >= 3 else 26.0
	var cloth := PackedVector2Array([
		top + Vector2(1, 4), top + Vector2(13.5, 5.8),
		top + Vector2(12.5, blen), top + Vector2(7.2, blen - 5.2), top + Vector2(1, blen - 1.0),
	])
	ci.draw_colored_polygon(cloth, cloth_col)
	ci.draw_polyline(cloth + PackedVector2Array([cloth[0]]), Color("241510"), 1.2)
	ci.draw_line(top + Vector2(2.6, 6.2), top + Vector2(2.6, blen - 3.5), Color(trim_col, 0.78), 1.0)
	ci.draw_line(top + Vector2(11.4, 7.6), top + Vector2(11.4, blen - 3.0), Color(trim_col, 0.78), 1.0)

	# Radiant grade rank stars along banner center
	for i in idx - 1:
		var sp := top + Vector2(7.2, 10.5 + float(i) * 7.5)
		ci.draw_circle(sp, 2.8, Color("241510", 0.55))
		ci.draw_circle(sp, 2.0, Color("ffe89c"))

	# Lotus finial crown atop the pole
	ci.draw_circle(top, 3.6 if idx >= 3 else 2.8, Color("241510"))
	ci.draw_circle(top, 2.4 if idx >= 3 else 1.9, GOLD if idx >= 3 else trim_col)
	if idx >= 3:
		# Floating immortal spirit lantern glowing beside the banner standard
		var lp := top + Vector2(-5.5, 11.0)
		ci.draw_line(top + Vector2(-1, 3.5), lp + Vector2(0, -4.5), GOLD, 1.0)
		ci.draw_circle(lp, 6.2, Color("ffd46e", 0.24))
		Art.oval(ci, lp, Vector2(3.4, 4.2), Color("241510"))
		Art.oval(ci, lp, Vector2(2.5, 3.3), Color("e65a2e"))
		Art.oval(ci, lp + Vector2(-0.4, -0.4), Vector2(1.3, 2.0), Color("fff3ba"))
