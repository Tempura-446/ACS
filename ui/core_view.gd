class_name CoreView
extends Control
## A Golden Core (金丹) forming inside a celestial Bagua altar and nine-grade arch.
## Medallions light up to the current grade (`low`), and shimmer with tribulation light
## up to the grade reachable by embracing heavenly lightning (`high`).

const HAN := "一二三四五六七八九"
const TINTS: Array[Color] = [
	Color("fff3b8"), Color("e3b6ff"), Color("ffd257"),
	Color("f2b84a"), Color("d8a54a"), Color("bf9350"),
	Color("a08058"), Color("86705c"), Color("6e6056"),
]

var low := 9
var high := 9
var el := "earth"

static func make(low_: int, high_: int, el_: String) -> CoreView:
	var v := CoreView.new()
	v.low = low_
	v.high = high_
	v.el = el_
	v.custom_minimum_size = Vector2(300, 184)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.clip_contents = true
	return v

static func tint(n: int) -> Color:
	return TINTS[clampi(n - 1, 0, 8)]

func _process(_dt: float) -> void:
	if is_visible_in_tree():
		queue_redraw()

func _draw() -> void:
	if size.x < 24.0 or size.y < 24.0:
		return
	var t := Time.get_ticks_msec() / 1000.0
	var cx := size.x * 0.5
	var c := Vector2(cx, 100.0)
	var orb_c := c + Vector2(0.0, 11.0)
	var col := tint(low)
	var el_col: Color = Look.EL.get(el, Look.GOLD)
	var quality := float(9 - clampi(low, 1, 9)) / 8.0

	# 1. Recessed celestial lacquer-indigo altar frame with antique gold corner filigree.
	var outer := Rect2(Vector2.ZERO, size)
	draw_rect(outer, Look.INK)
	draw_rect(outer.grow(-2.0), Color("16121b").lerp(Color("241816"), 0.45))
	draw_rect(outer.grow(-2.0), Color(Look.LINE, 0.72), false, 1.4)
	draw_rect(outer.grow(-6.0), Color(Look.GOLD, 0.24), false, 1.0)
	var corners := [
		[Vector2(6.0, 6.0), Vector2(1.0, 1.0)],
		[Vector2(size.x - 6.0, 6.0), Vector2(-1.0, 1.0)],
		[Vector2(6.0, size.y - 6.0), Vector2(1.0, -1.0)],
		[Vector2(size.x - 6.0, size.y - 6.0), Vector2(-1.0, -1.0)],
	]
	for corner: Array in corners:
		var p: Vector2 = corner[0]
		var s: Vector2 = corner[1]
		draw_polyline(PackedVector2Array([
			p + Vector2(s.x * 11.0, 0.0), p, p + Vector2(0.0, s.y * 11.0),
		]), Color(Look.GOLD, 0.78), 1.4)

	# 2. Soft celestial radiance behind the altar and rotating Bagua astrolabe rings.
	for i in 7:
		var rad := 78.0 - float(i) * 8.5
		var alpha := (0.025 + 0.014 * quality) * (1.0 + 0.08 * sin(t * 1.6 + float(i)))
		draw_circle(orb_c, rad, Color(col, alpha), true, -1, true)
	draw_arc(orb_c, 48.0, 0.0, TAU, 48, Color(Look.GOLD, 0.16), 1.0, true)
	draw_arc(orb_c, 41.0, 0.0, TAU, 48, Color(el_col, 0.22), 1.0, true)
	# Eight rotating Bagua trigram directional compass marks.
	for k in 8:
		var ang := float(k) * TAU / 8.0 + t * 0.16
		var dir := Vector2.from_angle(ang)
		var perp := Vector2(-dir.y, dir.x)
		var r_in := 42.0
		var r_out := 47.5
		draw_line(orb_c + dir * r_in, orb_c + dir * r_out, Color(Look.GOLD, 0.30), 1.2, true)
		draw_line(orb_c + dir * 44.8 - perp * 3.0, orb_c + dir * 44.8 + perp * 3.0, Color(Look.GOLD, 0.26), 1.1, true)
	# Gently orbiting elemental spirit motes.
	for m in 10:
		var ang := float(m) * TAU / 10.0 + t * (0.45 + float(m % 3) * 0.14)
		var r := 35.0 + float(m % 3) * 7.5 + sin(t * 2.0 + float(m)) * 2.0
		var mp := orb_c + Vector2.from_angle(ang) * r
		draw_circle(mp, 1.8 if m % 2 == 0 else 1.2, Color(el_col.lightened(0.35), 0.58), true, -1, true)

	# 3. Nine-Grade Celestial Arch (九品 -> 一品) linking the grade medallions.
	var arch_r := minf(72.0, (size.x - 40.0) * 0.45)
	var a_start := -PI * 0.5 - 4.0 * 0.38
	var a_end := -PI * 0.5 + 4.0 * 0.38
	draw_arc(c, arch_r, a_start, a_end, 44, Color(Look.LINE, 0.28), 2.0, true)
	# Illuminated segment for already-reached grades (9 down to low).
	var low_i := clampi(9 - low, 0, 8)
	var high_i := clampi(9 - high, 0, 8)
	if low_i > 0:
		var a_low := -PI * 0.5 + float(low_i - 4) * 0.38
		draw_arc(c, arch_r, a_start, a_low, 28, Color(col, 0.65), 2.4, true)
	# Shimmering celestial-lightning segment between current grade and lightning-embraced potential grade.
	if high_i > low_i:
		var a_low := -PI * 0.5 + float(low_i - 4) * 0.38
		var a_high := -PI * 0.5 + float(high_i - 4) * 0.38
		var pulse := 0.55 + 0.30 * sin(t * 4.5)
		draw_arc(c, arch_r, a_low, a_high, 24, Color("d4b8ff", pulse), 2.2, true)

	# Nine carved grade medallions along the arch.
	var font := get_theme_default_font()
	for i in 9:
		var a := -PI * 0.5 + float(i - 4) * 0.38
		var n := 9 - i
		var p := c + Vector2.from_angle(a) * arch_r
		var lit := n >= low
		var may := n >= high
		var is_now := n == low
		var is_pot := n == high and high < low
		var nt := tint(n)
		if is_now:
			draw_circle(p, 17.5, Color(nt, 0.24 + 0.08 * sin(t * 3.0)), true, -1, true)
		elif is_pot:
			draw_circle(p, 16.0, Color("c8a4ff", 0.16 + 0.08 * sin(t * 4.0)), true, -1, true)
		draw_circle(p, 13.5, Look.INK, true, -1, true)
		draw_circle(p, 11.5, nt.darkened(0.68) if lit else Color("1d171c"), true, -1, true)
		var ring_col := nt if lit else (Color(nt, 0.65) if may else Color(nt, 0.22))
		draw_arc(p, 12.2, 0.0, TAU, 28, ring_col, 2.5 if is_now else (2.0 if lit else 1.3), true)
		if is_now:
			draw_arc(p, 15.0, 0.0, TAU, 28, Color(nt, 0.55), 1.1, true)
		var ch := HAN[n - 1]
		var gw := font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		var text_col := nt.lightened(0.2) if lit else (Color(Look.MUTED, 0.85) if may else Color(Look.MUTED, 0.35))
		draw_string_outline(font, p + Vector2(-gw * 0.5, 5.0), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 3, Look.INK)
		draw_string(font, p + Vector2(-gw * 0.5, 5.0), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, text_col)

	# 4. Central Golden Core Orb (or custom art/pictures/cores/<grade>.png if provided).
	var made := Pictures.find("cores/%d" % low, Vector2i(96, 96))
	if made:
		draw_texture(made, orb_c - Vector2(48.0, 48.0))
		return
	# Swirling Five-Element qi ribbons embracing the forming core.
	for i in 5:
		var spd := 0.72 + float(i) * 0.14
		var a0 := t * spd + float(i) * 1.25
		var span := 1.9 + 0.45 * sin(t * 1.4 + float(i))
		draw_arc(orb_c, 31.5 + float(i) * 2.1, a0, a0 + span, 26, Color(el_col, 0.56 - float(i) * 0.09), 2.1, true)
	# Core outer ink outline & luminous golden rim.
	draw_circle(orb_c, 28.0, Look.INK, true, -1, true)
	draw_arc(orb_c, 27.4, 0.0, TAU, 36, Color(col, 0.75), 1.6, true)
	# Painterly multi-layer mineral sphere shading (upper-left warm highlight -> deep lower-right shade).
	for i in 10:
		var frac := float(i) / 9.0
		var offset := Vector2(-1.1, -1.3) * float(i) * 0.9
		var r := 25.5 - float(i) * 2.3
		var shade := col.darkened(0.46).lerp(col.lightened(0.42), frac)
		draw_circle(orb_c + offset, r, shade, true, -1, true)
	# Subtle lower-right elemental bounce reflection on the core underside.
	draw_arc(orb_c, 21.5, 0.25, 1.35, 16, Color(el_col.lightened(0.35), 0.42), 2.2, true)
	# Specular celestial highlight & inner star glint for top-tier cores (grades 1-3).
	draw_circle(orb_c + Vector2(-9.0, -10.0), 4.6, Color(1.0, 1.0, 0.96, 0.72), true, -1, true)
	draw_circle(orb_c + Vector2(-5.5, -13.5), 2.0, Color(1.0, 1.0, 1.0, 0.65), true, -1, true)
	if low <= 3:
		var sp := orb_c + Vector2(-9.0, -10.0)
		var arm := 7.0 + 2.0 * sin(t * 3.5)
		draw_line(sp - Vector2(arm, 0.0), sp + Vector2(arm, 0.0), Color(1.0, 0.98, 0.85, 0.78), 1.3, true)
		draw_line(sp - Vector2(0.0, arm), sp + Vector2(0.0, arm), Color(1.0, 0.98, 0.85, 0.78), 1.3, true)
	# Hairline dark spiritual fissures on cracked low-grade cores (grades 8-9).
	if low >= 8:
		for x: float in [-6.5, 6.5]:
			draw_polyline(PackedVector2Array([
				orb_c + Vector2(x, -19.0),
				orb_c + Vector2(x + 4.5, -6.0),
				orb_c + Vector2(x - 3.0, 4.5),
				orb_c + Vector2(x + 3.5, 18.0),
			]), Color(Look.INK, 0.82), 1.8, true)
