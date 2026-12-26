extends SceneTree
## Headless tests for Cloudroot UI, GUI & UX Overhaul:
## Look style hierarchy & caching, Icon pictograms, UiKit helpers,
## Hud navigation/Back stack/Settings/sticky tabs/Build/Paint/MapBar/Placement, and Zh coverage.
## Run: godot --headless --path . -s tests/ui_ux_test.gd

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

func test_look_style_hierarchy_and_caching() -> void:
	var b1 := Look.board(Look.LACQUER, 14)
	var b2 := Look.board(Look.LACQUER, 14)
	ok(b1 == b2, "Look.board caches texture stylebox by bg and pad")
	var b3 := Look.board(Look.LACQUER, 12)
	ok(b1 != b3, "Look.board distinguishes different padding")
	var rounded := Look.box(Look.RAISED, 6, 8)
	eq(rounded.corner_radius_top_left, 6, "Look.box respects non-zero radius")
	ok(rounded.anti_aliasing, "Look.box enables anti-aliasing when rounded")
	var square := Look.box(Look.RAISED, 0, 8)
	eq(square.corner_radius_top_left, 0, "Look.box preserves 0 radius when requested")
	var card := Look.card_box(false)
	var card_p := Look.card_box(true)
	eq(card.border_width_top, 2, "Look.card_box has top bevel highlight")
	ok(card.bg_color != card_p.bg_color, "Look.card_box pressed state differs visually")
	var pri := Look.primary_box("normal")
	eq(pri.bg_color, Look.GOLD, "Look.primary_box normal uses Look.GOLD")
	ok(Look.primary_box("pressed").bg_color != pri.bg_color, "Look.primary_box pressed darkens gold")
	var pill_on := Look.pill_box(true)
	var pill_off := Look.pill_box(false)
	eq(pill_on.border_color, Look.GOLD, "Look.pill_box active has GOLD border")
	ok(pill_on.bg_color != pill_off.bg_color, "Look.pill_box distinguishes active vs inactive")
	var well := Look.well_box()
	ok(well.bg_color.a < 0.85, "Look.well_box is recessed translucent ink well")
	var badge := Look.badge_box()
	ok(badge.corner_radius_top_left >= 8, "Look.badge_box is pill-rounded")
	var fl_on := Look.float_btn_box(true)
	var fl_off := Look.float_btn_box(false)
	eq(fl_on.border_color, Look.GOLD, "Look.float_btn_box active has GOLD rim")
	ok(fl_on.border_color != fl_off.border_color, "Look.float_btn_box distinguishes active state")
	var bar_bg := Look.bar_bg()
	var bar_fill := Look.bar_fill(Look.GOLD)
	eq(bar_fill.bg_color, Look.GOLD, "Look.bar_fill uses requested fill color")
	ok(bar_bg.corner_radius_top_left >= 2, "Look.bar_bg is subtly rounded")

func test_icon_new_kinds() -> void:
	for k: String in ["back", "prev", "next", "chevron", "home", "zoom_in", "zoom_out", "nudge_nw", "nudge_ne", "nudge_sw", "nudge_se", "repeat"]:
		ok(k in Icon.KINDS, "Icon.KINDS includes %s" % k)
		var ic := Icon.make(k, 24)
		eq(ic.kind, k, "Icon.make constructs %s" % k)
		ic.free()

func test_uikit_nav_counts_actionable_routing() -> void:
	var g := Sim.new_game(7, "Cloudroot")
	var base_c := UiKit.nav_counts(g)
	eq(base_c.board, 0, "fresh game has no phantom Missions badge")
	eq(base_c.stores, 0, "fresh game has no phantom Stores badge")
	eq(base_c.build, 0, "fresh game has no phantom Build badge")
	# Disciple ready to break increments people badge once (deduplicated)
	var d0: Dictionary = g.disciples[0]
	d0.law = Data.LAWS.keys()[0]
	d0.stage = 3
	d0.qi = Cultivation.need(d0)
	var c2 := UiKit.nav_counts(g)
	ok(c2.people >= 1, "ready breakthrough increments Disciples badge")
	eq(UiKit.badge_label(0), "", "badge_label(0) is empty")
	eq(UiKit.badge_label(3), "3", "badge_label(3) is 3")
	eq(UiKit.badge_label(14), "9+", "badge_label(14) caps at 9+")
	# Threatened player site increments world badge (not board)
	var s0: Dictionary = g.region.sites[0]
	s0.owner = "us"
	s0.threat = {"sect": "iron", "until": g.time + Data.DAY}
	var c3 := UiKit.nav_counts(g)
	ok(c3.world >= 1, "threatened player site increments World badge")
	eq(c3.board, 0, "threatened site does not inflate Missions badge")

func test_uikit_build_and_paint_categories() -> void:
	var valid := ["Living", "Qi", "Craft", "Defense"]
	for rtype: String in Data.ROOMS:
		var cat := UiKit.build_category(rtype)
		ok(cat in valid, "room %s maps to valid category (%s)" % [rtype, cat])
		ok(UiKit.room_matches_category(rtype, "All"), "room %s matches All" % rtype)
		ok(UiKit.room_matches_category(rtype, cat), "room %s matches its category %s" % [rtype, cat])
	eq(UiKit.build_category("future_room_v99"), "Craft", "unknown future room falls back safely to Craft")
	ok(UiKit.room_matches_category("future_room_v99", "All"), "unknown future room matches All")
	ok("slate" in UiKit.paint_tools_for("Floors"), "Floors includes slate")
	eq(UiKit.paint_tools_for("Walls"), ["wall"] as Array[String], "Walls returns ['wall']")
	ok("pagoda" in UiKit.paint_tools_for("Decor"), "Decor includes pagoda")
	eq(UiKit.paint_category_of("wall"), "Walls", "paint_category_of wall is Walls")
	eq(UiKit.paint_category_of("pagoda"), "Decor", "paint_category_of pagoda is Decor")
	eq(UiKit.paint_category_of("slate"), "Floors", "paint_category_of slate is Floors")

func test_uikit_material_synergy_and_best_material() -> void:
	eq(UiKit.material_synergy("dorm", "brick"), 20, "brick (fire) feeds dorm (earth) +20")
	eq(UiKit.material_synergy("dorm", "stone"), 14, "stone (earth) matches dorm (earth) +14")
	eq(UiKit.material_synergy("dorm", "timber"), -20, "timber (wood) stifles dorm (earth) -20")
	eq(UiKit.material_synergy("dorm", "bronze"), -6, "bronze (metal) drains dorm (earth) -6")
	eq(UiKit.material_synergy("dorm", "jade"), 0, "jade (water) is neutral for dorm (earth)")
	for m: String in Data.MATS:
		eq(UiKit.material_synergy("hall", m), 0, "meditation hall has 0 material synergy for %s" % m)
	var g := Sim.new_game(7, "Cloudroot")
	g.stock.wood = 40
	g.stock.stone = 40
	var picked := UiKit.best_material(g, "dorm", "timber")
	ok(picked in ["brick", "stone"], "best_material replaces stifling timber with brick/stone when affordable (%s)" % picked)
	g.stock.stone = 0
	g.stock.spirit = 0
	g.stock.ore = 0
	eq(UiKit.best_material(g, "dorm", "stone"), "timber", "best_material falls back to affordable timber when stone depleted")

func test_uikit_nudge_ghost_and_step_disciple() -> void:
	var g := Sim.new_game(7, "Cloudroot")
	var ghost := {"type": "dorm", "mat": "timber", "x": 0, "y": 0}
	eq(UiKit.nudge_ghost(ghost, Vector2i(-1, 0), g), Vector2i(0, 0), "nudge clamps at west/north edge 0")
	eq(UiKit.nudge_ghost(ghost, Vector2i(1, 0), g), Vector2i(1, 0), "nudge moves +x by 1")
	ghost.x = g.w - 3
	ghost.y = g.h - 3
	eq(UiKit.nudge_ghost(ghost, Vector2i(1, 1), g), Vector2i(g.w - 3, g.h - 3), "nudge clamps at east/south map bound")
	eq(UiKit.step_disciple([10, 20, 30], 20, 1, [10, 20, 30]), 30, "step_disciple advances forward")
	eq(UiKit.step_disciple([10, 20, 30], 30, 1, [10, 20, 30]), 10, "step_disciple wraps forward")
	eq(UiKit.step_disciple([10, 20, 30], 10, -1, [10, 20, 30]), 30, "step_disciple wraps backward")
	eq(UiKit.step_disciple([10, 20, 30], 10, 1, [10, 30]), 30, "step_disciple skips missing/dead disciple ID")
	eq(UiKit.step_disciple([10, 20], 99, 1, []), -1, "step_disciple returns -1 when no live disciples")

func test_new_ui_strings_have_chinese_translations() -> void:
	var was := Zh.on
	Zh.turn(true)
	var latin := RegEx.new()
	latin.compile("[A-Za-z]")
	var samples := [
		"Settings", "Important", "All", "Living", "Qi", "Craft", "Defense", "Grounds",
		"Floors", "Walls", "Decor", "Keep placing", "Audio", "Display", "Day pace",
		"Sect & Game", "Upcoming (3)", "Center on sect", "Zoom in", "Zoom out",
		"No important entries yet.", "Not enough materials for another.",
	]
	for s: String in samples:
		var tr := Zh.of(s)
		ok(tr != s and latin.search(tr) == null, "zh.tsv translates '%s' -> '%s'" % [s, tr])
	Zh.turn(was)
