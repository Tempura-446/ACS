class_name MasterPage
extends RefCounted
## You: how the world sees you, whom you love, and who is waiting for a letter. Also the gate on admission day.

var h: Hud
var g: Dictionary:
	get: return h.g
var said := {}

func show() -> void:
	if h._toggle("me"): return
	h._open_sheet("me", g.me.name, func() -> String: return str([tab, h.self_.sig(), g.standing.doors, g.fallen.size(), g.me.hearts.map(func(x: Dictionary) -> Array: return [x.who, int(x.bond), x.state, x.secret]), g.me.acted, int(g.time / 120), g.fame, g.endless, g.risen, said, g.me.name, g.me.heir, g.line.size(), g.exiles.size(), g.sky.size(), g.disciples.size(), int(g.stock.spirit)]), _body)

var tab := "You"

func _body() -> void:
	h.body.add_child(h.tabs(["You", "Heart", "Memory"], tab, func(t: String) -> void: tab = t))
	match tab:
		"Heart": _hearts()
		"Memory": _memory()
		_: _you()

func _you() -> void:
	h.body.add_child(h.row([Portrait.make(Master.face(g), 92), h.col([
		h.lab("Master of %s" % g.sect, 19, Look.GOLD, true),
		h.lab("Fame %d. %s, in the eyes of the world." % [g.fame, Fairs.name_text(g)], 16),
		h.lab("%d years old%s" % [Heir.age(g), ". The stairs are steep this year" if Heir.old(g) else ""], 16, Look.tone("bad") if Heir.old(g) else Look.MUTED),
		h.lab("Admission day in %d days" % Admission.days_left(g) if g.gate.is_empty() else "The gate is open today", 16, Look.MUTED)] + ([h.lab("%s, %d days left" % [Endless.AGES[g.age.id].name, ceili((g.age.until - g.time) / float(Data.DAY))], 16, Look.MUTED)] if g.age else []), 4)], 12))
	if g.gate: h.body.add_child(h.btn("Go to the gate", gate, true))
	h.self_.card()
	h.body.add_child(h.section("Our name 名望"))
	h.body.add_child(h.lab(Renown.title(g), 19, Look.GOLD, true))
	h.body.add_child(h.lab(Renown.text(g), 16))
	var next_name := Renown.next_text(g)
	if next_name: h.body.add_child(h.col([h.bar(func() -> float: return g.fame / float(Renown.GRADES[mini(Renown.grade(g) + 1, Renown.GRADES.size() - 1)][1]), Look.GOLD, 8), h.lab(next_name, 16, Look.MUTED)], 2))
	h.body.add_child(h.lab("Help places in trouble, and people come to say thank you. Happy disciples write to their families. On the World map a party can look for talent.", 16, Look.MUTED))
	h.body.add_child(h.section("Who may stay"))
	h.body.add_child(h.lab("Every %d days a few people turn up by themselves. The gate decides by your rule, also about those still waiting when admission day ends." % Admission.EVERY, 16, Look.MUTED))
	h.body.add_child(h.flow(Admission.DOORS.keys().map(func(k: String) -> Control: return h.chip(Admission.DOORS[k][0], g.standing.doors == k, func() -> void: g.standing.doors = k))))
	h.body.add_child(h.lab(Admission.DOORS[g.standing.doors][1], 16))
	h.stores.larder()
	if g.standing.doors != "none": for r: Array in Admission.pull(g): h.body.add_child(h.row([h.lab(r[0], 16, Look.MUTED), h.lab("%+.1f" % r[1], 16, Look.MUTED, true, false)]))
	if g.age: h.body.add_child(h.lab(Endless.AGES[g.age.id].desc, 16, Look.MUTED))
	h.body.add_child(h.flow([h.btn("On your desk", h.desk.show), h.btn(g.peak.get("name", "A second mountain"), h.peak.show)] if Peak.problem(g) == "" or g.peak or g.endless or g.goal >= 18 else [h.btn("On your desk", h.desk.show)]))
	h.body.add_child(h._card(h.row(([TenetsPage.plaque(Tenets.first(g), 54)] if Tenets.first(g) else []) + [h.col([h.lab(Tenets.called(g) if Tenets.called(g) else "A sect without a name for itself", 18, Look.TEXT, true), h.lab(", ".join(g.oath.held.map(func(t: Dictionary) -> String: return Tenets.LIST[t.id].name)) if g.oath.held else "What do we stand for?", 16, Look.MUTED)], 2)], 10), h.oath.show))
	h.body.add_child(h.section("Who comes after you"))
	var next := Heir.named(g)
	h.body.add_child(h._card(h.row(([Portrait.make(next, 60)] if next else []) + [h.col([h.lab(next.name if next else "Nobody is named", 18, Look.TEXT, true), h.lab("%s. %d%% would follow them gladly" % [Data.RANKS[next.rank], Heir.standing(g, next)] if next else "You have about %d years" % maxi(0, Heir.years_left(g)), 16, Look.MUTED)], 2)], 10), heir))

func _hearts() -> void:
	h.hint("hearts", "You have time for one person every half day. Bonds cool when nobody tends them, and a secret does not keep for ever.")
	if g.me.hearts.is_empty(): h.body.add_child(h.lab("Nobody yet. You meet people by sharing a table at gatherings.", 17))
	for x: Dictionary in g.me.hearts:
		var d := Master.them(g, x)
		if d.is_empty(): continue
		var word: String = {"met": "An acquaintance", "lover": "Your love" if not x.secret else "A secret", "married": "Married to you"}[x.state]
		h.body.add_child(h._card(h.row([Portrait.make(d, 60), h.col([h.row([h.lab(d.name, 18, Look.TEXT, true), h.lab(word, 16, Look.GOLD if x.state != "met" else Look.MUTED, true, false)]),
			h.lab("%s, %d. %s." % ["Of the %s" % Sects.ALL[d.sect].name if x.person else Data.RANKS[d.rank], Lives.age(g, d), Master.pull_text(g, x)], 16, Look.MUTED), h.bar(func() -> float: return x.bond / 100.0, Look.CINNABAR, 6)], 2)], 10), func() -> void: person(x)))
	var free: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return Master.may_court(g, d))
	if free:
		h.body.add_child(h.section("Someone closer to home"))
		h.hint("closer", "Core disciples and elders are your equals in everything but the seat. They are free to say no.")
		h.body.add_child(h.flow(free.map(func(d: Dictionary) -> Button: return h.btn(d.name, func() -> void: Master.notice(g, d)))))
	var kids: Array = (g.children + Person.everyone(g)).filter(func(c: Dictionary) -> bool: return c.get("mine", false))
	if kids:
		h.body.add_child(h.section("Your children"))
		for c: Dictionary in kids: h.body.add_child(h.lab("%s%s" % [c.name, ", %d years old" % int((g.time - c.since) / float(Data.DAY)) if c.has("since") else ", grown, %s" % Cultivation.title(c)], 17))

## Who sat here before, who went up, who went away, and who is still growing.
func _memory() -> void:
	if not g.line and not g.sky and not g.exiles and not g.fallen: h.body.add_child(h.lab("Nothing yet. The mountain is young.", 17, Look.MUTED))
	if g.line:
		h.body.add_child(h.section("Those who sat here before"))
		for x: Dictionary in g.line: h.body.add_child(h.row([Portrait.make({"look": x.look, "law": x.law, "stage": 5, "mood": 60, "scars": [], "focus": "balanced"}, 48), h.col([h.lab(x.name, 17, Look.TEXT, true), h.lab("Day %d to day %d. %s" % [int(x.from / Data.DAY) + 1, int(x.to / Data.DAY) + 1, {"age": "Died at %d, in their own bed" % x.age, "fell": "Fell at %d, with a sword in one hand" % x.age, "up": "Stepped off the altar and did not come down", "aside": "Grows chrysanthemums now", "sky": "Stepped off the altar and did not come down"}[x.how]], 16, Look.MUTED)], 0)], 10))
	if g.sky:
		h.body.add_child(h.section("Those above"))
		h.body.add_child(h.lab(", ".join(g.sky.map(func(x: Dictionary) -> String: return x.name)), 17))
	if g.exiles:
		h.body.add_child(h.section("Those who left"))
		for x: Dictionary in g.exiles: h.body.add_child(h.lab("%s, %s" % [x.person.name, "on the road, and on good terms" if x.mood == "friend" else ("with the %s" % Sects.ALL[x.sect].name if x.sect else "last seen walking fast")], 17, Look.TEXT if x.mood == "friend" else Look.tone("bad")))
	if g.fallen:
		h.body.add_child(h.section("Those we buried"))
		h.body.add_child(h.lab(", ".join(g.fallen), 17))

func person(x: Dictionary) -> void:
	var d := Master.them(g, x)
	if d.is_empty(): return
	var v := h._modal(d.name, "", true)
	v.add_child(h.row([Portrait.make(d, 104), h.col([h.lab("%s, %d" % [Cultivation.title(d), Lives.age(g, d)], 17, Look.GOLD, true), h.lab("%s. %s" % [Data.TRAITS[d.traits[0]][0], Data.TRAITS[Person.other_side(d)][0]], 16), h.lab(Master.pull_text(g, x) + ".", 16, Look.MUTED), h.lab("Bond %d" % x.bond, 16, Look.MUTED), h.bar(func() -> float: return x.bond / 100.0, Look.CINNABAR, 10)], 4)], 12))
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

# --- who comes after ---

var _heir_said := ""

func heir() -> void:
	var v := h._modal("Who comes after you", "You go on leading the sect as whoever you name. The better the others think of them, the smoother it goes. They may say no.", true)
	if _heir_said: v.add_child(h.lab("\u201c%s\u201d" % _heir_said, 19, Look.GOLD))
	_heir_said = ""
	var list := Heir.candidates(g)
	if list.is_empty(): v.add_child(h.lab("Nobody yet. Core disciples, elders and your own grown children can be named.", 17, Look.MUTED))
	for d: Dictionary in list.slice(0, 8):
		var no := Heir.problem(g, d)
		var c := h._card(h.row([Portrait.make(d, 60), h.col([h.row([h.lab(d.name, 18, Look.TEXT, true), h.lab("Standing %d" % Heir.standing(g, d), 16, Look.GOLD, true, false)]), h.lab("%s, %d. %s" % [Data.RANKS[d.rank], Lives.age(g, d), no if no else "%d%% to say yes" % Heir.odds(d)], 16, Look.MUTED)], 2)], 10), func() -> void: _heir_card(d))
		v.add_child(c)
	if Heir.named(g):
		var aside := Heir.aside_problem(g)
		var b := h.btn("Step aside now" if not aside else aside, func() -> void: h._confirm("Step aside?", "%s takes the seat today. You go on as them." % Heir.named(g).name, "Step aside", func() -> void: Heir.succeed(g, "aside")))
		b.disabled = aside != ""
		v.add_child(b)
		if g.endless:
			var sky := Heir.sky_problem(g)
			var c := h.btn("Leave through the sky" if not sky else "To leave through the sky: " + sky.to_lower(), func() -> void: h._confirm("Leave through the sky?", "You go the way the others went. %s takes the seat, and everyone gathers Qi 6%% faster, for good." % Heir.named(g).name, "Go", func() -> void:
				Heir.succeed(g, "sky")
				h.main.valley.burst("ascend", Vector2(World.center(g)))))
			c.disabled = sky != ""
			c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			v.add_child(c)
	v.add_child(h.btn("Close", h.close_modal))

func _heir_card(d: Dictionary) -> void:
	var no := Heir.problem(g, d)
	var v := h._modal(d.name, "", true)
	v.add_child(h.row([Portrait.make(d, 104), h.col([h.lab("%s, %s, %d years old" % [Data.RANKS[d.rank], Cultivation.title(d), Lives.age(g, d)], 17, Look.GOLD, true), h.lab(Heir.GIFTS[d.path if Heir.GIFTS.has(d.path) else ""][0], 17, Look.TEXT, true), h.lab("For everyone, as long as they sit there: %s" % Items.stat_text(Heir.GIFTS[d.path if Heir.GIFTS.has(d.path) else ""][1]).to_lower(), 16)], 4)], 12))
	v.add_child(h.section("What the others think: %d" % Heir.standing(g, d)))
	v.add_child(h.reasons(Heir.reasons(g, d)))
	var b := h.btn("Ask them: %d%% to say yes" % Heir.odds(d) if not no else no, func() -> void:
		_heir_said = Heir.ask(g, d)
		h.main.sfx.play("good" if g.me.heir == d.id else "bad")
		h.main.save()
		heir(), true)
	b.disabled = no != ""
	v.add_child(b)
	v.add_child(h.btn("Back", heir))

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
		v.add_child(h._card(h.row([Portrait.make(d, 60), h.col([h.lab(d.name, 18, Look.TEXT, true), h.lab("%d years old, %s" % [Lives.age(g, d), Cultivation.title(d)], 16, Look.MUTED), h.lab(root, 16, Look.EL[best]), h.lab(Renown.why(d) + ".", 16, Look.MUTED)] + ([h.lab(kind, 16, Look.GOLD if d.traits.has("prodigy") else Look.TEXT)] if kind else []), 0)], 10), func() -> void: applicant(d)))
	if g.gate.people.is_empty(): v.add_child(h.lab("The steps are empty.", 17))
	v.add_child(h.btn("Close", h.close_modal))

func applicant(d: Dictionary) -> void:
	if g.gate.is_empty():
		h.close_modal()
		return
	var known: Array = g.gate.seen.get(d.id, [])
	var v := h._modal(d.name, "", true)
	v.add_child(h.row([Portrait.make(d, 104), h.col([h.lab("%d years old" % Lives.age(g, d), 17, Look.GOLD, true), h.lab(Cultivation.title(d), 16), h.lab(Renown.why(d) + ".", 16, Look.MUTED), h.lab("%d %s left today" % [g.gate.trials, "trial" if g.gate.trials == 1 else "trials"], 16, Look.MUTED)], 4)], 12))
	for t: String in Admission.TESTS:
		if t in known:
			match t:
				"stone": v.add_child(h.flow(Data.ELS.map(func(e: String) -> Label: return h.lab("%s %d" % [Data.EL_NAME[e], d.roots[e]], 17, Look.EL[e], true, false))))
				"steps": for x: String in d.traits: v.add_child(h.lab("%s. %s" % [Data.TRAITS[x][0], Data.TRAITS[x][1]], 16, Look.GOLD if x == "prodigy" else Look.TEXT))
				"bout": h.stats.brief(v, d)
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
