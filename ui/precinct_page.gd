class_name PrecinctPage
extends RefCounted
## Courts 院落: drag one out, see what stands in it, raise it, and be told who gets in whose way.

var h: Hud
var _sure := -1  ## the court whose wall is about to come down
var g: Dictionary:
	get: return h.g

func _again() -> void:
	h.main.valley._slow = 0
	h._rebuild(h._sheet_sig.call())

func _sig() -> String:
	return str([g.courts, g.edit_n, g.rooms.size(), g.rooms.map(func(r: Dictionary) -> Array: return [r.done, Works.grade(r)]), int(g.stock.stone) / 5, int(g.stock.wood) / 5, int(g.stock.spirit)])

static func name_of(type: String) -> String: return Zh.of(Data.ROOMS[type].name)

func show() -> void:
	h.close_modal()
	h._open_sheet("courts", "Courts 院落", _sig, _list)

func _list() -> void:
	h.hint("courts", "A court is a wall, a gate and one purpose. Buildings of that purpose strengthen each other inside it, and noise and smoke stay outside. What stands alone still works as it always did.")
	if g.courts:
		h.body.add_child(h.section("Our courts"))
		for c: Dictionary in g.courts:
			var own := Precinct.own(g, c).size()
			h.body.add_child(h._card(h.col([h.lab(Precinct.title(c), 19, PrecinctArt.TINT[c.kind], true),
				h.lab("%s, %s, %d of its own kind inside" % [Zh.of(Precinct.KINDS[c.kind].name), Zh.of(Precinct.GRADES[c.grade - 1][0]).to_lower(), own], 16, Look.MUTED)], 2), open.bind(c.id)))
	var bad := Precinct.quarrels(g)
	h.body.add_child(h.section("Bad neighbours"))
	if bad.is_empty(): h.body.add_child(h.lab("Nobody gets in anybody's way.", 16, Look.tone("good")))
	for q: Array in bad.slice(0, 6):
		h.body.add_child(h._card(h.lab("%s: %s" % [Zh.of(Refit.name_of(q[0])), Zh.of(Precinct.LOUD[q[1].type][1])], 16, Look.CINNABAR.lightened(0.3)), func() -> void: h.main.focus_on(Vector2(q[0].x, q[0].y))))
	if bad.size() > 6: h.body.add_child(h.lab("And %d more." % (bad.size() - 6), 16, Look.MUTED))
	if bad: h.body.add_child(h.lab("Move one of the two away, or put a court's wall between them.", 16, Look.MUTED))
	h.body.add_child(h.section("Found a court"))
	for k: String in Precinct.KINDS:
		var x: Dictionary = Precinct.KINDS[k]
		var parts: Array = [h.lab(Zh.of(x.name) if Zh.on else "%s %s" % [x.name, x.han], 19, PrecinctArt.TINT[k], true), h.lab(x.text, 16, Look.MUTED),
			h.lab(", ".join(x.types.map(func(t: String) -> String: return name_of(t))), 15)]
		var row: Array = [h.btn("Choose the place", func() -> void: h.start_paint("court_" + k))]
		var s := Precinct.propose(g, k)
		if s.has_area(): row.append(h.btn("Wall in what stands, %s" % Sim.cost_text(Precinct.cost(g, s)), func() -> void: found(k, s), true))
		parts.append(h.flow(row))
		h.body.add_child(h.col(parts, 4))

func found(kind: String, s: Rect2i) -> void:
	if h.draft.on:
		var drawn := Draft.add_court(g, kind, s)
		if drawn: h.draft.pick(drawn.id)
		else: h.toast(Precinct.problem(Draft.seen(g), s), "bad")
		return
	var c := Precinct.make(g, kind, s)
	if c.is_empty():
		h.toast(Precinct.problem(g, s), "bad")
		return
	h.main.sfx.play("build")
	h.main.valley._slow = 0
	h.main.focus_on(Vector2(s.get_center()))
	open(c.id)

func open(id: int) -> void:
	h.close_modal()
	var c := Precinct.find(g, id)
	if c.is_empty(): return
	_sure = -1
	h._open_sheet("court1", Precinct.title(c), _sig, func() -> void:
		if not Precinct.find(g, id).is_empty(): _one(c)
		else: show.call_deferred())

func _one(c: Dictionary) -> void:
	var k: Dictionary = Precinct.KINDS[c.kind]
	h.body.add_child(h.lab("%s  %s" % [Zh.of(k.name), Zh.of(Precinct.GRADES[c.grade - 1][0]).to_lower()], 18, PrecinctArt.TINT[c.kind], true))
	h.body.add_child(h.lab(k.text, 16, Look.MUTED))
	var gaps := Precinct.gaps(g, c)
	if gaps:
		h.body.add_child(h.lab("The wall has %d gaps. Noise comes through until it is closed." % gaps.size(), 16, Look.CINNABAR.lightened(0.3)))
		var b := h.btn("Close the wall, %s" % Sim.cost_text(Sim.plan_cost("wall", gaps.size())), func() -> void:
			if Precinct.mend(g, c): h.main.sfx.play("build")
			_again(), true)
		b.disabled = g.stock.stone < 1
		h.body.add_child(b)
	var own := Precinct.own(g, c)
	var wild := Precinct.to_clear(g, c)
	var clear: bool = c.get("clear", true)
	h.body.add_child(h.chip("Trees are cleared away" if clear else "Trees may stay", clear, func() -> void:
		Precinct.set_clear(g, c, not clear)
		_again()))
	if clear and wild: h.body.add_child(h.lab("%d trees and rocks still in the way. Whoever goes for timber or stone starts here." % wild, 16, Look.MUTED))
	h.body.add_child(h.section("At home here"))
	if own.is_empty(): h.body.add_child(h.lab("Nothing yet. New buildings that belong here look for a place in this court first.", 16, Look.MUTED))
	for r: Dictionary in own:
		var plus := 0
		for w: Array in Precinct.why(g, r): plus += w[1]
		h.body.add_child(h._card(h.lab("%s: %+d" % [Zh.of(Refit.name_of(r)), plus] if r.done else "%s: being built" % Zh.of(Refit.name_of(r)), 17), h.open_room.bind(r.id)))
	var strays := Precinct.strays(g, c)
	if strays:
		var on: bool = c.get("moving", false)
		h.body.add_child(h.lab("%d buildings that belong here stand elsewhere: %s." % [strays.size(), ", ".join(strays.slice(0, 4).map(func(r: Dictionary) -> String: return Zh.of(Refit.name_of(r))))], 16, Look.MUTED))
		h.body.add_child(h.btn("Bring them in, one at a time" if not on else "Stop moving", func() -> void:
			c.moving = not on
			if not on: Precinct.hourly(g)
			_again(), not on))
	var others := Precinct.rooms(g, c).filter(func(r: Dictionary) -> bool: return not Precinct.fits(c, r.type))
	if others: h.body.add_child(h.lab("Only guests here: %s." % ", ".join(others.map(func(r: Dictionary) -> String: return Zh.of(Refit.name_of(r)))), 16, Look.MUTED))
	h.body.add_child(h.lab("Belongs here: %s." % ", ".join(k.types.map(func(t: String) -> String: return name_of(t))), 15, Look.MUTED))
	if c.grade < Precinct.GRADES.size():
		var no := Precinct.rise_problem(g, c)
		h.body.add_child(h.section("Raise the whole court"))
		h.body.add_child(h.lab("Neighbours of one kind strengthen each other by %d percent more than now. Fame %+d." % [roundi((Precinct.BY_GRADE[c.grade] / Precinct.BY_GRADE[c.grade - 1] - 1) * 100), Precinct.FAME[c.grade]], 16, Look.MUTED))
		var b := h.btn("%s, %s" % [Zh.of(Precinct.GRADES[c.grade][0]), Sim.cost_text(Precinct.rise_cost(c))] if not no else no, func() -> void:
			if Precinct.rise(g, c): h.main.sfx.play("build")
			_again(), true)
		b.disabled = no != ""
		h.body.add_child(b)
	h.body.add_child(h.section("Change it"))
	h.body.add_child(h.flow([h.btn("Another name", func() -> void:
			Precinct.rename(g, c)
			open(c.id)),
		h.btn("All courts", show),
		h.btn("Take the wall down" if _sure != c.id else "Yes, take it down", func() -> void:
			if _sure != c.id:
				_sure = c.id
				_again()
				return
			Precinct.take_down(g, c)
			h.main.valley._slow = 0
			show())]))
	if _sure == c.id: h.body.add_child(h.lab("The buildings stay where they are. The stone is lost.", 16, Look.CINNABAR.lightened(0.3)))
	var turn: Array = []
	for o: String in Precinct.KINDS: turn.append(h.chip(Precinct.KINDS[o].name, o == c.kind, func() -> void:
		if o != c.kind: Precinct.turn(g, c, o)
		open(c.id)))
	h.body.add_child(h.lab("Another purpose begins as a plain court again.", 15, Look.MUTED))
	h.body.add_child(h.flow(turn))
