class_name RoamPage
extends RefCounted
## Walking the world 云游: who comes along and who keeps the seal, the bar under the map while we are out there,
## the sack, the roads, and the letters from home.

var h: Hud
var g: Dictionary:
	get: return h.g
var _who: Array = []
var _to := -1
var _packs := 3
var _stones := 5
var _deputy := -1
var _cart := false
var _sig := ""

# --- before the gate ---

## On the World map.
func panel(into: VBoxContainer) -> void:
	if g.goal < 4: return
	if Roam.on(g):
		into.add_child(h.btn("Our own journey 云游", show, true))
		return
	into.add_child(h._card(h.col([h.lab("Walk the world yourself 云游天下", 19, Look.GOLD, true), h.lab("Leave the valley to a deputy and go from place to place on foot. Towns, caves, strangers, and people who would rather not be found.", 16, Look.MUTED)], 2), show))

func show() -> void:
	h.close_modal()
	h._tall = true
	if Roam.on(g):
		h._open_sheet("roam", "On the road", func() -> String: return str([Roam.on(g), g.roam.get("letters", []).size(), g.roam.get("next", 0), Town.taken(g).size()]), _travel)
		return
	_who = _who.filter(func(id: int) -> bool: return not Person.find(g, id).is_empty())
	h._open_sheet("roam", "Walk the world 云游", func() -> String: return str([_who, _to, _packs, _stones, _deputy, _cart, Roam.on(g), Roam.problem(g, _who, _packs, _stones), g.disciples.size()]), _prepare)

func _prepare() -> void:
	if Roam.on(g):
		show.call_deferred()
		return
	h.hint("roam", "Up to four go with you. In a place, time at home stands still and is lived through on the next road. Everything is paid from what you carry, and food is what keeps a journey going.")
	h.body.add_child(h.section("Who walks with you, %d of %d" % [_who.size(), Roam.PARTY]))
	h.body.add_child(h.lab("Strength is not everything: sharp senses find what is hidden, good talkers get better prices, and healers save days.", 16, Look.MUTED))
	var all: Array = g.disciples.duplicate()
	var might := {}
	for d: Dictionary in all: might[d.id] = Person.might(d) - (100000 if Region.can_go(d) else 0)
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return might[a.id] > might[b.id])
	for one: Control in h.few("roam", all, _one): h.body.add_child(one)
	var ways: Array = Lands.roads(g, -1).filter(func(id: int) -> bool: return id >= 0)
	if not ways.has(_to): _to = ways[0]
	h.body.add_child(h.section("The first road"))
	h.body.add_child(h.flow(ways.map(func(id: int) -> Button: return h.chip("%s, %d hours" % [_cap(Roam.name_at(g, id)), Lands.hours(g, -1, id)], id == _to, func() -> void: _to = id))))
	var s := Region.site(g, _to)
	h.body.add_child(h.lab("%s. %s" % [Region.word(s), Region.about(s)] if s.known else "Nobody has been there and come back to talk about it.", 16, Look.MUTED))
	h.body.add_child(h.section("Who keeps the seal"))
	var them := Roam.deputies(g, _who)
	if not them.any(func(d: Dictionary) -> bool: return d.id == _deputy): _deputy = them[0].id if them else -1
	h.body.add_child(h.lab("They answer ordinary questions as they think best, and write to you about it.", 16, Look.MUTED))
	h.body.add_child(h.flow(them.slice(0, 5).map(func(d: Dictionary) -> Button: return h.chip(Lives.short(d), d.id == _deputy, func() -> void: _deputy = d.id))))
	h.body.add_child(h.section("What we carry"))
	h.body.add_child(_step("rice", Roam.food(_packs), "%d rice" % Roam.pack_cost(maxi(1, _who.size()), _packs), func(by: int) -> void: _packs = clampi(_packs + by, 0, Roam.MOST)))
	h.body.add_child(_step("spirit", "%d spirit stones" % _stones, "of %d" % int(g.stock.spirit), func(by: int) -> void: _stones = clampi(_stones + by * 5, 0, int(g.stock.spirit))))
	if s.known and Lands.biome(s) == "town":
		var goods := Market.cargo(g, s, maxi(1, _who.size()))
		if goods: h.body.add_child(h.chip("Take a cart: %s" % Sim.cost_text(goods), _cart, func() -> void: _cart = not _cart))
	if g.raid_warned: h.body.add_child(h.lab("Attackers are a day away from our own valley.", 17, Look.tone("bad"), true))
	var no := Roam.problem(g, _who, _packs, _stones)
	var b := h.btn("Walk out of the gate" if not no else no, func() -> void:
		if not Roam.set_out(g, _who, _to, _packs, _stones, _deputy, _cart and Lands.biome(Region.site(g, _to)) == "town"): return
		_who = []
		h.main.sfx.play("gong", 1.1, -6)
		h.main.save()
		h.close_sheet(), true)
	b.disabled = no != ""
	h.body.add_child(b)

static func _cap(s: String) -> String: return s[0].to_upper() + s.substr(1)

func _step(icon: String, text: String, note: String, by: Callable) -> Control:
	var less := h.btn("−", func() -> void: by.call(-1))
	var more := h.btn("+", func() -> void: by.call(1))
	for b: Button in [less, more]: b.custom_minimum_size.x = 48
	return h.row([Icon.make(icon, 24), h.lab(text, 17, Look.TEXT, true), h.lab(note, 16, Look.MUTED, false, false), less, more], 6)

func _one(d: Dictionary) -> Control:
	var no := Region.can_go(d)
	var on: bool = _who.has(d.id)
	var best: String = ["sense", "wit", "will", "bone", "grace"].reduce(func(a: String, b: String) -> String: return a if Stats.of(d, a) >= Stats.of(d, b) else b)
	var c := h.chip("Comes along" if on else "Stays", on, func() -> void:
		if on: _who.erase(d.id)
		elif _who.size() < Roam.PARTY: _who.append(d.id))
	c.custom_minimum_size.x = 96
	c.size_flags_horizontal = Control.SIZE_SHRINK_END
	c.disabled = no != ""
	return h.row([Portrait.make(d, 44), h.col([h.lab(Lives.short(d), 17, Look.TEXT, true), h.lab(no if no else "Strength %d, %s %d" % [Person.might(d), Stats.SIX[best].name.to_lower(), Stats.of(d, best)], 15, Look.MUTED)], 0), c], 8)

# --- on the road ---

func _travel() -> void:
	if not Roam.on(g):
		h.close_sheet.call_deferred()
		return
	var r: Dictionary = g.roam
	h.body.add_child(h.row(Roam.party(g).map(func(d: Dictionary) -> Control: return Portrait.make(d, 52)), 6))
	if not Roam.here(g):
		h.body.add_child(h.live(h.lab("", 19, Look.GOLD, true), "text", func() -> String: return _where()))
		h.body.add_child(h.bar(func() -> float: return clampf((g.time - Roam.trip(g).start) / maxf(1, Roam.trip(g).at - Roam.trip(g).start), 0, 1) if Roam.on(g) and Roam.trip(g) else 1.0, Look.GOLD, 10))
		var turn := h.btn("Turn round and go home", func() -> void:
			if Roam.turn_back(g): h.main.save())
		turn.disabled = r.next < 0
		h.body.add_child(h.row([h.btn("Wait for news", func() -> void:
			h.close_sheet()
			h.main.wait(), true), turn]))
	sack_into(h.body)
	h.body.add_child(h.section("Letters from home"))
	var d := Person.any(g, r.deputy)
	h.body.add_child(h.lab("%s keeps the seal." % d.name if d else "Nobody knows who has the seal.", 16, Look.MUTED))
	if r.letters.is_empty(): h.body.add_child(h.lab("No letter yet. That is usually good.", 16, Look.MUTED))
	for l: Dictionary in r.letters.slice(0, 12):
		h.body.add_child(h.lab("Day %d. %s: %s" % [int(l.t / Data.DAY) + 1, l.title, l.did], 16))

func _where() -> String:
	if not Roam.on(g) or not Roam.trip(g): return ""
	if g.roam.next < 0: return "On the road home, %d hours" % Roam.hours_left(g)
	return "On the road to %s, %d hours" % [Roam.name_at(g, g.roam.next), Roam.hours_left(g)]

func sack_into(into: VBoxContainer) -> void:
	var t := Roam.trip(g)
	into.add_child(h.section("The sack"))
	into.add_child(h.lab("%s. Room for %d more lots of goods." % [Roam.food(g.roam.packs), maxi(0, int(Roam.party(g).size() * Town.LOAD - Town.load_of(g)))], 16, Look.MUTED))
	var any := false
	var goods := h.row([], 5)
	for res: String in t.loot:
		if t.loot[res] < 1: continue
		any = true
		goods.add_child(Icon.make(res, 22))
		goods.add_child(h.lab(str(int(t.loot[res])), 17, Look.TEXT, true, false))
	if any: into.add_child(goods)
	var rest := []
	for f: Array in t.finds: rest.append("%s, %s" % [f[1].name, Items.full_tier(f[1]).to_lower()])
	for p: String in t.get("pills", {}): if t.pills[p]: rest.append("%d %s" % [t.pills[p], Data.PILLS[p].name.to_lower()])
	for p: String in Furnace.SIMPLES:
		var n: int = t.get("simples", []).count(p)
		if n: rest.append("%s, %d" % [Furnace.SIMPLES[p].name, n])
	for c: String in t.get("cores", []): rest.append(Furnace.core_name(c))
	if t.get("star", 0): rest.append("Star iron, %d" % t.star)
	if t.get("pages", 0): rest.append("Torn pages of a lost law, %d" % t.pages)
	if t.get("egg", ""): rest.append("A warm egg")
	if t.get("hands", 0): rest.append("%d hands for the outer court walk behind us" % t.hands)
	for x: String in rest: into.add_child(h.lab(x, 17))
	if not any and rest.is_empty(): into.add_child(h.lab("Nothing but crumbs.", 16, Look.MUTED))
	var jobs := Town.taken(g)
	if jobs:
		into.add_child(h.section("What we have promised"))
		for j: Dictionary in jobs: into.add_child(h.lab("%s, %d spirit stones, %d days left" % [Town.job_title(g, j), j.pay, maxi(1, ceili((j.until - g.time) / float(Data.DAY)))], 17))

# --- in a place ---

func open() -> bool:
	return Roam.walking(g) and h.main.playing and not h.sheet.visible and not h.place.visible

func refresh() -> void:
	h.battle._sig = ""
	var t := Roam.trip(g)
	var sig := str([g.roam.site, g.roam.packs, int(Brain.hour(g)), Roam.purse(g), Roam.camp_problem(g), roundi(Roam.fit(g) * 20), g.disciples.size(), t.finds.size()])
	if not h.orders.visible:
		h.orders.show()
		h._goal_open = false
		h._build_top()
		_sig = ""
	if sig == _sig: return
	_sig = sig
	for c in h.orders.get_children():
		h.orders.remove_child(c)
		c.queue_free()
	h.orders.add_child(h.col(_bar(), 6))
	h._layout.call_deferred()

func _bar() -> Array:
	var fit := Roam.fit(g)
	var how := "all well" if fit > 0.93 else ("scratched" if fit > 0.7 else ("tired and hurt" if fit > 0.45 else "in a bad way"))
	var head := h.row([h.lab(Roam.name_at(g, g.roam.site), 19, Look.GOLD, true), h.lab(_cap(how), 16, Look.tone("good") if fit > 0.7 else Look.tone("bad"), true, false)])
	var line := h.row([h.lab(Roam.food(g.roam.packs), 16, Look.MUTED if g.roam.packs else Look.tone("bad")), Icon.make("spirit", 20), h.lab(str(Roam.purse(g)), 17, Look.TEXT, true, false)], 5)
	var no := Roam.camp_problem(g)
	var camp := _small("Camp", func() -> void:
		h._confirm("Make camp?", "Six hours. Food for one camp, and everyone mends. The chance of a visit in the night is %d%%." % Roam.night_risk(g) if g.roam.packs > 0 else "Six hours without anything to eat. The chance of a visit in the night is %d%%." % Roam.night_risk(g), "Light a fire", func() -> void:
			Roam.camp(g)
			h.main.save(), "Not yet"))
	camp.disabled = no != ""
	if no: camp.tooltip_text = no
	var sense := _small("Look around", func() -> void:
		var text := Roam.sense(g)
		if text: h.toast(text, "info"))
	return [head, line, h.row([camp, sense, _small("Sack", sack), _small("Roads", roads)], 6)]

func _small(text: String, cb: Callable) -> Button:
	var b := h.btn(text, cb)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 17)
	return b

func sack() -> void:
	var v := h._modal("On the road", "", true)
	for d: Dictionary in g.disciples:
		v.add_child(h.row([Portrait.make(d, 44), h.col([h.lab(d.name, 17, Look.TEXT, true), h.bar(func() -> float: return d.hp / Person.max_hp(d), Look.CINNABAR, 7)], 2)], 8))
	sack_into(v)
	if g.roam.letters: v.add_child(h.btn("Letters from home", show))
	v.add_child(h.btn("Close", h.close_modal))

func roads() -> void:
	var v := h._modal("Where the roads lead", "What you have not looked at stays here. The hours spent in this place are lived through at home on the next road.", true)
	for x: Dictionary in Roam.things(g):
		if x.k == "way": v.add_child(_road(x.to))
	if not Roam.things(g).any(func(x: Dictionary) -> bool: return x.k == "way" and x.to == -1): v.add_child(_road(-1))
	v.add_child(h.btn("Stay a little", h.close_modal))

func _road(to: int) -> Control:
	var hours := Lands.hours(g, g.roam.site, to)
	var note := "%d hours" % hours
	if to >= 0:
		var s := Region.site(g, to)
		note += ". " + (Region.word(s) if s.known else "Nobody has been there")
		if Lands.biome(s) != "town": note += ". " + Roam.odds_text(g, Roam.risk(g, to))
	if hours >= 10 and g.roam.packs < 1: note += ". There is nothing left to eat on the way"
	return h._card(h.col([h.lab(_cap(Roam.name_at(g, to)), 19, Look.GOLD if to < 0 else Look.TEXT, true), h.lab(note, 16, Look.MUTED)], 0), func() -> void:
		h.close_modal()
		Roam.leave_for(g, to))
