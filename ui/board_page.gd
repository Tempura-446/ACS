class_name BoardPage
extends RefCounted
## The mission board: what is posted, writing a new paper, and asking one person to their face.

var h: Hud
var g: Dictionary:
	get: return h.g
var draft := {"kind": "gather", "what": "wood", "n": 20, "pay": 2, "item": {}}
var who := -1  ## the person being asked, or -1 when writing for the board
const PICK := {"res": "What", "pill": "Which pill", "slot": "What to make", "person": "Who", "site": "Where"}

var tab := "Missions"

func show(at := "") -> void:
	if at: tab = at
	elif h._toggle("board"): return
	h._open_sheet("board", "Missions", func() -> String: return str([g.board.map(func(m: Dictionary) -> Array: return [m.id, m.taken, m.have]), g.rules, int(g.time / Data.DAY), tab, h.halls.sig()]), func() -> void:
		h.body.add_child(h.tabs(["Missions", "Posts", "Halls", "Orders"], tab, func(t: String) -> void: tab = t))
		if tab != "Missions":
			{"Posts": h.halls.posts, "Halls": h.halls.halls, "Orders": h.halls.orders}[tab].call()
			return
		var b := h.btn("Write a mission", func() -> void: compose(-1), true)
		h.body.add_child(b)
		if g.board.is_empty(): h.body.add_child(h.lab("The board is bare. Papers you write go up here, and disciples pin their own, paid from their own purses.", 17, Look.MUTED))
		var mine: Array = g.board.duplicate()
		mine.sort_custom(func(a: Dictionary, b2: Dictionary) -> bool: return int(a.official) > int(b2.official))
		for m: Dictionary in mine: h.body.add_child(_paper(m))
		h.body.add_child(h.section("House rules"))
		for r: Array in [["roam", "Free roads", "Disciples may leave on journeys of their own"], ["elders", "Elders' seal", "Core disciples and elders may post missions paid from the stores"], ["borrow", "Open armoury", "Those without gear may borrow what is in the stores"], ["shop", "Sect shop", "Disciples may buy gear from the stores with their wages"]]:
			h.body.add_child(h.row([h.col([h.lab(r[1], 17, Look.TEXT, true), h.lab(r[2], 16, Look.MUTED)], 0), h.chip("On" if g.rules[r[0]] else "Off", g.rules[r[0]], func() -> void: g.rules[r[0]] = not g.rules[r[0]])])))

func _paper(m: Dictionary) -> Control:
	var d := Person.any(g, m.taken)
	var state := "Open, %d days left" % maxi(1, ceili((m.until - g.time) / float(Data.DAY)))
	if d: state = "%s is on it" % Lives.short(d)
	var c := h.col([h.lab(Board.text(g, m), 18, Look.TEXT, true),
		h.row([h.lab("%s pays %s" % [Board.poster(g, m), Board.pay_text(m).to_lower()] if m.pay or m.item else "%s asks a favour" % Board.poster(g, m), 16, Look.GOLD if m.official else Look.MUTED), h.lab(state, 16, Look.tone("good") if d else Look.MUTED, false, false)])], 2)
	if m.kind == "gather" and m.official: c.add_child(h.lab(_gain(m), 16, Look.MUTED))
	if d and m.n > 1: c.add_child(h.bar(func() -> float: return m.have / float(m.n), Look.GOLD, 6))
	if not m.official: return _frame(c)
	c.add_child(h.row([h.btn("Take it down", func() -> void: Board.remove(g, m))]))
	return _frame(c)

## Who ends up with what: the finds are the sect's, the reward is theirs.
func _gain(m: Dictionary) -> String:
	return "Everything they find goes into our stores: +%d %s." % [m.n, Data.RES_NAME[m.what].to_lower()]

func _frame(c: Control) -> Control:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Look.box(Look.RAISED, 6, 10, Look.LINE, 1))
	p.add_child(c)
	return p

# --- writing one ---

## Kinds that make sense right now.
func _kinds() -> Array:
	var has := func(type: String) -> bool: return g.rooms.any(func(r: Dictionary) -> bool: return r.type == type and r.done)
	return Board.KINDS.keys().filter(func(k: String) -> bool:
		match k:
			"brew": return has.call("alchemy")
			"craft": return has.call("forge") or has.call("loom")
			"train": return has.call("yard")
			"study": return has.call("library")
			"journey", "hold", "rescue": return not _choices(k).is_empty()
		return true)

## What the paper's blank can be filled with: [value, label].
func _choices(kind: String) -> Array:
	match Board.KINDS[kind].ask:
		"res": return ["wood", "stone", "spirit", "ore", "herbs"].map(func(r: String) -> Array: return [r, Data.RES_NAME[r]])
		"pill": return Data.PILLS.keys().map(func(p: String) -> Array: return [p, Data.PILLS[p].name])
		"slot": return Data.CRAFT.keys().filter(func(s: String) -> bool: return g.rooms.any(func(r: Dictionary) -> bool: return r.type == Data.CRAFT[s].room and r.done)).map(func(s: String) -> Array: return [s, Data.CRAFT[s].name])
		"person": return g.disciples.filter(func(d: Dictionary) -> bool: return d.id != who).map(func(d: Dictionary) -> Array: return [d.id, Lives.short(d)])
		"site":
			if not Region.open(g): return []
			var out := []
			for s: Dictionary in g.region.sites:
				if kind == "hold" and not (s.owner == "us" and s.threat): continue
				if kind == "rescue" and Region.stranded(g, s.id).is_empty(): continue
				if kind == "journey" and (s.ready > g.time or not s.known): continue
				out.append([s.id, s.name])
			if kind == "journey":
				var dark: Array = g.region.sites.filter(func(s: Dictionary) -> bool: return not s.known)
				dark.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Region.hours(a) < Region.hours(b))
				if dark: out.append([dark[0].id, "Into the mist"])
			return out
	return []

func _set_kind(k: String) -> void:
	draft.kind = k
	draft.n = Board.KINDS[k].n
	var c := _choices(k)
	draft.what = c[0][0] if c else ""

func compose(person: int, kind := "") -> void:
	who = person
	if kind or not _kinds().has(draft.kind): _set_kind(kind if kind else "watch")
	elif _choices(draft.kind) and not _choices(draft.kind).any(func(c: Array) -> bool: return c[0] is int == draft.what is int and str(c[0]) == str(draft.what)): _set_kind(draft.kind)
	draft.item = {}
	var d := Person.find(g, who)
	h._open_sheet("compose", "A task for %s" % Lives.short(d) if d else "Write a mission", func() -> String: return str([draft, who, g.disciples.size(), int(g.time / 100), g.stock.spirit]), _compose_body)

func _paper_now() -> Dictionary:
	var m := Board.make(g, Board.BOSS, draft.kind, draft.what, draft.n, draft.pay)
	m.item = draft.item
	if draft.kind == "rescue":
		var t := Region.stranded(g, draft.what)
		if t:
			m.note = Region.names(t.party)
			m.who = t.party[0].id
			m.until = t.at
	return m

func _compose_body() -> void:
	var body := h.body
	var kinds := []
	for k: String in _kinds(): kinds.append(h.chip(Board.KINDS[k].name, draft.kind == k, func() -> void: _set_kind(k)))
	body.add_child(h.flow(kinds))
	var ask: String = Board.KINDS[draft.kind].ask
	if ask:
		# Whoever or whatever was chosen may be gone by now, or the first choice may only just have come.
		var can := _choices(draft.kind)
		if can and not can.any(func(c: Array) -> bool: return is_same(c[0], draft.what)): draft.what = can[0][0]
		var picks := []
		for c: Array in _choices(draft.kind): picks.append(h.chip(c[1], str(c[0]) == str(draft.what), func() -> void:
			draft.what = c[0]
			if ask == "res": draft.n = 6 if c[0] in ["spirit", "ore"] else 20))
		body.add_child(h.section(PICK[ask]))
		body.add_child(h.flow(picks) if picks else h.lab("Nothing to choose from right now.", 16, Look.MUTED))
	if Board.KINDS[draft.kind].text.contains("%d") and (ask != "site"):
		draft.n = maxi(1, draft.n)
		body.add_child(h._stepper("", "How much" if ask in ["res", "pill", "slot"] else ("Hours" if ask == "" else "Times"), "", draft, "n", Board.KINDS[draft.kind].step, 100 if ask == "res" else 24))
	if draft.kind == "gather": body.add_child(h.lab("%s One person needs about %d days." % [_gain(draft), Board.days("gather", draft.what, draft.n)], 16, Look.MUTED))
	body.add_child(h._stepper("spirit", "Reward", "", draft, "pay", 1, 40))
	if g.vault:
		body.add_child(h.lab("Or add something from the stores:", 16, Look.MUTED))
		var things := []
		for it: Dictionary in g.vault.slice(0, 8):
			var c := h.chip(it.name, draft.item == it, func() -> void: draft.item = {} if draft.item == it else it)
			c.add_theme_color_override("font_color", Look.TIER[it.tier])
			things.append(c)
		body.add_child(h.flow(things))
	var m := _paper_now()
	if ask and _choices(draft.kind).is_empty(): return
	body.add_child(h.section(Board.text(g, m)))
	if who < 0:
		var poor: bool = g.stock.spirit < draft.pay
		var pin := h.btn("Pin it to the board" if not poor else "Not enough spirit stones", func() -> void:
			if Board.post(g, _paper_now()):
				h.main.sfx.play("good")
				h.close_sheet()
				show("Missions"), true)
		pin.disabled = poor
		body.add_child(pin)
		body.add_child(h.lab("Whoever likes the work and the pay will take it. Or ask one of them now:", 16, Look.MUTED))
	var them: Array = g.disciples.filter(func(d: Dictionary) -> bool: return who < 0 or d.id == who).map(func(d: Dictionary) -> Array:
		var not_now := Board.problem(g, d, m)
		return [d, not_now, -1 if not_now else Board.odds(g, d, m, true)])
	them.sort_custom(func(a: Array, b: Array) -> bool: return a[2] > b[2])
	for one: Control in h.few("ask", them, func(x: Array) -> Control:
		var d: Dictionary = x[0]
		var no: String = x[1]
		var c := h._card(h.row([Portrait.make(d, 44), h.col([h.lab(d.name, 18, Look.TEXT, true), h.lab(no if no else Brain.describe(d, g), 16, Look.MUTED)], 0),
			h.lab("" if no else "%d%% yes" % x[2], 17, Look.GOLD, true, false)], 10), func() -> void: if not no: ask_dialog(d))
		if no: c.modulate.a = 0.55
		return c): body.add_child(one)

# --- to their face ---

func ask_dialog(d: Dictionary) -> void:
	var m := _paper_now()
	var why := Board.reasons(g, d, m, true)
	why.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
	var v := h._modal("Ask %s" % Lives.short(d), "%s. Reward: %s." % [Board.text(g, m), Board.pay_text(m).to_lower()], true)
	v.add_child(h.row([Portrait.make(d, 72), h.reasons(why)], 12))
	v.add_child(h.btn("Ask, %d%% likely to agree" % Board.odds(g, d, m, true), func() -> void: _ask(d, false), true))
	v.add_child(h.btn("Not now", h.close_modal))

func _ask(d: Dictionary, insist: bool) -> void:
	var m := _paper_now()
	if not Board.post(g, m):
		h.close_modal()
		h.toast("Not enough spirit stones for that reward", "bad")
		return
	var a := Board.order(g, d, m, insist)
	if not a.yes: Board.remove(g, m)
	h.main.sfx.play("good" if a.yes else "tap")
	var v := h._modal("%s agrees" % Lives.short(d) if a.yes else "%s refuses" % Lives.short(d), "", true)
	var said := h.lab("\u201c%s\u201d" % a.line, 19)
	v.add_child(h.row([Portrait.make(d, 92), said], 12))
	h.main.voice.answer(d, "asks: %s" % Board.text(g, m).to_lower(), a.line, func(words: String) -> void: if is_instance_valid(said): said.text = "\u201c%s\u201d" % words)
	if a.yes:
		v.add_child(h.btn("Good", func() -> void:
			h.close_modal()
			h.close_sheet(), true))
		h.main.save()
		return
	v.add_child(h.btn("Offer 3 more spirit stones", func() -> void:
		draft.pay += 3
		_ask(d, false), true))
	v.add_child(h.btn("Insist: likelier, but costs 7 loyalty", func() -> void: _ask(d, true)))
	v.add_child(h.btn("Let it go", h.close_modal))
