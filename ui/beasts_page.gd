class_name BeastsPage
extends RefCounted
## The spirit beasts of the sect: who they are, what they eat, whom they follow, and what they may become.

var h: Hud
var g: Dictionary:
	get: return h.g
var _at := -1  ## the beast that is open, or -1 for all of them

func show(id := -1) -> void:
	h.close_modal()
	_at = id
	h._tall = true
	h._open_sheet("beasts", "The beast garden", func() -> String:
		var b := Beasts.find(g, _at)
		return str([_at, Beasts.all(g).size(), g.den.size(), g.eggs.map(func(x: Dictionary) -> Array: return [x.id, x.who]), g.cores, g.elixirs.size()] + ([b.name, b.tier, b.form, b.rise, b.pact, b.duty, b.diet, b.fed, Beasts.awaits(b), Beasts.well(g, b), int(b.trust / 5), int(b.grown)] if b else [])), _body)

func _body() -> void:
	var b := Beasts.find(g, _at)
	if b: _one(b)
	else: _list()

func _where(b: Dictionary) -> String:
	var d := Beasts.owner(g, b)
	if d: return ("Bound to %s" if b.pact else "At the side of %s") % Lives.short(d)
	return "In the garden" if Beasts.garden(g) else "Sleeps in the yard"

func _state(b: Dictionary) -> Array:
	if Beasts.awaits(b): return ["About to change form", Look.GOLD]
	if not Beasts.well(g, b): return ["Unwell for %d more hours" % ceili((b.hurt - g.time) / float(Data.HOUR)), Look.tone("bad")]
	return []

func _list() -> void:
	h.hint("beasts", "Beasts grow by what they eat and trust whoever spends time with them. At fifty trust, a beast of the second order and its friend can be bound by blood. Then it fights beside them.")
	var all := Beasts.all(g)
	if not Beasts.garden(g): h.body.add_child(h.lab("Without a beast garden they grow at half the speed, and eggs take twice as long.", 16, Look.GOLD))
	elif g.den.size() > Beasts.room_for(g): h.body.add_child(h.lab("The garden is crowded: %d live where %d would be comfortable. They are losing trust in us." % [g.den.size(), Beasts.room_for(g)], 16, Look.tone("bad")))
	for x: Dictionary in g.eggs: _egg(x)
	if all.is_empty() and g.eggs.is_empty(): h.body.add_child(h.lab("No beasts yet. Eggs lie in lairs, vales and secret realms, and after a raid of beasts one of them may still be breathing.", 17, Look.MUTED))
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.tier * 1000 + a.trust > b.tier * 1000 + b.trust)
	for b: Dictionary in all:
		var state := _state(b)
		var lines := [h.row([h.lab(b.name, 18, Look.item(b), true), h.lab(Data.BEAST_TIERS[b.tier][1], 16, Look.item(b), true, false)]), h.lab(_where(b), 16, Look.MUTED)]
		if state: lines.append(h.lab(state[0], 16, state[1], true))
		h.body.add_child(h._card(h.row([BeastView.make(b, 84), h.col(lines, 0)], 10), func() -> void: _at = b.id))

func _egg(x: Dictionary) -> void:
	var d := Person.find(g, x.who)
	var each := (12.0 if Beasts.garden(g) else 5.0) + (11.0 + Stats.edge(d, "grace") if d else 0.0)
	h.body.add_child(h._card(h.row([BeastView.egg(x.el), h.col([h.lab("%s egg" % Data.EL_NAME[x.el], 18, Look.EL[x.el], true),
		h.lab("%s keeps it warm" % Lives.short(d) if d else "Nobody keeps it warm. Tap to choose someone", 16, Look.MUTED if d else Look.GOLD),
		h.lab("Hatches in about %d days" % maxi(1, ceili((Beasts.HATCH - x.heat) / each)), 16, Look.MUTED), h.bar(func() -> float: return x.heat / Beasts.HATCH, Look.EL[x.el], 6)], 1)], 10), func() -> void:
			_choose("Who keeps it warm?", "It will take whoever it sees first for its own.", g.disciples, func(who: Dictionary) -> String: return "Grace %d" % who.six.grace, func(who: Dictionary) -> void: x.who = who.id)))

## A short list of people to pick from.
func _choose(head: String, text: String, from: Array, note: Callable, cb: Callable) -> void:
	var v := h._modal(head, text, true)
	for d: Dictionary in from:
		v.add_child(h._card(h.row([Portrait.make(d, 44), h.col([h.lab(d.name, 17, Look.TEXT, true), h.lab(note.call(d), 16, Look.MUTED)], 0)], 10), func() -> void:
			h.close_modal()
			cb.call(d)))
	if from.is_empty(): v.add_child(h.lab("Nobody is free for it.", 17, Look.MUTED))

func _one(b: Dictionary) -> void:
	var d := Beasts.owner(g, b)
	h.body.add_child(h.chip("All beasts", false, func() -> void: _at = -1))
	var kind: String = Beasts.kind_name(b)
	var form: Dictionary = Beasts.FORMS.get(b.form, {})
	var words := [h.lab(Beasts.call_name(b), 22, Look.item(b), true), h.lab(Items.cap(kind) + (" " + form.han if form and not Zh.on else ""), 17, Look.TEXT, true),
		h.lab("%s. %s, %s" % [Items.cap(Items.tier_text(b)), Data.EL_NAME[Beasts.element(b)], Beasts.GIFT[b.gift][0] + " blood"], 16, Look.MUTED), h.lab(_where(b), 16, Look.MUTED)]
	h.body.add_child(h.row([BeastView.make(b, 128), h.col(words, 1)], 10))
	var state := _state(b)
	if state and not Beasts.awaits(b): h.body.add_child(h.lab(state[0], 17, state[1], true))
	if Beasts.awaits(b): _change(b)
	h.body.add_child(h.row([h.lab("Growth", 16, Look.TEXT, true), h.lab("Fully grown" if b.tier >= 4 else "%d of %d" % [b.grown, Beasts.NEED[b.tier]], 16, Look.MUTED, false, false)]))
	h.body.add_child(h.bar(func() -> float: return 1.0 if b.tier >= 4 else b.grown / Beasts.NEED[b.tier], Look.EL[Beasts.element(b)], 10))
	h.body.add_child(h.row([h.lab("Trust", 16, Look.TEXT, true), h.lab("%d of 100" % int(b.trust), 16, Look.MUTED, false, false)]))
	h.body.add_child(h.bar(func() -> float: return b.trust / 100.0, Look.GOLD, 10))
	var t: Dictionary = Beasts.TEMPERS[b.temper]
	h.body.add_child(h.lab("%s: %s" % [t.name, t.text], 16))
	if form: h.body.add_child(h.lab(form.text, 16))
	if b.rise: h.body.add_child(h.lab("%s: %s" % [Beasts.RISES[b.rise].name, Beasts.RISES[b.rise].text], 16))
	var like := Person.any(g, b.like)
	if like: h.body.add_child(h.lab("Its favourite is %s." % Lives.short(like), 16, Look.GOLD))
	if b.broken: h.body.add_child(h.lab("It still looks for %s in the evenings." % b.broken, 16, Look.tone("bad")))
	_food(b)
	_side(b, d)
	h.body.add_child(h.section("Other things"))
	h.body.add_child(h.btn("Give it another name", func() -> void: _rename(b)))
	if g.den.has(b): h.body.add_child(h.btn("Set it free", func() -> void: h._confirm("Let %s go?" % Beasts.call_name(b), "It goes back to the mountains for good. Virtue +2, and beasts remember kindness.", "Set it free", func() -> void:
		Beasts.release(g, b)
		_at = -1)))

func _change(b: Dictionary) -> void:
	var first := Beasts.awaits(b) == "form"
	h.body.add_child(h.section("The change of form 化形" if first else "The last change 蜕变"))
	h.body.add_child(h.lab("It has stopped eating and looks at you. Which way should it go? It cannot be undone.", 16))
	for k: String in Beasts.roads(b):
		var r: Dictionary = Beasts.FORMS[k] if first else Beasts.RISES[k]
		var next := b.duplicate()
		next["form" if first else "rise"] = k
		h.body.add_child(h._card(h.row([BeastView.make(next, 92), h.col([h.lab(r.name if Zh.on else "%s %s" % [r.name, r.han], 18, Look.GOLD, true), h.lab(r.text, 16), h.lab("Whoever keeps it: %s" % Items.stat_text(r.plus).to_lower(), 16, Look.MUTED)], 0)], 10), func() -> void:
			if Beasts.change(g, b, k):
				h.main.sfx.play("gong", 1.2, -6)
				h.main.save()))

func _food(b: Dictionary) -> void:
	h.body.add_child(h.section("What it eats"))
	if b.tier >= 4:
		h.body.add_child(h.lab("It is fully grown, and eats for company.", 16, Look.MUTED))
	h.body.add_child(h.flow(Beasts.DIETS.keys().map(func(k: String) -> Button: return h.chip(Beasts.DIETS[k].name, b.diet == k, func() -> void: if k != "rice" or b.temper != "proud": b.diet = k))))
	h.body.add_child(h.lab("%s.%s" % [Beasts.DIETS[b.diet].text, " It loves this" if b.taste == b.diet else ""] if b.taste == b.diet else Beasts.DIETS[b.diet].text + ".", 16, Look.MUTED))
	if b.temper == "proud": h.body.add_child(h.lab("It will not touch plain rice.", 16, Look.MUTED))
	if b.tier >= 4 or Beasts.awaits(b): return
	var cores: Array = Data.ELS.filter(func(e: String) -> bool: return g.cores.get(e, 0) > 0)
	if cores.is_empty() and g.elixirs.is_empty(): return
	if Beasts.fed(g, b):
		h.body.add_child(h.lab("It has had something strong today. Tomorrow again.", 16, Look.GOLD))
		return
	for e: String in cores:
		var w := Beasts.core_worth(b, e)
		h.body.add_child(h._card(h.row([FireView.thing("core_" + e), h.col([h.lab(Furnace.core_name(e), 17, Look.EL[e], true), h.lab("%s. Growth +%d" % [w[2], w[0]], 16, Look.tone("bad") if w[1] < 0 else Look.MUTED)], 0), h.lab(str(g.cores[e]), 17, Look.GOLD, true, false)], 8), func() -> void:
			if Beasts.feed_core(g, b, e): h.main.sfx.play("good", 0.9)))
	for x: Dictionary in g.elixirs.slice(0, 3):
		h.body.add_child(h._card(h.col([h.lab(x.name, 17, Look.TEXT, true), h.lab("A pill of our own. Growth +%d" % (14 + 7 * x.grade), 16, Look.MUTED)], 0), func() -> void:
			if Beasts.feed_elixir(g, b, x): h.main.sfx.play("good", 0.9)))

func _side(b: Dictionary, d: Dictionary) -> void:
	h.body.add_child(h.section("At whose side"))
	if d.is_empty():
		h.body.add_child(h.lab("It belongs to nobody. Once it is grown a little, it helps to guard the garden.", 16, Look.MUTED))
		h.body.add_child(h.btn("Entrust it to someone", func() -> void:
			_choose("Entrust %s" % Beasts.call_name(b), "It keeps all its trust with its favourite, and loses some with anyone else.", g.disciples.filter(func(o: Dictionary) -> bool: return Beasts.may_keep(g, b, o) == ""),
				func(o: Dictionary) -> String: return "Its favourite" if b.like == o.id else "Beasts %d" % int(o.skills.beast), func(o: Dictionary) -> void: if Beasts.entrust(g, b, o): h.main.sfx.play("good")), true))
		return
	if b.pact:
		h.body.add_child(h.lab("Bound by blood 血契", 17, Look.CINNABAR.lightened(0.25), true))
		h.body.add_child(h.flow(Beasts.DUTIES.keys().map(func(k: String) -> Button: return h.chip(Beasts.DUTIES[k][0], b.duty == k, func() -> void: b.duty = k))))
		h.body.add_child(h.lab(Beasts.DUTIES[b.duty][1] + ".", 16, Look.MUTED))
		return
	var no := Beasts.pact_problem(g, b)
	h.body.add_child(h.lab(no + "." if no else "They are ready. A drop of blood from each, and it fights beside %s from then on. If one dies, the other will never quite recover." % Lives.short(d), 16, Look.MUTED if no else Look.TEXT))
	if not no: h.body.add_child(h.btn("Bind them by blood 血契", func() -> void: h._confirm("Bind them?", "%s and %s, for life." % [Lives.short(d), Beasts.call_name(b)], "Bind them", func() -> void:
		if Beasts.bind(g, b): h.main.sfx.play("gong", 1.2, -6)
		h.main.save()), true))
	if g.disciples.has(d): h.body.add_child(h.btn("Take it back to the garden", func() -> void: h._confirm("Take %s back?" % Beasts.call_name(b), "%s will be hurt by it." % Lives.short(d), "Take it back", func() -> void: Beasts.fetch(g, b))))

func _rename(b: Dictionary) -> void:
	var v := h._modal("Its name", "", true)
	var e := LineEdit.new()
	e.text = Zh.of(Beasts.call_name(b)) if Zh.on else Beasts.call_name(b)
	e.max_length = 12
	e.custom_minimum_size.y = 48
	e.select_all_on_focus = true
	v.add_child(e)
	v.add_child(h.btn("Call it this", func() -> void:
		Beasts.rename(b, e.text)
		h.close_modal(), true))
