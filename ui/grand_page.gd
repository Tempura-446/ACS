class_name GrandPage
extends RefCounted
## The last formation of our sect, and the guardian beasts that may stand with it.

var h: Hud
var g: Dictionary:
	get: return h.g

# --- the last formation ---

func show() -> void:
	h._open_sheet("grand", "The last formation 镇宗绝阵", func() -> String: return str([g.grand, g.stock.spirit, Court.grade(g), g.goal, g.wardens.kept.size(), Grand.draw_problem(g)]), _body)

func _body() -> void:
	var x: Dictionary = g.grand
	var b := h.body
	b.add_child(h.lab("Every great sect has one of its own, for the day when nothing else is left. It holds nearly everyone, strikes wherever the enemy stands, and eats spirit stones for as long as it is up.", 16, Look.MUTED))
	if x.kind == "":
		b.add_child(h.section("Three that could be ours"))
		b.add_child(h.lab("Our sect can have only one, and it stays with us.", 16, Look.MUTED))
		for k: String in x.offer: _offer(k)
		b.add_child(h.lab("Drawing it takes %s, and a formation master's time." % Grand.cost(0), 16))
	else:
		var k: Dictionary = Grand.KINDS[x.kind]
		b.add_child(h.row([h.col(_name(k, 20) + [h.lab(k.text, 16)], 2), FormSketch.make("grand", Look.EL[k.el], 49, 120)], 10))
		if x.rank: _whole(x.rank)
		if x.work > 0:
			b.add_child(h.lab("Being drawn: %d%%" % int(100 - x.work / Grand.WORK[x.rank] * 100), 17, Look.GOLD, true))
			b.add_child(h.bar(func() -> float: return 1.0 - x.work / Grand.WORK[mini(2, x.rank)], Look.GOLD, 8))
		elif x.rank < 3:
			b.add_child(h.section(Grand.RANKS[x.rank + 1]))
			b.add_child(h.lab("Holds %d people and strikes harder. Takes %s." % [Grand.HOLDS[x.rank], Grand.cost(x.rank)], 16))
			b.add_child(h.btn("Draw it further", func() -> void: if Grand.draw(g): h.main.sfx.play("good"), true))
	var no := Grand.draw_problem(g)
	if no and x.work <= 0 and x.rank < 3: b.add_child(h.lab(no + ".", 16, Look.tone("bad")))
	b.add_child(h.section("Guardian beasts"))
	b.add_child(h.lab("A guardian that was called in the same battle stays with the formation until it goes out, and does its part with every blow.", 16, Look.MUTED))
	b.add_child(h.btn("Guardian beasts 护山灵兽", beasts))
	b.add_child(h.btn("Battle plan", h.battle.show))

## Its name in both tongues, or once in the one we read.
func _name(x: Dictionary, size: int) -> Array:
	return [h.lab(x.name, size, Look.EL[x.el], true)] + ([] if Zh.on else [h.lab(x.han, 17, Look.GOLD, true)])

func _offer(k: String) -> void:
	var x: Dictionary = Grand.KINDS[k]
	h.body.add_child(h._card(h.row([h.col(_name(x, 18) + [h.lab(x.text, 16)], 0), SignSeal.make(x.han[0], x.el, 54, true, true)], 10), func() -> void:
		if Grand.draw_problem(g): return h.toast(Grand.draw_problem(g) + ".")
		h._confirm("Draw this one?", "It will be ours for good. The other two are burned.", "Draw it", func() -> void: if Grand.draw(g, k): h.main.sfx.play("gong", 1.0, -6), "Not yet")))

func _whole(r: int) -> void:
	var b := h.body
	b.add_child(h.lab(Grand.RANKS[r], 17, Look.GOLD, true))
	b.add_child(h.lab("Holds up to %d people, and needs %d." % [Grand.HOLDS[r - 1], Grand.LEAST], 16))
	b.add_child(h.lab("Raising it costs %d spirit stones, and %d more for every hour it stands." % [Grand.RAISE[r - 1], Grand.RUN[r - 1]], 16))
	b.add_child(h.lab("Whoever stood in it is worn out and loses a third of their Qi. The ground then rests for %d days." % Grand.REST, 16))
	if g.time < g.grand.next: b.add_child(h.lab("The ground has to rest %d more days." % ceili((g.grand.next - g.time) / float(Data.DAY)), 16, Look.tone("bad")))
	b.add_child(h.flow([h.chip("Only I may raise it", not g.grand.leave, func() -> void: g.grand.leave = false), h.chip("They may, when all is lost", g.grand.leave, func() -> void: g.grand.leave = true)]))

# --- the guardians ---

func beasts() -> void:
	h._open_sheet("beasts_guard", "Guardian beasts 护山灵兽", func() -> String:
		return str([g.wardens.kept.keys(), g.wardens.guest, Wardens.most(g), g.goal, g.stock.values(), g.four.seals.keys(), g.four.qilin, int(g.time / Data.DAY)]), _beasts)

func _beasts() -> void:
	var b := h.body
	var w: Dictionary = g.wardens
	h.hint("wardens", "A guardian gives something all year, and one of them can be called in a battle at home. The four guardians stand above all others.")
	b.add_child(h.lab("%d of %d live on our mountain." % [w.kept.size(), Wardens.most(g)], 18, Look.GOLD, true))
	if w.guest:
		b.add_child(h.section("At our gate"))
		_beast(w.guest.k)
	if w.kept: b.add_child(h.section("Those that stayed"))
	for k: String in w.kept: _beast(k)
	var carve: Array = w.pool.filter(func(k: String) -> bool: return Wardens.LIST[k].get("carve", false) and not Wardens.has(g, k))
	if carve: b.add_child(h.section("In stone"))
	for k: String in carve: _beast(k)
	var rest: Array = w.pool.filter(func(k: String) -> bool: return not Wardens.has(g, k) and k not in carve and w.guest.get("k", "") != k)
	if rest: b.add_child(h.section("Somewhere in this world"))
	for k: String in rest: _beast(k)
	b.add_child(h.section("Heaven tier"))
	b.add_child(h.row(Four.LIST.keys().map(func(k: String) -> Control: return h.col([SignSeal.make(Four.LIST[k].char, Four.LIST[k].el, 56, Four.has(g, k), Four.has(g, k)), h.lab(Four.LIST[k].han, 16, Look.TEXT if Four.has(g, k) else Look.MUTED)], 2)), 8))
	b.add_child(h.lab("The four guardians, and the Qilin where all of them have come. They need no room and no feeding.", 16, Look.MUTED))
	b.add_child(h.btn("Signs and guardians 四象生肖", h.signs.show))

func _beast(k: String) -> void:
	var x: Dictionary = Wardens.LIST[k]
	var b := h.body
	var ours := Wardens.has(g, k)
	var words := [h.lab(x.han if Zh.on else "%s %s" % [x.name, x.han], 18, Look.TIER[x.tier], true), h.lab(Wardens.TIERS[x.tier], 16, Look.MUTED), h.lab(x.text, 16), h.lab(Wardens.gift_text(k) + ".", 16, Look.tone("good")), h.lab("Called: %s." % Wardens.DO[x.do][0].to_lower(), 16),
		h.lab("With the last formation: %s." % Wardens.DO[x.do][1], 16)]
	if ours: words.append(h.lab("Bond %d%%. %s" % [int(g.wardens.kept[k].bond), "%d spirit stones every five days." % Wardens.food(k) if Wardens.food(k) else "Stone eats nothing."], 16, Look.GOLD))
	elif Wardens.here(g, k):
		if x.has("weighs"): words.append(h.lab("%s. %d%% that it stays." % [Wardens.WEIGHS[x.weighs], Wardens.odds(g, k)], 16, Look.GOLD))
	b.add_child(h.row([SignSeal.make(x.char, x.el, 56, ours or Wardens.here(g, k), ours), h.col(words, 0)], 10))
	if ours: b.add_child(h.btn("Send it away", func() -> void: h._confirm("Send the %s away?" % x.name, "It will not come back soon.", "Send it away", func() -> void: Wardens.release(g, k))))
	elif Wardens.here(g, k):
		var no := Wardens.problem(g, k)
		var t := h.btn(("Carve it: %s" if x.get("carve", false) else "Put down %s") % Wardens.price(k), func() -> void: h.main.sfx.play("good" if Wardens.offer(g, k) else "tap"), true)
		t.disabled = no != ""
		b.add_child(t)
		if no: b.add_child(h.lab(no + ".", 16, Look.MUTED))

# --- in a battle ---

func sig() -> String:
	var up := Grand.standing(g, "us")
	return str([up, Grand.problem(g) if g.grand.rank else "", g.battle.great.us.spent if up else 0, Grand.standing(g, "them"), g.wardens.kept.keys().map(func(k: String) -> bool: return Wardens.call_problem(g, k) == ""), g.battle.came.size()])

## The formation and the beasts, as buttons under the orders. Nothing while there is nothing to press.
func bar() -> Control:
	var out := []
	if Grand.standing(g, "them"): out.append(h.lab("Their last formation stands. Fall back and wait, or take their captain.", 16, Look.tone("bad"), true))
	if Grand.standing(g, "us"):
		var down := h.btn("Let it go out", func() -> void: Grand.lower(g, "us", "The master let it go out"))
		down.add_theme_font_size_override("font_size", 16)
		out.append(h.row([h.lab("%s: %d spirit stones so far" % [Grand.title(g)[1] if Zh.on else Grand.title(g)[0], g.battle.great.us.spent], 16, Look.GOLD, true), down], 6))
	return h.col(out, 6) if out else null

func seals() -> Array:
	var out := []
	var r: int = g.grand.rank
	if r and not Grand.standing(g, "us") and (Grand.problem(g) == "" or Grand.problem(g).begins_with("Needs %d spirit" % (Grand.RAISE[r - 1] + Grand.RUN[r - 1]))):
		out.append(PowerSeal.make(h.battle, "grand", {"pic": "items/form-metal", "glyph": "绝", "off": Grand.problem(g), "badge": str(Grand.RAISE[r - 1]), "name": "Raise the last formation", "does": "%d spirit stones now" % Grand.RAISE[r - 1], "act": func() -> void:
			h._confirm("Raise the last formation?", "It costs %d spirit stones now and %d for every hour. Everyone in it will be worn out, and it cannot be raised again for %d days." % [Grand.RAISE[r - 1], Grand.RUN[r - 1], Grand.REST], "Raise the formation", func() -> void: Grand.raise(g), "Not yet")}))
	for k: String in g.wardens.kept:
		if Wardens.call_problem(g, k): continue
		var x: Dictionary = Wardens.LIST[k]
		out.append(PowerSeal.make(h.battle, "warden" + k, {"pic": "anchors/stone", "glyph": x.char, "rim": Look.EL[x.el], "careful": true, "name": x.name, "does": Wardens.DO[x.do][0],
			"act": func() -> void: if Wardens.call_down(g, k): h.main.sfx.play("aegis_strike", 0.8, -4)}))
	return out
