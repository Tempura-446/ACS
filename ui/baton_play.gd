class_name BatonPlay
extends RefCounted
## Battle by touch (sim/baton.gd): one of ours is dragged and the whole team follows, onto an enemy or to a place; a finger that rests on
## the ground draws a line for them to form up on; and the power of the peak is a sign drawn over the field. While a hand is busy the
## world runs slowly.

const NAMES := {"sword": "A cut", "bell": "A ring", "spring": "A wave"}

var main: Node
var front := Node2D.new()
var mode := ""  ## "", "pull", "line", "sign"
var signing := false  ## the next stroke is a sign
var who := {}  ## one of ours under the finger when it came down
var from := Vector2.ZERO  ## on the screen
var now := Vector2.ZERO
var stroke := PackedVector2Array()  ## the sign so far, on the screen
var _age := 0.0
var _shown := false
var _quiet := false
var _trail := []  ## [canvas points, kind, age]: a sign that worked, fading

func setup(m: Node) -> void:
	main = m
	front.z_index = 69
	front.draw.connect(_draw)
	m.valley.add_child(front)

func on() -> bool:
	var g: Dictionary = main.g
	return main.playing and not g.is_empty() and Battle.on(g) and not main.hud.modal and main.tool == "" and main.casting.is_empty() and main.valley.ghost.is_empty() \
		and not main.hud.draft.on and not Roam.here(g) and g.trib.is_empty()

func busy() -> bool: return mode != ""

func slow() -> bool: return busy() or signing

func tick(dt: float) -> void:
	_age += dt
	for x: Array in _trail: x[2] += dt
	_trail = _trail.filter(func(x: Array) -> bool: return x[2] < 1.2)
	if (busy() or signing) and not on(): cancel()
	if signing and main.g.battle.used: signing = false
	if signing != _quiet:
		_quiet = signing
		main.hud.toasts.modulate.a = 0.0 if signing else 1.0
	if on() and not _shown:
		_shown = true
		if not main.config.get_value("play", "baton", false):
			main.config.set_value("play", "baton", true)
			main.save_settings()
			main.hud.toast("Drag one of ours onto an enemy, and the team follows. Rest a finger on the ground and draw a line, and they form up on it.", "good")
	front.queue_redraw()

func arm() -> void:
	signing = not signing
	main.sfx.play("rise" if signing else "tap", 1.3, -12)

func cancel() -> void:
	mode = ""
	signing = false
	who = {}
	stroke.clear()

# --- the finger ---

func down(p: Vector2) -> void:
	who = {}
	mode = ""
	from = p
	now = p
	if not on() or signing: return
	var d: Dictionary = main.palm.person_at(main.canvas_at(p), main.reach(30.0))
	if d and Baton.fights(main.g, d): who = d

## A finger has moved. Says whether that was for us.
func move(p: Vector2) -> bool:
	if not on(): return false
	now = p
	if signing:
		mode = "sign"
		if stroke.is_empty(): stroke.append(from)
		if stroke[-1].distance_to(p) > 3: stroke.append(p)
	elif mode == "" and who and from.distance_to(p) > 10: _take("pull")
	return mode != ""

## A finger rests: on one of ours it takes the team, on the ground it begins a line.
func rest() -> void:
	if not on() or signing or busy(): return
	_take("pull" if who else "line")

func _take(k: String) -> void:
	mode = k
	main._glide = Vector2.ZERO
	main.hud.close_sheet()
	main.sfx.play("rise", 1.3, -14)
	Input.vibrate_handheld(14)

func _tile(p: Vector2) -> Vector2: return Art.ground_at(main.canvas_at(p))

func enemy_at(p: Vector2) -> Dictionary:
	var out := {}
	var far: float = main.reach(44.0)
	for e: Dictionary in main.g.enemies:
		if not main.valley.figs.has("e%d" % e.id): continue
		var l: float = (main.valley.figs["e%d" % e.id].position - Vector2(0, 28)).distance_to(main.canvas_at(p))
		if l < far:
			far = l
			out = e
	return out

## The ends of the line as it would be now. A team that is pulled to a place stands across the way to the enemy.
func ends() -> Array:
	if mode == "line": return [_tile(from), _tile(now)]
	var at := _tile(now)
	var way: Vector2 = (Battle._middle(main.g.enemies) - at).normalized().orthogonal() * 1.6
	return [at - way, at + way]

func release() -> void:
	var g: Dictionary = main.g
	var k := mode
	var points := stroke.duplicate()
	var ours := Baton.with(g, who.id) if who else []
	var foe := enemy_at(now) if k == "pull" else {}
	var x := ends() if k in ["pull", "line"] else []
	mode = ""
	stroke.clear()
	match k:
		"sign": _cast(points)
		"pull", "line":
			if foe:
				if Baton.send(g, ours, foe):
					main.sfx.play("hit", 1.2, -10)
					main.valley.speak(who.id, "That one. Come on!", 1.8)
				return
			if k == "line" and x[0].distance_to(x[1]) < 1.0: return
			var no := Baton.line_problem(g, x[0], x[1])
			if no:
				main.hud.toast(no, "bad")
				main.sfx.play("bad", 1.2, -11)
				return
			if Baton.line(g, x[0], x[1], ours):
				main.sfx.play("good", 1.2, -9)
				Input.vibrate_handheld(20)
	who = {}

func _cast(points: PackedVector2Array) -> void:
	var k := Baton.read(points)
	if k == "":
		main.hud.toast("The air did not take that. A cut is straight, a ring closes, a wave goes up and down.", "info")
		main.sfx.play("bad", 1.3, -13)
		return
	var on_ground := []
	var kept := PackedVector2Array()
	for p: Vector2 in points:
		kept.append(main.canvas_at(p))
		on_ground.append(Art.ground_at(kept[-1]))
	if Baton.cast(main.g, k, on_ground):
		signing = false
		_trail.append([kept, k, 0.0])
		main.sfx.play("gong", {"sword": 1.5, "bell": 0.9, "spring": 1.3}[k], -5)
		main.linger(0.9)
		main.valley.shake = 0.6
		Input.vibrate_handheld(60)

# --- the picture ---

const HUE := {"sword": Color("ffe9a8"), "bell": Color("ffc36b"), "spring": Color("9ff0b4")}

func _draw() -> void:
	if not main.playing or main.g.is_empty(): return
	var z: float = 1.0 / main.cam.zoom.x
	for x: Array in _trail: _glow(x[0], HUE[x[1]], (1.0 - x[2] / 1.2), z)
	if not Battle.on(main.g): return
	_orders(z)
	if mode == "pull": _pull(z)
	elif mode == "line": _line(z)
	elif mode == "sign":
		var c := PackedVector2Array()
		for p: Vector2 in stroke: c.append(main.canvas_at(p))
		_glow(c, HUE.get(Baton.read(stroke), Color("e8f4ff")), 1.0, z)
	if signing: _legend(z)

func _glow(p: PackedVector2Array, tint: Color, a: float, z: float) -> void:
	if p.size() < 2: return
	front.draw_polyline(p, Color(tint, 0.22 * a), 26 * z, true)
	front.draw_polyline(p, Color(tint, 0.5 * a), 12 * z, true)
	front.draw_polyline(p, Color(Color.WHITE, 0.9 * a), 4 * z, true)
	front.draw_circle(p[-1], 7 * z, Color(1, 1, 1, a), true, -1, true)

func _ring(at: Vector2, r: float, tint: Color) -> void:
	var pts := PackedVector2Array()
	for i in 33: pts.append(at + Vector2.from_angle(i * TAU / 32) * Vector2(r, r * 0.5))
	front.draw_colored_polygon(pts.slice(0, 32), Color(tint, 0.16))
	front.draw_polyline(pts, tint, 2.5, true)

## What has been told stays to be seen: the line with its two flags, and a mark under whoever a team goes for.
func _orders(z: float) -> void:
	for t: Dictionary in Baton.told(main.g):
		if t.kind == "line": _ribbon(t.a, t.b, Color(Look.GOLD, 0.6), z)
		else:
			var e := Baton.foe(main.g, t)
			if e and main.valley.figs.has("e%d" % e.id): _ring(main.valley.figs["e%d" % e.id].position, 24 + 3 * sin(_age * 5), Look.CINNABAR.lightened(0.2))

func _ribbon(a: Vector2, b: Vector2, tint: Color, z: float) -> void:
	var p := Art.iso(a)
	var q := Art.iso(b)
	front.draw_line(p, q, Color(Look.INK, tint.a * 0.7), 9 * z, true)
	front.draw_line(p, q, tint, 4.5 * z, true)
	for x: Vector2 in [p, q]:
		front.draw_line(x, x - Vector2(0, 40), Color(Look.INK, tint.a), 4 * z, true)
		var wave := sin(_age * 4.0 + x.x) * 3
		front.draw_colored_polygon(PackedVector2Array([x - Vector2(0, 40), x - Vector2(-22, 36 + wave), x - Vector2(-20, 27 + wave), x - Vector2(0, 24)]), Color(Look.CINNABAR.lightened(0.1), minf(1, tint.a * 1.4)))

func _mine(ids: Array) -> void:
	for id: int in ids: if main.valley.figs.has("d%d" % id): _ring(main.valley.figs["d%d" % id].position, 19, Look.GOLD)

func _pull(z: float) -> void:
	var g: Dictionary = main.g
	var ids := Baton.with(g, who.id)
	_mine(ids)
	var mid := Vector2.ZERO
	var n := 0
	for id: int in ids: if main.valley.figs.has("d%d" % id):
		mid += main.valley.figs["d%d" % id].position
		n += 1
	if n: mid /= n
	var foe := enemy_at(now)
	var to: Vector2 = main.valley.figs["e%d" % foe.id].position if foe else main.canvas_at(now)
	var tint := Look.CINNABAR.lightened(0.25) if foe else Look.GOLD
	if mid.distance_to(to) > 30:
		var way := (to - mid).normalized()
		front.draw_line(mid, to - way * 16, Color(Look.INK, 0.6), 11 * z, true)
		front.draw_line(mid, to - way * 16, tint, 6 * z, true)
		front.draw_colored_polygon(PackedVector2Array([to, to - way * 24 + way.orthogonal() * 13, to - way * 24 - way.orthogonal() * 13]), tint)
	if foe: _ring(to, 30 + 3 * sin(_age * 8), tint)
	else:
		var x := ends()
		var bad := Baton.line_problem(g, x[0], x[1]) != ""
		_ribbon(x[0], x[1], Look.tone("bad") if bad else Look.GOLD, z)
		if not bad: _places([ids], x[0], x[1])

func _line(z: float) -> void:
	var x := ends()
	var bad := Baton.line_problem(main.g, x[0], x[1]) != ""
	_ribbon(x[0], x[1], Look.tone("bad") if bad else Look.GOLD, z)
	if bad or x[0].distance_to(x[1]) < 1.0: return
	var groups := Baton.takes(main.g, x[0], x[1])
	for ids: Array in groups: _mine(ids)
	_places(groups, x[0], x[1])

## Where each of them would stand.
func _places(groups: Array, a: Vector2, b: Vector2) -> void:
	var g: Dictionary = main.g
	var way := (b - a).normalized().orthogonal()
	if way.dot(Battle._middle(g.enemies) - a.lerp(b, 0.5)) < 0: way = -way
	for i in groups.size():
		var ids: Array = groups[i]
		var f := Zhen.mine(g, "us", ids[0])
		for k in ids.size():
			var p := a.lerp(b, (i + 0.5) / groups.size()) + Zhen.spot(f.form, k, ids.size(), way) * Zhen.WIDE if f else a.lerp(b, 0.5 if ids.size() == 1 else k / float(ids.size() - 1))
			_ring(Art.iso(p), 11, Color(Look.tone("good"), 0.85))

## The three signs there are, over the field until one is drawn.
func _legend(z: float) -> void:
	var by: Transform2D = main.get_viewport().get_canvas_transform().affine_inverse()
	var view: Vector2 = main.get_viewport().get_visible_rect().size
	var font := preload("res://fonts/alegreya-sans-latin-700-normal.woff2") as Font
	var up: float = main.hud.top.get_global_rect().end.y + 14
	var wide := minf(view.x - 20, 400)
	var at := Vector2((view.x - wide) / 2, up)
	front.draw_set_transform(by * at, 0, Vector2.ONE * z)
	front.draw_style_box(Look.box(Color(Look.LACQUER.darkened(0.4), 0.92), 14, 0, Look.GOLD, 2), Rect2(0, 0, wide, 112))
	var i := 0
	for k: String in Battle.ACTS:
		var c := Vector2(wide * (i + 0.5) / 3, 44)
		var pts := PackedVector2Array()
		var upto := fmod(_age * 0.7 + i * 0.33, 1.4)
		for j in 33:
			var t := j / 32.0
			if t > upto: break
			match k:
				"sword": pts.append(c + Vector2(lerpf(-34, 34, t), lerpf(18, -18, t)))
				"bell": pts.append(c + Vector2.from_angle(-PI / 2 + t * TAU * 0.97) * Vector2(28, 24))
				_: pts.append(c + Vector2(lerpf(-38, 38, t), sin(t * TAU * 1.5) * 17))
		if pts.size() > 1:
			front.draw_polyline(pts, Color(HUE[k], 0.35), 11, true)
			front.draw_polyline(pts, HUE[k], 4, true)
			front.draw_circle(pts[-1], 5, Color.WHITE, true, -1, true)
		var text := Zh.of(Battle.ACTS[k][0])
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		front.draw_string(font, Vector2(c.x - w / 2, 98), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("fff3da"))
		i += 1
	front.draw_set_transform(Vector2.ZERO)
