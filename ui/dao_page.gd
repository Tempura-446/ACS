class_name DaoPage
extends RefCounted
## Wealth into the Dao 以财入道 has no page of its own. Spirit goods stand among the crafts, deeds and red dust beside the vault.

var h: Hud
var g: Dictionary:
	get: return h.g
var _from: RefCounted  ## the page these parts stand on

func sig() -> String:
	var x: Dictionary = g.dao
	return str([x.have, x.use, x.sworn, x.broken.size(), int(x.hunger), int(g.virtue), Wares.shops(g).map(func(r: Dictionary) -> bool: return r.get("ling", false))])

func _again() -> void:
	h.main.sfx.play("tap")
	h.main.save()
	h._rebuild(_from._sig())

# --- spirit goods ---

func goods(from: RefCounted) -> void:
	_from = from
	h.hint("ling", "A cultivator who knows a craft can put Qi into the work. What comes out is used by itself, wherever it helps most. Forbid it if you would rather keep or sell it.")
	for k: String in DaoLore.LING:
		var q := Ling.best(g, k)
		var rows := [h.lab("%s, %d" % [Ling.name_of(k), Ling.count(g, k)], 18, Look.TEXT if q >= 0 else Look.MUTED, true), h.lab(Ling.does(k, maxi(1, q)) + ".", 16, Look.GOLD if q >= 0 else Look.MUTED)]
		if not g.dao.use[k]: rows.append(h.lab("Nobody may touch it", 16, Look.CINNABAR))
		h.body.add_child(h._card(h.row([h.lab(WareLore.LIST[k].han, 26, Look.GOLD, true, false), h.col(rows, 0)], 10), func() -> void: _ling(k)))
	h.body.add_child(h.section("Where they are made"))
	var all := Wares.shops(g)
	for r: Dictionary in all: _switch(r, h.body, true)
	if all.is_empty(): h.body.add_child(h.btn("Build a workshop", func() -> void: h.start_place(Wares.ROOM), true))

## The switch between ordinary and spirit work. It stands on this page and on the workshop's own.
func _switch(r: Dictionary, into: Control, named := false) -> void:
	var k := Wares.ware(g, r)
	into.add_child(h.chip(("%s workshop: put Qi into the work" % Wares.ware_name(k)) if named else "Put Qi into the work", r.get("ling", false), func() -> void:
		r.ling = not r.get("ling", false)
		h.main.sfx.play("tap")
		h.main.save()
		if named: h._rebuild(_from._sig())))
	if r.get("ling", false):
		var no := Ling.problem(g, r)
		if no: into.add_child(h.lab(no, 16, Look.CINNABAR))

func part(r: Dictionary, into: Control) -> void:
	var k := Wares.ware(g, r)
	into.add_child(h.section("Spirit goods 灵品"))
	into.add_child(h.lab("%s make %d pieces: %s" % [Sim.cost_text(DaoLore.LING[k]["in"]), DaoLore.LING[k].out, Ling.name_of(k).to_lower()], 16, Look.MUTED))
	into.add_child(h.lab(Ling.does(k, 1) + ".", 16, Look.GOLD))
	_switch(r, into)

func _ling(k: String) -> void:
	var v := h._modal(Ling.name_of(k), DaoLore.LING[k].how + ".", true)
	for q in 5:
		var n: int = g.dao.have[k][q]
		v.add_child(h.row([h.lab("%s, %d" % [Wares.quality(q), n], 17, Look.TEXT if n else Look.MUTED, true), h.lab("%.1f" % Ling.price(g, k, q), 17, Look.GOLD, true, false)], 10))
		v.add_child(h.lab(Ling.does(k, q) + ".", 16, Look.MUTED))
	v.add_child(h.chip("Use it wherever it helps", g.dao.use[k], func() -> void:
		g.dao.use[k] = not g.dao.use[k]
		h.main.save()
		_ling(k)))
	var low := range(5).filter(func(q: int) -> bool: return g.dao.have[k][q] > 0)
	if low: v.add_child(h.btn("Sell one, %s, for %.1f" % [Wares.quality(low[0]).to_lower(), Ling.price(g, k, low[0])], func() -> void:
		Ling.sell(g, k, low[0])
		h.main.sfx.play("good")
		h.main.save()
		_ling(k)))
	if low: v.add_child(h.lab("Wandering cultivators buy it at the gate. Every further piece brings less, until some days have gone by.", 16, Look.MUTED))
	v.add_child(h.btn("Close", _close, true))

func _close() -> void:
	h.close_modal()
	h._rebuild(_from._sig())

# --- cause and debt ---

func deeds(from: RefCounted) -> void:
	_from = from
	h.hint("deeds", "Heaven looks at whoever reaches for the next realm, and at everybody who stands behind them. What we did with our wealth is weighed there.")
	h.body.add_child(h.section("What weighs on every breakthrough and tribulation"))
	var me := Myself.of(g)
	var who: Dictionary = me if me else g.disciples[0] if g.disciples else {}
	var why := Reckon.weighed(g, who) if who else []
	if why: h.body.add_child(h.reasons(why, true))
	else: h.body.add_child(h.lab("Nothing speaks for us, and nothing against us.", 16, Look.MUTED))
	h.body.add_child(h.lab("Virtue lightens it. Hoarding rice or herbs until they are dear makes it heavy, and so does a heart oath that was broken. Hunger is forgotten slowly.", 16, Look.MUTED))
	var s: Dictionary = g.dao.sworn
	if s:
		h.body.add_child(h.lab("The master swore to pay %s, and did not." % MartLore.HOUSES[s.house].name, 17, Look.CINNABAR, true))
		var b := h.btn("Pay %d, and be free" % s.owe if g.stock.spirit >= s.owe else "Not enough spirit stones", func() -> void:
			if Reckon.atone(g):
				h.main.sfx.play("good")
				_again(), true)
		b.disabled = g.stock.spirit < s.owe
		h.body.add_child(b)
	if g.dao.broken: h.body.add_child(h.section("Who broke an oath to us"))
	for x: Dictionary in g.dao.broken: h.body.add_child(h.lab("%s, %d spirit stones. At their next breakthrough the oath will be waiting." % [x.who, x.sum], 16))
	h.body.add_child(h.section("The breath of the vault"))
	if g.dao.seat:
		h.body.add_child(h.lab("With %d spirit stones in it, every hall within %d steps gathers %d%% more Qi." % [g.stock.spirit, Reckon.REACH, mini(15, int(sqrt(maxf(0, g.stock.spirit)) * 0.7))], 16, Look.GOLD))
		h.body.add_child(h.lab("Raiders come sooner: everybody knows what lies here" if Reckon.lure(g) < 1 else "With 400 stones or more, raiders come sooner", 16, Look.CINNABAR if Reckon.lure(g) < 1 else Look.MUTED))
	else: h.body.add_child(h.lab("Many stones in one place breathe. A spirit vault near the meditation halls helps everybody in them.", 16, Look.MUTED))
	if g.dao.log: h.body.add_child(h.section("What heaven has seen"))
	for x: Array in g.dao.log.slice(0, 6): h.body.add_child(h.row([h.lab("Day %d" % (int(x[0] / Data.DAY) + 1), 16, Look.GOLD, true, false), h.lab(x[1], 16)], 10))
	_dust()

## Stones for heaven, chosen before a tribulation begins.
func offer(into: Control, again: Callable) -> void:
	into.add_child(h.lab("Stones for the altar 破财消灾. They burn with the first strike.", 16, Look.MUTED))
	into.add_child(h.flow(range(4).map(func(i: int) -> Button:
		var c := h.chip("No stones" if i == 0 else "Burn %d" % DaoLore.OFFER[i][0], g.dao.offer == i, func() -> void:
			g.dao.offer = i
			h.main.sfx.play("tap")
			again.call())
		c.disabled = g.stock.spirit < DaoLore.OFFER[i][0]
		return c)))

# --- red dust ---

func _dust() -> void:
	h.body.add_child(h.section("Red dust 红尘"))
	h.hint("dust", "Whoever minds a counter, keeps the vault or travels with a caravan learns how the world talks. They bargain better, and find it harder to sit still. It falls away again when they stop.")
	var all := Person.everyone(g).filter(func(d: Dictionary) -> bool: return d.get("dust", 0.0) >= 1 or d.get("barter", 0))
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.get("barter", 0) * 1000 + a.get("dust", 0.0) > b.get("barter", 0) * 1000 + b.get("dust", 0.0))
	if all.is_empty(): h.body.add_child(h.lab("Nobody here has any dust on their shoes.", 16, Look.MUTED))
	for d: Dictionary in all.slice(0, 20):
		h.body.add_child(h._card(h.row([Portrait.make(d, 48), h.col(rows(d), 0)], 10), func() -> void: h.open_disciple(d.id)))
	h.body.add_child(h.section("Trade as a Way 以商入道"))
	h.body.add_child(h.lab("Sometimes somebody with much dust on them comes and says that the abacus and the breath have become one sound. If you let them, the dust will carry them instead of holding them back.", 16, Look.MUTED))
	for x: Array in DaoLore.WAY: h.body.add_child(h.lab("%s: %s" % [x[0], x[2]], 16))

func rows(d: Dictionary) -> Array:
	var out := [h.lab(Lives.short(d), 17, Look.TEXT, true)]
	var n := Reckon.way(d)
	if n:
		out.append(h.lab(DaoLore.WAY[n - 1][0], 16, Look.GOLD))
		out.append(h.lab("Qi %+d%%, breakthrough %+d%%" % [n * 5, n * 3], 16, Look.MALACHITE))
	else:
		out.append(h.lab("%s, %d of 100" % [Reckon.dust_text(d), roundi(d.get("dust", 0.0))], 16, Look.GOLD))
		if int(d.get("dust", 0.0) * 0.12): out.append(h.lab("Qi %+d%%, breakthrough %+d%%" % [-int(d.dust * 0.2), -int(d.dust * 0.12)], 16, Look.CINNABAR))
	return out
