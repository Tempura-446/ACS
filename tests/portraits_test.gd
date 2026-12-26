extends SceneTree
## Headless tests for Sword & Fairy painterly portrait catalog, overlays, and sprite sync.
## Run: godot --headless --path . -s tests/portraits_test.gd

var failed := 0
var count := 0

func ok(cond: bool, what: String) -> void:
	count += 1
	if not cond:
		failed += 1
		printerr("FAIL  ", what)

func eq(a: Variant, b: Variant, what: String) -> void:
	ok(a == b, "%s (%s, not %s)" % [what, a, b])

func _init() -> void:
	var tests: Array = get_script().get_script_method_list().map(func(m: Dictionary) -> String: return m.name).filter(func(n: String) -> bool: return n.begins_with("test_"))
	for t: String in tests:
		call(t)
	print("%d checks, %d failed" % [count, failed])
	quit(1 if failed else 0)

func test_catalog_complete() -> void:
	eq(Portraits.FOUNDING_LEADERS.size(), 5, "5 founding sect leaders")
	eq(Portraits.RISEN_LEADERS.size(), 5, "5 elements in risen leaders")
	var risen_total := 0
	for el: String in ["wood", "fire", "earth", "metal", "water"]:
		ok(Portraits.RISEN_LEADERS.has(el), "risen leaders has element %s" % el)
		eq(Portraits.RISEN_LEADERS[el].size(), 2, "2 risen leaders for %s" % el)
		risen_total += Portraits.RISEN_LEADERS[el].size()
	eq(risen_total, 10, "10 total risen leaders")
	eq(Portraits.CAST.size(), 48, "48 disciple cast entries")
	var counts := {"male": 0, "female": 0, "elder_male": 0}
	var required := ["id", "file", "bucket", "skin", "hair", "style", "soft", "beard", "ribbon"]
	var all_entries: Array = Portraits.FOUNDING_LEADERS.values() + Portraits.CAST
	for el: String in Portraits.RISEN_LEADERS:
		all_entries.append_array(Portraits.RISEN_LEADERS[el])
	var seen_files := {}
	for e: Dictionary in all_entries:
		for k: String in required:
			ok(e.has(k), "entry %s has key %s" % [e.get("id", "?"), k])
		ok(int(e.style) >= 0 and int(e.style) <= 5, "entry %s style in 0..5" % e.id)
		ok(ResourceLoader.exists(e.file), "entry %s dedicated file exists (%s)" % [e.id, e.file])
		eq(Portraits.resolved_file(e), e.file, "entry %s resolves to its own dedicated file" % e.id)
		seen_files[e.file] = true
		var tex := Portraits.texture(e)
		ok(tex != null, "entry %s loads texture" % e.id)
		if tex != null:
			eq(tex.get_size(), Vector2(320, 400), "entry %s texture is 320x400" % e.id)
	eq(seen_files.size(), 63, "all 63 portraits resolve to 63 unique WebP files")
	for e: Dictionary in Portraits.CAST:
		ok(counts.has(e.bucket), "cast %s valid bucket %s" % [e.id, e.bucket])
		if counts.has(e.bucket):
			counts[e.bucket] += 1
	eq(counts["male"], 20, "20 male cast entries")
	eq(counts["female"], 20, "20 female cast entries")
	eq(counts["elder_male"], 8, "8 elder_male cast entries")

func test_founding_leaders() -> void:
	var expected := {
		1221: ["leader_iron", false, false],
		1144: ["leader_reed", true, false],
		1326: ["leader_cinder", false, true],
		1035: ["leader_moss", false, true],
		1067: ["leader_kite", true, false],
	}
	for look_id: int in expected:
		var exp: Array = expected[look_id]
		var got := Portraits.pick({"look": look_id, "law": "blade", "stage": 5})
		eq(got.id, exp[0], "founding leader %d id" % look_id)
		eq(got.soft, exp[1], "founding leader %d soft" % look_id)
		eq(got.beard, exp[2], "founding leader %d beard" % look_id)
		ok(ResourceLoader.exists(got.file), "founding leader %s dedicated file exists" % exp[0])

func test_legacy_gender_and_distribution() -> void:
	var seen := {}
	for l in 1000:
		if Portraits.FOUNDING_LEADERS.has(l):
			continue
		var expected_soft := (l / 20) % 6 >= 3
		var expected_elder := (not expected_soft) and ((l / 11) % 5 == 0)
		var got := Portraits.pick({"look": l})
		eq(got.soft, expected_soft, "look %d preserves soft" % l)
		if expected_elder:
			eq(got.bucket, "elder_male", "look %d routes to elder_male" % l)
		seen[got.id] = true
	eq(seen.size(), 48, "all 48 CAST IDs reachable across look 0..999")

func test_risen_leaders_and_promoted_disciple() -> void:
	var g := Sim.new_game(7, "Test")
	var risen_face := Portraits.tag_leader(g, {"look": 5555, "law": "ember", "stage": 5, "mood": 60, "scars": [], "focus": "balanced"})
	ok(risen_face.get("leader", false), "fresh risen sect leader gets leader tag")
	var picked := Portraits.pick(risen_face)
	var fire_ids: Array = Portraits.RISEN_LEADERS["fire"].map(func(e: Dictionary) -> String: return e.id)
	ok(fire_ids.has(picked.id), "risen ember leader resolves to fire RISEN_LEADERS (%s)" % picked.id)

	var disc: Dictionary = g.disciples[0]
	var promoted_face := Portraits.tag_leader(g, {"look": disc.look, "law": "ember", "stage": 5, "mood": 60, "scars": [], "focus": "balanced"})
	ok(not promoted_face.get("leader", false), "promoted disciple is not overridden as generic risen leader")
	eq(Portraits.pick(promoted_face).id, Portraits.pick(disc).id, "promoted disciple keeps original portrait")

	var challenger := {"look": 5555, "law": "ember", "stage": 5, "mood": 60, "scars": [], "focus": "balanced"}
	var challenger_pick := Portraits.pick(challenger)
	ok(not fire_ids.has(challenger_pick.id), "untagged tournament challenger uses CAST not RISEN_LEADERS")

func test_edge_inputs_and_next_look() -> void:
	for edge: Dictionary in [{}, {"look": -42}, {"look": 999999, "law": "unknown", "stage": 99}, {"look": 5555, "leader": true, "law": ""}]:
		var got := Portraits.pick(edge)
		ok(got.has("id") and Portraits.texture(got) != null, "edge dict %s resolves cleanly" % [edge])
	var cur := 100
	for _i in 50:
		var nxt := Portraits.next_look(cur)
		ok(Portraits.pick({"look": nxt}).id != Portraits.pick({"look": cur}).id, "next_look %d -> %d changes portrait id" % [cur, nxt])
		cur = nxt

func test_studio_bust_is_highres_painterly() -> void:
	var st := Studio.new()
	var tex := st.picture({"look": 1221, "law": "blade", "stage": 5, "mood": 60, "scars": [], "focus": "balanced"}, "bust")
	ok(tex != null, "Studio.picture bust returns non-null texture")
	if tex != null:
		eq(tex.get_size(), Vector2(320, 400), "Studio.picture bust returns 320x400 painterly texture directly")
	st.free()

func test_portrait_overlay_params() -> void:
	var mortal := Portrait.overlay_params({"look": 10, "law": "", "stage": 0, "mood": 60, "scars": []})
	eq(mortal.el_strength, 0.0, "mortal has 0 elemental strength")
	eq(mortal.realm_tier, 0, "mortal realm tier 0")
	eq(mortal.mood_desat, 0.0, "normal mood has 0 desat")
	eq(mortal.scarred, false, "unscarred mortal")

	var found := Portrait.overlay_params({"look": 10, "law": "greenwood", "stage": 4, "mood": 15, "scars": ["limp"]})
	ok(found.el_strength > 0.0, "foundation wood has positive elemental tint")
	eq(found.realm_tier, 2, "stage 4 is Foundation tier 2")
	ok(found.mood_desat > 0.0, "low mood triggers desat")
	eq(found.scarred, true, "scarred disciple sets scarred=true")

	var core := Portrait.overlay_params({"look": 10, "law": "ember", "stage": 7, "mood": 85, "scars": []})
	eq(core.realm_tier, 3, "stage 7 is Golden Core tier 3")
	ok(core.realm_glow > 0.4, "Golden Core has strong realm glow")
	ok(core.mood_warmth > 0.0, "high mood sets warmth")

	for s: int in [Data.STAGES.size() - 1, 999]:
		var endless := Portrait.overlay_params({"look": 10, "law": "tide", "stage": s, "mood": 60})
		eq(endless.realm_tier, 4, "endless stage %d clamps cleanly to tier 4" % s)
		ok(endless.realm_glow > 0.7, "endless stage %d has celestial glow" % s)

	var empty := Portrait.overlay_params({})
	eq(empty.realm_tier, 0, "minimal empty dict defaults safely")

func test_portrait_widget_sizes() -> void:
	var d := {"look": 1144, "law": "tide", "stage": 7, "mood": 80, "scars": ["burn"], "focus": "balanced"}
	for px: float in [40.0, 56.0, 92.0, 128.0]:
		var p := Portrait.make(d, px)
		eq(p.custom_minimum_size, Vector2(px, px * 1.25), "Portrait.make(%s) keeps 4:5 size" % px)
		p.sync_portrait()
		var rect: TextureRect = p.get_node_or_null("Art") as TextureRect
		ok(rect != null, "Portrait(%s) creates Art TextureRect child" % px)
		if rect != null:
			eq(rect.texture_filter, CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS, "Portrait(%s) uses linear mipmaps" % px)
			ok(rect.material is ShaderMaterial, "Portrait(%s) attaches portrait ShaderMaterial" % px)
			ok(rect.texture != null and rect.texture.get_size() == Vector2(320, 400), "Portrait(%s) displays 320x400 texture" % px)
		p.free()

func test_map_traits_sync_with_portrait() -> void:
	var looks := [1221, 1035, 1144, 1326, 1067]
	for i in 20:
		looks.append(i * 491 + 17)
	for l: int in looks:
		var d := {"look": l, "law": "greenwood", "stage": 4, "mood": 60, "scars": [], "focus": "balanced"}
		var p := Portraits.visual_entry(Portraits.pick(d))
		var mt := Painter.map_traits(d)
		eq(mt.skin, p.skin, "look %d map_traits skin matches portrait" % l)
		eq(mt.hair, p.hair, "look %d map_traits hair matches portrait" % l)
		eq(mt.style, p.style, "look %d map_traits style matches portrait" % l)
		eq(mt.soft, p.soft, "look %d map_traits soft matches portrait" % l)
		eq(mt.beard, p.beard, "look %d map_traits beard matches portrait" % l)
		eq(mt.ribbon, p.ribbon, "look %d map_traits ribbon matches portrait" % l)
	for law: String in ["greenwood", "ember", "mountain", "blade", "tide"]:
		var ids := {}
		for l in 20:
			ids[Portraits.pick({"look": l, "law": law, "leader": true}).id] = true
		eq(ids.size(), 2, "risen leaders for %s hit both portraits across looks" % law)

func test_raider_sprites_and_translation_safety() -> void:
	for s: String in ["blade", "reed_sword", "cinder_adept", "moss_monk", "kite_duelist"]:
		ok(Art.SPRITES.has(s), "Art.SPRITES contains %s" % s)
	eq(Art.foe_sprite({"kind": "Iron Lotus blade", "human": true, "el": "metal"}), "blade", "Iron Lotus blade -> blade")
	eq(Art.foe_sprite({"kind": "Reed Court sword", "human": true, "el": "water"}), "reed_sword", "Reed Court sword -> reed_sword")
	eq(Art.foe_sprite({"kind": "Cinder Hall adept", "human": true, "el": "fire"}), "cinder_adept", "Cinder Hall adept -> cinder_adept")
	eq(Art.foe_sprite({"kind": "Mossback monk", "human": true, "el": "earth"}), "moss_monk", "Mossback monk -> moss_monk")
	eq(Art.foe_sprite({"kind": "Kite Pavilion duellist", "human": true, "el": "wood"}), "kite_duelist", "Kite Pavilion duellist -> kite_duelist")
	eq(Art.foe_sprite({"kind": "青云剑修", "human": true, "el": "water"}), "reed_sword", "Chinese human water raider -> reed_sword")
	eq(Art.foe_sprite({"kind": "Ninth Court sword", "human": true, "el": "fire"}), "cinder_adept", "Endless risen fire raider -> cinder_adept")
	eq(Art.foe_sprite({"kind": "Ash wolf", "human": false, "el": "metal"}), "wolf", "Ash wolf -> wolf")
	var unk := Art.foe_sprite({"kind": "未知妖兽", "human": false, "el": ""})
	ok(Art.SPRITES.has(unk), "unknown enemy falls back to valid sprite (%s)" % unk)

func test_portrait_shader_preserves_modulate() -> void:
	var sh: Shader = load("res://ui/portrait.gdshader")
	ok(sh != null, "portrait.gdshader loads")
	if sh != null:
		ok(sh.code.contains("v_mod"), "portrait.gdshader captures vertex COLOR in v_mod")
		ok(sh.code.contains("* v_mod"), "portrait.gdshader multiplies output COLOR by v_mod so modulate/self_modulate work")

func test_portrait_imports_generate_mipmaps() -> void:
	var dir := DirAccess.open("res://art/portraits")
	ok(dir != null, "art/portraits directory opens")
	var checked := 0
	if dir != null:
		dir.list_dir_begin()
		var f := dir.get_next()
		while f != "":
			if f.ends_with(".webp.import"):
				var txt := FileAccess.get_file_as_string("res://art/portraits/" + f)
				ok(txt.contains("mipmaps/generate=true"), "%s enables mipmaps/generate=true" % f)
				checked += 1
			f = dir.get_next()
		dir.list_dir_end()
	eq(checked, 63, "verified mipmap import settings on all 63 portraits")

func test_painter_robe_safe_on_unknown_law() -> void:
	eq(Painter.robe({}), Color("8f9a92"), "Painter.robe({}) returns mortal grey")
	eq(Painter.robe({"law": "unknown"}), Color("8f9a92"), "Painter.robe unknown law falls back safely")
	var k := Studio.look_key({"look": -42, "law": "unknown", "stage": 999})
	ok(k != "", "Studio.look_key handles minimal/unknown/out-of-range dict cleanly")



