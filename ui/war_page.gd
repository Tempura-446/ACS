class_name WarPage
extends RefCounted
## Preparing a march on another sect's mountain, and how a war is going.

var h: Hud
var g: Dictionary:
	get: return h.g
var _who: Array = []
var _id := ""

## Who is ahead, in words.
func standing() -> String:
	var v: int = int(g.feud.score)
	return "we are ahead" if v > 0 else ("they are ahead" if v < 0 else "nobody is ahead")

## What the World page says about war, below everything else known about a sect.
func panel(into: VBoxContainer, id: String) -> void:
	if War.bowed(g, id) and not g.sects[id].has("branch"): into.add_child(h.lab("They bow to us, and pay %d spirit stones every four days while we are clearly stronger." % Campaign.due(g.sects[id]), 17, Look.tone("good"), true))
	var held := War.captives(g, id)
	if held:
		into.add_child(h.lab("%s held here, for %d days more. Then they are sent home, and will not have enjoyed it." % [Region.names(held.party), maxi(1, ceili((held.at - g.time) / float(Data.DAY)))], 17, Look.tone("bad"), true))
		var price := War.ransom(g, held)
		var b := h.btn("Pay %d spirit stones for them" % price, func() -> void:
			if War.buy_back(g, id): h.main.sfx.play("good")
			h._site_panel(), true)
		b.disabled = g.stock.spirit < price
		into.add_child(b)
	if War.foe(g) == id:
		into.add_child(h.section("At war, day %d" % (int((g.time - g.feud.since) / Data.DAY) + 1)))
		into.add_child(h.lab("%s. Whoever wins twice more than they lose can name terms, and so can whoever takes the other's gate." % (standing()[0].to_upper() + standing().substr(1)), 16))
		var fee := War.peace_price(g)
		var b := h.btn("Offer peace for %d spirit stones" % fee, func() -> void:
			if War.offer(g): h.main.sfx.play("good")
			h._site_panel())
		b.disabled = g.stock.spirit < fee or War.marching(g)
		into.add_child(b)
	var no := War.barred(g, id)
	var go := h.btn("March with a small party" if not no else no, func() -> void: show(id))
	go.disabled = no != ""
	into.add_child(go)

func show(id: String) -> void:
	h.close_modal()
	_id = id
	_who = _who.filter(func(x: int) -> bool: return not Person.find(g, x).is_empty())
	h._tall = true
	h._open_sheet("war", "The %s" % Sects.ALL[id].name, func() -> String: return str([_who, g.battle.choose, War.problem(g, _who, id), g.feud.size(), g.disciples.size()]), _body)

func _body() -> void:
	var id := _id
	var st: Dictionary = g.sects[id]
	var who := War.party(g, _who)
	h.hint("march", "Up to six go. The valley waits while they fight on the mountain, but not while they walk.")
	var why := War.cause(g, id)
	if War.foe(g) != id:
		h.body.add_child(h.lab("%s. Nobody will blame us for this war." % why if why else "We have no reason that others would accept. Their friends and everyone who does not hate them will like us 7 less, and our name for virtue suffers.", 17, Look.tone("good" if why else "bad"), true))
	h.body.add_child(h.lab("With their old friends called in, they can put %d in our way." % War.defence(g, id) + (" This party: %d. %s." % [Region.might(who), War.forecast(g, who, id)] if who else ""), 18, Look.TEXT, true))
	var most := Battle.usual(g, id)
	if most: h.body.add_child(h.lab("They have seen our %s, and may drill the answer to it." % Battle.FORMS[most].name, 16, Look.GOLD))
	var came: Dictionary = st.get("came", {})
	for k: String in came: if came[k] >= 0.9: h.body.add_child(h.lab("The last time we came by %s. They will be watching it." % War.WAYS[k][2], 16, Look.GOLD))
	var el: String = Sects.ALL[id].el
	h.body.add_child(h.lab(Elements.text(el), 16, Look.EL[el]))
	var friends := War.friends(g, id)
	if friends: h.body.add_child(h.lab("With us: two fighters each from the %s." % " and the ".join(friends.map(func(o: String) -> String: return Sects.ALL[o].name)), 16, Look.tone("good")))
	h.body.add_child(h.section("Who goes, %d of %d" % [who.size(), War.PARTY]))
	var all: Array = g.disciples.duplicate()
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Person.might(a) > Person.might(b))
	for d: Dictionary in all: _one(d, el)
	h.body.add_child(h.section("Formation"))
	h.body.add_child(h.flow([h.chip("They choose", g.battle.choose == "", func() -> void: g.battle.choose = "")] + g.battle.known.keys().map(func(k: String) -> Button: return h.chip("%s %s" % [Battle.FORMS[k].name.get_slice(" ", 0), Battle.FORMS[k].han], g.battle.choose == k, func() -> void: g.battle.choose = k))))
	h.body.add_child(h.section("Provisions"))
	h.body.add_child(h.cost_row(War.cost(maxi(3, who.size()))))
	h.body.add_child(h.lab("%d hours on the road. Which way up the mountain is decided at its foot, when the scouts have looked." % (Region.road(War.seat(g, id), who, g)), 16, Look.MUTED))
	if g.raid_warned: h.body.add_child(h.lab("Attackers are a day away from our own valley.", 17, Look.tone("bad"), true))
	var no := War.problem(g, _who, id)
	var b := h.btn("March" if War.foe(g) == id else "Declare war and march", func() -> void:
		if not War.march(g, _who, id): return
		_who = []
		h.main.sfx.play("gong", 0.9, -4)
		h.main.save()
		h.close_sheet(), true) if not no else h.btn(no, func() -> void: pass)
	b.disabled = no != ""
	h.body.add_child(b)

func _one(d: Dictionary, el: String) -> void:
	var no := Region.can_go(d)
	var on: bool = _who.has(d.id)
	var fits := Elements.standing(d, el)
	var note := "Strength %d" % Person.might(d) + (", well matched" if fits > 0.01 else (", badly matched" if fits < -0.01 else ""))
	var c := h.chip("Goes" if on else "Stays", on, func() -> void:
		if on: _who.erase(d.id)
		elif _who.size() < War.PARTY: _who.append(d.id))
	c.custom_minimum_size.x = 96
	c.size_flags_horizontal = Control.SIZE_SHRINK_END
	c.disabled = no != ""
	h.body.add_child(h.row([Portrait.make(d, 44), h.col([h.lab(Lives.short(d), 17, Look.TEXT, true), h.lab(note if not no else no, 16, Look.tone("good") if fits > 0.01 and not no else Look.MUTED)], 0), c], 10))
