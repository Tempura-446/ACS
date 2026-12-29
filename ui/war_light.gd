class_name WarLight
extends Node2D
## What a battle looks like from above. Everyone in a formation stands on a lit seat, lines of light join them in the shape
## of the formation, and the array turns under whoever leads it. Arts, spells and treasures cross the field as beams with
## something flying in them, and every weapon leaves its own mark in the air. `under` lies beneath the figures and this lies over them; neither touches the figures.

const LIFE := {"swing": 0.42, "beam": 0.55, "joint": 1.15, "spark": 0.4, "ring": 0.6}
const THEIRS := Color("ff4a3d")
const GATHER := 0.4  ## seconds of a joint strike before it leaves
const FLAT := Vector2(1.0, 0.5)
const WUXING_COLS: Array[Color] = [Color("5cf08c"), Color("ff7a2e"), Color("e8a94c"), Color("ffe08a"), Color("38c8ff")]
const FOUR_COLS: Array[Color] = [Color("4ad8a8"), Color("ff6548"), Color("eaf0f8"), Color("5698ff")]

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
		_arrays = []
		for side: String in ["us", "them"]:
			var foe := side == "them"
			for f: Dictionary in Zhen.all(g, side):
				if not f.up: continue
				var all := Battle.standing(g, foe, f)
				_arrays.append([f, all, foe])
				for x: Dictionary in all: _seated[("e%d" if foe else "d%d") % x.id] = true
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
var _arrays := []  ## [figure, those who stand in it, is it theirs]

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
	for a: Array in _arrays: _array(a[0], a[1], "e%d" if a[2] else "d%d", _lit.them if a[2] else _lit.us, a[2])

func _array(f: Dictionary, all: Array, mark: String, lit: float, foe: bool) -> void:
	var form: String = f.form
	if lit <= 0 or all.size() < 3: return
	var here := {}  # person to where they are seen, for those who stand in their place
	for x: Dictionary in all: if spots.has(mark % x.id): here[x.id] = spots[mark % x.id]
	if here.size() < 3: return
	var head := Battle.leads(all)
	var ready: float = clampf(f.light, 0, Battle.JOINT) / Battle.JOINT
	var base := THEIRS if foe else Color("35c4ff")
	var grand_kind := ""
	if form == "grand":
		grand_kind = Grand.OF_SECT.get(g.get("raid_sect", ""), ["stars"])[0] if foe else str(g.get("grand", {}).get("kind", "stars"))
		if not Grand.KINDS.has(grand_kind): grand_kind = "stars"
		base = Look.EL[Grand.KINDS[grand_kind].el].lerp(base, 0.35 if foe else 0.0).lightened(0.15)
	elif form == "blood":
		base = Color("e83a38").lerp(base, 0.25)
	# The array turns under the middle of a ring, and under whoever leads a wedge or a pair of wings.
	var origin: Vector2 = here.values().reduce(func(v: Vector2, p: Vector2) -> Vector2: return v + p, Vector2.ZERO) / here.size() if Forms.info(form).way in ["shell", "wheel"] or not here.has(head.id) else here[head.id]
	_wheel(origin, base, lit, ready, form, 4.2 if form == "grand" else 1.0, grand_kind)
	# A link is there only while both ends of it are held.
	for l: Array in Zhen.links(form, f.who.size()):
		if here.has(f.who[l[0]]) and here.has(f.who[l[1]]): _link(here[f.who[l[0]]], here[f.who[l[1]]], base, lit * (0.6 + 0.4 * ready))
	for x: Dictionary in all: if here.has(x.id): _seat(here[x.id], ink("" if foe else Elements.strikes(x), foe), lit, x.id == head.id)

func _hex(at: Vector2, r: float, turn := 0.0) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 7: out.append(at + Vector2.from_angle(i * TAU / 6.0 + turn) * Vector2(r, r * 0.5))
	return out

func _iso_ring(at: Vector2, r: float, segs: int, a0 := 0.0, a1 := TAU) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in segs + 1:
		var a := lerpf(a0, a1, i / float(segs))
		pts.append(at + Vector2.from_angle(a) * FLAT * r)
	return pts

func _seat(at: Vector2, c: Color, lit: float, head: bool) -> void:
	var r := (27.0 if head else 22.0) * (0.6 + 0.4 * lit)
	var pulse := 0.85 + 0.15 * sin(_t * 4.0 + at.x)
	under.draw_texture_rect(_glow, Rect2(at - Vector2(r * 1.9, r), Vector2(r * 3.8, r * 2.0)), false, Color(c, 0.55 * lit * pulse))
	under.draw_colored_polygon(_hex(at, r).slice(0, 6), Color(c, 0.30 * lit))
	under.draw_polyline(_hex(at, r), Color(c, 0.35 * lit), 6.0, true)
	under.draw_polyline(_hex(at, r), Color(c, 0.95 * lit), 2.4, true)
	under.draw_polyline(_hex(at, r * 0.68), Color(c.lightened(0.4), 0.62 * lit * pulse), 1.2, true)
	# Commander (阵眼) gets a counter-turning golden-tipped hex halo so the array leader reads at a glance
	if head:
		var crown := c.lerp(Color("ffe8a0"), 0.55)
		under.draw_polyline(_hex(at, r * 1.18, _t * 0.45), Color(crown, 0.82 * lit * pulse), 1.6, true)
		if not simple:
			var star := _hex(at, r * 0.48, -_t * 0.7)
			under.draw_polyline(star, Color(crown.lightened(0.2), 0.75 * lit), 1.2, true)
	if simple: return
	# A low wall of light rising from the rim
	var rim := _hex(at, r)
	var h := 20.0 if head else 15.0
	for i in 6:
		under.draw_polygon(
			PackedVector2Array([rim[i], rim[i + 1], rim[i + 1] - Vector2(0, h), rim[i] - Vector2(0, h)]),
			PackedColorArray([Color(c, 0.40 * lit), Color(c, 0.40 * lit), Color(c, 0), Color(c, 0)])
		)

func _link(a: Vector2, b: Vector2, c: Color, lit: float) -> void:
	if not simple:
		under.draw_line(a, b, Color(c, 0.22 * lit), 11.0, true)
		under.draw_line(a, b, Color(c, 0.72 * lit), 4.4, true)
	under.draw_line(a, b, Color(c.lightened(0.6), 0.95 * lit), 1.8, true)
	var beads := 1 if simple else 2
	for k in beads:
		var u := fposmod(_t * 0.7 + k * 0.5 + a.y * 0.01, 1.0)
		var p := a.lerp(b, u)
		var glow_a := 0.88 * lit * sin(u * PI)
		if not simple:
			under.draw_circle(p, 5.0, Color(c, 0.35 * glow_a))
		under.draw_circle(p, 2.4, Color(1, 1, 1, glow_a))

## The array itself, flat on the ground under the leader: rings, spokes, bespoke sacred geometry per formation,
## and a celestial multi-ring sanctuary when `form == "grand"`. The outer ring fills as the next joint strike approaches.
func _wheel(at: Vector2, c: Color, lit: float, ready: float, form: String, big := 1.0, grand_kind := "") -> void:
	if form == "grand":
		_grand_wheel(at, c, lit, ready, big, grand_kind)
		return
	var r := 62.0 * (0.7 + 0.3 * lit) * big
	var school: String = Forms.LIST.get(form, {}).get("school", "army")
	var spin := _t * 0.5
	var pale := c.lightened(0.35)

	under.draw_texture_rect(_glow, Rect2(at - Vector2(r * 1.55, r * 0.78), Vector2(r * 3.1, r * 1.56)), false, Color(c, 0.32 * lit))

	# Outer celestial / martial rings
	for x: Array in [[1.0, 2.2, 0.78], [0.92, 1.0, 0.50], [0.66, 1.5, 0.62], [0.36, 1.0, 0.42]]:
		under.draw_polyline(_iso_ring(at, r * x[0], 32 if simple else 48), Color(c, x[2] * lit), x[1], true)

	# Perimeter band ornament tailored to the formation's school (兵家 / 道门 / 仙门)
	if not simple:
		if school == "army":
			# Martial battle-drum notches & 8 directional spearhead markers around the outer ring
			for i in 24:
				var d := Vector2.from_angle(i * TAU / 24.0 - spin * 0.55)
				var inner_k := 0.88 if i % 3 == 0 else 0.93
				under.draw_line(at + d * FLAT * r * inner_k, at + d * FLAT * r, Color(pale if i % 3 == 0 else c, (0.78 if i % 3 == 0 else 0.52) * lit), 1.6 if i % 3 == 0 else 1.1, true)
		else:
			# Daoist / Immortal celestial ticks & rotating Bagua trigrams (八卦)
			for i in 24:
				var d := Vector2.from_angle(i * TAU / 24.0 - spin * 0.7)
				under.draw_line(at + d * FLAT * r * 0.92, at + d * FLAT * r, Color(c, 0.58 * lit), 1.1, true)
			_draw_trigrams(at, r, spin, pale, lit, 0.72, 0.065, 0.12, 1.8)
	elif school != "army":
		_draw_trigrams(at, r, spin, pale, lit, 0.74, 0.06, 0.11, 1.5)

	# Bespoke inner sacred geometry for each of the 17 formations
	_draw_form_sigil(at, r, c, pale, lit, spin, form)

	# Outer charge arc showing progress toward the next joint strike
	if ready > 0.02:
		var segs := maxi(2, ceili(48.0 * ready))
		var pts := PackedVector2Array()
		for i in segs + 1:
			var a := -PI * 0.5 + lerpf(0.0, ready, i / float(segs)) * TAU
			pts.append(at + Vector2.from_angle(a) * FLAT * r * 1.07)
		under.draw_polyline(pts, Color(c.lightened(0.55), lit), 3.0, true)
		var lead_p := pts[pts.size() - 1]
		under.draw_circle(lead_p, 4.2, Color(c, 0.45 * lit))
		under.draw_circle(lead_p, 2.2, Color(1, 1, 1, 0.95 * lit))

func _draw_trigrams(at: Vector2, r: float, spin: float, col: Color, lit: float, r0: float, step: float, half_w: float, width: float) -> void:
	for i in 8:
		var a := i * TAU / 8.0 + spin
		var out := Vector2.from_angle(a)
		var side := out.orthogonal()
		for k in 3:
			var mid := out * r * (r0 + k * step)
			var half := side * r * half_w
			if (i >> k) & 1:
				under.draw_line(at + (mid - half) * FLAT, at + (mid + half) * FLAT, Color(col, 0.88 * lit), width, true)
			else:
				for s: float in [-1.0, 1.0]:
					under.draw_line(at + (mid + half * s) * FLAT, at + (mid + half * s * 0.25) * FLAT, Color(col, 0.88 * lit), width, true)

func _draw_form_sigil(at: Vector2, r: float, c: Color, pale: Color, lit: float, spin: float, form: String) -> void:
	var line_c := Color(pale, 0.78 * lit)
	var sub_c := Color(c, 0.58 * lit)
	match form:
		"tortoise":
			# Interlocking hexagonal tortoise carapace plates
			under.draw_polyline(_hex(at, r * 0.64, spin * 0.5), line_c, 1.8, true)
			under.draw_polyline(_hex(at, r * 0.34, spin * 0.5), line_c, 1.4, true)
			for i in 6:
				var a := i * TAU / 6.0 + spin * 0.5
				var d := Vector2.from_angle(a) * FLAT
				under.draw_line(at + d * r * 0.34, at + d * r * 0.64, line_c, 1.5, true)
		"sword":
			# Triple-edged forward sword wedge & twin counter-spinning cutting arcs
			for turn in 2:
				var pts := PackedVector2Array()
				for i in 4:
					pts.append(at + Vector2.from_angle(i * TAU / 3.0 - spin * 1.4 + turn * PI / 3.0) * FLAT * r * 0.64)
				under.draw_polyline(pts, line_c, 1.6, true)
			for k in 3:
				var a := k * TAU / 3.0 - spin * 1.4
				var d := Vector2.from_angle(a) * FLAT
				under.draw_line(at + d * r * 0.16, at + d * r * 0.78, Color(c.lightened(0.5), 0.88 * lit), 1.8, true)
		"crane":
			# Twin sweeping crane wings curving symmetrically across the array
			for side_s: float in [-1.0, 1.0]:
				for layer in 2:
					var w_pts := PackedVector2Array()
					for i in 11:
						var u := i / 10.0
						var a := (0.25 + u * 1.95) * side_s + spin * 0.6
						var rr := r * (0.24 + (0.46 - layer * 0.12) * sin(u * PI * 0.85))
						w_pts.append(at + Vector2.from_angle(a) * FLAT * rr)
					under.draw_polyline(w_pts, line_c if layer == 0 else sub_c, 1.8 if layer == 0 else 1.2, true)
		"snake":
			# Sinuous double-wave Mount Chang serpent coil with glowing head & tail nodes
			for ph: float in [0.0, PI]:
				var s_pts := PackedVector2Array()
				for i in 19:
					var u := (i / 18.0) * 2.0 - 1.0
					var p := Vector2(u * r * 0.66, sin(u * PI * 2.0 + _t * 2.2 + ph) * r * 0.20)
					s_pts.append(at + p.rotated(spin * 0.4) * FLAT)
				under.draw_polyline(s_pts, line_c if ph == 0.0 else sub_c, 1.7 if ph == 0.0 else 1.1, true)
			for end_s: float in [-1.0, 1.0]:
				var ep := at + Vector2(end_s * r * 0.66, 0.0).rotated(spin * 0.4) * FLAT
				under.draw_circle(ep, 3.6, Color(c.lightened(0.55), 0.9 * lit))
		"geese":
			# Three nested flying-geese V-chevrons sweeping in formation
			for k in 3:
				var off := (k - 1) * r * 0.20
				var wing := r * (0.46 - k * 0.05)
				var nose := Vector2(0, -r * 0.18 + off)
				var l_w := Vector2(-wing, r * 0.22 + off)
				var r_w := Vector2(wing, r * 0.22 + off)
				var rot := spin * 0.45
				under.draw_polyline(PackedVector2Array([at + l_w.rotated(rot) * FLAT, at + nose.rotated(rot) * FLAT, at + r_w.rotated(rot) * FLAT]), line_c if k == 0 else sub_c, 1.8 if k == 0 else 1.3, true)
		"three":
			# Heaven-Earth-Man triad triangle + 3 orbital rings at the triad vertices
			var tri := PackedVector2Array()
			for i in 4:
				var a := i * TAU / 3.0 - spin * 1.1
				tri.append(at + Vector2.from_angle(a) * FLAT * r * 0.62)
			under.draw_polyline(tri, line_c, 1.8, true)
			for i in 3:
				var p := tri[i]
				under.draw_polyline(_iso_ring(p, r * 0.18, 16), sub_c, 1.2, true)
				under.draw_circle(p, 3.0, Color(c.lightened(0.55), 0.9 * lit))
		"duck":
			# Paired Mandarin Duck twin-shield / twin-spear parallel bars & central bridge
			var rot := spin * 0.4
			for s: float in [-1.0, 1.0]:
				var a0 := Vector2(s * r * 0.24, -r * 0.56).rotated(rot) * FLAT
				var a1 := Vector2(s * r * 0.24, r * 0.56).rotated(rot) * FLAT
				under.draw_line(at + a0, at + a1, line_c, 2.0, true)
				under.draw_polyline(_iso_ring(at + Vector2(s * r * 0.24, 0.0).rotated(rot) * FLAT, r * 0.16, 16), sub_c, 1.2, true)
			for ry: float in [-0.36, 0.0, 0.36]:
				under.draw_line(at + Vector2(-r * 0.24, r * ry).rotated(rot) * FLAT, at + Vector2(r * 0.24, r * ry).rotated(rot) * FLAT, sub_c, 1.3, true)
		"maze":
			# Counter-rotating labyrinthine squares & mirage banner diamonds
			for k in 2:
				var sq := PackedVector2Array()
				var ang := spin * (1.2 if k == 0 else -1.5) + k * PI * 0.25
				var rr := r * (0.62 if k == 0 else 0.44)
				for i in 5: sq.append(at + Vector2.from_angle(i * PI * 0.5 + ang) * FLAT * rr)
				under.draw_polyline(sq, line_c if k == 0 else sub_c, 1.6, true)
		"two":
			# Rotating Taiji Yin-Yang (太极两仪) S-curve and luminous dual fish-eyes
			var s_pts := PackedVector2Array()
			for i in 17:
				var u := i / 16.0
				# Smooth true S-curve built from two semi-circles of radius r * 0.32
				var ang := lerpf(-PI * 0.5, PI * 0.5, u * 2.0) if u <= 0.5 else lerpf(PI * 1.5, PI * 0.5, (u - 0.5) * 2.0)
				var cy := -r * 0.32 if u <= 0.5 else r * 0.32
				var local := Vector2(cos(ang) * r * 0.32, cy + sin(ang) * r * 0.32)
				s_pts.append(at + local.rotated(spin) * FLAT)
			under.draw_polyline(s_pts, Color(c.lightened(0.45), 0.92 * lit), 2.0, true)
			for eye_s: float in [-1.0, 1.0]:
				var ep := at + Vector2(0.0, eye_s * r * 0.32).rotated(spin) * FLAT
				under.draw_polyline(_iso_ring(ep, r * 0.11, 14), line_c, 1.4, true)
				under.draw_circle(ep, 3.0, Color(1, 1, 1, 0.92 * lit) if eye_s < 0.0 else Color(c.darkened(0.35), 0.92 * lit))
		"five":
			# Wu Xing (五行) generating pentagon, overcoming 5-point star, and 5 elemental orbs
			var pent := PackedVector2Array()
			var star := PackedVector2Array()
			for i in 6:
				pent.append(at + Vector2.from_angle(i * TAU / 5.0 - spin * 1.1) * FLAT * r * 0.64)
				star.append(at + Vector2.from_angle(i * TAU * 2.0 / 5.0 - spin * 1.1) * FLAT * r * 0.64)
			under.draw_polyline(pent, sub_c, 1.3, true)
			under.draw_polyline(star, line_c, 1.6, true)
			for i in 5:
				var ec := WUXING_COLS[i].lerp(c, 0.35)
				under.draw_circle(pent[i], 4.6, Color(ec, 0.42 * lit))
				under.draw_circle(pent[i], 2.6, Color(ec.lightened(0.35), 0.95 * lit))
		"four":
			# Four Symbols (四象) cardinal sanctuary arcs & 4 directional beast lozenges
			for i in 4:
				var a := i * PI * 0.5 - spin * 0.8
				var ec := FOUR_COLS[i].lerp(c, 0.38)
				under.draw_polyline(_iso_ring(at, r * 0.62, 10, a - 0.55, a + 0.55), Color(ec, 0.88 * lit), 2.2, true)
				var d := Vector2.from_angle(a)
				var s := d.orthogonal() * r * 0.08
				var tip := at + d * FLAT * r * 0.72
				var base_p := at + d * FLAT * r * 0.46
				var mid := at + d * FLAT * r * 0.59
				under.draw_colored_polygon(PackedVector2Array([tip, mid + s * FLAT, base_p, mid - s * FLAT]), Color(ec.lightened(0.25), 0.82 * lit))
		"eight":
			# Zhuge Liang's Eight Gates (八阵图): octagonal maze with 8 radial gate corridors
			var oct := PackedVector2Array()
			for i in 9: oct.append(at + Vector2.from_angle(i * TAU / 8.0 + spin * 0.6) * FLAT * r * 0.64)
			under.draw_polyline(oct, line_c, 1.8, true)
			for i in 8:
				var d := Vector2.from_angle(i * TAU / 8.0 + spin * 0.6) * FLAT
				under.draw_line(at + d * r * 0.24, at + d * r * 0.64, sub_c, 1.3, true)
			var inner_s := PackedVector2Array()
			for i in 9: inner_s.append(at + Vector2.from_angle(i * TAU * 3.0 / 8.0 - spin * 1.1) * FLAT * r * 0.38)
			under.draw_polyline(inner_s, line_c, 1.3, true)
		"dipper":
			# Big Dipper (北斗七星): true 7-star constellation linked with radiant star flares
			var pts := PackedVector2Array()
			var rot := spin * 0.45
			for s_pos: Array in Zhen.STARS:
				var local := Vector2(s_pos[0], s_pos[1]) * (r * 0.145)
				pts.append(at + local.rotated(rot) * FLAT)
			# Dipper links: handle 6-5-4-0, bowl 0-1-2-3-0
			var chain := PackedVector2Array([pts[6], pts[5], pts[4], pts[0], pts[1], pts[2], pts[3], pts[0]])
			under.draw_polyline(chain, Color(c, 0.38 * lit), 4.2, true)
			under.draw_polyline(chain, Color(c.lightened(0.55), 0.92 * lit), 1.6, true)
			for i in pts.size():
				var p := pts[i]
				var sr := 4.4 if i == 0 else 3.2
				under.draw_circle(p, sr * 1.7, Color(c, 0.32 * lit))
				under.draw_circle(p, sr * 0.72, Color(1, 1, 1, 0.96 * lit))
				under.draw_line(p - Vector2(sr * 1.5, 0), p + Vector2(sr * 1.5, 0), Color(pale, 0.8 * lit), 1.0, true)
				under.draw_line(p - Vector2(0, sr * 0.9), p + Vector2(0, sr * 0.9), Color(pale, 0.8 * lit), 1.0, true)
		"blood":
			# Blood Fiend (血煞阵): jagged 3-claw spiral blades around a pulsing crimson heart
			var crimson := Color("ff3b30")
			under.draw_polyline(_iso_ring(at, r * 0.24, 20), Color(crimson, 0.92 * lit), 2.2, true)
			for k in 3:
				var base_a := k * TAU / 3.0 - spin * 1.6
				var claw := PackedVector2Array()
				for i in 9:
					var u := i / 8.0
					var a := base_a + u * 1.35
					var rr := r * (0.24 + u * 0.56)
					claw.append(at + Vector2.from_angle(a) * FLAT * rr)
				under.draw_polyline(claw, Color(crimson, 0.45 * lit), 4.5, true)
				under.draw_polyline(claw, Color(crimson.lightened(0.45), 0.95 * lit), 1.8, true)
		"nine":
			# Nine Palaces Luo Shu (九宫八卦阵): 3x3 palace square with 9 glowing star nodes
			var g := r * 0.46
			var rot := spin * 0.55
			for u: float in [-1.0, -0.33, 0.33, 1.0]:
				under.draw_line(at + Vector2(u * g, -g).rotated(rot) * FLAT, at + Vector2(u * g, g).rotated(rot) * FLAT, sub_c, 1.3, true)
				under.draw_line(at + Vector2(-g, u * g).rotated(rot) * FLAT, at + Vector2(g, u * g).rotated(rot) * FLAT, sub_c, 1.3, true)
			for ix: int in [-1, 0, 1]:
				for iy: int in [-1, 0, 1]:
					var p := at + Vector2(ix * g * 0.66, iy * g * 0.66).rotated(rot) * FLAT
					under.draw_circle(p, 2.8 if (ix == 0 and iy == 0) else 2.0, Color(c.lightened(0.55), 0.92 * lit))
		"stars":
			# Twenty-Eight Lunar Mansions (二十八宿阵): 28 radial star notches & 4 celestial quadrant arcs
			for i in 28:
				var a := i * TAU / 28.0 - spin * 0.65
				var d := Vector2.from_angle(a) * FLAT
				var rr := r * (0.52 if i % 2 == 0 else 0.60)
				under.draw_circle(at + d * rr, 1.9, Color(c.lightened(0.55), 0.85 * lit))
			for q in 4:
				var a := q * PI * 0.5 + spin * 0.4
				under.draw_polyline(_iso_ring(at, r * 0.44, 10, a, a + 1.1), Color(FOUR_COLS[q].lerp(c, 0.45), 0.8 * lit), 1.8, true)
		"gates":
			# Four Final Swords (四绝剑阵): four monumental glowing blades converging from the 4 diagonal gates
			for k in 4:
				var a := k * PI * 0.5 + PI * 0.25 - spin * 0.75
				var d := Vector2.from_angle(a)
				var s := d.orthogonal()
				var tip := at + d * FLAT * r * 0.16
				var hilt := at + d * FLAT * r * 0.82
				var guard_c := at + d * FLAT * r * 0.64
				under.draw_line(tip, hilt, Color(c, 0.42 * lit), 4.6, true)
				under.draw_line(tip, hilt, Color(c.lightened(0.65), 0.96 * lit), 1.9, true)
				under.draw_line(guard_c - s * FLAT * r * 0.14, guard_c + s * FLAT * r * 0.14, Color(c.lightened(0.45), 0.9 * lit), 2.2, true)
		_:
			for turn in 2:
				var pts := PackedVector2Array()
				for i in 7: pts.append(at + Vector2.from_angle(i * TAU / 6.0 - spin * 1.4 + turn * PI / 6.0) * FLAT * r * 0.64)
				under.draw_polyline(pts, line_c, 1.4, true)

## The Last Formation (镇宗绝阵): a monumental multi-ring celestial sanctuary with counter-rotating
## Bagua & lotus bands, cardinal Qi light pillars, and a bespoke motif for each of the 8 Grand Kinds.
func _grand_wheel(at: Vector2, c: Color, lit: float, ready: float, big: float, kind: String) -> void:
	var r := 62.0 * (0.7 + 0.3 * lit) * big
	var spin := _t * 0.34
	var pale := c.lightened(0.45)
	var gold := c.lerp(Color("ffe89e"), 0.48)
	var pulse := 0.88 + 0.12 * sin(_t * 3.0)

	# Deep sweeping sanctuary radiance & inner sanctum glow
	under.draw_texture_rect(_glow, Rect2(at - Vector2(r * 1.45, r * 0.74), Vector2(r * 2.9, r * 1.48)), false, Color(c, 0.34 * lit * pulse))
	under.draw_texture_rect(_glow, Rect2(at - Vector2(r * 0.55, r * 0.28), Vector2(r * 1.1, r * 0.56)), false, Color(pale, 0.42 * lit * pulse))

	# 5 concentric sacred rings (outer zodiac, inner trim, trigram band, lotus ring, central altar)
	var segs := 36 if simple else 64
	for ring_spec: Array in [
		[1.00, 3.4, 0.88, c],
		[0.93, 1.5, 0.62, pale],
		[0.72, 2.4, 0.78, gold],
		[0.50, 1.6, 0.66, c],
		[0.24, 2.2, 0.85, pale],
	]:
		under.draw_polyline(_iso_ring(at, r * ring_spec[0], segs), Color(ring_spec[3], ring_spec[2] * lit), ring_spec[1], true)

	# 24 solar-term ticks along outer zodiac ring & oversized rotating Bagua trigrams
	if not simple:
		for i in 24:
			var a := i * TAU / 24.0 - spin * 0.6
			var d := Vector2.from_angle(a) * FLAT
			var maj := i % 3 == 0
			under.draw_line(at + d * r * (0.93 if not maj else 0.89), at + d * r, Color(gold if maj else c, (0.85 if maj else 0.55) * lit), 2.2 if maj else 1.2, true)
	_draw_trigrams(at, r, spin, pale, lit, 0.76, 0.048, 0.095, 2.4)

	# Double counter-rotating sacred octagram star (八芒镇宗星) between middle & outer rings
	for turn in 2:
		var oct := PackedVector2Array()
		for i in 5:
			oct.append(at + Vector2.from_angle(i * PI * 0.5 - spin * 0.85 + turn * PI * 0.25) * FLAT * r * 0.72)
		under.draw_polyline(oct, Color(gold, 0.72 * lit), 2.0, true)

	# 12 overlapping celestial lotus petals around the middle sanctum ring
	if not simple:
		for i in 12:
			var a := i * TAU / 12.0 + spin * 0.5
			var p0 := at + Vector2.from_angle(a - 0.22) * FLAT * r * 0.50
			var tip := at + Vector2.from_angle(a) * FLAT * r * 0.67
			var p1 := at + Vector2.from_angle(a + 0.22) * FLAT * r * 0.50
			under.draw_polyline(PackedVector2Array([p0, tip, p1]), Color(c.lightened(0.28), 0.55 * lit), 1.4, true)

	# Kind-specific Grand Array centerpiece motif (万剑 / 焚天 / 沧海 / 山岳 / 摄魂 / 星落 / 生生 / 云海)
	_draw_grand_motif(at, r, c, pale, gold, lit, spin, kind)

	# 8 cardinal beacon nodes & rising translucent Qi light pillars around the outer rim
	for i in 8:
		var a := i * TAU / 8.0 + spin * 0.25
		var bp := at + Vector2.from_angle(a) * FLAT * r * 0.965
		under.draw_circle(bp, 6.2, Color(c, 0.42 * lit * pulse))
		under.draw_circle(bp, 3.0, Color(1, 1, 1, 0.92 * lit))
		if not simple:
			var ph := (36.0 + 10.0 * sin(_t * 3.0 + i)) * lit
			var pw := 5.5
			under.draw_polygon(
				PackedVector2Array([bp + Vector2(-pw, 0), bp + Vector2(pw, 0), bp + Vector2(pw * 0.5, -ph), bp + Vector2(-pw * 0.5, -ph)]),
				PackedColorArray([Color(pale, 0.42 * lit), Color(pale, 0.42 * lit), Color(c, 0.0), Color(c, 0.0)])
			)

	# Outer golden charge arc for the Grand Array's autonomous heaven-strike
	if ready > 0.02:
		var segs_r := maxi(2, ceili(64.0 * ready))
		var pts := PackedVector2Array()
		for i in segs_r + 1:
			var a := -PI * 0.5 + lerpf(0.0, ready, i / float(segs_r)) * TAU
			pts.append(at + Vector2.from_angle(a) * FLAT * r * 1.055)
		under.draw_polyline(pts, Color(gold.lightened(0.35), lit), 4.0, true)
		var lead_p := pts[pts.size() - 1]
		under.draw_circle(lead_p, 7.0, Color(gold, 0.5 * lit))
		under.draw_circle(lead_p, 3.2, Color(1, 1, 1, 0.98 * lit))

func _draw_grand_motif(at: Vector2, r: float, c: Color, pale: Color, gold: Color, lit: float, spin: float, kind: String) -> void:
	match kind:
		"swords":
			# Eight radial celestial swords pointing outward around the sanctum
			for i in 8:
				var a := i * TAU / 8.0 - spin * 1.1
				var d := Vector2.from_angle(a)
				var s := d.orthogonal()
				var p0 := at + d * FLAT * r * 0.28
				var p1 := at + d * FLAT * r * 0.68
				var g0 := at + d * FLAT * r * 0.38
				under.draw_line(p0, p1, Color(c, 0.36 * lit), 6.0, true)
				under.draw_line(p0, p1, Color(pale, 0.95 * lit), 2.2, true)
				under.draw_line(g0 - s * FLAT * r * 0.06, g0 + s * FLAT * r * 0.06, Color(gold, 0.88 * lit), 2.2, true)
		"fire":
			# Twelve flickering crimson-gold solar flame tongues radiating from the core
			for i in 12:
				var a := i * TAU / 12.0 + spin * 0.9
				var flick := 0.58 + 0.08 * sin(_t * 7.0 + i * 1.7)
				var p0 := at + Vector2.from_angle(a - 0.14) * FLAT * r * 0.28
				var tip := at + Vector2.from_angle(a + sin(_t * 5.0 + i) * 0.06) * FLAT * r * flick
				var p1 := at + Vector2.from_angle(a + 0.14) * FLAT * r * 0.28
				under.draw_colored_polygon(PackedVector2Array([p0, tip, p1]), Color(c.lightened(0.25), 0.34 * lit))
				under.draw_polyline(PackedVector2Array([p0, tip, p1]), Color(gold, 0.72 * lit), 1.5, true)
		"wave":
			# Rolling concentric tidal wave ripples pulsing outward across the array
			for k in 3:
				var u := fposmod(_t * 0.45 + k / 3.0, 1.0)
				var rr := r * (0.24 + u * 0.66)
				under.draw_polyline(_iso_ring(at, rr, 36), Color(pale, (1.0 - u) * 0.78 * lit), 2.4, true)
		"shell":
			# Immovable mountain-shield hexagonal bastion plates & golden ridge struts
			for k: float in [0.42, 0.64]:
				under.draw_polyline(_hex(at, r * k, spin * 0.35), Color(gold, 0.84 * lit), 2.6, true)
			for i in 6:
				var d := Vector2.from_angle(i * TAU / 6.0 + spin * 0.35) * FLAT
				under.draw_line(at + d * r * 0.24, at + d * r * 0.64, Color(pale, 0.78 * lit), 2.2, true)
		"soul":
			# Four counter-spinning soul-calling spiral vortices
			for k in 4:
				var spiral := PackedVector2Array()
				var base_a := k * PI * 0.5 - spin * 1.4
				for i in 15:
					var u := i / 14.0
					var rr := r * (0.16 + u * 0.54)
					spiral.append(at + Vector2.from_angle(base_a + u * 2.1) * FLAT * rr)
				under.draw_polyline(spiral, Color(pale, 0.72 * lit), 2.0, true)
		"life":
			# Eight-petal blooming emerald vitality lotus & swirling dew sparks
			for i in 8:
				var a := i * TAU / 8.0 + spin * 0.45
				var p_c := at + Vector2.from_angle(a) * FLAT * r * 0.42
				under.draw_polyline(_iso_ring(p_c, r * 0.14, 16), Color(pale, 0.74 * lit), 1.6, true)
		"mist":
			# Layered drifting cloud-scroll circles orbiting the Great Void
			for i in 6:
				var a := i * TAU / 6.0 + spin * 0.55
				var p_c := at + Vector2.from_angle(a) * FLAT * r * 0.48
				under.draw_texture_rect(_glow, Rect2(p_c - Vector2(r * 0.26, r * 0.14), Vector2(r * 0.52, r * 0.28)), false, Color(pale, 0.28 * lit))
				under.draw_polyline(_iso_ring(p_c, r * 0.16, 16), Color(pale, 0.50 * lit), 1.3, true)
		_:
			# Celestial Star-Fall astrolabe (周天星落): closed 12-point star ring & cross-constellation threads
			var first := Vector2.ZERO
			var prev := Vector2.ZERO
			for i in 12:
				var a := i * TAU / 12.0 - spin * 0.9
				var rr := r * (0.60 if i % 2 == 0 else 0.38)
				var sp := at + Vector2.from_angle(a) * FLAT * rr
				if i == 0: first = sp
				else: under.draw_line(prev, sp, Color(c, 0.52 * lit), 1.4, true)
				prev = sp
				under.draw_circle(sp, 4.5, Color(c, 0.4 * lit))
				under.draw_circle(sp, 2.2, Color(1, 1, 1, 0.95 * lit))
			under.draw_line(prev, first, Color(c, 0.52 * lit), 1.4, true)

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
					for p: Vector2 in x.from: _ray(p, p.lerp(x.a, k), x.color, k, 0.78)
					draw_texture_rect(_glow, Rect2(x.a - Vector2(56, 56) * k, Vector2(112, 112) * k), false, Color(x.color.lightened(0.35), 0.88 * k))
					# Contracting rune ring & bright focal star as every seat's Qi gathers on the leader
					if not simple:
						var ring_r := lerpf(58.0, 12.0, k)
						draw_polyline(_iso_ring(x.a, ring_r, 24), Color(x.color.lightened(0.55), 0.85 * k), 2.2, true)
					var star_r := 18.0 * k
					draw_line(x.a - Vector2(star_r, 0), x.a + Vector2(star_r, 0), Color(1, 1, 1, 0.9 * k), 2.0, true)
					draw_line(x.a - Vector2(0, star_r), x.a + Vector2(0, star_r), Color(1, 1, 1, 0.9 * k), 2.0, true)
				else:
					var k: float = (x.age - GATHER) / (LIFE.joint - GATHER)
					var go := clampf(k / 0.2, 0, 1)
					var a := 1.0 - maxf(0, k - 0.35) / 0.65
					var arms: Array = x.with if x.with is Array and not (x.with as Array).is_empty() else ["sword"]
					for p: Vector2 in x.to:
						_ray(x.a, (x.a as Vector2).lerp(p, go), x.color, a, 2.7)
						# What everybody in the formation carries flies with it.
						for i in 2 if simple else mini(5, maxi(3, arms.size())):
							_thing(arms[i % arms.size()], (x.a as Vector2).lerp(p, clampf(k / 0.3 - i * 0.13, 0, 1)) + Vector2(0, (i - 1) * 9), (p - x.a).angle(), x.color, a, 1.35, k)
						if go >= 1:
							var imp := clampf((k - 0.2) / 0.8, 0, 1)
							_burst(p, x.color, imp, 2.5, x.seed)
							if not simple and imp > 0.005 and imp < 0.85:
								var fade_i := 1.0 - imp / 0.85
								# Rising heavenly light column & secondary shockwave at impact
								var col_w := 16.0 * fade_i
								var col_h := 72.0 * (0.4 + 0.6 * imp)
								draw_polygon(
									PackedVector2Array([p + Vector2(-col_w, 8), p + Vector2(col_w, 8), p + Vector2(col_w * 0.5, -col_h), p + Vector2(-col_w * 0.5, -col_h)]),
									PackedColorArray([Color(x.color.lightened(0.5), 0.55 * fade_i), Color(x.color.lightened(0.5), 0.55 * fade_i), Color(x.color, 0.0), Color(x.color, 0.0)])
								)
								draw_polyline(_iso_ring(p, 78.0 * sqrt(imp), 28), Color(x.color.lightened(0.6), 0.82 * fade_i), 2.6 * fade_i + 0.8, true)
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
