class_name TenetsPage
extends RefCounted
## The way of the sect 道统: what we have sworn and how well we keep it, the beliefs laid out to choose from, and how others take it.

var h: Hud
var g: Dictionary:
	get: return h.g

const SEAL := {"sword": "剑", "mercy": "慈", "kin": "灵", "incense": "香", "silence": "静", "hearth": "亲", "coin": "通", "cauldron": "丹", "fang": "强", "elders": "祖", "letters": "书", "road": "路"}

## A belief as a picture: its plaque, or one carved character.
static func plaque(k: String, px: int, lit := true) -> Control:
	var made := Pictures.find("tenets/" + k, Vector2i(96, 96))
	if made: return ItemArt.make(made, px, Look.GOLD if lit else Look.MUTED, Look.EL[Tenets.LIST[k].el])
	return SignSeal.make(SEAL[k], Tenets.LIST[k].el, px, lit)

func show() -> void:
	h.close_modal()
	h._tall = true
	h._open_sheet("oath", "The way of the sect 道统", func() -> String: return str([g.oath.offer, g.oath.held.map(func(t: Dictionary) -> Array: return [t.id, int(t.zeal)]), g.oath.rest > g.time, Tenets.slots(g)]), _body)

func _body() -> void:
	h.hint("oath", "Up to three beliefs. Each changes a rule and wants a certain building. What we do keeps it alive, and how alive it is decides how much it gives.")
	if Tenets.called(g):
		h.body.add_child(h.row([SignSeal.make(Tenets.sign_of(g)[0], "fire" if g.creed else Tenets.LIST[Tenets.first(g)].el, 52, true, true), h.col([h.lab(g.sect, 22, Look.GOLD, true),
			h.lab(Tenets.called(g) if Zh.on else "%s %s" % [Tenets.called(g), Tenets.sign_of(g)], 17, Look.MUTED)], 2)], 12))
	if g.oath.held.is_empty(): h.body.add_child(h.lab("This sect has not sworn to anything yet.", 17, Look.MUTED))
	for t: Dictionary in g.oath.held: h.body.add_child(_held(t))
	for a: Dictionary in Tenets.accords(g):
		h.body.add_child(h._card(h.col([h.lab(_named(a), 18, Look.GOLD, true), h.lab("These two carry each other. Everyone: %s." % Tenets.sums_text(a.plus), 16, Look.MUTED)], 3), func() -> void: open(a.of[0])))
	_offers()
	if g.oath.held: _others()

static func _named(x: Dictionary) -> String: return x.name if Zh.on else "%s %s" % [x.name, x.han]

func _held(t: Dictionary) -> Control:
	var x: Dictionary = Tenets.LIST[t.id]
	return h._card(h.row([plaque(t.id, 54, t.zeal >= 25), h.col([h.lab(_named(x), 19, Look.GOLD, true), h.lab("Zeal %d" % int(t.zeal), 16, Look.MUTED),
		h.bar(func() -> float: return t.zeal / 100.0, Look.CINNABAR if t.zeal < 25 else Look.MALACHITE, 8), h.lab(x.rule + ".", 16)], 3)], 12), func() -> void: open(t.id))

func _offers() -> void:
	var n := Tenets.slots(g)
	if not Tenets.room(g):
		if n < Tenets.SLOTS.size(): h.body.add_child(h.lab("One more can be sworn after this: %s." % Goals.LIST[Tenets.SLOTS[n] - 1][0], 16, Look.MUTED))
		return
	h.body.add_child(h.section("What we could swear to"))
	if g.oath.offer.is_empty():
		h.body.add_child(h.lab("Nothing yet. Beliefs grow out of what a sect does, and are laid out here when their day comes.", 16, Look.MUTED))
		return
	for o: Array in g.oath.offer:
		var x: Dictionary = Tenets.LIST[o[0]]
		h.body.add_child(h._card(h.row([plaque(o[0], 54), h.col([h.lab(_named(x), 19, Look.GOLD, true), h.lab(o[1] + ".", 16, Look.MUTED), h.lab(x.rule + ".", 16)], 3)], 12), func() -> void: open(o[0])))
	h.body.add_child(h.lab("Others may be laid out in %d days." % maxi(1, ceili((g.oath.next - g.time) / float(Data.DAY))), 16, Look.MUTED))

func _others() -> void:
	h.body.add_child(h.section("How others take it"))
	for id: String in g.sects:
		var v := roundi(Tenets.tilt(g, id))
		if v: h.body.add_child(h.row([h.lab(Sects.ALL[id].name, 17, Look.TEXT, true), h.lab("%+d" % v, 17, Look.tone("good" if v > 0 else "bad"), true, false)]))

## One belief in full, sworn or not.
func open(k: String) -> void:
	var x: Dictionary = Tenets.LIST[k]
	var t := Tenets.of(g, k)
	var v := h._modal(x.name if Zh.on else "%s %s" % [x.name, x.han], "", true)
	var art := plaque(k, 92)
	art.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(art)
	v.add_child(h.section("What it changes"))
	v.add_child(h.lab(x.rule + ".", 17))
	var plus := Tenets.sums_text(Tenets.gives(k, Tenets.force(t) if t else 1.0))
	if plus: v.add_child(h.lab("Everyone: %s." % plus, 17))
	v.add_child(h.section("How it is kept"))
	v.add_child(h.lab("It grows: %s." % x.keep.to_lower(), 16))
	if x.breaks_text: v.add_child(h.lab("It suffers: %s." % x.breaks_text.to_lower(), 16, Look.tone("bad")))
	var n := Tenets.seated(g, k)
	v.add_child(h.lab("With %s of ours, all of it counts for more." % Data.a_room(x.seat) if not n else "Our %s stands behind it." % Data.ROOMS[x.seat].name.to_lower(), 16, Look.MUTED if not n else Look.tone("good")))
	for note: Array in t.get("notes", []): v.add_child(h.row([h.lab(note[0], 16, Look.MUTED), h.lab("%+d" % note[1], 16, Look.tone("good" if note[1] > 0 else "bad"), true, false)]))
	var near: Array = Tenets.ACCORDS.filter(func(a: Dictionary) -> bool: return k in a.of)
	if near:
		v.add_child(h.section("What carries it"))
		for a: Dictionary in near: v.add_child(h.lab("With this: %s." % Tenets.LIST[a.of[1] if a.of[0] == k else a.of[0]].name, 16, Look.MUTED))
	var glad: Array = g.disciples.filter(func(d: Dictionary) -> bool: return Tenets.suits(d, k) > 0)
	var sour: Array = g.disciples.filter(func(d: Dictionary) -> bool: return Tenets.suits(d, k) < 0)
	if glad or sour: v.add_child(h.section("What our people think"))
	if glad: v.add_child(h.lab("Glad of it: %s." % ", ".join(glad.map(func(d: Dictionary) -> String: return Lives.short(d))), 16, Look.tone("good")))
	if sour: v.add_child(h.lab("Against it: %s." % ", ".join(sour.map(func(d: Dictionary) -> String: return Lives.short(d))), 16, Look.tone("bad")))
	if t:
		v.add_child(h.btn("Take the oath back", func() -> void: h._confirm("Take the oath back?", Tenets.give_up_text(k) + ". No new oath for %d days." % Tenets.REST, "Take it back", func() -> void:
			Tenets.give_up(g, k)
			h.main.save()
			show())))
	else:
		var why := Tenets.swear_problem(g, k)
		if why: v.add_child(h.lab(why + ".", 16, Look.tone("bad")))
		var b := h.btn("Swear to it", func() -> void:
			if Tenets.swear(g, k):
				h.main.sfx.play("good")
				h.main.save()
			show(), true)
		b.disabled = why != ""
		v.add_child(b)
	v.add_child(h.btn("Close", h.close_modal))

## While a sect is founded: what it is from the first day.
func kinds(now: String, pick: Callable) -> Control:
	return h.col([h.lab("What kind of sect", 17, Look.GOLD, true), h.flow(Tenets.KINDS.keys().map(func(k: String) -> Button: return h.chip(Tenets.KINDS[k].name, now == k, func() -> void: pick.call(k)))),
		h.lab(Tenets.KINDS[now].text + ".", 16, Look.MUTED)], 6)
