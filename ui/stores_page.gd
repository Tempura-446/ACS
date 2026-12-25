class_name StoresPage
extends RefCounted
## What the sect owns: goods, pills, gear and arts, and the standing orders that fill the shelves.

var h: Hud
var g: Dictionary:
	get: return h.g
var tab := "Goods"

func show(at := "") -> void:
	if at: tab = at
	elif h._toggle("stores"): return
	h._open_sheet("stores", "Stores", func() -> String: return str([tab, g.pills, g.orders, g.targets, g.goal, g.smith, g.vault.map(func(it: Dictionary) -> int: return it.id), g.shelf, int(g.stock.ore), int(g.stock.hide)]), _body)

func _body() -> void:
	var tabs := h.row([])
	for t: String in ["Goods", "Pills", "Armoury", "Arts"]:
		var b := h.chip(t, tab == t, func() -> void: tab = t)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tabs.add_child(b)
	h.body.add_child(tabs)
	match tab:
		"Goods": _goods()
		"Pills": _pills()
		"Armoury": _armoury()
		"Arts": _arts()

func _goods() -> void:
	h.body.add_child(h.section("Gather until we have"))
	for res: String in g.targets: h.body.add_child(h._stepper(res, Data.RES_NAME[res], "", g.targets, res, 10 if res != "spirit" else 5, 200))
	h.body.add_child(h.section("Craft materials"))
	for r: Array in [["ore", "Turns up in boulders, spirit veins and ruins"], ["hide", "From beasts we defeat, lairs and vales"]]:
		h.body.add_child(h.row([Icon.make(r[0], 24), h.col([h.lab(Data.RES_NAME[r[0]], 17, Look.TEXT, true), h.lab(r[1], 16, Look.MUTED)], 0), h.lab(str(int(g.stock[r[0]])), 19, Look.TEXT, true, false)]))
	h.body.add_child(h.lab("The sect's name: %d. Contests, missions, land and fine work spread it, and better recruits follow." % g.fame, 16, Look.MUTED))

func _pills() -> void:
	if not Goals.unlocked(g, "alchemy"):
		h.body.add_child(h.lab("Pills appear here once you can build an alchemy room.", 17, Look.MUTED))
		return
	h.body.add_child(h.lab("Alchemists refine until each number is met.", 16, Look.MUTED))
	for p: String in Data.PILLS:
		var def: Dictionary = Data.PILLS[p]
		h.body.add_child(h.col([h.row([h.lab(def.name, 18, Look.TIER[def.tier], true), h.lab(Items.tier_name(def.tier), 16, Look.TIER[def.tier], true, false)]),
			h.lab(def.desc, 16, Look.MUTED), h._stepper("", "Keep ready", "have %d" % g.pills[p], g.orders, p, 1, 9), h.cost_row(def.cost)], 0))

func _armoury() -> void:
	if Goals.unlocked(g, "forge"):
		h.body.add_child(h.section("Keep spare"))
		for s: String in Data.CRAFT:
			h.body.add_child(h._stepper("", Data.CRAFT[s].name, "have %d" % g.vault.filter(func(it: Dictionary) -> bool: return it.slot == s).size(), g.smith, s, 1, 6))
			var cost := h.cost_row(Items.craft_cost(g, s))
			if not g.rooms.any(func(r: Dictionary) -> bool: return r.type == Data.CRAFT[s].room and r.done): cost.add_child(h.lab("Build a %s first" % Data.ROOMS[Data.CRAFT[s].room].name.to_lower(), 16, Look.tone("bad"), false, false))
			h.body.add_child(cost)
		var care := []
		for i in Data.FINE.size(): care.append(h.chip(Data.FINE[i][0], g.smith.fine == i, func() -> void: g.smith.fine = i))
		h.body.add_child(h.flow(care))
		h.body.add_child(h.lab(Data.FINE[g.smith.fine][2], 16, Look.MUTED))
		var best := {}
		for d: Dictionary in g.disciples: if best.is_empty() or d.skills.craft > best.skills.craft: best = d
		if best:
			h.body.add_child(h.lab("What %s, our best hand, would make:" % Lives.short(best), 16, Look.MUTED))
			var line := h.row([], 10)
			var odds := Items.craft_odds(best, g.smith.fine)
			for t in 5: if odds[t]: line.add_child(h.lab("%s %d%%" % [Data.TIERS[t][0], odds[t]], 16, Look.TIER[t], true, false))
			h.body.add_child(line)
	h.body.add_child(h.section("In the stores"))
	if g.vault.is_empty(): h.body.add_child(h.lab("Nothing yet. The forge makes gear, and disciples bring things home from the world, though not all of it will reach this room.", 16, Look.MUTED))
	var all: Array = g.vault.duplicate()
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.tier > b.tier)
	for it: Dictionary in all: h.body.add_child(h.person.item_card(it, "Give", func() -> void: _item(it)))
	var sale := []
	for d: Dictionary in g.disciples: for it: Dictionary in d.bag: if it.has("price"): sale.append([d, it])
	if sale:
		h.body.add_child(h.section("Offered by disciples"))
		for s: Array in sale: h.body.add_child(h.person.item_card(s[1], "%s asks %d" % [Lives.short(s[0]), s[1].price], func() -> void: h.person.own_dialog(s[0], s[1])))

func _item(it: Dictionary) -> void:
	var v := h._modal(it.name, "%s. %s.%s" % [Items.tier_name(it.tier), Items.describe(g, it), " Made by %s." % it.maker if it.maker else ""], true)
	for d: Dictionary in g.disciples:
		var now: Dictionary = d.gear.get(it.slot, {})
		v.add_child(h._card(h.row([Portrait.make(d, 40), h.col([h.lab("Give to %s" % Lives.short(d), 17, Look.TEXT, true), h.lab("Wears %s, %s" % [now.name, Data.TIERS[now.tier][0].to_lower()] if now else "Has none", 16, Look.MUTED)], 0)], 8), func() -> void:
			Items.give(g, d, it)
			h.main.sfx.play("good")
			h.close_modal()))
	v.add_child(h.btn("Sell it for %d spirit stones" % maxi(1, Items.value(it) / 2), func() -> void:
		Items.sell(g, it)
		h.close_modal()))
	v.add_child(h.btn("Keep it", h.close_modal))

func _arts() -> void:
	h.body.add_child(h.lab("Anyone here may learn these. Heart methods 心法 deepen a law while meditating; forms 功法 are used in fights and grow with training.", 16, Look.MUTED))
	var all: Array = g.shelf.map(func(id: int) -> Dictionary: return g.arts[id])
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.tier > b.tier)
	for a: Dictionary in all:
		var who := g.disciples.filter(func(d: Dictionary) -> bool: return d.heart == a.id or d.forms.has(a.id)).map(func(d: Dictionary) -> String: return Lives.short(d)) as Array
		h.body.add_child(h.person.art_card(a, "Known by %s" % ", ".join(who) if who else "Nobody knows it yet", func() -> void: pass))
	var poets: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not d.muse.is_empty())
	for d: Dictionary in poets: h.body.add_child(h.lab("%s is writing something new, %d%% done." % [d.name, d.muse.have / Arts.MUSE * 100], 17, Look.GOLD))
	h.body.add_child(h.lab("Prodigies from Qi Gathering, and anyone at Foundation, can write new arts when their insight passes 30. The deeper the insight, the higher the tier.", 16, Look.MUTED))
