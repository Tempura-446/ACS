class_name RefinePage
extends RefCounted
## Turning things into magic treasures: what goes in, who feeds it, which runes it takes, and what has become of them.

var h: Hud
var g: Dictionary:
	get: return h.g
var _key := ""
var _who := -1
var _star := 0

func show() -> void:
	h.close_modal()
	h._tall = true
	h._open_sheet("refine", "Waking a treasure", func() -> String: return str([_key, _who, _star, g.refine.get("runes", []), g.refine.get("offer", []), g.refine.is_empty(), g.star, g.vault.size(), _ours().map(func(x: Array) -> Array: return [x[1].id, x[1].fab.lv, x[1].fab.offer, x[1].name])]), _body)

## A thing as a small seal: a picture once there is one, and its character until then.
static func icon(t: Dictionary, px := 44) -> Control:
	var key: String = t.get("key", "")
	if key.begins_with("core_"): return FireView.thing(key)
	if key.begins_with("herb_"): return FireView.thing(key.trim_prefix("herb_"))
	if t.get("was", ""): return ItemArt.make(ItemArt.picture(t.was) if Data.GEAR.charm.has(t.was) else ItemArt._gear(t.was, t.el), px, Look.LINE, Look.EL[t.el])
	return ThingSeal.make(key, t.get("el", "earth"), px)

## Every refined treasure we have, with whoever carries it.
func _ours() -> Array:
	var out := []
	for d: Dictionary in g.disciples: if Fabao.of(d): out.append([d, Fabao.of(d)])
	for it: Dictionary in g.vault: if Fabao.is_one(it): out.append([{}, it])
	return out

func _body() -> void:
	h.hint("refine", "Someone at Foundation feeds the thing for a few days and gathers Qi more slowly meanwhile. Three times it wants a rune, and you choose one of three. It ends as a treasure anyone can carry.")
	if g.refine: _work()
	else: _choose()
	var all := _ours()
	if all:
		h.body.add_child(h.section("Awake"))
		for x: Array in all:
			h.body.add_child(h.person.item_card(x[1], "Level %d" % x[1].fab.lv + (", %s" % Lives.short(x[0]) if x[0] else ""), func() -> void:
				if x[0]: h.person.own_dialog(x[0], x[1])
				else: h.stores._item(x[1]), x[0]))
			if x[1].fab.offer: _runes(x[1].fab.offer, x[1], func(k: String) -> void: Fabao.etch(g, x[0], x[1], k))

func _work() -> void:
	var r: Dictionary = g.refine
	var d := Person.any(g, r.who)
	h.body.add_child(h.row([icon(r.thing, 64), h.col([h.lab(r.thing.name, 20, Look.EL[r.thing.el], true), h.lab("%s feeds it" % d.name if d else "Nobody feeds it", 16, Look.MUTED)], 0)], 12))
	h.body.add_child(h.bar(func() -> float: return g.refine.get("have", 100.0) / 100.0, Look.GOLD, 12))
	if r.offer:
		h.body.add_child(h.lab("It is waiting for its rune, number %d of 3." % (r.runes.size() + 1), 17, Look.GOLD, true))
		_runes(r.offer, {}, func(k: String) -> void: Fabao.choose(g, k))
	else:
		h.body.add_child(h.live(h.lab("", 16), "text", func() -> String: return "%d hours of work are left." % Fabao.hours_left(g) if g.refine else ""))
		if d and Person.find(g, d.id).is_empty(): h.body.add_child(h.lab("%s is away. It sleeps until they are back." % Lives.short(d), 16, Look.tone("bad")))
	if r.runes: h.body.add_child(h.lab("Runes: %s." % ", ".join(r.runes.map(func(k: String) -> String: return Fabao.RUNES[k][0].to_lower())), 16, Look.MUTED))

func _runes(offer: Array, it: Dictionary, cb: Callable) -> void:
	for k: String in offer:
		h.body.add_child(h._card(h.col([h.lab(Fabao.RUNES[k][0], 18, Look.TIER[3], true), h.lab(Fabao.rune_text(k, it) + ".", 16, Look.MUTED)], 0), func() -> void:
			cb.call(k)
			h.main.sfx.play("anvil")
			h.main.save()))

func _choose() -> void:
	var all := Fabao.things(g)
	if not all.any(func(t: Dictionary) -> bool: return t.key == _key): _key = ""
	var hands := Fabao.makers(g)
	if not hands.any(func(d: Dictionary) -> bool: return d.id == _who): _who = hands[0].id if hands else -1
	_star = mini(_star, mini(3, g.star))
	for part: Array in [["Things that lie about", all.filter(func(t: Dictionary) -> bool: return t.soul == 0.0 and not t.has("item"))], ["From the racks", all.filter(func(t: Dictionary) -> bool: return t.has("item"))], ["Cores and rare herbs", all.filter(func(t: Dictionary) -> bool: return t.key.begins_with("core_") or t.key.begins_with("herb_"))]]:
		if part[1].is_empty(): continue
		h.body.add_child(h.section(part[0]))
		h.body.add_child(h.flow(part[1].map(func(t: Dictionary) -> Button: return h.chip(t.name, t.key == _key, func() -> void: _key = t.key))))
	var t := Fabao.thing(g, _key)
	var d := Person.find(g, _who)
	if t:
		h.body.add_child(h.section("What it could be"))
		var leans: String = Items.stat_text({t.stat: Fabao.WORTH[t.stat] * Data.TIER_MULT[2]})
		h.body.add_child(h.row([icon(t, 64), h.col([h.lab(t.name, 19, Look.EL[t.el], true), h.lab(leans + ".", 16), h.lab("In a fight it %s." % Fabao.POWERS[t.power][0].to_lower(), 16, Look.MUTED)], 0)], 12))
	h.body.add_child(h.section("Who feeds it"))
	h.body.add_child(h.flow(hands.slice(0, 5).map(func(o: Dictionary) -> Button: return h.chip("%s %d" % [Lives.short(o), int(o.skills.craft)], o.id == _who, func() -> void: _who = o.id))))
	h.body.add_child(h.section("Star iron"))
	h.body.add_child(h.row(range(mini(3, g.star) + 1).map(func(i: int) -> Button: return h.chip("None" if i == 0 else str(i), _star == i, func() -> void: _star = i)) + [h.lab("have %d" % g.star, 16, Look.GOLD, true, false)]))
	if t and d: h.body.add_child(h.lab("This should wake as a %s." % Data.GEAR_TIERS[Fabao.tier_for(d, t, _star, 0.1)][0].to_lower(), 17, Look.GOLD, true))
	h.body.add_child(h.cost_row(Fabao.cost(_star)))
	var no := Fabao.problem(g, _key, _who, _star)
	var b := h.btn(no if no else "Begin", func() -> void:
		if not Fabao.begin(g, _key, _who, _star): return
		_key = ""
		_star = 0
		h.main.sfx.play("anvil")
		h.main.save(), true)
	b.disabled = no != ""
	h.body.add_child(b)

## What a treasure's own page says about it, for whoever carries it, or nobody.
func about(v: VBoxContainer, it: Dictionary, d := {}) -> void:
	if not Fabao.is_one(it): return
	var f: Dictionary = it.fab
	v.add_child(h.row([icon({"key": f.key, "el": it.el}, 56), h.col([h.lab("Level %d of %d" % [f.lv, Fabao.TOP], 17, Look.GOLD, true), h.bar(func() -> float: return 1.0 if f.lv >= Fabao.TOP else f.xp / Fabao.need(it), Look.GOLD, 10)], 4)], 12))
	v.add_child(h.lab("Runes: %s." % ", ".join(f.runes.map(func(k: String) -> String: return Fabao.RUNES[k][0].to_lower())), 16, Look.MUTED))
	if d:
		if f.natal == d.id: v.add_child(h.lab("Bound to their life. It gives a fifth more, and grows faster.", 16, Look.GOLD))
		elif not it.loan:
			var no := Fabao.bind_problem(d, it)
			var b := h.btn(no if no else "Let them bind it to their life", func() -> void:
				if Fabao.bind(g, d, it): h.main.sfx.play("good")
				h.person.own_dialog(d, it))
			b.disabled = no != ""
			v.add_child(b)
	v.add_child(h.btn("Give it another name", func() -> void: _rename(it)))

func _rename(it: Dictionary) -> void:
	var v := h._modal("What shall we call it?", "", true)
	var e := LineEdit.new()
	e.text = Zh.of(it.name)
	e.max_length = 24
	e.custom_minimum_size.y = 48
	e.select_all_on_focus = true
	v.add_child(e)
	v.add_child(h.btn("Carve the name", func() -> void:
		if e.text != Zh.of(it.name): Fabao.rename(g, it, e.text)
		h.main.save()
		h.close_modal(), true))
