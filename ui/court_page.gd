class_name CourtPage
extends RefCounted
## The great hall 宗门大殿: calling everyone together, the rule on the wall, and the treasure on show.

var h: Hud
var kind := "talk"
var who := -1
var pair := [-1, -1]
var rule := ""
var g: Dictionary:
	get: return h.g

func show() -> void:
	h.close_modal()
	h._tall = true
	who = -1
	pair = [-1, -1]
	rule = g.court.rule
	h._open_sheet("court", "Great hall 宗门大殿", func() -> String: return str([kind, who, pair, rule, Court.grade(g), Court.problem(g), g.court.on.size(), g.court.rule, g.court.show, Court.treasures(g).size(), g.disciples.size(), Court.quarrels(g).map(func(q: Array) -> Array: return [q[0].id, q[1].id])]), _body, [], show)

func _body() -> void:
	if not Court.grade(g):
		h.close_sheet.call_deferred()
		return
	h.hint("court", "Every three days you can call everyone at home together. Those who sleep, are hurt or sit behind a closed door are excused.")
	h.body.add_child(h.section("Hold court 朝会"))
	if g.court.on: _under_way()
	else: _choose()
	h.body.add_child(h.section("The rule on the wall"))
	if g.court.rule: h.body.add_child(_rule_text(g.court.rule))
	else: h.body.add_child(h.lab("No rule yet. One can be given at an audience.", 16, Look.MUTED))
	h.body.add_child(h.section("On show"))
	_shown()
	h.body.add_child(h.section("What the hall does for us"))
	for t: String in Works.gains("great", Court.grade(g)).slice(1 if Court.grade(g) == 1 else 0, -1): h.body.add_child(h.lab(t + ".", 16, Look.MUTED))

func _under_way() -> void:
	var on: Dictionary = g.court.on
	h.body.add_child(h.lab("%s %s" % [Court.KINDS[on.kind].name, Court.KINDS[on.kind].han], 19, Look.GOLD, true))
	h.body.add_child(h.live(h.lab("", 17), "text", func() -> String: return "%d of %d are here." % [Court.present(g).size(), g.disciples.size()]))
	h.body.add_child(h.bar(func() -> float: return clampf(1.0 - (g.court.on.until - g.time) / float(Court.LONG * Data.HOUR), 0, 1) if g.court.on else 1.0, Look.GOLD, 12))

func _choose() -> void:
	h.body.add_child(h.flow(Court.KINDS.keys().map(func(k: String) -> Button: return h.chip("%s %s" % [Court.KINDS[k].name, Court.KINDS[k].han], kind == k, func() -> void: kind = k))))
	var ready := true
	var n := Court.grade(g)
	match kind:
		"talk": h.body.add_child(h.lab("Everyone who listens gathers Qi with +%d%% for a day, and gains %d insight." % [Court.TALK[n], n + 1], 16, Look.MUTED))
		"praise":
			h.body.add_child(h.lab("Loyalty +6 and a mood that lasts for days. Friends are glad for them. Rivals and the proud are not.", 16, Look.MUTED))
			h.body.add_child(h.flow(g.disciples.map(func(d: Dictionary) -> Button: return h.chip(d.name, who == d.id, func() -> void: who = d.id))))
			ready = not Person.find(g, who).is_empty()
		"settle":
			var all := Court.quarrels(g)
			h.body.add_child(h.lab("Both sides are heard. It mends %d points between them and ends a feud." % Court.PEACE[n] if all else "Nobody here is at odds with anybody.", 16, Look.MUTED))
			h.body.add_child(h.flow(all.slice(0, 6).map(func(q: Array) -> Button: return h.chip("%s and %s, %d" % [q[0].name, q[1].name, q[2]], pair == [q[0].id, q[1].id], func() -> void: pair = [q[0].id, q[1].id]))))
			ready = all.any(func(q: Array) -> bool: return pair == [q[0].id, q[1].id])
		"rule":
			h.body.add_child(h.lab("One rule holds at a time, for as long as the hall stands.", 16, Look.MUTED))
			h.body.add_child(h.flow(Court.RULES.keys().map(func(k: String) -> Button: return h.chip(Court.RULES[k].name, rule == k, func() -> void: rule = k)) + [h.chip("No rule", rule == "", func() -> void: rule = "")]))
			if rule: h.body.add_child(_rule_text(rule))
			ready = rule != g.court.rule
	var no := Court.problem(g)
	var text: String = no if no else ("Call everyone together" if ready else {"praise": "Choose somebody", "settle": "Choose a quarrel"}.get(kind, "This rule holds already"))
	var b := h.btn(text, func() -> void:
		if Court.begin(g, kind, pair[0] if kind == "settle" else who, pair[1], rule): h.main.sfx.play("good"), true)
	b.disabled = no != "" or not ready
	h.body.add_child(b)

func _rule_text(k: String) -> Control:
	var r: Dictionary = Court.RULES[k]
	var parts := []
	for x: Array in [["work", "Work %+d%%"], ["qi", "Qi %+d%%"], ["attack", "Blows %+d%%"], ["mood", "Mood %+d"]]: if r.has(x[0]): parts.append(h.lab(x[1] % r[x[0]], 16, Look.signed_color(r[x[0]]), true, false))
	return h.col([h.lab("%s %s" % [r.name, r.han], 18, Look.TEXT, true), h.flow(parts)], 2)

func _shown() -> void:
	var all := Court.treasures(g)
	h.body.add_child(h.lab("A treasure there is only one of may hang here. Everyone's mood %+d, and fame grows every other day. But raiders and other sects will know exactly where it is." % Court.HUNG if all else "Treasures there is only one of can hang here, once one lies in our stores.", 16, Look.MUTED))
	if all: h.body.add_child(h.flow(all.map(func(it: Dictionary) -> Button: return h.chip(it.name, g.court.show == it.unique, func() -> void: Court.hang(g, it.unique))) + [h.chip("Nothing", Court.hung(g).is_empty(), func() -> void: Court.hang(g, ""))]))
