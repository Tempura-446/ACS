class_name HandsPlay
extends RefCounted
## The big moments done by hand (sim/baton.gd): a bolt that is caught as the ring closes, iron that is struck in time, and the great bell
## that is rung by pulling back the beam. Whoever lets the moment pass gets exactly what they would have had without it.

const SHUT := 0.9  ## seconds a ring takes to close
const BEATS := [1.1, 1.85, 2.5, 3.1, 3.6]

var h: Hud
var pad: Control = null
var kind := ""  ## "bolt", "iron", "bell", "bellows", "water"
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
var heat := 0.3  ## how hot the coals are, 0 to 1
var _even := 0.0  ## seconds the fire was just right

const FIRE := 6.5  ## seconds at the bellows
const COOL := 3.0  ## seconds until the water has taken all the heat
const BAND := 0.13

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

## Hold to blow, let go to let it sink, and stay where the iron is the right colour.
func bellows(pic: Texture2D, done: Callable) -> void:
	beats = []
	_pic = pic
	heat = 0.3
	_even = 0.0
	_open("bellows", done, true)

## Where the right heat is just now.
func right() -> float: return 0.62 + 0.14 * sin(t * 1.1) + 0.05 * sin(t * 2.7)

## It goes into the water white. One touch takes it out, and the colour it has then is what it will be.
func water(pic: Texture2D, done: Callable) -> void:
	beats = []
	_pic = pic
	_open("water", done, true)
	h.main.sfx.play("bubble", 0.7)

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
	elif kind == "bellows":
		heat = clampf(heat + (0.62 if _hold else -0.42) * dt, 0, 1)
		if absf(heat - right()) < BAND and t > 0.8: _even += dt
		if _hold and _sparks.size() < 40: _sparks.append([centre() + Vector2(randf_range(-60, 60), 90), Vector2(randf_range(-40, 40), -randf_range(120, 300)), 0.0])
		if t > FIRE: _close()
	elif kind == "water":
		if t > COOL: _close()
	elif t > beats[-1] + 0.45: _close()
	if pad: pad.queue_redraw()

func score() -> float:
	if kind == "bellows": return clampf(_even / (FIRE - 1.6), 0, 1)
	if kind == "water": return clampf(t / COOL, 0, 1)
	return hits.reduce(func(a: float, x: float) -> float: return a + maxf(0, x), 0.0) / maxf(1, hits.size())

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
		elif kind == "bellows": _hold = e.pressed
		elif kind == "water":
			if e.pressed and t > 0.35: _close()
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
	return Vector2(pad.size.x / 2, pad.size.y * (0.4 if kind == "bell" else 0.46))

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
		"bellows": _fire(c)
		"water": _pool(c)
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

static func glow(v: float) -> Color:
	return Color("3a2a30").lerp(Color("c8321e"), clampf(v * 2.2, 0, 1)).lerp(Color("ffb347"), clampf(v * 2.2 - 1.0, 0, 1)).lerp(Color("fff6dc"), clampf(v * 4.0 - 3.0, 0, 1))

func _fire(c: Vector2) -> void:
	# Tongues of flame: round below, thin above, each swaying in its own time.
	for layer in 3:
		for i in 9:
			var x := (i - 4) * 27.0
			var tall := (50 + 165 * heat) * (0.8 + 0.2 * sin(t * 8 + i * 2.1)) * (1.0 - absf(i - 4) * 0.13) * (1.0 - layer * 0.26)
			for n in 9:
				var up := n / 8.0
				pad.draw_circle(c + Vector2(x + sin(t * 6 + i * 1.7 + up * 3.0) * 11 * up, 108 - tall * up), (21 - layer * 5) * (1.0 - up * 0.82), Color([Color("e0401c"), Color("ff8a2b"), Color("ffe08a")][layer], 0.2), true, -1, true)
	pad.draw_rect(Rect2(c + Vector2(-140, 106), Vector2(280, 34)), Color("2c2228"))
	for i in 12: pad.draw_circle(c + Vector2(-126 + i * 23, 112 + (i % 2) * 8), 12, glow(heat * (0.7 + 0.2 * sin(t * 5 + i))), true, -1, true)
	if _pic: pad.draw_texture_rect(_pic, Rect2(c - Vector2(64, 70), Vector2(128, 128)), false, Color.WHITE.lerp(glow(heat), 0.65))
	# How hot it is, and how hot it ought to be.
	var bar := Rect2(c + Vector2(-150, 176), Vector2(300, 20))
	pad.draw_rect(bar.grow(3), Look.INK)
	for i in 30: pad.draw_rect(Rect2(bar.position + Vector2(i * 10, 0), Vector2(10, 20)), glow(i / 30.0))
	var ok := absf(heat - right()) < BAND
	pad.draw_rect(Rect2(bar.position + Vector2((right() - BAND) * 300, -7), Vector2(BAND * 600, 34)), Look.GOLD if ok else Color("fff3da"), false, 3)
	pad.draw_colored_polygon(PackedVector2Array([bar.position + Vector2(heat * 300, 22), bar.position + Vector2(heat * 300 - 10, 40), bar.position + Vector2(heat * 300 + 10, 40)]), Color("fff3da"))
	pad.draw_arc(c, 128, -PI / 2, -PI / 2 + TAU * clampf(t / FIRE, 0, 1), 48, Color(Look.GOLD, 0.6), 4, true)
	_text(Vector2(pad.size.x / 2, c.y + 262), "Hold to blow, and stay inside the frame", 20, Color("fff3da"))

func _pool(c: Vector2) -> void:
	var left := 1.0 - clampf(t / COOL, 0, 1)
	pad.draw_circle(c + Vector2(0, 20), 132, Color("20394a"), true, -1, true)
	for i in 4: pad.draw_arc(c + Vector2(0, 20), 40 + fmod(t * 50 + i * 34, 132 - 40), 0, TAU, 48, Color(0.7, 0.86, 0.95, 0.28), 2, true)
	if _pic: pad.draw_texture_rect(_pic, Rect2(c - Vector2(64, 50), Vector2(128, 128)), false, Color.WHITE.lerp(glow(left), 0.25 + 0.6 * left))
	for i in 10:
		var up := fmod(t * 0.7 + i * 0.13, 1.0)
		pad.draw_circle(c + Vector2(sin(i * 4.1) * 80 + sin(t * 2 + i) * 8, -20 - up * 190), 14 + 26 * up, Color(0.9, 0.94, 1.0, 0.2 * (1 - up) * (0.35 + left)), true, -1, true)
	# The three colours it goes through.
	var from := 0.0
	for i in Smithy.WATER.size():
		var to: float = minf(1, Smithy.WATER[i][0])
		pad.draw_arc(c + Vector2(0, 20), 150, -PI / 2 + TAU * from + 0.03, -PI / 2 + TAU * to - 0.03, 40, [Color("f4d27a"), Color("b58bd6"), Color("7fb2e6")][i], 12, true)
		var mid := Vector2.from_angle(-PI / 2 + TAU * (from + to) / 2) * 184
		_text(c + Vector2(0, 26) + mid, Smithy.WATER[i][2], 24, Color("fff3da"))
		from = to
	pad.draw_circle(c + Vector2(0, 20) + Vector2.from_angle(-PI / 2 + TAU * (1 - left)) * 150, 10, Color.WHITE, true, -1, true)
	_text(Vector2(pad.size.x / 2, c.y + 262), "Touch to take it out of the water", 20, Color("fff3da"))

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
