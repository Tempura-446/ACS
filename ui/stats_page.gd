class_name StatsPage
extends RefCounted
## One person on one page: attributes, roots, nature, skills, how they stand in a fight, and what haunts them.
## Everything can be touched to learn what it does and where it comes from.

var h: Hud
var g: Dictionary:
	get: return h.g

func show(d: Dictionary) -> void:
	h.hint("self", "Touch anything here to see what it does and what makes it so. Attributes change slowly, with practice, with each new realm, and in a revelation.")
	_plate(d)
	_facts(d)
	h.body.add_child(webs(d, true, true))
	h.body.add_child(h.section("Nature"))
	h.body.add_child(h.flow(d.traits.map(func(t: String) -> Button: return tag(t))))
	h.body.add_child(h.lab(Mind.temper_text(d), 16, Look.MUTED))
	h.body.add_child(h.section("Battle skills 战斗"))
	skills(h.body, d, Stats.BATTLE)
	_numbers(d)
	h.body.add_child(h.section("Lifestyle skills 生活"))
	skills(h.body, d, Stats.life(), 4)
	h.body.add_child(h.section("Obsessions 执念"))
	_seals(d)

func _facts(d: Dictionary) -> void:
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 6)
	for x: Array in [["Age", str(Lives.age(g, d))], ["May live to", str(Lives.lifespan(d)) if Lives.lifespan(d) < 9999 else "no end"], ["Foes beaten", str(d.kills)], ["Purse", str(int(d.purse))]]:
		var name := h.lab(x[0], 16, Look.MUTED, false, false)
		name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(name)
		grid.add_child(_box(x[1]))
	h.body.add_child(grid)

func _box(text: String) -> PanelContainer:
	var p := PanelContainer.new()
	var s := Look.box(Look.INK, 0, 5, Look.LINE, 1)
	s.content_margin_left = 10
	s.content_margin_right = 10
	p.add_theme_stylebox_override("panel", s)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var l := h.lab(text, 16, Look.TEXT, true, false)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(l)
	return p

## The six attributes and the five roots, side by side.
func webs(d: Dictionary, six: bool, roots: bool) -> Control:
	var all := []
	if six:
		var keys: Array = Stats.SIX.keys()
		var w := WebChart.make(Vector2(206, 212), keys.map(func(k: String) -> String: return Stats.SIX[k].name), keys.map(func(k: String) -> float: return float(Stats.of(d, k))), 24.0, 10.0)
		w.size_flags_stretch_ratio = 1.15
		w.picked.connect(func(i: int) -> void: _six(d, keys[i]))
		all.append(w)
	if roots:
		var w := WebChart.make(Vector2(172, 212), Data.ELS.map(func(e: String) -> String: return Data.EL_NAME[e]), Data.ELS.map(func(e: String) -> float: return float(d.roots[e])), 100.0, 0.0, Data.ELS.map(func(e: String) -> Color: return Look.EL[e]))
		w.picked.connect(func(i: int) -> void: _root(d, Data.ELS[i]))
		all.append(w)
	return h.row(all, 2)

func tag(t: String) -> Button:
	var gift: bool = t in Data.TRAITS.keys().slice(Data.BORN)
	var b := h.btn(Data.TRAITS[t][0], func() -> void: _tell(Data.TRAITS[t][0], Data.TRAITS[t][1] + (" A gift of sudden revelation." if gift and t not in ["beastborn", "herbborn", "treeborn", "toolborn", "lotusborn", "twicelived"] else ""), _touch(t)))
	b.custom_minimum_size.y = 40
	for s: String in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(s, Look.box(Look.RAISED, 0, 8, Look.GOLD if gift or t == "prodigy" else Look.LINE, 1))
	if gift or t == "prodigy": b.add_theme_color_override("font_color", Look.GOLD)
	return b

func _touch(t: String) -> Array:
	return Stats.TRAIT.get(t, {}).keys().map(func(k: String) -> Array: return [Stats.SIX[k].name, Stats.TRAIT[t][k]])

func skills(into: Control, d: Dictionary, keys: Array, across := 5) -> void:
	var grid := GridContainer.new()
	grid.columns = across
	grid.add_theme_constant_override("h_separation", 2)
	grid.add_theme_constant_override("v_separation", 6)
	for k: String in keys: grid.add_child(_touchable(Medal.make(d, k), func() -> void: _skill(d, k)))
	into.add_child(grid)

## Anything drawn by hand, made touchable without a frame.
func _touchable(c: Control, cb: Callable) -> Button:
	var b := Button.new()
	b.custom_minimum_size = c.custom_minimum_size
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for s: String in ["normal", "hover", "pressed", "focus"]: b.add_theme_stylebox_override(s, Look.box(Color(Look.GOLD, 0.14 if s == "pressed" else 0.0), 0, 0))
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	b.add_child(c)
	b.pressed.connect(cb)
	return b

func _numbers(d: Dictionary) -> void:
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	for x: Array in [["Attack", "%.0f" % Person.attack(d), "What one blow does before armour. Fighting, Qi Sense, realm, law, weapon and arts all feed it."],
		["Armour", "%d%%" % roundi(Person.armor(d) * 100), "How much of every blow is turned aside. It comes from Guard, stage and what they wear, and never passes 60%."],
		["Health", "%d" % Person.max_hp(d), "Grows with every stage, with Bone, and with what they wear."],
		["Dodge", "%d%%" % roundi(Stats.dodge(d)), "The chance that a blow meets nothing at all. It comes from Sense and Footwork."],
		["Critical", "%d%%" % roundi(Stats.crit(d)), "The chance to land a blow for 1.8 times as much. It comes from Luck and Fighting."],
		["Pace", "x%.2f" % (Brain.pace(d) / Brain.SPEED), "How fast they cross open ground, next to an ordinary person. Each realm adds 12%, and each level of Footwork 1%."]]:
		var name := h.lab(x[0], 16, Look.MUTED, false, false)
		name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var c := h.col([name, _box(x[1])], 3)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.custom_minimum_size = Vector2(100, 58)
		grid.add_child(_touchable(c, func() -> void: _tell(x[0], x[2], [])))
	h.body.add_child(grid)
	h.body.add_child(h.btn(Elements.person_text(d), func() -> void: Ladder.ring(h, Elements.strikes(d))))

func _seals(d: Dictionary) -> void:
	var pulls := Stats.pulls(g, d)
	var line := "Quiet for now. An inner demon past 40 takes the shape of the strongest one."
	if d.obsess: line = "%s has hold of them: %s. Bring their inner demon below 25 to free them: company, comfort, or a Still heart pill." % [Stats.OBSESS[d.obsess].name, Stats.obsess_text(d.obsess)]
	h.body.add_child(h.row([h.lab("Inner demon %d" % d.demon, 16, Look.TEXT, true, false), h.bar(func() -> float: return d.demon / 100.0, Look.CINNABAR, 10)]))
	h.body.add_child(h.lab(line, 16, Look.tone("bad") if d.obsess else Look.MUTED))
	var grid := GridContainer.new()
	grid.columns = 4
	for k: String in Stats.OBSESS: grid.add_child(_touchable(Seal.make(k, pulls[k], d.obsess == k), func() -> void: _tell("%s %s" % [Stats.OBSESS[k].name, Stats.OBSESS[k].han], "%s While it rules them: %s." % [Stats.OBSESS[k].text, Stats.obsess_text(k)], [])))
	h.body.add_child(grid)

# --- what it means ---

func _tell(title: String, text: String, why: Array) -> void:
	var v := h._modal(title, text, true)
	if why: v.add_child(h.reasons(why))
	v.add_child(h.btn("Close", h.close_modal))

func _six(d: Dictionary, k: String) -> void:
	var x: Dictionary = Stats.SIX[k]
	var v := h._modal("%s %s, %d" % [x.name, x.han, Stats.of(d, k)], x.text, true)
	v.add_child(h.reasons(Stats.parts(d, k)))
	if Stats.practised(d, k) < Stats.PRACTICE:
		var have: float = d.grown.get(k, 0.0)
		v.add_child(h.row([h.lab("Next point", 16, Look.MUTED, false, false), h.bar(func() -> float: return fmod(have, 1.0), Look.GOLD, 10)]))
	v.add_child(h.lab("It grows with %s, up to %d points in a lifetime. Every new realm adds one more." % [x.by, Stats.PRACTICE], 16, Look.MUTED))
	v.add_child(h.btn("Close", h.close_modal))

func _root(d: Dictionary, e: String) -> void:
	var laws: Array = Data.LAWS.keys().filter(func(l: String) -> bool: return Data.LAWS[l].el == e)
	_tell("%s root, %d" % [Data.EL_NAME[e], d.roots[e]], "The stronger a root, the faster its law gathers Qi, and the likelier a breakthrough. Laws that grow from it: %s." % ", ".join(laws.map(func(l: String) -> String: return Data.LAWS[l].name)), [])

func _skill(d: Dictionary, k: String) -> void:
	var x: Dictionary = Stats.SKILLS[k]
	var n: int = d.flair[k]
	_tell("%s %s, %d of 20" % [x.name, x.han, d.skills[k]], x.text + (" " + ["No special talent.", "One star: learns it 40% faster.", "Two stars: learns it 80% faster.", "Three stars, a born master: learns it more than twice as fast."][n]), [])

## What a trial of hands shows of a stranger at the gate.
func brief(v: VBoxContainer, d: Dictionary) -> void:
	v.add_child(webs(d, true, false))
	var best: Array = Stats.SKILLS.keys()
	best.sort_custom(func(a: String, b: String) -> bool: return d.skills[a] + d.flair[a] * 3 > d.skills[b] + d.flair[b] * 3)
	skills(v, d, best.slice(0, 5))
	v.add_child(h.lab("Wants to: %s." % Data.AMBITIONS[d.ambition][0].to_lower(), 16))

# --- the name they have earned ---

func _plate(d: Dictionary) -> void:
	var b := h.btn("%s %s" % [Titles.LIST[d.title].name, Titles.LIST[d.title].han] if d.title else "Titleless", func() -> void: titles(d))
	b.add_theme_color_override("font_color", Look.GOLD if d.title else Look.MUTED)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.body.add_child(h.row([b, h.btn("Compare", func() -> void: choose(d))], 8))

func titles(d: Dictionary) -> void:
	var v := h._modal("What people call %s" % Lives.short(d), "A title comes from deeds. One is worn at a time.", true)
	for k: String in d.titles: v.add_child(h._card(h.col([h.row([h.lab("%s %s" % [Titles.LIST[k].name, Titles.LIST[k].han], 18, Look.GOLD, true), h.lab("Worn" if d.title == k else "", 16, Look.tone("good"), true, false)]),
		h.lab("%s. For %s." % [Items.stat_text(Titles.LIST[k].plus), Titles.need_text(k)], 16, Look.MUTED)], 0), func() -> void:
			Titles.wear(d, "" if d.title == k else k)
			h._rebuild(h._sheet_sig.call())
			titles(d)))
	var near: Array = Titles.LIST.keys().filter(func(k: String) -> bool: return not k in d.titles)
	var far := func(k: String) -> float: return float(Titles.count(g, d, Titles.LIST[k].count)) / Titles.LIST[k].need
	near.sort_custom(func(a: String, b: String) -> bool: return far.call(a) > far.call(b))
	v.add_child(h.section("Within reach"))
	for k: String in near.slice(0, 4):
		var x: Dictionary = Titles.LIST[k]
		var have: float = far.call(k)
		v.add_child(h.col([h.row([h.lab(x.name, 17, Look.TEXT, true), h.lab("" if x.get("plain", false) else "%d of %d" % [Titles.count(g, d, x.count), x.need], 16, Look.MUTED, true, false)]), h.bar(func() -> float: return have, Look.GOLD, 8),
			h.lab("%s. For %s." % [Items.stat_text(x.plus), Titles.need_text(k)], 16, Look.MUTED)], 2))
	v.add_child(h.btn("Close", h.close_modal))

# --- two people side by side ---

func choose(d: Dictionary) -> void:
	var v := h._modal("Compare %s with" % Lives.short(d), "", true)
	for o: Dictionary in g.disciples: if o.id != d.id: v.add_child(h._card(h.row([Portrait.make(o, 48), h.col([h.lab(o.name, 18, Look.TEXT, true), h.lab(Cultivation.title(o), 16, Look.MUTED)], 0)], 10), func() -> void: compare(d, o)))
	v.add_child(h.btn("Close", h.close_modal))

func compare(a: Dictionary, b: Dictionary) -> void:
	var v := h._modal("Side by side", "", true)
	var face := func(d: Dictionary, c: Color) -> Control:
		var name := h.lab(Lives.short(d), 19, c, true)
		var r: Control = h.row([Portrait.make(d, 56), h.col([name, h.lab(Cultivation.title(d), 16, Look.MUTED)], 0)], 8)
		r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		return r
	v.add_child(h.row([face.call(a, Look.GOLD), face.call(b, WebChart.COOL)], 8))
	var keys: Array = Stats.SIX.keys()
	var w := WebChart.make(Vector2(300, 230), keys.map(func(k: String) -> String: return Stats.SIX[k].name), keys.map(func(k: String) -> float: return float(Stats.of(a, k))), 24.0, 10.0)
	w.rival = keys.map(func(k: String) -> float: return float(Stats.of(b, k)))
	v.add_child(w)
	v.add_child(h.section("In a fight"))
	for x: Array in [["Attack", Person.attack(a), Person.attack(b), 80.0], ["Armour", Person.armor(a) * 100, Person.armor(b) * 100, 60.0], ["Health", Person.max_hp(a), Person.max_hp(b), 400.0], ["Dodge", Stats.dodge(a), Stats.dodge(b), 35.0], ["Critical", Stats.crit(a), Stats.crit(b), 40.0]]:
		v.add_child(Versus.make(x[0], x[1], x[2], maxf(maxf(x[1], x[2]), x[3] * 0.5)))
	for x: Array in [[a, Look.GOLD], [b, WebChart.COOL]]: v.add_child(h.lab("%s: %s." % [Lives.short(x[0]), Elements.person_text(x[0]).to_lower()], 16, x[1]))
	v.add_child(h.section("Battle skills"))
	for k: String in Stats.BATTLE: v.add_child(Versus.make(Zh.skill(k), a.skills[k], b.skills[k], 20.0))
	v.add_child(h.section("Lifestyle skills"))
	for k: String in Stats.life(): v.add_child(Versus.make(Zh.skill(k), a.skills[k], b.skills[k], 20.0))
	v.add_child(h.btn("Close", h.close_modal))

# --- finding the right person ---

## What the list of disciples can be sorted by: [key, name, how much, how it is written].
func orders() -> Array:
	var out := [["", "How they came", func(d: Dictionary) -> float: return -d.id, ""], ["realm", "Realm", func(d: Dictionary) -> float: return Cultivation.level(d) + d.qi * 0.00001, ""], ["might", "Strength", func(d: Dictionary) -> float: return Person.might(d), "%d"],
		["loyal", "Loyalty", func(d: Dictionary) -> float: return d.loyal, "%d"], ["mood", "Mood", func(d: Dictionary) -> float: return d.mood, "%d"], ["demon", "Inner demon", func(d: Dictionary) -> float: return d.demon, "%d"]]
	for k: String in Stats.SIX: out.append([k, Stats.SIX[k].name, func(d: Dictionary) -> float: return float(Stats.of(d, k)), "%d"])
	for k: String in Stats.SKILLS: out.append(["s_" + k, Zh.skill(k), func(d: Dictionary) -> float: return d.skills[k], "%d"])
	return out

func order(key: String) -> Array:
	for x: Array in orders(): if x[0] == key: return x
	return orders()[0]

func ask_order(now: String, cb: Callable) -> void:
	var v := h._modal("Sort by", "", true)
	var all := orders()
	var pick := func(x: Array) -> Button: return h.chip(x[1], x[0] == now, func() -> void:
		h.close_modal()
		cb.call(x[0]))
	v.add_child(h.flow(all.slice(0, 6).map(pick)))
	v.add_child(h.section("Attributes"))
	v.add_child(h.flow(all.slice(6, 12).map(pick)))
	v.add_child(h.section("Battle skills"))
	v.add_child(h.flow(all.slice(12, 12 + Stats.BATTLE.size()).map(pick)))
	v.add_child(h.section("Lifestyle skills"))
	v.add_child(h.flow(all.slice(12 + Stats.BATTLE.size()).map(pick)))
	v.add_child(h.btn("Close", h.close_modal))
