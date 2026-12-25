class_name StatsPage
extends RefCounted
## One person on one page: attributes, roots, nature, skills, how they stand in a fight, and what haunts them.
## Everything can be touched to learn what it does and where it comes from.

var h: Hud
var g: Dictionary:
	get: return h.g

func show(d: Dictionary) -> void:
	h.hint("self", "Touch anything here to see what it does and what makes it so. Attributes change slowly, with practice, with each new realm, and in a revelation.")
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
	var b := h.btn(Data.TRAITS[t][0], func() -> void: _tell(Data.TRAITS[t][0], Data.TRAITS[t][1] + (" A gift of sudden revelation." if gift else ""), _touch(t)))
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
