class_name PeakPage
extends RefCounted
## The daughter house: founding it, writing to it, and moving people between the two mountains.

var h: Hud
var g: Dictionary:
	get: return h.g
var draft := {"site": -1, "who": [], "lean": "field"}

func show() -> void:
	h.close_modal()
	h._open_sheet("peak", g.peak.get("name", "A second mountain"), func() -> String: return str([g.peak.is_empty(), Peak.here(g).map(func(d: Dictionary) -> Array: return [d.id, d.stage]), g.peak.get("lean", ""), int(g.peak.get("bond", 0)), draft, int(g.time / 120), g.disciples.size(), Peak.problem(g)]), _body)

func _body() -> void:
	if g.peak: _house()
	else: _found()

func _found() -> void:
	h.hint("second", "A daughter house on land we hold. It has its own head, sends its yield home, and takes people off our beds. Left alone too long, it becomes somebody else.")
	h.body.add_child(h.cost_row(Peak.COST))
	var sites := Peak.sites(g)
	if sites:
		if not sites.any(func(s: Dictionary) -> bool: return s.id == draft.site): draft.site = sites[0].id
		h.body.add_child(h.section("Where"))
		h.body.add_child(h.flow(sites.map(func(s: Dictionary) -> Button: return h.chip(s.name, draft.site == s.id, func() -> void: draft.site = s.id))))
	h.body.add_child(h.section("What it lives by"))
	_leans(draft)
	h.body.add_child(h.section("Who goes: a head, and one to four others"))
	draft.who = draft.who.filter(func(id: int) -> bool: return Person.find(g, id) and Peak.may_go(Person.find(g, id)))
	# Whoever could lead stands in front.
	var free: Array = g.disciples.filter(Peak.may_go)
	free.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.rank > b.rank if a.rank != b.rank else Person.might(a) > Person.might(b))
	h.body.add_child(h.flow(h.few("peak", free, func(d: Dictionary) -> Control:
		var at: int = draft.who.find(d.id)
		return h.chip(Lives.short(d) + (", head" if at == 0 else ""), at >= 0, func() -> void:
			if at >= 0: draft.who.erase(d.id)
			elif draft.who.is_empty() and d.rank < 2: h.toast("The first one leads, and must be a core disciple or elder", "bad")
			elif draft.who.size() < 5: draft.who.append(d.id)), 12)))
	h.hint("free", "People at a post or on a mission are not free to go.")
	var no := Peak.problem(g)
	if not no and draft.who.size() < 2: no = "Choose at least two people"
	if not no and Person.find(g, draft.who[0]).rank < 2: no = "The head must be a core disciple or elder"
	if not no and g.disciples.size() - draft.who.size() < 3: no = "Leave at least three at home"
	var b := h.btn("Found the house" if not no else no, func() -> void:
		if Peak.found(g, draft.site, draft.who, draft.lean):
			draft.who = []
			h.main.sfx.play("rise")
			h.main.save()
			show(), true)
	b.disabled = no != ""
	h.body.add_child(b)

func _leans(dict: Dictionary) -> void:
	h.body.add_child(h.flow(Peak.LEANS.keys().map(func(k: String) -> Button: return h.chip(Peak.LEANS[k][0], dict.lean == k, func() -> void: dict.lean = k))))
	h.body.add_child(h.lab(Peak.LEANS[dict.lean][1], 16))

func _house() -> void:
	var p: Dictionary = g.peak
	var head := Person.any(g, p.head)
	var out := Peak.yields(g)
	h.body.add_child(PeakView.make(g))
	h.body.add_child(h.row([Portrait.make(head, 84), h.col([h.lab("At %s, under %s" % [Region.site(g, p.site).name, head.name], 18, Look.GOLD, true),
		h.lab(Peak.bond_text(g) + ".", 16), h.bar(func() -> float: return p.bond / 100.0, Look.CINNABAR if p.bond < 25 else Look.MALACHITE, 10),
		h.lab("Every day: %s" % Sim.cost_text(out) if out else Peak.LEANS[p.lean][1], 16, Look.MUTED)], 4)], 12))
	for a: String in Peak.ACTS:
		var no := Peak.act_problem(g, a)
		var c := h._card(h.col([h.lab(Peak.ACTS[a][0], 18, Look.TEXT, true), h.lab(no if no else Peak.ACTS[a][1], 16, Look.MUTED)], 0), func() -> void:
			if Peak.act(g, a):
				h.main.sfx.play("good")
				h.main.save())
		if no: c.modulate.a = 0.55
		h.body.add_child(c)
	h.body.add_child(h.section("Who lives there"))
	for d: Dictionary in p.people:
		h.body.add_child(h.row([Portrait.make(d, 48), h.col([h.lab(d.name + (", head of the house" if d.id == p.head else ""), 17, Look.TEXT, true), h.lab("%s, %s" % [Data.RANKS[d.rank], Cultivation.title(d)], 16, Look.MUTED)], 0), h.btn("Call home", func() -> void: Peak.recall(g, d))], 10))
	var free: Array = g.disciples.filter(func(d: Dictionary) -> bool: return Peak.may_go(d))
	if free and p.people.size() < Peak.MOST and g.disciples.size() > 3:
		h.body.add_child(h.section("Send someone"))
		h.body.add_child(h.flow(free.map(func(d: Dictionary) -> Button: return h.btn(Lives.short(d), func() -> void: Peak.send(g, d)))))
	h.body.add_child(h.section("What it lives by"))
	_leans(p)
