class_name Aegis
## The mountain guarding formation 护山大阵: one light over the whole sect. Its heart lies under the great hall, and its
## pillars, placed by the master, are its corners: it covers what they enclose. While it is up nobody who means us harm
## walks in. They have to wear it out, or bring down a pillar so that it no longer reaches as far.

const GOAL := 8
const LAY := {"spirit": 20, "stone": 30}
const COST := {"stone": 6, "spirit": 3}
const MEND := {"stone": 3, "spirit": 1}
const MOST := [0, 5, 6, 8]  ## pillars, by the grade of the great hall
const FAR := 13.0  ## from the hall, in tiles
const APART := 4.0
const HOLD := 80.0  ## what a pillar takes before it falls
const FIRM := [0.0, 1.0, 1.25, 1.5]  ## how much more it bears, by the grade of the great hall
const EVERY := 4  ## hours between two payments while it is up
const LEAST := 0.15  ## it cannot be raised with less than this in it
const BACK := 0.25  ## what striking back takes out of it
const NEAR := 3.5  ## tiles from the light that striking back reaches
const QI := 6

static func fresh(g: Dictionary) -> void:
	if not g.has("aegis"): g.aegis = {}
	for k: Array in [["laid", false], ["up", false], ["auto", true], ["stay", false], ["power", 0.0], ["crack", 0], ["next", 0], ["paid", 0], ["pillars", []], ["hits", []], ["held", 0], ["mark", -1]]:
		if not g.aegis.has(k[0]): g.aegis[k[0]] = k[1]

## It stands around our own sect, and nowhere else.
static func home(g: Dictionary) -> bool: return g.has("aegis") and not War.on(g) and not Roam.here(g)

static func open(g: Dictionary) -> bool: return g.goal >= GOAL and Court.grade(g) > 0

static func up(g: Dictionary) -> bool: return g.has("aegis") and g.aegis.up and home(g)

static func heart(g: Dictionary) -> Vector2:
	var r := Court.hall(g)
	return Vector2(World.room_rect(r).get_center()) if r else Vector2(World.center(g))

# --- the heart and the pillars ---

static func lay(g: Dictionary) -> bool: return not g.aegis.laid and Charts.lay(g, "plain") != ""

static func limit(g: Dictionary) -> int: return MOST[Court.grade(g)] + int(Charts.quirk(g, "pillars", 0)) if Court.grade(g) else 0

static func far(g: Dictionary) -> float: return FAR + Charts.quirk(g, "far", 0.0)

static func at(g: Dictionary, p: Vector2i) -> Dictionary:
	if not home(g): return {}
	for x: Dictionary in g.aegis.pillars: if x.x == p.x and x.y == p.y: return x
	return {}

static func where(x: Dictionary) -> Vector2: return Vector2(x.x, x.y)

## "" when a pillar can stand here.
static func problem(g: Dictionary, p: Vector2i) -> String:
	if not home(g): return "Not here"
	if not g.aegis.laid: return "The heart has to be laid first"
	if g.enemies: return "Not while we are under attack"
	if g.aegis.pillars.size() >= limit(g): return "The hall can feed %d pillars" % limit(g)
	if Vector2(p).distance_to(heart(g)) > far(g): return "Too far from the great hall"
	if not World.reachable(g, p.x, p.y) or World.room_at(g, p) or not Below.at(g, p).is_empty() or not World.wonder_at(g, p).is_empty() or g.post == p or g.walls.has(p) or not Sim.decor_at(g, p).is_empty() or not Flags.at(g, p).is_empty(): return "Nothing can stand here"
	for x: Dictionary in g.aegis.pillars: if where(x).distance_to(Vector2(p)) < APART: return "Too close to another pillar"
	return ""

static func plant(g: Dictionary, p: Vector2i) -> void:
	g.aegis.pillars.append({"id": g.next_id, "x": p.x, "y": p.y, "hold": HOLD, "down": false})
	g.next_id += 1

static func remove(g: Dictionary, x: Dictionary) -> void:
	if x.is_empty(): return
	g.aegis.pillars.erase(x)
	if g.aegis.up and why_not(g): _drop(g)

static func by_id(g: Dictionary, id: int) -> Dictionary:
	for x: Dictionary in g.aegis.pillars: if x.id == id and not x.down: return x
	return {}

static func broken(g: Dictionary) -> Array: return g.aegis.pillars.filter(func(x: Dictionary) -> bool: return x.down)

static func mend(g: Dictionary, free := false) -> bool:
	var all := broken(g)
	if all.is_empty() or g.enemies or not free and not Sim.can_afford(g, MEND): return false
	if not free: Sim.pay(g, MEND)
	all[0].merge({"down": false, "hold": HOLD}, true)
	return true

# --- its shape ---

## The corners of what it covers, going round, without `but`. Empty with fewer than three pillars.
static func shape(g: Dictionary, but := -1) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for x: Dictionary in g.aegis.pillars: if not x.down and x.id != but: pts.append(where(x))
	if pts.size() < 3: return PackedVector2Array()
	var out := Geometry2D.convex_hull(pts)
	return out.slice(0, -1) if out.size() > 3 else PackedVector2Array()

static func area(pts: PackedVector2Array) -> float:
	var v := 0.0
	for i in pts.size(): v += pts[i].cross(pts[(i + 1) % pts.size()])
	return absf(v) / 2.0

static func inside(g: Dictionary, p: Vector2) -> bool:
	var pts := shape(g)
	return pts.size() > 2 and Geometry2D.is_point_in_polygon(p, pts)

## How far a place is from the wall of light, from either side.
static func edge(g: Dictionary, p: Vector2) -> float:
	var pts := shape(g)
	var v := 1e9
	for i in pts.size(): v = minf(v, p.distance_to(Geometry2D.get_closest_point_to_segment(p, pts[i], pts[(i + 1) % pts.size()])))
	return v

## Finished buildings under it, and all of them.
static func covered(g: Dictionary) -> Array:
	var all: Array = g.rooms.filter(func(r: Dictionary) -> bool: return r.done)
	return [all.filter(func(r: Dictionary) -> bool: return inside(g, Vector2(World.room_rect(r).position) + Vector2(World.room_rect(r).size) / 2.0 - Vector2(0.5, 0.5))).size(), all.size()]

## What it bears when it is full, and why. It grows with the sect, so that it never becomes a trinket.
static func reasons(g: Dictionary) -> Array:
	var out := [["The strength of the sect", roundi(140 + Sects.my_power(g) * 1.6)]]
	var base: float = out[0][1]
	var n := Court.grade(g)
	if n > 1: out.append(["A higher grade of the great hall", roundi(base * (FIRM[n] - 1))])
	var c := Charts.now(g)
	if absf(Charts.strength(c) - 1) > 0.01: out.append([Charts.KINDS[c.kind].name, roundi(base * (Charts.strength(c) - 1))])
	if roundi(g.array * 0.3): out.append(["The great formation is tuned", roundi(base * g.array * 0.003)])
	for x: Array in QiFlow.formation(g): out.append([x[0], roundi(base * x[1])])
	var thin := clampf(sqrt(230.0 / maxf(1, area(shape(g)))), 0.65, 1.15)
	if absf(thin - 1) > 0.03: out.append(["Drawn close" if thin > 1 else "Spread thin", roundi(base * (thin - 1))])
	return out

static func most(g: Dictionary) -> float:
	return (1.0 + Fate.sum(g, "aegis") / 100.0) * maxf(60, reasons(g).reduce(func(v: float, x: Array) -> float: return v + x[1], 0.0))

# --- raising it ---

static func price(g: Dictionary) -> int: return ceili((2 + area(shape(g)) / 90.0) * maxf(0.5, Charts.rent(g)))

static func why_not(g: Dictionary) -> String:
	if not home(g): return "Not here"
	if not g.aegis.laid: return "The heart has to be laid first"
	if not Court.grade(g): return "The great hall is down, and the heart with it"
	if shape(g).is_empty(): return "It needs three standing pillars"
	if not inside(g, heart(g)): return "The great hall has to stand inside"
	return ""

static func raise_problem(g: Dictionary) -> String:
	var no := why_not(g)
	if no: return no
	if g.aegis.crack > g.time: return "The heart is cracked. Mended in %d hours" % ceili((g.aegis.crack - g.time) / float(Data.HOUR))
	if g.aegis.power < LEAST: return "There is too little in it"
	return "" if g.stock.spirit >= price(g) else "Needs %d spirit stones" % price(g)

static func raise(g: Dictionary) -> bool:
	if g.aegis.up or raise_problem(g): return false
	Market.spend(g, "Formations", price(g))
	g.aegis.merge({"up": true, "paid": g.time, "hits": []}, true)
	Sim.say(g, "Light runs from pillar to pillar and closes over the roofs. The great formation is up.", "good")
	if Battle.on(g): Battle._mark(g, "The great formation was raised")
	return true

static func _drop(g: Dictionary) -> void:
	g.aegis.up = false
	for d: Dictionary in g.disciples: if d.task.get("kind", "") == "uphold": d.task = {}

static func lower(g: Dictionary) -> void:
	if not g.aegis.up: return
	_drop(g)
	Sim.say(g, "The great formation is let down.", "info")

static func alarm(g: Dictionary) -> void:
	if g.band.get("kind", "") != "thief" and g.has("aegis") and g.aegis.auto: raise(g)

static func hourly(g: Dictionary) -> void:
	if not home(g) or not g.aegis.laid: return
	var a: Dictionary = g.aegis
	if a.up:
		if why_not(g):
			_drop(g)
			Sim.say(g, "The great formation goes out: %s." % why_not(g).to_lower(), "bad")
		elif not g.enemies and not g.raiding and not a.stay: lower(g)
		elif g.time - a.paid >= EVERY * Data.HOUR:
			if g.stock.spirit >= rent(g):
				Market.spend(g, "Formations", rent(g))
				a.paid = g.time
			else:
				_drop(g)
				Sim.say(g, "The great formation goes out. There are no spirit stones left to feed it.", "bad")
	elif a.stay and not g.enemies: raise(g)
	if not g.enemies and Court.grade(g): a.power = minf(1, a.power + (0.04 + 0.03 * mini(2, Halls.holders(g, "arraymaster").size())) * Charts.fill(g))

static func rent(g: Dictionary) -> int: return maxi(1, roundi(price(g) / 3.0)) if Charts.rent(g) else 0

# --- in a fight ---

static func _hit(g: Dictionary, p: Vector2) -> void:
	g.aegis.hits.append([p, g.time])
	g.aegis.hits = g.aegis.hits.slice(-10)

## True while an enemy stands before the light and has to deal with it first.
static func stops(g: Dictionary, e: Dictionary, foe: Dictionary) -> bool:
	if not up(g) or e.aim == "away": return false
	if e.aim == "pillar":
		var x := by_id(g, e.get("pillar", -1))
		if x and e.pos.distance_to(where(x)) < 1.7:
			e.path = []
			if e.cool <= 0:
				e.cool = 12
				_pull(g, x, 9.0 / Charts.quirk(g, "hold", 1.0) / (2.0 if Charts.does(g, "ridge") else 1.0))
			return true
	if inside(g, e.pos) or edge(g, e.pos) > 1.0: return false
	var near: float = e.pos.distance_to(foe.pos) if foe else 99.0
	# Whoever has come out to meet them is fought there.
	if near <= 1.4 and not inside(g, foe.pos): return false
	if not (near <= 1.4 or e.path.slice(0, 2).any(func(p: Vector2i) -> bool: return inside(g, Vector2(p)))): return false
	if g.band.get("kind", "") == "thief":
		if not g.band.get("seen", true): Sim.say(g, "The great formation hums like a bowl. Somebody has touched it, and is running.", "good")
		g.band.seen = true
		for o: Dictionary in g.enemies:
			if inside(g, o.pos): continue
			o.merge({"aim": "away", "path": []}, true)
			o.erase("goal")
		return false
	if e.cool <= 0:
		e.cool = 18 if Charts.does(g, "mist") else 12
		_hit(g, e.pos)
		Combat._swing(g, e, e.pos.move_toward(heart(g), 1.0), e.get("el", ""), 1.0)
		wear(g, e.atk * Rng.between(g, 0.8, 1.2) * Charts.soften(g, e.get("el", "")))
		if Charts.does(g, "mirror"): Combat._hit_enemy(g, e, e.atk * 0.33, {}, "water")
	return true

## A blow sent from outside at somebody under the light: the light takes it.
static func takes(g: Dictionary, from: Vector2, to: Vector2, blow: float) -> bool:
	if not up(g) or inside(g, from) or not inside(g, to): return false
	_hit(g, to.move_toward(from, edge(g, to)))
	wear(g, blow * 0.5 * Charts.soften(g, "") * Four.guard(g, from))
	return true

static func wear(g: Dictionary, much: float) -> void:
	var a: Dictionary = g.aegis
	a.power -= much / most(g)
	if a.power > 0: return
	if Charts.does(g, "primal") and g.charts.again:
		g.charts.again = false
		a.power = 0.5
		g.fx.append({"pos": heart(g), "kind": "raid"})
		Sim.say(g, "The light breaks, draws one breath, and closes again.", "good")
		return
	a.power = 0.0
	a.crack = g.time + Data.DAY
	for d: Dictionary in g.disciples: if d.task.get("kind", "") == "uphold": d.hp = maxf(1, d.hp - Person.max_hp(d) * 0.12)
	_drop(g)
	g.fx.append({"pos": heart(g), "kind": "raid"})
	Sim.say(g, "The great formation breaks like ice in spring. They are coming in!", "bad")
	if Battle.on(g): Battle._mark(g, "They broke the great formation")

static func _pull(g: Dictionary, x: Dictionary, much: float) -> void:
	x.hold -= much
	g.fx.append({"pos": where(x), "text": "crack", "kind": "hurt"})
	if x.hold > 0: return
	x.merge({"down": true, "hold": 0.0}, true)
	Battle._mark(g, "They brought down a pillar")
	if why_not(g):
		_drop(g)
		Sim.say(g, "A pillar is down, and the great formation with it: %s." % why_not(g).to_lower(), "bad")
	else: Sim.say(g, "A pillar is down. The great formation reaches less far now.", "bad")
	for e: Dictionary in g.enemies:
		if e.aim != "pillar": continue
		e.aim = e.get("plain", "people")
		e.path = []

## Those who hold it up sit under the great hall and pour their own Qi into it.
static func holds(g: Dictionary, d: Dictionary) -> bool:
	if g.battle.stations.get(d.id, "") != "heart" or not up(g) or not g.raiding or d.downed or d.hp < Person.max_hp(d) * 0.3: return false
	return not g.enemies.any(func(e: Dictionary) -> bool: return e.pos.distance_to(d.pos) < 4 and inside(g, e.pos))

static func uphold(g: Dictionary, d: Dictionary) -> void:
	if d.task.get("kind", "") != "uphold":
		var r := Court.hall(g)
		Brain._start(g, d, "uphold", Vector2i(r.x + 1 + d.id % 3, r.y + 1 + d.id / 3 % 2), 1, {"room": r.id})
	if not Brain.walk(g, d) or g.aegis.power >= 1: return
	g.aegis.power = minf(1, g.aegis.power + pour(d) / Data.HOUR)
	d.qi = maxf(0, d.qi - Cultivation.need(d) * 0.015 / Data.HOUR)
	d.rest = maxf(0, d.rest - 0.1)
	Person.learn(d, "qisense", 0.02)

## What one person gives back to it in an hour, as a part of the whole.
static func pour(d: Dictionary) -> float: return 0.035 * (1.0 + 0.25 * Person.realm(d) + d.skills.qisense * 0.02)

static func back_problem(g: Dictionary) -> String:
	if not up(g): return "It is not up"
	if g.time < g.aegis.next: return "Gathering again"
	if g.aegis.power < BACK + 0.05: return "There is too little in it"
	return "" if near(g) else "Nobody is close enough"

static func near(g: Dictionary) -> Array:
	return g.enemies.filter(func(e: Dictionary) -> bool: return inside(g, e.pos) or edge(g, e.pos) <= NEAR)

## Everything they have beaten into it goes back to them 反震.
static func strike(g: Dictionary) -> bool:
	if back_problem(g): return false
	g.aegis.power -= BACK
	g.aegis.next = g.time + 2 * Data.HOUR
	for e: Dictionary in near(g):
		g.fx.append({"pos": heart(g), "to": e.pos, "kind": "bolt"})
		e.cool = maxi(0, e.cool) + 14
		Combat._hit_enemy(g, e, e.max_hp * (0.32 if Charts.does(g, "void") else 0.16) / Battle.PACE, {})
	Battle._mark(g, "The great formation struck back")
	Sim.say(g, "The great formation gives back what it was given.", "good")
	return true

## When the master leaves it to them.
static func lead(g: Dictionary) -> void:
	if not up(g): return
	var n := near(g).size()
	if n >= 3 and g.aegis.power > 0.45 or n and g.aegis.power < 0.42: strike(g)

# --- what the other side makes of it ---

## How much of it a sect has seen, 0 to 1. Pillars moved since then are new to them.
static func known(g: Dictionary, sect: String) -> float:
	var mem: Array = g.sects.get(sect, {}).get("pillars", [])
	if not g.aegis.pillars: return 0.0
	return g.aegis.pillars.filter(func(x: Dictionary) -> bool: return Vector2i(x.x, x.y) in mem).size() / float(g.aegis.pillars.size())

static func told(g: Dictionary, sect: String) -> void:
	if g.sects.has(sect): g.sects[sect].pillars = g.aegis.pillars.map(func(x: Dictionary) -> Vector2i: return Vector2i(x.x, x.y))

## The pillar it can least do without: the one that brings all of it down, or leaves the most uncovered.
static func weakest(g: Dictionary) -> int:
	var best := -1
	var low := 1e9
	for x: Dictionary in g.aegis.pillars:
		if x.down: continue
		var pts := shape(g, x.id)
		var v := area(pts) if pts.size() > 2 and Geometry2D.is_point_in_polygon(heart(g), pts) else 0.0
		v += x.hold * 0.1
		if v < low:
			low = v
			best = x.id
	return best

## A captain sends a few of theirs to a pillar. Those who have seen the formation before know which one.
static func step(g: Dictionary) -> void:
	if not up(g) or int(g.time) % 30 or g.hard == 0 or g.raid_kind == "beast" or not Battle.on(g) or Battle.chief(g).is_empty() or g.battle.foe.get("fled", false): return
	var a: Dictionary = g.aegis
	if by_id(g, a.mark).is_empty():
		if near(g).is_empty(): return
		var standing: Array = a.pillars.filter(func(x: Dictionary) -> bool: return not x.down)
		a.mark = weakest(g) if Rng.chance(g, [0.0, 0.3, 0.55][g.hard] + known(g, g.raid_sect) * 0.5) else Rng.pick(g, standing).id
		Sim.say(g, "Their captain points at one of our pillars.", "bad")
	var x := by_id(g, a.mark)
	var most_hands := 1 + int(g.enemies.size() >= 5) + int(known(g, g.raid_sect) > 0.5)
	if g.enemies.filter(func(e: Dictionary) -> bool: return e.aim == "pillar").size() >= most_hands: return
	var hand := {}
	for e: Dictionary in g.enemies:
		if e.get("captain", false) or e.aim in ["away", "flag", "pillar"] or e.get("item", {}): continue
		if hand.is_empty() or e.pos.distance_to(where(x)) < hand.pos.distance_to(where(x)): hand = e
	if hand.is_empty(): return
	hand.merge({"plain": hand.get("plain", hand.aim), "aim": "pillar", "pillar": x.id, "path": []}, true)
	hand.erase("goal")

## After a raid: it goes down again unless told to stay, and those who saw it remember.
static func over(g: Dictionary) -> void:
	if not home(g): return
	g.aegis.mark = -1
	g.charts.again = true
	if Charts.does(g, "dragon"): for x: Dictionary in broken(g): x.merge({"down": false, "hold": HOLD}, true)
	if not g.aegis.up: return
	g.aegis.held += 1
	if g.raid_kind != "beast": told(g, g.raid_sect)
