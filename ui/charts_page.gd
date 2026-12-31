class_name ChartsPage
extends RefCounted
## Formation charts 阵图: what has been found, what can be laid and what it takes, and where to look for more.

var h: Hud
var g: Dictionary:
	get: return h.g

const TINT := [Color("b9b2a4"), Color("e6c15a"), Color("b48be0"), Color("5fb0e0"), Color("ff8a5c")]
const HARD := ["", "Easy", "Fair", "Hard", "Very hard", "Deadly"]

func show() -> void:
	h.close_modal()
	h._tall = true
	h._open_sheet("charts", "Formation charts 阵图", func() -> String:
		var c: Dictionary = g.charts
		return str([c.known.map(func(x: Dictionary) -> Array: return [x.kind, x.drawn, x.fine, Charts.lay_problem(g, x), Charts.wants(g, x), Charts.odds(g, x)]), c.now, c.offers.map(func(o: Dictionary) -> int: return o.id), c.scraps, c.jade, c.sand, c.ware, int(c.study), g.stock.spirit >= c.ware.get("price", 0), g.sects.keys().map(func(s: String) -> String: return Charts.ask_problem(g, s))]), _body)

static func full(c: Dictionary) -> String: return "%s %s" % [Charts.KINDS[c.kind].name, Charts.KINDS[c.kind].han]

func _head(c: Dictionary) -> Array:
	var k: Dictionary = Charts.KINDS[c.kind]
	var out := [h.lab(full(c), 18, TINT[k.tier], true)]
	var rank := "%s tier, %s" % [Data.ART_TIERS[k.tier][0], Data.EL_NAME[k.el].to_lower()]
	out.append(h.row([h.lab(rank, 16, Look.MUTED), h.lab(Charts.WHOLE[c.whole][0] if k.tier else "", 16, Look.tone(["bad", "info", "good"][c.whole]) if c.whole != 1 else Look.MUTED, false, false)]))
	out.append(h.lab(k.text, 16))
	if c.quirk: out.append(h.lab("%s: %s." % [Charts.QUIRKS[c.quirk].name, Charts.QUIRKS[c.quirk].text.to_lower()], 16, Look.tone("good")))
	if k.tier: out.append(h.lab("Bears %d%% of what the plain one does%s." % [roundi(Charts.strength(c) * 100), ", and was laid as if in one breath" if c.fine else ""], 16, Look.MUTED))
	return out

func _wants(c: Dictionary) -> Control:
	return h.flow(Charts.wants(g, c).map(func(x: Array) -> Label:
		var l := h.lab("%s %d/%d" % [x[0], mini(x[2], x[1]), x[1]], 16, Look.tone("good") if x[2] >= x[1] else Look.tone("bad"), false, false)
		return l))

func _body() -> void:
	var c: Dictionary = g.charts
	h.hint("charts", "Every formation has a tier. The high ones are found where few come back from, and want rarer things to lay. No two worlds hold the same charts, and no two copies are alike.")
	for o: Dictionary in c.offers: _offer(o)
	if c.ware: _ware()
	h.body.add_child(h.section("In the drawer"))
	h.body.add_child(h.flow([h.lab("Scraps %d/%d" % [c.scraps, Charts.SCRAPS], 16, Look.TEXT, false, false)] + Charts.RARE.keys().map(func(k: String) -> Label: return h.lab("%s %s %d" % [Charts.RARE[k].name, Charts.RARE[k].han, c[k]], 16, Look.TEXT, false, false))))
	if c.scraps >= Charts.SCRAPS:
		var b := h.btn("Put the scraps together", func() -> void: if Charts.piece(g): h.main.sfx.play("good"), true)
		b.disabled = c.offers.size() >= 3 or not Charts._left(g, "scraps")
		h.body.add_child(b)
	h.body.add_child(h.section("Charts we hold"))
	for one: Control in h.few("charts", c.known, _known, 4, Callable(), "%d more in the drawer"): h.body.add_child(one)
	h.body.add_child(h.section("Where more are found"))
	var left: Array = c.pool.filter(func(k: String) -> bool: return Charts.of(g, k).is_empty())
	var by := []
	for t in range(1, 5):
		var n: int = left.filter(func(k: String) -> bool: return Charts.KINDS[k].tier == t).size()
		if n: by.append("%s tier ×%d" % [Data.ART_TIERS[t][0], n])
	h.body.add_child(h.lab("This world still hides: %s." % ", ".join(by) if by else "We hold every chart this world has.", 17, Look.GOLD))
	for k: String in Charts.WAYS:
		var w: Dictionary = Charts.WAYS[k]
		var tiers := []
		for t in 5: if w.odds[t]: tiers.append("%s tier %d%%" % [Data.ART_TIERS[t][0], w.odds[t]])
		var lines := [h.row([h.lab(w.name, 17, Look.TEXT, true), h.lab(HARD[w.hard], 16, TINT[w.hard - 1], true, false)]), h.lab(w.text + ".", 16, Look.MUTED), h.lab(", ".join(tiers), 16, Look.MUTED)]
		if k == "study" and Halls.holders(g, "arraymaster"): lines.append(h.lab("Worked out so far: %d%%" % int(c.study / Charts.study_goal(g) * 100), 16, Look.tone("good")))
		if k == "friend":
			for s: String in g.sects:
				var no := Charts.ask_problem(g, s)
				if g.sects[s].rel < Charts.ASK and not g.sects[s].ally: continue
				var b := h.btn("Ask the %s, %d spirit: %d%%" % [Sects.ALL[s].name, Charts.GIFT, Charts.ask_odds(g, s)] if not no else "%s: %s" % [Sects.ALL[s].name, no.to_lower()], func() -> void: if Charts.ask(g, s): h.main.sfx.play("tap"))
				b.disabled = no != ""
				lines.append(b)
		h.body.add_child(h.col(lines, 1))

func _offer(o: Dictionary) -> void:
	h.body.add_child(h.section("Keep one of these"))
	h.body.add_child(h.lab("%s. Whatever we leave behind is gone, though another copy may turn up some day." % Charts.WAYS[o.way].name, 16, Look.MUTED))
	for i: int in o.picks.size():
		var x: Dictionary = o.picks[i]
		h.body.add_child(h._card(h.col(_head(x) + [_wants(x)], 2), func() -> void:
			if Charts.take(g, o.id, i): h.main.sfx.play("good")
			h.main.save()))
	h.body.add_child(h.btn("None of them. Cut them up for 2 scraps", func() -> void: Charts.take(g, o.id, -1)))

func _ware() -> void:
	var w: Dictionary = g.charts.ware
	h.body.add_child(h.section("The chart seller at the gate"))
	if w.what == "chart": h.body.add_child(h.col(_head(w.chart) + [_wants(w.chart)], 2))
	else:
		var it := Charts.ware_name(w)
		h.body.add_child(h.col([h.lab(("%s %s" % [it[0], it[1]]).strip_edges(), 18, Look.GOLD, true), h.lab(it[2], 16)], 0))
	var b := h.btn("Buy for %d spirit" % w.price, func() -> void: if Charts.buy(g): h.main.sfx.play("coin"), true)
	b.disabled = g.stock.spirit < w.price
	h.body.add_child(b)
	h.body.add_child(h.lab("They move on in %d days." % maxi(1, ceili((w.until - g.time) / float(Data.DAY))), 16, Look.MUTED))

func _known(c: Dictionary) -> Control:
	var lines := _head(c)
	var no := Charts.lay_problem(g, c)
	if g.charts.now == c.kind and g.aegis.laid: lines.append(h.lab("It lies under our great hall.", 17, Look.GOLD, true))
	else:
		lines.append(_wants(c))
		var n := Charts.gaps(g, c)
		if n and g.charts.jade >= c.bill.jade + n: lines.append(h.lab("%d pieces of mountain-root jade will stand in for what is missing." % n if n > 1 else "A piece of mountain-root jade will stand in for what is missing.", 16, Look.tone("good")))
		var b := h.btn("Lay it" if Charts.odds(g, c) >= 100 else "Lay it: %d%%" % Charts.odds(g, c), func() -> void: _lay(c), not no)
		b.disabled = no != ""
		lines.append(b)
		if no: lines.append(h.lab(no + ".", 16, Look.MUTED))
	return h.col(lines, 2)

func _lay(c: Dictionary) -> void:
	var go := func() -> void:
		var how := Charts.lay(g, c.kind)
		if how: h.main.sfx.play("gong" if how != "failed" else "bad", 1.0, -6)
		h.main.save()
	var who: Dictionary = Charts.hand(g)[0]
	if Charts.odds(g, c) >= 100 or who.is_empty(): go.call()
	else: h._confirm("Lay the %s?" % Charts.KINDS[c.kind].name, "%s draws it, and succeeds in %d of 100 tries. If it fails, half of the materials burn, %s is hurt, and the next try is surer. Jade and star sand are not lost." % [who.name, Charts.odds(g, c), Lives.short(who)], "Lay it", go)
