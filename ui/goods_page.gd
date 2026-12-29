class_name GoodsPage
extends RefCounted
## Goods on the way 物流: where people's hours go, which workshop waits for its material, storehouses and ox carts.

var h: Hud
var g: Dictionary:
	get: return h.g

const FOR := {"sleep": "To bed", "eat": "To the kitchen", "gather": "To the trees and rocks", "haul": "Carrying things home", "port": "Fetching heaps", "farm": "To the fields", "cook": "To the kitchen", "build": "To the building sites", "meditate": "To the halls"}

func show() -> void:
	h.close_modal()
	h._open_sheet("goods", "Goods on the way 物流", func() -> String: return str([g.goods.carts, Goods.waiting(g) / 10, Goods.depots(g).size(), g.edit_n, g.rooms.size(), int(g.time / Data.HOUR), int(g.stock.wood) / 10, int(g.stock.rice) / 10]), _body)

func _body() -> void:
	h.hint("goods", "Nobody needs an order here. Whoever cuts or harvests something carries it to the nearest store. Short ways between beds, kitchen, stores and work are worth more than many hands.")
	var on_foot := Goods.walking(g)
	h.body.add_child(h.section("Where the hours go"))
	if on_foot.share < 0: h.body.add_child(h.lab("Nobody has counted yet. Ask again tomorrow.", 16, Look.MUTED))
	else:
		h.body.add_child(h.lab("Of ten waking hours, people spend %.1f on their feet, going from one thing to another." % (on_foot.share * 10), 17, Look.tone("good") if on_foot.share < 0.42 else (Look.TEXT if on_foot.share < 0.58 else Look.tone("bad"))))
		for x: Array in on_foot.most.slice(0, 3): h.body.add_child(h.row([h.lab(FOR.get(x[0], "Here and there"), 16, Look.MUTED), h.lab("%d%%" % roundi(x[1] * 100), 16, Look.TEXT, true, false)]))
	h.body.add_child(h.section("Workshops"))
	var them: Array = g.rooms.filter(func(r: Dictionary) -> bool: return r.done and r.type in Goods.NEEDY)
	if them.is_empty(): h.body.add_child(h.lab("No workshop yet.", 16, Look.MUTED))
	them.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Goods.at_hand(g, a) < Goods.at_hand(g, b))
	for r: Dictionary in them.slice(0, 6):
		h.body.add_child(h._card(h.col([h.lab(Data.ROOMS[r.type].name, 17, Look.TEXT, true), said(r)], 0), func() -> void: h.main.focus_on(Vector2(World.room_rect(r).get_center()))))
	h.body.add_child(h.section("Storehouses 货仓"))
	var n := Goods.depots(g).size()
	h.body.add_child(h.lab("We have %d. Things are set down there instead of being carried home." % n if n else "None yet. Things are set down there instead of being carried home.", 16, Look.MUTED))
	if Goods.suggest(g).x >= 0: h.body.add_child(h.btn("Build one where it helps most", func() -> void: h.start_place(Goods.ROOM), true))
	else: h.body.add_child(h.lab("Everything lies close to a store. Another one would hardly help.", 16, Look.tone("good")))
	h.body.add_child(h.section("Ox carts 牛车"))
	h.body.add_child(h.lab("Far from the stores, but beside a paved way, things are left lying for the cart. One trip saves seven on foot.", 16, Look.MUTED))
	h.body.add_child(h.lab("Carts: %d of %d. Lying out there now: %d. Brought in so far: %d." % [g.goods.carts, Goods.most_carts(g), Goods.waiting(g), g.goods.brought], 16))
	var no := Goods.cart_problem(g)
	var b := h.btn("Buy a cart and an ox, %s" % Sim.cost_text(Goods.CART_COST) if not no else no, func() -> void:
		if Goods.buy_cart(g): h.main.sfx.play("good")
		h._rebuild(h._sheet_sig.call()))
	b.disabled = no != ""
	h.body.add_child(b)

## One line about how near a workshop's material is.
func said(r: Dictionary) -> Label:
	var v := Goods.at_hand(g, r)
	var far := roundi(Goods.steps(g, Roads.door(r)))
	var p := roundi(v * 100 - 100)
	return h.lab("Nearest store: %d steps. Work goes %s." % [far, "%d%% faster" % p if p > 0 else ("%d%% slower" % -p if p < 0 else "at its usual pace")], 15, Look.tone("good") if p > 0 else (Look.tone("bad") if p < 0 else Look.MUTED))
