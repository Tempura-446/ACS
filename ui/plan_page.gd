class_name PlanPage
extends RefCounted
## The plan of the sect 宗门布局图: choose one, see what is still missing, and let the builders and the stores do the rest.

var h: Hud
var g: Dictionary:
	get: return h.g
var _pick := ""
var _fits := {}  ## how much of each plan our ground takes
var _seen := -1
var _of := -1

func show() -> void:
	h.close_modal()
	h._open_sheet("plan", "The plan of the sect 宗门布局图", func() -> String: return str([g.get("layout", {}), g.get("grounds", {}).get("total", 0), g.rooms.size(), g.edit_n, _pick, _fits.size(), h.main.valley.show_plan,
		["ways", "wall", "dress"].map(func(p: String) -> bool: return Layout.on(g) and Sim.can_afford(g, Layout.cost(g, p)))]), _body)

## An outline was touched: the building stands there as a ghost, to be paid for or not.
func build(s: Dictionary) -> void:
	h.start_place(s.type)
	h.main.valley.ghost.x = s.x
	h.main.valley.ghost.y = s.y
	h.main.focus_on(Vector2(Layout.rect(s).get_center()))
	h.ghost_moved()

func _body() -> void:
	if not Layout.on(g) or _pick:
		_choose()
		return
	if Layout.drawn(g): h.hint("plan", "Gold and chalk lines on the ground show where the plan wants what. A building of the same size will do as well. Nothing is lost by building elsewhere.")
	var o: Dictionary = g.grounds if g.grounds else Layout.reckon(g)
	var own: bool = not Layout.drawn(g)
	var v := Layout.info(g.layout.kind)
	h.body.add_child(h.row(([] if own else [_sketch(g.layout.kind, 128)]) + [h.col([h.lab(v.name, 20, Look.GOLD, true), h.lab(Layout.STEPS[o.step][1], 18, Look.TEXT, true), h.lab("Order %d of 100" % o.total, 16, Look.MUTED),
		h.bar(func() -> float: return g.get("grounds", {}).get("total", 0) / 100.0, Look.GOLD)], 4)], 10))
	if o.step: h.body.add_child(h.lab("Feng shui %+d for what stands in the plan. Mood %+d. More people find their way to us." % [Layout.LUCK[o.step], Layout.JOY[o.step]], 16, Look.tone("good")))
	else: h.body.add_child(h.lab("From 25 on, the plan helps feng shui, mood and fame.", 16, Look.MUTED))
	for w: Array in o.why: h.body.add_child(h.row([h.lab(w[0], 16, Look.TEXT if w[1] else Look.MUTED, true), h.lab("%d / %d" % [w[1], w[2]], 16, Look.GOLD if w[1] >= w[2] else Look.MUTED, true, false)]))
	if own:
		h.body.add_child(h.lab(Layout.OWN.text, 16, Look.MUTED))
		h.body.add_child(h.flow([h.btn("Shape the grounds", func() -> void: h.start_paint("slate")), h.btn("Another plan", func() -> void: _pick = "own")]))
		return
	h.body.add_child(h.title("The stores and the builders", 20))
	for part: Array in [["ways", "Pave the ways"], ["wall", "Raise the wall"], ["dress", "Set up lamps and lions"]]: _part(part[0], part[1])
	var next := Layout.next_move(g)
	var busy: bool = g.layout.moving
	if busy or next:
		h.body.add_child(h._card(h.col([h.row([h.lab("Move our halls into the plan", 19, Look.TEXT, true), h.lab("Under way" if busy else "", 16, Look.GOLD, true, false)]),
			h.lab("One after another, so that the work goes on. It costs only time. Sown fields wait for the harvest." if not busy else "Touch to stop after this one.", 16, Look.MUTED)], 2), func() -> void:
				g.layout.moving = not g.layout.moving
				if g.layout.moving: Layout.hourly(g)))
	var free := Layout.empty(g).filter(func(s: Dictionary) -> bool: return Goals.unlocked(g, s.type))
	if free:
		h.body.add_child(h.title("Still to be built", 20))
		var kinds := {}
		for s: Dictionary in free: if not kinds.has(s.type): kinds[s.type] = s
		h.body.add_child(h.flow(kinds.keys().map(func(t: String) -> Button: return h.btn(Data.ROOMS[t].name, func() -> void: build(kinds[t])))))
	h.body.add_child(h.flow([h.chip("Lines on the ground", h.main.valley.show_plan, func() -> void: h.main.valley.show_plan = not h.main.valley.show_plan),
		h.btn("See it", func() -> void:
			h.close_sheet()
			h.main.valley.show_plan = true
			h.main.focus_on(Vector2(Layout.mid(g)) + Vector2(0, 6), true)),
		h.btn("Another plan", func() -> void: _pick = g.layout.kind)]))

func _part(part: String, text: String) -> void:
	var left := Layout.missing(g, part).size()
	if not left:
		h.body.add_child(h.row([h.lab(text, 18, Look.MUTED, true), h.lab("Done", 16, Look.tone("good"), true, false)]))
		return
	var price := Layout.cost(g, part)
	h.body.add_child(h._card(h.col([h.row([h.lab(text, 19, Look.TEXT, true), h.cost_row(price)]),
		h.lab("All of it" if Sim.can_afford(g, price) else "As far as the stores reach, from the great hall outwards", 16, Look.MUTED)], 2), func() -> void:
			var n := Layout.lay(g, part)
			if n: h.main.sfx.play("good", 0.75)
			else: h.toast("Not enough materials", "bad")))

func _choose() -> void:
	h.body.add_child(h.lab("Great sects are laid out before they are built: one way from the gate to the great hall, and everything else beside it. What stands already stays where it is, until you say otherwise.", 16, Look.MUTED))
	# Looking for the best ground takes a moment: one plan at a time, so that nothing stands still. It holds until something is built.
	if _seen != g.edit_n or _of != int(g.seed):
		_seen = g.edit_n
		_of = int(g.seed)
		_fits.clear()
	if _fits.size() < Layout.PLANS.size(): h.get_tree().process_frame.connect(_look, CONNECT_ONE_SHOT)
	var kinds: Array = Layout.PLANS.keys()
	if _fits.size() == kinds.size(): kinds.sort_custom(func(a: String, b: String) -> bool: return _fits[a] > _fits[b])
	for k: String in kinds:
		var v: Dictionary = Layout.PLANS[k]
		var fit: float = _fits.get(k, 0.0)
		h.body.add_child(h._card(h.row([_sketch(k, 104), h.col([h.row([h.lab(v.name, 19, Look.GOLD if _pick == k else Look.TEXT, true)]), h.lab(v.text, 16, Look.MUTED),
			h.lab("Our ground takes %d%% of it" % roundi(fit * 100) if _fits.has(k) else "The surveyors are looking", 16, Look.tone("good") if fit >= 0.7 else Look.MUTED),
			h.lab("%d steps from the gate to the back wall%s" % [v.gate - v.top, ". Short ways, good for a young sect" if v.gate - v.top < 30 else ""], 16, Look.MUTED)], 2)], 8), func() -> void:
				_pick = ""
				Layout.choose(g, k)
				h.main.valley.show_plan = true
				h.main.sfx.play("good", 0.75)))
	h.body.add_child(h._card(h.col([h.lab(Layout.OWN.name, 19, Look.GOLD if _pick == "own" else Look.TEXT, true), h.lab(Layout.OWN.text, 16, Look.MUTED)], 2), func() -> void:
		_pick = ""
		Layout.choose(g, "own")
		h.main.valley.show_plan = false
		h.main.sfx.play("good", 0.75)))
	if _pick:
		h.body.add_child(h.flow([h.btn("Back", func() -> void: _pick = ""), h.btn("Do without a plan", func() -> void:
			_pick = ""
			Layout.give_up(g))]))

func _look() -> void:
	for k: String in Layout.PLANS:
		if _fits.has(k): continue
		_fits[k] = Layout.seat(g, k)[1]
		return

func _sketch(kind: String, wide: float) -> Control:
	var s := Sketch.new()
	s.kind = kind
	s.custom_minimum_size = Vector2(wide, wide)
	return s

## The plan from above, as an architect would draw it.
class Sketch extends Control:
	var kind := ""

	func _draw() -> void:
		var p: Dictionary = Layout.PLANS[kind]
		var high: float = p.gate - p.top + 3
		var k := minf(size.x / (p.half * 2 + 12), size.y / high)
		var o := Vector2(size.x / 2 - k / 2, (size.y - high * k) / 2 - p.top * k)
		var dot := func(t: Vector2i, c: Color) -> void: draw_rect(Rect2(o + Vector2(t) * k, Vector2(k, k)), c)
		var way := Layout.paths(kind)
		for t: Vector2i in way: dot.call(t, Color(Look.GOLD, 0.25 if way[t] == "sand" else 0.4))
		for t: Vector2i in Layout.walls(kind): dot.call(t, Color(Look.TEXT, 0.75))
		for v: Array in p.get("basins", []): for side: int in [-1, 1]: dot.call(Vector2i(v[0] * side, v[1]), Color("6cb9d8"))
		for r: Rect2i in Layout._kept(kind, Vector2i.ZERO):
			var great := r.size == Vector2i(5, 4)
			draw_rect(Rect2(o + Vector2(r.position) * k, Vector2(r.size) * k).grow(-0.4), Look.CINNABAR if great else Color(Look.TEXT, 0.5))
