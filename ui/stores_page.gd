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
	h._open_sheet("stores", "Stores", func() -> String: return str([tab, Shelf.ORDER.map(func(r: String) -> int: return Shelf.heap(g, r)) if tab == "Goods" else [], g.elixirs.size(), g.star, g.cores, g.pills, g.orders, g.targets, g.goal, g.smith, g.vault.map(func(it: Dictionary) -> int: return it.id), g.shelf, int(g.stock.ore), int(g.stock.hide), [g.market.now, g.market.deal, g.market.loan, g.market.book, int(g.stock.spirit)] if tab == "Market" else []]), _body)

func _body() -> void:
	# Shelves that are still empty, and cannot be filled yet, are not shown.
	var open := {"Goods": true, "Market": Halls.open(g), "Pills": Goals.unlocked(g, "alchemy"), "Armoury": Goals.unlocked(g, "forge") or not g.vault.is_empty(), "Arts": true}
	if not open[tab]: tab = "Goods"
	var names: Array = open.keys().filter(func(t: String) -> bool: return open[t])
	if names.size() > 1: h.body.add_child(h.tabs(names, tab, func(t: String) -> void: tab = t))
	match tab:
		"Goods": _goods()
		"Market": h.halls.market()
		"Pills": _pills()
		"Armoury": _armoury()
		"Arts": h.lore.shelf()

## A storeroom to look at. What lies on the boards is what we have; a touch says the rest, and how much to keep.
func _goods() -> void:
	var need := Larder.eats(g, Larder.cooked(g))
	var gets := Larder.brings(g)
	if gets < need and Larder.lasts(g) < 20: h.body.add_child(h.row([Icon.make("rice", 24), h.lab("We eat %.1f, our fields bring %.1f" % [need, gets], 17, Look.tone("bad"), true)], 8))
	h.body.add_child(h.grid(Shelf.ORDER.map(func(res: String) -> Control: return Shelf.make(h, res, _keep.bind(res))), 3))
	var ways := []
	if Beasts.all(g) or g.eggs: ways.append(h.tile(Tile.page("beasts", Vector2(84, 60)), "Spirit beasts", func() -> void: h.beasts.show(), {"count": Beasts.all(g).size()}))
	if Talisman.open(g): ways.append(h.tile(Tile.page("talisman", Vector2(84, 60)), "Talismans", h.talisman.show, {"count": Talisman.total(g)}))
	if ways: h.body.add_child(h.grid(ways, 3))

const ABOUT := {"meals": "Cooked from rice in the kitchen. A warm meal fills more than twice as well", "herbs": "From the herb garden and the hills", "ore": "Turns up in boulders, spirit veins and ruins", "hide": "From beasts we defeat, lairs and vales"}

## One shelf, looked at closely.
func _keep(res: String) -> void:
	var v := h._modal(Data.RES_NAME[res], "%s." % ABOUT[res] if ABOUT.has(res) else "", true)
	var big := Icon.make(res, 64)
	big.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(big)
	var n := h.live(h.lab("", 26, Look.TEXT, true, false), "text", func() -> String: return str(int(g.stock[res]))) as Label
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(n)
	if g.targets.has(res): v.add_child(h._stepper("", "Gather until we have", "", g.targets, res, 10 if res != "spirit" else 5, 200))
	if res in ["rice", "meals"]: larder(v)
	v.add_child(h.btn("Close", func() -> void:
		h.close_modal()
		h.redo(), true))

## What goes into the pot and what comes out of the fields. Also shown beside the rule of the gate.
func larder(into: Container = null) -> void:
	if not into: into = h.body
	var need := Larder.eats(g, Larder.cooked(g))
	var gets := Larder.brings(g)
	into.add_child(h.row([Icon.make("rice", 24), h.col([h.lab("We eat %.1f, our fields bring %.1f" % [need, gets], 18, Look.tone("bad") if gets < need else Look.TEXT, true),
		h.lab("The land feeds %d people; %d live here" % [Larder.feeds(g), g.disciples.size()], 16, Look.MUTED)], 0)], 8))
	into.add_child(h.lab("The stores would last %d days without a harvest." % int(Larder.lasts(g)), 16, Look.MUTED))
	if not Larder.cooked(g): into.add_child(h.lab("Raw rice fills less than half as well as a meal. A kitchen would bring this down to %.1f." % Larder.eats(g, true), 16, Look.GOLD))

func _pills() -> void:
	if not Goals.unlocked(g, "alchemy"):
		h.body.add_child(h.lab("Pills appear here once you can build an alchemy room.", 17, Look.MUTED))
		return
	h.body.add_child(h.btn("Work the furnace by hand", h.furnace.show, true))
	h.furnace.own_pills()
	h.body.add_child(h.section("Orders"))
	h.body.add_child(h.lab("Alchemists refine until each number is met.", 16, Look.MUTED))
	h.body.add_child(h.btn("How things are ranked", func() -> void: Ladder.things(h)))
	for p: String in Data.PILLS:
		var def: Dictionary = Data.PILLS[p]
		h.body.add_child(h.col([h.row([ItemArt.pill(p, def.tier), h.col([h.row([h.lab(def.name, 18, Look.TIER[def.tier], true), h.lab(Data.PILL_TIERS[def.tier][1] if Zh.on else "%s %s" % Data.PILL_TIERS[def.tier], 16, Look.TIER[def.tier], true, false)]),
			h.lab(def.desc, 16, Look.MUTED)], 0)], 10), h._stepper("", "Keep ready", ("have %d, best %s" % [g.pills[p], Furnace.grade_text(Furnace.best(g, p))]) if Furnace.best(g, p) else "have %d" % g.pills[p], g.orders, p, 1, 9), h.cost_row(def.cost)], 0))

func _armoury() -> void:
	if Goals.unlocked(g, "forge"):
		h.body.add_child(h.btn("Forge with your own hands 亲手铸兵", func() -> void: h.anvil.show(), true))
		h.body.add_child(h.section("Empty hands"))
		var bare := Smithy.bare(g)
		if bare: h.body.add_child(h.faces("bare", bare, func(_d: Dictionary) -> bool: return false, func(d: Dictionary) -> void: h.anvil.show(d.id), Callable(), 6))
		else: h.body.add_child(h.lab("Everybody here carries a weapon.", 16, Look.MUTED))
		h.body.add_child(h.flow([h.chip("Arm everybody with simple weapons", g.smithy.arm, func() -> void: g.smithy.arm = not g.smithy.arm)]))
		if g.smithy.arm and bare: h.body.add_child(h.cost_row(Smithy.PLAIN))
		if Fabao.open(g): h.body.add_child(h.btn("Wake a treasure" if g.refine.is_empty() else "The %s in the fire" % g.refine.thing.name, h.refine.show, not g.refine.is_empty() and not g.refine.offer.is_empty()))
		h.body.add_child(h.section("Keep spare"))
		for s: String in Data.CRAFT:
			h.body.add_child(h._stepper("", Data.CRAFT[s].name, "have %d" % g.vault.filter(func(it: Dictionary) -> bool: return Arms.family(it.slot) == s).size(), g.smith, s, 1, 6))
			var cost := h.cost_row(Items.craft_cost(g, s))
			if not g.rooms.any(func(r: Dictionary) -> bool: return r.type == Data.CRAFT[s].room and r.done): cost.add_child(h.lab("Build %s first" % Data.a_room(Data.CRAFT[s].room), 16, Look.tone("bad"), false, false))
			h.body.add_child(cost)
		h.arms.choices()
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
			for t in 5: if odds[t]: line.add_child(h.lab("%s %d%%" % [Data.GEAR_TIERS[t][1 if Zh.on else 2], odds[t]], 16, Look.TIER[t], true, false))
			h.body.add_child(line)
	h.body.add_child(h.btn("How things are ranked", func() -> void: Ladder.things(h)))
	h.body.add_child(h.btn("The hundred arms 百兵谱, %d of %d" % [Arms.known(g), Arms.total()], h.arms.show))
	h.body.add_child(h.btn("Treasures of the world", h.treasure.show))
	h.body.add_child(h.btn("Signs and guardians 四象生肖", h.signs.show))
	if Essence.open(g): h.body.add_child(h.btn("Specialty rooms 五行秘室", h.anchors.show))
	if g.vault or g.disciples.any(func(d: Dictionary) -> bool: return d.gear.values().any(func(it: Dictionary) -> bool: return it.get("loan", false))):
		h.body.add_child(h.section("Dress everyone"))
		h.body.add_child(h.lab("Lends the stores to whoever they do most for. Nobody's own things are touched.", 16, Look.MUTED))
		h.body.add_child(h.flow([h.btn("For battle", _dress.bind("battle"), g.raid_warned), h.btn("For cultivation", _dress.bind("quiet")), h.btn("Collect what is lent", _dress.bind(""))]))
	h.body.add_child(h.section("In the stores"))
	if g.vault.is_empty(): h.body.add_child(h.lab("Nothing yet. The forge makes gear, and disciples bring things home from the world, though not all of it will reach this room.", 16, Look.MUTED))
	var all: Array = g.vault.duplicate()
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Items.rank(a) > Items.rank(b))
	h.body.add_child(h.grid(h.few("vault", all, func(it: Dictionary) -> Control: return h.person.item_tile(it, _item.bind(it)), 24), 4))
	var sale := []
	for d: Dictionary in g.disciples: for it: Dictionary in d.bag: if it.has("price"): sale.append([d, it])
	if sale:
		h.body.add_child(h.section("Offered by disciples"))
		for s: Array in sale: h.body.add_child(h.person.item_card(s[1], "%s asks %d" % [Lives.short(s[0]), s[1].price], func() -> void: h.person.own_dialog(s[0], s[1])))

func _dress(aim: String) -> void:
	var n := Items.outfit(g, aim)
	h.toast("Everything lent is back in the stores." if not aim else ("%d pieces lent." % n if n else "Nothing in the stores would help them."), "good" if n or not aim else "info")
	h.main.save()

func _item(it: Dictionary) -> void:
	var v := h._modal(it.name, "%s. %s.%s" % [Items.cap(Items.tier_text(it)) if Zh.on else Items.full_tier(it), Items.describe(g, it), " Made by %s." % it.maker if it.maker else ""], true)
	if not Fabao.is_one(it): v.add_child(ItemArt.of(g, it, 104))
	h.person.tale_button(v, it)
	h.refine.about(v, it)
	if Essence.is_one(it):
		h.anchors.about(v, it)
		v.add_child(h.section("Or give it to someone"))
	var el := Items.element(it) if it.slot != "manual" else g.arts[it.art].el as String
	if el: v.add_child(h.lab("%s. Those with a strong %s root get more from it, and stand first here." % [Items.element_text(el), Items.element_text(el).to_lower()] if el != "any" else "It takes the element of whoever holds it.", 16, Look.EL.get(el, Look.TEXT)))
	var line: Array = g.disciples.duplicate()
	line.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Items.fit(a, el) > Items.fit(b, el))
	for d: Dictionary in line:
		var now: Dictionary = d.gear.get(it.slot, {})
		v.add_child(h._card(h.row([Portrait.make(d, 40), h.col([h.lab("Give to %s" % Lives.short(d), 17, Look.TEXT, true), h.lab("Wears %s, %s" % [now.name, Items.tier_text(now)] if now else "Has none", 16, Look.MUTED)] + h.person.fit_line(d, el), 0)], 8), func() -> void:
			Items.give(g, d, it)
			h.main.sfx.play("good")
			h.close_modal()))
	h.arms.about(v, it, func() -> void: _item(it))
	h.furnace.set_row(v, it)
	v.add_child(h.btn("Sell it for %d spirit stones" % Items.sale(g, it), func() -> void:
		Items.sell(g, it)
		h.close_modal()))
	v.add_child(h.btn("Keep it", h.close_modal))
