extends SceneTree
## Multi-panel visual QA sheet of Project 2 Sword & Fairy map design:
## Spring overview (cloud-sea rim), Autumn valley, Winter dusk + lanterns, Feng Shui sight,
## 2x Shan-Shui RegionMap scroll, 2x PeakView dusk vista, and 1.0x hall+bridge close-up.
## Run: LIBGL_ALWAYS_SOFTWARE=1 xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 -s tools/maps_shot.gd -- OUT.png

func _place_room(g: Dictionary, type: String, mat: String, x: int, y: int) -> void:
	if World.place_problem(g, type, x, y) != "": return
	g.rooms.append({"id": g.next_id, "type": type, "mat": mat, "x": x, "y": y, "progress": 1.0, "done": true, "growth": 0.8, "cool": 0})
	g.next_id += 1
	g.edit_n += 1

func _valley_vp(g_src: Dictionary, sz: Vector2i, zoom_v: float, center_tile: Vector2, season_i: int, day_frac: float, sight_on := false) -> Dictionary:
	var g: Dictionary = g_src.duplicate(true)
	g.time = int(Data.DAY * Data.SEASON_DAYS * season_i + Data.DAY * day_frac)
	var vp := SubViewport.new()
	vp.size = sz
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var v := Valley.new()
	var cam := Camera2D.new()
	cam.position = Art.iso(center_tile)
	cam.zoom = Vector2.ONE * zoom_v
	vp.add_child(v)
	vp.add_child(cam)
	root.add_child(vp)
	return {"vp": vp, "v": v, "g": g, "sight": sight_on}

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var out_path := args[0] if args.size() > 0 else "res://scratch_maps_check.png"
	var studio := Studio.new()
	root.add_child(studio)

	var base := Sim.new_game(7, "Cloudroot")
	var c := World.center(base)
	_place_room(base, "hall", "jade", c.x - 2, c.y - 3)
	_place_room(base, "dorm", "timber", c.x - 6, c.y - 1)
	_place_room(base, "alchemy", "brick", c.x + 3, c.y - 1)
	# Seed an active Region trip & Daughter Peak (5 disciples so all 3 peak buildings appear).
	var target_site: Dictionary = base.region.sites[0]
	for s: Dictionary in base.region.sites:
		if s.known and Vector2(s.x, s.y).distance_to(Region.HOME) > 100.0:
			target_site = s
			break
	base.region.trips.append({"id": 9001, "site": target_site.id, "party": [base.disciples[0].duplicate(true)], "start": 0, "at": 100, "stage": "out"})
	var peak_site: Dictionary = base.region.sites[1]
	var peak_people: Array = base.disciples.duplicate(true)
	while peak_people.size() < 5:
		peak_people.append(Person.create(base, Vector2(c)))
	base.peak = {"site": peak_site.id, "name": "Little Cloudroot", "head": peak_people[0].id, "people": peak_people, "lean": "books", "bond": 80.0, "since": 0, "wrote": 0, "next": 999, "grow": 999}

	var ct := Vector2(c)
	var v_items := [
		_valley_vp(base, Vector2i(416, 416), 0.14, ct, 0, 0.42, false),
		_valley_vp(base, Vector2i(416, 416), 0.46, ct + Vector2(3, 6), 3, 0.56, false),
		_valley_vp(base, Vector2i(416, 416), 0.48, ct + Vector2(1, 5), 4, 0.80, false),
		_valley_vp(base, Vector2i(416, 416), 0.34, ct + Vector2(0, 2), 0, 0.45, true),
		_valley_vp(base, Vector2i(392, 196), 0.85, ct + Vector2(0, 7.5), 0, 0.78, false),
	]

	# 5. Shan-Shui RegionMap scroll
	var vp_reg := SubViewport.new()
	vp_reg.size = Vector2i(392, 430)
	vp_reg.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var rm := RegionMap.new()
	rm.g = base
	rm.picked = target_site.id
	rm.custom_minimum_size = RegionMap.SIZE
	rm.size = RegionMap.SIZE
	vp_reg.add_child(rm)
	root.add_child(vp_reg)

	# 6. Daughter Peak Vista at dusk
	var g_peak: Dictionary = base.duplicate(true)
	g_peak.time = int(Data.DAY * 0.78)  # dusk sunset (~18.7h)
	var vp_peak := SubViewport.new()
	vp_peak.size = Vector2i(392, 196)
	vp_peak.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var pv := PeakView.make(g_peak)
	pv.size = Vector2(392, 196)
	vp_peak.add_child(pv)
	root.add_child(vp_peak)

	await process_frame
	for item: Dictionary in v_items:
		var v: Valley = item.v
		v.show_game(item.g)
		v.want_sight = item.sight
		v.sight = 1.0 if item.sight else 0.0
		v.refresh(0.5, false)
		v.refresh(0.5, false)

	# Wait for Studio offscreen textures and SubViewports to settle.
	for _i in 10:
		await process_frame
	rm.queue_redraw()
	pv.queue_redraw()
	for _i in 6:
		await process_frame

	var sheet := Image.create_empty(1280, 868, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("160e0c"))
	var placements := [
		[v_items[0].vp, Vector2i(12, 12)],
		[v_items[1].vp, Vector2i(440, 12)],
		[v_items[2].vp, Vector2i(12, 440)],
		[v_items[3].vp, Vector2i(440, 440)],
		[vp_reg, Vector2i(872, 12)],
		[vp_peak, Vector2i(872, 454)],
		[v_items[4].vp, Vector2i(872, 660)],
	]
	for item: Array in placements:
		var img: Image = (item[0] as SubViewport).get_texture().get_image()
		img.convert(Image.FORMAT_RGBA8)
		sheet.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), item[1])
	var err := sheet.save_png(out_path)
	print("Saved QA sheet to %s (err=%d)" % [out_path, err])
	quit(0 if err == OK else 1)
