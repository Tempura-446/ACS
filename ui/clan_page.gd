class_name ClanPage
extends RefCounted
## Families and generations 家族: who belongs to whom, what they hand down and want, the children, and who might suit whom.

const TABS := ["Families", "Children", "Matches"]

var h: Hud
var g: Dictionary:
	get: return h.g
var _tab := "Families"
var _for := -1  ## who we are looking for somebody for
var _said := ""

## A family's own character, as it hangs over their gate.
static func crest(c: Dictionary, px: int) -> Control:
	return SignSeal.make(Zh.han(c.name), ClanLore.ARTS[c.art.bent].el if c.art else "earth", px, c.content >= Clan.SULK, Clan.grade(c) >= 3)

func show(tab := "") -> void:
	h.close_modal()
	h._tall = true
	if tab: _tab = tab
	h._open_sheet("clans", "Families 家族", _sig, _body)

func _sig() -> String:
	return str([_tab, _for, _said, Clan.alive(g).map(func(c: Dictionary) -> Array: return [c.id, c.head, int(c.standing), int(c.content / 4), c.wish.get("kind", ""), Clan.art_level(c), Clan.members(g, c.id).size()]),
		g.children.map(func(c: Dictionary) -> Array: return [c.id, Clan.age(g, c), c.get("way", ""), c.get("tutor", -1)]), g.clans.met.size() if _tab == "Matches" else 0])

func _body() -> void:
	h.body.add_child(h.tabs(TABS, _tab, func(k: String) -> void:
		_tab = k
		_said = ""
		h._rebuild(_sig())))
	match _tab:
		"Families": _families()
		"Children": _children()
		"Matches": _matches()

func _families() -> void:
	h.hint("clans", "The first child of two people begins a family. What they know, own and are goes on to those after them.")
	var all := Clan.alive(g)
	if all.is_empty():
		h.body.add_child(h.lab("Nobody here is a family yet. It begins with a first child. Under Matches you can introduce two people to each other.", 17, Look.MUTED))
	for c: Dictionary in all: h.body.add_child(_card(c))
	var rows := []
	for i in all.size(): for j in range(i + 1, all.size()):
		var v := Clan.rift(g, all[i].id, all[j].id)
		if v >= 10: rows.append([all[i], all[j], v])
	if rows:
		rows.sort_custom(func(a: Array, b: Array) -> bool: return a[2] > b[2])
		h.body.add_child(h.section("Between them"))
		for r: Array in rows.slice(0, 5):
			h.body.add_child(h.col([h.lab("%s and %s" % [Clan.called(r[0]), Clan._the(r[1])], 17, Look.TEXT, true), h.bar(func() -> float: return Clan.rift(g, r[0].id, r[1].id) / 100.0, Look.CINNABAR, 8), h.lab(Clan.rift_text(r[2]) + ".", 16, Look.MUTED)], 2))
	var over: Array = g.clans.list.values().filter(func(c: Dictionary) -> bool: return c.end > 0)
	if over:
		h.body.add_child(h.section("Doors that stay shut"))
		for c: Dictionary in over: h.body.add_child(h.lab("%s, day %d to day %d" % [Clan.called(c), int(c.since / Data.DAY) + 1, int(c.end / Data.DAY) + 1], 16, Look.MUTED))

func _card(c: Dictionary) -> Control:
	var d := Clan.head(g, c)
	var n := Clan.members(g, c.id).size()
	var small := Clan.young(g, c.id).size()
	var kids := [h.row([h.lab(Clan.called(c), 19, Look.GOLD, true), h.lab("Family standing %d" % c.standing, 16, Look.MUTED, true, false)]),
		h.lab(Clan.rank_name(c) + ".", 16),
		h.lab("%s.\n%s%s" % ["Head of the house: %s" % d.name if d else "Nobody grown is left to lead it", "One person" if n == 1 else "%d people" % n, ". %d children" % small if small > 1 else (". One child" if small else "")], 16, Look.MUTED),
		h.bar(func() -> float: return c.content / 100.0, Look.CINNABAR if c.content < Clan.SULK else Look.MALACHITE, 8)]
	if c.wish: kids.append(h.lab(Clan.wish_text(c) + ".", 16, Look.GOLD))
	return h._card(h.row([crest(c, 54), h.col(kids, 3)], 12), func() -> void: open(c.id))

## One family: what it wants, knows and hands down, its people, and what happened to it.
func open(id: int) -> void:
	var c := Clan.at(g, id)
	var v := h._modal(Clan.called(c), "", true)
	var step: Array = ClanLore.STANDING[Clan.grade(c)]
	var next: Array = ClanLore.STANDING[Clan.grade(c) + 1] if Clan.grade(c) + 1 < ClanLore.STANDING.size() else []
	var worth := []
	if step[2]: worth.append("Mood +%d for each of them." % step[2])
	if step[3]: worth.append("%d spirit stones for us every fifth day." % step[3])
	v.add_child(h.row([crest(c, 60), h.col([h.lab(Clan.rank_name(c), 19, Look.GOLD, true), h.lab("Family standing %d%s" % [c.standing, ", the next step at %d" % next[0] if next else ""], 16, Look.MUTED)] + ([h.lab("\n".join(worth), 16)] if worth else []), 2)], 12))
	v.add_child(h.bar(func() -> float: return c.content / 100.0, Look.CINNABAR if c.content < Clan.SULK else Look.MALACHITE, 10))
	v.add_child(h.lab(Clan.content_text(c.content) + ".", 16))
	if c.wish:
		v.add_child(h.section("What they want"))
		v.add_child(h.lab("%s. They will wait %d more days." % [Clan.wish_text(c), maxi(1, ceili((c.wish.until - g.time) / float(Data.DAY)))], 16))
		var act: String = ClanLore.WISHES[c.wish.kind].act
		var no := Clan.wish_problem(g, c)
		if act == "": v.add_child(h.lab(no + ".", 16, Look.MUTED))
		else: v.add_child(_do(act, no, func() -> void: Clan.grant(g, c), id))
	v.add_child(h.section("What they know 家学"))
	if c.art:
		var a: Dictionary = ClanLore.ARTS[c.art.bent]
		v.add_child(h.row([h.lab(Clan.art_name(c), 18, Look.GOLD, true), h.lab("Level %d of %d" % [Clan.art_level(c), ClanLore.LEVELS], 16, Look.MUTED, true, false)]))
		v.add_child(h.bar(func() -> float: return Clan.art_part(c), Look.GOLD, 8))
		var now := {}
		for k: String in a.plus: now[k] = a.plus[k] * Clan.art_level(c)
		v.add_child(h.lab("For each of theirs:\n%s.%s" % [Items.stat_text(now), "\nTwo fifths of it for everybody else." if c.art.open else ""], 16))
		if not c.art.open:
			v.add_child(_do("Open it to everybody", Clan.open_problem(c), func() -> void: Clan.open_art(g, c), id, false))
			v.add_child(h.lab("Two fifths of it for everybody, for good. The family will take it badly.", 16, Look.MUTED))
	else:
		v.add_child(h.lab("Nothing is written down yet.\n%s." % Clan.art_problem(g, c) if Clan.art_problem(g, c) else "One of them is ready to write it down. They will come to you with it.", 16, Look.MUTED))
	v.add_child(h.section("What they hand down 传家宝"))
	var held := Clan.relic(g, c)
	if held:
		v.add_child(h.person.item_card(held[0], "With %s" % Lives.short(held[1]) if held[1] else "In our stores", func() -> void: pass, held[1]))
		v.add_child(h.lab(Clan.relic_text(g, held[0]) + ".", 16, Look.MUTED))
	else: v.add_child(h.lab("Nothing yet. When one of them dies, the best thing they wore goes on, and is worth a little more to every one after.", 16, Look.MUTED))
	v.add_child(h.section("Those before them 祭祖"))
	v.add_child(h.lab("The family's standing +4 and more content, mood +7, and old blood +3 in each who has any.", 16, Look.MUTED))
	v.add_child(h.cost_row(Clan.RITE))
	v.add_child(_do("Lay a table for them", Clan.rite_problem(g, c), func() -> void: Clan.rite(g, c), id, false))
	v.add_child(h.section("Their people"))
	var ours := Clan.members(g, id)
	ours.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.id == c.head or b.id != c.head and a.born < b.born)
	for d: Dictionary in ours.slice(0, 12):
		v.add_child(h._card(h.row([Portrait.make(d, 48), h.col([h.row([h.lab(d.name, 17, Look.TEXT, true), h.lab("Head of the family" if d.id == c.head else "", 16, Look.GOLD, true, false)]), h.lab(Clan.blood_text(d) + ".", 16, Look.MUTED)], 2)], 10), func() -> void:
			h.close_modal()
			h.open_disciple(d.id)))
	if ours.size() > 12: v.add_child(h.lab("And %d more" % (ours.size() - 12), 16, Look.MUTED))
	for d: Dictionary in Clan.young(g, id): v.add_child(_kid(d))
	v.add_child(h.btn("Family tree", func() -> void: h.ties.tree(c.head if c.head >= 0 else c.first)))
	if c.log:
		v.add_child(h.section("What happened to them"))
		for x: Array in c.log.slice(0, 10): v.add_child(h.row([h.lab("Day %d" % (int(x[0] / Data.DAY) + 1), 16, Look.GOLD, true, false), h.lab(x[1], 16)], 10))
	v.add_child(h.btn("Close", h.close_modal))

func _do(text: String, no: String, what: Callable, id: int, main := true) -> Button:
	var b := h.btn(no if no else text, func() -> void:
		what.call()
		h.main.sfx.play("good")
		h.main.save()
		open(id), main)
	b.disabled = no != ""
	return b

# --- children ---

func _children() -> void:
	h.body.add_child(h.lab("Children of the mountain grow a year in a day, and put on the robe at %d. There is room for %d at once." % [Lives.GROWN, Clan.room(g)], 16, Look.MUTED))
	if g.children.is_empty(): h.body.add_child(h.lab("No child lives here now.", 17, Look.MUTED))
	for c: Dictionary in g.children: h.body.add_child(_kid(c))

func _kid(c: Dictionary) -> Control:
	var by := Person.any(g, c.get("tutor", -1))
	return h._card(h.row([Portrait.make(c, 52), h.col([h.row([h.lab(c.name, 18, Look.TEXT, true), h.lab("%d years old" % Clan.age(g, c), 16, Look.MUTED, true, false)]),
		h.lab(ClanLore.WAYS[c.get("way", "free")].name + ("\nTaught by %s" % Lives.short(by) if by else ""), 16),
		h.lab(Clan.blood_text(c) + ".", 16, Look.MUTED)], 2)], 10), func() -> void: child(c.id))

func child(id: int) -> void:
	var c := Clan.kid(g, id)
	if c.is_empty(): return
	var home := Clan.of(g, c)
	var v := h._modal(c.name, "", true)
	var who: Array = [h.lab("%d years old" % Clan.age(g, c), 18, Look.TEXT, true)]
	if home: who.append(h.lab("%s, generation %d" % [Clan.called(home), c.get("born_as", 1)], 16, Look.GOLD))
	who.append(h.lab(Clan.blood_text(c) + ".", 16, Look.MUTED))
	v.add_child(h.row([Portrait.make(c, 84), h.col(who, 3)], 12))
	v.add_child(h.flow(Stats.SIX.keys().map(func(k: String) -> Control: return h.lab("%s %d" % [Stats.SIX[k].han if Zh.on else Stats.SIX[k].name, c.six[k]], 16, Look.GOLD if c.six[k] >= 13 else Look.TEXT, false, false))))
	var gifts: Array = c.flair.keys().filter(func(k: String) -> bool: return c.flair[k] >= 2).map(func(k: String) -> String: return Zh.skill(k))
	if gifts: v.add_child(h.lab("Gifted:\n%s" % ", ".join(gifts), 16))
	v.add_child(h.section("How they spend their days"))
	for k: String in ClanLore.WAYS:
		var w: Dictionary = ClanLore.WAYS[k]
		var on: bool = c.get("way", "") == k
		v.add_child(h._card(h.col([h.lab(w.name, 17, Look.GOLD if on else Look.TEXT, true), h.lab(w.does + ".", 16, Look.MUTED)], 0), func() -> void:
			Clan.set_way(g, c, k)
			h.main.save()
			child(id)))
	v.add_child(h.section("Who teaches them"))
	var by := Person.any(g, c.get("tutor", -1))
	var some := Clan.tutors(g, c)
	if by and not some.has(by): some.push_front(by)
	if some.is_empty(): v.add_child(h.lab("Nobody here is good enough at it yet, or has the time. It takes skill 5 and one child each.", 16, Look.MUTED))
	for d: Dictionary in some:
		var on: bool = by and by.id == d.id
		var need: Array = Clan.way_skills(g, c)
		v.add_child(h._card(h.row([Portrait.make(d, 44), h.col([h.lab(d.name, 17, Look.GOLD if on else Look.TEXT, true), h.lab(", ".join(need.map(func(k: String) -> String: return "%s %d" % [Zh.skill(k), int(d.skills[k])])), 16, Look.MUTED)], 0),
			h.lab("Teaches them" if on else "", 16, Look.GOLD, false, false)], 10), func() -> void:
				c.tutor = -1 if on else d.id
				h.main.save()
				child(id)))
	var told: Array = c.get("did", [])
	if told:
		v.add_child(h.section("What they have lived through"))
		if c.has("grab"): v.add_child(h.lab("At one year they reached for %s." % ClanLore.GRAB[c.grab].name, 16))
		for k: String in told: if ClanLore.MOMENTS.has(k): v.add_child(h.lab(ClanLore.MOMENTS[k].title + ".", 16))
	if not c.get("mine", false):
		v.add_child(h.chip("You are asked about this child" if Clan.close(g, c) else "Ask me about this child", Clan.close(g, c), func() -> void:
			c.eye = not c.get("eye", false)
			h.main.save()
			child(id)))
	v.add_child(h.btn("Close", h.close_modal))

# --- who might suit whom ---

func _matches() -> void:
	var d := Person.any(g, _for)
	if d.is_empty() or not Clan.single(g, d):
		_for = -1
		h.body.add_child(h.lab("Who should we look for somebody for? Whether they like each other is up to them.", 16, Look.MUTED))
		var free: Array = Person.folk(g).filter(func(o: Dictionary) -> bool: return Clan.single(g, o))
		free.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.born < b.born)
		if free.is_empty(): h.body.add_child(h.lab("Nobody here is free and of age.", 17, Look.MUTED))
		for o: Dictionary in free.slice(0, 24):
			h.body.add_child(h._card(h.row([Portrait.make(o, 48), h.col([h.lab("%s, %d" % [o.name, Lives.age(g, o)], 17, Look.TEXT, true), h.lab(Clan.blood_text(o) + ".", 16, Look.MUTED)], 0)], 10), func() -> void:
				_for = o.id
				_said = ""
				h._rebuild(_sig())))
		return
	h.body.add_child(h.row([Portrait.make(d, 64), h.col([h.lab("Somebody for %s" % d.name, 19, Look.GOLD, true), h.lab(Clan.blood_text(d) + ".", 16, Look.MUTED)], 2)], 12))
	h.body.add_child(h.btn("Look for somebody else", func() -> void:
		_for = -1
		_said = ""
		h._rebuild(_sig())))
	if _said: h.body.add_child(h.lab(_said, 17, Look.GOLD))
	var no := Clan.intro_problem(g, d)
	if no: h.body.add_child(h.lab(no + ".", 16, Look.MUTED))
	var all := Clan.matches(g, d)
	if all.is_empty(): h.body.add_child(h.lab("There is nobody here for them. They need somebody free, of about their age, and not of their own family.", 17, Look.MUTED))
	for x: Array in all.slice(0, 10):
		var o: Dictionary = x[0]
		var kids := [h.row([h.lab("%s, %d" % [o.name, Lives.age(g, o)], 17, Look.TEXT, true), h.lab("%d%%" % x[1], 18, Look.GOLD, true, false)])]
		var some := Clan.may_have(g, d, o)
		kids.append(h.lab("In their children:\n" + ", ".join(some.map(func(b: Array) -> String: return "%s %d%%" % [ClanLore.BLOODS[b[0]].name, b[1]])) if some else "Their children would be ordinary people, and nothing wrong with that.", 16, Look.MUTED))
		var home := Clan.of(g, o)
		if home: kids.append(h.lab(Clan.called(home) + ".", 16, Look.MUTED))
		var c := h._card(h.row([Portrait.make(o, 52), h.col(kids, 2)], 10), func() -> void:
			var why: String = no if no else (Clan.intro_problem(g, o) if Clan.intro_problem(g, o) else ("Something else is waiting for your answer" if g.event else ""))
			if why:
				h.toast(why, "info")
				return
			_said = Clan.introduce(g, d, o)
			h.main.save()
			h._rebuild(_sig()))
		if no or Clan.intro_problem(g, o): c.modulate.a = 0.55
		h.body.add_child(c)

# --- on somebody's own page ---

func part(d: Dictionary) -> void:
	h.body.add_child(h.section("Family 家族"))
	var c := Clan.of(g, d)
	if c: h.body.add_child(h._card(h.row([crest(c, 44), h.col([h.lab(Clan.called(c), 18, Look.GOLD, true), h.lab("%s, generation %d" % ["Head of the family" if c.head == d.id else Clan.rank_name(c), d.get("born_as", 1)], 16, Look.MUTED)], 2)], 10), func() -> void: open(c.id)))
	Clan.blood(g, d)
	h.body.add_child(h.lab(Clan.blood_text(d) + ".", 17))
	var some := Clan.blood_sums(d)
	if some:
		h.body.add_child(h.lab(Items.stat_text(some) + ".", 16, Look.GOLD))
		h.body.add_child(h.lab(ClanLore.BLOODS[d.blood.k].text, 16, Look.MUTED))
	if Clan.single(g, d): h.body.add_child(h.btn("Look for somebody for them", func() -> void:
		_for = d.id
		_said = ""
		show("Matches")))
