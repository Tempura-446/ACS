class_name ConcordPage
extends RefCounted
## The wide world 天下大势: the assembly, the great veins, leagues, small sects, the mortal court, and who lives in our guest court.

var h: Hud
var g: Dictionary:
	get: return h.g
var tab := "Assembly"

const TABS := ["Assembly", "Veins", "Leagues", "Small sects", "Throne", "Guests"]

func show(to := "") -> void:
	if to: tab = to
	h.close_modal()
	h._tall = true
	h._open_sheet("concord", "The wide world 天下大势", _key, _body)

func _key() -> String:
	var c: Dictionary = g.concord
	return str([tab, Concord.open(g), c.chair, c.marks, c.doom, int(c.blame / 5), Concord.days(g, c.next), c.truce > g.time, c.leagues.map(func(l: Dictionary) -> Array: return [l.name, l.of]), c.small.values().map(func(s: Dictionary) -> Array: return [s.lord, int(s.trust), int(s.warm), s.gift]),
		c.veins.keys().map(func(id: int) -> Array: return [Region.site(g, id).owner, c.veins[id].share]), g.throne.house, int(g.throne.favour), int(g.throne.mandate), g.envoys.list.map(func(x: Dictionary) -> Array: return [x.id, x.known]), g.stock.spirit >= 10, Envoys.grade(g)])

func _body() -> void:
	h.hint("concord", "What others own, whom they serve and how they vote. All of it can be won without a sword, and all of it can be lost without one.")
	if not Concord.open(g):
		h.body.add_child(h.lab("The world has not noticed us yet. It will after this: %s." % Goals.LIST[Concord.OPEN - 1][0], 17, Look.MUTED))
		return
	if g.concord.doom: _doom()
	h.body.add_child(h.flow(TABS.map(func(t: String) -> Button: return h.chip(t, tab == t, func() -> void: show(t)))))
	match tab:
		"Assembly": _assembly()
		"Veins": _veins()
		"Leagues": _leagues()
		"Small sects": _small()
		"Throne": _court()
		"Guests": _guests()

func _say(text: String, tone := "", size := 16) -> void:
	h.body.add_child(h.lab(text, size, Look.tone(tone) if tone else Look.MUTED))

## A button, and below it what is in the way when it cannot be pressed.
func _do(text: String, no: String, what: Callable, main := false) -> Control:
	var b := h.btn(text, func() -> void:
		if what.call(): h.main.sfx.play("good")
		h.main.save()
		show(), main)
	b.disabled = no != ""
	return h.col([b, h.lab(no + ".", 15, Look.MUTED)], 2) if no else b

func _doom() -> void:
	var c: Dictionary = g.concord
	_say("Condemned three times. In %d days all sects together will seal this mountain." % Concord.days(g, c.doom), "bad", 18)
	var n := Concord.ransom(g)
	h.body.add_child(_do("Kneel, and pay %d spirit stones" % n, "" if g.stock.spirit >= n else "Needs %d spirit stones" % n, func() -> bool: return Concord.kneel(g), true))
	_say("Or beat them back when they come. Either way one condemnation is lifted.")

func _assembly() -> void:
	var c: Dictionary = g.concord
	h.body.add_child(h.section("The assembly of all sects 万宗大会"))
	if not Concord.met_open(g): _say("We are not asked yet. We will be after this: %s." % Goals.LIST[Concord.MEET_GOAL - 1][0])
	elif c.next: h.body.add_child(h.lab("It sits in %d days." % Concord.days(g, c.next), 18, Look.GOLD, true))
	_say("Three matters are laid on the table, and everyone votes. A quiet word can turn one sect, and the ring another. At the end somebody is chosen to lead them all.")
	h.body.add_child(h.row([h.lab("Head of all sects", 17, Look.TEXT, true), h.lab(("Nobody" if not c.chair else (g.sect if c.chair == "us" else Sects.ALL[c.chair].name)), 17, Look.GOLD, true, false)]))
	if c.chairs: _say("We have led them %d of %d times. After the third, nobody will remember that it was ever otherwise." % [mini(c.chairs, Concord.CROWN), Concord.CROWN], "good")
	if c.truce > g.time: _say("The truce of the assembly holds for %d more days." % Concord.days(g, c.truce), "good")
	if c.roads > g.time: _say("Trade brings a tenth more for %d more days." % Concord.days(g, c.roads), "good")
	h.body.add_child(h.section("Votes"))
	h.body.add_child(h.row([h.lab(g.sect, 17, Look.GOLD, true), h.lab(str(Concord.voices(g, "us")), 17, Look.GOLD, true, false)]))
	for id: String in g.sects: h.body.add_child(h.row([h.lab(Sects.ALL[id].name, 17), h.lab(str(Concord.voices(g, id)), 17, Look.TEXT, true, false)]))
	_say("One each. One more for every two small sects, for leading all sects, and for a great name.")
	h.body.add_child(h.section("What is said about us"))
	h.body.add_child(h.lab(Concord.blame_text(g) + ".", 17, Look.tone("bad" if c.blame >= 30 else "good")))
	for n: Array in c.last: h.body.add_child(h.row([h.lab(n[0], 16, Look.MUTED), h.lab("%+d" % n[1], 16, Look.tone("bad"), true, false)]))
	if c.marks: _say("Condemned %d of 3 times. At the third, the sect is dissolved." % c.marks, "bad", 17)

## A picture if somebody has made one, or one carved character.
func _seal(slot: String, sign: String, el: String, px: int, lit: bool) -> Control:
	var made := Pictures.find(slot, Vector2i(96, 96))
	return ItemArt.make(made, px, Look.GOLD if lit else Look.MUTED, Look.EL[el]) if made else SignSeal.make(sign, el, px, lit, slot == "seals/throne")

func _veins() -> void:
	h.body.add_child(h.section("The great veins 灵脉"))
	_say("Whoever holds one gathers Qi faster, most of all those of its element, and earns 2 spirit stones a day. Half of a vein is half as good, and makes a friend.")
	for id: int in g.concord.veins:
		var v: Dictionary = g.concord.veins[id]
		var s := Region.site(g, id)
		var who: String = "Nobody holds it" if not s.owner else ("It is ours" if s.owner == "us" else "The %s holds it" % Sects.ALL[s.owner].name)
		if s.owner == "us" and v.share: who = "It is ours, and half of it goes to the %s" % Sects.ALL[v.share].name
		elif v.share == "us": who += ", and half of it comes to us"
		var inner := [h.lab(Concord.vein_name(g, id) if Zh.on else "%s %s" % [Concord.vein_name(g, id), Concord.VEINS[v.el][0]], 19, Look.EL[v.el], true), h.lab("%s. %s." % [s.name if s.known else "Somewhere out in the mist", who], 16)]
		if s.owner not in ["", "us"] and v.share != "us":
			var no := Concord.share_problem(g, id)
			inner.append(_do("Ask for half, %d spirit stones: %d%%" % [Concord.SHARE_COST, Concord.share_odds(g, id)], no, func() -> bool: return Concord.ask_share(g, id)))
		h.body.add_child(h._card(h.row([_seal("veins/" + v.el, Concord.VEINS[v.el][0][0], v.el, 52, Concord.part(g, id) > 0), h.col(inner, 4)], 12), func() -> void:
			h._site = id if s.known else -1
			h.show_world()))

func _leagues() -> void:
	h.body.add_child(h.section("Leagues 联盟"))
	_say("Those who sit in one league vote as friends, and its head sends two fighters when we are attacked. Dues are %d spirit stones every ten days." % Concord.DUES)
	var mine := Concord.league_of(g, "us")
	for l: Dictionary in g.concord.leagues:
		var names: Array = l.of.map(func(x: String) -> String: return g.sect if x == "us" else Sects.ALL[x].name)
		var inner := [h.lab(l.name if Zh.on else "%s %s" % [l.name, l.han], 19, Look.GOLD, true), h.lab("Head: %s." % (g.sect if l.head == "us" else Sects.ALL[l.head].name), 16), h.lab("Members: %s." % ", ".join(names), 16, Look.MUTED)]
		if l == mine: inner.append(h.btn("Leave the league", func() -> void: h._confirm("Leave the league?", "Relations with every member -8.", "Leave", func() -> void:
			Concord.leave(g)
			h.main.save()
			show())))
		else: inner.append(_do("Take a seat", Concord.join_problem(g, l), func() -> bool: return Concord.join(g, l), true))
		h.body.add_child(h.col(inner, 4))
	if g.concord.leagues.is_empty(): _say("There is no league at the moment.")
	if mine.is_empty() and g.concord.leagues.size() < Concord.LEAGUES.size(): h.body.add_child(_do("Found a league of our own", Concord.found_problem(g), func() -> bool: return Concord.found(g)))

func _small() -> void:
	h.body.add_child(h.section("Small sects 附庸"))
	_say("They serve somebody, and send tribute every five days. %d of %d serve us." % [Concord.serving(g).size(), Concord.most(g)])
	for k: String in Concord.SMALL:
		var x: Dictionary = Concord.SMALL[k]
		var s: Dictionary = g.concord.small[k]
		var ours: bool = s.lord == "us"
		var inner := [h.lab(x.name if Zh.on else "%s %s" % [x.name, x.han], 19, Look.GOLD if ours else Look.TEXT, true), h.lab(x.text + ".", 16, Look.MUTED),
			h.lab("They serve us. Trust %d. Tribute: %s." % [int(s.trust), Sim.cost_text(Concord.tribute(g, k))] if ours else ("They serve nobody." if not s.lord else "They serve the %s." % Sects.ALL[s.lord].name) + " They like us: %d of %d." % [int(s.warm), Concord.needs(g, k)], 16),
			h.bar(func() -> float: return (s.trust if s.lord == "us" else s.warm) / 100.0, Look.MALACHITE if ours else Look.GOLD, 8)]
		var acts := [_do("Send a gift, %s" % Sim.cost_text(Concord.GIFT), Concord.gift_problem(g, k), func() -> bool: return Concord.gift(g, k))]
		if ours: acts.append(h.btn("Let them go", func() -> void: h._confirm("Let them go?", "They will serve nobody, and send us nothing.", "Let them go", func() -> void:
			Concord.release(g, k)
			h.main.save()
			show())))
		elif s.warm >= Concord.needs(g, k): acts.append(_do("Take them under our wing", Concord.take_problem(g, k), func() -> bool: return Concord.take(g, k), true))
		inner.append(h.flow(acts))
		h.body.add_child(h.row([_seal("seals/" + k, x.han[0], "earth", 52, ours), h.col(inner, 4)], 12))

func _court() -> void:
	var t: Dictionary = g.throne
	h.body.add_child(h.section("The mortal court 朝廷"))
	h.body.add_child(h.row([_seal("seals/throne", Throne.HOUSES[t.house][1], "fire" if t.mandate < 20 else "metal", 60, t.mandate >= 20), h.col([h.lab(Throne.house(g), 21, Look.GOLD, true), h.lab(Throne.TEMPERS[t.temper].name + ".", 16), h.lab(Throne.TEMPERS[t.temper].text + ".", 16, Look.MUTED)], 3)], 12))
	h.body.add_child(h.lab("Mandate of heaven 天命: %s." % Throne.mandate_word(g), 17))
	h.body.add_child(h.bar(func() -> float: return g.throne.mandate / 100.0, Look.CINNABAR if t.mandate < 20 else Look.GOLD, 10))
	h.body.add_child(h.lab("What it thinks of us: %s, %+d." % [Throne.word(g), int(t.favour)], 17, Look.signed_color(t.favour)))
	_say("The collector comes in %d days and will want about %d spirit stones." % [Concord.days(g, t.tax), Throne.tax(g)] if t.tax else "The court has not found the way up yet.")
	_say("From a favour of 60 we are teacher of the realm: trade brings 8% more, and taxes are lower. At -60 it condemns us before the world.")
	if t.chaos > g.time: _say("There is chaos in the land. Trade brings an eighth less for %d more days." % Concord.days(g, t.chaos), "bad")

func _guests() -> void:
	h.body.add_child(h.section("The guest court 迎客院"))
	if not Envoys.grade(g):
		_say("We have nowhere to put a guest. With a guest court envoys stay with us, and a sect can send a hostage in place of a promise.")
		return
	_say("%d of %d rooms are taken. An envoy warms their sect to us day by day. A spy looks exactly like an envoy." % [g.envoys.list.size(), Envoys.places(g)])
	for x: Dictionary in g.envoys.list:
		h.body.add_child(h.row([Portrait.make(Sects.leader(x.sect).merged({"look": x.look, "stage": 2}, true), 60), h.col([h.lab(x.name, 18, Look.GOLD, true), h.lab("%s of the %s, for %d more days" % [Envoys.word(x), Sects.ALL[x.sect].name, Concord.days(g, x.until)], 16, Look.MUTED),
			h.btn("Send them home", func() -> void:
				Envoys.send_home(g, x.id)
				h.main.save()
				show())], 3)], 10))
	h.body.add_child(h.section("Hostages 质子"))
	_say("One of theirs lives with us for %d days, and their sect leaves us in peace meanwhile. It costs %s." % [Envoys.HELD, Sim.cost_text(Envoys.TREATY)])
	if g.envoys.list.size() >= Envoys.places(g): return _say("Every room of the guest court is taken.")
	for id: String in g.sects:
		h.body.add_child(h.row([h.lab("%s %+d" % [Sects.ALL[id].name, int(g.sects[id].rel)], 17, Look.signed_color(g.sects[id].rel), true), _do("Ask for a hostage", Envoys.treaty_problem(g, id), func() -> bool: return Envoys.treaty(g, id))]))

## The third time we are chosen to lead them all.
func crown() -> void:
	g.concord.crown = "seen"
	var v := h._modal("Head of all sects 万宗盟主", "On day %d the assembly did not even count the hands. For the third time %s sits at the head of the long table, and nobody can say when the last war was. Not one gate had to be broken for it." % [int(g.time / Data.DAY) + 1, g.sect])
	h.main.sfx.play("gong")
	v.add_child(h.btn("Go on", h.close_modal, true))

## What a place on the map says when a great vein runs under it.
func place(into: VBoxContainer, id: int) -> void:
	if not Concord.open(g) or not g.concord.veins.has(id): return
	into.add_child(h.lab("%s %s runs under this place, and every sect wants it." % [Concord.vein_name(g, id), Concord.VEINS[g.concord.veins[id].el][0]], 16, Look.EL[g.concord.veins[id].el]))
	into.add_child(h.btn("The great veins", func() -> void:
		h.close_modal()
		show("Veins")))
