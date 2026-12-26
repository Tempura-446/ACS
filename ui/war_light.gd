class_name WarLight
extends Node2D
## What a battle looks like from above. Everyone in a formation stands on a lit seat, lines of light join them in the shape
## of the formation, and the array turns under whoever leads it. Arts, spells and treasures cross the field as beams with
## something flying in them. `under` lies beneath the figures and this lies over them; neither touches the figures.

const LIFE := {"beam": 0.55, "joint": 1.15, "spark": 0.4, "ring": 0.6}
const THEIRS := Color("ff4a3d")
const GATHER := 0.4  ## seconds of a joint strike before it leaves

var g := {}
var under := Node2D.new()
var spots := {}  ## where each figure stands on the screen, "d1" or "e1"
var live: Array[Dictionary] = []
var _t := 0.0
var _lit := {"us": 0.0, "them": 0.0}
var _was := {"us": "", "them": ""}
var _glow: GradientTexture2D

func _init() -> void:
	under.draw.connect(_ground)
	var fade := Gradient.new()
	fade.colors = [Color.WHITE, Color(1, 1, 1, 0)]
	_glow = GradientTexture2D.new()
	_glow.gradient = fade
	_glow.fill = GradientTexture2D.FILL_RADIAL
	_glow.fill_from = Vector2(0.5, 0.5)
	_glow.fill_to = Vector2(1.0, 0.5)

func clear() -> void:
	live.clear()
	_lit = {"us": 0.0, "them": 0.0}

static func ink(el: String, foe := false) -> Color:
	if foe: return THEIRS
	return {"metal": Color("ffe08a"), "wood": Color("5cf08c"), "water": Color("38c8ff"), "fire": Color("ff7a2e"), "earth": Color("e8a94c")}.get(el, Color("6fdcff"))

## Something from one place to another. `with` is what flies in it: a blade, a treasure, or only light.
func beam(a: Vector2, b: Vector2, color: Color, with := "") -> void:
	_add({"kind": "beam", "a": a, "b": b, "color": color, "with": with})

## Many as one: light runs from every seat to the leader, and then out.
func joint(from: Array, lead: Vector2, to: Array, color: Color) -> void:
	_add({"kind": "joint", "from": from, "a": lead, "to": to, "color": color})

func spark(at: Vector2, color: Color, much := 1.0) -> void:
	_add({"kind": "spark", "a": at, "color": color, "much": much})

func _add(x: Dictionary) -> void:
	x.age = 0.0
	x.seed = randi() % 997
	live.append(x)
	if live.size() > 48: live.pop_front()

func tick(dt: float, game: Dictionary, figs: Dictionary) -> void:
	g = game
	_t += dt
	for x in live: x.age += dt
	live = live.filter(func(x: Dictionary) -> bool: return x.age < LIFE[x.kind])
	var fighting: bool = not g.enemies.is_empty() and Battle.on(g)
	for side: String in _lit:
		var form: String = g.battle.now.get(side, "") if fighting else ""
		if form: _was[side] = form
		_lit[side] = move_toward(_lit[side], float(form != ""), dt * 2.2)
	spots = {}
	_seated = {}
	if fighting:
		for id: String in figs: if id[0] in ["d", "e"]: spots[id] = figs[id].position
		for d: Dictionary in Battle.standing(g, false): _seated["d%d" % d.id] = true
		for e: Dictionary in Battle.standing(g, true): _seated["e%d" % e.id] = true
	visible = not live.is_empty()
	under.visible = _lit.us > 0 or _lit.them > 0
	if visible: queue_redraw()
	if under.visible: under.queue_redraw()

# --- under the figures ---

var _seated := {}

func _in(id: String) -> bool: return _seated.has(id)

func _ground() -> void:
	if g.is_empty() or g.enemies.is_empty(): return
	# The ground goes dark under a formation, or the light would be lost on bright grass.
	for side: Array in [["d", _lit.us], ["e", _lit.them]]:
		var box := Rect2()
		for id: String in spots: if id[0] == side[0] and _in(id): box = Rect2(spots[id], Vector2.ZERO) if box == Rect2() else box.expand(spots[id])
		if box != Rect2():
			box = box.grow_individual(150, 95, 150, 95)
			for k in 2: under.draw_texture_rect(_glow, box, false, Color(0.02, 0.03, 0.09, 0.62 * side[1]))
	_array(Battle.standing(g, false), "d%d", _lit.us, _was.us, false)
	_array(Battle.standing(g, true), "e%d", _lit.them, _was.them, true)

func _array(all: Array, mark: String, lit: float, form: String, foe: bool) -> void:
	if lit <= 0 or all.size() < 3 or form == "": return
	var at := []
	for x: Dictionary in all: if spots.has(mark % x.id): at.append([spots[mark % x.id], x])
	if at.size() < 3: return
	var head := Battle.leads(all)
	var lead := 0
	for i in at.size(): if at[i][1].id == head.id: lead = i
	var ready: float = clampf(g.battle.joint.them if foe else g.battle.joint.us, 0, Battle.JOINT) / Battle.JOINT
	var base := THEIRS if foe else Color("35c4ff")
	_wheel(at[lead][0], base, lit, ready, form)
	for l: Array in links(form, at.map(func(x: Array) -> Vector2: return x[0]), lead): _link(at[l[0]][0], at[l[1]][0], base, lit * (0.55 + 0.45 * ready))
	for x: Array in at: _seat(x[0], ink(Elements.strikes(x[1]) if not foe else "", foe), lit, x[1] == head)

## Which seats are joined, as pairs of places in `at`. Each formation has its own figure, however people happen to stand.
static func links(form: String, at: Array, lead: int) -> Array:
	var out := []
	var mid: Vector2 = at.reduce(func(v: Vector2, p: Vector2) -> Vector2: return v + p, Vector2.ZERO) / at.size()
	var rest: Array = range(at.size()).filter(func(i: int) -> bool: return i != lead)
	match form:
		"sword":
			# A spine through the leader, and a guard across it.
			rest.sort_custom(func(a: int, b: int) -> bool: return at[a].distance_to(at[lead]) < at[b].distance_to(at[lead]))
			for i in rest.size(): out.append([rest[i], lead if i < 3 else rest[i - 2]])
		"crane":
			# Two wings, each a chain from the leader outwards.
			var left: Array = rest.filter(func(i: int) -> bool: return at[i].x < at[lead].x)
			var right: Array = rest.filter(func(i: int) -> bool: return at[i].x >= at[lead].x)
			for wing: Array in [left, right]:
				wing.sort_custom(func(a: int, b: int) -> bool: return absf(at[a].x - at[lead].x) < absf(at[b].x - at[lead].x))
				for i in wing.size(): out.append([wing[i], wing[i - 1] if i else lead])
		_:
			# A ring around the middle. In the Five Elements the star inside it is drawn as well.
			var ring: Array = range(at.size())
			ring.sort_custom(func(a: int, b: int) -> bool: return (at[a] - mid).angle() < (at[b] - mid).angle())
			for i in ring.size(): out.append([ring[i], ring[(i + 1) % ring.size()]])
			if form == "five" and ring.size() >= 5: for i in ring.size(): out.append([ring[i], ring[(i + 2) % ring.size()]])
			elif form == "five" or ring.size() > 4: for i: int in rest: out.append([i, lead])
	return out

func _hex(at: Vector2, r: float, turn := 0.0) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 7: out.append(at + Vector2.from_angle(i * TAU / 6 + turn) * Vector2(r, r * 0.5))
	return out

func _seat(at: Vector2, c: Color, lit: float, head: bool) -> void:
	var r := (27.0 if head else 22.0) * (0.6 + 0.4 * lit)
	var pulse := 0.85 + 0.15 * sin(_t * 4 + at.x)
	under.draw_texture_rect(_glow, Rect2(at - Vector2(r * 1.9, r), Vector2(r * 3.8, r * 2)), false, Color(c, 0.55 * lit * pulse))
	under.draw_colored_polygon(_hex(at, r).slice(0, 6), Color(c, 0.3 * lit))
	under.draw_polyline(_hex(at, r), Color(c, 0.35 * lit), 6, true)
	under.draw_polyline(_hex(at, r), Color(c, 0.95 * lit), 2.4, true)
	under.draw_polyline(_hex(at, r * 0.68), Color(c.lightened(0.4), 0.6 * lit * pulse), 1.2, true)
	# a low wall of light rising from the rim
	var rim := _hex(at, r)
	for i in 6: under.draw_polygon(PackedVector2Array([rim[i], rim[i + 1], rim[i + 1] - Vector2(0, 15), rim[i] - Vector2(0, 15)]), PackedColorArray([Color(c, 0.38 * lit), Color(c, 0.38 * lit), Color(c, 0), Color(c, 0)]))

func _link(a: Vector2, b: Vector2, c: Color, lit: float) -> void:
	under.draw_line(a, b, Color(c, 0.16 * lit), 9, true)
	under.draw_line(a, b, Color(c, 0.45 * lit), 3.4, true)
	under.draw_line(a, b, Color(c.lightened(0.6), 0.8 * lit), 1.2, true)
	for k in 2:
		var u := fposmod(_t * 0.7 + k * 0.5 + a.y * 0.01, 1.0)
		under.draw_circle(a.lerp(b, u), 2.6, Color(1, 1, 1, 0.85 * lit * sin(u * PI)))

## The array itself, flat on the ground under the leader: rings, spokes and the eight trigrams, turning. The outer ring
## fills as the next joint strike comes closer.
func _wheel(at: Vector2, c: Color, lit: float, ready: float, form: String) -> void:
	var r := 62.0 * (0.7 + 0.3 * lit)
	var flat := Vector2(1, 0.5)
	under.draw_texture_rect(_glow, Rect2(at - Vector2(r * 1.5, r * 0.75), Vector2(r * 3, r * 1.5)), false, Color(c, 0.3 * lit))
	for x: Array in [[1.0, 2.0, 0.75], [0.93, 1.0, 0.5], [0.66, 1.4, 0.6], [0.36, 1.0, 0.45]]:
		var pts := PackedVector2Array()
		for i in 49: pts.append(at + Vector2.from_angle(i * TAU / 48) * flat * r * x[0])
		under.draw_polyline(pts, Color(c, x[2] * lit), x[1], true)
	var spin := _t * 0.5
	for i in 24:
		var d := Vector2.from_angle(i * TAU / 24 - spin * 0.7)
		under.draw_line(at + d * flat * r * 0.93, at + d * flat * r, Color(c, 0.6 * lit), 1.2, true)
	for i in 8:
		var a := i * TAU / 8 + spin
		var out := Vector2.from_angle(a)
		var side := out.orthogonal()
		for k in 3:
			var mid := out * r * (0.72 + k * 0.065)
			var half := side * r * 0.12
			if i >> k & 1: under.draw_line(at + (mid - half) * flat, at + (mid + half) * flat, Color(c.lightened(0.3), 0.9 * lit), 1.8, true)
			else: for s: float in [-1.0, 1.0]: under.draw_line(at + (mid + half * s) * flat, at + (mid + half * s * 0.25) * flat, Color(c.lightened(0.3), 0.9 * lit), 1.8, true)
	var n: int = {"tortoise": 6, "sword": 3, "crane": 4, "five": 5}[form]
	for turn in 2 if n != 5 else 1:
		var pts := PackedVector2Array()
		for i in n + 1: pts.append(at + Vector2.from_angle(i * TAU / n * (2 if n == 5 else 1) - spin * 1.4 + turn * PI / n) * flat * r * 0.64)
		under.draw_polyline(pts, Color(c.lightened(0.2), 0.7 * lit), 1.4, true)
	if ready > 0.02:
		var pts := PackedVector2Array()
		for i in int(48 * ready) + 2: pts.append(at + Vector2.from_angle(-PI / 2 + minf(i / 48.0, ready) * TAU) * flat * r * 1.07)
		under.draw_polyline(pts, Color(c.lightened(0.55), lit), 3, true)

# --- over the figures ---

func _draw() -> void:
	for x in live:
		var u: float = x.age / LIFE[x.kind]
		match x.kind:
			"beam":
				var go := clampf(x.age / 0.2, 0, 1)
				_ray(x.a, (x.a as Vector2).lerp(x.b, go), x.color, 1.0 - maxf(0, u - 0.36) / 0.64, 1.0)
				if go < 1: _flyer(x, go)
				else: _burst(x.b, x.color, clampf((x.age - 0.2) / 0.35, 0, 1), 1.0, x.seed)
			"joint":
				if x.age < GATHER:
					var k: float = x.age / GATHER
					for p: Vector2 in x.from: _ray(p, p.lerp(x.a, k), x.color, k, 0.7)
					draw_texture_rect(_glow, Rect2(x.a - Vector2(46, 46) * k, Vector2(92, 92) * k), false, Color(x.color.lightened(0.3), 0.8 * k))
				else:
					var k: float = (x.age - GATHER) / (LIFE.joint - GATHER)
					var go := clampf(k / 0.2, 0, 1)
					var a := 1.0 - maxf(0, k - 0.35) / 0.65
					for p: Vector2 in x.to:
						_ray(x.a, (x.a as Vector2).lerp(p, go), x.color, a, 2.6)
						for i in 3: _blade((x.a as Vector2).lerp(p, clampf(k / 0.3 - i * 0.16, 0, 1)) + Vector2(0, (i - 1) * 9), (p - x.a).angle(), x.color, a, 1.3)
						if go >= 1: _burst(p, x.color, clampf((k - 0.2) / 0.8, 0, 1), 2.4, x.seed)
			"spark": _burst(x.a, x.color, u, x.much, x.seed)

func _ray(a: Vector2, b: Vector2, c: Color, k: float, wide: float) -> void:
	if a.distance_to(b) < 1: return
	draw_line(a, b, Color(c, 0.2 * k), 13 * wide, true)
	draw_line(a, b, Color(c, 0.55 * k), 5 * wide, true)
	draw_line(a, b, Color(c.lightened(0.75), k), 1.9 * wide, true)

func _flyer(x: Dictionary, go: float) -> void:
	var at: Vector2 = (x.a as Vector2).lerp(x.b, go)
	var way: float = (x.b - x.a).angle()
	if x.with == "blade": _blade(at, way, x.color, 1.0, 1.0)
	draw_texture_rect(_glow, Rect2(at - Vector2(15, 15), Vector2(30, 30)), false, Color(x.color.lightened(0.4), 0.9))

## A sword on its own, point first, with the air behind it still glowing.
func _blade(at: Vector2, way: float, c: Color, k: float, big: float) -> void:
	draw_set_transform(at, way, Vector2.ONE * big)
	draw_polygon(PackedVector2Array([Vector2(-46, 0), Vector2(-8, -3.5), Vector2(-8, 3.5)]), PackedColorArray([Color(c, 0), Color(c, 0.7 * k), Color(c, 0.7 * k)]))
	draw_colored_polygon(PackedVector2Array([Vector2(17, 0), Vector2(11, -2.8), Vector2(-9, -2.8), Vector2(-9, 2.8), Vector2(11, 2.8)]), Color(c.lightened(0.7), k))
	draw_line(Vector2(-9, -6), Vector2(-9, 6), Color(c.lightened(0.3), k), 2.4, true)
	draw_line(Vector2(-9, 0), Vector2(-16, 0), Color(c.lightened(0.1), k), 2.2, true)
	draw_set_transform(Vector2.ZERO)

func _burst(at: Vector2, c: Color, u: float, much: float, seed_: int) -> void:
	if u >= 1: return
	var fade := 1.0 - u
	var r := 15.0 * much * (0.6 + u)
	draw_texture_rect(_glow, Rect2(at - Vector2(r, r) * 1.4, Vector2(r, r) * 2.8), false, Color(c, 0.75 * fade))
	for i in int(7 + 5 * much):
		var way := Vector2.from_angle(fposmod(seed_ * 0.37 + i * 2.399, TAU))
		var far := (9.0 + fposmod(i * 7.7 + seed_, 15.0)) * much * sqrt(u) * 1.5
		var p := at + way * far * Vector2(1, 0.75) + Vector2(0, 16 * u * u)
		draw_line(p, p - way * 5 * fade * much, Color(c.lightened(0.55 if i % 2 else 0.1), fade), 1.8, true)
	if much > 1.5:
		var pts := PackedVector2Array()
		for i in 33: pts.append(at + Vector2.from_angle(i * TAU / 32) * Vector2(1, 0.5) * 52 * sqrt(u))
		draw_polyline(pts, Color(c, fade), 5 * fade + 1, true)
