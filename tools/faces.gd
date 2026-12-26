extends SceneTree
## Contact sheet of painterly Portrait widgets (shader + realm frames), synced valley sprites, and 5 elemental raiders.
## Run: godot --rendering-driver opengl3 -s tools/faces.gd -- OUT.png

class RaiderStrip extends Node2D:
	var names: Array[String] = ["blade", "reed_sword", "cinder_adept", "moss_monk", "kite_duelist"]
	func _draw() -> void:
		for i in names.size():
			Art.sprite(self, names[i], Vector2(64 + i * 110, 114))

func _initialize() -> void:
	var studio := Studio.new()
	root.add_child(studio)

	# Build an offscreen SubViewport to capture real Portrait widgets with live shader + xianxia frames
	var vp := SubViewport.new()
	vp.size = Vector2i(1040, 760)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var bg := ColorRect.new()
	bg.color = Color("241513")
	bg.size = Vector2(vp.size)
	vp.add_child(bg)

	# Row 1: 5 founding sect leaders (Portrait 104x130 + stand/fight valley sprites)
	var leaders := [
		{"look": 1221, "law": "blade", "stage": 5, "mood": 60, "scars": [], "focus": "guard"},
		{"look": 1144, "law": "tide", "stage": 7, "mood": 82, "scars": [], "focus": "balanced"},
		{"look": 1326, "law": "ember", "stage": 7, "mood": 55, "scars": ["burn"], "focus": "balanced"},
		{"look": 1035, "law": "mountain", "stage": 9, "mood": 85, "scars": [], "focus": "balanced"},
		{"look": 1067, "law": "greenwood", "stage": 4, "mood": 78, "scars": [], "focus": "guard"},
	]
	# Row 2: 5 disciples testing Mortal/Qi/Foundation/Golden Core/Endless + low mood + scars + varied hairstyles
	var disciples := [
		{"look": 2, "law": "", "stage": 0, "mood": 60, "scars": [], "focus": "balanced"},
		{"look": 60, "law": "greenwood", "stage": 2, "mood": 20, "scars": ["limp"], "focus": "balanced"},
		{"look": 88, "law": "ember", "stage": 5, "mood": 60, "scars": [], "focus": "guard"},
		{"look": 110, "law": "tide", "stage": 7, "mood": 84, "scars": [], "focus": "balanced"},
		{"look": 220, "law": "mountain", "stage": 9, "mood": 80, "scars": ["demon"], "focus": "balanced"},
	]

	var sprite_slots := []
	for col in 5:
		var ld: Dictionary = leaders[col]
		var lp := Portrait.make(ld, 104.0)
		lp.position = Vector2(20 + col * 204, 18)
		lp.size = lp.custom_minimum_size
		vp.add_child(lp)
		for k in 2:
			var tr := TextureRect.new()
			tr.position = Vector2(126 + col * 204, 10 + k * 76)
			tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			vp.add_child(tr)
			sprite_slots.append([tr, studio.picture(ld, "stand" if k == 0 else "fight")])

		var dd: Dictionary = disciples[col]
		var dp := Portrait.make(dd, 104.0)
		dp.position = Vector2(20 + col * 204, 198)
		dp.size = dp.custom_minimum_size
		vp.add_child(dp)
		for k in 2:
			var tr2 := TextureRect.new()
			tr2.position = Vector2(126 + col * 204, 190 + k * 76)
			tr2.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			vp.add_child(tr2)
			sprite_slots.append([tr2, studio.picture(dd, ["walk0", "back_stand", "sit", "fight", "stand"][col] if k == 0 else "back_walk0")])

	# Row 3 left: 5 compact 44px thumbnails (testing small-card readability)
	for i in 5:
		var tp := Portrait.make(leaders[i], 44.0)
		tp.position = Vector2(24 + i * 56, 396)
		tp.size = tp.custom_minimum_size
		vp.add_child(tp)
		var tp2 := Portrait.make(disciples[i], 44.0)
		tp2.position = Vector2(24 + i * 56, 466)
		tp2.size = tp2.custom_minimum_size
		vp.add_child(tp2)

	# Row 3 right: 5 elemental sect raiders from art/atlas.png on grass backdrop
	var turf := ColorRect.new()
	turf.color = Color("5c7436")
	turf.position = Vector2(340, 390)
	turf.size = Vector2(676, 150)
	vp.add_child(turf)
	var strip := RaiderStrip.new()
	strip.position = Vector2(370, 405)
	strip.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	vp.add_child(strip)

	# Row 4: 7 Endless-Mode risen sect leaders (leader_00..leader_06)
	var risen := [
		{"look": 1, "law": "greenwood", "stage": 7, "mood": 65, "scars": [], "leader": true},
		{"look": 2, "law": "greenwood", "stage": 7, "mood": 65, "scars": [], "leader": true},
		{"look": 1, "law": "ember", "stage": 8, "mood": 70, "scars": [], "leader": true},
		{"look": 2, "law": "ember", "stage": 8, "mood": 70, "scars": [], "leader": true},
		{"look": 1, "law": "mountain", "stage": 8, "mood": 60, "scars": [], "leader": true},
		{"look": 2, "law": "mountain", "stage": 8, "mood": 60, "scars": [], "leader": true},
		{"look": 1, "law": "blade", "stage": 9, "mood": 80, "scars": [], "leader": true},
	]
	for i in risen.size():
		var rp := Portrait.make(risen[i], 104.0)
		rp.position = Vector2(20 + i * 144, 574)
		rp.size = rp.custom_minimum_size
		vp.add_child(rp)

	root.add_child(vp)
	for _i in 6: await process_frame
	for s: Array in sprite_slots:
		(s[0] as TextureRect).texture = s[1]
	for _i in 4: await process_frame

	var out_path := OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else "faces_check.png"
	var img := vp.get_texture().get_image()
	img.save_png(out_path)
	quit()
