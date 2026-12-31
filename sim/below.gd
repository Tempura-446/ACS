class_name Below
## The town at our feet 山下镇. Families from the villages (see Hearth) ask to live below the gate. The master says where, and with what
## lanes; they build their own houses, from huts to courtyards, as they grow richer. They want a well, a school, a clinic, a watch and a
## temple, and what there is of it decides who comes and who stays. A town pays rent, brings up what it makes, lends a hand with
## building, buys in our street, and raises children. Raiders reach it before they reach us.
##
## g.below: {state: 0 nobody has asked, 1 there is somebody waiting to be shown a place, 2 there is a town; name, at (since when),
## fields [Rect2i], n, houses [{id, k: "home" or a need, x, y, home, tier, ash, until, harm}], need {k: grade}, keeper {k: id of one of ours},
## rent 0..2, gate, stance, raid {at, how, begun, lost, dead}, scorn (when we last shut them out), free (no rent until), head {home, k},
## dead [{t, name}], part {what: fraction}, fair (day), hands (day), next}

const FIELD := Vector2i(15, 9)
const LANES := [2, 5, 8]  ## rows of a field that are lanes; the houses stand on their north side, with the door to the lane
const CROSS := 7
const FIELDS := 3
const COVER := [0, 8, 18, 40]
const MOST := 40
const FAR := 44  ## from the gate
const APART := 3  ## between a field and our own buildings
const SCORN := 24  ## days a town remembers a shut gate when it decides whether to come
const RAID := 3  ## houses from which on raiders look at a town

static func begin(g: Dictionary) -> void:
	if not g.has("below"): g.below = {"state": 0, "name": BelowLore.NAMES[absi(hash([g.seed, "below"])) % BelowLore.NAMES.size()], "at": 0, "fields": [], "n": 0, "houses": [], "need": {"well": 0, "clinic": 0, "school": 0, "watch": 0, "temple": 0},
		"keeper": {}, "rent": 1, "gate": "all", "stance": "ask", "raid": {}, "scorn": -9999999, "free": 0, "head": {}, "dead": [], "part": {}, "fair": -1, "hands": -1, "next": 0}

static func on(g: Dictionary) -> bool: return g.has("below") and Hearth.on(g)

static func stands(g: Dictionary) -> bool: return on(g) and g.below.state == 2

## On the map one is looking at.
static func here(g: Dictionary) -> bool: return stands(g) and Roads.home(g)

static func today(g: Dictionary) -> int: return int(g.time / Data.DAY)

# --- houses and people ---

static func homes(g: Dictionary) -> Array: return g.below.houses.filter(func(x: Dictionary) -> bool: return x.k == "home") if stands(g) else []

static func family(g: Dictionary, x: Dictionary) -> Dictionary: return Hearth.home(g, x.home)

static func families(g: Dictionary) -> Array: return homes(g).map(func(x: Dictionary) -> Dictionary: return family(g, x)).filter(func(o: Dictionary) -> bool: return not o.is_empty())

static func house_of(g: Dictionary, o: Dictionary) -> Dictionary:
	if stands(g): for x: Dictionary in g.below.houses: if x.home == o.id and x.k == "home": return x
	return {}

static func lives(o: Dictionary) -> bool: return o.get("below", false)

static func built(g: Dictionary, x: Dictionary) -> bool: return not x.ash and g.time >= x.until

static func souls(g: Dictionary) -> int: return families(g).reduce(func(n: int, o: Dictionary) -> int: return n + 1 + Hearth.at_home(o).size(), 0)

static func size_text(g: Dictionary) -> String:
	var n := homes(g).size()
	for x: Array in BelowLore.SIZES: if n >= x[0]: return x[1]
	return ""

static func glad_text(v: float) -> String:
	for x: Array in BelowLore.GLAD: if v >= x[0]: return x[1]
	return BelowLore.GLAD[-1][1]

static func glad(g: Dictionary) -> float:
	var all := families(g)
	return all.reduce(func(v: float, o: Dictionary) -> float: return v + o.get("glad", 55.0), 0.0) / all.size() if all else 55.0

## Who comes up to speak for the town: its head, or whoever has been there longest.
static func speaker(g: Dictionary) -> Dictionary:
	var o := Hearth.home(g, g.below.head.get("home", -1))
	if o and lives(o): return o
	var all := families(g)
	return all[0] if all else {}

# --- the ground ---

static var _at := {}
static var _for := []

## Which house stands on a tile: {tile: house}.
static func ground(g: Dictionary) -> Dictionary:
	if not here(g): return {}
	var now := [g.seed, g.below.n, g.below.houses.size(), g.edit_n]
	if now != _for or _at.is_empty() and g.below.houses or _at and not is_same(_at.values()[0], _first(g, _at.keys()[0])):
		_for = now
		_at = {}
		for x: Dictionary in g.below.houses: for d: Vector2i in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ONE]: _at[Vector2i(x.x, x.y) + d] = x
	return _at

static func _first(g: Dictionary, p: Vector2i) -> Dictionary:
	for x: Dictionary in g.below.houses: if Rect2i(x.x, x.y, 2, 2).has_point(p): return x
	return {}

static func at(g: Dictionary, p: Vector2i) -> Dictionary: return ground(g).get(p, {})

static func rect(x: Dictionary) -> Rect2i: return Rect2i(x.x, x.y, 2, 2)

static func in_way(g: Dictionary, s: Rect2i) -> String:
	if not here(g): return ""
	for x: Dictionary in g.below.houses: if rect(x).intersects(s): return "Somebody from the town lives here" if x.k == "home" else "The town has built here"
	return ""

static func within(g: Dictionary, p: Vector2i) -> bool: return here(g) and g.below.fields.any(func(s: Rect2i) -> bool: return s.has_point(p))

static func field_problem(g: Dictionary, s: Rect2i) -> String:
	if g.below.fields.size() >= FIELDS: return "The town has all the land it can use"
	if s.position.x < 2 or s.position.y < 2 or s.end.x > g.w - 2 or s.end.y > g.h - 2: return "Outside the valley"
	for f: Rect2i in g.below.fields: if f.intersects(s): return "The town stands here already"
	for r: Dictionary in g.rooms: if World.room_rect(r).grow(APART).intersects(s): return "Too close to our own buildings"
	for c: Dictionary in g.get("courts", []): if Precinct.rect(c).grow(2).intersects(s): return "Too close to our own buildings"
	if Roads.gate_rect(g).grow(1).intersects(s): return "The mountain gate stands here"
	if Vector2(s.get_center()).distance_to(Vector2(Roads.root(g))) > FAR: return "Too far from the gate"
	var firm := 0
	for y in range(s.position.y, s.end.y): for x in range(s.position.x, s.end.x):
		if g.walls.has(Vector2i(x, y)): return "A wall runs through here"
		if World.reachable(g, x, y): firm += 1
	if firm < s.get_area() * 0.78: return "There is not enough firm ground here"
	return "" if Slope.level(g, s) else "The ground is not level here"

static func field_at(p: Vector2i) -> Rect2i: return Rect2i(p - FIELD / 2, FIELD)

## Where the families would settle if they were asked: flat ground below the gate, or beside what is there already.
static func suggest(g: Dictionary) -> Rect2i:
	var bad := Streets.Ground.new(g.w, g.h)
	for y in g.h: for x in g.w: if not World.reachable(g, x, y): bad.cell[y * g.w + x] = 1
	var no := 1000
	for r: Dictionary in g.rooms: bad.mark(World.room_rect(r).grow(APART), no)
	for c: Dictionary in g.get("courts", []): bad.mark(Precinct.rect(c).grow(2), no)
	for p: Vector2i in g.walls: bad.mark(Rect2i(p, Vector2i.ONE), no)
	for f: Rect2i in g.below.fields: bad.mark(f, no)
	for p: Vector2i in Slope.edges(g): bad.mark(Rect2i(p, Vector2i.ONE), no)
	bad.mark(Roads.gate_rect(g).grow(1), no)
	bad.count()
	var root := Roads.root(g)
	var to := Vector2(root) + Vector2(0, 11)
	var best := Rect2i()
	var top := 1e9
	for y in range(root.y - FAR, root.y + FAR): for x in range(root.x - FAR, root.x + FAR):
		var s := Rect2i(x, y, FIELD.x, FIELD.y)
		if x < 2 or y < 2 or s.end.x > g.w - 2 or s.end.y > g.h - 2: continue
		var a: int = y * (g.w + 1)
		var b: int = s.end.y * (g.w + 1)
		var n: int = bad.sum[b + s.end.x] - bad.sum[a + s.end.x] - bad.sum[b + x] + bad.sum[a + x]
		if n > 26: continue
		var mid := Vector2(s.get_center())
		var v := mid.distance_to(to) + n * 0.5 + (14.0 if mid.y < root.y else 0.0)
		if g.below.fields: v = mid.distance_to(Vector2((g.below.fields[0] as Rect2i).get_center())) + n * 0.5
		if v < top and field_problem(g, s) == "" and not Bastion.inside(g, mid):
			top = v
			best = s
	return best

## The master shows them a place. The first one makes a town of the people who are waiting.
static func mark(g: Dictionary, s: Rect2i) -> bool:
	if not on(g) or g.below.state < 1 or field_problem(g, s): return false
	var b: Dictionary = g.below
	b.fields.append(s)
	g.edit_n += 1
	if b.state == 1:
		b.state = 2
		b.at = g.time
		b.next = g.time + 2 * Data.DAY
		Sim.say(g, "They have driven four sticks into the ground and tied a string round them. That is %s." % b.name, "good")
		var o := Hearth.home(g, b.get("first", -1))
		Hearth._ours(g, func() -> void:
			_clear(g, s)
			_lanes(g, s)
			settle(g, o if o else _comer(g)))
	else:
		_clear(g, s)
		Sim.say(g, "There is more room in %s now." % b.name, "good")
	return true

## They fell most of the trees, and have a use for every one of them.
static func _clear(g: Dictionary, s: Rect2i) -> void:
	for n: Dictionary in g.nodes.duplicate(): if n.kind == "tree" and s.has_point(Vector2i(n.x, n.y)) and hash([g.seed, n.x, n.y]) % 6: g.nodes.erase(n)
	g.edit_n += 1

static func _bare(g: Dictionary, p: Vector2i) -> bool: return World.reachable(g, p.x, p.y) and not g.walls.has(p) and Sim.decor_at(g, p).is_empty() and at(g, p).is_empty() and not World.room_at(g, p)

static func lanes(s: Rect2i) -> Array:
	var out := []
	for y: int in LANES: for x in s.size.x: out.append(s.position + Vector2i(x, y))
	for y in range(LANES[0], LANES[-1]): if y not in LANES: out.append(s.position + Vector2i(CROSS, y))
	return out

static func has_lane(g: Dictionary, s: Rect2i) -> bool:
	for y in range(s.position.y, s.end.y): for x in range(s.position.x, s.end.x): if g.floors.has(Vector2i(x, y)): return true
	return false

## The usual lanes, three across and one down, and the way from there to our gate. The town lays them itself.
static func _lanes(g: Dictionary, s: Rect2i) -> void:
	for p: Vector2i in lanes(s): if _bare(g, p) and not g.floors.has(p): _gravel(g, p)
	g.edit_n += 1
	var to := Roads.root(g)
	var from := Vector2i(-1, -1)
	for p: Vector2i in lanes(s): if g.floors.has(p) and (from.x < 0 or p.distance_squared_to(to) < from.distance_squared_to(to)): from = p
	if from.x < 0: return
	for p: Vector2i in Roads._line(g, from, to): if not g.floors.has(p) and _bare(g, p): _gravel(g, p)
	g.edit_n += 1

static func _gravel(g: Dictionary, p: Vector2i) -> void:
	for n: Dictionary in g.nodes.duplicate(): if n.x == p.x and n.y == p.y: g.nodes.erase(n)
	g.floors[p] = "gravel"

## Where the next house could stand: {tile: how good}. It wants its door on a lane.
static func spots(g: Dictionary) -> Dictionary:
	var out := {}
	if not here(g): return out
	var trees := {}
	for n: Dictionary in g.nodes: trees[Vector2i(n.x, n.y)] = true
	var full := Mart._full(g)
	for s: Rect2i in g.below.fields:
		for y in range(s.position.y, s.end.y - 1): for x in range(s.position.x, s.end.x - 1):
			var p := Vector2i(x, y)
			var front := int(g.floors.has(p + Vector2i(0, 2))) + int(g.floors.has(p + Vector2i(1, 2)))
			var side := int(g.floors.has(p + Vector2i(2, 1))) + int(g.floors.has(p + Vector2i(-1, 1)))
			var back := int(g.floors.has(p + Vector2i(0, -1)))
			if front + side + back == 0: continue
			var ok := true
			for d: Vector2i in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ONE]:
				var q := p + d
				if full.has(q) and not trees.has(q) or g.floors.has(q) or not World.reachable(g, q.x, q.y):
					ok = false
					break
			if not ok: continue
			var v := front * 3.0 + side * 1.0 + back * 0.6 - Vector2(p).distance_to(Vector2(s.get_center())) * 0.25
			# Wall to wall if need be, but rather with a bed of leeks in between.
			for dx: int in [-1, 2]: for dy: int in [0, 1]: if at(g, p + Vector2i(dx, dy)): v -= 0.7
			out[p] = v
	return out

static func room_left(g: Dictionary) -> int:
	if not here(g): return 0
	# Every house takes up to nine of the places where one could begin.
	var may := spots(g)
	var n := 0
	while may and n < MOST:
		var p := _best(may)
		n += 1
		for y in range(-1, 2): for x in range(-1, 2): may.erase(p + Vector2i(x, y))
	return mini(n, MOST - homes(g).size())

static func _best(may: Dictionary) -> Vector2i:
	var best := Vector2i(-1, -1)
	for p: Vector2i in may: if best.x < 0 or may[p] > may[best]: best = p
	return best

static func _put(g: Dictionary, k: String, home := -1) -> Dictionary:
	var p := _best(spots(g))
	if p.x < 0: return {}
	g.below.n += 1
	var x := {"id": g.below.n, "k": k, "x": p.x, "y": p.y, "home": home, "tier": 0, "ash": false, "until": g.time + (Data.DAY if k == "home" else 2 * Data.DAY), "harm": 0.0}
	for n: Dictionary in g.nodes.duplicate(): if rect(x).has_point(Vector2i(n.x, n.y)): g.nodes.erase(n)
	g.below.houses.append(x)
	g.edit_n += 1
	return x

## Somebody builds a wall or digs a stream through the town: whoever is in the way moves over.
static func give_way(g: Dictionary, tiles: Array) -> void:
	if not here(g): return
	var hit := {}
	for p: Vector2i in tiles:
		var x := at(g, p)
		if x: hit[x.id] = x
	for x: Dictionary in hit.values():
		var to := _best(spots(g))
		if to.x < 0:
			if x.k == "home": _leaves(g, family(g, x), x)
			else:
				g.below.need[x.k] = 0
				g.below.houses.erase(x)
		else:
			x.x = to.x
			x.y = to.y
			x.until = g.time + Data.DAY
			if x.k == "home" and family(g, x): Hearth.like(family(g, x), -8)
	if hit: g.edit_n += 1

# --- what a town needs ---

static func need_house(g: Dictionary, k: String) -> Dictionary:
	if stands(g): for x: Dictionary in g.below.houses: if x.k == k: return x
	return {}

static func works(g: Dictionary, k: String) -> bool:
	var x := need_house(g, k)
	return not x.is_empty() and built(g, x)

## Whether there is enough of it for everybody: 1 enough, 0 too little, -1 nothing.
static func enough(g: Dictionary, k: String) -> int:
	if not works(g, k): return -1
	return 1 if homes(g).size() <= COVER[g.below.need[k]] else 0

static func need_cost(g: Dictionary, k: String) -> Dictionary:
	var n: int = g.below.need[k]
	var out := {}
	for res: String in BelowLore.NEEDS[k].cost: out[res] = roundi(BelowLore.NEEDS[k].cost[res] * [1.0, 1.8, 3.2][mini(n, 2)])
	return out

static func need_problem(g: Dictionary, k: String) -> String:
	if not here(g): return "There is no town"
	if g.below.need[k] >= COVER.size() - 1: return "There is enough for everybody"
	var x := need_house(g, k)
	if x and g.time < x.until: return "They are still building"
	if x.is_empty() and spots(g).is_empty(): return "There is no room left in the town"
	return "" if Sim.can_afford(g, need_cost(g, k)) else "Needs %s" % Sim.cost_text(need_cost(g, k))

static func provide(g: Dictionary, k: String) -> bool:
	if need_problem(g, k): return false
	Sim.pay(g, need_cost(g, k))
	var x := need_house(g, k)
	if x: x.until = g.time + Data.DAY
	else: _put(g, k)
	g.below.need[k] += 1
	for o: Dictionary in families(g): Hearth.like(o, 4)
	Sim.say(g, "The town has the beams for it, and is arguing about which way the door should face: %s." % BelowLore.NEEDS[k].name, "good")
	return true

## One of ours who goes down in the mornings: to teach, to heal, or to keep the watch.
static func keeper(g: Dictionary, k: String) -> Dictionary: return Person.find(g, g.below.keeper.get(k, -1)) if g.below.keeper.has(k) else {}

static func can_keep(g: Dictionary) -> Array: return g.disciples.filter(func(d: Dictionary) -> bool: return not Myself.is_me(d) and not d.downed and d.mission < 0 and d.id not in g.below.keeper.values())

static func name_keeper(g: Dictionary, k: String, id: int) -> void:
	if id < 0: g.below.keeper.erase(k)
	else: g.below.keeper[k] = id

const SKILL := {"school": "talk", "clinic": "heal", "watch": "combat"}

# --- how they feel ---

## Why a family likes it here, or does not: [[why, how much], …], on top of fifty.
static func feels(g: Dictionary, o: Dictionary) -> Array:
	var out := []
	var kids := Hearth.at_home(o, "child").any(func(k: Dictionary) -> bool: return Hearth.age(g, k) >= 5 and Hearth.age(g, k) <= 15)
	var frail := Hearth.at_home(o).any(func(k: Dictionary) -> bool: return Hearth.age(g, k) < 5 or Hearth.age(g, k) >= 60)
	for k: String in BelowLore.NEEDS:
		var n: Dictionary = BelowLore.NEEDS[k]
		match enough(g, k):
			1: out.append([HAS[k], n.good + (4 if keeper(g, k) else 0)])
			0:
				out.append([HAS[k], maxi(1, roundi(n.good * COVER[g.below.need[k]] / float(homes(g).size())))])
				out.append([SHORT[k], -5])
			-1: out.append([LACKS[k], n.bad - (6 if k == "school" and kids or k == "clinic" and frail else 0)])
	var rent: int = 0 if g.time < g.below.free else BelowLore.RENT[g.below.rent][2]
	if rent: out.append(["There is no rent to pay" if rent > 0 else "The rent is high", rent])
	if g.has("mart") and g.mart.shops.size() >= 2: out.append(["There is a market street up the road", mini(8, 2 + g.mart.shops.size())])
	if absf(o.regard) >= 12: out.append(["They trust us" if o.regard > 0 else "They do not trust us", clampi(roundi(o.regard / 6.0), -12, 12)])
	if g.below.head.get("k", "") == "kind": out.append(["The head of the town knows everybody by name", 4])
	var x := house_of(g, o)
	if x and x.ash: out.append(["Their house has burnt down", -22])
	elif x and x.tier >= 2: out.append(["They are proud of their house", 5])
	if g.time - g.below.scorn < SCORN * Data.DAY: out.append(["We shut the gate on them", -6 - 12 * mini(3, g.below.get("shuts", 1))])
	return out

const HAS := {"well": "The well is close by", "clinic": "There is a clinic", "school": "There is a school", "watch": "Somebody keeps watch at night", "temple": "There is a temple"}
const SHORT := {"well": "They queue at the well", "clinic": "The clinic is always full", "school": "Two children share a stool at school", "watch": "The watch does not get round to every lane", "temple": "One cannot get into the temple on feast days"}
const LACKS := {"well": "They carry their water from the brook", "clinic": "Nobody here can treat a fever", "school": "The children learn nothing", "watch": "Nobody keeps watch at night", "temple": "There is no temple"}

static func _sum(v: Array) -> float: return v.reduce(func(n: float, x: Array) -> float: return n + x[1], 0.0)

## What makes people come, or keeps them away: [[why, percent a day], …].
static func appeal(g: Dictionary) -> Array:
	var out := [["There is flat ground, and a road", 24]]
	if Renown.grade(g): out.append(["People have heard of our sect", 5 * Renown.grade(g)])
	for k: String in BelowLore.NEEDS: if enough(g, k) == 1: out.append([HAS[k], 5])
	if enough(g, "well") != 1 and homes(g).size() >= 3: out.append([LACKS.well if enough(g, "well") < 0 else SHORT.well, -14 if enough(g, "well") < 0 else -8])
	var v := roundi((glad(g) - 55.0) * 0.5)
	if v: out.append(["Those who live there speak well of it" if v > 0 else "Those who live there do not speak well of it", v])
	if g.below.rent != 1: out.append(["There is no rent to pay" if g.below.rent == 0 else "The rent is high", 8 if g.below.rent == 0 else -10])
	if g.wars: out.append(["They want to live near somebody who can fight", 6])
	if g.time - g.below.scorn < SCORN * Data.DAY: out.append(["We shut the gate on them", -45])
	return out

static func chance(g: Dictionary) -> int: return clampi(roundi(_sum(appeal(g))), 0, 90)

## How a purse in the town fills and empties. See Hearth.fortune.
static func fortune(g: Dictionary, o: Dictionary) -> Array:
	var out := [["There is work at the foot of the mountain", 0.7]]
	if o.get("glad", 55.0) >= 60: out.append(["They like living here, and it shows", 0.6])
	elif o.get("glad", 55.0) < 35: out.append(["They have lost heart", -0.8])
	if g.has("mart") and g.mart.shops.size() >= 3: out.append(["They sell to people on their way to our street", 0.4])
	if g.below.rent and g.time >= g.below.free: out.append(["There is rent to pay", -0.3 if g.below.rent == 1 else -0.9])
	if house_of(g, o).get("ash", false): out.append(["Their house has burnt down", -1.6])
	return out

# --- moving in and out ---

static func _comer(g: Dictionary) -> Dictionary:
	var may: Array = g.folks.homes.filter(func(o: Dictionary) -> bool: return not lives(o) and o.regard > -15 and (g.below.gate != "known" or o.seen > 0) and (not BelowLore.FIRST.has(o.work) or enough(g, BelowLore.FIRST[o.work]) == 1 or hash([o.id, today(g) / 4]) % 3 == 0))
	if may: return may[Rng.weighted(g, may.map(func(o: Dictionary) -> float: return 1.0 + minf(3, o.seen) + clampf(o.regard, 0, 60) * 0.08))]
	var near := Hearth._places(g)
	return Hearth._add(g, Rng.pick(g, near)) if near and g.below.gate != "known" else {}

static func settle(g: Dictionary, o: Dictionary, quiet := false) -> bool:
	if o.is_empty() or lives(o): return false
	var x := _put(g, "home", o.id)
	if x.is_empty(): return false
	o.below = true
	o.glad = 56.0
	o.wait_glad = 0
	# Whoever has a shop in our street does not begin in a hut.
	if o.purse >= 60: x.tier = 1
	Hearth.remember(g, o, BelowLore.MEM.moved, 8)
	if not quiet: Sim.say(g, "The %s family has moved into %s." % [o.fam, g.below.name], "good")
	return true

static func _leaves(g: Dictionary, o: Dictionary, x: Dictionary) -> void:
	g.below.houses.erase(x)
	g.edit_n += 1
	if g.below.head.get("home", -1) == x.home: g.below.head = {}
	if o.is_empty(): return
	o.below = false
	Hearth.remember(g, o, BelowLore.MEM.left, -8)
	Hearth.like(o, -6)

## Called when a family is no more. See Hearth._gone.
static func gone(g: Dictionary, o: Dictionary) -> void:
	if not lives(o): return
	for x: Dictionary in g.below.houses.duplicate() if stands(g) else []: if x.home == o.id: g.below.houses.erase(x)
	if g.below.head.get("home", -1) == o.id: g.below.head = {}
	g.edit_n += 1

# --- what a town gives ---

const BY_TIER := [0.06, 0.16, 0.34, 0.7]

static func _pays(g: Dictionary) -> Array: return homes(g).filter(func(x: Dictionary) -> bool: return built(g, x))

static func rent(g: Dictionary) -> float:
	if g.time < g.below.free: return 0.0
	return _pays(g).reduce(func(v: float, x: Dictionary) -> float: return v + BY_TIER[x.tier], 0.0) * BelowLore.RENT[g.below.rent][1] * (1.25 if g.below.head.get("k", "") == "keen" else 1.0)

static func upkeep(g: Dictionary) -> float:
	return BelowLore.NEEDS.keys().reduce(func(v: float, k: String) -> float: return v + (BelowLore.NEEDS[k].keep * g.below.need[k] if works(g, k) else 0.0), 0.0)

## What comes up the stair in a day, by what they live from.
static func brings(g: Dictionary) -> Dictionary:
	var out := {}
	for x: Dictionary in _pays(g):
		var o := family(g, x)
		if o.is_empty() or o.get("glad", 55.0) < 45 or not BelowLore.BRINGS.has(o.work): continue
		var b: Array = BelowLore.BRINGS[o.work]
		out[b[0]] = out.get(b[0], 0.0) + b[1]
	return out

## How many come up to carry beams when we build.
static func hands(g: Dictionary) -> int:
	return floori(_pays(g).filter(func(x: Dictionary) -> bool: return family(g, x).get("glad", 55.0) >= 45).size() / 2.0)

static func customers(g: Dictionary) -> int: return mini(14, floori(homes(g).size() * 0.5)) if stands(g) else 0

# --- every day ---

static func daily(g: Dictionary) -> void:
	if not here(g): return
	Hearth._ours(g, func() -> void: _day(g))

static func _day(g: Dictionary) -> void:
	var b: Dictionary = g.below
	for s: Rect2i in b.fields: if not has_lane(g, s): _lanes(g, s)
	for k: String in b.keeper.keys(): _keeps(g, k)
	for x: Dictionary in homes(g):
		var o := family(g, x)
		if o.is_empty():
			b.houses.erase(x)
			g.edit_n += 1
		else: _house(g, x, o)
	var n := homes(g).size()
	if g.time >= b.next and b.gate != "none" and n < MOST and not g.raid_warned and g.enemies.is_empty() and Rng.chance(g, chance(g) / 100.0):
		settle(g, _comer(g))
	var r := rent(g)
	if r > 0: Market.earn(g, "Rent from the town", r)
	var u := upkeep(g)
	if u > 0: _spend(g, u)
	var got := brings(g)
	for res: String in got:
		b.part[res] = b.part.get(res, 0.0) + got[res]
		var whole := floori(b.part[res])
		b.part[res] -= whole
		g.stock[res] += whole
	if Commons.feast(g) and n >= 4 and b.fair != today(g):
		b.fair = today(g)
		Sim.say(g, "%s has hung out its lanterns as well. From up here it looks as if somebody had spilt a box of stars." % b.name, "good")
		for d: Dictionary in g.disciples: Person.feel(g, d, "Lanterns in the town below", 4, 2)
		_cheer(g, 5)

static func _spend(g: Dictionary, v: float) -> void:
	g.below.part.keep = g.below.part.get("keep", 0.0) + v
	var whole := mini(floori(g.below.part.keep), g.stock.spirit)
	if whole > 0:
		g.below.part.keep -= whole
		Market.spend(g, "The town's school, clinic and watch", whole)
	g.below.part.keep = minf(g.below.part.keep, 3.0)

static func _cheer(g: Dictionary, v: float) -> void: for o: Dictionary in families(g): o.glad = clampf(o.get("glad", 55.0) + v, 0, 100)

## The day of whoever goes down in the mornings.
static func _keeps(g: Dictionary, k: String) -> void:
	var d := keeper(g, k)
	if d.is_empty():
		g.below.keeper.erase(k)
		return
	if d.downed or d.mission >= 0 or not works(g, k): return
	d.rest = maxf(10, d.rest - 8)
	Person.learn(d, SKILL[k], 0.12)
	Person.feel(g, d, {"school": "The children call me teacher", "clinic": "Somebody got well today", "watch": "They sleep because I do not"}[k], 4, 2)
	for o: Dictionary in families(g): Hearth.like(o, 0.25)

static func _house(g: Dictionary, x: Dictionary, o: Dictionary) -> void:
	var want := clampf(50.0 + _sum(feels(g, o)), 0, 100)
	o.glad = lerpf(o.get("glad", 55.0), want, 0.22)
	o.wait_glad = o.get("wait_glad", 0) + 1 if o.glad < 26 else 0
	if o.wait_glad >= 4 and homes(g).size() > 1:
		Sim.say(g, "The %s family has loaded its cart and left %s." % [o.fam, g.below.name], "bad")
		_leaves(g, o, x)
		return
	if x.ash:
		if o.purse >= 14 and Rng.chance(g, 0.22): _raise(g, x, o, 10)
	elif built(g, x) and x.tier < 3 and o.glad >= 48 and o.purse >= [44, 60, 80][x.tier] and Rng.chance(g, 0.3):
		o.purse -= [14, 18, 26][x.tier]
		x.tier += 1
		x.until = g.time + Data.DAY
		Hearth.remember(g, o, BelowLore.MEM[["house", "court", "great"][x.tier - 1]], 2)
		if x.tier == 3: Sim.say(g, "The %s family has built the largest house in %s. It has a door knocker in the shape of a carp." % [o.fam, g.below.name], "good")
	_children(g, o)

static func _raise(g: Dictionary, x: Dictionary, o: Dictionary, cost: float) -> void:
	x.ash = false
	x.harm = 0.0
	x.tier = maxi(0, x.tier - 1)
	x.until = g.time + Data.DAY
	o.purse = maxf(0, o.purse - cost)
	Hearth.remember(g, o, BelowLore.MEM.raised, 1)

static func _children(g: Dictionary, o: Dictionary) -> void:
	for k: Dictionary in Hearth.at_home(o, "child"):
		var n := Hearth.age(g, k)
		if n >= 6 and n <= 14 and k.gift == 0 and works(g, "school"):
			var d := keeper(g, "school")
			if Rng.chance(g, 0.006 + 0.004 * g.below.need.school + (0.0004 * d.skills.get("talk", 0.0) + 0.004 if d else 0.0)):
				k.gift = Rng.i(g, 72, 90)
				Hearth.remember(g, o, BelowLore.MEM.noticed % k.name, 4)
				Sim.say(g, "Word from the school in the town: %s of the %s family hears the stones." % [k.name, o.fam], "good")
		elif n >= 18 and k.gift == 0 and not k.get("wed", false) and Outer.open(g) and Outer.room_left(g) > 0 and o.get("glad", 55.0) >= 50 and Rng.chance(g, 0.05):
			k.at = "own"
			Outer.join(g, 1)
			Hearth.remember(g, o, BelowLore.MEM.hand % k.name, 3)
			Sim.say(g, "%s of the %s family has come up from the town to work in the outer court." % [k.name, o.fam], "good")

static func hourly(g: Dictionary) -> void:
	if not on(g) or not Roads.home(g): return
	# Nobody can sit on a cart for ever: if the master does not show them a place, they find one.
	if g.below.state == 1 and g.time - g.below.at > 3 * Data.DAY and g.enemies.is_empty():
		var s := suggest(g)
		g.below.at = g.time
		if s.has_area(): mark(g, s)
		return
	if g.below.state != 2: return
	_raids(g)
	var h := Brain.hour(g)
	if h < 7 or h > 18 or g.enemies: return
	var n := hands(g)
	if n < 1: return
	for r: Dictionary in g.rooms:
		if r.done or r.has("ruin") and r.progress <= 0: continue
		Works.work(g, r, n * Data.HOUR * 0.12)
		if g.below.hands != today(g):
			g.below.hands = today(g)
			Sim.say(g, "People from %s have come up to carry beams." % g.below.name, "small")
		return

# --- when somebody comes who is not a guest ---

static func threatened(g: Dictionary) -> bool: return here(g) and homes(g).filter(func(x: Dictionary) -> bool: return not x.ash).size() >= RAID

static func holding(g: Dictionary) -> bool: return stands(g) and g.below.raid.get("how", "") == "hold" and g.raiding

static func _raids(g: Dictionary) -> void:
	var r: Dictionary = g.below.raid
	if r.get("begun", false):
		if g.enemies.is_empty() and not g.raiding: _after(g)
		return
	if not g.raid_warned or g.enemies or not threatened(g) or r.get("at", -1) == g.next_raid: return
	if g.below.stance == "ask" and not Crisis._calm(g): return
	g.below.raid = {"at": g.next_raid, "how": "", "begun": false, "lost": 0, "dead": 0}
	if g.below.stance != "ask": decide(g, g.below.stance)
	else:
		var o := speaker(g)
		g.event = {"id": "hearth", "m": "below_raid", "home": o.id, "kid": "", "rival": -1, "one": -1, "elder": "", "town": g.below.name, "new": ""}

static func feeding(g: Dictionary) -> int: return ceili(souls(g) / 7.0)

static func decide(g: Dictionary, how: String) -> void:
	g.below.raid.how = how
	if how == "in": g.stock.rice = maxi(0, g.stock.rice - feeding(g))

## Where they come from: past the town, on the side that is not ours.
static func landing(g: Dictionary, what: String) -> Vector2i:
	if what == "thief" or not threatened(g) or g.plan in ["flank", "night"] and what != "beast": return Vector2i.ZERO
	var mid := Vector2.ZERO
	var all := homes(g).filter(func(x: Dictionary) -> bool: return not x.ash)
	for x: Dictionary in all: mid += Vector2(x.x + 1, x.y + 1) / all.size()
	var from := (mid - Vector2(World.center(g))).normalized()
	var best := Vector2i.ZERO
	var top := 1e9
	for y in range(-14, 15): for x in range(-14, 15):
		var p := Vector2i(mid.round()) + Vector2i(x, y)
		if not World.reachable(g, p.x, p.y) or within(g, p) or Bastion.inside(g, Vector2(p)): continue
		var v := absf(Vector2(p).distance_to(mid + from * 10.0))
		if g.rooms.any(func(r: Dictionary) -> bool: return World.room_rect(r).grow(5).has_point(p)): v += 20
		if v < top:
			top = v
			best = p
	return best

## Two in three of them have come for what stands nearest.
static func aims(g: Dictionary) -> void:
	if g.band.get("kind", "") == "thief" or not threatened(g): return
	if g.event.get("m", "") == "below_raid": g.event = {}
	var r: Dictionary = g.below.raid
	if r.get("at", -1) != g.next_raid or r.get("how", "") == "":
		g.below.raid = {"at": g.next_raid, "how": g.below.stance if g.below.stance != "ask" else "in", "begun": true, "lost": 0, "dead": 0}
		if g.below.raid.how == "in": g.stock.rice = maxi(0, g.stock.rice - feeding(g))
	g.below.raid.begun = true
	for i: int in g.enemies.size():
		var e: Dictionary = g.enemies[i]
		if i % 3 == 2 or e.has("name") or e.get("captain", false) or e.aim in ["relic", "town", "flag", "pillar"]: continue
		e.plain = e.aim
		e.aim = "town"

static func _limit(g: Dictionary) -> int: return ceili(homes(g).size() * [0.2, 0.34, 0.45][g.hard])

static func _prey(g: Dictionary, e: Dictionary) -> Dictionary:
	if g.below.raid.get("lost", 0) >= _limit(g): return {}
	var best := {}
	for x: Dictionary in homes(g):
		if x.ash or g.time < x.until: continue
		if best.is_empty() or e.pos.distance_squared_to(Vector2(x.x + 1, x.y + 1)) < e.pos.distance_squared_to(Vector2(best.x + 1, best.y + 1)): best = x
	return best

## The tile in front of the house one of them goes for, or null when they have had enough of the town.
static func mark_for(g: Dictionary, e: Dictionary) -> Variant:
	var x := _prey(g, e) if stands(g) else {}
	if x.is_empty(): return null
	e.house = x.id
	for p: Vector2i in [Vector2i(x.x, x.y + 2), Vector2i(x.x + 1, x.y + 2), Vector2i(x.x + 2, x.y), Vector2i(x.x - 1, x.y), Vector2i(x.x, x.y - 1)]: if World.reachable(g, p.x, p.y) and at(g, p).is_empty(): return p
	return Vector2i(x.x, x.y)

static func sacks(g: Dictionary, e: Dictionary) -> void:
	e.cool = 11
	var x := {}
	for o: Dictionary in g.below.houses: if o.id == e.get("house", -1): x = o
	if x.is_empty() or x.ash or g.below.raid.get("lost", 0) >= _limit(g):
		e.erase("goal")
		return
	x.harm += e.atk * 1.4 * (0.6 if works(g, "watch") else 1.0)
	g.fx.append({"pos": Vector2(x.x + 0.5, x.y + 0.5), "text": "crack", "kind": "hurt"})
	if x.harm < 40 + 22 * x.tier: return
	e.erase("goal")
	Hearth._ours(g, func() -> void: _burns(g, x))

static func _burns(g: Dictionary, x: Dictionary) -> void:
	var r: Dictionary = g.below.raid
	x.ash = true
	x.harm = 0.0
	r.lost = r.get("lost", 0) + 1
	g.edit_n += 1
	if r.lost == 1: Sim.say(g, "The first roof in %s is burning." % g.below.name, "bad")
	var o := family(g, x)
	if o.is_empty(): return
	o.purse *= 0.55
	Hearth.remember(g, o, BelowLore.MEM.burnt, -10)
	var risk: float = {"in": 0.0, "hold": 0.12, "shut": 0.42}.get(r.get("how", "in"), 0.0)
	for k: Dictionary in Hearth.at_home(o):
		if not Rng.chance(g, risk): continue
		o.kin.erase(k)
		r.dead = r.get("dead", 0) + 1
		g.below.dead.push_front({"t": g.time, "name": "%s %s" % [o.fam, k.name]})
		Hearth.remember(g, o, BelowLore.MEM.died % k.name, -26)
		Hearth.like(o, -18)
	g.below.dead = g.below.dead.slice(0, 40)

static func _after(g: Dictionary) -> void:
	var b: Dictionary = g.below
	var r: Dictionary = b.raid
	b.raid = {}
	var all := families(g)
	var lost: int = r.get("lost", 0)
	var dead: int = r.get("dead", 0)
	match r.get("how", "in"):
		"in":
			for o: Dictionary in all:
				Hearth.like(o, 10)
				Hearth.remember(g, o, BelowLore.MEM.in, 10)
			Sim.say(g, "The people of %s have gone down again. They have left the halls cleaner than they found them." % b.name + (" %d of their houses are ashes." % lost if lost else ""), "good" if lost == 0 else "info")
		"hold":
			for o: Dictionary in all:
				Hearth.like(o, 20 if lost == 0 else 10)
				Hearth.remember(g, o, BelowLore.MEM.hold, 20)
			g.fame += 3 if lost == 0 else 1
			_cheer(g, 10 if lost == 0 else 4)
			Sim.say(g, ("Not one house in %s has burnt. Tonight nobody down there will let us pay for anything." if lost == 0 else "%s still stands, though not all of it.") % b.name, "good")
		"shut":
			b.shuts = b.get("shuts", 0) + 1
			b.scorn = g.time
			for o: Dictionary in all:
				Hearth.like(o, -26 if lost else -10)
				Hearth.remember(g, o, BelowLore.MEM.shut, -30)
			g.virtue = clampf(g.virtue - (6 if lost else 2), -100, 100)
			g.fame = maxf(0, g.fame - (4 if lost else 1))
			Sim.say(g, "When the gate was opened again, the people of %s were standing in front of it. They did not come in." % b.name, "bad")
	if r.get("how", "in") != "shut": b.shuts = 0
	if dead: Sim.say(g, "%d people of %s are dead. Their names are being carved into a stone beside the well." % [dead, b.name], "bad")
	if lost >= 2: b.ruin = g.time + int(1.5 * Data.DAY)

# --- matters ---

## What the town would come up about today. Fills `out` and gives it back, or gives {}. See Hearth.about.
static func about(g: Dictionary, k: String, out: Dictionary) -> Dictionary:
	if not on(g) or not Roads.home(g): return {}
	var b: Dictionary = g.below
	if k == "cart":
		if b.state != 0 or g.goal < 8: return {}
		var may: Array = g.folks.homes.filter(func(o: Dictionary) -> bool: return Hearth.town(g, o).known and (o.regard >= 6 and o.seen > 0 or Renown.grade(g) >= 1 and o.regard >= 0))
		if may.is_empty() or not suggest(g).has_area(): return {}
		var o := Hearth._pick(g, may)
		out.home = o.id
		out.town = Hearth.town(g, o).name
		return out
	if b.state != 2 or k == "below_raid": return {}
	var o := speaker(g)
	if o.is_empty(): return {}
	var n := homes(g).size()
	out.home = o.id
	out.town = b.name
	var ours: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not Myself.is_me(d) and not d.downed and d.mission < 0)
	match k:
		"fair": return out if works(g, "temple") and n >= 5 else {}
		"bill":
			if n < 4 or ours.is_empty(): return {}
			out.one = ours.reduce(func(a: Dictionary, d: Dictionary) -> Dictionary: return a if a.loyal <= d.loyal else d).id
			return out
		"flock": return out if n >= 4 and n <= MOST - 4 and room_left(g) >= 2 else {}
		"head":
			var all := families(g)
			if n < 7 or b.head: return {}
			all.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x.regard > y.regard)
			out.home = all[0].id
			out.rival = all.reduce(func(x: Dictionary, y: Dictionary) -> Dictionary: return x if x.purse >= y.purse and x.id != all[0].id or y.id == all[0].id else y, all[1]).id
			return out
		"sick":
			if n < 6 or ours.is_empty() or enough(g, "clinic") == 1 and Rng.chance(g, 0.7): return {}
			out.one = ours.reduce(func(a: Dictionary, d: Dictionary) -> Dictionary: return a if a.skills.heal >= d.skills.heal else d).id
			return out
		"thief": return out if works(g, "watch") and n >= 5 else {}
		"ash":
			var them := homes(g).filter(func(x: Dictionary) -> bool: return x.ash and not family(g, x).is_empty())
			if them.size() < 2: return {}
			out.home = them[0].home
			return out
	return {}

static func heavy(m: String) -> bool: return m in ["cart", "flock", "head", "sick", "ash"]

## What the effects that begin with b_ mean, for the button.
static func fx_text(g: Dictionary, e: Dictionary, k: String, v: Variant) -> String:
	match k:
		"b_found": return "a town begins below our gate"
		"b_raid": return {"in": "rice -%d, and nobody is hurt; the houses are left to them" % feeding(g), "hold": "we fight outside our walls; few houses burn", "shut": "nobody down there is safe, and they will remember it"}[v]
		"b_glad": return "the town is happier" if v > 0 else "the town is not pleased"
		"b_flock": return "%d families move into the town" % v
		"b_head": return "the town is happier" if v == "kind" else "more rent comes in"
		"b_sick": return "some in the town die"
		"b_raise": return "the burnt houses are built again"
		"b_free": return "no rent for %d days" % v
	return ""

static func does(g: Dictionary, e: Dictionary, o: Dictionary, x: Dictionary) -> void:
	var b: Dictionary = g.below
	if x.has("b_found"):
		b.state = 1
		b.first = o.id
		b.at = g.time
		o.seen = maxi(1, o.seen)
	if x.has("b_raid"):
		if not b.raid: b.raid = {"at": g.next_raid, "how": "", "begun": false, "lost": 0, "dead": 0}
		decide(g, x.b_raid)
		# Twice the same answer is an order. Nobody comes up a third time to hear it again.
		if b.get("last", "") == x.b_raid:
			b.stance = x.b_raid
			Sim.say(g, "They have understood, and will not ask again. You can still change your mind on the page of the town.", "info")
		b.last = x.b_raid
	if x.has("b_glad"): _cheer(g, x.b_glad)
	if x.has("b_head"): b.head = {"home": e.home if x.b_head == "kind" else e.rival, "k": x.b_head}
	if x.has("b_free"): b.free = g.time + x.b_free * Data.DAY
	if x.has("b_flock"):
		var near := Hearth._places(g)
		for i in int(x.b_flock):
			if near.is_empty(): break
			var n := Hearth._add(g, Rng.pick(g, near))
			n.purse = 6.0
			n.seen = 1
			n.regard = 22.0
			settle(g, n, true)
	if x.has("b_raise"):
		for y: Dictionary in homes(g):
			var them := family(g, y)
			if y.ash and them:
				_raise(g, y, them, 0)
				Hearth.like(them, 10)
	if x.has("b_sick"):
		var all := families(g)
		for i in int(x.b_sick):
			if all.is_empty(): break
			var h: Dictionary = Rng.pick(g, all)
			var kin := Hearth.at_home(h)
			if kin.is_empty(): continue
			# The very old and the very small.
			kin.sort_custom(func(p: Dictionary, q: Dictionary) -> bool: return absi(Hearth.age(g, p) - 30) > absi(Hearth.age(g, q) - 30))
			h.kin.erase(kin[0])
			b.dead.push_front({"t": g.time, "name": "%s %s" % [h.fam, kin[0].name]})
			Hearth.remember(g, h, "%s died of the sickness" % kin[0].name, -14)

# --- who walks about in the lanes: only for the eye, nobody keeps account of it ---

const WALKS := 110  ## steps of time one walk and one look round take together
static var _ways := {}

## [{id, home, pos, moving, look, said}]
static func strollers(g: Dictionary) -> Array:
	var out := []
	if not here(g) or g.enemies or g.raid_warned and g.next_raid - g.time < 3 * Data.HOUR or g.below.raid.get("begun", false): return out
	var all := homes(g).filter(func(x: Dictionary) -> bool: return built(g, x))
	if all.is_empty(): return out
	var h := Brain.hour(g)
	var n := mini(14, all.size() if h >= 7 and h < 19 else (all.size() / 3 if h >= 5 and h < 22 else int(works(g, "watch"))))
	if _ways.size() > 400: _ways.clear()
	for i in n:
		var t: float = g.time + i * 41
		var turn := floori(t / WALKS)
		var key := [g.seed, i, turn, g.below.n, g.edit_n]
		if not _ways.has(key):
			var a: Dictionary = all[(i * 7 + turn * 3) % all.size()]
			var goals: Array = g.below.houses.filter(func(x: Dictionary) -> bool: return x.id != a.id and built(g, x))
			var to: Dictionary = goals[absi(hash([i, turn])) % goals.size()] if goals else a
			var from := door(g, a)
			_ways[key] = [a.home, [from] + World.path(g, Vector2(from), door(g, to))]
		var w: Array = _ways[key]
		var o := Hearth.home(g, w[0])
		if o.is_empty() or w[1].is_empty(): continue
		var far := fposmod(t, WALKS) * 0.17
		var k := mini(int(far), w[1].size() - 1)
		var p := Vector2(w[1][k])
		var moving: bool = k < w[1].size() - 1
		if moving: p = p.lerp(Vector2(w[1][k + 1]), far - k)
		out.append({"id": 9000000 + i, "home": w[0], "person": Hearth.shows(o), "pos": p, "moving": moving, "turn": turn})
	return out

static func door(g: Dictionary, x: Dictionary) -> Vector2i:
	for p: Vector2i in [Vector2i(x.x, x.y + 2), Vector2i(x.x + 1, x.y + 2), Vector2i(x.x + 2, x.y + 1), Vector2i(x.x - 1, x.y + 1), Vector2i(x.x, x.y - 1)]: if g.floors.has(p) and World.reachable(g, p.x, p.y): return p
	return Vector2i(x.x, x.y + 2)

## What one hears in passing.
static func says(g: Dictionary, seed_: int) -> String:
	var h := Brain.hour(g)
	var pool := "night" if h < 5 or h >= 21 else ("ash" if homes(g).any(func(x: Dictionary) -> bool: return x.ash) and seed_ % 2 else ("glad" if glad(g) >= 65 and seed_ % 3 else ("sour" if glad(g) < 42 and seed_ % 3 else "day")))
	return BelowLore.SAID[pool][absi(hash(seed_)) % BelowLore.SAID[pool].size()]

static func rename(g: Dictionary) -> void: g.below.name = BelowLore.NAMES[(BelowLore.NAMES.find(g.below.name) + 1) % BelowLore.NAMES.size()]
