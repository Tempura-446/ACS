extends SceneTree
## Draws the launcher icons from the game's own art: godot --rendering-driver opengl3 -s tools/icon.gd
class Pic extends Node2D:
	var back := true
	var front := true
	func _draw() -> void:
		if back:
			for y in 432: draw_line(Vector2(0, y), Vector2(432, y), Color("11405a").lerp(Color("5fa39a"), y / 432.0))
			draw_circle(Vector2(266, 160), 66, Color("f0cf7e"))
		if front:
			for p: Array in [[4, Vector2(140, 300), 2.3], [11, Vector2(292, 306), 2.5], [2, Vector2(214, 326), 3.3]]:
				draw_set_transform(p[1], 0, Vector2(p[2], p[2]))
				Art.peak(self, p[0])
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
