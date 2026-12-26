class_name SignsPage
extends RefCounted
## The twelve signs and the four guardians: one wheel, and below it whatever was tapped.

var h: Hud
var g: Dictionary:
	get: return h.g
var chosen := ""

func show(k := "") -> void:
	h.close_modal()
	var near := Four.of_season(g)
	chosen = k if k else ("@" + near if near and g.goal >= Four.GOAL else Zodiac.now(g))
	h._tall = true
	h._open_sheet("signs", "Signs and guardians 四象生肖", func() -> String:
		return str([chosen, Zodiac.now(g), Zodiac.ours(g).keys(), Zodiac.bare(g).size(), g.stock.spirit >= Zodiac.THREAD * Zodiac.bare(g).size(), g.four.seals.keys(), g.four.qilin, g.four.vow, g.disciples.size(), int(g.time / Data.DAY)]), _body)

func _body() -> void:
	var b := h.body
	b.add_child(h.lab("The year of the %s" % Zodiac.SIGNS[Zodiac.now(g)].name, 20, Look.GOLD, true))
	_year(b)
	var w := SignWheel.make(g, chosen)
	w.picked.connect(func(k: String) -> void:
		chosen = k
		h.main.sfx.play("tap", 1.0, -10)
		h._rebuild(h._sheet_sig.call()))
	b.add_child(w)
	if Zodiac.SIGNS.has(chosen): _sign(b, chosen)
	else: _guard(b, chosen.substr(1))
	b.add_child(h.section("The twelve jades, %d of 12" % Zodiac.ours(g).size()))
	b.add_child(h.lab("Awake. Every sign gives twice as much, and everyone's cultivation gains 8%. Nobody's own year is a danger any more." if g.zodiac.whole else "They turn up by luck: in secret realms, at contests, on beaten rivals, on a pedlar's tray. Worn by someone of its own sign, a jade gives twice as much. All twelve together wake.", 16, Look.tone("good") if g.zodiac.whole else Look.MUTED))

func _year(b: VBoxContainer) -> void:
	var who := Zodiac.born_now(g)
	if who.is_empty(): return
	var names := ", ".join(who.map(func(d: Dictionary) -> String: return Lives.short(d)))
	var bare := Zodiac.bare(g).size()
	b.add_child(h.lab("The own year 本命年 of %s. Sudden revelation is much closer%s." % [names, ", and every blow hurts 10% more" if bare else ", and no harm comes with it"], 16))
	if bare == 0: return
	var t := h.btn("Tie red threads 红绳: %d spirit stones" % (bare * Zodiac.THREAD), func() -> void:
		if Zodiac.tie(g): h.main.sfx.play("good")
		h._rebuild(h._sheet_sig.call()))
	t.disabled = g.stock.spirit < bare * Zodiac.THREAD
	b.add_child(t)

func _sign(b: VBoxContainer, k: String) -> void:
	var s: Dictionary = Zodiac.SIGNS[k]
	b.add_child(h.row([SignSeal.jade(k, 60), h.col([h.lab("%s %s" % [s.name, s.han], 20, Look.TEXT, true), h.lab(s.text, 16, Look.MUTED)], 2)], 10))
	b.add_child(h.lab("Born to it: %s" % Zodiac.gift_text(k), 16))
	b.add_child(h.lab("Its jade: %s" % Items.stat_text(s.jade), 16))
	var two: String = Zodiac.ORDER.filter(func(o: String) -> bool: return Zodiac.fit(k, o) == 2)[0]
	var three := Zodiac.ORDER.filter(func(o: String) -> bool: return Zodiac.fit(k, o) == 1)
	b.add_child(h.lab("Best with the %s. Good with the %s and the %s." % [Zodiac.SIGNS[two].name, Zodiac.SIGNS[three[0]].name, Zodiac.SIGNS[three[1]].name], 16, Look.tone("good")))
	b.add_child(h.lab("Clashes with the %s." % Zodiac.SIGNS[Zodiac.foe(k)].name, 16, Look.tone("bad")))
	var ours := Zodiac.ours(g)
	if ours.has(k): b.add_child(h.lab("%s wears its jade." % ours[k].name if ours[k] else "Its jade lies in our stores.", 16, Look.GOLD))
	for d: Dictionary in g.disciples:
		if Zodiac.of(d) != k: continue
		b.add_child(h._card(h.row([Portrait.make(d, 48), h.lab(d.name, 18, Look.TEXT, true)], 10), func() -> void:
			h.open_disciple(d.id)))

func _guard(b: VBoxContainer, k: String) -> void:
	if k == "qilin":
		b.add_child(SignSeal.guard(k, 84))
		b.add_child(h.lab("The Qilin 麒麟", 20, Look.TEXT, true))
		b.add_child(h.lab("It lies in the middle of the mountain. In a great battle two guardians come when they are called, not one." if g.four.qilin else "It comes to the middle when all four seals lie on the mountain. Few masters have lived to see it.", 16, Look.MUTED))
		return
	var x: Dictionary = Four.LIST[k]
	b.add_child(SignSeal.guard(k, 84))
	b.add_child(h.lab("The %s %s" % [x.name, x.han], 20, Look.TEXT, true))
	b.add_child(h.lab("%s. %s. %s." % [x.where, x.season, Data.EL_NAME[x.el]], 16, Look.EL[x.el]))
	b.add_child(h.lab("We keep its seal." if Four.has(g, k) else ("We gave it our word: no tree falls for %d more hours." % maxi(1, int((g.four.vow.until - g.time) / Data.HOUR)) if k == "dragon" and Four.vowed(g) else "It may look in on any morning of its season, once the sect is known."), 16, Look.GOLD if Four.has(g, k) else Look.MUTED))
	b.add_child(h.lab("Its seal: %s." % x.gift, 16))
	b.add_child(h.lab("Blows from its side do the great formation a third less harm.", 16))
	b.add_child(h.lab("Called in battle: %s." % x.call, 16))

## In a battle: one button for each seal, while one may still be called.
func bar() -> Control:
	if g.four.seals.is_empty() or Four.left(g) <= 0: return null
	var line := []
	for k: String in Four.LIST:
		if Four.call_problem(g, k): continue
		var c := h.chip("Call the %s" % Four.LIST[k].name, false, func() -> void:
			if Four.call_down(g, k): h.main.sfx.play("aegis_strike", 0.8, -4))
		c.add_theme_font_size_override("font_size", 16)
		c.add_theme_color_override("font_color", Look.EL[Four.LIST[k].el])
		line.append(c)
	return h.flow(line) if line else null
