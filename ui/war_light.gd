class_name WarLight
extends Node2D
## What a battle looks like from above. Everyone in a formation stands on a lit seat, lines of light join them in the shape
## of the formation, and the array turns under whoever leads it. Arts, spells and treasures cross the field as beams with
## something flying in them, and every weapon leaves its own mark in the air. `under` lies beneath the figures and this lies over them; neither touches the figures.

const LIFE := {"swing": 0.42, "beam": 0.55, "joint": 1.15, "spark": 0.4, "ring": 0.6}
const THEIRS := Color("ff4a3d")
const GATHER := 0.4  ## seconds of a joint strike before it leaves

static var simple := false  ## fewer, plainer lights, for phones that cannot keep up

var g := {}
var under := Node2D.new()
var spots := {}  ## where each figure stands on the screen, "d1" or "e1"
var live: Array[Dictionary] = []
var _t := 0.0
var _since := 1.0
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

## Something from one place to another. `with` is what flies in it: a weapon, a treasure, or only light.
func beam(a: Vector2, b: Vector2, color: Color, with := "") -> void:
	_add({"kind": "beam", "a": a, "b": b, "color": color, "with": with})

## Many as one: light runs from every seat to the leader, and then out.
func joint(from: Array, lead: Vector2, to: Array, color: Color, with := ["sword"]) -> void:
	_add({"kind": "joint", "from": from, "a": lead, "to": to, "color": color, "with": with})

## One blow with whatever is in their hand.
func swing(a: Vector2, b: Vector2, color: Color, with: String, big := 1.0) -> void:
	_add({"kind": "swing", "a": a, "b": b, "color": color, "with": with, "big": big})

func spark(at: Vector2, color: Color, much := 1.0) -> void:
	_add({"kind": "spark", "a": at, "color": color, "much": much})

func _add(x: Dictionary) -> void:
	x.age = 0.0
	x.seed = randi() % 997
	live.append(x)
	if live.size() > (14 if simple else 48): live.pop_front()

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
	# The lights on the ground turn slowly: thirty times a second is as smooth to the eye, and they are dear to draw.
	_since += dt
	if under.visible and _since > 0.03:
		_since = 0.0
		under.queue_redraw()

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
			for k in 1 if simple else 2: under.draw_texture_rect(_glow, box, false, Color(0.02, 0.03, 0.09, 0.62 * side[1]))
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
	if simple: return
	# a low wall of light rising from the rim
	var rim := _hex(at, r)
	for i in 6: under.draw_polygon(PackedVector2Array([rim[i], rim[i + 1], rim[i + 1] - Vector2(0, 15), rim[i] - Vector2(0, 15)]), PackedColorArray([Color(c, 0.38 * lit), Color(c, 0.38 * lit), Color(c, 0), Color(c, 0)]))

func _link(a: Vector2, b: Vector2, c: Color, lit: float) -> void:
	if not simple:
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
	for i in 0 if simple else 24:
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
						# What everybody in the formation carries flies with it.
						for i in 2 if simple else mini(5, maxi(3, x.with.size())): _thing(x.with[i % x.with.size()], (x.a as Vector2).lerp(p, clampf(k / 0.3 - i * 0.13, 0, 1)) + Vector2(0, (i - 1) * 9), (p - x.a).angle(), x.color, a, 1.35, k)
						if go >= 1: _burst(p, x.color, clampf((k - 0.2) / 0.8, 0, 1), 2.4, x.seed)
			"swing": _swing(x, u)
			"spark": _burst(x.a, x.color, u, x.much, x.seed)

func _ray(a: Vector2, b: Vector2, c: Color, k: float, wide: float) -> void:
	if a.distance_to(b) < 1: return
	if simple:
		draw_line(a, b, Color(c.lightened(0.3), k), 3.4 * wide)
		return
	draw_line(a, b, Color(c, 0.2 * k), 13 * wide, true)
	draw_line(a, b, Color(c, 0.55 * k), 5 * wide, true)
	draw_line(a, b, Color(c.lightened(0.75), k), 1.9 * wide, true)

func _flyer(x: Dictionary, go: float) -> void:
	var at: Vector2 = (x.a as Vector2).lerp(x.b, go)
	var way: float = (x.b - x.a).angle()
	_thing(x.with, at, way, x.color, 1.0, 1.1, go)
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
	for i in 5 if simple else int(7 + 5 * much):
		var way := Vector2.from_angle(fposmod(seed_ * 0.37 + i * 2.399, TAU))
		var far := (9.0 + fposmod(i * 7.7 + seed_, 15.0)) * much * sqrt(u) * 1.5
		var p := at + way * far * Vector2(1, 0.75) + Vector2(0, 16 * u * u)
		draw_line(p, p - way * 5 * fade * much, Color(c.lightened(0.55 if i % 2 else 0.1), fade), 1.8, not simple)
	if much > 1.5:
		var pts := PackedVector2Array()
		for i in 33: pts.append(at + Vector2.from_angle(i * TAU / 32) * Vector2(1, 0.5) * 52 * sqrt(u))
		draw_polyline(pts, Color(c, fade), 5 * fade + 1, true)

# --- weapons ---

## The weapon itself, made of light, flying point first.
func _thing(with: String, at: Vector2, way: float, c: Color, k: float, big: float, u: float) -> void:
	var pale := Color(c.lightened(0.7), k)
	var mid := Color(c.lightened(0.25), k)
	match with:
		"", "light": return
		"sword", "blade", "knife", "flying", "twins", "darts", "saber", "great":
			_blade(at, way, c, k, big * {"knife": 0.65, "twins": 0.75, "darts": 0.45, "great": 1.3}.get(with, 1.0))
			return
		"hammer", "orb", "axe": draw_set_transform(at, u * 14.0, Vector2.ONE * big)
		"flute", "fist", "zither": draw_set_transform(at, 0, Vector2.ONE * big)
		_: draw_set_transform(at, way, Vector2.ONE * big)
	match with:
		"spear", "halberd":
			draw_polygon(PackedVector2Array([Vector2(-62, 0), Vector2(-20, -2.6), Vector2(-20, 2.6)]), PackedColorArray([Color(c, 0), Color(c, 0.7 * k), Color(c, 0.7 * k)]))
			draw_line(Vector2(-30, 0), Vector2(10, 0), mid, 2.4)
			draw_colored_polygon(PackedVector2Array([Vector2(27, 0), Vector2(15, -5), Vector2(8, 0), Vector2(15, 5)]), pale)
			draw_line(Vector2(7, -4), Vector2(1, -9), Color(THEIRS, k), 2)
			draw_line(Vector2(7, 4), Vector2(1, 9), Color(THEIRS, k), 2)
		"axe":
			draw_line(Vector2(-14, 0), Vector2(8, 0), mid, 3)
			draw_colored_polygon(PackedVector2Array([Vector2(2, -3), Vector2(6, -14), Vector2(17, -9), Vector2(17, 5), Vector2(8, 3)]), pale)
		"hammer":
			draw_line(Vector2(-14, 0), Vector2(6, 0), mid, 3)
			draw_colored_polygon(PackedVector2Array([Vector2(5, -10), Vector2(18, -10), Vector2(18, 10), Vector2(5, 10)]), pale)
			draw_polyline(PackedVector2Array([Vector2(5, -10), Vector2(18, -10), Vector2(18, 10), Vector2(5, 10), Vector2(5, -10)]), Color(c, k), 2)
		"fan", "parasol":
			for i in 5:
				var d := Vector2.from_angle((i - 2) * 0.3)
				draw_line(d * 3, d * 20, mid if i % 2 else pale, 4)
			draw_arc(Vector2.ZERO, 20, -0.7, 0.7, 10, pale, 2.4)
		"staff", "whip": draw_line(Vector2(-22, 0), Vector2(20, 0), pale, 3.4)
		"bow", "pen":
			draw_line(Vector2(-24, 0), Vector2(10, 0), mid, 2.2)
			draw_colored_polygon(PackedVector2Array([Vector2(18, 0), Vector2(8, -4), Vector2(8, 4)]), pale)
		"flute", "zither": for i in 2: _note(Vector2(i * 13 - 7, sin(u * 12 + i * 2) * 6), pale if i else mid)
		"fist": _palm(Vector2.ZERO, 1.0, c, k)
		"claw": for i in 3: draw_arc(Vector2(0, (i - 1) * 7), 15, -0.8, 0.8, 8, pale if i == 1 else mid, 2.6)
		"orb":
			draw_circle(Vector2.ZERO, 9, mid)
			draw_circle(Vector2(-2, -2), 5, pale)
			draw_arc(Vector2.ZERO, 14, 0, 4.4, 16, Color(c, 0.8 * k), 2)
	draw_set_transform(Vector2.ZERO)

func _note(at: Vector2, c: Color) -> void:
	draw_circle(at, 3.6, c)
	draw_line(at + Vector2(3, 0), at + Vector2(3, -14), c, 1.8)
	draw_line(at + Vector2(3, -14), at + Vector2(9, -10), c, 2.6)

## An open hand, fingers up.
func _palm(at: Vector2, big: float, c: Color, k: float) -> void:
	var pale := Color(c.lightened(0.6), 0.85 * k)
	draw_circle(at + Vector2(0, 2) * big, 25 * big, Color(c, 0.16 * k))
	draw_colored_polygon(PackedVector2Array([at + Vector2(-8, -1) * big, at + Vector2(8, -1) * big, at + Vector2(7, 9) * big, at + Vector2(3, 14) * big, at + Vector2(-4, 14) * big, at + Vector2(-8, 8) * big]), pale)
	for i in 4: draw_line(at + Vector2(-6 + i * 4, 0) * big, at + Vector2(-6.6 + i * 4.4, -17 + absf(i - 1.4) * 2.6) * big, pale, 2.9 * big)
	draw_line(at + Vector2(6, 6) * big, at + Vector2(12, -3) * big, pale, 3.0 * big)

## A sickle of light: the edge of a blade that has already passed. From one angle to another, thickest in the middle.
func _sickle(at: Vector2, r: float, from: float, to: float, thick: float, c: Color, k: float) -> void:
	var rim := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in 13:
		var t := i / 12.0
		var d := Vector2.from_angle(lerpf(from, to, t)) * Vector2(1, 0.72)
		rim.append(at + d * r)
		inner.append(at + d * (r - thick * sin(t * PI)))
	if absf(to - from) < 0.15: return
	for i in 12: draw_primitive(PackedVector2Array([rim[i], rim[i + 1], inner[i + 1], inner[i]]), PackedColorArray([Color(c.lightened(0.65), k), Color(c.lightened(0.65), k), Color(c, 0.1 * k), Color(c, 0.1 * k)]), PackedVector2Array())
	draw_polyline(rim, Color(c.lightened(0.8), k), 2.2, not simple)

func _swing(x: Dictionary, u: float) -> void:
	var a: Vector2 = x.a
	var b: Vector2 = x.b
	var c: Color = x.color
	var big: float = x.big
	var way := (b - a).angle()
	var dir := (b - a).normalized()
	var side := 1.0 if x.seed % 2 else -1.0
	var fade := 1.0 - maxf(0, u - 0.4) / 0.6
	match x.with:
		"sword", "saber", "great":
			var go := clampf(u / 0.35, 0, 1)
			_sickle(b - dir * 14, 34 * big, way - 1.5 * side, way + (3.0 * go - 1.5) * side, 15 * big, c, fade)
			if big > 1.3 or x.with == "great": _sickle(b - dir * 18, 44 * big, way + 1.3 * side, way + (1.3 - 2.6 * go) * side, 9 * big, c, fade * 0.7)
		"knife", "twins":
			for s: float in [-1.0, 1.0]:
				var d := Vector2(1, 0.8 * s).normalized() * 17 * big
				draw_line(b - d, (b - d).lerp(b + d, clampf(u / 0.25, 0, 1)), Color(c.lightened(0.6), fade), 2.6, not simple)
		"spear", "halberd":
			var tip := a.lerp(b + dir * 20 * big, clampf(u / 0.22, 0, 1))
			var out := dir.orthogonal()
			var w := 4.5 * big * fade
			draw_primitive(PackedVector2Array([a, tip + out * w, tip - out * w]), PackedColorArray([Color(c, 0), Color(c, 0.75 * fade), Color(c, 0.75 * fade)]), PackedVector2Array())
			draw_line(a.lerp(tip, 0.4), tip, Color(c.lightened(0.75), fade), 2.2 * big, not simple)
			_thing("spear", tip - dir * 14, way, c, fade, 0.8 * big, u)
			for i in 1 if simple else 3:
				var r := (6 + i * 5 + u * 14) * big
				var ring := PackedVector2Array()
				for j in 17: ring.append(tip - dir * (4 + i * 15) + (out * sin(j * TAU / 16) + dir * cos(j * TAU / 16) * 0.35) * r)
				draw_polyline(ring, Color(c.lightened(0.4), fade * (0.8 - i * 0.2)), 1.6, true)
		"axe":
			var go := clampf(u / 0.3, 0, 1)
			_sickle(b - Vector2(0, 18) * big, 38 * big, -PI * 0.5 - 1.1 * side, -PI * 0.5 + (2.9 * go - 1.1) * side, 20 * big, c, fade)
			if go >= 1.0:
				var k := (u - 0.3) / 0.7
				for i in 4: draw_line(b + Vector2(0, 14), b + Vector2(0, 14) + Vector2.from_angle(-0.5 - i * 0.7) * (10 + 26 * k) * big, Color(c.lightened(0.5), 1.0 - k), 2)
		"staff":
			for s: float in [-1.0, 1.0]:
				var turn := way + (u * 9.0 + (0.0 if s > 0 else PI)) * side
				_sickle(b - dir * 10, 27 * big, turn - 1.1 * side, turn, 6 * big, c, fade)
				draw_line(b - dir * 10, b - dir * 10 + Vector2.from_angle(turn) * Vector2(1, 0.72) * 27 * big, Color(c.lightened(0.7), fade), 3)
		"whip":
			var go := clampf(u / 0.4, 0, 1)
			var line := PackedVector2Array()
			for i in 15:
				var t := i / 14.0 * go
				line.append(a.lerp(b + dir * 10, t) + dir.orthogonal() * sin(t * 9.0 - u * 14.0) * 15 * (1.0 - t * 0.5) * side * big)
			draw_polyline(line, Color(c, 0.5 * fade), 5, not simple)
			draw_polyline(line, Color(c.lightened(0.65), fade), 2, not simple)
			if go >= 1.0: draw_arc(b, (6 + (u - 0.4) * 40) * big, 0, TAU, 14, Color(c.lightened(0.6), fade), 2)
		"bow", "pen", "flying":
			var go := clampf(u / 0.3, 0, 1)
			var tip := a.lerp(b, go)
			draw_line(a.lerp(tip, 0.35), tip, Color(c, 0.55 * fade), 3 * big, not simple)
			if x.with == "flying": _blade(tip, way, c, fade, big)
			else: _thing("bow", tip, way, c, fade, big, u)
			if go >= 1.0: for i in 2 if simple else 5: draw_line(b, b + Vector2.from_angle(way + (i - 2) * 0.5) * (8 + 26 * (u - 0.3)) * big, Color(c.lightened(0.6), fade * 0.8), 1.8)
		"darts":
			for i in 2 if simple else 4:
				var k := clampf(u * 3.2 - i * 0.22, 0, 1)
				if k > 0.0 and k < 1.0: _blade(a.lerp(b + dir.orthogonal() * (i - 1.5) * 8, k), way, c, 1.0, 0.42 * big)
				elif k >= 1.0: draw_circle(b + dir.orthogonal() * (i - 1.5) * 8, 3 * big * fade, Color(c.lightened(0.5), fade))
		"zither":
			for i in 2 if simple else 3:
				var k := clampf(u * 1.6 - i * 0.16, 0, 1)
				if k <= 0.0: continue
				var at := a.lerp(b, k)
				_sickle(at - dir * 20, (20 + 20 * k) * big, way - 0.7, way + 0.7, 5 * big, c, (1.0 - k) * 1.3)
				_note(at + Vector2(0, sin(k * 9 + i) * 10 - 8), Color(c.lightened(0.7), minf(1, (1.0 - k) * 2)))
		"hammer":
			var foot := b + Vector2(0, 22)
			if u < 0.3:
				var k := u / 0.3
				draw_set_transform(b + Vector2(0, -58 * (1.0 - k * k)) * big, side * (0.9 - k), Vector2.ONE * 1.15 * big)
				draw_line(Vector2(0, -34), Vector2(0, -6), Color(c.lightened(0.2), k), 4)
				draw_colored_polygon(PackedVector2Array([Vector2(-15, -8), Vector2(15, -8), Vector2(15, 8), Vector2(-15, 8)]), Color(c.lightened(0.65), k))
				draw_polyline(PackedVector2Array([Vector2(-15, -8), Vector2(15, -8), Vector2(15, 8), Vector2(-15, 8), Vector2(-15, -8)]), Color(c, k), 2)
				draw_set_transform(Vector2.ZERO)
				return
			var k := (u - 0.3) / 0.7
			for r: float in [30.0, 48.0]:
				var ring := PackedVector2Array()
				for i in 25: ring.append(foot + Vector2.from_angle(i * TAU / 24) * Vector2(1, 0.5) * r * big * sqrt(k))
				draw_polyline(ring, Color(c.lightened(0.3), 1.0 - k), 4 * (1 - k) + 1, not simple)
			for i in 3 if simple else 7:
				# the ground splits
				var d := Vector2.from_angle(i * TAU / 7 + x.seed) * Vector2(1, 0.5)
				var m := foot + d * 17 * big + d.orthogonal() * (4 if i % 2 else -4)
				draw_polyline(PackedVector2Array([foot + d * 5, m, foot + d * 34 * big]), Color(c.lightened(0.6), 1.0 - k), 2)
				var up := foot + d * (14 + 20 * k) * big - Vector2(0, (26 + i % 3 * 9) * sin(k * PI) * big)
				draw_rect(Rect2(up - Vector2(2.5, 2.5), Vector2(5, 5)), Color(c.darkened(0.15), 1.0 - k))
		"fan", "parasol":
			for i in 2 if simple else 4:
				var k := clampf(u * 1.5 - i * 0.13, 0, 1)
				if k <= 0: continue
				var at := a.lerp(b + dir * 18, k)
				_sickle(at - dir * 26, (22 + 26 * k) * big, way - 0.85, way + 0.85, (7 + 4 * k) * big, c, (1.0 - k) * 1.2 if k > 0.2 else k * 4)
			for i in 0 if simple else 5:
				var k := fposmod(u * 1.4 + i * 0.17, 1.0)
				var at := a.lerp(b, k) + dir.orthogonal() * (i - 2) * (5 + 11 * k)
				draw_line(at, at - dir * 15, Color(c.lightened(0.6), fade * sin(k * PI)), 1.8)
		"flute":
			for i in 2 if simple else 4:
				var k := clampf(u * 1.8 - i * 0.2, 0, 1)
				if k <= 0: continue
				var at := a.lerp(b, k)
				var ring := PackedVector2Array()
				for j in 21: ring.append(at + Vector2.from_angle(j * TAU / 20) * Vector2(1, 0.85) * (7 + 17 * k) * big)
				draw_polyline(ring, Color(c.lightened(0.35), minf(0.95, (1.0 - k) * 3) * fade), 2.4, not simple)
				_note(at + Vector2(0, sin(k * 9 + i) * 9 - 6), Color(c.lightened(0.7), minf(1, (1.0 - k) * 2)))
		"claw":
			for i in 3:
				var from := b + Vector2(-17 * side, -22 + i * 5) * big + Vector2(i * 11 * side, 0) - Vector2(11 * side, 0)
				var to := from + Vector2(17 * side, 36) * big
				var k := clampf(u / 0.3 - i * 0.12, 0, 1)
				if k <= 0: continue
				var pts := PackedVector2Array()
				for j in 9: pts.append(from.lerp(to, k * j / 8.0) + Vector2(sin(j / 8.0 * PI) * 7 * side, 0))
				draw_polyline(pts, Color(c, 0.6 * fade), 6 * big, not simple)
				draw_polyline(pts, Color(c.lightened(0.7), fade), 2.4 * big, not simple)
		_:
			_palm(b - dir * 8 * (1.0 - u), (0.7 + 0.7 * u) * big, c, fade)
			for i in 4 if simple else 9:
				var d := Vector2.from_angle(i * TAU / 9 + x.seed)
				draw_line(b + d * (15 + 14 * u) * big, b + d * (21 + 22 * u) * big, Color(c.lightened(0.5), fade), 2)
