class_name ScenePlay
extends RefCounted
## What happens in the valley, as the player sees and touches it (sim/scenes.gd): a round seal over everybody who has something to settle,
## with the time that is left as its rim; the same seal at the edge of the screen while it is out of sight; strangers who can be led
## in or out by hand; and the answers as pictures, with those it is about in full view above them.

const HIGH := 124.0  ## how far over the ground a seal floats
const SIDE := 22.0
## What an answer brings, by the words in it: the first that fits is its picture.
const SIGNS := [["spirit stone", "icons/spirit"], ["rice", "icons/rice"], ["timber", "icons/wood"], ["ore", "icons/ore"], ["stone", "icons/stone"], ["herb", "icons/herbs"], ["hide", "icons/hide"], ["meal", "icons/meals"],
	["disciple", "tenets/kin"], ["joins", "tenets/kin"], ["bond", "things/bowl"], ["relations", "tenets/letters"], ["qi", "things/censer"], ["insight", "items/page"], ["learn", "items/page"], ["health", "things/needles"], ["hurt", "things/needles"],
	["attack", "tenets/sword"], ["raid", "tenets/sword"], ["ripen", "things/hoe"], ["rested", "things/pillow"], ["loyal", "tenets/hearth"], ["mood", "tenets/hearth"], ["nothing", "tenets/road"]]
const BURDEN := -7  ## stands for the burden among the seals
const RIM := {"burden": "e0523c", "pair": "ff9a5c", "gate": "9ad9b8", "thing": "8fc8ff", "one": "f5cc66"}

var main: Node
var front := Node2D.new()
var held := {}  ## {s, u}: a stranger the hand is leading
var at := Vector2.ZERO
var goal := {}
var _age := 0.0
var _quiet := false
var _shown := false
var _said := {}  ## sid to [when the next line comes, how many there were]
var _seals := []  ## [sid, where on the screen]: as drawn, to be touched

func setup(m: Node) -> void:
	main = m
	front.z_index = 68
	front.draw.connect(_draw)
	m.valley.add_child(front)

func on() -> bool:
	var g: Dictionary = main.g
	return main.playing and not g.is_empty() and g.has("scenes") and Scenes.home(g) and g.enemies.is_empty() and g.trib.is_empty()

func tick(dt: float, running: bool) -> void:
	_age += dt
	if held and (not on() or not Scenes.find(main.g, held.s.sid) or main._touch.size() != 1): _let_go()
	if on() and running: _talk(dt)
	# While a scene is being looked at, no news lies over it.
	var quiet: bool = main.hud.modal != null and main.hud.modal.has_meta("valley")
	if quiet != _quiet:
		_quiet = quiet
		for c: Control in [main.hud.alerts, main.hud.toasts]: c.modulate.a = 0.0 if quiet else 1.0
	front.queue_redraw()

## Those in it say what they have to say, one after the other, while somebody can see them.
func _talk(dt: float) -> void:
	var g: Dictionary = main.g
	if g.scenes and not _shown and not main.hud.modal:
		_shown = true
		if not main.config.get_value("play", "scene", false):
			main.config.set_value("play", "scene", true)
			main.save_settings()
			main.hud.toast("Something is going on in the valley. Tap the round seal, or carry somebody there to see to it.", "good")
	for s: Dictionary in g.scenes:
		if s.kind not in ["pair", "gate"] or not Scenes.SAY.has("hot" if s.hot else s.id): continue
		if s.kind == "pair" and not Scenes.there(g, s): continue
		if not _said.has(s.sid): _said[s.sid] = [0.6, 0]
		var t: Array = _said[s.sid]
		t[0] -= dt
		if t[0] > 0: continue
		var who: int = s.who[t[1] % 2] if s.kind == "pair" else s.guests[t[1] % s.guests.size()].id
		main.valley.speak(who, Scenes.line(g, s, t[1]), 2.6)
		t[1] += 1
		t[0] = 3.0 if s.kind == "pair" else 9.0

# --- the picture ---

func _over(s: Dictionary) -> Vector2:
	var g: Dictionary = main.g
	var figs: Dictionary = main.valley.figs
	var id := ""
	if s.kind == "gate" and s.guests: id = "g%d" % s.guests[0].id
	elif s.kind == "one" or s.kind == "pair" and not Scenes.there(g, s): id = "d%d" % s.who[0]
	if figs.has(id): return figs[id].position
	return Art.iso(Scenes.spot(g, s) + Vector2(0.5, 0.5))

func _draw() -> void:
	_seals.clear()
	if not on() or main.hud.draft.on: return
	var g: Dictionary = main.g
	var z: float = main.cam.zoom.x
	var by: Transform2D = main.get_viewport().get_canvas_transform()
	var view: Rect2 = _room()
	for s: Dictionary in g.scenes + _burden():
		var foot := _over(s)
		if s.sid == BURDEN: _weight(foot)
		elif s.thing: _thing(s, foot)
		if s.kind == "pair" and Scenes.there(g, s): _anger(foot)
		if held and held.s.sid == s.sid or main.palm.busy() or main.hud.modal or main.valley.ghost: continue
		var c := by * (foot - Vector2(0, HIGH if s.kind != "thing" else 46.0))
		var out := not view.has_point(c)
		if out: c = c.clamp(view.position, view.end)
		for x: Array in _seals: if x[1].distance_to(c) < SIDE * 2.1: c.y = x[1].y + SIDE * 2.2
		_seals.append([s.sid, c])
		front.draw_set_transform(by.affine_inverse() * c, 0, Vector2.ONE / z)
		_seal(s, (by * foot - c).angle() if out else INF)
	front.draw_set_transform(Vector2.ZERO)
	if held: _draw_held(z)

## The part of the screen no bar lies on, for the middles of the seals.
func _room() -> Rect2:
	var hud: Hud = main.hud
	var view: Vector2 = main.get_viewport().get_visible_rect().size
	var up: float = hud.alerts.get_global_rect().end.y if hud.alerts.visible and hud.alerts.get_child_count() else hud.top.get_global_rect().end.y
	var r := Rect2(Vector2(SIDE + 10, up + SIDE + 12), Vector2.ZERO)
	r.end = Vector2(view.x - SIDE - (66 if hud.map_bar.visible else 10), maxf(up + 120, view.y - 64 - SIDE - 24))
	return r

func _seal(s: Dictionary, way: float) -> void:
	var tint := Color(RIM[s.kind])
	var bob := sin(_age * 2.4 + s.sid) * 2.0 if way == INF else 0.0
	var c := Vector2(0, bob)
	var tip := way if way != INF else PI / 2
	var t := Vector2.from_angle(tip)
	front.draw_colored_polygon(PackedVector2Array([c + t * (SIDE + 11), c + t.rotated(0.5) * (SIDE + 1), c + t.rotated(-0.5) * (SIDE + 1)]), tint)
	front.draw_circle(c, SIDE + 3.5, Color(Look.INK, 0.9), true, -1, true)
	front.draw_circle(c, SIDE, Look.LACQUER.darkened(0.3), true, -1, true)
	if s.sid == BURDEN: _picture(c, Burden.what(main.g).pic)
	elif s.thing: _picture(c, {"flowers": "simples/orchid", "book": "items/page", "rain": "items/talisman-rain"}[s.thing])
	else:
		var d: Dictionary = s.guests[0].person if s.guests else Person.any(main.g, s.who[0])
		var other := Person.any(main.g, s.who[1]) if s.kind == "pair" else {}
		if d: _face(c, d, 0 if not other else -1)
		if other:
			_face(c, other, 1)
			front.draw_line(c + Vector2(4, -SIDE + 1), c + Vector2(-4, SIDE - 1), tint, 2.5, true)
	front.draw_arc(c, SIDE + 1.5, -PI / 2, -PI / 2 + TAU, 40, Color(tint, 0.3), 3.0, true)
	front.draw_arc(c, SIDE + 1.5, -PI / 2, -PI / 2 + TAU * (Burden.left(main.g) if s.sid == BURDEN else Scenes.left(main.g, s)), 40, tint, 3.0, true)

## The burden in the shape of a scene, so that its seal is drawn and touched like the others.
func _burden() -> Array:
	if not Burden.on(main.g): return []
	return [{"sid": BURDEN, "kind": "burden", "thing": "burden", "at": main.g.burden.now.at, "who": [], "guests": [], "id": ""}]

## A dark breath over the ground where it weighs.
func _weight(foot: Vector2) -> void:
	for i in 4:
		var k := fmod(_age * 0.22 + i / 4.0, 1.0)
		var pts := PackedVector2Array()
		for j in 24: pts.append(foot + Vector2.from_angle(j * TAU / 24) * Vector2(1, 0.5) * (14.0 + 46.0 * k))
		front.draw_colored_polygon(pts, Color(0.32, 0.05, 0.06, 0.2 * (1.0 - k)))

func go_burden(high := false) -> void:
	for s: Dictionary in _burden(): go(s, high)

func _picture(c: Vector2, what: String) -> void:
	var tex: Texture2D = main.palm._image(what)
	if tex: front.draw_texture_rect(tex, Rect2(c - Vector2(15, 15), Vector2(30, 30)), false)

## A face in the round, or half of it: -1 left, 1 right.
func _face(c: Vector2, d: Dictionary, half: int) -> void:
	var tex: Texture2D = Portraits.texture(Portraits.pick(d))
	if not tex: return
	var pts := PackedVector2Array()
	var uv := PackedVector2Array()
	var r := SIDE - 1.0
	var tall := tex.get_size().x / tex.get_size().y
	for i in 25:
		var p := Vector2.from_angle(PI / 2 + PI * i / 24.0 * (1 if half <= 0 else -1) * (2 if half == 0 else 1)) * r
		pts.append(c + p)
		var shift := 0.22 * half
		uv.append(Vector2(0.5 - shift * 0.9 + p.x / r * 0.36, 0.33 + p.y / r * 0.36 * tall))
	if half == 0:
		pts.remove_at(24)
		uv.remove_at(24)
	front.draw_colored_polygon(pts, Color.WHITE, uv, tex)

## Raised voices: short strokes over their heads.
func _anger(foot: Vector2) -> void:
	for side: float in [-1.0, 1.0]:
		var k := fmod(_age * 1.3 + (0.5 if side > 0 else 0.0), 1.0)
		var c := foot + Vector2(16 * side, -64 - k * 10)
		var a := sin(k * PI)
		for i in 3:
			var v := Vector2.from_angle(-PI / 2 + (i - 1) * 0.6 + side * 0.35)
			front.draw_line(c + v * 4, c + v * (10 + 3 * a), Color(Look.INK, a), 5, true)
			front.draw_line(c + v * 4, c + v * (10 + 3 * a), Color(Color("ff8a5c"), a), 2.5, true)

func _thing(s: Dictionary, foot: Vector2) -> void:
	var beat := 0.5 + 0.5 * sin(_age * 2.0)
	if s.thing == "rain":
		for i in 46:
			var a := i * 2.399
			var far := sqrt(i / 46.0) * 78.0
			var fall := fposmod(i * 37.7 + _age * 190.0, 130.0)
			var p := foot + Vector2(cos(a) * far, sin(a) * far * 0.5 - 130 + fall)
			front.draw_line(p, p + Vector2(-1, 9), Color(0.72, 0.95, 0.85, 0.65 * sin(fall / 130.0 * PI)), 1.6, true)
		return
	for i in 3:
		var pts := PackedVector2Array()
		for j in 25: pts.append(foot + Vector2.from_angle(j * TAU / 24) * Vector2(1, 0.5) * (13.0 + i * 8 + beat * 3))
		front.draw_colored_polygon(pts.slice(0, 24), Color(0.5, 0.78, 1.0, 0.13) if s.thing == "flowers" else Color(1.0, 0.85, 0.5, 0.13))
	var tex: Texture2D = main.palm._image("simples/orchid" if s.thing == "flowers" else "items/page")
	if not tex: return
	for p: Vector2 in [Vector2(-10, -1), Vector2(11, 1), Vector2(0, 5)] if s.thing == "flowers" else [Vector2(0, 2)]:
		front.draw_texture_rect(tex, Rect2(foot + p - Vector2(12, 21), Vector2(24, 24)), false)

# --- touching it ---

## A tap on a seal, on somebody who waits, or on what lies there.
func tap(screen: Vector2, c: Vector2) -> bool:
	if not on() or not main.g.event.is_empty(): return false
	for x: Array in _seals:
		if x[1].distance_to(screen) > SIDE + 10: continue
		var s: Dictionary = Scenes.find(main.g, x[0]) if x[0] != BURDEN else (_burden() + [{}])[0]
		if not s: continue
		# Out of sight, the seal leads there first.
		if not main.get_viewport().get_visible_rect().grow_individual(0, -90, 0, -90).has_point(main.get_viewport().get_canvas_transform() * _over(s)):
			main.sfx.play("tap")
			go(s)
		else: open(s)
		return true
	for s: Dictionary in main.g.scenes:
		if s.guests.any(func(u: Dictionary) -> bool: return main.valley.figs.has("g%d" % u.id) and (main.valley.figs["g%d" % u.id].position - Vector2(0, 28)).distance_to(c) < main.reach(28)) \
			or s.thing and s.thing != "rain" and _over(s).distance_to(c) < main.reach(26):
			open(s)
			return true
	return false

## Those it is about stand in the upper part of the picture, over the board.
func go(s: Dictionary, high := false) -> void:
	main._glide = Vector2.ZERO
	var to := _over(s) - Vector2(0, 30) + (Vector2(0, main.get_viewport().get_visible_rect().size.y * 0.2 / main.cam.zoom.y) if high and not main.hud.wide else Vector2.ZERO)
	var tw: Tween = main.create_tween()
	tw.tween_property(main.cam, "position", to, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func open(s: Dictionary) -> void:
	var g: Dictionary = main.g
	if s.sid == BURDEN:
		main.hud.close_sheet()
		go(s, true)
		main.hud.long_road.burden()
		return
	var x := Scenes.letter(g, s.sid)
	if not x: return
	main.hud.close_sheet()
	if Tray.open(g, x): main.hud._show_event()
	else: main.hud.toast("%s. Time has settled it before you could." % x.title, "info")

## Whoever is outside and rests under the finger is taken by the sleeve.
func lift(c: Vector2) -> bool:
	if not on(): return false
	for s: Dictionary in main.g.scenes: for u: Dictionary in s.guests:
		var id := "g%d" % u.id
		if not main.valley.figs.has(id) or (main.valley.figs[id].position - Vector2(0, 28)).distance_to(c) > main.reach(32): continue
		if Scenes.ways(main.g, s) == [-1, -1]: continue
		held = {"s": s, "u": u}
		at = main.valley.figs[id].position
		goal = {"way": 0, "i": -1, "no": "", "text": ""}
		main.hud.close_sheet()
		main.hud.stand_aside(true)
		main.sfx.play("rise", 1.5, -14)
		Input.vibrate_handheld(18)
		return true
	return false

func _let_go() -> void:
	held = {}
	main.hud.stand_aside(false)

func carry(dt: float, finger: Vector2) -> void:
	main.palm._slide(dt, finger)
	at = at.lerp(main.canvas_at(finger) - Vector2(0, Palm.HIGH) / main.cam.zoom.x, 1.0 - exp(-dt * 22.0))
	var was: int = goal.get("way", 0)
	goal = Scenes.lead(main.g, held.s, Art.ground_at(at))
	if goal.way and goal.way != was:
		main.sfx.play("tap", 1.4, -16)
		Input.vibrate_handheld(8)

func release() -> void:
	var g: Dictionary = main.g
	var s: Dictionary = held.s
	var to := Vector2i(Art.ground_at(at).floor())
	var how := goal
	var ok := World.reachable(g, to.x, to.y)
	_let_go()
	if how.way == 0:
		main.sfx.play("tap")
		return
	if how.no:
		main.hud.toast(how.no, "bad")
		main.sfx.play("bad", 1.2, -11)
		return
	# They are answered where they are set down, and stay or walk off from there.
	if ok: for u: Dictionary in s.guests: u.merge({"pos": Vector2(to), "path": []}, true)
	if Scenes.settle(g, s, how.i): main.sfx.play("good" if how.way > 0 else "tap", 1.1, -9)

## Whoever is led floats on the cloud, after the valley has placed them.
func pose(u: Dictionary, f: Node2D) -> void:
	if held and held.u.id == u.id:
		f.position = at + Vector2(0, -6 + sin(_age * 3.0) * 2.0)
		f.z_index = 69
	elif f.z_index == 69: f.z_index = 0

func _draw_held(z: float) -> void:
	var g: Dictionary = main.g
	StatureArt.cloud(front, at + Vector2(0, 4), 25.0, 1.0)
	var c := Vector2(World.center(g))
	var gate := Vector2(Scenes.threshold(g))
	var ways := Scenes.ways(g, held.s)
	# Two arrows from the gate: in, towards the hall, and out, down the road.
	for i in 2:
		if ways[i] < 0: continue
		var dir := (c - gate).normalized() * (1.0 if i == 0 else -1.0)
		var here: bool = goal.way == (1 if i == 0 else -1)
		var tint := Look.tone("good") if i == 0 else Look.CINNABAR.lightened(0.15)
		for k in 3:
			var p := gate + dir * (4.5 + k * 1.6 + fmod(_age * 1.6, 1.6))
			var a := Art.iso(p)
			var v := (Art.iso(p + dir) - a).normalized()
			var side := v.orthogonal() * 13
			front.draw_polyline(PackedVector2Array([a - v * 9 + side, a, a - v * 9 - side]), Color(tint, 0.95 if here else 0.5), 5, true)
	if goal.way == 0: return
	var font := preload("res://fonts/alegreya-sans-latin-700-normal.woff2") as Font
	var text := Zh.of(goal.no if goal.no else goal.text)
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	var tint := Look.CINNABAR if goal.no else (Look.tone("good") if goal.way > 0 else Look.GOLD)
	front.draw_set_transform(at - Vector2(0, 96), 0, Vector2.ONE / maxf(z, 0.35))
	front.draw_style_box(Look.box(Color(Look.LACQUER.darkened(0.4), 0.94), 17, 0, tint, 2), Rect2(-w / 2 - 14, -18, w + 28, 36))
	front.draw_string(font, Vector2(-w / 2, 6), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("fff3da"))
	front.draw_set_transform(Vector2.ZERO)

# --- the answers ---

static func sign_of(said: String) -> String:
	var low := said.to_lower()
	var best := "tenets/road"
	var first := 9999
	for x: Array in SIGNS:
		var i := low.find(x[0])
		if i >= 0 and i < first:
			first = i
			best = x[1]
	return best

## The board under the scene. The valley stays as it is above it.
func board(s: Dictionary) -> void:
	var h: Hud = main.hud
	var g: Dictionary = main.g
	var e := Events.view(g)
	var v := h._scene(e.title, e.text)
	(h.modal.get_child(0) as ColorRect).color = Color(0.05, 0.02, 0.02, 0.08)
	h.modal.set_meta("valley", true)
	go(s, true)
	main.sfx.play("good", 0.7)
	var all := []
	for i: int in e.options.size():
		var o: Array = e.options[i]
		var how: Control = h.lab(o[1] if o[2] else (o[3] if o.size() > 3 else "You do not have enough"), 14, Look.MUTED if o[2] else Look.tone("bad"))
		(how as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		all.append(h.tile(Tile.pic(func() -> Texture2D: return Tile.picture(sign_of(o[1])), Vector2(64, 58)), o[0], func() -> void:
			if not o[2]: return
			answer(i), {"soft": not o[2], "lines": 3, "under": how}))
	v.add_child(h.grid(all, mini(3, all.size()) if all.size() != 4 else 2))
	if Tray.may(g): v.add_child(h.btn("Leave them to it" if s.kind == "pair" else "Not now", func() -> void:
		Tray.lay(g)
		h.close_modal()
		main.save()))

func answer(i: int) -> void:
	var g: Dictionary = main.g
	var s := Scenes.now(g)
	main.sfx.play("good", 1.1, -8)
	for id: int in s.get("who", []): main.palm.react[id] = [true, 0.0]
	Events.choose(g, i)
	Scenes.sweep(g)
	main.hud.close_modal()
