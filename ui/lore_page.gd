class_name LorePage
extends RefCounted
## The library 藏经阁: what stands on our shelves, the book of all methods and schools, what other sects keep, and what lies open on the desk.
## Also the two heart methods of a person, and how one is chosen.

var h: Hud
var g: Dictionary:
	get: return h.g
var tab := "Ours"
var _kind := "heart"
var _two: Array = []
var _name := ""

func show(t := "") -> void:
	if t: tab = t
	h.close_modal()
	h._open_sheet("lore", "Library 藏经阁", func() -> String: return str([tab, _kind, g.shelf.size(), g.shelf.map(func(id: int) -> int: return g.arts[id].get("gap", 0)), g.lore.work.size(), g.lore.shut, g.stock.spirit / 10, g.sects.values().map(func(s: Dictionary) -> int: return int(s.rel / 5)), int(g.time / 240)]), _body)

func _body() -> void:
	h.hint("lore", "A person follows a main heart method and, from Foundation, a lesser one beside it. Every form belongs to a school, and the schools ask for the right weapon in the hand.")
	var names := ["Ours", "Methods", "Schools"] + (["Sects"] if Lore.open(g) else []) + ["Desk"]
	if tab not in names: tab = "Ours"
	h.body.add_child(h.tabs(names, tab, func(t: String) -> void: tab = t))
	match tab:
		"Ours": _ours()
		"Methods": _methods()
		"Schools": _schools()
		"Sects": _sects()
		"Desk": _desk()

## The same shelves, seen from the stores.
func shelf() -> void:
	h.body.add_child(h.btn("Library 藏经阁", func() -> void: show(), true))
	h.body.add_child(h.btn("How things are ranked", func() -> void: Ladder.things(h)))
	_ours()

func _known(a: Dictionary) -> String:
	var who: Array = Person.everyone(g).filter(func(d: Dictionary) -> bool: return a.id in [d.heart, d.lesser] or d.forms.has(a.id)).map(func(d: Dictionary) -> String: return Lives.short(d))
	return "Nobody knows it yet" if who.is_empty() else ("Known by %s" % ", ".join(who) if who.size() <= 4 else "Known by %d of us" % who.size())

func _ours() -> void:
	h.body.add_child(h.flow([h.chip("Heart methods", _kind == "heart", func() -> void: _kind = "heart"), h.chip("Forms", _kind == "form", func() -> void: _kind = "form"), h.chip("Good shelves locked" if g.lore.shut else "Open to everybody", g.lore.shut, func() -> void: g.lore.shut = not g.lore.shut)]))
	h.body.add_child(h.lab("Only inner disciples take a book of the second tier or better. Thieves are caught %d%% of the time." % Lore.guard(g) if g.lore.shut else "Everyone here may read everything. Thieves are caught %d%% of the time." % Lore.guard(g), 16, Look.MUTED))
	var all: Array = g.shelf.map(func(id: int) -> Dictionary: return g.arts[id]).filter(func(a: Dictionary) -> bool: return a.type == _kind)
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Items.rank(a) > Items.rank(b))
	if all.is_empty(): h.body.add_child(h.lab("An empty shelf. Ruins, shrines, cave walls, markets and other sects all have books, and people here may write their own.", 17, Look.MUTED))
	for one: Control in h.few("shelf" + _kind, all, func(a: Dictionary) -> Control: return h.person.art_card(a, _known(a), func() -> void: about(a)), 8, Callable(), "%d more on the shelf"): h.body.add_child(one)
	for d: Dictionary in g.disciples: if d.muse: h.body.add_child(h.lab("%s is writing something new, %d%% done." % [d.name, d.muse.have / Arts.MUSE * 100], 17, Look.GOLD))
	h.hint("prodigy", "Prodigies from Qi Refining, and anyone at Foundation, can write new arts when their insight passes 30. The deeper the insight, the higher the tier.")

func _found(book: String) -> Dictionary:
	var out := {}
	for a: Dictionary in g.arts.values():
		if a.get("canon", "") and a.type == book and (g.shelf.has(a.id) or Person.everyone(g).any(func(d: Dictionary) -> bool: return a.id in [d.heart, d.lesser] or d.forms.has(a.id))): out[a.canon] = true
	return out

func _methods() -> void:
	var seen := _found("heart")
	h.body.add_child(h.lab("Found: %d of %d" % [seen.size(), Canon.HEARTS.size()], 18, Look.GOLD, true))
	h.body.add_child(h.lab("Each method has nine layers, a condition to begin and a price. The lesser one gives less than half of itself.", 16, Look.MUTED))
	for el: String in Data.ELS:
		h.body.add_child(h.section(Data.EL_NAME[el]))
		for k: String in Canon.HEARTS:
			var b: Array = Canon.HEARTS[k]
			if b[2] != el: continue
			var on: bool = seen.has(k)
			var pic := ItemArt.make(ItemArt.picture("heart-" + el), 48, Look.TIER[b[3]] if on else Look.LINE, Look.EL[el])
			if not on: pic.modulate = Color(0.25, 0.25, 0.3)
			var lines := [h.row([h.lab(b[0], 18, Look.TIER[b[3]] if on else Look.MUTED, true)] + ([] if Zh.on else [h.lab(b[1], 17, Look.TIER[b[3]] if on else Look.MUTED, true, false)]))]
			if on: lines.append(h.lab(b[7], 16, Look.TEXT))
			else: lines.append(h.lab("Not found yet", 16, Look.MUTED))
			var more := [Items.stat_text(b[4])]
			if on and b[6]: more.append(Canon.price(k))
			if b[5]: more.append(Canon.asks(k))
			if on: h.body.add_child(h.row([pic, h.col(lines + [h.lab(". ".join(more) + ".", 16, Look.MUTED)], 0)], 10))
			else: h.body.add_child(h.row([pic, h.col(lines, 0)], 10))
	h.body.add_child(h.section("Written for each other"))
	for t: String in Canon.TWINS:
		var two := t.split("+")
		var on: bool = seen.has(two[0]) and seen.has(two[1])
		var half: bool = seen.has(two[0]) or seen.has(two[1])
		h.body.add_child(h.col([h.lab(Canon.TWINS[t][0] + ("" if Zh.on else " " + Canon.TWINS[t][1]), 18, Look.GOLD if on else Look.MUTED, true),
			h.lab("The two are %s and %s. %s." % [Canon.HEARTS[two[0]][0], Canon.HEARTS[two[1]][0], Items.stat_text(Canon.TWINS[t][2])] if on else ("Somebody has written in the margin of %s: there was another book." % Canon.HEARTS[two[0] if seen.has(two[0]) else two[1]][0] if half else "Nobody here has heard of it."), 16, Look.MUTED)], 0))

func _schools() -> void:
	var seen := _found("form")
	h.body.add_child(h.lab("Named forms found: %d of %d" % [seen.size(), Canon.FORMS.size()], 18, Look.GOLD, true))
	h.body.add_child(h.lab("With the right weapon in the hand an art is a fifth stronger, with the wrong one weaker. Whoever perfects an art also grasps what its school is truly about 真意.", 16, Look.MUTED))
	for k: String in Canon.SCHOOLS:
		var s: Dictionary = Canon.SCHOOLS[k]
		h.body.add_child(h.section("%s %s" % [s.name, s.han]))
		var for_: Array = s.weapons.map(func(w: String) -> String: return ArmsPage.title(Data.GEAR.weapon[w].name) if w else "Empty hands")
		h.body.add_child(h.lab("For: %s." % ", ".join(for_) if for_ else "For any weapon.", 16, Look.TEXT))
		h.body.add_child(h.lab("Practice: %s. Perfected: %s." % [Items.stat_text(_big(s.gives)), s.deep[0].to_lower() + s.deep.substr(1)], 16, Look.MUTED))
		var forms := []
		for f: String in Canon.FORMS:
			var b: Array = Canon.FORMS[f]
			if b[2] == k: forms.append(h.lab(b[0] if seen.has(f) else "？", 16, Look.TIER[b[5]] if seen.has(f) else Look.MUTED, true, false))
		h.body.add_child(h.flow(forms))

## What a perfected form of the second tier leaves behind.
func _big(st: Dictionary) -> Dictionary:
	var out := {}
	for k: String in st: out[k] = st[k] * 2.1
	return out

func _sects() -> void:
	h.body.add_child(h.lab("Every sect guards two forms and a heart method. Friends trade or sell a copy. A thief copies in a hurry, with holes. And whoever watches them fight long enough can write one down.", 16, Look.MUTED))
	for sect: String in g.sects:
		var st: Dictionary = g.sects[sect]
		h.body.add_child(h.section(Sects.ALL[sect].name))
		h.body.add_child(h.lab("%s, relations %+d" % [Sects.stance(st), int(st.rel)], 16, Look.signed_color(st.rel)))
		for id: int in Lore.theirs(g, sect):
			var a: Dictionary = g.arts[id]
			if a.get("from", "") != sect: continue
			var c := Lore.copy_of(g, id)
			h.body.add_child(h.person.art_card(a, "Ours too" if c and not c.get("gap", 0) else (Lore.gap_text(c) if c else ""), func() -> void: _deal(sect, a)))
		if Lore.worth_stealing(g, sect): h.body.add_child(h.btn("Send somebody by night", func() -> void: _by_night(sect)))

func _by_night(sect: String) -> void:
	for s: Dictionary in g.region.sites:
		if s.kind != "seat" or s.sect != sect: continue
		h._site = s.id
		h.show_world()
		h._aim = "steal"
		h._site_panel()

func _deal(sect: String, a: Dictionary) -> void:
	var v := h._modal(a.name, "Kept by the %s." % Sects.ALL[sect].name, true)
	v.add_child(ItemArt.art(a, 88))
	_words(v, a)
	var ours := Lore.fair(g, sect, a.id)
	for way: Array in [["swap", "Trade it for %s" % g.arts[ours].name if ours >= 0 else "Trade a book for it"], ["buy", "Buy a copy: %d spirit stones" % Lore.price(a)]]:
		var no := Lore.deal_problem(g, sect, a.id, way[0])
		var b := h.btn(way[1], func() -> void:
			if Lore.deal(g, sect, a.id, way[0]): h.main.sfx.play("good")
			h.close_modal(), no == "")
		b.disabled = no != ""
		v.add_child(b)
		if no: v.add_child(h.lab(no + ".", 16, Look.MUTED))
	v.add_child(h.btn("Close", h.close_modal))

## Everything there is to say about an art.
func _words(v: VBoxContainer, a: Dictionary) -> void:
	v.add_child(h.lab(Items.cap(Items.tier_text(a)) + ". " + Arts.describe(a), 17))
	if a.type == "heart" and a.get("canon", ""):
		v.add_child(h.lab(Canon.HEARTS[a.canon][7], 16, Look.GOLD))
		if Canon.HEARTS[a.canon][6]: v.add_child(h.lab("Its price: %s." % Canon.price(a.canon), 16, Look.tone("bad")))
		if Canon.HEARTS[a.canon][5]: v.add_child(h.lab(Canon.asks(a.canon) + ".", 16, Look.MUTED))
	if a.type == "form":
		var s: Dictionary = Canon.SCHOOLS[Arts.school(a)]
		if s.weapons: v.add_child(h.lab("For: %s." % ", ".join(s.weapons.map(func(w: String) -> String: return ArmsPage.title(Data.GEAR.weapon[w].name) if w else "Empty hands")), 16, Look.MUTED))
		v.add_child(h.lab("Perfected: %s." % (s.deep[0].to_lower() + s.deep.substr(1)), 16, Look.MUTED))
	if a.get("gap", 0): v.add_child(h.lab(Lore.gap_text(a) + ".", 16, Look.tone("bad")))
	if a.get("hot", false) and g.sects.has(a.get("from", "")): v.add_child(h.lab("It belongs to the %s, and they do not know that we have it." % Sects.ALL[a.from].name, 16, Look.tone("bad")))

func about(a: Dictionary) -> void:
	var v := h._modal(a.name, "", true)
	v.add_child(ItemArt.art(a, 88))
	_words(v, a)
	v.add_child(h.lab(_known(a) + ".", 16, Look.MUTED))
	if a.get("gap", 0): v.add_child(h.btn("Mend it", func() -> void: _mend(a), true))
	var want: Array = g.disciples.filter(func(d: Dictionary) -> bool: return Arts.wants(g, d, a.id))
	var fit := func(d: Dictionary) -> float: return Items.fit(d, a.el) + (Arts.in_hand(d, a) * 0.2 if a.type == "form" else 0.0)
	want.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return fit.call(x) > fit.call(y))
	if want: v.add_child(h.section("Teach it to"))
	for d: Dictionary in want.slice(0, 8):
		v.add_child(h._card(h.row([Portrait.make(d, 40), h.col([h.lab(Lives.short(d), 17, Look.TEXT, true)] + h.person.fit_line(d, a.el), 0)], 8), func() -> void:
			if Arts.learn(g, d, a.id): h.main.sfx.play("good")
			about(a)))
	v.add_child(h.btn("Close", h.close_modal))

# --- the desk ---

func _desk() -> void:
	h.body.add_child(h.lab("Holes in a book can be filled by somebody with a head for it, or made larger. And whoever knows two forms to great success 大成 can try to make one art out of them.", 16, Look.MUTED))
	for w: Dictionary in g.lore.work:
		var d := Person.any(g, w.who)
		if d.is_empty(): continue
		h.body.add_child(h.row([Portrait.make(d, 48), h.col([h.lab("%s is mending %s" % [Lives.short(d), g.arts[w.a].name] if w.kind == "mend" else "%s is joining %s and %s" % [Lives.short(d), g.arts[w.a].name, g.arts[w.b].name], 17, Look.TEXT, true),
			h.bar(func() -> float: return clampf((g.time - w.from) / float(w.at - w.from), 0, 1), Look.GOLD, 6)], 4)], 10))
	if not Halls.has_room(g, "library"):
		h.body.add_child(h.lab("It takes a scripture pavilion.", 17, Look.MUTED))
		return
	var torn: Array = g.shelf.filter(func(id: int) -> bool: return g.arts[id].get("gap", 0) > 0)
	h.body.add_child(h.section("Books with holes in them"))
	if torn.is_empty(): h.body.add_child(h.lab("None.", 16, Look.MUTED))
	for id: int in torn: h.body.add_child(h.person.art_card(g.arts[id], "Mend it", func() -> void: _mend(g.arts[id])))
	h.body.add_child(h.section("Two arts into one"))
	var able: Array = g.disciples.filter(func(d: Dictionary) -> bool: return Person.realm(d) >= Lore.SECOND and d.forms.values().filter(func(m: float) -> bool: return m >= Lore.DEEP).size() >= 2)
	if able.is_empty(): h.body.add_child(h.lab("Nobody here knows two forms well enough yet.", 16, Look.MUTED))
	for d: Dictionary in able: h.body.add_child(h._card(h.row([Portrait.make(d, 44), h.lab(Lives.short(d), 18, Look.TEXT, true)], 10), func() -> void:
		_two = []
		_name = ""
		_join(d)))

func _mend(a: Dictionary) -> void:
	var v := h._modal(a.name, "Who shall sit down with it? It takes %d days. If it goes wrong there may be more holes than before, or a book that says something else." % (2 + a.tier), true)
	var all: Array = g.disciples.filter(func(d: Dictionary) -> bool: return Lore.work_problem(g, d, a.id) == "")
	all.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return Lore.mend_odds(g, x, a.id) > Lore.mend_odds(g, y, a.id))
	if all.is_empty() and g.disciples: v.add_child(h.lab(Lore.work_problem(g, g.disciples[0], a.id) + ".", 16, Look.tone("bad")))
	for d: Dictionary in all.slice(0, 6):
		v.add_child(h._card(h.row([Portrait.make(d, 40), h.lab(Lives.short(d), 17, Look.TEXT, true), h.lab("%d%%" % Lore.mend_odds(g, d, a.id), 17, Look.GOLD, true, false)], 8), func() -> void:
			if Lore.begin(g, d, a.id): h.main.sfx.play("good")
			h.close_modal()))
	v.add_child(h.btn("Close", h.close_modal))

func _join(d: Dictionary) -> void:
	var v := h._modal("Two arts into one", "The first gives the school, the element and what it does. The second gives a little of itself at the end.", true)
	var known: Array = d.forms.keys().filter(func(id: int) -> bool: return d.forms[id] >= Lore.DEEP)
	for id: int in known:
		v.add_child(h.person.art_card(g.arts[id], "" if id not in _two else ("Comes first" if _two[0] == id else "Comes second"), func() -> void:
			if id in _two: _two.erase(id)
			elif _two.size() < 2: _two.append(id)
			_join(d), d))
	if _two.size() == 2:
		var no := Lore.work_problem(g, d, _two[0], _two[1])
		var e := LineEdit.new()
		e.placeholder_text = Zh.of("A name for it")
		e.text = _name
		e.max_length = 24
		e.custom_minimum_size.y = 48
		e.text_changed.connect(func(t: String) -> void: _name = t)
		v.add_child(e)
		var b := h.btn(no if no else "Begin, %d%% likely" % Lore.join_odds(g, d, _two[0], _two[1]), func() -> void:
			if Lore.begin(g, d, _two[0], _two[1], _name): h.main.sfx.play("good")
			h.close_modal(), true)
		b.disabled = no != ""
		v.add_child(b)
	v.add_child(h.btn("Close", h.close_modal))

# --- the methods of one person ---

func hearts(d: Dictionary) -> void:
	h.body.add_child(h.section("Heart methods 心法"))
	for slot: String in ["heart", "lesser"]:
		var id: int = d[slot]
		if slot == "lesser" and d.heart < 0 and id < 0: continue
		if id >= 0:
			var a: Dictionary = g.arts[id]
			h.body.add_child(h.person.art_card(a, "%s, layer %d of 9" % ["Main" if slot == "heart" else "Lesser", Lore.layer(d, id)], func() -> void: choose(d, slot), d))
			h.body.add_child(h.bar(func() -> float: return minf(1.0, d.layers.get(id, 1.0) / 9.0), Look.EL[a.el], 6))
		else:
			var no := "" if slot == "heart" else ("A second method needs Foundation" if Person.realm(d) < Lore.SECOND else "")
			h.body.add_child(h._card(h.lab("No main method yet" if slot == "heart" else ("No lesser method yet" if no == "" else no), 17, Look.MUTED), func() -> void: if no == "": choose(d, slot)))
	var b := Lore.bond(g, d.heart, d.lesser, d)
	if d.heart >= 0 and d.lesser >= 0:
		var say: String = Lore.BONDS[b][0] + "."
		if b == "twin": say = "%s: %s." % [Canon.TWINS[Canon.twin(g.arts[d.heart].canon, g.arts[d.lesser].canon)][0], Items.stat_text(Canon.TWINS[Canon.twin(g.arts[d.heart].canon, g.arts[d.lesser].canon)][2])]
		h.body.add_child(h.lab(say, 16, Look.tone("bad") if b == "clash" else (Look.tone("good") if b else Look.MUTED)))
		if b == "clash": h.body.add_child(h.lab("%.1f%% a day that it goes wrong. If both reach the seventh layer first, they may make peace." % Lore.risk(g, d), 16, Look.MUTED))

func choose(d: Dictionary, slot: String) -> void:
	var v := h._modal("Main method" if slot == "heart" else "Lesser method", "It must match their law." if slot == "heart" else "Any element will do, but some fight the main one.", true)
	var all: Array = g.shelf.filter(func(id: int) -> bool: return g.arts[id].type == "heart" and id != d[slot])
	all.sort_custom(func(x: int, y: int) -> bool: return int(Lore.problem(g, d, x, slot) == "") * 100 + Items.rank(g.arts[x]) > int(Lore.problem(g, d, y, slot) == "") * 100 + Items.rank(g.arts[y]))
	if d[slot] >= 0: v.add_child(h.btn("Give up %s" % g.arts[d[slot]].name, func() -> void:
		Lore.drop(g, d, slot)
		h.close_modal()))
	if all.is_empty(): v.add_child(h.lab("Nothing on our shelves.", 17, Look.MUTED))
	for id: int in all.slice(0, 14):
		var no := Lore.problem(g, d, id, slot)
		var b := Lore.bond(g, d.heart if slot == "lesser" else id, id if slot == "lesser" else d.lesser, d)
		var note: String = no if no else (Lore.BONDS[b][0] if b else ("Layer %d" % Lore.layer(d, id) if d.layers.has(id) else ""))
		var c: Control = h.person.art_card(g.arts[id], note, func() -> void:
			if no: return
			if b == "clash": h._confirm("They will fight", "Both methods give 20% more, until the day they meet in one vein. Then it costs health, Qi and a layer, and feeds an inner demon.", "Begin it anyway", func() -> void: _take(d, id, slot))
			else: _take(d, id, slot), d)
		if no: c.modulate.a = 0.55
		v.add_child(c)
	v.add_child(h.btn("Close", h.close_modal))

func _take(d: Dictionary, id: int, slot: String) -> void:
	if Lore.take_up(g, d, id, slot): h.main.sfx.play("good")
	h.close_modal()
