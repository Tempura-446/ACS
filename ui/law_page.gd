class_name LawPage
extends RefCounted
## The marks in someone's law, the laws that were lost, and the other road, through the body.

var h: Hud
var g: Dictionary:
	get: return h.g
var _on := ""
var _part := ""

## What stands on the Qi tab of a person: two doors, with what waits behind them.
func doors(d: Dictionary) -> void:
	if d.law:
		var n := Laws.points(d)
		h.body.add_child(h.btn("Marks in the law, %d free" % n if n else "Marks in the law", func() -> void: show(d), Laws.ORDER.any(func(k: String) -> bool: return Laws.may(d, k))))
	h.body.add_child(h.btn("Body: %s" % Flesh.title(d) if Flesh.ranks(d) or d.flesh.on else "Body cultivation 体修", func() -> void: body(d), Flesh.ripe(d)))

func show(d: Dictionary) -> void:
	_on = Laws.fancy(d)
	_tree(d)

func _tree(d: Dictionary) -> void:
	var v := h._modal(Data.LAWS[d.law].name, "", true)
	v.add_child(h.lab("%d marks free. Each stage gives one." % Laws.points(d), 16, Look.GOLD if Laws.points(d) else Look.MUTED))
	var t := LawTree.make(d, _on)
	t.picked.connect(func(k: String) -> void:
		h.main.sfx.play("tap")
		_on = k
		_tree(d))
	v.add_child(t)
	if _on:
		var m: Array = Laws.TREE[d.law][_on]
		v.add_child(h.col([h.lab(m[0], 19, Look.EL[Data.LAWS[d.law].el], true), h.lab(Laws.text(m[1]) + ".", 17)], 0))
		var no := Laws.problem(d, _on)
		if d.tree.has(_on): v.add_child(h.lab("Set", 16, Look.tone("good"), true))
		else:
			var b := h.btn(no if no else ("Set this mark" if Laws.COST[_on] == 1 else "Set it for %d marks" % Laws.COST[_on]), func() -> void:
				if not Laws.set_mark(g, d, _on): return
				h.main.sfx.play("good")
				h.main.save()
				var next := Laws.fancy(d)
				if next: _on = next
				_tree(d), true)
			b.disabled = no != ""
			v.add_child(b)
	else: v.add_child(h.lab("Touch a mark to read it. Left: for fighting. Right: for the quiet life.", 16, Look.MUTED))
	v.add_child(h.btn("Close", h.close_modal))

## Lost laws, at the foot of the list of those one can choose.
func lost(into: Control) -> void:
	var all := Laws.lost(g)
	if all.is_empty(): return
	into.add_child(h.section("Lost laws, %d of %d torn pages" % [mini(g.pages, Laws.PAGES), Laws.PAGES]))
	into.add_child(h.lab("Ruins, shrines and secret realms still hold torn pages. Three of them make one law whole, in the hands of someone with 40 insight.", 16, Look.MUTED))
	if g.pages < Laws.PAGES: return
	for l: String in all:
		var no := Laws.restore_problem(g, l)
		into.add_child(h._card(h.col([h.row([h.lab(Data.LAWS[l].name, 18, Look.EL[Data.LAWS[l].el], true), h.lab(no if no else "Restore it", 16, Look.MUTED if no else Look.GOLD, true, false)]), h.lab(Data.LAWS[l].desc, 16, Look.MUTED)], 0), func() -> void:
			if not Laws.restore(g, l): return
			h.main.sfx.play("good")
			h.main.save()
			h.close_modal()))

# --- the body ---

func body(d: Dictionary) -> void:
	var v := h._modal(Flesh.title(d), "", true)
	var on: bool = d.flesh.on
	v.add_child(h.lab("Training, sparring and blows taken temper the body. It asks nothing of one's roots. While it is on, Qi gathers 30% slower.", 16, Look.MUTED))
	if Flesh.suits(d): v.add_child(h.lab("This road suits %s." % Lives.short(d), 16, Look.GOLD, true))
	v.add_child(h.chip("They walk this road" if on else "Set them on this road", on, func() -> void:
		Flesh.turn(d, not on)
		body(d)))
	var b := BodyView.make(d, _part)
	b.picked.connect(func(p: String) -> void:
		h.main.sfx.play("tap")
		_part = p
		body(d))
	v.add_child(b)
	var at := Flesh.place(d)
	if at + 1 < Flesh.REALMS.size():
		var next: Array = Flesh.REALMS[at + 1]
		v.add_child(h.lab("%s at %d ranks, now %d: %s." % [next[1], next[0], Flesh.ranks(d), Laws.text(next[2])], 16, Look.MUTED))
	if on:
		if Flesh.ripe(d): v.add_child(h.lab("The body is ready. Choose a part for the bath.", 17, Look.GOLD, true))
		elif Flesh.ranks(d) < 30: v.add_child(h.row([h.lab("Tempered", 16, Look.MUTED, false, false), h.bar(func() -> float: return d.flesh.xp / Flesh.need(d), Look.GOLD, 12)]))
	if _part:
		var def: Array = Flesh.PARTS[_part]
		var n: int = d.flesh.ranks[_part]
		v.add_child(h.col([h.lab("%s, rank %d of %d" % [def[0], n, Flesh.TOP], 19, Look.EL.get(def[1], Look.GOLD), true), h.lab("Each rank: %s." % Laws.text(def[2]), 16)], 0))
		if on and n < Flesh.TOP:
			var need := h.cost_row(Flesh.cost(d, _part))
			var el := Flesh.core_for(g, d, _part)
			if el: need.add_child(h.lab("and a %s" % Furnace.core_name(el).to_lower() if def[1] else "and any beast core", 16, Look.TEXT if g.cores.get(el, 0) else Look.tone("bad"), false, false))
			v.add_child(need)
			var no := Flesh.problem(g, d, _part)
			var go := h.btn(no if no else "Prepare the bath", func() -> void:
				if not Flesh.temper(g, d, _part): return
				h.main.sfx.play("bubble")
				h.main.save()
				body(d), true)
			go.disabled = no != ""
			v.add_child(go)
			if no == "": v.add_child(h.lab("It costs them 40% of their health for a while.", 16, Look.MUTED))
	else: v.add_child(h.lab("Touch a part to see what it gives.", 16, Look.MUTED))
	v.add_child(h.btn("Close", h.close_modal))
