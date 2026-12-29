class_name Guests
## Outsiders who walk into the valley: envoys, peddlers, strangers, and allied fighters during a raid.

static func edge(g: Dictionary) -> Vector2:
	var c := Vector2(World.center(g))
	var got := Vector2i(c)
	var home := Wide.home(g)
	for _i in 400:
		var p := home.position + Vector2i(Rng.i(g, 1, home.size.x - 2), Rng.i(g, 1, home.size.y - 2))
		var far := Vector2(p).distance_to(c)
		if far > 15 and far < 22 and World.reachable(g, p.x, p.y): return Vector2(p)
		if World.reachable(g, p.x, p.y) and far < 22: got = p
	return Vector2(got)

static func arrive(g: Dictionary, person: Dictionary, title: String, event: Dictionary) -> void:
	var at := edge(g)
	var to := World.center(g) + Vector2i(Rng.i(g, -1, 1), 2)
	var seat := Court.hall(g)
	if seat and seat.done: to = Vector2i(seat.x + 2, seat.y + 2)
	g.guests.append({"id": g.next_id, "person": person, "title": title, "pos": at, "path": World.path(g, at, to), "stage": "in", "event": event, "cool": 0})
	g.next_id += 1

static func stranger(g: Dictionary, sect := "") -> Dictionary:
	var law: String = Sects.leader(sect).law if sect else ""
	return {"look": Rng.i(g, 0, 9999), "law": law, "stage": 2 if sect else 0, "mood": 60, "scars": [], "focus": "balanced"}

static func call_allies(g: Dictionary) -> void:
	for id: String in g.sects:
		if not g.sects[id].ally and not War.bowed(g, id) and not Concord.helps(g, id): continue
		for i in 2: arrive(g, stranger(g, id), Sects.ALL[id].fighter, {})
		for u: Dictionary in g.guests.slice(-2):
			u.stage = "fight"
			u.power = 6 + g.sects[id].power * 0.08
			u.el = Sects.ALL[id].el
		Sim.say(g, "The %s sends two fighters to our side." % Sects.ALL[id].name, "good")
	if g.peak and g.peak.lean == "watch":
		for i in 2: arrive(g, stranger(g, ""), g.peak.name, {})
		var best: Array = g.peak.people.map(func(d: Dictionary) -> float: return Person.attack(d))
		best.sort()
		for u: Dictionary in g.guests.slice(-2):
			u.stage = "fight"
			u.power = maxf(6, best[-1] * 0.7)
		Sim.say(g, "Two fighters come running from %s." % g.peak.name, "good")

static func step(g: Dictionary) -> void:
	for u: Dictionary in g.guests.duplicate():
		if u.stage == "fight":
			_fight(g, u)
			continue
		if u.stage == "in" and g.enemies: _leave(g, u)
		if u.path:
			u.pos = u.pos.move_toward(Vector2(u.path[0]), 0.2 * World.pace(g, u.pos))
			if u.pos.distance_to(Vector2(u.path[0])) < 0.01:
				u.path.pop_front()
				if u.stage == "tour": Sightseers.along(g, u)
			continue
		match u.stage:
			"folk": Town.live(g, u)
			"tour": Sightseers.step(g, u)
			"in":
				if g.event or g.trib or g.bout: continue
				_leave(g, u)
				# Whoever they came to see may have gone while they were on the stairs.
				if [u.event.get("who", -1), u.event.get("other", -1)].all(func(id: int) -> bool: return id < 0 or not Person.any(g, id).is_empty()): g.event = u.event
			"out": g.guests.erase(u)

static func _leave(g: Dictionary, u: Dictionary) -> void:
	u.stage = "out"
	u.path = World.path(g, u.pos, Vector2i(edge(g)))

static func _fight(g: Dictionary, u: Dictionary) -> void:
	if g.enemies.is_empty():
		_leave(g, u)
		return
	var foe: Dictionary = g.enemies[0]
	for e: Dictionary in g.enemies:
		if u.pos.distance_to(e.pos) < u.pos.distance_to(foe.pos): foe = e
	u.cool -= 1
	if u.pos.distance_to(foe.pos) <= 1.6:
		u.path = []
		if u.cool <= 0:
			u.cool = 12
			Combat._hit_enemy(g, foe, u.power * Rng.between(g, 0.8, 1.2), {}, u.get("el", ""))
		return
	if u.path.is_empty() or int(g.time + u.id) % 12 == 0: u.path = World.path(g, u.pos, Vector2i(foe.pos.round()))
	if u.path:
		u.pos = u.pos.move_toward(Vector2(u.path[0]), 0.22 * World.pace(g, u.pos))
		if u.pos.distance_to(Vector2(u.path[0])) < 0.01: u.path.pop_front()
