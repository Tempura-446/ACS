class_name DarkPage
extends RefCounted
## Whispers: the signs somebody leaves behind, whom they point to, and those who walk the demonic way in the open.

var h: Hud
var g: Dictionary:
	get: return h.g
var _heard := ""  ## what the last person shown the way said

func show() -> void:
	h.close_modal()
	h._tall = true
	h._open_sheet("dark", "Whispers", func() -> String: return str([g.dark.clues.size(), g.dark.watch, g.dark.asked, g.dark.cleared, g.dark.sure, g.dark.book, g.creed, _heard, int(g.stock.spirit) >= Demonic.RECANT.spirit, g.disciples.map(func(d: Dictionary) -> Array: return [d.id, d.rest < 30, Demonic.openly(d) and d.fell.allowed]), Demonic.walkers(g).size()]), _body)

func _body() -> void:
	if Demonic.astir(g): _hunt()
	var them := Demonic.walkers(g)
	if them:
		h.body.add_child(h.section("In the open"))
		h.hint("walkers", "They gather Qi faster and hit harder, and sink deeper every day. Comfort holds it back a little, and Still heart pills more. At 100 it is no longer them.")
		for d: Dictionary in them: _walker(d)
	if not Demonic.astir(g) and not them: h.body.add_child(h.lab("All quiet. Everyone sleeps, and the lamps are warm.", 17, Look.MUTED))
	_way()

# --- looking for someone ---

func _hunt() -> void:
	h.hint("hunt", "Whoever does this is always among those named. Look for the name the signs share. The longer you wait, the deeper they sink.")
	var sure := Person.find(g, g.dark.sure)
	if sure:
		h.body.add_child(h.row([Portrait.make(sure, 72), h.lab("It is %s. They were seen." % sure.name, 19, Look.tone("bad"), true)], 10))
		h.body.add_child(h.btn("Say it to their face", func() -> void: Demonic.confront(g, sure.id), true))
	else:
		var left := Demonic.suspects(g)
		h.body.add_child(h.section("It could be"))
		if left.is_empty(): h.body.add_child(h.lab("Nobody fits every sign. Wait for the next one.", 16, Look.MUTED))
		if g.dark.watch:
			var w := Person.find(g, g.dark.watch.who)
			var o := Person.find(g, g.dark.watch.by)
			if w and o: h.body.add_child(h.live(h.lab("", 16, Look.GOLD), "text", func() -> String: return "%s is watching %s, for %d hours more." % [Lives.short(o), Lives.short(w), maxi(0, ceili((g.dark.watch.get("until", 0) - g.time) / float(Data.HOUR)))]))
		for d: Dictionary in left.slice(0, 5): _suspect(d)
		if left.size() > 5: h.body.add_child(h.lab("And %d more. Another sign or two will tell." % (left.size() - 5), 16, Look.MUTED))
	h.body.add_child(h.section("The signs"))
	var all: Array = g.dark.clues.duplicate()
	all.reverse()
	for c: Dictionary in all.slice(0, 8): h.body.add_child(h.lab("%s Day %d." % [c.text, int(c.t / Data.DAY) + 1], 16))
	var clean: Array = g.dark.cleared.map(func(id: int) -> Dictionary: return Person.find(g, id)).filter(func(d: Dictionary) -> bool: return not d.is_empty())
	if clean: h.body.add_child(h.lab("It is not: %s." % Region.names(clean), 16, Look.tone("good")))

func _suspect(d: Dictionary) -> void:
	var words := h.col([h.lab(d.name, 18, Look.TEXT, true), h.lab(Cultivation.title(d), 16, Look.MUTED)], 0)
	if g.dark.asked.has(d.id):
		var a: Dictionary = g.dark.asked[d.id]
		var o := Person.any(g, a.by)
		words.add_child(h.lab("%s: “%s”" % [Lives.short(o) if o else "A friend", a.text], 16, Look.tone("bad") if a.doubt else Look.tone("good")))
	if Person.find(g, d.id).is_empty():
		words.add_child(h.lab("On the road", 16, Look.GOLD))
		h.body.add_child(h.row([Portrait.make(d, 56), words], 10))
		return
	var acts := []
	if not g.dark.watch:
		var w := Demonic.watcher(g, d.id)
		if w: acts.append(h.btn("Watch them tonight", func() -> void: _choose_watch(d)))
	if not g.dark.asked.has(d.id):
		var o := Demonic.closest(g, d)
		if o: acts.append(h.btn("Ask %s" % Lives.short(o), func() -> void: Demonic.ask(g, d.id)))
	acts.append(h.btn("Accuse", func() -> void: h._confirm("Accuse %s?" % d.name, "If you are right, you decide what becomes of them. If you are wrong, their loyalty falls by 20, their friends will hear of it, and the real one will be careful.", "Accuse", func() -> void:
		if Demonic.confront(g, d.id): h.main.save(), "Not yet")))
	h.body.add_child(h.col([h.row([Portrait.make(d, 56), words], 10), h.flow(acts)], 6))

func _choose_watch(d: Dictionary) -> void:
	var v := h._modal("Who keeps watch?", "They stay up for %d hours and see what %s does. They will be tired. Good senses help." % [Demonic.NIGHT, Lives.short(d)], true)
	var fit: Array = g.disciples.filter(func(o: Dictionary) -> bool: return Demonic.watch_problem(g, d.id, o.id) == "")
	fit.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Demonic.watch_odds(a) > Demonic.watch_odds(b))
	var left := Demonic.suspects(g)
	for o: Dictionary in fit.slice(0, 6):
		v.add_child(h._card(h.row([Portrait.make(o, 52), h.col([h.lab(o.name, 18, Look.TEXT, true), h.lab("%d%% to be certain%s" % [Demonic.watch_odds(o), ". Under suspicion too" if left.has(o) else ""], 16, Look.tone("bad") if left.has(o) else Look.MUTED)], 0)], 10), func() -> void:
			Demonic.watch(g, d.id, o.id)
			h.close_modal()))
	v.add_child(h.btn("Not tonight", h.close_modal))

# --- in the open ---

func bar(d: Dictionary) -> void:
	h.body.add_child(h.row([h.lab("Demonic way", 17, Look.tone("bad"), true), h.bar(func() -> float: return d.get("fell", {}).get("depth", 0.0) / 100.0, Look.CINNABAR, 10), h.live(h.lab("", 16, Look.TEXT, true, false), "text", func() -> String: return str(int(d.get("fell", {}).get("depth", 0.0))))]))
	h.body.add_child(h.lab("%s. Qi +%d%%, attack +%d%%." % [Demonic.depth_text(d), Demonic.qi(d), roundi(Demonic.bite(d) * 100)], 16, Look.MUTED))
	h.body.add_child(h.btn("Judge them", func() -> void: Demonic.confront(g, d.id), not d.fell.allowed))

func _walker(d: Dictionary) -> void:
	h.body.add_child(h._card(h.row([Portrait.make(d, 56), h.col([h.lab(d.name, 18, Look.TEXT, true), h.lab("With your leave" if d.fell.allowed else "Waits for judgement", 16, Look.MUTED if d.fell.allowed else Look.tone("bad"))], 0)], 10), func() -> void:
		h._tab = "Life"
		h.open_disciple(d.id)))
	bar(d)

# --- the master's own way ---

func _way() -> void:
	if g.creed:
		h.body.add_child(h.section("We walk the demonic way"))
		h.body.add_child(h.lab("Those who follow it sink more slowly together, and stop at %d. The upright sects will come for us again and again. The crooked ones think better of us." % int(Demonic.CAP), 16, Look.MUTED))
		if _heard: h.body.add_child(h.lab("“%s”" % _heard, 18, Look.GOLD))
		for one: Control in h.few("dark", g.disciples.filter(func(d: Dictionary) -> bool: return not Demonic.on(d) and d.stage >= 1), func(d: Dictionary) -> Control:
			var no := Demonic.teach_problem(g, d)
			var c := h._card(h.row([Portrait.make(d, 48), h.col([h.lab("Show %s the book" % Lives.short(d), 17, Look.TEXT, true), h.lab(no if no else "%d%% to open it. Refusing costs 4 loyalty" % Demonic.teach_odds(d), 16, Look.MUTED)], 0)], 10), func() -> void:
				var said := Demonic.show_way(g, d)
				if said: _heard = said)
			if no: c.modulate.a = 0.55
			return c): h.body.add_child(one)
		var stop := Demonic.recant_problem(g)
		var b := h.btn(stop if stop else "Turn back, for %s" % Sim.cost_text(Demonic.RECANT), func() -> void: h._confirm("Turn back?", "Upright sects +18, virtue +12. The Drowned Bell will take it badly, and everyone who walks the demonic way will have to be judged.", "Turn back", func() -> void: Demonic.recant(g), "Go on"))
		b.disabled = stop != ""
		h.body.add_child(b)
		return
	if Demonic.creed_problem(g): return
	h.body.add_child(h.section("The black book"))
	h.body.add_child(h.lab("You could open it yourself, and the whole sect with you.", 16, Look.MUTED))
	h.body.add_child(h.btn("Walk the demonic way", func() -> void: h._confirm("Walk the demonic way?", "Anyone may learn it, openly: faster Qi, harder blows, and less danger of losing themselves. Virtue -25. Upright sects -35 and lower every day, and they will march on us. Crooked sects +8, and the Drowned Bell becomes our friend.", "Open the book", func() -> void:
		if Demonic.turn(g):
			h.main.sfx.play("gong", 0.8, -6)
			h.main.save(), "Leave it shut")))
