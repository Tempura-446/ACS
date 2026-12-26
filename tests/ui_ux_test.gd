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
