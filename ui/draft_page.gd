class_name DraftPage
extends RefCounted
## The drawing board 蓝图. Time stands still while one draws. Everything is laid out with the same gestures as real building, but it
## lands on the paper and costs nothing until the builders are told to begin.

var h: Hud
var on := false  ## the drawing board is out
var chosen := -1  ## the thing on the paper one has a finger on
var layer := ""
var _dust: Dictionary = {}  ## the tiles of the layer
var _dust_of := []
var g: Dictionary:
	get: return h.g

## The sect one draws in: as it will be while the board is out, and as it is otherwise.
func land() -> Dictionary: return Draft.seen(g) if on else g

func enter() -> void:
	if not Draft.open(g): return
	h.close_modal()
	h.close_sheet()
	h.cancel_place()
	Draft.forget()
	on = true
	chosen = -1
	h.main._zoom_to(0.45)
	bar()

func leave() -> void:
	on = false
	chosen = -1
	layer = ""
	h.cancel_place()

func _strip(parts: Array) -> void:
	h.nav.hide()
	h.place.show()
	for c in h.place.get_children():
		h.place.remove_child(c)
		c.queue_free()
	h.place.add_child(h.col(parts, 7))
	h._layout()

func dust() -> Dictionary:
	if not layer: return {}
	var key := [layer, Draft._rev, g.draft.at, g.edit_n, g.rooms.size()]
	if key != _dust_of:
		_dust_of = key
		_dust = DraftArt.layer(g, Draft.seen(g), layer)
	return _dust

static func name_of(it: Dictionary) -> String:
	match it.k:
		"court": return Zh.of(Precinct.KINDS[it.kind].name)
		"way": return "%s: %d steps long" % [Zh.of("Wall" if it.what == "wall" else Data.FLOORS[it.what].name), it.tiles.size()]
		"move": return "Move the %s" % Zh.of(Data.ROOMS[it.type].name)
	return Zh.of(Data.ROOMS[it.type].name)

func _change(a: float, b: float, less := false) -> Label:
	return h.lab("%d → %d" % [roundi(a), roundi(b)], 16, Look.MUTED if roundi(a) == roundi(b) else Look.tone("good" if (b > a) != less else "bad"), true, false)

func bar() -> void:
	if not on: return
	chosen = -1
	h.main.tool = ""
	h.main.valley.ghost = {}
	var list := Draft.items(g)
	var parts: Array = [h.row([h.title("The drawing 蓝图", 22), h.btn("Close", leave)])]
	if list.is_empty(): parts.append(h.lab("Time stands still. Draw what you like, it costs nothing. Tap a building to draw it somewhere else.", 16, Look.MUTED))
	else:
		var was := Draft.worth(g)
		var now := Draft.worth(Draft.seen(g))
		var lack := Draft.lacking(g)
		parts.append(h.flow([h.lab("Feng shui on average", 16, Look.MUTED, false, false), _change(was.luck, now.luck), h.lab("Bad neighbours", 16, Look.MUTED, false, false), _change(was.quarrels, now.quarrels, true)]))
		parts.append(h.lab(("Costs %s" % Sim.cost_text(Draft.cost(g)) if Draft.cost(g) else "Costs nothing but time") + (". Still missing: %s" % Sim.cost_text(lack) if lack else ""), 16, Look.GOLD))
	var back := h.btn("Undo", func() -> void:
		Draft.undo(g)
		bar())
	back.disabled = not Draft.can_undo(g)
	parts.append(h.flow([h.btn("Add a building", _buildings), h.btn("Add a court", _courts), h.btn("Draw a way", func() -> void: h.start_paint("gravel")), back]))
	var chips := []
	for k: String in DraftArt.LAYERS:
		var c := h.chip(DraftArt.LAYERS[k], layer == k, func() -> void:
			layer = "" if layer == k else k
			bar())
		c.add_theme_font_size_override("font_size", 15)
		chips.append(c)
	parts.append(h.flow(chips))
	var go := h.btn("Stop building" if g.draft.on else "Let them build", func() -> void:
		Draft.start(g, not g.draft.on)
		if g.draft.on or Draft.items(g).is_empty():
			h.toast("They begin with the first thing on the list.", "good")
			leave()
		else: bar(), true)
	go.disabled = list.is_empty()
	parts.append(h.flow([h.btn("Lay streets", streets), h.btn("Tidy up", _tidy), h.btn("Order and sheets", sheets), go]))
	_strip(parts)

func _buildings() -> void:
	h._open_sheet("draft_build", "Draw a building", func() -> String: return str(g.goal), func() -> void:
		for type: String in Data.ROOMS:
			if not Goals.unlocked(g, type) or type == "great" and Draft.seen(g).rooms.any(func(r: Dictionary) -> bool: return r.type == "great"): continue
			h.body.add_child(h._card(h.row([h.lab(Data.ROOMS[type].name, 18, Look.TEXT, true), h.cost_row(Sim.room_cost(type, "timber"))]), func() -> void: h.start_place(type))))

func _courts() -> void:
	h._open_sheet("draft_court", "Draw a court", func() -> String: return str(g.draft.kept.size()), func() -> void:
		for i: int in g.draft.kept.size():
			var k: Dictionary = g.draft.kept[i]
			h.body.add_child(h._card(h.col([h.lab("Pattern: %s, buildings: %d" % [Zh.of(Precinct.KINDS[k.kind].name), k.rooms.size()], 18, Look.GOLD, true), h.lab(", ".join(k.rooms.map(func(r: Dictionary) -> String: return Zh.of(Data.ROOMS[r.type].name))), 15, Look.MUTED)], 2), func() -> void: h.start_paint("kept_%d" % i)))
		for k: String in Precinct.KINDS:
			var x: Dictionary = Precinct.KINDS[k]
			h.body.add_child(h._card(h.col([h.lab(x.name, 18, PrecinctArt.TINT[k], true), h.lab(x.text, 15, Look.MUTED)], 2), func() -> void: h.start_paint("court_" + k))))

func _tidy() -> void:
	var c := Draft.tidy(g)
	if c.is_empty():
		h.toast("Nothing left to put in order, or no open ground for a court", "info")
		return
	h.main.sfx.play("good", 0.75)
	h.main.focus_on(Vector2(Draft.rect(c).get_center()))
	h.toast("%s: this is what would move in. Undo takes it back." % Zh.of(Precinct.KINDS[c.kind].name))
	bar()

## The whole sect along streets, from here or from the page of the roads.
func streets() -> void:
	var no := Streets.problem(g)
	if no:
		h.toast(no, "bad")
		return
	if not on: enter()
	var x := Streets.lay(g)
	if x.is_empty():
		h.toast("Every house has its street already.", "info")
		return
	h.main.sfx.play("good", 0.75)
	h.main.focus_on(Vector2(Streets.middle(g)))
	h.toast("%d buildings move, and %d steps of road are laid. Undo takes it back." % [x.moved, x.tiles])
	bar()

# --- One thing on the paper ---

func tap(p: Vector2i) -> void:
	var it := Draft.at(g, p)
	if it and it.k != "court":
		pick(it.id)
		return
	for r: Dictionary in g.rooms:
		if World.room_rect(r).has_point(p) and not Draft.items(g).any(func(o: Dictionary) -> bool: return o.k == "move" and o.room == r.id):
			h.main.sfx.play("tap")
			h.start_move(r)
			return
	if it: pick(it.id)
	else:
		var c := Precinct.at(g, p)
		if c: _inside(c.id, c.kind, Precinct.title(c), [])
		else: bar()

func pick(id: int) -> void:
	var it := Draft.find(g, id)
	if it.is_empty():
		bar()
		return
	h.main.sfx.play("tap")
	h.cancel_place()
	chosen = id
	var tools: Array = []
	if it.k == "court": tools.append(h.btn("Carry elsewhere", func() -> void: h.start_paint("shift_%d" % id)))
	elif it.k != "way": tools.append(h.btn("Carry elsewhere", func() -> void: _carry(it)))
	tools.append(h.btn("Build this first", func() -> void:
		Draft.first(g, id)
		pick(id)))
	if it.k == "court":
		tools.append(h.btn("Keep as a pattern", func() -> void:
			if Draft.keep(g, Draft.number(it)): h.toast("Kept. You find it under Add a court.", "good")))
	tools.append(h.btn("Rub out", func() -> void:
		Draft.remove(g, id, true)
		bar()))
	if it.k == "court": _inside(Draft.number(it), it.kind, name_of(it), tools)
	else:
		var no := Draft.blocked(g, it)
		_strip([h.title(name_of(it), 22), h.lab("Costs %s" % Sim.cost_text(Draft.cost_of(g, it)) if Draft.cost_of(g, it) else "Costs nothing but time", 16, Look.GOLD)] + ([h.lab("Has to wait: %s." % Zh.of(no), 16, Look.MUTED)] if no else []) + [h.flow(tools), h.btn("Back to the drawing", bar)])

## A court, and one tap for every building one wants in it.
func _inside(id: int, kind: String, name_: String, tools: Array) -> void:
	var chips := []
	for t: String in Precinct.KINDS[kind].types:
		if not Goals.unlocked(g, t) or t == "great": continue
		var b := h.chip("+ %s" % Zh.of(Data.ROOMS[t].name), false, func() -> void:
			var it := Draft.add_in(g, id, t, UiKit.best_material(g, t, "timber"))
			if it.is_empty(): h.toast("No room left for that in this court", "bad")
			else: h.main.sfx.play("tap", 0.7)
			var c := chosen
			if c >= 0: pick(c)
			else: _inside(id, kind, name_, tools))
		b.add_theme_font_size_override("font_size", 16)
		chips.append(b)
	if not tools: tools = [h.btn("Keep as a pattern", func() -> void:
		if Draft.keep(g, id): h.toast("Kept. You find it under Add a court.", "good"))]
	var back := h.btn("Undo", func() -> void:
		Draft.undo(g)
		if chosen >= 0: pick(chosen)
		else: _inside(id, kind, name_, []))
	back.disabled = not Draft.can_undo(g)
	_strip([h.title(name_, 22), h.lab("Tap what belongs in it. Each finds its own place.", 16, Look.MUTED), h.flow(chips), h.flow(tools + [back]), h.btn("Back to the drawing", bar)])

func _carry(it: Dictionary) -> void:
	if it.k == "move":
		var r := Brain.room(g, it.room)
		if r: h.start_move(r.merged({"x": it.x, "y": it.y}, true))
		return
	h.place.show()
	h.nav.hide()
	h.main.valley.ghost = {"type": it.type, "mat": it.mat, "x": it.x, "y": it.y, "done": true, "growth": 0.6, "plan": it.id, "id": Draft.number(it)}
	h.ghost_moved()

# --- Order and sheets ---

func _back() -> void:
	h.close_sheet()
	if on: bar()

func sheets() -> void:
	h._open_sheet("draft_list", "Order and sheets", func() -> String: return str([Draft._rev, g.draft.at, g.draft.on, g.rooms.size()]), func() -> void:
		h.hint("draft", "Two sheets, for two ideas. Only the one on top is built. The builders go through its list from the top, and pass over what still has to wait for something else.")
		h.body.add_child(_sheet_card("As it is now", Draft.worth(g), {}, Callable()))
		for i in 2:
			h.body.add_child(_sheet_card("Sheet %d" % (i + 1) + (" (on top)" if i == g.draft.at else ""), Draft.worth(Draft.seen(g, i)), Draft.cost(g, i), func() -> void:
				if i != g.draft.at: Draft.turn(g, i)
				h._rebuild(h._sheet_sig.call())))
		h.body.add_child(h.section("In this order"))
		if Draft.items(g).is_empty(): h.body.add_child(h.lab("Nothing is drawn yet.", 16, Look.MUTED))
		var n := 0
		for it: Dictionary in Draft.items(g):
			n += 1
			var no := Draft.blocked(g, it)
			h.body.add_child(h.row([h.col([h.lab("%d. %s" % [n, name_of(it)], 17), h.lab("Has to wait: %s." % Zh.of(no) if no else (Sim.cost_text(Draft.cost_of(g, it)) if Draft.cost_of(g, it) else "Costs nothing but time"), 15, Look.MUTED)], 0),
				h.btn("Do this first", Draft.first.bind(g, it.id))]))
		if Draft.items(g):
			h.body.add_child(h.btn("Rub out everything" if not _sure else "Yes, all of it", func() -> void:
				if _sure: Draft.clear(g)
				_sure = not _sure
				h._rebuild(h._sheet_sig.call())))
		h.body.add_child(h.btn("Back to the drawing" if on else "Take out the drawing", func() -> void:
			if on: _back()
			else: enter(), true)))
	_sure = false
var _sure := false

func _sheet_card(name_: String, w: Dictionary, cost: Dictionary, cb: Callable) -> Control:
	var body := h.col([h.lab(name_, 18, Look.GOLD, true), h.lab("Buildings %d, courts %d. Feng shui %.1f on average, bad neighbours %d." % [w.rooms, w.courts, w.luck, w.quarrels], 16)] + ([h.lab("Costs %s" % Sim.cost_text(cost), 15, Look.MUTED)] if cost else []), 2)
	return h._card(body, cb) if cb.is_valid() else body
