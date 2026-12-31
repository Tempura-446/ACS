class_name Roam
## Walking the world 云游天下. The master takes up to four people out of the gate and goes from place to place on foot.
## On the road the valley lives on under a deputy, who answers ordinary questions and writes letters. In a place the clock
## of home stands still, as it does in a war, and the hours spent there are added to the next road.

const PARTY := 4
const PACK := 2  ## rice for one person's share of a camp
const MOST := 8  ## camps' worth of food a party can carry
const AGAIN := 9  ## days before there is something new to find in a place
const PACE := 0.27
## What can be found. [name, sign, how near one must be to see it]. 0 is as far as the eye reaches.
const THINGS := {
	"way": ["The road", "路", 99], "herb": ["Something growing", "药", 0], "ore": ["A glint in the rock", "矿", 0], "chest": ["An old box", "匣", 0], "cave": ["A cave dwelling", "洞", 4],
	"traveller": ["A traveller", "客", 0], "hermit": ["Somebody", "人", 0], "shrine": ["A wayside shrine", "庙", 0], "den": ["A den", "兽", 0], "spring": ["A warm spring", "泉", 0],
	"stele": ["A stone with writing", "碑", 0], "grave": ["Somebody unburied", "冢", 5], "lost": ["Somebody sitting on a stone", "寻", 0],
	"keeper": ["A shopkeeper", "商", 99], "sale": ["The auction hall", "拍", 99], "board": ["The job board", "榜", 99], "folk": ["Somebody from here", "民", 99],
	"jade": ["Sky jade", "玉", 0], "risen": ["Somebody who rose", "仙", 0], "warden": ["The keeper of the stair", "关", 0], "throne": ["An empty throne", "座", 0], "trove": ["The sky market", "市", 99],
}
## Beasts by the ground they live on.
const WILD := {"wood": ["Ash wolf", "Stone boar"], "bamboo": ["Mist lynx"], "ruin": ["Ash wolf", "Sword shade"], "gorge": ["Stone boar"], "pass": ["Mist lynx", "Ash wolf"], "mist": ["Star lynx"], "wayside": ["Ash wolf", "Mist lynx"], "town": ["Ash wolf"],
	"cloud": ["Mist lynx", "Star lynx"], "peach": ["Mist lynx", "Stone boar"], "star": ["Star lynx", "Ash wolf"], "court": ["Sword shade"], "void": ["Sword shade", "Star lynx"]}
const EL := {"Ash wolf": "fire", "Stone boar": "earth", "Mist lynx": "wood", "Sword shade": "metal", "Star lynx": "water"}

static func fresh(g: Dictionary) -> void:
	for k: Array in [["roam", {}], ["lands", {}], ["walks", 0], ["hermits", []]]: if not g.has(k[0]): g[k[0]] = k[1]

## Is a party of ours walking the world?
static func on(g: Dictionary) -> bool:
	return not g.get("roam", {}).is_empty()

## Are they in a place, with the ground of it under their feet?
static func here(g: Dictionary) -> bool:
	return g.away.get("roam", false)

static func walking(g: Dictionary) -> bool:
	return here(g) and g.roam.fight.is_empty()

static func trip(g: Dictionary) -> Dictionary:
	return Region.trip(g, g.roam.trip) if on(g) else {}

static func party(g: Dictionary) -> Array:
	return g.disciples if here(g) else trip(g).get("party", [])

static func place(g: Dictionary) -> Dictionary:
	return Region.site(g, g.roam.site)

static func biome(g: Dictionary) -> String:
	return "wayside" if g.roam.site < 0 else Lands.biome(place(g))

## What is left to eat, in words.
static func food(n: int) -> String:
	return "No food left" if n < 1 else ("Food for one camp" if n == 1 else "Food for %d camps" % n)

static func name_at(g: Dictionary, id: int) -> String:
	if id < 0: return "Home"
	var s := Region.site(g, id)
	return s.name if s.known else "a place lost in mist"

## The one who walks in front.
static func lead(g: Dictionary) -> Dictionary:
	for u: Dictionary in g.guests: if u.stage == "lead": return u
	return {}

# --- the sack ---

## What a journey can pay with: what it carries, never what lies at home.
static func bag(g: Dictionary, t: Dictionary) -> Dictionary:
	return t.loot if t.get("aim", "") == "roam" else g.stock

static func purse(g: Dictionary) -> int:
	return int(trip(g).loot.get("spirit", 0))

static func gain(g: Dictionary, res: String, n: int) -> void:
	var l: Dictionary = trip(g).loot
	l[res] = maxi(0, l.get(res, 0) + n)

static func pay(g: Dictionary, n: int) -> bool:
	if purse(g) < n: return false
	gain(g, "spirit", -n)
	return true

static func keep(g: Dictionary, it: Dictionary, who := {}) -> void:
	var d: Dictionary = who if who else Rng.pick(g, party(g))
	trip(g).finds.append([d.id, it])

static func _herb(g: Dictionary, great: float) -> String:
	var k := Furnace.herb(g, great, 0.0 if biome(g) == "pass" else INF)
	var t := trip(g)
	t.simples = t.get("simples", []) + [k]
	return Furnace.SIMPLES[k].name

# --- setting out ---

static func deputies(g: Dictionary, ids: Array) -> Array:
	var out: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return not ids.has(d.id) and not d.downed)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.rank * 100 + a.loyal + Stats.edge(a, "will") * 5 > b.rank * 100 + b.loyal + Stats.edge(b, "will") * 5)
	return out

static func pack_cost(n: int, packs: int) -> int:
	return n * packs * PACK

static func problem(g: Dictionary, ids: Array, packs := 0, stones := 0) -> String:
	if not Region.open(g) or g.goal < 4: return "Reach the fifth goal first"
	if on(g): return "You are already on the road"
	if Myself.here(g).is_empty(): return "You are not at home"
	if Region.can_go(Myself.here(g)): return "You are not fit to travel yourself"
	if ids.is_empty(): return "Choose who walks with you"
	if ids.size() > PARTY: return "Four at most"
	if g.enemies: return "The valley is under attack"
	if g.trib or g.bout or g.event: return "Something else needs you first"
	for id: int in ids:
		var d := Person.find(g, id)
		if d.is_empty() or Region.can_go(d): return "Someone is not fit to travel"
	if deputies(g, ids).is_empty(): return "Someone must look after the valley"
	if pack_cost(ids.size(), packs) > g.stock.rice: return "Not enough rice to pack"
	if stones > g.stock.spirit: return "Not enough spirit stones"
	return ""

static func set_out(g: Dictionary, ids: Array, to: int, packs: int, stones: int, deputy := -1, cart := false) -> bool:
	if Region.site(g, to).is_empty() or problem(g, ids, packs, stones): return false
	var them := deputies(g, ids)
	var stays: Dictionary = them[0]
	for d: Dictionary in them: if d.id == deputy: stays = d
	var who := []
	for id: int in ids:
		var d := Person.find(g, id)
		d.task = {}
		d.roamed = g.time
		who.append(d)
		g.disciples.erase(d)
		Lives.kept(g, d, "journey")
	var with := Region.names(who)
	var cost := pack_cost(who.size(), packs)
	if Myself.shut(g): Myself.open_doors(g)
	var me := Myself.here(g)
	if me and not who.has(me):
		me.task = {}
		who.append(me)
		g.disciples.erase(me)
	g.stock.rice -= cost
	g.stock.spirit -= stones
	var t := {"id": g.next_id, "party": who, "site": to, "stage": "roam", "start": g.time, "at": g.time, "loot": {"spirit": stones}, "finds": [], "road": false, "aim": "roam", "own": false, "well": true, "cargo": {}, "taking": 0.0}
	g.next_id += 1
	g.region.trips.append(t)
	g.roam = {"trip": t.id, "deputy": stays.id, "site": -1, "from": -1, "next": to, "packs": packs, "letters": [], "want": -1, "go": -99, "fight": {}, "camped": -9999, "stirred": 0, "tick": 0, "since": g.time, "seen": 0, "lost": 0}
	if cart:
		var goods := Market.cargo(g, Region.site(g, to), who.size())
		for k: String in goods:
			g.stock[k] -= goods[k]
			t.loot[k] = goods[k]
	_road(g, t, -1, to, 0)
	Sim.say(g, "You walk out of the gate with %s. %s looks after the valley." % [with, stays.name], "good", stays.id)
	return true

## One stretch of road. `spent`: the hours the last place took, which the valley still has to live through.
static func _road(g: Dictionary, t: Dictionary, from: int, to: int, spent: int) -> void:
	var r: Dictionary = g.roam
	r.from = from
	r.next = to
	r.site = from
	# The master walks with a carriage only if one is free; whoever can fly does.
	t.ride = Travel.best(g, t.party) if to >= 0 or not t.has("ride") else t.ride
	var hours := Travel.hours(Lands.hours(g, from, to), t.ride)
	if t.party.any(func(d: Dictionary) -> bool: return Relics.has(d, "shadow")): hours = maxi(3, hours / 2)
	t.start = g.time
	t.at = g.time + hours * Data.HOUR + spent
	t.site = to if to >= 0 else maxi(from, 0)
	t.road = to >= 0 and not Upper.is_place(maxi(from, to)) and Rng.chance(g, 0.62)
	t.stage = "roam" if to >= 0 else "back"
	if hours < 10: return
	if r.packs > 0:
		r.packs -= 1
		return
	for d: Dictionary in t.party:
		d.hp = maxf(8, d.hp * 0.85)
		Person.feel(g, d, "Hungry on the road", -7, 2)

static func hours_left(g: Dictionary) -> int:
	return maxi(0, ceili((trip(g).at - g.time) / float(Data.HOUR)))

## Called every hour while they are between two places.
static func hourly(g: Dictionary, t: Dictionary) -> void:
	if not on(g):
		t.stage = "back"
		return
	if t.party.is_empty(): return _nobody(g, t)
	if g.event or g.trib or g.bout or g.enemies or War.on(g): return
	if t.road and g.time > (t.start + t.at) / 2:
		t.road = false
		if Rng.chance(g, 0.42): _ambush_road(g, t)
		else: Region._story(g, t, Region.site(g, t.site), "road")
		return
	if g.time >= t.at: enter(g, g.roam.next)

static func _ambush_road(g: Dictionary, t: Dictionary) -> void:
	g.roam.site = -1
	_stand_on(g, t, Lands.wayside(g), Vector2(19, 22))
	var men := Rng.chance(g, 0.5)
	Sim.say(g, "Men with sticks and one good sword step out of the ditch." if men else "Something has followed us since the last bend.", "bad")
	_brawl(g, "Bandit" if men else Rng.pick(g, WILD.wayside), Rng.i(g, 3, 4), clampf(risk(g, g.roam.next) * 0.9, 0.4, 1.0), Vector2(27, 22), {"why": "road"})

## Straight home from the middle of a road.
static func turn_back(g: Dictionary) -> bool:
	if not on(g) or here(g) or trip(g).stage != "roam": return false
	var t := trip(g)
	_road(g, t, g.roam.next, -1, 0)
	Sim.say(g, "You turn for home.", "info")
	return true

# --- arriving ---

static func _stand_on(g: Dictionary, t: Dictionary, land: Dictionary, at: Vector2) -> void:
	var who: Array = t.party
	t.party = []
	var kept := War.aside(g, who, land, "", {"trip": t.id, "way": "roam", "roam": true})
	g.merge({"raiding": false, "band": {}, "raid_kind": "beast"}, true)
	g.battle.foe = {}
	kept.stand = at
	kept.camp = at
	g.roam.merge({"want": -1, "go": -99, "fight": {}, "stirred": 0, "tick": 0}, true)
	g.guests.append({"id": g.next_id, "person": Master.face(g), "title": g.me.name, "pos": at, "path": [], "stage": "lead", "event": {}, "cool": 0})
	g.next_id += 1
	for i in who.size(): who[i].merge({"pos": _by(g, at + Vector2(0.8 + i * 0.5, -0.8 + i % 2 * 1.4), at), "task": {}, "cool": 0, "downed": false}, true)

static func _by(g: Dictionary, p: Vector2, or_: Vector2) -> Vector2:
	var q := Vector2i(p.round())
	return Vector2(q) if World.reachable(g, q.x, q.y) else or_

static func enter(g: Dictionary, id: int) -> void:
	var r: Dictionary = g.roam
	var t := trip(g)
	var s := Region.site(g, id)
	var known: bool = s.known
	s.known = true
	s.visits += 1
	r.site = id
	Trade.see(g, s)
	var ways := Lands.exits(g, id)
	var land := Lands.ground(g, id)
	var door: Vector2i = ways.get(r.from, ways.values()[0])
	var mid := Vector2(land.w / 2.0, land.h / 2.0)
	# A few steps in, clear of the signpost.
	var at := Vector2(door)
	for k in 5:
		var p := Vector2i(Vector2(door).move_toward(mid, k).round())
		if World.reachable(land, p.x, p.y): at = Vector2(p)
	var store := _things(g, s, land, ways, at)
	# Whatever is there stands clear of the trees.
	var spots := {}
	for x: Dictionary in store.things:
		if not x.done: for dx in range(-1, 2): for dy in range(-1, 2): spots[Vector2i(x.x + dx, x.y + dy)] = true
	land.nodes = land.nodes.filter(func(n: Dictionary) -> bool: return not spots.has(Vector2i(n.x, n.y)) and Vector2(n.x, n.y).distance_to(at) > 2)
	_stand_on(g, t, land, at)
	for x: Dictionary in store.things: if x.seen: _show(g, x)
	Town.people(g, s)
	if not known: Sim.say(g, "You found %s." % s.name, "good")
	Sim.say(g, "%s. %s" % [s.name, _mood(g, s)], "info")
	Town.arrive(g, s)

const AIR := {"wood": "The trees stand so close that the path has to ask its way.", "bamboo": "Bamboo on every side, moving like water.", "ruin": "Grass has moved in, and the roofs have moved out.", "gorge": "Every step comes back from the other wall.",
	"pass": "Snow, and somebody else's footprints in it.", "mist": "The far shore comes and goes.", "town": "Smoke, dogs, and somebody shouting the price of cabbages.",
	"cloud": "Under the railing there is nothing but white, and it is moving.", "peach": "Every tree is in flower, and none of the flowers falls.", "star": "The ground is warm, and rings when one steps on it.", "court": "Steps, gates, more steps. Everything has been swept, and nobody is there.", "void": "Here the sky is under our feet as well."}

static func _mood(g: Dictionary, s: Dictionary) -> String:
	if s.get("role", "") == "city": return "White walls, white steps, and somebody shouting the price of peaches."
	return AIR.get(biome(g), "")

## What there is in a place. Boxes stay open and graves stay filled; herbs, beasts and travellers come again.
static func _things(g: Dictionary, s: Dictionary, land: Dictionary, ways: Dictionary, at: Vector2) -> Dictionary:
	var key := str(s.id)
	if not g.lands.has(key): g.lands[key] = {"at": -9999, "things": []}
	var store: Dictionary = g.lands[key]
	# Another sect on the peak, or a new hall: the doors are elsewhere now. Roads can be new as well, where the world has grown.
	var now := Lands.look(g, s)
	if now and store.get("look", "") != now:
		store.things = store.things.filter(func(x: Dictionary) -> bool: return x.k not in ["way", "keeper", "sale", "board"])
		store.look = now
	var led: Array = store.things.filter(func(x: Dictionary) -> bool: return x.k == "way").map(func(x: Dictionary) -> int: return int(x.to))
	if led and (led.size() != ways.size() or not led.all(func(to: int) -> bool: return ways.has(to))):
		store.things = store.things.filter(func(x: Dictionary) -> bool: return x.k != "way")
		for to: int in ways: _put(g, store, "way", ways[to], {"to": to, "seen": true})
	if not store.things.any(func(x: Dictionary) -> bool: return x.k == "way"):
		for to: int in ways: _put(g, store, "way", ways[to], {"to": to, "seen": true})
		Town.stalls(g, store, s, land)
	if g.time - store.at >= AGAIN * Data.DAY and Lands.biome(s) != "town":
		store.at = g.time
		store.things = store.things.filter(func(x: Dictionary) -> bool: return x.k in ["way", "stele", "shrine", "spring", "lost", "warden", "throne", "trove"] or x.k == "cave" and not x.done or x.has("job"))
		for x: Dictionary in store.things: if x.k in ["shrine", "spring"]: x.done = false
		var stock: Dictionary = Upper.stock(g, s) if Upper.is_place(s.id) else Lands.BIOMES[Lands.biome(s)].stock
		for k: String in stock:
			var want := int(stock[k]) + int(Rng.chance(g, fposmod(stock[k], 1.0)))
			want -= store.things.filter(func(x: Dictionary) -> bool: return x.k == k and not x.has("job")).size()
			for i in want: _drop(g, store, land, k, at)
	for h: Dictionary in g.hermits:
		if h.site != s.id or h.state == "gone" or h.at > g.time: continue
		if not store.things.any(func(x: Dictionary) -> bool: return x.k == "hermit"): _drop(g, store, land, "hermit", at)
		for x: Dictionary in store.things: if x.k == "hermit": x.done = false
	if Upper.is_place(s.id): Upper.things(g, store, s, land, at)
	Town.errands(g, store, s, land, at)
	return store

static func _put(g: Dictionary, store: Dictionary, k: String, at: Vector2i, more := {}) -> Dictionary:
	var x := {"id": g.next_id, "k": k, "x": at.x, "y": at.y, "seen": false, "done": false}
	x.merge(more, true)
	g.next_id += 1
	store.things.append(x)
	return x

static func _drop(g: Dictionary, store: Dictionary, land: Dictionary, k: String, from: Vector2, more := {}) -> Dictionary:
	var taken: Array = store.things.map(func(x: Dictionary) -> Vector2i: return Vector2i(x.x, x.y))
	var p := Lands.clearing(g, land, from, 8 if k in ["den", "cave", "hermit", "lost"] else 5, 60, taken)
	if p.x < 0: return {}
	return _put(g, store, k, p, more)

static func things(g: Dictionary) -> Array:
	return g.lands.get(str(g.roam.site), {}).get("things", []) if on(g) and g.roam.site >= 0 else []

static func thing(g: Dictionary, id: int) -> Dictionary:
	for x: Dictionary in things(g): if x.id == id: return x
	return {}

## People among the things are drawn like everybody else.
static func _show(g: Dictionary, x: Dictionary) -> void:
	x.seen = true
	if x.done or g.guests.any(func(u: Dictionary) -> bool: return u.get("thing", -1) == x.id): return
	var title := ""
	var face := {}
	if x.k in ["traveller", "lost"]:
		if not x.has("look"): x.look = Rng.i(g, 0, 9999)
		face = {"look": x.look, "law": "", "stage": 0, "mood": 60, "scars": [], "focus": "balanced"}
		title = "A traveller" if x.k == "traveller" else "Lost"
	elif x.k == "hermit":
		var h := hermit(g, g.roam.site)
		if h.is_empty(): return
		face = h.person
		title = h.name if h.trust else HERMITS[h.kind].seems
	elif x.k in ["keeper", "sale"]:
		var p := Town.keeper(g, g.roam.site, x.role)
		if p.is_empty(): return
		face = p.person
		title = p.person.name.get_slice(" ", 1)
	elif x.k in Upper.THINGS:
		var who := Upper.face(g, x)
		if who.is_empty(): return
		face = who[0]
		title = who[1]
	if face.is_empty(): return
	g.guests.append({"id": g.next_id, "person": face, "title": title, "pos": Vector2(x.x, x.y), "path": [], "stage": "stand", "event": {}, "cool": 0, "thing": x.id})
	g.next_id += 1

static func _gone(g: Dictionary, x: Dictionary) -> void:
	x.done = true
	g.guests = g.guests.filter(func(u: Dictionary) -> bool: return u.get("thing", -1) != x.id)

# --- walking ---

static func dark(g: Dictionary) -> bool:
	var h := Brain.hour(g)
	return h >= 21 or h < 5

static func sight(g: Dictionary) -> float:
	return (4.5 if dark(g) else 7.5) + clampf(_best(g, func(d: Dictionary) -> float: return Stats.edge(d, "sense"))[1] * 0.2, 0, 3)

## [who, how much], for whoever is best at something and on their feet.
static func _best(g: Dictionary, fn: Callable) -> Array:
	var out := [{}, -999.0]
	for d: Dictionary in party(g):
		var v: float = fn.call(d)
		if out[0].is_empty() or v > out[1]: out = [d, v]
	return out

## Go there.
static func go(g: Dictionary, to: Vector2i) -> bool:
	if not walking(g): return false
	var l := lead(g)
	g.roam.want = -1
	g.roam.go = -99
	return _walk_to(g, l, to)

static func _walk_to(g: Dictionary, l: Dictionary, to: Vector2i) -> bool:
	var best := Vector2i(-1, -1)
	for r in 4:
		for dx in range(-r, r + 1): for dy in range(-r, r + 1):
			var p := to + Vector2i(dx, dy)
			if maxi(absi(dx), absi(dy)) == r and World.reachable(g, p.x, p.y) and (best.x < 0 or p.distance_squared_to(to) < best.distance_squared_to(to)): best = p
		if best.x >= 0: break
	if best.x < 0: return false
	l.path = World.path(g, l.pos, best)
	return true

## Go to something, and see what it is.
static func touch(g: Dictionary, id: int) -> bool:
	if not walking(g): return false
	var x := thing(g, id)
	if x.is_empty() or x.done: return false
	var ok := _walk_to(g, lead(g), Vector2i(x.x, x.y))
	g.roam.want = id if ok else -1
	return ok

## To the road that leads to a neighbour, or straight home from wherever they stand.
static func leave_for(g: Dictionary, to: int) -> bool:
	for x: Dictionary in things(g):
		if x.k == "way" and x.to == to:
			var ok := touch(g, x.id)
			g.roam.go = to
			return ok
	if to != -1 or not walking(g): return false
	depart(g, -1)
	return true

static func step(g: Dictionary) -> void:
	var r: Dictionary = g.roam
	var l := lead(g)
	r.tick += 1
	var busy: bool = not l.path.is_empty()
	if busy: _pace(g, l, PACE)
	var n := 0
	for d: Dictionary in g.disciples:
		n += 1
		if Myself.is_me(d):
			# The one in front is the master.
			d.pos = l.pos
			d.task = {}
			continue
		if d.downed: continue
		var far: float = d.pos.distance_to(l.pos)
		if far > 1.1 + n * 0.55 and (d.task.is_empty() or r.tick % 6 == n % 6):
			d.task = {"kind": "wander", "pos": Vector2i(l.pos.round()), "left": 1, "path": World.path(g, d.pos, Vector2i(l.pos.round())), "room": -1}
			if d.task.path.size() > 1: d.task.path.resize(d.task.path.size() - 1)
		if d.task:
			var was: Vector2 = d.pos
			if d.task.path: d.pos = d.pos.move_toward(Vector2(d.task.path[0]), PACE * 1.12 * World.pace(g, d.pos))
			if d.task.path and d.pos.distance_to(Vector2(d.task.path[0])) < 0.01: d.task.path.pop_front()
			if d.task.path.is_empty() or far < 0.9 + n * 0.45: d.task = {}
			busy = busy or was != d.pos
	for u: Dictionary in g.guests:
		if u.stage != "folk": continue
		if u.path: _pace(g, u, 0.09)
		elif (r.tick + u.id * 37) % 160 == 0: u.path = World.path(g, u.pos, Vector2i(Vector2(18, 17) + Vector2.from_angle(Rng.f(g) * TAU) * Rng.between(g, 3, 10))).slice(0, 14)
	# Nobody walks, nothing is wanted: then no time goes by either.
	if busy:
		# Three steps on foot to one of the valley's: a place is crossed in two or three hours.
		if r.tick % 3 == 0: g.time += 1
		for d: Dictionary in g.disciples: d.hp = minf(Person.max_hp(d), d.hp + 0.012)
		_look(g, l)
		if walking(g) and not g.event: _prowl(g, l)
	if not walking(g) or g.event: return
	if r.want >= 0 and l.path.is_empty():
		var x := thing(g, r.want)
		r.want = -1
		if x and not x.done and l.pos.distance_to(Vector2(x.x, x.y)) < 3.2: meet(g, x)

static func _pace(g: Dictionary, u: Dictionary, by: float) -> void:
	u.pos = u.pos.move_toward(Vector2(u.path[0]), by * World.pace(g, u.pos))
	if u.pos.distance_to(Vector2(u.path[0])) < 0.01: u.path.pop_front()

static func _look(g: Dictionary, l: Dictionary) -> void:
	if g.roam.tick % 4: return
	var far := sight(g)
	for x: Dictionary in things(g):
		if x.seen or x.done: continue
		var own: int = THINGS[x.k][2]
		if x.get("told", false): own = 0
		if l.pos.distance_to(Vector2(x.x, x.y)) > (far if own == 0 else minf(own, far)): continue
		_show(g, x)
		g.fx.append({"kind": "float", "pos": Vector2(x.x, x.y), "text": THINGS[x.k][0]})

## Off the road, at night most of all, something may find them first. Once in a place, and never in town.
static func _prowl(g: Dictionary, l: Dictionary) -> void:
	if g.roam.tick % 60 or g.roam.stirred or biome(g) == "town" or g.floors.has(Vector2i(l.pos.round())): return
	if not Rng.chance(g, 0.09 if dark(g) else 0.035): return
	g.roam.stirred = 1
	Sim.say(g, "Something has been walking beside us for a while. Now it stops.", "bad")
	_brawl(g, Rng.pick(g, WILD[biome(g)]), Rng.i(g, 2, 3), risk(g, g.roam.site) * 0.75, l.pos + Vector2(4, 0), {"why": "prowl"})

## A quiet moment with closed eyes. Says which way the nearest thing lies that nobody has seen yet. It takes an hour.
static func sense(g: Dictionary) -> String:
	if not walking(g) or g.event: return ""
	g.time += Data.HOUR
	var l := lead(g)
	var best := {}
	for x: Dictionary in things(g):
		if x.seen or x.done: continue
		if best.is_empty() or l.pos.distance_to(Vector2(x.x, x.y)) < l.pos.distance_to(Vector2(best.x, best.y)): best = x
	var who: Dictionary = _best(g, func(d: Dictionary) -> float: return d.skills.qisense + Stats.of(d, "sense"))[0]
	Person.learn(who, "qisense", 0.6)
	if best.is_empty(): return "%s listens for a long time. There is nothing here that we have not seen." % Lives.short(who)
	best.told = true
	var step_: Vector2 = Vector2(best.x, best.y) - l.pos
	return "%s feels something to the %s, about %d steps from here." % [Lives.short(who), Lands.compass(step_), roundi(step_.length())]

# --- fights ---

## How hard a place is for this party: 1 is an even fight.
static func risk(g: Dictionary, id: int) -> float:
	if Upper.is_place(id): return Upper.risk(g, id)
	var s := Region.site(g, id)
	var hard: float = s.danger if s else 30.0
	if s.get("kind", "") == "seat": hard = 40.0
	return clampf(hard * [0.9, 1.05, 1.15][g.hard] / maxf(1, Region.might(party(g))), 0.42, 1.2)

static func fit(g: Dictionary) -> float:
	var p := party(g)
	return p.reduce(func(v: float, d: Dictionary) -> float: return v + (0.0 if d.downed else d.hp / Person.max_hp(d)), 0.0) / maxi(1, p.size())

static func odds_text(g: Dictionary, much: float) -> String:
	var v := (0.35 + 0.65 * fit(g)) / much
	return "We are far stronger" if v > 1.6 else ("We have the edge" if v > 1.15 else ("An even fight" if v > 0.9 else ("They have the edge" if v > 0.68 else "Far too strong for us")))

static func _brawl(g: Dictionary, kind: String, n: int, much: float, at: Vector2, what: Dictionary) -> void:
	var r: Dictionary = g.roam
	r.fight = what
	r.want = -1
	g.event = {}
	var l := lead(g)
	l.path = []
	var a: Dictionary = g.away
	a.stand = l.pos
	a.camp = l.pos
	a.idle = 0
	g.merge({"raiding": true, "raid_kind": "beast", "raid_sect": "", "raid_ends": g.time + War.LAST, "enemies": [], "band": {"kind": "war", "seen": true, "next": 0, "waves": 0}}, true)
	for d: Dictionary in g.disciples:
		d.task = {}
		d.cool = 0
	Battle.begin(g)
	Combat._brace(g)
	var f := Combat.strength(g)
	var all: float = Realm.worth(g, f) * much * Realm.weight[g.hard]
	var man := kind == "Bandit"
	for i in n:
		# The first of three is the one the others follow.
		var part := (0.4 if i == 0 else 0.6 / (n - 1)) if n > 2 else 1.0 / n
		var p := Vector2i(-1, -1)
		for k in 40:
			var q := Vector2i((at + Vector2.from_angle(Rng.f(g) * TAU) * Rng.between(g, 0, 2.5 + k * 0.1)).round())
			if World.reachable(g, q.x, q.y) and Vector2(q).distance_to(l.pos) > 2.5:
				p = q
				break
		if p.x < 0: p = Vector2i(l.pos.round())
		var e := {"id": g.next_id, "kind": kind, "el": "" if man else EL[kind], "pos": Vector2(p), "hp": all * part * f[0], "max_hp": all * part * f[0], "atk": all * part * f[1] * (0.95 if i == 0 else 1.0), "human": man, "path": [], "cool": 0, "aim": "people", "loot": {}, "item": {}}
		if i == 0 and n > 2: e.merge({"size": 1.35, "name": "Bandit chief" if man else "The old one"})
		if Upper.here(g): e.merge({"name": "The keeper of the stair" if what.why == "warden" and i == 0 else Upper.BEASTS[kind], "sky": true}, true)
		g.next_id += 1
		g.enemies.append(e)

## The end of a fight on the road, told by War, whose rules it follows.
static func fought(g: Dictionary, won: bool, why: String) -> void:
	var r: Dictionary = g.roam
	var what: Dictionary = r.fight
	r.fight = {}
	Combat._over(g)
	Battle.over(g, won)
	g.battle.unseen = false
	g.merge({"raiding": false, "enemies": [], "band": {}}, true)
	if g.disciples.is_empty(): return _nobody(g, trip(g))
	for d: Dictionary in g.disciples:
		d.task = {}
		if d.downed: d.hp = maxf(d.hp, Person.max_hp(d) * 0.18)
		d.downed = false
		Mind.remember(g, d, "battle", "We fought side by side on the road", 5 if won else -4)
		for o: Dictionary in g.disciples: if o.id > d.id: Person.change_bond(g, d, o, 4)
	if not won: return _beaten(g, why)
	var x := thing(g, what.get("thing", -1))
	match what.why:
		"road":
			gain(g, "spirit", Rng.i(g, 1, 3))
			Sim.say(g, "The road is quiet again. They had more in their pockets than one would think.", "good")
		"prowl":
			gain(g, "hide", 2)
			Sim.say(g, "It will not follow anyone again.", "good")
		"den":
			_gone(g, x)
			_spoils(g, x)
		"cave":
			Sim.say(g, "What slept in the cave does not get up again.", "good")
			g.event = {"id": "roam", "mode": "cave", "thing": x.id, "depth": what.depth, "hand": -1}
		"camp": Sim.say(g, "The fire is still burning. Nobody sleeps much more that night.", "good")
	if Upper.here(g): Upper.won(g, what, x)
	if r.site < 0: _go_on(g)

static func _spoils(g: Dictionary, x: Dictionary) -> void:
	var t := trip(g)
	var el: String = EL[x.beast]
	gain(g, "hide", Rng.i(g, 3, 5))
	t.cores = t.get("cores", []) + [el]
	var more := ""
	if Rng.chance(g, 0.3) and not t.get("egg", ""):
		t.egg = el
		more = " There is an egg in the straw, and it is warm."
	Sim.say(g, "The den is empty now. We take hides, and a core that still glows.%s" % more, "good")
	Town.hunted(g, x)

## Robbed and left. Someone always finds them in the end.
static func _beaten(g: Dictionary, why: String) -> void:
	var r: Dictionary = g.roam
	var t := trip(g)
	var fled := why == "We called the retreat"
	r.lost += 1
	for k: String in t.loot: t.loot[k] = int(t.loot[k] * (0.8 if fled else 0.5))
	if t.get("jade", 0): t.jade = int(t.jade * (0.8 if fled else 0.5))
	if not fled: t.finds = t.finds.slice(0, t.finds.size() / 2)
	for d: Dictionary in g.disciples:
		d.hp = clampf(d.hp, Person.max_hp(d) * 0.18, Person.max_hp(d) * (0.8 if fled else 0.3))
	g.time += (2 if fled else 8) * Data.HOUR
	Sim.say(g, "You get everyone away. Some of the load is still lying where it fell." if fled else "When you wake up, half of the load is gone and somebody has put a blanket over you.", "bad")
	if r.site < 0: return _go_on(g)
	# Back at the gate they came in by.
	var at: Vector2 = Vector2(Lands.exits(g, r.site).values()[0]).move_toward(Vector2(g.w / 2.0, g.h / 2.0), 1.5).round()
	lead(g).pos = at
	for i in g.disciples.size(): g.disciples[i].pos = _by(g, at + Vector2(0.8 + i * 0.5, -0.8 + i % 2 * 1.4), at)

## After a fight beside the road the same road goes on.
static func _go_on(g: Dictionary) -> void:
	var r: Dictionary = g.roam
	var t := trip(g)
	var spent: int = g.time - g.away.time
	t.party = War.restore(g)
	r.site = r.from
	t.at += spent

static func _nobody(g: Dictionary, t: Dictionary) -> void:
	if here(g): War.restore(g)
	g.region.trips.erase(t)
	g.roam = {}
	Sim.say(g, "You came home alone, and did not speak for a day.", "bad")

# --- camp ---

const FIRE := ["Somebody sings a song with eleven verses. Everybody knows the last one.", "They count falling stars, and argue about the seventh.", "Nobody can cook, and everybody has advice.", "Someone tells the story of how they came to the mountain. It is not the story they told last time.",
	"They talk about what they would do if they were not cultivators. Three of them would open a noodle shop.", "It rains a little. They move closer to the fire, and nobody mentions it.", "Two of them stay up over a game of stones scratched into the dirt.", "Someone mends everyone's boots without being asked."]

static func camp_problem(g: Dictionary) -> String:
	if not walking(g) or g.event: return "Not now"
	if biome(g) == "town": return "There is an inn"
	if g.time - g.roam.camped < 8 * Data.HOUR: return "We have only just slept"
	return ""

## Chance in percent that the night is not a quiet one.
static func night_risk(g: Dictionary) -> int:
	return clampi(roundi(20 + risk(g, g.roam.site) * 12 - _best(g, func(d: Dictionary) -> float: return Stats.edge(d, "sense"))[1] * 1.6), 4, 45)

static func camp(g: Dictionary) -> bool:
	if camp_problem(g): return false
	var r: Dictionary = g.roam
	var fed: bool = r.packs > 0
	r.camped = g.time
	if fed: r.packs -= 1
	g.time += 6 * Data.HOUR
	for d: Dictionary in g.disciples:
		d.hp = minf(Person.max_hp(d), d.hp + Person.max_hp(d) * (0.55 if fed else 0.25))
		d.rest = 90.0
		d.food = 90.0 if fed else 45.0
		Cultivation.gain(g, d, 8)
		Person.feel(g, d, "A fire under the stars" if fed else "Slept hungry", 6 if fed else -6, 2)
		for o: Dictionary in g.disciples: if o.id > d.id: Person.change_bond(g, d, o, 5)
	Sim.say(g, Rng.pick(g, FIRE) if fed else "There is nothing left to cook. They drink hot water and call it soup.", "good" if fed else "info")
	g.fx.append({"kind": "camp", "pos": lead(g).pos})
	if Rng.chance(g, night_risk(g) / 100.0):
		Sim.say(g, "In the last watch before dawn, the fire shows eyes.", "bad")
		_brawl(g, Rng.pick(g, WILD[biome(g)]), Rng.i(g, 2, 4), risk(g, r.site) * 0.8, lead(g).pos + Vector2(4, 2), {"why": "camp"})
	return true

# --- what they come across ---

static func meet(g: Dictionary, x: Dictionary) -> void:
	if x.k in ["keeper", "sale", "board", "folk"]: return Town.meet(g, x)
	if x.k in Upper.THINGS: return Upper.meet(g, x)
	match x.k:
		"herb":
			_gone(g, x)
			var n := Rng.i(g, 3, 6)
			gain(g, "herbs", n)
			var rare := _herb(g, 0.18) if Rng.chance(g, 0.45) else ""
			_got(g, x, "Herbs +%d" % n)
			if rare: Sim.say(g, "Between the stones: %s." % rare, "good")
		"ore":
			_gone(g, x)
			var n := Rng.i(g, 2, 4)
			gain(g, "ore", n)
			if Rng.chance(g, 0.5): gain(g, "spirit", 2)
			if Rng.chance(g, 0.12):
				trip(g).star = trip(g).get("star", 0) + 1
				Sim.say(g, "One of the stones fell from the sky, a long time ago. Star iron!", "good")
			_got(g, x, "Ore +%d" % n)
		"spring":
			_gone(g, x)
			for d: Dictionary in g.disciples:
				d.hp = Person.max_hp(d)
				Person.feel(g, d, "A warm spring in the wild", 6, 2)
			g.time += Data.HOUR
			_got(g, x, "Everyone is well again")
		"traveller":
			_gone(g, x)
			g.event = {}
			Tales.begin(g, Tales.pool(g, "roam", place(g)), {"trip": g.roam.trip, "site": g.roam.site, "sect": "", "face": {"look": x.get("look", 1), "law": "", "stage": 0, "mood": 60, "scars": [], "focus": "balanced"}})
		"way" when g.roam.go == x.to: depart(g, x.to)
		"way": g.event = {"id": "roam", "mode": "way", "thing": x.id}
		"cave": g.event = {"id": "roam", "mode": "cave", "thing": x.id, "depth": 0, "hand": -1}
		"den":
			if not x.has("beast"): x.beast = Rng.pick(g, WILD[biome(g)])
			if not x.has("n"): x.n = Rng.i(g, 2, 4)
			g.event = {"id": "roam", "mode": "den", "thing": x.id}
		"stele":
			if not x.has("line"): x.line = Rng.i(g, 0, LINES.size() - 1)
			g.event = {"id": "roam", "mode": "stele", "thing": x.id}
		"hermit":
			var h := hermit(g, g.roam.site)
			if h.is_empty(): return
			g.event = {"id": "roam", "mode": "hermit", "thing": x.id, "face": h.person}
		_: g.event = {"id": "roam", "mode": x.k, "thing": x.id}

static func _got(g: Dictionary, x: Dictionary, text: String) -> void:
	g.fx.append({"kind": "float", "pos": Vector2(x.x, x.y), "text": text})

static func _odds(base: float, d: Dictionary, six: String, skill := "") -> int:
	return clampi(roundi(base + Stats.edge(d, six) * 3.0 + (d.skills[skill] * 1.5 if skill else 0.0)), 8, 95)

## Couplets cut in stone. The right second line answers the first word for word. [first, right, wrong, wrong].
const LINES := [
	["Wind crosses the bamboo, and the bamboo keeps no sound", "Geese cross the cold pool, and the pool keeps no shadow", "Rain fills the old well, and the well is deep", "The moon is bright tonight, and so are the lamps"],
	["The mountain is quiet, as it was in the oldest days", "The day is long, as if it were a small year", "The river is loud, and there are fish in it", "Nobody climbs here, because of the stairs"],
	["Walk to where the water ends", "Sit and watch the clouds rise", "Turn round and walk back", "Bring a second pair of shoes"],
	["Ten thousand gates of the dharma return to one", "One thought of the heart fills ten thousand", "Nine of them are locked", "Whoever arrives first gets the good room"],
	["The sword has no edge, and cuts the root of worry", "The heart has no dust, and shows the face of heaven", "The smith was paid in advance", "Worry has a root, and the root has leaves"],
	["A thousand years beside one lamp", "A single dream beneath the pine", "A thousand years, and still no oil", "The moths have been very patient"],
]
static var _order: Array = [[1, 2, 3], [2, 1, 3], [3, 2, 1], [2, 3, 1], [3, 1, 2], [1, 3, 2]]

static func options(g: Dictionary) -> Array:
	var e: Dictionary = g.event
	var x := thing(g, e.get("thing", -1))
	var out := []
	match e.mode:
		"way":
			var to: int = x.to
			out.append(["go", "Set off", "%d hours on the road%s" % [Lands.hours(g, g.roam.site, to), "" if g.roam.packs or Lands.hours(g, g.roam.site, to) < 10 else ". There is no food left, and it is a long way"], true])
			out.append(["stay", "Not yet", "Stay a little longer", true])
		"den":
			var much: float = risk(g, g.roam.site) * (0.75 + 0.12 * x.n)
			var thief: Array = _best(g, func(d: Dictionary) -> float: return d.skills.step + Stats.edge(d, "sense"))
			out.append(["fight", "Go in", odds_text(g, much), true])
			out.append(["sneak", "Let %s look while they sleep" % Lives.short(thief[0]), "%d%%: hides, and maybe an egg. Otherwise they wake" % _odds(48, thief[0], "sense", "step"), true])
			out.append(["stay", "Leave them alone", "Nothing changes", true])
		"chest":
			var d: Dictionary = _best(g, func(o: Dictionary) -> float: return Stats.of(o, "sense"))[0]
			var strong: Dictionary = _best(g, func(o: Dictionary) -> float: return Stats.of(o, "bone"))[0]
			out.append(["pick", "Let %s find the catch" % Lives.short(d), "%d%%: everything in it. Otherwise a dart, and half of it" % _odds(62, d, "sense"), true])
			out.append(["force", "Let %s break it open" % Lives.short(strong), "Half of what is in it, and a sore hand", true])
			out.append(["stay", "Leave it closed", "Nothing changes", true])
		"grave":
			out.append(["bury", "Dig a grave", "It takes two hours. The world thinks better of us", true])
			out.append(["search", "Go through the pockets", "A few spirit stones or something better, and a heavy heart", true])
			out.append(["stay", "Walk on", "Nothing changes", true])
		"shrine":
			out.append(["burn", "Burn incense", "Lose 1 spirit stone. Inner demons -10 for everyone, and a lighter heart", purse(g) >= 1])
			out.append(["sit", "Sit for a while", "Four hours. Everyone's Qi +22", true])
			out.append(["stay", "Bow and go on", "Nothing changes", true])
		"stele":
			for i: int in _order[x.id % 6]: out.append(["line%d" % i, LINES[x.line][i], "Everyone's insight +7 if it is the right line, +1 if it is not", true])
		"lost": out.append_array(Town.lost_options(g, x))
		"hermit": out.append_array(_hermit_options(g))
		"cave": out.append_array(_cave_options(g, e))
	return out

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	var x := thing(g, e.get("thing", -1))
	var title := ""
	var text := ""
	match e.mode:
		"way":
			title = "The road home" if x.to < 0 else "The road to %s" % name_at(g, x.to)
			text = "Hour %d of the day. We carry food for %d camps." % [int(Brain.hour(g)), g.roam.packs]
		"den":
			title = "A den"
			text = "Bones by the door, and breathing inside: %d of them. %s" % [x.n, (Upper.MANY if Upper.here(g) else {"Ash wolf": "Ash wolves", "Stone boar": "Stone boars", "Mist lynx": "Mist lynxes", "Sword shade": "Sword shades", "Star lynx": "Star lynxes"})[x.beast] + "."]
			if x.has("job"): text += " This is the den they asked us to clear."
		"chest":
			title = "An old box"
			text = "Iron corners, a lock shaped like a frog, and moss that has not been touched in a hundred years."
		"grave":
			title = "Somebody unburied"
			text = "A cultivator, by the robe. They sat down against a tree some winters ago, and did not get up."
		"shrine":
			title = "A wayside shrine"
			text = "A god as tall as a boot, three stones for a roof, and an orange that is still fresh."
		"stele":
			title = "A stone with half a couplet"
			text = "Somebody cut the first line and left the second for whoever came next: \"%s.\" Which line answers it?" % LINES[x.line][0]
		"lost":
			title = "Somebody sitting on a stone"
			text = Town.lost_text(g, x)
		"hermit": return _hermit_view(g)
		"cave":
			title = "A cave dwelling"
			text = _cave_text(g, x, e)
	return {"title": title, "text": text, "options": options(g).map(func(o: Array) -> Array: return o.slice(1))}

static func choose(g: Dictionary, i: int) -> void:
	var all := options(g)
	if i < 0 or i >= all.size() or not all[i][3]: return
	act(g, all[i][0])

static func act(g: Dictionary, k: String) -> void:
	var e: Dictionary = g.event
	var x := thing(g, e.get("thing", -1))
	g.event = {}
	if k == "stay": return
	match e.mode:
		"way": depart(g, x.to)
		"den":
			var much: float = risk(g, g.roam.site) * (0.75 + 0.12 * x.n)
			if k == "sneak":
				var thief: Dictionary = _best(g, func(d: Dictionary) -> float: return d.skills.step + Stats.edge(d, "sense"))[0]
				if Rng.chance(g, _odds(48, thief, "sense", "step") / 100.0):
					gain(g, "hide", Rng.i(g, 2, 3))
					var egg: bool = Rng.chance(g, 0.35) and not trip(g).get("egg", "")
					if egg: trip(g).egg = EL[x.beast]
					Person.learn(thief, "step", 2)
					if not x.has("job"): _gone(g, x)
					Sim.say(g, "%s comes out backwards, with an armful of hides%s." % [thief.name, " and something round and warm" if egg else ""], "good", thief.id)
					return
				Sim.say(g, "%s stepped on the only dry twig in the den." % thief.name, "bad", thief.id)
			_brawl(g, x.beast, x.n, much, Vector2(x.x, x.y), {"why": "den", "thing": x.id})
		"chest":
			_gone(g, x)
			var whole := false
			var d: Dictionary = _best(g, func(o: Dictionary) -> float: return Stats.of(o, "sense"))[0]
			if k == "pick":
				whole = Rng.chance(g, _odds(62, d, "sense") / 100.0)
				if not whole: d.hp = maxf(5, d.hp - Person.max_hp(d) * 0.25)
			_treasure(g, 1.0 if whole else 0.5)
			if whole: Stats.grow(d, "sense", 0.3)
		"grave":
			_gone(g, x)
			if k == "bury":
				g.time += 2 * Data.HOUR
				g.virtue = minf(100, g.virtue + 2)
				for d: Dictionary in g.disciples: Person.feel(g, d, "We buried a stranger", 4, 2)
				var letter := Rng.chance(g, 0.35)
				if letter: _hear(g)
				else: Sim.say(g, "Nobody says anything. It was the right thing.", "good")
			else:
				g.virtue = maxf(-100, g.virtue - 2)
				for d: Dictionary in g.disciples: d.demon = minf(100, d.demon + 5)
				if Rng.chance(g, 0.4): _item(g, Items.find(g, place(g)))
				else:
					var n := Rng.i(g, 2, 6)
					gain(g, "spirit", n)
					Sim.say(g, "%d spirit stones, sewn into the lining. Nobody wants to carry them." % n, "info")
		"shrine":
			_gone(g, x)
			if k == "burn":
				pay(g, 1)
				for d: Dictionary in g.disciples:
					d.demon = maxf(0, d.demon - 10)
					Person.feel(g, d, "Incense at a wayside shrine", 5, 2)
				Sim.say(g, "The smoke goes straight up, though there is a wind.", "good")
			else:
				g.time += 4 * Data.HOUR
				for d: Dictionary in g.disciples: Cultivation.gain(g, d, 22)
				Sim.say(g, "The small god does not mind company.", "good")
		"stele":
			_gone(g, x)
			var right := k == "line1"
			for d: Dictionary in g.disciples: d.insight = minf(100, d.insight + (7 if right else 1))
			Sim.say(g, "The two lines fit like a lid on a pot. For a moment everything else does too." if right else "The stone says nothing. Somewhere a crow laughs.", "good" if right else "info")
		"lost": Town.found(g, x, k)
		"hermit": _hermit_act(g, x, k)
		"cave": _cave_act(g, x, e, k)

static func _item(g: Dictionary, it: Dictionary) -> void:
	keep(g, it)
	Sim.say(g, "In the sack now: %s, %s." % [it.name, Items.tier_text(it)], "good")

static func _treasure(g: Dictionary, part: float) -> void:
	var n := maxi(1, roundi(Rng.i(g, 4, 9) * part))
	gain(g, "spirit", n)
	if Rng.chance(g, 0.85 * part): _item(g, Items.find(g, place(g)))
	if Rng.chance(g, 0.4 * part) and Laws.lost(g):
		trip(g).pages = trip(g).get("pages", 0) + 1
		Sim.say(g, "A torn page is folded into the lid.", "good")
	Sim.say(g, "The lock gives. %d spirit stones, among other things." % n, "good")

## Word of something further on: a hidden master, or a place nobody has marked.
static func _hear(g: Dictionary) -> void:
	var hid: Array = g.hermits.filter(func(h: Dictionary) -> bool: return h.state == "hidden" and not h.told)
	if hid and Rng.chance(g, 0.6):
		var h: Dictionary = Rng.pick(g, hid)
		h.told = true
		Region.site(g, h.site).known = true
		Sim.say(g, "In the dead man's sleeve is a letter never sent. It thanks a teacher who lives at %s, and passes for %s." % [Region.site(g, h.site).name, _low(HERMITS[h.kind].seems)], "good")
	else:
		var n := Region.reveal(g, 1)
		Sim.say(g, "In the dead man's sleeve is a map with one place marked in red." if n else "In the dead man's sleeve is a map of places we already know.", "good")

static func _low(s: String) -> String: return s[0].to_lower() + s.substr(1)

# --- caves ---

const DEEP := 3
const ROOMS := ["The first chamber is dry. Somebody swept it, once.", "The second is colder. There are scratches on the wall, in fives.", "The third has a door, and the door has a face.", "The last chamber. A mat, a cold lamp, and a letter that begins: \"To whoever got this far.\""]

static func _cave_text(g: Dictionary, x: Dictionary, e: Dictionary) -> String:
	if e.depth == 0: return "Behind the ivy is a door cut by hand. Somebody lived in here, alone, and meant to go on doing so."
	return ROOMS[e.depth - 1] + (" So far we have %s." % Sim.cost_text({"spirit": x.get("got", 0)}) if x.get("got", 0) else "")

static func cave_odds(g: Dictionary, depth: int) -> int:
	var d: Dictionary = _best(g, func(o: Dictionary) -> float: return Stats.of(o, "sense") + Stats.of(o, "wit"))[0]
	return clampi(roundi(84 - depth * 11 + (Stats.edge(d, "sense") + Stats.edge(d, "wit")) * 1.4), 15, 95)

static func _cave_options(g: Dictionary, e: Dictionary) -> Array:
	if e.depth > DEEP:
		return [["art", "Read what they left", "An art of a high tier, for our shelves", true], ["thing", "Take what they carried", "One piece far better than anything on the way", true], ["sit", "Sit where they sat", "Everyone's Qi +60 and insight +10", true]]
	return [["on", "Go in" if e.depth == 0 else "Go deeper", "%d%%: more to find. Otherwise a trap, or whatever sleeps there" % cave_odds(g, e.depth), true],
		["stay", "Leave", "Keep what we have" if e.depth else "Nothing changes", true]]

static func _cave_act(g: Dictionary, x: Dictionary, e: Dictionary, k: String) -> void:
	if e.depth > DEEP:
		_gone(g, x)
		match k:
			"art": _item(g, Items.manual(g, Arts.invent(g, "form", Rng.pick(g, Data.ELS), 3, "")))
			"thing":
				var slot: String = Rng.pick(g, ["weapon", "armor", "charm"])
				_item(g, Arms.roll(g, slot, 3))
			"sit":
				for d: Dictionary in g.disciples:
					Cultivation.gain(g, d, 60)
					d.insight = minf(100, d.insight + 10)
				Sim.say(g, "Nobody knows how long they sat. The lamp was burning when they got up.", "good")
		for d: Dictionary in g.disciples: Mind.remember(g, d, "journey", "The last chamber of a cave at %s" % place(g).name, 7)
		return
	g.time += Data.HOUR
	var next := {"id": "roam", "mode": "cave", "thing": x.id, "depth": e.depth + 1, "hand": -1}
	if Rng.chance(g, cave_odds(g, e.depth) / 100.0):
		if e.depth < DEEP:
			var n: int = Rng.i(g, 2, 4) + e.depth * 2
			x.got = x.get("got", 0) + n
			gain(g, "spirit", n)
			if Rng.chance(g, 0.4): Sim.say(g, "On a shelf, in a jar with a good lid: %s." % _herb(g, 0.3), "good")
		g.event = next
		return
	if Rng.chance(g, 0.5):
		for d: Dictionary in g.disciples: d.hp = maxf(5, d.hp - Person.max_hp(d) * Rng.between(g, 0.12, 0.26))
		Sim.say(g, "The floor tips, and then the ceiling has an opinion as well. Everyone is hurt.", "bad")
		g.event = {"id": "roam", "mode": "cave", "thing": x.id, "depth": e.depth, "hand": -1} if e.depth else {}
		return
	Sim.say(g, "The dark breathes in.", "bad")
	_brawl(g, Rng.pick(g, WILD[biome(g)]), 1 + int(e.depth > 0), risk(g, g.roam.site) * (0.6 + 0.12 * e.depth), Vector2(x.x, x.y), {"why": "cave", "thing": x.id, "depth": e.depth + 1})

# --- masters in hiding ---

## People who had enough of the world and are waiting, a little, for somebody to see through them.
## like: what they care about, which their question gives away to anyone who listens.
const HERMITS := {
	"fisher": {"seems": "An old man fishing", "text": "He has sat here so long that a heron uses him as a rock. There is no hook on his line.", "ask": "\"No fish today,\" he says, and seems pleased about it. \"What would you do with a line like mine?\"",
		"right": "Sit down and hold it", "wrong": ["Tie a hook to it", "Tell him it will never catch anything"], "skill": "step", "el": "water"},
	"woodcutter": {"seems": "A woodcutter", "text": "Her axe is a kitchen knife, and the logs fall apart before it reaches them.", "ask": "\"Twelve trees a day,\" she says. \"Not eleven, not thirteen. The forest and I have an agreement. How many would you take?\"",
		"right": "As many as the forest agreed to", "wrong": ["As many as I could sell", "None, trees are living things"], "skill": "combat", "el": "metal"},
	"tea": {"seems": "Somebody selling tea", "text": "A tea stall on a path nobody uses. Two cups are set out, and one of them has always been full.", "ask": "\"The second cup is for a friend,\" they say. \"She is three hundred years late. Is it foolish to keep it warm?\"",
		"right": "No. Fill it again", "wrong": ["Yes. She is not coming", "Drink it, before it gets cold"], "skill": "heal", "el": "wood"},
	"sweeper": {"seems": "Somebody sweeping", "text": "They are sweeping leaves off a stair that leads nowhere. Every leaf lands in the same place.", "ask": "\"I have swept this stair for ninety years,\" they say, \"and tomorrow it will be covered again. What is the use of it?\"",
		"right": "Today it is clean", "wrong": ["None. You should cut down the tree", "The use is in the exercise"], "skill": "guard", "el": "earth"},
	"kiln": {"seems": "A potter", "text": "The kiln has no wood in it, and is white hot. Broken bowls lie knee deep around the potter, all of them perfect.", "ask": "\"They are good bowls,\" the potter says, and breaks another. \"That is what is wrong with them. Which would you keep?\"",
		"right": "The one that is not finished", "wrong": ["All of them", "The most expensive"], "skill": "craft", "el": "fire"},
}

static func hermit(g: Dictionary, site: int) -> Dictionary:
	for h: Dictionary in g.hermits: if h.site == site and h.state != "gone": return h
	return {}

## Four of them, somewhere out there, different in every world.
static func hide(g: Dictionary) -> void:
	if g.hermits: return
	# The rest of the world must turn out as it would have without them.
	var luck: int = g.rng
	var next: int = g.next_id
	_hide(g)
	for i in g.hermits.size(): g.hermits[i].person.id = 9_000_000 + i
	g.rng = luck
	g.next_id = next

static func _hide(g: Dictionary) -> void:
	var spots: Array = g.region.sites.filter(func(s: Dictionary) -> bool: return s.kind not in ["village", "seat"])
	for k: String in HERMITS:
		if g.hermits.size() >= 4 or spots.is_empty(): return
		if g.hermits.size() + 5 - HERMITS.keys().find(k) > 4 and absi(hash("%d %s" % [int(g.seed), k])) % 5 == 0: continue
		var s: Dictionary = spots[absi(hash("%d hides %s" % [int(g.seed), k])) % spots.size()]
		spots.erase(s)
		var p := Person.create(g, Vector2.ZERO)
		p.merge({"stage": 9, "law": Data.LAWS.keys().filter(func(l: String) -> bool: return Data.LAWS[l].el == HERMITS[k].el)[0]}, true)
		p.born = g.time - 210 * Data.YEAR
		g.hermits.append({"kind": k, "site": s.id, "person": p, "name": p.name, "trust": 0, "state": "hidden", "at": 0, "told": false})

static func _hermit_options(g: Dictionary) -> Array:
	var h := hermit(g, g.roam.site)
	var k: Dictionary = HERMITS[h.kind]
	if h.trust == 0:
		var all := [["right", k.right, "", true], ["wrong", k.wrong[0], "", true], ["wrong", k.wrong[1], "", true]]
		return _order[h.person.id % 6].map(func(i: int) -> Array: return all[i - 1])
	var who: Dictionary = pupil(g, h)
	if h.trust == 1:
		return [["learn", "Ask them to look at %s" % Lives.short(who), "%s: %s +4 and insight +15" % [Lives.short(who), Stats.SKILLS[k.skill].name.to_lower()], true], ["sip", "Only sit with them", "Everyone's Qi +30", true]]
	return [["art", "Ask for the one thing they never taught anybody", "An art of the highest tier but one, and then they are gone", true],
		["home", "Ask them to come home with us", "A master in our halls. %s" % ("No free bed" if Person.everyone(g).size() >= Events.beds(g) + 1 else "They are very old"), Person.everyone(g).size() < Events.beds(g) + 1],
		["stay", "Ask for nothing", "They will still be here", true]]

## Whoever would learn most from this one.
static func pupil(g: Dictionary, h: Dictionary) -> Dictionary:
	return _best(g, func(d: Dictionary) -> float: return d.skills[HERMITS[h.kind].skill] + (5 if d.law and Data.LAWS[d.law].el == HERMITS[h.kind].el else 0) + Stats.edge(d, "wit") * 0.5)[0]

static func _hermit_view(g: Dictionary) -> Dictionary:
	var h := hermit(g, g.roam.site)
	var k: Dictionary = HERMITS[h.kind]
	var text: String = k.text + " " + k.ask
	if h.trust == 1: text = "%s moves over to make room. \"You again,\" they say. \"Good.\" They have been watching how your people walk." % h.name
	elif h.trust >= 2: text = "%s has put away the tools before you arrive. \"I am very old,\" they say, \"and I have one thing left to give away. What will it be?\"" % h.name
	return {"title": h.name if h.trust else k.seems, "text": text, "options": _hermit_options(g).map(func(o: Array) -> Array: return o.slice(1))}

static func _hermit_act(g: Dictionary, x: Dictionary, k: String) -> void:
	var h := hermit(g, g.roam.site)
	var def: Dictionary = HERMITS[h.kind]
	match k:
		"wrong":
			h.at = g.time + 5 * Data.DAY
			_gone(g, x)
			Sim.say(g, "\"I see,\" they say, very politely. When you look again there is nobody there.", "info")
			return
		"right":
			h.trust = 1
			h.state = "met"
			for d: Dictionary in g.disciples: d.insight = minf(100, d.insight + 6)
			Sim.say(g, "They laugh, and for a moment every leaf stands still. This is %s, whom the world believes dead. \"Come again,\" they say, \"in a few days.\"" % h.name, "good")
		"learn":
			h.trust = 2
			var d := pupil(g, h)
			d.skills[def.skill] = minf(20, d.skills[def.skill] + 4)
			d.insight = minf(100, d.insight + 15)
			Mind.remember(g, d, "taught", "%s showed me one thing, once" % h.name, 9)
			Sim.say(g, "%s corrects %s's hand by the width of a hair. It is enough." % [h.name, d.name], "good", d.id)
		"sip":
			h.trust = 2
			for d: Dictionary in g.disciples: Cultivation.gain(g, d, 30)
			Sim.say(g, "Nobody says a word all afternoon. It was the best conversation of the year.", "good")
		"art":
			h.state = "gone"
			_item(g, Items.manual(g, Arts.invent(g, "form", def.el, 3, h.name, "", 3)))
			Sim.say(g, "%s hands over a thin book, and looks lighter. By morning the place is empty and swept." % h.name, "good")
		"home":
			h.state = "gone"
			var p: Dictionary = h.person
			p.merge({"stage": 5, "rank": 2, "loyal": 75.0, "pos": lead(g).pos, "task": {}}, true)
			p.skills[def.skill] = 16.0
			p.born = g.time - 78 * Data.YEAR
			p.hp = Person.max_hp(p)
			g.disciples.append(p)
			Sim.say(g, "%s closes the door, though there is nothing inside to steal, and walks with you." % h.name, "good", p.id)
	h.at = g.time + 4 * Data.DAY
	_gone(g, x)

# --- on, or home ---

static func depart(g: Dictionary, to: int) -> void:
	if to < 0 and Upper.wish(g): return
	var r: Dictionary = g.roam
	var t := trip(g)
	var from: int = r.site
	var spent: int = g.time - g.away.time
	g.event = {}
	t.party = War.restore(g)
	r.camped -= spent
	_road(g, t, from, to, spent)
	Sim.say(g, "On the road home, %d hours." % hours_left(g) if to < 0 else "On the road to %s, %d hours." % [name_at(g, to), hours_left(g)], "info")

## The gate again. Region has already emptied the sack.
static func home(g: Dictionary, t: Dictionary) -> void:
	if not on(g) or g.roam.trip != t.id: return
	var r: Dictionary = g.roam
	g.walks += 1
	if r.get("up", false): Upper.home(g, t)
	g.fame += 2
	var days := int((g.time - r.since) / float(Data.DAY))
	var n: int = r.letters.size()
	var stays := Person.any(g, r.deputy)
	if stays:
		Lives.loyalty(g, stays, 4, "The master left the valley to me")
		Stats.grow(stays, "will", 0.4)
		if days > 1: Sim.say(g, "You are home after %d days. %s hands back the seal%s." % [days, stays.name, ", and a list of %d things they decided" % n if n > 1 else ""], "good", stays.id)
	g.roam = {}

# --- the deputy ---

## Questions that anybody left in charge can answer.
static func ordinary(g: Dictionary) -> bool:
	return g.event.id in Events.IDS or Tales.LIST.has(g.event.id) and Tales.LIST[g.event.id].at == "home" and not g.event.has("trip")

## What somebody would choose, being who they are.
static func lean(g: Dictionary, v: Dictionary, d: Dictionary) -> int:
	var temper := Mind.temper(d)
	var best := -1
	var top := -99.0
	for i: int in v.options.size():
		var o: Array = v.options[i]
		if not o[2]: continue
		var said: String = o[1]
		var s := Rng.between(g, 0.0, 0.6)
		if "%" in said: s += temper.brave * 1.4 - 0.7
		if said.to_lower().contains("lose"): s -= 0.7 - temper.social * 0.6
		if "gain" in said.to_lower() or "+" in said: s += 0.6
		s += Tray.taught(d, said)
		if s > top:
			top = s
			best = i
	return best if best >= 0 else v.options.size() - 1

## Whoever holds the seal decides as they are: the bold take chances, the careful do not spend.
static func decide(g: Dictionary) -> void:
	var seat: Dictionary = g.roam if on(g) else g.me.shut
	var d := Person.find(g, seat.deputy)
	if d.is_empty():
		var them := deputies(g, [])
		if them.is_empty(): return
		d = them[0]
		seat.deputy = d.id
	var v := Events.view(g)
	var best := lean(g, v, d)
	var did: String = v.options[best][0]
	Events.choose(g, best)
	# Whatever it was, it is over: nobody leaves a question on the table for weeks.
	if g.event and ordinary(g): g.event = {}
	seat.letters.push_front({"t": g.time, "title": v.title, "did": did, "who": d.id})
	Sim.say(g, "A letter from %s: %s. They chose: %s." % [Lives.short(d), v.title, did[0].to_lower() + did.substr(1)], "info", d.id)

# --- for those who play without looking ---

static func sensible(g: Dictionary) -> int:
	var all := options(g)
	var keys := all.map(func(o: Array) -> String: return o[0])
	var at := func(k: String) -> int: return maxi(0, keys.find(k))
	match g.event.mode:
		"den": return at.call("fight") if fit(g) / (risk(g, g.roam.site) * (0.75 + 0.12 * thing(g, g.event.thing).n)) > 1.05 else at.call("stay")
		"cave":
			if g.event.depth > DEEP: return Rng.i(g, 0, 2)
			return 0 if fit(g) > 0.55 and cave_odds(g, g.event.depth) > 45 else 1
		"stele": return at.call("line1")
		"hermit": return at.call("right") if keys.has("right") else 0
	for i in all.size(): if all[i][3]: return i
	return all.size() - 1

## One move of a party that nobody is steering: what is in sight, then what is not, then on.
static func wander(g: Dictionary) -> void:
	if not walking(g) or g.event or lead(g).path: return
	var r: Dictionary = g.roam
	if fit(g) < 0.6 and camp_problem(g) == "":
		camp(g)
		return
	for x: Dictionary in things(g):
		if x.seen and not x.done and x.k not in ["way", "folk"] and not x.has("skip"):
			x.skip = true
			if touch(g, x.id): return
	if r.seen < 7:
		r.seen += 1
		var p := Lands.clearing(g, g, lead(g).pos, 6, 22, [])
		if p.x >= 0 and go(g, p): return
	r.seen = 0
	for x: Dictionary in things(g): x.erase("skip")
	var ways: Array = things(g).filter(func(x: Dictionary) -> bool: return x.k == "way" and x.to >= 0 and x.to != r.from)
	var tired: bool = r.packs < 1 or r.lost > 0 or g.time - r.since > 7 * Data.DAY
	depart(g, -1 if tired or ways.is_empty() else Rng.pick(g, ways).to)
