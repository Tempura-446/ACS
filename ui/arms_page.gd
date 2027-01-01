class_name ArmsPage
extends RefCounted
## The hundred arms 百兵谱: a book of every shape there is and of the fifty with a name, and what can be done to a piece
## at the anvil: temper it, write on it, mend it.

var h: Hud
var g: Dictionary:
	get: return h.g
var tab := "Weapons"
var _word := ""  ## what the last stroke of the hammer came to

func show() -> void:
	h.close_modal()
	h._open_sheet("arms", "The hundred arms 百兵谱", func() -> String: return str([tab, Hunt.now(g), Arms.known(g), g.arms.stuff, g.arms.sets, g.arms.set, g.vault.size()]), _body)

static func shape(kind: String, px := 56.0, el := "plain", rim := Look.LINE) -> ItemArt:
	return ItemArt.make(ItemArt.picture("%s-%s" % [kind, el]) if not Data.GEAR.charm.has(kind) else ItemArt.picture(kind), px, rim, Look.EL.get(el, Look.GOLD))

static func stuff(k: String, px := 48.0) -> ItemArt:
	return ItemArt.make(Pictures.find("stuff/" + k, Vector2i(64, 64)), px, Look.LINE, Look.EL[Arms.STUFF[k].el])

## "Sword" alone is what the sword path is called in Chinese; "sword" is the thing.
static func title(t: String) -> String: return t if Zh.on else Items.cap(t)

func _body() -> void:
	h.hint("arms", "Every family of weapon fights in its own way, and every part of the body can wear something. The book fills as pieces pass through our hands.")
	h.body.add_child(h.row([h.lab("Seen: %d of %d" % [Arms.known(g), Arms.total()], 18, Look.GOLD, true)]))
	h.body.add_child(h.bar(func() -> float: return Arms.known(g) / float(Arms.total()), Look.GOLD, 8))
	h.body.add_child(h.tabs(["Weapons", "Armour", "Named", "Sets", "Materials"], tab, func(t: String) -> void: tab = t))
	match tab:
		"Weapons":
			h.body.add_child(h.clash.rings())
			for f: String in Clash.FAM:
				var c: Dictionary = Clash.FAM[f]
				h.body.add_child(h.section(c.name if Zh.on else "%s %s" % [c.name, c.han]))
				h.body.add_child(h.lab("%s: %s. %s." % [c.move, c.does, c.why], 16, Look.GOLD))
				for k: String in c.kinds: _shape("weapon", k)
		"Armour":
			for slot: String in Arms.BODY + ["charm"]:
				h.body.add_child(h.section(Data.SLOTS[slot]))
				for k: String in Data.GEAR[slot]: _shape(slot, k)
		"Named":
			h.body.add_child(h.lab("Fifty pieces have a name of their own, and there is one of each. Ruins, lairs, market stalls and beaten enemies may have them.", 16, Look.MUTED))
			h.seek.card(h.body)
			for k: String in Arms.FAMED: _named(k)
		"Sets": for k: String in Arms.SETS: _pattern(k)
		"Materials": _stuffs()

func _shape(slot: String, k: String) -> void:
	var def: Dictionary = Data.GEAR[slot][k]
	var seen: bool = g.arms.seen.get(k, false)
	var pic := shape(k)
	if not seen: pic.modulate = Color(0.25, 0.25, 0.3)
	var text: String = Items.stat_text(Items.stats({"slot": slot, "kind": k, "tier": 2 if slot == "charm" else 0, "grade": 1, "el": "", "name": ""}))
	var lines := [h.row([h.lab(title(def.name), 18, Look.TEXT if seen else Look.MUTED, true)] + ([h.lab(Arms.MANNER[k].han, 18, Look.GOLD, true, false)] if Arms.MANNER.has(k) and not Zh.on else []))]
	if Arms.MANNER.has(k): lines.append(h.lab(Arms.MANNER[k].text + ".", 16, Look.TEXT))
	lines.append(h.lab(text + ".", 16, Look.MUTED))
	if slot == "weapon":
		var born: Array = g.disciples.filter(func(d: Dictionary) -> bool: return Arms.knack(d) == k).slice(0, 4).map(func(d: Dictionary) -> String: return Lives.short(d))
		if born: lines.append(h.lab("Born for it: %s." % ", ".join(born), 16, Look.GOLD))
	h.body.add_child(h.row([pic, h.col(lines, 0)], 10))

func _named(k: String) -> void:
	var f: Array = Arms.FAMED[k]
	var seen: bool = k in g.arms.famed
	var pic := shape(f[3], 56, f[4], Look.TIER[f[5]])
	if not seen: pic.modulate = Color(0.2, 0.2, 0.25)
	h.body.add_child(h.row([pic, h.col([h.row([h.lab(f[0], 18, Look.TIER[f[5]] if seen else Look.MUTED, true)] + ([] if Zh.on else [h.lab(f[1], 17, Look.TIER[f[5]] if seen else Look.MUTED, true, false)])),
		h.lab(f[7] if seen else "%s, %s." % [title(Data.GEAR[f[2]][f[3]].name), Data.GEAR_TIERS[f[5]][0].to_lower()], 16, Look.TEXT if seen else Look.MUTED), h.lab(Arms.where(g, k) + ".", 16, Look.MUTED)], 0)], 10))

func _pattern(k: String) -> void:
	var s: Dictionary = Arms.SETS[k]
	var known: bool = k in g.arms.sets
	h.body.add_child(h.section(s.name + ("" if Zh.on else " " + s.han)))
	h.body.add_child(h.lab(s.text + "." if known else "No piece of it has come through our hands yet.", 16, Look.EL[s.el] if known else Look.MUTED))
	_wakes(k, 0)
	if known:
		var who := []
		for d: Dictionary in g.disciples: if Arms.worn_sets(d).get(k, 0) > 0: who.append("%s %d" % [Lives.short(d), Arms.worn_sets(d)[k]])
		if who: h.body.add_child(h.lab("Worn by: %s." % ", ".join(who), 16, Look.GOLD))
		var on: bool = g.arms.set == k
		h.body.add_child(h.btn("The armour room follows this pattern" if on else "Sew by this pattern", func() -> void: g.arms.set = "" if on else k, on))

func _wakes(k: String, n: int) -> void:
	for x: Array in Arms.set_text(k, n): h.body.add_child(h.lab("%d pieces: %s." % [x[1], x[2]], 16, Look.TEXT if x[0] else Look.MUTED))

func _stuffs() -> void:
	h.body.add_child(h.lab("What a piece is made of stays with it. Parties find these, beasts leave some behind, and melting a piece gives them back.", 16, Look.MUTED))
	for k: String in Arms.STUFF:
		var s: Dictionary = Arms.STUFF[k]
		h.body.add_child(h.row([stuff(k), h.col([h.row([h.lab(Items.cap(s.name), 18, Look.EL[s.el], true)] + ([] if Zh.on else [h.lab(s.han, 17, Look.EL[s.el], true, false)])), h.lab(s.text + ".", 16, Look.MUTED), h.lab("%s: %s." % [", ".join(s.for.map(func(x: String) -> String: return Data.SLOTS[x])), Arms.line_of({"tier": 1}, s.plus)], 16, Look.TEXT)], 0),
			h.lab(str(g.arms.stuff.get(k, 0)), 19, Look.TEXT if g.arms.stuff.get(k, 0) else Look.MUTED, true, false)], 10))

# --- in the workshop ---

## What the smiths and the loom do by themselves: which part of the body, what goes in, which pattern.
func choices() -> void:
	h.body.add_child(h.lab("The armour room sews", 16, Look.MUTED))
	h.body.add_child(h.flow([h.chip("What is missing", g.smith.part == "any", func() -> void: g.smith.part = "any")] + Arms.BODY.map(func(s: String) -> Control: return h.chip(Data.SLOTS[s], g.smith.part == s, func() -> void: g.smith.part = s))))
	if g.arms.stuff.values().any(func(n: int) -> bool: return n > 0):
		h.body.add_child(h.flow([h.chip("Use rare materials", g.arms.use == "any", func() -> void: g.arms.use = "none" if g.arms.use == "any" else "any")]))
	if _follows(): h.body.add_child(h.lab("Pattern: %s." % Arms.SETS[g.arms.set].name, 16, Look.EL[Arms.SETS[g.arms.set].el]))

func _follows() -> bool: return g.arms.set in g.arms.sets

## A material for one piece made by hand.
func stuff_chips(p: Dictionary, key: String, slot: String) -> void:
	var have: Array = Arms.STUFF.keys().filter(func(k: String) -> bool: return g.arms.stuff.get(k, 0) > 0 and slot in Arms.STUFF[k].for)
	if have.is_empty(): return
	if p.get(key, "none") not in have: p[key] = "none"
	h.body.add_child(h.section("Rare material"))
	h.body.add_child(h.flow([h.chip("None", p[key] == "none", func() -> void: p[key] = "none")] + have.map(func(k: String) -> Control: return h.chip(Items.cap(Arms.STUFF[k].name), p[key] == k, func() -> void: p[key] = k))))

## What is special about a piece, and what the anvil can do for it.
func about(v: VBoxContainer, it: Dictionary, again: Callable) -> void:
	if it.get("famed", ""): v.add_child(h.lab(Arms.FAMED[it.famed][7], 16, Look.GOLD))
	if it.slot == "weapon" and Arms.MANNER.has(it.kind): v.add_child(h.lab(Arms.MANNER[it.kind].text + ".", 16, Look.TEXT))
	for n: String in Arms.notes(it): v.add_child(h.lab(n + ".", 16, Look.tone("bad") if n in ["One dent", "Badly dented", "Close to breaking"] else Look.TEXT))
	if it.get("set", ""):
		v.add_child(h.lab("Part of a set: %s." % Arms.SETS[it.set].name, 17, Look.EL[Arms.SETS[it.set].el], true))
		var n := 0
		for d: Dictionary in g.disciples: if d.gear.get(it.slot, {}) == it: n = Arms.worn_sets(d).get(it.set, 0)
		for x: Array in Arms.set_text(it.set, n): v.add_child(h.lab("%d pieces: %s." % [x[1], x[2]], 16, Look.TEXT if x[0] else Look.MUTED))
	if not Arms.plain(it) or not Goals.unlocked(g, "forge"): return
	if it.get("offer", []): return _offer(v, it, again)
	if _word: v.add_child(h.lab(_word, 17, Look.GOLD, true))
	_word = ""
	if not Arms.bench(g, it):
		v.add_child(h.lab("The anvil can temper it, write on it and mend it. Build %s first." % Data.a_room("forge" if it.slot == "weapon" else "loom"), 16, Look.MUTED))
		return
	if it.get("forged", 0) < Arms.TEMPER[it.tier]:
		v.add_child(_work("Temper it 淬炼, %d of %d, %d%%" % [it.get("forged", 0), Arms.TEMPER[it.tier], Arms.temper_odds(g, it)], Arms.temper_problem(g, it), Arms.temper_cost(it), func() -> void: h.main.hands.iron(ItemArt.texture(g, it), func(skill: float) -> void:
			var r := Arms.temper(g, it, skill)
			_word = "It took. The note is higher now." if r > 0 else ("The fire took a step back out of it." if r < 0 else "Nothing. The steel is still thinking about it.")
			h.main.sfx.play("anvil" if r > 0 else "tap")
			again.call())))
		if it.get("forged", 0) >= 5: v.add_child(h.lab("From here on, a failure costs a step.", 16, Look.MUTED))
	if Arms.room_for(it.tier): v.add_child(_work("Write on it 铭文, %d of %d" % [it.get("words", []).size(), Arms.room_for(it.tier)], Arms.write_problem(g, it), Arms.write_cost(it), func() -> void:
		if Arms.draft(g, it): h.main.sfx.play("good")
		again.call()))
	if it.get("nick", 0): v.add_child(_work("Take the dents out", "", {Arms.res_of(it): 1}, func() -> void:
		if Arms.mend(g, it): h.main.sfx.play("anvil")
		again.call()))

func _work(text: String, no: String, cost: Dictionary, cb: Callable) -> Control:
	var b := h.btn(no if no else text, cb)
	b.disabled = no != ""
	return h.col([b, h.cost_row(cost)], 0)

func _offer(v: VBoxContainer, it: Dictionary, again: Callable) -> void:
	v.add_child(h.section("Three inscriptions, one may stay"))
	var full: bool = it.get("words", []).size() >= Arms.room_for(it.tier)
	if full: v.add_child(h.lab("It is full. The new one takes the place of %s." % Arms.WORDS[it.words[0]].name if it.words.size() == 1 else "It is full. The new one takes the place of the oldest, %s." % Arms.WORDS[it.words[0]].name, 16, Look.MUTED))
	for w: String in it.offer:
		var def: Dictionary = Arms.WORDS[w]
		v.add_child(h._card(h.row([h.lab(def.han, 28, Look.GOLD, true, false), h.col([h.lab(def.name, 18, Look.TEXT, true), h.lab(Items.cap(Arms.line_of(it, def.plus)) + ".", 16, Look.MUTED)], 0)], 12), func() -> void:
			if full: it.words.append(it.words.pop_front())
			Arms.write(g, it, w, it.get("words", []).size() - 1)
			h.main.sfx.play("good")
			again.call()))
	v.add_child(h.btn("Leave it as it was", func() -> void:
		Arms.leave(it)
		again.call()))

# --- about a person ---

func hand(d: Dictionary) -> void:
	var w: Dictionary = d.gear.get("weapon", {})
	var born := Arms.knack(d)
	h.body.add_child(h.lab("Born for the %s. They learn it twice as fast." % Data.GEAR.weapon[born].name, 16, Look.GOLD))
	if w and Arms.MANNER.has(w.kind):
		var t := Arms.hand_text(d, w.kind)
		pact(d, w)
		h.body.add_child(h.row([h.lab(t[1], 16, Look.TEXT, true), h.bar(func() -> float: return Arms.skill(d, w.kind) / 100.0, Look.GOLD, 8), h.lab("Hits %d%% harder" % roundi(Arms.skill(d, w.kind) * 0.12), 16, Look.MUTED, false, false)]))

## The bond between the two of them: nine steps, and a move at every third.
func pact(d: Dictionary, w: Dictionary) -> void:
	if Pact.of(d).is_empty():
		if w.has("grief"): h.body.add_child(h.lab("It mourns %s." % w.grief.name, 17, Look.tone("bad")))
		if not Arms.plain(w): return
		var no := Pact.problem(g, d)
		var b := h.btn("Bind the two to each other 结契", func() -> void:
			if Pact.bind(g, d):
				h.main.sfx.play("gong", 1.2)
				h.main.save(), true)
		b.disabled = no != ""
		h.body.add_child(b)
		if no: h.body.add_child(h.lab(no + ".", 16, Look.MUTED))
		return
	var steps := h.row([], 4)
	for i in range(1, Pact.TOP + 1):
		var big: bool = i in Pact.LEARNS
		var dot := Panel.new()
		dot.custom_minimum_size = Vector2.ONE * (20 if big else 12)
		dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		dot.add_theme_stylebox_override("panel", Look.box(Look.GOLD if i <= w.bound.lv else Color(Look.INK, 0.6), 10, 0, Look.GOLD, 1))
		steps.add_child(dot)
	h.body.add_child(h.row([ItemArt.of(g, w, 64), h.col([h.lab("Bound to each other 结契", 18, Look.GOLD, true), steps] + ([h.bar(func() -> float: return w.bound.xp / Pact.need(w.bound.lv), Look.GOLD, 6)] if w.bound.lv < Pact.TOP else []), 6)], 12))
	for k: String in w.bound.moves:
		var m: Array = Pact.MOVES[k]
		h.body.add_child(h.row([h.lab(m[0] if Zh.on else "%s %s" % [m[0], m[1]], 17, Look.GOLD, true), h.lab(Arms.line_of(w, m[3]), 15, Look.MUTED)], 10))

func sets(d: Dictionary) -> void:
	var n := Arms.worn_sets(d)
	for s: String in n:
		if n[s] < 2: continue
		h.body.add_child(h.lab("%s, %d pieces" % [Arms.SETS[s].name, n[s]], 17, Look.EL[Arms.SETS[s].el], true))
		_wakes(s, n[s])
