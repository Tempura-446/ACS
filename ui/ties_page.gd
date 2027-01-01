class_name TiesPage
extends RefCounted
## Everyone who matters to one person: family, teacher and student, friends, rivals, and you.

var h: Hud
var g: Dictionary:
	get: return h.g

const TONE := {"love": "e06a8a", "kin": "e0b153", "teach": "7fb8e8", "friend": "7ec27a", "foe": "e2604a", "plain": "a08c78"}

## Everyone tied to d: [{who, words, kind, v}], nearest first.
static func all(g_: Dictionary, d: Dictionary) -> Array:
	var out := []
	var everyone: Array = Person.everyone(g_) + g_.children
	for o: Dictionary in everyone:
		if o.id == d.id: continue
		var words := []
		var kind := ""
		var v: float = d.bonds.get(o.id, 0.0)
		if d.partner == o.id: words.append("Married")
		if o.id in d.parents: words.append("Parent")
		if d.id in o.get("parents", []): words.append("Child")
		if d.parents and o.get("parents", []) and d.parents.any(func(p: int) -> bool: return p in o.parents): words.append("Sibling")
		if d.master == o.id: words.append("Teacher")
		if d.student == o.id or o.get("master", -1) == d.id: words.append("Student")
		if d.feud == o.id: words.append("In a feud")
		if Rivalry.between(g_, d.id, o.id): words.append("Keeping score")
		kind = "love" if d.partner == o.id else ("foe" if d.feud == o.id else ("teach" if o.id in [d.master, d.student] or o.get("master", -1) == d.id else ("kin" if words else "")))
		if not kind: kind = "friend" if v >= 40 else ("foe" if v <= -30 else "plain")
		if not words: words.append(word(v))
		out.append({"who": o, "words": ", ".join(words), "kind": kind, "v": v, "near": absf(v) + {"love": 300, "kin": 200, "teach": 150, "foe": 60, "friend": 60, "plain": 0}[kind], "small": g_.children.has(o)})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.near > b.near)
	return out

static func word(v: float) -> String:
	for x: Array in [[70, "Sworn friend"], [40, "Close friend"], [15, "On good terms"], [-10, "Acquaintance"], [-30, "Strained"], [-60, "Rival"]]: if v >= x[0]: return x[1]
	return "Enemy"

func show(d: Dictionary) -> void:
	var ties := all(g, d)
	h.hint("ties", "The nearer and thicker the line, the more they mean to each other. Touch someone to see why.")
	var web := TiesWeb.new()
	web.mid = d
	web.ties = ties.slice(0, 8)
	web.custom_minimum_size = Vector2(380, 230 if ties.size() < 3 else (330 if ties.size() < 5 else 420))
	web.picked.connect(func(i: int) -> void: person(d, ties[i]))
	h.body.add_child(web)
	Kin.daily(g)
	if Kin.tree(g, d.id).reduce(func(n: int, r: Array) -> int: return n + r.size(), 0) > 1: h.body.add_child(h.btn("Family tree", func() -> void: tree(d.id)))
	h.clans.part(d)
	h.lines.part(d)
	h.life.part(d)
	h.body.add_child(h.section("You"))
	var mine := "Married to you" if d.get("spouse", false) else ("Your child" if d.get("mine", false) else "")
	h.body.add_child(h._card(h.row([Portrait.make(Master.face(g), 52), h.col([h.row([h.lab(mine if mine else Lives.loyal_text(d), 17, Look.TEXT, true), h.lab(str(int(d.loyal)), 17, Look.GOLD, true, false)]), h.bar(func() -> float: return d.loyal / 100.0, Look.GOLD, 8)], 4)], 10), func() -> void:
		h._tab = "Talk"
		h._rebuild(h._sheet_sig.call())))
	for x: Array in [["Family", ["love", "kin"]], ["Teacher and student", ["teach"]], ["Friends", ["friend"]], ["Rivals", ["foe"]], ["Others", ["plain"]]]:
		var some: Array = ties.filter(func(t: Dictionary) -> bool: return t.kind in x[1])
		if some.is_empty(): continue
		h.body.add_child(h.section(x[0]))
		for one: Control in h.few("ties" + x[0], some, func(t: Dictionary) -> Control: return card(d, t), 5): h.body.add_child(one)
	if ties.is_empty(): h.body.add_child(h.lab("Nobody yet. People grow close by working, eating and training side by side.", 16, Look.MUTED))

func card(d: Dictionary, t: Dictionary) -> Control:
	var o: Dictionary = t.who
	var tone := Color(TONE[t.kind])
	var kids: Array = [h.row([h.lab(o.name, 18, Look.TEXT, true), h.lab(t.words, 16, tone, true, false)])]
	if t.small: kids.append(h.lab("%d years old" % int((g.time - o.since) / float(Data.DAY)), 16, Look.MUTED))
	else: kids.append(h.row([h.bar(func() -> float: return absf(d.bonds.get(o.id, 0.0)) / 100.0, tone, 8), h.lab("%+d" % t.v, 16, Look.signed_color(t.v), true, false)]))
	return h._card(h.row([Portrait.make(o, 52), h.col(kids, 4)], 10), func() -> void: person(d, t))

## What stands between two people, from both sides, and what the master can do about it.
func person(d: Dictionary, t: Dictionary) -> void:
	var o: Dictionary = t.who
	var v := h._modal("%s and %s" % [Lives.short(d), Lives.short(o)], t.words + ".", true)
	var sum := h.lab("%+d" % t.v, 26, Look.signed_color(t.v), true)
	sum.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(h.row([Portrait.make(d, 84), sum, Portrait.make(o, 84)], 14))
	if not t.small:
		var click := Person.click(d, o)
		if Zodiac.fit_text(d, o): v.add_child(h.lab(Zodiac.fit_text(d, o) + ".", 16, Look.signed_color(Zodiac.fit(d.sign, o.sign))))
		v.add_child(h.lab("They understand each other without trying." if click > 0.66 else ("They get along when they try." if click > 0.3 else "They rub each other the wrong way."), 16, Look.MUTED))
	for x: Array in [[d, o], [o, d]]:
		var mem: Array = x[0].get("mem", []).filter(func(m: Dictionary) -> bool: return m.with == x[1].id)
		if mem.is_empty(): continue
		mem.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Mind.weight(g, a) > Mind.weight(g, b))
		v.add_child(h.section("%s remembers" % Lives.short(x[0])))
		for m: Dictionary in mem.slice(0, 3): v.add_child(h.lab("%s. Day %d." % [m.text, int(m.t / Data.DAY) + 1], 16, Look.signed_color(m.val)))
	if g.disciples.has(o) and g.disciples.has(d):
		v.add_child(h.btn("Ask %s to %s" % [Lives.short(d), "make peace" if t.v < -10 else "keep them company"], func() -> void:
			h.close_modal()
			h.board.compose(d.id, "peace" if t.v < -10 else "company")
			h.board.draft.what = o.id
			h._rebuild(h._sheet_sig.call())))
		v.add_child(h.btn("See %s" % o.name, func() -> void:
			h.close_modal()
			h.open_disciple(o.id)))
	v.add_child(h.btn("Close", h.close_modal))

# --- a life, told in order ---

func story(d: Dictionary) -> void:
	h.body.add_child(h.section("Their story"))
	h.body.add_child(h.lab("Born %d years ago%s. Came to us on day %d." % [Lives.age(g, d), " on this mountain" if d.parents else "", int(maxf(0, d.get("since", 0)) / Data.DAY) + 1], 16, Look.MUTED))
	for s: Dictionary in d.story.slice(-12): h.body.add_child(h.row([h.lab("Day %d" % (int(s.t / Data.DAY) + 1), 16, Look.GOLD, true, false), h.lab(s.text, 16, Look.tone(s.tone))], 10))

## The annals, newest chapter first.
func annals() -> void:
	h.close_modal()
	h._open_sheet("annals", "Annals of the %s" % g.sect, func() -> String: return str(g.chapters), func() -> void:
		if g.annals.is_empty():
			h.body.add_child(h.lab("Nobody is writing them yet. Open a seat for a chronicler under Missions, Posts. It needs a library.", 17, Look.MUTED))
			h.body.add_child(h.btn("Posts", func() -> void: h.board.show("Posts"), true))
		else: h.body.add_child(h.lab("Study goes %d%% faster in a sect that knows its own past." % roundi((Callings.learned(g) - 1) * 100), 16, Look.MUTED))
		var all_: Array = g.annals.duplicate()
		all_.reverse()
		for c: Dictionary in all_:
			h.body.add_child(h.section(c.title))
			h.body.add_child(h.lab(c.text, 17))
			h.body.add_child(h.lab("Set down by %s" % c.by, 16, Look.GOLD)))

## The family book, open at one person.
func tree(id: int) -> void:
	var e := Kin.entry(g, id)
	var v := h._modal("The family of %s" % ("you" if id == Kin.ME else e.name), "", true)
	var t := TreeView.make(g, id)
	t.picked.connect(func(k: int) -> void: if k != id: tree(k))
	v.add_child(t)
	v.add_child(h.lab("Touch a face to see the family from there. Grey faces are gone.", 16, Look.MUTED))
	if Person.find(g, id): v.add_child(h.btn("See %s" % e.name, func() -> void:
		h.close_modal()
		h.open_disciple(id)))
	v.add_child(h.btn("Close", h.close_modal))
