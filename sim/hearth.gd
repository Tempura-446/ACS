class_name Hearth
## Everybody has a life 众生. The people who come up our road to buy live somewhere, from something, with somebody. They get rich and go
## under, their children grow up and their old ones die, and they remember how they were treated. The towns they live in grow and shrink
## by how they are fed, and where a road is quiet, new villages settle along it.
##
## g.folks: {rng, n, homes [], towns {site: {souls, was, said}}, next (the next matter), did {matter: when it last came}, later [{at, key, home, who, town}],
## asked {trade: how often somebody wanted it here and found none}, built [sites of new villages], built_at}
## A home: id, site, work, who (the head: a person like any other), fam, kin [{name, r, born, gift, at ("" at home, "us", "own" a house of their own, "gone")}], purse 0..100,
## luck, regard -100..100, mem [[t, text, v]], wish {k, until}, seen (visits), last, sent, shop, low, was, did [matters], wait {}

const HOMES := 22
const MOST := 40
const EVERY := [4.0, 6.5]  ## days between two matters
const GIFT := {"rice": 8}
const GIFT_REST := 5  ## days before the same family is sent something again
const VILLAGES := 3
const REST := 22  ## days before the same kind of matter comes again, from another family

static func begin(g: Dictionary) -> void:
	Below.begin(g)
	if g.has("folks"): return
	g.folks = {"rng": hash(int(g.seed) * 149 + 3607) & 0xffffffff, "n": 0, "homes": [], "towns": {}, "next": g.time + 5 * Data.DAY, "did": {}, "later": [], "asked": {}, "built": [], "built_at": g.time}
	_ours(g, func() -> void:
		var near := _places(g)
		for i in HOMES: _add(g, near[mini(int(pow(Rng.f(g), 1.6) * near.size()), near.size() - 1)]))

## With its own dice, so that who buys a cabbage changes nothing else in the world.
static func _ours(g: Dictionary, what: Callable) -> void:
	var keep: int = g.rng
	g.rng = g.folks.rng
	what.call()
	g.folks.rng = g.rng
	g.rng = keep

static func on(g: Dictionary) -> bool: return g.has("folks")

static func open(g: Dictionary) -> bool: return on(g) and known(g).size() > 0

static func people_of(g: Dictionary) -> Array: return g.folks.homes.map(func(o: Dictionary) -> Dictionary: return o.who) if on(g) else []

static func home(g: Dictionary, id: int) -> Dictionary:
	if on(g): for o: Dictionary in g.folks.homes: if o.id == id: return o
	return {}

## The families we have met, those who think most of us first and those who think least of us last.
static func known(g: Dictionary) -> Array:
	var out: Array = g.folks.homes.filter(func(o: Dictionary) -> bool: return o.seen > 0)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.regard > b.regard or a.regard == b.regard and a.id < b.id)
	return out

## The towns within reach, the nearest first.
static func _places(g: Dictionary) -> Array:
	var out: Array = Trade.towns(g).filter(func(s: Dictionary) -> bool: return s.kind == "village")
	var far := func(s: Dictionary) -> float: return Vector2(s.x, s.y).distance_squared_to(Region.HOME)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return far.call(a) < far.call(b))
	return out.slice(0, 7)

# --- families ---

static func _add(g: Dictionary, s: Dictionary, work := "") -> Dictionary:
	var p := Person.create(g, Vector2.ZERO)
	for again in 24:
		if not people_of(g).any(func(o: Dictionary) -> bool: return Lives.short(o) == Lives.short(p) or again < 12 and o.name.get_slice(" ", 0) == p.name.get_slice(" ", 0)): break
		p = Person.create(g, Vector2.ZERO)
	var years := Rng.i(g, 24, 56)
	p.born = g.time - years * Data.YEAR
	g.folks.n += 1
	var o := {"id": g.folks.n, "site": s.id, "work": work if work else Rng.pick(g, HearthLore.WORK.keys()), "who": p, "fam": p.name.get_slice(" ", 0), "kin": [], "purse": Rng.between(g, 24, 58), "luck": 0.0, "regard": 0.0, "mem": [],
		"wish": {}, "seen": 0, "last": -9999, "sent": -9999, "shop": -1, "low": 0, "was": 1, "did": [], "wait": {}}
	if Rng.chance(g, 0.75): _kin(g, o, Rng.pick(g, ["wife", "husband"]), years + Rng.i(g, -5, 4))
	for i in Rng.i(g, 0, 3): _kin(g, o, "child", Rng.i(g, 1, maxi(2, mini(22, years - 20))))
	if years < 48 and Rng.chance(g, 0.4): _kin(g, o, "parent", years + Rng.i(g, 22, 30))
	g.folks.homes.append(o)
	return o

static func _kin(g: Dictionary, o: Dictionary, r: String, years: int) -> Dictionary:
	var name := ""
	for again in 30:
		name = Rng.pick(g, Data.NAME_B)
		if name != Lives.short(o.who) and not o.kin.any(func(k: Dictionary) -> bool: return k.name == name) and not Person.everyone(g).any(func(d: Dictionary) -> bool: return Lives.short(d) == name): break
	var k := {"name": name, "r": r, "born": g.time - years * Data.YEAR, "gift": Rng.i(g, 72, 95) if r == "child" and Rng.chance(g, 0.22) else 0, "at": ""}
	o.kin.append(k)
	return k

static func age(g: Dictionary, k: Dictionary) -> int: return int((g.time - k.born) / float(Data.YEAR))

static func at_home(o: Dictionary, r := "") -> Array: return o.kin.filter(func(k: Dictionary) -> bool: return k.at == "" and (r == "" or k.r == r))

static func kid(o: Dictionary, name: String) -> Dictionary:
	for k: Dictionary in o.kin: if k.name == name: return k
	return {}

static func town(g: Dictionary, o: Dictionary) -> Dictionary: return Region.site(g, o.site)

## What the place is called where they live now.
static func where(g: Dictionary, o: Dictionary) -> String: return g.below.name if Below.lives(o) else town(g, o).name

static var _matters := {}
static func matters() -> Dictionary:
	if _matters.is_empty(): _matters = HearthLore.LIST.merged(BelowLore.LIST)
	return _matters

static func remember(g: Dictionary, o: Dictionary, text: String, v := 0.0) -> void:
	o.mem.push_front([g.time, text, v])
	# What weighs most stays longest.
	if o.mem.size() > 8:
		var least := 1
		for i in range(1, o.mem.size()): if absf(o.mem[i][2]) <= absf(o.mem[least][2]): least = i
		o.mem.remove_at(least)

static func like(o: Dictionary, v: float) -> void: o.regard = clampf(o.regard + v, -100, 100)

static func lives(o: Dictionary) -> int:
	for i in HearthLore.LIVES.size(): if o.purse >= HearthLore.LIVES[i][0]: return i
	return HearthLore.LIVES.size() - 1

static func lives_text(o: Dictionary) -> String: return HearthLore.LIVES[lives(o)][1]

static func regard_text(v: float) -> String:
	for x: Array in HearthLore.REGARD: if v >= x[0]: return x[1]
	return HearthLore.REGARD[-1][1]

static func work_text(g: Dictionary, o: Dictionary) -> String: return "%s at %s" % [HearthLore.WORK[o.work].name, where(g, o)]

## Those of a family who have joined us.
static func ours(g: Dictionary, o: Dictionary) -> Array: return Person.everyone(g).filter(func(d: Dictionary) -> bool: return d.get("hearth", -1) == o.id)

# --- towns ---

static func souls_of(g: Dictionary, s: Dictionary) -> Dictionary:
	var key := str(s.id)
	if not g.folks.towns.has(key):
		var n: int = HearthLore.SOULS.get(s.get("sort", "seat" if s.kind == "seat" else ""), HearthLore.SOULS[""])
		n = roundi(n * (0.85 + 0.3 * (absi(hash(s.name)) % 100) / 100.0))
		g.folks.towns[key] = {"souls": float(n), "was": float(n), "said": 1.0}
	return g.folks.towns[key]

static func grown(g: Dictionary, s: Dictionary) -> float:
	var t := souls_of(g, s)
	return t.souls / t.was

## How much more a town buys and sells than it once did.
static func size(g: Dictionary, s: Dictionary) -> float: return clampf(sqrt(grown(g, s)), 0.6, 1.6) if on(g) else 1.0

static func grows_text(v: float) -> String:
	for x: Array in HearthLore.GROWS: if v >= x[0]: return x[1]
	return HearthLore.GROWS[-1][1]

## What a town gains or loses in a day, and why: [[why, percent], …].
static func pulls(g: Dictionary, s: Dictionary) -> Array:
	var out := []
	var t := Trade.of(g, s)
	var rice: float = t.has.rice
	if rice < Trade.SHORT: out.append(["There is not enough rice", -1.2])
	elif rice > 0.85: out.append(["Nobody goes hungry", 0.35])
	if Nine.on(g) and Nine.affair(g, s.id): out.append(["Trouble in the place", -0.6])
	if Afoot.hurt(g, s): out.append(["The beasts have been there", -0.8])
	if g.wars: out.append(["War on the roads", -0.15])
	if t.branch: out.append(["Our house there gives work", 0.3])
	if t.name >= 30: out.append(["Our carts come and go", 0.2])
	if s.get("wing", false): out.append(["It is under our wing", 0.2])
	if s.owner == "us": out.append(["We keep the peace there", 0.2])
	return out

static func change(g: Dictionary, s: Dictionary) -> float: return pulls(g, s).reduce(func(v: float, x: Array) -> float: return v + x[1], 0.0)

## Whether the towns round us do well, and so how many of their people have silver to spend here.
static func custom(g: Dictionary) -> int:
	if not on(g): return 0
	var near := _places(g)
	if near.is_empty(): return 0
	return clampi(roundi((near.reduce(func(v: float, s: Dictionary) -> float: return v + grown(g, s), 0.0) / near.size() - 1.0) * 12), -4, 8)

static func _towns(g: Dictionary) -> void:
	for s: Dictionary in Trade.towns(g):
		var t := souls_of(g, s)
		t.souls = clampf(t.souls * (1.0 + change(g, s) / 100.0), t.was * 0.4, t.was * (6.0 if s.id in g.folks.built else 2.4))
		var v := grown(g, s)
		if not s.known: continue
		if v >= t.said * 1.35:
			t.said = v
			Sim.say(g, "%s has grown. They have built a second row of houses, and are arguing about a name for the street." % s.name, "good")
		elif v <= t.said * 0.75:
			t.said = v
			Sim.say(g, "People are leaving %s. The last ones out have tied the shutters down." % s.name, "bad")

# --- every day ---

static func daily(g: Dictionary) -> void:
	if not on(g) or not Region.open(g): return
	_ours(g, func() -> void:
		_towns(g)
		for o: Dictionary in g.folks.homes.duplicate(): _day(g, o)
		var near := _places(g)
		if g.folks.homes.filter(func(o: Dictionary) -> bool: return not Below.lives(o)).size() < HOMES + 4 * g.folks.built.size() and near: _add(g, Rng.pick(g, near)))

## Why a purse fills or empties, for the page: [[why, how much], …].
static func fortune(g: Dictionary, o: Dictionary) -> Array:
	if Below.lives(o): return Below.fortune(g, o) + _own(g, o)
	var s := town(g, o)
	var out := []
	var has: Dictionary = Trade.of(g, s).has
	if has.rice < Trade.SHORT: out.append(["Rice is dear at home", -2.6])
	var by: String = HearthLore.WORK[o.work].lives
	if by and by != "rice" and has[by] < Trade.SHORT: out.append(["There is nothing to work with", -1.6])
	elif by and has[by] > 1.15: out.append(["The work goes well", 0.9])
	if change(g, s) < -0.5: out.append(["People are leaving the town", -0.8])
	elif change(g, s) > 0.5: out.append(["The town is growing", 0.6])
	if Trade.of(g, s).branch: out.append(["Our house there buys from them", 0.5])
	return out + _own(g, o)

## What does not hang on the place where they live.
static func _own(g: Dictionary, o: Dictionary) -> Array:
	var out := []
	if o.shop >= 0:
		var x := Mart.shop(g, o.shop)
		if x: out.append(["Their shop in our street", 1.4 if x.low == 0 else -1.6])
	if absf(o.luck) >= 0.4: out.append(["A run of good luck" if o.luck > 0 else "A run of bad luck", snappedf(o.luck, 0.1)])
	return out

static func _day(g: Dictionary, o: Dictionary) -> void:
	o.luck = clampf(o.luck * 0.93 + Rng.between(g, -0.62, 0.62), -3.0, 3.0)
	o.purse += fortune(g, o).reduce(func(v: float, x: Array) -> float: return v + x[1], 0.0) + (42.0 - o.purse) * 0.02
	o.purse = clampf(o.purse, 0, 100)
	o.regard = move_toward(o.regard, 0, 0.12)
	if o.wish and o.wish.until < g.time: o.wish = {}
	if o.wish.is_empty() and Rng.chance(g, 0.3): o.wish = {"k": Rng.pick(g, HearthLore.WORK[o.work].wants), "until": g.time + 5 * Data.DAY}
	var s := town(g, o)
	var now := 2 if o.purse >= 70 else (0 if o.purse < 9 else 1)
	if now != o.was:
		if now == 2: remember(g, o, HearthLore.MEM.up)
		elif now == 0: remember(g, o, HearthLore.MEM.hunger if Trade.of(g, s).has.rice < Trade.SHORT else HearthLore.MEM.down)
		o.was = now
	_years(g, o)
	_shop(g, o)
	_ready(g, o)
	o.low = o.low + 1 if o.purse < 3 else 0
	# Nobody we have ever seen: another family lives there now. Those we know come to the gate first, see "ruin".
	if o.low >= (4 if o.seen == 0 else 9): _gone(g, o)

## Births, birthdays and the end of a life.
static func _years(g: Dictionary, o: Dictionary) -> void:
	for k: Dictionary in o.kin.duplicate():
		if k.at: continue
		var n := age(g, k)
		if k.r == "child" and n >= 18 and not k.get("said", false):
			k.said = true
			remember(g, o, HearthLore.MEM.grown % k.name)
		# The oldest go first. The last one stays, for the house.
		elif k.r == "child" and n >= 21 and at_home(o, "child").filter(func(x: Dictionary) -> bool: return age(g, x) >= 18).size() > 1 and Rng.chance(g, 0.06):
			k.at = "own"
			remember(g, o, HearthLore.MEM.own % k.name)
			continue
		if n >= 66 and Rng.chance(g, 0.008 * (n - 64)):
			o.kin.erase(k)
			remember(g, o, HearthLore.MEM.elder % k.name, 3)
	var years := Lives.age(g, o.who)
	var young := at_home(o, "child")
	if years < 42 and young.size() < 4 and (at_home(o, "wife") or at_home(o, "husband")) and Rng.chance(g, 0.025):
		remember(g, o, HearthLore.MEM.child % _kin(g, o, "child", 0).name, 2)
	if years >= 64 and Rng.chance(g, 0.008 * (years - 62)): _heir(g, o)

## Somebody else sits at the head of the table. What the family remembers, it remembers.
static func _heir(g: Dictionary, o: Dictionary) -> void:
	var may := at_home(o, "child").filter(func(k: Dictionary) -> bool: return age(g, k) >= 18)
	may.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.born < b.born)
	var old: String = Lives.short(o.who)
	if may.is_empty():
		_gone(g, o)
		return
	var k: Dictionary = may[0]
	var p := Person.create(g, Vector2.ZERO)
	p.name = "%s %s" % [o.fam, k.name]
	p.born = k.born
	o.who = p
	var x := Mart.shop(g, o.shop) if o.shop >= 0 and g.has("mart") else {}
	if x: x.person = p
	o.kin.erase(k)
	for y: Dictionary in o.kin: if y.r in ["wife", "husband"]: y.r = "parent"
	remember(g, o, HearthLore.MEM.elder % old, 3)
	remember(g, o, HearthLore.MEM.heir % k.name)
	o.regard *= 0.8
	if o.seen: Mart.note(g, "%s of %s has died. %s has taken over the house" % [old, where(g, o), k.name])

static func _gone(g: Dictionary, o: Dictionary) -> void:
	var x := Mart.shop(g, o.shop) if o.shop >= 0 and g.has("mart") else {}
	if x: Mart.close(g, x, "they have gone away")
	for d: Dictionary in ours(g, o): Person.feel(g, d, "There is nobody at home any more", -10, 6)
	Below.gone(g, o)
	g.folks.homes.erase(o)

## Whoever has silver and likes us asks for a plot in the street.
static func _shop(g: Dictionary, o: Dictionary) -> void:
	if o.shop >= 0:
		if Mart.shop(g, o.shop) or g.mart.asks.any(func(a: Dictionary) -> bool: return a.id == o.shop): return
		if o.get("opened", false):
			o.purse = maxf(4, o.purse - 25)
			remember(g, o, HearthLore.MEM.shut, -6)
			like(o, -6)
		o.shop = -1
		o.opened = false
		return
	if o.purse < 74 or o.regard < 12 or o.seen < 1 or not Mart.open(g) or Mart.room_left(g) <= 0 or g.mart.asks.size() >= 3 or not Rng.chance(g, 0.25): return
	var a := Mart._make(g, HearthLore.WORK[o.work].shop)
	a.person = o.who
	a.home = o.id
	a.gift = 0
	g.mart.asks.append(a)
	o.shop = a.id
	Sim.say(g, "%s from %s has done well, and would like a shop in our street." % [o.who.name, where(g, o)], "good")

## Called when the plot is given.
static func admitted(g: Dictionary, a: Dictionary) -> void:
	var o := home(g, a.get("home", -1))
	if o.is_empty(): return
	o.opened = true
	o.purse -= 14
	like(o, 14)
	remember(g, o, HearthLore.MEM.shop, 12)

static func refused(g: Dictionary, a: Dictionary) -> void:
	var o := home(g, a.get("home", -1))
	if o.is_empty(): return
	o.shop = -1
	like(o, -12)

# --- in the street ---

## Who comes up the road next: somebody with a wish before somebody without, and nobody who hates us and need not come. {} for a stranger.
static func comer(g: Dictionary) -> Dictionary:
	if not on(g): return {}
	var may: Array = g.folks.homes.filter(func(o: Dictionary) -> bool: return g.time - o.last > Data.DAY and o.purse >= 3 and o.shop < 0 and (o.regard > -45 or not o.wish.is_empty()) and not g.mart.folk.any(func(u: Dictionary) -> bool: return u.get("home", -1) == o.id))
	if may.is_empty() or not Rng.chance(g, 0.6): return {}
	return may[Rng.weighted(g, may.map(func(o: Dictionary) -> float: return 1.0 + (2.5 if o.wish else 0.0) + clampf(o.regard, 0, 60) * 0.03 + minf(2.0, o.seen * 0.3)))]

## Which shop they walk to first.
static func aims(g: Dictionary, o: Dictionary) -> Dictionary:
	var may: Array = g.mart.shops.filter(func(s: Dictionary) -> bool: return s.k == o.wish.get("k", "") and s.pos.x >= 0)
	return may[0] if may else {}

static func shows(o: Dictionary) -> Dictionary:
	return {"look": o.who.look, "law": "", "stage": 0, "mood": 35 if o.purse < 9 else 60, "scars": [], "focus": "balanced", "name": o.who.name}

## They stand in front of a shop for the first time today.
static func arrived(g: Dictionary, o: Dictionary) -> void:
	o.seen += 1
	o.last = g.time
	if o.wish.is_empty():
		o.purse = maxf(0, o.purse - 0.6)
		like(o, 0.8)
		return
	var k: String = o.wish.k
	o.wish = {}
	if Mart.has(g, [k]):
		o.purse = clampf(o.purse + 1.5, 0, 100)
		like(o, 3.5 if g.mart.rent < 2 else 2.0)
		if not o.mem.any(func(m: Array) -> bool: return m[1] == HearthLore.MEM.found): remember(g, o, HearthLore.MEM.found, 3)
	else:
		g.folks.asked[k] = g.folks.asked.get(k, 0) + 1
		like(o, -1.5)
		if not o.mem.any(func(m: Array) -> bool: return m[1] == HearthLore.MEM.vain): remember(g, o, HearthLore.MEM.vain, -2)

static func says(g: Dictionary, o: Dictionary) -> String:
	var near := ours(g, o)
	var pool := "new" if o.seen <= 1 else ("bad" if o.regard < -12 else ("kin" if near and Rng.chance(g, 0.6) else ("poor" if o.purse < 14 else ("rich" if o.purse > 76 and Rng.chance(g, 0.6) else ("good" if o.regard > 20 else "fair")))))
	return (Rng.pick(g, HearthLore.SAID[pool]) as String).format({"fam": o.fam, "town": where(g, o), "kid": Lives.short(near[0]) if near else ""})

## A child of theirs lives with us: the two find a minute.
static func meets(g: Dictionary, o: Dictionary) -> void:
	for d: Dictionary in ours(g, o): Person.feel(g, d, "Somebody from home was in the street, and had brought buns", 6, 2)

static func send_problem(g: Dictionary, o: Dictionary) -> String:
	if g.time - o.sent < GIFT_REST * Data.DAY: return "They have only just had something from us"
	return "" if Sim.can_afford(g, GIFT) else "Needs %s" % Sim.cost_text(GIFT)

## Something from the mountain, for no reason. It weighs more where the jar is empty.
static func send(g: Dictionary, o: Dictionary) -> bool:
	if send_problem(g, o): return false
	Sim.pay(g, GIFT)
	o.sent = g.time
	var need: bool = o.purse < 22
	o.purse = minf(100, o.purse + (14 if need else 4))
	like(o, 12 if need else 3)
	if need: remember(g, o, HearthLore.MEM.sent, 8)
	if need: g.virtue = minf(100, g.virtue + 1)
	return true

# --- matters ---

static func _pick(g: Dictionary, all: Array) -> Dictionary:
	if all.is_empty(): return {}
	return all[Rng.weighted(g, all.map(func(o: Dictionary) -> float: return 1.0 + minf(4.0, o.seen) + absf(o.regard) * 0.04))]

static func _kid(g: Dictionary, o: Dictionary, from: int, to: int, gifted := false) -> Dictionary:
	for k: Dictionary in at_home(o, "child"): if age(g, k) >= from and age(g, k) <= to and (k.gift > 0 or not gifted) and not k.get("wed", false): return k
	return {}

static func _elder(g: Dictionary, o: Dictionary) -> Dictionary:
	for k: Dictionary in at_home(o): if age(g, k) >= 60: return k
	return {}

## Whom a matter would be about today, {} when it is about nobody.
static func about(g: Dictionary, k: String) -> Dictionary:
	var all: Array = g.folks.homes.filter(func(o: Dictionary) -> bool: return k not in o.did and town(g, o).known)
	var met: Array = all.filter(func(o: Dictionary) -> bool: return o.seen > 0)
	var o := {}
	var out := {"id": "hearth", "m": k, "home": -1, "kid": "", "rival": -1, "one": -1, "elder": "", "town": "", "new": ""}
	if BelowLore.LIST.has(k): return Below.about(g, k, out)
	var ours_: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not Myself.is_me(d) and not d.downed and d.mission < 0)
	match k:
		"trust": o = _pick(g, met.filter(func(x: Dictionary) -> bool: return x.purse < 32 and x.regard > -20 and Mart.has(g, ["herb", "pill"])))
		"fever": o = _pick(g, all.filter(func(x: Dictionary) -> bool: return not _kid(g, x, 2, 13).is_empty()))
		"gift": o = _pick(g, all.filter(func(x: Dictionary) -> bool: return x.regard >= 0 and not _kid(g, x, 11, 15, true).is_empty()))
		"harvest": o = _pick(g, all.filter(func(x: Dictionary) -> bool: return x.purse < 45 and Trade.of(g, town(g, x)).has.rice < Trade.SHORT))
		"wedding": o = _pick(g, met.filter(func(x: Dictionary) -> bool: return x.regard >= 6 and x.purse >= 20 and not _kid(g, x, 20, 34).is_empty()))
		"feud":
			var pairs := met.filter(func(x: Dictionary) -> bool: return all.any(func(y: Dictionary) -> bool: return y.site == x.site and y.id != x.id))
			o = _pick(g, pairs)
			if o: out.rival = _pick(g, all.filter(func(y: Dictionary) -> bool: return y.site == o.site and y.id != o.id)).id
		"gambler": o = _pick(g, met.filter(func(x: Dictionary) -> bool: return not _kid(g, x, 18, 34).is_empty())) if Mart.open(g) and g.mart.shops else {}
		"ruin": o = _pick(g, g.folks.homes.filter(func(x: Dictionary) -> bool: return x.seen > 0 and x.low >= 3))
		"patron": o = _pick(g, met.filter(func(x: Dictionary) -> bool: return x.purse >= 74 and x.regard >= 22 and x.shop < 0))
		"last": o = _pick(g, met.filter(func(x: Dictionary) -> bool: return x.regard >= 8 and not _elder(g, x).is_empty()))
		"tablet": o = _pick(g, met.filter(func(x: Dictionary) -> bool: return x.regard >= 34 and town(g, x).kind == "village"))
		"settle":
			if g.folks.built.size() >= VILLAGES or g.time - g.folks.built_at < 18 * Data.DAY or g.wars or not quiet(g): return {}
			o = _pick(g, all.filter(func(x: Dictionary) -> bool: return x.regard > -15 and not Below.lives(x) and x.site not in g.folks.built))
			out.new = HearthLore.VILLAGES.filter(func(n: String) -> bool: return not g.region.sites.any(func(s: Dictionary) -> bool: return s.name == n))[0]
		"child_comes": return {}  # comes when the time is up, see _ready
	if o.is_empty(): return {}
	out.home = o.id
	out.town = where(g, o)
	match k:
		"fever": out.kid = _kid(g, o, 2, 13).name
		"gift": out.kid = _kid(g, o, 11, 15, true).name
		"wedding": out.kid = _kid(g, o, 20, 34).name
		"gambler": out.kid = _kid(g, o, 18, 34).name
		"last": out.elder = _elder(g, o).name
	if k in ["fever", "last"]:
		if ours_.is_empty(): return {}
		out.one = ours_.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if (a.skills.heal if k == "fever" else a.hp) >= (b.skills.heal if k == "fever" else b.hp) else b).id
	return out

## A road is quiet when our carts or our name have been on it for a while, and nothing hunts along it.
static func quiet(g: Dictionary) -> bool:
	return g.trade.runs >= 3 or _places(g).any(func(s: Dictionary) -> bool: return s.get("wing", false) or s.owner == "us" or s.get("relay", false) or not Trade.of(g, s).branch.is_empty()) or Renown.grade(g) >= 2

static func hourly(g: Dictionary) -> void:
	if not on(g) or not Crisis._calm(g) or not Region.open(g): return
	var h := Brain.hour(g)
	if h < 8 or h > 19: return
	for x: Dictionary in g.folks.later:
		if x.at > g.time: continue
		g.folks.later.erase(x)
		_echo(g, x)
		return
	if g.guests.any(func(u: Dictionary) -> bool: return u.stage != "tour") or g.raid_warned: return
	for o: Dictionary in g.folks.homes:
		if o.wait.is_empty() or o.wait.at > g.time: continue
		var name: String = o.wait.kid
		o.wait = {}
		if kid(o, name).get("at", "gone") != "": continue
		g.event = {"id": "hearth", "m": "child_comes", "home": o.id, "kid": name, "rival": -1, "one": -1, "elder": "", "town": where(g, o), "new": ""}
		return
	if h >= 18 and g.folks.get("dusk", {}):
		var late: Dictionary = g.folks.dusk
		g.folks.dusk = {}
		if not over(g, late): _tell(g, late)
		return
	if g.time < g.folks.next: return
	var e := {}
	_ours(g, func() -> void:
		g.folks.next = g.time + int(Rng.between(g, EVERY[0], EVERY[1]) * Data.DAY)
		# Whoever has lost everything does not wait for their turn.
		var got := about(g, "ruin")
		# Whoever wants to live at our feet does not wait in line behind a quarrel about a wall.
		if got.is_empty() and not g.folks.did.has("cart"): got = about(g, "cart")
		if got.is_empty():
			var can := []
			for k: String in matters():
				if k == "ruin" or g.time - g.folks.did.get(k, -9999999) < REST * Data.DAY: continue
				var x := about(g, k)
				if x: can.append(x)
			# Those who live below come up the stair as often as all the others together.
			var near := can.filter(func(x: Dictionary) -> bool: return BelowLore.LIST.has(x.m))
			if near and Rng.chance(g, 0.5): can = near
			if can: got = Rng.pick(g, can)
		e.merge(got))
	if e.is_empty(): return
	# A child with a fever is carried to the gate after dark.
	if e.m == "fever" and h < 18: g.folks.dusk = e
	else: _tell(g, e)

static func _tell(g: Dictionary, e: Dictionary) -> void:
	g.folks.did[e.m] = g.time
	home(g, e.home).did.append(e.m)
	g.event = e

static func _fill(g: Dictionary, s: String, e: Dictionary) -> String:
	var o := home(g, e.get("home", -1))
	var x := home(g, e.get("rival", -1))
	var d := Person.any(g, e.get("one", -1))
	return s.format({"who": Lives.short(o.who) if o else e.get("who", "Somebody"), "fam": o.fam if o else "Lin", "kid": e.get("kid", ""), "town": e.get("town", ""), "one": Lives.short(d) if d else "Somebody",
		"other": Lives.short(x.who) if x else "Somebody", "elder": e.get("elder", ""), "new": e.get("new", ""), "sect": Sects.ALL[_buyer(g)].name})

## The sect that pays most for a child with a gift.
static func _buyer(g: Dictionary) -> String: return g.sects.keys().reduce(func(a: String, b: String) -> String: return a if g.sects[a].power >= g.sects[b].power else b)

static func over(g: Dictionary, e: Dictionary) -> bool:
	return home(g, e.home).is_empty() or e.rival >= 0 and home(g, e.rival).is_empty() or e.kid != "" and kid(home(g, e.home), e.kid).is_empty() or e.one >= 0 and Person.any(g, e.one).is_empty()

static func heavy(e: Dictionary) -> bool: return e.m in ["gift", "ruin", "settle", "child_comes"] or Below.heavy(e.m)

static func _feels(v: float) -> String: return "they will never forget it" if v >= 24 else ("they think better of us" if v > 0 else ("they will not forgive it" if v <= -24 else "they think worse of us"))

static func fx_text(g: Dictionary, e: Dictionary, x: Dictionary) -> String:
	var out := []
	for f: String in x:
		match f:
			"rice", "herbs", "spirit", "wood", "meals": out.append("%s %+d" % [Data.RES_NAME[f].to_lower(), x[f]])
			"fame", "virtue": out.append("%s %+d" % [f, x[f]])
			"mood": out.append("everybody's mood %+d" % x.mood)
			"regard": out.append(_feels(x.regard))
			"purse": if absi(x.purse) >= 10: out.append("the family has %s to live on" % ("more" if x.purse > 0 else "less"))
			"kid": out.append({"well": "%s gets well", "dead": "it is too late for %s", "maybe": "%s may not live"}[x.kid] % e.kid)
			"hands": out.append("hands in the outer court %+d" % x.hands)
			"take": out.append("%s joins us" % e.kid if x.take == 2 else "%s lives with us, and joins in %d days" % [e.kid, maxi(1, 18 - age(g, kid(home(g, e.home), e.kid)))])
			"wait": out.append("%s may come when grown" % e.kid)
			"sold": out.append_array(["%s leaves home for good" % e.kid, "the %s grows stronger" % Sects.ALL[_buyer(g)].name])
			"out": out.append("%s is tired afterwards" % Lives.short(Person.any(g, e.one)))
			"own": out.append("%s's insight %+d" % [Lives.short(Person.any(g, e.one)), x.own])
			"name": out.append("our name at %s %+d" % [e.town, x.name])
			"souls": out.append("%s grows" % e.town)
			"village": out.append("a new village on our road" + (", which soon grows" if x.village == 2 else ""))
			"faith": out.append("faith at %s %+d" % [e.town, x.faith])
			"house": out.append("the Lamp and Scale's view of us %+d" % x.house)
			"gone": out.append("the family gives up its house")
			_: if f.begins_with("b_"): out.append(Below.fx_text(g, e, f, x[f]))
	return ", ".join(out) if out else "Nothing else"

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	var s: Dictionary = matters()[e.m]
	if over(g, e): return {"title": "Somebody from the villages", "text": "It has settled itself in the meantime.", "options": [["Good", "", true]]}
	var opts := []
	for o: Array in s.opts:
		var what := fx_text(g, e, o[1])
		if o.size() > 5: what = "%d%%: %s. Otherwise: %s" % [odds(g, e, o), what, fx_text(g, e, o[6])]
		opts.append([_fill(g, o[0], e), Items.cap(what), _pays(g, o[1])])
	return {"title": _fill(g, s.title, e), "text": _fill(g, s.text, e), "options": opts}

static func odds(g: Dictionary, e: Dictionary, o: Array) -> int:
	var d := Person.any(g, e.one)
	return clampi(o[5] + (int(d.skills.heal * 2) if e.m == "fever" and d else 0), 5, 95)

static func _pays(g: Dictionary, x: Dictionary) -> bool:
	return ["rice", "herbs", "spirit", "wood", "meals"].all(func(r: String) -> bool: return g.stock[r] + mini(0, x.get(r, 0)) >= 0)

static func choose(g: Dictionary, i: int) -> void:
	var e: Dictionary = g.event
	if over(g, e):
		g.event = {}
		return
	var o: Array = matters()[e.m].opts[clampi(i, 0, matters()[e.m].opts.size() - 1)]
	if not _pays(g, o[1]): return
	g.event = {}
	g.heard = g.time
	var well := [true]
	_ours(g, func() -> void: if o.size() > 5: well[0] = Rng.chance(g, odds(g, e, o) / 100.0))
	var x: Dictionary = o[1] if well[0] else o[6]
	var us := home(g, e.home)
	# The words first: afterwards they may not be here any more.
	Sim.say(g, _fill(g, o[2] if well[0] else o[7], e), "good" if x.get("regard", 1) > 0 and well[0] else "bad", e.one)
	var said := _fill(g, o[3] if well[0] else o[8], e)
	if said: remember(g, us, said, x.get("regard", 0))
	if o[4]: _ours(g, func() -> void: g.folks.later.append({"at": g.time + int((HearthLore.ECHO[o[4]][0] + Rng.between(g, 0, 5)) * Data.DAY), "key": o[4], "home": us.id, "who": Lives.short(us.who), "town": e.town}))
	_ours(g, func() -> void: _do(g, e, us, x))

static func _do(g: Dictionary, e: Dictionary, o: Dictionary, x: Dictionary) -> void:
	for r: String in ["rice", "herbs", "spirit", "wood", "meals"]: if x.has(r): g.stock[r] = maxi(0, g.stock[r] + x[r])
	g.fame = maxf(0, g.fame + x.get("fame", 0))
	g.virtue = clampf(g.virtue + x.get("virtue", 0), -100, 100)
	if x.has("mood"): for d: Dictionary in Person.everyone(g): Person.feel(g, d, "A day in the villages", x.mood, 3)
	if x.has("house") and g.has("mart"): Mart.house(g, "lamp", x.house)
	if x.has("custom") and g.has("mart"): g.mart.custom = maxf(0, g.mart.custom + x.custom)
	if o.is_empty(): return
	var s := town(g, o)
	o.purse = clampf(o.purse + x.get("purse", 0), 0, 100)
	like(o, x.get("regard", 0))
	if e.get("rival", -1) >= 0 and x.has("regard2"): like(home(g, e.rival), x.regard2)
	if x.has("name"): Trade._name(g, s, x.name)
	if x.has("faith"): Faith.warm(g, s, x.faith)
	if x.has("souls"): souls_of(g, s).souls *= x.souls
	if x.has("hands"): g.outer.n += x.hands
	var one := Person.any(g, e.get("one", -1))
	if one and x.has("out"): one.rest = maxf(5, one.rest - 45)
	if one and x.has("own"): one.insight = minf(100, one.insight + x.own)
	var k := kid(o, e.get("kid", ""))
	if k:
		if x.has("wed"):
			k.wed = true
			souls_of(g, s).souls += 1
		if x.has("sold"):
			k.at = "gone"
			g.sects[_buyer(g)].power += 5
		if x.has("wait"): o.wait = {"kid": k.name, "at": k.born + 18 * Data.YEAR}
		if x.get("take", 0) == 1:
			k.at = "us"
			k.due = g.time + maxi(1, 18 - age(g, k)) * Data.DAY
		if x.get("take", 0) == 2: _joins(g, o, k, 78.0)
		var fate: String = x.get("kid", "")
		if fate == "dead" or fate == "maybe" and Rng.chance(g, 0.5):
			o.kin.erase(k)
			remember(g, o, "%s did not live through the fever" % k.name, -20)
			if fate == "maybe":
				like(o, -20)
				Sim.say(g, "Word from %s: %s did not live through the fever." % [s.name, k.name], "bad")
	if Below.on(g): Below.does(g, e, o, x)
	if x.has("village"): _found(g, o, e.new, x.village)
	if x.has("gone"): _gone(g, o)

## Children who live up here grow a year in a day, like all the children of the mountain.
static func _ready(g: Dictionary, o: Dictionary) -> void:
	for k: Dictionary in o.kin: if k.at == "us" and k.get("due", 0) > 0 and g.time >= k.due: _joins(g, o, k, 60.0)

static func _joins(g: Dictionary, o: Dictionary, k: Dictionary, loyal: float) -> void:
	k.at = "us"
	k.due = 0
	var d := Admission.applicant(g)
	d.name = "%s %s" % [o.fam, k.name]
	d.born = g.time - maxi(18, age(g, k)) * Data.YEAR
	d.made = g.time
	if k.gift: d.roots[Admission.best_root(d)] = maxi(k.gift, d.roots.values().max())
	d.hearth = o.id
	Renown.mark(d, "hearth", {}, where(g, o))
	d.loyal = loyal
	Admission.join(g, d)
	remember(g, o, HearthLore.MEM.came % k.name, 10)

## Smoke where there was none: a village on the way from here to the town they came from.
static func _found(g: Dictionary, o: Dictionary, name: String, how: int) -> void:
	var s := town(g, o)
	var new_ := Nine._add(g, {"kind": "village", "sort": "", "name": name, "sect": ""}, Region.HOME.lerp(Vector2(s.x, s.y), 0.5), Nine._dice(g, name))
	new_.merge({"wing": false, "faith": 0.0, "shrine": 0})
	new_.known = true
	new_.visits = 1
	new_.danger = mini(new_.danger, 6)
	g.folks.towns[str(new_.id)] = {"souls": 90.0 if how == 2 else 48.0, "was": 48.0, "said": 1.0}
	g.folks.built.append(new_.id)
	g.folks.built_at = g.time
	Trade._name(g, new_, 40 if how == 2 else 15)
	Trade.see(g, new_)
	o.site = new_.id
	o.seen = maxi(1, o.seen)
	for i in 3:
		var x := _add(g, new_, "farmer" if i == 0 else "")
		like(x, 20 if how == 2 else 6)
		remember(g, x, HearthLore.MEM.built if how == 2 else HearthLore.MEM.alone, 12 if how == 2 else 2)

static func _echo(g: Dictionary, x: Dictionary) -> void:
	var o := home(g, x.home)
	if o.is_empty() and x.key != "thief" or o and x.key == "paper" and o.purse < 9: return
	var c: Array = HearthLore.ECHO[x.key]
	Sim.say(g, _fill(g, c[1], {"home": x.home, "who": x.who, "town": x.town}), "bad" if x.key in ["cold", "thief"] else "good")
	_ours(g, func() -> void: _do(g, {}, o, c[2]))
