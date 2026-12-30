class_name Sightseers
## Strangers who come to look 游人. They walk from the gate to whatever we have worth seeing, and talk about it at home: about the
## sights, about the way they walked on, and about what lay beside it. Nobody has to receive them.
## g.tours: {rng, next, last: {day, who, lines: [[text, value, place]], sum}, n, best}

const FIRST := 8  ## how far along the path a sect must be
const STOPS := 5
const STAY := 46
const FACES := ["A family from the river villages", "Two students with a brush case", "An old couple, very slow", "A painter", "Three carters with a day to lose", "Somebody who says they are not from another sect", "A grandmother and four grandchildren", "A travelling doctor"]
const LOVED := {"mart": "\"I only went to look. I bought a hat.\"", "great": "\"You could lose our village in that hall.\"", "marvel": "\"I will be telling people about that until I am old.\"", "tree": "\"The tree alone was worth the stairs.\"", "wonder": "\"My mother told me about this. It is smaller. It is better.\"",
	"court": "\"A gate with a name on it, and swept behind it.\"", "drill": "\"All of them at once, like one person!\"", "water": "\"We sat down by the water and forgot what time it was.\"", "gate": "\"Even the gate made me stand up straight.\""}
const AGAIN := {"marvel": "\"And then there was another one.\"", "tree": "\"I put my hand on the bark. It was warm.\"", "wonder": "\"We left a coin there. One does.\"", "court": "\"One wall inside another, and everything in its place.\"", "water": "\"There were fish.\""}
const AT := {"mart": "The market street", "great": "The great hall", "gate": "The mountain gate", "drill": "The square", "water": "The bank"}

static func fresh(g: Dictionary) -> void:
	if not g.has("tours"): g.tours = {"rng": hash(int(g.seed) * 89 + 4421) & 0xffffffff, "next": g.time + 2 * Data.DAY, "last": {}, "n": 0, "best": 0}

## Everything worth a detour, the best first: {k, pos, worth, name}.
static func sights(g: Dictionary) -> Array:
	var out := []
	for r: Dictionary in g.rooms:
		if not r.done: continue
		if r.type == "great": out.append({"k": "great", "pos": Roads.way_in(g, r), "worth": 1 + Works.grade(r), "name": AT.great})
		elif Marvels.is_one(r.type): out.append({"k": "marvel", "pos": Roads.way_in(g, r), "worth": 3 + 2 * Works.grade(r), "name": Data.ROOMS[r.type].name})
	for t: Dictionary in Giants.of(g): out.append({"k": "tree", "pos": Vector2i(t.x + 1, t.y + 1), "worth": 3, "name": Giants.LIST[t.k].name})
	for w: Dictionary in g.wonders: out.append({"k": "wonder", "pos": Vector2i(w.x, w.y + 1), "worth": 2, "name": Data.WONDERS[w.kind].name})
	for c: Dictionary in g.get("courts", []): out.append({"k": "court", "pos": Vector2i(c.gate) + Precinct.facing(c), "worth": c.grade, "name": Precinct.title(c)})
	if Mart.spots(g).size() >= 3: out.append({"k": "mart", "pos": Mart.door(g, g.mart.shops[0]), "worth": 1 + Mart.grade(g), "name": AT.mart})
	var q := Commons.square(g)
	if q and not q.yard: out.append({"k": "drill", "pos": Vector2i(q.rect.position.x + q.rect.size.x / 2, q.rect.end.y - 1), "worth": 2, "name": AT.drill})
	for x: Dictionary in Commons.nooks(g): if x.k == "water": out.append({"k": "water", "pos": x.pos, "worth": 2, "name": AT.water})
	var c := Vector2(World.center(g))
	out = out.filter(func(x: Dictionary) -> bool: return Vector2(x.pos).distance_to(c) < 44 and World.reachable(g, x.pos.x, x.pos.y))
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.worth > b.worth if a.worth != b.worth else a.pos < b.pos)
	return out

## The best of them, but never more than two of a kind: nobody tells at home about a fourth tree.
static func choice(g: Dictionary) -> Array:
	var out := []
	var n := {}
	for x: Dictionary in sights(g):
		n[x.k] = n.get(x.k, 0) + 1
		if x.k != "marvel" and n[x.k] > 2: continue
		out.append(x)
		if out.size() >= STOPS: break
	return out

## The walk they take: a few of the best, each time the nearest of those that are left.
static func route(g: Dictionary) -> Array:
	var some := choice(g)
	var at := Roads.root(g)
	var out := []
	while some:
		some.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.pos.distance_squared_to(at) < b.pos.distance_squared_to(at))
		out.append(some.pop_front())
		at = out[-1].pos
	return out

static func gap(g: Dictionary) -> int: return maxi(2, 6 - Renown.grade(g))

static func hourly(g: Dictionary) -> void:
	if not Commons.home(g) or not g.has("tours") or g.goal < FIRST or g.time < g.tours.next: return
	var h := int(Brain.hour(g))
	if h < 9 or h > 13 or g.enemies or g.raid_warned or g.event or g.guests or Sim.weather(g) == "rain": return
	come(g)

static func come(g: Dictionary) -> bool:
	var t: Dictionary = g.tours
	t.next = g.time + gap(g) * Data.DAY
	var walk := route(g)
	if walk.size() < 2: return false
	var from := Roads.root(g) if Roads.of(g).get("gate", {}) else Vector2i(Guests.edge(g))
	var line: int = Rng.i(t, 0, FACES.size() - 1)
	t.now = {"who": line, "walk": walk, "lines": [], "steps": 0, "paved": 0, "bad": {}, "left": 0}
	var gate: Dictionary = Roads.of(g).get("gate", {})
	if gate and gate.grade >= 2: t.now.lines.append([LOVED.gate, gate.grade, AT.gate])
	for i in [3, 2, 2, 1, 3, 1, 3, 1][line]:
		g.guests.append({"id": g.next_id, "person": Guests.stranger(g), "title": FACES[line] if i == 0 else "", "pos": Vector2(from) + Vector2(i * 0.6, i * 0.3), "path": [], "stage": "tour", "event": {}, "cool": 0, "i": i, "stop": -1, "wait": i * 5})
		g.next_id += 1
	return true

static func party(g: Dictionary) -> Array: return g.guests.filter(func(u: Dictionary) -> bool: return u.stage == "tour")

## One step of one of them. The first leads and looks about, the rest go where they went.
static func step(g: Dictionary, u: Dictionary) -> void:
	var t: Dictionary = g.get("tours", {}).get("now", {})
	if t.is_empty() or g.enemies:
		g.tours.erase("now")
		Guests._leave(g, u)
		return
	if u.wait > 0:
		u.wait -= 1
		return
	var walk: Array = t.walk
	if u.i == 0 and u.stop >= 0: _judge(g, walk[u.stop], t)
	u.stop += 1
	if u.stop < walk.size():
		var to: Vector2i = walk[u.stop].pos
		if u.i:
			var by: Vector2i = to + [Vector2i(1, 0), Vector2i(0, 1)][(int(u.i) - 1) % 2]
			if World.reachable(g, by.x, by.y): to = by
		u.path = World.path(g, u.pos, to)
		u.wait = STAY
		return
	if u.i == 0: _home(g, t)
	Guests._leave(g, u)

## Whoever leads sees where they walk and what lies beside it.
static func along(g: Dictionary, u: Dictionary) -> void:
	var t: Dictionary = g.get("tours", {}).get("now", {})
	if u.i or t.is_empty(): return
	var p := Vector2i(u.pos.round())
	t.steps += 1
	if g.floors.has(p): t.paved += 1
	if t.steps % 6: return
	var near := Rect2i(p, Vector2i.ONE).grow(4)
	for r: Dictionary in g.rooms: if r.has("ruin") and not r.done and near.intersects(World.room_rect(r)): t.bad.ruin = Data.ROOMS[r.type].name
	if g.get("goods", {}).get("heaps", []).any(func(x: Dictionary) -> bool: return near.has_point(Vector2i(x.x, x.y))): t.bad.heap = true
	if g.disciples.any(func(d: Dictionary) -> bool: return d.downed and near.has_point(Vector2i(d.pos.round()))): t.bad.hurt = true

static func _judge(g: Dictionary, x: Dictionary, t: Dictionary) -> void:
	# A full square is another sight than an empty one.
	var more: int = 2 if x.k == "drill" and g.commons.get("last", {}).get("n", 0) >= 12 else 0
	# Nobody says the same thing twice.
	var said: String = LOVED[x.k]
	if t.lines.any(func(l: Array) -> bool: return l[0] == said): said = AGAIN.get(x.k, said)
	t.lines.append([said, x.worth + more, x.name])

static func _home(g: Dictionary, t: Dictionary) -> void:
	var tour: Dictionary = g.tours
	tour.erase("now")
	var lines: Array = t.lines
	lines.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
	var paved: float = t.paved / float(maxi(1, t.steps))
	if paved >= 0.7: lines.append(["\"And one keeps one's shoes clean the whole way.\"", 3, "The ways"])
	elif paved < 0.35: lines.append(["\"We walked through wet grass from one end to the other.\"", -3, "The ways"])
	if t.bad.has("ruin"): lines.append(["\"There was a ruin by the way, and nobody seemed to mind.\"", -3, t.bad.ruin])
	if t.bad.has("heap"): lines.append(["\"Rice and planks, just lying there.\"", -1, "By the way"])
	if t.bad.has("hurt"): lines.append(["\"Somebody was lying on the ground. We did not like to ask.\"", -4, "By the way"])
	var sum: int = lines.reduce(func(n: int, l: Array) -> int: return n + l[1], 0)
	tour.last = {"day": Commons.today(g), "who": FACES[t.who], "lines": lines, "sum": sum}
	tour.n += 1
	# A name grows by what is new to people: more than they had ever told before counts most.
	var fame := clampi(sum / 9, -1, 2) + (1 if sum > tour.best else 0)
	tour.best = maxi(tour.best, sum)
	g.fame = maxi(0, g.fame + fame)
	var alms := clampi(sum / 6, 0, 5)
	if alms: Market.earn(g, "Alms of visitors", alms)
	Sim.say(g, ("Visitors walked through the sect and went home talking: fame %+d%s." % [fame, ", %d spirit stones in the bowl by the gate" % alms if alms else ""]) if fame > 0 else "Visitors walked through the sect and went home. They did not say much." if fame == 0 else "Visitors walked through the sect, and what they tell at home does us no good: fame %+d." % fame, "good" if fame > 0 else "info" if fame == 0 else "bad")
