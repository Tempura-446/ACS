extends SceneTree
## Contact sheet of portraits and figures for checking the art: -s tools/faces.gd -- OUT.png
func _initialize() -> void:
	var studio := Studio.new()
	root.add_child(studio)
	var laws := ["", "greenwood", "ember", "mountain", "blade", "tide"]
	var poses := ["stand", "walk0", "walk1", "back_stand", "back_walk0", "sit", "fight"]
	var sheet := Image.create_empty(5 * 128, 2 * 160 + 3 * 80, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("6f7a38"))
	var jobs := []
	for i in 10:
		var d := {"look": i * 977 + 31 + i * i * 13, "law": laws[i % 6], "stage": [0, 1, 3, 4, 6, 7][i % 6], "mood": 20 + (i * 23) % 75, "scars": ["demon"] if i == 7 else [], "focus": ""}
		jobs.append([studio.picture(d, "bust"), Vector2i(i % 5 * 128, i / 5 * 160)])
	for i in 18:
		var who := i / 6 * 2 + 1
		var d := {"look": who * 977 + 31 + who * who * 13, "law": laws[who % 6], "stage": [0, 1, 3, 4, 6, 7][who % 6], "mood": 60, "scars": [], "focus": "guard" if who == 1 else ""}
		jobs.append([studio.picture(d, poses[i % 6 + (1 if i % 6 == 5 and who != 3 else 0)]), Vector2i(i % 6 * 100, 320 + i / 6 * 80)])
	for i in 6: await process_frame
	for j: Array in jobs:
		var img: Image = j[0].get_image()
		img.clear_mipmaps()
		sheet.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), j[1])
	sheet.resize(sheet.get_width() * 3, sheet.get_height() * 3, Image.INTERPOLATE_NEAREST)
	sheet.save_png(OS.get_cmdline_user_args()[0])
	quit()
