class_name LineagePage
extends RefCounted
## Teacher and pupil 师承: the lines of this sect, their peaks and what they want, and who could teach whom.

var h: Hud
var g: Dictionary:
	get: return h.g

## A line's banner: the painting for its bent, or one carved character.
static func banner(l: Dictionary, px: int) -> Control:
	if l.peak:
		var made := Pictures.find("banners/" + l.peak.bent, Vector2i(80, 120))
		if made:
			var t := TextureRect.new()
			t.texture = made
			t.custom_minimum_size = Vector2(px, px * 1.5)
			t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			t.mouse_filter = Control.MOUSE_FILTER_IGNORE
			return t
		return SignSeal.make(Lineage.BENTS[l.peak.bent].han, Lineage.BENTS[l.peak.bent].el, px, l.peak.content >= Lineage.SULK, true)
	return SignSeal.make(Lineage.MANNERS[l.manner].han, Lineage.MANNERS[l.manner].el, px, true)

func show() -> void:
	h.close_modal()
	h._tall = true
	h._open_sheet("lines", "Teacher and pupil 师承", func() -> String: return str([Lineage.alive(g).map(func(l: Dictionary) -> Array: return [l.id, l.honour, l.peak.get("bent", ""), int(l.peak.get("content", 0) / 4), l.peak.get("wish", {}).get("kind", ""), Lineage.wish_problem(g, l), Lineage.members(g, l.id).size()]), g.disciples.size(), Lineage.grade(g), g.lineage.manner]), _body)

func _body() -> void:
	h.hint("lines", "A teacher's manner shows in their pupils, and half of it in the pupils of those. A line led by an elder can keep a peak.")
	if Lineage.grade(g): h.body.add_child(h.btn("Enter the teaching hall", func() -> void: h.lecture.show()))
	else: h.body.add_child(h.lab("With a teaching hall everyone could have more pupils, and lines could have peaks.", 16, Look.MUTED))
	var all := Lineage.alive(g)
	if all.is_empty(): h.body.add_child(h.lab("Nobody here has a teacher yet. Open somebody young under People, and find them one.", 17, Look.MUTED))
	for l: Dictionary in all: h.body.add_child(_card(l))
	_rifts(all)
	_mine()

func _card(l: Dictionary) -> Control:
	var d := Lineage.head(g, l)
	var n := Lineage.members(g, l.id).size()
	var kids := [h.row([h.lab(Lineage.called(l), 19, Look.GOLD, true), h.lab("Honour %d" % l.honour, 16, Look.MUTED, true, false)]),
		h.lab("%s. %s" % ["Led by %s" % d.name if d else "Your own pupils" if Lineage.is_me(g, l.founder) else "Nobody at home leads it", "One person" if n == 1 else "%d people" % n], 16),
		h.lab(Lineage.MANNERS[l.manner].name + ".", 16, Look.MUTED)]
	if l.peak:
		kids.append(h.bar(func() -> float: return l.peak.get("content", 0.0) / 100.0, Look.CINNABAR if l.peak.content < Lineage.SULK else Look.MALACHITE, 8))
		kids.append(h.lab(Lineage.content_text(l.peak.content) + ".", 16))
		if l.peak.wish: kids.append(h.lab(Lineage.wish_text(l) + ".", 16, Look.GOLD))
	return h._card(h.row([banner(l, 54), h.col(kids, 3)], 12), func() -> void: open(l.id))

func _rifts(all: Array) -> void:
	var rows := []
	for i in all.size(): for j in range(i + 1, all.size()):
		var v := Lineage.rift(g, all[i].id, all[j].id)
		if v >= 10: rows.append([all[i], all[j], v])
	if rows.is_empty(): return
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[2] > b[2])
	h.body.add_child(h.section("Between them"))
	for r: Array in rows.slice(0, 5):
		h.body.add_child(h.col([h.lab("%s and %s" % [Lineage.called(r[0]), Lineage.called(r[1])], 17, Look.TEXT, true), h.bar(func() -> float: return Lineage.rift(g, r[0].id, r[1].id) / 100.0, Look.CINNABAR, 8), h.lab(Lineage.rift_text(r[2]) + ".", 16, Look.MUTED)], 3))

## What the master passes on is chosen once, before the first pupil.
func _mine() -> void:
	var id := Lineage.me(g)
	var mine := Lineage.pupils(g, id)
	h.body.add_child(h.section("Your own pupils, %d of %d" % [mine.size(), Lineage.room(g, id)]))
	if mine.is_empty() and not g.lineage.book.has(id):
		h.body.add_child(h.lab("What should they have from you? It cannot be changed once somebody has learned it.", 16, Look.MUTED))
		h.body.add_child(h.flow(Lineage.MANNERS.keys().map(func(k: String) -> Button: return h.chip(Lineage.MANNERS[k].name, Lineage.manner(g, id) == k, func() -> void: g.lineage.manner = k))))
	var m: Dictionary = Lineage.MANNERS[Lineage.manner(g, id)]
	h.body.add_child(h.lab("%s: %s." % [m.name, Items.stat_text(m.plus).to_lower()], 16, Look.GOLD))
	for d: Dictionary in mine: h.body.add_child(h._card(h.row([Portrait.make(d, 48), h.col([h.lab(d.name, 17, Look.TEXT, true), h.lab(Lineage.depth(d) + ".", 16, Look.MUTED)], 2)], 10), func() -> void: h.open_disciple(d.id)))

## One line: its tree, its peak, its people.
func open(id: int) -> void:
	var l := Lineage.line(g, id)
	var v := h._modal(Lineage.called(l), "", true)
	v.add_child(h.row([banner(l, 60), h.col([h.lab("%s: %s." % [Lineage.MANNERS[l.manner].name, Items.stat_text(Lineage.MANNERS[l.manner].plus).to_lower()], 17), h.lab("Founded by %s on day %d" % ["you" if Lineage.is_me(g, l.founder) else Lineage.name_of(g, l.founder), int(maxi(0, l.since) / Data.DAY) + 1], 16, Look.MUTED)], 3)], 12))
	if l.peak: _peak(v, l)
	else:
		var no := Lineage.peak_problem(g, l)
		var bent := Lineage.bent_of(g, l)
		v.add_child(h.section("A peak of their own 开峰"))
		v.add_child(h.lab("%s. %s." % [Lineage.BENTS[bent].name, Lineage.BENTS[bent].text], 16, Look.MUTED))
		v.add_child(h.cost_row(Lineage.COST))
		var b := h.btn("Give them the ridge" if no == "" else no, func() -> void:
			if Lineage.open(g, l, bent):
				h.main.sfx.play("rise")
				h.main.save()
				open(id), true)
		b.disabled = no != ""
		v.add_child(b)
	v.add_child(h.section("Who taught whom"))
	var t := TeachersView.make(g, id)
	t.picked.connect(func(k: int) -> void:
		if Person.find(g, k):
			h.close_modal()
			h.open_disciple(k))
	v.add_child(t)
	v.add_child(h.lab("The character under a face is what they pass on. Grey faces are gone.", 16, Look.MUTED))
	v.add_child(h.btn("Close", h.close_modal))

func _peak(v: VBoxContainer, l: Dictionary) -> void:
	v.add_child(h.lab("%s." % Lineage.BENTS[l.peak.bent].text, 16, Look.GOLD))
	v.add_child(h.bar(func() -> float: return l.peak.get("content", 0.0) / 100.0, Look.CINNABAR if l.peak.content < Lineage.SULK else Look.MALACHITE, 10))
	v.add_child(h.lab(Lineage.content_text(l.peak.content) + ".", 16))
	if l.peak.wish.is_empty(): return
	v.add_child(h.section("What they want"))
	v.add_child(h.lab("%s. They will wait %d more days." % [Lineage.wish_text(l), maxi(1, ceili((l.peak.wish.until - g.time) / float(Data.DAY)))], 16))
	var no := Lineage.wish_problem(g, l)
	var act: String = Lineage.WISHES[l.peak.wish.kind].act
	if act == "": v.add_child(h.lab(no + ".", 16, Look.MUTED))
	else:
		var b := h.btn(no if no else act, func() -> void:
			if Lineage.grant(g, l):
				h.main.sfx.play("good")
				h.main.save()
				open(l.id), true)
		b.disabled = no != ""
		v.add_child(b)

# --- on somebody's own page ---

func part(d: Dictionary) -> void:
	var l := Lineage.line(g, d.line)
	h.body.add_child(h.section("Teacher and pupil 师承"))
	if l: h.body.add_child(h._card(h.row([banner(l, 44), h.col([h.lab(Lineage.called(l), 18, Look.GOLD, true), h.lab("Founder" if d.gen <= 1 else "Generation %d" % d.gen, 16, Look.MUTED)], 2)], 10), func() -> void: open(l.id)))
	var some := Lineage.signs(g, d)
	for i in some.size(): h.body.add_child(h.lab(some[i] + ("" if i == 0 else " before them") + ".", 16 if i else 17))
	if some: h.body.add_child(h.row([h.bar(func() -> float: return d.steep, Color(TiesPage.TONE.teach), 8), h.lab(Lineage.depth(d), 16, Look.MUTED, true, false)]))
	if d.stage <= 3 and not Person.any(g, d.master) and not Lineage.is_me(g, d.master): h.body.add_child(h.btn("Find them a teacher", func() -> void: find(d)))
	elif some.is_empty() and not l: h.body.add_child(h.lab("Found their own way. Nobody can say who they fight like.", 16, Look.MUTED))

func find(d: Dictionary, said := "") -> void:
	var v := h._modal("A teacher for %s" % Lives.short(d), "They keep the manner of whoever teaches them for life.", true)
	if said: v.add_child(h.lab(said, 17, Look.tone("bad")))
	var ready := Lineage.may_ask(g, d)
	if not ready: v.add_child(h.lab("They have only just been refused. Give it three days.", 16, Look.MUTED))
	var n := 0
	for id: int in [Lineage.me(g)] + g.disciples.map(func(o: Dictionary) -> int: return o.id):
		if Lineage.problem(g, id, d): continue
		n += 1
		var m: Dictionary = Lineage.MANNERS[Lineage.manner(g, id)]
		var mine := Lineage.is_me(g, id)
		var o := Lineage.odds(g, id, d)
		var c := h._card(h.row([Portrait.make(Master.face(g) if mine else Person.find(g, id), 52), h.col([h.row([h.lab("You" if mine else Lineage.name_of(g, id), 18, Look.TEXT, true), h.lab("Yes" if mine else "%d%%" % o.chance, 18, Look.GOLD, true, false)]),
			h.lab("%s: %s" % [m.name, Items.stat_text(m.plus).to_lower()], 16, Look.MUTED)], 2)], 10), func() -> void:
				if not ready: return
				if Lineage.ask(g, id, d):
					h.main.sfx.play("good")
					h.main.save()
					h.close_modal()
				else: find(d, "%s will not have them. Not yet." % Lineage.name_of(g, id)))
		if not ready: c.modulate.a = 0.55
		v.add_child(c)
	if n == 0: v.add_child(h.lab("Nobody here can take them. A teacher needs Qi Refining, late, two steps more than the pupil, and room for one.", 17, Look.MUTED))
	v.add_child(h.btn("Close", h.close_modal))
