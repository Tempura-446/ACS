class_name Siege
## Storming another sect's mountain 攻山. A wall runs across the foot of it, with one gate, towers behind it and a great formation over it.
## Our teams have work to do: some break the gate, some climb the cliff behind and open it from within, some wait below until they are called.
##
## While it lasts g.away also holds: host (true), row (the line of the wall), gate [tiles], hold/most (what the gate can take), ward (0..1, how
## much of the formation is left), jobs {id: "gate" or "cliff"}, wait [people below], leads {id: team}, fell (when the gate went), open (how long
## somebody has worked at the bar), duel {us, them}, teams (those of home, put back afterwards), called.

const LONG := 1150  ## how long one day's storm can last, in steps
const RAMS := 6  ## how many find room at the gate
const BLOWS := 15.0  ## of six average people, for the gate of a middling sect
const OVER := 7.5  ## how far one throws across the wall
const ACROSS := 0.45  ## what is left of a blow by then
const WARD := 0.4  ## how much their formation takes off a blow, while it is whole
const BAR := 26  ## steps to lift the bar from within
const LED := 0.06  ## how much better a team strikes behind a leader who stands
const LOST := 0.08  ## and how much worse when they have fallen
const MOST := [26, 34, 42]  ## of theirs on the wall at once

static func on(g: Dictionary) -> bool: return g.get("away", {}).get("host", false)

static func shut(g: Dictionary) -> bool: return on(g) and g.away.hold > 0

## Is this place on their side of the wall?
static func inside(g: Dictionary, p: Vector2) -> bool: return p.y < g.away.row

static func at(g: Dictionary) -> Vector2: return Vector2(g.away.gate[1])

# --- the wall ---

## The best line for a wall on this ground: where the fewest steps have to be closed, below their houses and above our tents.
static func line(land: Dictionary, id: String) -> int:
	var best := 39
	var top := 1e9
	for y in range(int(Mounts.mark(id, "gate").y) + 3, 41):
		if land.rooms.any(func(r: Dictionary) -> bool: return World.room_rect(r).grow_individual(0, 1, 0, 1).intersects(Rect2i(0, y, land.w, 1))): continue
		var n := 0.0
		for x: int in land.w: if land.terrain[y * land.w + x] == World.GRASS and not land.walls.has(Vector2i(x, y)): n += 1
		if n < top:
			top = n
			best = y
	return best

## Draws the wall across the ground and shuts the gate. Returns [row, gate tiles].
static func fortify(land: Dictionary, id: String) -> Array:
	var y := line(land, id)
	# The gate stands where the main way goes through.
	var way := []
	for x: int in land.w:
		if land.terrain[y * land.w + x] == World.GRASS and land.floors.has(Vector2i(x, y)) and not land.walls.has(Vector2i(x, y)): way.append(x)
	way.sort_custom(func(a: int, b: int) -> bool: return absi(a - Mounts.MID) < absi(b - Mounts.MID))
	var mid: int = clampi(way[0] if way else Mounts.MID, 2, land.w - 3)
	var gate := [Vector2i(mid - 1, y), Vector2i(mid, y), Vector2i(mid + 1, y)]
	# One must be able to walk up to it on both sides.
	for t: Vector2i in gate: for dy in range(-2, 3): land.terrain[(y + dy) * land.w + t.x] = World.GRASS
	for x: int in land.w:
		if land.terrain[y * land.w + x] != World.GRASS: continue
		land.floors.erase(Vector2i(x, y))
		land.walls[Vector2i(x, y)] = true
	for t: Vector2i in gate: for dy: int in [-2, -1, 1, 2]: land.walls.erase(t + Vector2i(0, dy))
	land.nodes = land.nodes.filter(func(o: Dictionary) -> bool: return absi(o.y - y) > 1)
	land.decor = land.decor.filter(func(o: Dictionary) -> bool: return o.y != y and not (absi(o.x - mid) < 3 and absi(o.y - y) < 3))
	return [y, gate]

## Two towers behind the gate, if there is a place for them.
static func _towers(land: Dictionary, y: int, mid: int) -> void:
	for side: int in [-1, 1]:
		for far in range(3, 9):
			var p := Vector2i(mid + side * far, y - 2 - Data.ROOMS.tower.h)
			var box := Rect2i(p, Vector2i(Data.ROOMS.tower.w, Data.ROOMS.tower.h))
			var free: bool = box.position.x > 1 and box.end.x < land.w - 1 and not land.rooms.any(func(r: Dictionary) -> bool: return World.room_rect(r).grow(1).intersects(box))
			if free: for ty in range(box.position.y, box.end.y + 1): for tx in range(box.position.x, box.end.x):
				if land.terrain[ty * land.w + tx] != World.GRASS or land.walls.has(Vector2i(tx, ty)): free = false
			if not free: continue
			for ty in range(box.position.y, box.end.y): for tx in range(box.position.x, box.end.x): land.floors.erase(Vector2i(tx, ty))
			land.nodes = land.nodes.filter(func(o: Dictionary) -> bool: return not box.grow(1).has_point(Vector2i(o.x, o.y)))
			land.decor = land.decor.filter(func(o: Dictionary) -> bool: return not box.has_point(Vector2i(o.x, o.y)))
			land.rooms.append({"id": -900 - side, "type": "tower", "mat": "stone", "x": p.x, "y": p.y, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0, "scar": 0.0})
			break

## Our own camp on their ground: [what, where]. Only to be looked at.
static func tents(g: Dictionary) -> Array:
	var a: Dictionary = g.away
	if a.has("tents"): return a.tents
	a.tents = []
	var mid: Vector2 = a.camp
	for x: Array in [["banner", Vector2(0, 1.5)], ["tent", Vector2(-4, 2)], ["tent", Vector2(4, 2)], ["tent", Vector2(-7, 4)], ["tent", Vector2(7, 4)], ["rack", Vector2(-2, 3)], ["tent", Vector2(1, 5)]]:
		var p: Vector2 = mid + x[1]
		if World.reachable(g, roundi(p.x), roundi(p.y)) and p.y > a.row + 3: a.tents.append([x[0], p])
	return a.tents

# --- it begins ---

## c: the campaign, t: the trip of the army, when: "day" or "night".
static func begin(g: Dictionary, c: Dictionary, t: Dictionary, when: String) -> void:
	var id: String = c.foe
	var jobs := {}
	var leads := {}
	var teams := []
	for x: Dictionary in c.teams:
		for who: int in x.who: jobs[who] = x.job
		leads[x.lead] = x.id
		if x.job in ["gate", "cliff", "reserve"]: teams.append({"id": x.id, "form": x.form, "who": x.who.duplicate()})
	var fit := func(d: Dictionary) -> bool: return Campaign.fit(d)
	var up: Array = t.party.filter(func(d: Dictionary) -> bool: return jobs.get(d.id, "") in ["gate", "cliff"] and fit.call(d))
	var wait: Array = t.party.filter(func(d: Dictionary) -> bool: return jobs.get(d.id, "") == "reserve" and fit.call(d))
	t.party = t.party.filter(func(d: Dictionary) -> bool: return d not in up)
	var land := War.ground(g, id)
	var cut := fortify(land, id)
	_towers(land, cut[0], cut[1][1].x)
	var way := "path" if up.all(func(d: Dictionary) -> bool: return jobs[d.id] == "cliff") else ("night" if when == "night" else "gate")
	var before: Array = g.battle.teams
	var keep := War.aside(g, up, land, id, {"trip": t.id, "way": way, "watch": c.watch, "host": true, "row": cut[0], "gate": cut[1], "ward": c.ward, "jobs": jobs, "leads": leads,
		"wait": wait.map(func(d: Dictionary) -> int: return d.id), "fell": -1, "open": 0, "duel": {}, "teams": before, "called": false, "night": when == "night", "asked": false, "from": c.force, "lost": []})
	g.raid_ends = g.time + LONG
	g.battle.teams = teams
	var six: float = up.reduce(func(v: float, d: Dictionary) -> float: return v + Person.attack(d), 0.0) / maxf(1, up.size()) * RAMS
	keep.most = six * BLOWS * (0.75 + g.sects[id].power / 400.0) * [0.8, 1.0, 1.15][g.hard]
	keep.hold = 0.0 if c.inner else keep.most * c.gate
	var foot := at(g) + Vector2(0, 5)
	keep.stand = foot
	keep.camp = Mounts.mark(id, "camp")
	keep.eye = c.seen.has("ward")
	Flags.theirs(g, id)
	g.battle.foe = {}
	var was := [g.raid_kind, g.raid_sect]
	Battle.prepare(g)
	g.raid_kind = was[0]
	g.raid_sect = was[1]
	var n := {"gate": 0, "cliff": 0}
	for d: Dictionary in up:
		var job: String = jobs[d.id]
		var i: int = n[job]
		n[job] += 1
		var spot := foot + Vector2((i % 7) - 3, i / 7 * 0.9) if job == "gate" else Mounts.mark(id, "path") + Vector2(i / 4, (i % 4) - 1.5) * 0.9
		d.pos = _near(g, spot)
		d.merge({"task": {}, "cool": 0, "downed": false}, true)
		if job == "cliff": d.hp *= 0.92 if c.seen.has("cliff") else 0.84
		if when == "night": d.rest = maxf(5, d.rest - 20)
	Battle.begin(g)
	Combat._brace(g)
	_defend(g, c, when)
	for o: String in c.friends: if c.friends[o] == "here":
		for i in 3: g.guests.append({"id": g.next_id + i, "person": Guests.stranger(g, o), "title": Sects.ALL[o].fighter, "pos": _near(g, foot + Vector2(i * 1.5 - 1.5, 3)), "path": [], "stage": "fight", "event": {}, "cool": 0, "power": 6 + g.sects[o].power * 0.08, "el": Sects.ALL[o].el})
		g.next_id += 3
	if c.inner:
		_down(g, "within")
		Sim.say(g, "The gate of the %s swings open without a sound. Somebody inside has kept their word." % Sects.ALL[id].name, "good")
	else: Sim.say(g, "The drums begin. %d of ours stand before the wall of the %s." % [up.size() + wait.size(), Sects.ALL[id].name], "info")

static func _near(g: Dictionary, p: Vector2) -> Vector2:
	if World.reachable(g, roundi(p.x), roundi(p.y)): return p
	for r: float in [1.0, 2.0, 3.0, 4.0]: for a in 8:
		var q := p + Vector2.from_angle(a * TAU / 8) * r
		if World.reachable(g, roundi(q.x), roundi(q.y)) and (q.y > g.away.row) == (p.y > g.away.row): return q
	return p

## How many of them there are, and how good, follows from what is left of their strength and from ours.
static func _defend(g: Dictionary, c: Dictionary, when: String) -> void:
	var id: String = c.foe
	var all: Array = g.disciples + Region.trip(g, g.away.trip).party.filter(func(d: Dictionary) -> bool: return d.id in g.away.wait)
	var foe := Combat.strength(g)
	var hit := 0.0
	var hp := 0.0
	for d: Dictionary in all:
		hit += Person.attack(d) * 1.2 * Arts.worth(g, d) * (1.0 + Stats.crit(d) / 100.0 * (Stats.CRIT - 1.0)) + Beasts.might(Beasts.beside(g, d)) * 0.5
		hp += Person.max_hp(d) / (1.0 - Person.armor(d)) / (1.0 - minf(0.5, Stats.dodge(d) / 100.0))
	var total: float = sqrt(hit * hp / (foe[0] * foe[1])) / Campaign.balance(g, all, c) * weight[g.hard]
	for x: Dictionary in Flags.figures(g): total *= 1.0 - 0.1 * x.power
	var n := clampi(roundi(total), maxi(6, all.size() / 2), MOST[g.hard])
	var k := total / n
	var hall := Mounts.mark(id, "hall")
	var late := 0 if c.watch == "cliff" else 60
	var back: int = ceili(n * (0.45 if c.watch == "cliff" else 0.3))
	for i in n:
		var up: bool = i >= n - back
		var j: int = i - (n - back) if up else i
		var spot := _near(g, hall + Vector2((j % 7) * 1.3 - 3.9, j / 7 * 1.3) if up else at(g) + Vector2((1 if j % 2 else -1) * (0.7 + j / 2 % 6 * 1.35), -1.7 - j / 12 * 1.2))
		var life: float = foe[0] * k * (0.94 if when == "night" and not up else 1.0) * (0.9 if c.shaken else 1.0)
		g.enemies.append({"id": g.next_id, "kind": Sects.ALL[id].fighter, "el": Sects.ALL[id].el, "pos": spot, "post": spot, "wake": g.time + (late if up else (90 if when == "night" and c.watch != "gate" else 0)), "hp": life, "max_hp": life, "atk": foe[1] * k, "human": true, "path": [], "cool": 0, "aim": "people", "loot": {}, "item": {}, "up": up})
		g.next_id += 1
	Combat._head(g, Vector2i(hall), n)
	Relics.arm(g)
	Battle.captain(g)
	g.away.force = g.battle.strength
	if g.battle.foe: Battle.chief(g).pos = _near(g, hall + Vector2(0, 1))

static var weight := [1.3, 2.3, 2.4]  ## measured on real sects

# --- while it lasts ---

static func step(g: Dictionary) -> void:
	var a: Dictionary = g.away
	if a.hold > 0:
		_across(g)
		_bar(g)
		# Those who only stand and shout are not beaten: the wall is.
		a.idle = 0
	elif a.fell < 0: _down(g, "")
	if int(g.time) % 10: return
	# When only a handful still lift their arms, somebody blows the horn.
	var busy: int = g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed and d.task.get("kind", "") == "fight").size()
	a.few = a.get("few", 0) + 1 if busy * 7 < g.disciples.size() and not a.wait else 0
	if a.few > 7: return War._end(g, false, "We were driven back down the mountain")
	if a.wait and not a.called and g.battle.auto and _worn(g) < 0.6: call_up(g)
	for id: int in a.leads:
		if id in a.lost: continue
		var d := Person.find(g, id)
		if d and d.downed:
			a.lost.append(id)
			Battle._mark(g, "%s, who led %s, went down" % [Lives.short(d), Teams.NAMES[a.leads[id]][0]])
			Sim.say(g, "%s is down. %s has nobody to follow." % [d.name, Teams.NAMES[a.leads[id]][0]], "bad", d.id)
	_dare(g)
	_judge(g)

static func _worn(g: Dictionary) -> float:
	return g.disciples.reduce(func(v: float, d: Dictionary) -> float: return v + (0.0 if d.downed else d.hp / Person.max_hp(d)), 0.0) / maxi(1, g.disciples.size())

## The reserve comes up from the camp, fresh.
static func call_up(g: Dictionary) -> bool:
	var a: Dictionary = g.away
	if not on(g) or a.wait.is_empty(): return false
	var t := Region.trip(g, a.trip)
	var who: Array = t.party.filter(func(d: Dictionary) -> bool: return d.id in a.wait)
	t.party = t.party.filter(func(d: Dictionary) -> bool: return d.id not in a.wait)
	a.wait = []
	a.called = true
	for i in who.size():
		var d: Dictionary = who[i]
		d.merge({"pos": _near(g, a.camp + Vector2((i % 7) - 3, i / 7)), "task": {}, "cool": 0, "downed": false}, true)
		a.jobs[d.id] = "gate"
		g.disciples.append(d)
	Battle._mark(g, "The reserve came up")
	Sim.say(g, "A flag goes up below, and the reserve comes at a run: %d fresh fighters." % who.size(), "good")
	return true

## Who breaks the gate: those of ours outside it who are nearest and have been told to.
static func _crew(g: Dictionary) -> Array:
	if g.away.get("crew_at", -1) == int(g.time) / 8: return g.away.crew
	var c := at(g)
	var all: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed and not inside(g, d.pos) and Combat.wants_to_fight(g, d))
	all.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x.pos.distance_squared_to(c) < y.pos.distance_squared_to(c))
	g.away.crew_at = int(g.time) / 8
	g.away.crew = all.slice(0, RAMS).map(func(d: Dictionary) -> int: return d.id)
	return g.away.crew

## True when someone is busy at the gate, or throwing over the wall, and has nothing else to do in this step.
static func works(g: Dictionary, d: Dictionary) -> bool:
	if not shut(g) or inside(g, d.pos) or g.battle.order == "back": return false
	d.cool -= 1
	if d.id in _crew(g) and (g.battle.order != "hold" or g.battle.auto):
		var i: int = g.away.crew.find(d.id)
		var spot := Vector2(g.away.gate[i % 3]) + Vector2((0.35 if i / 3 else 0.0), 1.0 + i / 3 * 0.8)
		if d.pos.distance_to(spot) > 0.5:
			Zhen.go(g, d, spot)
			return true
		d.task.path = []
		if d.cool > 0: return true
		var way := Arms.manner(d)
		d.cool = way.get("cool", 10)
		Combat._swing(g, d, Vector2(g.away.gate[i % 3]), Elements.strikes(d))
		batter(g, Person.attack(d) * Rng.between(g, 0.85, 1.15) * led(g, d))
		return true
	var fig := Zhen.mine(g, "us", d.id)
	var own: Variant = Zhen.seat(fig, d.id)
	if own != null and not inside(g, own) and d.pos.distance_to(own) > 0.4: Zhen.go(g, d, own)
	elif own == null and absf(d.pos.y - g.away.row - 3.5) > 1.5: Zhen.go(g, d, _near(g, Vector2(clampf(d.pos.x, at(g).x - 9, at(g).x + 9), g.away.row + 3.5)))
	else: d.task.path = []
	if d.cool > 0: return true
	var foe := {}
	for e: Dictionary in g.enemies:
		if inside(g, e.pos) and e.pos.distance_to(d.pos) < OVER and (foe.is_empty() or e.pos.distance_squared_to(d.pos) < foe.pos.distance_squared_to(d.pos)): foe = e
	if foe.is_empty(): return true
	d.cool = 16
	Combat._swing(g, d, foe.pos, Elements.strikes(d), 0.8)
	Combat._hit_enemy(g, foe, Person.attack(d) * ACROSS * Rng.between(g, 0.8, 1.2), d, Elements.strikes(d))
	return true

static func batter(g: Dictionary, much: float) -> void:
	var a: Dictionary = g.away
	if a.hold <= 0: return
	a.hold -= much
	g.fx.append({"pos": at(g), "text": "crack", "kind": "hurt"})
	if a.hold <= 0: _down(g, "")

static func _down(g: Dictionary, how: String) -> void:
	var a: Dictionary = g.away
	a.hold = 0.0
	a.fell = int(g.time)
	a.ward = 0.0
	for t: Vector2i in a.gate: g.walls.erase(t)
	g.edit_n += 1
	for e: Dictionary in g.enemies: e.path = []
	for d: Dictionary in g.disciples: if d.task.has("path"): d.task.path = []
	g.raid_ends = maxi(int(g.raid_ends), int(g.time) + LONG * 2 / 3)
	if how == "within": return
	g.fx.append({"pos": at(g), "kind": "raid"})
	Battle._mark(g, "Their gate was opened from within" if how == "bar" else "Their gate broke")
	Sim.say(g, "The bar falls, and the gate opens from within!" if how == "bar" else "Their gate gives way. Their great formation goes out with it.", "good")

## Somebody of ours on the inside, at the bar, with nobody near enough to stop them.
static func _bar(g: Dictionary) -> void:
	var a: Dictionary = g.away
	var c := at(g) + Vector2(0, -1)
	var there: bool = g.disciples.any(func(d: Dictionary) -> bool: return not d.downed and inside(g, d.pos) and d.pos.distance_to(c) < 3.0)
	if not there or g.enemies.any(func(e: Dictionary) -> bool: return e.pos.distance_to(c) < 2.2): return
	a.open += 1
	if a.open >= BAR: _down(g, "bar")

## Those on the wall throw down at whoever stands below it. They never open the gate to do it.
static func _across(g: Dictionary) -> void:
	var under: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed and not inside(g, d.pos) and d.pos.y - g.away.row < OVER)
	if under.is_empty(): return
	for e: Dictionary in g.enemies:
		if (int(g.time) + int(e.id)) % 18 or not inside(g, e.pos) or e.wake > g.time or e.pos.y < g.away.row - 5: continue
		if g.disciples.any(func(d: Dictionary) -> bool: return not d.downed and inside(g, d.pos) and d.pos.distance_to(e.pos) < 4): continue
		var near: Array = under.filter(func(d: Dictionary) -> bool: return d.pos.distance_to(e.pos) < OVER)
		if near.is_empty(): continue
		var d: Dictionary = Rng.pick(g, near)
		Combat._swing(g, e, d.pos, e.get("el", ""), 0.8)
		Combat._hurt(g, d, e.atk * ACROSS * Rng.between(g, 0.8, 1.2), e.get("el", ""), e)

## True while one of theirs keeps to their side of a gate that is shut.
static func waits(g: Dictionary, e: Dictionary, foe: Dictionary) -> bool:
	if not shut(g) or foe.is_empty() or inside(g, foe.pos) or not inside(g, e.pos): return false
	if e.pos.distance_to(e.post) > 1.0:
		if e.path.is_empty(): e.path = World.path(g, e.pos, Vector2i((e.post as Vector2).round()))
		Combat._go(g, e)
	else: e.path = []
	return true

## Where a team of ours stands before a shut gate: [middle, front], or null.
static func rally(g: Dictionary, f: Dictionary) -> Variant:
	if not shut(g) or inside(g, f.at): return null
	return [at(g) + Vector2(0, 4.2), Vector2.UP]

## The next bend of the way a team has to take, or null while it can go straight. Walls, stairs and bridges are no place for the crow's way.
static func road(g: Dictionary, f: Dictionary, to: Vector2) -> Variant:
	var key := int(g.time) / 12
	if f.get("road_at", -1) != key:
		f.road_at = key
		f.road = []
		var far: float = f.at.distance_to(to)
		var clear := true
		var n := int(far / 0.6)
		for i in n:
			var p: Vector2 = f.at.lerp(to, float(i + 1) / n)
			if not World.reachable(g, roundi(p.x), roundi(p.y)):
				clear = false
				break
		f.slow = f.get("slow", 0) + 1 if f.hold < Zhen.WHOLE else 0
		# Those who cannot all find their footing go on as well as they can.
		if not clear or f.slow > 3: f.road = World.path(g, f.at, Vector2i(to.round())).slice(0, 14)
	while f.road and f.at.distance_to(Vector2(f.road[0])) < 0.35: f.road.pop_front()
	return Vector2(f.road[0]) if f.road else null

## What a blow of ours is worth here.
static func ours(g: Dictionary, d: Dictionary, e: Dictionary) -> float:
	if not on(g) or not d.has("id"): return 1.0
	var v := led(g, d)
	if g.away.ward > 0 and inside(g, e.pos): v *= 1.0 - WARD * g.away.ward * (0.4 if inside(g, d.pos) else 1.0)
	return v

static func led(g: Dictionary, d: Dictionary) -> float:
	var t := Teams.of(g, d.get("id", -1))
	if t.is_empty(): return 1.0
	for id: int in g.away.leads:
		if g.away.leads[id] == t.id: return 1.0 - LOST if id in g.away.lost else 1.0 + LED + 0.01 * Person.any(g, id).get("rank", 0)
	return 1.0

# --- two in the middle of it ---

## In the thick of it their leader may call out the one of ours they measure themselves by.
static func _dare(g: Dictionary) -> void:
	var a: Dictionary = g.away
	if a.asked or g.event or a.fell < 0 or g.time < a.fell + 30: return
	var head := Battle.chief(g)
	if head.is_empty() or not head.has("peer") or head.hp < head.max_hp * 0.4: return
	var p := Peers.find(g, head.peer)
	var d := Person.find(g, p.get("eye", -1))
	a.asked = true
	if p.is_empty() or d.is_empty() or d.downed or d.hp < Person.max_hp(d) * 0.4: return
	g.event = {"id": "host", "tale": "dare", "sect": a.sect, "p": p.id, "who": d.id}

static func dare(g: Dictionary, yes: bool, p: Dictionary, d: Dictionary) -> void:
	var head := Battle.chief(g)
	if head.is_empty(): return
	if not yes:
		Battle._mark(g, "%s called %s out, and nobody answered" % [Peers.short(p), Lives.short(d)])
		for e: Dictionary in g.enemies: e.atk *= 1.05
		d.demon = minf(100, d.demon + 4)
		return
	g.away.duel = {"us": d.id, "them": head.id}
	d.ward = maxf(d.ward, Person.max_hp(d) * 0.25)
	Battle._mark(g, "%s and %s: everyone else stepped back" % [Lives.short(d), Peers.short(p)])
	Sim.say(g, "Both sides leave a circle in the middle of the yard. %s and %s walk into it." % [d.name, p.name], "info", d.id)

static func apart(g: Dictionary, id: int) -> bool:
	return g.get("away", {}).get("duel", {}).values().has(id)

## Whom these two may strike: only each other, and nobody else may strike them.
static func barred(g: Dictionary, us: int, them: int) -> bool:
	if not g.get("away", {}).get("duel", {}): return false
	return (g.away.duel.us == us) != (g.away.duel.them == them)

static func _judge(g: Dictionary) -> void:
	var a: Dictionary = g.away
	if a.duel.is_empty(): return
	var d := Person.find(g, a.duel.us)
	var e := {}
	for x: Dictionary in g.enemies: if x.id == a.duel.them: e = x
	if d and not d.downed and e: return
	a.duel = {}
	if e.is_empty():
		Battle._mark(g, "%s won the duel in the yard" % Lives.short(d) if d else "The duel in the yard was won")
		for x: Dictionary in g.disciples: if not x.downed: x.hp = minf(Person.max_hp(x), x.hp + Person.max_hp(x) * 0.08)
		for x: Dictionary in g.enemies: x.cool = maxi(0, x.cool) + 24
		return
	Battle._mark(g, "%s lost the duel in the yard" % Lives.short(d) if d else "The duel in the yard was lost")
	for x: Dictionary in g.enemies: x.atk *= 1.06

# --- it ends ---

## What is left of them, from 0 to 1. Called before the ground is put away.
static func left(g: Dictionary) -> float:
	return clampf(g.enemies.reduce(func(v: float, e: Dictionary) -> float: return v + e.hp, 0.0) / maxf(1, g.away.get("force", 1.0)), 0, 1)
