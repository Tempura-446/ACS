class_name AegisPage
extends RefCounted
## The mountain guarding formation 护山大阵: its heart, its pillars, what it covers, and who holds it up.

var h: Hud
var g: Dictionary:
	get: return h.g

func show() -> void:
	h.close_modal()
	h._tall = true
	h._open_sheet("aegis", "Formation 护山大阵", func() -> String:
		var a: Dictionary = g.aegis
		return str([a.laid, a.up, a.auto, a.stay, a.pillars, a.crack > g.time, Aegis.raise_problem(g), Charts.lay_problem(g, Charts.of(g, "plain")), g.charts.now, g.charts.offers.size(), g.charts.ware.is_empty(), g.rooms.size(), g.battle.stations, g.disciples.size(), int(g.stock.spirit / 5)]), _body)

func _body() -> void:
	h.hint("aegis", "It covers what its pillars enclose. While it is up, raiders have to wear it out or bring down a pillar before they come in. Our people can still strike outwards. But a raid that only waits outside until it leaves is not a victory.")
	var a: Dictionary = g.aegis
	if not Aegis.home(g):
		h.body.add_child(h.lab("It stands at home.", 17, Look.MUTED))
		return
	if not a.laid:
		h.body.add_child(h.lab("Its heart lies beneath the great hall. A higher grade of the hall feeds more pillars and makes the light firmer.", 17))
		var no := Charts.lay_problem(g, Charts.of(g, "plain"))
		var b := h.btn("Lay the heart: %s" % Sim.cost_text(Aegis.LAY), func() -> void: if Aegis.lay(g): h.main.sfx.play("gong", 1.0, -6), true)
		b.disabled = no != ""
		h.body.add_child(b)
		if no: h.body.add_child(h.lab(no + ".", 16, Look.MUTED))
		h.body.add_child(_charts())
		return
	var c := Charts.now(g)
	h.body.add_child(h.col([h.lab(ChartsPage.full(c), 19, ChartsPage.TINT[Charts.tier(c)], true), h.lab(Charts.KINDS[c.kind].text, 16)], 0))
	h.body.add_child(_charts())
	h.body.add_child(h.row([h.live(h.lab("", 19, Look.GOLD, true), "text", func() -> String: return "%s, %d%% full" % ["It is up" if a.up else "At rest", int(a.power * 100)])]))
	h.body.add_child(h.bar(func() -> float: return a.power, Look.GOLD, 12))
	var no := Aegis.raise_problem(g)
	if a.up: h.body.add_child(h.btn("Let it down", func() -> void: Aegis.lower(g)))
	else:
		var b := h.btn("Raise it: %d spirit" % Aegis.price(g), func() -> void: Aegis.raise(g), true)
		b.disabled = no != ""
		h.body.add_child(b)
		if no: h.body.add_child(h.lab(no + ".", 16, Look.tone("bad")))
	if not Aegis.shape(g).is_empty():
		var under := Aegis.covered(g)
		h.body.add_child(h.lab("%d of %d buildings are under it." % under, 17, Look.TEXT if under[0] == under[1] else Look.GOLD))
		h.body.add_child(h.lab("While it is up it takes %d spirit stones every %d hours." % [Aegis.rent(g), Aegis.EVERY] if Aegis.rent(g) else "The mountain feeds it. It costs nothing to keep up.", 16, Look.MUTED))
	for x: Array in [["auto", "Raise it when a raid comes", "It is let down again when it is over"], ["stay", "Keep it up in peace too", "Thieves cannot get in, and people under it gather Qi with +%d%%" % (Aegis.QI * (2 if Charts.does(g, "spring") else 1))]]:
		h.body.add_child(h.row([h.col([h.lab(x[1], 17, Look.TEXT, true), h.lab(x[2], 16, Look.MUTED)], 0), h.chip("On" if a[x[0]] else "Off", a[x[0]], func() -> void: a[x[0]] = not a[x[0]])]))
	h.body.add_child(h.section("Pillars, %d of %d" % [a.pillars.size(), Aegis.limit(g)]))
	h.body.add_child(h.lab("Each costs %s. They are its corners, so set them wide enough for every roof and close enough to be firm." % Sim.cost_text(Aegis.COST), 16, Look.MUTED))
	h.body.add_child(h.btn("Place pillars", func() -> void: h.start_paint("pillar"), a.pillars.size() < 3))
	var broken := Aegis.broken(g)
	if broken:
		var b := h.btn("Mend a pillar, %d broken: %s" % [broken.size(), Sim.cost_text(Aegis.MEND)], func() -> void: if Aegis.mend(g): h.main.sfx.play("good"))
		b.disabled = not Sim.can_afford(g, Aegis.MEND) or not g.enemies.is_empty()
		h.body.add_child(b)
	h.body.add_child(h.section("Bears %d" % roundi(Aegis.most(g))))
	h.body.add_child(h.reasons(Aegis.reasons(g)))
	h.body.add_child(h.section("Who holds it up"))
	h.body.add_child(h.lab("They sit under the great hall instead of fighting, and pour their own Qi into it.", 16, Look.MUTED))
	# Whoever sits there already, then those who pour the most.
	var them: Array = g.disciples.duplicate()
	var holds := func(d: Dictionary) -> bool: return g.battle.stations.get(d.id, "") == "heart"
	them.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Aegis.pour(a) + int(holds.call(a)) * 99 > Aegis.pour(b) + int(holds.call(b)) * 99)
	h.body.add_child(h.faces("aegis", them, holds, func(d: Dictionary) -> void: g.battle.stations[d.id] = "" if holds.call(d) else "heart", func(d: Dictionary) -> String: return "%d%% an hour" % roundi(Aegis.pour(d) * 100)))
	var who: Array = g.sects.keys().filter(func(id: String) -> bool: return Aegis.known(g, id) > 0)
	if who.is_empty(): return
	h.body.add_child(h.section("Who has seen it"))
	for id: String in who: h.body.add_child(h.row([h.lab(Sects.ALL[id].name, 17, Look.TEXT, true), h.lab("Knows %d%%" % roundi(Aegis.known(g, id) * 100), 16, Look.tone("bad"), true, false)]))
	h.body.add_child(h.lab("They go for the pillar it can least do without. Move the pillars, and they have to learn again.", 16, Look.MUTED))

func _charts() -> Button:
	var n: int = g.charts.offers.size() + int(not g.charts.ware.is_empty())
	return h.btn("Formation charts, %d new" % n if n else "Formation charts", h.charts.show, n > 0)

## What is said while pillars are being placed.
func note() -> String:
	var words := "%d of %d pillars. %s each." % [g.aegis.pillars.size(), Aegis.limit(g), Sim.cost_text(Aegis.COST)]
	if h.main.tool == "unpillar": words = "Tap a pillar to take it up."
	elif h.main.aim.x >= 0 and Aegis.at(g, h.main.aim).is_empty() and Aegis.problem(g, h.main.aim): words = Aegis.problem(g, h.main.aim) + "."
	elif g.aegis.pillars.size() >= 3: words = "%d of %d buildings are under it." % Aegis.covered(g)
	return words + " You have %d stone, %d spirit." % [g.stock.stone, g.stock.spirit]

# --- in a raid ---

func sig() -> String:
	var a: Dictionary = g.aegis
	return str([a.laid, a.up, int(a.power * 20), Aegis.raise_problem(g) if a.laid and not a.up else "", Aegis.back_problem(g) if a.up else ""])

## One line under the orders: how much is left in it, and the button that matters now.
func seals() -> Array:
	var a: Dictionary = g.aegis
	if not Aegis.home(g) or not a.laid: return []
	var no := Aegis.back_problem(g) if a.up else Aegis.raise_problem(g)
	return [PowerSeal.make(h.battle, "aegis", {"pic": "items/compass", "glyph": "阵", "off": no, "on": a.up, "full": func() -> float: return a.power, "badge": "" if a.up else str(Aegis.price(g)), "careful": not a.up,
		"name": "Strike back" if a.up else "Raise the formation", "does": "Everything they have beaten into it goes back to them" if a.up else "Light closes over the whole sect for %d spirit stones" % Aegis.price(g),
		"act": func() -> void:
			if not a.up: Aegis.raise(g)
			elif Aegis.strike(g): h.main.sfx.play("aegis_strike", 1.0, -5)})]
