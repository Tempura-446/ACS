class_name LecturePage
extends RefCounted
## The teaching hall 传功堂: who speaks, about what, who will follow it, and how the last lesson went.

var h: Hud
var who := -9999
var topic := "way"
var art := -1
var g: Dictionary:
	get: return h.g

func show() -> void:
	h.close_modal()
	h._tall = true
	who = -9999
	topic = g.lecture.topic
	h._open_sheet("teach", "Teaching hall 传功堂", func() -> String: return str([who, topic, art, Lineage.grade(g), Lecture.problem(g, who), g.lecture.on.size(), g.lecture.auto, g.lecture.held, Lecture.speakers(g)]), _body)

func _body() -> void:
	if not Lineage.grade(g):
		h.body.add_child(h.lab("Build a teaching hall first.", 17, Look.MUTED))
		return
	h.hint("teach", "Every other day somebody can teach here. What each hearer takes home depends on the hearer.")
	h.body.add_child(h.btn("Lines and peaks 师承", func() -> void: h.lines.show()))
	if g.lecture.on:
		h.body.add_child(h.section("%s is speaking" % Lineage.name_of(g, g.lecture.on.who)))
		h.body.add_child(h.live(h.lab("", 17), "text", func() -> String: return "%d of the %d have come." % [Lecture.present(g).size(), g.lecture.on.get("people", []).size() + (0 if Lineage.is_me(g, g.lecture.on.get("who", 0)) else 1)]))
	else: _choose()
	_auto()
	if g.lecture.last: _last()
	h.body.add_child(h.section("What this hall gives"))
	for t: String in Works.gains("teach", Lineage.grade(g)).slice(0, 3): h.body.add_child(h.lab(t + ".", 16, Look.MUTED))

func _choose() -> void:
	var all := Lecture.speakers(g)
	if not who in all: who = all[1] if all.size() > 1 and g.lecture.held else all[0]
	h.body.add_child(h.section("Who speaks"))
	h.body.add_child(h.flow(all.slice(0, 7).map(func(id: int) -> Button: return h.chip("You" if Lineage.is_me(g, id) else Lives.short(Person.find(g, id)), who == id, func() -> void: who = id))))
	h.body.add_child(h.section("About what"))
	if Lecture.topic_problem(g, who, topic): topic = "way"
	h.body.add_child(h.flow(Lecture.TOPICS.keys().filter(func(k: String) -> bool: return Lecture.topic_problem(g, who, k) == "").map(func(k: String) -> Button: return h.chip("%s %s" % [Lecture.TOPICS[k].name, Lecture.TOPICS[k].han], topic == k, func() -> void: topic = k))))
	h.body.add_child(h.lab(Lecture.TOPICS[topic].text + (": %s" % Stats.SKILLS[Lecture.craft(Person.find(g, who))].name if topic == "craft" else "") + ".", 16, Look.MUTED))
	if topic == "art":
		var some := Lecture.forms(g, who)
		if not art in some: art = Lecture._best(g, who)
		h.body.add_child(h.flow(some.map(func(a: int) -> Button: return h.chip(g.arts[a].name, art == a, func() -> void: art = a))))
	h.body.add_child(h.section("Who will follow it"))
	var people := Lecture.hearers(g, who)
	for d: Dictionary in people:
		var e := Lecture.ear(g, d, who, topic, art)
		h.body.add_child(h._card(h.row([Portrait.make(d, 40), h.lab(d.name, 17, Look.TEXT, true), h.lab("%d%%" % e.chance, 17, Look.MALACHITE if e.chance >= 60 else Look.GOLD if e.chance >= 35 else Look.CINNABAR, true, false)], 10), func() -> void: _why(d, e)))
	if people.is_empty(): h.body.add_child(h.lab("Nobody here has anything to learn from them today.", 16, Look.MUTED))
	var no := Lecture.problem(g, who)
	var b := h.btn(no if no else "Sound the wooden fish", func() -> void:
		if Lecture.begin(g, who, topic, art): h.main.sfx.play("good"), true)
	b.disabled = no != ""
	h.body.add_child(b)

func _why(d: Dictionary, e: Dictionary) -> void:
	var v := h._modal(d.name, "%d%% to understand it. A few of those see it whole, and most of the rest still catch the words." % e.chance)
	v.add_child(h.reasons(e.why))
	v.add_child(h.btn("Close", h.close_modal))

func _auto() -> void:
	h.body.add_child(h.section("By itself"))
	h.body.add_child(h.flow([h.chip("Every other morning", g.lecture.auto, func() -> void:
		g.lecture.auto = true
		if who != -9999: g.lecture.merge({"who": who, "topic": topic, "art": art}, true)), h.chip("Only when I say so", not g.lecture.auto, func() -> void: g.lecture.auto = false)]))
	if g.lecture.auto: h.body.add_child(h.lab("The best speaker at home stands in when the one you chose cannot. You yourself never speak without being asked.", 16, Look.MUTED))

func _last() -> void:
	var x: Dictionary = g.lecture.last
	h.body.add_child(h.section("The last lesson"))
	h.body.add_child(h.lab("%s, day %d" % [x.who, int(x.at / Data.DAY) + 1], 16, Look.MUTED))
	for r: Array in x.rows: h.body.add_child(h.row([h.lab(r[1], 17), h.lab("%s %s" % Lecture.HEARD[r[2]], 17, [Look.CINNABAR, Look.MUTED, Look.MALACHITE, Look.GOLD][r[2]], true, false)]))
