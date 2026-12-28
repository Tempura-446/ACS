class_name Relay
## Relay stations 驿站 and the flying beasts that live there. A crane goes out to whoever has a long walk ahead, the worn out first, and sets
## them down at the door they are bound for; they walk on until it comes, so nothing is lost by it. A roc carries a crowd from one station
## to the next: whoever has very far to go walks to the nearest and waits a moment for others. Nobody tires while they ride.
## Out on the map a station at a place we know shortens every road that leads past it.
## g.relay: {beasts: [{id, kind, pos, at, to, from, goal, riders, trip, who}], fed, gift, flown}. d.aboard: the beast somebody rides on.
## A beast's `to`: a station, HERE while it rests at `at`, or OUT while it fetches or carries `who`.
## d.task.hop: {a, b, since}; the task's path then leads to the station first, and its last tile stays until they board.

const HERE := -1
const OUT := -2
const ROOM := "relay"
const BEASTS := {
	"crane": {"name": "Cloud crane 云鹤", "seats": 2, "speed": 1.25, "eats": 1, "price": {"spirit": 8, "rice": 12}, "text": "Fetches whoever has a long walk ahead, the weary first, and sets them down at the door."},
	"roc": {"name": "Mountain roc 山鹏", "seats": 8, "speed": 1.0, "eats": 3, "price": {"spirit": 28, "rice": 40, "hide": 4}, "text": "Carries eight in a cabin on its back. Eats like it, too."},
}
const FAR := 16  ## steps of a way below which nobody looks at the sky
const BOARD := 10  ## steps a beast waits for more riders
const CALL := 9  ## steps of a way from which a crane comes
const WEARY := 40.0  ## rest below which somebody is fetched before all others
const PATIENCE := 80  ## steps after which people walk after all
const OUTPOST := {"wood": 24, "stone": 12, "spirit": 8}
const OUTPOSTS := 8

static func fresh(g: Dictionary) -> void:
	if not g.has("relay"): g.relay = {"beasts": [], "fed": true, "gift": false, "flown": 0}

static func stations(g: Dictionary) -> Array: return g.rooms.filter(func(r: Dictionary) -> bool: return r.type == ROOM and r.done)

static func room_for(g: Dictionary) -> int:
	return stations(g).reduce(func(n: int, r: Dictionary) -> int: return n + 1 + Works.grade(r), 0)

static func pad(r: Dictionary) -> Vector2: return Vector2(r.x + 1.5, r.y + 1.0)

static func buy_problem(g: Dictionary, kind: String) -> String:
	if stations(g).is_empty(): return "Build a station first"
	if g.relay.beasts.size() >= room_for(g): return "No perch is free"
	return "" if Sim.can_afford(g, BEASTS[kind].price) else "Costs %s" % Sim.cost_text(BEASTS[kind].price)

static func buy(g: Dictionary, kind: String) -> bool:
	if buy_problem(g, kind): return false
	Sim.pay(g, BEASTS[kind].price)
	_add(g, kind)
	Sim.say(g, "A cloud crane has come to the station. It looks at everybody from above, and it is right." if kind == "crane" else "A mountain roc has landed. The station is still shaking.", "good")
	return true

static func _add(g: Dictionary, kind: String) -> void:
	var r: Dictionary = stations(g)[0]
	g.relay.beasts.append({"id": g.next_id, "kind": kind, "pos": pad(r), "at": r.id, "to": -1, "goal": pad(r), "riders": [], "trip": -1, "who": -1})
	g.next_id += 1

# ---- trips over the wide map ----

static func _asked(g: Dictionary, t: Dictionary) -> int: return ceili(t.party.size() / float(BEASTS[t.ride].seats))

## Which beasts are out with a party. Trips begin and end in many places, so this is looked up rather than told.
static func _sync(g: Dictionary) -> void:
	var need := {}
	for t: Dictionary in g.region.trips: if BEASTS.has(t.get("ride", "")): need[t.id] = _asked(g, t)
	for b: Dictionary in g.relay.beasts:
		if b.trip < 0: continue
		if need.get(b.trip, 0) > 0: need[b.trip] -= 1
		else: b.trip = -1
	for t: Dictionary in g.region.trips:
		for b: Dictionary in g.relay.beasts:
			if need.get(t.id, 0) <= 0: break
			if b.kind == t.ride and b.trip < 0 and b.to == HERE:
				b.trip = t.id
				need[t.id] -= 1

## How many of a kind stand at home with nothing to do.
static func spare(g: Dictionary, kind: String) -> int:
	if not g.has("relay") or not g.relay.beasts: return 0
	_sync(g)
	return g.relay.beasts.filter(func(b: Dictionary) -> bool: return b.kind == kind and b.trip < 0 and b.to == HERE).size()

static func carries(g: Dictionary, kind: String, people: int) -> bool: return g.get("relay", {}).get("fed", false) and spare(g, kind) * BEASTS[kind].seats >= people

# ---- stations out there ----

static func posts(g: Dictionary) -> Array: return g.region.sites.filter(func(s: Dictionary) -> bool: return s.get("relay", false))

static func post_problem(g: Dictionary, s: Dictionary) -> String:
	if s.get("relay", false): return "There is a station here"
	if not s.known: return "Nobody knows the way"
	if s.id >= Upper.FIRST: return "Too far"
	if s.kind == "seat" and g.sects[s.sect].rel < 25: return "They do not want us here"
	if s.owner not in ["", "us"]: return "It belongs to somebody else"
	if s.threat: return "There is fighting here"
	if stations(g).is_empty(): return "Build a station at home first"
	if posts(g).size() >= OUTPOSTS: return "We cannot keep more than %d" % OUTPOSTS
	return "" if Sim.can_afford(g, OUTPOST) else "Costs %s" % Sim.cost_text(OUTPOST)

static func set_up(g: Dictionary, s: Dictionary) -> bool:
	if post_problem(g, s): return false
	Sim.pay(g, OUTPOST)
	s.relay = true
	Sim.say(g, "A relay station has opened at %s. Fresh mounts, hot tea, and somebody who knows the road." % s.name, "good")
	return true

## The stations on the way to a place, the place itself among them.
static func on_the_way(g: Dictionary, s: Dictionary) -> int:
	if not g.has("region") or s.id >= Upper.FIRST: return 0
	var to := Vector2(s.x, s.y)
	var all := Region.HOME.distance_to(to)
	return posts(g).filter(func(p: Dictionary) -> bool:
		var at := Vector2(p.x, p.y)
		return Region.HOME.distance_to(at) + at.distance_to(to) <= all * 1.15 + 4).size()

## What is left of the road, with fresh mounts at every station.
static func shorter(g: Dictionary, s: Dictionary) -> float:
	var n := on_the_way(g, s)
	return 1.0 if n == 0 else 1.0 - minf(0.4, 0.1 + 0.1 * n)

# ---- at home ----

static func riding(d: Dictionary) -> bool: return d.has("aboard")

static func waiting(d: Dictionary) -> bool: return d.get("task", {}).get("hop", {}).get("since", -1) >= 0

static func at_rest(d: Dictionary) -> bool: return riding(d) or waiting(d)

## A task has begun: would the sky be quicker?
static func start(g: Dictionary, d: Dictionary) -> void:
	var t: Dictionary = d.task
	if t.get("path", []).size() < FAR or t.kind in ["fight", "flee", "uphold", "wander"] or t.get("air", false): return
	if not g.has("relay") or not g.relay.beasts or not g.relay.fed or not Roads.home(g) or Combat.alarm(g): return
	var all := stations(g)
	if all.size() < 2 or not g.relay.beasts.any(func(b: Dictionary) -> bool: return b.trip < 0): return
	var goal := Vector2(t.pos)
	var near := func(p: Vector2) -> Dictionary: return all.reduce(func(m: Dictionary, r: Dictionary) -> Dictionary: return r if p.distance_to(pad(r)) < p.distance_to(pad(m)) else m, all[0])
	var a: Dictionary = near.call(d.pos)
	var b: Dictionary = near.call(goal)
	if a.id == b.id: return
	var walk: float = (d.pos.distance_to(pad(a)) + goal.distance_to(pad(b))) * 1.2
	if walk + pad(a).distance_to(pad(b)) / 4.0 + 4.0 > t.path.size() * 0.8: return
	var door := Roads.way_in(g, a)
	var first := World.path(g, d.pos, door)
	if first.is_empty(): first = [door]
	if Vector2(first[-1]) != Vector2(door): return
	t.path = first
	t.hop = {"a": a.id, "b": b.id, "since": -1}

## Keeps whoever has come to the station standing there. True while they are not to walk on.
static func holds(g: Dictionary, d: Dictionary) -> bool:
	var t: Dictionary = d.task
	if t.path.size() > 1 or t.path and d.pos.distance_to(Vector2(t.path[0])) > 0.3: return false
	if t.hop.since < 0: t.hop.since = g.time
	if g.time - t.hop.since > PATIENCE or g.relay.beasts.is_empty() or not g.relay.fed or not Roads.home(g):
		_walk_on(g, d)
		return false
	return true

static func _walk_on(g: Dictionary, d: Dictionary) -> void:
	d.erase("aboard")
	if d.task.is_empty(): return
	d.task.erase("hop")
	if d.task.has("pos") and d.task.has("path"): d.task.path = World.path(g, d.pos, Vector2i(d.task.pos))

static func step(g: Dictionary) -> void:
	if not g.has("relay") or not Roads.home(g): return
	if not g.relay.gift and int(g.time) % Data.HOUR == 0 and stations(g):
		g.relay.gift = true
		_add(g, "crane")
		Sim.say(g, "The station had hardly a roof when a cloud crane landed on it. It has decided to stay. Whoever is worn out will be glad of it.", "good")
	if not g.relay.beasts: return
	for b: Dictionary in g.relay.beasts:
		if b.to >= 0: _fly(g, b)
		elif b.to == OUT: _job(g, b)
	if int(g.time) % Data.HOUR == 0: _astray(g)
	if int(g.time) % 4 == 1: _send_out(g)
	if int(g.time) % 2: return
	var queue := {}
	for d: Dictionary in g.disciples:
		if waiting(d) and not riding(d):
			var k := Vector2i(d.task.hop.a, d.task.hop.b)
			if not queue.has(k): queue[k] = []
			queue[k].append(d)
	if queue:
		_sync(g)
		for k: Vector2i in queue: _serve(g, k, queue[k])

static func _serve(g: Dictionary, k: Vector2i, who: Array) -> void:
	var from := Brain.room(g, k.x)
	var to := Brain.room(g, k.y)
	if from.is_empty() or to.is_empty():
		for d: Dictionary in who: _walk_on(g, d)
		return
	var free: Array = g.relay.beasts.filter(func(b: Dictionary) -> bool: return b.trip < 0 and b.to == HERE)
	# A crowd gets the big one, if it is here or can come.
	var big := who.size() > BEASTS.crane.seats
	free.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return _worth(x, k.x, big) > _worth(y, k.x, big))
	if free.is_empty(): return
	var b: Dictionary = free[0]
	if b.at != k.x:
		# One is on its way already.
		if g.relay.beasts.any(func(x: Dictionary) -> bool: return x.to == k.x): return
		_leave(b, from, [])
		return
	var oldest: int = who.reduce(func(m: int, d: Dictionary) -> int: return mini(m, d.task.hop.since), g.time)
	if who.size() < BEASTS[b.kind].seats and g.time - oldest < BOARD: return
	who.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x.task.hop.since < y.task.hop.since)
	var on := who.slice(0, BEASTS[b.kind].seats)
	_leave(b, to, on.map(func(d: Dictionary) -> int: return d.id))
	for d: Dictionary in on:
		d.aboard = b.id
		d.pos = b.pos
	g.relay.flown += on.size()

## Who is worth flying out for: the worn out, then the laden, then whoever has the longest way.
static func _need(d: Dictionary) -> float:
	var t: Dictionary = d.task
	var n: int = t.get("path", []).size()
	if n < CALL or d.downed or riding(d) or t.has("hop") or t.get("air", false) or t.get("kind", "") in ["fight", "flee", "uphold", "wander"]: return 0.0
	return n + (60.0 - d.rest * 0.5 if d.rest < WEARY else 0.0) + (8.0 if d.has("load") else 0.0)

static func _send_out(g: Dictionary) -> void:
	if not g.relay.fed or Combat.alarm(g): return
	var free: Array = g.relay.beasts.filter(func(b: Dictionary) -> bool: return b.kind == "crane" and b.trip < 0 and (b.to == HERE or b.to >= 0 and b.riders.is_empty()))
	if free.is_empty(): return
	var taken: Array = g.relay.beasts.map(func(b: Dictionary) -> int: return b.get("who", -1))
	var list := []
	for d: Dictionary in g.disciples:
		if d.id in taken: continue
		var n := _need(d)
		if n > 0: list.append([n, d])
	list.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
	for q: Array in list:
		if free.is_empty(): return
		var d: Dictionary = q[1]
		free.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x.pos.distance_to(d.pos) > y.pos.distance_to(d.pos))
		var b: Dictionary = free[-1]
		# Not if they would be there before it.
		var air: float = (b.pos.distance_to(d.pos) + d.pos.distance_to(Vector2(d.task.path[-1]))) / BEASTS.crane.speed
		if air > d.task.path.size() * 2.2: continue
		free.pop_back()
		b.merge({"to": OUT, "who": d.id, "from": b.pos, "goal": d.pos, "riders": []}, true)

static func _job(g: Dictionary, b: Dictionary) -> void:
	var d := Person.find(g, b.who)
	var with: bool = not d.is_empty() and d.get("aboard", -1) == b.id
	if d.is_empty() or not with and _need(d) <= 0:
		_home(g, b)
		return
	if not with: b.goal = d.pos
	b.pos = b.pos.move_toward(b.goal, BEASTS[b.kind].speed)
	if with: d.pos = b.pos
	if b.pos.distance_to(b.goal) > 0.01: return
	if with:
		_walk_on(g, d)
		_home(g, b)
		return
	# To the last step of their way that lies under the open sky.
	var path: Array = d.task.path
	var i := path.size() - 1
	while i > 0 and World.room_at(g, path[i]): i -= 1
	d.aboard = b.id
	b.merge({"from": b.pos, "goal": Vector2(path[i]), "riders": [d.id]}, true)
	g.relay.flown += 1

static func _home(g: Dictionary, b: Dictionary) -> void:
	var all := stations(g)
	b.who = -1
	if all.is_empty(): b.merge({"to": HERE, "riders": []}, true)
	else: _leave(b, all.reduce(func(m: Dictionary, r: Dictionary) -> Dictionary: return r if b.pos.distance_to(pad(r)) < b.pos.distance_to(pad(m)) else m, all[0]), [])

static func _worth(b: Dictionary, at: int, big: bool) -> int: return (2 if b.at == at else 0) + (3 if big and b.kind == "roc" else 0) + (1 if not big and b.kind == "crane" else 0)

static func _leave(b: Dictionary, to: Dictionary, riders: Array) -> void: b.merge({"from": b.pos, "to": to.id, "goal": pad(to), "riders": riders}, true)

static func _fly(g: Dictionary, b: Dictionary) -> void:
	b.pos = b.pos.move_toward(b.goal, BEASTS[b.kind].speed)
	var on: Array = g.disciples.filter(func(d: Dictionary) -> bool: return d.get("aboard", -1) == b.id)
	for d: Dictionary in on: d.pos = b.pos
	if b.pos.distance_to(b.goal) > 0.01: return
	var r := Brain.room(g, b.to)
	b.merge({"at": b.to, "to": -1, "riders": []}, true)
	var out: Vector2 = Vector2(Roads.way_in(g, r)) if r else b.pos
	for d: Dictionary in on:
		d.pos = out if World.reachable(g, int(out.x), int(out.y)) else Vector2(World.center(g))
		_walk_on(g, d)

## Somebody who was called away, or sent out, in the middle of a flight.
static func _astray(g: Dictionary) -> void:
	for d: Dictionary in Person.everyone(g):
		if d.has("aboard") and not g.relay.beasts.any(func(b: Dictionary) -> bool: return b.id == d.aboard and b.to != HERE): d.erase("aboard")

## They eat first thing in the morning, or they do not fly.
static func daily(g: Dictionary) -> void:
	if not Roads.home(g) or not g.has("relay"): return
	var all := stations(g)
	for b: Dictionary in g.relay.beasts:
		if b.to == HERE and all and not all.any(func(r: Dictionary) -> bool: return r.id == b.at): b.merge({"at": all[0].id, "pos": pad(all[0])}, true)
	var need := eats(g)
	if need == 0: return
	var had: bool = g.relay.fed
	g.relay.fed = g.stock.rice >= need
	if g.relay.fed: g.stock.rice -= need
	elif had: Sim.say(g, "There is no rice for the flying beasts. They have folded their wings, and people walk.", "bad")

static func eats(g: Dictionary) -> int: return g.relay.beasts.reduce(func(n: int, b: Dictionary) -> int: return n + BEASTS[b.kind].eats, 0)

## Where another station helps most: far from those there are, and close to buildings that are far from all of them. (-1, -1) for the first.
static func suggest(g: Dictionary) -> Vector2i:
	var have: Array = g.rooms.filter(func(r: Dictionary) -> bool: return r.type == ROOM).map(pad)
	if have.is_empty(): return Vector2i(-1, -1)
	var them := []
	var box := Rect2i(Vector2i(have[0]), Vector2i.ONE)
	for r: Dictionary in g.rooms:
		if r.type == ROOM: continue
		var at := Vector2(World.room_rect(r).get_center())
		them.append([at, have.reduce(func(m: float, p: Vector2) -> float: return minf(m, p.distance_to(at)), 999.0)])
		box = box.expand(Vector2i(at))
	box = box.grow(4)
	var best := Vector2i(-1, -1)
	var top := 0.0
	for y in range(box.position.y, box.end.y, 2): for x in range(box.position.x, box.end.x, 2):
		var p := Vector2(x + 1.5, y + 1)
		if have.any(func(q: Vector2) -> bool: return q.distance_to(p) < FAR * 0.75): continue
		var s := 0.0
		for q: Array in them: s += maxf(0, q[1] - p.distance_to(q[0]))
		if s > top and World.place_problem(g, ROOM, x, y) == "" and World.reachable(g, x + 1, y + 2):
			top = s
			best = Vector2i(x, y)
	return best
