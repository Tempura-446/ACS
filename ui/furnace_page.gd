class_name FurnacePage
extends RefCounted
## Working the pill furnace and the forge by hand: what goes in, who tends it, and the fire itself.

var h: Hud
var g: Dictionary:
	get: return h.g
var _gear := false
var _p := {"kind": "pill", "what": "qi", "mix": [], "who": -1, "shape": "sword", "core": "", "star": 0}
var _view: FireView

func show(gear := false) -> void:
	h.close_modal()
	if gear != _gear or _p.who < 0:
		_gear = gear
		_p.merge({"kind": "gear", "what": "weapon", "shape": "sword", "mix": []} if gear else {"kind": "pill", "what": "qi", "mix": []}, true)
	h._tall = true
	h._open_sheet("furnace", "The forge" if gear else "The pill furnace", func() -> String: return str([_p, g.simples, g.cores, g.star, g.flame, g.flames.size(), g.elixirs.size(), g.book.size(), Furnace.problem(g, _p), g.peddler]), _body)

func _chip(text: String, on: bool, cb: Callable) -> Button:
	return h.chip(text, on, cb)

func _body() -> void:
	_p.mix = _p.mix.filter(func(k: String) -> bool: return g.simples.get(k, 0) >= _p.mix.count(k))
	if g.cores.get(_p.core, 0) < 1: _p.core = ""
	_p.star = mini(_p.star, mini(3, g.star))
	var hands := Furnace.masters(g, _gear)
	if not hands.any(func(d: Dictionary) -> bool: return d.id == _p.who): _p.who = hands[0].id if hands else -1
	if _gear: _forge()
	else: _pot()
	h.body.add_child(h.section("Who tends the fire"))
	var skill := "craft" if _gear else "alchemy"
	h.body.add_child(h.flow(hands.slice(0, 5).map(func(d: Dictionary) -> Button: return _chip("%s %d" % [Lives.short(d), int(d.skills[skill])], _p.who == d.id, func() -> void: _p.who = d.id))))
	h.body.add_child(h.cost_row(Furnace.cost(_p)))
	if _p.kind == "try":
		var idea := Furnace.hunch(g, Person.find(g, _p.who), Furnace.pair_of(_p.mix)) if _p.mix.size() >= 2 and _p.who >= 0 else ""
		if idea: h.body.add_child(h.lab("%s sniffs at it. %s." % [Lives.short(Person.find(g, _p.who)), idea], 17, Look.GOLD))
	if Karma.on(g): h.body.add_child(h.flow([_chip("They tend it", not g.karma.tend, func() -> void: g.karma.tend = false), _chip("Tend it ourselves", g.karma.tend, func() -> void: g.karma.tend = true)]))
	var no := Furnace.problem(g, _p)
	var b := h.btn(no if no else "Light the fire", func() -> void:
		if not Furnace.light(g, _p): return
		_p.mix = []
		_p.core = ""
		_p.star = 0
		h.close_sheet()
		h.main.sfx.play("good", 0.8)
		h.main.save(), true)
	b.disabled = no != ""
	h.body.add_child(b)
	if _gear: _scrap()
	else:
		_herbs()
		peddler()
		own_pills()
	_fires()
	if not _gear: _book()

func _fires() -> void:
	h.body.add_child(h.section("Which fire"))
	for k: String in g.flames:
		var f: Dictionary = Furnace.FLAMES[k]
		h.body.add_child(h._card(h.row([FireView.thing("flame_" + k), h.col([h.lab(_both(f), 17, Look.GOLD if g.flame == k else Look.TEXT, true), h.lab(f.does, 16, Look.MUTED)], 0)] + ([h.lab("Lit", 16, Look.GOLD, true, false)] if g.flame == k else []), 8), func() -> void: g.flame = k))
	if g.flames.size() == 1: h.body.add_child(h.lab("There are said to be five fires older than people. One burns at the heart of each secret realm.", 16, Look.MUTED))

## The English name with the Chinese one beside it, or only the Chinese one.
static func _both(it: Dictionary) -> String:
	return it.name if Zh.on else "%s %s" % [it.name, it.han]

func _pot() -> void:
	h.hint("furnace", "Alchemists fill the orders in Stores by themselves. Working the fire by hand makes more pills and better ones, twice a day, and it is the only way to find new recipes.")
	h.body.add_child(h.flow([_chip("A pill we know", _p.kind == "pill", func() -> void: _p.kind = "pill"), _chip("Something of our own", _p.kind == "try", func() -> void: _p.kind = "try")]))
	if _p.kind == "pill":
		h.body.add_child(h.flow(Data.PILLS.keys().map(func(k: String) -> Button: return _chip(Data.PILLS[k].name, _p.what == k, func() -> void: _p.what = k))))
		h.body.add_child(h.row([ItemArt.pill(_p.what, Data.PILLS[_p.what].tier, 56), h.lab(Data.PILLS[_p.what].desc, 16, Look.MUTED)], 10))
	else: h.body.add_child(h.lab("The elements of the first two herbs decide what comes out. A third only lends its strength. Two of one element wash the marrow; the rest is for us to find.", 16, Look.MUTED))
	h.body.add_child(h.section("In the pot, %d of 3" % _p.mix.size()))
	if _p.mix: h.body.add_child(h.flow(_p.mix.map(func(k: String) -> Button: return _chip("%s  ×" % Furnace.SIMPLES[k].name, true, func() -> void: _p.mix.erase(k)))))
	else: h.body.add_child(h.lab("Only common herbs so far. Rare ones make the work ripen faster.", 16, Look.MUTED))

func _herbs() -> void:
	var have: Array = Furnace.SIMPLES.keys().filter(func(k: String) -> bool: return g.simples.get(k, 0) > 0)
	h.body.add_child(h.section("Rare herbs"))
	if have.is_empty(): h.body.add_child(h.lab("None yet. They turn up while foraging and in herb gardens, in vales and secret realms, and now and then at the gate.", 16, Look.MUTED))
	for k: String in have:
		var it: Dictionary = Furnace.SIMPLES[k]
		var left: int = g.simples[k] - _p.mix.count(k)
		h.body.add_child(h._card(h.row([FireView.thing(k), h.col([h.row([h.lab(_both(it), 17, Look.TEXT, true)] + h.person.el_tag(it.el)), h.lab(_nature(it), 16, Look.MUTED)], 0), h.lab(str(left), 19, Look.TEXT if left else Look.MUTED, true, false)], 8), func() -> void:
			if left > 0 and _p.mix.size() < 3: _p.mix.append(k)))

func _nature(it: Dictionary) -> String:
	return "%s. %s" % ["Great strength" if it.power == 3 else "Mild", {-2: "Wants a cold fire", -1: "Wants a cool fire", 0: "Easy about the fire", 1: "Wants a warm fire", 2: "Wants a fierce fire"}[it.heat]]

func peddler() -> void:
	if g.peddler.is_empty(): return
	var p: Dictionary = g.peddler
	h.body.add_child(h.section("A herb seller at the gate"))
	h.body.add_child(h.row([FireView.thing(p.what), h.lab("%s, %d left" % [Furnace.SIMPLES[p.what].name, p.n], 17, Look.TEXT, true)]))
	var b := h.btn("Buy one for %d spirit stones" % p.price, func() -> void: if Furnace.buy(g): h.main.sfx.play("good"))
	b.disabled = g.stock.spirit < p.price
	h.body.add_child(b)

func _forge() -> void:
	h.hint("forge", "Smiths fill the orders in Stores by themselves. By hand you choose the shape, set a beast's core in it, and melt old gear down for star iron.")
	h.body.add_child(h.flow([_chip("Weapon", _p.what == "weapon", func() -> void: _p.merge({"what": "weapon", "shape": "sword"}, true)), _chip("Body", _p.what == "armor", func() -> void: _p.merge({"what": "armor", "shape": "robe"}, true))] + ["head", "hands", "belt", "feet"].map(func(s: String) -> Button: return _chip(Data.SLOTS[s], _p.what == s, func() -> void: _p.merge({"what": s, "shape": Data.GEAR[s].keys()[0]}, true)))))
	if Arms.MANNER.has(_p.shape): h.body.add_child(h.lab(Arms.MANNER[_p.shape].text + ".", 16, Look.GOLD))
	var what: String = _p.what  ## a chip of the page before may still be pressed
	h.body.add_child(h.flow(Data.GEAR[_p.what].keys().map(func(k: String) -> Button: return _chip(Furnace.shape_name(_p.what, k), _p.shape == k, func() -> void: if _p.what == what: _p.shape = k))))
	h.body.add_child(h.lab(Items.stat_text(Items.stats({"slot": _p.what, "kind": _p.shape, "tier": 1, "grade": 1, "el": "", "name": ""})) + " as a magic artifact of middle grade.", 16, Look.MUTED))
	h.body.add_child(h.section("Beast core"))
	var have: Array = Data.ELS.filter(func(e: String) -> bool: return g.cores.get(e, 0) > 0)
	if have.is_empty(): h.body.add_child(h.lab("None yet. Beasts that attack us, lairs and the guardians of secret realms leave them behind.", 16, Look.MUTED))
	for e: String in have:
		h.body.add_child(h._card(h.row([FireView.thing("core_" + e), h.col([h.lab(Furnace.core_name(e), 17, Look.EL[e], true), h.lab(_core_text(e), 16, Look.MUTED)], 0), h.lab("Set in it" if _p.core == e else str(g.cores[e]), 17, Look.GOLD, true, false)], 8), func() -> void: _p.core = "" if _p.core == e else e))
	h.arms.stuff_chips(_p, "stuff", _p.what)
	h.body.add_child(h.section("Star iron"))
	h.body.add_child(h.row([FireView.thing("star"), h.lab("Each piece lifts the work half a tier", 16, Look.MUTED), h.lab("have %d" % g.star, 16, Look.GOLD, true, false)]))
	h.body.add_child(h.flow(range(mini(3, g.star) + 1).map(func(i: int) -> Button: return _chip("None" if i == 0 else str(i), _p.star == i, func() -> void: _p.star = i))))
	var d := Person.find(g, _p.who)
	if d: h.body.add_child(h.lab("With an honest fire this should become a %s." % Data.GEAR_TIERS[clampi(floori(Furnace.reach(g, d, _p.star) + 0.45), 1 if _p.core else 0, 4)][0].to_lower(), 17, Look.GOLD))

func _scrap() -> void:
	var old: Array = g.vault.filter(func(it: Dictionary) -> bool: return Furnace.can_melt(it))
	h.body.add_child(h.section("Melt down"))
	if old.is_empty(): h.body.add_child(h.lab("Nothing in the stores to melt.", 16, Look.MUTED))
	old.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Items.rank(a) < Items.rank(b))
	for it: Dictionary in old.slice(0, 8): h.body.add_child(h.person.item_card(it, "Melt", func() -> void: melt(it)))

func _core_text(e: String) -> String:
	return Items.stat_text(Furnace.core_stats({"core": e, "tier": 1, "grade": 1})) + ", and more in better gear"

func melt(it: Dictionary) -> void:
	var got := Furnace.melts_to(it)
	var star: int = got.star
	got.erase("star")
	var what := Sim.cost_text(got) + (" and %d star iron" % star if star else "") + (", and the core comes out whole" if it.get("core", "") else "")
	h._confirm("Melt %s?" % it.name, "It becomes %s." % what, "Melt it", func() -> void:
		Furnace.melt(g, it)
		h.main.sfx.play("anvil"))

## For the page of a piece in the stores.
func set_row(v: VBoxContainer, it: Dictionary) -> void:
	if it.get("core", ""): v.add_child(h.row([FireView.thing("core_" + it.core), h.lab(Items.cap(Furnace.a_core(it.core)) + " is set in it.", 16, Look.EL[it.core])]))
	if Furnace.can_set(it):
		for e: String in Data.ELS.filter(func(x: String) -> bool: return g.cores.get(x, 0) > 0):
			v.add_child(h.btn("Set %s in it" % Furnace.a_core(e), func() -> void:
				Furnace.set_core(g, it, e)
				h.main.sfx.play("anvil")
				h.stores._item(it)))
	if Furnace.can_melt(it): v.add_child(h.btn("Melt it down", func() -> void: melt(it)))

# --- pills of our own ---

func own_pills() -> void:
	if g.elixirs.is_empty(): return
	h.body.add_child(h.section("Pills of our own"))
	for e: Dictionary in g.elixirs:
		h.body.add_child(h._card(h.row([ItemArt.pill(e.kind, e.grade), h.col([h.row([h.lab(e.name, 18, Look.TIER[e.grade], true), h.lab(Furnace.stamp(e.grade), 17, Look.TIER[e.grade], true, false)]),
			h.row([h.lab(Furnace.does(e.kind, e.el, e.grade), 16, Look.MUTED), h.lab("Give", 16, Look.GOLD, true, false)])], 0)], 10), func() -> void: _give(e)))

func _give(e: Dictionary) -> void:
	var v := h._modal(e.name, "%s. %s." % [Furnace.does(e.kind, e.el, e.grade), Items.cap(Furnace.grade_text(e.grade))], true)
	var bad: int = 0 if e.get("pure", false) or e.kind == "clear" else Furnace.POISON[e.grade]
	if bad: v.add_child(h.lab("Pill poison +%d. It slows Qi and fades by itself over some days." % bad, 16, Look.MUTED))
	var line: Array = g.disciples.duplicate()
	if e.kind == "root": line.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.roots[e.el] > b.roots[e.el])
	else: line.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Furnace.resist(a, e.kind) < Furnace.resist(b, e.kind))
	for d: Dictionary in line:
		var notes := []
		if e.kind == "root": notes.append("%s root %d" % [Data.EL_NAME[e.el], d.roots[e.el]])
		if e.kind in ["bone", "wit", "sense", "grace"]: notes.append("%s %d" % [Stats.SIX[e.kind].name, Stats.of(d, e.kind)])
		if e.kind == "age": notes.append("Age %d" % Lives.age(g, d))
		if d.get("toxin", 0.0) >= 1: notes.append("Pill poison %d" % d.toxin)
		var had := Furnace.resist(d, e.kind)
		if had: notes.append("had %d already, works %d%% as well" % [had, 100 / (had + 1)])
		v.add_child(h._card(h.row([Portrait.make(d, 40), h.col([h.lab("Give to %s" % Lives.short(d), 17, Look.TEXT, true), h.lab(", ".join(notes) if notes else "Never had one", 16, Look.MUTED)], 0)], 8), func() -> void:
			var said := Furnace.give(g, d, e)
			h.main.sfx.play("good")
			h._modal(e.name, said, true).add_child(h.btn("Continue", h.close_modal, true))))
	v.add_child(h.btn("Keep it", h.close_modal))

func _book() -> void:
	h.body.add_child(h.section("The recipe book, %d of 15" % g.book.size()))
	if g.book.is_empty(): h.body.add_child(h.lab("Empty pages. Every pair of elements makes something, and in every valley something else.", 16, Look.MUTED))
	for key: String in g.book:
		var r: Dictionary = g.book[key]
		var two := key.split("+")
		var head := h.row([h.lab(r.name, 17, Look.TEXT if r.kind != "slag" else Look.MUTED, true)] + h.person.el_tag(two[0]) + h.person.el_tag(two[1]))
		h.body.add_child(h._card(h.row([ItemArt.pill(r.kind, 0), h.col([head, h.lab(Furnace.does(r.kind, two[0], 1), 16, Look.MUTED)], 0)], 10), func() -> void: if r.kind != "slag": _rename(key)))

func _rename(key: String) -> void:
	var v := h._modal("What shall we call it?", Furnace.does(g.book[key].kind, key.get_slice("+", 0), 1) + ".", true)
	_name_row(v, key, h.close_modal)

func _name_row(v: VBoxContainer, key: String, after: Callable) -> void:
	var e := LineEdit.new()
	e.text = Zh.of(g.book[key].name)
	e.max_length = 24
	e.custom_minimum_size.y = 48
	e.select_all_on_focus = true
	v.add_child(e)
	v.add_child(h.btn("Write it in the book", func() -> void:
		if e.text != Zh.of(g.book[key].name): Furnace.name_recipe(g, key, e.text)
		after.call(), true))

# --- the fire ---

func fire() -> void:
	var w: Dictionary = g.work
	var was := [_view.heat_at(), _view.band_at()] if is_instance_valid(_view) and h.modal and h.modal.has_meta("work") else [w.heat, w.path[mini(w.breath + 1, Furnace.BREATHS)]]
	h.close_modal()
	h.modal = Control.new()
	var m := h.modal
	m.theme = h.root.theme
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.set_meta("work", true)
	var back := PanelContainer.new()
	back.add_theme_stylebox_override("panel", Look.board(Look.LACQUER, 12))
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_child(back)
	_view = FireView.new()
	_view.g = g
	_view.from(was[0], was[1])
	var size := h.root.size
	_view.fit(minf(1.6 if h.wide else 1.1, minf((size.x * (0.5 if h.wide else 1.0) - 28) / FireView.SIZE.x, (size.y * 0.8 if h.wide else size.y * 0.32) / FireView.SIZE.y)))
	_view.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var into := h.col([], 8)
	var d := Person.any(g, w.who)
	var head := h.row([h.title(Furnace.title(g), 22), h.lab("Breath %d of %d" % [mini(w.breath + 1, Furnace.BREATHS), Furnace.BREATHS] if w.stage == "fire" else "", 17, Look.MUTED, true, false)])
	into.add_child(h.row([Portrait.make(d, 48), h.lab(w.said, 17)], 10))
	if w.stage == "fire":
		into.add_child(h.lab(Furnace.sign(g) + ".", 18, Look.GOLD, true))
		into.add_child(h.row([h.lab("Ripeness", 16, Look.MUTED, false, false), h.bar(func() -> float: return clampf(Furnace.quality(g) / 100.0, 0, 1) if g.work else 0.0, Look.GOLD, 12), h.lab(Furnace._so_far(g).trim_prefix("As it is now: "), 16, Look.TEXT, true, false)]))
		into.add_child(h.row([h.lab("Strain on the lid", 16, Look.MUTED, false, false), h.bar(func() -> float: return g.work.get("crack", 0.0) / 100.0, Look.CINNABAR, 12)]))
		if g.struck == 0 and w.breath == 0: into.add_child(h.lab("Bring the needle into the green band. The arrow shows where the fire goes by itself.", 16, Look.MUTED))
		var grid := GridContainer.new()
		grid.columns = 3
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		for k: String in ["bank", "hold", "feed", "cool", "fan"]:
			var b := h.btn("%s\n%+.1f" % [Zh.of(Furnace.MOVES[k][0]), Furnace.MOVES[k][1]] if k != "hold" else Furnace.MOVES[k][0], func() -> void: _do(k))
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.custom_minimum_size = Vector2(0, 62)
			grid.add_child(b)
		var lift := h.btn("Open the lid", func() -> void: _do("open"), true)
		lift.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lift.disabled = not Furnace.can_open(g)
		grid.add_child(lift)
		into.add_child(grid)
		into.add_child(h.btn("Leave it to %s" % Lives.short(d), func() -> void: _do("auto")))
	else:
		var fresh: bool = w.won.get("new", false) and w.won.has("key")
		for o: Array in Furnace.options(g):
			if fresh and w.stage == "done": _name_row(into, w.won.key, func() -> void: _do("take"))
			else: into.add_child(h._card(h.col([h.lab(o[1], 18, Look.TEXT, true), h.lab(o[2], 16, Look.MUTED)], 0), func() -> void: _do(o[0])))
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.scroll_deadzone = 12
	scroll.add_child(into)
	h._pass_drag(into)
	if h.wide: back.add_child(h.row([_view, h.col([head, scroll], 6)], 12))
	else: back.add_child(h.col([head, _view, scroll], 6))
	h.add_child(m)

func _do(k: String) -> void:
	var gear: bool = g.work.kind == "gear"
	Furnace.act(g, k)
	h.main.save()
	if g.event.is_empty():
		h.close_modal()
		show(gear)
		return
	if g.work.stage == "done": h.main.sfx.play("good" if g.work.won else "bad")
	elif g.work.stage == "storm": h.main.sfx.play("thunder")
	else: h.main.sfx.play("anvil" if gear else "bubble")
	fire()
	if k == "strike":
		h.main.sfx.play("thunder", 1.3)
		_view.strike()
