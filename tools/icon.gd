extends SceneTree
## Draws the launcher icons from the game's own art: godot --rendering-driver opengl3 -s tools/icon.gd
func _front(ci: CanvasItem) -> void:
	ci.draw_set_transform(Vector2(72, 72))
	Art.oval(ci, Vector2(0, 14), Vector2(47, 22), Color("4f7a35"))
	Art.oval(ci, Vector2(-3, 12), Vector2(42, 18), Color("6f9a40"))
	ci.draw_set_transform(Vector2(72, 56), 0, Vector2(0.42, 0.42))
	House.outside(ci, "hall", "timber", "fire", 96, 96)

func _back(ci: CanvasItem) -> void:
	for y in 36: ci.draw_rect(Rect2(0, y * 4, 144, 4), Color("16283f").lerp(Color("d98a4a"), pow(y / 36.0, 1.5)))
	ci.draw_circle(Vector2(92, 46), 20, Color("f7dc93"))
	Art.poly(ci, [Vector2(0, 110), Vector2(22, 72), Vector2(38, 90), Vector2(62, 58), Vector2(90, 96), Vector2(112, 74), Vector2(144, 104), Vector2(144, 144), Vector2(0, 144)], Color("3a4460"))

func _initialize() -> void:
	var both := func(ci: CanvasItem) -> void:
		_back(ci)
		_front(ci)
	for job: Array in [["icon", both, true], ["icon_front", _front, true], ["icon_back", _back, false]]:
		var v := Pixel.rig(Vector2i(144, 144), Vector2.ZERO, 1.0, job[1], job[2])
		root.add_child(v)
		for i in 4: await process_frame
		var img := v.get_texture().get_image()
		img.convert(Image.FORMAT_RGBA8)
		if job[0] == "icon": img = img.get_region(Rect2i(24, 24, 96, 96))
		var px := 192 if job[0] == "icon" else 432
		img.resize(px, px, Image.INTERPOLATE_NEAREST)
		img.save_png("res://art/%s.png" % job[0])
	quit()
