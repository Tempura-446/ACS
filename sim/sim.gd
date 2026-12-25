class_name Sim
## The game: creation, one time step, and everything the player can order.

static func new_game(seed_: int, sect: String) -> Dictionary:
	var g := {
		"v": Data.SAVE_VERSION, "seed": seed_, "rng": seed_ & 0xffffffff, "time": 6 * Data.HOUR, "sect": sect, "next_id": 1,
		"rooms": [], "floors": {}, "walls": {}, "decor": [], "edit_n": 0, "disciples": [], "enemies": [], "fallen": [], "log": [], "log_n": 0, "fx": [],
		"stock": {"wood": 60, "stone": 45, "rice": 24, "meals": 9, "herbs": 4, "spirit": 5},
		"targets": {"wood": 60, "stone": 60, "spirit": 25},
		"pills": {"qi": 0, "heal": 0, "foundation": 0, "thunder": 0}, "orders": {"qi": 1, "heal": 1, "foundation": 0, "thunder": 0},
		"goal": 0, "event": {}, "last_event": "", "trib": {}, "won": false, "lost": false,
		"next_raid": 10 * Data.DAY, "raid_warned": false, "raid_kind": "beast", "raid_ends": 0, "raids": 0, "raid_sect": "", "raiding": false,
		"next_event": 2 * Data.DAY,
	}
	World.generate(g)
	upgrade(g)
	var c := Vector2(World.center(g))
	for i in 3: g.disciples.append(Person.create(g, c + Vector2(i - 1, i % 2)))
	for d: Dictionary in g.disciples: Mind.remember(g, d, "home", "We climbed out of the mist together", 5)
	Sim.say(g, "Three disciples climb out of the mist and call this place home.", "info")
	return g

## Gives a sect saved by an older version whatever has been added since.
static func upgrade(g: Dictionary) -> void:
	if not g.has("sects"): g.sects = Sects.fresh(g)
	if g.has("rivalry"):
		g.sects.iron.rel -= g.rivalry * 12
		g.erase("rivalry")
	if not g.has("region"): g.region = Region.fresh(g)
	for k: Array in [["guests", []], ["relics", []], ["told", {}], ["raid_sect", ""], ["raiding", not g.enemies.is_empty()]]:
		if not g.has(k[0]): g[k[0]] = k[1]
	if not g.has("wonders"): World.wonders(g)
	if g.raid_kind == "rival" and not g.raid_sect: g.raid_sect = "iron"
	for d: Dictionary in g.disciples:
		for k: Array in [["mem", []], ["wish", {}], ["last", []], ["why", ""], ["relic", ""]]:
			if not d.has(k[0]): d[k[0]] = k[1]

## The day's weather, settled by the date alone.
static func weather(g: Dictionary) -> String:
	var roll := absi(hash(int(g.seed) * 7919 + int(g.time / Data.DAY))) % 100
	var s: String = Cultivation.season(g)[0]
	if s == "Winter": return "snow" if roll < 45 else "clear"
	return "rain" if roll < (32 if s == "Spring" else 18) else "clear"

static func say(g: Dictionary, text: String, tone := "info", who := -1) -> void:
	g.log_n += 1
	g.log.append({"n": g.log_n, "t": g.time, "text": text, "tone": tone, "who": who})
	if g.log.size() > 150: g.log.pop_front()

## Advances 0.1 seconds of game time. Time stands still for story choices and tribulations.
static func step(g: Dictionary) -> void:
	if g.lost or g.event or g.trib: return
	g.time += 1
	for d: Dictionary in g.disciples.duplicate():
		if g.disciples.has(d): Brain.step(g, d)
	for r: Dictionary in g.rooms:
		if r.done and r.growth >= 0 and r.growth < 1:
			var pace := (0.5 if Cultivation.season(g)[0] == "Winter" else 1.0) * (1.4 if weather(g) == "rain" else 1.0)
			if not r.has("power") or int(g.time) % 100 == 0: r.power = FengShui.power(g, r)
			r.growth = minf(1, r.growth + pace * r.power / (2.2 * Data.DAY))
	Combat.step(g)
	Guests.step(g)
	if not g.raid_warned and not g.enemies and g.next_raid - g.time < Data.DAY:
		g.raid_warned = true
		say(g, "Scouts report %s a day away: about %d." % ["the " + Sects.ALL[g.raid_sect].name if g.raid_kind == "rival" else "beasts", Combat.size(g)], "bad")
	if int(g.time) % Data.HOUR == 0:
		Person.mingle(g)
		for d: Dictionary in g.disciples.duplicate(): _hourly(g, d)
		Region.hourly(g)
		if int(g.time) % Data.DAY == 0: Sects.daily(g)
		Goals.step(g)
	Events.step(g)

static func _hourly(g: Dictionary, d: Dictionary) -> void:
	d.moodlets = d.moodlets.filter(func(m: Dictionary) -> bool: return m.until > g.time)
	Person.check_ambition(g, d)
	Mind.hourly(g, d)
	d.despair = d.despair + 1 if d.mood < 12 else 0
	if d.despair == 24: say(g, "%s is thinking of leaving. Lift their mood soon." % d.name, "bad", d.id)
	if d.despair >= 72:
		say(g, "%s has left the sect." % d.name, "bad")
		Person.remove(g, d, false)

# --- orders ---

static func room_cost(type: String, mat: String) -> Dictionary:
	var def: Dictionary = Data.ROOMS[type]
	var out := {}
	for res: String in Data.MATS[mat].cost: out[res] = maxi(1, roundi(Data.MATS[mat].cost[res] * def.units))
	for res: String in def.extra: out[res] = out.get(res, 0) + def.extra[res]
	return out

static func can_afford(g: Dictionary, cost: Dictionary) -> bool:
	for res: String in cost:
		if g.stock[res] < cost[res]: return false
	return true

static func pay(g: Dictionary, cost: Dictionary) -> void:
	for res: String in cost: g.stock[res] -= cost[res]

static func cost_text(cost: Dictionary) -> String:
	var parts := []
	for res: String in cost: parts.append("%d %s" % [cost[res], Data.RES_NAME[res].to_lower()])
	return ", ".join(parts)

## "" when the room can be placed, otherwise what stops it.
static func build_problem(g: Dictionary, type: String, mat: String, x: int, y: int) -> String:
	if not Goals.unlocked(g, type): return "Not learned yet"
	var p := World.place_problem(g, type, x, y)
	if p: return p
	var cost := room_cost(type, mat)
	for res: String in cost:
		if g.stock[res] < cost[res]: return "Need %d more %s" % [cost[res] - g.stock[res], Data.RES_NAME[res].to_lower()]
	return ""

static func build(g: Dictionary, type: String, mat: String, x: int, y: int) -> bool:
	if build_problem(g, type, mat, x, y): return false
	pay(g, room_cost(type, mat))
	var r := {"id": g.next_id, "type": type, "mat": mat, "x": x, "y": y, "progress": 0.0, "done": false, "growth": -1.0, "cool": 0}
	g.next_id += 1
	g.rooms.append(r)
	# Whatever grows on the plot goes to the stores.
	var rect := World.room_rect(r)
	for n: Dictionary in g.nodes.duplicate():
		if rect.has_point(Vector2i(n.x, n.y)):
			_clear_node(g, n)
	for p: Vector2i in g.floors.keys() + g.walls.keys():
		if rect.has_point(p):
			g.floors.erase(p)
			g.walls.erase(p)
			g.edit_n += 1
	return true

static func _clear_node(g: Dictionary, n: Dictionary) -> void:
	if n.regrow <= g.time: g.stock[Data.NODES[n.kind].res] += 2
	g.nodes.erase(n)

## Hands a treasure from the stores to someone. What they carried before goes back.
static func give_relic(g: Dictionary, d: Dictionary, kind: String) -> void:
	if kind and not g.relics.has(kind): return
	if kind: g.relics.erase(kind)
	if d.relic: g.relics.append(d.relic)
	d.relic = kind
	d.hp = minf(d.hp, Person.max_hp(d))

# --- free building: floors, walls, ornaments ---

## Tiles a drag from a to b would change. Tools: a floor kind, "wall", an ornament kind, or "erase".
static func plan(g: Dictionary, tool: String, a: Vector2i, b: Vector2i, mirror: bool) -> Array[Vector2i]:
	var rect := Rect2i(a, Vector2i.ZERO).expand(b)
	if Data.DECOR.has(tool): rect = Rect2i(b, Vector2i.ZERO)
	var out: Array[Vector2i] = []
	var seen := {}
	var axis := World.center(g).x * 2
	for y in range(rect.position.y, rect.end.y + 1):
		for x in range(rect.position.x, rect.end.x + 1):
			if tool == "wall" and x > rect.position.x and x < rect.end.x and y > rect.position.y and y < rect.end.y: continue
			for p: Vector2i in ([Vector2i(x, y), Vector2i(axis - x, y)] if mirror else [Vector2i(x, y)]):
				if not seen.has(p) and _paintable(g, tool, p): out.append(p)
				seen[p] = true
	return out

static func decor_at(g: Dictionary, p: Vector2i) -> Dictionary:
	for o: Dictionary in g.decor:
		if o.x == p.x and o.y == p.y: return o
	return {}

static func _paintable(g: Dictionary, tool: String, p: Vector2i) -> bool:
	if tool == "erase": return g.floors.has(p) or g.walls.has(p) or not decor_at(g, p).is_empty()
	if not World.wonder_at(g, p).is_empty(): return false
	if not World.reachable(g, p.x, p.y) or World.room_at(g, p) or not decor_at(g, p).is_empty(): return false
	if tool == "wall": return not g.walls.has(p)
	if Data.DECOR.has(tool): return not g.walls.has(p)
	return g.floors.get(p, "") != tool and not g.walls.has(p)

static func plan_cost(tool: String, n: int) -> Dictionary:
	if n == 0 or tool == "erase": return {}
	if tool == "wall": return {"stone": ceili(n / float(Data.WALL_PER))}
	if Data.FLOORS.has(tool): return {Data.FLOORS[tool].res: ceili(n / float(Data.FLOORS[tool].per))}
	var cost: Dictionary = Data.DECOR[tool].cost.duplicate()
	for res: String in cost: cost[res] *= n
	return cost

static func paint(g: Dictionary, tool: String, tiles: Array[Vector2i]) -> bool:
	var cost := plan_cost(tool, tiles.size())
	if tiles.is_empty() or not can_afford(g, cost): return false
	pay(g, cost)
	var hit := {}
	for p in tiles: hit[p] = true
	if tool != "erase":
		for n: Dictionary in g.nodes.duplicate():
			if hit.has(Vector2i(n.x, n.y)): _clear_node(g, n)
	for p in tiles:
		match tool:
			"erase":
				g.floors.erase(p)
				g.walls.erase(p)
				g.decor.erase(decor_at(g, p))
			"wall":
				g.floors.erase(p)
				g.walls[p] = true
			_:
				if Data.DECOR.has(tool): g.decor.append({"kind": tool, "x": p.x, "y": p.y})
				else: g.floors[p] = tool
	g.edit_n += 1
	return true

static func refund(r: Dictionary) -> Dictionary:
	var cost := room_cost(r.type, r.mat)
	if r.done:
		for res: String in cost: cost[res] = cost[res] / 2
	return cost

static func demolish(g: Dictionary, id: int) -> void:
	var r := Brain.room(g, id)
	if r.is_empty(): return
	var back := refund(r)
	for res: String in back: g.stock[res] += back[res]
	g.rooms.erase(r)
	for d: Dictionary in g.disciples:
		if d.task.get("room", -1) == id: d.task = {}

## The next pill to refine: an order below its target whose ingredients are in stock.
static func next_order(g: Dictionary) -> String:
	for p: String in ["thunder", "foundation", "heal", "qi"]:
		if g.pills[p] < g.orders[p] and can_afford(g, Data.PILLS[p].cost): return p
	return ""

## Things only the player can decide, for the alert chips: [text, disciple id].
static func alerts(g: Dictionary) -> Array:
	var out := []
	for d: Dictionary in g.disciples:
		var first: String = d.name
		if not d.law and d.qi >= 40: out.append(["%s needs a law" % first, d.id])
		elif Cultivation.can_break(d): out.append(["%s can break through" % first, d.id])
		elif d.stage == 6 and Cultivation.is_full(d): out.append(["%s is ready for the tribulation" % first, d.id])
		if d.despair >= 24: out.append(["%s may leave" % first, d.id])
	var lacking := unstaffed(g)
	if lacking: out.append(["Nobody is set to %s" % Data.JOB_NAME[lacking].to_lower(), -1])
	if g.stock.rice + g.stock.meals < g.disciples.size(): out.append(["Food is running out", -1])
	if Events.beds(g) < Person.everyone(g).size() and g.goal > 0: out.append(["Not enough beds", -1])
	return out

## A job that has work waiting but that no disciple's priorities allow.
static func unstaffed(g: Dictionary) -> String:
	var has := func(type: String) -> bool: return g.rooms.any(func(r: Dictionary) -> bool: return r.type == type and r.done)
	var waiting := {
		"build": g.rooms.any(func(r: Dictionary) -> bool: return not r.done),
		"alchemy": has.call("alchemy") and next_order(g) != "",
		"farm": has.call("garden") and g.stock.herbs < 10,
		"gather": g.stock.wood < 15 or g.stock.stone < 15,
	}
	for job: String in waiting:
		if waiting[job] and not g.disciples.any(func(d: Dictionary) -> bool: return d.prio[job] > 0): return job
	return ""

## The best nearby plot for a room, so newcomers can learn from a good example.
static func suggest(g: Dictionary, type: String, mat: String) -> Vector2i:
	var c := World.center(g)
	var best := c
	var top := -1e9
	for y in range(c.y - 9, c.y + 10):
		for x in range(c.x - 9, c.x + 10):
			if World.place_problem(g, type, x, y): continue
			var s: float = FengShui.score(g, {"type": type, "mat": mat, "x": x, "y": y}).score - Vector2(x - c.x, y - c.y).length() * 1.5
			if s > top:
				top = s
				best = Vector2i(x, y)
	return best
