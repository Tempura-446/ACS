class_name FormSketch
extends Control
## A formation seen from above, drawn like a xianxia manual plate (阵谱图): aged scroll frame,
## school compass motif, brushed Qi links, jewel seat nodes, and a cinnabar array-eye mark. The front is up.

var form := ""
var many := 9
var ink := Look.GOLD

static func make(k: String, c: Color, n := 0, size_ := 84.0) -> FormSketch:
	var s := FormSketch.new()
	s.form = k
	s.ink = c
	s.many = n if n else (49 if k == "grand" else clampi(Forms.LIST[k].squad, Forms.LIST[k].need, 28 if k == "stars" else 9))
	s.custom_minimum_size = Vector2(size_, size_)
	s.size_flags_horizontal = Control.SIZE_SHRINK_END
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return s

func _draw() -> void:
	if many <= 0 or form == "" or size.x < 12.0 or size.y < 12.0 or ink.a <= 0.0: return
	var info: Dictionary = Forms.GREAT if form == "grand" else Forms.LIST.get(form, {})
	var school: String = info.get("school", "army")
	var alpha := clampf(ink.a, 0.25, 1.0)
	var base := Color(ink.r, ink.g, ink.b, 1.0)
	var big := minf(size.x, size.y)
	var center := size * 0.5
	var pad := maxf(3.0, big * 0.04)
	var frame := Rect2(Vector2(pad, pad), size - Vector2(pad * 2.0, pad * 2.0))

	# 1. Aged dark silk-and-paper manual plate backdrop with classical corner brackets (回纹角)
	draw_rect(frame, Color(0.08, 0.07, 0.06, 0.56 * alpha), true)
	draw_rect(frame, Color(base, 0.34 * alpha), false, 1.1)
	var inner := frame.grow(-3.0)
	draw_rect(inner, Color(base, 0.14 * alpha), false, 0.8)
	var cl := minf(8.5, big * 0.10)
	var ccol := Color(base.lightened(0.18), 0.58 * alpha)
	for corner: Array in [
		[frame.position, Vector2(1, 0), Vector2(0, 1)],
		[Vector2(frame.end.x, frame.position.y), Vector2(-1, 0), Vector2(0, 1)],
		[Vector2(frame.position.x, frame.end.y), Vector2(1, 0), Vector2(0, -1)],
		[frame.end, Vector2(-1, 0), Vector2(0, -1)]
	]:
		var p: Vector2 = corner[0]
		draw_line(p, p + (corner[1] as Vector2) * cl, ccol, 1.4, true)
		draw_line(p, p + (corner[2] as Vector2) * cl, ccol, 1.4, true)

	# 2. Subtle school compass watermark & upward vanguard arrow (前向)
	var comp_r := big * 0.39
	match school:
		"army":
			# Faint tactical crosshairs & vanguard chevron tucked along the top border
			draw_line(Vector2(center.x, inner.position.y + 4.0), Vector2(center.x, inner.end.y - 3.0), Color(base, 0.10 * alpha), 0.8)
			draw_line(Vector2(inner.position.x + 4.0, center.y), Vector2(inner.end.x - 4.0, center.y), Color(base, 0.10 * alpha), 0.8)
			var tip := Vector2(center.x, frame.position.y + 1.8)
			draw_polyline(PackedVector2Array([tip + Vector2(-3.6, 3.6), tip, tip + Vector2(3.6, 3.6)]), Color(base.lightened(0.2), 0.50 * alpha), 1.2, true)
		"dao":
			# Celestial compass circle with 8 trigram ticks
			draw_arc(center, comp_r, 0.0, TAU, 36, Color(base, 0.16 * alpha), 0.9, true)
			for i in 8:
				var d := Vector2.from_angle(i * TAU / 8.0)
				draw_line(center + d * (comp_r - 3.0), center + d * (comp_r + 1.5), Color(base, 0.24 * alpha), 1.0, true)
		_:
			# Immortal array double celestial halo & cardinal compass lozenges
			draw_circle(center, comp_r * 0.82, Color(base, 0.07 * alpha))
			draw_arc(center, comp_r, 0.0, TAU, 40, Color(base, 0.22 * alpha), 1.0, true)
			draw_arc(center, comp_r * 0.84, 0.0, TAU, 36, Color(base, 0.13 * alpha), 0.8, true)
			for i in 4:
				var d := Vector2.from_angle(i * PI * 0.5)
				var q := center + d * comp_r
				var s := d.orthogonal() * 2.2
				draw_colored_polygon(PackedVector2Array([q + d * 2.8, q + s, q - d * 2.8, q - s]), Color(base.lightened(0.25), 0.42 * alpha))

	# 3. Map formation positions into the manual plate with generous inner frame margin
	var at := PackedVector2Array()
	for i in many: at.append(Zhen.spot(form, i, many, Vector2.UP))
	var box := Rect2(at[0], Vector2.ZERO)
	for p in at: box = box.expand(p)
	var margin := minf(big * 0.34, maxf(22.0, big * 0.27))
	var z := minf(maxf(4.0, big - margin) / maxf(1.0, maxf(box.size.x, box.size.y)), big * 0.17)
	for i in many: at[i] = center + (at[i] - box.get_center()) * z

	# 4. Subtle formation-specific sacred geometry underlay
	var span := maxf(14.0, maxf(box.size.x, box.size.y) * z * 0.5)
	_draw_motif(center, span, base, alpha)

	# 5. Brushed luminous Qi links
	var link_w := 1.15 if many > 30 else 1.45
	var glow_w := 2.6 if many > 30 else 3.8
	var links := Zhen.links(form, many)
	for l: Array in links:
		var pa := at[l[0]]
		var pb := at[l[1]]
		draw_line(pa, pb, Color(base, 0.18 * alpha), glow_w, true)
		draw_line(pa, pb, Color(base.lightened(0.22), 0.66 * alpha), link_w, true)

	# 6. Formation seat nodes, with cinnabar & gold array-eye (阵眼) on seat 0
	var scale_k := clampf(big / 84.0, 0.8, 1.45)
	var base_r := (2.0 if many > 30 else (2.5 if many > 16 else 3.2)) * scale_k
	var dark_rim := Color(0.06, 0.05, 0.05, 0.90 * alpha)
	var eye_seal := Color("d64532", 0.95 * alpha)
	for i in range(many - 1, -1, -1):
		var p := at[i]
		if i == 0:
			var hr := maxf(base_r * 1.42, 3.8 * scale_k)
			draw_circle(p, hr + 3.0, Color(base.lightened(0.25), 0.24 * alpha))
			draw_arc(p, hr + 1.8, 0.0, TAU, 16, eye_seal, 1.3, true)
			draw_circle(p, hr + 0.6, dark_rim)
			draw_circle(p, hr - 0.2, base.lightened(0.38) * Color(1, 1, 1, alpha))
			# Crisp inner diamond pinpoint for the commander seat
			var dm := hr * 0.56
			draw_colored_polygon(PackedVector2Array([p + Vector2(0, -dm), p + Vector2(dm, 0), p + Vector2(0, dm), p + Vector2(-dm, 0)]), Color(1.0, 0.97, 0.86, 0.95 * alpha))
		else:
			if many <= 20:
				draw_circle(p, base_r + 1.8, Color(base, 0.18 * alpha))
			draw_circle(p, base_r + 0.7, dark_rim)
			draw_circle(p, base_r, Color(base, alpha))
			draw_circle(p + Vector2(-base_r * 0.28, -base_r * 0.28), maxf(0.7, base_r * 0.34), Color(base.lightened(0.55), 0.85 * alpha))

func _draw_motif(center: Vector2, r: float, base: Color, alpha: float) -> void:
	var faint := Color(base, 0.18 * alpha)
	var fine := Color(base.lightened(0.2), 0.24 * alpha)
	match form:
		"two":
			draw_arc(center, r * 0.92, 0.0, TAU, 28, faint, 1.0, true)
			draw_arc(center + Vector2(0, -r * 0.45), r * 0.45, -PI * 0.5, PI * 0.5, 12, fine, 1.0, true)
			draw_arc(center + Vector2(0, r * 0.45), r * 0.45, PI * 0.5, PI * 1.5, 12, fine, 1.0, true)
		"five":
			var star := PackedVector2Array()
			for i in 6:
				star.append(center + Vector2.from_angle(-PI * 0.5 + i * TAU * 2.0 / 5.0) * r * 0.78)
			draw_polyline(star, faint, 1.0, true)
		"eight", "nine":
			var g := r * 0.72
			draw_rect(Rect2(center - Vector2(g, g), Vector2(g * 2.0, g * 2.0)), faint, false, 0.9)
			for s: float in [-0.33, 0.33]:
				draw_line(center + Vector2(g * s, -g), center + Vector2(g * s, g), faint, 0.8)
				draw_line(center + Vector2(-g, g * s), center + Vector2(g, g * s), faint, 0.8)
		"blood":
			for k in 3:
				var a := -PI * 0.5 + k * TAU / 3.0
				draw_arc(center, r * 0.68, a, a + 1.15, 10, Color("d43f35", 0.32 * alpha), 1.3, true)
		"gates":
			for k in 4:
				var d := Vector2.from_angle(k * PI * 0.5 + PI * 0.25)
				var s := d.orthogonal() * 2.4
				draw_line(center + d * (r * 0.28), center + d * (r * 1.05), fine, 1.1, true)
				draw_line(center + d * (r * 0.82) - s, center + d * (r * 0.82) + s, fine, 1.1, true)
		"grand":
			for k: float in [0.34, 0.68, 1.02]:
				draw_arc(center, r * k, 0.0, TAU, 36, faint, 0.95, true)
			for i in 8:
				var d := Vector2.from_angle(i * TAU / 8.0)
				draw_line(center + d * (r * 0.2), center + d * (r * 1.02), Color(base, 0.12 * alpha), 0.8, true)
