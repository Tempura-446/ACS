class_name Combat

static func wants_to_fight(d: Dictionary) -> bool:
	if d.prio.guard <= 0 or d.hp < Person.max_hp(d) * 0.2: return false
	return not d.traits.has("timid") or d.prio.guard >= 3

static func fight(g: Dictionary, d: Dictionary) -> void:
	var foe := {}
	var best := 1e9
	for e: Dictionary in g.enemies:
		var dist: float = d.pos.distance_to(e.pos)
		if dist < best:
			best = dist
			foe = e
	if d.task.get("kind", "") != "fight": d.task = {"kind": "fight", "path": [], "room": -1, "left": 1, "pos": Vector2i.ZERO}
	if best <= 1.6:
		d.task.path = []
		if d.cool <= 0:
			d.cool = 10
			_hit_enemy(g, foe, Person.attack(d) * Rng.between(g, 0.8, 1.2), d)
			Person.learn(d, "combat", 0.05)
	else:
		# Meet attackers near home rather than chasing them across the valley.
		var to := Vector2i(foe.pos.round())
		if d.task.path.is_empty() or int(g.time) % 10 == d.id % 10:
			d.task.path = World.path(g, d.pos, to) if foe.pos.distance_to(Vector2(World.center(g))) < 13 else World.path(g, d.pos, World.center(g))
		Brain.walk(g, d)
	d.cool -= 1

static func _hit_enemy(g: Dictionary, e: Dictionary, dmg: float, by: Dictionary) -> void:
	e.hp -= dmg
	g.fx.append({"pos": e.pos, "text": str(roundi(dmg)), "kind": "hit"})
	if e.hp > 0 or not g.enemies.has(e): return
	g.enemies.erase(e)
	if by:
		by.kills += 1
		Person.check_ambition(g, by)
	if e.human: g.stock.spirit += 2
	else:
		g.stock.herbs += 2
		if Rng.chance(g, 0.5): g.stock.spirit += 1

static func step(g: Dictionary) -> void:
	if g.enemies.is_empty():
		if g.time >= g.next_raid: _spawn(g)
		return
	for e: Dictionary in g.enemies.duplicate():
		_enemy(g, e)
	for r: Dictionary in g.rooms:
		if r.type != "tower" or not r.done: continue
		r.cool -= 1
		if r.cool > 0: continue
		var c := Vector2(r.x + 0.5, r.y + 0.5)
		for e: Dictionary in g.enemies:
			if e.pos.distance_to(c) <= 7:
				r.cool = 14
				g.fx.append({"pos": c, "to": e.pos, "kind": "bolt"})
				_hit_enemy(g, e, 8.0 * FengShui.power(g, r) + g.time / Data.DAY * 0.1, {})
				break
	if g.enemies.is_empty():
		g.raids += 1
		Sim.say(g, "The attackers are beaten back.", "good")
		for d: Dictionary in g.disciples: Person.feel(g, d, "We held the mountain", 6, 2)
		_schedule(g)
	elif g.time >= g.raid_ends:
		_leave(g, "The attackers withdraw.")

static func _schedule(g: Dictionary) -> void:
	g.next_raid = g.time + int(Rng.between(g, 5, 8) * Data.DAY)
	g.raid_warned = false
	g.raid_kind = "rival" if g.rivalry >= 2 and Rng.chance(g, 0.5) else "beast"

static func _leave(g: Dictionary, text: String) -> void:
	g.enemies = []
	Sim.say(g, text, "info")
	_schedule(g)

static func _enemy(g: Dictionary, e: Dictionary) -> void:
	var foe := {}
	var best := 1e9
	for d: Dictionary in g.disciples:
		if d.downed: continue
		var dist: float = e.pos.distance_to(d.pos)
		if dist < best:
			best = dist
			foe = d
	if foe.is_empty():
		_rob(g)
		return
	e.cool -= 1
	if best <= 1.4:
		e.path = []
		if e.cool <= 0:
			e.cool = 12
			_hurt(g, foe, e.atk * Rng.between(g, 0.8, 1.2))
		return
	if e.path.is_empty() or int(g.time + e.id) % 12 == 0:
		e.path = World.path(g, e.pos, Vector2i(foe.pos.round()))
	if e.path:
		e.pos = e.pos.move_toward(Vector2(e.path[0]), 0.15 * World.pace(g, e.pos))
		if e.pos.distance_to(Vector2(e.path[0])) < 0.01: e.path.pop_front()

static func _rob(g: Dictionary) -> void:
	for res: String in g.stock: g.stock[res] = int(g.stock[res] * 0.7)
	_leave(g, "With nobody left standing, the attackers carry off a third of the stores.")

static func _hurt(g: Dictionary, d: Dictionary, raw: float) -> void:
	var dmg := raw * (1.0 - Person.armor(d))
	d.hp -= dmg
	g.fx.append({"pos": d.pos, "text": str(roundi(dmg)), "kind": "hurt"})
	if d.hp > 0: return
	d.hp = 0.0
	d.downed = true
	d.task = {}
	if Rng.chance(g, 0.03 if g.raids < 3 else 0.1):
		Sim.say(g, "%s was killed defending the sect." % d.name, "bad")
		Person.remove(g, d, true)
	else:
		Sim.say(g, "%s has been struck down." % d.name, "bad", d.id)
		if Rng.chance(g, 0.25): Person.scar(g, d, "limp")

static func size(g: Dictionary) -> int:
	return clampi(1 + int(g.time / Data.DAY / 12.0), 1, 7)

static func _spawn(g: Dictionary) -> void:
	var day: float = g.time / float(Data.DAY)
	var c := Vector2(World.center(g))
	var at := Vector2i.ZERO
	for _i in 3000:
		var p := Vector2i(Rng.i(g, 1, g.w - 2), Rng.i(g, 1, g.h - 2))
		if World.reachable(g, p.x, p.y) and Vector2(p).distance_to(c) > at.distance_to(Vector2i(c)) * float(at != Vector2i.ZERO) and Vector2(p).distance_to(c) < 19:
			at = p
			if Vector2(p).distance_to(c) > 14: break
	if at == Vector2i.ZERO: at = World.center(g)
	var human: bool = g.raid_kind == "rival"
	var kind: String = "Iron Lotus blade" if human else Rng.pick(g, ["Ash wolf", "Stone boar", "Mist lynx"])
	var k := {"Ash wolf": [1.0, 1.0], "Stone boar": [1.5, 0.8], "Mist lynx": [0.75, 1.3], "Iron Lotus blade": [1.15, 1.15]}[kind] as Array
	var n := size(g)
	for i in n:
		var hp: float = (26 + day * 1.3) * k[0]
		g.enemies.append({"id": g.next_id, "kind": kind, "pos": Vector2(at) + Vector2(0.3 * (i % 3), 0.3 * (i / 3)), "hp": hp, "max_hp": hp, "atk": (4 + day * 0.13) * k[1], "human": human, "path": [], "cool": 0})
		g.next_id += 1
	g.raid_ends = g.time + Data.DAY
	Sim.say(g, "%s! %d %s in the valley." % ["Rivals attack" if human else "Beasts attack", n, kind + ("s" if n > 1 else "")], "bad")
	g.fx.append({"pos": Vector2(at), "kind": "raid"})
