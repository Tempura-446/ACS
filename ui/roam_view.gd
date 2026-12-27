class_name RoamView
## Draws what belongs to the world beyond the gate: finds and signposts with their seals, the light of each kind of
## land, and at home the hands of the outer court on their way to the fields. The valley calls it; the rules never do.

## The sprite something lies there as. People are drawn as people.
const SPRITE := {"way": "post", "herb": "bush1", "ore": "crystal", "cave": "boulder1", "shrine": "shrine", "den": "boulder0", "spring": "spring", "stele": "stele", "grave": "rubble", "board": "post"}
const HAN := {"store": "杂", "herbs": "药", "smith": "铁", "inn": "宿", "sale": "拍"}
const INK := {"way": Color("e9d9b0"), "den": Color("e8604c"), "herb": Color("7fd08a"), "ore": Color("9fd0e8"), "chest": Color("f0c04a"), "cave": Color("b39ae0"), "hermit": Color("f0c04a"),
	"lost": Color("f09a5a"), "spring": Color("8fd6e6"), "grave": Color("b8b0a8")}
const LIGHT := {"wood": Color(0.9, 1.0, 0.9), "bamboo": Color(0.9, 1.04, 0.92), "ruin": Color(1.02, 0.95, 0.88), "gorge": Color(1.03, 0.94, 0.84), "pass": Color(0.93, 0.98, 1.08), "mist": Color(0.88, 0.95, 1.02), "town": Color(1.04, 1.0, 0.92)}
const HANDS := 9  ## as many as are drawn, however many there are

var v: Valley
var _hands: Array = []  ## {pos, path, look, wait}, only for the eye
var _luck := RandomNumberGenerator.new()

func clear() -> void: _hands.clear()

## The season the ground wears: it is always winter on the pass.
static func season(g: Dictionary) -> String:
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
	if k != "chest":
		Art.sprite(ci, SPRITE[k])
		if k in ["cave", "den"]:
			# a mouth in the rock
			ci.draw_colored_polygon(_dome(Vector2(-1, -2), 13, 17), Color("120c10"))
			ci.draw_arc(Vector2(-1, -2), 13, PI, TAU, 16, Color("5a4a40"), 2, true)
			if k == "den": for e: float in [-5.0, 3.0]: ci.draw_circle(Vector2(e, -8), 1.4, Color("ffb84a"))
		return
	Art.sprite(ci, "shadow")
	var wood := Color("6b3a22")
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-13, -8), Vector2(0, -2), Vector2(0, 8), Vector2(-13, 2)]), wood)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(13, -8), Vector2(0, -2), Vector2(0, 8), Vector2(13, 2)]), wood.darkened(0.25))
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-14, -9), Vector2(0, -16), Vector2(14, -9), Vector2(0, -2)]), wood.lightened(0.18))
	for a: Array in [[Vector2(-14, -9), Vector2(0, -2)], [Vector2(14, -9), Vector2(0, -2)], [Vector2(0, -2), Vector2(0, 8)], [Vector2(-14, -9), Vector2(0, -16)], [Vector2(14, -9), Vector2(0, -16)]]:
		ci.draw_line(a[0], a[1], Color("d9a94e"), 1.6, true)
	ci.draw_circle(Vector2(0, 1), 2.6, Color("f0c04a"))

static func _dome(at: Vector2, wide: float, tall: float) -> PackedVector2Array:
	var out := PackedVector2Array([at + Vector2(-wide, 6), at + Vector2(wide, 6)])
	for i in 13: out.append(at + Vector2(cos(-i * PI / 12.0) * wide, sin(-i * PI / 12.0) * tall))
	return out

## Seals over whatever can be walked up to, names of roads, and a ring round the one who leads.
func over() -> void:
	var g := v.g
	if not Roam.here(g): return
	var l := Roam.lead(g)
	if l and v.figs.has("g%d" % l.id):
		var p: Vector2 = v.figs["g%d" % l.id].position
		_ring(p, 18, Look.GOLD, 2.2)
		if l.path and Roam.walking(g):
			var to: Vector2i = l.path[-1]
			_ring(Art.iso(Vector2(to) + Vector2(0.5, 0.5)), 12 + 2 * sin(Time.get_ticks_msec() / 150.0), Look.GOLD, 2)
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
		v.over.draw_circle(c, 12.5, Color(Look.INK, 0.9))
		v.over.draw_arc(c, 12.5, 0, TAU, 28, ink, 2, true)
		v._label(c + Vector2(0, 6), HAN.get(x.get("role", ""), Roam.THINGS[x.k][1]), 17, ink.lightened(0.2))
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
			ci.draw_texture(Studio.me.picture(face, ci.key), Vector2(-48, -72)))
		v._place(f, u.pos, dt, fresh, moving and not u.path.is_empty(), false)
		var pose := "stand" if u.path.is_empty() else "walk%d" % (int(f.bob) % 2)
		f.show_as("back_" + pose if f.away else pose)
