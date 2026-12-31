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

const WAY := {"pedlar": "items/satchel", "study": "things/inkstone", "friend": "items/fan-plain", "trip": "items/compass", "captain": "banners/sword", "scraps": "items/page", "realm": "items/lantern", "war": "banners/field", "thunder": "items/pill-thunder"}

func _lies(c: Dictionary) -> bool: return g.charts.now == c.kind and g.aegis.laid

## A chart as a picture: its drawing, its name, and one light for everything it wants.
func _tile(c: Dictionary, cb: Callable, call := false) -> Control:
	var k: Dictionary = Charts.KINDS[c.kind]
	var under: Control
	if _lies(c):
		under = h.lab("In place", 15, Look.GOLD, true, false)
		(under as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	else:
		var wants := Charts.wants(g, c)
		under = h.row(wants.map(func(x: Array) -> ColorRect:
			var dot := ColorRect.new()
			dot.color = Look.tone("good") if x[2] >= x[1] else Look.tone("bad")
			dot.custom_minimum_size = Vector2(9, 6)
			dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			return dot), 3)
		(under as BoxContainer).alignment = BoxContainer.ALIGNMENT_CENTER
	return h.tile(ChartSeal.make(c, TINT[k.tier]), k.name if not Zh.on else k.han, cb, {"rim": TINT[k.tier], "under": under, "call": call, "soft": Charts.lay_problem(g, c) != "" and not _lies(c) and not call})

## Everything about one chart, with its drawing large above it.
func _open(c: Dictionary, last: Array) -> void:
	h.main.sfx.play("tap")
	var k: Dictionary = Charts.KINDS[c.kind]
	var v := h._scene(full(c), "")
	h.modal.set_meta("closable", true)
	h._stand(ChartSeal.make(c, TINT[k.tier], Vector2(170, 170)))
	var rank := "%s tier, %s" % [Data.ART_TIERS[k.tier][0], Data.EL_NAME[k.el].to_lower()]
	v.add_child(h.row([h.lab(rank, 16, TINT[k.tier]), h.lab(Charts.WHOLE[c.whole][0] if k.tier else "", 16, Look.tone(["bad", "info", "good"][c.whole]) if c.whole != 1 else Look.MUTED, false, false)]))
	v.add_child(h.lab(k.text, 17))
	if c.quirk: v.add_child(h.lab("%s: %s." % [Charts.QUIRKS[c.quirk].name, Charts.QUIRKS[c.quirk].text.to_lower()], 16, Look.tone("good")))
	if k.tier: v.add_child(h.lab("Bears %d%% of what the plain one does%s." % [roundi(Charts.strength(c) * 100), ", and was laid as if in one breath" if c.fine else ""], 16, Look.MUTED))
	if not _lies(c): v.add_child(h.flow(Charts.wants(g, c).map(func(x: Array) -> Label: return h.lab("%s %d/%d" % [x[0], mini(x[2], x[1]), x[1]], 16, Look.tone("good") if x[2] >= x[1] else Look.tone("bad"), false, false))))
	for x: Control in last: v.add_child(x)
	v.add_child(h.btn("Back", h.close_modal))

func _body() -> void:
	var c: Dictionary = g.charts
	h.hint("charts", "Every formation has a tier. The high ones are found where few come back from, and want rarer things to lay. No two worlds hold the same charts, and no two copies are alike.")
	for o: Dictionary in c.offers: _offer(o)
	if c.ware: _ware()
	h.body.add_child(h.section("Charts we hold"))
	h.body.add_child(h.grid(c.known.map(func(x: Dictionary) -> Control: return _tile(x, _known.bind(x), x.kind != "plain" and not _lies(x) and Charts.lay_problem(g, x) == "")), 3))
	h.body.add_child(h.section("In the drawer"))
	var drawer := [h.tile(Tile.pic(func() -> Texture2D: return Tile.picture("items/page"), Vector2(60, 44)), "Scraps %d/%d" % [c.scraps, Charts.SCRAPS], func() -> void: h.toast(Charts.WAYS.scraps.text + "."), {"soft": true})]
	for k: String in Charts.RARE: drawer.append(h.tile(Tile.pic(func() -> Texture2D: return Tile.picture({"jade": "stuff/icesilk", "sand": "stuff/meteor"}[k]), Vector2(60, 44)), Charts.RARE[k].name if not Zh.on else Charts.RARE[k].han, func() -> void: h.toast(Charts.RARE[k].text), {"count": c[k], "soft": c[k] == 0}))
	h.body.add_child(h.grid(drawer, 3))
	if c.scraps >= Charts.SCRAPS:
		var b := h.btn("Put the scraps together", func() -> void: if Charts.piece(g): h.main.sfx.play("good"), true)
		b.disabled = c.offers.size() >= 3 or not Charts._left(g, "scraps")
		h.body.add_child(b)
	h.body.add_child(h.section("Where more are found"))
	var left: Array = c.pool.filter(func(k: String) -> bool: return Charts.of(g, k).is_empty())
	var by := []
	for t in range(1, 5):
		var n: int = left.filter(func(k: String) -> bool: return Charts.KINDS[k].tier == t).size()
		if n: by.append("%s tier ×%d" % [Data.ART_TIERS[t][0], n])
	h.body.add_child(h.lab("This world still hides: %s." % ", ".join(by) if by else "We hold every chart this world has.", 16, Look.GOLD))
	h.body.add_child(h.grid(Charts.WAYS.keys().map(func(k: String) -> Control:
		var w: Dictionary = Charts.WAYS[k]
		var hard := h.lab(HARD[w.hard], 15, TINT[w.hard - 1], true, false)
		hard.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		return h.tile(Tile.pic(func() -> Texture2D: return Tile.picture(WAY[k]), Vector2(70, 54)), w.name, _way.bind(k), {"under": hard})), 3))

## One place where charts are found, and what can be done about it from here.
func _way(k: String) -> void:
	h.main.sfx.play("tap")
	var w: Dictionary = Charts.WAYS[k]
	var v := h._scene(w.name, w.text + ".")
	h.modal.set_meta("closable", true)
	h._stand(Tile.pic(func() -> Texture2D: return Tile.picture(WAY[k]), Vector2(150, 130)))
	for t in 5: if w.odds[t]: v.add_child(h.row([h.lab("%s tier %d%%" % [Data.ART_TIERS[t][0], w.odds[t]], 16, TINT[t], true), h.bar(func() -> float: return w.odds[t] / 100.0, TINT[t], 8)], 10))
	if k == "study" and Halls.holders(g, "arraymaster"): v.add_child(h.lab("Worked out so far: %d%%" % int(g.charts.study / Charts.study_goal(g) * 100), 16, Look.tone("good")))
	if k == "friend":
		for s: String in g.sects:
			var no := Charts.ask_problem(g, s)
			if g.sects[s].rel < Charts.ASK and not g.sects[s].ally: continue
			var b := h.btn("Ask the %s, %d spirit: %d%%" % [Sects.ALL[s].name, Charts.GIFT, Charts.ask_odds(g, s)] if not no else "%s: %s" % [Sects.ALL[s].name, no.to_lower()], func() -> void:
				h.close_modal()
				if Charts.ask(g, s): h.main.sfx.play("tap"))
			b.disabled = no != ""
			v.add_child(b)
	v.add_child(h.btn("Back", h.close_modal))

func _offer(o: Dictionary) -> void:
	h.body.add_child(h.section("Keep one of these"))
	h.body.add_child(h.lab("%s. Whatever we leave behind is gone, though another copy may turn up some day." % Charts.WAYS[o.way].name, 16, Look.MUTED))
	var all := []
	for i: int in o.picks.size():
		var x: Dictionary = o.picks[i]
		all.append(_tile(x, func() -> void: _open(x, [h.btn("Keep this one", func() -> void:
			h.close_modal()
			if Charts.take(g, o.id, i): h.main.sfx.play("good")
			h.main.save(), true)]), true))
	h.body.add_child(h.grid(all, 3))
	h.body.add_child(h.btn("None of them. Cut them up for 2 scraps", func() -> void: Charts.take(g, o.id, -1)))

func _ware() -> void:
	var w: Dictionary = g.charts.ware
	h.body.add_child(h.section("The chart seller at the gate"))
	var b := h.btn("Buy for %d spirit" % w.price, func() -> void: if Charts.buy(g): h.main.sfx.play("coin"), true)
	b.disabled = g.stock.spirit < w.price
	var days := h.lab("They move on in %d days." % maxi(1, ceili((w.until - g.time) / float(Data.DAY))), 16, Look.MUTED)
	var pic: Control
	var words: Array
	if w.what == "chart":
		pic = ChartSeal.make(w.chart, TINT[Charts.KINDS[w.chart.kind].tier])
		words = [h.lab(full(w.chart), 18, TINT[Charts.KINDS[w.chart.kind].tier], true)]
	else:
		var it := Charts.ware_name(w)
		pic = Tile.pic(func() -> Texture2D: return Tile.picture("items/satchel"), Vector2(84, 76))
		pic.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		words = [h.lab(("%s %s" % [it[0], it[1]]).strip_edges(), 18, Look.GOLD, true), h.lab(it[2], 16)]
	var line := h.row([pic, h.col(words + [days], 2)], 10)
	h.body.add_child(h._card(line, _open.bind(w.chart, [])) if w.what == "chart" else line)
	h.body.add_child(b)

func _known(c: Dictionary) -> void:
	if _lies(c):
		_open(c, [h.lab("It lies under our great hall.", 17, Look.GOLD, true)])
		return
	var last := []
	var no := Charts.lay_problem(g, c)
	var n := Charts.gaps(g, c)
	if n and g.charts.jade >= c.bill.jade + n: last.append(h.lab("%d pieces of mountain-root jade will stand in for what is missing." % n if n > 1 else "A piece of mountain-root jade will stand in for what is missing.", 16, Look.tone("good")))
	if no: last.append(h.lab(no + ".", 16, Look.MUTED))
	var b := h.btn("Lay it" if Charts.odds(g, c) >= 100 else "Lay it: %d%%" % Charts.odds(g, c), func() -> void:
		h.close_modal()
		_lay(c), not no)
	b.disabled = no != ""
	_open(c, last + [b])

func _lay(c: Dictionary) -> void:
	var go := func() -> void:
		var how := Charts.lay(g, c.kind)
		if how: h.main.sfx.play("gong" if how != "failed" else "bad", 1.0, -6)
		h.main.save()
	var who: Dictionary = Charts.hand(g)[0]
	if Charts.odds(g, c) >= 100 or who.is_empty(): go.call()
	else: h._confirm("Lay the %s?" % Charts.KINDS[c.kind].name, "%s draws it, and succeeds in %d of 100 tries. If it fails, half of the materials burn, %s is hurt, and the next try is surer. Jade and star sand are not lost." % [who.name, Charts.odds(g, c), Lives.short(who)], "Lay it", go)
