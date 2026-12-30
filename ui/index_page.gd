class_name IndexPage
extends RefCounted
## Everything there is to open 全览: a line to search, the master's shortcuts, and every page under its heading.
## It is one of the tabs of the desk.

var h: Hud
var g: Dictionary:
	get: return h.g
var _said := ""
var group := ""  ## the heading that lies open, or "" for all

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
			"room": list.add_child(h._card(h.col([h.lab(Data.ROOMS[x[1]].name, 18, Look.TEXT, true), h.lab("Build one", 16, Look.MUTED)], 0), h.start_place.bind(x[1])))
	if got.is_empty(): list.add_child(h.lab("Nothing by that name.", 17, Look.MUTED))
	elif got.size() > 14: list.add_child(h.lab("And %d more" % (got.size() - 14), 16, Look.MUTED))

func _all(list: VBoxContainer) -> void:
	var near := Index.near(g)
	if near:
		list.add_child(h.section("Close at hand"))
		list.add_child(shortcuts())
	for k: String in g.index.fresh.duplicate(): list.add_child(_row(k))
	for id: String in Index.GROUPS:
		var all: Array = Index.under(g, id).filter(func(k: String) -> bool: return k not in g.index.fresh)
		if all.is_empty(): continue
		var open_: bool = group == id
		list.add_child(h._card(h.row([h.col([h.lab(Index.GROUPS[id], 19, Look.GOLD, true), h.lab(", ".join(all.map(func(k: String) -> String: return plain(k))), 16, Look.MUTED)], 0)], 8), func() -> void:
			group = "" if group == id else id
			h._rebuild(h._sheet_sig.call())))
		if open_: for k: String in all: list.add_child(_row(k))
	if Index.waiting(g): list.add_child(h.lab("More will turn up soon.", 16, Look.MUTED))

## The name without its second name, for places with little room.
static func plain(k: String) -> String:
	var s: String = Index.LIST[k][0]
	var tail := s.substr(s.rfind(" ") + 1)
	return Zh.of(s) if Zh.on else (s.trim_suffix(" " + tail) if tail and tail.unicode_at(0) >= 0x3000 else s)

func _row(k: String) -> Control:
	var new_: bool = k in g.index.fresh
	var words := h.col([h.lab(Index.LIST[k][0], 18, Look.TEXT, true), h.lab(Index.LIST[k][2], 16, Look.MUTED)], 0)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var card := h._card(h.row([words] + ([h.lab("New", 16, Look.GOLD, true, false)] if new_ else []), 8), open.bind(k))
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
	return h.flow(Index.near(g).map(func(k: String) -> Button: return h.btn(plain(k), open.bind(k), k in g.index.pins)))
