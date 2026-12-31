class_name WaresPage
extends RefCounted
## A hundred crafts 百工: the workshops and who sits in them, what lies on the shelves, our seal, orders and pieces with a name.

const TABS := ["Workshops", "Spirit goods", "On the shelves", "Orders"]

var h: Hud
var g: Dictionary:
	get: return h.g
var _tab := "Workshops"

func show(tab := "") -> void:
	h.close_modal()
	h._tall = true
	if tab: _tab = tab
	h._open_sheet("wares", "A hundred crafts 百工", _sig, _body)

func _sig() -> String:
	var w: Dictionary = g.wares
	return str([_tab, Wares.open(g), int(g.time / Data.DAY), Wares.shops(g).map(stamp), w.have, w.orders.map(func(o: Dictionary) -> Array: return [o.id, o.taken]), w.pieces.size(), w.use, w.most, w.mark, w.sell, h.dao.sig()])

## What changes when somebody sits down, or something is chosen.
func stamp(r: Dictionary) -> String: return str([r.get("ware", ""), r.get("pace", 1), Wares.at_bench(g, r).map(func(d: Dictionary) -> int: return d.id), Works.grade(r)]) if r.type == Wares.ROOM else ""

func _again() -> void:
	h.main.sfx.play("tap")
	h.main.save()
	h._rebuild(_sig())

func _body() -> void:
	if not Wares.open(g):
		h.body.add_child(h.lab("We are still learning to feed ourselves. Crafts come later.", 17, Look.MUTED))
		return
	h.body.add_child(h.tabs(TABS, _tab, func(k: String) -> void:
		_tab = k
		h._rebuild(_sig())))
	match _tab:
		"Workshops": _shops()
		"Spirit goods": h.dao.goods(self)
		"On the shelves": _shelves()
		"Orders": _orders()

static func pieces(x: Dictionary) -> String:
	return ", ".join(x.keys().map(func(k: String) -> String: return "%s, %d" % [Wares.ware_name(k), x[k]]))

static func packed(x: Dictionary) -> String:
	var o := {}
	for id: String in x: o[id.get_slice(":", 0)] = o.get(id.get_slice(":", 0), 0) + int(x[id])
	return pieces(o)

static func cost(k: String) -> String: return Sim.cost_text(WareLore.LIST[k]["in"])

# --- workshops ---

func _shops() -> void:
	h.hint("wares", "Each workshop has one craft. Give people a bench of their own: only practice makes a master, and whoever sits beside a master learns almost twice as fast.")
	var all := Wares.shops(g)
	for r: Dictionary in all:
		var k := Wares.ware(g, r)
		var folk := Wares.at_bench(g, r)
		var no := Wares.problem(g, r)
		var rows := [h.lab("%s workshop" % Wares.ware_name(k), 18, Look.TEXT, true), h.lab(", ".join(folk.map(func(d: Dictionary) -> String: return "%s: %s" % [Lives.short(d), Wares.rank_name(d, k)])) if folk else "Whoever has time works here", 16, Look.MUTED)]
		if no: rows.append(h.lab(no, 16, Look.CINNABAR))
		h.body.add_child(h._card(h.row([_seal(k), h.col(rows, 0)], 10), func() -> void: h.open_room(r.id)))
	if all.is_empty(): h.body.add_child(h.lab("There is no workshop yet. Build one, and choose what it makes.", 16, Look.MUTED))
	h.body.add_child(h.btn("Build a workshop", func() -> void:
		h.start_place(Wares.ROOM), all.is_empty()))
	var any := false
	for k: String in WareLore.LIST:
		var best := Wares.makers(g, k)
		if best.is_empty(): continue
		if not any: h.body.add_child(h.section("The best hands we have"))
		any = true
		var d: Dictionary = best[0]
		h.body.add_child(h._card(h.row([Portrait.make(d, 48), h.col([h.lab("%s: %s" % [Lives.short(d), Wares.rank_name(d, k)], 17, Look.TEXT, true), h.lab(Wares.ware_name(k), 16, Look.GOLD)], 0)], 10), func() -> void: h.open_disciple(d.id)))
	for k: String in WareLore.LIST: for i: int in g.wares.secret[k]:
		if i == g.wares.secret[k][0] and k == WareLore.LIST.keys().filter(func(o: String) -> bool: return not g.wares.secret[o].is_empty())[0]: h.body.add_child(h.section("What only we know"))
		h.body.add_child(h.lab("%s: %s" % [Wares.ware_name(k), WareLore.SECRETS[k][i][0]], 17, Look.GOLD, true))
		h.body.add_child(h.lab(WareLore.SECRETS[k][i][3], 16, Look.MUTED))
	if g.wares.log:
		h.body.add_child(h.section("In the book of the workshops"))
		for x: Array in g.wares.log.slice(0, 6): h.body.add_child(h.row([h.lab("Day %d" % (int(x[0] / Data.DAY) + 1), 16, Look.GOLD, true, false), h.lab(x[1], 16)], 10))

func _seal(k: String) -> Control: return h.lab(WareLore.LIST[k].han, 26, Look.GOLD, true, false)

## The part of a workshop's own page that belongs to its craft.
func part(r: Dictionary, into: Control) -> void:
	var k := Wares.ware(g, r)
	into.add_child(h.section("What is made here"))
	into.add_child(h.flow(WareLore.LIST.keys().map(func(o: String) -> Button: return h.chip(Wares.ware_name(o), k == o, func() -> void:
		Wares.set_ware(r, o)
		h.main.sfx.play("tap")
		h.main.save()))))
	into.add_child(h.lab("%s make %d pieces, worth %.1f each when they are ordinary." % [cost(k), WareLore.LIST[k].out, Wares.price(g, k, 1)], 16, Look.MUTED))
	var no := Wares.problem(g, r)
	if no: into.add_child(h.lab(no, 16, Look.CINNABAR))
	into.add_child(h.flow(range(3).map(func(i: int) -> Button: return h.chip(WareLore.WAYS[i][0], Wares.way(r) == i, func() -> void:
		r.pace = i
		h.main.sfx.play("tap")
		h.main.save()))))
	into.add_child(h.lab(WareLore.WAYS[Wares.way(r)][3] + ".", 16, Look.MUTED))
	into.add_child(h.section("Who has a bench here, %d of %d" % [Wares.at_bench(g, r).size(), Works.seats(r)]))
	var folk := Person.everyone(g).filter(func(d: Dictionary) -> bool: return not Myself.is_me(d) and (d.get("bench", -1) < 0 or d.bench == r.id) and d.job.is_empty() or d.get("bench", -1) == r.id)
	folk.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Wares.aim(g, a, r, k) + int(a.get("bench", -1) == r.id) * 9 > Wares.aim(g, b, r, k) + int(b.get("bench", -1) == r.id) * 9)
	into.add_child(h.faces("bench", folk, func(d: Dictionary) -> bool: return d.get("bench", -1) == r.id, func(d: Dictionary) -> void:
		h.main.sfx.play("tap" if Wares.seat(g, d, r) else "click")
		h.main.save(),
		func(d: Dictionary) -> String: return Wares.rank_name(d, k), 8, true))
	var best: Dictionary = folk[0] if folk else {}
	if best:
		into.add_child(h.lab("What %s would make" % Lives.short(best), 17, Look.TEXT, true))
		var o := Wares.odds(g, best, r, k)
		into.add_child(h.lab(", ".join(range(5).filter(func(q: int) -> bool: return o[q] > 0).map(func(q: int) -> String: return "%s %d%%" % [Wares.quality(q), o[q]])), 16, Look.MUTED))
	into.add_child(h.btn("All our crafts", func() -> void: show("Workshops")))

# --- the shelves ---

func _shelves() -> void:
	h.hint("seal", "A seal says: this is ours. Fine pieces make it known, and a known seal sells for more. Poor pieces under it ruin it faster than good ones build it.")
	var w: Dictionary = g.wares
	if w.mode: h.body.add_child(h.lab("Everybody wants %s now. Nobody wants to be seen with %s." % [Wares.ware_name(w.mode.up).to_lower(), Wares.ware_name(w.mode.down).to_lower()], 16, Look.GOLD))
	var some := WareLore.LIST.keys().filter(func(k: String) -> bool: return Wares.count(g, k) > 0 or w.seal[k] >= 1 or w.use[k] or Wares.shops(g).any(func(r: Dictionary) -> bool: return r.get("ware", "") == k))
	for k: String in some:
		var rows := [h.lab("%s, %d" % [Wares.ware_name(k), Wares.count(g, k)], 18, Look.TEXT, true)]
		var has := range(4, -1, -1).filter(func(q: int) -> bool: return w.have[k][q] > 0)
		if has: rows.append(h.lab(", ".join(has.map(func(q: int) -> String: return "%s %d" % [Wares.quality(q), w.have[k][q]])), 16))
		rows.append(h.lab("%s, %d" % [Wares.seal_text(w.seal[k]), roundi(w.seal[k])], 16, Look.MUTED))
		h.body.add_child(h._card(h.row([_seal(k), h.col(rows, 0)], 10), func() -> void: _ware(k)))
	if some.is_empty(): h.body.add_child(h.lab("The shelves are empty.", 16, Look.MUTED))
	h.body.add_child(h.section("What carries our seal"))
	h.body.add_child(h.flow([1, 2, 3].map(func(q: int) -> Button: return h.chip(["", "Common and better", "Fine and better", "Only superb"][q], w.mark == q, func() -> void:
		w.mark = q
		_again()))))
	h.body.add_child(h.chip("Sell to the shops of our street and at the gate", w.sell, func() -> void:
		w.sell = not w.sell
		_again()))
	if w.pieces: h.body.add_child(h.section("Pieces with a name"))
	for p: Dictionary in w.pieces: h.body.add_child(h._card(h.row([_seal(p.k), h.col([h.lab(p.name, 17, Look.GOLD, true), h.lab("Made by %s on day %d" % [p.by, p.day], 16, Look.MUTED)], 0)], 10), func() -> void: _named(p)))

func _ware(k: String) -> void:
	var w: Dictionary = g.wares
	var v := h._modal(Wares.ware_name(k), "", true)
	v.add_child(h.lab("%s. Our seal: %d of 100." % [Wares.seal_text(w.seal[k]), roundi(w.seal[k])], 16, Look.GOLD))
	v.add_child(h.section("What one piece fetches"))
	for q in 5: v.add_child(h.row([h.lab(Wares.quality(q), 17), h.lab("%d in store" % w.have[k][q], 16, Look.MUTED, true, false), h.lab("%.1f" % Wares.price(g, k, q), 17, Look.MALACHITE if Wares.sealed(g, q) else Look.TEXT, true, false)], 10))
	var towns := Trade.towns(g).filter(func(s: Dictionary) -> bool: return s.known and Trade.can_stop(g, s))
	towns.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Wares.taste(a, k) > Wares.taste(b, k))
	if towns: v.add_child(h.lab("Most loved in %s" % ", ".join(towns.slice(0, 3).map(func(s: Dictionary) -> String: return s.name)), 16, Look.MUTED))
	v.add_child(h.chip("Keep some for ourselves, %d a day" % Wares.need(g), w.use[k], func() -> void:
		w.use[k] = not w.use[k]
		h.main.save()
		_ware(k)))
	v.add_child(h.lab(WareLore.LIST[k].use + ".", 16, Look.MUTED))
	v.add_child(h._stepper("", "Stop working at", "", w.most, k, 6, 96))
	v.add_child(h.btn("Close", _close, true))

func _close() -> void:
	h.close_modal()
	h._rebuild(_sig())

func _done() -> void:
	h.main.sfx.play("good")
	h.main.save()
	_close()

func _named(p: Dictionary) -> void:
	var v := h._modal(p.name, "%s. Made by %s on day %d. As long as it stands in our house, people come to see it." % [Wares.quality(4), p.by, p.day], true)
	v.add_child(h.btn("Sell it for %d spirit stones" % p.worth, func() -> void:
		Wares.sell_piece(g, p)
		_done()))
	var ids: Array = g.sects.keys().filter(func(id: String) -> bool: return Wares.give_problem(g, id) == "")
	ids.sort_custom(func(a: String, b: String) -> bool: return g.sects[a].rel > g.sects[b].rel)
	if ids: v.add_child(h.lab("Give it to another sect", 16, Look.GOLD))
	v.add_child(h.flow(ids.slice(0, 6).map(func(id: String) -> Button: return h.chip(Sects.ALL[id].name, false, func() -> void:
		Wares.give_piece(g, p, id)
		_done()))))
	v.add_child(h.btn("Close", _close, true))

# --- orders ---

func _orders() -> void:
	h.hint("orders", "Whoever orders pays far more than the street does. But a promise that is not kept costs our seal more than the silver was worth.")
	var w: Dictionary = g.wares
	if w.orders.is_empty(): h.body.add_child(h.lab("Nobody is waiting for anything. Orders come when we have something to show.", 16, Look.MUTED))
	for o: Dictionary in w.orders:
		var left := maxi(0, ceili((o.until - g.time) / float(Data.DAY)))
		var c: Control = h.col([h.lab(Wares.order_text(g, o), 17, Look.TEXT, true), h.lab("%d %s, %s or better, for %d spirit stones" % [o.n, Wares.ware_name(o.k).to_lower(), Wares.quality(o.q).to_lower(), o.pay], 16), h.lab("1 day left" if left == 1 else "%d days left" % left, 16, Look.CINNABAR if o.taken and left <= 2 else Look.MUTED)], 4)
		if o.taken:
			var no := Wares.deliver_problem(g, o)
			var go := h.btn("Send it off" if not no else no, func() -> void:
				if Wares.deliver(g, o): _done(), true)
			go.disabled = no != ""
			c.add_child(go)
		else:
			c.add_child(h.row([h.btn("We promise it", func() -> void:
				Wares.take_order(g, o)
				_again(), true), h.btn("Not this time", func() -> void:
				Wares.refuse_order(g, o)
				_again())], 8))
		h.body.add_child(c)
	if w.sold: h.body.add_child(h.lab("So far we have made %d pieces, and sold %d." % [w.made, roundi(w.sold)], 16, Look.MUTED))
