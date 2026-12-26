class_name TownPage
extends RefCounted
## At a shop counter: what they have, what they would take, and how far they will come down.

var h: Hud
var g: Dictionary:
	get: return h.g
var _tab := "Buy"

func open() -> void:
	var p := Town.here(g)
	var role: String = g.event.role
	var v := h._modal("%s %s" % [Town.ROLES[role].name, Town.ROLES[role].han], "")
	v.add_child(h.row([Portrait.make(p.person, 92), h.col([h.lab(p.person.name, 19, Look.TEXT, true), h.lab(Town.regard_text(p), 17, Look.tone("good") if p.regard >= 20 else (Look.tone("bad") if p.regard < -8 else Look.MUTED)), h.lab(_prices(p), 16, Look.MUTED)], 2)], 10))
	v.add_child(h.lab(g.event.said, 17))
	v.add_child(h.row([h.lab("What we carry", 16, Look.MUTED), Icon.make("spirit", 22), h.lab(str(Roam.purse(g)), 19, Look.GOLD, true, false)], 6))
	v.add_child(h.row(["Buy", "Sell", "Haggle"].map(func(t: String) -> Button:
		var c := h.chip(t, _tab == t, func() -> void:
			_tab = t
			open())
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		return c), 6))
	match _tab:
		"Buy": _buy(v, p)
		"Sell": _sell(v)
		_: _haggle(v, p)
	v.add_child(h.btn("Go back out", func() -> void:
		Town.act(g, "stay")
		_tab = "Buy"
		h.close_modal()
		h.main.save()))

func _prices(p: Dictionary) -> String:
	var n := roundi((Town.rate(p) * (1 - Town.cut(g, p)) - 1) * 100)
	return "Ordinary prices" if absi(n) < 3 else ("%d%% cheaper for us" % -n if n < 0 else "%d%% dearer for us" % n)

## The sheet is built anew after every deal, unless they have thrown us out.
func _again() -> void:
	h.main.sfx.play("tap")
	if g.event.get("id", "") == "town": open()
	else: h.close_modal()

func _line(name: String, note: String, price: int, no: String, cb: Callable, pic: Control, ink := Look.TEXT) -> Control:
	var bad := no != ""
	var c := h._card(h.row([pic, h.col([h.lab(name, 18, Look.MUTED if bad else ink, true), h.lab(no if bad else note, 15, Look.MUTED)], 0), Icon.make("spirit", 20), h.lab(str(price), 19, Look.MUTED if bad else Look.GOLD, true, false)], 6), func() -> void:
		if not bad: cb.call())
	if bad: c.modulate.a = 0.65
	return c

func _buy(v: VBoxContainer, p: Dictionary) -> void:
	if p.stock.is_empty(): v.add_child(h.lab("The shelves are empty. New goods come every four days.", 16, Look.MUTED))
	for i: int in p.stock.size():
		var o: Dictionary = p.stock[i]
		v.add_child(_line(Town.good_name(o), Town.good_text(g, o), Town.price(g, p, o), Town.buy_problem(g, p, o), func() -> void:
			if Town.buy(g, i): h.main.sfx.play("good")
			_again(), ItemArt.good(g, o), Look.item(o.item) if o.k == "item" else Look.TEXT))

func _sell(v: VBoxContainer) -> void:
	var all := Town.sells(g)
	if all.is_empty(): v.add_child(h.lab("We carry nothing that they would want.", 16, Look.MUTED))
	for i: int in all.size():
		var o: Dictionary = all[i]
		v.add_child(_line(Town.good_name(o), "We carry %d" % Roam.trip(g).loot.get(o.what, 0) if o.k == "res" else Items.full_tier(o.item), o.price, "", func() -> void:
			if Town.sell(g, i): h.main.sfx.play("good")
			_again(), ItemArt.good(g, o), Look.item(o.item) if o.k == "item" else Look.TEXT))

func _haggle(v: VBoxContainer, p: Dictionary) -> void:
	if g.time - p.cut_at < Data.DAY:
		v.add_child(h.lab("They have come down by %d%% until tomorrow." % roundi(p.cut * 100) if p.cut else "Not again today.", 17, Look.MUTED))
		return
	v.add_child(h.lab("Once a day. %s does the talking. Whoever is pushed too hard remembers it." % Lives.short(Town._tongue(g)), 16, Look.MUTED))
	for i: int in Town.PUSH.size():
		v.add_child(h._card(h.col([h.lab(Town.PUSH[i][0], 18, Look.TEXT, true), h.lab("%d%%. Everything %d%% cheaper until tomorrow" % [Town.push_odds(g, p, i), roundi(Town.PUSH[i][1] * 100)], 16, Look.MUTED)], 0), func() -> void:
			if Town.haggle(g, i): h.main.sfx.play("good")
			_again()))
