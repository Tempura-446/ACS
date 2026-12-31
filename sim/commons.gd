class_name Commons
## A lived-in mountain 人间烟火: people use what was laid out for them. At dawn they practise together on the widest paved square 晨课,
## after work they sit wherever it is pleasant, and on the evening of a feast the whole sect is out under the lanterns.
## g.commons: {rng, on, drill: {day, who, lead}, feast: day, seen: {what has been told once}}

const LEAST := 5  ## steps from side to side before an open floor is a square
const WIDEST := 11
const FROM := 6  ## the hour of morning practice, and the hour when it is over
const TILL := 9
const END := 9.5  ## until when they stand there: whoever is early waits in the row, so that the square fills
const BREATH := 2.5  ## what an hour of breathing at sunrise 吐纳 is worth against one of sitting out in the open
const RUN := 2.4  ## nobody strolls to the gong
const HEARD := 18  ## how far from the square the gong is heard
const CARRY := 4  ## and how much further with every stage of the bell tower
const FEW := 4
const DUSK := 17
const LATE := 21
const OUT := 22.5  ## when the lanterns are burnt down
const SEATS := 3  ## how many can sit in one pleasant place
const APART := 7
const FEASTS := ["plough", "clear", "boats", "seventh", "moon", "fair", "height", "eve"]
const LOUD := ["forge", "den", "yard", "cell", "kiln"]

static func fresh(g: Dictionary) -> void:
	if not g.has("commons"): g.commons = {"rng": hash(int(g.seed) * 173 + 1907) & 0xffffffff, "on": true, "drill": {}, "feast": -1, "seen": {}}

static func home(g: Dictionary) -> bool: return g.has("commons") and not War.on(g) and not Roam.here(g)

static func today(g: Dictionary) -> int: return int(g.time / Data.DAY)

# --- What the ground offers. Reckoned anew when something is built. ---

static var _now := []
static var _for := []
static var _square := {}
static var _nooks := []

static func _look(g: Dictionary) -> void:
	var quick := [g.seed, g.time, g.edit_n, g.floors.size(), g.decor.size(), g.rooms.size()]
	if quick == _now: return
	_now = quick
	var key := [g.seed, g.edit_n, g.floors.size(), g.walls.size(), g.decor.size(), g.get("courts", []).size(),
		g.rooms.reduce(func(n: int, r: Dictionary) -> int: return n * 31 + r.x * 7 + r.y + (int(r.done) + Works.grade(r)) * 1009, g.rooms.size())]
	if key == _for: return
	_for = key
	_square = _find_square(g)
	_nooks = _find_nooks(g)

static func _things(g: Dictionary) -> Dictionary:
	var out := {}
	for r: Dictionary in g.rooms:
		var s := World.room_rect(r)
		for y in range(s.position.y, s.end.y): for x in range(s.position.x, s.end.x): out[Vector2i(x, y)] = true
	for o: Dictionary in g.decor + g.wonders: out[Vector2i(o.x, o.y)] = true
	for t: Dictionary in Giants.of(g): out[Vector2i(t.x, t.y)] = true
	out[Vector2i(g.post)] = true
	for p: Vector2i in Below.ground(g): out[p] = true
	return out

## The widest open floor: paving, or the ground inside a court. {rect, yard} or nothing. A training yard will do where nothing is paved.
static func _find_square(g: Dictionary) -> Dictionary:
	var taken := _things(g)
	var free := {}
	for p: Vector2i in g.floors: if not taken.has(p) and not g.walls.has(p): free[p] = true
	for c: Dictionary in g.get("courts", []):
		var s := Precinct.inner(c)
		for y in range(s.position.y, s.end.y): for x in range(s.position.x, s.end.x):
			var p := Vector2i(x, y)
			if not taken.has(p) and not g.walls.has(p) and World.at(g, x, y) == World.GRASS: free[p] = true
	for n: Dictionary in g.nodes: if n.regrow <= g.time: free.erase(Vector2i(n.x, n.y))
	var c := Vector2(World.center(g))
	var tiles: Array = free.keys()
	tiles.sort()
	var side := {}  # the largest square whose last corner is this tile
	var best := {}
	var top := -INF
	for p: Vector2i in tiles:
		var n := mini(WIDEST, 1 + mini(mini(side.get(p + Vector2i.LEFT, 0), side.get(p + Vector2i.UP, 0)), side.get(p - Vector2i.ONE, 0)))
		side[p] = n
		if n < LEAST: continue
		var rect := Rect2i(p - Vector2i(n - 1, n - 1), Vector2i(n, n))
		var v := n - Vector2(rect.get_center()).distance_to(c) * 0.08
		if v > top:
			top = v
			best = {"rect": rect, "yard": false}
	if best: return best
	for r: Dictionary in g.rooms: if r.type == "yard" and r.done: return {"rect": World.room_rect(r), "yard": true}
	return {}

static func square(g: Dictionary) -> Dictionary:
	_look(g)
	return _square

## Where people stand in it: every other step, like the pieces on a board.
static func places(g: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var q := square(g)
	if q.is_empty(): return out
	var s: Rect2i = q.rect
	for y in range(s.position.y, s.end.y): for x in range(s.position.x, s.end.x):
		if (x - s.position.x + y - s.position.y) % 2 == 0 and World.reachable(g, x, y): out.append(Vector2i(x, y))
	return out

## Pleasant places, the best first: {k, id, pos, worth, why, name}. `why` says what makes them so.
static func nooks(g: Dictionary) -> Array:
	_look(g)
	return _nooks

static func _find_nooks(g: Dictionary) -> Array:
	var taken := _things(g)
	var c := World.center(g)
	var found := []
	for r: Dictionary in g.rooms: if r.done and Marvels.LIST.has(r.type):
		var door := Roads.way_in(g, r)
		if World.reachable(g, door.x, door.y): found.append({"k": r.type, "pos": door, "worth": 5.0 + Works.grade(r), "why": [["One of our great works", 5 + Works.grade(r)]], "name": Data.ROOMS[r.type].name})
	for t: Dictionary in Giants.of(g):
		var p := Vector2i(t.x + 1, t.y + 1)
		if Vector2(p).distance_to(c) < 40 and World.reachable(g, p.x, p.y): found.append({"k": "tree", "pos": p, "worth": 4.0, "why": [["Under a great tree", 4]], "name": Giants.LIST[t.k].name})
	for o: Dictionary in g.decor:
		if o.kind not in ["basin", "blossom"]: continue
		var p := Vector2i(o.x, o.y + 1)
		if World.reachable(g, p.x, p.y) and not taken.has(p): found.append({"k": o.kind, "pos": p, "worth": 2.0, "why": [[Data.DECOR[o.kind].name, 2]], "name": Data.DECOR[o.kind].name})
	# A bank counts once somebody has made a way to it.
	for f: Vector2i in g.floors:
		if (f.x + f.y) % 2 or Vector2(f).distance_to(c) > 40: continue
		for way: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if World.at(g, f.x + way.x, f.y + way.y) != World.WATER: continue
			if World.reachable(g, f.x, f.y) and not taken.has(f): found.append({"k": "water", "pos": f, "worth": 3.0, "why": [["By the water", 3]], "name": "The bank"})
			break
	for x: Dictionary in found: _judge(g, x)
	found.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.worth > b.worth if a.worth != b.worth else a.pos < b.pos)
	var out := []
	for x: Dictionary in found:
		if out.size() >= 10: break
		if x.worth < 2 or out.any(func(o: Dictionary) -> bool: return Vector2(o.pos).distance_to(Vector2(x.pos)) < APART): continue
		x.id = out.size()
		out.append(x)
	return out

static func _judge(g: Dictionary, x: Dictionary) -> void:
	var near := Rect2i(x.pos, Vector2i.ONE).grow(3)
	var green: int = mini(3, g.decor.filter(func(o: Dictionary) -> bool: return near.has_point(Vector2i(o.x, o.y)) and Vector2i(o.x, o.y + 1) != x.pos).size())
	if green: x.why.append(["Ornaments around it", green])
	if x.k != "tree" and Giants.of(g).any(func(t: Dictionary) -> bool: return near.has_point(Vector2i(t.x, t.y))): x.why.append(["Under a great tree", 2])
	if x.k != "water" and _wet(g, near.grow(-1)): x.why.append(["By the water", 1])
	var c := Precinct.at(g, x.pos)
	if c and c.kind in ["living", "study", "guests"]: x.why.append(["Inside a quiet court", c.grade])
	var loud: int = g.rooms.filter(func(r: Dictionary) -> bool: return r.type in LOUD and near.grow(2).intersects(World.room_rect(r))).size()
	if loud: x.why.append(["Noise and smoke next to it", -2 * loud])
	x.worth = 0.0
	for w: Array in x.why: x.worth += w[1]

static func _wet(g: Dictionary, s: Rect2i) -> bool:
	for y in range(s.position.y, s.end.y): for x in range(s.position.x, s.end.x): if World.at(g, x, y) == World.WATER: return true
	return false

# --- Morning practice ---

static func hourly(g: Dictionary) -> void:
	if not home(g): return
	var h := int(Brain.hour(g))
	var m: Dictionary = g.commons
	if h == FROM: _bell(g)
	elif h == TILL and m.drill.get("day", -1) == today(g): _over(g)
	if feast(g) and h >= DUSK and h < LATE: _drums(g, h)

static func heard(g: Dictionary) -> int: return HEARD + CARRY * Works.best(g.rooms, "bell")

static func fit(d: Dictionary) -> bool: return not d.downed and d.ill.is_empty() and not d.has("penance") and not Golden.hidden(d) and d.food >= 35

## The gong: whoever can come and has a place to stand comes out, those who live nearest first.
static func _bell(g: Dictionary) -> void:
	var m: Dictionary = g.commons
	m.drill = {}
	if not m.on or g.enemies or g.raid_warned and g.next_raid - g.time < 2 * Data.HOUR or Sim.weather(g) == "rain" or not Halls.open(g): return
	var spots := places(g)
	if spots.size() < FEW: return
	var mid := Vector2(square(g).rect.get_center())
	var all: Array = Person.folk(g).filter(func(d: Dictionary) -> bool:
		return fit(d) and d.rest >= 55 and not Halls.works_nights(d) and Mind.reachable(d) and not d.task.has("for_job"))
	var ready := all.size()
	all = all.filter(func(d: Dictionary) -> bool: return d.pos.distance_to(mid) < heard(g))
	m.far = ready - all.size()
	if all.size() < FEW: return
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.pos.distance_squared_to(mid) < b.pos.distance_squared_to(mid))
	all = all.slice(0, spots.size())
	var lead: Dictionary = all.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if a.skills.combat + a.rank * 3 >= b.skills.combat + b.rank * 3 else b)
	all.erase(lead)
	all.push_front(lead)
	m.drill = {"day": today(g), "lead": lead.id, "who": all.map(func(d: Dictionary) -> int: return d.id)}
	for d: Dictionary in all: d.task = {}

static func calls(g: Dictionary, d: Dictionary) -> bool:
	if not home(g) or not g.get("commons", {}).get("drill", {}) or g.enemies: return false
	var x: Dictionary = g.commons.drill
	return x.day == today(g) and d.get("drilled", -1) != today(g) and Brain.hour(g) >= FROM and Brain.hour(g) < END and d.id in x.who

static func go(g: Dictionary, d: Dictionary) -> void:
	var spots := places(g)
	var i: int = g.commons.drill.who.find(d.id)
	if spots.is_empty(): return
	# Whoever leads stands in front, in the middle of the first row, and the others fill up behind.
	var s: Rect2i = square(g).rect
	var front := Vector2(s.get_center().x, s.position.y)
	spots.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return Vector2(a).distance_squared_to(front) < Vector2(b).distance_squared_to(front))
	Brain._start(g, d, "drill", spots[mini(i, spots.size() - 1)], TILL * Data.HOUR)
	d.why = "the gong has sounded"

static func _over(g: Dictionary) -> void:
	var m: Dictionary = g.commons
	var there: Array = g.disciples.filter(func(d: Dictionary) -> bool: return d.id in m.drill.who and d.get("drilled", -1) == today(g))
	m.last = {"day": today(g), "n": there.size()}
	if there.size() < FEW: return
	var more := 1.0 + 0.5 * Works.best(g.rooms, "bell")
	var lead := Person.find(g, m.drill.lead)
	for d: Dictionary in there:
		Person.learn(d, "combat", 0.12 * more)
		Person.learn(d, "step", 0.12 * more)
		Person.feel(g, d, "We greeted the sun together", 3, 1)
		if lead and d.id != lead.id: Person.change_bond(g, d, lead, 0.4)
	if not m.seen.has("drill"):
		m.seen.drill = true
		Sim.say(g, "%d of us greeted the sun together on the square. It looked almost like a sect." % there.size(), "good")

# --- Feasts ---

static func celebrate(g: Dictionary, what: String) -> void: if g.has("commons") and what in FEASTS: g.commons.feast = today(g)

## Something to celebrate that no calendar knows: tonight, or tomorrow when the lamps are out already.
static func rejoice(g: Dictionary) -> void: if g.has("commons"): g.commons.feast = today(g) + (0 if Brain.hour(g) < DUSK + 1 else 1)

static func feast(g: Dictionary) -> bool: return home(g) and g.commons.feast == today(g) and not g.enemies

## How bright the lanterns are, from 0 to 1.
static func lanterns(g: Dictionary) -> float:
	if not feast(g): return 0.0
	var h := Brain.hour(g)
	return clampf(minf(h - (DUSK - 0.5), 23.5 - h), 0.0, 1.0)

static func _drums(g: Dictionary, h: int) -> void:
	for d: Dictionary in g.disciples: if int(d.id) % 2 == h % 2 and invited(g, d) and Mind.reachable(d) and d.task.get("kind", "") not in ["feast", "eat", "sleep", "tend", "treat", "nurse", "bear"] and not d.task.has("for_job"): d.task = {}

static func invited(g: Dictionary, d: Dictionary) -> bool:
	return feast(g) and Brain.hour(g) >= DUSK and Brain.hour(g) < LATE and fit(d) and not Myself.is_me(d) and d.rest >= 25 and d.get("feasted", -1) != today(g)

## Where people stand on such an evening: on the square, and round it when it is small.
static func round_about(g: Dictionary) -> Array[Vector2i]:
	var q := square(g)
	var s: Rect2i = q.rect if q else Rect2i(World.center(g) - Vector2i(3, 3), Vector2i(7, 7))
	if s.size.x < 9: s = s.grow(3)
	var out: Array[Vector2i] = []
	for y in range(s.position.y, s.end.y): for x in range(s.position.x, s.end.x):
		if (x - s.position.x + y - s.position.y) % 2 == 0 and World.reachable(g, x, y) and not g.walls.has(Vector2i(x, y)) and (q and q.rect.has_point(Vector2i(x, y)) or not World.room_at(g, Vector2i(x, y))): out.append(Vector2i(x, y))
	return out

static func join(g: Dictionary, d: Dictionary) -> void:
	var spots := round_about(g)
	Brain._start(g, d, "feast", spots[(int(d.id) * 7) % spots.size()] if spots else World.center(g), 60)
	d.why = "nobody works tonight"

# --- Somewhere to sit ---

static func options(g: Dictionary, d: Dictionary) -> Array:
	var out := []
	if not home(g) or not g.has("commons") or Sim.weather(g) == "rain" or d.get("sat", -9999) + Data.DAY * 0.6 > g.time: return out
	var t := Mind.temper(d)
	var sat := {}
	for o: Dictionary in g.disciples: if o.task.get("kind", "") == "linger": sat[o.task.nook] = sat.get(o.task.nook, 0) + 1
	for x: Dictionary in nooks(g):
		if d.pos.distance_to(Vector2(x.pos)) > 24: continue
		var there: int = sat.get(x.pos, 0)
		if there >= SEATS: continue
		var at := _seat(g, x.pos, there)
		out.append({"kind": "linger", "prio": 0.25 + t.curious * 0.2 + t.social * 0.12 * (1 + there) + x.worth * 0.06, "pos": at, "left": 46, "extra": {"nook": x.pos, "place": x.k, "worth": x.worth}})
	return out

static func _seat(g: Dictionary, p: Vector2i, n: int) -> Vector2i:
	for off: Vector2i in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.ONE, Vector2i.UP]:
		if not World.reachable(g, p.x + off.x, p.y + off.y): continue
		if n <= 0: return p + off
		n -= 1
	return p

## One step of any of these. True when it is one of ours.
static func work(g: Dictionary, d: Dictionary, t: Dictionary) -> bool:
	match t.kind:
		"drill":
			d.drilled = today(g)
			t.left -= 1
			if not t.has("rate"): t.rate = Cultivation.qi_rate(g, d, {}) * BREATH
			if d.stage > 0 and not Cultivation.is_full(d): Cultivation.gain(g, d, t.rate)
			if Brain.hour(g) >= END: t.left = 0
		"feast":
			t.left -= 1
			if Brain.hour(g) >= OUT: t.left = 0
			if t.left <= 0:
				d.feasted = today(g)
				Person.feel(g, d, "Lanterns, and everybody out", 7, 2)
				for o: Dictionary in g.disciples: if o.id != d.id and o.task.get("kind", "") == "feast" and o.pos.distance_to(d.pos) < 2.5: Person.change_bond(g, d, o, 1.5)
		"linger":
			t.left -= 1
			d.rest = minf(100, d.rest + 0.12)
			if t.left <= 0: _sat(g, d, t)
		"bear": bear(g, d, t)
		_: return false
	return true

static func _sat(g: Dictionary, d: Dictionary, t: Dictionary) -> void:
	d.sat = g.time
	Person.feel(g, d, {"water": "Sat by the water for a while", "tree": "Sat in the shade of something older than us all"}.get(t.place, "Sat somewhere beautiful"), 2 + mini(6, int(t.worth * 0.5)), 1.2)
	d.demon = maxf(0, d.demon - 2)
	Marvels.touch(g, d, t.place)
	for o: Dictionary in g.disciples:
		if o.id == d.id or o.task.get("kind", "") != "linger" or o.task.nook != t.nook: continue
		Person.change_bond(g, d, o, 3.0)
		d.talked = g.time

# --- The wounded are not left lying ---

## Where they would be carried, or nothing: a healing house that is not under their back already.
static func ward(g: Dictionary, o: Dictionary) -> Dictionary:
	if not home(g) or g.enemies: return {}
	var best := {}
	for r: Dictionary in g.rooms: if r.type == "infirmary" and r.done and (best.is_empty() or Brain._near(o, r) < Brain._near(o, best)): best = r
	return {} if best.is_empty() or World.room_rect(best).has_point(Vector2i(o.pos.round())) else best

## Goes to them, lays them on the litter, and draws it to the healing house.
static func bear(g: Dictionary, d: Dictionary, t: Dictionary) -> void:
	var o := Person.find(g, t.with)
	if o.is_empty() or not o.downed or g.enemies:
		t.left = 0
		return
	if not t.has("ward"):
		var r := ward(g, o)
		if r.is_empty() or d.pos.distance_to(o.pos) > 2.5:
			t.left = 0
			return
		t.ward = r.id
		t.pos = Brain._spot(g, r)
		t.path = World.path(g, d.pos, t.pos)
		t.left = 10
		if t.path.is_empty(): t.left = 0
		return
	o.pos = d.pos
	t.left = 0
	Mind.remember(g, o, "saved", "%s pulled me home on the litter" % Lives.short(d), 6, d.id)
	Person.change_bond(g, d, o, 8)

## Whoever lies on the litter goes where it goes.
static func drawn(g: Dictionary, d: Dictionary) -> void:
	if d.task.get("kind", "") != "bear" or not d.task.has("ward"): return
	var o := Person.find(g, d.task.with)
	if o and o.downed and d.task.path: o.pos = d.pos - (Vector2(d.task.path[0]) - d.pos).limit_length(1.0) * 0.9
