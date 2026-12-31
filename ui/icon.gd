class_name Icon
extends Control
## Small drawn pictograms. All are designed on a 24x24 grid.

const KINDS := [
	"find", "up", "down", "wood", "stone", "rice", "meals", "herbs", "spirit", "ore", "hide",
	"build", "people", "world", "stores", "qi", "log", "board", "sight",
	"pause", "play1", "play2", "play3", "close", "gear",
	"back", "prev", "next", "chevron", "home", "zoom_in", "zoom_out",
	"nudge_nw", "nudge_ne", "nudge_sw", "nudge_se", "repeat",
]

var kind := ""
var color := Look.TEXT

static func make(k: String, px := 24.0, c := Look.TEXT) -> Icon:
	var i := Icon.new()
	i.kind = k
	i.color = c
	i.custom_minimum_size = Vector2(px, px)
	i.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return i

func _draw() -> void:
	var s := minf(size.x, size.y) / 24.0
	draw_set_transform((size - Vector2(24, 24) * s) / 2, 0, Vector2(s, s))
	var made := Pictures.find("icons/" + kind, Vector2i(24, 24)) if kind in Pictures.ICONS else null
	if made:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		draw_texture(made, Vector2.ZERO)
		return
	var c := color
	var hi := Color(c.lightened(0.32), c.a)
	var sh := Color(c.darkened(0.34), c.a)
	var ink := Color(Look.INK, 0.72 * c.a)
	var cut := Color(Look.LACQUER, 0.92 * c.a)
	match kind:
		"find":
			draw_arc(Vector2(10.4, 10.4), 5.6, 0, TAU, 28, ink, 4.2, true)
			draw_arc(Vector2(10.4, 10.4), 5.6, 0, TAU, 28, c, 2.4, true)
			_bevel_line(Vector2(14.6, 14.6), Vector2(19.4, 19.4), 2.8, c, hi, ink)
		"up":
			_chevron(Vector2(12, 8.2), Vector2(5.2, 15.2), Vector2(18.8, 15.2), 2.5, c, hi, ink)
		"down":
			_chevron(Vector2(12, 15.8), Vector2(5.2, 8.8), Vector2(18.8, 8.8), 2.5, c, hi, ink)
		"prev":
			_chevron(Vector2(7.6, 12), Vector2(15.2, 5.2), Vector2(15.2, 18.8), 2.5, c, hi, ink)
		"next":
			_chevron(Vector2(16.4, 12), Vector2(8.8, 5.2), Vector2(8.8, 18.8), 2.5, c, hi, ink)
		"chevron":
			_chevron(Vector2(15.6, 12), Vector2(9.2, 6.8), Vector2(9.2, 17.2), 2.1, c, hi, ink)
		"back":
			_bevel_line(Vector2(7.2, 12), Vector2(19.2, 12), 2.5, c, hi, ink)
			_chevron(Vector2(5.4, 12), Vector2(12.2, 6.0), Vector2(12.2, 18.0), 2.4, c, hi, ink)
			draw_circle(Vector2(19.2, 12), 1.4, hi)
		"close":
			_bevel_line(Vector2(6.2, 6.2), Vector2(17.8, 17.8), 2.6, c, hi, ink)
			_bevel_line(Vector2(17.8, 6.2), Vector2(6.2, 17.8), 2.6, c, hi, ink)
			Art.poly(self, [Vector2(12, 9.8), Vector2(14.2, 12), Vector2(12, 14.2), Vector2(9.8, 12)], hi)
		"nudge_nw": _nudge(Vector2(-1, -1), c, hi, ink)
		"nudge_ne": _nudge(Vector2(1, -1), c, hi, ink)
		"nudge_sw": _nudge(Vector2(-1, 1), c, hi, ink)
		"nudge_se": _nudge(Vector2(1, 1), c, hi, ink)
		"repeat":
			draw_arc(Vector2(12, 12.7), 7.2, -2.55, -0.35, 22, ink, 3.0, true)
			draw_arc(Vector2(12, 12), 7.2, -2.55, -0.35, 22, c, 2.2, true)
			draw_arc(Vector2(12, 11.7), 7.2, -2.4, -0.7, 16, hi, 0.9, true)
			_arc_arrow(Vector2(12, 12), 7.2, -0.35, 1.0, c, hi, ink)
			draw_arc(Vector2(12, 12.7), 7.2, 0.59, 2.79, 22, ink, 3.0, true)
			draw_arc(Vector2(12, 12), 7.2, 0.59, 2.79, 22, c, 2.2, true)
			_arc_arrow(Vector2(12, 12), 7.2, 2.79, 1.0, c, hi, ink)
		"home":
			# Classical upturned flying-eave Mountain Gate pavilion (山门)
			var roof := PackedVector2Array([
				Vector2(1.6, 10.6), Vector2(6.6, 8.6), Vector2(12, 3.6),
				Vector2(17.4, 8.6), Vector2(22.4, 10.6), Vector2(19.4, 12.4), Vector2(4.6, 12.4)
			])
			_poly_sh(roof, c, ink)
			Art.poly(self, [Vector2(4.2, 10.4), Vector2(12, 4.4), Vector2(19.8, 10.4), Vector2(18.0, 11.2), Vector2(12, 6.2), Vector2(6.0, 11.2)], hi)
			draw_circle(Vector2(12, 3.1), 1.4, hi)
			draw_rect(Rect2(6.4, 12.4, 11.2, 7.6), sh)
			draw_rect(Rect2(6.4, 12.4, 2.4, 7.6), c)
			draw_rect(Rect2(15.2, 12.4, 2.4, 7.6), c)
			draw_rect(Rect2(8.8, 12.4, 6.4, 2.0), c)
			draw_rect(Rect2(9.8, 14.4, 4.4, 5.6), cut)
			draw_line(Vector2(3.4, 20.6), Vector2(20.6, 20.6), ink, 3.0, true)
			draw_line(Vector2(3.6, 20.4), Vector2(20.4, 20.4), c, 2.0, true)
			draw_line(Vector2(4.6, 19.7), Vector2(19.4, 19.7), hi, 0.8, true)
		"zoom_in", "zoom_out":
			var cen := Vector2(10.5, 10.5)
			_bevel_line(Vector2(15.8, 15.8), Vector2(20.8, 20.8), 3.0, c, hi, ink)
			draw_arc(cen + Vector2(0, 0.8), 7.2, 0, TAU, 28, ink, 2.6, true)
			draw_circle(cen, 6.4, cut)
			draw_arc(cen, 7.2, 0, TAU, 28, c, 2.1, true)
			draw_arc(cen, 6.8, -2.5, -0.9, 14, hi, 1.0, true)
			draw_line(Vector2(6.8, 10.5), Vector2(14.2, 10.5), c, 2.2, true)
			if kind == "zoom_in":
				draw_line(Vector2(10.5, 6.8), Vector2(10.5, 14.2), c, 2.2, true)
		"pause":
			for x: float in [6.4, 14.0]:
				draw_rect(Rect2(x, 5.2, 3.8, 14.4), ink)
				draw_rect(Rect2(x, 4.6, 3.6, 14.4), c)
				draw_rect(Rect2(x + 2.4, 4.6, 1.2, 14.4), sh)
				draw_rect(Rect2(x + 0.4, 5.0, 1.1, 13.4), hi)
		"play1", "play2", "play3":
			var n := int(kind[4])
			var span := 0.0 if n == 1 else (7.0 if n == 2 else 6.0)
			var hw := 5.0 if n == 1 else (3.8 if n == 2 else 3.3)
			var hh := 7.0 if n == 1 else (6.0 if n == 2 else 5.5)
			for i in n:
				var cx := 12.2 + (i - (n - 1) / 2.0) * span
				var pts := PackedVector2Array([Vector2(cx - hw, 12.0 - hh), Vector2(cx + hw + 1.0, 12.0), Vector2(cx - hw, 12.0 + hh)])
				_poly_sh(pts, c, ink)
				Art.poly(self, [Vector2(cx - hw + 0.8, 12.0 - hh + 1.5), Vector2(cx + hw - 0.5, 12.0), Vector2(cx - hw + 0.8, 12.0)], hi)
		"gear":
			for i in 8:
				var a := i * TAU / 8.0
				var dir := Vector2.from_angle(a)
				var perp := Vector2(-dir.y, dir.x) * 1.65
				var p0 := Vector2(12, 12) + dir * 6.4
				var p1 := Vector2(12, 12) + dir * 10.4
				var tooth := PackedVector2Array([p0 - perp, p1 - perp * 0.72, p1 + perp * 0.72, p0 + perp])
				_poly_sh(tooth, c, ink)
			draw_circle(Vector2(12, 12.6), 7.2, ink)
			draw_circle(Vector2(12, 12), 7.0, c)
			draw_arc(Vector2(12, 12), 6.2, -2.5, -0.5, 14, hi, 1.1, true)
			draw_arc(Vector2(12, 12), 6.2, 0.5, 2.5, 14, sh, 1.1, true)
			draw_circle(Vector2(12, 12), 3.4, cut)
			draw_arc(Vector2(12, 12), 3.4, 0, TAU, 20, sh, 0.9, true)
			draw_circle(Vector2(12, 12), 1.2, hi)
		"build":
			# Classical double-eave Chinese timber hall (营造)
			var top_roof := PackedVector2Array([
				Vector2(4.2, 7.6), Vector2(8.0, 6.2), Vector2(12, 2.6),
				Vector2(16.0, 6.2), Vector2(19.8, 7.6), Vector2(17.8, 8.8), Vector2(6.2, 8.8)
			])
			_poly_sh(top_roof, hi, ink)
			draw_circle(Vector2(12, 2.3), 1.2, hi)
			var main_roof := PackedVector2Array([
				Vector2(1.4, 12.6), Vector2(5.2, 10.6), Vector2(7.0, 8.8),
				Vector2(17.0, 8.8), Vector2(18.8, 10.6), Vector2(22.6, 12.6),
				Vector2(19.6, 13.8), Vector2(4.4, 13.8)
			])
			_poly_sh(main_roof, c, ink)
			draw_line(Vector2(5.2, 11.4), Vector2(18.8, 11.4), hi, 0.9, true)
			draw_rect(Rect2(5.4, 13.8, 13.2, 6.2), sh)
			for x: float in [5.4, 16.4]:
				draw_rect(Rect2(x, 13.8, 2.2, 6.2), c)
			draw_rect(Rect2(9.6, 14.8, 4.8, 5.2), cut)
			draw_line(Vector2(12, 14.8), Vector2(12, 20.0), c, 0.9)
			draw_rect(Rect2(3.0, 20.0, 18.0, 2.2), ink)
			draw_rect(Rect2(3.2, 19.6, 17.6, 2.0), c)
			draw_line(Vector2(3.6, 19.6), Vector2(20.4, 19.6), hi, 0.9)
		"people":
			# Xianxia cultivator with hair crown (发冠), hairpin & crossed-collar Daoist robe
			draw_line(Vector2(8.6, 3.2), Vector2(15.4, 3.2), hi, 1.4, true)
			draw_circle(Vector2(12, 3.2), 1.9, c)
			draw_circle(Vector2(12, 7.6), 4.0, ink)
			draw_circle(Vector2(12, 7.2), 3.7, c)
			draw_arc(Vector2(12, 7.2), 3.2, -2.5, -0.7, 12, hi, 1.0, true)
			var robe := PackedVector2Array([
				Vector2(8.6, 12.0), Vector2(15.4, 12.0),
				Vector2(20.4, 19.2), Vector2(18.8, 21.8),
				Vector2(5.2, 21.8), Vector2(3.6, 19.2)
			])
			_poly_sh(robe, c, ink)
			Art.poly(self, [Vector2(12.2, 12.0), Vector2(15.4, 12.0), Vector2(20.0, 19.2), Vector2(18.4, 21.6), Vector2(13.0, 21.6)], sh)
			# Crossed Daoist collar lapel & waist sash
			draw_line(Vector2(9.4, 12.2), Vector2(14.0, 16.6), cut, 1.5, true)
			draw_line(Vector2(14.6, 12.2), Vector2(11.6, 15.2), cut, 1.3, true)
			draw_line(Vector2(7.0, 17.4), Vector2(17.0, 17.4), hi, 1.3, true)
		"world":
			# Shan-Shui scroll vista: twin faceted peaks, dawn sun & river waves
			draw_circle(Vector2(18.2, 5.4), 2.7, ink)
			draw_circle(Vector2(18.2, 5.2), 2.4, hi)
			# Far right peak
			var right_pk := PackedVector2Array([Vector2(10.6, 18.6), Vector2(16.4, 9.2), Vector2(22.6, 18.6)])
			_poly_sh(right_pk, sh, ink)
			Art.poly(self, [Vector2(12.4, 18.6), Vector2(16.4, 9.4), Vector2(16.4, 18.6)], c)
			# Main left peak with sunlit west facet
			var main_pk := PackedVector2Array([Vector2(1.4, 18.6), Vector2(8.4, 5.2), Vector2(15.6, 18.6)])
			_poly_sh(main_pk, c, ink)
			Art.poly(self, [Vector2(1.8, 18.6), Vector2(8.4, 5.6), Vector2(8.8, 18.6)], hi)
			Art.poly(self, [Vector2(8.8, 18.6), Vector2(8.4, 5.6), Vector2(15.2, 18.6)], sh)
			# Flowing river / cloud scroll band along foot
			draw_polyline(PackedVector2Array([Vector2(2.4, 21.2), Vector2(7.2, 20.0), Vector2(12.0, 21.4), Vector2(16.8, 20.0), Vector2(21.6, 21.2)]), c, 1.8, true)
		"stores":
			# Antique treasure jar / celadon vase (宝瓶)
			draw_rect(Rect2(7.6, 3.6, 8.8, 2.4), ink)
			draw_rect(Rect2(7.8, 3.4, 8.4, 2.2), hi)
			draw_rect(Rect2(9.4, 5.6, 5.2, 3.0), c)
			draw_line(Vector2(9.4, 7.6), Vector2(14.6, 7.6), cut, 1.1)
			var belly := PackedVector2Array([
				Vector2(9.0, 8.4), Vector2(15.0, 8.4),
				Vector2(18.6, 11.2), Vector2(19.2, 14.8),
				Vector2(17.8, 18.0), Vector2(15.4, 20.2),
				Vector2(8.6, 20.2), Vector2(6.2, 18.0),
				Vector2(4.8, 14.8), Vector2(5.4, 11.2)
			])
			_poly_sh(belly, c, ink)
			Art.poly(self, [Vector2(13.2, 8.6), Vector2(15.0, 8.6), Vector2(18.3, 11.4), Vector2(18.8, 14.8), Vector2(17.4, 17.8), Vector2(15.2, 19.9), Vector2(13.2, 19.9)], sh)
			draw_arc(Vector2(11.6, 14.2), 5.0, -2.5, -1.65, 10, hi, 1.4, true)
			draw_line(Vector2(5.2, 14.8), Vector2(18.8, 14.8), cut, 1.5, true)
			draw_circle(Vector2(12, 14.8), 1.9, hi)
			draw_rect(Rect2(7.6, 20.0, 8.8, 1.9), c)
		"qi":
			# Luminous Taiji & swirling spiritual Qi vortex
			draw_arc(Vector2(12, 12.6), 9.4, 0, TAU, 28, ink, 2.6, true)
			draw_arc(Vector2(12, 12), 9.2, -2.55, 0.25, 22, hi, 2.1, true)
			draw_arc(Vector2(12, 12), 9.2, 0.6, 3.4, 22, c, 2.1, true)
			draw_arc(Vector2(12, 12), 5.5, -0.4, 2.45, 18, hi, 1.8, true)
			draw_arc(Vector2(12, 12), 5.5, 2.75, 5.6, 18, sh, 1.8, true)
			draw_circle(Vector2(12, 12), 2.5, ink)
			draw_circle(Vector2(12, 12), 2.1, hi)
			draw_circle(Vector2(12, 12) + Vector2.from_angle(0.25) * 9.2, 1.5, hi)
			draw_circle(Vector2(12, 12) + Vector2.from_angle(3.4) * 9.2, 1.5, hi)
		"log":
			# Unfurled silk handscroll (手卷) with roller rods & bamboo-slip columns
			draw_rect(Rect2(4.8, 4.6, 14.4, 15.6), ink)
			draw_rect(Rect2(5.0, 4.4, 14.0, 15.2), c)
			draw_rect(Rect2(14.8, 4.4, 4.2, 15.2), sh)
			for y: float in [4.2, 19.8]:
				draw_line(Vector2(2.6, y + 0.5), Vector2(21.4, y + 0.5), ink, 3.4, true)
				draw_line(Vector2(2.8, y), Vector2(21.2, y), hi, 2.6, true)
				draw_circle(Vector2(2.8, y), 1.4, c)
				draw_circle(Vector2(21.2, y), 1.4, c)
			for x: float in [8.4, 11.8, 15.2]:
				draw_line(Vector2(x, 7.6), Vector2(x, 16.4), cut, 1.5, true)
		"board":
			# Roofed sect noticeboard pavilion (榜亭) with hanging decree
			var roof := PackedVector2Array([
				Vector2(1.4, 6.8), Vector2(6.0, 2.4), Vector2(18.0, 2.4),
				Vector2(22.6, 6.8), Vector2(20.2, 7.8), Vector2(3.8, 7.8)
			])
			_poly_sh(roof, hi, ink)
			for x: float in [4.4, 17.6]:
				draw_rect(Rect2(x, 7.6, 2.2, 14.4), c)
			draw_rect(Rect2(6.2, 8.6, 11.6, 10.2), ink)
			draw_rect(Rect2(6.4, 8.4, 11.2, 9.8), c)
			draw_line(Vector2(8.2, 11.2), Vector2(15.8, 11.2), cut, 1.5, true)
			draw_line(Vector2(8.2, 14.0), Vector2(14.0, 14.0), cut, 1.5, true)
			draw_circle(Vector2(15.6, 15.8), 1.2, Look.CINNABAR)
			draw_line(Vector2(2.8, 21.6), Vector2(21.2, 21.6), c, 1.8, true)
		"sight":
			# Mystical Heavenly Eye (天眼) with deep pupil & spirit glints
			var eye := PackedVector2Array([
				Vector2(1.4, 12.0), Vector2(6.2, 6.8), Vector2(12.0, 5.4),
				Vector2(17.8, 6.8), Vector2(22.6, 12.0), Vector2(17.8, 17.2),
				Vector2(12.0, 18.6), Vector2(6.2, 17.2)
			])
			_poly_sh(eye, c, ink)
			draw_polyline(PackedVector2Array([Vector2(2.8, 11.4), Vector2(6.8, 7.6), Vector2(12.0, 6.4), Vector2(17.2, 7.6), Vector2(21.2, 11.4)]), hi, 1.0, true)
			draw_circle(Vector2(12, 12), 4.8, cut)
			draw_arc(Vector2(12, 12), 4.2, 0, TAU, 24, c, 1.4, true)
			draw_circle(Vector2(12, 12), 2.8, ink)
			draw_circle(Vector2(10.8, 10.8), 1.2, hi)
			for p: Array in [[Vector2(12, 1.8), Vector2(12, 4.0)], [Vector2(12, 20.0), Vector2(12, 22.2)], [Vector2(5.2, 3.6), Vector2(6.8, 5.2)], [Vector2(18.8, 3.6), Vector2(17.2, 5.2)]]:
				draw_line(p[0], p[1], hi, 1.3, true)
		"wood":
			for p: Vector2 in [Vector2(7.2, 16.0), Vector2(16.8, 16.0), Vector2(12.0, 8.2)]:
				draw_circle(p + Vector2(0, 0.7), 5.2, ink)
				draw_circle(p, 5.0, Color("8a5732"))
				draw_circle(p, 3.6, Color("d9ad74"))
				draw_arc(p, 2.2, 0, TAU, 16, Color("a67144"), 0.9, true)
				draw_circle(p, 1.0, Color("7c4a26"))
		"stone":
			Art.poly(self, [Vector2(2.2, 19.2), Vector2(5.6, 8.6), Vector2(12.8, 4.6), Vector2(19.8, 10.6), Vector2(21.8, 19.2)], Color("8ca8a5"), Color("3c5252"), 1.5)
			Art.poly(self, [Vector2(3.2, 18.4), Vector2(6.2, 9.2), Vector2(12.6, 5.4), Vector2(11.6, 18.4)], Color("b6ceca"))
			Art.poly(self, [Vector2(12.6, 5.4), Vector2(19.0, 11.0), Vector2(20.8, 18.4), Vector2(11.6, 18.4)], Color("5f7c7b"))
		"rice":
			draw_polyline(PackedVector2Array([Vector2(7.6, 21.8), Vector2(10.6, 14.0), Vector2(14.8, 4.6)]), Color("b88b32"), 2.0, true)
			for i in 5:
				Art.oval(self, Vector2(15.6 - i * 1.15, 5.8 + i * 2.9), Vector2(2.9, 1.6), Color("f2c65a"))
				Art.oval(self, Vector2(10.6 - i * 0.85, 6.2 + i * 2.9), Vector2(2.8, 1.6), Color("ffe088"))
		"meals":
			draw_arc(Vector2(12, 12.2), 6.8, PI, TAU, 18, Color("f6f0de"), 5.4)
			Art.oval(self, Vector2(12, 11.6), Vector2(7.6, 2.6), Color("fffaf0"))
			draw_line(Vector2(13.5, 4.2), Vector2(21.4, 8.6), Color("8a532e"), 1.4, true)
			draw_line(Vector2(12.2, 5.6), Vector2(20.4, 9.6), Color("b87a46"), 1.3, true)
			Art.poly(self, [Vector2(2.6, 12.0), Vector2(21.4, 12.0), Vector2(17.4, 20.6), Vector2(6.6, 20.6)], Color("3d7ec2"), Color("1e3d66"), 1.3)
			draw_line(Vector2(5.4, 15.2), Vector2(18.6, 15.2), Color("d9edff"), 1.3, true)
		"herbs":
			draw_line(Vector2(12, 21.6), Vector2(12, 8.4), Color("469e60"), 2.2, true)
			Art.oval(self, Vector2(7.2, 15.4), Vector2(4.8, 2.5), Color("5fb878"))
			Art.oval(self, Vector2(16.8, 13.4), Vector2(4.8, 2.5), Color("469e60"))
			for i in 5:
				draw_circle(Vector2(12, 7.0) + Vector2.from_angle(i * TAU / 5.0 - PI * 0.5) * 3.3, 2.3, Color("8fdcf5"))
			draw_circle(Vector2(12, 7.0), 1.8, Look.GOLD)
		"spirit":
			Art.poly(self, [Vector2(12, 2.2), Vector2(19.2, 9.2), Vector2(12, 21.8), Vector2(4.8, 9.2)], Color("68cfc8"), Color("1e4e52"), 1.3)
			Art.poly(self, [Vector2(12, 3.0), Vector2(12, 20.6), Vector2(5.6, 9.4)], Color("a8efe8"))
			Art.poly(self, [Vector2(12, 3.0), Vector2(18.4, 9.4), Vector2(12, 9.4)], Color("dffcf7"))
			draw_line(Vector2(5.4, 9.2), Vector2(18.6, 9.2), Color("ffffff", 0.78), 1.1, true)
		"ore":
			Art.poly(self, [Vector2(2.8, 18.6), Vector2(5.8, 8.0), Vector2(13.0, 4.6), Vector2(20.8, 10.8), Vector2(19.8, 19.2)], Color("535769"), Color("252734"), 1.5)
			Art.poly(self, [Vector2(6.4, 8.6), Vector2(13.0, 5.4), Vector2(12.2, 13.4), Vector2(4.4, 15.2)], Color("73788c"))
			for p: Vector2 in [Vector2(8.0, 13.0), Vector2(14.2, 9.8), Vector2(16.0, 15.2)]:
				draw_circle(p, 2.1, Color("e89e46"))
				draw_circle(p + Vector2(-0.5, -0.5), 0.9, Color("ffe29c"))
		"hide":
			Art.poly(self, [Vector2(4.2, 4.2), Vector2(9.2, 6.2), Vector2(14.8, 6.2), Vector2(19.8, 4.2), Vector2(18.0, 11.4), Vector2(20.6, 19.8), Vector2(14.0, 17.8), Vector2(10.0, 17.8), Vector2(3.4, 19.8), Vector2(6.0, 11.4)], Color("a87448"), Color("4f311a"), 1.4)
			Art.poly(self, [Vector2(7.0, 7.6), Vector2(12.0, 8.2), Vector2(12.0, 16.4), Vector2(6.2, 17.4), Vector2(7.6, 11.4)], Color("c69262"))
			draw_line(Vector2(12, 7.6), Vector2(12, 16.4), Color("704828"), 1.2, true)

func _poly_sh(pts: PackedVector2Array, col: Color, ink: Color) -> void:
	var drop := PackedVector2Array()
	drop.resize(pts.size())
	for i in pts.size(): drop[i] = pts[i] + Vector2(0, 0.85)
	draw_colored_polygon(drop, ink)
	draw_colored_polygon(pts, col)

func _tri(pts: Array, col: Color, hi: Color, ink: Color) -> void:
	var p := PackedVector2Array(pts)
	_poly_sh(p, col, ink)
	draw_line(p[0], p[1], hi, 0.8, true)

func _arc_arrow(cen: Vector2, r: float, ang: float, dir_sign: float, col: Color, hi: Color, ink: Color) -> void:
	var rad := Vector2.from_angle(ang)
	var tan := Vector2(-rad.y, rad.x) * dir_sign
	var tip := cen + rad * r + tan * 1.9
	var back := cen + rad * r - tan * 2.4
	_tri([tip, back + rad * 2.5, back - rad * 2.5], col, hi, ink)

func _bevel_line(a: Vector2, b: Vector2, w: float, col: Color, hi: Color, ink: Color) -> void:
	draw_line(a + Vector2(0, 0.85), b + Vector2(0, 0.85), ink, w + 0.8, true)
	draw_line(a, b, col, w, true)
	draw_line(a + Vector2(0, -0.45), b + Vector2(0, -0.45), hi, maxf(0.8, w * 0.35), true)

func _chevron(tip: Vector2, a: Vector2, b: Vector2, w: float, col: Color, hi: Color, ink: Color) -> void:
	var off := Vector2(0, 0.85)
	draw_polyline(PackedVector2Array([a + off, tip + off, b + off]), ink, w + 1.0, true)
	draw_polyline(PackedVector2Array([a, tip, b]), col, w, true)
	draw_circle(tip, w * 0.48, col)
	draw_circle(a, w * 0.42, col)
	draw_circle(b, w * 0.42, col)
	draw_polyline(PackedVector2Array([a.lerp(tip, 0.15), tip, tip.lerp(b, 0.25)]), hi, maxf(0.8, w * 0.34), true)

func _nudge(dir: Vector2, col: Color, hi: Color, ink: Color) -> void:
	var tip := Vector2(12, 12) + dir * 5.6
	var tail := Vector2(12, 12) - dir * 5.2
	_bevel_line(tail, tip - dir * 1.4, 2.3, col, hi, ink)
	var wing_a := Vector2(tip.x - dir.x * 6.4, tip.y)
	var wing_b := Vector2(tip.x, tip.y - dir.y * 6.4)
	_chevron(tip, wing_a, wing_b, 2.3, col, hi, ink)
	draw_circle(tail, 1.3, hi)
