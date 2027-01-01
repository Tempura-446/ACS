class_name IndexPage
extends RefCounted
## Everything there is to open 全览: a line to search, the master's shortcuts, and every page under its heading.
## It is one of the tabs of the desk.

var h: Hud
var g: Dictionary:
	get: return h.g
var _said := ""

func open(k: String) -> void:
	match k:
		"build": h.show_build()
		"people": h.show_people()
		"stores": h.stores.show("Goods")
		"me": h.me.show()
		"log": h.show_log()
		"handbook": h.codex.show()
		"settings": h.show_settings(true)
		"board": h.board.show("Missions")
		"world": h.show_world()
		"stature": h.stature.show()
		"goals": h.long_road.show()
		"roads": h.roads.show()
		"battle": h.battle.show()
		"courts": h.precinct.show()
		"plan": h.plan.show()
		"qi": h.qi.show()
		"story": h.story.show()
		"cast": h.cast.show()
		"lines": h.lines.show()
		"clans": h.clans.show()
		"mart": h.mart.show()
		"trade": h.trade.show()
		"hearth": h.hearth.show()
		"below": h.below.show()
		"wares": h.wares.show()
		"bank": h.bank.show()
		"oath": h.oath.show()
		"commons": h.commons.show()
		"draft": h.draft.enter()
		"land": h.land.show()
		"bastion": h.bastion.show()
		"teams": h.teams.show()
		"goods": h.goods.show()
		"furnace": h.furnace.show()
		"lore": h.lore.show()
		"talisman": h.talisman.show()
		"arms": h.arms.show()
		"life": h.life.show()
		"outer": h.outer.show()
		"roam": h.roam.show()
		"peers": h.peers.show()
		"nine": h.nine.show()
		"signs": h.signs.show()
		"aegis": h.aegis.show()
		"flags": h.flags.show()
		"charts": h.charts.show()
		"court": h.court.show()
		"teach": h.lecture.show()
		"refine": h.refine.show()
		"faith": h.faith.show()
		"beasts": h.beasts.show()
		"treasures": h.treasure.show()
		"anchors": h.anchors.show()
		"core": h.core.show()
		"mights": h.might.show()
		"stars": h.stars.show()
		"concord": h.concord.show()
		"campaign":
			if Campaign.now(g).is_empty():
				# There is no war yet: the way to one leads over the map.
				h._site = -1
				h.show_world()
			else: h.campaign.show()
		"grand": h.grand.show()
		"beasts_guard": h.grand.beasts()
		"relay": h.relay.show()
		"souls": h.soul.show()
		"justice": h.justice.show()
		"cell": h.cell.show()
		"dark": h.dark.show()
		"peak": h.peak.show()
		"annals": h.ties.annals()
		"saves": h.saves.show()
		"heaven": h.heaven.show()
		"updates": h.updates.show()
	Index.looked(g, k)

## What stands under a heading, in a line.
func names(id: String) -> String:
	return ("、" if Zh.on else ", ").join(Index.under(g, id).map(func(k: String) -> String: return Zh.of(Index.STRIP[id][k])))

## Opens a heading at whatever is most worth seeing there.
func enter(id: String) -> void:
	var k := Index.door(g, id)
	if k: open(k)

## The other pages about the same thing, in one line that can be pushed sideways. null when there are none.
func strip(kind: String) -> Control:
	if not Index.LIST.has(kind) or Index.LIST[kind][1] == "bar": return null
	var id: String = Index.LIST[kind][1]
	var all: Array = Index.under(g, id).filter(func(k: String) -> bool: return k == kind or k != "campaign" or not Campaign.now(g).is_empty())
	if all.size() < 2: return null
	var line := h.row([], 0)
	var here: Button = null
	for k: String in all:
		var b := h.chip(Index.STRIP[id][k], k == kind, func() -> void: if k != kind: open(k))
		b.add_theme_font_size_override("font_size", 16)
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		# Words on a line, not pills: the tabs of the page itself stand right below.
		var under := StyleBoxFlat.new()
		under.bg_color = Color.TRANSPARENT
		under.border_color = Look.GOLD if k == kind else Color(Look.MUTED, 0.25)
		under.border_width_bottom = 3 if k == kind else 1
		under.content_margin_left = 10
		under.content_margin_right = 10
		for t: String in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(t, under)
		b.add_theme_color_override("font_color", Look.GOLD if k == kind or Index.unseen(g, k) else Look.MUTED)
		if k == kind: here = b
		# Each page has a face, so that one finds it again without reading.
		b.custom_minimum_size = Vector2(76, 66)
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		under.content_margin_top = 36
		var face := Tile.page(k, Vector2(36, 32))
		b.add_child(face)
		face.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		face.offset_top = 2
		face.offset_bottom = 34
		face.offset_left = -18
		face.offset_right = 18
		if k != kind: face.modulate.a = 0.75
		line.add_child(b)
	var box := ScrollContainer.new()
	box.name = "Strip"
	box.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	box.scroll_deadzone = 12
	box.add_child(line)
	box.ready.connect(func() -> void: (func() -> void: if is_instance_valid(here): box.ensure_control_visible(here)).call_deferred())
	return box

func into(v: VBoxContainer) -> void:
	var line := LineEdit.new()
	line.placeholder_text = "Look for a page, a person or a building"
	line.text = _said
	line.custom_minimum_size.y = 48
	line.clear_button_enabled = true
	v.add_child(line)
	var list := h.col([], 8)
	v.add_child(list)
	var fill := func(t: String) -> void:
		_said = t
		for c: Node in list.get_children():
			list.remove_child(c)
			c.queue_free()
		if t.strip_edges(): _found(list, t)
		else: _all(list)
		h._wrap(list)
	line.text_changed.connect(fill)
	fill.call(_said)

func _found(list: VBoxContainer, t: String) -> void:
	var got := Index.find(g, t)
	for x: Array in got.slice(0, 14):
		match x[0]:
			"page": list.add_child(_row(x[1]))
			"person":
				var d := Person.any(g, x[1])
				list.add_child(h._card(h.row([Portrait.make(d, 44), h.col([h.lab(d.name, 18, Look.TEXT, true), h.lab(Cultivation.title(d), 16, Look.MUTED)], 0)], 10), h.open_disciple.bind(int(d.id))))
			"room": list.add_child(h._card(h.row([_small(Tile.room(x[1], "timber", Vector2(64, 52))), h.col([h.lab(Data.ROOMS[x[1]].name, 18, Look.TEXT, true), h.lab("Build one", 16, Look.MUTED)], 0)], 10), h.start_place.bind(x[1])))
	if got.is_empty(): list.add_child(h.lab("Nothing by that name.", 17, Look.MUTED))
	elif got.size() > 14: list.add_child(h.lab("And %d more" % (got.size() - 14), 16, Look.MUTED))

func _all(list: VBoxContainer) -> void:
	var near := Index.near(g)
	if near:
		list.add_child(h.section("Close at hand"))
		list.add_child(shortcuts())
	var tiles := []
	for id: String in Index.GROUPS:
		var all: Array = Index.under(g, id)
		if id == "bar" or all.is_empty(): continue
		tiles.append(h.tile(Tile.page(id), Index.GROUPS[id], enter.bind(id), {"call": all.any(func(k: String) -> bool: return k in g.index.fresh)}))
	list.add_child(h.grid(tiles, 3))
	if Index.waiting(g): list.add_child(h.lab("More will turn up soon.", 16, Look.MUTED))

## The name without its second name, for places with little room.
static func plain(k: String) -> String:
	var s: String = Index.LIST[k][0]
	var tail := s.substr(s.rfind(" ") + 1)
	return Zh.of(s) if Zh.on else (s.trim_suffix(" " + tail) if tail and tail.unicode_at(0) >= 0x3000 else s)

static func _small(c: Control) -> Control:
	c.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return c

func _row(k: String) -> Control:
	var new_: bool = k in g.index.fresh
	var words := h.col([h.lab(Index.LIST[k][0], 18, Look.TEXT, true), h.lab(Index.LIST[k][2], 16, Look.MUTED)], 0)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var card := h._card(h.row([_small(Tile.page(k, Vector2(48, 44))), words] + ([h.lab("New", 16, Look.GOLD, true, false)] if new_ else []), 8), open.bind(k))
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var pinned: bool = k in g.index.pins
	var star := h.chip("Kept" if pinned else "Keep", pinned, func() -> void:
		if not Index.pin(g, k): h.toast("There is room for %d" % Index.PINS, "info")
		h.main.save()
		h._rebuild(h._sheet_sig.call()))
	star.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return h.row([card, star], 6)

## The master's own shortcuts, and what was opened last.
func shortcuts() -> Control:
	return h.grid(Index.near(g).map(func(k: String) -> Control: return h.tile(Tile.page(k, Vector2(60, 46)), plain(k), open.bind(k))), 4)
