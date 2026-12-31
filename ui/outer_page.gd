class_name OuterPage
extends RefCounted
## The outer court 外院: how many hands do what, what they get for it, who speaks for them, and how they feel about it.

var h: Hud
var g: Dictionary:
	get: return h.g

func show() -> void:
	h.close_modal()
	h._tall = true
	h._open_sheet("outer", "The outer court 外院", func() -> String: return str([Outer.open(g), g.outer.n, g.outer.jobs, g.outer.pay, g.outer.head, Outer.call_problem(g), Outer.reasons(g), int(g.outer.mood / 5), g.outer.strike > g.time, g.disciples.size()]), _body)

func _mood() -> String:
	var m: float = g.outer.mood
	return "They sing at work" if m >= 75 else ("Content" if m >= 55 else ("Grumbling" if m >= 35 else "Close to downing tools"))

func _body() -> void:
	var o: Dictionary = g.outer
	if not Outer.open(g):
		h.close_sheet.call_deferred()
		return
	h.hint("outer", "Mortals who farm, haul and cook, so that disciples can sit still. They are looked after as a group. They eat a measure of rice a day each. Now and then one of them turns out to be more than a pair of hands.")
	h.body.add_child(h.row([h.lab("%d hands, beds for %d" % [o.n, Outer.most(g)], 20, Look.GOLD, true), h.lab("%d idle" % Outer.idle(g), 17, Look.tone("bad") if Outer.idle(g) else Look.MUTED, true, false)]))
	if o.strike > g.time: h.body.add_child(h.lab("They have laid down their tools. %d hours, unless something changes." % ceili((o.strike - g.time) / float(Data.HOUR)), 17, Look.tone("bad"), true))
	var no := Outer.call_problem(g)
	var b := h.btn("Send a crier to the villages, 3 spirit stones" if not no else no, func() -> void:
		if Outer.call_for(g): h.main.sfx.play("good"), true)
	b.disabled = no != ""
	h.body.add_child(b)
	h.body.add_child(h.section("Who does what"))
	for j: String in Outer.JOBS: h.body.add_child(_job(j))
	h.body.add_child(h.section("What they get"))
	h.body.add_child(h.flow(range(Outer.PAY.size()).map(func(i: int) -> Button: return h.chip(Outer.PAY[i][0], o.pay == i, func() -> void: o.pay = i))))
	h.body.add_child(h.lab("%.1f spirit stones a day, and %d rice." % [Outer.wages(g), ceili(o.n * Outer.RICE)] if Outer.wages(g) > 0 else "No stones, and %d rice a day." % ceili(o.n * Outer.RICE), 16, Look.MUTED))
	h.body.add_child(h.section("Who looks after them"))
	var them: Array = g.disciples.duplicate()
	them.sort_custom(func(a: Dictionary, c: Dictionary) -> bool: return Outer.gift(a) > Outer.gift(c))
	h.body.add_child(h.lab("Somebody with a good way with people gets more done with the same hands. It costs them nothing but patience.", 16, Look.MUTED))
	var picks: Array = them.slice(0, 7)
	var now := Outer.head(g)
	if now and not picks.has(now): picks.append(now)
	# Tapping whoever has the task takes it from them again.
	h.body.add_child(h.faces("outer", picks, func(d: Dictionary) -> bool: return o.head == d.id, func(d: Dictionary) -> void: o.head = -1 if o.head == d.id else d.id, func(d: Dictionary) -> String: return "+%d%%" % Outer.gift(d)))
	h.body.add_child(h.section("How they feel: %s" % _mood().to_lower()))
	h.body.add_child(h.bar(func() -> float: return g.outer.mood / 100.0, Look.MALACHITE, 10))
	h.body.add_child(h.reasons(Outer.reasons(g)))
	h.body.add_child(h.lab("The better they feel, the more they get done: %d%% today." % roundi(Outer.pace(g) * 100), 16, Look.MUTED))

const PIC := {"farm": "things/hoe", "wood": "stuff/ironwood", "stone": "things/brick", "herbs": "simples/orchid", "cook": "things/wok", "care": "things/broom"}

func _job(j: String) -> Control:
	var o: Dictionary = g.outer
	var it: Dictionary = Outer.JOBS[j]
	var n := Outer.makes(g, j)
	var note: String = it.text
	if o.jobs[j]: note = "About %.1f %s a day" % [n, Data.RES_NAME[it.make].to_lower()] if it.make else "Everyone's mood %+d, and wounds close faster" % Outer.care(g)
	if j == "cook" and not Goals._has(g, "kitchen"): note = "Needs a kitchen"
	elif it.make and Outer.FULL.has(it.make) and g.stock[it.make] >= maxi(Outer.FULL[it.make], g.targets.get(it.make, 0)): note = "The stores are full. They wait"
	var less := h.btn("−", func() -> void: Outer.set_job(g, j, -1))
	var more := h.btn("+", func() -> void: Outer.set_job(g, j, 1))
	less.disabled = o.jobs[j] < 1
	more.disabled = Outer.idle(g) < 1
	for b: Button in [less, more]: b.custom_minimum_size.x = 48
	var count := h.lab(str(o.jobs[j]), 20, Look.TEXT, true, false)
	count.custom_minimum_size.x = 26
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var pic: Control = Tile.pic(func() -> Texture2D: return Tile.picture(PIC[j]), Vector2(46, 46))
	pic.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return h.row([pic, h.col([h.lab("%s %s" % [it.name, it.han], 18, Look.TEXT, true), h.lab(note, 15, Look.MUTED)], 0), less, count, more], 6)
