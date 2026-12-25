class_name MasterPage
extends RefCounted
## You: how the world sees you, whom you love, and who is waiting for a letter. Also the gate on admission day.

var h: Hud
var g: Dictionary:
	get: return h.g
var said := {}

func show() -> void:
	if h._toggle("me"): return
	h._open_sheet("me", g.me.name, func() -> String: return str([g.me.hearts.map(func(x: Dictionary) -> Array: return [x.who, int(x.bond), x.state, x.secret]), g.me.acted, int(g.time / 120), g.fame, g.endless, g.risen, said, g.disciples.size(), int(g.stock.spirit)]), _body)

func _body() -> void:
	h.body.add_child(h.row([Portrait.make(Master.face(g), 92), h.col([
		h.lab("Master of %s" % g.sect, 19, Look.GOLD, true),
		h.lab("Fame %d. %s, in the eyes of the world." % [g.fame, Fairs.name_text(g)], 16),
		h.lab("Admission day in %d days" % Admission.days_left(g) if g.gate.is_empty() else "The gate is open today", 16, Look.MUTED)] + ([h.lab("%s, %d days left" % [Endless.AGES[g.age.id].name, ceili((g.age.until - g.time) / float(Data.DAY))], 16, Look.MUTED)] if g.age else []), 4)], 12))
	if g.gate: h.body.add_child(h.btn("Go to the gate", gate, true))
	if g.age: h.body.add_child(h.lab(Endless.AGES[g.age.id].desc, 16, Look.MUTED))
	h.body.add_child(h.section("Your heart"))
	h.body.add_child(h.lab("You have time for one person every half day. Bonds cool when nobody tends them, and a secret does not keep for ever.", 16, Look.MUTED))
	if g.me.hearts.is_empty(): h.body.add_child(h.lab("Nobody yet. You meet people by sharing a table at gatherings.", 17))
	for x: Dictionary in g.me.hearts:
		var d := Master.them(g, x)
		if d.is_empty(): continue
		var word: String = {"met": "An acquaintance", "lover": "Your love" if not x.secret else "A secret", "married": "Married to you"}[x.state]
		h.body.add_child(h._card(h.row([Portrait.make(d, 60), h.col([h.row([h.lab(d.name, 18, Look.TEXT, true), h.lab(word, 16, Look.GOLD if x.state != "met" else Look.MUTED, true, false)]),
			h.lab("%s, %d. %s." % ["Of the %s" % Sects.ALL[d.sect].name if x.person else Data.RANKS[d.rank], Lives.age(g, d), Master.pull_text(g, x)], 16, Look.MUTED), h.bar(func() -> float: return x.bond / 100.0, Look.CINNABAR, 6)], 2)], 10), func() -> void: person(x)))
	var free: Array = g.disciples.filter(func(d: Dictionary) -> bool: return Master.may_court(g, d))
	if free:
		h.body.add_child(h.section("Someone closer to home"))
		h.body.add_child(h.lab("Core disciples and elders are your equals in everything but the seat. They are free to say no.", 16, Look.MUTED))
		h.body.add_child(h.flow(free.map(func(d: Dictionary) -> Button: return h.btn(d.name, func() -> void: Master.notice(g, d)))))
	var kids: Array = (g.children + Person.everyone(g)).filter(func(c: Dictionary) -> bool: return c.get("mine", false))
	if kids:
		h.body.add_child(h.section("Your children"))
		for c: Dictionary in kids: h.body.add_child(h.lab("%s%s" % [c.name, ", %d years old" % int((g.time - c.since) / float(Data.DAY)) if c.has("since") else ", grown, %s" % Data.STAGES[c.stage].name], 17))

func person(x: Dictionary) -> void:
	var d := Master.them(g, x)
	if d.is_empty(): return
	var v := h._modal(d.name, "", true)
	v.add_child(h.row([Portrait.make(d, 104), h.col([h.lab("%s, %d" % [Data.STAGES[d.stage].name, Lives.age(g, d)], 17, Look.GOLD, true), h.lab("%s. %s" % [Data.TRAITS[d.traits[0]][0], Data.TRAITS[d.traits[1]][0]], 16), h.lab(Master.pull_text(g, x) + ".", 16, Look.MUTED), h.lab("Bond %d" % x.bond, 16, Look.MUTED), h.bar(func() -> float: return x.bond / 100.0, Look.CINNABAR, 10)], 4)], 12))
	if said.has(d.id): v.add_child(h.lab("\u201c%s\u201d" % said[d.id], 19, Look.GOLD))
	for a: String in Master.ACTS:
		if a == "court" and x.state != "met" or a == "propose" and x.state != "lover" or a == "letter" and x.state == "married" or a == "part" and x.state == "met": continue
		var no := Master.problem(g, x, a)
		var note: String = no if no else ("%d%%. %s" % [Master.odds(g, x, a).chance, Master.ACTS[a].desc] if a in ["court", "propose"] else Master.ACTS[a].desc)
		var c := h._card(h.col([h.lab(Master.ACTS[a].name, 18, Look.TEXT, true), h.lab(note, 16, Look.MUTED)], 0), func() -> void:
			if Master.problem(g, x, a): return
			if a == "part": h._confirm("End it with %s?" % Lives.short(d), "There is no going back to how it was.", "End it", func() -> void: Master.act(g, x, a))
			else:
				var was: String = x.state
				said[d.id] = Master.act(g, x, a)
				h.main.sfx.play("good" if x.state != was else "tap")
				h.main.save()
				person(x))
		if no: c.modulate.a = 0.55
		v.add_child(c)
	if x.state != "married": v.add_child(h.reasons(Master.odds(g, x, "propose" if x.state == "lover" else "court").why))
	v.add_child(h.btn("Close", h.close_modal))

# --- the gate ---

func gate() -> void:
	if g.gate.is_empty():
		h.close_modal()
		return
	var beds := maxi(0, Admission.free_beds(g))
	var v := h._modal("Admission day", "%d %s and %d free %s. The gate closes at midnight." % [g.gate.trials, "trial left" if g.gate.trials == 1 else "trials left", beds, "bed" if beds == 1 else "beds"], true)
	for d: Dictionary in g.gate.people:
		var known: Array = g.gate.seen.get(d.id, [])
		var best := Admission.best_root(d)
		var root: String = "%s root %d" % [Data.EL_NAME[best], d.roots[best]] if "stone" in known else "Says their %s root is strong" % Data.EL_NAME[best].to_lower()
		var kind: String = ("A prodigy. " if d.traits.has("prodigy") else "") + ", ".join(d.traits.filter(func(t: String) -> bool: return t != "prodigy").map(func(t: String) -> String: return Data.TRAITS[t][0])) if "steps" in known else ""
		v.add_child(h._card(h.row([Portrait.make(d, 60), h.col([h.lab(d.name, 18, Look.TEXT, true), h.lab("%d years old, %s" % [Lives.age(g, d), Data.STAGES[d.stage].name], 16, Look.MUTED), h.lab(root, 16, Look.EL[best])] + ([h.lab(kind, 16, Look.GOLD if d.traits.has("prodigy") else Look.TEXT)] if kind else []), 0)], 10), func() -> void: applicant(d)))
	if g.gate.people.is_empty(): v.add_child(h.lab("The steps are empty.", 17))
	v.add_child(h.btn("Close", h.close_modal))

func applicant(d: Dictionary) -> void:
	if g.gate.is_empty():
		h.close_modal()
		return
	var known: Array = g.gate.seen.get(d.id, [])
	var v := h._modal(d.name, "", true)
	v.add_child(h.row([Portrait.make(d, 104), h.col([h.lab("%d years old" % Lives.age(g, d), 17, Look.GOLD, true), h.lab(Data.STAGES[d.stage].name, 16), h.lab("%d %s left today" % [g.gate.trials, "trial" if g.gate.trials == 1 else "trials"], 16, Look.MUTED)], 4)], 12))
	for t: String in Admission.TESTS:
		if t in known:
			match t:
				"stone": v.add_child(h.flow(Data.ELS.map(func(e: String) -> Label: return h.lab("%s %d" % [Data.EL_NAME[e], d.roots[e]], 17, Look.EL[e], true, false))))
				"steps": for x: String in d.traits: v.add_child(h.lab("%s. %s" % [Data.TRAITS[x][0], Data.TRAITS[x][1]], 16, Look.GOLD if x == "prodigy" else Look.TEXT))
				"bout": v.add_child(h.lab("Labour %d, alchemy %d, combat %d, craft %d. Wants to: %s." % [d.skills.labor, d.skills.alchemy, d.skills.combat, d.skills.craft, Data.AMBITIONS[d.ambition][0].to_lower()], 16))
			continue
		var c := h._card(h.col([h.lab(Admission.TESTS[t].name, 18, Look.TEXT, true), h.lab(Admission.TESTS[t].desc, 16, Look.MUTED)], 0), func() -> void:
			if Admission.test(g, d.id, t):
				h.main.sfx.play("tap")
				applicant(d))
		if g.gate.trials < 1: c.modulate.a = 0.55
		v.add_child(c)
	var no := Admission.admit_problem(g)
	var b := h.btn("Take them in" if not no else no, func() -> void:
		if Admission.admit(g, d.id): h.main.sfx.play("good")
		gate(), true)
	b.disabled = no != ""
	v.add_child(b)
	v.add_child(h.btn("Back to the line", gate))
