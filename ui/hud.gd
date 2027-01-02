class_name Hud
extends CanvasLayer
## Bars, sheets and dialogs. Sheets rebuild only when their signature changes, so taps are never lost mid-press.

const BOLD := preload("res://fonts/alegreya-sans-latin-700-normal.woff2")
const TITLE := preload("res://fonts/alegreya-latin-700-normal.woff2")
var main: Node
var g: Dictionary
var wide := false
var modal: Control
var matters := Matters.new(self)
var _quiet := 99.0  ## seconds since something was put into words
var _hold := 0.0  ## seconds in which no dialog opens, so that what just happened can be seen
var root := Control.new()
var top := VBoxContainer.new()
var alerts := HBoxContainer.new()
var nav := PanelContainer.new()
var sheet := PanelContainer.new()
var place := PanelContainer.new()
var toasts := VBoxContainer.new()
var map_bar := VBoxContainer.new()
var near_bar := FacesBar.new()  ## the people near the master, at the lower edge of the valley
var pinned: VBoxContainer
var body: VBoxContainer
var _live: Array = []
var _sheet_sig: Callable
var _sheet_fn: Callable
var _sig := ""
var _alert_sig := ""
var _tick := 0.0
var _tab := "Qi"
var _mat := "timber"
var _goal_open := true
var _tall := false  ## sheets reach up to the top bar
var _help := false  ## show every hint again
var _hinted := false
var _peek := false  ## the stores were asked for while a page is open
var _tools := false  ## the small buttons over the valley are unfolded
var _covered := false  ## a sheet lies over the lower half of the map
var _ask: Button
var _seen_log := 0
var _use_pill := true
var _sheet_kind := ""
var _history: Array[Callable] = []
var _current_opener: Callable
var _suppress_push := false
var _open_seq := 0
var _people_order: Array[int] = []
var _log_important := false
var _build_cat := "All"
var _locked_open := false
var _paint_cat := "Floors"
var _keep_placing := false
var _nav_counts := {"people": 0, "board": 0, "world": 0, "stores": 0, "build": 0}
var board := BoardPage.new()
var person := PersonPage.new()
var treasure := TreasurePage.new()
var arms := ArmsPage.new()
var anvil := AnvilPage.new()
var clash := ClashBar.new()
var seek := SeekPage.new()
var bygone := BygonePage.new()
var lore := LorePage.new()
var signs := SignsPage.new()
var teams := TeamsPage.new()
var grand := GrandPage.new()
var nine := NinePage.new()
var heaven := HeavenPage.new()
var lines := LineagePage.new()
var clans := ClanPage.new()
var mart := MartPage.new()
var trade := TradePage.new()
var hearth := HearthPage.new()
var below := BelowPage.new()
var wares := WaresPage.new()
var bank := BankPage.new()
var dao := DaoPage.new()
var lecture := LecturePage.new()
var anchors := AnchorPage.new()
var oath := TenetsPage.new()
var concord := ConcordPage.new()
var stars := StarsPage.new()
var stats := StatsPage.new()
var ties := TiesPage.new()
var life := LifePage.new()
var _who := "All"  ## which part of the sect the list shows
var _rows := 0  ## how many of them, before "Show more"
const ROWS := 24
var _sort := ""
var stores := StoresPage.new()
var halls := HallsPage.new()
var me := MasterPage.new()
var desk := DeskPage.new()
var index := IndexPage.new()
var peak := PeakPage.new()
var battle := BattlePage.new()
var updates := UpdatePage.new()
var saves := SavesPage.new()
var codex := CodexPage.new()
var war := WarPage.new()
var campaign := CampaignPage.new()
var realm := RealmPage.new()
var furnace := FurnacePage.new()
var beasts := BeastsPage.new()
var flags := FlagsPage.new()
var dark := DarkPage.new()
var soul := SoulPage.new()
var law := LawPage.new()
var core := CorePage.new()
var talisman := TalismanPage.new()
var refine := RefinePage.new()
var spell := SpellPage.new()
var cell := CellPage.new()
var faith := FaithPage.new()
var roam := RoamPage.new()
var town := TownPage.new()
var outer := OuterPage.new()
var land := LandPage.new()
var plan := PlanPage.new()
var roads := RoadPage.new()
var bastion := BastionPage.new()
var qi := QiPage.new()
var commons := CommonsPage.new()
var stature := StaturePage.new()
var long_road := GoalsPage.new()
var cast := CastPage.new()
var might := MightPage.new()
var beyond := BeyondPage.new()
var peers := PeersPage.new()
var moment := MightMoment.new()
var vigil := VigilBar.new(self)
var postcard := Postcard.new()
var precinct := PrecinctPage.new()
var draft := DraftPage.new()
var goods := GoodsPage.new()
var relay := RelayPage.new()
var self_ := MyselfPage.new()
var court := CourtPage.new()
var aegis := AegisPage.new()
var charts := ChartsPage.new()
var story := StoryPage.new()
var _mood_now := "auto"
var _mood_word := ""
var _mood_until := 0
var _dead := -1
var justice := JusticePage.new()
var afoot := AfootPage.new()
var _tabs_shown: Array = []
var _pillars := false  ## placing the pillars of the great formation
var _flagging := false  ## planting flags, and not shaping the grounds
var can_go_on := false  ## there is a sect to continue
var orders := PanelContainer.new()  ## what we tell our people while a raid is on

# --- small builders ---

func lab(text: String, size := 18, color := Look.TEXT, bold := false, wrap := true) -> Label:
	var l := Label.new()
	l.text = Sim.plain(text)
	l.add_theme_font_size_override("font_size", roundi(size * Look.scale))
	l.add_theme_color_override("font_color", color)
	if bold: l.add_theme_font_override("font", BOLD)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func title(text: String, size := 26) -> Label:
	var l := lab(text, size)
	l.add_theme_font_override("font", TITLE)
	return l

func btn(text: String, cb: Callable, primary := false) -> Button:
	var b := Button.new()
	b.text = Sim.plain(text)
	b.custom_minimum_size.y = 48
	b.add_theme_font_override("font", BOLD)
	b.pressed.connect(func() -> void:
		main.sfx.play("tap")
		cb.call())
	if primary:
		for s: String in ["normal", "hover", "pressed", "disabled"]: b.add_theme_stylebox_override(s, Look.primary_box(s))
		for c: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: b.add_theme_color_override(c, Look.INK)
	return b

func chip(text: String, on: bool, cb: Callable) -> Button:
	var b := btn(text, cb)
	b.custom_minimum_size.y = 44
	b.set_meta("on", on)
	var sb := Look.pill_box(on)
	for s: String in ["normal", "hover"]: b.add_theme_stylebox_override(s, sb)
	if not on: b.add_theme_color_override("font_color", Look.MUTED.lightened(0.1))
	return b

## A row of equal tabs. Choosing one starts the page from its top.
func tabs(names: Array, now: String, cb: Callable) -> HBoxContainer:
	var r := row([], 5)
	for t: String in names:
		var b := chip(t, t == now, func() -> void:
			cb.call(t)
			var up: Node = body.get_parent()
			while up and not up is ScrollContainer: up = up.get_parent()
			if up: (up as ScrollContainer).scroll_vertical = 0)
		for s: String in ["normal", "hover", "pressed"]:
			var sb := Look.pill_box(t == now)
			sb.content_margin_left = 5
			sb.content_margin_right = 5
			b.add_theme_stylebox_override(s, sb)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r.add_child(b)
	return r

func row(kids: Array = [], gap := 8) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", gap)
	for k: Node in kids: h.add_child(k)
	return h

func col(kids: Array = [], gap := 4) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for k: Node in kids: v.add_child(k)
	return v

func flow(kids: Array) -> HFlowContainer:
	var f := HFlowContainer.new()
	f.add_theme_constant_override("h_separation", 8)
	f.add_theme_constant_override("v_separation", 8)
	for k: Node in kids: f.add_child(k)
	return f

func _tight(kids: Array) -> HFlowContainer:
	var f := flow(kids)
	f.add_theme_constant_override("h_separation", 4)
	return f

## Keeps a property up to date while the node lives.
func live(n: Node, prop: String, fn: Callable) -> Node:
	n.set(prop, fn.call())
	_live.append([n, prop, fn])
	return n

func bar(fn: Callable, color := Look.MALACHITE, height := 8.0) -> ProgressBar:
	var p := ProgressBar.new()
	p.show_percentage = false
	p.max_value = 1.0
	p.step = 0.001
	p.custom_minimum_size.y = height
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("background", Look.bar_bg())
	p.add_theme_stylebox_override("fill", Look.bar_fill(color))
	live(p, "value", fn)
	return p

func reasons(list: Array, percent := false) -> VBoxContainer:
	var v := col([], 1)
	for r: Array in list:
		v.add_child(row([lab(r[0], 16, Look.MUTED), lab("%+d%s" % [r[1], "%" if percent else ""], 16, Look.signed_color(r[1]), true, false)]))
	return v

func cost_row(cost: Dictionary) -> HBoxContainer:
	var h := row([], 4)
	for res: String in cost:
		h.add_child(Icon.make(res, 20))
		h.add_child(lab(str(cost[res]), 17, Look.TEXT if g.stock[res] >= cost[res] else Look.tone("bad"), true, false))
	return h

func section(text: String) -> Control:
	var l := lab(text, 19, Look.GOLD, true)
	l.custom_minimum_size.y = 30
	l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	var box := col([l, UiKit.divider()], 3)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return box

# --- frame ---

func _ready() -> void:
	for p: RefCounted in [below, hearth, dao, bank, wares, trade, mart, campaign, might, beyond, peers, qi, commons, stature, long_road, cast, postcard, teams, grand, relay, precinct, draft, goods, self_, board, court, aegis, charts, story, justice, person, stores, halls, me, desk, index, peak, treasure, arms, anvil, clash, seek, bygone, lore, signs, heaven, lines, clans, lecture, land, anchors, oath, concord, stars, stats, ties, life, battle, updates, war, realm, furnace, beasts, flags, dark, soul, law, core, talisman, refine, spell, cell, faith, roam, town, outer, afoot, saves, codex, plan, roads, bastion, nine]: p.h = self
	root.theme = Look.theme()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	near_bar.h = self
	near_bar.add_theme_constant_override("separation", 4)
	near_bar.hide()
	for c: Control in [top, alerts, toasts, map_bar, near_bar, orders, sheet, place, nav, vigil, moment]: root.add_child(c)
	for c: Control in [top, alerts, toasts]: c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_bar.add_theme_constant_override("separation", 6)
	map_bar.hide()
	sheet.hide()
	place.hide()
	place.visibility_changed.connect(func() -> void: if main.playing and g: _build_top())
	orders.hide()
	var up := Look.board(Look.LACQUER, 14)
	orders.add_theme_stylebox_override("panel", up)
	for p: PanelContainer in [sheet, place]: p.add_theme_stylebox_override("panel", up)
	nav.add_theme_stylebox_override("panel", Look.box(Look.INK, 0, 4, Look.LINE, 1))
	root.resized.connect(_layout)
	place.minimum_size_changed.connect(func() -> void: _place_layout.call_deferred())

func _build_map_bar() -> void:
	for c in map_bar.get_children():
		map_bar.remove_child(c)
		c.queue_free()
	var specs: Array = [
		["sight", "Qi sight", toggle_sight],
		["find", "Look for something", func() -> void:
			_fold(false)
			desk.show("Pages")],
		["home", "Center on sect", func() -> void:
			_fold(false)
			main.center_sect()],
		["zoom_in", "Zoom in", func() -> void: main.zoom_step(1.25)],
		["zoom_out", "Zoom out", func() -> void: main.zoom_step(0.8)],
		["tools", "Tools for looking around", func() -> void: _fold(not _tools)]]
	for sp: Array in specs:
		var kind: String = sp[0]
		var b := Button.new()
		b.custom_minimum_size = Vector2(44, 44)
		b.tooltip_text = sp[1]
		var box_off := Look.float_btn_box(false)
		var box_on := Look.float_btn_box(true)
		b.add_theme_stylebox_override("normal", box_off)
		b.add_theme_stylebox_override("hover", box_off)
		b.add_theme_stylebox_override("pressed", box_on)
		b.add_theme_stylebox_override("hover_pressed", box_on)
		b.visible = _tools or kind == "tools"
		var ic: Control
		if kind == "tools" and not _tools:
			ic = Tile.pic(func() -> Texture2D: return Tile.picture("items/compass"), Vector2(34, 34))
			ic.size = Vector2(34, 34)
			ic.position = Vector2(5, 5)
		else:
			ic = Icon.make("close" if kind == "tools" else kind, 22)
			ic.position = Vector2(11, 11)
		b.add_child(ic)
		if kind == "tools": live(ic, "modulate", func() -> Color: return Color(1.35, 1.2, 0.7) if not _tools and (main.valley.want_sight or not g.is_empty() and g.index.fresh) else Color.WHITE)
		if kind == "find": live(ic, "modulate", func() -> Color: return Look.GOLD if not g.is_empty() and g.index.fresh else Look.TEXT)
		if kind == "sight":
			b.toggle_mode = true
			live(b, "button_pressed", func() -> bool: return main.valley.want_sight)
			live(ic, "modulate", func() -> Color: return Look.GOLD if main.valley.want_sight else Look.TEXT)
		var fn: Callable = sp[2]
		b.pressed.connect(func() -> void:
			main.sfx.play("tap")
			fn.call())
		map_bar.add_child(b)

## The small buttons over the valley stand behind one, so that they cover nothing while nobody needs them.
func _fold(open: bool) -> void:
	_tools = open
	_build_map_bar()
	_sync_map_bar()

func set_wide(w: bool) -> void:
	wide = w
	_layout()

var _safe_r := 0.0
var _safe_t := 0.0

func _layout() -> void:
	var s := root.size
	var win := Vector2(get_tree().root.size)
	var k := s.x / maxf(1, win.x)
	var safe := DisplayServer.get_display_safe_area()
	var l := 0.0; var t := 0.0; var r := 0.0; var b := 0.0
	if OS.has_feature("android") and safe.size.x > 0:
		l = maxf(0, safe.position.x * k)
		t = maxf(0, safe.position.y * k)
		r = maxf(0, (win.x - safe.end.x) * k)
		b = maxf(0, (win.y - safe.end.y) * k)
	_safe_r = r
	_safe_t = t
	nav.position = Vector2(0, s.y - 64 - b)
	nav.size = Vector2(s.x, 64 + b)
	var side := _side()
	top.position = Vector2(l, t)
	var top_w := s.x - l - r if not wide else minf(s.x * 0.56 - l, s.x - side - r - 60.0 - l)
	top.size = Vector2(maxf(280.0, top_w), 0)
	for p: Control in [sheet, place]:
		p.size = Vector2(side, 0)
	if wide:
		sheet.position = Vector2(s.x - side - r, t)
		sheet.size.y = s.y - 64 - b - t
	else:
		var from := t + (top.get_child(0) as Control).get_combined_minimum_size().y if _tall and top.get_child_count() else s.y * 0.46
		sheet.position = Vector2(0, from)
		sheet.size.y = s.y - 64 - b - from
	alerts.position = Vector2(l + 8, top.position.y + top.get_combined_minimum_size().y + 6)
	toasts.position = Vector2(l + 8, alerts.position.y + (alerts.get_combined_minimum_size().y + 6 if alerts.visible else 0.0))
	toasts.size.x = top.size.x - 16 - (0.0 if wide else 48.0)  # the map buttons stand beside them
	orders.size = Vector2(side, 0)
	var tall := orders.get_combined_minimum_size().y
	orders.size.y = tall
	orders.position = Vector2(s.x - side - (r if wide else 0.0), s.y - 64 - b - tall)
	_place_layout()

## The pages are laid out for a phone held upright, so beside the valley they need as much room as there.
func _side() -> float: return minf(432, root.size.x * 0.6) if wide else root.size.x

func _place_layout() -> void:
	var h := place.get_combined_minimum_size().y
	place.size.y = h
	place.position = Vector2(root.size.x - place.size.x, nav.position.y + nav.size.y - h - (root.size.y - nav.position.y - 64) if not wide else nav.position.y + 64 - h)
	_sync_map_bar()

func _sync_map_bar() -> void:
	var show_bar: bool = main != null and bool(main.playing) and modal == null and not (_tall and not wide and sheet.visible)
	map_bar.visible = show_bar
	near_bar.visible = show_bar and not sheet.visible and not place.visible and not orders.visible and not draft.on
	near_bar.position = Vector2(8.0 if not wide else maxf(8.0, top.position.x + 8.0), nav.position.y - 10.0 - near_bar.get_combined_minimum_size().y)
	if not show_bar: return
	var s := root.size
	var bar_sz := Vector2(44.0, map_bar.get_combined_minimum_size().y)
	map_bar.size = bar_sz
	var right_x := s.x - _safe_r - 8.0
	if wide and (sheet.visible or place.visible or orders.visible):
		right_x = s.x - _side() - _safe_r - 8.0
	var floor_y := nav.position.y - 10.0
	if not wide:
		if sheet.visible: floor_y = minf(floor_y, sheet.position.y - 10.0)
		if place.visible: floor_y = minf(floor_y, place.position.y - 10.0)
		if orders.visible: floor_y = minf(floor_y, orders.position.y - 10.0)
	var ceil_y := _safe_t + 8.0 if wide else alerts.position.y + (alerts.get_combined_minimum_size().y + 6.0 if alerts.visible else 0.0)
	if floor_y - ceil_y < bar_sz.y:
		map_bar.visible = false
		return
	map_bar.position = Vector2(maxf(8.0, right_x - bar_sz.x), maxf(ceil_y, floor_y - bar_sz.y))

## Everything but the clock and the stores makes room while the master's hand holds somebody.
func stand_aside(yes: bool) -> void:
	for c: Control in [nav, alerts, toasts, map_bar, near_bar]:
		c.modulate.a = 0.0 if yes else 1.0

func covers(p: Vector2) -> bool:
	if modal: return true
	for c: Control in [nav, sheet, place, orders, map_bar, near_bar]:
		if c.visible and c.get_global_rect().has_point(p): return true
	for box: Control in [top, alerts, toasts]:
		for c: Control in box.get_children():
			if c.visible and c.mouse_filter != Control.MOUSE_FILTER_IGNORE and c.get_global_rect().has_point(p): return true
	return false

func enter_game() -> void:
	close_modal()
	_seen_log = g.log_n
	_dead = -1
	_goal_open = g.goal < 4
	_build_top()
	_build_nav()
	_build_map_bar()
	_alert_sig = ""
	_later.clear()
	_low_at = [-1, []]
	matters.forget()
	_layout()

func _build_top() -> void:
	for c in top.get_children():
		top.remove_child(c)
		c.queue_free()
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Look.box(Color(Look.INK, 0.94), 0, 8, Color(Look.LINE, 0.35), 0))
	var aim_ := Goals.now(g)
	var open_goal := _goal_open and not _covered and not place.visible
	# The left of the strip opens what hangs under it: every store, the weather, the settings and the goal.
	var day_lab := lab("", 17, Look.TEXT, true, false)
	day_lab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	day_lab.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var under := lab(aim_[0], 15, Look.GOLD, true, false) if aim_ else lab("", 15, Look.MUTED, false, false)
	under.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	under.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var clock := func() -> String: return "%02d:00, %d°" % [int(Brain.hour(g)), roundi(Climate.outside(g))]
	if aim_.is_empty(): live(under, "text", clock)
	var when := col([live(day_lab, "text", func() -> String: return "%s, day %d" % [Cultivation.season(g)[0], int(g.time / Data.DAY) + 1]),
		row([Icon.make("up" if open_goal else "down", 14, Look.GOLD), under], 4)], -2)
	when.mouse_filter = Control.MOUSE_FILTER_IGNORE
	when.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	when.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var pull := PanelContainer.new()
	pull.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	pull.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pull.add_child(when)
	var pull_btn := Button.new()
	for s: String in ["normal", "hover", "disabled"]: pull_btn.add_theme_stylebox_override(s, StyleBoxEmpty.new())
	pull_btn.add_theme_stylebox_override("pressed", Look.box(Color(1, 1, 1, 0.08), 4, 0))
	pull_btn.custom_minimum_size.y = 44
	pull_btn.tooltip_text = "The goal and the stores"
	pull_btn.pressed.connect(func() -> void:
		main.sfx.play("tap")
		if _covered: _peek = not _peek
		elif place.visible: return
		else: _goal_open = not _goal_open
		_build_top())
	pull.add_child(pull_btn)
	var first := row([pull], 3)
	# What runs out is the only store that says so by itself.
	var open_stock := open_goal or _stock_wanted()
	if not open_stock:
		for res: String in _low().slice(0, 2): first.add_child(_short(res))
	var stop := _round_btn("Pause", func() -> void: main.set_speed(0 if main.speed else maxi(1, main.get("before_pause") if main.get("before_pause") else 1)))
	var fast := _round_btn("Faster", func() -> void: main.set_speed(main.speed % 3 + 1 if main.speed else maxi(1, main.get("before_pause") if main.get("before_pause") else 1)))
	for x: Array in [["pause", stop, func() -> bool: return main.speed > 0], ["play1", stop, func() -> bool: return main.speed == 0]]:
		var ic := Icon.make(x[0], 22)
		ic.position = Vector2(11, 11)
		ic.visible = x[2].call()
		(x[1] as Button).add_child(live(ic, "visible", x[2]))
	# How fast, as a number: an arrow beside the arrow that starts the day would say the same twice.
	fast.add_theme_font_size_override("font_size", 17)
	live(fast, "text", func() -> String: return "×%d" % int(main.SPEEDS[main.speed if main.speed else maxi(1, main.get("before_pause") if main.get("before_pause") else 1)]))
	live(stop, "self_modulate", func() -> Color: return Color(1.5, 1.7, 1.4) if main.speed == 0 else Color(1, 1, 1, 0.8))
	live(fast, "self_modulate", func() -> Color: return Color(1.5, 1.7, 1.4) if main.speed > 1 else Color(1, 1, 1, 0.8))
	first.add_child(stop)
	first.add_child(fast)
	p.set_meta("low", _low())
	p.set_meta("stock", _stock_wanted())
	var rows := col([first], 4)
	if open_stock:
		var stock := row([], 2)
		stock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for res: String in Data.RES:
			var ic := Icon.make(res, 20)
			ic.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			stock.add_child(ic)
			var sl := lab("", 16, Look.tone("bad") if res in _low() else Look.TEXT, true, false)
			sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			stock.add_child(live(sl, "text", func() -> String: return str(int(g.stock[res]))))
		var stock_wrap := PanelContainer.new()
		stock_wrap.add_theme_stylebox_override("panel", Look.box(Color.TRANSPARENT, 4, 2))
		stock_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var stock_btn := Button.new()
		for s: String in ["normal", "hover", "disabled"]: stock_btn.add_theme_stylebox_override(s, StyleBoxEmpty.new())
		stock_btn.add_theme_stylebox_override("pressed", Look.box(Color(1, 1, 1, 0.08), 4, 0))
		stock_btn.custom_minimum_size.y = 44
		stock_btn.tooltip_text = "Stores"
		stock_btn.pressed.connect(func() -> void:
			main.sfx.play("tap")
			_reset_root()
			stores.show("Goods"))
		stock_wrap.add_child(stock)
		stock_wrap.add_child(stock_btn)
		var gear := _round_btn("Settings", func() -> void: show_settings(false))
		var gic := Icon.make("gear", 20)
		gic.position = Vector2(12, 12)
		gear.add_child(gic)
		rows.add_child(row([stock_wrap, gear], 4))
	p.add_child(rows)
	top.add_child(p)
	top.add_theme_constant_override("separation", 0)
	if aim_.is_empty():
		_layout.call_deferred()
		return
	var goal := Button.new()
	goal.visible = open_goal
	goal.add_theme_stylebox_override("normal", Look.box(Color(Look.RAISED, 0.94), 0, 10))
	goal.add_theme_stylebox_override("hover", Look.box(Color(Look.RAISED, 0.94), 0, 10))
	goal.pressed.connect(func() -> void:
		_goal_open = false
		_build_top())
	var c := col([], 2)
	if open_goal: c.add_child(live(lab("", 15, Look.MUTED, false, false), "text", clock))
	if open_goal:
		c.add_child(lab(aim_[1], 16))
		var step := Goals.next(g)
		goal.set_meta("step", _step_sig(step))
		var near := Person.find(g, step.get("who", -1)) if step.has("who") else {}
		if step.get("text", "") or step.get("to", ""):
			var bits := []
			if near: bits.append(Portrait.make(near, 44))
			var said := live(lab("", 16, Look.GOLD), "text", func() -> String: return Goals.next(g).get("text", "")) as Label
			var there := col([said], 4)
			if near: there.add_child(bar(func() -> float: return Goals.climbed(near, step.top), Look.GOLD))
			there.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			there.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			there.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bits.append(there)
			if step.get("to", ""): bits.append(_onward(func() -> void: _to(Goals.next(g).get("to", "")), true))
			var line_ := row(bits, 8)
			line_.mouse_filter = Control.MOUSE_FILTER_IGNORE
			c.add_child(line_)
		# While a goal only wants waiting there is something to lay out.
		var plan_ := Stature.hint(g) if Goals.waits(step) else {}
		if not plan_ and Goals.waits(step):
			var k := Deeds.nearest(g)
			if k: plan_ = {"k": k, "text": Deeds.text(g, k), "to": Deeds.where(k)}
		if GoalsPage.open(g): c.add_child(_others())
		if plan_:
			var pl := lab("Meanwhile: %s." % Zh.of(plan_.text), 16)
			pl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			pl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			c.add_child(row([pl, _onward(func() -> void: _to(plan_.to))], 8))
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.offset_left = 12
	c.offset_right = -12
	c.offset_top = 7
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	goal.add_child(c)
	top.add_child(goal)
	goal.set_meta("goal", _goal_sig())
	# Wrapped text has no true height until it has a width, so the strip follows it whenever it settles.
	var fit := func() -> void:
		if c.size.x < 100: return
		var tall := maxf(40, c.get_combined_minimum_size().y + 14)
		if goal.custom_minimum_size.y == tall: return
		goal.custom_minimum_size.y = tall
		_layout.call_deferred()
	goal.custom_minimum_size.y = 40
	c.minimum_size_changed.connect(fit)
	c.resized.connect(fit)
	fit.call_deferred()
	_layout.call_deferred()

## A store that has to be seen while one works with it: building, buying, and whoever asked for it.
const SPENDS := ["build", "room", "mart", "trade", "wares", "bank", "goods", "furnace", "anvil", "talisman", "refine", "draft_build", "draft_court", "draft_list"]

func _stock_wanted() -> bool:
	return place.visible or _peek or sheet.visible and (_sheet_kind in SPENDS or _sheet_kind == "stores" and stores.tab != "Goods")

var _low_at := [-1, []]
## What is running out, looked up once in an hour of the sect.
func _low() -> Array:
	var now := int(g.time / Data.HOUR) * 1000 + int(g.stock.spirit > 4) + 2 * int(g.stock.wood > 11) + 4 * int(g.stock.stone > 11) + 8 * int(g.stock.rice + g.stock.meals > 20)
	if _low_at[0] != now: _low_at = [now, Larder.low(g)]
	return _low_at[1]

## One store that runs out, red, in the strip. It leads to the shelves.
func _short(res: String) -> Control:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Look.box(Color(Look.CINNABAR.darkened(0.55), 0.9), 6, 0, Look.CINNABAR, 1))
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var n := live(lab("", 16, Look.TEXT, true, false), "text", func() -> String: return str(int(g.stock[res] + (g.stock.meals if res == "rice" else 0.0))))
	var gap := MarginContainer.new()
	for side: String in ["left", "right"]: gap.add_theme_constant_override("margin_" + side, 6)
	gap.add_child(row([Icon.make(res, 20), n], 3))
	p.add_child(gap)
	_ignore(p)
	var b := Button.new()
	for s: String in ["normal", "hover", "disabled"]: b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
	b.add_theme_stylebox_override("pressed", Look.box(Color(1, 1, 1, 0.12), 6, 0))
	b.custom_minimum_size = Vector2(44, 44)
	b.tooltip_text = "Running low: %s" % Data.RES_NAME[res]
	b.pressed.connect(func() -> void:
		main.sfx.play("tap")
		_reset_root()
		stores.show("Goods"))
	p.add_child(b)
	return p

func _round_btn(says: String, cb: Callable) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(44, 44)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.tooltip_text = says
	b.pressed.connect(func() -> void:
		main.sfx.play("tap")
		cb.call())
	return b

## What else is open, as small pictures. They all lead to the long road.
func _others() -> Control:
	var at := Goals.lead(g)
	var b := Button.new()
	for s: String in ["normal", "hover", "disabled"]: b.add_theme_stylebox_override(s, Look.box(Color(Look.INK, 0.35), 6, 2))
	b.add_theme_stylebox_override("pressed", Look.box(Color(1, 0.92, 0.72, 0.16), 6, 2))
	b.custom_minimum_size.y = 50
	b.tooltip_text = "The long road 长路"
	b.pressed.connect(func() -> void:
		main.sfx.play("tap")
		_reset_root()
		long_road.show())
	var kids := []
	for i: int in Goals.all_open(g).filter(func(x: int) -> bool: return x != at).slice(0, 5):
		var p := GoalsPage.picture(i, Vector2(48, 42))
		p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		kids.append(p)
	var say_ := lab("The long road 长路", 15, Look.GOLD, true, false)
	say_.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	say_.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	say_.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	kids.append(say_)
	kids.append(Icon.make("chevron", 14, Look.GOLD))
	var line := row(kids, 4)
	line.set_anchors_preset(Control.PRESET_FULL_RECT)
	line.offset_left = 6
	line.offset_right = -6
	b.add_child(line)
	_ignore(b)
	return b

## A small arrow at the end of a line: there it goes on.
func _onward(cb: Callable, first := false) -> Button:
	var b := btn("", cb, first)
	b.custom_minimum_size = Vector2(48, 44)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.tooltip_text = "Show me"
	var i := Icon.make("chevron", 22, Look.INK if first else Look.GOLD)
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mid := CenterContainer.new()
	mid.set_anchors_preset(Control.PRESET_FULL_RECT)
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mid.add_child(i)
	b.add_child(mid)
	return b

func _step_sig(step: Dictionary) -> String:
	return str(step.get("to", "")) + str(step.get("who", "")) + str(step.get("text", "") != "") + (Stature.hint(g).get("k", Deeds.nearest(g)) if Goals.waits(step) else "")

## Opens whatever a goal's next step is done with.
func _to(where: String) -> void:
	var what := where.get_slice(":", 1)
	match where.get_slice(":", 0):
		"build": start_place(what)
		"person", "work":
			_tab = "Qi" if where.begins_with("person") else "Work"
			open_disciple(int(what))
		"stores": stores.show(what)
		"core": core.show(int(what))
		"board": board.show("Missions")
		"world":
			_site = -1
			afoot.pick = -1
			show_world()
		"people": show_people()
		"battle": battle.show()
		"me": me.show()
		"paint": start_paint(what)
		"page":
			match what:
				"build": show_build()
				"beasts": beasts.show()
				"teach": lecture.show()
				"faith": faith.show()
				"roads": roads.show()
				"courts": precinct.show()
				"plan": plan.show()
				"qi": qi.show()
				"bastion": bastion.show()
				"stature": stature.show()
				"goals": long_road.show()
				"halls": board.show("Posts")
				"guests": show_people()
				"cast": cast.show()
				"mights": might.show()
				"peers": peers.show()
				"campaign": campaign.show()
				"works":
					_build_cat = "Great works"
					if _sheet_kind == "build": close_sheet()
					show_build()

## Endless goals count down, so the strip is redrawn as they do.
func _goal_sig() -> String:
	return str([g.goal, g.get("paths", {}).get("eye", -1)]) if g.goal < Goals.LIST.size() else str(Goals.now(g))

func _build_nav() -> void:
	for c in nav.get_children(): c.queue_free()
	var h := row([], 2)
	_tabs_shown = _tabs_open()
	_nav_counts = UiKit.nav_counts(g)
	for item: Array in [["build", "Build", show_build], ["people", "Disciples", show_people], ["board", "Missions", board.show], ["world", "World", show_world], ["stores", "Stores", stores.show], ["desk", "Desk", desk.toggle]]:
		if not item[0] in _tabs_shown: continue
		var kind: String = item[0]
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 56
		b.add_theme_stylebox_override("normal", Look.box(Color.TRANSPARENT, 4, 2))
		b.add_theme_stylebox_override("hover", Look.box(Color.TRANSPARENT, 4, 2))
		b.pressed.connect(func() -> void:
			main.sfx.play("tap")
			g.hints["nav_" + kind] = g.time
			if not (kind == "build" and War.on(g)): _reset_root()
			(item[2] as Callable).call())
		var icon_slot := Control.new()
		icon_slot.custom_minimum_size = Vector2(40, 26)
		icon_slot.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		icon_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ic := Icon.make("log" if kind == "desk" else kind, 26)
		ic.position = Vector2(7, 0)
		icon_slot.add_child(ic)
		if kind in ["build", "people", "board", "world", "stores", "desk"]:
			var badge := UiKit.badge_pill(_nav_counts.get(kind, 0))
			badge.position = Vector2(24, -4)
			icon_slot.add_child(badge)
			var bl: Label = badge.get_child(0)
			live(badge, "visible", func() -> bool: return _nav_counts.get(kind, 0) > 0)
			live(bl, "text", func() -> String: return UiKit.badge_label(_nav_counts.get(kind, 0)))
		var l := lab(item[1], 14, Look.TEXT, true, false)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var c := col([icon_slot, l], 1)
		c.set_anchors_preset(Control.PRESET_FULL_RECT)
		c.offset_top = 4
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(c)
		live(c, "modulate", func() -> Color:
			if sheet.visible and (_sheet_kind == kind or kind == "desk" and _sheet_kind == "log"): return Look.GOLD
			# A page that has just opened glows until someone looks at it.
			if g.hints.get("nav_" + kind, 0) < 0: return Color.WHITE.lerp(Look.GOLD, 0.5 + 0.5 * sin(Time.get_ticks_msec() / 260.0))
			return Color.WHITE)
		h.add_child(b)
	nav.add_child(h)

## Pages stay away until there is something on them.
func _tabs_open() -> Array:
	var out := ["build", "people"]
	if Halls.open(g) or g.board: out.append("board")
	if Region.open(g): out.append("world")
	if g.goal >= 1: out.append("stores")
	return out + ["desk"]

func toggle_sight() -> void:
	main.valley.want_sight = not main.valley.want_sight
	if main.valley.want_sight: toast("Lights show how Qi runs to each door. A cross is a door it does not reach. Numbers are each room's feng shui, and how warm it is.", "info")

func _input(e: InputEvent) -> void: codex.input(e)

## The faces of our own people are read from the disk ahead of time, one after another and beside the game, so that the
## first page that shows them all does not stop to do it.
var _faces := {}  ## file to whether it has been read
var _face := ""  ## the one being read

func _meet() -> void:
	if _face:
		if ResourceLoader.load_threaded_get_status(_face) == ResourceLoader.THREAD_LOAD_IN_PROGRESS: return
		_faces[_face] = ResourceLoader.load_threaded_get(_face)
		_face = ""
	for d: Dictionary in g.disciples:
		var file := Portraits.resolved_file(Portraits.pick(d))
		if _faces.has(file): continue
		_faces[file] = null
		if ResourceLoader.load_threaded_request(file) == OK: _face = file
		return

func _process(dt: float) -> void:
	codex.tick(dt)
	if g.is_empty() or not main.playing: return
	_tick -= dt
	_hold = maxf(0, _hold - dt)
	_quiet += dt
	if _tick > 0: return
	_tick = 0.15
	if g.has("done_vigil"): _broke()
	vigil.tick()
	var left := Steward.left(g)  # asked once, for the bar below, the seals above and the desk
	_left = left
	_tidy.call_deferred()
	_nav_counts = UiKit.nav_counts(g, left)
	if draft.on and not sheet.visible and not place.visible and not modal: draft.bar()
	if not draft.on: _meet()
	_live = _live.filter(func(x: Array) -> bool: return is_instance_valid(x[0]) and not x[0].is_queued_for_deletion())
	for x: Array in _live:
		var v: Variant = x[2].call()
		if x[0].get(x[1]) != v: x[0].set(x[1], v)
	var held := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	if not held:
		if _covered != (sheet.visible and not wide):
			_covered = not _covered
			_peek = false
			alerts.visible = not _covered
			_build_top()
		if sheet.visible and _sheet_sig.is_valid():
			var s: String = _sheet_sig.call()
			if s != _sig: _rebuild(s)
		_refresh_alerts(left)
		if main.playing: near_bar.refresh(left)
		battle.refresh()
		_tell_later()
		if top.get_child_count() and (top.get_child(0).get_meta("low", []) != _low() or top.get_child(0).get_meta("stock", false) != _stock_wanted()): _build_top()
		if top.get_child_count() > 1 and top.get_child(-1).get_meta("goal", _goal_sig()) != _goal_sig():
			_goal_open = true
			_build_top()
			main.sfx.play("good")
		elif _goal_open and not _covered and not place.visible and top.get_child_count() > 1 and top.get_child(-1).get_meta("step", "") != _step_sig(Goals.next(g)): _build_top()
		if _tabs_shown != _tabs_open():
			for t: String in _tabs_open(): if not t in _tabs_shown and not g.hints.has("nav_" + t): g.hints["nav_" + t] = -1
			_build_nav()
	for line: Dictionary in g.log:
		if line.n > _seen_log and line.tone != "info": news(line)
		if line.n > _seen_log and line.text.contains(" are married"): _feel("wedding")
	if _dead >= 0 and g.fallen.size() > _dead: _feel("death")
	_dead = g.fallen.size()
	_mood()
	_seen_log = g.log_n
	if modal or _hold > 0 or moment.on or main.palm.busy(): return  # nobody is interrupted with somebody in their hand
	if g.lost and Story.open(g): Story.lost(g)
	if g.story.on and g.story.ending and not g.story.told and g.event.is_empty() and g.enemies.is_empty() and not War.on(g): story.ending()
	elif g.lost: _show_lost()
	elif g.trib: _show_trib()
	elif g.bout: _show_bout()
	elif g.event: _show_event()
	elif g.won and not g.has("won_seen"): _show_won()
	elif g.concord.get("crown", "") == "new": concord.crown()
	elif g.enemies.is_empty() and not place.visible and main.tool == "" and not Vigil.on(g):
		var id := Steward.lesson(g)
		if g.battle.unseen: battle.report()
		elif id: desk.teach(id)
		elif g.report.get("show", false) and not sheet.visible: desk.show("Today")

var _left: Variant = null  ## what waits for the master, while one look at everything lasts
func _tidy() -> void: _left = null
func left() -> Array: return _left if _left != null else Steward.left(g)

func _refresh_alerts(left := Steward.left(g)) -> void:
	var list := Sim.alerts(g, left) if place.visible == false and not Battle.on(g) and not Vigil.on(g) and not g.trib else []
	var sig := str(list)
	if sig == _alert_sig: return
	_alert_sig = sig
	for c in alerts.get_children():
		alerts.remove_child(c)
		c.queue_free()
	matters.fill(alerts, list)
	alerts.reset_size()
	_layout()

## Goes to the place where a matter can be settled.
func follow(text: String, to: int) -> void:
	if to >= 0:
		if text.contains("promise") or text.contains("rank") or text.contains("leave"): _tab = "Talk"
		elif text.contains("raise"): _tab = "Work"
		elif text.contains("fork") or text.contains("law") or text.contains("ready") or text.contains("break") or text.contains("spell"): _tab = "Qi"
		elif text.contains("demon"): _tab = "Life"
		open_disciple(to)
	elif to == -2:
		_site = -1
		afoot.pick = -1
		for s: Dictionary in g.region.sites: if text.begins_with(s.name): _site = s.id
		show_world()
	elif to == -3: board.show("Orders")
	elif to == -4: board.show("Posts")
	elif to == -5: me.gate()
	elif to == -6: me.heir()
	elif to == -7: desk.show()
	elif to == -8: treasure.show()
	elif to == -9:
		var them := Beasts.all(g).filter(func(b: Dictionary) -> bool: return Beasts.awaits(b) and text.begins_with(Beasts.call_name(b)))
		beasts.show(them[0].id if them else -1)
	elif to == -10: flags.show()
	elif to == -11: dark.show()
	elif to == -14: soul.show()
	elif to == -15: cell.show()
	elif to == -16: faith.show()
	elif to == -17: roam.show()
	elif to == -18: outer.show()
	elif to == -19:
		_site = -1
		for m: Dictionary in g.afoot.list: if text.begins_with(Afoot.name_of(g, m)): afoot.pick = m.id
		show_world()
	elif to == -20: justice.show()
	elif to == -21:
		if text.contains("chart"): charts.show()
		else: aegis.show()
	elif to == -22: story.show()
	elif to == -40: grand.beasts()
	elif to == -23: lines.show()
	elif to == -24: anchors.show()
	elif to == -25: oath.show()
	elif to == -26: concord.show("Assembly" if g.concord.doom else "Small sects")
	elif to == -27: life.show("Cliques")
	elif to == -28: life.show("Debts")
	elif to == -29: life.show("Contest")
	elif to == -30: life.show("Halls")
	elif to == -33: desk.show("Today")
	elif to == -34: desk.show("Letters")
	elif to == -31: stars.show("Sky")
	elif to == -32: stars.show("Gate")
	elif to == -12: refine.show()
	elif to == -13:
		var them: Array = g.disciples.filter(func(d: Dictionary) -> bool: return text.begins_with(d.name))
		core.show(them[0].id if them else -1)
	elif text.begins_with("Nobody"): show_people()
	elif text.begins_with("Not enough"): show_build()
	else: stores.show("Goods")

## News about somebody: a sign over their head, and one short line beside their face. A tap goes to them.
func news(line: Dictionary) -> void:
	var d := Person.find(g, line.who) if line.who >= 0 else {}
	var words := Hush.words(g, line, (Time.get_ticks_msec() - main.touched) / 1000.0, _quiet)
	if words: _quiet = 0.0
	if d.is_empty():
		if words: toast(line.text, line.tone)
		return
	main.palm.notes[d.id] = [line.tone, 0.0]
	# Most of it is only a sign over their head (sim/hush.gd). The chronicle has it all.
	if not words: return
	var said := lab(line.text, 15, Look.tone(line.tone))
	said.max_lines_visible = 1
	said.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	said.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var b := PanelContainer.new()
	b.add_theme_stylebox_override("panel", Look.box(Color(Look.INK, 0.82), 6, 4))
	b.add_child(row([Portrait.make(d, 32), said], 8))
	_ignore(b)
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	b.gui_input.connect(func(e: InputEvent) -> void:
		if not (e is InputEventMouseButton and e.pressed): return
		said.max_lines_visible = -1
		if Person.find(g, d.id) and not sheet.visible: main.focus_on(d.pos, true))
	_show_toast(b)

## One line beside a small picture, for a while.
func say_beside(pic: Control, text: String) -> void:
	var said := lab(text, 16, Look.GOLD)
	said.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Look.box(Color(Look.INK, 0.86), 6, 4))
	p.add_child(row([pic, said], 8))
	_ignore(p)
	_show_toast(p)

func toast(text: String, tone := "info") -> void:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", Look.box(Color(Look.INK, 0.88), 6, 9))
	p.add_child(lab(text, 17, Look.tone(tone) if tone != "info" else Look.TEXT))
	_show_toast(p)

func _show_toast(p: Control) -> void:
	if toasts.get_child_count() >= (1 if Battle.on(g) else 2):
		var old := toasts.get_child(0)
		toasts.remove_child(old)
		old.queue_free()
	toasts.add_child(p)
	var tw := p.create_tween()
	tw.tween_interval(4.5)
	tw.tween_property(p, "modulate:a", 0.0, 0.5)
	tw.tween_callback(p.queue_free)

var _later := []  ## good news that would only stand in front of a fight
## Honours are told when the swords are put away.
func when_quiet(text: String, tone := "good") -> void:
	if Battle.on(g) or g.enemies: _later.append([text, tone])
	else: toast(text, tone)

func _tell_later() -> void:
	if _later.is_empty() or Battle.on(g) or g.enemies or modal or toasts.get_child_count(): return
	var x: Array = _later.pop_front()
	toast(x[0], x[1])

# --- sheets ---

func _default_opener(kind: String) -> Callable:
	match kind:
		"build": return show_build
		"people": return show_people
		"log": return show_log
		"settings": return func() -> void: show_settings(false)
		"board": return board.show
		"stores": return stores.show
		"me": return me.show
		"desk": return desk.show
		"battle": return battle.show
		"souls": return soul.show
		"dark": return dark.show
		"flags": return flags.show
		"beasts": return beasts.show
		"treasures": return treasure.show
		"arms": return arms.show
		"lore": return lore.show
		"signs": return signs.show
		"teams": return teams.show
		"grand": return grand.show
		"beasts_guard": return grand.beasts
		"nine": return nine.show
		"lines": return lines.show
		"clans": return clans.show
		"mart": return mart.show
		"trade": return trade.show
		"hearth": return hearth.show
		"below": return below.show
		"wares": return wares.show
		"bank": return bank.show
		"cast": return cast.show
		"mights": return might.show
		"peers": return peers.show
		"campaign", "below": return campaign.show
		"teach": return lecture.show
		"anchors": return anchors.show
		"oath": return oath.show
		"concord": return concord.show
		"stars": return stars.show
		"cell": return cell.show
		"talisman": return talisman.show
		"faith": return faith.show
		"refine": return refine.show
		"peak": return peak.show
		"outer": return outer.show
		"court": return court.show
		"aegis": return aegis.show
		"charts": return charts.show
		"story": return story.show
		"justice": return justice.show
		"life": return life.show
		"roam": return roam.show
		_: return Callable()

func _reset_root() -> void:
	_history.clear()
	_current_opener = Callable()

func _scroll_top() -> void:
	var up: Node = body
	while up and not up is ScrollContainer: up = up.get_parent()
	if up: (up as ScrollContainer).set_deferred("scroll_vertical", 0)

## A long title first goes without its second name, then gets smaller, before anything of it is cut off.
func _fit_title(head: Label, name: String, room: float) -> void:
	var font := head.get_theme_font("font")
	var long := func(size: int) -> bool: return font.get_string_size(Zh.of(head.text), HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > room
	var tail := name.substr(name.rfind(" ") + 1)
	if long.call(24) and not Zh.on and tail and tail[0] >= "\u3000": head.text = name.trim_suffix(" " + tail)
	var size := 24
	while size > 18 and long.call(size): size -= 1
	head.add_theme_font_size_override("font_size", size)

func _open_sheet(kind: String, name: String, sig: Callable, fn: Callable, header_extra: Array = [], reopen := Callable()) -> void:
	Guard.mark("page " + kind)
	Index.looked(g, kind)
	cancel_place()
	if draft.on:
		# A list of the drawing board takes the board's place. Any other page puts the drawing away.
		if kind.begins_with("draft_"):
			place.hide()
			nav.show()
		else: draft.leave()
	# Going along the strip is not a step further in: Back still leads to where one came from.
	var beside: bool = Index.LIST.has(kind) and Index.LIST.has(_sheet_kind) and Index.LIST[kind][1] == Index.LIST[_sheet_kind][1] and Index.LIST[kind][1] != "bar"
	if not _suppress_push and not beside and sheet.visible and _current_opener.is_valid() and _sheet_kind != kind:
		_history.append(_current_opener)
		if _history.size() > 8: _history.pop_front()
	_open_seq += 1
	_sheet_kind = kind
	_current_opener = reopen if reopen.is_valid() else _default_opener(kind)
	main.valley.selected = -1
	for c in sheet.get_children():
		sheet.remove_child(c)
		c.queue_free()
	var clear := Look.box(Color.TRANSPARENT, 4, 0)
	var left_btns: Array = []
	if not _history.is_empty():
		var bk := Button.new()
		bk.custom_minimum_size = Vector2(44, 44)
		bk.add_theme_stylebox_override("normal", clear)
		bk.tooltip_text = "Back"
		bk.pressed.connect(func() -> void:
			main.sfx.play("tap")
			if not _go_back(): close_sheet())
		var bic := Icon.make("back", 22, Look.GOLD)
		bic.position = Vector2(11, 11)
		bk.add_child(bic)
		left_btns.append(bk)
	var x := Button.new()
	x.custom_minimum_size = Vector2(44, 44)
	x.add_theme_stylebox_override("normal", clear)
	x.pressed.connect(close_sheet)
	var ic := Icon.make("close", 22)
	ic.position = Vector2(11, 11)
	x.add_child(ic)
	_ask = btn("?", func() -> void:
		_help = not _help
		_rebuild(_sig))
	_ask.add_theme_stylebox_override("normal", clear)
	_ask.custom_minimum_size = Vector2(44, 44)
	_ask.size_flags_horizontal = Control.SIZE_SHRINK_END
	_ask.tooltip_text = "Explain this page"
	var grow := Button.new()
	grow.custom_minimum_size = Vector2(44, 44)
	grow.add_theme_stylebox_override("normal", clear)
	grow.tooltip_text = "Taller or shorter"
	var way := Icon.make("down" if _tall else "up", 22)
	way.position = Vector2(11, 11)
	grow.add_child(way)
	grow.pressed.connect(func() -> void:
		_tall = not _tall
		way.kind = "down" if _tall else "up"
		way.queue_redraw()
		main.sfx.play("tap")
		_layout())
	pinned = col([], 6)
	pinned.visible = false
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.scroll_deadzone = 12
	body = col([], 8)
	var inset := MarginContainer.new()
	inset.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inset.add_theme_constant_override("margin_right", 14)
	inset.add_child(body)
	scroll.add_child(inset)
	# One line only: a heading that wraps for a moment would leave the sheet too tall for good.
	var head := title(name, 24)
	head.autowrap_mode = TextServer.AUTOWRAP_OFF
	head.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_fit_title(head, name, 410.0 - 44.0 * (left_btns.size() + (2 if wide else 3)) - header_extra.size() * 44.0)
	var header_row := row(left_btns + [head] + header_extra + [_ask] + ([] if wide else [grow]) + [x], 0)
	var strip := index.strip(kind)
	sheet.add_child(col([header_row] + ([strip] if strip else []) + [pinned, scroll], 4))
	_sheet_sig = sig
	_sheet_fn = fn
	sheet.show()
	_rebuild(sig.call())
	_layout()

func _rebuild(s: String) -> void:
	_sig = s
	if pinned != null:
		for c in pinned.get_children():
			pinned.remove_child(c)
			c.queue_free()
	for c in body.get_children():
		body.remove_child(c)
		c.queue_free()
	_hinted = false
	_sheet_fn.call()
	if pinned != null: pinned.visible = pinned.get_child_count() > 0
	_ask.visible = _hinted
	_pass_drag(body)

## Lets a finger that lands on a button still scroll the list.
## A button with a line of its own may say more than fits into it.
func _wrap(n: Node) -> void:
	for c in n.get_children():
		if c is Button and n is VBoxContainer: c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_wrap(c)

func _pass_drag(n: Node) -> void:
	for c in n.get_children():
		if c is Button: c.mouse_filter = Control.MOUSE_FILTER_PASS
		elif c is Control and c.mouse_filter == Control.MOUSE_FILTER_STOP and not c is LineEdit: c.mouse_filter = Control.MOUSE_FILTER_PASS
		_pass_drag(c)

## Words that explain a page. They stay for two days after they are first seen, then wait behind the question mark.
## Reasons again, in degrees: where it starts, and what is added to it.
func degrees(why: Array) -> Control:
	var v := col([], 2)
	for i: int in why.size():
		var n: int = why[i][1]
		v.add_child(row([lab(why[i][0], 16, Look.MUTED), lab("%d°" % n if i == 0 else "%+d°" % n, 16, Look.heat(n) if i == 0 else (Color("ff9a5c") if n > 0 else Color("7cc8ff")), true, false)]))
	return v

func hint(key: String, text: String) -> void:
	_hinted = true
	if not g.hints.has(key): g.hints[key] = g.time
	if _help or g.time - g.hints[key] < 2 * Data.DAY: body.add_child(lab(text, 16, Look.MUTED))

## Long lists show their first few, and the rest when asked. `make` turns an entry into something to look at, `again` draws the page anew.
var _few := {}

func few(key: String, all: Array, make: Callable, n := 8, again := Callable(), more := "Show more: %d") -> Array:
	var most: int = n + _few.get(key, 0)
	var out: Array = all.slice(0, most).map(make)
	if all.size() > most: out.append(btn(more % (all.size() - most), func() -> void:
		_few[key] = _few.get(key, 0) + 24
		main.sfx.play("tap")
		if again.is_valid(): again.call()
		else: redo()))
	return out

## Draws the open page anew, where it stands.
func redo() -> void: _rebuild(_sheet_sig.call())

## Everybody who could be sent, the best first. Those who cannot go stand at the end, with the reason.
## `no` says why somebody cannot, `n` how good they are at it.
func choose_from(key: String, picked: Array, no: Callable, n: Callable, tap: Callable, again := Callable()) -> Control:
	var line: Array = g.disciples.map(func(d: Dictionary) -> Array: return [d, no.call(d), n.call(d)])
	line.sort_custom(func(a: Array, b: Array) -> bool: return a[2] > b[2] if (a[1] == "") == (b[1] == "") else a[1] == "")
	var all: Array = few(key, line, func(x: Array) -> Control:
		var d: Dictionary = x[0]
		var able: bool = x[1] == ""
		var on := picked.has(d.id)
		var under := lab("%d" % x[2] if able else x[1], 15, (Look.GOLD if on else Look.TEXT) if able else Look.tone("bad"), true)
		under.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		under.max_lines_visible = 2
		return tile(Portrait.make(d, 58), Lives.short(d), func() -> void: if able: tap.call(d), {"call": on, "soft": not able, "under": under}), 8, again)
	var rest: Control = all.pop_back() if all and all[-1] is Button else null
	return col([grid(all, 4)] + ([rest] if rest else []), 6)

## People to point at, four across. `on` says whom we have chosen, `under` what stands below the name ("" for nothing).
## With `most` nobody else is offered; without it a button brings the rest.
func faces(key: String, them: Array, on: Callable, tap: Callable, under := Callable(), n := 8, most := false) -> Control:
	var some: Array = few(key, them.slice(0, n) if most else them, func(d: Dictionary) -> Control:
		var how := {"call": on.call(d)}
		var text: String = under.call(d) if under.is_valid() else ""
		if text:
			var l := lab(text, 15, Look.GOLD if how.call else Look.MUTED, true)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			how.under = l
		return tile(Portrait.make(d, 54), Lives.short(d), tap.bind(d), how), n)
	var rest: Control = some.pop_back() if some and some[-1] is Button else null
	return col([grid(some, 4)] + ([rest] if rest else []), 6)

func close_sheet() -> void:
	sheet.hide()
	_few.clear()
	_sheet_kind = ""
	_history.clear()
	_current_opener = Callable()
	main.valley.selected = -1
	_sync_map_bar()

func _go_back() -> bool:
	while not _history.is_empty():
		var prev: Callable = _history.pop_back()
		if not prev.is_valid(): continue
		var before := _open_seq
		_suppress_push = true
		prev.call()
		_suppress_push = false
		if _open_seq != before: return true
	return false

func back() -> bool:
	if modal and modal.has_meta("closable"):
		if modal.has_meta("title") and modal.get_meta("title"): show_title(can_go_on)
		else: close_modal()
		return true
	if modal: return false
	if place.visible:
		if draft.on and main.tool == "" and main.valley.ghost.is_empty() and draft.chosen < 0: draft.leave()
		else: cancel_place()
		return true
	if sheet.visible:
		if _go_back(): return true
		close_sheet()
		return true
	return false

func show_build() -> void:
	if War.on(g):
		toast("Nobody builds in a secret realm" if Realm.fighting(g) else ("You are a long way from home" if Roam.here(g) else "Nothing of ours is built on their mountain"), "info")
		return
	if _toggle("build"): return
	if not _suppress_push: _reset_root()
	_open_sheet("build", "Build", func() -> String: return str([g.goal, main.valley.want_sight, _build_cat, _locked_open]), func() -> void:
		var cat_btns := []
		for cat: String in UiKit.BUILD_CATS:
			var cb := chip(cat, _build_cat == cat, func() -> void:
				_build_cat = cat
				_rebuild(_sheet_sig.call())
				_scroll_top())
			cb.add_theme_font_size_override("font_size", 15)
			cat_btns.append(cb)
		pinned.add_child(slide(cat_btns))
		if _build_cat == "Grounds":
			body.add_child(_card(row([Icon.make("sight", 28), col([lab("Qi sight is on" if main.valley.want_sight else "Qi sight", 19, Look.GOLD, true), lab("Shows ley lines, and the feng shui and warmth of every room.", 16, Look.MUTED)], 0)]), toggle_sight))
			for id: String in ["plan", "scene", "guard"]:
				if Index.under(g, id): body.add_child(_card(col([lab(Index.GROUPS[id], 19, Look.GOLD, true), lab(index.names(id), 16, Look.MUTED)], 2), index.enter.bind(id)))
			if g.goal > 0: body.add_child(_card(col([lab("Shape the grounds", 19, Look.GOLD, true), lab("Draw floors, carpets and walls. Place pagodas, lions and lotus basins.", 16, Look.MUTED)], 2), func() -> void: start_paint("slate")))
			if g.goal > 0: body.add_child(_card(col([lab("Slopes and water 依山傍水", 19, Look.GOLD, true), lab("Raise terraces, cut stairs, bridge the river, and lead a stream through a court.", 16, Look.MUTED)], 2), func() -> void: start_paint("raise")))
			return
		# Houses to look at. What each is for is said once it is in the hand.
		var have := {}
		for r: Dictionary in g.rooms: have[r.type] = have.get(r.type, 0) + 1
		var houses := []
		for type: String in Data.ROOMS:
			if not UiKit.room_matches_category(type, _build_cat) or not Goals.unlocked(g, type): continue
			var def: Dictionary = Data.ROOMS[type]
			var cost := cost_row(Sim.room_cost(type, "timber"))
			cost.alignment = BoxContainer.ALIGNMENT_CENTER
			houses.append(tile(Tile.room(type), def.name, start_place.bind(type), {"under": cost, "rim": Look.EL.get(def.el, Look.LINE), "count": have.get(type, 0)}))
		# What has just turned up for the land stands in front until somebody has looked at it.
		if _build_cat == "All":
			var fresh: Array = g.index.fresh.filter(func(k: String) -> bool: return Index.LIST[k][1] in ["plan", "scene"]).map(func(k: String) -> Control: return tile(Tile.page(Index.LIST[k][1], Vector2(96, 84)), IndexPage.plain(k), index.open.bind(k), {"call": true}))
			houses = fresh + houses
			houses.append(tile(Tile.pic(func() -> Texture2D: return Tile.picture("trees/cherry"), Vector2(96, 84)), "Everything for the land", _to_grounds))
			if Refit.open(g): houses.append(tile(Tile.pic(func() -> Texture2D: return Tile.picture("anchors/crow"), Vector2(96, 84)), "Specialty rooms 五行秘室", anchors.show))
		body.add_child(grid(houses, 3))
		var locked: Array = Data.ROOMS.keys().filter(func(t: String) -> bool: return not Goals.unlocked(g, t) and UiKit.room_matches_category(t, _build_cat))
		if locked:
			body.add_child(chip("Upcoming (%d)" % locked.size(), _locked_open, func() -> void:
				_locked_open = not _locked_open
				_rebuild(_sheet_sig.call())))
			if _locked_open:
				body.add_child(lab("Reach your next goals to learn these.", 16, Look.MUTED))
				body.add_child(grid(locked.map(func(t: String) -> Control: return tile(Tile.room(t, "timber", Vector2(96, 70), true), Data.ROOMS[t].name, func() -> void: toast(Data.ROOMS[t].desc, "info"), {"soft": true})), 3)))

func _to_grounds() -> void:
	_build_cat = "Grounds"
	_rebuild(_sheet_sig.call())
	_scroll_top()

func _toggle(kind: String) -> bool:
	if not _suppress_push and sheet.visible and _sheet_kind == kind:
		close_sheet()
		return true
	return false

## A tappable panel holding arbitrary content, with bronze top bevel and right chevron affordance.
func _card(content: Control, cb: Callable) -> Control:
	var p := PanelContainer.new()
	# The whole card answers to the finger, its rim too.
	var box := Look.card_box(false)
	var pad := MarginContainer.new()
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side: String in ["left", "top", "right", "bottom"]:
		pad.add_theme_constant_override("margin_" + side, int(box["content_margin_" + side]))
		box["content_margin_" + side] = 0
	p.add_theme_stylebox_override("panel", box)
	var b := Button.new()
	for s: String in ["normal", "hover", "disabled"]: b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
	b.add_theme_stylebox_override("pressed", Look.box(Color(1, 0.92, 0.72, 0.12), 4, 0))
	b.pressed.connect(func() -> void:
		main.sfx.play("tap")
		cb.call())
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var wrap := row([content, Icon.make("chevron", 14, Color(Look.MUTED, 0.72))], 6)
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ignore(wrap)
	pad.add_child(wrap)
	p.add_child(pad)
	p.add_child(b)
	return p

## One line that can be pushed sideways, for more buttons than fit across.
func slide(kids: Array) -> ScrollContainer:
	var line := row(kids, 5)
	for c: Node in kids: if c is Control: c.mouse_filter = Control.MOUSE_FILTER_PASS
	var box := ScrollContainer.new()
	box.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	box.scroll_deadzone = 12
	box.add_child(line)
	var on: Array = kids.filter(func(c: Node) -> bool: return c.get_meta("on", false))
	if on: box.ready.connect(_into_view.bind(box, on[0]))
	return box

func _into_view(box: ScrollContainer, c: Control) -> void:
	await get_tree().process_frame
	if is_instance_valid(box) and is_instance_valid(c): box.ensure_control_visible(c)

## Pictures side by side.
func grid(all: Array, across := 3) -> GridContainer:
	var out := GridContainer.new()
	out.columns = across
	out.add_theme_constant_override("h_separation", 6)
	out.add_theme_constant_override("v_separation", 6)
	out.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c: Control in all: out.add_child(c)
	return out

## "Beast keeper 驯兽师" is one name too many for a small tile. In Chinese the text is looked up whole.
static func short_name(s: String) -> String:
	if Zh.on: return s
	var cut := s.rfind(" ")
	return s.left(cut) if cut > 0 and s.unicode_at(cut + 1) >= 0x3000 else s

## One line beside a small picture. Pressed, it says the rest.
func brief(pic: Control, text: String, tone := "info", more := "") -> Control:
	var said := lab(text, 16, Look.tone(tone) if tone != "info" else Look.TEXT)
	said.max_lines_visible = 1
	said.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var rest := lab(more, 15, Look.MUTED)
	rest.visible = false
	var words := col([said, rest], 0)
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pic.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return _card(row([pic, words], 8), func() -> void:
		said.max_lines_visible = -1 if said.max_lines_visible == 1 else 1
		rest.visible = more != "" and said.max_lines_visible < 0)

## A picture with a name under it. how: under (a Control), rim (Color), count (int), sign (what they do), call (true: wants something), soft.
func tile(pic: Control, name: String, cb: Callable, how := {}) -> Control:
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.clip_contents = true
	var box := Look.card_box(false)
	for side: String in ["left", "top", "right", "bottom"]: box["content_margin_" + side] = 4
	if how.has("rim"):
		box.border_color = Color(how.rim, 0.8)
		box.border_width_bottom = 3
	if how.get("call", false):
		box.border_color = Look.GOLD
		box.set_border_width_all(2)
	p.add_theme_stylebox_override("panel", box)
	var said := lab(short_name(name), 15, Look.MUTED if how.get("soft", false) else Look.TEXT, true)
	said.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	said.max_lines_visible = how.get("lines", 2)
	pic.size_flags_horizontal = Control.SIZE_EXPAND_FILL if pic is Tile else Control.SIZE_SHRINK_CENTER
	var held := col([pic, said] + ([how.under] if how.has("under") else []), 2)
	held.alignment = BoxContainer.ALIGNMENT_CENTER
	p.add_child(held)
	var over := Control.new()
	p.add_child(over)
	if how.get("count", 0):
		# How many we have. Not the red pill: nobody is asking for anything.
		var n := PanelContainer.new()
		n.add_theme_stylebox_override("panel", Look.box(Color(Look.LACQUER.darkened(0.35), 0.92), 10, 3, Look.GOLD.darkened(0.25), 1))
		n.add_child(lab("×%d" % how.count, 14, Look.GOLD, true, false))
		over.add_child(n)
	if how.get("sign", ""):
		var s := Tile.sign_of(how.sign)
		s.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		s.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		over.add_child(s)
	_ignore(p)
	var b := Button.new()
	for s: String in ["normal", "hover", "disabled"]: b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
	b.add_theme_stylebox_override("pressed", Look.box(Color(1, 0.92, 0.72, 0.16), 4, 0))
	b.set_meta("says", name)
	b.pressed.connect(func() -> void:
		main.sfx.play("tap")
		cb.call())
	p.add_child(b)
	return p

## One of ours: the face, what they are at, how far their Qi has come. A gold rim means they want something from you.
func face_tile(d: Dictionary, cb: Callable, number := "", ask := "") -> Control:
	var hurt: bool = d.downed or not d.ill.is_empty() or d.hp < Person.max_hp(d) * 0.6
	var filled := bar(func() -> float: return d.hp / Person.max_hp(d), Look.CINNABAR, 6) if hurt else bar(func() -> float: return d.qi / Cultivation.need(d) if Cultivation.grows(g, d) else 1.0, Look.GOLD, 6)
	var under: Control = col([lab(number, 15, Look.GOLD, true, false), filled], 2) if number else filled
	if number: (under.get_child(0) as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return tile(Portrait.make(d, 74), Lives.short(d), cb, {"under": under, "sign": Tile.work(d), "call": ask != ""})

func _ignore(n: Node) -> void:
	for c in n.get_children():
		if c is Control: c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ignore(c)

func show_people() -> void:
	if _toggle("people"): return
	if not _suppress_push: _reset_root()
	_open_sheet("people", "Disciples", func() -> String: return g.standing.call.get("kind", "") + _sort + _who + str(_rows) + str(int(g.time / 200) if _sort else 0) + str(g.gate.size()) + str(Steward.left(g).map(func(a: Dictionary) -> String: return a.key)) + str(g.disciples.map(func(d: Dictionary) -> Array: return [d.id, d.stage, d.focus, d.law, d.rank, d.job.get("id", ""), d.gear.values().map(func(it: Dictionary) -> int: return it.tier)]), g.region.trips.map(func(t: Dictionary) -> String: return t.stage)), func() -> void:
		var asks := {}
		for a: Dictionary in Steward.left(g): if a.to >= 0 and not asks.has(a.to): asks[a.to] = a.text
		var by := stats.order(_sort)
		if g.disciples.size() > 12:
			body.add_child(slide(["All", "Asking", "Hurt or ill", "No post"].map(func(k: String) -> Control: return chip(k, _who == k, _show_who.bind(k))) + range(Data.RANKS.size()).map(func(i: int) -> Control: return chip("%s %d" % [Data.RANKS[i], Person.folk(g).filter(func(d: Dictionary) -> bool: return d.rank == i).size()], _who == Data.RANKS[i], _show_who.bind(Data.RANKS[i])))))
		var line: Array = Person.folk(g)
		if _sort: line.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return by[2].call(a) > by[2].call(b))
		var ordered: Array = line if _sort else line.filter(func(x: Dictionary) -> bool: return asks.has(x.id)) + line.filter(func(x: Dictionary) -> bool: return not asks.has(x.id))
		if g.disciples.size() > 12 and _who != "All":
			ordered = ordered.filter(func(d: Dictionary) -> bool:
				match _who:
					"Asking": return asks.has(d.id)
					"Hurt or ill": return d.downed or not d.ill.is_empty() or d.hp < Person.max_hp(d) * 0.6
					"No post": return d.job.is_empty() and d.mission < 0
				return Data.RANKS[d.rank] == _who)
			if ordered.is_empty(): body.add_child(lab("Nobody.", 17, Look.MUTED))
		_people_order.clear()
		for d: Dictionary in ordered: _people_order.append(int(d.id))
		# Whoever is waiting for an answer stands in front, unless the master asked for an order.
		var you := [tile(Portrait.make(Master.face(g), 74), "You", me.show, {"rim": Look.GOLD})] if _who == "All" else []
		body.add_child(grid(you + ordered.slice(0, ROWS + _rows).map(func(d: Dictionary) -> Control: return face_tile(d, open_disciple.bind(d.id), by[3] % by[2].call(d) if by[3] else "", asks.get(d.id, ""))), 4))
		if ordered.size() > ROWS + _rows: body.add_child(btn("Show more: %d" % (ordered.size() - ROWS - _rows), func() -> void: _rows += ROWS))
		# The faces come first. What can be said to all of them at once stands below.
		body.add_child(btn("Sorted by: %s" % by[1].to_lower(), func() -> void: stats.ask_order(_sort, func(k: String) -> void:
			_sort = k
			_rebuild(_sheet_sig.call()))))
		cast.strip()
		if g.disciples.size() > 5:
			var call: String = g.standing.call.get("kind", "")
			body.add_child(lab("A word to all 传令", 17, Look.GOLD, true))
			body.add_child(flow([chip("As they were", call == "", func() -> void:
				Steward.call_all(g, "")
				main.save())] + Steward.CALLS.keys().map(func(k: String) -> Button: return chip(Steward.CALLS[k][0], call == k, func() -> void:
				Steward.call_all(g, k)
				toast(Steward.CALLS[k][1], "info")
				main.save()))))
		var ways := []
		for x: Array in [["oath", "The way of the sect 道统", oath.show], ["lines", "Teachers and pupils 师承", lines.show], ["clans", "Families 家族", clans.show]]: if Index.known(g, x[0]): ways.append(btn(x[1], x[2]))
		if ways: body.add_child(flow(ways))
		if Halls.open(g): body.add_child(btn("Life in the sect 门中百态", life.show))
		if War.on(g): body.add_child(lab("%d more are at home, and know nothing yet." % g.away.disciples.size(), 16, Look.MUTED))
		for t: Dictionary in g.region.trips:
			for d: Dictionary in t.party:
				body.add_child(_card(row([Portrait.make(d, 60), col([lab(d.name, 19, Look.TEXT, true), lab("%s %s" % [{"out": "On their own way to" if t.own else "Travelling to", "roam": "Walking the world with you, on the way to", "camp": "Waiting below", "siege": "Camped below", "inside": "Inside, at", "kept": "Behind the closed gate at", "back": "Coming home from", "lost": "Held by" if t.get("captive", "") else "Trapped at"}[t.stage], Region.site(g, t.site).name if Region.site(g, t.site).known else "the mist"], 16, Look.MUTED)], 2)], 10), show_world))
		for c: Dictionary in g.children: body.add_child(_card(row([Portrait.make(c, 44), lab(_child_line(c), 17, Look.MUTED)], 10), func() -> void: clans.child(c.id)))
		body.add_child(lab("Beds for %d. The gate opens to everyone on the first of spring, in %d days." % [Events.beds(g), Admission.days_left(g)], 16, Look.MUTED))
		body.add_child(btn("Who may stay", me.show)))

func _show_who(k: String) -> void:
	_who = k
	_rows = 0

func _child_line(c: Dictionary) -> String:
	var them: Array = c.parents.map(func(id: int) -> Dictionary: return Person.any(g, id)).filter(func(d: Dictionary) -> bool: return not d.is_empty())
	var years := int((g.time - c.since) / float(Data.DAY))
	var out := "%s, %d, child of %s" % [c.name, years, Region.names(them) + (" and you" if c.get("mine", false) else "")] if them or c.get("mine", false) else "%s, %d, brought up by all of us" % [c.name, years]
	if c.get("past", {}).get("name", ""): out += ". Once %s" % c.past.name
	return out

func _step_disciple(dir: int) -> void:
	var live_ids: Array = g.disciples.map(func(d: Dictionary) -> int: return int(d.id))
	var nxt := UiKit.step_disciple(_people_order, main.valley.selected, dir, live_ids)
	if nxt < 0 or nxt == main.valley.selected: return
	_suppress_push = true
	open_disciple(nxt)
	_suppress_push = false

func open_disciple(id: int) -> void:
	var d := Person.find(g, id)
	if d.is_empty(): return
	var step_btns: Array = []
	if g.disciples.size() > 1:
		var clear := Look.box(Color.TRANSPARENT, 4, 0)
		for spec: Array in [["prev", -1], ["next", 1]]:
			var sb := Button.new()
			sb.custom_minimum_size = Vector2(44, 44)
			sb.add_theme_stylebox_override("normal", clear)
			var sic := Icon.make(spec[0], 20, Look.GOLD)
			sic.position = Vector2(12, 12)
			sb.add_child(sic)
			var d_dir: int = spec[1]
			sb.pressed.connect(func() -> void:
				main.sfx.play("tap")
				_step_disciple(d_dir))
			step_btns.append(sb)
	_open_sheet("person", d.name, func() -> String:
		if not g.disciples.has(d): return "gone"
		return str([wide, _tab, self_.sig(), d.stage, d.law, d.focus, d.prio, d.scars, d.moodlets.size(), Cultivation.is_full(d), g.pills, d.ambition_done, d.ill.is_empty(), d.plan.get("kind", ""), d.plan.get("step", 0), _use_pill, d.tree, d.flesh.on, Flesh.ripe(d), person.sig(d), d.wish.get("text", ""), d.wish.get("done", false), d.mem.size(), int(g.time / 100), Trib.ready(g, d)]),
		func() -> void:
			if not g.disciples.has(d):
				if not _go_back(): close_sheet.call_deferred()
				return
			_person_body(d), step_btns, func() -> void: open_disciple(id))
	main.valley.selected = id
	main.focus_on(d.pos)

func _person_body(d: Dictionary) -> void:
	var what: String = Cultivation.title(d) + " " + Cultivation.han(d) + (", %s core %s" % [d.core.to_lower(), Data.CORES[d.core][1]] if d.core else "")
	var ident := PanelContainer.new()
	ident.add_theme_stylebox_override("panel", Look.well_box(8))
	ident.add_child(row([Portrait.make(d, 72), col([
		lab(what, 18, Look.GOLD, true),
		lab(Myself.rank_text(d) + (". %s" % Data.PATHS[d.path].name if d.path else "") + (", \"%s\"" % Titles.full(d) if d.title else ""), 15, Look.TEXT),
		live(lab("", 15, Look.MUTED), "text", func() -> String: return Brain.describe(d, g) + (" because %s" % d.why if d.why and not d.task.is_empty() and d.task.kind not in ["eat", "sleep", "fight", "flee", "rest"] else "")),
		row([lab("Health", 15, Look.MUTED, false, false), bar(func() -> float: return d.hp / Person.max_hp(d), Look.CINNABAR, 8)], 6)], 2)], 10))
	var mine := Myself.is_me(d)
	if mine and _tab in ["Talk", "Ties"] or not mine and _tab == "Daily life": _tab = "Daily life" if mine else "Talk"
	var show_gear: bool = not (g.goal < 8 and not g.vault and not d.gear and _tab != "Gear")
	var row1_names: Array = ["Self", "Qi", "Work", "Ties"] if not mine else ["Daily life", "Self", "Qi"]
	var row2_names: Array = ["Talk", "Gear", "Life"] if show_gear else ["Talk", "Life"]
	if mine: row2_names = ["Work", "Gear", "Life"] if show_gear else ["Work", "Life"]
	var tab_rows := col([], 4)
	for group: Array in [row1_names, row2_names]:
		var tr := row([], 5)
		for t: String in group:
			var b := chip(t, _tab == t, func() -> void:
				_tab = t
				_rebuild(_sheet_sig.call())
				_scroll_top())
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			for s: String in ["normal", "hover", "pressed"]:
				var tight: StyleBox = Look.pill_box(_tab == t)
				tight.content_margin_left = 4
				tight.content_margin_right = 4
				tight.content_margin_top = 4
				tight.content_margin_bottom = 4
				b.add_theme_stylebox_override(s, tight)
			tr.add_child(b)
		tab_rows.add_child(tr)
	if wide or (sheet.size.y > 0 and sheet.size.y < 400):
		pinned.add_child(tab_rows)
		body.add_child(ident)
	else:
		pinned.add_child(ident)
		pinned.add_child(tab_rows)
	match _tab:
		"Self": stats.show(d)
		"Qi": _tab_qi(d)
		"Work": _tab_work(d)
		"Talk": person.talk(d)
		"Daily life": self_.orders(d)
		"Ties": ties.show(d)
		"Gear": person.gear(d)
		"Life": _tab_life(d)

func _tab_qi(d: Dictionary) -> void:
	if d.stage >= 4 and not d.path: person.fork(d)
	if Cultivation.grows(g, d):
		body.add_child(live(lab("", 17, Look.TEXT, true), "text", func() -> String: return "Qi %d of %d" % [d.qi, Cultivation.need(d)]))
		body.add_child(bar(func() -> float: return d.qi / Cultivation.need(d), Look.GOLD, 12))
	body.add_child(btn("See all the realms", func() -> void: Ladder.realms(self, d)))
	if d.stage or d.flesh.on: law.doors(d)
	might.section(d)
	spell.section(d)
	if not d.law:
		body.add_child(section("Choose a law"))
		body.add_child(lab("A strong root makes its law much faster. Changing later costs half of the Qi, and every mark.", 16, Look.MUTED))
		_laws(d)
		return
	if d.stage == 3:
		var o := Cultivation.odds(g, d, _use_pill and g.pills.foundation > 0)
		body.add_child(section("Breakthrough to Foundation: %d%%" % o.chance))
		body.add_child(reasons(o.why))
		if g.pills.foundation > 0:
			body.add_child(chip("Use a Foundation pill" if not _use_pill else "Using a Foundation pill", _use_pill, func() -> void: _use_pill = not _use_pill))
		body.add_child(lab("Failure costs 40% of their Qi, wounds them and leaves a lasting scar.", 16, Look.tone("bad")))
		var b := btn("Attempt breakthrough", func() -> void: _break(d), true)
		var no := Vigil.problem(g, d)
		b.disabled = no != ""
		if no: b.text = no
		body.add_child(b)
	elif Golden.near(d):
		body.add_child(section("At the gate of the golden core"))
		var f := Golden.forecast(g, d)
		body.add_child(lab("Nine grades, and it is still open which. Today: %s." % Golden.grade_text(f[0]), 17))
		body.add_child(btn("Prepare the golden core", func() -> void: core.show(d.id), true))
	elif d.stage >= 6 and Cultivation.grows(g, d):
		body.add_child(section("Heavenly tribulation"))
		beyond.storm(body, d.stage)
		var why := Trib.wards(g, d, _use_pill and g.pills.thunder > 0)
		if why:
			body.add_child(lab("These soften every strike:", 16, Look.MUTED))
			body.add_child(reasons(why, true))
		if g.pills.thunder > 0: body.add_child(chip("Using a Thunder-ward pill" if _use_pill else "Use a Thunder-ward pill", _use_pill, func() -> void: _use_pill = not _use_pill))
		if Reckon.open(g): dao.offer(body, func() -> void: _rebuild(""))
		body.add_child(lab("Nine strikes. They can die. You can call them back between strikes. Go in at full health.", 16, Look.tone("bad")))
		var b := btn("Face the tribulation", func() -> void:
			Trib.start(g, d, _use_pill)
			Vigil.attend(g, d)
			close_sheet(), true)
		b.disabled = not Trib.ready(g, d)
		if b.disabled: b.text = "Build a thunder altar first" if Trib.altar(g).is_empty() else ("Wait until the valley is safe" if g.enemies else "Fill their Qi first")
		body.add_child(b)
	elif d.stage >= Endless.TOP:
		body.add_child(lab("There is nothing left here for them to learn. If they go, everyone who stays will gather Qi 6% faster, for good.", 17))
		body.add_child(btn("Let them ascend", func() -> void: _confirm("Let %s ascend?" % Lives.short(d), "They leave the mountain for ever, and take only what they carry.", "Say goodbye", func() -> void: Endless.ascend(g, d)), true))
	elif d.stage == 7:
		body.add_child(lab("The core turns by itself now. Hunger and sleep barely touch them.", 17))
	beyond.section(d)
	if Cultivation.grows(g, d):
		var halls: Array = g.rooms.filter(func(r: Dictionary) -> bool: return r.type in Data.SEATS and r.done)
		var best := {}
		for r: Dictionary in halls:
			if best.is_empty() or Cultivation.qi_rate(g, d, r) > Cultivation.qi_rate(g, d, best): best = r
		body.add_child(section("Meditating gives %.1f Qi an hour" % (Cultivation.qi_rate(g, d, best) * Data.HOUR)))
		body.add_child(reasons(Cultivation.qi_reasons(g, d, best), true))
	body.add_child(section("Insight"))
	body.add_child(row([bar(func() -> float: return d.insight / 100.0, Look.EL.water), live(lab("", 16, Look.TEXT, true, false), "text", func() -> String: return str(int(d.insight)))]))
	body.add_child(section(Data.LAWS[d.law].name))
	body.add_child(lab(Data.LAWS[d.law].desc, 16, Look.MUTED))
	body.add_child(btn("Change law", func() -> void: _law_dialog(d)))

func _laws(d: Dictionary) -> void:
	var order: Array = Data.LAWS.keys()
	order.sort_custom(func(a: String, b: String) -> bool: return d.roots[Data.LAWS[a].el] > d.roots[Data.LAWS[b].el])
	for l: String in order:
		if l == d.law or not Laws.known(g, l): continue
		var law: Dictionary = Data.LAWS[l]
		var into: Control = modal.get_meta("body") if modal else body
		into.add_child(_card(col([row([lab(law.name, 18, Look.TEXT, true), lab("%s root %d" % [Data.EL_NAME[law.el], d.roots[law.el]], 16, Look.EL[law.el], true, false)]), lab(law.desc, 16, Look.MUTED)], 0), func() -> void:
			Cultivation.choose_law(g, d, l)
			main.sfx.play("good")
			if modal: close_modal()))

func _law_dialog(d: Dictionary) -> void:
	_modal("Change law", "%s will lose half of the Qi gathered in this stage, and starts the new tree from its root." % d.name, true)
	_laws(d)
	law.lost(modal.get_meta("body"))
	modal.get_meta("body").add_child(btn("Keep %s" % Data.LAWS[d.law].name, close_modal))

## They sit down where everybody can see it, and the valley holds its breath (see Vigil).
func _break(d: Dictionary) -> void:
	if not Vigil.begin(g, d, _use_pill): return
	close_sheet()
	main.set_speed(1)
	main.cam.zoom = Vector2(1.7, 1.7)
	main.focus_on(Vector2(g.vigil.at))
	main.sfx.play("gong", 0.7, -6)
	main.save()

## What came of it: first it is seen on the mountain, and then it is said.
func _broke() -> void:
	var x: Dictionary = g.done_vigil
	g.erase("done_vigil")
	var d := Person.any(g, x.who)
	if d.is_empty(): return
	_hold = 2.2
	main.linger(1.4)
	main.valley.shake = 1.0
	main.sfx.play("thunder", 1.3)
	main.sfx.play("good" if x.won else "bad")
	main.save()
	get_tree().create_timer(2.0).timeout.connect(func() -> void:
		if modal or not main.playing: return
		_modal("The Foundation holds" if x.won else "The Qi scatters", ("%s opens their eyes, and the whole mountain seems to breathe with them. Their health, strength and stamina have grown." if x.won else "%s survives, but something inside has cracked. They kept 60%% of their Qi and gained 12 insight, so the next attempt starts wiser.") % d.name, true)
		modal.get_meta("body").add_child(btn("Continue", close_modal, true)))

func _tab_work(d: Dictionary) -> void:
	halls.person(d)
	body.add_child(section("Focus"))
	var chips := []
	for f: String in Data.FOCI: chips.append(chip(Data.FOCI[f].name, d.focus == f, func() -> void: Person.set_focus(d, f)))
	body.add_child(flow(chips))
	body.add_child(lab(Data.FOCI[d.focus].desc if d.focus != "custom" else "Your own mix of priorities", 16, Look.MUTED))
	body.add_child(section("Priorities"))
	for job: String in Data.JOBS:
		var r := row([lab(Data.JOB_NAME[job], 17)], 4)
		for v in 4:
			var b := chip(["Off", "Low", "Mid", "High"][v], d.prio[job] == v, func() -> void: Person.set_prio(d, job, v))
			b.custom_minimum_size.x = 56
			b.add_theme_font_size_override("font_size", 16)
			for s: String in ["normal", "hover", "pressed"]:
				var sb := Look.box(Look.MALACHITE.darkened(0.15) if d.prio[job] == v else Look.RAISED, 6, 8, Look.GOLD, 1 if d.prio[job] == v else 0)
				sb.content_margin_left = 6
				sb.content_margin_right = 6
				b.add_theme_stylebox_override(s, sb)
			r.add_child(b)
		body.add_child(r)

func _tab_life(d: Dictionary) -> void:
	for n: Array in [["Food", "food", Look.EL.earth], ["Rest", "rest", Look.EL.water], ["Mood", "mood", Look.MALACHITE]]:
		body.add_child(row([lab(n[0], 17), bar(func() -> float: return d[n[1]] / 100.0, n[2], 10), live(lab("", 16, Look.TEXT, true, false), "text", func() -> String: return str(int(d[n[1]])))]))
	body.add_child(row([lab("Warmth", 17), live(lab("", 16, Look.TEXT, true, false), "text", func() -> String: return "%d°" % roundi(d.warm))]))
	body.add_child(live(lab("", 16, Look.MUTED), "text", func() -> String: return Climate.text(d)))
	if d.ill: body.add_child(lab("%s. Better in %d hours. Works slower until then." % [Climate.ILL[d.ill.kind][0], maxi(1, ceili((d.ill.until - g.time) / float(Data.HOUR)))], 16, Look.tone("bad")))
	if d.plan:
		body.add_child(section("Has set their heart on 志向"))
		body.add_child(lab(Plans.name_of(g, d) + ".", 18, Look.GOLD, true))
		var steps: Array = Plans.KINDS[d.plan.kind].steps
		for i: int in steps.size():
			body.add_child(row([lab(steps[i][0], 16, Look.tone("good") if i < d.plan.step else (Look.TEXT if i == d.plan.step else Look.MUTED)), lab("Done" if i < d.plan.step else ("Later" if i > d.plan.step else ""), 16, Look.tone("good") if i < d.plan.step else Look.MUTED, true, false)]))
			if i == d.plan.step: body.add_child(bar(func() -> float: return clampf(Plans.part(g, d), 0, 1) if d.plan else 1.0, Look.GOLD, 10))
	peers.section(d)
	cast.past(d)
	var told := Habit.told(d)
	if told:
		body.add_child(section("What life has taught them"))
		for x: Array in told: body.add_child(lab(x[0] + ".", 16, Look.tone(x[1]) if x[1] != "info" else Look.TEXT))
	if d.wish:
		body.add_child(section("Today's wish"))
		body.add_child(lab(d.wish.text + (". Done." if d.wish.done else "."), 17, Look.tone("good") if d.wish.done else Look.TEXT))
	person.family(d)
	body.add_child(section("Mood is moving towards %d" % Person.mood_target(d)))
	body.add_child(reasons(Person.mood_reasons(d)))
	body.add_child(section("Remembers"))
	for m: Dictionary in Mind.strongest(g, d, 6):
		body.add_child(lab("%s. Day %d." % [m.text, int(m.t / Data.DAY) + 1], 16, Look.signed_color(m.val)))
	body.add_child(section("Ambition: %s" % Data.AMBITIONS[d.ambition][0].to_lower()))
	body.add_child(lab("Fulfilled. Mood is lifted for good." if d.ambition_done else "%s. Fulfilling it gives 20 insight and a lasting better mood." % Data.AMBITIONS[d.ambition][1], 16, Look.MUTED))
	if d.get("toxin", 0.0) >= 1:
		body.add_child(section("Pill poison %d" % d.toxin))
		body.add_child(lab("Every pill leaves a little behind. It slows Qi, and above 65 it makes people ill. It fades by itself, and they leave everyday pills alone above 40.", 16, Look.MUTED))
	if d.scars:
		body.add_child(section("Scars"))
		for s: String in d.scars: body.add_child(lab("%s. %s" % Data.SCARS[s], 16, Look.tone("bad")))
	ties.story(d)

## The grade of a building, and what the next one would bring.
func _grade_part(r: Dictionary) -> void:
	body.add_child(section(Works.title(r)))
	if Works.grade(r) > 1: for t: String in Works.gains(r.type, Works.grade(r)): body.add_child(lab(t + ".", 16, Look.MUTED))
	if r.has("up"):
		body.add_child(lab("Being raised to %s. It stays in use meanwhile." % Works.NAMES[Works.grade(r) + 1], 17))
		body.add_child(bar(func() -> float: return r.get("up", 1.0), Look.tone("good"), 12))
		body.add_child(btn("Stop, returns %s" % Sim.cost_text(Works.cost(r, Works.grade(r) + 1)), func() -> void: Works.stop(g, r.id)))
		return
	if not r.done or Works.grade(r) >= Works.TOP: return
	var next := Works.grade(r) + 1
	var no := Works.problem(g, r)
	var c := col([row([lab("Raise it to %s" % Works.NAMES[next], 18, Look.GOLD, true), cost_row(Works.cost(r, next))])] + Works.gains(r.type, next).map(func(t: String) -> Control: return lab(t, 16, Look.MUTED)), 4)
	body.add_child(c)
	var b := btn(no if no else "Raise it", func() -> void:
		if Works.begin(g, r.id):
			main.sfx.play("good", 0.75)
			toast("Marked for raising. Disciples will do the work."), true)
	b.disabled = no != ""
	body.add_child(b)

func open_room(id: int) -> void:
	var r := Brain.room(g, id)
	if r.is_empty(): return
	var def: Dictionary = Data.ROOMS[r.type]
	if War.on(g):
		if not Roam.here(g): toast("%s of the %s" % [def.name, Sects.ALL[g.raid_sect].name])
		return
	_open_sheet("room", Refit.name_of(r), func() -> String: return str([r.done, Works.grade(r), r.get("anchor", {}), r.get("spec", {}), r.has("remake"), g.vault.size(), r.has("up"), r.get("ware", ""), r.get("pace", 1), wares.stamp(r), g.rooms.size(), g.rooms.has(r), g.rooms.filter(func(o: Dictionary) -> bool: return o.done).size()]), func() -> void:
		if not g.rooms.has(r):
			if not _go_back(): close_sheet.call_deferred()
			return
		body.add_child(lab(def.desc, 17, Look.MUTED))
		if r.done and r.type == "great": body.add_child(btn("Enter the hall", func() -> void: court.show(), true))
		if r.type == "great" and r.done and Aegis.open(g): body.add_child(btn("The great formation", func() -> void: aegis.show()))
		if r.done and r.type == "teach": body.add_child(btn("Enter the teaching hall", func() -> void: lecture.show(), true))
		if r.done and r.type == "law": body.add_child(btn("Hear the cases", func() -> void: justice.show(), true))
		if r.done and r.type == "stars": body.add_child(btn("Look at the sky", func() -> void: stars.show("Sky"), true))
		if r.done and r.type == "guest": body.add_child(btn("See the guests", func() -> void: concord.show("Guests"), true))
		if not r.done:
			body.add_child(lab("Under construction. Disciples who can build will come when free.", 17))
			body.add_child(bar(func() -> float: return r.progress, Look.GOLD, 12))
		elif r.type in ["field", "garden"]:
			body.add_child(live(lab("", 17), "text", func() -> String: return "Waiting to be planted" if r.growth < 0 else ("Ready to harvest" if r.growth >= 1 else "Growing, %d%%" % (r.growth * 100))))
		if Works.GIVES.has(r.type): _grade_part(r)
		var s := FengShui.score(g, r)
		body.add_child(section("Feng shui %+d, %s" % [s.score, FengShui.grade(s.score).to_lower()]))
		body.add_child(reasons(s.why))
		var home := Precinct.of(g, r)
		if home: body.add_child(btn("It stands in the %s" % Precinct.title(home), precinct.open.bind(home.id)))
		body.add_child(lab("%s built of %s. Element: %s." % [def.name, Data.MATS[r.mat].name.to_lower(), Data.EL_NAME[Essence.element(r)].to_lower()], 16, Look.MUTED))
		anchors.part(r)
		if r.done:
			var t := Climate.reading(g, r)
			body.add_child(section("Warmth %d°, %s" % [roundi(t.at), Climate.word(t.at).to_lower()]))
			body.add_child(degrees(t.why))
		if r.type not in Layout.FIELD: body.add_child(flow(_steps_from(r)))
		if r.done and r.type in ["bell", "great"] and Baton.bell(g) == r:
			var no := Baton.ring_problem(g)
			var ring := btn(no if no else "Ring the bell and call everyone", main.hands.bell, true)
			ring.disabled = no != ""
			body.add_child(ring)
		if r.done and r.type == "forge": body.add_child(btn("Forge with your own hands 亲手铸兵", func() -> void: anvil.show(), true))
		if r.done and r.type == "ancestral": body.add_child(btn("See the tablets", func() -> void: soul.show(), true))
		if r.done and r.type == "cell": body.add_child(btn("See the prisoners", func() -> void: cell.show(), true))
		if r.done and r.type == "outer": body.add_child(btn("See the outer court", func() -> void: outer.show(), true))
		if r.done and r.type in Goods.NEEDY: body.add_child(goods.said(r))
		if r.done and r.type == Goods.ROOM: body.add_child(btn("See the goods on the way", goods.show, true))
		if r.done and r.type == "relay": body.add_child(btn("See the flying beasts", func() -> void: relay.show(), true))
		if r.done and r.type == "den": body.add_child(btn("See the beasts", func() -> void: beasts.show(), true))
		if r.done and r.type == "alchemy": body.add_child(btn("Work the furnace by hand", furnace.show, true))
		if r.done and r.type in ["forge", "loom"]: body.add_child(btn("Work the forge by hand", func() -> void: furnace.show(true), true))
		if r.done and r.type == "workshop":
			wares.part(r, body)
			dao.part(r, body)
		if r.done and r.type == "bank": body.add_child(btn("Stones and oaths 灵石庄", func() -> void: bank.show("Notes")))
		if r.type == "alchemy": body.add_child(btn("Set pill orders", func() -> void: stores.show("Pills")))
		if r.type in ["forge", "loom"]: body.add_child(btn("Set orders", func() -> void: stores.show("Armoury")))
		if r.type == "library": body.add_child(btn("See our arts", func() -> void: lore.show()))
		if r.done: body.add_child(btn("Move it somewhere else", func() -> void: start_move(r)))
		var back := Sim.cost_text(Sim.refund(r))
		body.add_child(btn("Take down, returns %s" % back if r.done else "Cancel, returns %s" % back, func() -> void:
			_confirm("Take down the %s?" % def.name.to_lower(), "You get back %s." % back, "Take down", func() -> void:
				Sim.demolish(g, id)
				close_sheet()))), [], func() -> void: open_room(id))
	main.valley.selected = id
	main.focus_on(Vector2(r.x + def.w / 2.0 - 0.5, r.y + def.h / 2.0))

func _stepper(icon: String, name: String, note: String, dict: Dictionary, key: String, by: int, most: int) -> Control:
	var r := row([], 6)
	if icon: r.add_child(Icon.make(icon, 24))
	r.add_child(lab(name, 17, Look.TEXT, true))
	if note: r.add_child(lab(note, 16, Look.GOLD, true, false))
	var less := btn("−", func() -> void: dict[key] = maxi(0, dict[key] - by))
	var more := btn("+", func() -> void: dict[key] = mini(most, dict[key] + by))
	var n := lab(str(dict[key]), 19, Look.TEXT, true, false)
	live(n, "text", func() -> String: return str(dict.get(key, 0)))
	n.custom_minimum_size.x = 34
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for b: Button in [less, more]: b.custom_minimum_size.x = 48
	for c: Control in [less, n, more]: r.add_child(c)
	return r

func show_log() -> void:
	if not _suppress_push: _reset_root()
	_open_sheet("log", "Chronicle", func() -> String: return str([g.log_n, _log_important, Zh.on]), func() -> void: log_into(pinned, body))

## The chronicle, on a page of its own or on the desk.
func log_into(head: VBoxContainer, v: VBoxContainer) -> void:
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var set_btn := btn("Settings", func() -> void: show_settings(true))
	set_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	var pick := func(important: bool) -> void:
		_log_important = important
		_rebuild(_sheet_sig.call())
		_scroll_top()
	head.add_child(row([chip("All", not _log_important, pick.bind(false)), chip("Important", _log_important, pick.bind(true)), spacer, set_btn], 6))
	var lines: Array = g.log.duplicate()
	lines.reverse()
	if _log_important:
		lines = lines.filter(func(l: Dictionary) -> bool: return str(l.get("tone", "info")) != "info")
	if lines.is_empty():
		v.add_child(lab("No important entries yet.", 17, Look.MUTED))
		return
	var day := -1
	for l: Dictionary in lines.slice(0, 60):
		var on := int(l.t / Data.DAY) + 1
		if on != day: v.add_child(section("Day %d" % on))
		day = on
		v.add_child(lab(l.text, 17, Look.tone(l.tone) if l.tone != "info" else Look.TEXT))

func _feel(word: String) -> void:
	_mood_word = word
	_mood_until = Time.get_ticks_msec() + 45000

func _volume(text: String, what: String) -> Control:
	var s := HSlider.new()
	s.max_value = 1.0
	s.step = 0.05
	s.value = main.sfx.get(what)
	s.scrollable = false
	s.custom_minimum_size = Vector2(0, 44)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.value_changed.connect(func(v: float) -> void:
		main.sfx.set(what, v)
		main.sfx.apply_volumes())
	s.drag_ended.connect(func(_c: bool) -> void:
		main.sfx.play("tap")
		main.save_settings())
	return row([lab(text, 17), s], 12)

## What the music should be about, when it is about something: a page of the long scroll, a wedding, a death. The first
## word the musicians know is used, so a theme for one enemy (`foe-elder`) or one ending (`end-seal`) needs no code here.
func _mood() -> void:
	var words := []
	if modal and modal.has_meta("mood"): words = modal.get_meta("mood")
	elif g.enemies.is_empty() and Time.get_ticks_msec() < _mood_until: words = [_mood_word]
	var known: Array = words.filter(func(w: String) -> bool: return not main.sfx._mode_by_word(w).is_empty())
	var want: String = known[0] if known else "auto"
	if want == _mood_now: return
	_mood_now = want
	main.sfx.set_mood(want)

func show_settings(from_log := false) -> void:
	if not from_log and _toggle("settings"): return
	if not from_log and not _suppress_push: _reset_root()
	_open_sheet("settings", "Settings", func() -> String: return str([main.sfx.music, main.sfx.effects, main.sfx.ambience, main.pace, Look.scale, Engine.max_fps, WarLight.simple, Zh.on, Impact.force, Impact.flashes]), func() -> void:
		body.add_child(section("Audio"))
		body.add_child(flow([
			chip("Music on" if main.sfx.music else "Music off", main.sfx.music, func() -> void:
				main.sfx.music = not main.sfx.music
				main.save_settings()),
			chip("Sounds on" if main.sfx.effects else "Sounds off", main.sfx.effects, func() -> void:
				main.sfx.effects = not main.sfx.effects
				main.save_settings()),
			chip("Ambience on" if main.sfx.ambience else "Ambience off", main.sfx.ambience, func() -> void:
				main.sfx.ambience = not main.sfx.ambience
				main.save_settings())]))
		for x: Array in [["Music volume", "music_vol"], ["Effects volume", "effects_vol"], ["Ambience volume", "ambience_vol"]]: body.add_child(_volume(x[0], x[1]))
		body.add_child(section("Display"))
		body.add_child(flow([
			chip("Large text", Look.scale > 1, func() -> void:
				Look.scale = 1.0 if Look.scale > 1 else 1.15
				root.theme = Look.theme()
				_build_top()
				_build_nav()
				main.save_settings()),
			chip("Save battery", Engine.max_fps == Look.SAVING, func() -> void:
				Engine.max_fps = Look.SMOOTH if Engine.max_fps == Look.SAVING else Look.SAVING
				main.save_settings()),
			chip("Simple effects", WarLight.simple, func() -> void:
				WarLight.simple = not WarLight.simple
				main.plain = "on" if WarLight.simple else "off"
				main.save_settings()),
			chip("Bright flashes", Impact.flashes, func() -> void:
				Impact.flashes = not Impact.flashes
				main.save_settings()),
			btn(Zh.other(), _speak)]))
		body.add_child(section("Blows in a fight"))
		body.add_child(flow([["Heavy blows", 1.0], ["Soft blows", 0.5], ["No shaking", 0.0]].map(func(x: Array) -> Control: return chip(x[0], Impact.force == x[1], func() -> void:
			Impact.force = x[1]
			main.save_settings()))))
		body.add_child(section("Day pace"))
		var days := []
		for i in main.PACES.size(): days.append(chip(main.PACES[i][0], main.pace == i, func() -> void:
			main.pace = i
			main.save_settings()))
		body.add_child(flow(days))
		body.add_child(lab("A day takes about %d seconds at normal speed, and %d at the fastest." % [roundi(Data.DAY / main.PACES[main.pace][1]), roundi(Data.DAY / main.PACES[main.pace][1] / main.SPEEDS[3])], 16, Look.MUTED))
		body.add_child(section("Sect & Game"))
		body.add_child(flow([
			btn("Annals", ties.annals),
			btn("Voices", show_voices),
			btn("Handbook 万法阁", codex.show),
			btn("Deeds 功绩", codex.deeds),
			btn("The will of heaven 天道", heaven.show),
			btn("Updates", updates.show),
			btn("Copy how it runs", func() -> void:
				DisplayServer.clipboard_set(Guard.so_far())
				toast("Copied. Paste it wherever you want to send it.", "good")),
			btn("Save and leave", func() -> void:
				main.save()
				close_sheet()
				show_title(true))])), [], func() -> void: show_settings(from_log))

## The optional language model that words conversations.
func show_voices() -> void:
	close_sheet()
	var v: Voice = main.voice
	var box := _modal("Voices", "A language model on your phone can word what disciples say to each other. It never decides anything, and nothing leaves the phone.", true)
	modal.set_meta("voices", true)
	if not v.changed.is_connected(_voices_changed): v.changed.connect(_voices_changed)
	if not Voice.supported():
		box.add_child(lab("This build was made without the model engine.", 17, Look.tone("bad")))
	else:
		var said: String = {"": "Off. The written lines are used.", "copying": "Copying the model...", "loading": "Waking the model...", "ready": "Ready."}.get(v.state, v.state)
		var status := lab(said, 18, Look.GOLD, true)
		box.add_child(status)
		if v.state == "copying":
			var tick := Timer.new()
			tick.wait_time = 0.3
			tick.autostart = true
			tick.timeout.connect(func() -> void: status.text = "Copying the model, %d%%" % int(v.share * 100))
			box.add_child(tick)
		elif v.state != "loading":
			if v.has_file():
				box.add_child(btn("Turn off" if v.on else "Turn on", func() -> void: v.switch(not v.on), not v.on))
				box.add_child(btn("Remove the model", v.remove_file))
			else: box.add_child(lab("Download a model whose name ends in .gguf, then choose it here. Gemma 4 E2B Instruct at Q4_K_M writes best, in Chinese and in English, and needs about 3 GB of storage. The game keeps its own copy, so you can delete the download afterwards.", 16, Look.MUTED))
			box.add_child(btn("Choose another file" if v.has_file() else "Choose the file", v.choose_file, not v.has_file()))
		if v.used + v.refused > 0:
			box.add_child(lab("Conversations written: %d. Thrown away as nonsense: %d. The last took %.1f seconds." % [v.used, v.refused, v.last_ms / 1000.0], 16, Look.MUTED))
		for h: String in v.heard.slice(0, 3): box.add_child(lab(h, 16))
	box.add_child(btn("Close", close_modal))

func _voices_changed() -> void:
	if modal and modal.has_meta("voices"): show_voices()

# --- the world beyond ---

var _site := -1
var _party: Array = []

func show_world() -> void:
	cancel_place()
	close_sheet()
	if not Region.open(g):
		toast("Mist closes the pass. Reach the goal \"%s\" first." % Goals.LIST[3][0], "info")
		return
	close_modal()
	modal = Control.new()
	modal.theme = root.theme
	modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal.set_meta("closable", true)
	var back_ := PanelContainer.new()
	back_.add_theme_stylebox_override("panel", Look.board(Look.LACQUER, 12))
	back_.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal.add_child(back_)
	var x := btn("Back", close_modal)
	var map := RegionMap.new()
	map.g = g
	map.picked = _site
	map.chosen.connect(func(id: int) -> void:
		main.sfx.play("tap")
		_aim = ""
		_site = id
		map.picked = id
		map.mover = -1
		afoot.pick = -1
		_site_panel())
	map.mover = afoot.pick
	map.met.connect(func(id: int) -> void:
		main.sfx.play("tap")
		afoot.choose(id))
	modal.set_meta("map", map)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.scroll_deadzone = 12
	var info := col([], 8)
	scroll.add_child(info)
	modal.set_meta("info", info)
	var near := btn("Closer" if map.zoom < 1.5 else "Nine provinces", func() -> void: pass)
	near.pressed.connect(func() -> void:
		var to: Vector2 = Lands.spot(g, map.picked)
		map.look_at_place(to if map.zoom < 1.5 else RegionMap.SIZE / 2, RegionMap.USUAL if map.zoom < 1.5 else 1.0))
	live(near, "text", func() -> String: return "Closer" if map.zoom < 1.5 else "Nine provinces")
	var head := row([title("The lands around %s" % g.sect, 22), near, x])
	map.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if wide: back_.add_child(row([map, col([head, scroll], 6)], 12))
	else: back_.add_child(col([head, map, scroll], 6))
	add_child(modal)
	_sync_map_bar()
	_site_panel()

## Reasons to send people somewhere, and what each is called.
const AIMS := {"journey": "Explore", "hold": "Hold it", "seize": "Take it", "rescue": "Bring them home", "trade": "Trade", "steal": "Read their books by night", "affair": "Settle it", "seek": "Look for the child", "scout": "Look for talent 访才"}
var _aim := "journey"

func _aims(s: Dictionary) -> Array:
	var out := []
	if Region.stranded(g, s.id): out.append("rescue")
	if s.threat and s.owner == "us": out.append("hold")
	if Nine.affair(g, s.id): out.append("affair")
	if Souls.sought(g).any(func(t: Dictionary) -> bool: return Souls.left(g, t).has(s)): out.append("seek")
	out.append("journey")
	if Renown.can_look(s): out.append("scout")
	if Market.takes_trade(g, s): out.append("trade")
	if s.owner not in ["", "us"] and s.known: out.append("seize")
	if s.kind == "seat" and Lore.open(g) and Lore.worth_stealing(g, s.sect): out.append("steal")
	return out

## The news of the five sects and the contest, shown when no place is chosen.
func _news(into: VBoxContainer) -> void:
	if Concord.open(g) and g.concord.next: into.add_child(lab("The assembly of all sects sits in %d days." % Concord.days(g, g.concord.next), 16, Look.MUTED))
	if g.fair.kind:
		var f: Dictionary = Fairs.LIST[g.fair.kind]
		into.add_child(section("%s %s, in %d days" % [f.name, f.han, Fairs.days_left(g)]))
		into.add_child(lab("%s %s" % ["On our own mountain." if g.fair.ours else "At the %s." % Sects.ALL[g.fair.host].name, f.text], 16, Look.MUTED))
		into.add_child(lab("Coming: %s." % ", ".join(Fairs.comes(g.fair.kind).map(func(s: String) -> String: return Sects.ALL[s].name)), 16))
		var no := Fairs.problem(g, g.fair.kind, g.fair.host)
		if no: into.add_child(lab(no + ".", 16, Look.tone("bad")))
		elif not g.fair.ours:
			into.add_child(lab("Choose up to three. The competition there tests %s. They leave when it opens." % Fairs.METRIC[f.test], 16))
			into.add_child(choose_from("fair", g.fair.party, func(_d: Dictionary) -> String: return "", func(d: Dictionary) -> int: return int(Fairs.skill(d, f.test)), func(d: Dictionary) -> void:
				if g.fair.party.has(d.id): g.fair.party.erase(d.id)
				elif g.fair.party.size() < Region.PARTY: g.fair.party.append(d.id)
				_site_panel(), _site_panel))
		if not g.fair.ours:
			var why := Fairs.host_problem(g)
			var b := btn("Hold it here, %s" % Sim.cost_text(Fairs.HOST) if not why else "To hold it here: %s" % (why[0].to_lower() + why.substr(1)), func() -> void:
				if Fairs.host(g): main.sfx.play("good")
				_site_panel())
			b.disabled = why != ""
			into.add_child(b)
	elif Fairs.open(g) and g.fair.at: into.add_child(lab("The next great gathering is about %d days away." % Fairs.days_left(g), 16, Look.MUTED))
	if Cup.open(g) and g.cup.next:
		into.add_child(section("Contest of Five Peaks, in %d days" % Cup.days_left(g)))
		into.add_child(lab("Every twenty days each sect sends one champion. Three bouts to the title.%s" % (" We have won it %s." % ("once" if g.cup.titles == 1 else "%d times" % g.cup.titles) if g.cup.titles else ""), 16, Look.MUTED))
		into.add_child(choose_from("cup", [g.cup.who], func(_d: Dictionary) -> String: return "", Person.might, func(d: Dictionary) -> void:
			g.cup.who = -1 if g.cup.who == d.id else d.id
			_site_panel(), _site_panel))
	var ours := Region.held(g)
	if ours:
		into.add_child(section("Our land"))
		into.add_child(grid(ours.map(func(s: Dictionary) -> Control:
			var gives: Dictionary = Region.LAND[s.kind]
			var what: Control = cost_row({})
			for res: String in gives:
				what.add_child(Icon.make(res, 18))
				what.add_child(lab("+%d" % gives[res], 15, Look.tone("good"), true, false))
			if gives.is_empty(): what.add_child(lab("Insight", 15, Look.tone("good"), true, false))
			(what as BoxContainer).alignment = BoxContainer.ALIGNMENT_CENTER
			return tile(Tile.pic(func() -> Texture2D: return Tile.picture({"vein": "icons/spirit", "vale": "icons/herbs", "village": "icons/rice", "shrine": "tenets/incense"}[s.kind]), Vector2(56, 42)), s.name, (modal.get_meta("map") as RegionMap).chosen.emit.bind(s.id), {"under": what, "rim": Look.tone("bad") if s.threat else Look.GOLD})), 3))
	if g.wars or g.feud: into.add_child(section("At war"))
	if g.feud: into.add_child(lab("We are, with the %s: %s" % [Sects.ALL[g.feud.sect].name, war.standing()], 17, Look.tone("bad"), true))
	if g.wars:
		for w: Dictionary in g.wars: into.add_child(lab("The %s against the %s" % [Sects.ALL[w.a].name, Sects.ALL[w.b].name], 17))

func _land(into: VBoxContainer, s: Dictionary) -> void:
	concord.place(into, s.id)
	if not s.known or not Region.claimable(s): return
	var gives: String = "Holding it brings %s a day." % (Sim.cost_text(Region.LAND[s.kind]) if Region.LAND[s.kind] else "everyone a little insight")
	if s.owner == "us":
		into.add_child(lab("Our banner flies here. " + gives, 16, Look.tone("good")))
		if s.threat: into.add_child(lab("The %s arrives in %d hours." % [Sects.ALL[s.threat.sect].name, maxi(0, ceili((s.threat.until - g.time) / float(Data.HOUR)))], 17, Look.tone("bad"), true))
		if g.peak and g.peak.site == s.id: into.add_child(btn("Visit %s" % g.peak.name, peak.show, true))
		elif g.peak.is_empty() and Peak.problem(g) == "": into.add_child(btn("Found a daughter house here", func() -> void:
			peak.draft.site = s.id
			peak.show(), true))
		into.add_child(btn("Give it up" + (" to the %s, relations +6" % Sects.ALL[s.threat.sect].name if s.threat else ""), func() -> void:
			Region.give_up(g, s)
			_site_panel()))
		return
	if s.owner: into.add_child(lab("The %s holds this place. Taking it means blood, and they will remember. %s" % [Sects.ALL[s.owner].name, gives], 16, Look.MUTED))
	var no := Region.claim_problem(g, s)
	if s.owner: return
	var b := btn("Raise our banner, %s" % Sim.cost_text(Region.CLAIM) if not no else "To claim: %s" % (no[0].to_lower() + no.substr(1)), func() -> void:
		if Region.claim(g, s): main.sfx.play("good")
		_site_panel())
	b.disabled = no != ""
	into.add_child(lab(gives, 16, Look.MUTED))
	into.add_child(b)

var _ride := ""  ## how the next party travels, or "" for whatever is fastest

## How they get there, and what stands in the stable.
func _travel(into: VBoxContainer, s: Dictionary, party: Array) -> void:
	var now := Travel.pick(g, party, _aim, false, _ride)
	into.add_child(section("How they travel 行旅"))
	into.add_child(flow(Travel.ways(g, party).map(func(k: String) -> Button: return chip("%s, %d hours" % [Travel.RIDES[k].name, Region.road(s, party, g, k)], now == k, func() -> void:
		_ride = k
		_site_panel()))))
	if Travel.RIDES[now].has("text"): into.add_child(lab(Travel.RIDES[now].text, 16, Look.MUTED))
	into.add_child(lab("In the stable: %d of %d horses, %d of %d carriages." % [Travel.spare(g, "horses"), g.stable.horses, Travel.spare(g, "carts"), g.stable.carts], 16, Look.MUTED))
	var shop := []
	for what: String in Travel.PRICE:
		var no := Travel.buy_problem(g, what)
		var b := btn(("Buy a horse, %s" if what == "horses" else "Build a carriage, %s") % Sim.cost_text(Travel.PRICE[what]) if not no else no, func() -> void:
			if Travel.buy(g, what): main.sfx.play("build")
			_site_panel())
		b.disabled = no != ""
		shop.append(b)
	into.add_child(flow(shop))
	if not Goals.unlocked(g, "relay") or s.id >= Upper.FIRST: return
	var way := Relay.on_the_way(g, s)
	if way: into.add_child(lab("%d of our relay stations on this road: %d%% shorter." % [way, roundi((1.0 - Relay.shorter(g, s)) * 100)], 16, Look.GOLD))
	if s.get("relay", false): return
	var why := Relay.post_problem(g, s)
	var post := btn("Open a relay station here, %s" % Sim.cost_text(Relay.OUTPOST) if not why else why, func() -> void:
		if Relay.set_up(g, s): main.sfx.play("build")
		_site_panel())
	post.disabled = why != ""
	into.add_child(col([lab("Relay station 驿站", 17, Look.MUTED), post], 2))

## A party on the road: who they are, which way they go, how far along they are. Pressed, it says so in words.
func _trip(t: Dictionary, s: Dictionary, said: String) -> Control:
	var who: Array = Array(t.party).slice(0, 4)
	var faces := row(who.map(func(d: Dictionary) -> Control: return Portrait.make(d, 30)), 2)
	faces.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var stuck: bool = t.stage in ["kept", "lost"]
	var ink := Look.tone("bad") if stuck else Look.GOLD
	var sign := Icon.make("home" if t.stage == "back" else ("close" if stuck else ("pause" if t.stage in ["camp", "inside", "siege"] else "next")), 20, ink)
	var where := lab(g.sect if t.stage == "back" else (s.name if s.known else "Lost in mist"), 16, ink, true)
	where.max_lines_visible = 1
	where.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var hours := lab("" if t.stage == "siege" else "%d hours" % maxi(1, ceili((t.at - g.time) / float(Data.HOUR))), 16, Look.MUTED, false, false)
	var card := _card(row([faces, sign, where, hours], 6), func() -> void: toast(said))
	if t.stage != "out" or t.own: return card
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return row([card, btn("Recall", func() -> void:
		Region.recall(g, t.id)
		_site_panel())], 6)

## The pages that belong to the world, as doors beside each other.
func _doors(into: VBoxContainer) -> void:
	var all := []
	var door := func(k: String, name: String, cb: Callable, call := false) -> void: all.append(tile(Tile.page(k, Vector2(60, 46)), name, cb, {"call": call}))
	if Nine.on(g): door.call("nine", "The nine provinces 九州", nine.show)
	if Concord.open(g): door.call("concord", "The wide world 天下大势", func() -> void:
		close_modal()
		concord.show())
	if PeersPage.open(g): door.call("peers", "Rivers and lakes 江湖", peers.show)
	if g.goal >= 4: door.call("roam", "Our own journey 云游" if Roam.on(g) else "Walk the world 云游", roam.show, Roam.on(g))
	door.call("treasures", "Treasures of the world", treasure.show)
	door.call("signs", "Signs and guardians 四象生肖", signs.show)
	if g.goal >= Wardens.GOAL[0]: door.call("beasts_guard", "Guardian beasts 护山灵兽", grand.beasts)
	if Stars.grade(g) or Upper.known(g):
		var gate: bool = Upper.known(g) or not Upper.able(g).is_empty()
		door.call("stars", "The gate of heaven 通天门" if gate else "Star terrace 观星台", func() -> void:
			close_modal()
			stars.show("Gate" if gate else "Sky"), gate)
	into.add_child(grid(all, 4))

func _site_panel() -> void:
	if not modal or not modal.has_meta("info"): return
	var into: VBoxContainer = modal.get_meta("info")
	for c in into.get_children():
		into.remove_child(c)
		c.queue_free()
	(into.get_parent() as ScrollContainer).scroll_vertical = 0
	_party = _party.filter(func(id: int) -> bool: return not Person.find(g, id).is_empty())
	for t: Dictionary in g.region.trips:
		if t.party.is_empty() or t.stage == "roam": continue
		var s := Region.site(g, t.site)
		var said: String = "%s: camped below %s" % [Region.names(t.party), s.name] if t.stage == "siege" else "%s: %s, %d hours left" % [Region.names(t.party), "to meet them on the road" if t.stage == "out" else "home from the road", maxi(1, ceili((t.at - g.time) / float(Data.HOUR)))] if t.has("meet") else "%s: %s %s, %d hours left" % [Region.names(t.party), {"out": "marching on" if t.aim == "war" else "to", "camp": "waiting below", "inside": "inside, at", "kept": "behind the gate at", "back": "home from", "lost": "held by" if t.get("captive", "") else "trapped at"}[t.stage], s.name if s.known else "the mist", maxi(1, ceili((t.at - g.time) / float(Data.HOUR)))]
		if not Zh.on: said = said.replace(", 1 hours", ", 1 hour")
		into.add_child(_trip(t, s, said))
	if afoot.panel(into):
		_pass_drag(into)
		return
	if _site < 0:
		campaign.news(into)
		if Region.held(g).is_empty() and g.region.trips.is_empty(): into.add_child(lab("Tap a place. Send up to three disciples and they bring back what they find. The strongest are not always the ones you can spare.", 17, Look.MUTED))
		realm.panel(into)
		nine.panel(into)
		beyond.over_map(into)
		_doors(into)
		afoot.list(into)
		_news(into)
		_pass_drag(into)
		return
	var s := Region.site(g, _site)
	into.add_child(lab(s.name if s.known else "Lost in mist", 21, Look.GOLD, true))
	into.add_child(lab((Sects.ALL[s.sect].desc if s.sect else Region.word(s) + ". " + Region.about(s)) if s.known else "Nobody has been there and come back to talk about it.", 16, Look.MUTED))
	nine.place(into, s)
	if g.realm and g.realm.site == s.id: realm.panel(into)
	if s.sect:
		_sect_panel(into, s.sect)
		war.panel(into, s.sect)
		campaign.panel(into, s.sect)
	var trail := Relics.here(g, s.id)
	if trail: into.add_child(_card(row([RelicArt.make(g, trail, 60), col([lab("The trail of %s leads here" % Relics.name_of(g, trail), 18, treasure.ink(trail), true), lab("Send a party to follow it, and send your best to the last stop.", 16, Look.MUTED)], 0)], 10), func() -> void: treasure.open(trail)))
	if Hunt.here(g, s.id) or s.sect and Hunt.now(g).get("sect", "") == s.sect: seek.card(into)
	bygone.place(into, s.id)
	for id: String in Relics.with(g, "sect"): if s.sect and Relics.entry(g, id).sect == s.sect: into.add_child(treasure.card(id))
	afoot.place(into, s)
	_land(into, s)
	faith.panel(into, s)
	spell.panel(into, s)
	beyond.place(into, s)
	var aims := _aims(s)
	if not aims.has(_aim): _aim = aims[0]
	into.add_child(section("Send a party"))
	if aims.size() > 1: into.add_child(flow(aims.map(func(a: String) -> Button: return chip(AIMS[a], _aim == a, func() -> void:
		_aim = a
		_site_panel()))))
	into.add_child(choose_party())
	var party := _party.map(func(id: int) -> Dictionary: return Person.find(g, id))
	_travel(into, s, party)
	if s.known and _aim != "trade":
		if _aim == "scout": into.add_child(lab("Whoever speaks well and looks closely finds more. The gifted want something before they come along. %s" % ("Chance to find somebody: %d%%." % Renown.odds(g, party) if party else "Who has an eye for people?"), 16))
		elif _aim == "steal": into.add_child(lab("Light feet, a good eye and luck count here, not strength. Whoever goes alone is seen least. %d%%." % Region.odds(g, party, s, _aim) if party else "Who has light feet?", 16))
		else: into.add_child(lab("Party strength %d against %d. If it comes to a fight: %d%%." % [Region.might(party), Region.danger(g, s, _aim), Region.odds(g, party, s, _aim)] if party else "Danger %d. The number beside each name is their strength." % Region.danger(g, s, _aim), 16))
		var el := Elements.site(s, _aim)
		if el:
			var n := Elements.odds(party, el)
			into.add_child(lab(Elements.text(el) + ("" if party.is_empty() else (" This party: %+d%%, already counted." % n if n else " Nothing in it for this party.")), 16, Look.EL[el]))
	elif not s.known: into.add_child(lab("Danger unknown.", 16))
	if _aim == "trade":
		var likes := Market.tastes(s)
		into.add_child(lab("They pay well for %s, and make their own %s." % [" and ".join(likes.keys().filter(func(k: String) -> bool: return likes[k] > 1).map(func(k: String) -> String: return Data.RES_NAME[k].to_lower())), " and ".join(likes.keys().filter(func(k: String) -> bool: return likes[k] < 1).map(func(k: String) -> String: return Data.RES_NAME[k].to_lower())) if likes.values().any(func(v: float) -> bool: return v < 1) else "luck"], 16, Look.MUTED))
		into.add_child(btn("What things cost, and our caravans", func() -> void: trade.show()))
		var cart := Market.cargo(g, s, Travel.load_of(Travel.pick(g, party, _aim, false, _ride), maxi(1, party.size())))
		if cart: into.add_child(lab("The cart: %s. Worth about %d there." % [Sim.cost_text(cart), Market.worth(g, s, cart, party)], 17, Look.GOLD))
	var no := Region.problem(g, _party, s, _aim)
	var go := btn("Set out" if not no else no, func() -> void:
		if Region.send(g, _party, _site, _aim, false, _ride):
			main.sfx.play("good")
			_party = []
			main.save()
			_site_panel(), true)
	go.disabled = no != ""
	into.add_child(go)
	# Some of these say a lot: why not, and what it would cost.
	_wrap(into)
	_pass_drag(into)

func choose_party() -> Control:
	return choose_from("party", _party, Region.can_go, Person.might, func(d: Dictionary) -> void:
		if _party.has(d.id): _party.erase(d.id)
		elif _party.size() < Region.PARTY: _party.append(d.id)
		_site_panel(), _site_panel)

func _sect_panel(into: VBoxContainer, id: String) -> void:
	var st: Dictionary = g.sects[id]
	var info := col([lab("%s, relations %+d" % [Sects.stance(st), int(st.rel)], 18, Look.signed_color(st.rel), true),
		lab("Led by %s. Strength %d; ours is %d." % [Sects.ALL[id].leader, int(st.power), int(Sects.my_power(g))], 16),
		lab("About %d people, %d%% of the mountain built." % [Rivals.heads(g, id), roundi(Sects.built(g, id) * 100)], 16, Look.MUTED)], 2)
	for n: Array in st.notes.slice(0, 3): info.add_child(lab("%s %+d" % n, 15, Look.signed_color(n[1])))
	into.add_child(row([Portrait.make(Portraits.tag_leader(g, Sects.leader(id)), 84), info], 10))
	into.add_child(lab("Those one hears of", 16, Look.MUTED, true))
	for f: Dictionary in Rivals.faces(g, id):
		var met := Peers.known(g, id, f.name)
		var line := row([lab(f.role, 16, Look.MUTED), lab(f.name, 16, Look.GOLD if met else Look.TEXT, true, false)])
		into.add_child(_card(line, func() -> void: peers.person(met.id)) if met else line)
	if st.grudge >= 8: into.add_child(lab("They hold a grudge of %d. It fades slowly." % int(st.grudge), 16, Look.tone("bad")))
	var ties := []
	for o: String in Sects.ALL:
		if o == id: continue
		var w := Sects.at_war(g, id)
		var v := Sects.tie(g, id, o)
		if w and Sects.other(w, id) == o: ties.append("at war with the %s" % Sects.ALL[o].name)
		elif v >= 30: ties.append("friends of the %s" % Sects.ALL[o].name)
		elif v <= -30: ties.append("enemies of the %s" % Sects.ALL[o].name)
	into.add_child(lab("They live by %s and are %s.%s" % [Market.good_name(Market.MAKES[id]).to_lower(), "rich" if st.wealth > 90 else ("poor" if st.wealth < 30 else "getting by"), " Money buys them blades." if st.wealth > 90 else ""], 16, Look.MUTED))
	if ties: into.add_child(lab("They are %s." % ", ".join(ties), 16, Look.MUTED))
	for a: Array in [["gift", "Send a gift", "5 spirit stones, relations +12"], ["pact", "Agree on trade", "A caravan every 4 days: %s" % Sim.cost_text(Sects.ALL[id].goods)], ["ally", "Swear an alliance", "They send two fighters to every raid"]]:
		var no := Sects.problem(g, id, a[0])
		var c := _card(col([lab(a[1], 18, Look.TEXT, true), lab(a[2] + (". " + no if no else ""), 16, Look.MUTED)], 0), func() -> void:
			if not Sects.act(g, id, a[0]): return
			main.sfx.play("good")
			_site_panel())
		if no: c.modulate.a = 0.55
		into.add_child(c)

# --- placing rooms ---

func start_place(type: String) -> void:
	close_sheet()
	_mat = UiKit.best_material(g, type, _mat)
	var kept := Layout.spot(g, type) if Layout.drawn(g) and not main.free_hand else Vector2i(-1, -1)
	var p := kept if kept.x >= 0 else Sim.suggest(g, type, _mat) if g.rooms.is_empty() else Vector2i((main.world_at(root.size * Vector2(0.5, 0.35)) / Art.T).floor())
	if kept.x < 0 and not main.free_hand: p = Streets.snap(g, type, p, -1, 5)
	var d: Dictionary = Data.ROOMS[type]
	main.valley.ghost = {"type": type, "mat": _mat, "x": clampi(p.x, 0, g.w - d.w), "y": clampi(p.y, 0, g.h - d.h), "done": true, "growth": 0.6}
	place.show()
	nav.hide()
	main.focus_on(Vector2(main.valley.ghost.x + d.w / 2.0, main.valley.ghost.y + d.h / 2.0))
	ghost_moved()

## How many steps it is from this door to what matters.
func _steps_from(r: Dictionary) -> Array:
	return Roads.steps(g, r).filter(func(q: Array) -> bool: return q[1] < 999).map(func(q: Array) -> Label:
		var l := lab("%s: %d steps" % [{"gate": "Gate", "bed": "Nearest bed", "kitchen": "Kitchen"}[q[0]], q[1]], 15, Look.tone("good") if q[1] <= 12 else (Look.MUTED if q[1] <= 28 else Look.tone("bad")), false, false)
		return l)

## The same strip as for a new building, but for one that stands already.
func start_move(r: Dictionary) -> void:
	close_sheet()
	main.valley.ghost = {"type": r.type, "mat": r.mat, "x": r.x, "y": r.y, "done": true, "growth": 0.6, "id": r.id, "grade": Works.grade(r)}.merged({} if not r.has("anchor") else {"anchor": r.anchor}).merged({} if not r.has("spec") else {"spec": r.spec})
	place.show()
	nav.hide()
	main.focus_on(Vector2(World.room_rect(r).get_center()))
	ghost_moved()

## Free building: pick a tool, then drag on the valley.
func start_paint(tool: String) -> void:
	_pillars = tool in ["pillar", "unpillar"]
	var flagging := tool.begins_with("flag_") or tool == "erase" and _flagging
	close_sheet()
	_flagging = flagging
	if not flagging and not _pillars and tool != "erase" and not tool.begins_with("court_"):
		_paint_cat = UiKit.paint_category_of(tool)
	main.aim = Vector2i(-1, -1)
	main.valley.paint_flags = flagging
	main.valley.paint_pillars = _pillars
	main.valley.ghost = {}
	main.tool = tool
	place.show()
	nav.hide()
	for c in place.get_children():
		place.remove_child(c)
		c.queue_free()
	var picks := []
	var names := {"wall": "Wall", "erase": "Remove"}
	for f: String in Data.FLOORS: names[f] = Data.FLOORS[f].name
	for o: String in Data.DECOR: names[o] = Data.DECOR[o].name
	for t: String in Slope.TOOLS: names[t] = Slope.TOOLS[t].name
	for e: String in Data.ELS: names["flag_" + e] = Data.EL_NAME[e]
	if tool.begins_with("shift_") or tool.begins_with("kept_"):
		_note = lab("", 16, Look.MUTED)
		_found = btn("Put it here", func() -> void: main.put_down(), true)
		place.add_child(col([title("Move the court" if tool.begins_with("shift_") else "Set the pattern down", 22), _note, row([btn("Cancel", cancel_place), _found])], 7))
		paint_note()
		_layout()
		return
	if tool == "town":
		_note = lab("", 16, Look.MUTED)
		_found = btn("Settle them here", func() -> void:
			var s := Below.field_at(main.aim)
			cancel_place()
			below._mark(s), true)
		var stop := btn("Cancel", cancel_place)
		for b: Button in [_found, stop]: b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		place.add_child(col([title("Land for the town", 22), _note, row([stop, _found])], 7))
		paint_note()
		_layout()
		return
	if tool.begins_with("court_"):
		_note = lab("", 16, Look.MUTED)
		var end := btn("Cancel", cancel_place)
		end.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var kind := tool.trim_prefix("court_")
		_found = btn("Draw it here" if draft.on else "Build it here", func() -> void:
			var s: Rect2i = main.court_rect
			cancel_place()
			precinct.found(kind, s), true)
		var look := btn("Find open ground", func() -> void:
			var s := Precinct.site(draft.land())
			if not s.has_area(): toast("No room for a court near the sect", "bad")
			else:
				main.show_court(s)
				main.focus_on(Vector2(s.get_center())))
		place.add_child(col([title(Precinct.KINDS[kind].name, 22), _note, flow([_found, look]), row([chip("All courts", false, precinct.show), end] if not draft.on else [end])], 7))
		paint_note()
		_layout()
		return
	var parts: Array = [title("Plant flags" if flagging else ("Place pillars" if _pillars else "Shape the grounds"), 22)]
	if _pillars: parts.append(flow([chip("Pillar", tool == "pillar", func() -> void: start_paint("pillar")), chip("Remove", tool == "unpillar", func() -> void: start_paint("unpillar"))]))
	elif flagging:
		for t: String in Data.ELS.map(func(e: String) -> String: return "flag_" + e) + ["erase"]:
			var b := chip(names[t], t == tool, func() -> void: start_paint(t))
			b.add_theme_font_size_override("font_size", 16)
			picks.append(b)
		parts.append(flow(picks))
	else:
		var cats := []
		for cat: String in (UiKit.PAINT_CATS if not draft.on else ["Floors", "Walls"]):
			var cb := chip(cat, _paint_cat == cat and tool != "erase", func() -> void:
				_paint_cat = cat
				var list := UiKit.paint_tools_for(cat)
				if not list.is_empty(): start_paint(list[0]))
			cb.add_theme_font_size_override("font_size", 15)
			cats.append(cb)
		var rem := chip(names["erase"], tool == "erase", func() -> void: start_paint("erase"))
		rem.add_theme_font_size_override("font_size", 15)
		cats.append(rem)
		var cat_flow := flow(cats)
		cat_flow.add_theme_constant_override("h_separation", 6)
		cat_flow.add_theme_constant_override("v_separation", 6)
		parts.append(cat_flow)
		for t: String in UiKit.paint_tools_for(_paint_cat):
			var b := chip(names[t], t == tool, func() -> void: start_paint(t))
			b.add_theme_font_size_override("font_size", 16)
			picks.append(b)
		parts.append(flow(picks))
	_note = lab("", 16, Look.MUTED)
	parts.append(_note)
	var done := btn("Done", cancel_place, true)
	done.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var last: Array = []
	if flagging: last = [chip("Formations", false, flags.show)]
	elif _pillars: last = [chip("The great formation", false, aegis.show)]
	else:
		last = [chip("Mirror on" if main.mirror else "Mirror off", main.mirror, func() -> void:
			main.mirror = not main.mirror
			start_paint(main.tool))]
	parts.append(row(last + [done]))
	place.add_child(col(parts, 7))
	paint_note()
	_layout()
var _note: Label
var _found: Button  ## says yes to the outline of a court

func paint_note() -> void:
	if not is_instance_valid(_note): return
	if _pillars:
		_note.text = aegis.note()
		return
	if _flagging:
		_flag_note()
		return
	var n: int = main.valley.paint_plan.size()
	var hint := "Drag to draw. Two fingers move the view."
	if Data.DECOR.has(main.tool): hint = "Tap to place. %s, lends its element to rooms within 3 tiles." % Data.EL_NAME[Data.DECOR[main.tool].el]
	elif main.tool.begins_with("shift_") or main.tool.begins_with("kept_"):
		_note.text = main.put_no + "." if n and main.put_no else "Drag it to where it should stand."
		_found.disabled = n == 0 or main.put_no != ""
		return
	elif main.tool.begins_with("court_"):
		var s: Vector2i = main.court_rect.size
		var no := Precinct.problem(draft.land(), main.court_rect) if n else ""
		_found.disabled = n == 0 or no != ""
		_note.text = "Drag from corner to corner, around what stands or on open ground." if not n else (no + "." if no else "%d by %d steps: %s" % [s.x, s.y, Sim.cost_text(Precinct.cost(g, main.court_rect))])
		return
	elif main.tool == "gate": hint = "Tap where the gate should stand, three steps wide."
	elif main.tool == "town":
		var no := Below.field_problem(g, Below.field_at(main.aim)) if n else ""
		_note.text = no + "." if no else "Tap where the town should stand, outside the walls. The houses will stand along its lanes."
		_found.disabled = n == 0 or no != ""
		return
	elif main.tool == "street":
		_note.text = "Tap where the market street should run. The shops stand on both sides of it."
		return
	elif main.tool == "wall": hint = "Drag a rectangle of wall. Leave a gate: attackers climb slowly, and so do you."
	elif Slope.TOOLS.has(main.tool): hint = Slope.TOOLS[main.tool].hint
	elif Data.FLOORS.has(main.tool): hint = "Drag to pave. Everyone walks faster on floors."
	var cost: Dictionary = Sim.plan_cost(main.tool, maxi(1, n)) if main.tool != "gate" else ({} if g.ways.gate else Roads.gate_cost(g))
	_note.text = ("%d tiles: %s" % [n, Sim.cost_text(cost)] if n and cost else hint + (" From %s." % Sim.cost_text(cost) if cost else "")) + " You have %d timber, %d stone, %d spirit." % [g.stock.wood, g.stock.stone, g.stock.spirit]

func _flag_note() -> void:
	var words := "%d of %d flags. %s each." % [g.flags.size(), Flags.limit(g), Sim.cost_text(Flags.COST)]
	if main.tool == "erase": words = "Tap a flag to take it up."
	elif main.aim.x >= 0:
		var el: String = main.tool.trim_prefix("flag_")
		var no := Flags.problem(g, main.aim)
		var x := {} if no else Flags.would(g, el, main.aim)
		if no and Flags.at(g, main.aim).is_empty(): words = no + "."
		elif x: words = "%s, power %d%%." % [Flags.PATTERNS[x.kind].name, roundi(x.power * 100)] if x.kind else "%d flags together, but no pattern yet." % x.flags.size()
		elif not no: words = "Stands alone so far."
	else:
		var el: String = main.tool.trim_prefix("flag_")
		words += " %s is at home in the %s." % [Data.EL_NAME[el], Flags.SIDE_NAME[el]] if Flags.SIDE.has(el) else " Earth is at home anywhere."
	_note.text = words + " You have %d stone, %d spirit." % [g.stock.stone, g.stock.spirit]

func cancel_place() -> void:
	main.casting = {}
	main.valley.marks = []
	main.valley.marks_best = []
	main.valley.paint_flags = false
	main.valley.paint_pillars = false
	main.valley.ghost = {}
	main.tool = ""
	main.valley.paint_plan.clear()
	_keep_placing = false
	place.hide()
	nav.show()
	_sync_map_bar()
	if draft.on: draft.bar()

func _nudge_place(delta: Vector2i) -> void:
	if main.valley.ghost.is_empty(): return
	UiKit.nudge_ghost(main.valley.ghost, delta, g)
	var d: Dictionary = Data.ROOMS[main.valley.ghost.type]
	main.focus_on(Vector2(main.valley.ghost.x + d.w / 2.0, main.valley.ghost.y + d.h / 2.0))
	ghost_moved()

func ghost_moved() -> void:
	var r: Dictionary = main.valley.ghost
	if r.is_empty(): return
	var old := Brain.room(g, r.get("id", -1))
	if r.has("id") and old.is_empty() and not r.has("plan"):
		cancel_place()
		return
	var problem := Works.move_problem(g, old, r.x, r.y) if old else Sim.build_problem(g, r.type, r.mat, r.x, r.y)
	if draft.on: problem = Draft.room_problem(g, r.type, r.x, r.y, r.get("id", -1))
	main.valley.ghost_ok = problem == ""
	for c in place.get_children():
		place.remove_child(c)
		c.queue_free()
	var s := FengShui.score(draft.land(), r)
	var mats := row([], 4)
	for m: String in Data.MATS:
		var b := chip("Brick" if m == "brick" else Data.MATS[m].name, r.mat == m, func() -> void:
			_mat = m
			r.mat = m
			ghost_moved())
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 16)
		if r.mat != m: b.add_theme_color_override("font_color", Look.EL[Data.MATS[m].el])
		var syn := UiKit.material_synergy(r.type, m)
		if syn > 0 or syn <= -20:
			var mark := Label.new()
			mark.text = "+" if syn > 0 else "−"
			mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
			mark.add_theme_font_size_override("font_size", 13)
			mark.add_theme_color_override("font_color", Look.tone("good") if syn > 0 else Look.tone("bad"))
			mark.set_anchors_preset(Control.PRESET_TOP_RIGHT)
			mark.offset_left = -14
			mark.offset_right = -3
			mark.offset_top = 1
			mark.offset_bottom = 16
			mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			b.add_child(mark)
		mats.add_child(b)
	var why: Array = s.why.duplicate()
	why.sort_custom(func(a: Array, b: Array) -> bool: return absi(a[1]) > absi(b[1]))
	var nudge_items: Array = []
	for nd: Array in [["nudge_nw", Vector2i(-1, 0)], ["nudge_ne", Vector2i(0, -1)], ["nudge_sw", Vector2i(0, 1)], ["nudge_se", Vector2i(1, 0)]]:
		var nb := Button.new()
		nb.custom_minimum_size = Vector2(44, 44)
		nb.add_theme_stylebox_override("normal", Look.pill_box(false))
		nb.add_theme_stylebox_override("hover", Look.pill_box(false))
		nb.add_theme_stylebox_override("pressed", Look.pill_box(true))
		var nic := Icon.make(nd[0], 18, Look.TEXT)
		nic.position = Vector2(13, 13)
		nb.add_child(nic)
		var d_vec: Vector2i = nd[1]
		nb.pressed.connect(func() -> void:
			main.sfx.play("tap")
			_nudge_place(d_vec))
		nudge_items.append(nb)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nudge_items.append(spacer)
	var rep := chip("Keep placing", _keep_placing, func() -> void:
		_keep_placing = not _keep_placing
		ghost_moved())
	rep.add_theme_font_size_override("font_size", 15)
	if old: rep.queue_free()
	else: nudge_items.append(rep)
	var hand := chip("Place freely", main.free_hand, func() -> void:
		main.free_hand = not main.free_hand
		ghost_moved())
	hand.add_theme_font_size_override("font_size", 15)
	var ok := btn(("Draw it here" if draft.on else "Build here") if not problem else problem, func() -> void:
		var name: String = Data.ROOMS[r.type].name
		var rtype: String = r.type
		var rmat: String = r.mat
		if draft.on:
			_draw_room(r)
			return
		if Sim.build(g, rtype, rmat, r.x, r.y):
			main.sfx.play("good", 0.75)
			if _keep_placing:
				if Sim.can_afford(g, Sim.room_cost(rtype, rmat)):
					var nxt := Sim.suggest(g, rtype, rmat)
					var def: Dictionary = Data.ROOMS[rtype]
					main.valley.ghost = {"type": rtype, "mat": rmat, "x": clampi(nxt.x, 0, g.w - def.w), "y": clampi(nxt.y, 0, g.h - def.h), "done": true, "growth": 0.6}
					main.focus_on(Vector2(main.valley.ghost.x + def.w / 2.0, main.valley.ghost.y + def.h / 2.0))
					toast("%s marked out. Disciples will build it." % name)
					ghost_moved()
				else:
					cancel_place()
					toast("Not enough materials for another.", "info")
			else:
				cancel_place()
				toast("%s marked out. Disciples will build it." % name), true)
	if old:
		mats.queue_free()
		ok.queue_free()
		ok = btn("Move here" if not problem else problem, func() -> void:
			if draft.on:
				if Draft.add_move(g, old.id, r.x, r.y): main.sfx.play("good", 0.75)
				cancel_place()
				return
			if Works.move(g, old.id, r.x, r.y):
				main.sfx.play("good", 0.75)
				cancel_place()
				toast("%s taken apart. Disciples will put it up again here." % Data.ROOMS[r.type].name), true)
	ok.disabled = problem != ""
	ok.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # some reasons are long
	ok.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var list := reasons(why.slice(0, 4))
	list.custom_minimum_size.y = 56 if not wide else 0
	place.add_child(col([
		row([title(Data.ROOMS[r.type].name, 22), lab("Moving costs only time", 16, Look.MUTED) if old else cost_row(Sim.room_cost(r.type, r.mat))]),
	] + ([] if old else [lab(Data.ROOMS[r.type].desc, 16, Look.MUTED)]) + [
		lab("Now %+d where it stands." % FengShui.score(g, old).score, 16, Look.MUTED) if old else mats,
		row([lab("Feng shui %+d, %s" % [s.score, FengShui.grade(s.score).to_lower()], 18, Look.signed_color(s.score), true),
			lab("%d°" % roundi(Climate.reading(g, r).at), 18, Look.heat(Climate.reading(g, r).at), true, false)]),
		lab("Wall to wall with its neighbour: no road fits between." if Streets.house(r.type) and Streets.walled(draft.land(), r) else "", 15, Look.tone("bad")),
		_qi_note(r),
		list if why else lab("Nothing helps or harms this spot. Drag the room, or let us find a better one.", 16, Look.MUTED),
		_tight(nudge_items)] + [flow([hand] + _steps_from(r))] + [
		row([btn("Cancel", cancel_place), btn("Find a spot", func() -> void:
			var p := Sim.suggest(draft.land(), r.type, r.mat, r.get("id", -1))
			r.x = p.x
			r.y = p.y
			main.focus_on(Vector2(p.x + 1, p.y + 1))
			ghost_moved()), ok])], 6))
	_layout()

## A house in the way of the Qi that others live on.
func _qi_note(r: Dictionary) -> Control:
	var n := QiFlow.crossed(draft.land(), World.room_rect(r), r.get("id", -1)) if QiFlow.home(g) and not r.type in Data.OPEN_AIR else 0
	var l := lab("The Qi of %d door%s runs over this ground, and would have to go round." % [n, "" if n == 1 else "s"], 15, Look.tone("warn"))
	l.visible = n > 0
	return l

## A building lands on the paper instead of the ground.
func _draw_room(r: Dictionary) -> void:
	if r.has("plan"):
		Draft.shift(g, r.plan, r.x, r.y, r.mat)
		draft.pick(r.plan)
		return
	if Draft.add_room(g, r.type, r.mat, r.x, r.y).is_empty(): return
	main.sfx.play("good", 0.75)
	if not _keep_placing:
		cancel_place()
		return
	var next := Sim.suggest(draft.land(), r.type, r.mat)
	r.x = next.x
	r.y = next.y
	main.focus_on(Vector2(World.room_rect(r).get_center()))
	ghost_moved()

# --- dialogs ---

func close_modal() -> void:
	codex.drop()
	if modal:
		modal.queue_free()
		modal = null
	_sync_map_bar()

## `low`: the lower part of the screen only, so that what it is about can be seen above it.
## A scene: whoever it is about stands large above what is said, and the mountain stays in sight behind them.
func _scene(head: String, text: String) -> VBoxContainer:
	var v := _modal(head, text)
	if wide: return v
	var shade: ColorRect = modal.get_child(0)
	shade.color.a = 0.28
	var c: CenterContainer = modal.get_child(1)
	var p: Control = c.get_child(0)
	c.remove_child(p)
	modal.remove_child(c)
	c.queue_free()
	var stand_row := row([], 8)
	stand_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stand_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Feet behind the board, as if they stood there.
	var all := col([stand_row, p], -6)
	all.mouse_filter = Control.MOUSE_FILTER_IGNORE
	modal.add_child(all)
	all.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE, Control.PRESET_MODE_MINSIZE, 10)
	all.grow_vertical = Control.GROW_DIRECTION_BEGIN
	modal.set_meta("stand", stand_row)
	modal.set_meta("scene", true)
	return v

## Puts a face or a thing on the stage of the open scene.
func _stand(c: Control) -> void:
	if modal.has_meta("stand"):
		c.size_flags_vertical = Control.SIZE_SHRINK_END
		(modal.get_meta("stand") as Control).add_child(c)
		return
	var v: Control = modal.get_meta("body")
	v.add_child(c)
	v.move_child(c, 1)

func _modal(head: String, text: String, closable := false, low := false) -> VBoxContainer:
	Guard.mark("window " + head)
	close_modal()
	modal = Control.new()
	modal.theme = root.theme
	modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	if closable: modal.set_meta("closable", true)
	var shade := ColorRect.new()
	shade.color = Color(0.05, 0.02, 0.02, 0.6)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal.add_child(shade)
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	if low and not wide:
		c.anchor_top = 0.34
		shade.color.a = 0.12
	modal.add_child(c)
	var p := PanelContainer.new()
	var st := Look.board(Look.LACQUER, 20)
	p.add_theme_stylebox_override("panel", st)
	c.add_child(p)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	p.add_child(scroll)
	var v := col([title(head)] + ([lab(text, 18)] if text else []), 12)
	scroll.add_child(v)
	modal.set_meta("body", v)
	add_child(modal)
	_sync_map_bar()
	var page := modal
	var fit := func() -> void:
		if not is_instance_valid(page) or not is_instance_valid(scroll): return
		var room := page.size.y * 0.52 if page.has_meta("scene") else page.size.y * (0.66 if low and not wide else 1.0) - (52 if low else 80)
		scroll.custom_minimum_size = Vector2(minf(384, page.size.x - 60), minf(v.get_combined_minimum_size().y, room))
	v.minimum_size_changed.connect(fit)
	modal.resized.connect(fit)
	fit.call_deferred()
	return v

func _confirm(head: String, text: String, yes: String, cb: Callable, no := "Keep it") -> void:
	var v := _modal(head, text, true)
	v.add_child(row([btn(no, close_modal), btn(yes, func() -> void:
		close_modal()
		cb.call(), true)]))

func _show_event() -> void:
	if g.event.id == "realm":
		realm.inside()
		return
	if g.event.id == "work":
		furnace.fire()
		return
	if g.event.id == "town" and g.event.mode == "shop":
		main.sfx.play("good", 0.7)
		town.open()
		return
	var seen := Scenes.now(g)
	if seen:
		main.scenes.board(seen)
		return
	var e := Events.view(g)
	var v := _scene(e.title, e.text)
	main.sfx.play("good", 0.7)
	var face: Dictionary = g.event.get("face", g.event.get("recruit", {}))
	if g.event.id == "relic":
		var art := RelicArt.make(g, g.event.t, 156)
		_stand(art)
	if g.event.id == "seek" and Hunt.now(g): _stand(SeekPage.pic(Hunt.now(g).k, 150))
	if g.event.id == "bygone" and g.event.tale == "tomb": _stand(bygone.stand())
	if g.event.id == "dawn":
		face = Person.any(g, g.event.who)
		(modal.get_child(0) as ColorRect).color = Color(0.2, 0.14, 0.04, 0.66)
		if g.disciples.has(face): main.valley.burst("dawn", face.pos, Look.EL[Data.LAWS[face.law].el].lightened(0.35))
	if g.event.id == "oath":
		if g.event.tenet == "duel": face = {"look": g.event.look, "law": Sects.leader(g.event.sect).law, "stage": 4, "mood": 60, "scars": [], "focus": "guardian"}
		else:
			var art := TenetsPage.plaque(g.event.tenet, 92)
			art.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			_stand(art)
	if g.event.id in ["four", "jade"]:
		var art := SignSeal.guard(g.event.k) if g.event.id == "four" else SignSeal.jade(g.event.item.jade, 96)
		art.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_stand(art)
		if g.event.id == "four":
			main.sfx.play("guard_" + g.event.k)
			main.valley.burst("ascend", Aegis.heart(g))
	if g.event.id == "first":
		# Those it is about look at you while you read.
		var faces: Array = {"gate": ["a", "b", "c"], "words": ["a", "b", "c"], "stone": ["c"]}.get(g.event.m, []).map(func(p: String) -> Dictionary: return First.who(g, p))
		if g.event.m in ["stranger", "wakes"]: faces = [g.first.stranger.person]
		if faces:
			var line := row(faces.map(func(d: Dictionary) -> Control:
				var under := lab(Lives.short(d), 16, Look.GOLD, true)
				under.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				var one := col([Portrait.make(d, 104 if faces.size() > 1 else 128)] + ([under] if g.event.m != "stranger" else []), 2)
				one.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
				return one), 10)
			line.alignment = BoxContainer.ALIGNMENT_CENTER
			_stand(line)
		if g.event.m == "stone":
			(modal.get_child(0) as ColorRect).color = Color(0.2, 0.14, 0.04, 0.5)
			main.valley.burst("dawn", First.who(g, "c").pos, Look.GOLD.lightened(0.35))
			main.sfx.play("rise", 0.7, -6.0)
	if g.event.id == "story":
		var told: bool = g.event.beat in ["heart", "last", "eve"] or g.event.beat == "told" and g.story.known and g.event.title.begins_with(g.story.name)
		var art := StoryArt.make(maxi(1, g.story.chapter)) if g.event.beat in ["open", "fate"] else (StoryArt.foe(g) if told else null)
		if g.event.beat != "scene": modal.set_meta("mood", (["foe-" + g.story.foe] if g.story.known else []) + ({"heart": ["mourn"], "last": ["tribulation"], "eve": ["night"]}.get(g.event.beat, []) as Array))
		if g.event.beat == "open" and g.story.chapter == 4: v.add_child(StoryArt.foe(g, "", 104))
		if art:
			_stand(art)
		face = Person.any(g, g.event.get("who", -1)) if g.event.beat == "scene" and str(Story.scene(g)).contains("%s") else {}
	if g.event.id in ["relic", "oath", "seek"]: pass
	elif g.event.get("sect", "") and g.event.id != "crisis": face = Portraits.tag_leader(g, Sects.leader(g.event.sect))
	elif g.event.id == "seat": face = Master.face(g)
	elif g.event.id == "crisis": face = Person.any(g, g.event.who)
	elif g.event.id == "hearth": face = Hearth.home(g, g.event.home).get("who", {})
	elif g.event.id == "dark" or g.event.id == "soul" and not face: face = Person.any(g, g.event.get("who", -1))
	elif g.event.get("tale", "") == "letters": face = Saga._young(g, g.event.child)
	elif not face and (Tales.LIST.has(g.event.id) or g.event.id in ["cast", "might"] or g.event.get("tale", "") == "vow"): face = Tales._find(g, g.event.who)
	if not face: face = Person.any(g, int(g.event.get("who", -1))) if g.event.get("who", -1) is int else {}
	if face:
		var p := Portrait.make(face, 152 if g.event.id not in ["crisis", "hearth"] else 128)
		p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_stand(p)
		# Whoever it is about as well stands beside them.
		var too: Dictionary = Person.any(g, int(g.event.other)) if g.event.get("other", -1) is int and g.event.get("other", -1) >= 0 else {}
		if too and too != face: _stand(Portrait.make(too, 152))
	cast.picture(v)
	for i: int in e.options.size():
		var o: Array = e.options[i]
		var card := _card(col([lab(o[0], 19, Look.TEXT if o[2] else Look.MUTED, true), lab(o[1], 16, Look.MUTED)] + ([] if o[2] else [lab(o[3] if o.size() > 3 else "You do not have enough", 16, Look.tone("bad"))]), 0), func() -> void:
			if not o[2]: return
			var cart: bool = g.event.get("m", "") == "cart"
			Events.choose(g, i)
			close_modal()
			if cart and g.below.state == 1: below.show())
		if not o[2]: card.modulate.a = 0.6
		v.add_child(card)
	# What need not be answered this minute can go back on the desk, or to whoever keeps it.
	if Tray.may(g):
		var by := Tray.elder(g)
		v.add_child(flow([btn("Leave it on the desk", func() -> void:
			Tray.lay(g)
			close_modal()
			main.save())] + ([btn("Leave it to %s" % Lives.short(by), func() -> void:
			Tray.answer(g, by)
			close_modal()
			main.save())] if by else [])))

func _show_trib() -> void:
	var t: Dictionary = g.trib
	var d := Person.find(g, t.who)
	var head := "Strike %d of 9" % mini(9, t.wave + 1)
	if t.result: head = {"core": "A golden core" if t.get("stage", 6) == 6 else "Another realm", "withdrew": "Called back", "dead": "The ninth cloud closes"}[t.result]
	var v := _modal(head, t.last, false, true)
	(modal.get_child(0) as ColorRect).color = Color(0.05, 0.05, 0.16, 0.72 if wide else 0.3)
	main.cam.position = Art.iso(d.pos) + Vector2(0, 110) if not wide else Art.iso(d.pos)
	if t.result:
		v.add_child(btn("Continue", func() -> void:
			Trib.close(g)
			close_modal(), true))
		return
	var p := Portrait.make(d, 72)
	v.add_child(row([p, col([
		lab("Health %d of %d" % [t.hp, t.max_hp], 17, Look.TEXT, true), bar(func() -> float: return t.hp / t.max_hp, Look.CINNABAR, 12),
		lab("Qi %d" % t.qi, 17, Look.TEXT, true), bar(func() -> float: return t.qi / 100.0, Look.GOLD, 12),
	] + ([lab("Tempered once" if t.temper == 1 else "Tempered %d times" % t.temper, 16, Look.MUTED)] if t.temper else []) + ([lab("On the way to a core of the %s" % Golden.grade_text(Golden.grade_of(t.ready + Golden.storm(t))), 16, Look.GOLD, true)] if t.get("stage", 6) == 6 and t.has("ready") else []), 4)], 12))
	beyond.storm(v, t.get("stage", 6))
	for s: String in Trib.STANCES:
		var x := Trib.expected(g, t, s)
		var can: bool = (s != "guard" or t.qi >= Beyond.guard_cost(t)) and (s != "burn" or Reckon.can_burn(g, t))
		var note := "%d to %d damage" % x
		var deadly: bool = x[1] >= t.hp
		if deadly: note += ", could be fatal"
		if s == "burn": note += ". Costs %d" % Reckon.burn_cost(t)
		if s == "guard": note += ", %d Qi" % Beyond.guard_cost(t)
		# What the two plain ones do is said by their numbers. The valley needs the room.
		var more: Array = [] if can and s in ["endure", "guard"] else [lab(Trib.STANCES[s][1] if can else "Not enough Qi left" if s == "guard" else "Not enough spirit stones", 16, Look.MUTED)]
		var card := _card(col([row([lab(Trib.STANCES[s][0], 19, Look.TEXT, true), lab(note, 16, Look.tone("bad") if deadly else Look.GOLD, true, false)])] + more, 0), func() -> void:
			if not can: return
			main.cam.position = Art.iso(d.pos) + (Vector2(0, 40) if not wide else -Vector2(0, 90))
			main.hands.bolt(t.wave, func() -> Vector2: return main.get_viewport().get_canvas_transform() * (Art.iso(d.pos + Vector2(0.5, 0.5)) - Vector2(0, 28)), func(caught: float) -> void:
				if g.trib.is_empty() or g.trib.result: return
				Trib.strike(g, s, caught)
				main.save()
				_hold = 1.0
				main.linger(1.0)
				main.valley.burst("strike", d.pos)
				if caught > 0.5: main.valley.float_text(d.pos, Zh.of("Caught!"), Look.GOLD)
				if g.trib.result == "core":
					_hold = 2.4
					main.valley.burst("great", d.pos)))
		if not can: card.modulate.a = 0.5
		v.add_child(card)
	v.add_child(btn("Call them back: lose half their Qi, gain a scar", func() -> void:
		Trib.withdraw(g)
		main.save()
		_show_trib()))

func _show_won() -> void:
	g.won_seen = true
	var core: Array = g.disciples.filter(func(d: Dictionary) -> bool: return d.stage >= 7)
	var v := _modal("The sect has a Golden Core", "On day %d, %s became the first of %s to outlast the storm. %s The mountain is yours now, and so is everything that will come looking for it." % [int(g.time / Data.DAY) + 1, core[0].name if core else "a disciple", g.sect, "Nobody was lost on the way." if g.fallen.is_empty() else "Remember %s." % ", ".join(g.fallen)], true)
	main.sfx.play("good")
	v.add_child(lab("This is where the long road begins. Six realms stand above it, and the next is the Nascent Soul. From now on the world changes its age every year.", 17))
	if core: v.add_child(btn("The long road up", Ladder.realms.bind(self, core[0])))
	v.add_child(btn("Go on", close_modal, true))

func _show_lost() -> void:
	Cycle.keep(g)
	var v := _modal("The mountain is sealed" if g.concord.sealed else "The mountain is quiet", ("%s stood for %d days. The seals of all sects hang on the gate, and nobody had to draw a sword." if g.concord.sealed else "%s stood for %d days. The mist has taken the steps back.") % [g.sect, int(g.time / Data.DAY) + 1] if g.time >= Data.DAY else "%s stood for a single day. The mist has taken the steps back." % g.sect)
	if g.karma.falls >= Karma.STAND[g.hard]: v.add_child(lab("The gate fell once too often. What led to it stands in the chronicle.", 17, Look.MUTED))
	for old: Dictionary in SaveGame.earlier().filter(func(x: Dictionary) -> bool: return not x.lost and x.sect == g.sect).slice(0, 2):
		v.add_child(btn("Go back to day %d, %02d:%02d" % [int(old.time / Data.DAY) + 1, int(Brain.hour(old)), int(fposmod(Brain.hour(old), 1.0) * 60)], func() -> void:
			close_modal()
			main.back_to(old)
			main.resume()))
	v.add_child(btn("Found a new sect", func() -> void: _new_sect(false), true))

func show_title(can_continue: bool) -> void:
	if main.playing and main._save_in <= 0: main.save_now()
	main.playing = false
	can_go_on = can_continue
	for c: Control in [top, alerts, nav, sheet, place, orders]: c.hide()
	close_modal()
	modal = Control.new()
	modal.theme = root.theme
	modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	var wash := TextureRect.new()
	var gr := Gradient.new()
	gr.colors = [Color(0.1, 0.04, 0.04, 0.9), Color(0.1, 0.04, 0.04, 0.25), Color(Look.INK, 0.9)]
	gr.offsets = [0.0, 0.5, 1.0]
	var gt := GradientTexture2D.new()
	gt.gradient = gr
	gt.fill_to = Vector2(0, 1)
	wash.texture = gt
	wash.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wash.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal.add_child(wash)
	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	for s: String in ["left", "right", "bottom"]: m.add_theme_constant_override("margin_" + s, 28)
	m.add_theme_constant_override("margin_top", 28 if wide else 110)
	modal.add_child(m)
	var name := title("Cloudroot", 68)
	name.add_theme_color_override("font_color", Look.GOLD)
	var sub := lab("Raise a sect on a mountain that does not want one.", 21, Look.TEXT, true)
	var gap := Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var v := col([name, sub, gap], 4)
	if can_continue: v.add_child(btn("Continue %s, day %d" % [g.sect, int(g.time / Data.DAY) + 1], func() -> void:
		main.playing = true
		_show_bars()
		main.resume(), true))
	if Guard.crashed: v.add_child(btn("The game closed by itself last time", _after_crash))
	v.add_child(btn("Found a new sect", func() -> void: _new_sect(can_continue), not can_continue))
	var side := flow([btn("Save places 存档", saves.show), btn("Handbook 万法阁", codex.show), btn("Deeds 功绩", codex.deeds)])
	for b: Button in side.get_children(): b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(side)
	var fresh: bool = main.updater.state in ["found", "ready"]
	var up := btn("Update to %s" % main.updater.found.version if fresh else "Version %s" % Updater.here(), updates.show)
	if not fresh: up.add_theme_stylebox_override("normal", Look.box(Color.TRANSPARENT, 4, 0))
	var tongue := btn(Zh.other(), func() -> void:
		_speak()
		show_title(can_go_on))
	tongue.add_theme_stylebox_override("normal", Look.box(Color.TRANSPARENT, 4, 0))
	v.add_child(row([up, tongue]))
	for b: Button in [up, tongue]: b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 10)
	m.add_child(v)
	modal.set_meta("front", true)
	add_child(modal)

## After the game has closed by itself: what this start leaves out, earlier saves, and a report to copy.
func _after_crash() -> void:
	var v := _modal("The game closed by itself", "", true)
	modal.set_meta("title", true)
	if Guard.careful: v.add_child(lab("This is a careful start: no sound, no language model, and simple effects. If it runs well, close the game and open it again to have everything back.", 17))
	v.add_child(lab("Your sect is still saved. If it closes at the same place again, open an earlier save.", 17))
	var list := SaveGame.earlier()
	for old: Dictionary in list:
		v.add_child(btn("Go back to day %d, %02d:%02d" % [int(old.time / Data.DAY) + 1, int(Brain.hour(old)), int(fposmod(Brain.hour(old), 1.0) * 60)], func() -> void:
			main.back_to(old)
			show_title(true)))
	if list.is_empty(): v.add_child(lab("There is no earlier save yet. From now on the last three mornings are kept.", 16, Look.MUTED))
	v.add_child(section("What happened"))
	v.add_child(lab("A report of what the game was doing. It stays on this phone unless you copy it and send it to somebody.", 16, Look.MUTED))
	v.add_child(btn("Copy the report", func() -> void:
		DisplayServer.clipboard_set(Guard.full_report())
		toast("Copied. Paste it wherever you want to send it.", "good"), true))
	v.add_child(btn("Back", func() -> void: show_title(can_go_on)))

func _speak() -> void:
	Zh.turn(not Zh.on)
	main.voice.tongue()
	main.save_settings()

func _show_bars() -> void:
	for c: Control in [top, alerts, nav]: c.show()

var _new := {"hard": 1, "look": 0, "name": "", "me": "", "scroll": true, "start": "plain", "kind": "plain", "place": -1, "heaven": HeavenPage.fresh(), "past": BygonePage.fresh()}

## place: where the new sect is kept. -1 takes a free place if there is one, so that nothing has to go.
func _new_sect(replaces: bool, fresh := true, place := -1) -> void:
	if fresh and replaces and place < 0:
		place = SaveGame.free_spot()
		replaces = place < 0
	if fresh: _new = {"place": place, "hard": 1, "look": randi() % 10000, "name": ["Quiet Peak", "Nine Pines", "Lantern Ridge", "Heron Gate", "Still Water"].pick_random(), "me": Master.NAMES.pick_random(), "scroll": true, "start": "plain", "kind": "plain", "heaven": HeavenPage.fresh(), "past": BygonePage.fresh()}
	if fresh: Cycle.keep(g)
	var v := _modal("Found a sect", "This replaces %s. It cannot be undone." % g.sect if replaces else ("Three disciples are waiting for an answer. Your other sects stay where they are." if _new.place >= 0 and can_go_on else "Three disciples are waiting for an answer."))
	var field := func(key: String, most: int) -> LineEdit:
		var e := LineEdit.new()
		e.text = Zh.of(_new[key])
		e.max_length = most
		e.custom_minimum_size.y = 48
		e.select_all_on_focus = true
		e.text_changed.connect(func(t: String) -> void: _new[key] = t)
		return e
	v.add_child(row([col([Portrait.make({"look": _new.look, "law": "", "stage": 5, "mood": 60, "scars": [], "focus": "balanced"}, 92), btn("Another", func() -> void:
		_new.look = Portraits.next_look(_new.look)
		_new_sect(replaces, false))], 4), col([lab("The sect", 16, Look.MUTED), field.call("name", 20), lab("You, its master", 16, Look.MUTED), field.call("me", 18)], 4)], 12))
	bygone.choose(v, _new.past, func() -> void: _new_sect(replaces, false))
	var pick := func(key: String, names: Array) -> void:
		var ways := row([], 6)
		for i in names.size():
			var c := chip(names[i], (1 - int(_new[key]) if key == "scroll" else int(_new[key])) == i, func() -> void:
				_new[key] = i if key == "hard" else (i == 0 if key == "scroll" else i == 1)
				_new_sect(replaces, false))
			c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			ways.add_child(c)
		v.add_child(ways)
	var how: Dictionary = _new.heaven
	if how.step == 0:
		pick.call("hard", Data.HARD.map(func(x: Array) -> String: return x[0]))
		v.add_child(lab(Data.HARD[_new.hard][1], 16, Look.MUTED))
	how.hard = _new.hard
	v.add_child(heaven.card(how, func() -> void: heaven.choose(how, func() -> void:
		_new.hard = how.hard
		_new_sect(replaces, false))))
	pick.call("scroll", ["The long scroll", "No story"])
	v.add_child(lab("Five chapters, and an enemy drawn by chance. No two games tell the same one." if _new.scroll else "Nobody is behind anything. The sect goes where you take it.", 16, Look.MUTED))
	var ways: Array = Scroll.STARTS.keys().filter(func(k: String) -> bool: return Scroll.STARTS[k].lock in [""] + Cycle.open())
	if _new.scroll and ways.size() > 1:
		v.add_child(lab("How it begins", 17, Look.GOLD, true))
		v.add_child(flow(ways.map(func(k: String) -> Button: return chip(Scroll.STARTS[k].name, _new.start == k, func() -> void:
			_new.start = k
			_new_sect(replaces, false)))))
		v.add_child(lab(Scroll.STARTS[_new.start].text + ".", 16, Look.MUTED))
	v.add_child(oath.kinds(_new.kind, func(k: String) -> void:
		_new.kind = k
		_new_sect(replaces, false)))
	var was_lost: bool = g.lost
	v.add_child(row([btn("Back", func() -> void: show_title(can_go_on and not was_lost)), btn("Begin", func() -> void:
		_show_bars()
		main.begin(_new.name.strip_edges() if _new.name.strip_edges() else "Quiet Peak", _new.hard, _new.place, how)
		g.me.look = _new.look
		if _new.me.strip_edges(): g.me.name = _new.me.strip_edges()
		Myself.wear_name(g)
		Tenets.begin(g, _new.kind)
		if _new.scroll: Story.begin(g, _new.start, Cycle.open(), Cycle.book().last)
		Bygone.begin(g, BygonePage.chosen(_new.past), _new.past.life)
		Zh.leave([g.sect, g.me.name] + Bygone.names(g) + ([g.story.name] if g.story.on else []))
		main.save(), true)]))

# --- the contest ---

func _show_bout() -> void:
	var b: Dictionary = g.bout
	var d := Person.any(g, b.who)
	if d.is_empty():
		g.bout = {}
		return
	var f := Cup.foe(g)
	var duel: bool = b.has("peer")
	var v := _modal(({"won": "The duel is ours", "lost": "The duel is theirs"} if duel else {"won": "Champion of five peaks", "lost": "Out of the contest"}).get(b.result, "A duel 问剑" if duel else Cup.ROUNDS[b.round]), b.last)
	if b.result:
		v.add_child(btn("Continue", func() -> void:
			Cup.close(g)
			main.save()
			close_modal(), true))
		return
	var foe_look := Sects.leader(f.sect)
	foe_look.look = f.look
	if duel: foe_look = Peers.face(Peers.find(g, b.peer))
	var side := func(p: Dictionary, name: String, note: String, n: int) -> Control:
		var pips := row([], 6)
		for i in 3:
			var c := ColorRect.new()
			c.custom_minimum_size = Vector2(20, 9)
			c.color = Look.GOLD if i < n else Look.INK
			pips.add_child(c)
		return col([Portrait.make(p, 104), lab(name, 17, Look.TEXT, true), lab(note, 16, Look.MUTED), pips], 4)
	v.add_child(row([side.call(d, d.name, "Strength %d" % Person.might(d), b.us), side.call(foe_look, f.name, "%s. Strength %d" % [Sects.ALL[f.sect].name, f.might] if not duel else "Strength %d" % f.might, b.them)], 12))
	var el := Cup.foe_el(g)
	var luck := Elements.odds([d], el, 14)
	v.add_child(lab(Elements.text(el) + (" For us: %+d%%." % luck if luck else ""), 16, Look.EL[el]))
	v.add_child(lab(b.tell, 18, Look.GOLD, true))
	v.add_child(lab("Usually true, not always. Even stances give us %d%%; the right one adds 28, the wrong one takes 28." % Cup.even(g), 16, Look.MUTED))
	for s: String in Cup.STANCES:
		var beats: String = Cup.STANCES[Cup.STANCES[s][1]][0].to_lower()
		v.add_child(_card(row([lab(Cup.STANCES[s][0], 19, Look.TEXT, true), lab("Beats %s" % beats, 16, Look.MUTED, false, false)]), func() -> void: _bout_act(s)))
	var art := Cup.best_art(g)
	if art and b.art: v.add_child(_card(row([lab(art.name, 19, Look.TIER[art.tier], true), lab("+%d%%, once a bout" % Cup.art_worth(g, art), 16, Look.GOLD, true, false)]), func() -> void: _bout_act("art")))

func _bout_act(s: String) -> void:
	var was: int = g.bout.us
	var round_: int = g.bout.round
	Cup.act(g, s)
	main.sfx.play("hit" if g.bout.us > was or g.bout.round > round_ or g.bout.result == "won" else "bad")
	main.save()
	_show_bout()
