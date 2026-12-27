class_name HeavenPage
extends RefCounted
## The will of heaven 天道: chosen before a sect is founded, and read again (or eased) afterwards.

var h: Hud
var g: Dictionary:
	get: return h.g

const SEALS := {"steady": ["常", "metal"], "idle": ["静", "water"], "fickle": ["变", "fire"]}

static func fresh() -> Dictionary: return {"way": "steady", "step": 0, "grow": 1, "foe": 1, "seed": -1}

static func seal(key: String, px: int, on := true) -> Control:
	var made := Pictures.find("heavens/" + key, Vector2i(80, 80))
	if made: return ItemArt.make(made, px, Look.GOLD if on else Look.LINE, Look.GOLD)
	return SignSeal.make(SEALS[key][0], SEALS[key][1], px, on, on) if SEALS.has(key) else SignSeal.make((Heaven.NINE[int(key) - 1][1] as String)[0], "earth", px, on, on)

## One line for the page where a sect is founded.
static func summary(how: Dictionary) -> String:
	if how.step: return "%s. The nine heavens, step %d" % [Heaven.WAYS[how.way].name, how.step]
	var out: String = Heaven.WAYS[how.way].name
	if how.grow != 1: out += ". People grow %s" % (Heaven.GROW[how.grow][0] as String).to_lower()
	if how.foe != 1: out += ". Enemies hit %s" % (Heaven.FOE[how.foe][0] as String).to_lower()
	return out

func card(how: Dictionary, press: Callable) -> Control:
	return h._card(h.row([seal(str(how.step) if how.step else how.way, 48), h.col([h.lab("The will of heaven 天道", 18, Look.TEXT, true), h.lab(summary(how), 16, Look.MUTED)], 2)], 10), press)

## Before the first day. `how` is changed in place; `again` draws the page that sent us here.
func choose(how: Dictionary, again: Callable, no := false) -> void:
	var v := h._modal("The will of heaven 天道", "Who watches over this sect, and how hard it will be.", true)
	var redo := func() -> void: choose(how, again)
	var way := func(k: String) -> void:
		v.add_child(h._card(h.row([seal(k, 48, how.way == k), h.col([h.lab("%s %s" % [Heaven.WAYS[k].name, Heaven.WAYS[k].han], 18, Look.GOLD if how.way == k else Look.TEXT, true), h.lab(Heaven.WAYS[k].text, 16, Look.MUTED)], 2)], 10), func() -> void:
			how.way = k
			redo.call()))
	for k: String in Heaven.WAYS: way.call(k)
	if how.step == 0: _dials(v, how, redo)
	_nine(v, how, redo)
	v.add_child(h.section("A word from a friend"))
	v.add_child(h.lab("Eight letters found the same valley with the same three people, under the same heaven. Both of you need the same version of the game.", 16, Look.MUTED))
	var e := LineEdit.new()
	e.placeholder_text = "XXXX-XXXX"
	e.max_length = 12
	e.custom_minimum_size.y = 48
	if how.seed >= 0: e.text = Heaven.word(how.seed, how.hard, how)
	v.add_child(e)
	v.add_child(h.btn("Use this word", func() -> void:
		var said := Heaven.read(e.text)
		if said: how.merge(said, true)
		choose(how, again, said.is_empty())))
	if no: v.add_child(h.lab("That is not one of our words. Look at it once more.", 16, Look.tone("bad")))
	elif how.seed >= 0: v.add_child(h.row([h.lab("This valley is chosen.", 16, Look.tone("good")), h.btn("Any valley", func() -> void:
		how.seed = -1
		redo.call())]))
	v.add_child(h.btn("Done", again, true))

func _dials(v: VBoxContainer, how: Dictionary, redo: Callable) -> void:
	for x: Array in [["grow", "How fast people grow", Heaven.GROW], ["foe", "How hard enemies hit", Heaven.FOE]]:
		v.add_child(h.lab(x[1], 17, Look.GOLD, true))
		var line := h.row([], 6)
		for i: int in x[2].size():
			var c := h.chip(x[2][i][0], how[x[0]] == i, func() -> void:
				how[x[0]] = i
				redo.call())
			c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			line.add_child(c)
		v.add_child(line)

func _nine(v: VBoxContainer, how: Dictionary, redo: Callable) -> void:
	v.add_child(h.section("The nine heavens 九重天"))
	var reach := Cycle.reach()
	if reach == 0 and how.step == 0:
		v.add_child(h.lab("They open once a sect of yours has raised a Golden Core.", 16, Look.MUTED))
		return
	v.add_child(h.lab("Each adds one rule to all those below it, and the fates laid out are better. Raise a Golden Core under the highest one open to you, and the next one opens.", 16, Look.MUTED))
	var line := []
	for i in Heaven.NINE.size() + 1:
		var c := h.chip("None" if i == 0 else str(i), how.step == i, func() -> void:
			how.step = i
			redo.call())
		c.disabled = i > maxi(reach, how.step)
		c.custom_minimum_size = Vector2(48, 48)
		line.append(c)
	v.add_child(h.flow(line))
	rules(v, how.step)

func rules(v: VBoxContainer, step: int) -> void:
	for i in step: v.add_child(h.row([seal(str(i + 1), 34), h.lab(Heaven.NINE[i][0] + ".", 16, Look.TEXT if i == step - 1 else Look.MUTED)], 8))

## During a game: what was chosen, the word for a friend, and the two dials while no heaven is being climbed.
func show() -> void:
	var how: Dictionary = g.heaven
	var v := h._modal("The will of heaven 天道", "", true)
	v.add_child(h.row([seal(how.way, 56), h.col([h.lab("%s %s" % [Heaven.WAYS[how.way].name, Heaven.WAYS[how.way].han], 19, Look.GOLD, true), h.lab(Heaven.WAYS[how.way].text, 16, Look.MUTED), h.lab("Difficulty: %s" % Data.HARD[g.hard][0], 16)], 2)], 10))
	if how.step:
		v.add_child(h.section("Heaven %d %s" % [how.step, Heaven.NINE[how.step - 1][1]]))
		rules(v, how.step)
	else: _dials(v, how, show)
	var word := Heaven.word_of(g)
	if word:
		v.add_child(h.section("A word for a friend"))
		var l := h.lab(word, 28, Look.GOLD, true)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
		v.add_child(h.lab("Whoever founds a sect with it gets this valley and these first three people.", 16, Look.MUTED))
		v.add_child(h.btn("Copy the word", func() -> void:
			DisplayServer.clipboard_set(word)
			h.toast("Copied.", "good")))
	v.add_child(h.btn("Close", h.close_modal, true))
