extends SceneTree
## Contact sheet of portraits and figures for checking the art: -s tools/faces.gd -- OUT.png
class Sheet extends Node2D:
	func _draw() -> void:
		for i in 10:
			var law: String = ["", "greenwood", "ember", "mountain", "blade", "tide"][i % 6]
			var d := {"look": i * 977 + 31 + i * i * 13, "law": law, "stage": [0, 1, 3, 4, 6, 7][i % 6], "mood": 20 + (i * 23) % 75, "scars": ["demon"] if i == 7 else [], "focus": "guard" if i % 3 == 1 else ""}
			draw_set_transform(Vector2(i % 5 * 256, i / 5 * 320), 0, Vector2.ONE)
			Painter.bust(self, d)
		draw_set_transform(Vector2.ZERO)
		draw_rect(Rect2(0, 640, 1280, 330), Color("5d5426"))
		for i in 7:
			var law: String = ["", "greenwood", "ember", "mountain", "blade", "tide"][i % 6]
			draw_set_transform(Vector2(i * 180 + 80, 805), 0, Vector2(3.2, 3.2))
			Painter.body(self, {"look": i * 977 + 31 + i * i * 13, "law": law, "stage": [0, 1, 3, 4, 6, 7][i % 6], "mood": 60, "scars": [], "focus": "guard" if i == 1 else ""}, ["stand", "stand", "fight", "sit", "stand", "sit", "fight"][i])
		for i in 4:
			draw_set_transform(Vector2(i * 256, 800))
			draw_set_transform(Vector2(i * 256 + 120, 955), 0, Vector2(2.6, 2.6))
			Painter.enemy(self, ["wolf", "boar", "lynx", "blade"][i])

func _initialize() -> void:
	var v := SubViewport.new()
	v.size = Vector2i(1280, 970)
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	v.add_child(Sheet.new())
	root.add_child(v)
	for i in 5: await process_frame
	v.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	quit()
