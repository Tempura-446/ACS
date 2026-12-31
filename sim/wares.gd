class_name Wares
## A hundred crafts 百工: tea, wine, silk, paper, incense, tools and porcelain, made in our own workshops by people who
## get better at it, sold under our own seal, and worth as much as that seal is known for.

const ROOM := "workshop"
const KEEP := 24  ## pieces of a kind before a workshop stops by itself
const PACK := 6  ## pieces that every traveller of a caravan can carry on top of the load
const PIECES := 12

static func fresh(g: Dictionary) -> void:
	if not g.has("wares"): g.wares = {"rng": hash(int(g.seed) * 97 + 3001) & 0xffffffff, "n": 0}
	var w: Dictionary = g.wares
	for x: Array in [["have", {}], ["seal", {}], ["use", {}], ["most", {}], ["secret", {}], ["full", {}], ["mark", 2], ["orders", []], ["pieces", []], ["log", []], ["mode", {}], ["made", 0], ["sold", 0.0], ["fair", 0], ["sell", true]]:
		if not w.has(x[0]): w[x[0]] = x[1].duplicate() if x[1] is Dictionary or x[1] is Array else x[1]
	for k: String in WareLore.LIST:
		if not w.have.has(k): w.have[k] = [0, 0, 0, 0, 0]
		if not w.seal.has(k): w.seal[k] = 0.0
		if not w.use.has(k): w.use[k] = false
		if not w.most.has(k): w.most[k] = KEEP
		if not w.secret.has(k): w.secret[k] = []

## Crafts throw their own dice, so that the rest of the world stays what it was.
static func _ours(g: Dictionary, what: Callable) -> void:
	var world: int = g.rng
	g.rng = g.wares.rng
	what.call()
	g.wares.rng = g.rng
	g.rng = world

static func open(g: Dictionary) -> bool: return g.has("wares") and Goals.unlocked(g, ROOM)

static func shops(g: Dictionary) -> Array: return g.rooms.filter(func(r: Dictionary) -> bool: return r.type == ROOM and r.done)

static func note(g: Dictionary, text: String) -> void:
	g.wares.log.push_front([g.time, text])
	if g.wares.log.size() > 20: g.wares.log.pop_back()

static func ware_name(k: String) -> String: return WareLore.LIST[k].name

static func quality(q: int) -> String: return WareLore.QUALITY[q][0]

static func count(g: Dictionary, k: String, from := 0) -> int:
	var n := 0
	for q in range(from, 5): n += int(g.wares.have[k][q])
	return n

static func total(g: Dictionary) -> int:
	var n := 0
	for k: String in WareLore.LIST: n += count(g, k)
	return n

# --- a workshop ---

## What a workshop makes. Until somebody decides, it is what we have most to make from.
static func ware(g: Dictionary, r: Dictionary) -> String:
	if r.get("ware", ""): return r.ware
	var best := "tea"
	var top := -1.0
	for k: String in WareLore.LIST:
		var v := 99999.0
		for res: String in WareLore.LIST[k]["in"]: v = minf(v, g.stock[res] / float(WareLore.LIST[k]["in"][res]))
		if shops(g).any(func(o: Dictionary) -> bool: return o.id != r.id and o.get("ware", "") == k): v *= 0.3
		if v > top:
			top = v
			best = k
	r.ware = best
	return best

static func set_ware(r: Dictionary, k: String) -> void: r.ware = k

static func way(r: Dictionary) -> int: return clampi(int(r.get("pace", 1)), 0, 2)

## What must stay in the stores whatever a workshop would like.
static func _spare(g: Dictionary, k: String) -> int:
	return int(g.stock[k]) - (Person.everyone(g).size() * 4 if k == "rice" else {"wood": 20, "stone": 20, "herbs": 6}.get(k, 0))

static func problem(g: Dictionary, r: Dictionary) -> String:
	var k := ware(g, r)
	if count(g, k) >= g.wares.most[k]: return "There is enough of it in store"
	for res: String in WareLore.LIST[k]["in"]:
		if _spare(g, res) < WareLore.LIST[k]["in"][res]: return "Not enough %s" % Data.RES_NAME[res].to_lower()
	return ""

static func work_of(g: Dictionary, r: Dictionary) -> float: return WareLore.LIST[ware(g, r)].work * WareLore.WAYS[way(r)][1]

## The bench somebody was given, or -1.
static func bench(g: Dictionary, d: Dictionary) -> int:
	var id: int = d.get("bench", -1)
	if id < 0: return -1
	for r: Dictionary in shops(g): if r.id == id: return id
	d.bench = -1
	return -1

static func at_bench(g: Dictionary, r: Dictionary) -> Array: return Person.everyone(g).filter(func(d: Dictionary) -> bool: return d.get("bench", -1) == r.id)

static func seat(g: Dictionary, d: Dictionary, r: Dictionary) -> bool:
	if d.get("bench", -1) == r.id:
		d.bench = -1
		return true
	if at_bench(g, r).size() >= Works.seats(r): return false
	d.bench = r.id
	return true

## The next piece of work for somebody at a bench, in the shape of Brain's options, or {}.
static func task(g: Dictionary, d: Dictionary) -> Dictionary:
	var mine := bench(g, d)
	for r: Dictionary in g.rooms:
		if r.type != ROOM or not r.done or mine >= 0 and r.id != mine: continue
		# A bench belongs to whoever was given it, and stays empty while they are away. The rest is for anybody.
		if mine < 0:
			var others := 0
			for o: Dictionary in g.disciples: if o.id != d.id and (o.get("bench", -1) == r.id or o.task.get("room", -1) == r.id and o.task.kind == "make"): others += 1
			if others >= Works.seats(r): continue
		if problem(g, r): continue
		return {"kind": "make", "pos": Brain._spot(g, r), "left": work_of(g, r), "extra": {"room": r.id}}
	return {}

# --- hands ---

static func rounds(d: Dictionary, k: String) -> float: return d.get("hand", {}).get(k, 0.0)

static func rank(d: Dictionary, k: String) -> int:
	var v := rounds(d, k)
	var out := 0
	for i in 5: if v >= WareLore.HANDS[i][1]: out = i
	return out

static func rank_name(d: Dictionary, k: String) -> String: return WareLore.HANDS[rank(d, k)][0]

## Everybody who knows something of a craft, the best first.
static func makers(g: Dictionary, k: String) -> Array:
	var out := Person.everyone(g).filter(func(d: Dictionary) -> bool: return rank(d, k) > 0)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return rounds(a, k) > rounds(b, k))
	return out

static func practise(g: Dictionary, d: Dictionary, k: String, by: float) -> void:
	if not d.has("hand"): d.hand = {}
	var was := rank(d, k)
	d.hand[k] = maxf(0, d.hand.get(k, 0.0) + by)
	var now := rank(d, k)
	if now <= was: return
	if now >= 2: Sim.say(g, "%s is now a %s of %s." % [d.name, WareLore.HANDS[now][0].get_slice(" ", 0).to_lower(), ware_name(k).to_lower()], "good", d.id)
	if now >= 3: Mind.remember(g, d, "pride", "They call me a master of my craft", 8)

## Whoever knows more and sits in the same room teaches by it.
static func teacher(g: Dictionary, d: Dictionary, r: Dictionary, k: String) -> Dictionary:
	var best := {}
	for o: Dictionary in g.disciples:
		if o.id != d.id and (o.task.get("room", -1) == r.id or o.get("bench", -1) == r.id) and rank(o, k) > rank(d, k) and (best.is_empty() or rounds(o, k) > rounds(best, k)): best = o
	return best

static func has_secret(g: Dictionary, k: String, i: int) -> bool: return i in g.wares.secret[k]

## Why a piece turns out as it does: [reason, what it adds]. The rest is luck.
static func why(g: Dictionary, d: Dictionary, r: Dictionary, k: String) -> Array:
	var out := [[WareLore.HANDS[rank(d, k)][0], 0.4 + WareLore.HANDS[rank(d, k)][2]], ["Skill", minf(0.5, d.skills[WareLore.LIST[k].skill] * 0.04)]]
	if Works.grade(r) > 1: out.append(["A better workshop", 0.15 * (Works.grade(r) - 1)])
	if WareLore.WAYS[way(r)][2]: out.append([WareLore.WAYS[way(r)][0], WareLore.WAYS[way(r)][2]])
	for i: int in g.wares.secret[k]: if WareLore.SECRETS[k][i][1]: out.append([WareLore.SECRETS[k][i][0], WareLore.SECRETS[k][i][1]])
	return out

static func aim(g: Dictionary, d: Dictionary, r: Dictionary, k: String) -> float:
	var v := 0.0
	for x: Array in why(g, d, r, k): v += x[1]
	return v

## Chances in percent for the five qualities.
static func odds(g: Dictionary, d: Dictionary, r: Dictionary, k: String) -> Array:
	return spread(aim(g, d, r, k))

static func spread(v: float) -> Array:
	var out := []
	var sum := 0.0
	for q in 5:
		var w := exp(-pow(q - v, 2) * 1.7)
		out.append(w)
		sum += w
	return out.map(func(w: float) -> int: return roundi(w / sum * 100))

static func _roll(g: Dictionary, o: Array) -> int:
	var roll := Rng.between(g, 0, 100)
	for q in 5:
		roll -= o[q]
		if roll <= 0: return q
	return 1

static func work(g: Dictionary, d: Dictionary, r: Dictionary, t: Dictionary) -> void:
	var k := ware(g, r)
	var skill: String = WareLore.LIST[k].skill
	t.left -= Brain._pace(g, d, skill) * FengShui.power(g, r) * Goods.at_hand(g, r) * (0.85 + 0.05 * rank(d, k))
	Person.learn(d, skill, 0.008)
	if t.left <= 0: _ours(g, func() -> void: finish(g, d, r, k))

static func finish(g: Dictionary, d: Dictionary, r: Dictionary, k: String) -> void:
	if Ling.made(g, d, r, k) or problem(g, r): return
	var def: Dictionary = WareLore.LIST[k]
	Sim.pay(g, def["in"])
	var o := odds(g, d, r, k)
	var best := 0
	for i in int(def.out):
		var q := _roll(g, o)
		best = maxi(best, q)
		g.wares.have[k][q] += 1
	g.wares.made += int(def.out)
	Titles.did(d, "forge")
	var by := teacher(g, d, r, k)
	practise(g, d, k, 1.0 + (0.8 if by else 0.0) + d.skills[def.skill] * 0.03)
	if by: Person.change_bond(g, d, by, 0.6)
	if best == 4 and Rng.chance(g, 0.3): _piece(g, d, k)
	elif rank(d, k) >= 3 and g.wares.secret[k].size() < WareLore.SECRETS[k].size() and Rng.chance(g, 0.03): find_secret(g, k, Lives.short(d))

static func find_secret(g: Dictionary, k: String, who: String) -> bool:
	var left := range(WareLore.SECRETS[k].size()).filter(func(i: int) -> bool: return not has_secret(g, k, i))
	if left.is_empty(): return false
	var i: int = Rng.pick(g, left)
	g.wares.secret[k].append(i)
	Sim.say(g, "%s has found something out that nobody else knows: %s." % [who, _low(WareLore.SECRETS[k][i][0])], "good")
	note(g, "%s: %s" % [ware_name(k), WareLore.SECRETS[k][i][0]])
	return true

# --- a piece with a name ---

const FIRST := ["Moon", "Rain", "Heron", "Empty Mountain", "Ninth Autumn", "Old Snow", "Two Sparrows", "Lamp", "Quiet Water", "Thousand Li"]
const LAST := {"tea": "Leaf", "wine": "Jar", "silk": "Robe", "paper": "Scroll", "incense": "Coil", "tools": "Blade", "china": "Bowl"}

static func _piece(g: Dictionary, d: Dictionary, k: String) -> void:
	if g.wares.pieces.size() >= PIECES: return
	g.wares.have[k][4] -= 1
	g.wares.n += 1
	var p := {"id": g.wares.n, "k": k, "name": "%s %s" % [Rng.pick(g, FIRST), LAST[k]], "by": d.name, "who": d.id, "day": int(g.time / Data.DAY) + 1, "worth": roundi(Rng.between(g, 18, 34) * WareLore.LIST[k].base / 1.5 + 8)}
	g.wares.pieces.append(p)
	g.fame += 3
	seal(g, k, 4)
	Mind.remember(g, d, "pride", "I made %s with these hands" % p.name, 9)
	Sim.say(g, "%s has made something that will outlive us all: %s." % [d.name, p.name], "good", d.id)
	note(g, "%s, made by %s" % [p.name, d.name])

static func sell_piece(g: Dictionary, p: Dictionary) -> void:
	if not g.wares.pieces.has(p): return
	g.wares.pieces.erase(p)
	Market.earn(g, "Our own wares", p.worth)
	var d := Person.any(g, p.who)
	if d: Mind.remember(g, d, "slight", "%s was sold" % p.name, -4)

static func give_problem(g: Dictionary, id: String) -> String:
	return "" if g.sects.has(id) and not Sects.at_war(g, id) and Sects.ALL.has(id) else "They will not open the gate for us"

static func give_piece(g: Dictionary, p: Dictionary, id: String) -> bool:
	if not g.wares.pieces.has(p) or give_problem(g, id): return false
	g.wares.pieces.erase(p)
	Sects.change(g, id, 14, "A gift that will outlive us")
	g.fame += 2
	Sim.say(g, "%s now stands in the great hall of the %s." % [p.name, Sects.ALL[id].name], "good")
	return true

# --- what it is worth ---

static func seal(g: Dictionary, k: String, by: float) -> void:
	var v: float = g.wares.seal[k]
	# The better one is known, the harder it is to be known better.
	g.wares.seal[k] = clampf(v + (by * (1.0 - v / 115.0) if by > 0 else by), 0, 100)

static func seal_text(v: float) -> String:
	for x: Array in WareLore.FAME: if v >= x[0]: return x[1]
	return WareLore.FAME[-1][1]

static func sealed(g: Dictionary, q: int) -> bool: return q >= int(g.wares.mark)

## What everybody wants this season, and what nobody wants to be seen with.
static func mood_of(g: Dictionary, k: String) -> float:
	return {g.wares.mode.get("up", ""): 1.45, g.wares.mode.get("down", ""): 0.7}.get(k, 1.0)

## What an ordinary customer pays for one piece, before anybody takes a part.
static func price(g: Dictionary, k: String, q: int) -> float:
	var v: float = WareLore.LIST[k].base * WareLore.QUALITY[q][1] * mood_of(g, k)
	if sealed(g, q): v *= 1.0 + g.wares.seal[k] * 0.007
	for i: int in g.wares.secret[k]: v *= 1.0 + WareLore.SECRETS[k][i][2]
	return v

## Every town has its own taste, and it stays that way.
static func taste(s: Dictionary, k: String) -> float: return 0.65 + (hash("%s/%s" % [s.id, k]) % 1000) / 1000.0 * 0.85

static func _full(g: Dictionary, key: String, k: String) -> float: return g.wares.full.get(key, {}).get(k, 0.0)

static func _fill(g: Dictionary, key: String, k: String, by: float) -> void:
	if not g.wares.full.has(key): g.wares.full[key] = {}
	g.wares.full[key][k] = g.wares.full[key].get(k, 0.0) + by

static func price_at(g: Dictionary, s: Dictionary, k: String, q: int) -> float:
	return price(g, k, q) * taste(s, k) * exp(-_full(g, str(s.id), k) * 0.07 / Trade.size(s))

## Every piece with our seal speaks for us. An ordinary one says nothing, and a poor one says too much.
static func _spoken(g: Dictionary, k: String, q: int) -> void:
	g.wares.sold += 1
	if sealed(g, q): seal(g, k, [-1.4, -0.25, 0.35, 0.8, 2.0][q])

static func key_of(k: String, q: int) -> String: return "%s:%d" % [k, q]

## What we can part with, the dearest first: [ware, quality, pieces]. What we use ourselves and have promised stays here.
static func spare(g: Dictionary) -> Array:
	var out := []
	for k: String in WareLore.LIST:
		var left: Array = g.wares.have[k].duplicate()
		# The plain ones are for us. A promise is kept with the plainest that are good enough for it.
		var claims := [[0, need(g) * 2 if g.wares.use[k] else 0]]
		for o: Dictionary in g.wares.orders: if o.taken and o.k == k: claims.append([int(o.q), int(o.n)])
		claims.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
		for c: Array in claims:
			var stay: int = c[1]
			for q in range(c[0], 5):
				var n := mini(stay, int(left[q]))
				left[q] -= n
				stay -= n
		for q in 5: if left[q] > 0: out.append([k, q, int(left[q])])
	out.sort_custom(func(a: Array, b: Array) -> bool: return price(g, a[0], a[1]) > price(g, b[0], b[1]))
	return out

# --- on a caravan ---

static func pack(g: Dictionary, people: int) -> Dictionary:
	var out := {}
	if not g.has("wares"): return out
	var left := people * PACK
	for x: Array in spare(g):
		var n := mini(left, mini(8, x[2]))
		if n <= 0: continue
		out[key_of(x[0], x[1])] = n
		g.wares.have[x[0]][x[1]] -= n
		left -= n
	return out

static func worth(g: Dictionary, load: Dictionary) -> float:
	var v := 0.0
	for id: String in load: v += price(g, id.get_slice(":", 0), int(id.get_slice(":", 1))) * load[id]
	return v

## Sells from the cart whatever this town pays better than home. Gives back [pieces, silver].
static func sell_at(g: Dictionary, load: Dictionary, s: Dictionary, share: float) -> Array:
	var sold := {}
	var got := 0.0
	for id: String in load.keys():
		var k := id.get_slice(":", 0)
		var q := int(id.get_slice(":", 1))
		while load.get(id, 0) > 0:
			var v := price_at(g, s, k, q) * share
			if v < price(g, k, q) * 0.75: break
			got += v
			load[id] -= 1
			sold[k] = sold.get(k, 0) + 1
			_fill(g, str(s.id), k, 1.0)
			_spoken(g, k, q)
		if load[id] <= 0: load.erase(id)
	return [sold, got]

static func unload(g: Dictionary, load: Dictionary) -> void:
	for id: String in load: g.wares.have[id.get_slice(":", 0)][int(id.get_slice(":", 1))] += int(load[id])
	load.clear()

# --- at home ---

static func need(g: Dictionary) -> int: return ceili(Person.everyone(g).size() / 12.0)

## Takes the plainest pieces first. Gives back the best quality that was among them, or -1 if there were too few.
static func _take(g: Dictionary, k: String, n: int, from := 0) -> int:
	if count(g, k, from) < n: return -1
	var top := 0
	for q in range(from, 5):
		var m := mini(n, int(g.wares.have[k][q]))
		if m: top = q
		g.wares.have[k][q] -= m
		n -= m
	return top

static func _household(g: Dictionary) -> void:
	for d: Dictionary in g.disciples: d.erase("kit")
	for k: String in WareLore.LIST:
		if not g.wares.use[k]: continue
		var q := _take(g, k, need(g))
		if q < 0: continue
		if k == "silk": g.fame += 0.25 * (1 + q)
		for d: Dictionary in g.disciples:
			match k:
				"tea": d.rest = minf(100, d.rest + 6 + q * 3)
				"wine": Person.feel(g, d, WareLore.LIST[k].said, 3 + q, 1.2)
				"silk": Person.feel(g, d, WareLore.LIST[k].said, 2 + q, 1.2)
				"paper": Person.learn(d, "lore", 0.4 + q * 0.2)
				"incense": d.demon = maxf(0, d.demon - 0.8 - q * 0.5)
				"tools": d.kit = 0.04 + q * 0.02
				"china": d.food = minf(100, d.food + 8 + q * 4)

## The shops of our street take what suits them, and somebody always stands at the gate with an empty basket.
static func _street(g: Dictionary) -> void:
	if not g.wares.sell: return
	var got := 0.0
	var doors := []  # [kinds it takes, how many pieces, what it pays]
	if Mart.open(g):
		for s: Dictionary in g.mart.shops:
			var kinds := WareLore.LIST.keys().filter(func(k: String) -> bool: return s.k in WareLore.LIST[k].at)
			if kinds: doors.append([kinds, s.tier + int(s.owner == "sect"), 1.0 if s.owner == "sect" else 0.85, s])
	doors.append([WareLore.LIST.keys(), 1 + int(Halls.has_room(g, "market")), 0.65, {}])
	for x: Array in doors:
		for i in int(x[1]):
			var best := []
			var top := 0.0
			for o: Array in spare(g):
				if not o[0] in x[0]: continue
				var v: float = price(g, o[0], o[1]) * exp(-_full(g, "home", o[0]) * 0.06) * x[2]
				# Nobody buys a peerless piece from a basket.
				if x[3].is_empty() and o[1] >= 3: continue
				if v > top:
					top = v
					best = o
			if best.is_empty(): break
			g.wares.have[best[0]][best[1]] -= 1
			_fill(g, "home", best[0], 1.0)
			_spoken(g, best[0], best[1])
			got += top
			if x[3]: x[3].purse += top * 0.12
	if got > 0: Market.earn(g, "Our own wares", got)

# --- orders ---

static func order_text(g: Dictionary, o: Dictionary) -> String:
	return WareLore.ORDERS[o.why] % Region.site(g, o.site).get("name", "")

static func _order(g: Dictionary) -> void:
	var w: Dictionary = g.wares
	for o: Dictionary in w.orders.duplicate():
		if g.time < o.until: continue
		w.orders.erase(o)
		if not o.taken: continue
		seal(g, o.k, -9)
		g.fame = maxf(0, g.fame - 2)
		var s := Region.site(g, o.site)
		if s and Town.is_town(s): Trade._name(g, s, -6)
		Sim.say(g, "We had promised %d %s, and did not have them. People talk about it." % [o.n, ware_name(o.k).to_lower()], "bad")
	var can := WareLore.LIST.keys().filter(func(k: String) -> bool: return count(g, k) > 0 or shops(g).any(func(r: Dictionary) -> bool: return r.get("ware", "") == k))
	var towns := Trade.towns(g).filter(func(s: Dictionary) -> bool: return s.known)
	if can.is_empty() or towns.is_empty() or w.orders.size() >= 3 or not Rng.chance(g, 0.4): return
	var k: String = Rng.pick(g, can)
	var top := 0
	for d: Dictionary in makers(g, k).slice(0, 1): top = rank(d, k)
	# They ask for what we can just about do.
	var q := clampi(top - 1 + Rng.i(g, 0, 1), 1, 4)
	var n := Rng.i(g, 3, 6) if q < 3 else Rng.i(g, 1, 3)
	w.n += 1
	w.orders.append({"id": w.n, "k": k, "q": q, "n": n, "pay": ceili(price(g, k, q) * n * Rng.between(g, 1.5, 2.1)) + 1, "site": Rng.pick(g, towns).id, "why": Rng.i(g, 0, WareLore.ORDERS.size() - 1), "until": g.time + Rng.i(g, 6, 10) * Data.DAY, "taken": false})
	Sim.say(g, "Somebody wants to order %s with our seal on it." % ware_name(k).to_lower(), "info")

static func take_order(g: Dictionary, o: Dictionary) -> void: o.taken = true

static func refuse_order(g: Dictionary, o: Dictionary) -> void: if not o.taken: g.wares.orders.erase(o)

static func deliver_problem(g: Dictionary, o: Dictionary) -> String:
	return "" if count(g, o.k, o.q) >= o.n else "We have %d of %d" % [count(g, o.k, o.q), o.n]

static func deliver(g: Dictionary, o: Dictionary) -> bool:
	if not g.wares.orders.has(o) or deliver_problem(g, o): return false
	_take(g, o.k, o.n, o.q)
	g.wares.orders.erase(o)
	g.wares.sold += o.n
	Market.earn(g, "Orders for our wares", o.pay)
	seal(g, o.k, 3 + o.q * 1.5)
	var s := Region.site(g, o.site)
	if s and Town.is_town(s): Trade._name(g, s, 5)
	g.fame += 1
	note(g, "%d %s for %s" % [o.n, ware_name(o.k).to_lower(), s.get("name", "")])
	return true

# --- days ---

static func daily(g: Dictionary) -> void:
	if not open(g): return
	fresh(g)
	_ours(g, func() -> void: _day(g))

static func _day(g: Dictionary) -> void:
	var w: Dictionary = g.wares
	for key: String in w.full.keys():
		for k: String in w.full[key].keys():
			w.full[key][k] *= 0.8
			if w.full[key][k] < 0.1: w.full[key].erase(k)
		if w.full[key].is_empty(): w.full.erase(key)
	if w.mode.is_empty() or g.time >= w.mode.until:
		var all := WareLore.LIST.keys()
		var up: String = Rng.pick(g, all)
		all.erase(up)
		w.mode = {"up": up, "down": Rng.pick(g, all), "until": g.time + 10 * Data.DAY}
		if total(g) or shops(g): Sim.say(g, "Everybody wants %s now. Nobody wants to be seen with %s." % [ware_name(up).to_lower(), ware_name(w.mode.down).to_lower()], "info")
	# What nobody sees is forgotten.
	for k: String in WareLore.LIST: w.seal[k] = maxf(0, w.seal[k] - 0.12)
	_household(g)
	if shops(g).is_empty() and total(g) == 0: return
	_street(g)
	_order(g)
	if w.pieces: g.fame += 0.1 * w.pieces.size()
	if g.event.is_empty(): _moment(g)

# --- something happens ---

static func _moment(g: Dictionary) -> void:
	var w: Dictionary = g.wares
	if g.time >= w.fair + 15 * Data.DAY:
		w.fair = g.time
		if entries(g):
			g.event = {"id": "ware", "m": "fair", "k": "", "who": -1}
			return
	if g.time - w.get("last", -9999) < 5 * Data.DAY or not Rng.chance(g, 0.3): return
	var rooms := shops(g).filter(func(r: Dictionary) -> bool: return r.get("ware", "") and makers(g, r.ware))
	if rooms.is_empty(): return
	var k: String = Rng.pick(g, rooms).ware
	var who: Dictionary = {}
	for d: Dictionary in makers(g, k): if who.is_empty() and g.disciples.has(d): who = d
	if who.is_empty(): return
	var can := WareLore.MOMENTS.keys().filter(func(m: String) -> bool: return w.seal[k] >= WareLore.MOMENTS[m].get("seal", 0) and m != w.get("told", "") and (not m in ["batch", "fire", "accident"] or count(g, k) >= 3))
	w.last = g.time
	w.told = Rng.pick(g, can)
	g.event = {"id": "ware", "m": w.told, "k": k, "who": who.id}

## The best thing we could show at the fair: [ware, quality].
static func entries(g: Dictionary) -> Array:
	var out := []
	for k: String in WareLore.LIST: for q in range(4, 1, -1):
		if g.wares.have[k][q] > 0:
			out.append([k, q])
			break
	out.sort_custom(func(a: Array, b: Array) -> bool: return show_odds(g, a) > show_odds(g, b))
	return out.slice(0, 1)

static func show_odds(g: Dictionary, x: Array) -> int: return clampi([0, 5, 22, 48, 78][x[1]] + roundi(g.wares.seal[x[0]] * 0.12) + (6 if mood_of(g, x[0]) > 1 else 0), 3, 92)

static func over(g: Dictionary, e: Dictionary) -> bool:
	if e.m == "fair": return entries(g).is_empty()
	return Person.find(g, e.who).is_empty()

static func _low(s: String) -> String: return s.left(1).to_lower() + s.substr(1)

static func fx_text(x: Dictionary, k: String) -> String:
	var out := []
	for f: String in x:
		match f:
			"silver": out.append("spirit stones %+d" % x[f])
			"seal": out.append("our seal for %s %+d" % [ware_name(k).to_lower(), x[f]])
			"part": out.append("losing %d%% of our %s" % [-x[f], ware_name(k).to_lower()])
			"hand": out.append("the maker's hand %+d" % x[f])
			"secret": out.append("a secret of the craft")
			"fame": out.append("fame %+d" % x[f])
			"virtue": out.append("virtue %+d" % x[f])
			"mood": out.append("the maker's mood %+d" % x[f])
			"hp": out.append("wounds, %d%%" % -x[f])
	return Items.cap(", ".join(out)) if out else "Nothing comes of it"

static func _pays(g: Dictionary, x: Dictionary) -> bool: return g.stock.spirit + minf(0, x.get("silver", 0)) >= 0

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	if over(g, e): return {"title": "The fair of a hundred crafts 百工会" if e.m == "fair" else WareLore.MOMENTS[e.m].title, "text": "It has settled itself in the meantime.", "options": [["Good", "", true]]}
	if e.m == "fair":
		var x: Array = entries(g)[0]
		var opts := []
		for o: Array in WareLore.SHOW: opts.append([o[0], "%d%%: a prize of %d spirit stones, and our seal is known" % [clampi(show_odds(g, x) + o[1], 3, 92), prize(g, x, o)], true])
		opts.append(["We stay at home", "Nothing comes of it", true])
		return {"title": "The fair of a hundred crafts 百工会", "text": "Forty houses have laid out their best on forty tables. The judges are old, and hard to surprise. We could show our %s: %s." % [ware_name(x[0]).to_lower(), quality(x[1])], "options": opts}
	var m: Dictionary = WareLore.MOMENTS[e.m]
	var d := Person.find(g, e.who)
	var opts := []
	for o: Array in m.opts: opts.append([o[0], fx_text(o[1], e.k) if o.size() < 6 else "%d%%: %s. Otherwise: %s" % [o[3], _low(fx_text(o[1], e.k)), _low(fx_text(o[4], e.k))], _pays(g, o[1])])
	return {"title": m.title, "text": m.text % Lives.short(d) if "%s" in m.text else m.text, "options": opts, "who": d}

static func prize(g: Dictionary, x: Array, o: Array) -> int: return roundi((8 + price(g, x[0], x[1]) * 3) * o[2])

static func choose(g: Dictionary, i: int) -> void:
	var e: Dictionary = g.event
	var gone := over(g, e)
	if e.m == "fair":
		g.event = {}
		if not gone and i < 2: _ours(g, func() -> void: _show(g, entries(g)[0], WareLore.SHOW[i]))
		return
	var m: Dictionary = WareLore.MOMENTS[e.m]
	var o: Array = m.opts[clampi(i, 0, 2)]
	if not gone and not _pays(g, o[1]): return
	g.event = {}
	if gone: return
	var luck := [true]
	if o.size() == 6: _ours(g, func() -> void: luck[0] = Rng.chance(g, o[3] / 100.0))
	_ours(g, func() -> void: _do(g, e, o[1] if luck[0] else o[4]))
	Sim.say(g, "%s: %s" % [m.title, o[2] if luck[0] else o[5]], "good" if luck[0] else "bad")

static func _show(g: Dictionary, x: Array, o: Array) -> void:
	var win := Rng.chance(g, clampi(show_odds(g, x) + o[1], 3, 92) / 100.0)
	var pay := prize(g, x, o)
	g.wares.have[x[0]][x[1]] -= 1
	if win:
		Market.earn(g, "Our own wares", pay)
		seal(g, x[0], 14 * o[2])
		g.fame += 4
		Sim.say(g, "Our %s has won the fair of a hundred crafts. The judges asked for our seal twice." % ware_name(x[0]).to_lower(), "good")
		note(g, "First prize for our %s" % ware_name(x[0]).to_lower())
	else:
		seal(g, x[0], 2)
		Sim.say(g, "The prize of the fair went to a table in the corner. But people have seen our %s now." % ware_name(x[0]).to_lower(), "info")

static func _do(g: Dictionary, e: Dictionary, x: Dictionary) -> void:
	var d := Person.find(g, e.who)
	if x.has("silver"):
		if x.silver > 0: Market.earn(g, "Our own wares", x.silver)
		else: Market.spend(g, "Our own wares", -int(x.silver))
	if x.has("seal"): seal(g, e.k, x.seal)
	if x.has("part"): for q in 5: g.wares.have[e.k][q] -= ceili(g.wares.have[e.k][q] * -x.part / 100.0)
	if x.has("hand"): practise(g, d, e.k, x.hand)
	if x.has("secret") and not find_secret(g, e.k, Lives.short(d)): practise(g, d, e.k, 8)
	if x.has("mood"): Mind.remember(g, d, "pride" if x.mood > 0 else "slight", "What was decided in the workshop", x.mood)
	if x.has("hp"): d.hp = maxf(5, d.hp * (1.0 + x.hp / 100.0))
	g.fame = maxf(0, g.fame + x.get("fame", 0))
	if x.has("virtue"): g.virtue = clampf(g.virtue + x.virtue, -100, 100)
