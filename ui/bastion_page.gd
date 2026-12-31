class_name BastionPage
extends RefCounted
## Defence 山门防务: what holds here, what does not, and what can be done about it.

var h: Hud
var _sure := false  ## asked once whether the outer wall shall really come down
var g: Dictionary:
	get: return h.g

static func open(land: Dictionary) -> bool: return land.goal >= 3 and Bastion.home(land)

func show() -> void:
	h.close_modal()
	_sure = false
	h._open_sheet("bastion", "Defence 山门防务", func() -> String: return str([g.edit_n, g.keep.grade, g.keep.last, g.keep.broken.size(), g.keep.fires.size(), g.rooms.size(), g.rooms.map(func(r: Dictionary) -> bool: return r.done), g.enemies.is_empty(), int(g.stock.stone) / 5, int(g.stock.wood) / 5]), _body)

func _again(sound := "build") -> void:
	h.main.sfx.play(sound)
	h.main.valley._slow = 0
	h._rebuild(h._sheet_sig.call())

func _body() -> void:
	h.hint("bastion", "Raiders have to break a gate or a wall before they come in. Those behind it strike at them all the while. Two towers that see the same gate hit harder there.")
	var line := Bastion.ring(g)
	var new := Bastion.gaps(g, line)
	h.body.add_child(BastionMap.make(g, new))
	h.body.add_child(h.flow([_key(BastionMap.WALL, "Wall"), _key(BastionMap.GATE, "Gate"), _key(BastionMap.SEEN, "Tower and what it sees"), _key(Color("c9773f"), "Fire can cross here"), _key(BastionMap.BROKEN, "Broken")]))
	for x: Array in Bastion.reasons(g): h.body.add_child(h.lab(x[0], 17, Look.tone(x[1]) if x[1] != "info" else Look.TEXT))
	if g.keep.broken: h.body.add_child(h.lab("Builders mend what is broken once the raid is over: wood for a gate, stone for a wall.", 16, Look.MUTED))
	_wall(new)
	_grade()
	h.body.add_child(h.section("Towers"))
	h.body.add_child(h.lab("A tower strikes only what it can see. Houses stand in its way, walls do not. From a terrace it sees two steps further.", 16, Look.MUTED))
	if Goals.unlocked(g, "tower"): h.body.add_child(h.btn("Build a ward tower", _tower))
	_court()

func _key(c: Color, what: String) -> Control:
	var dot := ColorRect.new()
	dot.color = c
	dot.custom_minimum_size = Vector2(12, 12)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return h.row([dot, h.lab(what, 15, Look.MUTED, false, false)], 5)

func _wall(new: Array[Vector2i]) -> void:
	h.body.add_child(h.section("The outer wall 外墙"))
	var no := Bastion.ring_problem(g)
	if no: h.body.add_child(h.lab(no + ".", 16, Look.MUTED))
	elif new.is_empty(): h.body.add_child(h.lab("It goes all the way round.", 16, Look.tone("good")))
	else:
		var cost := Bastion.ring_cost(g, new.size())
		h.body.add_child(h.lab("The pale line on the map: %d steps of wall round every house, with the mountain gate in it. Rivers and cliffs close their own side." % new.size() if g.keep.ring.is_empty() else "The sect has outgrown its wall. %d new steps would take in everything again, and what is no longer needed comes down." % new.size(), 16, Look.MUTED))
		h.body.add_child(h.lab("Costs %s" % Sim.cost_text(cost), 16, Look.GOLD))
		var b := h.btn("Build the outer wall" if g.keep.ring.is_empty() else "Move the outer wall outward", func() -> void: if Bastion.enclose(g): _again(), true)
		b.disabled = not Sim.can_afford(g, cost)
		h.body.add_child(b)
	var more: Array = [h.btn("Draw walls by hand", func() -> void: h.start_paint("wall"))]
	if g.keep.ring and not no: more.append(h.btn("Really take it down?" if _sure else "Take the outer wall down", func() -> void:
		if _sure: Bastion.open(g)
		_sure = not _sure
		_again("tap")))
	h.body.add_child(h.flow(more))

func _grade() -> void:
	var now: Dictionary = Bastion.GRADES[g.keep.grade]
	h.body.add_child(h.section(now.name))
	h.body.add_child(h.lab(now.text, 16, Look.MUTED))
	var cost := Bastion.raise_cost(g)
	if cost.is_empty() or g.walls.is_empty(): return
	var next: Dictionary = Bastion.GRADES[g.keep.grade + 1]
	h.body.add_child(h.lab("%s: holds %s times as long. %s" % [Zh.of(next.name), "%.1f" % (next.hold / now.hold), Zh.of(next.text)], 16))
	h.body.add_child(h.lab("Costs %s" % Sim.cost_text(cost), 16, Look.GOLD))
	var b := h.btn("Raise every wall", func() -> void: if Bastion.raise(g): _again(), true)
	b.disabled = not Sim.can_afford(g, cost) or not g.enemies.is_empty()
	h.body.add_child(b)

func _tower() -> void:
	var p := Bastion.perch(g)
	h.start_place("tower")
	if p.x < 0: return
	h.main.valley.ghost.merge({"x": p.x, "y": p.y}, true)
	h.main.focus_on(Vector2(p) + Vector2.ONE)
	h.ghost_moved()

func _court() -> void:
	h.body.add_child(h.section("The last court 退守之院"))
	var all: Array = g.courts.filter(func(c: Dictionary) -> bool: return Precinct.closed(g, c))
	if all.is_empty():
		h.body.add_child(h.lab("When you order them back, they need somewhere to go. A closed court has a gate of its own, and one is hurt less behind it.", 16, Look.MUTED))
		h.body.add_child(h.btn("Courts", h.precinct.show))
		return
	h.body.add_child(h.lab("On the order to fall back, everyone goes here and holds this gate.", 16, Look.MUTED))
	var auto: bool = Precinct.find(g, g.keep.last).is_empty()
	var row: Array = [h.chip("Let them decide", auto, _choose.bind(-1))]
	for c: Dictionary in all: row.append(h.chip(Precinct.title(c), g.keep.last == c.id, _choose.bind(c.id)))
	h.body.add_child(h.flow(row))

func _choose(id: int) -> void:
	g.keep.last = id
	_again("tap")

## In the account of a battle: where it was decided.
func account(v: VBoxContainer, w: Dictionary) -> void:
	if w.get("places", []).is_empty(): return
	v.add_child(h.section("Where it was decided 决战之处"))
	v.add_child(BastionMap.make(g, [], w.places))
	if w.whole: v.add_child(h.lab("The wall held. Nobody came through.", 17, Look.tone("good")))
	elif w.lost: v.add_child(h.lab("They broke: %s." % ", ".join(_once(w.lost).map(func(t: String) -> String: return Zh.of(t))), 17, Look.tone("bad")))
	for i in w.places.size():
		var x: Array = w.places[i]
		var line := "%d. %s: %d damage dealt, %d taken" % [i + 1, Zh.of(x[0]), x[2], x[3]]
		if x[4]: line += ", %d of theirs fell" % x[4]
		if x[5]: line += ", %d of ours went down" % x[5]
		v.add_child(h.lab(line, 17 if i == 0 else 16, Look.TEXT if i == 0 else Look.MUTED, i == 0))

static func _once(a: Array) -> Array:
	var out := []
	for x: String in a: if x not in out: out.append(x)
	return out
