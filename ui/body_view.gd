class_name BodyView
extends Control
## The body and its six parts, each with as many rings lit as it has ranks. A picture in art/pictures/body/figure takes
## the place of the drawn one.

signal picked(p: String)
const AT := {"skin": Vector2(-34, -44), "sinew": Vector2(36, -14), "bone": Vector2(-20, 66), "blood": Vector2(6, -30), "organs": Vector2(0, 8), "marrow": Vector2(18, 70)}
const TAG := {"skin": Vector2(-128, -84), "sinew": Vector2(128, -36), "bone": Vector2(-128, 78), "blood": Vector2(128, -100), "organs": Vector2(-128, 0), "marrow": Vector2(128, 62)}
const SKIN_PAL := [Color("b28664"), Color("c49052"), Color("949fa8"), Color("86c2a2"), Color("e8bd54"), Color("f8e8a8")]
var d: Dictionary
var on := ""

static func make(d_: Dictionary, on_: String) -> BodyView:
	var v := BodyView.new()
	v.d = d_
	v.on = on_
	v.custom_minimum_size = Vector2(300, 270)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return v

func _tag(p: String) -> Vector2:
	var sx := minf(1.0, maxf(0.75, (size.x * 0.5 - 46.0) / 128.0))
	return Vector2(TAG[p].x * sx, TAG[p].y)

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	for p: String in TAG:
		if (size / 2 + _tag(p)).distance_to(e.position) > 46 and (size / 2 + AT[p]).distance_to(e.position) > 16: continue
		picked.emit(p)
		accept_event()
		return

func _draw() -> void:
	var c := size / 2
	var place := clampi(Flesh.place(d), 0, SKIN_PAL.size() - 1)
	var skin: Color = SKIN_PAL[place]
	var bg_rect := Rect2(Vector2.ZERO, size)

	# 1. Ming Daoist inner-alchemy scroll backdrop (内景炼体图)
	draw_rect(bg_rect, Color("1f1512"))
	for i in 6:
		var t := float(i) / 5.0
		Art.oval(self, c, Vector2(size.x * (0.48 - t * 0.06), size.y * (0.50 - t * 0.06)), Color(skin.lerp(Color("4a2e22"), 0.55), 0.055 + 0.01 * place))
	# Subtle gilded scroll border & corner brackets
	var frame := bg_rect.grow(-4.0)
	draw_rect(frame, Color(Look.GOLD, 0.32), false, 1.2)
	draw_rect(frame.grow(-3.0), Color(Look.GOLD, 0.14), false, 0.8)
	# Concentric meridian compass rings behind the cultivator
	var aura_col := skin.lightened(0.2)
	draw_arc(c + Vector2(0, -6), 92.0, 0.0, TAU, 48, Color(aura_col, 0.16 + 0.03 * place), 1.4, true)
	draw_arc(c + Vector2(0, -6), 72.0, 0.0, TAU, 40, Color(Look.GOLD, 0.14 + 0.025 * place), 1.0, true)
	for k in 8:
		var ang := float(k) * TAU / 8.0 + PI / 8.0
		var p0 := c + Vector2(0, -6) + Vector2.from_angle(ang) * 72.0
		var p1 := c + Vector2(0, -6) + Vector2.from_angle(ang) * 92.0
		draw_line(p0, p1, Color(Look.GOLD, 0.14), 1.0, true)
	# Ascending spiritual motes at higher body tempering stages (Iron Bone+)
	if place >= 2:
		for k in place * 3:
			var ang := float(k) * 2.399
			var rad := 52.0 + float((k * 19) % 42)
			var mp := c + Vector2(cos(ang) * rad * 0.95, sin(ang) * rad * 1.15 - 8.0)
			draw_circle(mp, 1.5 + float(k % 2) * 0.6, Color(aura_col, 0.48))

	# 2. Cultivator silhouette (painted picture if provided, otherwise refined anatomical Daoist figure)
	var made := Pictures.find("body/figure", Vector2i(140, 240))
	if made:
		draw_texture(made, c - Vector2(70, 120), skin.lightened(0.3))
	else:
		_figure(c, skin, place)

	# 3. Luminous internal meridian channels linking the Dantian to the 6 tempering acupoints
	var dantian := c + Vector2(0, 16)
	var total_ranks := 0
	for p: String in Flesh.PARTS:
		total_ranks += int(d.flesh.ranks[p])
	var ch_alpha := 0.22 + clampf(float(total_ranks) / 30.0, 0.0, 0.55)
	draw_line(c + Vector2(0, -72), dantian, Color(Look.GOLD, ch_alpha), 1.6, true)
	for p: String in Flesh.PARTS:
		var n: int = int(d.flesh.ranks[p])
		var col: Color = Look.EL.get(Flesh.PARTS[p][1], Look.GOLD)
		var pt: Vector2 = c + AT[p]
		var mid := dantian.lerp(pt, 0.5) + Vector2((pt.x - dantian.x) * 0.14, -4.0)
		draw_polyline(PackedVector2Array([dantian, mid, pt]), Color(col, 0.20 + (0.42 if n > 0 else 0.0)), 1.6 if n > 0 else 1.0, true)
	# Central Dantian glow bead
	draw_circle(dantian, 7.5, Color(Look.GOLD, 0.20 + 0.04 * place))
	draw_circle(dantian, 3.6, Color("ffe9a6", 0.72 + 0.04 * place))

	# 4. Callout leader lines, acupoint nodes, labels & rank pearls
	var font := get_theme_default_font()
	for p: String in Flesh.PARTS:
		var at: Vector2 = c + AT[p]
		var tag_off: Vector2 = _tag(p)
		var tag: Vector2 = c + tag_off
		var n: int = int(d.flesh.ranks[p])
		var col: Color = Look.EL.get(Flesh.PARTS[p][1], Look.GOLD)
		var sel := p == on
		var dir_x := signf(tag_off.x)
		var elbow := Vector2(tag.x - dir_x * 46.0, tag.y)
		var lead_end := Vector2(tag.x - dir_x * 36.0, tag.y)
		draw_polyline(PackedVector2Array([at, elbow, lead_end]), Color(Look.INK, 0.65), 3.0 if sel else 2.2, true)
		draw_polyline(PackedVector2Array([at, elbow, lead_end]), Color(Look.GOLD if sel else col, 0.92 if sel else 0.72), 1.7 if sel else 1.3, true)
		# Acupoint node with subtle glowing halo
		if n > 0 or sel:
			draw_circle(at, 9.0 if sel else 7.2, Color(col, 0.28 if sel else 0.18), true, -1, true)
		draw_circle(at, 5.8, Look.INK, true, -1, true)
		draw_circle(at, 4.3, col if n > 0 else Color(col, 0.35), true, -1, true)
		if n > 0:
			draw_circle(at + Vector2(-1.2, -1.2), 1.4, Color(1.0, 0.97, 0.88, 0.85), true, -1, true)
		# Subtle plaque behind the selected part tag
		var text := Zh.of(Flesh.PARTS[p][0])
		var tw := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		if sel:
			var pw := maxf(tw, 68.0) + 12.0
			var px := clampf(tag.x - pw * 0.5, frame.position.x + 4.0, frame.end.x - 4.0 - pw)
			var pr := Rect2(px, tag.y - 16.0, pw, 38.0)
			draw_rect(pr, Color("342119", 0.86))
			draw_rect(pr, Color(Look.GOLD, 0.78), false, 1.3)
		draw_string_outline(font, tag + Vector2(-tw / 2.0, 0.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 5, Look.INK)
		draw_string(font, tag + Vector2(-tw / 2.0, 0.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Look.GOLD if sel else Look.TEXT)
		for i in Flesh.TOP:
			var o := tag + Vector2((i - 2) * 13.0, 14.0)
			draw_circle(o, 5.0, Look.INK, true, -1, true)
			draw_circle(o, 3.8, col if i < n else Color(Look.LINE, 0.28), true, -1, true)
			if i < n:
				draw_circle(o + Vector2(-1.0, -1.0), 1.2, Color(1.0, 0.96, 0.86, 0.82), true, -1, true)

func _figure(c: Vector2, col: Color, place: int) -> void:
	var o := Look.INK
	var shade := col.darkened(0.22)
	var hi := col.lightened(0.18)
	var cloth := Color("6e2822")
	var cloth_sh := Color("461714")
	var hair := Color("20181d")

	# Soft ground shadow beneath feet
	Art.oval(self, c + Vector2(0, 118), Vector2(40, 8), Color(0, 0, 0, 0.34))

	# Trailing waist sash ribbons behind legs
	for s: float in [-1.0, 1.0]:
		Painter.brush(self, [c + Vector2(s * 18, 28), c + Vector2(s * 34, 58), c + Vector2(s * 38, 92)], Color("b84434", 0.82), 5.0)
		Painter.brush(self, [c + Vector2(s * 18, 28), c + Vector2(s * 33, 58), c + Vector2(s * 37, 90)], Color("e2b458", 0.55), 1.6)

	# Sculpted legs & martial boots
	for s: int in [-1, 1]:
		var sf := float(s)
		Painter.shape(self, [c + Vector2(sf * 4, 30), c + Vector2(sf * 24, 30), c + Vector2(sf * 25, 68), c + Vector2(sf * 20, 108), c + Vector2(sf * 10, 108), c + Vector2(sf * 8, 70)], col.darkened(0.06), o, 1.8)
		# Inner thigh & shin shadow
		Painter.brush(self, [c + Vector2(sf * 8, 36), c + Vector2(sf * 11, 70), c + Vector2(sf * 13, 104)], shade, 3.2)
		# Martial wrapped boots
		Painter.shape(self, [c + Vector2(sf * 9, 98), c + Vector2(sf * 21, 98), c + Vector2(sf * 28, 116), c + Vector2(sf * 8, 117)], Color("2e2222"), o, 1.6)
		draw_line(c + Vector2(sf * 9, 102), c + Vector2(sf * 21, 102), Color("d6ad58"), 1.6, true)

	# Sculpted arms & serene open palms
	for s: int in [-1, 1]:
		var sf := float(s)
		Painter.shape(self, [c + Vector2(sf * 25, -56), c + Vector2(sf * 40, -47), c + Vector2(sf * 49, -14), c + Vector2(sf * 46, 20), c + Vector2(sf * 38, 21), c + Vector2(sf * 36, -10), c + Vector2(sf * 27, -30)], col.darkened(0.04), o, 1.8)
		Painter.brush(self, [c + Vector2(sf * 36, -42), c + Vector2(sf * 44, -14), c + Vector2(sf * 42, 16)], hi, 2.4)
		# Martial bracer bands at wrists
		Art.poly(self, [c + Vector2(sf * 37, 10), c + Vector2(sf * 47, 10), c + Vector2(sf * 46, 20), c + Vector2(sf * 38, 20)], cloth, o, 1.2)
		draw_line(c + Vector2(sf * 38, 11.5), c + Vector2(sf * 46, 11.5), Look.GOLD, 1.2, true)
		Art.oval(self, c + Vector2(sf * 42, 26), Vector2(6.5, 7.5), o)
		Art.oval(self, c + Vector2(sf * 42, 26), Vector2(5.2, 6.2), col)

	# Neck & sculpted broad-shouldered cultivator torso
	Painter.shape(self, [c + Vector2(-9, -74), c + Vector2(9, -74), c + Vector2(12, -62), c + Vector2(-12, -62)], col.darkened(0.08), o, 1.6)
	Painter.shape(self, [c + Vector2(-12, -66), c + Vector2(12, -66), c + Vector2(31, -55), c + Vector2(28, -22), c + Vector2(21, 8), c + Vector2(25, 32), c + Vector2(-25, 32), c + Vector2(-21, 8), c + Vector2(-28, -22), c + Vector2(-31, -55)], col, o, 1.9)
	# Subtle collarbone, pectoral & abdominal muscular contours
	draw_line(c + Vector2(-20, -57), c + Vector2(-4, -54), shade, 1.5, true)
	draw_line(c + Vector2(20, -57), c + Vector2(4, -54), shade, 1.5, true)
	for s: int in [-1, 1]:
		var sf := float(s)
		draw_arc(c + Vector2(sf * 12.5, -42), 11.5, 0.35 if s > 0 else 0.85, 2.25 if s > 0 else 2.75, 10, shade, 1.8, true)
		Painter.brush(self, [c + Vector2(sf * 16, -48), c + Vector2(sf * 12, -46), c + Vector2(sf * 7, -48)], hi, 2.2)
		for y in 2:
			draw_line(c + Vector2(sf * 3, -14 + y * 12), c + Vector2(sf * 12, -16 + y * 12), shade, 1.4, true)
	# Metallic / Golden Body sheen when tempered to Metal Bone+
	if place >= 2:
		Painter.brush(self, [c + Vector2(-22, -50), c + Vector2(-20, -24), c + Vector2(-15, 4)], Color(1.0, 0.96, 0.84, 0.24 + 0.05 * place), 4.0)

	# Crimson-gold martial waist wrap & brocade loincloth
	Art.poly(self, [c + Vector2(-26, 20), c + Vector2(26, 20), c + Vector2(31, 56), c + Vector2(9, 51), c + Vector2(0, 62), c + Vector2(-9, 51), c + Vector2(-31, 56)], cloth, o, 1.8)
	Art.poly(self, [c + Vector2(-8, 26), c + Vector2(8, 26), c + Vector2(6, 54), c + Vector2(0, 59), c + Vector2(-6, 54)], cloth_sh, Color(Look.GOLD, 0.72), 1.1)
	draw_rect(Rect2(c + Vector2(-26, 20), Vector2(52, 7)), Color("8f2d24"))
	draw_line(c + Vector2(-26, 21), c + Vector2(26, 21), Look.GOLD, 2.0, true)
	draw_line(c + Vector2(-26, 27), c + Vector2(26, 27), Look.GOLD, 1.6, true)
	# Gilded jade waist buckle
	Art.oval(self, c + Vector2(0, 24), Vector2(5.5, 4.5), o)
	Art.oval(self, c + Vector2(0, 24), Vector2(4.2, 3.2), Color("70c4a2"))

	# Serene meditative head, dark Daoist hair, and jade-gold hair crown
	Art.oval(self, c + Vector2(0, -90), Vector2(16.5, 20.5), o)
	Art.oval(self, c + Vector2(0, -89.5), Vector2(14.8, 18.8), col.lightened(0.06))
	Art.poly(self, [c + Vector2(-15.5, -88), c + Vector2(-16.5, -101), c + Vector2(-7, -112), c + Vector2(7, -112), c + Vector2(16.5, -101), c + Vector2(15.5, -88), c + Vector2(8.5, -100), c + Vector2(-8.5, -100)], hair, o, 1.2)
	Art.oval(self, c + Vector2(0, -116), Vector2(7.2, 6.0), hair)
	# Small bronze/gold Daoist hair crown & hairpin
	draw_line(c + Vector2(-12, -113), c + Vector2(12, -113), Look.GOLD, 2.0, true)
	Art.poly(self, [c + Vector2(-6, -111), c + Vector2(-5, -118), c + Vector2(0, -120), c + Vector2(5, -118), c + Vector2(6, -111)], Look.GOLD, o, 1.0)
	# Closed meditative eyes & calm brows
	for s: int in [-1, 1]:
		var sf := float(s)
		draw_arc(c + Vector2(sf * 6.5, -91.5), 3.6, 0.2, PI - 0.2, 8, o, 1.6, true)
		draw_line(c + Vector2(sf * 3.5, -95.5), c + Vector2(sf * 10.5, -94.8), hair, 1.5, true)
	draw_line(c + Vector2(-3.8, -79.5), c + Vector2(3.8, -79.5), col.darkened(0.45), 1.5, true)
