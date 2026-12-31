class_name BelowPage
extends RefCounted
## The town at our feet 山下镇: how it does, what it needs, who lives there, and what we have told them.

const TABS := ["Town", "Houses", "Decisions"]

var h: Hud
var g: Dictionary:
	get: return h.g
var _tab := "Town"

func show(tab := "") -> void:
	h.close_modal()
	h._tall = true
	if tab: _tab = tab
	h._open_sheet("below", "The town below 山下镇", _sig, _body)

func _sig() -> String:
	if not Below.on(g): return "none"
	if not Below.stands(g): return str([g.below.state, g.below.fields.size()])
	var b: Dictionary = g.below
	return str([_tab, int(g.time / Data.DAY), b.name, b.rent, b.gate, b.stance, b.need.values(), b.keeper, b.fields.size(), b.houses.map(func(x: Dictionary) -> Array: return [x.id, x.tier, x.ash, Below.built(g, x)]), int(g.stock.wood / 5), int(g.stock.stone / 5)])

func _again() -> void:
	h.main.sfx.play("tap")
	h.main.save()
	h._rebuild(_sig())

func _body() -> void:
	if Below.on(g) and g.below.state == 1:
		_waiting()
		return
	if not Below.stands(g):
		h.body.add_child(h.lab("Nobody lives at the foot of the mountain. When people like us well enough, one of them will come and ask.", 17, Look.MUTED))
		h.body.add_child(h.btn("What people say about us", func() -> void: h.me.show(), true))
		return
	h.body.add_child(h.tabs(TABS, _tab, func(t: String) -> void:
		_tab = t
		h.main.sfx.play("tap")
		h._rebuild(_sig())))
	match _tab:
		"Town": _town()
		"Houses": _houses()
		"Decisions": _orders()

func _waiting() -> void:
	var o := Hearth.home(g, g.below.get("first", -1))
	h.body.add_child(h.lab("The %s family is sitting on its cart and waiting to be told where to build." % o.fam if o else "Somebody is waiting to be told where to build.", 18))
	h.body.add_child(h.lab("The town will stand on the land you choose, outside the walls. Leave yourself room to grow.", 16, Look.MUTED))
	h.body.add_child(_choose())
	var s := Below.suggest(g)
	if s.has_area(): h.body.add_child(h.btn("Let them choose", func() -> void: _mark(s)))
	h.body.add_child(h.lab("If nobody says anything for three days, they will find a place themselves.", 16, Look.MUTED))

func _choose() -> Button: return h.btn("Show them the land", func() -> void:
	var s := Below.suggest(g)
	h.start_paint("town")
	if s.has_area():
		h.main.focus_on(Vector2(s.get_center()), true)
		h.main._plan(s.position + Below.FIELD / 2)
		h.paint_note(), true)

func _mark(s: Rect2i) -> void:
	if not Below.mark(g, s): return
	h.main.sfx.play("build")
	h.main.valley._slow = 0
	h.main.save()
	h.close_sheet()
	h.main.focus_on(Vector2(s.get_center()), true)

# --- the town ---

func _town() -> void:
	h.hint("below", "The town looks after itself. What there is of wells and schools decides who comes and who stays.")
	var n := Below.homes(g).size()
	var v := Below.glad(g)
	h.body.add_child(h.flow([h.lab(g.below.name, 21, Look.GOLD, true, false), h.lab(Below.size_text(g), 16, Look.MUTED, true, false)]))
	h.body.add_child(h.lab("%d houses, %d people." % [n, Below.souls(g)], 17))
	h.body.add_child(h.bar(func() -> float: return Below.glad(g) / 100.0, Look.MALACHITE if v >= 45 else Look.CINNABAR, 10))
	h.body.add_child(h.lab(Below.glad_text(v) + ".", 16))
	h.body.add_child(h.flow([h.btn("Go there", func() -> void:
			h.close_sheet()
			h.main.focus_on(Vector2((g.below.fields[0] as Rect2i).get_center()), true)), h.btn("Why people settle here, and why not", _why)]))
	h.body.add_child(h.section("What they need"))
	for k: String in BelowLore.NEEDS: h.body.add_child(_need(k))
	h.body.add_child(h.section("What comes of it, each day"))
	var rent := Below.rent(g)
	h.body.add_child(h.lab("Rent: %.1f spirit stones" % rent if rent > 0 else "They pay no rent just now.", 16))
	if Below.upkeep(g) > 0: h.body.add_child(h.lab("The school, the clinic and the watch cost us %.1f spirit stones" % Below.upkeep(g), 16))
	var got := Below.brings(g)
	for res: String in got: h.body.add_child(h.lab("%s: %.1f" % [Data.RES_NAME[res], got[res]], 16))
	if Below.hands(g): h.body.add_child(h.lab("%d of them help whenever we build something" % Below.hands(g), 16))
	if Below.customers(g) and g.has("mart"): h.body.add_child(h.lab("They buy in our market street", 16))
	if g.below.dead:
		h.body.add_child(h.section("The stone beside the well"))
		for x: Dictionary in g.below.dead.slice(0, 12): h.body.add_child(h.row([h.lab("Day %d" % (int(x.t / Data.DAY) + 1), 16, Look.GOLD, true, false), h.lab(x.name, 16)], 10))

func _need(k: String) -> Control:
	var n: Dictionary = BelowLore.NEEDS[k]
	var have := Below.enough(g, k)
	var x := Below.need_house(g, k)
	var state := "Not here yet"
	if x and not Below.built(g, x): state = "Being built"
	elif have == 1: state = "Enough for %d houses" % Below.COVER[g.below.need[k]]
	elif have == 0: state = "Too small for the town"
	return h._card(h.row([SignSeal.make(n.seal, ["water", "wood", "wood", "fire", "earth"][BelowLore.NEEDS.keys().find(k)], 44, have >= 0), h.col([h.lab(n.name, 17, Look.TEXT, true), h.lab(state, 16, Look.MALACHITE if have == 1 else (Look.GOLD if x else Look.CINNABAR))], 0)], 10), need.bind(k))

func need(k: String) -> void:
	var n: Dictionary = BelowLore.NEEDS[k]
	var v := h._modal(n.name, n.text, true, true)
	var no := Below.need_problem(g, k)
	if g.below.need[k] < Below.COVER.size() - 1:
		v.add_child(h.lab("That would be enough for %d houses." % Below.COVER[g.below.need[k] + 1], 16))
		if n.keep > 0: v.add_child(h.lab("It costs %.1f spirit stones a day to keep." % (n.keep * (g.below.need[k] + 1)), 16, Look.MUTED))
	var b := h.btn(("Build it, %s" if g.below.need[k] == 0 else "Make it larger, %s") % Sim.cost_text(Below.need_cost(g, k)) if not no else no, func() -> void:
		if Below.provide(g, k):
			h.close_modal()
			h.main.sfx.play("build")
			h.main.valley._slow = 0
			_again(), true)
	b.disabled = no != ""
	v.add_child(b)
	if Below.SKILL.has(k) and Below.works(g, k):
		var d := Below.keeper(g, k)
		if d: v.add_child(h._card(h.row([Portrait.make(d, 48), h.col([h.lab(d.name, 17, Look.TEXT, true), h.lab("Goes down every morning, and comes back tired", 16, Look.MUTED)], 0)], 10), _pick.bind(k)))
		else: v.add_child(h.btn("Send one of ours down every morning", _pick.bind(k)))
	v.add_child(h.btn("Close", h.close_modal))

func _pick(k: String) -> void:
	var skill: String = Below.SKILL[k]
	var v := h._modal("Who goes down?", "The town will be glad of it, and they will learn something. It is tiring.", true)
	var all := Below.can_keep(g)
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.skills[skill] > b.skills[skill])
	for d: Dictionary in all.slice(0, 8):
		v.add_child(h._card(h.row([Portrait.make(d, 48), h.col([h.lab(d.name, 17, Look.TEXT, true), h.lab(("Talk %d" if k == "school" else ("Healing %d" if k == "clinic" else "Combat %d")) % d.skills[skill], 16, Look.MUTED)], 0)], 10), _named.bind(k, d.id)))
	if Below.keeper(g, k): v.add_child(h.btn("Nobody", _named.bind(k, -1)))
	v.add_child(h.btn("Close", h.close_modal))

func _named(k: String, id: int) -> void:
	Below.name_keeper(g, k, id)
	h.close_modal()
	h.main.sfx.play("good")
	_again()

func _why() -> void:
	var v := h._modal("Why people settle here, and why not", "", true)
	v.add_child(h.reasons(Below.appeal(g)))
	v.add_child(h.lab("Somebody moves in on %d days of a hundred." % (Below.chance(g) if g.below.gate != "none" else 0), 16, Look.MUTED))
	v.add_child(h.btn("Close", h.close_modal))

# --- houses ---

func _houses() -> void:
	h.hint("below_houses", "They build their houses themselves, and better ones when they can afford it and like it here.")
	var all := Below.homes(g)
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.tier > b.tier if a.tier != b.tier else a.id < b.id)
	for x: Dictionary in all:
		var o := Below.family(g, x)
		if o.is_empty(): continue
		var state: String = "Burnt down" if x.ash else ("Being built" if not Below.built(g, x) else BelowLore.HOUSES[x.tier])
		h.body.add_child(h._card(h.row([Portrait.make(o.who, 44), h.col([h.lab("The %s family" % o.fam, 17, Look.TEXT, true), h.flow([h.lab(HearthLore.WORK[o.work].name, 16, Look.MUTED, true, false), h.lab(state, 16, Look.CINNABAR if x.ash else Look.GOLD, true, false)]),
			h.lab(Below.glad_text(o.glad) + ".", 16, Look.MALACHITE if o.glad >= 55 else (Look.MUTED if o.glad >= 40 else Look.CINNABAR))], 0)], 10), func() -> void: h.hearth.open(o.id)))

# --- orders ---

func _chips(names: Array, at: int, set_: Callable) -> Control: return h.flow(range(names.size()).map(func(i: int) -> Button: return h.chip(names[i], at == i, func() -> void:
	set_.call(i)
	_again())))

func _orders() -> void:
	var b: Dictionary = g.below
	h.body.add_child(h.section("When raiders come"))
	h.body.add_child(_chips(BelowLore.STANCE.values(), BelowLore.STANCE.keys().find(b.stance), func(i: int) -> void:
		b.stance = BelowLore.STANCE.keys()[i]
		b.last = ""))
	h.body.add_child(h.lab({"ask": "They will come up and ask. If nobody answers, they come in.", "in": "Everybody is safe, and has to be fed. Their houses stand empty.", "hold": "We leave our walls behind and fight below. Few houses burn, if we win.", "shut": "Our walls hold. People die in front of them, and nobody down there will forget it."}[b.stance], 16, Look.MUTED))
	h.body.add_child(h.section("Rent"))
	h.body.add_child(_chips(BelowLore.RENT.map(func(x: Array) -> String: return x[0]), b.rent, func(i: int) -> void: b.rent = i))
	if g.time < b.free: h.body.add_child(h.lab("Nobody pays for another %d days. We gave our word." % ceili((b.free - g.time) / float(Data.DAY)), 16, Look.MUTED))
	h.body.add_child(h.section("Who may move in"))
	h.body.add_child(_chips(BelowLore.GATE.values(), BelowLore.GATE.keys().find(b.gate), func(i: int) -> void: b.gate = BelowLore.GATE.keys()[i]))
	h.body.add_child(h.section("Land and lanes"))
	var left := Below.room_left(g)
	h.body.add_child(h.lab("There is room for about %d more houses." % left if left else "There is no room for another house. Give them more land, or another lane.", 16, Look.MUTED if left else Look.CINNABAR))
	h.body.add_child(h.lab("A house stands wherever its door opens onto a lane. Pave more lanes, and they will build along them.", 16, Look.MUTED))
	var more := _choose()
	more.text = Zh.of("Give them more land")
	more.disabled = b.fields.size() >= Below.FIELDS
	h.body.add_child(h.flow([more, h.btn("Lay a lane", func() -> void:
		h.start_paint("gravel")
		h.main.focus_on(Vector2((b.fields[0] as Rect2i).get_center()), true))]))
	h.body.add_child(h.section("Its name"))
	h.body.add_child(h.flow([h.lab(b.name, 18, Look.GOLD, true, false), h.btn("Another name", func() -> void:
		Below.rename(g)
		_again())]))
