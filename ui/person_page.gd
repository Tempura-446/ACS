class_name PersonPage
extends RefCounted
## The parts of a disciple's sheet about who they are to you: what you say to them, what they own, and whom they love.

var h: Hud
var g: Dictionary:
	get: return h.g
var said := {}  ## person id to the last thing they answered

func sig(d: Dictionary) -> Array:
	return [h.cast.sig(d), int(d.loyal), d.title, d.titles.size(), d.notes, d.rank, d.path, d.oath, d.mission, d.gear.size(), d.bag.size(), g.vault.size(), g.shelf.size(), d.heart, d.lesser, d.layers.values().map(func(v: float) -> int: return int(v)), d.forms.keys(), d.partner, d.student, d.master, d.feud, d.hall, d.job.get("id", ""), d.job.get("wage", 0), d.job.get("ask", 0), d.job.get("owed", 0), said.get(d.id, "")]

# --- talking ---

func talk(d: Dictionary) -> void:
	var body := h.body
	var line: String = said.get(d.id, "")
	if line: body.add_child(h.lab("\u201c%s\u201d" % line, 19, Look.GOLD))
	var say := []
	for w: String in Lives.WORDS:
		var b := h.btn(Lives.WORDS[w].name, func() -> void:
			said[d.id] = Lives.tell(g, d, w)
			h.main.voice.answer(d, {"praise": "praises their work", "scold": "scolds them", "why": "asks how they are and what they are doing", "comfort": "sits with them kindly"}[w], said[d.id], func(words: String) -> void: said[d.id] = words))
		b.disabled = not Lives.can_say(g, d, w)
		say.append(b)
	body.add_child(h.flow(say))
	h.cast.company(d)
	h.self_.hands(d)
	body.add_child(h.section(Lives.loyal_text(d)))
	body.add_child(h.row([h.lab("Loyalty", 16, Look.MUTED, false, false), h.bar(func() -> float: return d.loyal / 100.0, Look.GOLD, 10), h.live(h.lab("", 16, Look.TEXT, true, false), "text", func() -> String: return str(int(d.loyal)))]))
	for t: String in [Renown.why(d), Renown.hint(d)]: if t: body.add_child(h.lab(t + ".", 16, Look.MUTED if t != Renown.hint(d) else Look.GOLD))
	body.add_child(h.reasons(d.notes.filter(func(n: Array) -> bool: return n[1] != 0)))
	body.add_child(h.section("Tasks"))
	var m := Board.find(g, d.mission)
	if m: body.add_child(h.lab("Doing: %s, for %s." % [Board.text(g, m).to_lower(), Board.poster(g, m) if not m.official else "you"], 17))
	body.add_child(h.btn("Give a task", func() -> void: h.board.compose(d.id), true))
	if d.rank == 2 and d.stage >= Data.RANK_STAGE[3] and not Elders.has_seat(g): body.add_child(h.lab("Fit to be an elder, but all %d seats are taken." % Elders.seats(g), 16, Look.MUTED))
	if Lives.may_rise(g, d): body.add_child(h.btn("Raise to %s" % Data.RANKS[d.rank + 1].to_lower(), func() -> void: Lives.promote(g, d), true))
	body.add_child(h.section("Promise"))
	if d.oath:
		body.add_child(h.lab("You promised: %s. %d days left to keep your word." % [Lives.OATHS[d.oath.kind].name.to_lower(), maxi(0, ceili((d.oath.until - g.time) / float(Data.DAY)))], 17, Look.GOLD))
	else:
		body.add_child(h.lab("A promise lifts loyalty now, and more when kept. A broken one is not forgotten.", 16, Look.MUTED))
		var vows := []
		for k: String in Lives.OATHS: vows.append(h.chip(Lives.OATHS[k].name, false, func() -> void: said[d.id] = Lives.promise(g, d, k)))
		body.add_child(h.flow(vows))

# --- belongings ---

## The element something carries, in its own colour. Nothing for plain goods.
func el_tag(el: String) -> Array:
	return [h.lab(Items.element_text(el), 16, Look.EL.get(el, Look.TEXT), true, false)] if el else []

func fit_line(d: Dictionary, el: String) -> Array:
	var s := Items.fit_text(d, el) if d else ""
	return [h.lab(s, 16, Look.EL.get(el, Look.TEXT), true)] if s else []

func item_card(it: Dictionary, note: String, cb: Callable, d := {}) -> Control:
	var el := Items.element(it) if it.slot != "manual" else g.arts[it.art].el as String
	var head := h.row([h.lab(it.name, 18, Look.item(it), true)] + el_tag(el) + [h.lab(Items.stamp(it), 17, Look.item(it), true, false)])
	var foot: Control = h.row([h.lab("%s. %s" % [Items.cap(Items.tier_text(it)), Items.describe(g, it, d)], 16, Look.MUTED), h.lab(note, 16, Look.GOLD, true, false)])
	if it.get("unique", ""):
		foot = h.col([h.lab(Relics.power_text(it) + ".", 16, Look.TEXT), h.row([h.lab(Items.stat_text(Items.stats(it, d)) + ".", 16, Look.MUTED), h.lab(note, 16, Look.GOLD, true, false)])], 0)
		return h._card(h.row([RelicArt.make(g, it.unique, 64), h.col([head, foot] + fit_line(d, el), 0)], 10), cb)
	return h._card(h.row([ItemArt.of(g, it), h.col([head, foot] + fit_line(d, el), 0)], 10), cb)

## A button to the story of a thing there is only one of.
func tale_button(v: VBoxContainer, it: Dictionary) -> void:
	if it.has("kin"): v.add_child(h.lab(Clan.relic_text(g, it) + ".", 16, Look.GOLD))
	if not it.get("unique", ""): return
	v.add_child(h.btn("Its story", func() -> void: h.treasure.open(it.unique)))
	var who := Person.any(g, Relics.entry(g, it.unique).get("spirit", {}).get("who", -1)) if it.myth else {}
	if who: v.add_child(h.lab("Its spirit chose %s. With anyone else, its power sleeps." % who.name, 16, Look.GOLD))

func art_card(a: Dictionary, note: String, cb: Callable, d := {}) -> Control:
	return h._card(h.row([ItemArt.art(a), h.col([h.row([h.lab(a.name, 18, Look.TIER[a.tier], true)] + el_tag(a.el) + [h.lab(Items.stamp(a), 17, Look.TIER[a.tier], true, false)]),
		h.lab(Items.cap(Items.tier_text(a)) + ". " + Arts.describe(a, d) + (" Written by %s." % a.author if a.author else ""), 16, Look.MUTED)] + fit_line(d, a.el) + _more(d, a) + ([h.lab(note, 16, Look.GOLD, true)] if note else []), 0)], 10), cb)

## What a book lacks, what it costs, and whether the hand holds the right thing for it.
func _more(d: Dictionary, a: Dictionary) -> Array:
	var out := []
	if a.get("gap", 0): out.append(h.lab(Lore.gap_text(a) + ".", 16, Look.tone("bad")))
	if a.type == "heart" and a.get("canon", "") and Canon.HEARTS[a.canon][6]: out.append(h.lab("Its price: %s." % Canon.price(a.canon), 16, Look.tone("bad")))
	if d and a.type == "form" and Arts.in_hand(d, a): out.append(h.lab("The right weapon for it." if Arts.in_hand(d, a) > 0 else "Not the right weapon for it.", 16, Look.tone("good" if Arts.in_hand(d, a) > 0 else "bad")))
	return out

func gear(d: Dictionary) -> void:
	var body := h.body
	body.add_child(doll(d))
	h.arms.hand(d)
	h.arms.sets(d)
	if d.bag:
		body.add_child(h.section("Keeps"))
		for it: Dictionary in d.bag:
			if it.hidden: body.add_child(h._card(h.row([ItemArt.of(g, it), h.lab("Something wrapped in cloth. They would rather not say.", 17)], 10), func() -> void: own_dialog(d, it)))
			else: body.add_child(item_card(it, "For sale, %d" % it.price if it.has("price") else "Theirs", func() -> void: own_dialog(d, it), d))
	var spare: Array = g.vault.duplicate()
	if spare:
		body.add_child(h.section("Give from the stores"))
		spare.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Items.rank_for(d, a) > Items.rank_for(d, b))
		body.add_child(h.grid(spare.slice(0, 8).map(func(it: Dictionary) -> Control: return item_tile(it, give_dialog.bind(d, it), Items.better(d, it))), 4))
	h.lore.hearts(d)
	body.add_child(h.section("Forms 功法, %d of %d" % [d.forms.size(), Arts.room_for(d)]))
	for id: int in d.forms:
		body.add_child(art_card(g.arts[id], "%s, %d%%" % [Arts.depth(d.forms[id]), d.forms[id]], func() -> void: h.lore.about(g.arts[id]), d))
		body.add_child(h.bar(func() -> float: return d.forms.get(id, 0.0) / 100.0, Look.TIER[g.arts[id].tier], 6))
	if d.forms.is_empty(): body.add_child(h.lab("They pick one up when they train.", 16, Look.MUTED))
	var want: Array = g.shelf.filter(func(id: int) -> bool: return Arts.wants(g, d, id))
	if want:
		body.add_child(h.section("On our shelves for them"))
		want.sort_custom(func(a: int, b: int) -> bool: return Items.rank_for(d, g.arts[a]) > Items.rank_for(d, g.arts[b]))
		for one: Control in h.few("want", want, func(id: int) -> Control: return art_card(g.arts[id], "Teach it", func() -> void:
			Arts.learn(g, d, id)
			h.main.sfx.play("good"), d), 4, Callable(), "%d more on the shelf"): body.add_child(one)
	if d.muse: body.add_child(h.lab("They are writing a new %s, %d%% done." % ["heart method" if d.muse.type == "heart" else "form", d.muse.have / Arts.MUSE * 100], 17, Look.GOLD))
	for a: Dictionary in Arts.secrets(g, d):
		body.add_child(h._card(h.col([h.lab("An art they have not shown anyone", 18, Look.TIER[a.tier], true), h.lab("Ask them to share it, %d%% likely" % Arts.share_odds(d), 16, Look.MUTED)], 0), func() -> void:
			said[d.id] = "Copy it carefully, then. It bites." if Arts.ask_share(g, d, a.id) else "It is not finished. It may never be finished."
			h._tab = "Talk"))

## Whoever it is stands in the middle, and what they wear lies round them. An empty place asks what there is for it.
func doll(d: Dictionary) -> Control:
	var sides := [h.col([], 6), h.col([], 6)]
	var slots: Array = Data.SLOTS.keys()
	for i: int in slots.size():
		var slot: String = slots[i]
		var it: Dictionary = d.gear.get(slot, {})
		var spare: bool = it.is_empty() and g.vault.any(func(x: Dictionary) -> bool: return x.slot == slot)
		var empty := ItemArt.make(null, 58, Look.GOLD if spare else Look.LINE, Look.MUTED)
		var pic: Control = ItemArt.of(g, it, 58) if it else empty
		var one := h.tile(pic, it.name if it else Data.SLOTS[slot], own_dialog.bind(d, it) if it else _fill.bind(d, slot), {"soft": it.is_empty(), "rim": Look.item(it) if it else Look.LINE, "call": spare})
		one.size_flags_vertical = Control.SIZE_EXPAND_FILL
		one.custom_minimum_size.x = 104
		one.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		(sides[0 if i < 4 else 1] as Control).add_child(one)
	var face := Portrait.make(d, 150)
	face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var mid := h.col([face], 8)
	mid.alignment = BoxContainer.ALIGNMENT_CENTER
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return h.row([sides[0], mid, sides[1]], 6)

## What the stores have for one empty place.
func _fill(d: Dictionary, slot: String) -> void:
	var some: Array = g.vault.filter(func(x: Dictionary) -> bool: return x.slot == slot)
	some.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Items.rank_for(d, a) > Items.rank_for(d, b))
	if some.is_empty():
		h.toast("Nothing in the stores for that.", "info")
		return
	var v := h._modal(Data.SLOTS[slot], "", true)
	v.add_child(h.grid(some.slice(0, 12).map(func(it: Dictionary) -> Control: return item_tile(it, give_dialog.bind(d, it), Items.better(d, it))), 3))

## A thing by its picture and name. A green arrow means it is better than what they have.
func item_tile(it: Dictionary, cb: Callable, better := false) -> Control:
	var how := {"rim": Look.item(it)}
	if better: how.sign = "up"
	return h.tile(ItemArt.of(g, it, 62), it.name, cb, how)

func give_dialog(d: Dictionary, it: Dictionary) -> void:
	var now: Dictionary = d.gear.get(it.slot, {})
	var v := h._modal(it.name, "%s. %s." % [Items.full_tier(it), Items.describe(g, it, d)], true)
	if not Fabao.is_one(it): v.add_child(ItemArt.of(g, it, 104))
	for l: Control in fit_line(d, Items.element(it) if it.slot != "manual" else g.arts[it.art].el): v.add_child(l)
	tale_button(v, it)
	h.refine.about(v, it)
	h.arms.about(v, it, func() -> void: give_dialog(d, it))
	if now: v.add_child(h.lab("They wear %s, %s." % [now.name, Items.tier_text(now)], 16, Look.MUTED))
	v.add_child(h.btn("Give it to %s for good" % Lives.short(d), func() -> void:
		Items.give(g, d, it)
		h.main.sfx.play("good")
		h.close_modal(), true))
	v.add_child(h.lab("A gift is worth %d loyalty." % (4 + it.tier * 3), 16, Look.MUTED))
	v.add_child(h.btn("Keep it in the stores", h.close_modal))

func own_dialog(d: Dictionary, it: Dictionary) -> void:
	if it.slot == "beast" and Beasts.of(d) == it:
		h.beasts.show(it.id)
		return
	var secret: bool = it.hidden
	var v := h._modal("Something in cloth" if secret else it.name, "%s came home with this and has not mentioned it." % Lives.short(d) if secret else "%s. %s." % [Items.full_tier(it), Items.describe(g, it, d)], true)
	if not Fabao.is_one(it): v.add_child(ItemArt.of(g, it, 104))
	if not secret:
		tale_button(v, it)
		h.refine.about(v, it, d)
		h.arms.about(v, it, func() -> void: own_dialog(d, it))
	if Relics.bound(it):
		v.add_child(h.lab("Nobody owns it, and it cannot be asked for. It chose %s." % Lives.short(d), 16, Look.MUTED))
		v.add_child(h.btn("Leave them be", h.close_modal))
		return
	if it.loan:
		v.add_child(h.btn("Take it back", func() -> void:
			Items.take_off(g, d, it.slot)
			h.close_modal(), true))
	else:
		if d.bag.has(it) and it.slot != "manual" and not secret:
			v.add_child(h.btn("Ask them to wear it", func() -> void:
				Items.wear(g, d, it)
				h.close_modal()))
		var price: int = it.get("price", ceili(Items.value(it) * 1.5))
		if not secret:
			var buy := h.btn("Buy it for %d spirit stones" % price, func() -> void:
				Items.buy(g, d, it)
				h.close_modal(), it.has("price"))
			buy.disabled = g.stock.spirit < price
			v.add_child(buy)
		var o := Items.ask_odds(g, d, it)
		v.add_child(h.section("Ask them to %s, %d%%" % ["show it and hand it over" if secret else "hand it over", o.chance]))
		v.add_child(h.reasons(o.why))
		v.add_child(h.btn("Ask", func() -> void:
			var yes := Items.ask(g, d, it)
			said[d.id] = "Take it. It was always the sect's." if yes else ("What cloth?" if secret else "No. I bled for it.")
			h.main.sfx.play("good" if yes else "bad")
			h._tab = "Talk"
			h.close_modal()))
	v.add_child(h.btn("Leave it", h.close_modal))

# --- path, family ---

func fork(d: Dictionary) -> void:
	h.body.add_child(h.section("A fork in the way"))
	h.body.add_child(h.lab("At Foundation everyone chooses once, for good. Left alone, %s would take %s." % [Lives.short(d), Data.PATHS[Lives.leaning(d)].name], 16, Look.MUTED))
	for p: String in Data.PATHS:
		h.body.add_child(h._card(h.col([h.lab(Data.PATHS[p].name, 18, Look.tone("bad") if p == "crooked" else Look.TEXT, true), h.lab(Data.PATHS[p].desc, 16, Look.MUTED)], 0), func() -> void:
			Lives.choose_path(g, d, p)
			h.main.sfx.play("good")))

func family(d: Dictionary) -> void:
	var body := h.body
	if Demonic.openly(d): h.dark.bar(d)
	if Husk.openly(d): h.soul.bar(d)
	if d.has("past"): h.soul.past(d)
	body.add_child(h.section("%d years old, %d spirit stones of their own" % [Lives.age(g, d), int(d.purse)]))
	if Zodiac.of(d):
		var s: Dictionary = Zodiac.SIGNS[Zodiac.of(d)]
		body.add_child(h._card(h.row([SignSeal.make(s.char, s.el, 44), h.col([h.lab("Born under the %s %s" % [s.name, s.han], 18, Look.TEXT, true), h.lab(Zodiac.gift_text(Zodiac.of(d)) + (". Their own year" if Zodiac.own_year(g, d) else ""), 16, Look.MUTED)], 2)], 10), func() -> void: h.signs.show(Zodiac.of(d))))
	body.add_child(h.lab("With luck they will live to about %d." % Lives.lifespan(d), 16, Look.MUTED))
	if d.demon >= 10:
		body.add_child(h.row([h.lab("Inner demon", 17, Look.tone("bad")), h.bar(func() -> float: return d.demon / 100.0, Look.CINNABAR, 10), h.live(h.lab("", 16, Look.TEXT, true, false), "text", func() -> String: return str(int(d.demon)))]))
		body.add_child(h.lab("At 100 it speaks aloud. Comfort, a Still heart pill and good company quiet it.", 16, Look.MUTED))
