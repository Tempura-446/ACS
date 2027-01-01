class_name MightPage
extends RefCounted
## Great powers 大神通: the one somebody carries, all there are, and calling one down.

var h: Hud
var g: Dictionary:
	get: return h.g

# --- on somebody's own page ---

func section(d: Dictionary) -> void:
	var m := Might.of(d)
	if m.is_empty():
		if d.stage < Might.NEED: return
		h.body.add_child(h.section("Great power 大神通"))
		h.body.add_child(h.lab("Something may wake in them one day. Lately it has been stirring." if d.get("woke", "") else "Nothing has woken in them yet. It comes to those who have broken through, nearly died, or put an old burden down.", 16, Look.MUTED))
		return
	var x: Dictionary = Might.LIST[m.k]
	h.body.add_child(h.section("Great power 大神通"))
	h.body.add_child(h.col([h.lab("%s %s" % [Zh.of(x.name), x.han] if not Zh.on else x.han, 20, Look.EL[x.el].lightened(0.15), true), h.lab(Might.does(d, m.k) + ".", 16)], 0))
	h.body.add_child(h.row([h.lab("Gathered", 16, Look.MUTED, false, false), h.bar(func() -> float: return m.charge / Might.FULL, Look.GOLD, 12), h.live(h.lab("", 16, Look.GOLD, true, false), "text", func() -> String: return "%d%%" % int(m.charge))]))
	h.body.add_child(h.lab("It gathers twice as fast at: %s." % ", ".join(x.fed.map(func(k: String) -> String: return Zh.of(WORK[k]))), 16, Look.MUTED))
	h.body.add_child(call_button(d))
	if x.war: h.body.add_child(h.chip("Only when you say so" if m.keep else "In a battle they decide themselves", m.keep, func() -> void: m.keep = not m.keep))
	h.body.add_child(h.btn("All great powers", show))

const WORK := {"build": "building", "mend": "mending", "train": "training", "forge": "forging", "spar": "sparring", "farm": "work in the fields", "cook": "cooking", "read": "reading", "study": "study", "watch": "keeping watch", "meditate": "meditation", "alchemy": "making pills", "gather": "gathering", "write": "writing", "tend": "tending the sick", "visit": "visits"}

func call_button(d: Dictionary) -> Control:
	var b := h.btn("", func() -> void: start(d), true)
	h.live(b, "text", func() -> String: return Might.problem(g, d) if Might.problem(g, d) else ("Call it down" if Might.risk(d) == 0 else "Force it: %d%% it turns on them" % Might.risk(d)))
	h.live(b, "disabled", func() -> bool: return Might.problem(g, d) != "")
	return b

# --- calling it ---

func start(d: Dictionary) -> void:
	if Might.problem(g, d): return
	var danger := Might.risk(d)
	if danger:
		h._confirm("Force it?", "It has gathered only %d%%. In %d of a hundred cases it turns on %s: seven tenths of their health, some Qi, and perhaps a lasting scar." % [int(d.might.charge), danger, Lives.short(d)], "Force it", func() -> void: _aim(d), "Wait")
		return
	_aim(d)

func _aim(d: Dictionary) -> void:
	var x: Dictionary = Might.LIST[d.might.k]
	match x.aim:
		"none": _cast(d, {})
		"dead":
			var v := h._modal("Whom shall they call back?", "It costs %s %d years of life, and all the Qi they have gathered in this stage." % [Lives.short(d), x.by])
			for t: Dictionary in Might.dead(g): v.add_child(h._card(h.row([Portrait.make(t.person, 56), h.col([h.lab(t.name, 18, Look.TEXT, true), h.lab(t.title, 16, Look.MUTED)], 0)]), func() -> void:
				h.close_modal()
				_cast(d, {"id": t.id})))
			v.add_child(h.btn("Let them rest", h.close_modal))
		_:
			h.spell.wait_for({"id": d.id, "k": d.might.k, "might": true}, x, d, "Tap a cliff." if x.aim == "rock" else "Tap an enemy.", Might.does(d, d.might.k))
			h.main.valley.marks = [] if x.aim == "rock" else g.enemies.filter(func(e: Dictionary) -> bool: return Might.aim_problem(g, d, {"id": e.id}) == "").map(func(e: Dictionary) -> Vector2: return e.pos)

## A finger has come down while one is being aimed.
func fall(d: Dictionary, at: Vector2) -> void:
	var aim := {"pos": at}
	if Might.LIST[d.might.k].aim == "foe":
		aim = {}
		for up: float in [0.0, 1.0, 2.0]: if aim.is_empty(): aim = Spells.target(g, "bolt", at + Vector2(up - 0.5, up - 0.5))
	var no := Might.aim_problem(g, d, aim)
	if no:
		h.toast(no + ".", "bad")
		return
	h.cancel_place()
	_cast(d, aim)

func _cast(d: Dictionary, aim: Dictionary) -> void:
	var no := Might.aim_problem(g, d, aim)
	if no:
		h.toast(no + ".", "bad")
		return
	h.close_modal()
	h.close_sheet()
	Might.cast(g, d, aim)
	h.main.focus_on(aim.pos if aim.has("pos") else d.pos)
	h.main.save()

# --- in a battle ---

func sig() -> String:
	return str([Might.gathering(g) and Might.left(g), Person.folk(g).map(func(d: Dictionary) -> Array: return [int(Might.of(d).get("charge", 0.0) / 5), Might.problem(g, d) == ""] if Might.of(d) else [])])

## What is coming, and who of ours could answer.
func bar() -> Control:
	var out := []
	var foe := Might.gathering(g)
	if foe: out.append(h.lab("Their captain gathers a great power: %s. %d breaths." % [Zh.of(Might.LIST[g.might.foe.k].name), Might.left(g)], 18, Look.tone("bad"), true))
	return h.col(out, 6) if out else null

func seals() -> Array:
	var out := []
	var foe := Might.gathering(g)
	for d: Dictionary in g.disciples:
		if Might.of(d).is_empty() or not Might.LIST[d.might.k].war or Might.problem(g, d): continue
		var x: Dictionary = Might.LIST[d.might.k]
		var risk := Might.risk(d)
		out.append(PowerSeal.make(h.battle, "might%d" % d.id, {"pic": PowerSeal.face(d), "face": true, "glyph": x.han.left(1), "rim": Look.EL[x.el], "on": foe, "full": func() -> float: return d.might.charge / Might.FULL, "careful": risk > 0,
			"badge": "%d%%" % Might.odds(g, d) if foe else "", "name": "%s: %s" % [Lives.short(d), x.name], "does": "Danger %d%%" % risk if risk else Might.does(d, d.might.k), "act": func() -> void: start(d)}))
	return out

# --- the page about all of them ---

func show() -> void:
	h.close_modal()
	h._open_sheet("mights", "Great powers 大神通", func() -> String: return str([Might.holders(g).map(func(d: Dictionary) -> String: return d.might.k), int(g.time / Data.HOUR)]), _body)

func _body() -> void:
	var them := Might.holders(g)
	h.hint("might", "From Foundation on, something may wake in somebody: after a breakthrough, a wound that nearly killed them, or an old burden put down. It takes one shape for good, and no two of us can have the same. A house of this size has room for a few. Whoever will not wait until it has gathered can force it, and may pay for that.")
	h.body.add_child(h.lab("%d of %d have woken in this house" % [them.size(), maxi(them.size(), Might.most(g))], 17, Look.GOLD, true))
	for d: Dictionary in them:
		var x: Dictionary = Might.LIST[d.might.k]
		h.body.add_child(h._card(h.row([Portrait.make(d, 56), h.col([h.lab("%s: %s" % [d.name, Zh.of(x.name)], 18, Look.EL[x.el].lightened(0.15), true), h.lab(Might.does(d, d.might.k) + ".", 16, Look.MUTED), h.row([h.lab("Gathered", 16, Look.MUTED, false, false), h.bar(func() -> float: return d.might.charge / Might.FULL, Look.GOLD, 10)])], 2)]), func() -> void: h._to("person:%d" % d.id)))
	if them.is_empty(): h.body.add_child(h.lab("Nobody yet. It wants somebody at Foundation, and something they have lived through.", 16, Look.MUTED))
	for war: bool in [true, false]:
		h.body.add_child(h.section("Used in a fight" if war else "For the days between"))
		for k: String in Might.LIST:
			var x: Dictionary = Might.LIST[k]
			if x.war != war or them.any(func(d: Dictionary) -> bool: return d.might.k == k): continue
			h.body.add_child(h.col([h.lab("%s %s" % [Zh.of(x.name), x.han] if not Zh.on else x.han, 18, Look.EL[x.el], true), h.lab((x.does % x.by if "%d" in x.does else x.does) + ".", 16, Look.MUTED)], 0))
	h.body.add_child(h.section("One element after another 相生相克"))
	h.body.add_child(h.lab("The element of a spell clings to whoever it strikes for %d breaths. A spell of the element it feeds burns it up: it strikes far harder, and everyone beside them too. A spell of the element that beats it breaks it, and they stand still. Metal is lightning, fire is flame, earth is standing still." % Spells.WET, 16))
	if g.might.casts: h.body.add_child(h.lab("Called down %d times so far." % g.might.casts, 16, Look.MUTED))
