class_name AnchorPage
extends RefCounted
## Specialty rooms 五行秘室: what can be built and with what, the materials in the stores, the legendary anchors and the circle of five.

var h: Hud
var g: Dictionary:
	get: return h.g
var _type := ""  ## the kind of room whose plans are open

static func picture(it: Dictionary, px: int) -> Control:
	var old: bool = it.has("legend")
	var made := Pictures.find("anchors/" + it.legend, Vector2i(112, 112)) if old else Pictures.find("essences/" + it.essence, Vector2i(80, 80))
	if made: return ItemArt.make(made, px, Look.item(it), Look.EL[it.el])
	return SignSeal.make(Essence.LEGENDS[it.legend].han[0] if old else Elements.HAN[it.el], it.el, px, true, old or it.tier >= 3)

func show() -> void:
	h.close_modal()
	h._tall = true
	h._open_sheet("anchors", "Specialty rooms 五行秘室", func() -> String: return str([_type, g.anchors.offer, g.anchors.ring, g.stock.spirit, g.cores, g.vault.size(), g.vault.map(func(it: Dictionary) -> String: return it.name), g.rooms.map(func(r: Dictionary) -> Array: return [r.get("anchor", {}).get("id", -1), r.get("spec", {}), r.has("remake"), r.done])]), _body)

func _body() -> void:
	h.hint("anchors", "Two of a kind, and one of the element that feeds it, turn a room into a specialty room. Any of these can also be set in a room as it is: that turns the room too, but does much less. Only the six legendary anchors do it in full, and more.")
	_seller()
	_plans()
	_circle()
	_legends()
	_goods()

func _seller() -> void:
	var o: Dictionary = g.anchors.offer
	if o.is_empty(): return
	h.body.add_child(h.section("At the gate"))
	h.body.add_child(h.row([picture(o.what, 56), h.col([h.lab(Essence.says(o), 18, Look.TIER[o.says], true), h.lab("So they say. One in five is less than they say.", 16, Look.MUTED)], 2)], 12))
	var b := h.btn("Buy it for %d spirit stones" % o.price, func() -> void:
		if Essence.buy(g): h.main.save(), true)
	b.disabled = g.stock.spirit < o.price
	h.body.add_child(b)

# --- the plans ---

func _plans() -> void:
	h.body.add_child(h.section("What can be built"))
	if not Refit.open(g):
		h.body.add_child(h.lab("Not before this: %s." % Goals.LIST[Refit.OPEN - 1][0], 16, Look.MUTED))
		return
	var types := []
	for k: String in Refit.LIST: if Goals.unlocked(g, Refit.LIST[k].type) and Refit.LIST[k].type not in types: types.append(Refit.LIST[k].type)
	if _type not in types: _type = types[0]
	h.body.add_child(h.flow(types.map(func(t: String) -> Button: return h.chip(Data.ROOMS[t].name, _type == t, func() -> void: _type = t))))
	for k: String in Refit.LIST: if Refit.LIST[k].type == _type: h.body.add_child(plan(k, {}))

## One specialty room on paper. With a room, it is the plan for that very room.
func plan(key: String, r: Dictionary) -> Control:
	var x: Dictionary = Refit.LIST[key]
	var top := Refit.reach(g, key)
	var at := maxi(0, top)
	var need := Refit.recipe(key)
	var have := Refit.have(g, key, at)
	var bits := []
	for el: String in need: bits.append(h.row([SignSeal.make(Elements.HAN[el], el, 26, have[el] >= need[el]), h.lab("%d/%d" % [mini(have[el], need[el]), need[el]], 16, Look.TEXT if have[el] >= need[el] else Look.MUTED, true, false)], 4))
	var head := [h.lab(x.name, 18, Look.EL.get(x.el, Look.GOLD).lightened(0.25), true)]
	if not Zh.on: head.append(h.lab(x.han, 16, Look.MUTED, true, false))
	return h._card(h.col([h.row(head), h.lab(Refit.gives(key, {"tier": at, "fine": false})[0] + ".", 16, Look.MUTED), h.flow(bits)], 4), func() -> void: _open_plan(key, r))

func _open_plan(key: String, r: Dictionary) -> void:
	var x: Dictionary = Refit.LIST[key]
	var v := h._modal(x.name if Zh.on else "%s %s" % [x.name, x.han], x.text, true)
	var need := Refit.recipe(key)
	v.add_child(h.lab("Built out of %s, with %s." % [Data.a_room(x.type), ", ".join(need.keys().map(func(el: String) -> String: return "%s × %d" % [Essence.KINDS[el].name, need[el]]))], 17))
	var rooms: Array = [r] if r else g.rooms.filter(func(o: Dictionary) -> bool: return o.type == x.type and o.done)
	if rooms.is_empty(): v.add_child(h.lab("Build %s first." % Data.a_room(x.type), 16, Look.tone("bad")))
	var top := Refit.reach(g, key)
	for t in 5:
		if t > top and t > 0 and not (t == top + 1): continue
		v.add_child(h.section("%s %s" % ["With things of this rank:", Essence.TIERS[t][0]]))
		for s: String in Refit.gives(key, {"tier": t, "fine": false}): v.add_child(h.lab(s + ".", 16, Look.MUTED))
		var have := Refit.have(g, key, t)
		if t > top:
			v.add_child(h.lab("We have %s." % ", ".join(need.keys().map(func(el: String) -> String: return "%s %d/%d" % [Essence.KINDS[el].name, mini(have[el], need[el]), need[el]])), 16, Look.tone("bad")))
			continue
		for o: Dictionary in rooms:
			var no := Refit.problem(g, o, key, t)
			var say := "Rebuild the %s here, feng shui %+d: %d spirit stones" % [Refit.name_of(o).to_lower(), _after(o, key, t), Refit.fee(key, t)]
			var b := h.btn(no if no else say, func() -> void:
				if Refit.begin(g, o.id, key, t):
					h.main.sfx.play("good", 0.75)
					h.toast("Marked for rebuilding. Disciples will do the work.")
					h.main.save()
				h.close_modal()
				h.open_room(o.id), true)
			b.disabled = no != ""
			v.add_child(b)
	v.add_child(h.lab("Now and then one comes out better than it was drawn, and does a fifth more.", 16, Look.MUTED))
	v.add_child(h.btn("Close", h.close_modal))

func _after(r: Dictionary, key: String, t: int) -> int:
	var x := r.duplicate()
	x.spec = {"key": key, "tier": t, "fine": false}
	return FengShui.score(g, x).score

# --- the circle ---

func _circle() -> void:
	h.body.add_child(h.section("The circle of five 五行归元"))
	var have := Essence.circle(g)
	h.body.add_child(h.row(Data.ELS.map(func(el: String) -> Control: return SignSeal.make(Elements.HAN[el], el, 44, have.has(el))), 10))
	var n: int = g.anchors.ring
	if n >= 0: h.body.add_child(h.lab("Closed. Everyone has this:", 16))
	else: h.body.add_child(h.lab("Turn five rooms to the five elements, and everyone has this. It is as strong as the weakest of the five.", 16, Look.MUTED))
	h.body.add_child(h.lab(Items.stat_text(Essence.ring_plus(maxi(0, n))) + ".", 16, Look.GOLD if n >= 0 else Look.MUTED))
	for r: Dictionary in g.rooms:
		if r.has("spec"): h.body.add_child(h._card(h.col([h.row([h.lab(Refit.name_of(r), 18, Look.TIER[r.spec.tier], true), h.lab(Essence.TIERS[r.spec.tier][1], 16, Look.TIER[r.spec.tier], true, false)]), h.lab("Feng shui %+d" % FengShui.score(g, r).score, 16, Look.MUTED)], 2), func() -> void: h.open_room(r.id)))

# --- the legendary ones ---

func _legends() -> void:
	h.body.add_child(h.section("Legendary anchors 传世镇物"))
	var have := Essence.ours(g)
	h.body.add_child(h.lab("%d of 6 are with us. There is one of each. Realms and wars hide them, and three primal things of one element may become one." % have.size(), 16, Look.MUTED))
	for k: String in have:
		var r: Dictionary = have[k]
		var x: Dictionary = Essence.LEGENDS[k]
		var it: Dictionary = r.anchor if r else {}
		if not r: for o: Dictionary in g.vault: if o.get("legend", "") == k: it = o
		if it.is_empty():
			h.body.add_child(h.lab("The %s is being carried by one of ours." % x.name, 16))
			continue
		var kids := [h.lab(x.name, 18, Look.LEGEND, true), h.lab(x.more + ".", 16, Look.MUTED)]
		if r: kids.append(h.lab("In the %s" % Refit.name_of(r).to_lower() if Essence.awake(g, r) else "Asleep in the %s: the feng shui there is bad" % Refit.name_of(r).to_lower(), 16))
		else: kids.append(h.lab("In the stores", 16))
		h.body.add_child(h._card(h.row([picture(it, 56), h.col(kids, 2)], 10), func() -> void:
			if r: h.open_room(r.id)
			else: h.stores._item(it)))

# --- the materials ---

func _goods() -> void:
	h.body.add_child(h.section("Materials in the stores"))
	var line := []
	for a: Dictionary in Essence.goods(g): if not line.any(func(x: Dictionary) -> bool: return x.name == a.name): line.append(a)
	if line.is_empty(): h.body.add_child(h.lab("None yet. They come home from journeys, realms and wars, a seller brings one now and then, and beast cores can be pressed into one.", 16, Look.MUTED))
	line.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.tier > b.tier or a.tier == b.tier and a.el < b.el)
	for a: Dictionary in line:
		var n := Essence.same(g, a).size()
		var top := [h.lab(a.name, 18, Look.TIER[a.tier], true)]
		if n > 1: top.append(h.lab("× %d" % n, 17, Look.GOLD, true, false))
		h.body.add_child(h._card(h.row([picture(a, 48), h.col([h.row(top), h.lab("Worn: %s." % Items.stat_text(Items.stats(a)).to_lower(), 16, Look.MUTED)], 2)], 10), func() -> void: h.stores._item(a)))
	h.body.add_child(h.section("Press beast cores into one"))
	h.body.add_child(h.lab("Three cores of an element and %d spirit stones make a dormant material." % Essence.PRESS, 16, Look.MUTED))
	h.body.add_child(h.flow(Data.ELS.map(func(el: String) -> Button:
		var b := h.btn("%s, %d" % [Data.EL_NAME[el], g.cores.get(el, 0)], func() -> void:
			if Essence.press(g, el): h.main.save())
		b.disabled = Essence.press_problem(g, el) != ""
		return b)))

## What can be done with one of these, on its page in the stores.
func about(v: VBoxContainer, it: Dictionary) -> void:
	if it.has("legend"):
		v.add_child(h.lab(Essence.LEGENDS[it.legend].text, 17))
		_where(v, it)
		return
	v.add_child(h.lab(Essence.KINDS[it.essence].text, 17))
	var into := Refit.LIST.keys().filter(func(k: String) -> bool: return Refit.recipe(k).has(it.essence)).map(func(k: String) -> String: return Refit.LIST[k].name)
	v.add_child(h.section("It goes into"))
	v.add_child(h.lab(", ".join(into) + ".", 16, Look.MUTED))
	v.add_child(h.btn("See the plans", show, true))
	v.add_child(h.btn("Set it down in a room as it is", func() -> void: _loose(it)))
	_act(v, "Join three into one, %d%% (%d spirit stones)" % [Essence.fuse_odds(g, it), Essence.FUSE[it.tier]], Essence.fuse_problem(g, it), func() -> void:
		h.main.sfx.play("rise" if Essence.fuse(g, it.id) == 1 else "bad")
		_done())
	_act(v, "Turn it into %s (%d spirit stones)" % [Data.EL_NAME[Data.GENERATES[it.el]].to_lower(), Essence.TURN[it.tier]], Essence.turn_problem(g, it), func() -> void:
		if Essence.turn(g, it.id): h.main.sfx.play("good")
		_done())

func _loose(it: Dictionary) -> void:
	var v := h._modal(it.name, "The room takes its element, and gains half of what a specialty room would. It can be taken out again.", true)
	v.add_child(h.lab(Essence.aura_text(it.el, (it.tier + 1) * 0.5) + ".", 16))
	_where(v, it)
	v.add_child(h.btn("Close", h.close_modal))

func _act(v: VBoxContainer, text: String, no: String, act: Callable) -> void:
	var b := h.btn(text, act)
	b.disabled = no != ""
	v.add_child(b)
	if no: v.add_child(h.lab(no + ".", 16, Look.MUTED))

func _done() -> void:
	h.main.save()
	h.close_modal()

func _lay(r: Dictionary, it: Dictionary, el := "") -> void:
	if Essence.place(g, r, it.id, el): h.main.sfx.play("rise")
	_done()

static func _turns(r: Dictionary, el: String) -> String:
	var was := Essence.element(r)
	var s := "Stays a room of %s" % Data.EL_NAME[was].to_lower() if was == el else "%s becomes %s" % [Data.EL_NAME[was], Data.EL_NAME[el].to_lower()]
	return s + (", and gives back the one it holds" if r.has("anchor") else "")

## The rooms it can be set in, those that gain most first.
func _where(v: VBoxContainer, it: Dictionary) -> void:
	v.add_child(h.section("Set it in a room"))
	var line := []
	for r: Dictionary in g.rooms:
		if Essence.problem(g, r, it): continue
		var now: int = FengShui.score(g, r).score
		var top := {}
		for el: String in (Data.ELS if it.get("legend", "") == "stone" and not Refit.element(r) else [it.el if it.get("legend", "") != "stone" else Refit.element(r)]):
			var n := Essence.would(g, r, it, el)
			if top.is_empty() or n > top.n: top = {"r": r, "el": el, "n": n, "now": now}
		line.append(top)
	line.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.n - a.now > b.n - b.now)
	if line.is_empty(): v.add_child(h.lab("Not now.", 16, Look.MUTED))
	if it.get("legend", "") == "stone" and line: v.add_child(h.lab("Shown with the element that suits each room best. On the page of a room you can ask for another.", 16, Look.MUTED))
	for x: Dictionary in line.slice(0, 8): v.add_child(_spot(x.r, it, x.el, x.now, x.n))

func _spot(r: Dictionary, it: Dictionary, el: String, now: int, n: int, named := true) -> Control:
	if not named: return h._card(h.row([h.lab(_turns(r, el), 17), h.lab("%+d to %+d" % [now, n], 17, Look.signed_color(n - now), true, false)]), func() -> void: _lay(r, it, el))
	return h._card(h.col([h.row([h.lab(Refit.name_of(r), 17, Look.TEXT, true), h.lab("%+d to %+d" % [now, n], 17, Look.signed_color(n - now), true, false)]), h.lab(_turns(r, el), 16, Look.MUTED)], 2), func() -> void: _lay(r, it, el))

# --- on a room's own page ---

func part(r: Dictionary) -> void:
	if not r.done: return
	var plans: Array = Refit.LIST.keys().filter(func(k: String) -> bool: return Refit.LIST[k].type == r.type)
	if r.has("spec"):
		var x: Dictionary = Refit.LIST[r.spec.key]
		h.body.add_child(h.section("%s, %s" % [x.name, Essence.TIERS[r.spec.tier][0]]))
		h.body.add_child(h.lab(x.text, 16, Look.MUTED))
		for s: String in Refit.gives(r.spec.key, r.spec): h.body.add_child(h.lab(s + ".", 16))
		if r.spec.fine: h.body.add_child(h.lab("It came out better than it was drawn 天成.", 16, Look.GOLD))
	if r.has("remake"):
		h.body.add_child(h.lab("Being rebuilt as the %s. It stays in use meanwhile." % Refit.LIST[r.remake.key].name.to_lower(), 17))
		h.body.add_child(h.bar(func() -> float: return r.get("remake", {}).get("p", 1.0), Look.tone("good"), 12))
		h.body.add_child(h.btn("Stop, and everything comes back", func() -> void:
			Refit.stop(g, r)
			h.main.save()))
	elif plans and Refit.open(g):
		plans = plans.filter(func(k: String) -> bool: return not r.has("spec") or r.spec.key != k or r.spec.tier < Refit.reach(g, k))
		if plans: h.body.add_child(h.section("Rebuild it as"))
		for k: String in plans: h.body.add_child(plan(k, r))
	_anchor_part(r)

func _anchor_part(r: Dictionary) -> void:
	var line := _kinds(r)
	if not r.has("anchor") and line.is_empty(): return
	h.body.add_child(h.section("Set in this room 镇物"))
	if r.has("anchor") and not Essence.great(r):
		h.body.add_child(h.row([picture(r.anchor, 48), h.col([h.lab(r.anchor.name, 18, Look.TIER[r.anchor.tier], true), h.lab(Essence.aura_text(r.anchor.el, Essence.strength(r)) + ".", 16, Look.MUTED)], 2)], 10))
		h.body.add_child(h.btn("Take it out", func() -> void:
			Essence.take_out(g, r)
			h.main.save()))
	elif r.has("anchor"):
		var x: Dictionary = Essence.LEGENDS[r.anchor.legend]
		h.body.add_child(h.row([picture(r.anchor, 56), h.col([h.lab(x.name, 18, Look.LEGEND, true), h.lab(x.more + ".", 16, Look.MUTED), h.lab(Essence.aura_text(r.anchor.el, 5) + ".", 16, Look.MUTED)], 2)], 10))
		if not Essence.awake(g, r): h.body.add_child(h.lab("It sleeps: the feng shui here is bad.", 16, Look.tone("bad")))
		h.body.add_child(h.btn("Take it out", func() -> void:
			Essence.take_out(g, r)
			h.main.save()))
	if line: h.body.add_child(h.btn("Set something here", func() -> void: _pick(r)))

## What could be set in this room: every anchor, and the best of each material.
func _kinds(r: Dictionary) -> Array:
	var out: Array = g.vault.filter(func(it: Dictionary) -> bool: return it.has("legend"))
	if r.has("spec"): return out
	for el: String in Data.ELS:
		var line := Essence.goods(g, el)
		if line: out.append(line.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return b if b.tier > a.tier else a))
	return out

func _pick(r: Dictionary) -> void:
	var now: int = FengShui.score(g, r).score
	var v := h._modal("Something for the %s" % Refit.name_of(r).to_lower(), "Now %+d, a room of %s." % [now, Data.EL_NAME[Essence.element(r)].to_lower()], true)
	for it: Dictionary in _kinds(r):
		v.add_child(h.row([picture(it, 48), h.col([h.lab(it.name, 18, Look.item(it), true), h.lab((Essence.LEGENDS[it.legend].more if it.has("legend") else Essence.aura_text(it.el, (it.tier + 1) * 0.5)) + ".", 16, Look.MUTED)], 2)], 10))
		var no := Essence.problem(g, r, it)
		if no:
			v.add_child(h.lab(no + ".", 16, Look.tone("bad")))
			continue
		var free: bool = it.get("legend", "") == "stone" and Refit.element(r) == ""
		for el: String in (Data.ELS if free else [it.el if it.get("legend", "") != "stone" else Refit.element(r)]): v.add_child(_spot(r, it, el, now, Essence.would(g, r, it, el), false))
	v.add_child(h.btn("Close", h.close_modal))
