class_name TradePage
extends RefCounted
## Roads of silver 商路: what things cost in every town, as far as we have heard, our caravans, and our houses in other towns.

const TABS := ["Prices", "Caravans", "Our houses"]

var h: Hud
var g: Dictionary:
	get: return h.g
var _tab := "Prices"
var _good := "rice"
var _who := []
var _stops := []
var _purse := 20
var _own := true
var _again := true
var _all := false

func show(tab := "") -> void:
	h.close_modal()
	h._tall = true
	if tab: _tab = tab
	h._open_sheet("trade", "Roads of silver 商路", _sig, _body)

func _sig() -> String:
	return str([_tab, _good, _who, _stops, _purse, _own, _again, _all, Trade.open(g), int(g.time / Data.DAY), g.trade.lines.map(func(l: Dictionary) -> Array: return [l.id, l.trip, l.runs]), g.trade.log.size(), Trade.branches(g).size(), g.region.trips.size(), g.disciples.size() if _tab == "Caravans" else 0])

func _body() -> void:
	if not Trade.open(g):
		h.body.add_child(h.lab("The roads beyond the valley are not open to us yet.", 17, Look.MUTED))
		return
	h.body.add_child(h.tabs(TABS, _tab, func(k: String) -> void:
		_tab = k
		h._rebuild(_sig())))
	match _tab:
		"Prices": _prices()
		"Caravans": _lines()
		"Our houses": _branches()

func _again_show() -> void:
	h.close_modal()
	h._rebuild(_sig())

func _name(s: Dictionary) -> String: return s.name

static func age_text(n: int) -> String: return "Today" if n == 0 else ("A day old" if n == 1 else "%d days old" % n)

static func good_name(k: String) -> String: return Data.RES_NAME[k]

# --- what things cost ---

func _prices() -> void:
	h.hint("trade", "What a town makes is cheap there, and what it lacks is dear. Every cart that comes or goes moves the price.")
	var runs := Trade.best_runs(g)
	if runs:
		h.body.add_child(h.section("Worth the way"))
		for x: Array in runs:
			h.body.add_child(h._card(h.row([Icon.make(x[0], 26), h.col([h.lab("%s from %s to %s" % [good_name(x[0]), _name(x[1]), _name(x[2])], 17, Look.TEXT, true), h.lab("%.1f more for every %d, if the word still holds" % [x[3], Market.GOODS[x[0]].lot], 16, Look.MALACHITE)], 0)], 10), func() -> void:
				_stops = [x[1].id, x[2].id]
				show("Caravans")))
	var short := []
	for s: Dictionary in Trade.known(g):
		var w := Trade.wants(g, s)
		if w and Trade.age(g, s) <= 3: short.append([s, w[0]])
	if short:
		h.body.add_child(h.section("In want"))
		for x: Array in short.slice(0, 4): h.body.add_child(h._card(h.row([Icon.make(x[1], 26), h.col([h.lab("%s has run out of %s" % [_name(x[0]), good_name(x[1]).to_lower()], 17, Look.CINNABAR, true), h.lab("Whoever brings some is not forgotten there", 16, Look.MUTED)], 0)], 10), func() -> void: town(x[0])))
	h.body.add_child(h.section("What things cost"))
	h.body.add_child(h.grid(Market.GOODS.keys().map(func(k: String) -> Control: return h.tile(Icon.make(k, 38), good_name(k), func() -> void:
		_good = k
		h._rebuild(_sig()), {"call": _good == k})), 6))
	h.body.add_child(h.lab("For every %d. In the whole land: %.1f." % [Market.GOODS[_good].lot, Market.price(g, _good)], 16, Look.MUTED))
	var all := Trade.known(g)
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Trade.guess(g, a, _good) < Trade.guess(g, b, _good))
	if all.is_empty(): h.body.add_child(h.lab("Nobody has brought word from anywhere yet.", 16, Look.MUTED))
	var few := not _all and all.size() > 8
	for s: Dictionary in (all.slice(0, 4) + all.slice(-4) if few else all): h.body.add_child(h._card(_price_row(s), func() -> void: town(s)))
	if all.size() > 8: h.body.add_child(h.btn("All %d towns" % all.size() if few else "Only the cheapest and the dearest", func() -> void:
		_all = few
		h._rebuild(_sig())))
	if g.trade.log:
		h.body.add_child(h.section("Heard on the road"))
		for x: Array in g.trade.log.slice(0, 6): h.body.add_child(h.row([h.lab("Day %d" % (int(x[0] / Data.DAY) + 1), 16, Look.GOLD, true, false), h.lab(x[1], 16)], 10))

func _price_row(s: Dictionary) -> Control:
	var v := Trade.guess(g, s, _good)
	var usual := Market.price(g, _good)
	return h.row([h.col([h.lab(_name(s), 17, Look.TEXT, true), h.lab("%s. %s" % [Nine.LANDS[Nine.of(s)].name, age_text(Trade.age(g, s))], 16, Look.MUTED)], 0), h.lab("%.1f" % v, 20, Look.MALACHITE if v < usual * 0.85 else (Look.CINNABAR if v > usual * 1.2 else Look.TEXT), true, false)], 10)

## One town: everything it buys and sells, and what it thinks of us.
func town(s: Dictionary) -> void:
	var v := h._modal(_name(s), "", true)
	v.add_child(h.lab("%s. %d hours from home. %s." % [Nine.LANDS[Nine.of(s)].name, Region.hours(s), Trade.name_text(Trade.name_in(g, s))], 16, Look.MUTED))
	var x := Trade.seen(g, s)
	if x:
		v.add_child(h.section("What things cost"))
		v.add_child(h.lab("The word is from today." if Trade.age(g, s) == 0 else "The word is %d days old." % Trade.age(g, s), 16, Look.MUTED))
		for k: String in Market.GOODS:
			var p := Trade.guess(g, s, k)
			var f: float = x.f[k]
			v.add_child(h.row([Icon.make(k, 24), h.lab("%s, %d for %.1f" % [good_name(k), Market.GOODS[k].lot, p], 17), h.lab("Dear" if f > 1.2 else ("Cheap" if f < 0.8 else "Usual price"), 16, Look.CINNABAR if f > 1.2 else (Look.MALACHITE if f < 0.8 else Look.MUTED), true, false)], 8))
	else: v.add_child(h.lab("Nobody has brought word from there.", 16, Look.MUTED))
	v.add_child(h.lab("Of every price %d%% stays with the town." % roundi(Trade.due(g, s) * 100) if roundi(Trade.due(g, s) * 100) else "The town takes no part of our prices.", 16, Look.MUTED))
	if Trade.can_stop(g, s): v.add_child(h.btn("A caravan by way of this town", func() -> void:
		if not _stops.has(s.id) and _stops.size() < Trade.STOPS: _stops.append(s.id)
		show("Caravans")))
	var b: Dictionary = Trade.of(g, s).branch
	if b:
		v.add_child(h.section("Our house"))
		_house(v, s, b)
		v.add_child(h.btn("Close our house", func() -> void:
			Trade.close_branch(g, s)
			_done()))
	else:
		var no := Trade.branch_problem(g, s)
		var go := h.btn("Open a house of our own, %s" % Sim.cost_text(Trade.BRANCH) if not no else no, func() -> void:
			if Trade.open_branch(g, s): _done())
		go.disabled = no != ""
		v.add_child(go)
	v.add_child(h.btn("Close", h.close_modal, true))

func _done() -> void:
	h.main.sfx.play("good")
	h.main.save()
	_again_show()

func _house(v: Control, _s: Dictionary, b: Dictionary) -> void:
	v.add_child(h.lab("%s. %d spirit stones in the till." % [["A counter", "A shop", "A trading house"][b.tier - 1], b.till], 16))
	var has: Array = b.has.keys().filter(func(k: String) -> bool: return b.has[k] > 0)
	v.add_child(h.lab("On the shelves: %s" % Sim.cost_text(has.reduce(func(o: Dictionary, k: String) -> Dictionary:
		o[k] = b.has[k] * Market.GOODS[k].lot
		return o, {})) if has else "The shelves are empty. They buy when things are cheap.", 16, Look.MUTED))

# --- caravans ---

func _lines() -> void:
	h.hint("caravan", "A caravan buys where it believes that things are cheap, and sells where it believes that they are dear. It believes what we have heard.")
	var t: Dictionary = g.trade
	if t.runs: h.body.add_child(h.lab("Our caravans have come home %d times, and brought in %d spirit stones." % [t.runs, roundi(t.made)], 16, Look.MUTED))
	for l: Dictionary in t.lines: h.body.add_child(h._card(_line(l), func() -> void: _open_line(l)))
	if t.lines.size() >= Trade.most(g):
		h.body.add_child(h.lab("%d caravans are as many as we can keep an eye on." % Trade.most(g), 16, Look.MUTED))
		return
	h.body.add_child(h.section("A new caravan"))
	_who = _who.filter(func(id: int) -> bool: return not Person.find(g, id).is_empty())
	_stops = _stops.filter(func(id: int) -> bool: return Trade.can_stop(g, Region.site(g, id)))
	h.body.add_child(h.lab("Who goes, the best talkers first", 16, Look.GOLD))
	var folk: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not Myself.is_me(d) and Region.can_go(d) == "")
	folk.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Trade.tongue([a]) > Trade.tongue([b]) if not is_equal_approx(Trade.tongue([a]), Trade.tongue([b])) else a.id < b.id)
	var strong := folk.duplicate()
	strong.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Person.might(a) > Person.might(b))
	var show_them: Array = folk.slice(0, 6)
	for d: Dictionary in strong.slice(0, 4) + folk.filter(func(o: Dictionary) -> bool: return _who.has(o.id)): if not show_them.has(d): show_them.append(d)
	h.body.add_child(h.faces("trade", show_them, func(d: Dictionary) -> bool: return _who.has(d.id), func(d: Dictionary) -> void:
		if _who.has(d.id): _who.erase(d.id)
		elif _who.size() < Region.PARTY: _who.append(d.id)
		h._rebuild(_sig()),
		func(d: Dictionary) -> String: return "Strength %d" % Person.might(d), 16))
	h.body.add_child(h.lab("Where to, in this order", 16, Look.GOLD))
	var places: Array = Trade._near(g).filter(func(s: Dictionary) -> bool: return Trade.can_stop(g, s))
	var at := Region.HOME
	if _stops:
		var last := Region.site(g, _stops[-1])
		at = Vector2(last.x, last.y)
	places.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Vector2(a.x, a.y).distance_squared_to(at) < Vector2(b.x, b.y).distance_squared_to(at))
	var chips := []
	for id: int in _stops: chips.append(h.chip("%d. %s" % [_stops.find(id) + 1, Roam.name_at(g, id)], true, func() -> void:
		_stops.erase(id)
		h.main.sfx.play("tap")
		h._rebuild(_sig())))
	if _stops.size() < Trade.STOPS: for s: Dictionary in places.filter(func(o: Dictionary) -> bool: return not _stops.has(o.id)).slice(0, 8): chips.append(h.chip(_name(s), false, func() -> void:
		_stops.append(s.id)
		h.main.sfx.play("tap")
		h._rebuild(_sig())))
	h.body.add_child(h.flow(chips))
	h.body.add_child(h.lab("Silver in the purse", 16, Look.GOLD))
	h.body.add_child(h.flow(TradeLore.PURSES.map(func(n: int) -> Button: return h.chip("%d stones" % n if n else "None", _purse == n, func() -> void:
		_purse = n
		h.main.sfx.play("tap")
		h._rebuild(_sig())))))
	h.body.add_child(h.flow([h.chip("Take along what our stores can spare", _own, func() -> void:
		_own = not _own
		h._rebuild(_sig())), h.chip("Set out again by themselves", _again, func() -> void:
		_again = not _again
		h._rebuild(_sig()))]))
	var party := Trade.party_of(g, _who)
	if party and _stops:
		var ride := Travel.best(g, party, "trade")
		h.body.add_child(h.lab("%s, %d hours for the whole round, room for %d loads." % [Travel.RIDES[ride].name, Trade.way(g, _stops, party), Trade.room(ride, party.size())], 16))
		var hard: Dictionary = Region.site(g, _stops[0])
		for id: int in _stops: if Trade.foe(g, Region.site(g, id)) > Trade.foe(g, hard): hard = Region.site(g, id)
		h.body.add_child(h.lab("If robbers stop them near %s, they win %d times in a hundred." % [_name(hard), Trade.fight_odds(g, party, hard)], 16, Look.MUTED))
	var no := Trade.problem(g, _who, _stops, _purse, _own)
	var go := h.btn("Set out" if not no else no, func() -> void:
		var l := Trade.make(g, _who, _stops, _purse, _own, _again)
		if Trade.set_out(g, l):
			_who = []
			_stops = []
			_done()
		else: Trade.drop(g, l), true)
	go.disabled = no != ""
	h.body.add_child(go)

func _where(l: Dictionary) -> String:
	var t := Region.trip(g, l.trip)
	if t.is_empty(): return "At home"
	if t.stage == "back": return "On the way home, %d hours" % maxi(1, ceili((t.at - g.time) / float(Data.HOUR)))
	return "Bound for %s, %d hours" % [Roam.name_at(g, t.site), maxi(1, ceili((t.at - g.time) / float(Data.HOUR)))]

func _line(l: Dictionary) -> Control:
	var t := Region.trip(g, l.trip)
	var d: Dictionary = t.party[0] if t else Person.any(g, l.who[0])
	var rows := [h.lab(Trade._names(g, l.stops), 17, Look.TEXT, true), h.lab(_where(l), 16, Look.MUTED)]
	if l.runs: rows.append(h.lab("Last time %+d, altogether %+d in %d rounds" % [roundi(l.last), roundi(l.made), l.runs], 16, Look.MALACHITE if l.made >= 0 else Look.CINNABAR))
	return h.row(([Portrait.make(d, 48)] if d else []) + [h.col(rows, 0)], 10)

func _open_line(l: Dictionary) -> void:
	var t := Region.trip(g, l.trip)
	var v := h._modal("The caravan", "", true)
	v.add_child(h.lab("%s. %s." % [Trade._names(g, l.stops), _where(l)], 17))
	if t:
		v.add_child(h.lab("On the cart: %s. In the purse: %d." % [Sim.cost_text(t.cargo) if t.cargo else "nothing", roundi(t.purse)], 16, Look.GOLD))
	if t and t.get("wares", {}): v.add_child(h.lab("Of our own make: %s" % WaresPage.packed(t.wares), 16, Look.GOLD))
	var book: Array = t.book if t else l.book
	if book: v.add_child(h.section("The book of this round" if t else "The book of the last round"))
	for b: Dictionary in book:
		v.add_child(h.lab(Roam.name_at(g, b.site), 17, Look.TEXT, true))
		if b.sold: v.add_child(h.lab("Sold %s for %.1f" % [_lots(b.sold), b.got], 16, Look.MALACHITE))
		if b.bought: v.add_child(h.lab("Bought %s for %.1f" % [_lots(b.bought), b.paid], 16))
		if b.get("wares", {}): v.add_child(h.lab("Sold %s for %.1f" % [WaresPage.pieces(b.wares), b.get("for", 0.0)], 16, Look.MALACHITE))
		if not b.sold and not b.bought and not b.get("wares", {}): v.add_child(h.lab("Nothing was worth it there", 16, Look.MUTED))
	v.add_child(h.chip("Set out again by themselves", l.again, func() -> void:
		l.again = not l.again
		h.main.save()
		_open_line(l)))
	if Bank.open(g):
		v.add_child(h.lab("An escort talisman 护行符 from one of the houses. If robbers win, it burns, and the house makes good three quarters of what is lost.", 16, Look.MUTED))
		v.add_child(h.flow(([""] + MartLore.HOUSES.keys()).map(func(id: String) -> Button: return h.chip("No talisman" if not id else "%s, %d%% of the load" % [MartLore.HOUSES[id].name, roundi(Bank.fee(g, id) * 100)], l.get("cover", "") == id, func() -> void:
			l.cover = id
			h.main.save()
			_open_line(l)))))
	if t.is_empty():
		var no := Trade.problem(g, l.who, l.stops, l.purse, l.own)
		var go := h.btn("Set out" if not no else no, func() -> void: if Trade.set_out(g, l): _done())
		go.disabled = no != ""
		v.add_child(go)
		v.add_child(h.btn("Give this caravan up", func() -> void:
			Trade.drop(g, l)
			_done()))
	elif t.stage == "out": v.add_child(h.btn("Call them home", func() -> void:
		Region.recall(g, t.id)
		_done()))
	v.add_child(h.btn("Close", _again_show, true))

static func _lots(x: Dictionary) -> String:
	var o := {}
	for k: String in x: o[k] = x[k] * int(Market.GOODS[k].lot)
	return Sim.cost_text(o)

# --- houses in other towns ---

func _branches() -> void:
	h.hint("branch", "A house of our own pays no dues, sends word every day, and buys and sells by itself. Every five days it sends home what it can spare.")
	var all := Trade.branches(g)
	for s: Dictionary in all:
		var c: Control = h.col([h.lab(_name(s), 17, Look.TEXT, true)], 2)
		_house(c, s, Trade.of(g, s).branch)
		h.body.add_child(h._card(c, func() -> void: town(s)))
	if all.is_empty(): h.body.add_child(h.lab("We have no house in any other town.", 16, Look.MUTED))
	var near: Array = Trade.towns(g).filter(func(s: Dictionary) -> bool: return Trade.can_stop(g, s) and Trade.of(g, s).branch.is_empty() and Trade.name_in(g, s) > 0)
	near.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Trade.name_in(g, a) > Trade.name_in(g, b))
	if near: h.body.add_child(h.section("Where they know us"))
	for s: Dictionary in near.slice(0, 8): h.body.add_child(h._card(h.row([h.lab(_name(s), 17, Look.TEXT, true), h.lab(Trade.name_text(Trade.name_in(g, s)), 16, Look.GOLD if Trade.name_in(g, s) >= Trade.TRUST else Look.MUTED, true, false)]), func() -> void: town(s)))
