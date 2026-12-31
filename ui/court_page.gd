class_name CourtPage
extends RefCounted
## The great hall 宗门大殿: calling everyone together, the rule on the wall, and the treasure on show.

const PIC := {"talk": "banners/book", "praise": "things/gong", "settle": "tenets/mercy", "rule": "things/inkstone",
	"early": "signs/rooster", "still": "tenets/silence", "table": "things/bowl", "blade": "items/sword-plain"}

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
	h._open_sheet("court", "Great hall 宗门大殿", func() -> String: return str([kind, who, pair, rule, Court.grade(g), Court.problem(g), g.court.on.size(), Court.present(g).size() if g.court.on else 0, g.court.rule, g.court.show, Court.treasures(g).size(), g.disciples.size(), Court.quarrels(g).map(func(q: Array) -> Array: return [q[0].id, q[1].id])]), _body, [], show)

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
	var here := Court.present(g)
	h.body.add_child(_beside(PIC[on.kind], h.col([h.lab("%s %s" % [Court.KINDS[on.kind].name, Court.KINDS[on.kind].han], 19, Look.GOLD, true),
		h.lab("%d of %d are here." % [here.size(), g.disciples.size()], 17)], 2)))
	h.body.add_child(h.bar(func() -> float: return clampf(1.0 - (g.court.on.until - g.time) / float(Court.LONG * Data.HOUR), 0, 1) if g.court.on else 1.0, Look.GOLD, 12))
	if here: h.body.add_child(h.flow(here.slice(0, 14).map(func(d: Dictionary) -> Control: return Portrait.make(d, 44))))

func _pic(k: String, px := Vector2(80, 58)) -> Control: return Tile.pic(func() -> Texture2D: return Tile.picture(k), px)

func _choose() -> void:
	h.body.add_child(h.grid(Court.KINDS.keys().map(func(k: String) -> Control: return h.tile(_pic(PIC[k], Vector2(72, 54)), Court.KINDS[k].name, func() -> void: kind = k, {"call": kind == k})), 4))
	var at := h.body.get_child_count()
	var ready := true
	var n := Court.grade(g)
	match kind:
		"talk": h.body.add_child(h.lab("Everyone who listens gathers Qi with +%d%% for a day, and gains %d insight." % [Court.TALK[n], n + 1], 16, Look.MUTED))
		"praise":
			h.body.add_child(h.lab("Loyalty +6 and a mood that lasts for days. Friends are glad for them. Rivals and the proud are not.", 16, Look.MUTED))
			# Whoever is least sure of us comes first: a word does most for them.
			var line: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not Myself.is_me(d))
			line.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.loyal < b.loyal)
			_several("praise", line, func(d: Dictionary) -> Control: return h.tile(Portrait.make(d, 58), Lives.short(d), func() -> void: who = d.id, {"call": who == d.id, "under": _mid("Loyalty %d" % int(d.loyal), Look.MUTED)}), 8, 4)
			ready = not Person.find(g, who).is_empty()
		"settle":
			var all := Court.quarrels(g)
			h.body.add_child(h.lab("Both sides are heard. It mends %d points between them and ends a feud." % Court.PEACE[n] if all else "Nobody here is at odds with anybody.", 16, Look.MUTED))
			_several("settle", all, func(q: Array) -> Control: return h.tile(_two(q[0], q[1]), "%s and %s" % [Lives.short(q[0]), Lives.short(q[1])], func() -> void: pair = [q[0].id, q[1].id], {"call": pair == [q[0].id, q[1].id], "under": _mid("%d" % int(q[2]), Look.tone("bad"))}), 6, 2)
			ready = all.any(func(q: Array) -> bool: return pair == [q[0].id, q[1].id])
		"rule":
			h.body.add_child(h.lab("One rule holds at a time, for as long as the hall stands.", 16, Look.MUTED))
			h.body.add_child(h.grid(Court.RULES.keys().map(func(k: String) -> Control: return h.tile(_pic(PIC[k]), Court.RULES[k].name, func() -> void: rule = k, {"call": rule == k, "under": _effects(k)})) + [h.tile(_pic("things/broom"), "No rule", func() -> void: rule = "", {"call": rule == ""})], 2))
			ready = rule != g.court.rule
	var no := Court.problem(g)
	var text: String = no if no else ("Call everyone together" if ready else {"praise": "Choose somebody", "settle": "Choose a quarrel"}.get(kind, "This rule holds already"))
	var b := h.btn(text, func() -> void:
		if Court.begin(g, kind, pair[0] if kind == "settle" else who, pair[1], rule): h.main.sfx.play("good"), true)
	b.disabled = no != "" or not ready
	h.body.add_child(b)
	h.body.move_child(b, at)  # above the faces, or one would have to look for it

func _several(key: String, all: Array, make: Callable, n: int, across: int) -> void:
	var some: Array = h.few(key, all, make, n, Callable(), "Show more: %d" if key == "praise" else "%d more quarrels")
	var rest: Control = some.pop_back() if some and some[-1] is Button else null
	if some: h.body.add_child(h.grid(some, across))
	if rest: h.body.add_child(rest)

func _mid(text: String, c: Color) -> Label:
	var l := h.lab(text, 15, c, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

func _two(a: Dictionary, b: Dictionary) -> Control:
	var r := h.row([Portrait.make(a, 52), Portrait.make(b, 52)], 10)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	return r

func _effects(k: String) -> BoxContainer:
	var r: Dictionary = Court.RULES[k]
	var parts := []
	for x: Array in [["work", "Work %+d%%"], ["qi", "Qi %+d%%"], ["attack", "Blows %+d%%"], ["mood", "Mood %+d"]]: if r.has(x[0]): parts.append(h.lab(x[1] % r[x[0]], 15, Look.signed_color(r[x[0]]), true, false))
	var out := h.row(parts, 8)
	out.alignment = BoxContainer.ALIGNMENT_CENTER
	return out

func _rule_text(k: String) -> Control:
	var said := _effects(k)
	said.alignment = BoxContainer.ALIGNMENT_BEGIN
	return _beside(PIC[k], h.col([h.lab("%s %s" % [Court.RULES[k].name, Court.RULES[k].han], 18, Look.TEXT, true), said], 2))

func _beside(k: String, words: Control) -> Control:
	var pic := _pic(k, Vector2(64, 52))
	pic.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return h.row([pic, words], 10)

func _shown() -> void:
	var all := Court.treasures(g)
	h.body.add_child(h.lab("A treasure there is only one of may hang here. Everyone's mood %+d, and fame grows every other day. But raiders and other sects will know exactly where it is." % Court.HUNG if all else "Treasures there is only one of can hang here, once one lies in our stores.", 16, Look.MUTED))
	if all: h.body.add_child(h.flow(all.map(func(it: Dictionary) -> Button: return h.chip(it.name, g.court.show == it.unique, func() -> void: Court.hang(g, it.unique))) + [h.chip("Nothing", Court.hung(g).is_empty(), func() -> void: Court.hang(g, ""))]))
