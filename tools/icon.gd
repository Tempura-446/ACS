extends SceneTree
## Draws the launcher icons from the game's own art: godot --rendering-driver opengl3 -s tools/icon.gd
class Pic extends Node2D:
	var back := true
	var front := true
	## A mineral-pigment peak: ochre foot, malachite flank, azurite crown, gold edge.
	func peak(ci: CanvasItem, k: int) -> void:
		var r := func(n: int) -> float: return float(hash(k * 31 + n) % 100) / 100.0
		var w: float = 21 + r.call(1) * 13
		var h: float = 34 + r.call(2) * 34
		var lean: float = (r.call(3) - 0.5) * 12
		var left := [Vector2(-w, 4), Vector2(-w * 0.72, -h * 0.34), Vector2(-w * 0.42, -h * 0.58), Vector2(-w * 0.2 + lean, -h * 0.93)]
		var right := [Vector2(lean + w * 0.12, -h), Vector2(w * 0.38, -h * 0.66), Vector2(w * 0.68, -h * 0.3), Vector2(w, 4)]
		var pts := PackedVector2Array(left + right)
		var cols := PackedColorArray()
		var crown := Color("1f5a93").lerp(Color("2a7f86"), r.call(4))
		for p in pts:
			var u := clampf(-p.y / h, 0, 1)
			cols.append(Color("b39a62").lerp(Color("37876a"), smoothstep(0.0, 0.4, u)).lerp(crown, smoothstep(0.5, 0.95, u)))
		ci.draw_polygon(pts, cols)
		Art.poly(ci, [right[0], right[1], right[2], right[3], Vector2(w * 0.3, 4), Vector2(lean * 0.6 + w * 0.05, -h * 0.5)], Color(0.03, 0.16, 0.24, 0.32))
		pts.append(pts[0])
		ci.draw_polyline(pts.slice(0, 8), Color("dcb866"), 1.5, true)
		for i in 2:
			var x := -w * 0.35 + i * w * 0.32
			ci.draw_polyline([Vector2(x, 0), Vector2(x + 3, -h * 0.28), Vector2(x + 1 + lean * 0.4, -h * (0.5 + i * 0.12))], Color("dcb866", 0.55), 1.0, true)

	func _draw() -> void:
		if back:
			for y in 432: draw_line(Vector2(0, y), Vector2(432, y), Color("11405a").lerp(Color("5fa39a"), y / 432.0))
			draw_circle(Vector2(266, 160), 66, Color("f0cf7e"))
		if front:
			for p: Array in [[4, Vector2(140, 300), 2.3], [11, Vector2(292, 306), 2.5], [2, Vector2(214, 326), 3.3]]:
				draw_set_transform(p[1], 0, Vector2(p[2], p[2]))
				peak(self, p[0])
			draw_set_transform(Vector2.ZERO)
			for c: Array in [[120, 330, 74, 18], [230, 344, 104, 22], [330, 328, 66, 16]]: Art.oval(self, Vector2(c[0], c[1]), Vector2(c[2], c[3]), Color(0.9, 0.96, 0.93, 0.92))

func _initialize() -> void:
	for job: Array in [["icon", true, true, 192], ["icon_front", false, true, 432], ["icon_back", true, false, 432]]:
		var v := SubViewport.new()
		v.size = Vector2i(432, 432)
		v.transparent_bg = true
		v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		var p := Pic.new()
		p.back = job[1]
		p.front = job[2]
		v.add_child(p)
		root.add_child(v)
		for i in 4: await process_frame
		var img := v.get_texture().get_image()
		img.resize(job[3], job[3], Image.INTERPOLATE_LANCZOS)
		img.save_png("res://art/%s.png" % job[0])
	quit()
