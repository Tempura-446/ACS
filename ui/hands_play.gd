class_name HandsPlay
extends RefCounted
## The big moments done by hand (sim/baton.gd): a bolt that is caught as the ring closes, iron that is struck in time, and the great bell
## that is rung by pulling back the beam. Whoever lets the moment pass gets exactly what they would have had without it.

const SHUT := 0.9  ## seconds a ring takes to close
const BEATS := [1.1, 1.85, 2.5, 3.1, 3.6]

var h: Hud
var pad: Control = null
var kind := ""  ## "bolt", "iron", "bell"
var t := 0.0
var beats := []
var hits := []  ## how well each beat was met, -1 while it is still to come
var pulled := 0.0  ## how far the beam is drawn back, 0 to 1
var _done := Callable()
var _pic: Texture2D = null
var _where := Callable()  ## the place on the screen where it happens
var _word := ["", 0.0]
var _sparks := []  ## [from, speed, age]
var _hold := false
var _rung := -1.0

func on() -> bool: return pad != null and is_instance_valid(pad) and h.modal == pad

func _open(k: String, done: Callable, closable: bool) -> void:
	h.close_modal()
	kind = k
	t = 0.0
	hits = beats.map(func(_b: float) -> float: return -1.0)
	pulled = 0.0
	_rung = -1.0
	_hold = false
	_word = ["", 0.0]
	_sparks.clear()
	_done = done
	pad = Control.new()
	pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	pad.mouse_filter = Control.MOUSE_FILTER_STOP
	pad.set_meta("closable", closable)
	pad.draw.connect(_draw)
	pad.gui_input.connect(_input)
	h.modal = pad
	h.add_child(pad)

## A bolt is on its way to somebody. `where` gives their place on the screen, `done` gets how well it was caught.
func bolt(wave: int, where: Callable, done: Callable) -> void:
	beats = [1.0 + fmod(Time.get_ticks_msec() * 0.00137, 0.5) - 0.02 * wave]
	_where = where
	_open("bolt", done, false)

## Five blows on the anvil.
func iron(pic: Texture2D, done: Callable) -> void:
	beats = BEATS.duplicate()
	_pic = pic
	_open("iron", done, true)

func bell() -> void:
	beats = []
	_pic = Tile.picture("items/bell")
	_open("bell", Callable(), true)

func tick(dt: float) -> void:
	if not on():
		pad = null
		return
	t += dt
	_word[1] = maxf(0, _word[1] - dt)
	for x: Array in _sparks: x[2] += dt
	_sparks = _sparks.filter(func(x: Array) -> bool: return x[2] < 0.6)
	for i in beats.size(): if hits[i] < 0 and t > beats[i] + 0.26: hits[i] = 0.0
	if kind == "bell":
		if not _hold and _rung < 0: pulled = maxf(0, pulled - dt * 3)
		if _rung >= 0 and t > _rung + 1.6: _close()
	elif t > beats[-1] + 0.45: _close()
	if pad: pad.queue_redraw()

func score() -> float: return hits.reduce(func(a: float, x: float) -> float: return a + maxf(0, x), 0.0) / maxf(1, hits.size())

func _close() -> void:
	var s := score()
	var cb := _done
	pad = null
	h.close_modal()
	if cb.is_valid(): cb.call(s)

func _input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if kind == "bell":
			if e.pressed: _hold = _rung < 0
			else: _swing()
		elif e.pressed: tap()
	elif e is InputEventMouseMotion and kind == "bell" and _hold: pulled = clampf(pulled + e.relative.x / (pad.size.x * 0.34), 0, 1)

## A tap meets whichever beat is nearest.
func tap() -> void:
	var best := -1
	for i in beats.size(): if hits[i] < 0 and (best < 0 or absf(beats[i] - t) < absf(beats[best] - t)): best = i
	if best < 0 or beats[best] - t > 0.5: return
	var s := Baton.timing(t - beats[best])
	hits[best] = s
	_word = ["On the beat!" if s == 1.0 else ("Almost!" if s > 0.5 else ("Too early" if t < beats[best] else "Too late")), 0.6]
	var c := centre()
	for i in roundi(4 + 14 * s): _sparks.append([c, Vector2.from_angle(randf() * TAU) * randf_range(80, 260) - Vector2(0, 60), 0.0])
	if kind == "iron": h.main.sfx.play("anvil", 0.9 + 0.12 * best + 0.1 * s, -7 if s > 0 else -14)
	else: h.main.sfx.play("hit" if s > 0 else "tap", 1.4, -8)
	Input.vibrate_handheld(roundi(10 + 35 * s))

func _swing() -> void:
	if not _hold: return
	_hold = false
	if pulled < 0.55: return
	_rung = t
	h.main.sfx.play("gong", 0.75, -2)
	Input.vibrate_handheld(90)
	var n := Baton.ring(h.g)
	if n: h.main.save()

func centre() -> Vector2:
	if kind == "bolt": return _where.call()
	return Vector2(pad.size.x / 2, pad.size.y * (0.46 if kind == "iron" else 0.4))

# --- the picture ---

func _text(at: Vector2, s: String, px: int, tint: Color) -> void:
	var font := h.root.theme.default_font if h.root.theme and h.root.theme.default_font else ThemeDB.fallback_font
	var said := Zh.of(s)
	var w := font.get_string_size(said, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	pad.draw_string_outline(font, at - Vector2(w / 2, 0), said, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 6, Look.INK)
	pad.draw_string(font, at - Vector2(w / 2, 0), said, HORIZONTAL_ALIGNMENT_LEFT, -1, px, tint)

func _draw() -> void:
	if pad == null: return
	var c := centre()
	pad.draw_rect(Rect2(Vector2.ZERO, pad.size), Color(0.05, 0.03, 0.08, 0.35 if kind == "bolt" else 0.8))
	match kind:
		"bolt": _bolt(c)
		"iron": _iron(c)
		"bell": _bell(c)
	for x: Array in _sparks:
		var p: Vector2 = x[0] + x[1] * x[2] + Vector2(0, 260) * x[2] * x[2]
		pad.draw_line(p, p - x[1] * 0.04, Color(Color("ffd98a") if kind == "iron" else Color("cfe4ff"), 1.0 - x[2] / 0.6), 3, true)
	if _word[1] > 0: _text(c - Vector2(0, 120), _word[0], 26, Look.GOLD)

func _closing(c: Vector2, tint: Color) -> void:
	pad.draw_arc(c, 46, 0, TAU, 48, Color(tint, 0.95), 5, true)
	for i in beats.size():
		var left: float = beats[i] - t
		if hits[i] >= 0 or left > SHUT or left < -0.26: continue
		var a := 1.0 - maxf(0, left) / SHUT
		pad.draw_arc(c, 46 + 150 * maxf(0, left) / SHUT, 0, TAU, 64, Color(tint.lightened(0.3), 0.25 + 0.75 * a), 3 + 4 * a, true)

func _bolt(c: Vector2) -> void:
	# The cloud feels its way down before it strikes.
	var near := clampf(t / beats[0], 0, 1)
	for k in 3:
		var p := Vector2(c.x + (k - 1) * 70, 0)
		var pts := PackedVector2Array([p])
		var down := (c.y - 60) * near * (1.0 if k == 1 else 0.6)
		for i in range(1, 9): pts.append(Vector2(lerpf(p.x, c.x, i / 8.0 * near) + sin(i * 7.3 + floorf(t * 14) * 3.1 + k) * 16, down * i / 8.0))
		pad.draw_polyline(pts, Color(0.75, 0.86, 1.0, 0.25 + 0.4 * near * float(k == 1)), 3 if k == 1 else 2, true)
	_closing(c - Vector2(0, 20), Color("9cc8ff"))
	_text(Vector2(pad.size.x / 2, pad.size.y * 0.82), "Tap as the ring closes, and catch the bolt", 20, Color("fff3da"))

func _iron(c: Vector2) -> void:
	# An anvil, with the piece glowing on it.
	pad.draw_colored_polygon(PackedVector2Array([c + Vector2(-110, 52), c + Vector2(120, 52), c + Vector2(76, 84), c + Vector2(44, 92), c + Vector2(52, 132), c + Vector2(80, 150), c + Vector2(-80, 150), c + Vector2(-52, 132), c + Vector2(-44, 92), c + Vector2(-72, 84)]), Color("3a3440"))
	pad.draw_line(c + Vector2(-110, 52), c + Vector2(120, 52), Color("8a8496"), 5, true)
	var heat := 0.6 + 0.4 * sin(t * 6)
	pad.draw_circle(c, 78, Color(1.0, 0.45, 0.15, 0.16 * heat), true, -1, true)
	if _pic: pad.draw_texture_rect(_pic, Rect2(c - Vector2(56, 58), Vector2(112, 112)), false, Color(1.0, 0.86, 0.72))
	_closing(c, Color("ffb35c"))
	for i in beats.size():
		var at := Vector2(pad.size.x / 2 + (i - (beats.size() - 1) / 2.0) * 38, c.y + 196)
		pad.draw_circle(at, 12, Color(Look.INK, 0.9), true, -1, true)
		if hits[i] > 0: pad.draw_circle(at, 5 + 6 * hits[i], Look.GOLD, true, -1, true)
		pad.draw_arc(at, 12, 0, TAU, 24, Look.GOLD if hits[i] < 0 else (Look.GOLD if hits[i] > 0 else Look.MUTED), 2, true)
	_text(Vector2(pad.size.x / 2, c.y + 250), "Strike as the rings close", 20, Color("fff3da"))

func _bell(c: Vector2) -> void:
	var swing := sin((t - _rung) * 7) * 0.09 * exp(-(t - _rung)) if _rung >= 0 else 0.0
	pad.draw_line(c - Vector2(150, 150), c - Vector2(-150, 150), Color("5a3420"), 16, true)
	pad.draw_set_transform(c - Vector2(0, 150), swing, Vector2.ONE)
	if _pic: pad.draw_texture_rect(_pic, Rect2(Vector2(-105, 6), Vector2(210, 210)), false)
	pad.draw_set_transform(Vector2.ZERO)
	# The beam hangs beside it, and is drawn back.
	var x := c.x + 88 + (pulled * 70 if _rung < 0 else maxf(0, pulled * 70 - (t - _rung) * 900))
	for i in 2: pad.draw_line(Vector2(c.x + 130 + i * 40, c.y - 150), Vector2(x + 30 + i * 60, c.y + 8), Color("b9a27a"), 3, true)
	pad.draw_line(Vector2(x, c.y + 8), Vector2(x + 130, c.y + 8), Color("3a2114"), 26, true)
	pad.draw_line(Vector2(x + 3, c.y + 4), Vector2(x + 127, c.y + 4), Color("8a5a34"), 14, true)
	if _rung >= 0:
		for i in 3:
			var r := (t - _rung - i * 0.18) * 330
			if r > 0: pad.draw_arc(c + Vector2(0, -10), r, 0, TAU, 72, Color(Look.GOLD, clampf(1.0 - r / 420, 0, 0.8)), 5, true)
	_text(Vector2(pad.size.x / 2, c.y + 170), "Draw the beam back and let it go" if _rung < 0 else "Everybody heard that", 21, Color("fff3da"))
