class_name CodexPage
extends RefCounted
## The handbook 万法阁, the deeds 功绩, and a word held under a finger.

var h: Hud
var _shelf := ""
var _find := ""

func show() -> void:
	_shelf = ""
	_find = ""
	_cover()

func _cover() -> void:
	var v := h._modal("The handbook 万法阁", "Hold a finger on any name in the game, and what is written here opens beside it.", true)
	h.modal.set_meta("title", not h.main.playing)
	var line := LineEdit.new()
	line.placeholder_text = "Look for a name"
	line.text = _find
	line.custom_minimum_size.y = 48
	v.add_child(line)
	var list := h.col([], 8)
	v.add_child(list)
	var fill := func(t: String) -> void:
		_find = t
		for c: Node in list.get_children():
			list.remove_child(c)
			c.queue_free()
		if t.strip_edges(): _found(list, t.strip_edges())
		else:
			for id: String in Codex.SHELVES:
				var all := Codex.shelf(id)
				var open: int = all.filter(func(e: Dictionary) -> bool: return not Codex.closed(e)).size()
				list.add_child(h._card(h.col([h.row([h.lab(Codex.SHELVES[id][0], 18, Look.TEXT, true), h.lab("%d of %d" % [open, all.size()], 16, Look.GOLD, true, false)]), h.lab(Codex.SHELVES[id][1], 16, Look.MUTED)], 0), func() -> void: _open(id)))
	line.text_changed.connect(fill)
	fill.call(_find)
	v.add_child(h.btn("Back" if not h.main.playing else "Close", h.back, true))

func _found(list: Control, t: String) -> void:
	var n := 0
	for s: String in Codex.SHELVES:
		for e: Dictionary in Codex.shelf(s):
			if Codex.closed(e) or not (t.to_lower() in (e.name as String).to_lower() or t in Zh.of(e.name) or t in e.han): continue
			n += 1
			if n <= 20: list.add_child(entry(e))
	if n == 0: list.add_child(h.lab("Nothing by that name.", 17, Look.MUTED))
	elif n > 20: list.add_child(h.lab("And %d more" % (n - 20), 16, Look.MUTED))

func _open(id: String) -> void:
	_shelf = id
	var v := h._modal(Codex.SHELVES[id][0], Codex.SHELVES[id][1] + ".", true)
	h.modal.set_meta("title", not h.main.playing)
	v.add_child(h.btn("Back to the shelves", _cover))
	var hidden := 0
	for e: Dictionary in Codex.shelf(id):
		if Codex.closed(e): hidden += 1
		else: v.add_child(entry(e))
	if hidden: v.add_child(h.lab("%d pages are still blank. They fill in when you meet what they are about." % hidden, 16, Look.MUTED))
	v.add_child(h.btn("Back to the shelves", _cover))

func entry(e: Dictionary) -> Control:
	var head := h.row([h.lab(e.name, 18, Look.GOLD, true)] + ([h.lab(e.han, 18, Look.MUTED, true, false)] if e.han and not Zh.on else []))
	return h.col([head] + e.text.map(func(t: String) -> Control: return h.lab(t, 16)), 2)

# --- deeds ---

func deeds() -> void:
	var all: Array = Ledger.DEEDS.keys()
	var v := h._modal("Deeds 功绩", "%d of %d. They are remembered across every sect you lead, and change nothing in the rules." % [all.filter(Ledger.done).size(), all.size()], true)
	h.modal.set_meta("title", not h.main.playing)
	for id: String in all:
		var done := Ledger.done(id)
		var shy: bool = id in Ledger.HIDDEN and not done
		var words := [h.lab("？？？" if shy else Ledger.DEEDS[id][0], 18, Look.GOLD if done else Look.MUTED, true), h.lab("Nobody will say" if shy else Ledger.DEEDS[id][1], 16, Look.TEXT if done else Look.MUTED)]
		if done:
			var x: Dictionary = Ledger.book().deeds[id]
			words.append(h.lab("%s, day %d" % [x.sect, x.day], 16, Look.MUTED))
		var tick := h.lab("✓" if done else "·", 20, Look.GOLD if done else Look.MUTED, true, false)
		tick.custom_minimum_size.x = 18
		v.add_child(h.row([tick, h.col(words, 0)], 10))
	v.add_child(h.btn("Back" if not h.main.playing else "Close", h.back, true))

## Looks once an hour of the sect's time, and says what was done.
func look(g: Dictionary) -> void:
	if Cycle.climb(g): h.toast("Heaven %d is open to the next sect you found." % Cycle.reach(), "good")
	for id: String in Ledger.look(g): h.when_quiet("A deed 功绩: %s" % Ledger.DEEDS[id][0], "good")

# --- a word under a finger ---

const HOLD := 0.5
var tip: Control
var _at := Vector2.ZERO
var _since := -1.0

func input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			var was := tip != null
			drop()
			_at = e.position
			_since = 0.0 if not was else -1.0
		else: _since = -1.0
	elif e is InputEventMouseMotion and _since >= 0 and e.position.distance_to(_at) > 12: _since = -1.0

func tick(dt: float) -> void:
	if _since < 0: return
	_since += dt
	if _since < HOLD: return
	_since = -1.0
	var from: Node = h.modal if h.modal else h.root
	var hit := _under(from, _at)
	if hit == null: return
	var list := Codex.named(Zh.of(hit.text) if Zh.on else hit.text, Zh.on)
	if list.is_empty(): return
	_let_go(from)
	_tell(list)

func drop() -> void:
	if tip: tip.queue_free()
	tip = null

## The text the finger rests on: a label or a button that can be seen there.
func _under(n: Node, at: Vector2) -> Control:
	if n is CanvasItem and not n.visible: return null
	if n is ScrollContainer and not n.get_global_rect().has_point(at): return null
	var kids := n.get_children()
	kids.reverse()
	for c: Node in kids:
		var got := _under(c, at)
		if got: return got
	if (n is Label or n is Button) and n.text != "" and n.get_global_rect().has_point(at): return n
	return null

## A button that was held for its meaning is not pressed when the finger lifts.
func _let_go(n: Node) -> void:
	if n is BaseButton and not n.disabled and n.is_pressed() and not n.toggle_mode:
		n.disabled = true
		n.disabled = false
	for c: Node in n.get_children(): _let_go(c)

func _tell(list: Array) -> void:
	drop()
	tip = PanelContainer.new()
	tip.theme = h.root.theme
	tip.z_index = 100
	tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tip.add_theme_stylebox_override("panel", Look.board(Look.INK, 14))
	var v := h.col(list.map(entry), 10)
	tip.add_child(v)
	h._ignore(tip)
	var wide := minf(360, h.root.size.x - 24)
	tip.custom_minimum_size.x = wide
	h.add_child(tip)
	h.main.sfx.play("tap", 1.2, -8)
	var put := func() -> void:
		if tip == null: return
		tip.size = Vector2(wide, 0)
		var s := tip.get_combined_minimum_size()
		var y := _at.y - s.y - 24
		if y < 12: y = minf(_at.y + 28, h.root.size.y - s.y - 12)
		tip.position = Vector2(clampf(_at.x - s.x / 2, 12, maxf(12, h.root.size.x - s.x - 12)), maxf(12, y))
	put.call_deferred()
	tip.minimum_size_changed.connect(put)
