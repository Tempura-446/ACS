class_name TalismanPage
extends RefCounted
## Talismans: the sheets that lie ready, the figures we know, and the desk where the master draws them.

var h: Hud
var g: Dictionary:
	get: return h.g
var _heart := false  ## without the figure showing
var _view: TalismanView

func show() -> void:
	h.close_modal()
	h._tall = true
	h._open_sheet("talisman", "Talismans", func() -> String: return str([g.fu.have, g.fu.good, g.fu.today, int(g.time / Data.DAY), int(g.stock.wood), int(g.stock.spirit), g.region.trips.size()]), _body)

func _body() -> void:
	h.hint("talisman", "Trace the figure stroke by stroke. Close to the lines, in the right direction, and without long pauses. In a battle, three can be thrown from the bar below. The rest are burnt here.")
	h.body.add_child(h.lab("%d sheets left today. A charm writer at a post adds a plain one now and then." % Talisman.left_today(g), 16, Look.MUTED))
	var n := Talisman.to_next(g)
	if n: h.body.add_child(h.lab("%d more good ones, and a new figure opens." % n, 16, Look.GOLD))
	for k: String in Talisman.known(g): _kind(k)

func _kind(k: String) -> void:
	var def: Dictionary = Talisman.KINDS[k]
	var have := []
	for q in [3, 2, 1, 0]: if g.fu.have[k][q]: have.append(h.lab("%s %d" % [Data.GRADES[q][1], g.fu.have[k][q]], 16, Look.TIER[q + 1], true, false))
	var q := maxi(1, Talisman.best(g, k))
	var no := Talisman.problem(g, k)
	var draw := h.btn("Draw one", func() -> void: desk(k), true)
	draw.disabled = no != ""
	var acts := [draw]
	if Talisman.count(g, k) and def.use != "fight" or k == "mend" and Talisman.count(g, k): acts.append(h.btn("Burn one", func() -> void: _use(k)))
	h.body.add_child(h.col([h.row([ItemArt.talisman(k), h.col([h.row([h.lab(def.name, 18, Look.EL[def.el], true)] + have), h.lab(Talisman.does(k, q) + ".", 16, Look.MUTED)], 0)], 10),
		h.row([h.flow(acts), h.cost_row(def.cost)])] + ([h.lab(no, 16, Look.tone("bad"))] if no else []), 4))

func _use(k: String) -> void:
	var def: Dictionary = Talisman.KINDS[k]
	var line := []
	if def.use == "sect":
		_burn(k, -1)
		return
	var v := h._modal(def.name, Talisman.does(k, Talisman.best(g, k)) + ".", true)
	if def.use == "trip": for t: Dictionary in g.region.trips: line.append([t.id, Region.names(t.party), "", {}])
	else:
		for d: Dictionary in g.disciples: line.append([d.id, d.name, "Inner demon %d" % d.demon if k == "calm" else "Health %d of %d" % [d.hp, Person.max_hp(d)], d])
	line = line.filter(func(x: Array) -> bool: return Talisman.use_problem(g, k, x[0]) == "")
	if line.is_empty(): v.add_child(h.lab("Nobody is on the road" if def.use == "trip" else "Nobody here is hurt", 17, Look.MUTED))
	for x: Array in line: v.add_child(h._card(h.row(([Portrait.make(x[3], 40)] if x[3] else []) + [h.col([h.lab(x[1], 17, Look.TEXT, true), h.lab(x[2], 16, Look.MUTED)], 0)]), func() -> void: _burn(k, x[0])))
	v.add_child(h.btn("Keep it", h.close_modal))

func _burn(k: String, at: int) -> void:
	var no := Talisman.use_problem(g, k, at)
	if no:
		h.toast(no, "bad")
		return
	Talisman.use(g, k, at)
	h.main.sfx.play("good")
	h.main.save()
	h.close_modal()

# --- the desk ---

func desk(k: String, result := {}) -> void:
	var was := _view if is_instance_valid(_view) and not result.is_empty() else null
	var kept := [was.strokes, was.pauses] if was else [[], []]
	h.close_modal()
	h.modal = Control.new()
	var m := h.modal
	m.theme = h.root.theme
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.set_meta("closable", true)
	var back := PanelContainer.new()
	back.add_theme_stylebox_override("panel", Look.board(Look.LACQUER, 14))
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_child(back)
	var size := h.root.size
	var def: Dictionary = Talisman.KINDS[k]
	var tall := minf((size.x * (0.5 if h.wide else 1.0) - 44) * Talisman.TALL, size.y - (60 if h.wide else 300))
	_view = TalismanView.make(k, not _heart, tall)
	_view.result = result
	_view.strokes = kept[0]
	_view.pauses = kept[1]
	_view.done.connect(func(s: Array, p: Array) -> void:
		var r := Talisman.draw(g, k, s, p, _heart)
		if r.is_empty(): return
		h.main.sfx.play("good" if r.grade >= 1 else ("tap" if r.grade == 0 else "bad"))
		h.main.save()
		desk.call_deferred(k, r))
	var words := []
	if result.is_empty():
		words = [h.lab("%d strokes, one breath." % def.strokes.size(), 17, Look.MUTED),
			h.flow([h.chip("From memory" if _heart else "The figure shows", _heart, func() -> void:
				_heart = not _heart
				desk(k)), h.btn("Put the brush down", _leave)])]
		if _heart: words.insert(1, h.lab("Without the figure a hand counts for 10 more.", 16, Look.GOLD))
	else:
		var q: int = result.grade
		words = [h.row([h.lab("%s, %d of 100" % [Items.cap(Talisman.grade_name(q)), result.score] if q >= 0 else "Only ink on paper, %d of 100" % result.score, 20, Look.TIER[q + 1] if q >= 0 else Look.tone("bad"), true)])]
		if result.note: words.append(h.lab(result.note, 17))
		if q >= 0: words.append(h.lab(Talisman.does(k, q) + ".", 16, Look.MUTED))
		if result.fresh: words.append(h.lab("Your hand has found a new figure: %s." % Talisman.KINDS[result.fresh].name, 17, Look.GOLD, true))
		var no := Talisman.problem(g, k)
		var more := h.btn(no if no else "Another sheet", func() -> void: desk(k), true)
		more.disabled = no != ""
		words.append(h.flow([more, h.btn("Done", _leave)]))
	var head := h.title(def.name, 24)
	if h.wide: back.add_child(h.row([_view, h.col([head] + words, 12)], 16))
	else: back.add_child(h.col([head, _view] + words, 10))
	h.add_child(m)

func _leave() -> void:
	h.close_modal()
	show()
