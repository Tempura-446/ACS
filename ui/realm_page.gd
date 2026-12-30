class_name RealmPage
extends RefCounted
## A gate has opened: who goes through it. And, once they have, the way from chamber to chamber.

var h: Hud
var g: Dictionary:
	get: return h.g
var _who: Array = []
var _told := ""  ## the blessing whose words are shown

func _title(el: String) -> String:
	return "%s %s" % [Realm.LIST[el].name, Realm.LIST[el].han]

## On the World map, above everything else there is to say about the place.
func panel(into: VBoxContainer) -> void:
	var r: Dictionary = g.realm
	if r.is_empty() or r.state == "in": return
	into.add_child(h.section(_title(r.el)))
	if r.state in ["near", "open"]: into.add_child(h.lab(DepthLore.THEMES[r.theme].rumour, 16, Look.MUTED))
	match r.state:
		"near": into.add_child(h.lab("The gate opens in %d hours, at %s, and stands for %d days." % [Realm.hours_left(g), Region.site(g, r.site).name, Realm.OPEN], 17, Look.EL[r.el]))
		"done": into.add_child(h.lab("Our people have been through it. It closes in %d hours." % Realm.hours_left(g), 16, Look.MUTED))
		"open":
			into.add_child(h.lab("The gate at %s is open for %d hours more." % [Region.site(g, r.site).name, Realm.hours_left(g)], 17, Look.EL[r.el], true))
			into.add_child(h.btn("Prepare a party" if not Realm.coming(g) else "Our people are on their way", show, true))

func show() -> void:
	h.close_modal()
	_who = _who.filter(func(x: int) -> bool: return not Person.find(g, x).is_empty())
	h._tall = true
	h._open_sheet("realm", _title(g.realm.el), func() -> String: return str([_who, g.battle.choose, Realm.problem(g, _who), g.disciples.size()]), _body)

func _body() -> void:
	if g.realm.is_empty():
		h.close_sheet.call_deferred()
		return
	var el: String = g.realm.el
	var it: Dictionary = Realm.LIST[el]
	var who := War.party(g, _who)
	h.hint("realm", "Up to four go. Every step inside costs air, and so does the way out. Under the first heart there are two more. The valley waits while they are in there, but not while they walk.")
	h.body.add_child(h.lab(it.text, 17, Look.MUTED))
	h.body.add_child(h.lab("The law of this place: %s." % (it.law[0].to_lower() + it.law.substr(1)), 18, Look.EL[el], true))
	h.body.add_child(h.lab(it.does, 16))
	var made: Dictionary = DepthLore.THEMES[g.realm.theme]
	h.body.add_child(h.section("%s %s" % [made.name, made.han]))
	h.body.add_child(h.lab(made.text, 16, Look.MUTED))
	var deep: int = g.depths.best.get(g.realm.theme, 0)
	h.body.add_child(h.lab("It goes down three floors.\n" + ("We have never been in one like it." if deep == 0 else ["We know the first floor.", "We have been on the second floor.", "We have stood at the bottom."][deep - 1]), 16))
	if not g.depths.keeps.has(made.keep): h.body.add_child(h.lab("At the very bottom: %s. %s." % [Depths._low(DepthLore.KEEPS[made.keep].name), DepthLore.KEEPS[made.keep].does], 16, Look.GOLD))
	h.body.add_child(h.section("Who goes, %d of %d" % [who.size(), Realm.PARTY]))
	h.body.add_child(h.lab("Not only fighters: sharp senses hear what lies ahead and open sealed doors, wit reads, will faces the mirror, and a good talker can save a fight.", 16, Look.MUTED))
	var all: Array = g.disciples.duplicate()
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Person.might(a) > Person.might(b))
	for d: Dictionary in all: _one(d)
	h.body.add_child(h.section("Formation"))
	h.body.add_child(h.flow([h.chip("They choose", g.battle.choose == "", func() -> void: g.battle.choose = "")] + g.battle.known.keys().map(func(k: String) -> Button: return h.chip("%s %s" % [Battle.FORMS[k].name.get_slice(" ", 0), Battle.FORMS[k].han], g.battle.choose == k, func() -> void: g.battle.choose = k))))
	h.body.add_child(h.lab("%d hours on the road each way." % Region.road(Region.site(g, g.realm.site), who, g), 16, Look.MUTED))
	if g.raid_warned: h.body.add_child(h.lab("Attackers are a day away from our own valley.", 17, Look.tone("bad"), true))
	var no := Realm.problem(g, _who)
	var b := h.btn("Set out" if not no else no, func() -> void:
		if not Realm.send(g, _who): return
		_who = []
		h.main.sfx.play("good")
		h.main.save()
		h.close_sheet(), true)
	b.disabled = no != ""
	h.body.add_child(b)
	_kept()

## What we have brought home from the bottom.
func _kept() -> void:
	if g.depths.keeps.is_empty(): return
	h.body.add_child(h.section("Treasures from the bottom, %d of %d" % [g.depths.keeps.size(), DepthLore.KEEPS.size()]))
	for k: String in g.depths.keeps:
		var it: Dictionary = DepthLore.KEEPS[k]
		var words := h.col([h.lab("%s %s" % [it.name, it.han], 17, Look.GOLD, true), h.lab(it.does, 16), h.lab(it.text, 15, Look.MUTED)], 0)
		var tex := Pictures.find("keeps/" + k, Vector2i(64, 64))
		if tex:
			var pic := TextureRect.new()
			pic.texture = tex
			pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			h.body.add_child(h.row([pic, words], 10))
		else: h.body.add_child(words)

func _one(d: Dictionary) -> void:
	var no := Region.can_go(d)
	var on: bool = _who.has(d.id)
	var best: String = ["sense", "wit", "will", "bone", "grace"].reduce(func(a: String, b: String) -> String: return a if Stats.of(d, a) >= Stats.of(d, b) else b)
	var c := h.chip("Goes" if on else "Stays", on, func() -> void:
		if on: _who.erase(d.id)
		elif _who.size() < Realm.PARTY: _who.append(d.id))
	c.custom_minimum_size.x = 96
	c.size_flags_horizontal = Control.SIZE_SHRINK_END
	c.disabled = no != ""
	h.body.add_child(h.row([Portrait.make(d, 44), h.col([h.lab(Lives.short(d), 17, Look.TEXT, true), h.lab(no if no else "Strength %d, %s %d" % [Person.might(d), Stats.SIX[best].name.to_lower(), Stats.of(d, best)], 16, Look.MUTED)], 0), c], 10))

# --- inside ---

func inside() -> void:
	var r: Dictionary = g.realm
	var fresh: bool = h.modal == null or not h.modal.has_meta("realm")
	h.close_modal()
	h.modal = Control.new()
	var m := h.modal
	m.theme = h.root.theme
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.set_meta("realm", true)
	var back := PanelContainer.new()
	back.add_theme_stylebox_override("panel", Look.board(Look.LACQUER, 12))
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_child(back)
	var e := Events.view(g)
	var map := RealmMap.new()
	map.g = g
	var view := h.root.size
	map.fit(minf(1.0, minf((view.x - 40) / RealmMap.SIZE.x, (view.y - 40 if h.wide else view.y * 0.44) / RealmMap.SIZE.y)))
	map.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	map.chosen.connect(func(i: int) -> void: _do("go%d" % i))
	var into := h.col([], 8)
	var need := Realm.way_out(g)
	var tight: bool = r.air <= need
	var air := h.lab("Air %d" % maxi(0, r.air), 21, Look.tone("bad") if r.air < need else (Look.GOLD if tight else Look.tone("good")), true, false)
	var where := h.title(DepthLore.THEMES[r.theme].name, 22)
	var head := h.row([h.col([where, h.lab("%s, %s floor" % [Realm.name_of(g), ["first", "second", "third"][r.floor - 1]], 15, Look.MUTED)], 0), air])
	into.add_child(h.lab(("The way out from here costs %d." % need if need else "The way out stands open.") + " %s: %s." % [Data.EL_NAME[r.el], Realm.LIST[r.el].law[0].to_lower() + Realm.LIST[r.el].law.substr(1)], 15, Look.MUTED))
	var faces := []
	for d: Dictionary in Realm.party(g):
		faces.append(h.col([Portrait.make(d, 48), h.bar(func() -> float: return d.hp / Person.max_hp(d), Look.CINNABAR, 5)], 2))
	into.add_child(h.row(faces, 8))
	into.add_child(h.lab(_others(), 15, Look.MUTED))
	if e.title != Realm.name_of(g): into.add_child(h.lab(e.title, 20, Look.GOLD, true))
	if e.text: into.add_child(h.lab(e.text, 17))
	var keys: Array = Realm.options(g)
	for o: Array in keys:
		into.add_child(h._card(h.col([h.lab(o[1], 18, Look.TEXT, true)] + ([h.lab(o[2], 16, Look.MUTED)] if o[2] else []), 0), func() -> void: _do(o[0])))
	_carried(into)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.scroll_deadzone = 12
	scroll.add_child(into)
	h._pass_drag(into)
	if h.wide: back.add_child(h.row([map, h.col([head, scroll], 6)], 12))
	else: back.add_child(h.col([head, map, scroll], 6))
	h.add_child(m)
	if fresh: h.main.sfx.play("good", 0.7)

## Blessings and curses, small. A tap says what one does.
func _carried(into: VBoxContainer) -> void:
	var r: Dictionary = g.realm
	if r.boons.is_empty() and r.curses.is_empty(): return
	into.add_child(h.section("What we carry with us"))
	var chips := []
	for k: String in r.boons + r.curses:
		var it: Dictionary = DepthLore.BOONS.get(k, DepthLore.CURSES.get(k, {}))
		var bad: bool = r.curses.has(k)
		var c := h.chip(it.name, _told == k, func() -> void:
			_told = "" if _told == k else k
			inside())
		c.add_theme_color_override("font_color", Look.tone("bad") if bad else (Look.GOLD if Depths.full(g, it.thread) else Look.TEXT))
		chips.append(c)
	into.add_child(h.flow(chips))
	if _told not in r.boons + r.curses: return
	var it: Dictionary = DepthLore.BOONS.get(_told, DepthLore.CURSES.get(_told, {}))
	into.add_child(h.lab(it.does, 16))
	if it.has("thread"):
		var t: Dictionary = DepthLore.THREADS[it.thread]
		into.add_child(h.lab("%s, %d of 3. With three: %s." % [t.name, mini(3, Depths.thread(g, it.thread)), Depths._low(t.full)], 15, Look.MUTED))

func _others() -> String:
	var r: Dictionary = g.realm
	var name: String = Sects.ALL[r.rival.sect].name
	match r.rival.state:
		"none": return "We hear nobody else down here."
		"with": return "The %s walks with us." % name
		"gone": return "The %s has left." % name
	if r.rooms[r.rival.at].kind == "heart": return "The %s is at the heart!" % name
	return "The %s is in here too, %s." % [name, "ahead of us" if r.rooms[r.rival.at].row > Realm.here(g).get("row", -1) else ("behind us" if r.rooms[r.rival.at].row < Realm.here(g).get("row", -1) else "level with us")]

func _do(k: String) -> void:
	var go := func() -> void:
		Realm.act(g, k)
		h.main.sfx.play("tap")
		h.main.save()
		if g.event and g.event.id == "realm": inside()
		else: h.close_modal()
	go.call()
