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
	for e: Dictionary in all_entries:
		for k: String in required:
			ok(e.has(k), "entry %s has key %s" % [e.get("id", "?"), k])
		ok(int(e.style) >= 0 and int(e.style) <= 5, "entry %s style in 0..5" % e.id)
		var tex := Portraits.texture(e)
		ok(tex != null, "entry %s loads texture" % e.id)
		if tex != null:
			eq(tex.get_size(), Vector2(320, 400), "entry %s texture is 320x400" % e.id)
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
