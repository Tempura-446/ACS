class_name RoamView
## Draws what belongs to the world beyond the gate: finds and signposts with their seals, the light of each kind of
## land, and at home the hands of the outer court on their way to the fields. The valley calls it; the rules never do.

## The sprite something lies there as. People are drawn as people.
const SPRITE := {"way": "post", "herb": "bush1", "ore": "crystal", "cave": "boulder1", "shrine": "shrine", "den": "boulder0", "spring": "spring", "stele": "stele", "grave": "rubble", "board": "post", "jade": "crystal", "throne": "shrine"}
const HAN := {"store": "杂", "herbs": "药", "smith": "铁", "inn": "宿", "sale": "拍"}
const INK := {"way": Color("e9d9b0"), "den": Color("e8604c"), "herb": Color("7fd08a"), "ore": Color("9fd0e8"), "chest": Color("f0c04a"), "cave": Color("b39ae0"), "hermit": Color("f0c04a"),
	"jade": Color("a8f0c8"), "risen": Color("f6e7a8"), "warden": Color("e8604c"), "throne": Color("f0c04a"), "trove": Color("a8f0c8"),
	"lost": Color("f09a5a"), "spring": Color("8fd6e6"), "grave": Color("b8b0a8")}
const LIGHT := {"wood": Color(0.9, 1.0, 0.9), "bamboo": Color(0.9, 1.04, 0.92), "ruin": Color(1.02, 0.95, 0.88), "gorge": Color(1.03, 0.94, 0.84), "pass": Color(0.93, 0.98, 1.08), "mist": Color(0.88, 0.95, 1.02), "town": Color(1.04, 1.0, 0.92),
	"cloud": Color(1.06, 1.08, 1.16), "peach": Color(1.12, 0.98, 1.02), "star": Color(0.74, 0.8, 1.08), "court": Color(1.08, 1.03, 0.9), "void": Color(0.66, 0.66, 0.98)}
const ABOVE := {"star": "Autumn", "court": "Summer", "void": "Winter"}  ## up there each ground has a season of its own, and most have spring
const HANDS := 9  ## as many as are drawn, however many there are

var v: Valley
var _hands: Array = []  ## {pos, path, look, wait}, only for the eye
var _luck := RandomNumberGenerator.new()

func clear() -> void: _hands.clear()

## The season the ground wears: it is always winter on the pass.
static func season(g: Dictionary) -> String:
	if Upper.here(g): return ABOVE.get(Roam.biome(g), "Spring")
	return "Winter" if Roam.here(g) and Roam.biome(g) == "pass" else Cultivation.season(g)[0]

static func light(g: Dictionary) -> Color:
	return LIGHT.get(Roam.biome(g), Color.WHITE) if Roam.here(g) else Color.WHITE

func things(seen: Dictionary) -> void:
	for x: Dictionary in Roam.things(v.g):
		if not x.seen or x.done or not (SPRITE.has(x.k) or x.k == "chest"): continue
		var id := "x%d" % x.id
		seen[id] = true
		var f := v._fig(id, v.actors, _paint)
		f.position = Art.iso(Vector2(x.x + 0.5, x.y + 0.5)) + Vector2(0, 4)
		f.show_as(x.k)

static func _paint(ci: Figure) -> void:
	var k: String = ci.key
	var made := Pictures.find("finds/" + k, Vector2i(96, 128))
	if made:
		ci.draw_texture_rect(made, Rect2(-Art.FOOT, Vector2(96, 128)), false)
		return
	if k == "jade":
		# Floating Upper Realm Sky Jade cluster (天玉) hovering over pale cloud mist
		Art.sprite(ci, "shadow")
		Art.oval(ci, Vector2(0, 2), Vector2(18, 7.5), Color("9ef5d2", 0.22))
		Art.oval(ci, Vector2(0, 1), Vector2(13, 5.0), Color("e6f8f4", 0.34))
		var ink := Color("122a24")
		var main := Color("56d4a8")
		var hi := Color("d6fff0")
		var deep := Color("24785e")
		# Flanking celestial jade shards & central floating prism
		Art.poly(ci, [Vector2(-11, -4), Vector2(-13, -18), Vector2(-7, -25), Vector2(-3, -14), Vector2(-5, -3)], deep, ink, 1.3)
		Art.poly(ci, [Vector2(11, -3), Vector2(14, -15), Vector2(8, -22), Vector2(4, -12), Vector2(6, -2)], main.darkened(0.14), ink, 1.3)
		Art.poly(ci, [Vector2(0, -38), Vector2(8, -22), Vector2(5, -5), Vector2(0, -2), Vector2(-5, -5), Vector2(-8, -22)], main, ink, 1.5)
		Art.poly(ci, [Vector2(0, -37), Vector2(-7, -22), Vector2(-4, -6), Vector2(0, -4)], hi)
		ci.draw_line(Vector2(0, -36), Vector2(0, -4), Color("ffffff", 0.72), 1.2, true)
		for mp: Vector2 in [Vector2(-12, -28), Vector2(12, -26), Vector2(-2, -42)]:
			ci.draw_circle(mp, 1.5, Color("fff6cc", 0.88))
		return
	if k == "throne":
		# The Empty Throne of the Upper Realm (空座 / 天帝宝座): marble dais + golden dragon seat
		Art.sprite(ci, "shadow")
		Art.oval(ci, Vector2(0, 2), Vector2(24, 10), Color("f6d46e", 0.22))
		var ink := Color("1c120d")
		var marble := Color("dde2e6")
		var gold := Color("e6bc54")
		var gold_d := Color("9a7228")
		var silk := Color("9a2e26")
		# Stepped white-marble celestial dais
		Art.poly(ci, [Vector2(-21, 1), Vector2(0, 11), Vector2(21, 1), Vector2(0, -9)], marble.darkened(0.14), ink, 1.4)
		Art.poly(ci, [Vector2(-16, -3), Vector2(0, 5), Vector2(16, -3), Vector2(0, -11)], marble, ink, 1.3)
		# Ornate sweeping golden imperial dragon-backrest
		Art.poly(ci, [Vector2(-12, -10), Vector2(-15, -36), Vector2(-6, -44), Vector2(0, -47), Vector2(6, -44), Vector2(15, -36), Vector2(12, -10)], gold, ink, 1.6)
		Art.poly(ci, [Vector2(-9, -13), Vector2(-11, -33), Vector2(0, -41), Vector2(11, -33), Vector2(9, -13)], silk, gold_d, 1.1)
		# Golden cloud-scroll crest in the backrest & serene halo above the empty seat
		ci.draw_arc(Vector2(0, -28), 6.0, 0.0, TAU, 20, Color("fff0b4", 0.78), 1.3, true)
		ci.draw_circle(Vector2(0, -28), 2.4, Color("fff6d2"))
		# Throne seat base, crimson silk cushion & carved golden armrests
		Art.poly(ci, [Vector2(-12, -8), Vector2(0, -2), Vector2(12, -8), Vector2(0, -14)], silk.lightened(0.12), ink, 1.2)
		Art.poly(ci, [Vector2(-12, -8), Vector2(0, -2), Vector2(0, 4), Vector2(-12, -2)], gold_d, ink, 1.2)
		Art.poly(ci, [Vector2(12, -8), Vector2(0, -2), Vector2(0, 4), Vector2(12, -2)], gold_d.darkened(0.22), ink, 1.2)
		for s: float in [-1.0, 1.0]:
			Art.poly(ci, [Vector2(s * 12, -16), Vector2(s * 15, -13), Vector2(s * 13, -6), Vector2(s * 10, -9)], gold, ink, 1.2)
		return
	if k != "chest":
		Art.sprite(ci, SPRITE[k])
		if k in ["cave", "den"]:
			# Recessed rock-arch cavern mouth with elliptical keystone brow matching _dome
			ci.draw_colored_polygon(_dome(Vector2(-1, -2), 14.5, 18.5), Color("362b26"))
			ci.draw_colored_polygon(_dome(Vector2(-1, -2), 12.6, 16.6), Color("100a0e"))
			ci.draw_polyline(_arch(Vector2(-1, -2), 13.6, 17.6), Color("6c5b4f"), 2.4, true)
			ci.draw_polyline(_arch(Vector2(-1, -3), 13.8, 17.6, 0.35), Color("9a8878", 0.58), 1.2, true)
			if k == "den":
				# Glowing beast eyes peering from the den shadow
				for e: float in [-5.2, 3.2]:
					ci.draw_circle(Vector2(e, -8.5), 3.0, Color("ff7a28", 0.32))
					ci.draw_circle(Vector2(e, -8.5), 1.6, Color("ffc854"))
					ci.draw_circle(Vector2(e, -8.5), 0.7, Color("fff8dc"))
			else:
				# Mysterious cool mist wisps drifting from the cave mouth
				Art.oval(ci, Vector2(-2, 2.5), Vector2(10.5, 3.6), Color("8cb0c8", 0.28))
				Art.oval(ci, Vector2(3, -1.5), Vector2(7.0, 2.6), Color("b8d8e8", 0.22))
		return
	# Lacquered crimson-walnut & gilded brass spirit treasure coffer (灵宝秘匣)
	Art.sprite(ci, "shadow")
	Art.oval(ci, Vector2(0, 3), Vector2(18, 8.5), Color("f0c04a", 0.20))
	var wood := Color("763322")
	var brass := Color("dfb052")
	var ink := Color("1c0f0c")
	# Front-left & front-right lacquered panels
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-14, -8), Vector2(0, -1), Vector2(0, 9), Vector2(-14, 2)]), wood)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(14, -8), Vector2(0, -1), Vector2(0, 9), Vector2(14, 2)]), wood.darkened(0.28))
	# Arched beveled lid with specular sheen
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-15, -9), Vector2(0, -17.5), Vector2(15, -9), Vector2(0, -1)]), wood.lightened(0.18))
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-11, -10.5), Vector2(0, -16), Vector2(6, -12.5), Vector2(-4, -6.5)]), wood.lightened(0.32))
	# Crisp dark outline + hammered brass bands & corner straps
	for edge: Array in [[Vector2(-14, 2), Vector2(0, 9)], [Vector2(14, 2), Vector2(0, 9)], [Vector2(-14, -8), Vector2(-14, 2)], [Vector2(14, -8), Vector2(14, 2)]]:
		ci.draw_line(edge[0], edge[1], ink, 2.0, true)
	for band: Array in [
		[Vector2(-15, -9), Vector2(0, -1)], [Vector2(15, -9), Vector2(0, -1)],
		[Vector2(0, -1), Vector2(0, 9)], [Vector2(-15, -9), Vector2(0, -17.5)],
		[Vector2(15, -9), Vector2(0, -17.5)],
		[Vector2(-8, -13), Vector2(7, -5)], [Vector2(8, -13), Vector2(-7, -5)],
	]:
		ci.draw_line(band[0], band[1], brass, 1.7, true)
	# Ornate bronze-and-jade cloud lockplate on front clasp
	ci.draw_circle(Vector2(0, 1.5), 3.6, ink)
	ci.draw_circle(Vector2(0, 1.5), 2.8, brass)
	ci.draw_circle(Vector2(0, 1.5), 1.4, Color("72d2b0"))

static func _dome(at: Vector2, wide: float, tall: float) -> PackedVector2Array:
	var out := PackedVector2Array([at + Vector2(-wide, 6), at + Vector2(wide, 6)])
	for i in 13: out.append(at + Vector2(cos(-i * PI / 12.0) * wide, sin(-i * PI / 12.0) * tall))
	return out

static func _arch(at: Vector2, wide: float, tall: float, trim := 0.12) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 15:
		var ang := -trim - float(i) / 14.0 * (PI - 2.0 * trim)
		out.append(at + Vector2(cos(ang) * wide, sin(ang) * tall))
	return out

## Seals over whatever can be walked up to, names of roads, and a ring round the one who leads.
func over() -> void:
	var g := v.g
	if not Roam.here(g): return
	var l := Roam.lead(g)
	if l and v.figs.has("g%d" % l.id):
		var p: Vector2 = v.figs["g%d" % l.id].position
		_ring(p, 19.5, Color(Look.GOLD, 0.35), 4.2)
		_ring(p, 18.0, Look.GOLD, 2.0)
		_ring(p, 14.0, Color("fff2c4", 0.55), 1.1)
		if l.path and Roam.walking(g):
			var to: Vector2i = l.path[-1]
			var pulse := 12.0 + 2.2 * sin(Time.get_ticks_msec() / 150.0)
			_ring(Art.iso(Vector2(to) + Vector2(0.5, 0.5)), pulse, Look.GOLD, 2.0)
			_ring(Art.iso(Vector2(to) + Vector2(0.5, 0.5)), pulse * 0.6, Color("fff2c4", 0.65), 1.2)
	if not Roam.walking(g): return
	for x: Dictionary in Roam.things(g):
		if x.done or x.k == "folk": continue
		if not x.seen:
			# Felt, but not seen yet: only a light that breathes.
			if x.get("told", false): _ring(Art.iso(Vector2(x.x + 0.5, x.y + 0.5)), 16 + 5 * sin(Time.get_ticks_msec() / 300.0), Color(0.75, 0.9, 1.0, 0.8), 2)
			continue
		var at := Art.iso(Vector2(x.x + 0.5, x.y + 0.5))
		var tall := 46.0 if SPRITE.has(x.k) or x.k == "chest" else 78.0
		if x.k in ["herb", "chest", "grave"]: tall = 34.0
		var ink: Color = INK.get(x.k, Look.GOLD)
		var c := at - Vector2(0, tall + 2 * sin(Time.get_ticks_msec() / 420.0 + x.id))
		# Carved Daoist exploration medallion seal (游历秘印) with halo, double rim & pointer pip
		v.over.draw_circle(c, 16.0, Color(ink, 0.20), true, -1, true)
		v.over.draw_colored_polygon(PackedVector2Array([c + Vector2(-4.2, 12.6), c + Vector2(4.2, 12.6), c + Vector2(0.0, 18.5)]), ink)
		v.over.draw_circle(c, 13.6, Color(Look.INK, 0.92), true, -1, true)
		v.over.draw_arc(c, 13.0, 0, TAU, 30, ink, 2.0, true)
		v.over.draw_arc(c, 10.6, 0, TAU, 24, Color(ink.lightened(0.35), 0.52), 1.0, true)
		for k in 4:
			var dp := c + Vector2.from_angle(k * PI * 0.5 + PI * 0.25) * 13.0
			v.over.draw_circle(dp, 1.4, Color("fff2cc", 0.85))
		v._label(c + Vector2(0, 6), HAN.get(x.get("role", ""), Roam.THINGS[x.k][1]), 17, ink.lightened(0.24))
		if x.k == "way": v._label(at + Vector2(0, 20), RoamPage._cap(Roam.name_at(g, x.to)), 15, Look.TEXT)

func _ring(at: Vector2, wide: float, ink: Color, thick: float) -> void:
	var pts := PackedVector2Array()
	for i in 29: pts.append(at + Vector2.from_angle(i * TAU / 28) * Vector2(1, 0.5) * wide)
	v.over.draw_polyline(pts, ink, thick, true)

# --- the outer court at home ---

## Where a job is done, as far as the eye is concerned.
func _site(job: String, from: Vector2i) -> Vector2i:
	var g := v.g
	var want: Dictionary = {"farm": ["field", "garden"], "herbs": ["garden"], "cook": ["kitchen"], "care": ["dorm", "hall", "meditation"]}
	if want.has(job):
		var fit: Array = g.rooms.filter(func(r: Dictionary) -> bool: return r.done and r.type in want[job])
		if fit:
			var r: Dictionary = fit[_luck.randi() % fit.size()]
			var area := World.room_rect(r)
			return area.position + Vector2i(_luck.randi() % area.size.x, _luck.randi() % area.size.y)
	var kind := "boulder" if job == "stone" else "tree"
	var best := from
	for i in 40:
		var n: Dictionary = g.nodes[_luck.randi() % g.nodes.size()] if g.nodes else {}
		if n and n.kind == kind and Vector2(n.x, n.y).distance_to(Vector2(from)) < 26 and World.reachable(g, n.x, n.y + 1): return Vector2i(n.x, n.y + 1)
	return best

func hands(seen: Dictionary, dt: float, moving: bool) -> void:
	var g := v.g
	if War.on(g) or not Outer.open(g) or g.outer.n < 1:
		_hands.clear()
		return
	var hour := Brain.hour(g)
	if hour < 6 or hour >= 20 or g.enemies or g.outer.strike > g.time: return
	var want := mini(HANDS, ceili(g.outer.n * 0.6))
	var court: Dictionary = {}
	for r: Dictionary in g.rooms: if r.type == "outer" and r.done: court = r
	if court.is_empty(): return
	# Everybody comes and goes by the front.
	var area_ := World.room_rect(court)
	var home := Vector2i(area_.get_center().x, area_.end.y)
	while _hands.size() < want: _hands.append({"pos": Vector2(home) + Vector2(_luck.randf_range(-1, 1), _luck.randf_range(-1, 1)), "path": [], "look": 7000 + _hands.size() % 5, "wait": _luck.randf_range(0, 6), "out": false})
	_hands.resize(want)
	var jobs := []
	for j: String in g.outer.jobs: for i: int in g.outer.jobs[j]: jobs.append(j)
	for i in _hands.size():
		var u: Dictionary = _hands[i]
		if moving:
			if u.path:
				u.pos = (u.pos as Vector2).move_toward(Vector2(u.path[0]), dt * 1.1 * v.tempo)
				if u.pos.distance_to(Vector2(u.path[0])) < 0.02: u.path.pop_front()
			else:
				u.wait -= dt
				if u.wait <= 0:
					u.wait = _luck.randf_range(4, 11)
					u.out = not u.out
					var to := _site(jobs[(i * 7) % jobs.size()], home) if u.out and jobs else home
					u.path = World.path(g, u.pos, to)
		var id := "h%d" % i
		seen[id] = true
		var fresh := not v.figs.has(id)
		var face := {"look": u.look, "law": "", "stage": 0, "mood": 60, "scars": [], "focus": "balanced", "way": ""}
		var f := v._fig(id, v.actors, func(ci: Figure) -> void:
			Art.sprite(ci, "shadow")
			Studio.figure(ci, Studio.me.picture(face, ci.key), Vector2(-48, -72)))
		v._place(f, u.pos, dt, fresh, moving and not u.path.is_empty(), false)
		var pose := "stand" if u.path.is_empty() else "walk%d" % (int(f.bob) % 2)
		f.show_as("back_" + pose if f.away else pose)
