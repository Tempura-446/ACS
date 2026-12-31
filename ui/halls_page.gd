class_name HallsPage
extends RefCounted
## Posts and wages, the seven halls, and orders from outside. Shown as tabs of the Missions sheet.

var h: Hud
var g: Dictionary:
	get: return h.g

func sig() -> Array:
	return [g.posts, g.goal, g.charms, int(g.array), g.chapters, g.foretold, Halls.payday_in(g), int(g.stock.spirit), g.late, g.rooms.size(), Person.everyone(g).map(func(d: Dictionary) -> Array: return [d.id, d.hall, d.job.get("id", ""), d.job.get("wage", 0), d.job.get("ask", 0), int(d.merit.get(d.hall, 0))]),
		g.halls.values().map(func(x: Dictionary) -> Array: return [x.head, x.get("acting", -1)]), g.standing.halls, g.disciples.map(func(d: Dictionary) -> String: return d.get("shift", {}).get("id", "")), g.market.orders.map(func(o: Dictionary) -> Array: return [o.id, o.taken, int(o.have), Market.order_ready(g, o)])]

func _locked() -> bool:
	if Halls.open(g): return false
	h.body.add_child(h.lab("Halls and wages come with the goal \"%s\"." % Goals.LIST[3][0], 17, Look.MUTED))
	return true

func open_jobs() -> Array:
	return Halls.JOBS.keys().filter(func(j: String) -> bool: return Halls.has_room(g, Halls.JOBS[j].room))

# --- posts ---

func posts() -> void:
	if _locked(): return
	var bill := Halls.bill(g)
	var left := Halls.payday_in(g)
	h.body.add_child(h.section("Payday %s: %d due, %d in the chest" % ["tomorrow" if left == 1 else "in %d days" % left, bill, g.stock.spirit]))
	if bill > g.stock.spirit: h.body.add_child(h.lab("There is not enough. Unpaid people lose loyalty, and may walk away after a second empty payday.", 16, Look.tone("bad")))
	h.hint("posts", "Open a seat and set its pay per payday. People weigh it and sign for %d days, or do not. Living costs are %d%% of usual, and wages people expect move with them." % [Halls.TERM, roundi(Market.living(g) * 100)])
	var now := ""
	for j: String in open_jobs():
		var def: Dictionary = Halls.JOBS[j]
		if def.hall != now:
			now = def.hall
			h.body.add_child(h.section("%s %s" % [Halls.HALLS[now].name, Halls.HALLS[now].han]))
		var who := Halls.holders(g, j)
		var seats: int = g.posts[j].seats
		var state := "%d of %d filled" % [who.size(), seats] if seats else ("No new seats" if who else "Closed")
		var c := h.col([h.row([h.lab(def.name, 18, Look.TEXT, true), h.lab(state, 16, Look.GOLD if seats > who.size() else Look.MUTED, true, false)]),
			h.lab(", ".join(who.map(func(d: Dictionary) -> String: return Lives.short(d))) if who else def.desc, 16, Look.MUTED),
			h.row([h.lab("Pays %d a payday" % g.posts[j].pay, 16)])] + ([h.lab(Callings.note(g, j) + ".", 16, Look.GOLD)] if who and Callings.note(g, j) else []), 0)
		h.body.add_child(h._card(c, func() -> void: post_dialog(j)))
	var shut: Array = Halls.JOBS.keys().filter(func(j: String) -> bool: return not open_jobs().has(j))
	if shut:
		var need := {}
		for j: String in shut: need[Data.ROOMS[Halls.JOBS[j].room].name.to_lower()] = true
		h.body.add_child(h.lab("More posts come with: %s." % ", ".join(need.keys()), 16, Look.MUTED))

func post_dialog(j: String) -> void:
	var def: Dictionary = Halls.JOBS[j]
	var p: Dictionary = g.posts[j]
	var v := h._modal(def.name, "%s." % def.desc, true)
	if Callings.note(g, j): v.add_child(h.lab(Callings.note(g, j) + ".", 16, Look.GOLD))
	v.add_child(h._stepper("", "Seats", "", p, "seats", 1, Court.seats(h.g)))
	v.add_child(h._stepper("spirit", "Pay each payday", "", p, "pay", 1, 30))
	var who := Halls.holders(g, j)
	for d: Dictionary in who:
		v.add_child(h._card(h.row([Portrait.make(d, 44), h.col([h.lab(d.name, 17, Look.TEXT, true), h.lab("Paid %d, bound for %d days" % [d.job.wage, Halls.days_left(g, d)], 16, Look.MUTED)], 0)], 8), func() -> void:
			h.close_modal()
			h._tab = "Work"
			h.open_disciple(d.id)))
	var free: Array = g.disciples.filter(func(d: Dictionary) -> bool: return d.job.is_empty())
	free.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Halls.odds(g, a, j, true) > Halls.odds(g, b, j, true))
	if free: v.add_child(h.section("Offer it to someone"))
	for d: Dictionary in free:
		var no := Halls.problem(g, d, j)
		var word := h.live(h.lab("", 17, Look.GOLD, true, false), "text", func() -> String: return "" if no else "%d%%" % Halls.odds(g, d, j, true))
		var tag := h.live(h.lab("", 16, Look.MUTED), "text", func() -> String: return no if no else "%swould expect %d" % ["%s, " % Halls.HALLS[d.hall].name if d.hall else "", Halls.fair(g, d, j)])
		v.add_child(h._card(h.row([Portrait.make(d, 44), h.col([h.lab(d.name, 17, Look.TEXT, true), tag], 0), word], 8), func() -> void: if not no: offer_dialog(d, j)))
	v.add_child(h.btn("Close", h.close_modal))

func offer_dialog(d: Dictionary, j: String) -> void:
	var why := Halls.reasons(g, d, j, true)
	why.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
	var v := h._modal("%s as %s" % [Lives.short(d), Halls.JOBS[j].name.to_lower()], "%d spirit stones every payday, for %d days. Once signed they are bound to it." % [g.posts[j].pay, Halls.TERM], true)
	v.add_child(h.row([Portrait.make(d, 72), h.reasons(why)], 12))
	v.add_child(h.btn("Offer it, %d%% likely to sign" % Halls.odds(g, d, j, true), func() -> void: _offer(d, j), true))
	v.add_child(h.btn("Not now", func() -> void: post_dialog(j)))

func _offer(d: Dictionary, j: String) -> void:
	var a := Halls.offer(g, d, j)
	h.main.sfx.play("good" if a.yes else "tap")
	var v := h._modal("%s signs" % Lives.short(d) if a.yes else "%s declines" % Lives.short(d), "", true)
	var said := h.lab("\u201c%s\u201d" % a.line, 19)
	v.add_child(h.row([Portrait.make(d, 92), said], 12))
	h.main.voice.answer(d, "offers paid work as %s" % Halls.JOBS[j].name.to_lower(), a.line, func(words: String) -> void: if is_instance_valid(said): said.text = "\u201c%s\u201d" % words)
	if a.yes: v.add_child(h.btn("Good", h.close_modal, true))
	else:
		v.add_child(h.btn("Offer 2 more each payday", func() -> void:
			g.posts[j].pay += 2
			_offer(d, j), true))
		v.add_child(h.btn("Let it go", h.close_modal))

# --- halls ---

func halls() -> void:
	if _locked(): return
	h.hint("halls", "New hands go to the hall that suits their gift, or where people are short. Each morning whoever leads a hall hands out its work: labour to outer disciples, an easier share to inner ones. Duty earns merit, not wages. Paid posts are yours to open.")
	h.body.add_child(h.row([h.col([h.lab("Elders 长老: %d of %d seats" % [Elders.count(g), Elders.seats(g)], 18, Look.GOLD, true), h.lab("One more seat for every %d people, and for each grade of the great hall" % Elders.PER, 16, Look.MUTED)], 0),
		h.chip("Run by us" if g.standing.halls else "Run by you", g.standing.halls, func() -> void: g.standing.halls = not g.standing.halls)], 8))
	for id: String in Halls.HALLS:
		var def: Dictionary = Halls.HALLS[id]
		var who := Halls.members(g, id)
		var head := Elders.leader(g, id)
		var line := ("Led by %s." if g.halls[id].head >= 0 else "%s looks after it.") % head.name if head else ("Nobody leads it." if who else "")
		var busy: int = who.filter(func(d: Dictionary) -> bool: return d.job or d.get("shift", {})).size()
		h.body.add_child(h._card(h.col([h.row([h.lab("%s %s" % [def.name, def.han], 18, Look.TEXT, true), h.lab("Level %d" % Halls.level(g, id), 16, Look.GOLD, true, false)]),
			h.lab(line if line else def.desc, 16, Look.MUTED)] + ([h.lab("%d people, %d with work today" % [who.size(), busy], 16, Look.MUTED)] if who else []), 0), func() -> void: hall_dialog(id)))

func hall_dialog(id: String) -> void:
	var def: Dictionary = Halls.HALLS[id]
	var lv := Halls.level(g, id)
	var v := h._modal("%s %s" % [def.name, def.han], def.desc, true)
	v.add_child(h.lab(("Level %d: its people work %d%% faster at their posts.%s" if lv else "A new hall. Its people will work %d%% faster for every level it gains.%s") % (([lv, lv * 6] if lv else [6]) + [ " %d more days of work to the next." % ceili(Halls.LEVEL_AT[lv + 1] - g.halls[id].done) if lv < 3 else ""]), 16, Look.MUTED))
	var plan := Elders.plan(g, id)
	var by := Elders.leader(g, id)
	if by: v.add_child(h.lab("%s, %s, can direct %d people." % [by.name, Data.RANKS[by.rank].to_lower(), Elders.reach(by)], 16, Look.GOLD))
	if plan:
		v.add_child(h.section("Handed out this morning"))
		for j: String in plan: v.add_child(h.lab("%s: %s" % [Halls.JOBS[j].name, Region.names(plan[j])], 16))
	var who := Halls.members(g, id)
	who.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.merit.get(id, 0.0) > b.merit.get(id, 0.0))
	for d: Dictionary in who:
		var leads: bool = g.halls[id].head == d.id
		var no := Halls.head_problem(g, id, d)
		var r := h.row([Portrait.make(d, 44), h.col([h.lab(d.name, 17, Look.TEXT, true), h.lab("%s, %d days worked%s" % ["Leads the hall" if leads else Halls.GRADES[Halls.grade(d, id)], d.merit.get(id, 0), ", " + Halls.JOBS[d.job.id].name.to_lower() if d.job else ""], 16, Look.GOLD if leads else Look.MUTED)], 0)], 8)
		if not leads and not no: r.add_child(h.btn("Make head", func() -> void:
			Halls.set_head(g, id, d)
			h.main.sfx.play("good")
			hall_dialog(id)))
		v.add_child(r)
	if who: v.add_child(h.lab("A head speeds everyone in the hall by 8% and is paid 2 each payday. Only a journeyman or master can lead.", 16, Look.MUTED))
	var others: Array = g.disciples.filter(func(d: Dictionary) -> bool: return d.hall != id)
	others.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Halls.invite_odds(g, a, id) > Halls.invite_odds(g, b, id))
	if others: v.add_child(h.section("Invite"))
	for d: Dictionary in others:
		v.add_child(h._card(h.row([Portrait.make(d, 40), h.col([h.lab(d.name, 17, Look.TEXT, true), h.lab(Halls.HALLS[d.hall].name if d.hall else "In no hall", 16, Look.MUTED)], 0), h.lab("%d%%" % Halls.invite_odds(g, d, id), 17, Look.GOLD, true, false)], 8), func() -> void:
			var yes := Halls.invite(g, d, id)
			h.main.sfx.play("good" if yes else "bad")
			h.toast("%s joins the %s" % [d.name, def.name] if yes else "%s would rather not" % d.name, "good" if yes else "bad")
			hall_dialog(id)))
	v.add_child(h.btn("Close", h.close_modal))

# --- orders from outside ---

func orders() -> void:
	if _locked(): return
	h.hint("orders", "Villages and sects hire halls that have people at work. Filling an order pays wages and spreads our name. Breaking a promise does the opposite.")
	if g.market.orders.is_empty(): h.body.add_child(h.lab("Nobody is asking for anything today.", 17))
	for o: Dictionary in g.market.orders:
		var ready := Market.order_ready(g, o)
		var left := ceili((o.until - g.time) / float(Data.DAY))
		var c := h.col([h.lab(Market.order_text(o), 18, Look.TEXT, true), h.lab("%s asks the %s. Pays %d." % [o.from, Halls.HALLS[o.hall].name, o.fee], 16, Look.MUTED),
			h.lab(("Due in %d days" if o.taken else "Wants an answer within %d days") % maxi(1, left) + (". %d of %d hours done" % [o.have, o.n] if o.taken and o.kind == "hours" else ""), 16, Look.GOLD)], 2)
		if not o.taken:
			c.add_child(h.flow([h.btn("Accept", func() -> void: Market.accept(g, o), true), h.btn("Decline", func() -> void: g.market.orders.erase(o))]))
		else:
			var b := h.btn("Hand it over for %d" % o.fee if ready else "Not ready yet", func() -> void:
				if Market.deliver(g, o): h.main.sfx.play("good"), true)
			b.disabled = not ready
			c.add_child(b)
		h.body.add_child(h.board._frame(c))

# --- on a disciple's sheet ---

## A post by the house it is done in, or by its tool where there is none.
static func job(j: String, px := Vector2(96, 64)) -> Tile:
	const TOOL := {"builder": "things/brick", "gatherer": "items/bundle", "musician": "items/flute-plain", "scribe": "things/inkstone", "chronicler": "things/inkstone", "diviner": "items/compass", "tutor": "banners/book", "charmwright": "items/talisman-flame",
		"hunter": "items/bow-plain", "nightwatch": "items/lantern", "arbiter": "items/scale", "teamaster": "things/bowl", "matchmaker": "tenets/kin", "storyteller": "items/fan-plain", "spy": "items/hood-plain", "envoy": "tenets/letters", "guard": "items/spear-plain"}
	return Tile.pic(func() -> Texture2D: return Tile.picture(TOOL[j]), px) if TOOL.has(j) else Tile.room(Halls.JOBS[j].room, "timber", px)

func person(d: Dictionary) -> void:
	if not Halls.open(g): return
	h.body.add_child(h.section("Post"))
	if d.hall: h.body.add_child(h.lab("%s of the %s %s" % ["Head" if g.halls[d.hall].head == d.id else Halls.GRADES[Halls.grade(d, d.hall)], Halls.HALLS[d.hall].name, Halls.HALLS[d.hall].han], 17, Look.GOLD, true))
	if d.job.is_empty():
		var shift: Dictionary = d.get("shift", {})
		h.body.add_child(h.lab("On duty today as %s, for the hall." % Halls.JOBS[shift.id].name.to_lower() if shift else "Holds no paid post, and does chores by the priorities below.", 16, Look.MUTED))
		if shift: h.body.add_child(h.row([h.lab("Today", 16, Look.MUTED, false, false), h.bar(func() -> float: return d.get("shift", {}).get("today", 0.0) / Halls.turn(d).get("of", Halls.SHIFT), Look.GOLD, 10)]))
		var fit := open_jobs().filter(func(j: String) -> bool: return Halls.problem(g, d, j) == "")
		fit.sort_custom(func(a: String, b: String) -> bool: return Halls.odds(g, d, a, true) > Halls.odds(g, d, b, true))
		var chips := []
		for j: String in fit.slice(0, 6):
			var odds := Halls.odds(g, d, j, true)
			var likely := h.lab("%d%%" % odds, 16, Look.tone("good") if odds >= 50 else Look.MUTED, true, false)
			likely.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			chips.append(h.tile(job(j), Halls.JOBS[j].name, offer_dialog.bind(d, j), {"under": likely}))
		if chips:
			h.body.add_child(h.lab("Offer one:", 16, Look.MUTED))
			h.body.add_child(h.grid(chips, 3))
		return
	var def: Dictionary = Halls.JOBS[d.job.id]
	h.body.add_child(h.lab("%s, paid %d each payday%s. Bound for %d days." % [def.name, d.job.wage, ", owed %d" % d.job.owed if d.job.owed else "", Halls.days_left(g, d)], 17))
	h.body.add_child(h.row([h.lab("Today", 16, Look.MUTED, false, false), h.bar(func() -> float: return d.job.get("today", 0.0) / Halls.SHIFT, Look.GOLD, 10)]))
	if d.job.ask:
		h.body.add_child(h.lab("The term is over. They ask for %d each payday to stay on." % d.job.ask, 17, Look.GOLD))
		h.body.add_child(h.flow([h.btn("Agree to %d" % d.job.ask, func() -> void: Halls.answer_raise(g, d, true), true), h.btn("Let them go", func() -> void: Halls.answer_raise(g, d, false))]))
	else:
		h.body.add_child(h.btn("End the contract early", func() -> void:
			h._confirm("Send %s from the post?" % Lives.short(d), "It costs %d spirit stones and 6 loyalty." % (d.job.owed + ceili(d.job.wage / 2.0)), "End it", func() -> void: Halls.dismiss(g, d))))

# --- prices, in Stores ---

func market() -> void:
	var m: Dictionary = g.market
	if Mart.open(g): h.body.add_child(h.btn("Market street 坊市", h.mart.show, true))
	if m.news:
		for n: Dictionary in m.news: h.body.add_child(h.lab(n.text + ".", 17, Look.GOLD))
	h.body.add_child(h.section("Prices today"))
	var staff := Halls.holders(g, "trader")
	h.body.add_child(h.lab("%s carries out your orders below." % staff[0].name if staff else "Without a trader of our own, a pedlar comes every three days and keeps a third.", 16, Look.MUTED))
	for k: String in Market.GOODS:
		h.body.add_child(h._card(h.row([Icon.make(k, 26), h.col([h.lab("%s, %d for %.1f" % [Data.RES_NAME[k], Market.GOODS[k].lot, Market.price(g, k)], 17, Look.TEXT, true), h.lab(deal_text(k), 16, Look.MUTED)], 0), _trend(k)], 8), func() -> void: good_dialog(k)))
	for k: String in Market.NAMES:
		h.body.add_child(h.row([h.lab("%s, %d%% of usual" % [Market.NAMES[k], roundi(m.now[k] * 100)], 17, Look.TEXT, true), _trend(k)], 8))
	_books()
	h.body.add_child(h.section("The lender"))
	if m.loan:
		h.body.add_child(h.lab("We owe %d in %d days. If the chest is short, they take what is in the stores." % [m.loan.owe, maxi(0, ceili((m.loan.until - g.time) / float(Data.DAY)))], 17))
		var b := h.btn("Pay %d back now" % m.loan.owe, func() -> void: Market.repay(g))
		b.disabled = g.stock.spirit < m.loan.owe
		h.body.add_child(b)
	else:
		var no := Market.loan_problem(g)
		if Bank.open(g): h.body.add_child(h.btn("Stones and oaths 灵石庄", func() -> void: h.bank.show("Loans")))
		var b := h.btn("Borrow %d, repay %d in %d days" % [Market.LOAN.get, Market.LOAN.owe, Market.LOAN.days] if not no else no, func() -> void: Market.borrow(g))
		b.disabled = no != ""
		h.body.add_child(b)

func deal_text(k: String) -> String:
	var o: Dictionary = g.market.deal[k]
	var out := []
	if o.sell: out.append("Sell above %d" % o.sell)
	if o.buy: out.append("buy up to %d" % o.buy if o.sell else "Buy up to %d" % o.buy)
	return "Have %d. %s" % [g.stock[k], ", ".join(out) if out else "No orders"]

func _trend(k: String) -> Control:
	var t := Market.trend(g, k)
	return h.lab(["Falling", "Steady", "Rising"][t + 1], 16, [Look.tone("bad"), Look.MUTED, Look.tone("good")][t + 1], true, false)

func good_dialog(k: String) -> void:
	var o: Dictionary = g.market.deal[k]
	var v := h._modal(Data.RES_NAME[k], "%d for %.1f spirit stones today. Set to 0 for no order." % [Market.GOODS[k].lot, Market.price(g, k)], true)
	v.add_child(h._stepper(k, "Sell what is above", "", o, "sell", 10, 300))
	v.add_child(h._stepper(k, "Buy up to", "", o, "buy", 10, 200))
	var why := Market.pull(g, k)
	v.add_child(h.section("What moves the price"))
	if why.is_empty(): v.add_child(h.lab("Nothing much. It is drifting back to its usual level.", 16, Look.MUTED))
	else: v.add_child(h.reasons(why.map(func(p: Array) -> Array: return [p[0], roundi((p[1] - 1.0) * 100)]), true))
	v.add_child(h.lab("Selling a lot of one thing pushes its price down for a while.", 16, Look.MUTED))
	v.add_child(h.btn("Done", h.close_modal, true))

func _books() -> void:
	var m: Dictionary = g.market
	var now: Dictionary = m.book.duplicate()
	var other := Market.rest(g)
	if other: now["Dug, found and built"] = float(other)
	h.body.add_child(h.section("The books"))
	var keys := now.keys()
	for k: String in m.last: if not keys.has(k): keys.append(k)
	if keys.is_empty(): h.body.add_child(h.lab("Nothing has been bought or sold yet.", 16, Look.MUTED))
	if keys: h.body.add_child(h.row([h.lab("Spirit stones", 16, Look.MUTED), h.lab("Now", 16, Look.MUTED, false, false), h.lab("Last payday", 16, Look.MUTED, false, false)], 14))
	var total := [0.0, 0.0]
	for k: String in keys:
		var a: float = now.get(k, 0.0)
		var b: float = m.last.get(k, 0.0)
		total[0] += a
		total[1] += b
		h.body.add_child(_line(k, a, b, false))
	if keys: h.body.add_child(_line("Together", total[0], total[1], true))

func _line(name: String, a: float, b: float, bold: bool) -> Control:
	var out := h.row([h.lab(name, 16, Look.TEXT, bold)], 6)
	for v: float in [a, b]:
		var l := h.lab("%+d" % roundi(v) if roundi(v) else "0", 16, Look.signed_color(v) if roundi(v) else Look.MUTED, true, false)
		l.custom_minimum_size.x = 56
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		out.add_child(l)
	return out
