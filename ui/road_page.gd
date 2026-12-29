class_name RoadPage
extends RefCounted
## Gate and roads 山门与道路: raise the gate, lay the main way, join up what stands alone, pave what feet have worn.

var h: Hud
var g: Dictionary:
	get: return h.g

func show() -> void:
	h.close_modal()
	h._open_sheet("roads", "Gate and roads 山门与道路", func() -> String: return str([g.ways.gate, g.ways.trail.size(), g.ways.auto, g.edit_n, g.rooms.size(), int(g.stock.stone) / 5, int(g.stock.wood) / 5]), _body)

func _do(ok: bool, sound := "build") -> void:
	if ok: h.main.sfx.play(sound)
	else: h.toast("Not enough stone for that", "bad")
	h.main.valley._slow = 0
	h._rebuild(h._sheet_sig.call())

## One work with its cost, and what it is good for.
func _work(what: String, why: String, tiles: int, kind: String, go: Callable) -> void:
	var cost := Sim.plan_cost(kind, tiles)
	var b := h.btn(what, func() -> void: _do(go.call()), true)
	b.disabled = not Sim.can_afford(g, cost)
	h.body.add_child(h.lab(why, 16, Look.MUTED))
	h.body.add_child(h.lab("Costs %s" % Sim.cost_text(cost), 16, Look.GOLD))
	h.body.add_child(b)

func _body() -> void:
	h.hint("roads", "People walk faster on a way than in the grass: a trail a little, gravel more, slate more still, jade tile most. Paths also lead them round the buildings.")
	var bad := not Streets.tight(g).is_empty()
	if bad: _streets()
	var q: Dictionary = g.ways.gate
	var n: int = q.get("grade", 0)
	h.body.add_child(h.section(Roads.GATES[n - 1].name if n else "The mountain gate 山门"))
	h.body.add_child(h.lab(Roads.GATES[n - 1].text if n else "Every sect begins at its gate. All ways lead to it.", 16, Look.MUTED))
	if n < Roads.GATES.size():
		var next: Dictionary = Roads.GATES[n]
		var spot := Roads.gate_spot(g) if not n else Vector2i(q.x, q.y)
		var b := h.btn(next.name, func() -> void:
			var ok := Roads.raise(g)
			_do(ok)
			if ok: h.main.focus_on(Vector2(g.ways.gate.x, g.ways.gate.y)), true)
		b.disabled = not Sim.can_afford(g, next.cost) or spot.x < 0
		h.body.add_child(h.lab("Fame %+d. %s" % [next.fame, next.text], 16, Look.MUTED))
		h.body.add_child(h.lab("Costs %s" % Sim.cost_text(next.cost), 16, Look.GOLD))
		h.body.add_child(b)
	h.body.add_child(h.btn("Move the gate" if n else "Choose the place myself", func() -> void: h.start_paint("gate")))
	if not bad: _streets()
	var way := Roads.main_way(g).filter(func(p: Vector2i) -> bool: return g.floors.get(p, "") != "slate")
	if n and way:
		h.body.add_child(h.section("The main way"))
		_work("Pave the main way", "Three steps wide, from the gate to %s." % ("the great hall" if Court.hall(g) else "the middle of the sect"), way.size(), "slate", func() -> bool: return Roads._pave(g, way, "slate"))
	h.body.add_child(h.section("Paths to every door"))
	var loose := Roads.loose(g)
	h.body.add_child(h.lab("Every building stands on a way." if not loose else "%d of %d buildings stand on no way: %s." % [loose.size(), g.rooms.size(), ", ".join(loose.slice(0, 5).map(func(r: Dictionary) -> String: return Data.ROOMS[r.type].name.to_lower()))], 16, Look.tone("good") if not loose else Look.TEXT))
	if loose:
		var tiles := 0
		for r: Dictionary in loose: tiles += Roads.path_for(g, r).size()
		if loose.any(func(r: Dictionary) -> bool: return Roads.path_for(g, r).is_empty()): h.body.add_child(h.lab("Some lie more than %d steps from any way. Pave the main way first, or lead a path closer by hand." % Roads.FAR, 16, Look.tone("bad")))
		if tiles: _work("Join them up", "A gravel path from each door to the nearest way.", tiles, "gravel", func() -> bool:
			var some := false
			for r: Dictionary in loose: some = Roads.join(g, r) or some
			return some)
	h.body.add_child(h.chip("New buildings get a path by themselves" if g.ways.auto else "New buildings get no path", g.ways.auto, func() -> void:
		g.ways.auto = not g.ways.auto
		h._rebuild(h._sheet_sig.call())))
	h.body.add_child(h.section("Worn by feet"))
	var worn: int = g.ways.trail.size()
	if not worn: h.body.add_child(h.lab("No trails yet. Where many walk the same way every day, the grass gives way.", 16, Look.MUTED))
	else: _work("Pave the trails", "%d steps of trail. This is where your people really walk." % worn, worn, "gravel", func() -> bool: return Roads.pave_trails(g))
	h.body.add_child(h.btn("Draw ways by hand", func() -> void: h.start_paint("gravel")))
	if BastionPage.open(g): h.body.add_child(h.btn("Defence", h.bastion.show))

## A sect that grew wall to wall is set out along streets, on the drawing first.
func _streets() -> void:
	h.body.add_child(h.section("Streets and lanes 街巷"))
	var n := Streets.tight(g).size()
	h.body.add_child(h.lab("%d houses stand wall to wall, with no room for a road between them." % n if n else "There is a lane round every house.", 16, Look.tone("bad") if n else Look.MUTED))
	var b := h.btn("Set the sect out along streets", h.draft.streets, n > 0)
	b.disabled = Streets.problem(g) != ""
	h.body.add_child(h.lab("Draws a broad way through the middle, streets across it, and every house with its door on a street. You see it on the drawing first, and nothing is lost if you do not like it.", 16, Look.MUTED))
	h.body.add_child(b)
