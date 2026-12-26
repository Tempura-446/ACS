class_name FaithPage
extends RefCounted
## Incense: who receives it, the villages that burn it, what they are asking for, and what enough of it can do.

var h: Hud
var g: Dictionary:
	get: return h.g

func show() -> void:
	h.close_modal()
	h._tall = true
	h._open_sheet("faith", "Incense 香火", func() -> String: return str([g.faith.who, g.faith.prayers, int(g.faith.incense / 2), Faith.villages(g).map(func(s: Dictionary) -> Array: return [s.shrine, int(s.faith / 3)]), g.faith.prayers.map(func(p: Dictionary) -> Array: return [Faith.caster(g, p).size(), _days(p)]), Faith.dream_problem(g) == ""]), _body)

func _body() -> void:
	var them := Faith.villages(g)
	if them.is_empty():
		h.body.add_child(h.lab("No village looks to us yet. Visit one from the World map, and take it under our wing.", 17, Look.MUTED))
		h.body.add_child(h.btn("Open World", func() -> void:
			h._site = -1
			h.show_world(), true))
		return
	var d := Faith.chosen(g)
	h.body.add_child(ShrineView.make(d, them.map(func(s: Dictionary) -> Array: return [s.name, s.shrine, s.faith])))
	if d:
		h.body.add_child(h.row([h.col([h.lab(d.name, 19, Look.TEXT, true), h.lab("Gathers Qi %d%% faster for it, and grows wiser every day" % Faith.qi(g, d), 16, Look.GOLD)], 0), h.btn("Choose another", _choose)], 8))
	else:
		h.body.add_child(h.lab("The smoke rises, and there is nobody there to receive it.", 17, Look.tone("bad")))
		h.body.add_child(h.btn("Choose who receives it", _choose, true))
	for p: Dictionary in g.faith.prayers: _prayer(p)
	h.body.add_child(h.section("Villages under our wing"))
	for s: Dictionary in them:
		h.body.add_child(h.row([h.lab(s.name, 17, Look.TEXT, true), h.lab(Faith.NAMES[s.shrine], 16, Look.MUTED, false, false)]))
		h.body.add_child(h.row([h.bar(func() -> float: return s.faith / 100.0, Look.GOLD, 10), h.live(h.lab("", 16, Look.TEXT, true, false), "text", func() -> String: return str(int(s.faith)))]))
	h.hint("faith", "Faith grows by itself, faster on land we hold, and with every prayer that is answered. A prayer left waiting costs 14.")
	h.body.add_child(h.section("Miracles"))
	h.body.add_child(h.lab("%d incense saved, %.1f more each day." % [int(g.faith.incense), Faith.yield_(g) if d else 0.0], 17, Look.GOLD))
	for k: String in Faith.MIRACLES:
		var m: Array = Faith.MIRACLES[k]
		var no := Faith.miracle_problem(g, k)
		var c := h._card(h.col([h.row([h.lab(m[0], 18, Look.TEXT if not no else Look.MUTED, true), h.lab(str(m[1]), 17, Look.GOLD, true, false)]), h.lab(m[2] + ("" if not no else ". " + no) + ".", 16, Look.MUTED)], 0), func() -> void:
			if no: return
			if Faith.miracle(g, k): h.main.sfx.play("rise", 0.9, -6)
			h.main.save())
		if no: c.modulate.a = 0.65
		h.body.add_child(c)

func _days(p: Dictionary) -> int:
	return maxi(1, ceili((p.until - g.time) / float(Data.HOUR) / 6.0) * 6)

func _prayer(p: Dictionary) -> void:
	h.body.add_child(h.section(Faith.PRAYERS[p.kind].name))
	h.body.add_child(h.lab(Faith.text(g, p), 17))
	h.body.add_child(h.lab("They will wait %d more hours." % _days(p), 16, Look.MUTED))
	var acts := []
	var by := Faith.caster(g, p)
	if by: acts.append(h.btn("%s: %s" % [Lives.short(by[0]), Spells.KINDS[by[1]].name.to_lower()], func() -> void: _answer(p, "spell"), true))
	var cost: Dictionary = Faith.PRAYERS[p.kind].cost
	var give := h.btn("Carry down %s" % Sim.cost_text(cost), func() -> void: _answer(p, "give"), acts.is_empty())
	give.disabled = not Sim.can_afford(g, cost)
	acts.append(give)
	var d := Faith.chosen(g)
	if d:
		var no := Faith.dream_problem(g)
		var b := h.btn("Speak in a dream, %d%%" % Faith.dream_odds(g), func() -> void: _answer(p, "dream"))
		b.disabled = no != ""
		b.tooltip_text = no
		acts.append(b)
	h.body.add_child(h.flow(acts))
	if not by: h.body.add_child(h.lab("A spell would answer it: %s." % ", ".join(Faith.PRAYERS[p.kind].spells.map(func(k: String) -> String: return Spells.KINDS[k].name.to_lower())), 16, Look.MUTED))

func _answer(p: Dictionary, how: String) -> void:
	var n: int = g.faith.answered
	Faith.answer(g, p.id, how)
	h.main.sfx.play("good" if g.faith.answered > n else "bad")
	h.main.save()

func _choose() -> void:
	var v := h._modal("Who receives the incense?", "They gather Qi faster, and have to answer what is asked. Whoever has it now will mind losing it, and half of what is saved goes out.", true)
	var all := Person.everyone(g)
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.stage * 1000 + a.loyal > b.stage * 1000 + b.loyal)
	for d: Dictionary in all.slice(0, 9):
		if d.id == g.faith.who: continue
		v.add_child(h._card(h.row([Portrait.make(d, 52), h.col([h.lab(d.name, 18, Look.TEXT, true), h.lab("%s. Loyalty %d." % [Cultivation.title(d) if d.stage else "Mortal", int(d.loyal)], 16, Look.MUTED)], 0)], 10), func() -> void:
			if Faith.choose(g, d.id): h.main.sfx.play("gong", 1.2, -6)
			h.main.save()
			h.close_modal()))
	v.add_child(h.btn("Not now", h.close_modal))

## On the World map, when a village is chosen.
func panel(into: VBoxContainer, s: Dictionary) -> void:
	if s.kind != "village" or not s.known: return
	if s.wing:
		into.add_child(h.lab("Under our wing. Faith %d. %s." % [int(s.faith), Faith.NAMES[s.shrine]], 17, Look.GOLD, true))
		into.add_child(h.btn("Incense 香火", show))
		return
	var no := Faith.problem(g, s)
	into.add_child(h.lab("Under our wing, a village comes to believe in us, and burns incense to one of us.", 16, Look.MUTED))
	var b := h.btn("Take them in, %s" % Sim.cost_text(Faith.WING) if not no else no, func() -> void:
		if Faith.shelter(g, s): h.main.sfx.play("gong", 1.2, -6)
		h.main.save()
		h._site_panel())
	b.disabled = no != ""
	into.add_child(b)
