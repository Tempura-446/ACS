class_name JusticePage
extends RefCounted
## The discipline hall 执法堂: who is accused, how sure we are, and what is to happen.

var h: Hud
var open_case := -1
var g: Dictionary:
	get: return h.g

func show() -> void:
	h.close_modal()
	h._tall = true
	h._open_sheet("justice", "Discipline hall 执法堂", func() -> String:
		var j: Dictionary = g.justice
		return str([Justice.open(g), int(j.order), j.small, j.past.size(), open_case, j.cases.map(func(c: Dictionary) -> Array: return [c.id, c.who, int(c.sure), c.clues.size(), Justice.hear_problem(g, c), Justice.away(g, c)]), g.disciples.map(func(d: Dictionary) -> bool: return not d.get("penance", {}).is_empty())]), _body)

func _both(x: Dictionary) -> String: return x.name if Zh.on else "%s %s" % [x.name, x.han]

func _body() -> void:
	if not Justice.open(g):
		h.close_sheet.call_deferred()
		return
	h.hint("justice", "The one people point at is not always the one who did it. Wait until you are sure, and then let the sentence fit.")
	var j: Dictionary = g.justice
	h.body.add_child(h.row([h.lab("Order in the sect 门风", 17, Look.TEXT, true), h.lab("%d, %s" % [int(j.order), Justice.order_word(g).to_lower()], 17, Look.GOLD, true, false)]))
	h.body.add_child(h.bar(func() -> float: return g.justice.order / 100.0, Look.GOLD, 12))
	h.body.add_child(h.lab("Good order means fewer cases. At %d and above, what the rule on the wall gives is worth a quarter more. At %d everyone's mood is better for it, and at %d worse." % [Justice.START, Justice.GOOD, Justice.POOR], 16, Look.MUTED))
	h.body.add_child(h.row([h.col([h.lab("The arbiter may judge small things", 17, Look.TEXT, true), h.lab("Broken rules and fights, once they are clear" if Halls.holders(g, "arbiter") else "We have no arbiter. Open the post in Missions", 16, Look.MUTED)], 0), h.chip("On" if j.small else "Off", j.small, func() -> void: j.small = not j.small)]))
	if j.cases.is_empty(): h.body.add_child(h.lab("Nobody stands accused.", 17, Look.MUTED))
	for c: Dictionary in j.cases: _case(c)
	var sitting: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not d.get("penance", {}).is_empty())
	if sitting:
		h.body.add_child(h.section("Serving a sentence"))
		for d: Dictionary in sitting: h.body.add_child(h.row([Portrait.make(d, 44), h.col([h.lab(d.name, 17, Look.TEXT, true), h.lab(_both(Justice.SENTENCES[d.penance.kind]), 16, Look.MUTED)], 0)]))
	if j.past.is_empty(): return
	h.body.add_child(h.section("Judged before"))
	for p: Dictionary in j.past:
		h.body.add_child(h.col([h.lab("%s: %s" % [p.who, Justice.CRIMES[p.kind].name.to_lower()], 17, Look.TEXT, true), h.lab("Day %d. %s." % [p.day, Justice.SENTENCES[p.how].name] + (" It was somebody else." if p.wrong else ""), 16, Look.tone("bad") if p.wrong else Look.MUTED)], 0))

func _case(c: Dictionary) -> void:
	var d := Person.any(g, c.who)
	if d.is_empty(): return
	h.body.add_child(h.section(_both(Justice.CRIMES[c.kind])))
	h.body.add_child(h.row([Portrait.make(d, 72), h.col([h.lab(d.name, 19, Look.GOLD, true), h.lab(Justice.story(g, c), 16)], 0)], 10))
	var sure := roundi(c.sure)
	h.body.add_child(h.row([h.lab("That it was them", 16, Look.MUTED), h.lab("%d%%" % sure, 18, Look.tone("bad") if sure >= 75 else (Look.tone("good") if sure <= 25 else Look.GOLD), true, false)]))
	h.body.add_child(h.bar(func() -> float: return c.sure / 100.0, Look.CINNABAR, 10))
	for x: Array in c.clues: h.body.add_child(h.row([h.lab("+" if x[1] > 0 else "−", 18, Look.tone("bad" if x[1] > 0 else "good"), true, false), h.lab(x[0] + ".", 16)], 8))
	if Justice.away(g, c):
		h.body.add_child(h.lab("They are on the road. The case waits until they are home.", 16, Look.MUTED))
		return
	h.body.add_child(h.lab("If nobody judges, it goes cold in %d days." % maxi(1, ceili(Justice.WAIT - (g.time - c.at) / float(Data.DAY))), 16, Look.MUTED))
	var no := Justice.hear_problem(g, c)
	var ask := h.btn(no if no else "Question them yourself", func() -> void:
		if Justice.hear(g, c): h.main.sfx.play("tap"), sure > 25 and sure < 75)
	ask.disabled = no != ""
	h.body.add_child(ask)
	if open_case != c.id:
		h.body.add_child(h.btn("Pass judgement", func() -> void: open_case = c.id, sure >= 75 or sure <= 25))
		return
	for k: String in Justice.SENTENCES:
		var s: Dictionary = Justice.SENTENCES[k]
		if Justice.bar(g, c, k): continue
		var words: String = s.text % Justice.FINE if "%d" in s.text else s.text
		var fit := Justice.weighed(c, k)
		var lines := [h.lab(_both(s), 18, Look.GOLD, true), h.lab(words, 16, Look.MUTED)]
		if k != "clear": lines.append(h.lab({"fair": "Fits what they are accused of", "hard": "Harder than they would deserve", "soft": "Lighter than they would deserve"}[fit], 16, Look.tone("good" if fit == "fair" else "bad")))
		h.body.add_child(h._card(h.col(lines, 0), func() -> void: _judge(c, k)))

func _judge(c: Dictionary, k: String) -> void:
	var go := func() -> void:
		if Justice.judge(g, c, k): h.main.sfx.play("gong", 1.1, -8)
		open_case = -1
		h.main.save()
	if k == "out": h._confirm("Cast %s out?" % c.name, "They leave the sect for good, and may come back as an enemy.", "Cast out of the sect", go)
	else: go.call()
