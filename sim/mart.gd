class_name Mart
## The market street 坊市 by the gate. Keepers from outside, great houses, and people of ours open shops in it, live by the custom
## that comes up the road, grow, or put up the shutters. Around it: rumours, contracts, a sale under the hammer, a market at night.
##
## g.mart: {rng, n (last number given), shops [in the order they stand in], custom, order, rent, watch (who keeps the peace, or -1), asks
## [who would like a plot], tips, houses {id: regard}, offers, deals, sale {}, sale_day, night, next (the next matter), fad {k, until},
## last {n, took, rent}, trend, log [[t, text]], folk [customers on the way], shut (how many have closed)}
## A shop: id, k, person, temper, owner "them" | "sect" | "ours" | a house, who (of ours, or -1), tier, purse, regard, stock, at, pos, since, low, moved, day

const STAY := 7  ## days a plot is asked for
const SHELF := 3  ## days between two deliveries
const LOTS := 4  ## how much one shop buys from us or sells to us in a day
const OWN := {"spirit": 12, "wood": 20}
const SAVED := 22.0  ## what one of ours has put by before they think of a shop
const GROWS := [22.0, 46.0]
const HELP := 6  ## stones that carry a poor shop over a bad week
const SALE := 10
const TIP := 2
const MOST_DEALS := 3
const HOURS := [9, 20]

static func fresh(g: Dictionary) -> void:
	if g.has("mart"): return
	g.mart = {"rng": hash(int(g.seed) * 103 + 2803) & 0xffffffff, "n": 0, "shops": [], "custom": 0.0, "order": 55.0, "rent": 1, "watch": -1, "asks": [], "tips": [], "houses": {}, "offers": [], "deals": [],
		"sale": {}, "sale_day": 0, "night": g.time + 9 * Data.DAY, "next": g.time + 4 * Data.DAY, "fad": {}, "last": {}, "trend": 0, "log": [], "folk": [], "shut": 0, "asked": -1, "lane": {}}
	for id: String in MartLore.HOUSES: g.mart.houses[id] = 0.0

## With its own dice, so that a street changes nothing else in the world.
static func _ours(g: Dictionary, what: Callable) -> void:
	var keep: int = g.rng
	g.rng = g.mart.rng
	what.call()
	g.mart.rng = g.rng
	g.rng = keep

static func open(g: Dictionary) -> bool: return g.has("mart") and Halls.open(g) and Halls.has_room(g, "market")

static func today(g: Dictionary) -> int: return int(g.time / Data.DAY)

static func people_of(g: Dictionary) -> Array:
	return (g.mart.shops + g.mart.asks).map(func(s: Dictionary) -> Dictionary: return s.person) if g.has("mart") else []

static func note(g: Dictionary, text: String) -> void:
	g.mart.log.push_front([g.time, text])
	g.mart.log = g.mart.log.slice(0, 24)

static func grade(g: Dictionary) -> int:
	var out := 0
	for i in MartLore.GRADES.size(): if g.mart.custom >= MartLore.GRADES[i][1]: out = i
	return out

static func plots(g: Dictionary) -> int: return MartLore.GRADES[grade(g)][2]

static func room_left(g: Dictionary) -> int: return maxi(0, plots(g) - g.mart.shops.size())

static func shop(g: Dictionary, id: int) -> Dictionary:
	for s: Dictionary in g.mart.shops: if s.id == id: return s
	return {}

static func has(g: Dictionary, kinds: Array) -> bool:
	return open(g) and g.mart.shops.any(func(s: Dictionary) -> bool: return s.k in kinds)

static func title(s: Dictionary) -> String: return MartLore.TRADES[s.k].name

static func keeper(s: Dictionary) -> String: return Lives.short(s.person)

static func owner_text(g: Dictionary, s: Dictionary) -> String:
	if s.owner == "sect": return "It belongs to the sect"
	if s.owner == "ours":
		var d := Person.any(g, s.who)
		return "It belongs to %s" % Lives.short(d) if d else "It belongs to one of ours"
	if MartLore.HOUSES.has(s.owner): return "A branch of %s" % _the(s.owner)
	return "It belongs to its keeper"

static func _the(id: String) -> String:
	var n: String = MartLore.HOUSES[id].name
	return "the" + n.substr(3) if n.begins_with("The ") else n

# --- custom ---

static func watcher(g: Dictionary) -> Dictionary: return Person.find(g, g.mart.watch) if g.mart.watch >= 0 else {}

## How many come up the road in a day, and why: [[why, how many], …].
static func why(g: Dictionary) -> Array:
	var m: Dictionary = g.mart
	var out := [["The road goes past our gate", 8]]
	if Renown.grade(g): out.append(["The name of the sect", 4 * Renown.grade(g)])
	var kinds := {}
	for s: Dictionary in m.shops: kinds[s.k] = true
	if kinds: out.append(["Different things to buy", 3 * kinds.size()])
	if m.custom >= 10: out.append(["People who have been here before", roundi(m.custom * 0.03)])
	if kinds.has("inn"): out.append(["Travellers who stay the night", MartLore.TRADES.inn.crowd])
	var calm := roundi((m.order - 50) * 0.16)
	if calm: out.append(["It is quiet and safe" if calm > 0 else "Purses disappear here", calm])
	var towns := Hearth.custom(g)
	if towns: out.append(["The towns round us do well" if towns > 0 else "The towns round us are poor", towns])
	if Below.customers(g): out.append(["The town below the gate", Below.customers(g)])
	if g.wars: out.append(["War on the roads", -4])
	if g.enemies or g.raid_warned: out.append(["There is fighting at the gate", -12])
	return out

static func crowd(g: Dictionary) -> int:
	return maxi(0, why(g).reduce(func(n: int, x: Array) -> int: return n + x[1], 0)) if g.mart.shops else 0

## The shops on either side.
static func beside(g: Dictionary, s: Dictionary) -> Array:
	var all: Array = g.mart.shops
	var i := all.find(s)
	var out := []
	if i > 0: out.append(all[i - 1])
	if i >= 0 and i + 1 < all.size(): out.append(all[i + 1])
	return out

## What draws people into this one: [[why, factor], …].
static func draws(g: Dictionary, s: Dictionary) -> Array:
	var out := []
	var t: Dictionary = MartLore.TRADES[s.k]
	if s.tier > 1: out.append(["A larger shop", 1.0 + 0.4 * (s.tier - 1)])
	var p: float = MartLore.TEMPERS[s.temper].pull
	if p != 1.0: out.append(["The keeper's manner", p])
	for o: Dictionary in beside(g, s):
		if o.k in t.near: out.append(["Goes well with this next door: %s" % title(o), 1.25])
		elif o.k in t.far: out.append(["Goes badly with this next door: %s" % title(o), 0.75])
	# Every shop has its good weeks and its bad ones.
	var luck: float = s.get("luck", 1.0)
	if absf(luck - 1.0) >= 0.05: out.append(["A run of good days" if luck > 1.0 else "A run of bad days", snappedf(luck, 0.01)])
	var same: int = g.mart.shops.filter(func(o: Dictionary) -> bool: return o.k == s.k).size() - 1
	if same: out.append(["Others sell the same", 1.0 / (1.0 + 0.6 * same)])
	if g.mart.fad.get("k", "") == s.k: out.append(["Everybody wants it this week", 1.6])
	if s.who >= 0:
		var d := Person.any(g, s.who)
		if d: out.append(["%s sees to it" % Lives.short(d), clampf(0.85 + d.skills.talk * 0.025, 0.85, 1.35)])
	if s.owner not in ["sect", "ours"] and g.mart.rent != 1: out.append(["The rent" if g.mart.rent else "Low rent, low prices", MartLore.RENT[g.mart.rent][2]])
	return out

static func pull(g: Dictionary, s: Dictionary) -> float:
	return draws(g, s).reduce(func(v: float, x: Array) -> float: return v * x[1], 1.0)

static func room(s: Dictionary) -> float: return 12.0 + 9.0 * s.tier

static func rent(g: Dictionary, s: Dictionary) -> float:
	return 0.0 if s.owner == "sect" else MartLore.RENT[g.mart.rent][1] * s.tier

## {n: who comes, took: what they leave, net: what is left when the day is over}
static func day_of(g: Dictionary, s: Dictionary) -> Dictionary:
	var sum := 0.0
	for o: Dictionary in g.mart.shops: sum += pull(g, o)
	var n := minf(room(s), crowd(g) * pull(g, s) / maxf(3.0, sum))
	return {"n": n, "took": n * 0.2, "net": n * 0.2 - 0.5 - 0.4 * s.tier - rent(g, s)}

# --- a new shop ---

static func _person(g: Dictionary) -> Dictionary:
	var p := Person.create(g, Vector2.ZERO)
	# Two keepers of one name would be one too many, and one of ours of the same name another.
	for again in 24:
		if not people_of(g).any(func(o: Dictionary) -> bool: return Lives.short(o) == Lives.short(p)) and (again > 8 or Person.everyone(g).all(func(o: Dictionary) -> bool: return Lives.short(o) != Lives.short(p))): break
		p = Person.create(g, Vector2.ZERO)
	p.born = g.time - Rng.i(g, 24, 62) * Data.YEAR
	return p

static func _make(g: Dictionary, k: String, owner := "them", who := -1, tier := 1) -> Dictionary:
	g.mart.n += 1
	return {"id": g.mart.n, "k": k, "person": _person(g), "temper": Rng.pick(g, MartLore.TEMPERS.keys()), "owner": owner, "who": who, "tier": tier, "purse": 4.0 + 3.0 * (tier - 1), "regard": 0.0, "stock": [], "at": -9999,
		"pos": Vector2i(-1, -1), "since": g.time, "low": 0, "moved": 0, "day": -1, "until": g.time + STAY * Data.DAY, "gift": Rng.i(g, 0, 3) if owner == "them" else 0}

## What the street has not got yet comes first to mind.
static func _trade(g: Dictionary, some := []) -> String:
	var all: Array = some if some else MartLore.TRADES.keys()
	var new_: Array = all.filter(func(k: String) -> bool: return not g.mart.shops.any(func(s: Dictionary) -> bool: return s.k == k) and not g.mart.asks.any(func(s: Dictionary) -> bool: return s.k == k))
	return Rng.pick(g, new_ if new_ and Rng.chance(g, 0.85) else all)

static func admit_problem(g: Dictionary) -> String: return "" if room_left(g) > 0 else "Every plot is taken"

static func admit(g: Dictionary, a: Dictionary) -> bool:
	if admit_problem(g) or not g.mart.asks.has(a): return false
	g.mart.asks.erase(a)
	_put(g, a)
	if a.gift: Market.earn(g, "Gifts", a.gift)
	if MartLore.HOUSES.has(a.owner): house(g, a.owner, 6)
	Hearth.admitted(g, a)
	return true

static func refuse(g: Dictionary, a: Dictionary) -> void:
	g.mart.asks.erase(a)
	if MartLore.HOUSES.has(a.owner): house(g, a.owner, -4)
	Hearth.refused(g, a)
	if a.owner == "ours":
		var d := Person.any(g, a.who)
		if d: Lives.loyalty(g, d, -4, "I was not allowed to open a shop")

static func _put(g: Dictionary, s: Dictionary) -> void:
	s.since = g.time
	g.mart.shops.append(s)
	_ground(g)
	_ours(g, func() -> void: _restock(g, s))
	note(g, "%s opened: %s" % [title(s), keeper(s)])
	Sim.say(g, "A shop has opened in the market street: %s." % title(s).to_lower(), "good")

static func own_problem(g: Dictionary) -> String:
	if not open(g): return "It takes a market street"
	if admit_problem(g): return admit_problem(g)
	for res: String in OWN: if g.stock[res] < OWN[res]: return "Not enough %s" % Data.RES_NAME[res].to_lower()
	if g.mart.shops.filter(func(s: Dictionary) -> bool: return s.owner == "sect").size() >= 1 + grade(g): return "No more shops of our own for now"
	return ""

## The sect opens one itself: `d` sees to it in the evenings, and what is left over is ours.
static func start(g: Dictionary, k: String, d: Dictionary) -> bool:
	if own_problem(g) or not MartLore.TRADES.has(k): return false
	Market.spend(g, "The market street", OWN.spirit)
	g.stock.wood -= OWN.wood
	_ours(g, func() -> void:
		var s := _make(g, k, "sect", d.id)
		s.temper = "honest"
		_put(g, s))
	Person.feel(g, d, "The master trusted me with a shop", 7, 4)
	return true

## Who could see to a shop, the best talkers first.
static func hands(g: Dictionary) -> Array:
	var busy: Array = g.mart.shops.map(func(s: Dictionary) -> int: return s.who)
	var out: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return g.disciples.has(d) and d.id not in busy and not d.has("penance"))
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.skills.talk > b.skills.talk if a.skills.talk != b.skills.talk else a.id < b.id)
	return out

static func hand_over(g: Dictionary, s: Dictionary, d: Dictionary) -> void:
	if s.owner == "sect": s.who = d.id

static func move(g: Dictionary, s: Dictionary, by: int) -> bool:
	var all: Array = g.mart.shops
	var i := all.find(s)
	if i < 0 or i + by < 0 or i + by >= all.size(): return false
	var o: Dictionary = all[i + by]
	all[i + by] = s
	all[i] = o
	var p: Vector2i = s.pos
	s.pos = o.pos
	o.pos = p
	return true

static func close(g: Dictionary, s: Dictionary, how: String) -> void:
	g.mart.shops.erase(s)
	g.mart.shut += 1
	note(g, "%s closed: %s" % [title(s), how])
	for d: Dictionary in g.disciples: if d.task.get("shop", -1) == s.id: d.task = {}

static func help_problem(g: Dictionary, s: Dictionary) -> String:
	if s.purse >= 2.0: return "They get by"
	return "" if g.stock.spirit >= HELP else "Not enough spirit stones"

## A little silver over the counter, and nobody speaks of it.
static func help(g: Dictionary, s: Dictionary) -> bool:
	if help_problem(g, s): return false
	Market.spend(g, "The market street", HELP)
	s.purse = maxf(0.0, s.purse) + HELP
	s.low = 0
	s.regard = clampf(s.regard + 12, -100, 100)
	return true

## The master sends them away.
static func evict(g: Dictionary, s: Dictionary) -> void:
	close(g, s, "sent away")
	if s.owner == "sect": return
	g.mart.custom = maxf(0, g.mart.custom - 8)
	if MartLore.HOUSES.has(s.owner): house(g, s.owner, -25)
	if s.owner == "ours":
		var d := Person.any(g, s.who)
		if d: Lives.loyalty(g, d, -15, "The master closed my shop")

# --- where they stand ---

## The street itself: two rows of shops that look at each other across a lane, `g.mart.lane` {at, turn, ours}. A plot is a
## step in the row. Plots something stands on are left out, so a house may be built into the street at any time.
const STEP := 2
const DEEP := 3
const PLOTS := 14

static func plot(a: Vector2i, turn: bool, i: int) -> Vector2i:
	var p := Vector2i(i / 2 * STEP, i % 2 * DEEP)
	return a + (Vector2i(p.y, p.x) if turn else p)

## The tiles between the rows.
static func lane_of(a: Vector2i, turn: bool, plots := PLOTS) -> Array:
	var out := []
	for x in range(0, ceili(plots / 2.0) * STEP): for y in range(1, DEEP): out.append(a + (Vector2i(y, x) if turn else Vector2i(x, y)))
	return out

## Everything on which no shop can stand.
static func _full(g: Dictionary) -> Dictionary:
	var out := {}
	for r: Dictionary in g.rooms:
		var area := World.room_rect(r)
		for y in area.size.y: for x in area.size.x: out[area.position + Vector2i(x, y)] = true
	for x: Dictionary in g.nodes + g.decor + g.wonders + Giants.of(g): out[Vector2i(x.x, x.y)] = true
	for p: Vector2i in g.walls: out[p] = true
	for p: Vector2i in Below.ground(g): out[p] = true
	if Roads.of(g).get("gate", {}):
		var gate := Roads.gate_rect(g)
		for y in gate.size.y: for x in gate.size.x: out[gate.position + Vector2i(x, y)] = true
	return out

## The plots that can be used, in the order in which they are given away.
static func plots_at(g: Dictionary, a: Vector2i, turn: bool, full: Dictionary) -> Array:
	var out := []
	for i in PLOTS:
		var p := plot(a, turn, i)
		var way := p + (Vector2i(1, 0) if turn else Vector2i(0, 1)) * (1 if i % 2 == 0 else -1)
		if not full.has(p) and not full.has(way) and World.reachable(g, p.x, p.y) and World.reachable(g, way.x, way.y): out.append(p)
	return out

## Where a street of so many shops fits best, near the market hall: [corner, turned, usable plots], or [] when nowhere.
static func _site(g: Dictionary, need: int, near := Vector2i(-1, -1), far := 22) -> Array:
	var full := _full(g)
	var c := near if near.x >= 0 else Bazaar.ground(g)
	var best := []
	var top := -INF
	for turn: bool in [false, true]:
		var half := Vector2i(PLOTS / 2 * STEP, DEEP + 1) / 2
		if turn: half = Vector2i(half.y, half.x)
		for y in range(-far, far + 1): for x in range(-far, far + 1):
			var a := c + Vector2i(x, y) - half
			# Most of the ground is out of the question at the first look.
			if full.has(a) or not World.reachable(g, a.x, a.y): continue
			var n := plots_at(g, a, turn, full).size()
			if n < mini(need, 2): continue
			var v := minf(n, need) * 9.0 + minf(n, PLOTS) * 1.5 - Vector2(x, y).length() * (1.0 if near.x < 0 else 4.0)
			if v > top:
				top = v
				best = [a, turn, n]
	return best

static func _lay(g: Dictionary, a: Vector2i, turn: bool, ours: bool) -> void:
	var m: Dictionary = g.mart
	# What was paved for the old street goes with it, unless somebody has laid something better there.
	for p: Vector2i in m.lane.get("paved", []): if g.floors.get(p, "") == "gravel": g.floors.erase(p)
	var full := _full(g)
	var paved := []
	for p: Vector2i in lane_of(a, turn): if not full.has(p) and not g.floors.has(p) and World.at(g, p.x, p.y) == World.GRASS and World.reachable(g, p.x, p.y): paved.append(p)
	for p: Vector2i in paved: g.floors[p] = "gravel"
	m.lane = {"at": a, "turn": turn, "ours": ours, "paved": paved}
	for s: Dictionary in m.shops: s.pos = Vector2i(-1, -1)
	g.edit_n += 1

## Why the street cannot run there.
static func lane_problem(g: Dictionary, p: Vector2i) -> String:
	if not open(g): return "It takes a market street"
	return "" if _site(g, maxi(2, g.mart.shops.size()), p, 2) else "There is no room for two shops here"

## The master says where it runs. Which way round is up to the ground.
static func lay(g: Dictionary, p: Vector2i) -> bool:
	if lane_problem(g, p): return false
	var at := _site(g, maxi(2, g.mart.shops.size()), p, 2)
	_lay(g, at[0], at[1], true)
	_ground(g)
	return true

## Gives every shop a place in the street, and lays the street first if there is none, or if it has become too narrow.
static func _ground(g: Dictionary) -> void:
	if not Precinct.home(g) or not open(g): return
	var m: Dictionary = g.mart
	var n: int = m.shops.size()
	if n == 0: return
	var use: Array = plots_at(g, m.lane.at, m.lane.turn, _full(g)) if m.lane else []
	if use.size() < n and not m.lane.get("ours", false) and m.get("sought", [-1, -1]) != [g.rooms.size(), n]:
		m.sought = [g.rooms.size(), n]
		var at := _site(g, maxi(n, plots(g)))
		if at and at[2] > use.size():
			_lay(g, at[0], at[1], false)
			use = plots_at(g, at[0], at[1], _full(g))
	var taken := []
	for s: Dictionary in m.shops:
		if use.has(s.pos) and not taken.has(s.pos): taken.append(s.pos)
		else: s.pos = Vector2i(-1, -1)
	for s: Dictionary in m.shops:
		if s.pos.x >= 0: continue
		var free_ones := use.filter(func(p: Vector2i) -> bool: return not taken.has(p))
		# Whoever comes when the street is full stands wherever there is grass.
		s.pos = free_ones[0] if free_ones else Bazaar.spot(g, taken)
		taken.append(s.pos)

static func spots(g: Dictionary) -> Array: return g.mart.shops.filter(func(s: Dictionary) -> bool: return s.pos.x >= 0).map(func(s: Dictionary) -> Vector2i: return s.pos) if open(g) else []

## Those that stand on the map one is looking at.
static func shops_seen(g: Dictionary) -> Array:
	return g.mart.shops.filter(func(s: Dictionary) -> bool: return s.pos.x >= 0) if g.has("mart") and not Roam.here(g) and not War.on(g) else []

static func door(g: Dictionary, s: Dictionary) -> Vector2i:
	var l: Dictionary = g.mart.lane
	if l:
		for by: Vector2i in ([Vector2i(1, 0), Vector2i(-1, 0)] if l.turn else [Vector2i(0, 1), Vector2i(0, -1)]):
			var o: int = (s.pos + by - l.at).x if l.turn else (s.pos + by - l.at).y
			if o > 0 and o < DEEP and World.reachable(g, s.pos.x + by.x, s.pos.y + by.y): return s.pos + by
	var p: Vector2i = s.pos + Vector2i(0, 2)
	return p if World.reachable(g, p.x, p.y) else s.pos

# --- what is on the shelves ---

static func _restock(g: Dictionary, s: Dictionary) -> void:
	s.at = g.time
	var t: Dictionary = MartLore.TRADES[s.k]
	var fine: int = MartLore.TEMPERS[s.temper].get("fine", 0)
	var good := clampi(s.tier - 1 + int(Rng.chance(g, 0.35)) + int(fine > 0 and Rng.chance(g, 0.5)), 0, 3)
	var out := []
	var piece := func(slot: String, tier: int, much: float) -> void:
		var it := Arms.roll(g, slot, tier)
		out.append(Town._good("item", Items.value(it) * g.market.now.arms * much, "", 1, it))
	match s.k:
		"herb":
			for i in 1 + int(s.tier > 1):
				var k := Furnace.herb(g, 0.2 + 0.15 * s.tier)
				out.append(Town._good("simple", 2.5 if Furnace.SIMPLES[k].power < 3 else 8.0, k))
		"smith":
			for slot: String in ["weapon", "armor"]: piece.call(slot, clampi(good + int(Rng.chance(g, 0.3)), 0, 3), 1.4)
			if s.tier > 1 and Rng.chance(g, 0.3): out.append(Town._good("star", 16))
		"cloth": piece.call("armor", good, 1.25)
		"pill":
			for k: String in ["heal", Rng.pick(g, ["qi", "calm", "clarity"])]: out.append(Town._good("pill", Market.pill_price(g, k) * 1.25 * 2, k, 2))
		"book":
			var book := Items.manual(g, Arts.invent(g, "heart" if Rng.chance(g, 0.4) else "form", Rng.pick(g, Data.ELS), clampi(good, 0, 3), ""))
			out.append(Town._good("item", Items.value(book) * 1.6, "", 1, book))
			if Rng.chance(g, 0.35) and Laws.lost(g): out.append(Town._good("page", 9))
		"curio":
			piece.call("charm", clampi(good, 0, 3), 1.3)
			if Rng.chance(g, 0.4): out.append(Town._good("core", 7, Rng.pick(g, Data.ELS)))
		"beast":
			if Rng.chance(g, 0.35 + 0.1 * s.tier): out.append(Town._good("egg", 14, Rng.pick(g, Data.ELS)))
			out.append(Town._good("core", 7, Rng.pick(g, Data.ELS)))
		"paper":
			if Talisman.open(g) and Talisman.known(g): out.append({"k": "charm", "what": Rng.pick(g, Talisman.known(g)), "n": 1, "price": 5.0 + 2.0 * good, "item": {}, "q": mini(good, 2)})
			if Laws.lost(g): out.append(Town._good("page", 9))
		"pawn":
			for i in 2: piece.call(Rng.pick(g, ["weapon", "armor", "charm"]), clampi(good + int(Rng.chance(g, 0.35)), 0, 3), 0.95)
	s.stock = out

static func good_name(o: Dictionary) -> String: return Talisman.KINDS[o.what].name if o.k == "charm" else Town.good_name(o)

static func good_text(g: Dictionary, o: Dictionary) -> String: return "Drawn by somebody with a steady hand" if o.k == "charm" else Town.good_text(g, o)

static func price(g: Dictionary, s: Dictionary, o: Dictionary) -> int:
	var v: float = o.price * MartLore.TEMPERS[s.temper].dear * (1.0 - clampf(s.regard, -60, 60) * 0.0028)
	if s.owner == "sect": v *= 0.8
	return maxi(1, ceili(v))

static func buy_problem(g: Dictionary, s: Dictionary, o: Dictionary) -> String:
	if o not in s.stock: return "Sold already"
	return "" if g.stock.spirit >= price(g, s, o) else "Not enough spirit stones"

static func buy(g: Dictionary, s: Dictionary, o: Dictionary) -> bool:
	if buy_problem(g, s, o): return false
	var v := price(g, s, o)
	Market.spend(g, "The market street", v)
	s.purse += v * 0.25
	s.regard = minf(100, s.regard + 1.5)
	s.stock.erase(o)
	match o.k:
		"simple": Furnace.add(g, o.what)
		"pill": Furnace.store(g, o.what, o.n, 0)
		"item": g.vault.append(o.item)
		"star": g.star += 1
		"core": g.cores[o.what] = g.cores.get(o.what, 0) + 1
		"egg": Beasts.egg(g, o.what)
		"page": Laws.page(g)
		"charm": g.fu.have[o.what][o.q] += 1
	return true

static func haggle(g: Dictionary, s: Dictionary, o: Dictionary) -> bool:
	if o.get("tried", false): return false
	o.tried = true
	var yes := Rng.chance(g.mart, Bazaar.haggle_odds(g) / 100.0)
	o.price *= 0.75 if yes else 1.15
	s.regard = clampf(s.regard + (0.0 if yes else -4.0), -100, 100)
	return yes

# --- goods by the lot, without a middleman ---

static func _count(g: Dictionary, s: Dictionary) -> int:
	if s.day != today(g):
		s.day = today(g)
		s.moved = 0
	return LOTS * s.tier - int(s.moved)

static func ask(g: Dictionary, s: Dictionary, res: String) -> int: return maxi(bid(g, s, res) + 1, ceili(Market.price(g, res) * 2 * 1.06 * MartLore.TEMPERS[s.temper].dear))

static func bid(g: Dictionary, s: Dictionary, res: String) -> int: return maxi(1, floori(Market.price(g, res) * 2 * 0.92 / maxf(1.0, MartLore.TEMPERS[s.temper].dear)))

static func lot(res: String) -> int: return Market.GOODS[res].lot * 2

static func lot_problem(g: Dictionary, s: Dictionary, res: String, buying: bool) -> String:
	if _count(g, s) <= 0: return "No more today"
	if buying: return "" if g.stock.spirit >= ask(g, s, res) else "Not enough spirit stones"
	return "" if g.stock[res] >= lot(res) else "Not enough %s" % Data.RES_NAME[res].to_lower()

static func trade(g: Dictionary, s: Dictionary, res: String, buying: bool) -> bool:
	if lot_problem(g, s, res, buying): return false
	s.moved += 1
	s.purse += 0.3
	if buying:
		Market.spend(g, "Bought at market", ask(g, s, res))
		g.stock[res] += lot(res)
	else:
		Market.earn(g, "Sold at market", bid(g, s, res))
		g.stock[res] -= lot(res)
	Market._nudge(g, res, 1.06 if buying else 0.94)
	return true

## What the pill shop gives for one of ours, once what we promised and keep is set aside.
static func pill_bid(g: Dictionary, p: String) -> int: return maxi(1, floori(Market.pill_price(g, p) * 0.9))

static func pills_over(g: Dictionary) -> Array:
	return g.pills.keys().filter(func(p: String) -> bool: return g.pills[p] > Market.promised(g, p) and Data.PILLS.has(p))

static func sell_pill(g: Dictionary, s: Dictionary, p: String) -> bool:
	if s.k != "pill" or p not in pills_over(g) or _count(g, s) <= 0: return false
	s.moved += 1
	g.pills[p] -= 1
	Furnace._trim(g, p)
	Market.earn(g, "Sold at market", pill_bid(g, p))
	Market._nudge(g, "pills", 0.98)
	return true

## What dealers in our own street add when we sell gear.
static func gear(g: Dictionary) -> float: return 1.3 if has(g, ["smith", "pawn"]) else 1.0

# --- people of ours in the street ---

static func calls(g: Dictionary, d: Dictionary) -> bool:
	if not g.has("mart") or g.mart.shops.is_empty() or Myself.is_me(d) or d.downed or d.ill or d.has("penance") or d.purse < 2 or d.rest < 30 or g.enemies: return false
	var h := Brain.hour(g)
	if h < 11 or h >= HOURS[1] or (int(d.id) + today(g)) % 3 or d.get("shopped", -1) == today(g): return false
	return open(g) and Mind.reachable(d) and d.mission < 0

static func go(g: Dictionary, d: Dictionary) -> void:
	d.shopped = today(g)
	var s: Dictionary = g.mart.shops[(int(d.id) / 3 + today(g)) % g.mart.shops.size()]
	if s.pos.x < 0: return
	Brain._start(g, d, "browse", door(g, s), 26, {"shop": s.id})
	d.why = "there are shops in the street"

## They look round, spend a little, and take something home that is not always a thing.
static func visit(g: Dictionary, d: Dictionary, t: Dictionary) -> void:
	var s := shop(g, t.shop)
	if s.is_empty() or d.purse < 1: return
	var k: Dictionary = MartLore.TRADES[s.k]
	d.purse -= 1.0
	s.purse += 0.35
	Person.feel(g, d, k.said, k.get("mood", 2), 1.5)
	if k.has("food"): d.food = minf(100, d.food + k.food)
	if k.has("rest"): d.rest = minf(100, d.rest + k.rest)
	if k.has("heal"): d.hp = minf(Person.max_hp(d), d.hp + k.heal)
	if k.has("skill"): Person.learn(d, k.skill[0], k.skill[1])

# --- customers on the road ---

## Somebody who comes up the road to buy something. They are not guests: nobody has to receive them.
static func _comes(g: Dictionary) -> void:
	var m: Dictionary = g.mart
	if m.folk.size() >= 4 + grade(g) * 2 or m.shops.is_empty(): return
	var s: Dictionary = Rng.pick(g, m.shops)
	var o := Hearth.comer(g)
	if o and Hearth.aims(g, o): s = Hearth.aims(g, o)
	if s.pos.x < 0: return
	m.n += 1
	var from: Vector2 = Vector2(Roads.root(g)) if Roads.of(g).get("gate", {}) else Guests.edge(g)
	var way := World.path(g, from, door(g, s))
	if way.is_empty(): return
	m.folk.append({"id": m.n, "person": Hearth.shows(o) if o else Guests.stranger(g), "title": "", "pos": from, "path": way, "stage": "shop", "wait": Rng.i(g, 14, 34), "from": from, "more": Rng.i(g, 0, 2)})
	if o:
		o.last = g.time
		m.folk[-1].home = o.id

static func step(g: Dictionary) -> void:
	if not g.has("mart") or g.mart.folk.is_empty(): return
	for u: Dictionary in g.mart.folk.duplicate():
		if g.enemies and u.stage == "shop":
			u.stage = "out"
			u.path = World.path(g, u.pos, Vector2i(u.from))
		if u.path:
			u.pos = u.pos.move_toward(Vector2(u.path[0]), 0.2 * World.pace(g, u.pos))
			if u.pos.distance_to(Vector2(u.path[0])) < 0.01: u.path.pop_front()
			continue
		if u.has("home") and not u.has("said"):
			u.said = ""
			var o := Hearth.home(g, u.home)
			if o:
				Hearth.arrived(g, o)
				_ours(g, func() -> void: u.said = Hearth.says(g, o))
				Hearth.meets(g, o)
		if u.stage == "out": g.mart.folk.erase(u)
		elif u.wait > 0: u.wait -= 1
		elif u.get("more", 0) > 0:
			# And what do they have over there?
			u.more -= 1
			_ours(g, func() -> void:
				u.path = World.path(g, u.pos, door(g, Rng.pick(g, g.mart.shops))) if g.mart.shops else []
				u.wait = Rng.i(g, 14, 34))
		else:
			u.stage = "out"
			u.path = World.path(g, u.pos, Vector2i(u.from))

static func folk(g: Dictionary) -> Array: return g.mart.folk if g.has("mart") and not Roam.here(g) else []

# --- rumours ---

static func ear(g: Dictionary) -> Dictionary:
	var best := {}
	for s: Dictionary in g.mart.shops: if s.k in ["tea", "inn"] and (best.is_empty() or _sure(s) > _sure(best)): best = s
	return best

static func _sure(s: Dictionary) -> int: return clampi(roundi(58 + MartLore.TEMPERS[s.temper].talk + s.regard * 0.25 + (4 if s.k == "tea" else 0)), 40, 92)

static func tip_problem(g: Dictionary) -> String:
	if ear(g).is_empty(): return "It takes a tea house or an inn"
	if g.mart.asked == today(g): return "Nobody knows more today"
	return "" if g.stock.spirit >= TIP else "Not enough spirit stones"

static func ask_round(g: Dictionary) -> bool:
	if tip_problem(g): return false
	var s := ear(g)
	Market.spend(g, "The market street", TIP)
	g.mart.asked = today(g)
	s.regard = minf(100, s.regard + 1)
	Trade.hear(g)
	return hear(g, _sure(s), keeper(s))

## Somebody says something about a price. Whether it is true shows when the day comes.
static func hear(g: Dictionary, sure: int, by: String) -> bool:
	var said: Array = g.mart.tips.map(func(t: Dictionary) -> String: return Market.NEWS[t.i][1]) + g.market.news.map(func(n: Dictionary) -> String: return n.good)
	var left: Array = range(Market.NEWS.size()).filter(func(i: int) -> bool: return Market.NEWS[i][1] not in said)
	if left.is_empty(): return false
	g.mart.tips.append({"i": Rng.pick(g.mart, left), "sure": sure, "real": Rng.chance(g.mart, sure / 100.0), "by": by, "at": g.time + Rng.i(g.mart, 2, 4) * Data.DAY})
	return true

static func tip_text(g: Dictionary, t: Dictionary) -> String:
	var n: Array = Market.NEWS[t.i]
	return ("%s will be dear in %d days" if n[2] > 1 else "%s will be cheap in %d days") % [Market.good_name(n[1]), maxi(1, ceili((t.at - g.time) / float(Data.DAY)))]

static func _tips(g: Dictionary) -> void:
	for t: Dictionary in g.mart.tips.duplicate():
		if g.time < t.at: continue
		g.mart.tips.erase(t)
		var n: Array = Market.NEWS[t.i]
		if t.real and not g.market.news.any(func(x: Dictionary) -> bool: return x.good == n[1]):
			g.market.news.append({"text": n[0], "good": n[1], "mult": n[2], "until": g.time + 6 * Data.DAY})
			Sim.say(g, "It was true what they said in the street. %s." % n[0], "good")
			note(g, "%s was right" % t.by)
		else:
			Sim.say(g, "Nothing came of what %s had heard." % t.by, "info")
			note(g, "%s was wrong" % t.by)

# --- the great houses ---

static func regard_text(v: float) -> String:
	for r: Array in MartLore.REGARD: if v >= r[0]: return r[1]
	return MartLore.REGARD[-1][1]

static func house(g: Dictionary, id: String, v: float) -> void:
	var h: Dictionary = g.mart.houses
	h[id] = clampf(h[id] + v, -100, 100)
	# What one house gains the other one loses a little of.
	if v > 0: h[MartLore.HOUSES[id].foe] = clampf(h[MartLore.HOUSES[id].foe] - v * 0.35, -100, 100)

## sell: they want goods of ours by a day. buy: they bring us goods, paid beforehand.
static func _offer(g: Dictionary) -> void:
	var m: Dictionary = g.mart
	var from: Array = MartLore.HOUSES.keys().filter(func(id: String) -> bool: return m.houses[id] > -30 and not m.offers.any(func(o: Dictionary) -> bool: return o.house == id))
	if from.is_empty() or m.offers.size() >= 3: return
	var id: String = Rng.pick(g, from)
	var res: String = Rng.pick(g, MartLore.HOUSES[id].res)
	var sell := Rng.chance(g, 0.55)
	var lots := Rng.i(g, 3, 5 + mini(6, grade(g) * 2))
	var kind: float = m.houses[id] * 0.002
	var f := Rng.between(g, 1.05, 1.4) + kind if sell else Rng.between(g, 0.68, 0.88) - kind
	m.n += 1
	m.offers.append({"id": m.n, "house": id, "k": "sell" if sell else "buy", "res": res, "n": lots * Market.GOODS[res].lot, "price": maxi(2, roundi(Market.price(g, res) * lots * f)), "days": Rng.i(g, 4, 8), "until": g.time + 3 * Data.DAY})

static func risk(g: Dictionary, id: String) -> int: return clampi(roundi(14 - g.mart.houses[id] * 0.12 + (8 if g.wars else 0)), 3, 30)

static func deal_problem(g: Dictionary, o: Dictionary) -> String:
	if g.mart.deals.size() >= MOST_DEALS: return "We have promised enough already"
	return "Not enough spirit stones" if o.k == "buy" and g.stock.spirit < o.price else ""

static func shake(g: Dictionary, o: Dictionary) -> bool:
	if deal_problem(g, o) or not g.mart.offers.has(o): return false
	g.mart.offers.erase(o)
	o.due = g.time + o.days * Data.DAY
	if o.k == "buy":
		Market.spend(g, "Contracts", o.price)
		o.lost = Rng.chance(g.mart, risk(g, o.house) / 100.0)
	g.mart.deals.append(o)
	return true

static func deliver_problem(g: Dictionary, o: Dictionary) -> String:
	return "" if g.stock[o.res] >= o.n else "Not enough %s" % Data.RES_NAME[o.res].to_lower()

static func deliver(g: Dictionary, o: Dictionary) -> bool:
	if o.k != "sell" or deliver_problem(g, o) or not g.mart.deals.has(o): return false
	g.mart.deals.erase(o)
	g.stock[o.res] -= o.n
	Market.earn(g, "Contracts", o.price)
	house(g, o.house, 7)
	note(g, "We kept our word to %s" % _the(o.house))
	return true

static func _deals(g: Dictionary) -> void:
	for o: Dictionary in g.mart.deals.duplicate():
		if g.time < o.due: continue
		if o.k == "sell":
			if deliver(g, o):
				Sim.say(g, "%s came for the goods: %d %s, for %d spirit stones." % [MartLore.HOUSES[o.house].name, o.n, Data.RES_NAME[o.res].to_lower(), o.price], "good")
				continue
			g.mart.deals.erase(o)
			house(g, o.house, -18)
			g.fame = maxi(0, g.fame - 2)
			Sim.say(g, "%s came for the goods, and there were none. It will be talked about." % MartLore.HOUSES[o.house].name, "bad")
			note(g, "We broke our word to %s" % _the(o.house))
			continue
		g.mart.deals.erase(o)
		if o.lost:
			var back := roundi(o.price * (0.6 if g.mart.houses[o.house] >= 20 else 0.3))
			Market.earn(g, "Contracts", back)
			Sim.say(g, "The carts of %s were robbed on the way. They gave back %d spirit stones." % [_the(o.house), back], "bad")
			continue
		g.stock[o.res] += o.n
		house(g, o.house, 5)
		Sim.say(g, "The carts of %s are here: %d %s." % [_the(o.house), o.n, Data.RES_NAME[o.res].to_lower()], "good")

# --- under the hammer ---

static func sale_problem(g: Dictionary) -> String:
	if grade(g) < 1: return "It takes a lane of shops first"
	if today(g) < g.mart.sale_day: return "The next sale is in %d days" % (g.mart.sale_day - today(g))
	return "" if g.event.is_empty() and g.enemies.is_empty() and not lots(g).is_empty() else "There is nothing to sell now"

static func lots(g: Dictionary) -> Array:
	var out: Array = g.vault.filter(func(it: Dictionary) -> bool: return not it.has("kin") and Items.value(it) >= 3)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Items.value(a) > Items.value(b))
	return out

static func _buyer(g: Dictionary, not_ := "") -> String:
	var all: Array = g.sects.keys().filter(func(id: String) -> bool: return id != not_ and g.sects[id].rel > -40 and g.sects[id].wealth > 10)
	return Rng.pick(g.mart, all) if all and Rng.chance(g.mart, 0.8) else ""

static func buyer_name(id: String) -> String: return "the %s" % Sects.ALL[id].name if id else "somebody behind a screen"

static func begin_sale(g: Dictionary, it: Dictionary) -> bool:
	if sale_problem(g) or not g.vault.has(it): return false
	g.mart.sale_day = today(g) + SALE
	var by := _buyer(g)
	g.event = {"id": "mart", "k": "sale", "it": it.id, "bid": maxi(1, roundi(Items.value(it) * g.market.now.arms * Rng.between(g.mart, 0.55, 0.8))), "by": by, "calls": 0, "cold": false}
	return true

static func call_odds(g: Dictionary, e: Dictionary) -> int:
	return clampi(74 - 13 * int(e.calls) + 3 * grade(g), 12, 90)

static func _piece(g: Dictionary, id: int) -> Dictionary:
	for it: Dictionary in g.vault: if it.id == id: return it
	return {}

static func _sold(g: Dictionary, it: Dictionary, e: Dictionary) -> void:
	g.vault.erase(it)
	Market.earn(g, "Under the hammer", e.bid)
	g.mart.custom += 6
	if e.by:
		Sects.change(g, e.by, 3, "They bought what they wanted at our sale")
		g.sects[e.by].wealth = maxf(0, g.sects[e.by].wealth - e.bid * 0.2)
	if it.get("unique", ""): Relics.goes(g, it.unique, e.by if e.by else g.sects.keys()[0], "Sold under the hammer at %s" % g.sect)
	note(g, "%s went for %d under the hammer" % [it.name, e.bid])

# --- the matters of the street ---

static func moment_problem(g: Dictionary, k: String, s: Dictionary) -> bool:
	var m: Dictionary = MartLore.MOMENTS[k]
	return m.has("needs") and s.k not in m.needs or m.has("temper") and s.temper not in m.temper

static func _matter(g: Dictionary) -> void:
	var m: Dictionary = g.mart
	if g.time >= m.night and grade(g) >= 1:
		m.night = g.time + Rng.i(g, 9, 14) * Data.DAY
		g.event = {"id": "mart", "k": "night"}
		return
	var some := []
	for s: Dictionary in m.shops:
		if s.owner == "sect": continue
		for k: String in MartLore.MOMENTS: if not moment_problem(g, k, s) and k not in m.get("lately", []): some.append([k, s.id])
	if some.is_empty(): return
	var x: Array = Rng.pick(g, some)
	m.lately = (m.get("lately", []) + [x[0]]).slice(-7)
	g.event = {"id": "mart", "k": "moment", "m": x[0], "shop": x[1]}

static func _over(g: Dictionary, e: Dictionary) -> bool:
	if not open(g): return true
	match e.k:
		"moment": return shop(g, e.shop).is_empty()
		"sale": return _piece(g, e.it).is_empty()
	return false

## Two purses on the table cannot wait.
static func heavy(e: Dictionary) -> bool: return e.k == "night"

static func _worse(g: Dictionary, fx: Dictionary) -> String:
	for res: String in fx.get("lose", {}): if g.stock[res] < fx.lose[res]: return "Not enough %s" % Data.RES_NAME[res].to_lower()
	return "No bed is free" if fx.has("guest") and Admission.free_beds(g) <= 0 else ""

static func fx_text(x: Dictionary) -> String:
	var out := []
	if x.has("gain"): out.append("gain " + Sim.cost_text(x.gain))
	if x.has("lose"): out.append("lose " + Sim.cost_text(x.lose))
	for k: Array in [["custom", "custom %+d"], ["order", "peace of the street %+d"], ["fame", "fame %+d"], ["virtue", "virtue %+d"], ["mood", "everybody's mood %+d"], ["regard", "the keeper's opinion of us %+d"], ["purse", "the shop's purse %+d"]]:
		if x.has(k[0]): out.append(k[1] % x[k[0]])
	if x.has("tip"): out.append("a rumour, sure to %d%%" % x.tip)
	if x.has("guest"): out.append("somebody joins us")
	if x.has("piece"): out.append("a weapon for our stores")
	if x.has("shut"): out.append("the shop closes")
	var s := ", ".join(out)
	return s[0].to_upper() + s.substr(1)

static func _do(g: Dictionary, s: Dictionary, x: Dictionary) -> void:
	var m: Dictionary = g.mart
	for res: String in x.get("gain", {}):
		if res == "spirit": Market.earn(g, "The market street", x.gain[res])
		else: g.stock[res] += x.gain[res]
	for res: String in x.get("lose", {}):
		if res == "spirit": Market.spend(g, "The market street", mini(x.lose[res], int(g.stock.spirit)))
		else: g.stock[res] = maxi(0, g.stock[res] - x.lose[res])
	m.custom = maxf(0, m.custom + x.get("custom", 0))
	m.order = clampf(m.order + x.get("order", 0), 0, 100)
	g.fame = maxi(0, g.fame + x.get("fame", 0))
	g.virtue = clampf(g.virtue + x.get("virtue", 0), -100, 100)
	if x.has("mood"): for d: Dictionary in Person.folk(g): Person.feel(g, d, "The talk of the street", x.mood, 2)
	if s:
		s.regard = clampf(s.regard + x.get("regard", 0), -100, 100)
		s.purse += x.get("purse", 0)
	if x.has("tip"): hear(g, x.tip, keeper(s))
	if x.has("piece"): _ours(g, func() -> void: g.vault.append(Arms.roll(g, "weapon", x.piece)))
	if x.has("guest"): _ours(g, func() -> void: Admission.join(g, Admission.applicant(g)))
	if x.has("shut"): close(g, s, "the master's word")

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	if _over(g, e): return {"title": "The market street 坊市", "text": "There was something to decide here. Time has done it for you.", "options": [["Let it rest", "Nobody asks again", true]]}
	match e.k:
		"sale":
			var it := _piece(g, e.it)
			var text := "%s lies on red cloth. %s bids %d spirit stones." % [it.name, Items.cap(buyer_name(e.by)), e.bid]
			if e.cold: text = "%s lies on red cloth. The others have sat down again. The last bid is %d spirit stones." % [it.name, e.bid]
			var opts := [["Let it go for %d" % e.bid, "It is worth about %d" % Market.gear_price(g, it), true]]
			opts.append(["Take it off the cloth", "It stays in our stores", true])
			if not e.cold: opts.insert(1, ["Raise the hammer once more", "%d%%: somebody bids more. Otherwise the bid falls by a third" % call_odds(g, e), true])
			return {"title": "Under the hammer 拍卖", "text": text, "options": opts}
		"night":
			var opts: Array = MartLore.LAMPS.map(func(l: Dictionary) -> Array: return [l.name, "%s. Lose %d spirit stones. %d%%: it is worth having" % [l.text, l.price, l.good], g.stock.spirit >= l.price])
			var w := watcher(g)
			opts.append(["Send in %s with ten lanterns" % Lives.short(w), fx_text({"order": 15, "custom": -8, "virtue": 3}), true] if w else ["Somebody should clear this up", "Nobody keeps the peace of the street", false])
			opts.append(["Go home to bed", "Nothing is bought and nothing is seen", true])
			return {"title": "The market without lamps 黑市", "text": "It is the dark of the moon. Behind the street people are standing in the dark with things under their coats. Three of them have brought a lamp. Nobody says a price twice.", "options": opts}
	var s := shop(g, e.shop)
	var m: Dictionary = MartLore.MOMENTS[e.m]
	return {"title": m.title, "text": m.text % keeper(s), "options": m.opts.map(func(o: Array) -> Array:
		var no := _worse(g, o[1])
		var t := fx_text(o[1])
		if o.size() > 3: t = "%d%%: %s. Otherwise: %s" % [o[3], t.to_lower(), fx_text(o[4]).to_lower()]
		return [o[0], no if no else t, no == ""])}

static func choose(g: Dictionary, i: int) -> void:
	var v := view(g)
	if i < 0 or i >= v.options.size() or not v.options[i][2]: return
	var e: Dictionary = g.event
	g.event = {}
	if _over(g, e): return
	match e.k:
		"sale": _hammer(g, e, i)
		"night": _lamp(g, i)
		"moment":
			var s := shop(g, e.shop)
			var o: Array = MartLore.MOMENTS[e.m].opts[i]
			var well: bool = o.size() <= 3 or Rng.chance(g.mart, o[3] / 100.0)
			var title_: String = MartLore.MOMENTS[e.m].title
			_do(g, s, o[1] if well else o[4])
			note(g, title_)
			Sim.say(g, "%s: %s" % [title_, o[2] if well else o[5]], "good" if well else "bad")

static func _hammer(g: Dictionary, e: Dictionary, i: int) -> void:
	var it := _piece(g, e.it)
	if i == 0:
		_sold(g, it, e)
		Sim.say(g, "%s went to %s for %d spirit stones." % [it.name, buyer_name(e.by), e.bid], "good")
		return
	if i == 2 or e.cold:
		Sim.say(g, "%s was taken off the cloth again. Somebody coughed." % it.name, "info")
		return
	if Rng.chance(g.mart, call_odds(g, e) / 100.0):
		e.bid = maxi(e.bid + 1, roundi(e.bid * Rng.between(g.mart, 1.2, 1.4)))
		e.by = _buyer(g, e.by)
		e.calls += 1
	else:
		e.bid = maxi(1, roundi(e.bid * 0.67))
		e.cold = true
	g.event = e

static func _lamp(g: Dictionary, i: int) -> void:
	var m: Dictionary = g.mart
	if i == 4: return
	if i == 3:
		_do(g, {}, {"order": 15, "custom": -8, "virtue": 3})
		Sim.say(g, "When the lanterns came there was nobody there. There were eleven coats.", "good")
		return
	var l: Dictionary = MartLore.LAMPS[i]
	Market.spend(g, "The market street", l.price)
	if not Rng.chance(m, l.good / 100.0):
		if Rng.chance(m, 0.5):
			Sim.say(g, "By daylight it was a brick, wrapped with great care.", "bad")
			return
		var from := _buyer(g)
		if from: Sects.change(g, from, -5, "We bought what was stolen from them")
		Sim.say(g, "It had a name scratched into it, and the owner came for it before breakfast." + (" They were from the %s." % Sects.ALL[from].name if from else ""), "bad")
		return
	_ours(g, func() -> void: _prize(g, i))

static func _prize(g: Dictionary, i: int) -> void:
	var what: String = Rng.pick(g, [["simple", "core", "piece"], ["core", "egg", "piece", "piece"], ["book", "piece", "piece", "page", "star"]][i])
	if what == "page" and Laws.lost(g).is_empty(): what = "piece"
	match what:
		"simple":
			var k := Furnace.herb(g, 1.0)
			Furnace.add(g, k)
			Sim.say(g, "Under the cloth: %s. Somebody must have gone a long way for that." % Furnace.SIMPLES[k].name.to_lower(), "good")
		"core":
			var el: String = Rng.pick(g, Data.ELS)
			g.cores[el] = g.cores.get(el, 0) + 1 + i
			Sim.say(g, "Under the cloth, still warm: %s, %d of them." % [Furnace.core_name(el).to_lower(), 1 + i] if i else "Under the cloth, still warm: %s." % Furnace.core_name(el).to_lower(), "good")
		"egg": Beasts.egg(g, "", "Under the cloth")
		"star":
			g.star += 1
			Sim.say(g, "Under the cloth lay a piece of star iron, as heavy as a child.", "good")
		"page":
			Laws.page(g, 2)
			Sim.say(g, "Under the cloth lay two pages of a lost law.", "good")
		"book":
			var id := Arts.invent(g, "heart" if Rng.chance(g, 0.5) else "form", Rng.pick(g, Data.ELS), Rng.i(g, 1, 3), "")
			Arts.shelve(g, id)
			Sim.say(g, "Under the cloth lay a book, with the name of its owner cut out: %s." % g.arts[id].name, "good")
		"piece":
			var it := Arms.roll(g, Rng.pick(g, ["weapon", "armor", "charm"]), mini(3, MartLore.LAMPS[i].tier + int(Rng.chance(g, 0.4))))
			g.vault.append(it)
			Sim.say(g, "Under the cloth lay %s (%s)." % [it.name, Items.tier_text(it)], "good")

# --- one day in the street ---

static func daily(g: Dictionary) -> void:
	if not open(g):
		if g.has("mart"): g.mart.folk = []
		return
	_ours(g, func() -> void: _day(g))

static func _day(g: Dictionary) -> void:
	var m: Dictionary = g.mart
	m.folk = m.folk.filter(func(u: Dictionary) -> bool: return u.stage == "shop" or not u.path.is_empty())
	_ground(g)
	for s: Dictionary in m.shops:
		# Whoever died or left has nobody to see to it.
		if s.who >= 0 and Person.any(g, s.who).is_empty():
			s.who = -1
			if s.owner == "ours": s.owner = "them"
	if m.fad.is_empty() or g.time >= m.fad.until: m.fad = {"k": Rng.pick(g, MartLore.TRADES.keys()), "until": g.time + 6 * Data.DAY}
	var n := crowd(g)
	var took := 0.0
	var due := 0.0
	var days: Array = m.shops.map(func(s: Dictionary) -> Dictionary: return day_of(g, s))
	for i in m.shops.size():
		var s: Dictionary = m.shops[i]
		took += days[i].took
		due += rent(g, s)
		s.purse += days[i].net
		s.low = s.low + 1 if s.purse < 0 else 0
		s.luck = clampf(lerpf(s.get("luck", 1.0), 1.0, 0.06) + Rng.between(g, -0.16, 0.15), 0.4, 1.45)
		if s.owner == "sect" and s.purse > 6:
			Market.earn(g, "Our own shops", s.purse - 6)
			s.purse = 6.0
		elif s.owner == "ours" and s.purse > 8:
			var d := Person.any(g, s.who)
			if d: d.purse += s.purse - 8
			s.purse = 8.0
		s.regard = lerpf(s.regard, 6.0 if m.rent == 0 else (0.0 if m.rent == 1 else -8.0), 0.02)
	if due: Market.earn(g, "Rents of the street", due)
	m.trend = signi(roundi(n * 0.2 - m.custom * 0.03))
	m.custom = maxf(0, m.custom * 0.97 + n * 0.2)
	m.last = {"n": n, "took": took, "rent": due}
	_peace(g, n)
	for s: Dictionary in m.shops.duplicate():
		if s.low >= 3:
			close(g, s, "nobody came")
			Sim.say(g, "The shutters stay down in the market street: %s. Nobody had come for days." % title(s).to_lower(), "bad")
		elif s.tier < 3 and s.owner in ["them", "sect", "ours"] and _may_grow(s):
			s.tier += 1
			m.custom += 8
			Sim.say(g, "They have broken through the wall and taken the room next door: %s." % title(s).to_lower(), "good")
			note(g, "%s has grown" % title(s))
		if g.time - s.at >= SHELF * Data.DAY: _restock(g, s)
	_asks(g)
	_tips(g)
	_deals(g)
	m.offers = m.offers.filter(func(o: Dictionary) -> bool: return o.until > g.time)
	if m.shops.size() >= 2 and Rng.chance(g, 0.3): _offer(g)
	if ear(g) and m.tips.is_empty() and Rng.chance(g, 0.12): hear(g, _sure(ear(g)) - 8, keeper(ear(g)))
	if g.event or g.enemies or g.guests.any(func(u: Dictionary) -> bool: return u.stage != "tour") or g.raid_warned or Saga._busy(g) or m.shops.is_empty() or g.time < m.next: return
	m.next = g.time + Rng.i(g, 5, 8) * Data.DAY
	_matter(g)

## A shop of the sect, or of one of ours, grows with its years instead of its purse, which goes to its owner.
static func _may_grow(s: Dictionary) -> bool:
	if s.owner == "them":
		if s.purse < GROWS[s.tier - 1]: return false
		s.purse -= GROWS[s.tier - 1] * 0.7
		return true
	s.good = s.get("good", 0) + (1 if s.purse >= 6 else -1)
	if s.good < 14 * s.tier: return false
	s.good = 0
	return true

static func calm_at(g: Dictionary) -> float:
	var v := 52.0 - crowd(g) * 0.22 - (4.0 if g.mart.rent == 2 else 0.0)
	for s: Dictionary in g.mart.shops: v += MartLore.TEMPERS[s.temper].order
	var w := watcher(g)
	if w: v += 14.0 + minf(18.0, w.skills.combat * 0.8) + minf(8.0, w.skills.talk * 0.5)
	return clampf(v, 0, 100)

static func _peace(g: Dictionary, n: int) -> void:
	var m: Dictionary = g.mart
	m.order = lerpf(m.order, calm_at(g), 0.12)
	var w := watcher(g)
	if w: Person.learn(w, "talk", 0.4)
	if n < 10 or not Rng.chance(g, clampf((55.0 - m.order) / 160.0, 0.0, 0.3)): return
	var s: Dictionary = Rng.pick(g, m.shops)
	s.purse -= 2.0
	s.regard = maxf(-100, s.regard - 4)
	m.custom = maxf(0, m.custom - 4)
	Sim.say(g, "There were thieves in the market street last night: %s." % title(s).to_lower(), "bad")
	note(g, "%s was robbed" % title(s))

static func order_text(v: float) -> String:
	return "One could leave a purse on the ground" if v >= 80 else ("It is peaceful" if v >= 55 else ("Purses disappear now and then" if v >= 35 else "Nobody goes there alone after dark"))

static func _asks(g: Dictionary) -> void:
	var m: Dictionary = g.mart
	m.asks = m.asks.filter(func(a: Dictionary) -> bool: return a.until > g.time and (a.who < 0 or not Person.any(g, a.who).is_empty()))
	if room_left(g) <= 0 or m.asks.size() >= 3: return
	# The first ones come at once: an empty street is no street.
	if m.shops.size() + m.asks.size() >= 2 and not Rng.chance(g, 0.45): return
	var a := {}
	var rich: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return g.disciples.has(d) and not Myself.is_me(d) and d.purse >= SAVED and Mind.temper(d).social > 0.45 and not (m.shops + m.asks).any(func(s: Dictionary) -> bool: return s.who == d.id))
	var fond: Array = m.houses.keys().filter(func(id: String) -> bool: return m.houses[id] >= 15 and not (m.shops + m.asks).any(func(s: Dictionary) -> bool: return s.owner == id))
	if rich and Rng.chance(g, 0.3):
		var d: Dictionary = Rng.pick(g, rich)
		a = _make(g, _trade(g), "ours", d.id)
	elif fond and Rng.chance(g, 0.5):
		var id: String = Rng.pick(g, fond)
		a = _make(g, _trade(g, MartLore.HOUSES[id].brings), id, -1, 2)
	else: a = _make(g, _trade(g))
	m.asks.append(a)
	Sim.say(g, "Somebody would like a plot in the market street: %s." % title(a).to_lower(), "info")

static func hourly(g: Dictionary) -> void:
	if not open(g) or not Precinct.home(g) or g.mart.shops.is_empty() or g.enemies or g.raid_warned or War.on(g): return
	var h := int(Brain.hour(g))
	if h < HOURS[0] or h >= HOURS[1] or Sim.weather(g) == "rain" and h % 2: return
	# As many as the day brings, spread over the hours the street is open, though not all of them are seen.
	_ours(g, func() -> void:
		var n := crowd(g) / float(HOURS[1] - HOURS[0])
		for i in floori(n) + int(Rng.chance(g, fmod(n, 1.0))): _comes(g))
