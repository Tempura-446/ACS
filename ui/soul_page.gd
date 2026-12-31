class_name SoulPage
extends RefCounted
## The ancestral hall: tablets and what is laid before them, children who may be someone we knew, souls kept in jars, and
## the search for whoever is wearing the wrong face.

var h: Hud
var g: Dictionary:
	get: return h.g
var _pick := -1

func show(id := -1) -> void:
	if id >= 0: _pick = id
	h.close_modal()
	h._tall = true
	h._open_sheet("souls", "Ancestral hall", func() -> String: return str([_pick, g.husk.clues.size(), g.husk.asked, g.husk.cleared, g.husk.sure, Husk.mirror_problem(g), g.jars.map(func(j: Dictionary) -> Array: return [j.id, int(j.power / 5), j.teach, j.ready]), g.tablets.map(func(t: Dictionary) -> Array: return [t.id, t.state, int(t.peace), t.fed, t.life.get("signs", []).size(), t.life.get("tried", []).size()]), g.region.trips.size(), Husk.guests(g).size(), Souls.hall(g).is_empty(), g.stock.herbs > 0, g.stock.meals > 2, int(g.stock.spirit) / 3]), _body)

func _body() -> void:
	if Husk.astir(g): _hunt()
	for d: Dictionary in Husk.guests(g): _guest(d)
	var them := Souls.here(g)
	var open := not Souls.hall(g).is_empty()
	if them:
		if Souls.find(g, _pick).is_empty() or not Souls.find(g, _pick) in them: _pick = them[-1].id
		var v := HallView.make(them, _pick, open)
		v.h_now = g.time
		v.picked.connect(func(id: int) -> void:
			_pick = id
			h.main.sfx.play("tap"))
		h.body.add_child(v)
	if not open: h.body.add_child(h.lab("There is no hall for our dead yet. Build an ancestral hall, and they can be looked after.", 17, Look.tone("bad") if them else Look.MUTED))
	elif them: h.body.add_child(h.lab("The dead steady the living: breakthroughs +%d%%, and inner demons quieter by %.1f a day." % [Souls.ward(g), Souls.steady(g) * 1.5] if Souls.steady(g) >= 0.3 else "They have little peace, and little to give. Offerings help.", 16, Look.MUTED))
	else: h.body.add_child(h.lab("Nobody lies here yet. May it stay empty for a long time.", 17, Look.MUTED))
	if them:
		_tablet(Souls.find(g, _pick), open)
		if open and them.size() > 1:
			var n: int = them.filter(func(t: Dictionary) -> bool: return Souls.offer_problem(g, t, "incense") == "").size()
			var b := h.btn("Incense for everyone: %s" % Sim.cost_text({"herbs": n}) if n else "Everyone has had something today", func() -> void:
				if Souls.offer_all(g): h.main.sfx.play("gong", 1.3, -10))
			b.disabled = n == 0
			h.body.add_child(b)
	_children()
	if g.jars:
		h.body.add_child(h.section("Souls without a body"))
		h.hint("jars", "A soul in a jar fades by 3 a day. Below %d it gets desperate, and may take a body that is not its own." % int(Husk.WEAK))
		for j: Dictionary in g.jars: _jar(j)
	var back: Array = Person.everyone(g).filter(func(d: Dictionary) -> bool: return d.has("past"))
	if back:
		h.body.add_child(h.section("Here for the second time"))
		for d: Dictionary in back: _second(d)

func _tablet(t: Dictionary, open: bool) -> void:
	var odds := Souls.chance(g, t)
	var words := h.col([h.lab(t.name, 19, Look.TEXT, true), h.lab(t.title if t.title else "One of the first", 16, Look.GOLD), h.lab("Day %d" % (int(t.at / Data.DAY) + 1), 16, Look.MUTED)], 0)
	h.body.add_child(h.row([Portrait.make(t.face, 72), words], 10))
	h.body.add_child(h.row([h.lab(Souls.peace_text(t), 17, Look.TEXT, true), h.bar(func() -> float: return t.peace / 100.0, Look.GOLD, 10), h.live(h.lab("", 16, Look.TEXT, true, false), "text", func() -> String: return str(int(t.peace)))]))
	if t.state == "master": h.body.add_child(h.lab("They have decided to stay, and keep an eye on things.", 16, Look.MUTED))
	elif t.person: h.body.add_child(h.lab("They may be born again: %d%% each day." % odds if odds else "It is too soon for them to be born again.", 16, Look.MUTED))
	if not open: return
	var acts := []
	for k: String in Souls.OFFER:
		var no := Souls.offer_problem(g, t, k)
		var b := h.btn("%s, %s" % [Souls.OFFER[k][0], Sim.cost_text(Souls.OFFER[k][1])], func() -> void:
			if Souls.offer(g, t.id, k): h.main.sfx.play("gong", 1.3, -10), acts.is_empty())
		b.disabled = no != ""
		acts.append(b)
	h.body.add_child(h.flow(acts))
	if g.time - t.fed < Data.DAY: h.body.add_child(h.lab("They have had something today.", 16, Look.MUTED))

# --- looking for a child ---

func _children() -> void:
	var them := Souls.sought(g)
	if them.is_empty(): return
	h.body.add_child(h.section("Born again, somewhere"))
	h.hint("sought", "The right place is always among those a sign names. Send someone to ask at the doors. An old soul grows a year in a day, and at %d they will have a life of their own." % Souls.GROWN)
	for t: Dictionary in them:
		var left := Souls.left(g, t)
		h.body.add_child(h.row([Portrait.make(t.face, 56), h.col([h.lab(t.name, 18, Look.TEXT, true), h.lab("A child of %d now" % Souls.age(g, t), 16, Look.MUTED)], 0)], 10))
		for x: Dictionary in t.life.signs: h.body.add_child(h.lab(x.text, 16))
		if t.life.promise: h.body.add_child(h.lab("They know the way to our gate, and will come when they are grown.", 16, Look.tone("good")))
		elif t.life.site in t.life.tried: h.body.add_child(h.lab("The family has shut its door. We can only wait until they are grown.", 16, Look.tone("bad")))
		else:
			var acts := []
			for s: Dictionary in left:
				var gone: Array = g.region.trips.filter(func(x: Dictionary) -> bool: return x.site == s.id and x.stage == "out" and x.aim == "seek")
				if gone: h.body.add_child(h.lab("%s is on the way to %s." % [Region.names(gone[0].party), s.name], 16, Look.GOLD))
				else: acts.append(h.btn(s.name, func() -> void: _send(s), acts.is_empty()))
			if acts: h.body.add_child(h.col([h.lab("Look in", 16, Look.MUTED), h.flow(acts)], 4))

func _send(s: Dictionary) -> void:
	var v := h._modal("Who goes to %s?" % s.name, "%d hours each way. Nobody has to fight for this." % Region.hours(s), true)
	var fit: Array = g.disciples.filter(func(d: Dictionary) -> bool: return Region.problem(g, [d.id], s, "seek") == "")
	fit.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.job.is_empty()) * 100 - Person.might(a) > int(b.job.is_empty()) * 100 - Person.might(b))
	if fit.is_empty(): v.add_child(h.lab("Nobody can leave now.", 17, Look.tone("bad")))
	for d: Dictionary in fit.slice(0, 7):
		v.add_child(h._card(h.row([Portrait.make(d, 52), h.col([h.lab(d.name, 18, Look.TEXT, true), h.lab(Halls.JOBS[d.job.id].name if d.job else "Nothing keeps them here", 16, Look.MUTED)], 0)], 10), func() -> void:
			if Region.send(g, [d.id], s.id, "seek"): h.main.sfx.play("good")
			h.close_modal()))
	v.add_child(h.btn("Not now", h.close_modal))

func _second(d: Dictionary) -> void:
	h.body.add_child(h._card(h.row([Portrait.make(d, 56), h.col([h.lab(d.name, 18, Look.TEXT, true), h.lab("Once %s. %s" % [d.past.name, "Remembers everything" if d.past.step >= 4 else Souls.STEPS[d.past.step]], 16, Look.MUTED)], 0)], 10), func() -> void:
		h._tab = "Life"
		h.open_disciple(d.id)))

## On someone's own page: how much of the old life has come back.
func past(d: Dictionary) -> void:
	h.body.add_child(h.section("They have been here before"))
	h.body.add_child(h.row([h.lab("Memories", 17), h.bar(func() -> float: return d.past.wake / 100.0, Look.GOLD, 10), h.live(h.lab("", 16, Look.TEXT, true, false), "text", func() -> String: return str(int(d.past.wake)))]))
	h.body.add_child(h.lab("Once they were %s. Come back so far: %s." % [d.past.name, Souls.STEPS[d.past.step].to_lower()], 16, Look.MUTED))

# --- jars ---

func _jar(j: Dictionary) -> void:
	var t := Souls.find(g, j.id)
	if t.is_empty(): return
	h.body.add_child(h.row([Portrait.make(t.face, 64), h.col([h.lab(t.name, 18, Look.TEXT, true), h.lab(t.title, 16, Look.GOLD), h.lab("In %s" % (j.vessel if j.vessel else "a soul jar"), 16, Look.MUTED)], 0)], 10))
	h.body.add_child(h.row([h.lab("Soul strength", 17), h.bar(func() -> float: return j.power / 100.0, Look.MALACHITE if j.power >= Husk.WEAK else Look.CINNABAR, 10), h.live(h.lab("", 16, Look.TEXT, true, false), "text", func() -> String: return str(int(j.power)))]))
	if j.ready:
		h.body.add_child(h.live(h.lab("", 17, Look.GOLD, true), "text", func() -> String: return "A lotus body is growing for them: %d hours more." % maxi(0, ceili((j.ready - g.time) / float(Data.HOUR)))))
		return
	var d := Person.find(g, j.teach)
	var feed := h.btn("Feed them, %s" % Sim.cost_text(Husk.FEED), func() -> void:
		if Husk.feed(g, j.id): h.main.sfx.play("good"), j.power < 50)
	feed.disabled = j.power >= 95 or not Sim.can_afford(g, Husk.FEED)
	var grow := h.btn("Grow a body, %s" % Sim.cost_text(Husk.BODY), func() -> void:
		if Husk.grow_body(g, j.id): h.main.sfx.play("good"))
	grow.disabled = Husk.body_problem(g, j) != ""
	h.body.add_child(h.flow([feed, grow, h.btn("Teaches %s" % Lives.short(d) if d else "Let them teach", func() -> void: _teach(j)), h.btn("Let them go on", func() -> void: h._confirm("Let %s go on?" % t.name, "They go on, with more peace, and may be born again.", "Let them go on", func() -> void: Husk.release(g, j.id), "Stay a while"))]))
	h.body.add_child(h.lab("A lotus body takes %d days. They come back young, and two stages below where they stood." % Husk.DAYS, 16, Look.MUTED))

func _teach(j: Dictionary) -> void:
	var t := Souls.find(g, j.id)
	var v := h._modal("Who listens to %s?" % t.name, "Every day they learn a little of what this soul was best at, and gain 2 insight.", true)
	for one: Control in h.few("teach", g.disciples.filter(func(d: Dictionary) -> bool: return d.id != j.teach), func(d: Dictionary) -> Control: return h._card(h.row([Portrait.make(d, 48), h.lab(d.name, 18, Look.TEXT, true)], 10), func() -> void:
		j.teach = d.id
		h.close_modal()), 12, _teach.bind(j)): v.add_child(one)
	v.add_child(h.btn("Nobody", func() -> void:
		j.teach = -1
		h.close_modal()))

# --- the wrong face ---

func _hunt() -> void:
	h.body.add_child(h.section("Someone here is not who they say"))
	h.hint("husk", "A stray soul has pushed one of us aside and is wearing them. Whoever it is stands in every sign. Be quick: after about two weeks there is nobody left to save.")
	var sure := Person.find(g, g.husk.sure)
	if sure:
		h.body.add_child(h.row([Portrait.make(sure, 72), h.lab("It is %s. The mirror does not lie." % sure.name, 19, Look.tone("bad"), true)], 10))
		h.body.add_child(h.btn("Ask who they really are", func() -> void: Husk.confront(g, sure.id), true))
	else:
		var left := Husk.suspects(g)
		if left.is_empty(): h.body.add_child(h.lab("Nobody fits every sign. Wait for the next one.", 16, Look.MUTED))
		for d: Dictionary in left.slice(0, 5): _suspect(d)
		if left.size() > 5: h.body.add_child(h.lab("And %d more. Another sign or two will tell." % (left.size() - 5), 16, Look.MUTED))
		var no := Husk.mirror_problem(g)
		if no: h.body.add_child(h.lab("Soul mirror: %s." % (no[0].to_lower() + no.substr(1)), 16, Look.MUTED))
	h.body.add_child(h.section("The signs"))
	var all: Array = g.husk.clues.duplicate()
	all.reverse()
	for c: Dictionary in all.slice(0, 8): h.body.add_child(h.lab("%s Day %d." % [c.text, int(c.t / Data.DAY) + 1], 16))
	var clean: Array = g.husk.cleared.map(func(id: int) -> Dictionary: return Person.find(g, id)).filter(func(d: Dictionary) -> bool: return not d.is_empty())
	if clean: h.body.add_child(h.lab("It is not: %s." % Region.names(clean), 16, Look.tone("good")))

func _suspect(d: Dictionary) -> void:
	var words := h.col([h.lab(d.name, 18, Look.TEXT, true), h.lab(Cultivation.title(d), 16, Look.MUTED)], 0)
	if g.husk.asked.has(d.id):
		var a: Dictionary = g.husk.asked[d.id]
		var o := Person.any(g, a.by)
		words.add_child(h.lab("%s: “%s”" % [Lives.short(o) if o else "A friend", a.text], 16, Look.tone("bad") if a.doubt else Look.tone("good")))
	if Person.find(g, d.id).is_empty():
		words.add_child(h.lab("On the road", 16, Look.GOLD))
		h.body.add_child(h.row([Portrait.make(d, 56), words], 10))
		return
	var acts := []
	if not g.husk.asked.has(d.id):
		var o := Demonic.closest(g, d)
		if o: acts.append(h.btn("Have %s test them" % Lives.short(o), func() -> void: Husk.ask(g, d.id)))
	if Husk.mirror_problem(g) == "": acts.append(h.btn("Soul mirror, %s" % Sim.cost_text(Husk.MIRROR), func() -> void:
		if Husk.mirror(g, d.id): h.main.sfx.play("gong", 1.5, -8)))
	acts.append(h.btn("Confront", func() -> void: h._confirm("Confront %s?" % d.name, "If you are right, the other one will show itself, and you decide. If you are wrong, their loyalty falls by 12.", "Confront", func() -> void:
		if Husk.confront(g, d.id): h.main.save(), "Not yet")))
	h.body.add_child(h.col([h.row([Portrait.make(d, 56), words], 10), h.flow(acts)], 6))

func _guest(d: Dictionary) -> void:
	h.body.add_child(h.section("Two in one body"))
	h.body.add_child(h._card(h.row([Portrait.make(d, 56), h.lab(d.name, 18, Look.TEXT, true)], 10), func() -> void:
		h._tab = "Life"
		h.open_disciple(d.id)))
	bar(d)

func bar(d: Dictionary) -> void:
	h.body.add_child(h.row([h.lab(d.seized.name, 17, Look.tone("bad"), true), h.bar(func() -> float: return d.get("seized", {}).get("hold", 0.0) / 100.0, Look.CINNABAR, 10), h.live(h.lab("", 16, Look.TEXT, true, false), "text", func() -> String: return str(int(d.get("seized", {}).get("hold", 0.0))))]))
	h.body.add_child(h.lab("They share by agreement." if d.seized.allowed else "%s. At 100 it is over." % Husk.hold_text(d), 16, Look.MUTED))
	h.body.add_child(h.btn("Speak with it", func() -> void: Husk.confront(g, d.id), not d.seized.allowed))
