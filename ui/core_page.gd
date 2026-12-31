class_name CorePage
extends RefCounted
## Preparing a golden core: what counts already, what could still be done, and when to face the sky.

var h: Hud
var g: Dictionary:
	get: return h.g
var _who := -1
var _gold := true
var _ward := true

func show(id := -1) -> void:
	h.close_modal()
	_who = id
	if _who < 0: for d: Dictionary in g.disciples: if Golden.near(d) and (_who < 0 or d.qi > Person.find(g, _who).qi): _who = d.id
	h._tall = true
	h._open_sheet("core", "Forming a golden core", func() -> String: return str([_who, _gold, _ward, _d().get("prep", {}), int(g.time / Data.HOUR), _d().get("qi", 0) >= 1900, g.pills.gold, g.pills.thunder, Trib.ready(g, _d()) if _d() else false]), _body)

func _d() -> Dictionary: return Person.find(g, _who)

func _body() -> void:
	var b := h.body
	var d := _d()
	if d.is_empty() or not Golden.near(d):
		b.add_child(h.lab("Nobody here stands at the gate. It opens in late Foundation.", 17, Look.MUTED))
		return
	var others: Array = g.disciples.filter(func(o: Dictionary) -> bool: return Golden.near(o))
	if others.size() > 1: b.add_child(h.faces("core", others, func(o: Dictionary) -> bool: return o.id == _who, func(o: Dictionary) -> void: _who = o.id, Callable(), 4))
	h.hint("core", "The grade stays for life: it decides how fast they gather Qi from then on, and how strong they are. Most of it is won before the first strike.")
	var gold: bool = _gold and g.pills.gold > 0
	var f := Golden.forecast(g, d, gold)
	var el: String = Data.LAWS[d.law].el
	b.add_child(CoreView.make(Golden.number(f[0]), Golden.number(f[1]), el))
	b.add_child(h.lab("Today it would be a core of the %s, or of the %s if they embrace the lightning." % [Golden.grade_text(f[0]), Golden.grade_text(f[1])] if f[0] != f[1] else "Today it would be a core of the %s." % Golden.grade_text(f[0]), 18, Look.GOLD, true))
	b.add_child(h.live(h.lab("", 16, Look.MUTED), "text", func() -> String: return "Qi %d of %d" % [d.qi, Cultivation.need(d)]))
	b.add_child(h.section("One essence of each element"))
	for e: String in Data.ELS:
		if d.prep.gifts.has(e):
			b.add_child(h.row([FireView.thing("core_" + e), h.lab(Data.EL_NAME[e], 17, Look.EL[e], true), h.lab("+%d" % d.prep.gifts[e], 17, Look.tone("good"), true, false)]))
			continue
		var no := Golden.take_problem(g, d, e)
		var offer := Golden.offers(g, e)
		var x := h.btn("Take in, +%d" % offer[0][2] if offer else "None", func() -> void:
			if Golden.take(g, d, e): h.main.sfx.play("good"))
		x.disabled = no != ""
		b.add_child(h.row([FireView.thing("core_" + e), h.col([h.lab(Data.EL_NAME[e], 17, Look.EL[e], true), h.lab(offer[0][1] if offer and no == "" else no, 16, Look.MUTED)], 0), x]))
	b.add_child(h.section("Stillness, %d of %d days" % [int(d.prep.still), Golden.STILL]))
	b.add_child(h.lab("Behind a closed door they only sit: no work, no fighting, no company. Outside it the stillness wears off again.", 16, Look.MUTED))
	b.add_child(h.chip("The door is closed" if d.prep.shut else "Close the door", d.prep.shut, func() -> void: Golden.shut(d, not d.prep.shut)))
	b.add_child(h.section("The right moment"))
	var s := Golden.season_in(g, el)
	b.add_child(h.lab(("It is the season of %s now." if s == 0 else "The season of %%s begins in %d days." % s) % Data.EL_NAME[el].to_lower(), 16, Look.tone("good") if s == 0 else Look.TEXT))
	b.add_child(h.lab("Hours of %s: %s." % [Data.EL_NAME[el].to_lower(), "every hour between the others" if el == "earth" else "%02d:00 to %02d:00" % [Golden.HOURS[el][0], Golden.HOURS[el][1] % 24]], 16, Look.tone("good") if Golden.hour_of(g) == el else Look.TEXT))
	b.add_child(h.section("Pills"))
	b.add_child(h.flow([h.chip("Core-forming pill" if g.pills.gold else "No Core-forming pill", gold, func() -> void: _gold = not _gold), h.chip("Thunder-ward pill" if g.pills.thunder else "No Thunder-ward pill", _ward and g.pills.thunder > 0, func() -> void: _ward = not _ward)]))
	b.add_child(h.section("What counts, %d points" % Golden.points(g, d, gold)))
	b.add_child(h.reasons(Golden.reasons(g, d, gold)))
	var next := Golden.number(f[0]) - 2
	if next >= 0: b.add_child(h.lab("The %s begins at %d. Embracing a strike adds 3, and the health they keep adds up to 8." % [Golden.grade_text(Golden.names()[next]), Golden.FROM[next]], 16, Look.MUTED))
	b.add_child(h.section("Heavenly tribulation"))
	var why := Trib.wards(g, d, _ward and g.pills.thunder > 0)
	if why:
		b.add_child(h.lab("These soften every strike:", 16, Look.MUTED))
		b.add_child(h.reasons(why, true))
	if Reckon.open(g): h.dao.offer(b, func() -> void: h._rebuild(""))
	b.add_child(h.lab("Nine strikes. They can die. You can call them back between strikes. Go in at full health.", 16, Look.tone("bad")))
	var go := h.btn("Face the tribulation", func() -> void:
		Trib.start(g, d, _ward, _gold)
		Vigil.attend(g, d)
		h.close_sheet(), true)
	go.disabled = not Trib.ready(g, d)
	if go.disabled: go.text = "Build a thunder altar first" if Trib.altar(g).is_empty() else ("Wait until the valley is safe" if g.enemies else "Fill their Qi first")
	b.add_child(go)
