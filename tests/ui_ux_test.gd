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

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var tests: Array = get_script().get_script_method_list().map(func(m: Dictionary) -> String: return m.name).filter(func(n: String) -> bool: return n.begins_with("test_"))
	for t: String in tests:
		call(t)
	await process_frame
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
	eq(c3.world, 1, "single threatened player site increments World badge exactly once (no double count)")
	eq(c3.board, 0, "threatened site does not inflate Missions badge")

func test_uikit_build_and_paint_categories() -> void:
	var valid := ["Living", "Qi", "Craft", "Defense", "Great works"]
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

class FakeSfx extends Node:
	var music := true
	var effects := true
	var ambience := true
	var music_vol := 0.8
	var effects_vol := 0.8
	var ambience_vol := 0.8
	func apply_volumes() -> void: pass
	func play(_clip: String, _pitch := 1.0, _db := -8.0) -> void: pass

class FakeValley extends Node2D:
	var show_plan := false
	var selected := -1
	var want_sight := false
	var paint_flags := false
	var paint_pillars := false
	var paint_plan: Array[Vector2i] = []
	var ghost := {}
	var ghost_ok := true
	var marks: Array = []
	var marks_best: Array = []
	var shake := 0.0
	func burst(_k: String, _p: Vector2, _c := Color.WHITE) -> void: pass

class FakeMain extends Node:
	func valley_center() -> Vector2: return Vector2.ZERO
	func _zoom_to(_k: float) -> void: pass
	const PACES := [["Short days", 1.0], ["Long days", 0.5], ["Very long days", 0.25]]
	const SPEEDS := [0.0, 1.0, 2.0, 5.0]
	var free_hand := false
	var playing := true
	var speed := 1
	var pace := 0
	var tool := ""
	var mirror := false
	var plain := "auto"
	var aim := Vector2i(-1, -1)
	var casting := {}
	var sfx := FakeSfx.new()
	var valley := FakeValley.new()
	var centered := 0
	var zoomed := 0.0
	func _ready() -> void:
		add_child(sfx)
		add_child(valley)
	func set_speed(s: int) -> void: speed = s
	func save_settings() -> void: pass
	func save() -> void: pass
	func focus_on(_p: Vector2, _bare := false) -> void: pass
	func world_at(_s: Vector2) -> Vector2: return Vector2(48 * 32, 48 * 32)
	func zoom_step(k: float) -> void: zoomed = k
	func center_sect() -> void: centered += 1

func _find_texts(n: Node, out: Array[String]) -> void:
	if n is Label and (n as Label).text != "": out.append((n as Label).text)
	elif n is Button and (n as Button).text != "": out.append((n as Button).text)
	for c in n.get_children():
		_find_texts(c, out)

func _make_hud() -> Array:
	var studio := Studio.new()
	root.add_child(studio)
	var fm := FakeMain.new()
	root.add_child(fm)
	var hud := Hud.new()
	var g := Sim.new_game(7, "Cloudroot")
	hud.main = fm
	hud.g = g
	root.add_child(hud)
	hud.enter_game()
	return [hud, fm, studio, g]

func _cleanup_hud(pack: Array) -> void:
	for i in [0, 1, 2]:
		var n: Node = pack[i]
		if is_instance_valid(n):
			if n.get_parent(): n.get_parent().remove_child(n)
			n.free()

## The pieces of a building are only touched when something about it changes. They have to look as if they were put up
## afresh with every picture.
func test_walls_left_alone_look_the_same() -> void:
	var studio := Studio.new()
	root.add_child(studio)
	var v := Valley.new()
	root.add_child(v)
	var g := Sim.new_game(11, "Cloudroot")
	var mid := World.center(g)
	for i in 3:
		g.rooms.append({"id": g.next_id, "type": ["dorm", "kitchen", "alchemy"][i], "mat": "timber", "x": mid.x - 8 + i * 7, "y": mid.y - 3, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0})
		g.next_id += 1
	v.show_game(g)
	var walls := func() -> Dictionary:
		var out := {}
		for id: String in v.figs:
			var f: Figure = v.figs[id]
			if id[0] in ["h", "s"]: out[id] = [f.position, snappedf(f.modulate.a, 0.001), str(f.key)] if f.visible else []
		return out
	var differ := 0
	var looks := {}
	for i in 300:
		Sim.step(g)
		g.event = {}
		if i == 100: v.selected = g.rooms[0].id
		if i == 200: g.rooms.pop_back()
		v.refresh(0.05, true)
		var now: Dictionary = walls.call()
		looks[hash(now)] = true
		v._built = {}
		v._slow = 0.0
		v.refresh(0.0, true)
		differ += int(walls.call() != now)
	eq(differ, 0, "walls left alone look as if put up afresh")
	ok(looks.size() > 3, "and they did change: %d looks" % looks.size())
	v.free()
	studio.free()

func test_hud_navigation_back_stack_settings_and_disciple_cycle() -> void:
	var pack := _make_hud()
	var hud: Hud = pack[0]
	var g: Dictionary = pack[3]
	# Disciples -> Disciple pushes Back stack; hud.back() pops back to Disciples
	hud.show_people()
	eq(hud._sheet_kind, "people", "show_people opens people sheet")
	eq(hud._history.size(), 0, "root sheet starts with empty history")
	var d0: int = g.disciples[0].id
	var d1: int = g.disciples[1].id
	hud.open_disciple(d0)
	eq(hud._sheet_kind, "person", "open_disciple opens person sheet")
	eq(hud._history.size(), 1, "drilling from people into disciple pushes 1 history frame")
	ok(hud.pinned != null and hud.pinned.get_child_count() >= 2, "disciple sheet pins identity + tab grid above scroll")
	# Cycling disciples does not grow history
	hud._step_disciple(1)
	eq(hud._history.size(), 1, "cycling disciple via step_disciple does not push duplicate history")
	eq(hud.main.valley.selected, d1, "step_disciple(1) moves to next disciple")
	# Back returns to people sheet
	ok(hud.back(), "hud.back() pops back to parent sheet")
	eq(hud._sheet_kind, "people", "hud.back() restored Disciples sheet")
	eq(hud._history.size(), 0, "history empty after popping back to root")
	# Chronicle is clean (no 'Save and leave') and Settings has grouped sections
	hud.show_log()
	var log_texts: Array[String] = []
	_find_texts(hud.sheet, log_texts)
	ok("Important" in log_texts and "Settings" in log_texts, "Chronicle has Important filter and Settings button")
	ok(not ("Save and leave" in log_texts), "Chronicle no longer dumps Save and leave wall")
	hud.show_settings(true)
	eq(hud._sheet_kind, "settings", "show_settings opens settings sheet")
	eq(hud._history.size(), 1, "Chronicle -> Settings pushes Back frame")
	var set_texts: Array[String] = []
	_find_texts(hud.sheet, set_texts)
	for want: String in ["Audio", "Display", "Day pace", "Sect & Game", "Save and leave"]:
		ok(want in set_texts, "Settings sheet includes '%s'" % want)
	ok(hud.back() and hud._sheet_kind == "log", "Back from Settings returns to Chronicle")
	# Bottom-nav root open clears history
	hud.open_disciple(d0)
	hud.show_build()
	eq(hud._history.size(), 0, "root nav show_build clears Back history")
	# Stale disciple in Back stack is skipped cleanly without crashing (Review Focus #1)
	hud.show_people()
	hud.open_disciple(d0)
	hud.stores.show("Goods")
	eq(hud._history.size(), 2, "people -> person -> stores has depth 2")
	var removed: Dictionary = g.disciples[0]
	g.disciples.remove_at(0)
	ok(hud.back() and hud._sheet_kind == "people", "hud.back() skips removed disciple and returns to people")
	g.disciples.insert(0, removed)
	# History caps cleanly at depth 8 (Review Focus #3)
	hud.show_people()
	for i in 12:
		if i % 2 == 0: hud.open_disciple(d0)
		else: hud.stores.show("Goods")
	ok(hud._history.size() <= 8, "Back history caps at depth 8")
	_cleanup_hud(pack)

func _find_button(n: Node, label: String) -> Button:
	if n is Button and (n as Button).text == label: return n as Button
	for c in n.get_children():
		var hit := _find_button(c, label)
		if hit != null: return hit
	return null

func test_hud_build_paint_mapbar_and_placement_ergonomics() -> void:
	var pack := _make_hud()
	var hud: Hud = pack[0]
	var g: Dictionary = pack[3]
	# Main exposes zoom_step and center_sect for floating map controls
	var main_script: GDScript = load("res://ui/main.gd")
	var main_methods: Array = main_script.get_script_method_list().map(func(m: Dictionary) -> String: return m.name)
	ok("zoom_step" in main_methods, "Main defines zoom_step(k)")
	ok("center_sect" in main_methods, "Main defines center_sect()")
	# Floating map_bar visibility, covers(p), and modal/tall-sheet auto-hide (Review Focus #5)
	hud.root.set_anchors_preset(Control.PRESET_TOP_LEFT)
	hud.root.size = Vector2(432, 936)
	hud._layout()
	ok(hud.map_bar != null and hud.map_bar.visible, "map_bar is visible during play")
	var bar_mid := hud.map_bar.get_global_rect().get_center()
	ok(hud.covers(bar_mid), "hud.covers absorbs taps inside map_bar")
	hud.show_build()
	hud._tall = true
	hud._layout()
	ok(not hud.map_bar.visible, "map_bar hides when portrait sheet is expanded tall")
	hud._tall = false
	hud.close_sheet()
	hud._layout()
	ok(hud.map_bar.visible, "map_bar returns after closing sheet")
	# Categorized Build + compact quick-action row + collapsible Upcoming (%d)
	hud.show_build()
	eq(hud._build_cat, "All", "Build defaults to All category")
	var b_texts: Array[String] = []
	_find_texts(hud.sheet, b_texts)
	ok("Everything for the land" in b_texts and "Dormitory" in b_texts, "Build -> All shows houses, and the way to the land")
	ok(b_texts.find("Dormitory") < b_texts.find("Everything for the land"), "the houses come first")
	ok(hud.map_bar.get_child(0).tooltip_text == "Qi sight", "Qi sight is among the tools over the valley")
	ok(b_texts.any(func(s: String) -> bool: return s.begins_with("Upcoming (")), "Locked rooms collapse behind Upcoming (%d)")
	hud._build_cat = "Defense"
	hud._rebuild(hud._sheet_sig.call())
	var def_texts: Array[String] = []
	_find_texts(hud.sheet, def_texts)
	ok(not ("Dormitory" in def_texts), "Build -> Defense filters out Living rooms like Dormitory")
	# Categorized Paint bar: Floors | Walls | Decor
	hud.start_paint("slate")
	eq(hud._paint_cat, "Floors", "start_paint('slate') activates Floors category")
	var p_texts: Array[String] = []
	_find_texts(hud.place, p_texts)
	ok("Floors" in p_texts and "Walls" in p_texts and "Decor" in p_texts, "Paint bar renders Floors, Walls, Decor tabs")
	ok(not ("Pagoda" in p_texts), "Paint -> Floors does not dump Decor tools")
	hud.cancel_place()
	# Smart material default, nudge pad, and Keep placing repeat/exit (Review Focus #2)
	g.stock.wood = 40
	g.stock.stone = 20
	hud._mat = "timber"
	hud.start_place("dorm")
	ok(hud.main.valley.ghost.mat != "timber", "start_place('dorm') avoids stifling timber when stone is affordable")
	var p_bar_texts: Array[String] = []
	_find_texts(hud.place, p_bar_texts)
	ok("Keep placing" in p_bar_texts, "Placement bar shows Keep placing toggle")
	var before_x: int = hud.main.valley.ghost.x
	hud._nudge_place(Vector2i(1, 0))
	ok(hud.main.valley.ghost.x == mini(g.w - Data.ROOMS.dorm.w, before_x + 1), "nudge shifts ghost within bounds")
	# Keep placing spawns a second ghost when stock suffices, then exits cleanly when exhausted
	var one_wood: int = Sim.room_cost("dorm", "timber").wood
	g.stock.wood = one_wood * 2
	g.stock.stone = 0
	hud._mat = "timber"
	hud.start_place("dorm")
	var spot := Sim.suggest(g, "dorm", "timber")
	hud.main.valley.ghost.x = spot.x
	hud.main.valley.ghost.y = spot.y
	hud._keep_placing = true
	hud.ghost_moved()
	var build_btn := _find_button(hud.place, "Build here")
	ok(build_btn != null and not build_btn.disabled, "Build here is enabled on valid spot")
	if build_btn != null:
		build_btn.pressed.emit()
		ok(hud.place.visible and not hud.main.valley.ghost.is_empty(), "Keep placing spawns next ghost when materials remain")
		# Place the second ghost (uses remaining wood) -> stock is now 0, so Keep placing exits cleanly
		var spot2 := Sim.suggest(g, "dorm", "timber")
		hud.main.valley.ghost.x = spot2.x
		hud.main.valley.ghost.y = spot2.y
		hud.ghost_moved()
		var build_btn2 := _find_button(hud.place, "Build here")
		ok(build_btn2 != null and not build_btn2.disabled, "Second Build here is enabled on valid spot")
		if build_btn2 != null:
			build_btn2.pressed.emit()
		ok(not hud.place.visible and hud.main.valley.ghost.is_empty(), "Keep placing exits cleanly when stock runs out")
	_cleanup_hud(pack)

func _all_buttons(n: Node, out: Array[Button]) -> void:
	if n is Button: out.append(n as Button)
	for c in n.get_children():
		_all_buttons(c, out)

func test_review_regressions() -> void:
	var pack := _make_hud()
	var hud: Hud = pack[0]
	var g: Dictionary = pack[3]
	hud.root.set_anchors_preset(Control.PRESET_TOP_LEFT)
	# #1: Landscape map_bar never overlaps nav or top (even with open drawer)
	hud.wide = true
	hud.root.size = Vector2(936, 432)
	hud._layout()
	ok(hud.map_bar.visible, "landscape map_bar is visible")
	var bar_rect := hud.map_bar.get_global_rect()
	ok(bar_rect.end.y <= hud.nav.position.y, "landscape map_bar ends above nav bar (end.y=%.1f <= %.1f)" % [bar_rect.end.y, hud.nav.position.y])
	hud.show_build()
	hud._layout()
	var bar_open := hud.map_bar.get_global_rect()
	ok(bar_open.end.y <= hud.nav.position.y, "landscape map_bar with drawer ends above nav")
	ok(bar_open.position.x >= hud.top.position.x + hud.top.size.x, "landscape map_bar clears top bar horizontally when drawer open")
	# #2: Landscape disciple sheet keeps pinned compact (only tab rows, ident scrolls in body)
	var d0: int = g.disciples[0].id
	hud.open_disciple(d0)
	eq(hud.pinned.get_child_count(), 1, "landscape disciple sheet pins only tab rows so scroll body has room")
	# Reset back to portrait 432x936 for remaining checks
	hud.wide = false
	hud.root.size = Vector2(432, 936)
	hud.close_sheet()
	hud._layout()
	# #3: Header Back button closes sheet cleanly if all history entries are stale
	hud.open_disciple(d0)
	hud.stores.show("Goods")
	eq(hud._history.size(), 1, "person -> stores pushed 1 history frame")
	var saved_d: Dictionary = g.disciples[0]
	g.disciples.remove_at(0)
	var back_btns: Array[Button] = []
	_all_buttons(hud.sheet, back_btns)
	var header_back: Button = null
	for b: Button in back_btns:
		if b.tooltip_text == "Back": header_back = b
	ok(header_back != null, "header Back button exists when history non-empty")
	if header_back != null: header_back.pressed.emit()
	ok(not hud.sheet.visible, "stale header Back button closes sheet instead of staying dead")
	g.disciples.insert(0, saved_d)
	# #5: Paint -> Floors still renders Mirror toggle so main.mirror is always controllable
	hud.start_paint("slate")
	var fl_texts: Array[String] = []
	_find_texts(hud.place, fl_texts)
	ok("Mirror off" in fl_texts or "Mirror on" in fl_texts, "Paint -> Floors keeps Mirror toggle visible")
	# #7: Touch targets >= 44px across Build, Paint, Placement, and Disciple tabs
	var paint_btns: Array[Button] = []
	_all_buttons(hud.place, paint_btns)
	ok(paint_btns.all(func(b: Button) -> bool: return b.custom_minimum_size.y >= 44), "all Paint bar buttons meet >= 44px height")
	hud.cancel_place()
	hud.show_build()
	var build_btns: Array[Button] = []
	_all_buttons(hud.pinned, build_btns)
	ok(build_btns.all(func(b: Button) -> bool: return b.custom_minimum_size.y >= 44), "all Build category pills meet >= 44px height")
	hud.open_disciple(d0)
	var tab_btns: Array[Button] = []
	_all_buttons(hud.pinned, tab_btns)
	ok(tab_btns.all(func(b: Button) -> bool: return b.custom_minimum_size.y >= 44), "all Disciple tab pills meet >= 44px height")
	hud.start_place("dorm")
	var place_btns: Array[Button] = []
	_all_buttons(hud.place, place_btns)
	ok(place_btns.all(func(b: Button) -> bool: return b.custom_minimum_size.y >= 44), "all Placement bar buttons meet >= 44px height")
	hud.cancel_place()
	# #12: map_bar Qi sight button uses toggle_mode for active gold border
	var sight_btn: Button = hud.map_bar.get_child(0) as Button
	ok(sight_btn != null and sight_btn.toggle_mode, "map_bar Qi sight button uses toggle_mode for active state")
	_cleanup_hud(pack)



func test_the_library_page() -> void:
	var pack := _make_hud()
	var hud: Hud = pack[0]
	var g: Dictionary = pack[3]
	var d: Dictionary = g.disciples[0]
	d.stage = 7
	d.insight = 90.0
	g.rooms.append({"id": 990, "type": "library", "mat": "timber", "done": true, "x": 20, "y": 20, "progress": 1.0, "growth": -1.0, "cool": 0})
	Lore.daily(g)
	eq(g.shelf.filter(func(id: int) -> bool: return g.arts[id].type == "heart").map(func(id: int) -> String: return g.arts[id].el).reduce(func(a: Dictionary, e: String) -> Dictionary: a[e] = true; return a, {}).size(), 5, "the first shelves hold a method for each element")
	for t: String in ["Ours", "Methods", "Schools", "Sects", "Desk"]:
		hud.lore.show(t)
		var texts: Array[String] = []
		_find_texts(hud.body, texts)
		ok(texts.size() > 6, "the library shows %s" % t)
	hud.lore.choose(d, "heart")
	ok(hud.modal.visible, "a method can be chosen")
	hud.close_modal()
	var ids: Array = g.shelf.filter(func(id: int) -> bool: return Lore.problem(g, d, id, "heart") == "")
	if ids: hud.lore._take(d, ids[0], "heart")
	eq(d.heart, ids[0] if ids else -1, "and is followed")
	hud.lore.about(g.arts[g.shelf[0]])
	ok(hud.modal.visible, "a book opens")
	for k: String in Canon.SCHOOLS: ok(Tile.picture("items/" + LorePage.SCHOOL.get(k, "")) != null, "a picture for the school %s" % k)
	hud.lore._read("A book", ItemArt.art(g.arts[g.shelf[0]], 120), [hud.lab("Words")])
	ok(hud.modal != null, "a book can be opened")
	hud.close_modal()
	var long: Array = range(20).map(func(_i: int) -> Dictionary: return g.arts[g.shelf[0]])
	var was: int = hud.body.get_child_count()
	hud.lore._shelf_of("test", long, func(a: Dictionary) -> Control: return hud.lore._book(a, func() -> void: pass))
	eq(hud.body.get_child_count(), was + 2, "a long shelf is one wall of books and a button for the rest")
	hud.close_modal()
	hud.open_disciple(d.id)
	hud._tab = "Gear"
	hud.open_disciple(d.id)
	hud.close_sheet()
	_cleanup_hud(pack)

func test_goods_page() -> void:
	var pack := _make_hud()
	var hud: Hud = pack[0]
	var g: Dictionary = pack[3]
	g.goal = 20
	hud.goods.show()
	var said: Array[String] = []
	_find_texts(hud.body, said)
	ok(said.any(func(t: String) -> bool: return t.contains("Nobody has counted yet")), "a new sect has nothing to tell")
	for i in 60: g.goods.feet = {"all": 100.0, "eat": 30.0, "sleep": 20.0}
	hud._rebuild("")
	said.clear()
	_find_texts(hud.body, said)
	ok(said.any(func(t: String) -> bool: return t.contains("5.0 on their feet")), "then it says how much people walk")
	hud.close_sheet()
	_cleanup_hud(pack)

## The drawing board: everything a thumb does there, in the order it does it.
func test_the_drawing() -> void:
	var pack := _make_hud()
	var hud: Hud = pack[0]
	var g: Dictionary = pack[3]
	var main: Variant = hud.main
	g.goal = 20
	hud.draft.enter()
	ok(hud.draft.on and hud.place.visible, "the drawing board comes out")
	var stock: Dictionary = g.stock.duplicate()
	var s := Precinct.site(g)
	ok(s.has_area(), "there is ground for a court")
	hud.precinct.found("study", s)
	ok(hud.draft.chosen >= 0 and g.courts.is_empty(), "a court is on the paper, not on the ground")
	var id: int = hud.draft.chosen
	for t: String in ["hall", "library"]: ok(not Draft.add_in(g, Draft.VIRTUAL - id, t, "timber").is_empty(), "the %s goes in" % t)
	hud.draft.pick(Draft.items(g)[1].id)
	hud.draft._carry(Draft.items(g)[1])
	ok(main.valley.ghost.has("plan"), "what is drawn can be picked up")
	hud._draw_room(main.valley.ghost)
	ok(hud.draft.chosen == Draft.items(g)[1].id, "and put down")
	hud.start_place("dorm")
	ok(main.valley.ghost.type == "dorm", "a building is drawn with the same gestures")
	hud.cancel_place()
	ok(hud.draft.on and hud.place.visible, "and leads back to the board")
	hud.draft._buildings()
	ok(hud.sheet.visible and not hud.place.visible, "a list takes the board's place")
	hud.draft._courts()
	hud.draft.sheets()
	var said: Array[String] = []
	_find_texts(hud.body, said)
	ok(said.size() > 8, "the order is written down")
	hud.close_sheet()
	for t: String in ["kitchen", "forge"]:
		var p := Sim.suggest(Draft.seen(g), t, "timber")
		Draft.add_room(g, t, "timber", p.x, p.y)
	for k: String in DraftArt.LAYERS:
		hud.draft.layer = k
		hud.draft.bar()
		ok(k == "walk" or not hud.draft.dust().is_empty(), "the layer %s shows something" % k)
	eq(g.stock, stock, "all of it for nothing")
	hud.draft.leave()
	for n: int in [0, 1]:
		g.ways.gate = {} if n == 0 else {"x": 5, "y": 5, "grade": 1}
		hud.start_paint("gate")
		ok(is_instance_valid(hud._note) and hud._note.text.contains("Tap where the gate should stand"), "one chooses the place of the gate oneself")
		hud.cancel_place()
	g.ways.gate = {}
	ok(not hud.draft.on and not hud.place.visible and hud.nav.visible, "the drawing is put away")
	eq(Draft.items(g).size(), 5, "and kept")
	hud.draft.enter()
	hud._open_sheet("other", "Other", func() -> String: return "", func() -> void: pass)
	ok(not hud.draft.on, "another page puts it away as well")
	hud.close_sheet()
	_cleanup_hud(pack)

func test_the_polish_of_1_0_2() -> void:
	var pack := _make_hud()
	var hud: Hud = pack[0]
	var g: Dictionary = pack[3]
	# The rim of a card answers to the finger as well.
	var card := hud._card(hud.lab("A card"), func() -> void: pass)
	card.size = Vector2(300, 60)
	hud.add_child(card)
	card.notification(Container.NOTIFICATION_SORT_CHILDREN)
	var b: Button = card.get_children().filter(func(c: Node) -> bool: return c is Button)[0]
	eq(b.size, card.size, "the whole card can be pressed")
	hud.remove_child(card)
	card.free()
	# A letter of commission does not keep somebody who has left.
	hud.board.draft = {"kind": "duel", "what": 987654, "n": 1, "pay": 2, "item": {}}
	for k: String in Board.KINDS:
		if Board.KINDS[k].ask != "person": continue
		hud.board.compose(-1, k)
		hud.board.draft.what = 987654
		hud._fill() if hud.has_method("_fill") else hud.board._compose_body()
		ok(hud.board._choices(k).any(func(c: Array) -> bool: return c[0] == hud.board.draft.what), "%s names somebody who is here" % k)
	hud.close_sheet()
	# Those who fell have their place among the masters.
	g.line = [{"name": "Yun Test", "look": g.me.look, "law": "", "from": 0, "to": 10, "how": "fell", "age": 40}, {"name": "Yun Next", "look": g.me.look, "law": "", "from": 10, "to": 20, "how": "up", "age": 90}]
	hud.me.tab = "Memory"
	hud.me.show()
	var said: Array[String] = []
	_find_texts(hud, said)
	ok(said.any(func(t: String) -> bool: return t.contains("Yun Test")), "the fallen master is remembered")
	hud.close_sheet()
	g.plan = Combat.PLANS.keys()[0]
	ok(not Combat.sign_text(g).contains("{"), "the signs before a raid are written out")
	_cleanup_hud(pack)

## The desk: its five tabs, the way back to the tab one came from, and every page there is to open.
func test_desk_and_every_page_from_it() -> void:
	var pack := _make_hud()
	var hud: Hud = pack[0]
	var g: Dictionary = pack[3]
	g.goal = 20
	Deeds.fill(g)
	g.tray.on = true
	g.event = {"id": "rain"}
	Tray.lay(g)
	for t: String in DeskPage.TABS:
		hud.desk.show(t)
		eq(hud._sheet_kind, "desk", "the desk opens at " + t)
		var said: Array[String] = []
		_find_texts(hud.sheet, said)
		ok(said.size() > 6, "and has something on it: " + t)
	hud.desk.show()
	eq(hud.desk.tab, "Letters", "with a letter waiting the desk opens there")
	hud.close_sheet()
	hud.desk.show("Pages")
	hud.show_people()
	hud.close_sheet()
	hud.desk.show("Pages")
	hud.index.open("stores")
	ok(hud.back() and hud._sheet_kind == "desk" and hud.desk.tab == "Pages", "Back from a page leads to the overview")
	for k: String in Index.LIST: Index.turn_up(g, k)
	hud.close_sheet()
	hud.desk.show("Pages")
	hud.index.enter("guard")
	ok(hud.sheet.find_child("Strip", true, false) != null, "a page shows the others about the same thing")
	hud.index.open("charts")
	hud.index.open("flags")
	ok(hud.back() and hud._sheet_kind == "desk", "and going along them is not a step further in")
	for k: String in Index.LIST:
		# These take over the whole screen, or need the way there first.
		if k in ["draft", "updates", "roam"]: continue
		hud.close_modal()
		hud.close_sheet()
		hud.index.open(k)
		ok(hud.sheet.visible or hud.modal != null, "a page opens: " + k)
		ok(k in g.index.used, "and is remembered: " + k)
	hud.close_modal()
	hud.close_sheet()
	_cleanup_hud(pack)

## Lists of people were drawn for a dozen. They have to stay short for a hundred.
func test_a_large_sect_fits_on_a_page() -> void:
	var main: Node = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	var g: Dictionary = Sim.new_game(7, "Test")
	g.goal = 12
	for i in 60: g.disciples.append(Person.create(g, Vector2(30, 30)))
	main._open(g)
	main.playing = true
	var h: Hud = main.hud
	h.enter_game()
	h.close_modal()
	h.battle.show("Places")
	var out: Array[Button] = []
	_all_buttons(h.body, out)
	eq(out.size(), 17, "sixteen faces and a way to the rest")
	var more: Array = out.filter(func(b: Button) -> bool: return b.text.begins_with("Show more"))
	eq(more.size(), 1, "the rest can be asked for")
	if more:
		more[0].pressed.emit()
		var then: Array[Button] = []
		_all_buttons(h.body, then)
		ok(then.size() > out.size() + 20, "and comes")
	h.close_sheet()
	ok(h._few.is_empty(), "the next look starts short again")
	# Whoever cannot go stands behind those who can, with the reason.
	var picked := []
	var c := h.choose_from("t", picked, func(d: Dictionary) -> String: return "Ill" if d.id == g.disciples[0].id else "", func(d: Dictionary) -> int: return d.id, func(d: Dictionary) -> void: picked.append(d.id))
	eq([c.get_child(0).get_child_count(), c.get_child_count()], [8, 2], "eight faces and a button")
	var first: Array[Button] = []
	_all_buttons(c.get_child(0).get_child(0), first)
	first[0].pressed.emit()
	eq(picked, [g.disciples.map(func(d: Dictionary) -> int: return d.id).max()], "the best stands first, and answers")
	c.free()
	for t: String in BattlePage.TABS:
		h.battle.show(t)
		ok(h.body.get_child_count() > 1, "the battle page has something under " + t)
	main.free()

## This is not a game made of text: every page has a face, and every picture named for one is there.
func test_pages_have_faces() -> void:
	for k: String in Index.LIST.keys() + Index.GROUPS.keys():
		ok(Tile.PAGE.has(k), "a face for " + k)
	for p: String in Tile.PAGE.values() + Tile.WORK.values():
		if p.begins_with("icon/"): ok(p.get_slice("/", 1) in Icon.KINDS, p)
		elif p.begins_with("room/"): ok(Data.ROOMS.has(p.get_slice("/", 1)), p)
		elif "/" in p: ok(Tile.picture(p) != null, p)
		else: ok(p in Icon.KINDS, p)
	for k: String in Brain.DOING: ok(Tile.WORK.has(k) or Callings.KINDS.has(k), "a sign for " + k)
	for j: String in Halls.JOBS:
		var t := HallsPage.job(j)
		ok(t.paint.is_valid(), "a picture for the post of " + j)
		t.free()

func finger(main: Node, down: bool, p: Vector2) -> void:
	var e := InputEventScreenTouch.new()
	e.pressed = down
	e.position = p
	main._input(e)

## A finger that rests on somebody lifts them, carries them, and sets them down at work.
func test_the_hand() -> void:
	var main: Node = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	var g: Dictionary = Sim.new_game(7, "Test")
	for d: Dictionary in g.disciples:
		d.task = {}
		d.food = 95.0
		d.rest = 95.0
		d.loyal = 95.0
		d.mood = 90.0
	g.event = {}
	main._open(g)
	main.playing = true
	main.hud.enter_game()
	main.hud.close_modal()
	var palm: Palm = main.palm
	var d: Dictionary = g.disciples[1]
	main.cam.zoom = Vector2.ONE
	main.valley.refresh(0.0, false)
	main.cam.position = main.valley.figs["d%d" % d.id].position
	main.cam.force_update_scroll()
	var over: Callable = func() -> Vector2: return main.get_viewport().get_canvas_transform() * (main.valley.figs["d%d" % d.id].position - Vector2(0, 28))
	var p: Vector2 = over.call()
	ok(palm.able(), "the hand is free")
	finger(main, true, p)
	palm.tick(0.02, main._touch, main._moved, main._down_at)
	ok(palm.d.is_empty(), "a short touch lifts nobody")
	palm.tick(0.02, main._touch, main._moved, main._down_at - 400)
	ok(not palm.d.is_empty(), "a finger that rests does")
	d = palm.d
	eq(main.hud.nav.modulate.a, 0.0, "the bars make room")
	ok(palm.known, "and nobody has to be shown again")
	for i in 20: palm.tick(0.05, main._touch, main._moved, main._down_at)
	ok(palm.aim.has("o"), "something lies under them")
	g.event = {"id": "x"}
	main.hud._hold = 0.0
	ok(not main.hud.modal, "no letter is opened meanwhile")
	g.event = {}
	var tree: Dictionary = {}
	for n: Dictionary in g.nodes:
		if n.kind == "tree" and n.regrow <= g.time and main.valley.node_at(Vector2i(n.x, n.y)) == n and World.reachable(g, n.x, n.y): tree = n
	palm.aim = palm.under(Art.iso(Vector2(tree.x + 0.5, tree.y + 0.5)))
	eq(palm.aim.o.kind, "gather", "a tree under them is to be cut")
	d.refused = 0
	finger(main, false, p)
	ok(palm.d.is_empty(), "the hand is empty again")
	eq(main.hud.nav.modulate.a, 1.0, "and the bars are back")
	ok(palm.react.has(d.id), "they bow, or shake their head")
	eq(palm.react[d.id][0], d.has("led"), "and do as they showed")
	# From far off a finger is as wide as ever.
	eq(main.reach(34.0), 34.0, "near by, a finger has to be on them")
	main.cam.zoom = Vector2(0.3, 0.3)
	ok(main.reach(34.0) * 0.3 > 25.0, "from far off, close is close enough")
	main.cam.zoom = Vector2.ONE
	palm.drawn = false
	# A stroke over the land.
	var by := Art.iso(Vector2(tree.x + 0.5, tree.y + 0.5)) - Vector2(0, 14)
	palm._begin(by)
	ok(palm.picked.get("nodes", {}).has(tree.id), "a finger that rests on a tree begins to draw")
	for i in 25: palm.stroke.append(by + Vector2(0, -170) + Vector2.from_angle(PI / 2 + i * TAU / 24) * 170)
	ok(palm._ring(), "a ring is a ring")
	palm._finish()
	ok(Hand.marks(g).size() > 1, "and means every tree in it (%d)" % Hand.marks(g).size())
	ok(palm.picked.is_empty(), "then the finger is free")
	ok(palm.drawn, "and the finger is not shown again")
	main.valley.over.queue_redraw()
	var many: int = Hand.marks(g).size()
	var one: Dictionary = Crowd.node(g, Hand.marks(g).keys()[0])
	palm._begin(Art.iso(Vector2(one.x + 0.5, one.y + 0.5)) - Vector2(0, 14))
	ok(palm.picked.off, "a stroke that begins on a sign takes signs away")
	palm._finish()
	ok(Hand.marks(g).size() < many, "and does")
	for x: Node in main.hud.toasts.get_children():
		main.hud.toasts.remove_child(x)
		x.queue_free()
	main.hud.news({"text": "Something good has come to them after a very long time of waiting, and everybody has heard about it by now.", "tone": "good", "who": d.id})
	ok(palm.notes.has(d.id), "news is seen over the head of whoever it is about")
	var strip: Control = main.hud.toasts.get_child(0)
	ok(strip.get_combined_minimum_size().y <= 52, "and takes one line (%d)" % strip.get_combined_minimum_size().y)
	main.hud.news({"text": "Rain", "tone": "bad", "who": -1})
	eq(main.hud.toasts.get_child_count(), 2, "news about nobody is plain")
	main.tool = "path"
	ok(not palm.able(), "whoever draws a road picks nobody up")
	main.tool = ""
	main.free()

## On the desk one chooses between pictures, and is asked before it counts.
func test_the_desk_is_pictures() -> void:
	var main: Node = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	var g: Dictionary = Sim.new_game(7, "Test")
	g.goal = 3
	main._open(g)
	main.hud.enter_game()
	main.hud.close_modal()
	g.event = {}
	var hud: Hud = main.hud
	for s in 5:
		g.time = s * Data.SEASON_DAYS * Data.DAY + 10
		hud.desk.show("Today")
		ok(ResourceLoader.exists("res://art/pictures/trees/%s.png" % ["cherry", "pine", "wisteria", "maple", "pine-snow"][s]), "a tree for every season")
	for k: String in Deeds.LIST.keys() + Deeds.BOONS.keys() + Quest.KINDS.keys():
		ok(DeskPage.PIC.has(k) and Tile.picture(DeskPage.PIC.get(k, "")) != null, "a picture for %s" % k)
	g.quest.now = {}
	g.quest.offers = [{"kind": "trips", "n": 3, "gift": "stones"}, {"kind": "brew", "n": 6, "gift": "herbs"}, {"kind": "rise", "n": 4, "gift": "wisdom"}]
	var asked := [0]
	hud.desk._offer("trips", "See the world", "Bring 3 parties home", "Swear it", func() -> void: asked[0] += 1)
	ok(hud.modal != null and asked[0] == 0, "nothing is sworn by a touch")
	hud.close_modal()
	g.deeds.luck = [["grow", "stones", "past"]]
	hud.desk.show("Today")
	eq(g.deeds.luck.size(), 1, "nor any fortune taken")
	var line: Control = hud.brief(Icon.make("log", 24), "A long line about something that happened a while ago and matters little now.", "good", "It was settled.")
	hud.body.add_child(line)
	ok(line.get_combined_minimum_size().y <= 56, "news takes one line (%d)" % line.get_combined_minimum_size().y)
	main.free()

## Charts are drawings: a touch opens one, and only the button inside takes or lays it.
func test_charts_are_drawn() -> void:
	var main: Node = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	var g: Dictionary = Sim.new_game(7, "Test")
	main._open(g)
	main.hud.enter_game()
	main.hud.close_modal()
	g.event = {}
	var hud: Hud = main.hud
	for k: String in Charts.KINDS:
		if k != "plain": g.charts.known.append(Charts.copy(g, k))
	g.charts.offers = [{"id": 5, "way": "trip", "picks": [Charts.copy(g, "mist"), Charts.copy(g, "stars"), Charts.copy(g, "void")]}]
	hud.charts.show()
	var most := 0.0
	for c: Dictionary in g.charts.known:
		var t: Control = hud.charts._tile(c, func() -> void: pass)
		hud.body.add_child(t)
		most = maxf(most, t.get_combined_minimum_size().x)
	ok(most <= 128, "three stand side by side on a phone (%d)" % most)
	hud.charts._open(g.charts.known[-1], [])
	ok(hud.modal != null and g.charts.offers.size() == 1, "a touch only looks")
	hud.close_modal()
	for k: String in Charts.WAYS:
		ok(Tile.picture(ChartsPage.WAY.get(k, "")) != null, "a picture for %s" % k)
		hud.charts._way(k)
		ok(hud.modal != null, "and something to read about it")
		hud.close_modal()
	main.free()

## The plan for a fight is made with plates and faces.
func test_the_battle_plan_is_pictures() -> void:
	var pack := _make_hud()
	var hud: Hud = pack[0]
	var g: Dictionary = pack[3]
	var b: Dictionary = g.battle
	hud.battle.show("Formations")
	var k: String = b.known.keys()[0]
	b.choose = ""
	hud.battle._look(k)
	ok(hud.modal != null and b.choose == "", "a formation is looked at before it is chosen")
	hud.close_modal()
	for x: String in Forms.LIST:
		if not b.known.has(x) and b.books.size() < 2: b.books[x] = 1.0
	var held: Array = b.books.keys()
	if held.size() > 1:
		b.book = held[0]
		hud.battle._look(held[1])
		eq(b.book, held[0], "a manual too")
		hud.close_modal()
	hud.battle.show("Formations")
	hud.battle.show("Places")
	var d: Dictionary = g.disciples[0]
	hud.body.add_child(hud.battle._place(d))
	eq(Battle.station(g, d), "", "nobody is sent anywhere by being shown")
	hud.close_sheet()
	_cleanup_hud(pack)

## Below the map the world is faces, doors and places.
func test_the_world_is_pictures() -> void:
	for k: String in Nine.AFFAIRS: ok(Tile.picture(NinePage.PIC.get(k, "")) != null, "a picture for %s" % k)
	for k: String in Afoot.KINDS: ok(Tile.picture(AfootPage.PIC.get(k, "")) != null, "a picture for %s on the road" % k)
	var pack := _make_hud()
	var hud: Hud = pack[0]
	var g: Dictionary = pack[3]
	g.goal = 30
	var s: Dictionary = g.region.sites[0]
	var trip := {"party": g.disciples.slice(0, 2), "stage": "back", "own": false, "at": g.time + 60}
	var c := hud._trip(trip, s, "They are on the way home.")
	var into := VBoxContainer.new()
	hud.root.add_child(into)
	into.add_child(c)
	ok(c.get_combined_minimum_size().y <= 60, "a party takes one line (%d)" % c.get_combined_minimum_size().y)
	hud._doors(into)
	ok(into.get_child(-1).get_child_count() >= 5, "doors to the other pages of the world")
	_cleanup_hud(pack)

## The street is a row of signs: the shops, the plots still free, the faces of those who ask.
func test_the_market_street_is_pictures() -> void:
	var pack := _make_hud()
	var hud: Hud = pack[0]
	var g: Dictionary = pack[3]
	Mart.fresh(g)
	var m: Dictionary = g.mart
	m.shops = [Mart._make(g, "inn"), Mart._make(g, "tea")]
	m.asks = [Mart._make(g, "grain")]
	hud._open_sheet("mart", "Market street", func() -> String: return "", func() -> void: hud.mart._shops())
	var all: Array[Button] = []
	_all_buttons(hud.body, all)
	var said := all.map(func(b: Button) -> String: return b.get_meta("says", ""))
	eq(said.filter(func(t: String) -> bool: return t in ["Inn", "Tea house", "Rice shop"]).size(), 3, "two shops and one who asks")
	eq(said.count("Free plot"), Mart.plots(g) - 2, "the plots still free")
	hud.mart._own()
	all.clear()
	_all_buttons(hud.modal, all)
	ok(all.filter(func(b: Button) -> bool: return b.has_meta("says")).size() == MartLore.TRADES.size(), "every kind of shop has a sign")
	hud.mart._plan("smith")
	ok(hud.modal != null, "what it is good for, before anybody is named")
	hud.close_modal()
	_cleanup_hud(pack)

## What waits is a row of small pictures; news about people is mostly a star.
func test_matters_and_news() -> void:
	var list := [["A is ready", 4], ["A stands at a fork", 4], ["A chart is worn", -21], ["Nobody is set to refine pills", -1], ["Not enough wood", -1], ["x", -8], ["y", -20], ["z", -25]]
	var all := Matters.heaps(list)
	eq([all[0][0], all[0][1].size(), all[2][0], all[3][0]], ["who4", 2, "people", "build"], "matters of one person lie together")
	for k: int in Matters.PAGE: ok(Tile.PAGE.has(Matters.PAGE[k]), "a picture for %s" % Matters.PAGE[k])
	eq(Matters._plain("On the road, 12 hours"), Matters._plain("On the road, 9 hours"), "an hour less is not news")
	var pack := _make_hud()
	var hud: Hud = pack[0]
	var g: Dictionary = pack[3]
	var row := HBoxContainer.new()
	hud.root.add_child(row)
	hud.matters.fill(row, list)
	eq(row.get_child_count(), Matters.MOST, "never more than a hand full")
	ok(row.get_combined_minimum_size().x < 300 and row.get_combined_minimum_size().y < 60, "in one line (%s)" % row.get_combined_minimum_size())
	hud.matters.fill(row, [])
	var id := "build/Not enough wood"
	eq(hud.matters.known[id], float(g.time), "what is settled is remembered with its hour")
	hud.matters.fill(row, list)
	eq(hud.matters.known[id], INF, "back at once, it is the same matter")
	hud.matters.fill(row, [])
	g.time += Data.DAY * 2
	var said := func() -> int: return hud.root.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.text == "Not enough wood").size()
	var before: int = said.call()
	hud.matters.fill(row, list.slice(4, 5))
	ok(said.call() > before, "days later it is said again")
	eq(Look.tone("small"), Look.tone("good"), "a small joy is a joy")
	g.disciples[1].name = "Lin Yue"
	Sim.say(g, "small", "small", g.disciples[1].id)
	ok(Steward.news(g, -1).all(func(l: Dictionary) -> bool: return l.tone != "small"), "and no matter for the morning report")
	_cleanup_hud(pack)

## The long way to the next realm is a face and a bar that fills.
func test_the_goal_shows_the_way() -> void:
	var main: Node = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	var g: Dictionary = Sim.new_game(7, "Test")
	g.goal = 9
	main._open(g)
	main.hud.enter_game()
	main.hud._goal_open = true
	main.hud._build_top()
	var strip: Control = main.hud.top.get_child(-1)
	var bars := strip.find_children("*", "ProgressBar", true, false)
	eq(bars.size(), 1, "one bar")
	var on: Array = strip.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.tooltip_text == "Show me")
	ok(on.size() >= 1, "and an arrow to where it goes on")
	for b: Button in on: ok(b.custom_minimum_size.x >= 44 and b.custom_minimum_size.y >= 44, "wide enough for a thumb")
	main.free()

## In the great hall one points at faces and pictures.
func test_the_great_hall_is_pictures() -> void:
	var main: Node = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	var g: Dictionary = Sim.new_game(7, "Test")
	main._open(g)
	main.hud.enter_game()
	var c := World.center(g)
	g.rooms.append({"id": 9998, "type": "great", "mat": "timber", "x": c.x, "y": c.y, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0, "grade": 1})
	for i in 30: g.disciples.append(Person.create(g, Vector2(c)))
	Person.change_bond(g, g.disciples[0], g.disciples[1], -60)
	g.time = 10 * Data.HOUR + Data.DAY * 9
	var page: CourtPage = main.hud.court if "court" in main.hud else CourtPage.new()
	page.h = main.hud
	page.show()
	for k: String in Court.KINDS:
		ok(Tile.picture(CourtPage.PIC[k]) != null, "a picture for %s" % k)
		page.kind = k
		main.hud.redo()
		ok(main.hud.body.find_children("*", "Button", true, false).size() < 24, "%s: no wall of buttons" % k)
	for k: String in Court.RULES: ok(Tile.picture(CourtPage.PIC[k]) != null, "a picture for %s" % k)
	page.kind = "praise"
	main.hud.redo()
	ok(main.hud.body.find_children("*", "Portrait", true, false).size() >= 8 or main.hud.body.get_child_count() > 3, "faces to praise")
	page.who = g.disciples[3].id
	ok(Court.begin(g, "praise", page.who), "and one is called")
	main.hud.redo()
	main.free()

## Whom to choose is a row of faces, never a wall of names, however large the sect.
func test_faces_to_choose_from() -> void:
	var pack := _make_hud()
	var hud: Hud = pack[0]
	var g: Dictionary = pack[3]
	for i in 60: g.disciples.append(Person.create(g, Vector2(World.center(g))))
	var picked := []
	var row: Control = hud.faces("t", g.disciples, func(d: Dictionary) -> bool: return picked.has(d.id), func(d: Dictionary) -> void: picked.append(d.id), func(d: Dictionary) -> String: return "Strength %d" % Person.might(d))
	hud.root.add_child(row)
	eq(row.get_child(0).get_child_count(), 8, "eight faces")
	eq(row.get_child_count(), 2, "and a way to the others")
	var b: Button = row.get_child(0).get_child(2).find_children("*", "Button", true, false)[0]
	b.pressed.emit()
	eq(picked, [g.disciples[2].id], "a tap chooses whom it shows")
	eq(hud.faces("u", g.disciples, func(_d: Dictionary) -> bool: return false, func(_d: Dictionary) -> void: pass, Callable(), 8, true).get_child_count(), 1, "or only the best are shown")
	for k: String in Peak.LEANS: ok(Tile.picture(PeakPage.PIC[k]) != null, "a picture for %s" % k)
	for j: String in Outer.JOBS: ok(Tile.picture(OuterPage.PIC[j]) != null, "a picture for %s" % j)
	_cleanup_hud(pack)

## Under the great formation sit whoever we point at.
func test_faces_hold_the_formation() -> void:
	var main: Node = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	var g: Dictionary = Sim.new_game(7, "Test")
	main._open(g)
	main.hud.enter_game()
	var c := World.center(g)
	g.rooms.append({"id": 9998, "type": "great", "mat": "timber", "x": c.x, "y": c.y, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0, "grade": 1})
	for i in 30: g.disciples.append(Person.create(g, Vector2(c)))
	for k: String in ["spirit", "stone"]: g.stock[k] = 300
	ok(Aegis.lay(g), "the heart is laid")
	main.hud.aegis.show()
	var faces: Array = main.hud.body.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return g.disciples.any(func(d: Dictionary) -> bool: return b.get_meta("says", "") == Lives.short(d)))
	eq(faces.size(), 8, "eight to choose from")
	faces[0].pressed.emit()
	eq(g.battle.stations.values().count("heart"), 1, "a tap sets one under the hall")
	main.free()

## What happens is seen in the valley, and answered there with the hand or on a board of pictures.
func test_scenes_in_the_valley() -> void:
	var main: Node = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	var g: Dictionary = Sim.new_game(7, "Test")
	main._open(g)
	main.hud.enter_game()
	main.playing = true
	g.tray = Tray.fresh()
	Tray.begin(g)
	g.event = {"id": "quarrel", "who": g.disciples[0].id, "other": g.disciples[1].id}
	Tray.lay(g, true)
	var s: Dictionary = g.scenes[-1]
	eq(s.kind, "pair", "two who quarrel are a scene")
	main.scenes.open(s)
	ok(main.hud.modal != null and main.hud.modal.has_meta("valley"), "it opens on a board under the valley")
	eq(main.hud.modal.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.has_meta("says")).size(), Events.view(g).options.size(), "every answer is a picture")
	Tray.lay(g)
	main.hud.close_modal()
	ok(not Scenes.find(g, s.sid).is_empty(), "laid back, it goes on")
	ok(Scenes.letter(g, s.sid).get("small", false), "and is still a small matter")
	main.scenes.open(s)
	main.scenes.answer(0)
	ok(Scenes.find(g, s.sid).is_empty() and g.event.is_empty() and main.hud.modal == null, "an answer ends it")
	g.event = {"id": "refugees"}
	Tray.lay(g)
	s = g.scenes[-1]
	eq(s.kind, "gate", "strangers wait at the gate")
	for u: Dictionary in s.guests: u.path = []; u.pos = Vector2(s.at)
	main.valley.tick(0.02) if main.valley.has_method("tick") else main._process(0.02)
	var f: Node2D = main.valley.figs["g%d" % s.guests[0].id]
	ok(main.scenes.lift(f.position - Vector2(0, 28)), "a finger that rests on one takes them by the sleeve")
	ok(main.palm.busy(), "and the hand is busy")
	main.scenes.at = Art.iso(Vector2(World.center(g)))
	main.scenes.goal = Scenes.lead(g, s, Vector2(World.center(g)))
	eq(main.scenes.goal.way, 1, "by the hall means in")
	main.palm.release()
	ok(main.scenes.held.is_empty() and Scenes.find(g, s.sid).is_empty(), "set down, they have their answer")
	for x: Array in ScenePlay.SIGNS: ok(Tile.picture(x[1]) != null, "a picture for %s" % x[0])
	main.free()

## A battle by touch, and the big moments by hand.
func test_the_baton() -> void:
	var main: Node = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	var g: Dictionary = Sim.new_game(7, "Test")
	main._open(g)
	main.hud.enter_game()
	main.playing = true
	var c := Vector2(World.center(g))
	while g.disciples.size() < 8: g.disciples.append(Person.create(g, c))
	for d: Dictionary in g.disciples: d.merge({"hp": 9999.0, "food": 90.0, "rest": 90.0, "pos": c + Vector2(d.id % 3, d.id % 2)}, true); d.prio.guard = 3
	g.raid_kind = "rival"; g.raid_sect = "iron"; g.raids = 4; g.band = {"kind": "rival", "seen": true, "next": 0, "waves": 0}
	Battle.prepare(g); Battle.begin(g); Combat._spawn(g, "rival")
	g.raiding = true
	for i in 40: Sim.step(g)
	g.event = {}
	main.hud.close_modal()
	main._process(0.02)
	main.cam.position = Art.iso(c)
	main.cam.force_update_scroll()
	var baton: BatonPlay = main.baton
	ok(baton.on(), "the baton is at hand")
	var d: Dictionary = g.disciples.filter(func(x: Dictionary) -> bool: return Baton.fights(g, x))[0]
	var seen := func(id: String) -> Vector2: return main.get_viewport().get_canvas_transform() * (main.valley.figs[id].position - Vector2(0, 28))
	baton.down(seen.call("d%d" % d.id))
	ok(not baton.who.is_empty(), "a finger on one of ours")
	var e: Dictionary = g.enemies[0]
	ok(baton.move(seen.call("e%d" % e.id)) or baton.from.distance_to(baton.now) <= 10, "a pull is not a look around")
	baton.mode = "pull"
	ok(baton.slow(), "the world waits for a hand")
	var foe := baton.enemy_at(baton.now)
	baton.release()
	ok(foe.is_empty() or Baton.told(g)[0].foe == foe.id, "the team goes for whom it was pulled onto")
	ok(not baton.busy(), "and the hand is free")
	baton.arm()
	baton.down(Vector2(100, 100))
	for i in 30: baton.move(Vector2(100 + i * 8, 100 + i))
	eq(baton.mode, "sign", "a sign is drawn")
	baton.release()
	ok(g.battle.used and g.battle.act == "sword", "a straight one is the sword")
	# The weapon seals.
	main.hud.battle._sig = ""
	main.hud.battle.refresh()
	var seals: Array = main.hud.orders.find_children("*", "Control", true, false).filter(func(x: Node) -> bool: return x is ClashBar.Seal_)
	eq(seals.size(), Clash.ours(g).size(), "a seal for every family of ours")
	if seals:
		var fam: String = seals[0].fam
		Clash.state(g).us[fam] = 1.0
		var press := InputEventMouseButton.new()
		press.button_index = MOUSE_BUTTON_LEFT
		press.pressed = true
		seals[0]._gui_input(press)
		press.pressed = false
		seals[0]._gui_input(press)
		eq(Clash.state(g).us[fam], 0.0, "a touch makes the move")
	# What can be done, as round pictures.
	var page: BattlePage = main.hud.battle
	var rounds := func() -> Array:
		page._sig = ""
		page.refresh()
		return main.hud.orders.find_children("*", "Control", true, false).filter(func(x: Node) -> bool: return x is PowerSeal)
	g.four.seals = {"dragon": 1} if g.four.seals is Dictionary else ["dragon"]
	var all: Array = rounds.call()
	ok(all.size() > 1, "round seals on the bar")
	for x: PowerSeal in all: ok(x._tex != null and x.x.name != "", "%s has a picture and a name" % x.id)
	var words: Array = main.hud.orders.find_children("*", "Button", true, false).filter(func(x: Node) -> bool: return x is Button and x.text != "")
	ok(words.is_empty(), "and no buttons to read: %s" % str(words.map(func(x: Button) -> String: return x.text)))
	var dear: Array = all.filter(func(x: PowerSeal) -> bool: return x.x.get("careful", false) and x.x.get("off", "") == "")
	if dear:
		dear[0].press()
		eq(page.armed, dear[0].id, "what is dear asks once more")
		ok(page.said.wait, "and says what it does")
	page.full = true
	page.forget()
	ok(rounds.call().size() >= all.size(), "more of them on request")
	page.full = false
	g.enemies.clear()
	g.raiding = false
	# A weapon with a name.
	g.event = {}
	ok(Hunt.start(g, "", "keeper"), "a rumour")
	main.hud._show_event()
	ok(main.hud.modal != null, "is told")
	g.event = {}
	main.hud.close_modal()
	main.hud.seek.open()
	ok(main.hud.modal != null, "and can be looked at")
	main.hud.close_modal()
	g.seek.now = {}
	# Iron and lightning.
	var got := []
	main.hands.iron(Tile.picture("items/bell"), func(s: float) -> void: got.append(s))
	for b: float in main.hands.beats.duplicate():
		main.hands.t = b
		main.hands.tap()
	main.hands.tick(1.0)
	eq(got, [1.0], "five true blows")
	ok(main.hud.modal == null, "and the anvil is left")
	main.hands.bolt(3, func() -> Vector2: return Vector2(200, 200), func(s: float) -> void: got.append(s))
	main.hands.tick(5.0)
	eq(got[-1], 0.0, "whoever does nothing catches nothing")
	_forge_it(main, g, c)
	g.rooms.append({"id": 9998, "type": "bell", "mat": "timber", "x": int(c.x), "y": int(c.y) + 4, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0, "grade": 1})
	for x: Dictionary in g.disciples: x.task = {}
	main.hands.bell()
	main.hands._hold = true
	main.hands.pulled = 0.2
	main.hands._swing()
	ok(not g.has("rung"), "a short pull is no stroke")
	main.hands._hold = true
	main.hands.pulled = 0.9
	main.hands._swing()
	eq(g.get("rung", -1), g.time, "a long one is")
	main.hands.tick(2.0)
	ok(main.hud.modal == null, "and then the bell is left alone")
	# The long road: several goals, one of them chosen, and a burden that stands in the valley.
	g.goal = 12
	g.erase("paths")
	Goals.fit(g)
	main.hud._goal_open = true
	main.hud._build_top()
	main.hud._to("page:goals")
	eq(main.hud._sheet_kind, "goals", "the long road has its page")
	main.hud.long_road._look(Goals.all_open(g)[1])
	ok(main.hud.modal != null, "a goal opens when it is touched")
	Goals.point(g, Goals.all_open(g)[1])
	main.hud._build_top()
	eq(Goals.lead(g), Goals.all_open(g)[1], "the chosen one leads")
	g.stock.herbs = 999
	for k: String in Burden.LIST:
		Burden.begin(g, k)
		main.scenes.open(main.scenes._burden()[0])
		ok(main.hud.modal != null, "%s has its board" % k)
	main.hud.close_modal()
	g.burden.now = {}
	main.hud.long_road.show()
	main.hud.long_road.burden()
	ok(main.hud.modal == null, "nothing weighs, nothing opens")
	# The people near the master.
	main.hud.close_sheet()
	g.event = {}
	var near: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not Myself.is_me(d) and not Cast.pupil(g, d))
	for x: Dictionary in g.disciples: if Cast.of(g, x).eye: Cast.watch(g, x)
	Cast.watch(g, near[0])
	Cast.watch(g, near[1])
	var race := Rivalry.start(g, near[0], near[1])
	main.hud.near_bar.refresh([])
	eq(main.hud.near_bar.get_child_count(), Cast.circle(g).size(), "each of them has a face in the valley")
	var at: int = Cast.circle(g).map(func(d: Dictionary) -> int: return d.id).find(near[0].id)
	main.valley.selected = -1
	(main.hud.near_bar.get_child(at) as Button).pressed.emit()
	eq(main.valley.selected, near[0].id, "a touch goes to them")
	(main.hud.near_bar.get_child(at) as Button).pressed.emit()
	eq(main.hud._sheet_kind, "person", "a second one opens their page")
	main.hud.cast.show()
	eq(main.hud._sheet_kind, "cast", "people you know have their page")
	main.hud.cast.rivals(race)
	ok(main.hud.modal != null, "two rivals can be looked at")
	main.hud.close_modal()
	main.free()

## A weapon from the bellows to somebody's hands, with a finger.
func _forge_it(main: Node, g: Dictionary, c: Vector2) -> void:
	var hands: HandsPlay = main.hands
	if not Halls.has_room(g, "forge"): g.rooms.append({"id": 9997, "type": "forge", "mat": "timber", "x": int(c.x) + 4, "y": int(c.y) + 4, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0, "grade": 1})
	for k: String in ["ore", "wood", "spirit"]: g.stock[k] = 300
	g.arms.stuff = {"meteor": 2}
	g.smithy.day = -1
	var d: Dictionary = g.disciples[2]
	main.hud.anvil.show(d.id)
	eq(main.hud._sheet_kind, "anvil", "the anvil has its page")
	eq(main.hud.anvil.p.who, d.id, "and knows whom it is for")
	main.hud.anvil.p.kind = "axe"
	main.hud.anvil.p.stuff = "meteor"
	main.hud.anvil.begin()
	eq(hands.kind, "bellows", "first the fire")
	for i in 400:
		if hands.kind != "bellows": break
		hands._hold = hands.heat < hands.right()
		hands.tick(0.02)
	eq(hands.kind, "iron", "then the iron")
	for b: float in hands.beats.duplicate():
		hands.t = b
		hands.tap()
	hands.tick(1.0)
	eq(hands.kind, "water", "then the water")
	ok(g.smithy.day < 0 and g.stock.ore == 300, "nothing is spent before it is done")
	hands.t = HandsPlay.COOL * 0.5
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	hands._input(e)
	for i in 3:
		if main.hud.modal == hands.pad and hands.kind == "bolt": hands.tick(5.0)
	eq(g.stock.ore, 300 - Smithy.COST.ore, "now it is paid for")
	var it: Dictionary = {}
	for x: Dictionary in Items.all_of(d) + g.vault: if x.get("hand", false): it = x
	ok(it and it.kind == "axe" and it.stuff == "meteor" and it.water == 1, "and somebody has an axe (%s)" % [it.get("name", "")])
	ok(main.hud.modal != null, "everybody looks at it")
	main.hud.close_modal()
	# A great one has to come through the storm.
	var big := Items.make(g, "weapon", "sword", 4, "", 3, "metal")
	big.water = 0
	main.hud.anvil._bolts(big, d.id, [])
	for i in 3:
		eq(hands.kind, "bolt", "bolt %d" % (i + 1))
		hands.tick(5.0)
	eq(big.tier, 3, "whoever stands there and does nothing loses by it")
	main.hud.close_modal()
	d.gear.weapon = Items.make(g, "weapon", "sword", 2, "", 2, "metal")
	d.arms.sword = 60.0
	d.gear.weapon.held = [d.id, 20]
	main.hud._tab = "Gear"
	main.hud.open_disciple(d.id)
	var tie := _find_button(main.hud.body, "Bind the two to each other 结契")
	ok(tie != null and not tie.disabled, "the two can be bound")
	if tie: tie.pressed.emit()
	ok(not Pact.of(d).is_empty(), "and are")
	main.hud.close_sheet()
	main.hud.close_modal()

## A new sect may stand in the world an old one left behind: chosen by faces, and played from the first touch.
func test_another_life_is_founded() -> void:
	var main: Node = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	var was := Cycle.path
	Cycle.path = "user://wills_page.save"
	DirAccess.remove_absolute(Cycle.path)
	var old: Dictionary = Sim.new_game(7, "Old Pine")
	main._open(old)
	var hud: Hud = main.hud
	hud._new_sect(false)
	ok(_find_button(hud.modal, "Deal again, once") == null and Cycle.wills().is_empty(), "the first sect has no past to choose")
	old.goal = 9
	hud._new_sect(false)
	eq(Cycle.wills().size(), 1, "a sect worth it is remembered when the next is founded")
	hud._new.past.id = Cycle.wills()[0].id
	hud._new.past.deal = ["few", "war", "lone"]
	hud._new.past.life = "lone"
	hud._new_sect(false, false)
	var again := _find_button(hud.modal, "Deal again, once")
	ok(again != null, "three fates lie there")
	again.pressed.emit()
	ok(hud._new.past.deal.size() == 3 and "war" not in hud._new.past.deal and hud._new.past.life == "", "three others")
	ok(_find_button(hud.modal, "Deal again, once") == null, "once")
	hud._new.past.life = hud._new.past.deal[0]
	hud._new.place = 2
	_find_button(hud.modal, "Begin").pressed.emit()
	var g: Dictionary = main.g
	ok(Bygone.on(g) and g.bygone.will.sect == "Old Pine" and Bygone.life(g) == hud._new.past.life, "the new life has a past and a fate")
	g.event = {}
	hud.close_modal()
	hud.desk.shelf = "bygone"
	hud.desk.show("Today")
	var said: Array[String] = []
	_find_texts(hud.body, said)
	ok(said.any(func(t: String) -> bool: return t.contains("Signs of who you were")), "it lies on the shelf")
	g.goal = 4
	for t: String in ["dream", "tomb", "house"]:
		g.event = {"id": "bygone", "tale": t, "trip": -1}
		hud._show_event()
		ok(hud.modal != null, "%s is asked" % t)
		hud.close_modal()
		g.event = {}
	Region.site(g, g.bygone.site).known = true
	hud._site = g.bygone.site
	hud.show_world()
	ok(Bygone.here(g, g.bygone.site), "the door is on the map")
	main.free()
	for end: String in ["", ".old"]: DirAccess.remove_absolute(SaveGame.at(2) + end)
	SaveGame.spot = 0
	DirAccess.remove_absolute(Cycle.path)
	Cycle.path = was
	Cycle._read = ""

## The valley keeps its room: one strip on top, one button at the edge, and only what runs out speaks up.
func test_room_for_the_mountain() -> void:
	var main: Node = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	var g: Dictionary = Sim.new_game(7, "Test")
	g.goal = 9
	for k: String in Data.RES: g.stock[k] = 200
	g.raids = 1
	main._open(g)
	var hud: Hud = main.hud
	hud.enter_game()
	hud._goal_open = false
	hud._build_top()
	ok((hud.top.get_child(0) as Control).get_combined_minimum_size().y <= 66 and not hud.top.get_child(-1).visible, "one slim strip (%d)" % hud.top.get_child(0).get_combined_minimum_size().y)
	var said: Array[String] = []
	_find_texts(hud.top.get_child(0), said)
	ok(Goals.now(g)[0] in said and not "200" in said, "the goal is named, and full stores are silent: %s" % str(said))
	g.stock.spirit = 0
	ok("spirit" in Larder.low(g), "nothing left is little")
	hud._build_top()
	ok(hud.top.get_child(0).find_children("*", "Button", true, false).any(func(b: Button) -> bool: return b.tooltip_text.begins_with("Running low")), "what runs out is in the strip")
	hud._goal_open = true
	hud._build_top()
	said.clear()
	_find_texts(hud.top.get_child(0), said)
	ok("200" in said and hud.top.get_child(-1).visible, "a touch shows every store and the goal")
	main.set_speed(1)
	var by_name := func(t: String) -> Button: return hud.top.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.tooltip_text == t)[0]
	for want: int in [2, 3, 1]:
		by_name.call("Faster").pressed.emit()
		eq(main.speed, want, "faster, and round again")
	main.set_speed(3)
	by_name.call("Pause").pressed.emit()
	eq(main.speed, 0, "stopped")
	by_name.call("Pause").pressed.emit()
	eq(main.speed, 3, "and on as before")
	eq(hud.map_bar.get_children().filter(func(c: Control) -> bool: return c.visible).size(), 1, "one button over the valley")
	hud._fold(true)
	eq(hud.map_bar.get_children().filter(func(c: Control) -> bool: return c.visible).size(), 6, "which opens the others")
	hud._fold(false)
	# Honours wait until the swords are put away.
	for c in hud.toasts.get_children(): c.free()
	g.enemies = [{"id": 9000, "kind": "Ash wolf", "el": "", "pos": Vector2(3, 3), "hp": 9.0, "max_hp": 9.0, "atk": 1.0, "human": false, "path": [], "cool": 0, "aim": "people", "loot": {}, "item": {}}]
	hud.when_quiet("A deed")
	hud._tell_later()
	eq(hud.toasts.get_child_count(), 0, "nothing stands before a fight")
	g.enemies = []
	hud._tell_later()
	eq(hud.toasts.get_child_count(), 0 if Battle.on(g) else 1, "it is told afterwards")
	# The storeroom.
	hud.stores.show("Goods")
	var boards := hud.body.find_children("*", "Control", true, false).filter(func(c: Node) -> bool: return c is Shelf)
	eq(boards.size(), Shelf.ORDER.size(), "a board for everything")
	eq(Shelf.heap(g, "spirit"), 0, "an empty board")
	eq(Shelf.heap(g, "wood"), Shelf.MOST, "a full one")
	for res: String in Shelf.ORDER:
		hud.stores._keep(res)
		ok(hud.modal != null, "%s can be looked at" % res)
		hud.close_modal()
	# An army camped below another mountain does not empty the page under the map.
	var trip := {"id": 77, "site": g.region.sites[0].id, "party": [g.disciples[0]], "stage": "siege", "aim": "war", "at": g.time + 99, "own": false, "lost": false}
	g.region.trips.append(trip)
	g.region.sites[0].known = true
	hud.show_world()
	said.clear()
	_find_texts(hud.modal.get_meta("info"), said)
	ok(g.region.sites[0].name in said, "the army is on the map page")
	g.region.trips.erase(trip)
	main.free()

## A blow moves those who are in it, and then everything is where it was.
func test_blows_are_felt() -> void:
	var main: Node = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	var g: Dictionary = Sim.new_game(7, "Test")
	main._open(g)
	main.playing = true
	main.hud.enter_game()
	main.hud.close_modal()
	g.event = {}
	var v: Valley = main.valley
	var d: Dictionary = g.disciples[0]
	var e := {"id": 9000, "kind": "Ash wolf", "el": "", "pos": d.pos + Vector2(1, 0), "hp": 1e6, "max_hp": 1e6, "atk": 1.0, "human": false, "path": [], "cool": 99, "aim": "people", "loot": {}, "item": {}}
	g.enemies = [e]
	v.refresh(0.01, true)
	var f: Figure = v.figs["e9000"]
	var at := f.position
	# What weighs how much.
	Combat._hit_enemy(g, e, 10.0, d, "")
	eq(Impact.weight(g.fx[-1]), 0, "a scratch weighs nothing")
	g.fx[-1].clean = true
	eq(Impact.weight(g.fx[-1]), 2 if Myself.is_me(d) else 1, "a clean blow weighs more")
	eq(Impact.weight({"kind": "hit", "fell": true, "chief": true}), 3, "a captain falls heavily")
	eq(Impact.weight({"kind": "hurt", "fell": true}), 2, "one of ours falls")
	eq(Impact.weight({"kind": "hurt", "fell": true, "me": true}), 3, "the master falls")
	v.refresh(0.01, true)
	ok(f.position.distance_to(at) > 1.5 and f.self_modulate.r > 1.2, "it gives way and lights up (%.1f)" % f.position.distance_to(at))
	for i in 40: v.refresh(0.02, true)
	ok(f.position.distance_to(at) < 0.01 and f.scale.abs().is_equal_approx(Vector2.ONE) and is_zero_approx(f.rotation) and f.self_modulate == Color.WHITE, "and stands where it stood")
	# A hundred blows leave nobody crooked.
	for i in 100:
		Combat._swing(g, e, d.pos, "")
		Combat._hit_enemy(g, e, 10.0, d, "", i % 3 == 0)
		v.refresh(0.03, true)
	for i in 20: v.refresh(0.02, true)
	ok(f.position.distance_to(at) < 0.01 and f.scale.abs().is_equal_approx(Vector2.ONE), "after a hundred blows too")
	# One held moment at a time, short, and never at speed.
	var m := Impact.new()
	m.hold(0)
	ok(not m.held(), "a scratch holds nothing")
	m.hold(3)
	ok(m.held(), "a great blow holds the fight")
	var until := m._until
	m.hold(3)
	eq(m._until, until, "a second one does not make it longer")
	OS.delay_msec(140)
	ok(not m.held(), "it goes on by itself")
	m = Impact.new()
	m.even = false
	m.hold(3)
	ok(not m.held(), "fast days are not held up")
	var was := Impact.force
	Impact.force = 0.0
	m.even = true
	m.hold(3)
	ok(not m.held() and Impact.quake(1.0) == Vector2.ZERO, "no shaking means none")
	Impact.force = was
	# Whoever is beaten goes down, and is gone soon after.
	e.hp = 1.0
	Combat._hit_enemy(g, e, 50.0, d, "")
	ok(g.enemies.is_empty(), "beaten")
	v.refresh(0.02, true)
	ok(not v.figs.has("e9000") and v.impact.falls.size() == 1 and is_instance_valid(f), "it falls where it stood")
	for i in 20: v.refresh(0.02, true)
	ok(absf(f.rotation) < 0.3 and absf(f.scale.y) < 0.6, "a beast goes down on its legs")
	var man := Figure.make(func(_ci: Figure) -> void: pass)
	v.actors.add_child(man)
	v.impact.down(man, Vector2.ZERO, Vector2(1, 0), true)
	for i in 20: v.impact.apply(v.figs, 0.02)
	ok(absf(man.rotation) > 1.0, "a person goes over")
	for i in 60: v.refresh(0.02, true)
	eq(v.impact.falls.size(), 0, "and is gone")
	# The day runs on afterwards.
	var t: int = g.time
	main.set_speed(1)
	v.impact._free = 0
	v.impact.even = true
	v.impact.hold(2)
	main._process(0.1)
	eq(g.time, t, "held")
	OS.delay_msec(100)
	for i in 5: main._process(0.1)
	ok(g.time > t, "and released")
	main.hud.show_settings(true)
	var said: Array[String] = []
	_find_texts(main.hud.body, said)
	ok("No shaking" in said and "Bright flashes" in said, "both can be turned off")
	main.free()

## What the realms above the Golden Core open is used where it happens.
func test_beyond_the_golden_core() -> void:
	var pack := _make_hud()
	var hud: Hud = pack[0]
	var g: Dictionary = pack[3]
	g.goal = 9
	var d: Dictionary = g.disciples[0]
	d.law = "tide"
	d.stage = 13
	hud.open_disciple(d.id)
	hud._tab = "Qi"
	hud._rebuild("")
	var said: Array[String] = []
	_find_texts(hud.body, said)
	for k: String in Beyond.LIST: ok(said.any(func(t: String) -> bool: return BeyondPage.title(k) in t), "%s is on the page" % k)
	hud.beyond._words(d)
	said = []
	_find_texts(hud.modal, said)
	ok("Grow" in said and "Say nothing" in said, "the words can be chosen")
	hud.close_modal()
	hud.show_world()
	said = []
	_find_texts(hud.modal, said)
	ok(said.any(func(t: String) -> bool: return Zh.of(Beyond.LIST.sense.name) in t), "the map offers what is for the map")
	hud._site = g.region.sites[0].id
	hud._site_panel()
	said = []
	_find_texts(hud.modal, said)
	ok(said.any(func(t: String) -> bool: return "soul sits down here" in t), "and a place offers to hold a soul")
	Beyond.use(g, d, "soul", {"site": g.region.sites[0].id})
	hud._site_panel()
	said = []
	_find_texts(hud.modal, said)
	ok(said.any(func(t: String) -> bool: return "sits here unseen" in t), "which is then said there")
	hud.close_modal()
	ok(not hud.beyond.seals().any(func(c: Control) -> bool: return (c as PowerSeal).id == "beyondsky"), "no lightning without a fight, or a soul")
	Beyond.return_soul(g, d)
	g.enemies.append({"id": 9001, "kind": "Thief", "pos": Vector2(2, 2), "hp": 9.0, "max_hp": 9.0, "atk": 1.0, "human": true, "path": [], "cool": 0, "aim": "people", "loot": {}, "item": {}})
	var ids: Array = hud.beyond.seals().map(func(c: Control) -> String: return (c as PowerSeal).id)
	ok("beyondsky" in ids and "beyondword" in ids and "beyondhill" in ids, "in a fight they are seals")
	_cleanup_hud(pack)
