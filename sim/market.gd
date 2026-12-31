class_name Market
## Money and prices. What the whole region makes, burns, fights over and eats decides what a cart of anything is worth.

## lot: how much changes hands at once. base: what a lot is worth in an ordinary week, in spirit stones.
const GOODS := {
	"wood": {"lot": 10, "base": 1.4}, "stone": {"lot": 10, "base": 1.4}, "rice": {"lot": 10, "base": 1.5},
	"herbs": {"lot": 5, "base": 2.0}, "ore": {"lot": 3, "base": 2.2}, "hide": {"lot": 2, "base": 2.0},
}
const NAMES := {"pills": "Pills", "arms": "Arms and armour"}  ## priced like goods, but sold piece by piece
const SEASON := {
	"Winter": {"rice": 1.35, "herbs": 1.3, "wood": 1.25, "hide": 1.25}, "Autumn": {"rice": 0.78, "wood": 1.1}, "Spring": {"herbs": 0.85, "rice": 1.15},
	"Summer": {"stone": 0.88, "herbs": 0.9}, "Late summer": {"wood": 0.9, "hide": 0.85},
}
const MAKES := {"iron": "ore", "reed": "herbs", "cinder": "pills", "moss": "stone", "kite": "wood", "veil": "hide", "crane": "herbs", "ink": "wood", "silk": "hide", "night": "pills", "scale": "ore", "maw": "stone"}
const NEWS := [
	["Floods below Salt Bridge have drowned the rice", "rice", 1.6], ["A bumper harvest: carts are queueing at every mill", "rice", 0.6],
	["Something large has moved into the forest. Nobody is felling", "wood", 1.6], ["A new seam at Glass Gully has made ore cheap", "ore", 0.6],
	["A coughing sickness in the low villages", "pills", 1.7], ["Rot in the southern herb fields", "herbs", 1.6],
	["The magistrate is building a wall, and then another wall", "stone", 1.7], ["Every daughter in Persimmon Market is marrying in fur", "hide", 1.6],
	["Bandits are arming themselves, and so is everybody else", "arms", 1.5], ["Someone has been selling painted tin as swords", "arms", 0.65],
	["Cinder Hall has emptied its cellars onto the pill market", "pills", 0.6], ["A quarry was gambled away in one night. Stone is cheap", "stone", 0.6],
]
const LOAN := {"get": 30, "owe": 36, "days": 15}

static func setup(g: Dictionary) -> void:
	if not g.has("market"): g.market = {}
	var m: Dictionary = g.market
	for k: Array in [["now", {}], ["was", {}], ["deal", {}], ["news", []], ["small", 0.0], ["book", {}], ["last", {}], ["opened", int(g.stock.spirit)], ["loan", {}], ["lent", -9999], ["pedlar", g.time + 3 * Data.DAY], ["orders", []], ["filled", 0]]:
		if not m.has(k[0]): m[k[0]] = k[1]
	for k: String in GOODS.keys() + NAMES.keys():
		if not m.now.has(k): m.now[k] = 1.0
		if not m.was.has(k): m.was[k] = m.now[k]
	for k: String in GOODS: if not m.deal.has(k): m.deal[k] = {"sell": 0, "buy": 0}
	for id: String in g.sects: if not g.sects[id].has("wealth"): g.sects[id].wealth = 50.0

static func good_name(k: String) -> String:
	return NAMES[k] if NAMES.has(k) else Data.RES_NAME[k]

# --- the purse and the books ---

static func earn(g: Dictionary, what: String, v: float) -> void:
	if what != "Gifts": v *= (1.0 + Fate.sum(g, "coin") / 100.0) * Heaven.sells(g) * Tenets.sells(g) * Concord.sells(g)
	g.market.small += v
	var whole := floori(g.market.small)
	g.market.small -= whole
	g.stock.spirit += whole
	g.market.book[what] = g.market.book.get(what, 0.0) + v

static func spend(g: Dictionary, what: String, v: int) -> void:
	g.stock.spirit -= v
	g.market.book[what] = g.market.book.get(what, 0.0) - v

## Everything that moved without a name of its own: building, gifts, crystals dug, journeys.
static func rest(g: Dictionary) -> int:
	var named := 0.0
	for k: String in g.market.book: named += g.market.book[k]
	return roundi(g.stock.spirit + g.market.small - g.market.opened - named)

static func close_books(g: Dictionary) -> void:
	var m: Dictionary = g.market
	m.last = m.book.duplicate()
	var other := rest(g)
	if other: m.last["Dug, found and built"] = float(other)
	m.book = {}
	m.opened = int(g.stock.spirit)

# --- prices ---

## Why a price is heading where it is heading: [reason, factor].
static func pull(g: Dictionary, k: String) -> Array:
	var out := []
	var s: String = Cultivation.season(g)[0]
	if SEASON.get(s, {}).has(k): out.append([s, SEASON[s][k]])
	if g.wars and k in ["ore", "pills", "arms", "hide"]: out.append(["War between sects", {"ore": 1.2, "pills": 1.3, "arms": 1.35, "hide": 1.1}[k]])
	for id: String in MAKES:
		if MAKES[id] != k or not g.sects.has(id): continue
		var name: String = Sects.ALL[id].name
		if Sects.at_war(g, id): out.append(["The %s is too busy fighting to trade" % name, 1.25])
		elif g.sects[id].wealth > 90: out.append(["The %s is selling hard" % name, 0.88])
		elif g.sects[id].wealth < 20: out.append(["The %s has little left to sell" % name, 1.15])
	out.append_array(Bank.pull(g, k))
	if Endless.mod(g, k, 1.0) != 1.0: out.append([Endless.AGES[g.age.id].name, Endless.mod(g, k, 1.0)])
	for n: Dictionary in g.market.news: if n.good == k: out.append([n.text, n.mult])
	if Hardship.mod(g, "price", 1.0) != 1.0 and Hardship.LIST[g.want.id].good == k: out.append([Hardship.LIST[g.want.id].name, Hardship.mod(g, "price", 1.0)])
	return out

static func aim(g: Dictionary, k: String) -> float:
	var v := 1.0
	for p: Array in pull(g, k): v *= p[1]
	return clampf(v, 0.35, 3.0)

## The going rate for one lot, before anybody takes a cut.
static func price(g: Dictionary, k: String) -> float:
	return GOODS[k].base * g.market.now[k]

static func trend(g: Dictionary, k: String) -> int:
	var d: float = g.market.now[k] - g.market.was[k]
	return 1 if d > 0.02 else (-1 if d < -0.02 else 0)

static func pill_price(g: Dictionary, pill: String) -> float:
	var c: Dictionary = Data.PILLS[pill].cost
	return (c.herbs * 0.55 + c.get("spirit", 0) * 1.3 + c.get("hide", 0) + 0.8) * [1.0, 1.15, 1.35, 1.7, 2.2][Data.PILLS[pill].tier] * g.market.now.pills

static func gear_price(g: Dictionary, it: Dictionary) -> int:
	return maxi(1, roundi(Items.value(it) * g.market.now.arms))

## What living costs. Wages follow it.
static func living(g: Dictionary) -> float:
	return clampf(0.6 + 0.4 * g.market.now.rice, 0.8, 1.4)

static func _nudge(g: Dictionary, k: String, by: float) -> void:
	g.market.now[k] = clampf(g.market.now[k] * by, 0.3, 3.5)

# --- buying and selling at home ---

## The middleman's cut, from 0.3 for a passing pedlar down to 0.05 for a master of our own.
static func cut(d: Dictionary) -> float:
	if d.is_empty(): return 0.3
	return clampf(0.22 - 0.05 * Halls.grade(d, "road") - Mind.temper(d).social * 0.07, 0.05, 0.3)

## Carries out the most profitable standing order, one lot. "" when there is none.
static func trade(g: Dictionary, d: Dictionary) -> String:
	var c := cut(d)
	var best := ""
	var top := 0.0
	var buying := false
	for k: String in GOODS:
		var o: Dictionary = g.market.deal[k]
		var lot: int = GOODS[k].lot
		if o.sell and g.stock[k] >= maxi(o.sell, Steward.kept(g, k)) + lot and price(g, k) > top:
			top = price(g, k)
			best = k
			buying = false
		if o.buy and g.stock[k] + lot <= o.buy and g.stock.spirit >= ceili(price(g, k) * (1 + c)) + 2:
			# What we lack comes before what we could sell.
			var v: float = 10.0 * (1.0 - g.stock[k] / float(o.buy))
			if v > top:
				top = v
				best = k
				buying = true
	if not best: return ""
	var lot: int = GOODS[best].lot
	if buying:
		var cost := price(g, best) * (1 + c)
		g.stock[best] += lot
		earn(g, "Bought at market", -cost)
		_nudge(g, best, 1.05)
		return "bought %d %s" % [lot, Data.RES_NAME[best].to_lower()]
	g.stock[best] -= lot
	earn(g, "Sold at market", price(g, best) * (1 - c))
	_nudge(g, best, 0.95)
	return "sold %d %s" % [lot, Data.RES_NAME[best].to_lower()]

## Disciples spend what they earn: on gear from the stores if the rules allow, and on small comforts.
static func shop(g: Dictionary, d: Dictionary) -> void:
	if g.rules.shop:
		for it: Dictionary in g.vault:
			var cost := gear_price(g, it)
			if not it.get("unique", "") and not it.has("kin") and Items.better(d, it) and d.purse >= cost:
				g.vault.erase(it)
				d.purse -= cost
				earn(g, "Sold to disciples", cost)
				Items.receive(g, d, it)
				Person.feel(g, d, "Bought %s with my own money" % it.name, 8, 3)
				Sim.say(g, "%s bought %s from the stores for %d." % [d.name, it.name, cost], "info", d.id)
				return
	if d.purse >= 6 and Halls.has_room(g, "market"):
		var v := 1 + int(d.purse / 12)
		d.purse -= v
		earn(g, "Stall rents", v * 0.6)
		Person.feel(g, d, Rng.pick(g, ["Sesame cakes from the market", "New ribbons from the market", "A puppet show at the market", "Good wine from the market"]), 4 + mini(4, v), 3)

# --- caravans ---

## What a place pays over the odds for, and what it makes itself. Settled by the place, not the day.
static func tastes(s: Dictionary) -> Dictionary:
	var k: Array = GOODS.keys()
	var h := absi(hash("%s taste" % s.name))
	var a: String = k[h % 6]
	var b: String = k[(h / 7 + 1) % 6]
	var c: String = k[(h / 53 + 3) % 6]
	var out := {a: 1.7}
	if b != a: out[b] = 1.35
	if not out.has(c): out[c] = 0.55
	return out

static func takes_trade(g: Dictionary, s: Dictionary) -> bool:
	return s.known and (s.kind == "village" or s.kind == "seat" and g.sects[s.sect].rel > -15)

## The best cart three pairs of hands per person can fill without emptying the stores.
static func cargo(g: Dictionary, s: Dictionary, n: int) -> Dictionary:
	var left := {}
	for k: String in GOODS: left[k] = g.stock[k] - maxi(maxi(g.market.deal[k].sell, Steward.kept(g, k)), g.disciples.size() * 4 if k == "rice" else (15 if GOODS[k].lot == 10 else GOODS[k].lot))
	var out := {}
	for i in n * 4:
		var best := ""
		var top := 0.0
		for k: String in GOODS:
			# Each further lot of the same thing sells for less.
			var v: float = Trade.price(g, s, k) * pow(0.88, out.get(k, 0) / float(GOODS[k].lot))
			if left[k] >= GOODS[k].lot and v > top:
				top = v
				best = k
		if not best: break
		left[best] -= GOODS[best].lot
		out[best] = out.get(best, 0) + GOODS[best].lot
	return out

static func worth(g: Dictionary, s: Dictionary, cart: Dictionary, party: Array) -> float:
	var v := 0.0
	for k: String in cart:
		for i in int(cart[k] / GOODS[k].lot): v += Trade.price(g, s, k) * pow(0.88, i)
	var tongue := 0.0
	for d: Dictionary in party: tongue = maxf(tongue, 0.05 * Halls.grade(d, "road") + (0.08 if d.hall == "road" else 0.0) + Mind.temper(d).social * 0.1 + 0.008 * Stats.edge(d, "grace") + 0.006 * d.skills.talk)
	return v * (0.95 + tongue)

## A party reaches the place it was sent to trade with.
static func sell_cargo(g: Dictionary, t: Dictionary, s: Dictionary) -> void:
	var v := worth(g, s, t.cargo, t.party) * Nine.trade(g, s, t.cargo)
	for k: String in t.cargo:
		_nudge(g, k, pow(0.97, t.cargo[k] / GOODS[k].lot))
		Trade.push(g, s, k, t.cargo[k] / float(GOODS[k].lot))
	Trade.see(g, s)
	t.taking = v
	t.cargo = {}
	g.market.carts = g.market.get("carts", 0) + 1
	s.traded = g.time
	if s.sect: Sects.change(g, s.sect, 3, "Honest trade at their gate")
	Sim.say(g, "%s sold the whole cart at %s for %d spirit stones." % [Region.names(t.party), s.name, roundi(v)], "good")

# --- paid orders from outside ---

static func _from(g: Dictionary) -> Array:
	var out := []
	for s: Dictionary in g.region.sites:
		if s.kind == "village": out.append([s.name, ""])
		elif s.kind == "seat" and g.sects[s.sect].rel > -10: out.append(["The %s" % Sects.ALL[s.sect].name, s.sect])
	return out

## Outsiders ask halls that have people in them for what those halls make.
static func _ask(g: Dictionary) -> void:
	if g.market.orders.size() >= 4: return
	var busy: Array = Halls.HALLS.keys().filter(func(h: String) -> bool: return h != "road" and Person.everyone(g).any(func(d: Dictionary) -> bool: return d.job and Halls.JOBS[d.job.id].hall == h))
	if busy.is_empty() or not Rng.chance(g, 0.3 + (0.2 if Halls.holders(g, "trader") else 0.0) + minf(0.2, g.fame * 0.004)): return
	var h: String = Rng.pick(g, busy)
	var from: Array = Rng.pick(g, _from(g))
	var o := {"id": g.next_id, "hall": h, "from": from[0], "sect": from[1], "taken": false, "until": g.time + int(2.5 * Data.DAY), "have": 0.0, "kind": "", "what": "", "n": 1, "fee": 0}
	g.next_id += 1
	var big := Halls.level(g, h)
	match h:
		"cauldron":
			o.kind = "pill"
			o.what = Rng.pick(g, ["heal", "qi", "heal", "clarity", "calm"] if big else ["heal", "qi"])
			o.n = Rng.i(g, 2, 3 + big)
			o.fee = ceili(pill_price(g, o.what) * o.n * 1.4)
		"anvil":
			o.kind = "gear"
			o.what = "weapon" if Halls.has_room(g, "forge") and (not Halls.has_room(g, "loom") or Rng.chance(g, 0.5)) else "armor"
			o.n = mini(3, Rng.i(g, 0, 1 + big))  # the least tier they will take
			o.fee = ceili((Data.TIER_VALUE[o.n] * 1.4 + 3) * g.market.now.arms)
		"hearth", "works":
			o.kind = "res"
			o.what = "rice" if h == "hearth" else Rng.pick(g, ["wood", "stone"])
			o.n = Rng.i(g, 2, 3 + big) * 10
			o.fee = ceili(price(g, o.what) * o.n / 10.0 * 1.4)
		"blade", "scripture":
			o.kind = "hours"
			o.n = Rng.i(g, 3, 5 + big * 2) * 4
			o.fee = ceili(o.n * 0.34)
	g.market.orders.append(o)
	Sim.say(g, "%s asks the %s: %s, for %d spirit stones." % [o.from, Halls.HALLS[h].name, order_text(o).to_lower(), o.fee], "info")

static func order_text(o: Dictionary) -> String:
	match o.kind:
		"pill": return "%d %ss" % [o.n, Data.PILLS[o.what].name.to_lower()]
		"gear": return "A %s, %s or better" % ["weapon" if o.what == "weapon" else "suit of armour", Data.GEAR_TIERS[o.n][0].to_lower()]
		"res": return "%d %s" % [o.n, Data.RES_NAME[o.what].to_lower()]
	return "%d hours of %s" % [o.n, "guards on their road" if o.hall == "blade" else "copying"]

static func order_ready(g: Dictionary, o: Dictionary) -> bool:
	match o.kind:
		"pill": return g.pills[o.what] >= o.n
		"gear": return not _piece(g, o).is_empty()
		"res": return g.stock[o.what] >= o.n + Steward.kept(g, o.what)
	return o.have >= o.n

## The plainest piece that will do.
static func _piece(g: Dictionary, o: Dictionary) -> Dictionary:
	var best := {}
	for it: Dictionary in g.vault: if Arms.family(it.slot) == o.what and it.tier >= o.n and not it.get("unique", "") and not it.has("kin") and not Essence.is_one(it) and (best.is_empty() or Items.rank(it) < Items.rank(best)): best = it
	return best

static func accept(g: Dictionary, o: Dictionary) -> void:
	o.taken = true
	o.until = g.time + 7 * Data.DAY

static func deliver(g: Dictionary, o: Dictionary) -> bool:
	if not o.taken or not order_ready(g, o): return false
	match o.kind:
		"pill": g.pills[o.what] -= o.n
		"gear": g.vault.erase(_piece(g, o))
		"res": g.stock[o.what] -= o.n
	g.market.orders.erase(o)
	g.market.filled += 1
	earn(g, "Outside orders", o.fee)
	g.fame += 1
	if o.sect: Sects.change(g, o.sect, 5, "We filled their order")
	Sim.say(g, "%s paid %d spirit stones for %s." % [o.from, o.fee, order_text(o).to_lower()], "good")
	return true

## Pills promised to outsiders, on top of what we keep for ourselves.
static func promised(g: Dictionary, pill: String) -> int:
	var n := 0
	for o: Dictionary in g.market.orders: if o.taken and o.kind == "pill" and o.what == pill: n += o.n
	return n

static func hours(g: Dictionary, hall: String, v: float) -> void:
	for o: Dictionary in g.market.orders:
		if o.taken and o.kind == "hours" and o.hall == hall and o.have < o.n:
			o.have += v
			return

# --- the lender ---

static func loan_problem(g: Dictionary) -> String:
	if g.market.loan: return "One loan at a time"
	if g.time - g.market.lent < 10 * Data.DAY: return "The lender wants a rest from us"
	return ""

static func borrow(g: Dictionary) -> bool:
	if loan_problem(g): return false
	g.market.loan = {"owe": LOAN.owe, "until": g.time + LOAN.days * Data.DAY}
	earn(g, "Borrowed", LOAN.get)
	return true

static func repay(g: Dictionary) -> bool:
	if g.market.loan.is_empty() or g.stock.spirit < g.market.loan.owe: return false
	spend(g, "Loan repaid", g.market.loan.owe)
	g.market.loan = {}
	g.market.lent = g.time
	return true

static func _collect(g: Dictionary) -> void:
	if repay(g):
		Sim.say(g, "The lender's man came, counted twice and bowed. The debt is paid.", "info")
		return
	var owe: int = g.market.loan.owe - int(g.stock.spirit)
	spend(g, "Loan repaid", int(g.stock.spirit))
	var took := []
	g.vault.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Items.rank(a) > Items.rank(b))
	while owe > 0 and g.vault:
		var it: Dictionary = g.vault.pop_front()
		owe -= gear_price(g, it)
		took.append(it.name)
		if it.get("unique", ""):
			var rich: String = g.sects.keys().reduce(func(a: String, b: String) -> String: return a if g.sects[a].wealth >= g.sects[b].wealth else b)
			Relics.goes(g, it.unique, rich, "Taken for a debt, and sold on to the %s" % Sects.ALL[rich].name)
	g.fame = maxi(0, g.fame - 10)
	g.market.loan = {}
	g.market.lent = g.time + 15 * Data.DAY
	Sim.say(g, "The lender's men emptied the chest%s. The whole region has heard." % (" and carried off %s" % ", ".join(took) if took else ""), "bad")

# --- the region's own economy ---

static func daily(g: Dictionary) -> void:
	var m: Dictionary = g.market
	m.news = m.news.filter(func(n: Dictionary) -> bool: return n.until > g.time)
	m.was = m.now.duplicate()
	for k: String in m.now: m.now[k] = clampf(lerpf(m.now[k], aim(g, k), 0.16) * Rng.between(g, 0.97, 1.03), 0.3, 3.5)
	for id: String in g.sects:
		# Each sect lives by one trade. War burns the money; a full chest hires blades.
		var st: Dictionary = g.sects[id]
		var war := not Sects.at_war(g, id).is_empty()
		st.wealth = clampf(st.wealth + (m.now[MAKES[id]] - 1.0) * 2.5 + (0.6 if st.pact else 0.0) + Region.held(g, id).size() * 0.5 - (3.0 if war else 0.0) + (50 - st.wealth) * 0.02, 0, 150)
	if g.goal < 4: return
	if m.news.size() < 2 and Rng.chance(g, 0.25):
		var fresh: Array = NEWS.filter(func(n: Array) -> bool: return not m.news.any(func(x: Dictionary) -> bool: return x.good == n[1]))
		var n: Array = Rng.pick(g, fresh)
		m.news.append({"text": n[0], "good": n[1], "mult": n[2], "until": g.time + 6 * Data.DAY})
		Sim.say(g, "News from the road: %s." % (n[0][0].to_lower() + n[0].substr(1)), "info")
	for o: Dictionary in m.orders.duplicate():
		if g.time < o.until: continue
		m.orders.erase(o)
		if not o.taken: continue
		g.fame = maxi(0, g.fame - 3)
		if o.sect: Sects.change(g, o.sect, -6, "We promised and did not deliver")
		Sim.say(g, "%s waited for %s until today, and will tell people so." % [o.from, order_text(o).to_lower()], "bad")
	_ask(g)
	if m.loan and g.time >= m.loan.until: _collect(g)
	if g.time >= m.pedlar:
		m.pedlar = g.time + 3 * Data.DAY
		if Halls.holders(g, "trader").is_empty():
			var did := []
			for i in 2:
				var s := trade(g, {})
				if s and did.has(s): did = ["%s %d %s" % [s.get_slice(" ", 0), int(s.get_slice(" ", 1)) * 2, s.split(" ", true, 2)[2]]]
				elif s: did.append(s)
			if did: Sim.say(g, "A pedlar at the gate %s for us, and kept a third." % " and ".join(did), "info")
