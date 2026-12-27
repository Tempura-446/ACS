class_name MyselfPage
extends RefCounted
## The master as somebody one can send about: how they are, what they do all day, closed doors, and what their own hands can do.

var h: Hud
var g: Dictionary:
	get: return h.g
var _days: int = Myself.SHUT[0]
var _seal := -1

func sig() -> Array:
	var d := Myself.of(g)
	return [d.get("stage", 0), d.get("law", ""), d.get("downed", false), g.me.get("order", ""), Myself.shut_problem(g), g.own.won, g.own.lost, _days, _seal]

## On the page about the master: a short look at the body, and the way to the whole sheet.
func card() -> void:
	var d := Myself.of(g)
	if d.is_empty(): return
	var body := h.body
	body.add_child(h.section("Your own cultivation"))
	var c := h.col([h.row([h.lab(Cultivation.title(d), 18, Look.GOLD, true), h.lab("Might %d" % Person.might(d), 16, Look.TEXT, true, false)]),
		h.live(h.lab("", 16, Look.MUTED), "text", func() -> String: return Brain.describe(d, g) if g.disciples.has(d) else "Away from home"),
		h.row([h.lab("Health", 15, Look.MUTED, false, false), h.bar(func() -> float: return d.hp / Person.max_hp(d), Look.CINNABAR, 8)], 6),
		h.row([h.lab("Qi", 15, Look.MUTED, false, false), h.bar(func() -> float: return d.qi / Cultivation.need(d) if Cultivation.grows(g, d) else 1.0, Look.GOLD, 8)], 6)], 3)
	if g.disciples.has(d): body.add_child(h._card(c, func() -> void:
		h._tab = "Daily life"
		h.open_disciple(d.id)))
	else: body.add_child(c)
	if g.own.won + g.own.lost: body.add_child(h.lab("Called out by name: won %d, lost %d." % [g.own.won, g.own.lost], 16, Look.MUTED))

## The master's page in place of the one where one talks to people.
func orders(d: Dictionary) -> void:
	var body := h.body
	if Myself.shut(g):
		var s: Dictionary = g.me.shut
		body.add_child(h.section("Behind closed doors 闭关"))
		body.add_child(h.lab("%d days left. %s keeps the seal." % [maxi(1, ceili((s.until - g.time) / float(Data.DAY))), Person.any(g, s.deputy).get("name", "Nobody")], 17))
		for l: Dictionary in s.letters.slice(0, 5): body.add_child(h.lab("%s: %s" % [l.title, l.did], 16, Look.MUTED))
		body.add_child(h.btn("Open the doors", func() -> void: Myself.open_doors(g), true))
		return
	body.add_child(h.section("How you spend your days"))
	var now: String = g.me.get("order", "")
	body.add_child(h.flow(Myself.ORDERS.keys().map(func(k: String) -> Control: return h.chip(Myself.ORDERS[k][0], now == k, func() -> void: Myself.order(g, k)))))
	body.add_child(h.lab(Myself.ORDERS[now][1], 16, Look.MUTED))
	body.add_child(h.section("Closed doors 闭关"))
	body.add_child(h.lab("Qi gathers %d%% faster, and you see nobody. Whoever keeps the seal answers for you. A raid opens the doors." % Myself.DEEP, 16, Look.MUTED))
	var no := Myself.shut_problem(g)
	if no == "":
		body.add_child(h.flow(Myself.SHUT.map(func(n: int) -> Control: return h.chip("%d days" % n, _days == n, func() -> void: _days = n))))
		var them := Roam.deputies(g, [d.id]).slice(0, 4)
		if not them.any(func(o: Dictionary) -> bool: return o.id == _seal): _seal = them[0].id
		body.add_child(h.lab("Who keeps the seal", 16, Look.MUTED))
		body.add_child(h.flow(them.map(func(o: Dictionary) -> Control: return h.chip(o.name, o.id == _seal, func() -> void: _seal = o.id))))
	var b := h.btn("Close the doors" if no == "" else no, func() -> void: Myself.close_doors(g, _days, _seal), true)
	b.disabled = no != ""
	body.add_child(b)
	body.add_child(h.lab("To teach, heal or spar with somebody yourself, open their page and choose Talk.", 16, Look.MUTED))

## On a disciple's page: what the master can do for them in person.
func hands(d: Dictionary) -> void:
	h.body.add_child(h.section("With your own hands 亲自"))
	var free := ""
	for k: String in Myself.HANDS:
		var no := Myself.hand_problem(g, k, d)
		var b := h.btn(Myself.HANDS[k].name, func() -> void:
			if Myself.lend(g, k, d): h.toast("You set out to find %s." % Lives.short(d), "info"))
		b.disabled = no != ""
		h.body.add_child(b)
		var say: String = no if no else Myself.HANDS[k].desc
		if say != free: h.body.add_child(h.lab(say, 16, Look.MUTED))
		free = say
