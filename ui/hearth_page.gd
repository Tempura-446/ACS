class_name HearthPage
extends RefCounted
## The townspeople 众生: the families who come up our road, how they live, what they remember, and how their towns are doing.

var h: Hud
var g: Dictionary:
	get: return h.g
var _tab := "Families"
var _all := false

func show(tab := "") -> void:
	h.close_modal()
	h._tall = true
	if tab: _tab = tab
	h._open_sheet("hearth", "Townspeople 众生", _sig, _body)

func _sig() -> String:
	if not Hearth.on(g): return "none"
	return str([_tab, _all, int(g.time / Data.DAY), g.folks.homes.map(func(o: Dictionary) -> Array: return [o.id, o.seen > 0, Hearth.lives(o), int(o.regard / 5), o.shop]), g.folks.asked.size(), g.folks.built.size()])

func _body() -> void:
	if not Hearth.open(g):
		h.body.add_child(h.lab("Nobody has come up our road yet. Open a market street, and people from the villages will come to buy.", 17, Look.MUTED))
		h.body.add_child(h.btn("Market street", func() -> void: h.mart.show(), true))
		return
	h.body.add_child(h.tabs(["Families", "Towns"], _tab, func(k: String) -> void:
		_tab = k
		h._rebuild(_sig())))
	if _tab == "Towns": _towns()
	else: _families()

# --- families ---

func _families() -> void:
	h.hint("hearth", "These people have homes, children and debts. They remember how they were treated here, and so will their children.")
	var short: Array = g.folks.asked.keys().filter(func(k: String) -> bool: return not Mart.has(g, [k]))
	short.sort_custom(func(a: String, b: String) -> bool: return g.folks.asked[a] > g.folks.asked[b])
	if short:
		h.body.add_child(h.section("They asked, and nobody sells it"))
		h.body.add_child(h.flow(short.slice(0, 5).map(func(k: String) -> Control: return h.row([MartPage.seal(k, 32), h.lab(MartLore.TRADES[k].name, 16, Look.MUTED, true, false)], 6))))
	var all := Hearth.known(g)
	var need := all.filter(func(o: Dictionary) -> bool: return Hearth.lives(o) >= 3)
	if need:
		h.body.add_child(h.section("They are not well"))
		for o: Dictionary in need.slice(0, 4): _card(o)
	var rest := all.filter(func(o: Dictionary) -> bool: return o not in need.slice(0, 4))
	if rest:
		h.body.add_child(h.section("People we know"))
		for o: Dictionary in (rest if _all else rest.slice(0, 8)): _card(o)
	if rest.size() > 8: h.body.add_child(h.btn("Fewer" if _all else "All %d families" % rest.size(), func() -> void:
		_all = not _all
		h._rebuild(_sig())))

func _tone(o: Dictionary) -> Color: return Look.MALACHITE if o.regard >= 25 else (Look.CINNABAR if o.regard < -10 else Look.MUTED)

func _card(o: Dictionary) -> void:
	h.body.add_child(h._card(h.row([Portrait.make(o.who, 48), h.col([h.lab(o.who.name, 17, Look.TEXT, true), h.lab(Hearth.work_text(g, o), 16, Look.MUTED), h.lab("%s. %s." % [Hearth.lives_text(o), Hearth.regard_text(o.regard)], 16, _tone(o))], 0)], 10), func() -> void: open(o.id)))

## One family.
func open(id: int) -> void:
	var o := Hearth.home(g, id)
	if o.is_empty(): return
	var v := h._modal("The %s family" % o.fam, "", true)
	v.add_child(h.row([Portrait.make(o.who, 72), h.col([h.lab(o.who.name, 18, Look.TEXT, true), h.lab(Hearth.work_text(g, o), 16), h.lab("%d years old" % Lives.age(g, o.who), 16, Look.MUTED), h.lab(Hearth.lives_text(o) + ".", 16, Look.GOLD), h.lab(Hearth.regard_text(o.regard) + ".", 16, _tone(o))], 1)], 12))
	if Below.lives(o) and Below.stands(g):
		var x := Below.house_of(g, o)
		if x: v.add_child(h.flow([h.lab("Burnt down" if x.ash else BelowLore.HOUSES[x.tier], 16, Look.CINNABAR if x.ash else Look.GOLD, true, false), h.lab(Below.glad_text(o.glad) + ".", 16, Look.TEXT, true, false)]))
	if o.wish: v.add_child(h.lab("Looks for this in our street: %s" % MartLore.TRADES[o.wish.k].name, 16, Look.GOLD if Mart.has(g, [o.wish.k]) else Look.CINNABAR))
	if o.kin:
		v.add_child(h.section("The house"))
		for k: Dictionary in o.kin: v.add_child(_kin(o, k))
	var why := Hearth.fortune(g, o)
	if why:
		v.add_child(h.section("How it goes with them"))
		for x: Array in why: v.add_child(h.lab(x[0], 16, Look.MALACHITE if x[1] > 0 else Look.CINNABAR))
	if Below.lives(o) and Below.stands(g):
		v.add_child(h.section("What they think of the town"))
		for x: Array in Below.feels(g, o): v.add_child(h.lab(x[0], 16, Look.MALACHITE if x[1] > 0 else Look.CINNABAR))
	if o.mem:
		v.add_child(h.section("What they remember"))
		for m: Array in o.mem: v.add_child(h.row([h.lab("Day %d" % (int(m[0] / Data.DAY) + 1), 16, Look.GOLD, true, false), h.lab(m[1], 16, Look.TEXT if m[2] >= 0 else Look.CINNABAR)], 10))
	var no := Hearth.send_problem(g, o)
	var b := h.btn("Send them a sack of rice, %s" % Sim.cost_text(Hearth.GIFT) if not no else no, func() -> void:
		if Hearth.send(g, o):
			h.main.sfx.play("good")
			h.main.save()
			open(id), true)
	b.disabled = no != ""
	v.add_child(b)
	v.add_child(h.btn("Close", h.close_modal))

func _kin(o: Dictionary, k: Dictionary) -> Control:
	var where := ""
	if k.at == "gone": where = "Far away"
	elif k.at == "own": where = "Has moved out"
	elif k.at == "us": where = "Lives with us"
	var line := h.row([h.lab(k.name, 17, Look.TEXT, true), h.lab("%s, %d years old" % [HearthLore.KIN[k.r], Hearth.age(g, k)], 16, Look.MUTED, true, false), h.lab(where, 16, Look.GOLD, true, false)], 10)
	if k.at == "us":
		for d: Dictionary in Hearth.ours(g, o): if Lives.short(d) == k.name: return h._card(line, func() -> void:
			h.close_modal()
			h.open_disciple(d.id))
	return line

# --- towns ---

func _towns() -> void:
	h.hint("hearth_towns", "A town that is fed grows, buys more, and sends more people up our road. A hungry one empties.")
	var all: Array = Trade.towns(g).filter(func(s: Dictionary) -> bool: return s.known)
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return absf(Hearth.grown(g, a) - 1.0) + (9.0 if a.id in g.folks.built else 0.0) > absf(Hearth.grown(g, b) - 1.0) + (9.0 if b.id in g.folks.built else 0.0))
	for s: Dictionary in all.slice(0, 14):
		var v := Hearth.grown(g, s)
		h.body.add_child(h._card(h.row([h.col([h.lab(s.name, 17, Look.TEXT, true), h.lab(("It stands on our road. " if s.id in g.folks.built else "") + Hearth.grows_text(v) + ".", 16, Look.MALACHITE if v >= 1.1 else (Look.CINNABAR if v < 0.92 else Look.MUTED))], 0), h.lab("%d people" % roundi(Hearth.souls_of(g, s).souls), 17, Look.GOLD, true, false)], 10), func() -> void: town(s)))

func town(s: Dictionary) -> void:
	var v := h._modal(s.name, "", true)
	v.add_child(h.lab("%d people. %s." % [roundi(Hearth.souls_of(g, s).souls), Hearth.grows_text(Hearth.grown(g, s))], 17))
	var why := Hearth.pulls(g, s)
	if why:
		v.add_child(h.section("Why people come and go"))
		for x: Array in why: v.add_child(h.lab(x[0], 16, Look.MALACHITE if x[1] > 0 else Look.CINNABAR))
	var them := Hearth.known(g).filter(func(o: Dictionary) -> bool: return o.site == s.id)
	if them:
		v.add_child(h.section("People we know there"))
		for o: Dictionary in them: v.add_child(h._card(h.row([Portrait.make(o.who, 40), h.lab(o.who.name, 17, Look.TEXT, true), h.lab(HearthLore.WORK[o.work].name, 16, Look.MUTED, true, false)], 10), func() -> void: open(o.id)))
	if Trade.open(g): v.add_child(h.btn("What things cost there", func() -> void: h.trade.town(s)))
	v.add_child(h.btn("Close", h.close_modal))
