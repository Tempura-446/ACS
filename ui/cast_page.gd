class_name CastPage
extends RefCounted
## People one remembers 人物: who is close to the master, who might be worth knowing, an hour together, what somebody was before
## the mountain, and the book of lives.

var h: Hud
var g: Dictionary:
	get: return h.g

func sig(d: Dictionary) -> Array:
	var i := Cast.of(g, d)
	return [int(i.trust / 2), i.saw, i.knows.size(), i.n, i.end, i.eye, Cast.left(g), Cast.time_problem(g, "walk", d)]

# --- on somebody's own page ---

## How close they are, and what an hour could be spent on.
func company(d: Dictionary) -> void:
	if Myself.is_me(d): return
	var i := Cast.of(g, d)
	h.body.add_child(h.section("Between the two of you: %s" % Cast.word(g, d).to_lower()))
	h.body.add_child(h.row([h.lab("Closeness", 16, Look.MUTED, false, false), h.bar(func() -> float: return Cast.trust(g, d) / 100.0, Look.CINNABAR, 10),
		h.live(h.lab("", 16, Look.TEXT, true, false), "text", func() -> String: return str(int(Cast.trust(g, d))))]))
	if Cast.has_past(d) and i.n < 3: h.body.add_child(h.lab("At %d they will tell you %s." % [Cast.STEPS[i.n], ["something about themselves", "what really happened", "how it ends, and ask you"][i.n]], 16, Look.MUTED))
	if Cast.pupil(g, d): h.body.add_child(h.lab("Your own pupil. They grow closer to you every day.", 16, Look.GOLD))
	else: h.body.add_child(h.chip("You keep an eye on them" if i.eye else "Keep an eye on them", i.eye, func() -> void:
		if not Cast.watch(g, d): h.toast("You cannot keep an eye on more than %d people" % Cast.EYES, "info")
		h.main.save()))
	if i.saw: h.body.add_child(h.lab(Origins.QUIRKS[i.quirk].notice % Lives.short(d), 16, Look.TEXT))
	h.body.add_child(h.section("An hour together 相处"))
	var why := ""
	for k: String in Origins.TIME:
		var no := Cast.time_problem(g, k, d)
		var way: Dictionary = Origins.TIME[k]
		var tag: String = ["They love this", "They like it", "Not for them"][Cast.taste(g, d, k)] if k in i.knows else "Not tried yet"
		var head := [h.lab(way.name, 18, Look.TEXT if no == "" else Look.MUTED, true)]
		if way.cost: head.append(h.cost_row(way.cost))
		head.append(h.lab(tag, 16, Look.GOLD if k in i.knows and Cast.taste(g, d, k) == 0 else Look.MUTED, false, false))
		var c := h._card(h.col([h.row(head), h.lab(way.desc, 16, Look.MUTED)], 0), func() -> void:
			if Cast.spend(g, k, d):
				h.toast("You set out to find %s." % Lives.short(d), "info")
				h.main.save()
			else: h.toast(Cast.time_problem(g, k, d), "info"))
		if no: c.modulate.a = 0.55
		h.body.add_child(c)
		if no: why = no
	h.body.add_child(h.lab(why if why else ("You have time for one more hour today." if Cast.left(g) == 1 else "You have time for %d hours of company today." % Cast.left(g)), 16, Look.MUTED))

## On the page about their life: what they said they were, what they were, and what became of it.
func past(d: Dictionary) -> void:
	if Myself.is_me(d): return
	var i := Cast.of(g, d)
	h.body.add_child(h.section("Before the mountain 身世"))
	if not Cast.has_past(d): h.body.add_child(h.lab("They have never lived anywhere else.", 16, Look.MUTED))
	else:
		h.body.add_child(h.lab(Origins.PLAIN[i.plain] + ".", 17))
		if i.n:
			h.body.add_child(h.lab("That was not all of it: %s." % Origins.LIST[i.k].name.to_lower(), 18, Look.GOLD, true))
			for x: Array in i.did:
				var t: Dictionary = Tales.LIST[x[0]]
				h.body.add_child(h.row([h.lab(t.title, 16, Look.TEXT, true), h.lab(Tales._words(g, {"who": d.id, "sect": i.sect}, t.options[x[1]].label), 16, Look.MUTED)], 10))
		if i.n < 3: h.body.add_child(h.lab("%d of 3 chapters heard" % i.n if i.n else "They have not said more than that yet.", 16, Look.MUTED))
	if i.end:
		var x := Cast.ending(d)
		h.body.add_child(h._card(h.col([h.lab(x.name, 19, Look.GOLD, true), h.lab(x.text, 16), h.lab(Items.stat_text(x.plus) + ".", 16, Look.tone("good"))], 4), func() -> void: write(Cast.life(g, d), d.name, d)))
	h.body.add_child(h.btn("Read their life so far 列传", func() -> void: write(Cast.life(g, d), d.name, d)))

func write(lines: Array, name: String, face: Dictionary, mark := "") -> void:
	var v := h._modal(name, "", true)
	v.add_child(_middle(Portrait.make(face, 128)))
	if mark: v.add_child(h.lab(mark, 18, Look.GOLD, true))
	for s: String in lines: v.add_child(h.lab(s, 17))
	v.add_child(h.btn("Close the book", h.close_modal, true))

static func _middle(c: Control) -> Control:
	c.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return c

## The painting that goes with somebody's past, once there is one.
func picture(v: Control) -> void:
	if not (g.event.id == "cast" or str(g.event.id).begins_with("past_")): return
	var k: String = Person.any(g, g.event.who).inner.k
	var made := Pictures.find("pasts/" + k, Vector2i(388, 236)) if k else null
	if not made: return
	var t := TextureRect.new()
	t.texture = made
	t.custom_minimum_size = Vector2(0, 200)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	v.add_child(t)
	v.move_child(t, 1)

# --- the page about all of them ---

## At the top of the list of disciples.
func strip() -> void:
	var them := Cast.circle(g)
	var c := h.col([h.lab("People you know 人物", 19, Look.GOLD, true)], 6)
	if them: c.add_child(h.row(them.slice(0, 6).map(func(d: Dictionary) -> Control: return Portrait.make(d, 48)), 6))
	c.add_child(h.lab("%d close to you, and others worth knowing. Their pasts, their habits, and the book of lives." % them.size(), 16, Look.MUTED))
	h.body.add_child(h._card(c, show))

func show() -> void:
	h.close_modal()
	h._tall = true
	h._open_sheet("cast", "People you know 人物", func() -> String: return str([Cast.circle(g).map(func(d: Dictionary) -> Array: return [d.id, int(Cast.trust(g, d) / 4), d.inner.n]), Cast.watched(g), g.cast.book.size(), int(g.time / Data.HOUR / 2)]), _body)

func _body() -> void:
	h.hint("cast", "Nobody can know a hundred people. Choose a few, and give them an hour now and then. They like different things, have habits, and once they trust you they tell you what they were before. How that ends is partly up to you.")
	var them := Cast.circle(g)
	h.body.add_child(h.section("Close to you"))
	if them.is_empty(): h.body.add_child(h.lab("Nobody yet. Take a pupil of your own, or open somebody's page and keep an eye on them.", 17, Look.MUTED))
	else: h.body.add_child(h.grid(them.map(func(d: Dictionary) -> Control: return _tile(d, Cast.ending(d).name if Cast.of(g, d).end else ("Your pupil" if Cast.pupil(g, d) else Cast.word(g, d))))))
	if g.duels.list:
		h.body.add_child(h.section("Measuring themselves by each other 较劲"))
		h.body.add_child(h.grid(g.duels.list.filter(func(r: Dictionary) -> bool: return Person.any(g, r.a) and Person.any(g, r.b)).map(_pair), 2))
	var new_ := Cast.worth(g)
	if new_:
		h.body.add_child(h.section("Worth knowing"))
		h.body.add_child(h.grid(new_.map(func(x: Array) -> Control: return _tile(x[0], x[1], true)), 2))
	h.body.add_child(h.section("The book of lives 列传"))
	if g.cast.book.is_empty(): h.body.add_child(h.lab("Empty so far. Whoever dies or leaves, and meant something here, is written down in it.", 16, Look.MUTED))
	for i: int in range(g.cast.book.size() - 1, -1, -1):
		var b: Dictionary = g.cast.book[i]
		h.body.add_child(h._card(h.row([Portrait.make(b.face, 52), h.col([h.lab(b.name, 18, Look.TEXT, true)] + ([h.lab(b.mark, 16, Look.GOLD, true)] if b.mark else []) + [h.lab(b.lines[-1], 16, Look.MUTED)], 0)], 10), func() -> void: write(b.lines, b.name, b.face, b.mark)))

## Somebody, how near they are, and a word about them.
func _tile(d: Dictionary, word: String, new_ := false) -> Control:
	var said := h.lab(word, 14, Look.MUTED if new_ else Look.GOLD)
	said.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var near := h.bar(func() -> float: return Cast.trust(g, d) / 100.0, Look.CINNABAR, 6)
	return h.tile(Portrait.make(d, 70), Lives.short(d), func() -> void:
		h._tab = "Talk"
		h.open_disciple(d.id), {"under": h.col([said] if new_ else [said, near], 2), "sign": Tile.work(d)})

## Two of them, and how it stands.
func _pair(r: Dictionary) -> Control:
	var a := Person.any(g, r.a)
	var b := Person.any(g, r.b)
	var score := h.lab("%d : %d" % [r.won[0], r.won[1]], 20, Look.GOLD, true, false)
	score.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var both := h.row([Portrait.make(a, 46), score, Portrait.make(b, 46)], 6)
	both.alignment = BoxContainer.ALIGNMENT_CENTER
	return h.tile(both, "%s, %s" % [Lives.short(a), Lives.short(b)], func() -> void: rivals(r), {"lines": 1})

func rivals(r: Dictionary) -> void:
	var a := Person.any(g, r.a)
	var b := Person.any(g, r.b)
	if a.is_empty() or b.is_empty(): return
	var v := h._modal("%s and %s" % [Lives.short(a), Lives.short(b)], "It is about this: %s." % Rivalry.over(r), true)
	var score := h.lab("%d : %d" % [r.won[0], r.won[1]], 30, Look.GOLD, true, false)
	score.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var both := h.row([Portrait.make(a, 100), score, Portrait.make(b, 100)], 16)
	both.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(both)
	v.add_child(h.lab("It looks like the beginning of a friendship." if r.lean >= 2 else ("There is less and less laughing." if r.lean <= -2 else "It could go either way."), 17, Look.tone("good") if r.lean >= 2 else (Look.tone("bad") if r.lean <= -2 else Look.MUTED)))
	if not Rivalry.near(g, r): v.add_child(h.lab("Keep an eye on one of them, and you will be asked what you think of it.", 16, Look.MUTED))
	v.add_child(h.flow([a, b].map(func(d: Dictionary) -> Control: return h.btn("See %s" % Lives.short(d), func() -> void:
		h.close_modal()
		h.open_disciple(d.id))) + [h.btn("Close", h.close_modal, true)]))

