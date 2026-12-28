class_name CellPage
extends RefCounted
## Prisoners: who they are, what they still know, and what to do with them.

var h: Hud
var g: Dictionary:
	get: return h.g

func show(_id := -1) -> void:
	h.close_modal()
	h._tall = true
	h._open_sheet("cell", "Prisoners", func() -> String: return str([g.cell.map(func(p: Dictionary) -> Array: return [p.id, p.acted, p.told.size(), p.searched, p.said, int(p.trust / 5), int(p.will / 5), g.time - p.acted >= Data.DAY]), Captives.room_left(g), int(g.stock.meals), Admission.free_beds(g) > 0, Spells.who(g, "soul").size()]), _body)

func _body() -> void:
	var cells := Captives.cells(g).size()
	h.body.add_child(h.lab("Room for %d more." % maxi(0, Captives.room_left(g)) if cells else "They are in the woodshed, which has room for one and a lock that is a joke. A holding cell keeps three.", 17, Look.MUTED if cells else Look.tone("bad")))
	h.hint("cell", "One question, one good meal or one offer a day. Those who come to trust us stop looking at the window.")
	if g.cell.is_empty(): h.body.add_child(h.lab("Nobody. When raiders come, some of them are still breathing afterwards.", 17, Look.MUTED))
	for p: Dictionary in g.cell: _one(p)

func _meter(name: String, p: Dictionary, k: String, ink: Color) -> Control:
	var l := h.lab(name, 16, Look.MUTED)
	l.size_flags_stretch_ratio = 0.5
	return h.row([l, h.bar(func() -> float: return p[k] / 100.0, ink, 10), h.live(h.lab("", 16, Look.TEXT, true, false), "text", func() -> String: return str(int(p[k])))])

func _one(p: Dictionary) -> void:
	var d: Dictionary = p.person
	var from: String = "A thief, and nobody's" if not p.sect else ("Captain of the %s" if p.captain else "Of the %s") % Sects.ALL[p.sect].name
	h.body.add_child(h.section(d.name))
	h.body.add_child(h.row([Portrait.make(d, 72), h.col([h.lab(from, 17, Look.GOLD, true), h.lab(Cultivation.title(d) if d.stage else "Mortal", 16), h.lab("%s and %s. Best root: %s %d." % [Data.TRAITS[d.traits[0]][0], Data.TRAITS[Person.other_side(d)][0].to_lower(), Data.EL_NAME[Admission.best_root(d)].to_lower(), d.roots[Admission.best_root(d)]], 16, Look.MUTED)], 0)], 10))
	h.body.add_child(_meter("Silence", p, "will", Look.CINNABAR))
	h.body.add_child(_meter("Trust", p, "trust", Look.MALACHITE))
	if p.said: h.body.add_child(h.lab(p.said, 16, Look.GOLD))
	var know := Captives.left(g, p)
	h.body.add_child(h.lab("Might still tell us: %s." % ", ".join(know.map(func(k: String) -> String: return Captives.KNOWS[k].to_lower())) if know else "There is nothing more to learn from them.", 16, Look.MUTED))
	var day: bool = g.time - p.acted < Data.DAY
	if day: h.body.add_child(h.lab("Leave them until tomorrow.", 16, Look.MUTED))
	else:
		var o := Captives.ask_odds(g, p)
		var w := Captives.win_odds(g, p)
		var acts := []
		for x: Array in [["ask", "Question them, %d%%" % o.chance], ["feed", "A good meal, %s" % Sim.cost_text(Captives.MEAL)], ["win", "Ask them to stay, %d%%" % w.chance]]:
			var no := Captives.problem(g, p, x[0])
			if no and x[0] == "ask": continue
			var b := h.btn(x[1], func() -> void: _do(p, x[0]), acts.is_empty())
			b.disabled = no != ""
			if x[0] == "win" and no: b.text = no
			acts.append(b)
		h.body.add_child(h.flow(acts))
	var more := []
	if Captives.problem(g, p, "swap") == "": more.append(h.btn("Exchange for our people", func() -> void: _back(p, "swap"), true))
	if Captives.problem(g, p, "sell") == "": more.append(h.btn("Trade for %d spirit" % Captives.price(p), func() -> void: _back(p, "sell")))
	if Captives.problem(g, p, "gift") == "": more.append(h.btn("Send them home", func() -> void: _back(p, "gift")))
	else: more.append(h.btn("Let them go", func() -> void:
		Captives.let_go(g, p)
		h.main.save()))
	var them := Spells.who(g, "soul")
	if them and not p.searched: more.append(h.btn("Search their soul", func() -> void: h.spell._sure(them[0], {"id": p.id})))
	h.body.add_child(h.flow(more))

func _do(p: Dictionary, what: String) -> void:
	var good := false
	match what:
		"ask":
			var n: int = p.told.size()
			Captives.ask(g, p)
			good = p.told.size() > n
		"feed": good = Captives.feed(g, p)
		"win": good = Captives.win(g, p)
	h.main.sfx.play("good" if good else "bad")
	h.main.save()

func _back(p: Dictionary, how: String) -> void:
	if Captives.hand_back(g, p, how): h.main.sfx.play("good")
	h.main.save()
