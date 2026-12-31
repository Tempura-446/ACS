class_name BankPage
extends RefCounted
## Stones and oaths 灵石庄: our notes, loans both ways, shares in the spirit veins, and the hoard.

const TABS := ["Notes", "Loans", "Veins", "The hoard", "Cause and debt"]

var h: Hud
var g: Dictionary:
	get: return h.g
var _tab := "Notes"
var _good := "rice"

func show(tab := "") -> void:
	h.close_modal()
	h._tall = true
	if tab: _tab = tab
	h._open_sheet("bank", "Stones and oaths 灵石庄", _sig, _body)

func _sig() -> String:
	var b: Dictionary = g.bank
	return str([_tab, h.dao.sig(), _good, Bank.open(g), int(g.time / Data.DAY), int(b.paper), int(g.stock.spirit), b.pays, b.asks.size(), b.loans.size(), b.owed.size(), b.hoard.get("lots", 0), b.war, b.veins.values().map(func(v: Dictionary) -> int: return v.ours), Bank.house(g).is_empty(), Bank.keeper(g).get("id", -1)])

func _again() -> void:
	h.main.sfx.play("tap")
	h.main.save()
	h._rebuild(_sig())

func _body() -> void:
	if not Bank.open(g):
		h.body.add_child(h.lab("The great houses only deal with those who have a market. Build one first.", 17, Look.MUTED))
		return
	h.body.add_child(h.tabs(TABS, _tab, func(k: String) -> void:
		_tab = k
		h._rebuild(_sig())))
	h.body.add_child(h.lab(Bank.heat_text(g), 17, Look.CINNABAR if Bank.ebbing(g) or g.bank.omen else Look.GOLD, true))
	if Bank.warned(g) and not g.bank.omen and not Bank.ebbing(g): h.body.add_child(h.lab("The clerk at our table says quietly: it will not stay like this for long.", 16, Look.MUTED))
	match _tab:
		"Notes": _notes()
		"Loans": _loans()
		"Veins": _veins()
		"Cause and debt": h.dao.deeds(self)
		"The hoard": _hoard()

func _press(text: String, no: String, cb: Callable, gold := false) -> Button:
	var b := h.btn(text if not no else no, func() -> void:
		cb.call()
		_again(), gold)
	b.disabled = no != ""
	return b

func _days(at: int) -> String:
	var n := maxi(0, ceili((at - g.time) / float(Data.DAY)))
	return "1 day left" if n == 1 else "%d days left" % n

# --- our notes ---

func _notes() -> void:
	var b: Dictionary = g.bank
	h.hint("notes", "Stones that others leave with us lie in our own chest, and nothing keeps us from spending them. Only the people who come back for them.")
	if Bank.house(g).is_empty():
		h.body.add_child(h.lab("Without a spirit vault nobody leaves stones with us.", 16, Look.MUTED))
		h.body.add_child(h.btn("Build a spirit vault", func() -> void: h.start_place(Bank.ROOM), true))
		if b.paper < 1: return
	h.body.add_child(h.section("Spirit notes 灵票"))
	h.body.add_child(h.row([h.lab("Notes of ours in the land", 17), h.lab("%d of %d" % [roundi(b.paper), Bank.most(g)], 17, Look.TEXT, true, false)]))
	h.body.add_child(h.row([h.lab("Stones in the chest", 17), h.lab(str(int(g.stock.spirit)), 17, Look.MALACHITE if Bank.cover(g) >= 0.6 else Look.CINNABAR if Bank.cover(g) < 0.3 else Look.TEXT, true, false)]))
	if b.paper >= 1:
		h.body.add_child(h.row([h.lab("Really ours", 17), h.lab(str(int(g.stock.spirit) - roundi(b.paper)), 17, Look.signed_color(g.stock.spirit - b.paper), true, false)]))
		h.body.add_child(h.lab("About %d stones a day are asked back. The array round the shelves gathers %.1f a day from those that lie still." % [ceili(b.paper * Bank.back(g)), b.paper * Bank.FEE], 16, Look.MUTED))
	h.body.add_child(h.section("%s, %d of 100" % [Bank.trust_text(g), roundi(b.trust)]))
	h.body.add_child(h.bar(func() -> float: return b.trust / 100.0, Look.MALACHITE if b.trust >= 40 else Look.CINNABAR))
	for x: Array in Bank.why(g): h.body.add_child(h.row([h.lab(x[0], 16, Look.MUTED), h.lab("%+d" % x[1], 16, Look.signed_color(x[1]), true, false)]))
	h.body.add_child(h.lab("Heading for %d" % roundi(Bank.aim(g)), 16, Look.MUTED))
	h.body.add_child(h.section("What we promise those who leave stones here"))
	h.body.add_child(h.flow(range(3).map(func(i: int) -> Button: return h.chip(BankLore.PAYS[i][0], b.pays == i, func() -> void:
		b.pays = i
		_again()))))
	h.body.add_child(h.lab("%d%% more every ten days. The more we promise, the more they bring." % roundi(BankLore.PAYS[b.pays][1] * 100) if b.pays else "They get back what they brought. Few come for that.", 16, Look.MUTED))
	if Bank.keeper(g).is_empty(): h.body.add_child(h.lab("Nobody keeps the vault. A keeper of the vault makes our notes safer, and knows whose oath is meant.", 16, Look.MUTED))
	if b.log:
		h.body.add_child(h.section("In the book of the vault"))
		for x: Array in b.log.slice(0, 6): h.body.add_child(h.row([h.lab("Day %d" % (int(x[0] / Data.DAY) + 1), 16, Look.GOLD, true, false), h.lab(x[1], 16)], 10))

# --- loans ---

func _loans() -> void:
	var b: Dictionary = g.bank
	h.hint("loans", "A heart oath binds the heart itself: whoever breaks it is eaten by their own demon. It is the safest pledge there is, and the only one that cannot be sold.")
	h.body.add_child(h.section("Who asks us"))
	if Bank.house(g).is_empty(): h.body.add_child(h.lab("Nobody asks a sect without a spirit vault for a loan.", 16, Look.MUTED))
	elif b.asks.is_empty(): h.body.add_child(h.lab("Nobody just now.", 16, Look.MUTED))
	for o: Dictionary in b.asks:
		if not Bank.gone(g, o): h.body.add_child(h._card(h.col([h.lab(Bank.who_text(o), 18, Look.TEXT, true), h.lab("Wants %d spirit stones for %d days" % [o.sum, o.days], 16), h.lab("Comes back: %d%%" % Bank.seems(g, o), 16, Look.GOLD)], 0), func() -> void: _ask(o)))
	if b.loans: h.body.add_child(h.section("Who owes us, %d of %d" % [b.loans.size(), Bank.limit(g)]))
	for o: Dictionary in b.loans: h.body.add_child(h._card(h.col([h.lab(Bank.who_text(o), 17, Look.TEXT, true), h.lab("%d spirit stones, %s" % [o.owe, _days(o.due).to_lower()], 16, Look.MUTED)], 0), func() -> void: _loan(o)))
	h.body.add_child(h.section("What we owe"))
	h.body.add_child(h.lab("%s, %d of 100" % [Bank.credit_text(g), roundi(b.credit)], 16, Look.GOLD))
	for id: String in MartLore.HOUSES:
		var x: Dictionary = MartLore.HOUSES[id]
		var o := Bank.debt(g, id)
		if o:
			h.body.add_child(h.col([h.lab(x.name, 17, Look.TEXT, true), h.lab("We owe %d spirit stones, %s" % [o.owe, _days(o.until).to_lower()], 16, Look.CINNABAR)] + ([h.lab("Sworn on the master's heart", 16, Look.GOLD)] if o.get("oath", false) else []), 0))
			h.body.add_child(_press("Pay %d back now" % o.owe, "" if g.stock.spirit >= o.owe else "Not enough spirit stones", func() -> void: Bank.repay(g, o), true))
		else:
			var no := Bank.borrow_problem(g, id)
			h.body.add_child(h._card(h.col([h.lab(x.name, 17, Look.TEXT, true), h.lab(no if no else "Lends up to %d, and wants %d%% on top" % [Bank.can_borrow(g, id), roundi(Bank.rate(g, id) * 100)], 16, Look.MUTED)], 0), func() -> void: if not no: _borrow(id)))

func _close() -> void:
	h.close_modal()
	h._rebuild(_sig())

func _done() -> void:
	h.main.sfx.play("good")
	h.main.save()
	_close()

func _why(o: Dictionary, term: int) -> Control:
	var rows := []
	for x: Array in Bank.reasons(g, o, term): rows.append(h.row([h.lab(x[0], 16, Look.MUTED), h.lab("%+d" % x[1] if x[1] else "0", 16, Look.signed_color(x[1]), true, false)]))
	return h.col(rows, 0)

func _ask(o: Dictionary, term := 1) -> void:
	var v := h._modal(Bank.who_text(o), "", true)
	v.add_child(h.lab(Items.cap(BankLore.ASKS[o.k].why[o.why]) + ".", 17))
	v.add_child(h.lab("Pledge: %s" % Bank.pledge_text(o), 16, Look.GOLD))
	v.add_child(h.flow(range(3).map(func(i: int) -> Button: return h.chip(BankLore.TERMS[i][0], term == i, func() -> void: _ask(o, i)))))
	v.add_child(h.lab(BankLore.TERMS[term][4] + ".", 16, Look.MUTED))
	v.add_child(h.lab("%d now, %d back in %d days" % [o.sum, Bank.back_of(o, term), o.days], 17, Look.TEXT, true))
	v.add_child(h.lab(("The keeper feels it: %d%%" if Bank.keeper(g) else "As far as we can guess: %d%%") % Bank.seems(g, o, term), 17, Look.GOLD, true))
	v.add_child(_why(o, term))
	for paper: bool in [true, false]:
		var no := Bank.lend_problem(g, o, paper)
		var b := h.btn(("Lend it in notes" if paper else "Lend it in stones") if not no else no, func() -> void:
			if Bank.lend(g, o, term, paper): _done(), paper)
		b.disabled = no != ""
		v.add_child(b)
	v.add_child(h.lab("Notes cost us nothing today. They come back one day, and want stones.", 16, Look.MUTED))
	v.add_child(h.row([h.btn("Refuse", func() -> void:
		Bank.refuse(g, o)
		_done()), h.btn("Close", _close)], 8))

func _loan(o: Dictionary) -> void:
	var v := h._modal(Bank.who_text(o), "", true)
	v.add_child(h.lab("%d spirit stones, %s" % [o.owe, _days(o.due).to_lower()], 17, Look.TEXT, true))
	v.add_child(h.lab("Pledge: %s" % Bank.pledge_text(o), 16, Look.GOLD))
	v.add_child(h.lab(("The keeper feels it: %d%%" if Bank.keeper(g) else "As far as we can guess: %d%%") % Bank.seems(g, o, o.term), 17, Look.GOLD, true))
	v.add_child(_why(o, o.term))
	v.add_child(h.btn("Let the debt go", func() -> void:
		Bank.forgive(g, o)
		_done()))
	v.add_child(h.btn("Close", _close, true))

func _borrow(id: String) -> void:
	var v := h._modal(MartLore.HOUSES[id].name, "What we borrow has to be back in fifteen days. If it is not, they take our shares first, and then what lies in the stores.", true)
	var top := Bank.can_borrow(g, id)
	var sums := []
	for n: int in [20, 40, top]: if n <= top and n not in sums: sums.append(n)
	for n: int in sums: v.add_child(h.btn("Borrow %d, repay %d" % [n, ceili(n * (1.0 + Bank.rate(g, id)))], func() -> void:
		if Bank.borrow(g, id, n): _done()))
	var most := Bank.on_oath(g, id)
	if most:
		v.add_child(h.lab("Or swear on your heart 心魔誓. They lend more and ask for less. If it is not paid in time, nobody comes to our stores: the oath will be waiting at your next breakthrough, and at everybody else's a little.", 16, Look.MUTED))
		v.add_child(h.btn("Swear, borrow %d, repay %d" % [most, Bank.owes(g, id, most, true)], func() -> void:
			if Bank.borrow(g, id, most, true): _done()))
	v.add_child(h.btn("Close", _close, true))

# --- the veins ---

func _veins() -> void:
	h.hint("veins", "Every great house lives on a spirit vein. A share pays a little every ten days, and its price goes up as long as everybody is rich. Then the tide goes out.")
	var w: Dictionary = g.bank.war
	if w: h.body.add_child(h.lab("%s and %s are at a price war. %s wins with %d%%." % [MartLore.HOUSES[w.a].name, MartLore.HOUSES[w.b].name, MartLore.HOUSES[w.a].name, Bank.war_odds(g, w.a)], 16, Look.CINNABAR))
	for id: String in g.bank.veins:
		var v: Dictionary = g.bank.veins[id]
		var up := Bank.share(g, id) - float(v.was)
		var rows := [h.lab(BankLore.VEINS[id].name, 18, Look.EL[MartLore.HOUSES[id].el].lightened(0.3), true), h.lab(MartLore.HOUSES[id].name, 16), h.lab("%s, %d of %d shares" % [Bank.seat(g, id)[1], v.ours, Bank.OF] if v.ours else "We own nothing here", 16, Look.GOLD if v.ours else Look.MUTED)]
		h.body.add_child(h._card(h.row([h.col(rows, 0), h.lab("%.1f" % Bank.share(g, id), 20, Look.MALACHITE if up > 0.02 else Look.CINNABAR if up < -0.02 else Look.TEXT, true, false)], 10), func() -> void: _vein(id)))
	var sum := 0.0
	for id: String in g.bank.veins: sum += Bank.pays(g, id)
	if sum > 0: h.body.add_child(h.lab("All our shares together bring about %.1f spirit stones every ten days." % sum, 16, Look.MUTED))

func _vein(id: String) -> void:
	var x: Dictionary = MartLore.HOUSES[id]
	var v: Dictionary = g.bank.veins[id]
	var m := h._modal(BankLore.VEINS[id].name, BankLore.VEINS[id].text, true)
	m.add_child(h.lab("%s. %s" % [x.name, Mart.regard_text(g.mart.houses[id])], 16, Look.MUTED))
	m.add_child(h.lab("One share costs %.1f, and pays %.2f every ten days." % [Bank.share(g, id), v.worth / 100.0 * 0.05], 17))
	if v.ours: m.add_child(h.lab("We own %d, and paid %d for them." % [v.ours, roundi(v.paid)], 17, Look.GOLD))
	m.add_child(h.section(Bank.seat(g, id)[1]))
	for s: Array in BankLore.SEATS.slice(0, 3): m.add_child(h.lab(("From %d shares: %s" % [s[0], s[2]] if s[0] > 1 else "%s" % s[2]), 16, Look.MALACHITE if v.ours >= s[0] else Look.MUTED))
	for buying: bool in [true, false]:
		var no := Bank.share_problem(g, id, buying)
		var b := h.btn(("Buy ten for %d" if buying else "Sell ten for %d") % Bank.block(g, id, buying) if not no else no, func() -> void:
			if Bank.deal(g, id, buying):
				h.main.sfx.play("tap")
				h.main.save()
				_vein(id), buying)
		b.disabled = no != ""
		m.add_child(b)
	if v.ours >= 50:
		var no := Bank.war_problem(g, id)
		var b := h.btn("Begin a price war against %s" % MartLore.HOUSES[x.foe].name if not no else no, func() -> void:
			Bank.begin_war(g, id, id)
			Mart.house(g, x.foe, -20)
			_done())
		b.disabled = no != ""
		m.add_child(b)
	m.add_child(h.btn("Close", _close))

# --- the hoard ---

func _hoard() -> void:
	h.hint("hoard", "Buy up what everybody needs, wait until it is dear, and sell it load by load. With two fifths of it in our hands the price climbs every day. With rice and herbs, people go hungry for it.")
	var c: Dictionary = g.bank.hoard
	if c and c.by:
		h.body.add_child(h.lab("%s has bought up %s, %d of %d loads in the land" % [MartLore.HOUSES[c.by].name, Data.RES_NAME[c.res].to_lower(), c.lots, Bank.LAND], 17, Look.TEXT, true))
		h.body.add_child(h.lab("Every load that we sell to the people breaks three of theirs. They will not like it. Everybody else will.", 16, Look.MUTED))
		h.body.add_child(_press("Open our stores: sell %s for %d" % [Sim.cost_text({c.res: Bank.LOAD * int(Market.GOODS[c.res].lot)}), Bank.load_price(g, c.res, false)], Bank.flood_problem(g), func() -> void: Bank.flood(g), true))
		return
	if c:
		var k: String = c.res
		h.body.add_child(h.lab("We hold %s, %d of %d loads in the land" % [Data.RES_NAME[k].to_lower(), c.lots, Bank.LAND], 17, Look.TEXT, true))
		h.body.add_child(h.bar(func() -> float: return Bank.part(g), Look.GOLD))
		h.body.add_child(h.lab("Paid %d so far. Today the first load would bring %d." % [roundi(c.paid), Bank.load_price(g, k, false)], 16))
		h.body.add_child(h.lab("People go without, and the price climbs" if Bank.part(g) >= 0.4 else "Too little to move the price by itself", 16, Look.MUTED))
		h.body.add_child(_press("Buy one load for %d" % Bank.load_price(g, k, true), Bank.hoard_problem(g, k), func() -> void: Bank.hoard(g, k)))
		h.body.add_child(_press("Sell one load for %d" % Bank.load_price(g, k, false), "", func() -> void: Bank.release(g), true))
		h.body.add_child(_press("Bring one load home: %s" % Sim.cost_text({k: Bank.LOAD * int(Market.GOODS[k].lot)}), "", func() -> void: Bank.fetch(g)))
		return
	h.body.add_child(h.section("What shall we buy up?"))
	h.body.add_child(h.flow(Market.GOODS.keys().map(func(k: String) -> Button: return h.chip(Data.RES_NAME[k], _good == k, func() -> void:
		_good = k
		_again()))))
	h.body.add_child(h.lab("%s costs %d%% of what is usual" % [Data.RES_NAME[_good], roundi(g.market.now[_good] * 100)], 17, Look.TEXT, true))
	for x: Array in Market.pull(g, _good): h.body.add_child(h.lab("%s, %+d%%" % [x[0], roundi((x[1] - 1.0) * 100)], 16, Look.MUTED))
	h.body.add_child(h.lab("One load is %s, and there are %d of them in the land." % [Sim.cost_text({_good: Bank.LOAD * int(Market.GOODS[_good].lot)}), Bank.LAND], 16, Look.MUTED))
	h.body.add_child(_press("Buy one load for %d" % Bank.load_price(g, _good, true), Bank.hoard_problem(g, _good), func() -> void: Bank.hoard(g, _good), true))
