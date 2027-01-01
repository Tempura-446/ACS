class_name SeekPage
extends RefCounted
## A weapon with a name that somebody has heard of: what it is, where, and whom it would go with (sim/hunt.gd).

var h: Hud
var g: Dictionary:
	get: return h.g

static func pic(k: String, px := 64.0) -> Control:
	var f: Array = Arms.FAMED[k]
	return ArmsPage.shape(f[3], px, f[4], Look.TIER[f[5]])

## Where it is talked about: the treasure page, the book of arms, the place on the map.
func card(into: Control) -> void:
	var n := Hunt.now(g)
	if n.is_empty(): return
	var f: Array = Arms.FAMED[n.k]
	into.add_child(h._card(h.row([pic(n.k), h.col([h.lab(f[0] if Zh.on else "%s %s" % [f[0], f[1]], 18, Look.TIER[f[5]], true), h.lab(_where(), 16, Look.MUTED)], 0)], 10), open))

func _where() -> String:
	var n := Hunt.now(g)
	return "Carried by a champion of the %s" % Sects.ALL[n.sect].name if n.from == "rival" else "Waiting at %s" % Region.site(g, n.site).name

func open() -> void:
	var n := Hunt.now(g)
	if n.is_empty(): return
	var f: Array = Arms.FAMED[n.k]
	var v := h._modal(f[0] if Zh.on else "%s %s" % [f[0], f[1]], f[7], true)
	var art := CastPage._middle(pic(n.k, 140))
	v.add_child(art)
	v.move_child(art, 1)
	v.add_child(h.lab(Hunt.clue(g), 17))
	v.add_child(h.lab("The trail is warm for %d days" % maxi(1, ceili((n.until - g.time) / float(Data.DAY))), 16, Look.MUTED))
	if n.from == "rival":
		v.add_child(h.lab("It is ours if their champion falls when they come to us.", 16, Look.MUTED))
		var no := Hunt.buy_problem(g)
		var b := h.btn(no if no else "Buy it for %d spirit stones" % Hunt.price(g), func() -> void:
			if Hunt.buy(g):
				h.main.sfx.play("rise")
				h.close_modal()
				h.main.save(), true)
		b.disabled = no != ""
		v.add_child(b)
		return
	v.add_child(h.section("Whom it would go with"))
	v.add_child(h.grid(Hunt.best(g, 4).map(func(d: Dictionary) -> Control:
		var under := h.lab("%d%%" % Hunt.likes(g, d), 17, Look.GOLD, true, false)
		under.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		return h.tile(Portrait.make(d, 54), Lives.short(d), func() -> void: _go(d), {"under": under})), 4))
	v.add_child(h.lab("Touch somebody to send them. It can refuse three times.", 16, Look.MUTED))
	v.add_child(h.btn("Show it on the map", func() -> void:
		h.close_modal()
		h._site = n.site
		h.show_world()))

func _go(d: Dictionary) -> void:
	var n := Hunt.now(g)
	var no := Region.problem(g, [d.id], Region.site(g, n.site), "journey")
	if no:
		h.main.sfx.play("bad")
		h.toast(no)
		return
	if Region.send(g, [d.id], n.site):
		h.main.sfx.play("good")
		h.close_modal()
		h.main.save()
