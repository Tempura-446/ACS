class_name AnvilPage
extends RefCounted
## Forging a weapon with one's own hands 亲手铸兵: for whom, what, of which stuff. Then the bellows, the hammer, the water, and
## for a great one the three bolts (ui/hands_play.gd does the moments, sim/smithy.gd knows what they come to).

var h: Hud
var g: Dictionary:
	get: return h.g
var p := {"who": -1, "kind": "sword", "stuff": ""}

func show(who := -1) -> void:
	h.close_modal()
	if who >= 0 or Person.find(g, p.who).is_empty(): _for(who if who >= 0 else _first())
	h._tall = true
	h._open_sheet("anvil", "At the anvil", func() -> String: return str([p, g.smithy, g.arms.stuff, Smithy.problem(g, p), Smithy.bare(g).size()]), _body)

func _first() -> int:
	var all := _them()
	return all[0].id if all else -1

func _for(id: int) -> void:
	p.who = id
	var d := Person.find(g, id)
	if d: p.kind = Smithy.suits(g, d)

## Whoever has nothing in their hands, whoever is near the master, and then the best fighters.
func _them() -> Array:
	var all: Array = g.disciples.duplicate()
	var v := {}
	for d: Dictionary in all: v[d.id] = (40 if Cast.close(g, d) else 0) + (25 if not d.gear.has("weapon") else 0) + d.rank * 10 + d.stage * 4 - (200 if Pact.of(d) else 0)
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return v[a.id] > v[b.id] if v[a.id] != v[b.id] else a.id < b.id)
	return all

func _body() -> void:
	h.hint("anvil", "The smiths arm everybody with simple weapons by themselves. What you forge yourself is for one person, once a day, and how well you do it decides what it becomes.")
	h.body.add_child(h.section("For whom"))
	h.body.add_child(h.grid(h.few("anvil", _them(), func(d: Dictionary) -> Control: return _person(d), 8), 4))
	var d := Person.find(g, p.who)
	h.body.add_child(h.section("Which weapon"))
	h.body.add_child(h.grid(Data.GEAR.weapon.keys().map(func(k: String) -> Control: return _kind(d, k)), 4))
	h.body.add_child(h.lab(Arms.MANNER[p.kind].text + ".", 17, Look.GOLD))
	var have: Array = Arms.STUFF.keys().filter(func(k: String) -> bool: return g.arms.stuff.get(k, 0) > 0 and "weapon" in Arms.STUFF[k].for)
	if p.stuff not in have: p.stuff = ""
	if have:
		h.body.add_child(h.section("Of what"))
		h.body.add_child(h.grid(have.map(func(k: String) -> Control: return _stuff(k)), 4))
	h.body.add_child(h.cost_row(Smithy.COST))
	var no := Smithy.problem(g, p)
	var b := h.btn(no if no else "Light the forge", begin, true)
	b.disabled = no != ""
	h.body.add_child(b)
	h.body.add_child(h.btn("Armour, beast cores and old iron", func() -> void: h.furnace.show(true)))

func _person(d: Dictionary) -> Control:
	var w: Dictionary = d.gear.get("weapon", {})
	var under := h.lab("Unarmed" if w.is_empty() else ("Bound to theirs" if Pact.of(d) else ArmsPage.title(Data.GEAR.weapon[w.kind].name) if Data.GEAR.weapon.has(w.kind) else w.name), 14, Look.GOLD if w.is_empty() else Look.MUTED)
	under.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return h.tile(Portrait.make(d, 56), Lives.short(d), func() -> void: _for(d.id), {"under": under, "call": p.who == d.id})

func _kind(d: Dictionary, k: String) -> Control:
	var how := {"call": p.kind == k}
	if d and Arms.knack(d) == k: how.under = _small("Born for it")
	elif d and Arms.skill(d, k) >= 20: how.under = _small(Arms.hand_text(d, k)[1])
	return h.tile(ArmsPage.shape(k, 52, "metal"), ArmsPage.title(Data.GEAR.weapon[k].name), func() -> void: p.kind = k, how)

func _stuff(k: String) -> Control:
	var s: Dictionary = Arms.STUFF[k]
	return h.tile(h.arms.stuff(k), Items.cap(s.name), func() -> void: p.stuff = "" if p.stuff == k else k, {"under": _small(Arms.line_of({"tier": 1}, s.plus)), "call": p.stuff == k})

func _small(s: String) -> Label:
	var l := h.lab(s, 14, Look.GOLD)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

# --- the work ---

func begin() -> void:
	if Smithy.problem(g, p): return
	var plan := p.duplicate()
	var pic := ItemArt.picture("%s-metal" % plan.kind)
	h.close_sheet()
	h.main.hands.bellows(pic, func(fire: float) -> void:
		h.main.hands.iron(pic, func(blows: float) -> void:
			h.main.hands.water(pic, func(pulled: float) -> void:
				var it := Smithy.forge(g, plan, fire, blows, pulled)
				if it.is_empty(): return
				if it.tier < Smithy.STORM: return shown(it, plan.who, -1)
				_bolts(it, plan.who, []))))

func _bolts(it: Dictionary, who: int, caught: Array) -> void:
	if caught.size() == 3: return shown(it, who, Smithy.storm(g, it, caught))
	var at := Vector2(World.center(g))
	for r: Dictionary in g.rooms: if r.type == "forge" and r.done: at = Vector2(r.x + 1.5, r.y + 1.5)
	if caught.is_empty(): h.main.focus_on(at, true)
	h.main.hands.bolt(caught.size(), func() -> Vector2: return h.main.get_viewport().get_canvas_transform() * (Art.iso(at) - Vector2(0, 40)), func(s: float) -> void: _bolts(it, who, caught + [s]))

## It lies on the table, and everybody looks at it.
func shown(it: Dictionary, who: int, bolts: int) -> void:
	Smithy.hand_over(g, it, who)
	var d := Person.find(g, who)
	h.main.sfx.play("gong" if it.tier >= 3 else "good")
	var v := h._modal(it.name, Items.cap(Items.tier_text(it)), true)
	v.add_child(CastPage._middle(ItemArt.of(g, it, 150)))
	var w: Array = Smithy.WATER[it.water]
	v.add_child(h.lab("%s. %s." % [w[1], w[3]], 17, Look.GOLD))
	if bolts >= 0: v.add_child(h.lab(["Heaven had its way with it. It is less than it was.", "It came through by a hair.", "Two bolts went into it, and stayed.", "Three bolts went into it. Heaven has nothing more to say."][bolts], 17, Look.tone("good" if bolts >= 2 else ("bad" if bolts == 0 else "info"))))
	v.add_child(h.lab(Items.stat_text(Items.stats(it, d)) + ".", 16, Look.TEXT))
	if d: v.add_child(h.row([Portrait.make(d, 48), h.lab("%s takes it in both hands." % Lives.short(d), 17)], 10))
	v.add_child(h.btn("Good", h.close_modal, true))
	h.main.save()
