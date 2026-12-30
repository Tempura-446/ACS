class_name MartPage
extends RefCounted
## The market street 坊市: who has a shop, who would like one, what is said there, and what the great houses offer.

const TABS := ["Shops", "Dealings", "Great houses"]

var h: Hud
var g: Dictionary:
	get: return h.g
var _tab := "Shops"

static func seal(k: String, px: int, on := true, big := false) -> Control: return SignSeal.make(MartLore.TRADES[k].han, MartLore.TRADES[k].el, px, on, big)

func show(tab := "") -> void:
	h.close_modal()
	h._tall = true
	if tab: _tab = tab
	h._open_sheet("mart", "Market street 坊市", _sig, _body)

func _sig() -> String:
	var m: Dictionary = g.mart
	return str([_tab, Mart.open(g), Mart.grade(g), int(m.custom / 5), int(m.order / 5), m.rent, m.watch, m.shops.map(func(s: Dictionary) -> Array: return [s.id, s.tier, s.stock.size(), s.who]), m.asks.map(func(a: Dictionary) -> int: return a.id),
		m.tips.size(), m.offers.size(), m.deals.size(), m.asked, g.event.is_empty(), int(g.time / Data.DAY), int(g.stock.spirit) if _tab != "Shops" else 0])

func _body() -> void:
	if not Mart.open(g):
		h.body.add_child(h.lab("There is no market street. Build one, and people will ask for a plot in it.", 17, Look.MUTED))
		return
	h.body.add_child(h.tabs(TABS, _tab, func(k: String) -> void:
		_tab = k
		h._rebuild(_sig())))
	match _tab:
		"Shops": _shops()
		"Dealings": _dealings()
		"Great houses": _houses()

func _pair(a: String, b: String, tone := Look.GOLD) -> Control: return h.row([h.lab(a, 17, Look.TEXT, true), h.lab(b, 17, tone, true, false)])

func _click(text: String, no: String, what: Callable, main := true, sound := "good") -> Button:
	var b := h.btn(no if no else text, func() -> void:
		what.call()
		h.main.sfx.play(sound)
		h.main.save(), main)
	b.disabled = no != ""
	return b

# --- the street ---

func _shops() -> void:
	h.hint("mart", "Shops pay rent, and each kind is good for something. Some go well side by side. When the street is full and lively, it grows.")
	var m: Dictionary = g.mart
	var at := Mart.grade(g)
	var next: Array = MartLore.GRADES[at + 1] if at + 1 < MartLore.GRADES.size() else []
	h.body.add_child(h.row([h.lab(MartLore.GRADES[at][0], 20, Look.GOLD, true), h.lab(["Fading", "Steady", "Growing"][int(m.trend) + 1], 16, [Look.tone("bad"), Look.MUTED, Look.tone("good")][int(m.trend) + 1], true, false)]))
	if next:
		h.body.add_child(h.bar(func() -> float: return (g.mart.custom - MartLore.GRADES[at][1]) / float(next[1] - MartLore.GRADES[at][1]), Look.GOLD, 10))
		h.body.add_child(h.lab("Custom %d of %d. Then there is room for %d shops." % [m.custom, next[1], next[2]], 16, Look.MUTED))
	else: h.body.add_child(h.lab("Custom %d. No street in the province is longer." % m.custom, 16, Look.MUTED))
	if m.last: h.body.add_child(h.lab("Yesterday %d people came. They left %d spirit stones in the shops, and %.1f of it came to us as rent." % [m.last.n, roundi(m.last.took), m.last.rent], 16))
	h.body.add_child(h._card(h.lab("Why people come, and why not", 17, Look.TEXT, true), _why))
	if m.fad: h.body.add_child(h.lab("Everybody is asking for this just now: %s." % MartLore.TRADES[m.fad.k].name, 16, Look.GOLD))
	if m.asks:
		h.body.add_child(h.section("They would like a plot"))
		for a: Dictionary in m.asks: h.body.add_child(h._card(_line(a, "%s. %s." % [MartLore.TRADES[a.k].does, Mart.owner_text(g, a)]), func() -> void: _ask(a)))
	h.body.add_child(h.section("Shops, %d of %d" % [m.shops.size(), Mart.plots(g)]))
	if m.shops.is_empty(): h.body.add_child(h.lab("Nobody yet. The first ones will ask within a day.", 16, Look.MUTED))
	for s: Dictionary in m.shops: h.body.add_child(h._card(_line(s, _state(s)), func() -> void: open(s.id)))
	h.body.add_child(_open_own())
	h.body.add_child(h.section("Rent"))
	h.body.add_child(h.flow(range(3).map(func(i: int) -> Button: return h.chip(MartLore.RENT[i][0], m.rent == i, func() -> void:
		m.rent = i
		h.main.sfx.play("tap")
		h.main.save()
		h._rebuild(_sig())))))
	h.body.add_child(h.lab(["Cheap plots make cheap goods, and more people come.", "What is usual between here and the river.", "More for us. The keepers put it on the price, and fewer people come."][m.rent], 16, Look.MUTED))
	h.body.add_child(h.btn("Choose where the street runs", func() -> void: h.start_paint("street")))
	h.body.add_child(h.section("Peace of the street"))
	h.body.add_child(h.bar(func() -> float: return g.mart.order / 100.0, Look.MALACHITE if m.order >= 45 else Look.CINNABAR, 10))
	h.body.add_child(h.lab(Mart.order_text(m.order) + ".", 16))
	var w := Mart.watcher(g)
	h.body.add_child(h._card(h.row([Portrait.make(w, 48), h.col([h.lab(w.name, 17, Look.TEXT, true), h.lab("Keeps the peace after work", 16, Look.MUTED)], 0)], 10) if w else h.lab("Nobody keeps the peace. Choose somebody strong.", 17, Look.GOLD), _watch))
	if m.log:
		h.body.add_child(h.section("Heard in the street"))
		for x: Array in m.log.slice(0, 8): h.body.add_child(h.row([h.lab("Day %d" % (int(x[0] / Data.DAY) + 1), 16, Look.GOLD, true, false), h.lab(x[1], 16)], 10))

func _why() -> void:
	var v := h._modal("Why people come, and why not", "", true)
	v.add_child(h.reasons(Mart.why(g)))
	v.add_child(_pair("Together", "%d a day" % Mart.crowd(g)))
	v.add_child(h.btn("Close", h.close_modal, true))

func _line(s: Dictionary, text: String) -> Control:
	return h.row([seal(s.k, 52, s.low == 0, s.tier >= 3), h.col([h.row([h.lab(Mart.title(s), 18, Look.TEXT, true), h.lab(["Small shop", "Larger shop", "Large shop"][s.tier - 1], 16, Look.MUTED, true, false)]), h.lab(text, 16, Look.MUTED)], 2)], 12)

func _state(s: Dictionary) -> String:
	var d := Mart.day_of(g, s)
	var n := roundi(d.n)
	return "%s: %s.\n%s" % [Mart.keeper(s), MartLore.TEMPERS[s.temper].name.to_lower(), "The purse is empty. They will not last long." if s.low else ("%d customers a day. Business is good." % n if d.net > 0.3 else ("%d customers a day. They get by." % n if d.net >= -0.1 else "%d customers a day. That is not enough." % n))]

func _ask(a: Dictionary) -> void:
	var v := h._modal(Mart.title(a), "", true)
	v.add_child(h.row([Portrait.make(a.person, 60), h.col([h.lab(a.person.name, 18, Look.TEXT, true), h.lab("%s. %s." % [MartLore.TEMPERS[a.temper].name, MartLore.TEMPERS[a.temper].text], 16)], 2)], 12))
	v.add_child(h.lab("%s. %s." % [MartLore.TRADES[a.k].does, Mart.owner_text(g, a)], 16))
	v.add_child(_sides(a.k))
	if a.gift: v.add_child(h.lab("There is a small red packet on the table: %d spirit stones." % a.gift, 16, Look.GOLD))
	v.add_child(_click("Give them a plot", Mart.admit_problem(g), func() -> void:
		Mart.admit(g, a)
		h.close_modal()))
	v.add_child(_click("Not here", "", func() -> void:
		Mart.refuse(g, a)
		h.close_modal(), false, "tap"))
	v.add_child(h.btn("Let them wait", h.close_modal))

func _sides(k: String) -> Control:
	var t: Dictionary = MartLore.TRADES[k]
	var named := func(all: Array) -> String: return ", ".join(all.map(func(o: String) -> String: return MartLore.TRADES[o].name))
	return h.col([h.lab("Goes well next to: %s" % named.call(t.near), 16, Look.tone("good")), h.lab("Goes badly next to: %s" % named.call(t.far), 16, Look.tone("bad"))], 2)

func _watch() -> void:
	var v := h._modal("Who keeps the peace?", "They walk through the street after work. A strong arm helps, and so does a quick tongue.", true)
	var all: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return g.disciples.has(d) and not Myself.is_me(d))
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.skills.combat + a.skills.talk * 0.5 > b.skills.combat + b.skills.talk * 0.5)
	for d: Dictionary in all.slice(0, 8): v.add_child(h._card(_who(d, "Combat %d, talk %d" % [d.skills.combat, d.skills.talk]), func() -> void: _name_watch(d.id)))
	if g.mart.watch >= 0: v.add_child(h.btn("Nobody", func() -> void: _name_watch(-1)))
	v.add_child(h.btn("Close", h.close_modal))

func _name_watch(id: int) -> void:
	g.mart.watch = id
	h.close_modal()
	h.main.sfx.play("good")
	h.main.save()

func _who(d: Dictionary, text: String) -> Control: return h.row([Portrait.make(d, 48), h.col([h.lab(d.name, 17, Look.TEXT, true), h.lab(text, 16, Look.MUTED)], 0)], 10)

# --- a shop of our own ---

func _open_own() -> Button:
	var no := Mart.own_problem(g)
	var b := h.btn("Open a shop of our own", _own)
	if no: b.text = Zh.of(no)
	b.disabled = no != ""
	return b

func _own() -> void:
	var v := h._modal("Open a shop of our own", "What is left over in the evening comes to us, and what is missing too.", true)
	v.add_child(h.cost_row(Mart.OWN))
	for k: String in MartLore.TRADES:
		var there: bool = g.mart.shops.any(func(s: Dictionary) -> bool: return s.k == k)
		v.add_child(h._card(h.row([seal(k, 44, not there), h.col([h.lab(MartLore.TRADES[k].name, 17, Look.TEXT, true), h.lab(MartLore.TRADES[k].does + ("" if not there else ".\nThere is one already"), 16, Look.MUTED)], 0)], 10), func() -> void: _hand(k, {})))
	v.add_child(h.btn("Close", h.close_modal))

## Who sees to it: a new shop of kind `k`, or `s` that has lost its keeper.
func _hand(k: String, s: Dictionary) -> void:
	var v := h._modal("Who sees to it?", "They look in every evening. Whoever talks well sells more.", true)
	for d: Dictionary in Mart.hands(g).slice(0, 8):
		v.add_child(h._card(_who(d, "Talk %d" % d.skills.talk), func() -> void:
			if s: Mart.hand_over(g, s, d)
			else: Mart.start(g, k, d)
			h.close_modal()
			h.main.sfx.play("good")
			h.main.save()
			h._rebuild(_sig())))
	v.add_child(h.btn("Close", h.close_modal))

# --- one shop ---

func open(id: int) -> void:
	var s := Mart.shop(g, id)
	if s.is_empty(): return
	var v := h._modal(Mart.title(s), "", true)
	var again := func() -> void: open(id)
	v.add_child(h.row([Portrait.make(s.person, 60), h.col([h.lab(s.person.name, 18, Look.TEXT, true), h.lab("%s. %s." % [MartLore.TEMPERS[s.temper].name, MartLore.TEMPERS[s.temper].text], 16), h.lab("%s. %s." % [Mart.owner_text(g, s), Mart.regard_text(s.regard)], 16, Look.MUTED)], 2), seal(s.k, 52, true, s.tier >= 3)], 12))
	v.add_child(h.lab(MartLore.TRADES[s.k].does + ".", 16))
	if s.stock:
		v.add_child(h.section("On the shelves"))
		for o: Dictionary in s.stock: v.add_child(h._card(_ware(s, o), func() -> void: _buy(s, o)))
	for res: String in MartLore.TRADES[s.k].res:
		v.add_child(h.section("%s, have %d" % [Data.RES_NAME[res], int(g.stock[res])]))
		v.add_child(h.row([_deal(s, res, true, again), _deal(s, res, false, again)], 8))
	if s.k == "pill":
		v.add_child(h.section("They take our pills"))
		var any := false
		for p: String in Mart.pills_over(g):
			any = true
			v.add_child(h.row([h.lab("%s, have %d" % [Data.PILLS[p].name, g.pills[p]], 16), _small("Sell one for %d" % Mart.pill_bid(g, p), "" if Mart._count(g, s) > 0 else "No more today", func() -> void: Mart.sell_pill(g, s, p), again)], 8))
		if not any: v.add_child(h.lab("We have none to spare.", 16, Look.MUTED))
	v.add_child(h.section("How it goes"))
	v.add_child(h.lab(_state(s), 16))
	var why := Mart.draws(g, s)
	if why: v.add_child(h.reasons(why.map(func(x: Array) -> Array: return [x[0], roundi((x[1] - 1.0) * 100)]), true))
	v.add_child(_sides(s.k))
	var at: int = g.mart.shops.find(s)
	v.add_child(h.row([_small("Closer to the gate", "" if at > 0 else "The first in the street", func() -> void: Mart.move(g, s, -1), again), _small("Further up", "" if at < g.mart.shops.size() - 1 else "The last in the street", func() -> void: Mart.move(g, s, 1), again)], 8))
	if Mart.help_problem(g, s) != "They get by": v.add_child(_small("Help them over the week, for %d" % Mart.HELP, Mart.help_problem(g, s), func() -> void: Mart.help(g, s), again))
	if s.owner == "sect": v.add_child(h.btn("Somebody else should see to it", func() -> void: _hand(s.k, s)))
	v.add_child(h.btn("Close this shop", func() -> void:
		var w := h._modal("Close this shop?", "The plot is free again, and %s has to go." % Mart.keeper(s), true)
		w.add_child(_click("Send them away", "", func() -> void:
			Mart.evict(g, s)
			h.close_modal(), true, "bad"))
		w.add_child(h.btn("They may stay", again))))
	v.add_child(h.btn("Close", h.close_modal, true))

func _small(text: String, no: String, what: Callable, again: Callable) -> Button:
	var b := _click(text, no, func() -> void:
		what.call()
		again.call(), false, "tap")
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return b

func _deal(s: Dictionary, res: String, buying: bool, again: Callable) -> Button:
	return _small(("Buy %d for %d" if buying else "Sell %d for %d") % [Mart.lot(res), Mart.ask(g, s, res) if buying else Mart.bid(g, s, res)], Mart.lot_problem(g, s, res, buying), func() -> void: Mart.trade(g, s, res, buying), again)

func _icon(o: Dictionary, px: int) -> Control:
	match o.k:
		"item": return ItemArt.of(g, o.item, px)
		"pill": return ItemArt.pill(o.what, Data.PILLS[o.what].tier)
	return Icon.make({"simple": "herbs", "core": "ore", "star": "ore", "egg": "meals"}.get(o.k, "spirit"), int(px * 0.6))

func _ware(s: Dictionary, o: Dictionary) -> Control:
	var tier: Color = Look.TIER[o.item.tier] if o.k == "item" else Look.TEXT
	return h.row([_icon(o, 52), h.col([h.lab(Mart.good_name(o), 17, tier, true), h.lab(Items.cap(Items.tier_text(o.item)) if o.k == "item" else "", 16, Look.MUTED)] if o.k == "item" else [h.lab(Mart.good_name(o), 17, tier, true)], 0), h.lab("%d stones" % Mart.price(g, s, o), 17, Look.GOLD, true, false)], 10)

func _buy(s: Dictionary, o: Dictionary) -> void:
	var v := h._modal(Mart.good_name(o), Mart.good_text(g, o) + ".", true)
	v.add_child(_pair("They ask", "%d stones" % Mart.price(g, s, o)))
	v.add_child(_pair("In the stores", "%d stones" % g.stock.spirit, Look.MUTED))
	v.add_child(_click("Buy it for the sect", Mart.buy_problem(g, s, o), func() -> void:
		Mart.buy(g, s, o)
		open(s.id)))
	if not o.get("tried", false) and Mart.price(g, s, o) > 1:
		v.add_child(h.btn("Haggle, %d%%" % Bazaar.haggle_odds(g), func() -> void:
			var yes := Mart.haggle(g, s, o)
			h.main.sfx.play("good" if yes else "bad")
			h.toast("They sigh, and name a better price." if yes else "Now it costs more, out of spite.", "good" if yes else "bad")
			h.main.save()
			_buy(s, o)))
	v.add_child(h.btn("Back to the shop", func() -> void: open(s.id)))

# --- rumours, prices and the hammer ---

func _dealings() -> void:
	h.body.add_child(h.section("What will be dear"))
	if g.mart.tips.is_empty(): h.body.add_child(h.lab("Nobody has said anything worth hearing.", 16, Look.MUTED))
	for t: Dictionary in g.mart.tips:
		h.body.add_child(h.col([h.lab(Mart.tip_text(g, t), 17, Look.GOLD, true), h.lab("%s says so. Sure to %d%%." % [t.by, t.sure], 16, Look.MUTED)], 0))
	h.body.add_child(_click("Ask round in the tea house, for %d" % Mart.TIP, Mart.tip_problem(g), func() -> void:
		if not Mart.ask_round(g): h.toast("Nobody knew anything new.", "info")
		h._rebuild(_sig())))
	h.body.add_child(h.section("Prices today"))
	for k: String in Market.GOODS: h.body.add_child(h.row([Icon.make(k, 24), h.lab("%s, %d for %.1f" % [Data.RES_NAME[k], Market.GOODS[k].lot, Market.price(g, k)], 16), h.halls._trend(k)], 8))
	h.body.add_child(h.lab("Rice, herbs, ore, hides, wood and stone change hands in the shops that deal in them. Open the shop to buy or sell.", 16, Look.MUTED))
	h.body.add_child(h.btn("Standing orders and the books", func() -> void: h.stores.show("Market")))
	h.body.add_child(h.section("Under the hammer 拍卖"))
	h.body.add_child(h.lab("Every %d days people come for a sale. You choose the piece, and how long to hold out for a better bid." % Mart.SALE, 16, Look.MUTED))
	h.body.add_child(_click("Choose a piece to sell", Mart.sale_problem(g), _pick, true, "tap"))

func _pick() -> void:
	var v := h._modal("What goes under the hammer?", "", true)
	for it: Dictionary in Mart.lots(g).slice(0, 14): v.add_child(h.person.item_card(it, "Usual price %d" % Items.sale(g, it), func() -> void:
		if Mart.begin_sale(g, it):
			h.close_modal()
			h.close_sheet()))
	v.add_child(h.btn("Close", h.close_modal))

# --- the great houses ---

func _houses() -> void:
	var m: Dictionary = g.mart
	h.body.add_child(h.lab("A price that is agreed today holds, whatever happens to the market until the day comes.", 16, Look.MUTED))
	if m.deals:
		h.body.add_child(h.section("What we have shaken hands on"))
		for o: Dictionary in m.deals:
			h.body.add_child(h.col([h.lab(_terms(o), 17, Look.TEXT, true), h.lab("Due in %d days" % maxi(1, ceili((o.due - g.time) / float(Data.DAY))), 16, Look.MUTED)], 0))
			if o.k == "sell": h.body.add_child(_click("Hand the goods over now", Mart.deliver_problem(g, o), func() -> void: Mart.deliver(g, o)))
	h.body.add_child(h.section("What they offer"))
	if m.offers.is_empty(): h.body.add_child(h.lab("Nothing just now. A street with two shops or more brings them here.", 16, Look.MUTED))
	for o: Dictionary in m.offers: h.body.add_child(h._card(h.row([Icon.make(o.res, 26), h.col([h.lab(MartLore.HOUSES[o.house].name, 17, Look.TEXT, true), h.lab(_terms(o), 16)], 0)], 10), func() -> void: _offer(o)))
	h.body.add_child(h.section("The four houses"))
	for id: String in MartLore.HOUSES:
		var x: Dictionary = MartLore.HOUSES[id]
		h.body.add_child(h.col([h.row([h.lab(x.name if Zh.on else "%s %s" % [x.name, x.han], 18, Look.EL[x.el].lightened(0.3), true), h.lab(Mart.regard_text(m.houses[id]), 16, Look.signed_color(m.houses[id]) if absf(m.houses[id]) >= 8 else Look.MUTED, true, false)]),
			h.lab(x.text, 16), h.lab("Does not like to see this house prosper: %s" % MartLore.HOUSES[x.foe].name, 16, Look.MUTED)], 2))

func _terms(o: Dictionary) -> String:
	var what := "%d %s" % [o.n, Data.RES_NAME[o.res].to_lower()]
	return "They want %s from us, and pay %d" % [what, o.price] if o.k == "sell" else "They bring us %s, for %d in advance" % [what, o.price]

func _offer(o: Dictionary) -> void:
	var v := h._modal(MartLore.HOUSES[o.house].name, _terms(o) + ".", true)
	v.add_child(_pair("Within", "%d days" % o.days))
	v.add_child(_pair("At today's price", "%d stones" % roundi(Market.price(g, o.res) * o.n / Market.GOODS[o.res].lot)))
	v.add_child(_pair("In our stores", "%d" % g.stock[o.res], Look.MUTED))
	v.add_child(h.lab("If we have nothing for them on that day, they will not forget it, and our name suffers." if o.k == "sell" else "%d%%: the carts are robbed on the way, and we see little of the money again." % Mart.risk(g, o.house), 16, Look.MUTED))
	v.add_child(_click("Shake hands on it", Mart.deal_problem(g, o), func() -> void:
		Mart.shake(g, o)
		h.close_modal()
		h._rebuild(_sig())))
	v.add_child(h.btn("Not this time", h.close_modal))
