class_name Trade
## Roads of silver 商路. Every town has stores of its own. What it makes is cheap there, what it lacks is dear, and what
## somebody carries from one to the other is gone here and there again: carts of the great houses, and our own caravans
## with a leader, a route, a purse and people who would like to have it. What we know of a price is as old as the last
## person who came from there. g.trade; the goods and what they cost in the whole land are in Market.
##
## towns: {site: {has: {good: level}, name, branch}}. A level of 1 is an ordinary week; prices follow it.
## lines: our caravans. A line on the road is a trip with the aim "line", see Region.

const LINES := 3  ## caravans at once, and one more for every two branches
const STOPS := 4
const LOTS := 4  ## of goods, for every pair of hands, see Travel.load_of
const BACK := 0.2  ## how much of the way to an ordinary week a town goes in a day
const DUE := 0.05
const SHORT := 0.45  ## below this level a town is in want of something
const BRANCH := {"spirit": 30, "wood": 30}
const TRUST := 15.0  ## how well a town must know us before it sells us a house

static func fresh(g: Dictionary) -> void:
	if not g.has("trade"): g.trade = {"rng": hash(int(g.seed) * 89 + 2909) & 0xffffffff, "n": 0, "towns": {}, "seen": {}, "lines": [], "log": [], "runs": 0, "made": 0.0, "fed": 0}

## With its own dice, so that trade changes nothing else in the world.
static func _ours(g: Dictionary, what: Callable) -> void:
	var keep: int = g.rng
	g.rng = g.trade.rng
	what.call()
	g.trade.rng = g.rng
	g.rng = keep

static func open(g: Dictionary) -> bool: return g.has("trade") and Region.open(g)

static func note(g: Dictionary, text: String) -> void:
	g.trade.log.push_front([g.time, text])
	g.trade.log = g.trade.log.slice(0, 14)

# --- what a town has ---

static func towns(g: Dictionary) -> Array: return g.region.sites.filter(func(s: Dictionary) -> bool: return Town.is_town(s))

static func of(g: Dictionary, s: Dictionary) -> Dictionary:
	var key := str(s.id)
	if not g.trade.towns.has(key):
		var has := {}
		for k: String in Market.GOODS: has[k] = 1.0
		g.trade.towns[key] = {"has": has, "luck": has.duplicate(), "name": 0.0, "branch": {}}
	return g.trade.towns[key]

static func size(s: Dictionary) -> float:
	return TradeLore.SIZE.get(s.get("sort", "seat" if s.kind == "seat" else ""), 9.0)

## What a town pays for something, against what it costs in the whole land.
static func rate(g: Dictionary, s: Dictionary, k: String) -> float:
	var likes: float = Market.tastes(s).get(k, 1.0)
	if not g.has("trade") or not Town.is_town(s): return likes
	return clampf(likes * pow(of(g, s).has[k], -0.7), 0.3, 4.0)

## So many lots come into the town, or leave it.
static func push(g: Dictionary, s: Dictionary, k: String, lots: float) -> void:
	if not g.has("trade") or not Town.is_town(s) or not Market.GOODS.has(k): return
	var t := of(g, s)
	t.has[k] = clampf(t.has[k] + lots / (size(s) * Hearth.size(g, s)), 0.1, 3.0)

## Where the stores of a town are heading: down in a flood, a drought, or a war.
static func aim(g: Dictionary, s: Dictionary, k: String) -> float:
	var v := 1.0
	var a: Dictionary = Nine.affair(g, s.id) if Nine.on(g) else {}
	if a: v *= TradeLore.TROUBLE.get(a.id, {}).get(k, 1.0)
	if Afoot.hurt(g, s): v *= 0.5 if k == "rice" else 0.7
	if s.sect and Sects.at_war(g, s.sect) and k in ["ore", "herbs", "hide"]: v *= 0.65
	return v

## What a town is short of, the worst first.
static func wants(g: Dictionary, s: Dictionary) -> Array:
	var has: Dictionary = of(g, s).has
	var out: Array = has.keys().filter(func(k: String) -> bool: return has[k] < SHORT)
	out.sort_custom(func(a: String, b: String) -> bool: return has[a] < has[b])
	return out

# --- what we know ---

static func see(g: Dictionary, s: Dictionary) -> void:
	if not g.has("trade") or not Town.is_town(s): return
	var f := {}
	for k: String in Market.GOODS: f[k] = snappedf(rate(g, s, k), 0.01)
	g.trade.seen[str(s.id)] = {"at": g.time, "f": f}

static func seen(g: Dictionary, s: Dictionary) -> Dictionary: return g.trade.seen.get(str(s.id), {})

## Days since somebody last brought word from there, or -1.
static func age(g: Dictionary, s: Dictionary) -> int:
	var k := seen(g, s)
	return int((g.time - k.at) / Data.DAY) if k else -1

## What we believe one lot costs there. -1 when nobody has told us.
static func guess(g: Dictionary, s: Dictionary, k: String) -> float:
	var x := seen(g, s)
	return Market.price(g, k) * x.f[k] if x else -1.0

static func price(g: Dictionary, s: Dictionary, k: String) -> float: return Market.price(g, k) * rate(g, s, k)

## The places we have word from, and that let us in.
static func known(g: Dictionary) -> Array:
	return towns(g).filter(func(s: Dictionary) -> bool: return s.known and not seen(g, s).is_empty())

static func can_stop(g: Dictionary, s: Dictionary) -> bool: return Town.is_town(s) and Market.takes_trade(g, s) and not Upper.is_place(s.id)

## The best run anybody has told us about: [good, from, to, what one lot gains].
static func best_runs(g: Dictionary, most := 3) -> Array:
	var all := known(g).filter(func(s: Dictionary) -> bool: return can_stop(g, s))
	var out := []
	for k: String in Market.GOODS:
		var a := {}
		var b := {}
		for s: Dictionary in all:
			if a.is_empty() or guess(g, s, k) < guess(g, a, k): a = s
			if b.is_empty() or guess(g, s, k) > guess(g, b, k): b = s
		if a and b.id != a.id: out.append([k, a, b, guess(g, b, k) * (1 - due(g, b)) - guess(g, a, k) * (1 + due(g, a))])
	out.sort_custom(func(x: Array, y: Array) -> bool: return x[3] > y[3])
	return out.filter(func(x: Array) -> bool: return x[3] > 0.3).slice(0, most)

# --- what they think of us there ---

static func name_in(g: Dictionary, s: Dictionary) -> float: return of(g, s).name

static func name_text(v: float) -> String:
	for x: Array in TradeLore.NAME: if v >= x[0]: return x[1]
	return TradeLore.NAME[-1][1]

static func _name(g: Dictionary, s: Dictionary, by: float) -> void:
	var t := of(g, s)
	t.name = clampf(t.name + by, -40, 100)

## The part of every price that stays with the town.
static func due(g: Dictionary, s: Dictionary) -> float:
	var t := of(g, s)
	if t.branch: return 0.0
	var v := DUE - clampf(t.name, -40, 60) * 0.0007
	if s.sect and g.sects.has(s.sect): v += clampf(-g.sects[s.sect].rel, 0, 60) * 0.002
	return clampf(v, 0.0, 0.2)

# --- a caravan ---

static func most(g: Dictionary) -> int: return LINES + branches(g).size() / 2

static func line(g: Dictionary, id: int) -> Dictionary:
	for l: Dictionary in g.trade.lines: if l.id == id: return l
	return {}

static func make(g: Dictionary, who: Array, stops: Array, purse: int, own: bool, again: bool) -> Dictionary:
	g.trade.n += 1
	var l := {"id": g.trade.n, "who": who.duplicate(), "stops": stops.duplicate(), "purse": purse, "own": own, "again": again, "trip": -1, "rest": 0, "runs": 0, "made": 0.0, "last": 0.0, "book": []}
	g.trade.lines.append(l)
	return l

static func drop(g: Dictionary, l: Dictionary) -> void: g.trade.lines.erase(l)

static func problem(g: Dictionary, who: Array, stops: Array, purse: int, own := true) -> String:
	if not open(g): return "Reach the fourth goal first"
	if who.is_empty(): return "Choose who goes"
	if who.size() > Region.PARTY: return "Three at most"
	if stops.is_empty(): return "Choose where to go"
	if who.size() >= g.disciples.size(): return "Someone must stay home"
	if g.enemies: return "The valley is under attack"
	if purse > g.stock.spirit: return "Not enough spirit stones"
	for id: int in who:
		var d := Person.find(g, id)
		if d.is_empty() or Region.can_go(d) or Myself.is_me(d) or g.trib and g.trib.who == id: return "Someone is not fit to travel"
	for id: int in stops: if not can_stop(g, Region.site(g, id)): return "Nobody will trade with us at %s" % Roam.name_at(g, id)
	if purse == 0 and (not own or spare(g).is_empty() and Wares.spare(g).is_empty()): return "Neither goods nor silver to trade with"
	return ""

## What our stores can do without, in lots.
static func spare(g: Dictionary) -> Dictionary:
	var out := {}
	for k: String in Market.GOODS:
		var lot: int = Market.GOODS[k].lot
		var keep: int = maxi(maxi(g.market.deal[k].sell, Steward.kept(g, k)), g.disciples.size() * 4 if k == "rice" else (15 if lot == 10 else lot))
		var n: int = (int(g.stock[k]) - keep) / lot
		if n > 0: out[k] = n
	return out

static func party_of(g: Dictionary, who: Array) -> Array:
	return who.map(func(id: int) -> Dictionary: return Person.find(g, id)).filter(func(d: Dictionary) -> bool: return not d.is_empty())

static func room(ride: String, people: int) -> int: return Travel.load_of(ride, people) * LOTS

static func leg(g: Dictionary, from: int, to: int, party: Array, ride: String) -> int:
	return Region.road(Region.site(g, to), party, g, ride) if from < 0 else maxi(2, Travel.hours(Lands.hours(g, from, to), ride))

## How long the whole round takes, in hours.
static func way(g: Dictionary, stops: Array, party: Array) -> int:
	var ride := Travel.best(g, party, "trade")
	var n := 0
	var at := -1
	for id: int in stops:
		n += leg(g, at, id, party, ride)
		at = id
	return n + (leg(g, -1, at, party, ride) if at >= 0 else 0)

static func set_out(g: Dictionary, l: Dictionary) -> bool:
	if l.trip >= 0 or problem(g, l.who, l.stops, l.purse, l.own): return false
	var party := party_of(g, l.who)
	for d: Dictionary in party:
		d.task = {}
		d.roamed = g.time
		g.disciples.erase(d)
		Lives.kept(g, d, "journey")
	var ride := Travel.pick(g, party, "trade", false, "")
	var id: int = g.next_id
	g.next_id += 1
	var t := {"id": id, "ride": ride, "party": party, "site": l.stops[0], "stage": "out", "start": g.time, "at": g.time + leg(g, -1, l.stops[0], party, ride) * Data.HOUR, "loot": {}, "finds": [], "road": false, "aim": "line", "own": false, "well": true, "cargo": {}, "taking": 0.0,
		"line": l.id, "leg": 0, "from": -1, "purse": float(l.purse), "book": [], "put": float(l.purse)}
	if l.own:
		# What will fetch most on the way, as far as anybody knows.
		var left := spare(g)
		for i in room(ride, party.size()):
			var top := 0.0
			var best := ""
			for k: String in left:
				var v := later(g, t, k, t.cargo.get(k, 0) / float(Market.GOODS[k].lot), -1)
				if left[k] > 0 and v > maxf(top, Market.price(g, k) * 0.9):
					top = v
					best = k
			if not best: break
			left[best] -= 1
			_load(t, best, 1)
			g.stock[best] -= int(Market.GOODS[best].lot)
			t.put += Market.price(g, best) * 0.8
		t.wares = Wares.pack(g, party.size())
		t.put += Wares.worth(g, t.wares)
	if l.purse: Market.spend(g, "Caravans", l.purse)
	Bank.sign_on(g, l, t)
	g.region.trips.append(t)
	l.trip = id
	Sim.say(g, "The caravan of %s sets out for %s." % [Lives.short(party[0]), _names(g, l.stops)], "info")
	return true

static func _names(g: Dictionary, stops: Array) -> String:
	return ", ".join(stops.map(func(id: int) -> String: return Roam.name_at(g, id)))

static func _load(t: Dictionary, k: String, lots: int) -> void:
	t.cargo[k] = t.cargo.get(k, 0) + lots * int(Market.GOODS[k].lot)
	if t.cargo[k] <= 0: t.cargo.erase(k)

static func lots(t: Dictionary) -> int:
	var n := 0
	for k: String in t.cargo: n += roundi(t.cargo[k] / float(Market.GOODS[k].lot))
	return n

static func tongue(party: Array) -> float:
	var v := 0.0
	for d: Dictionary in party: v = maxf(v, 0.05 * Halls.grade(d, "road") + (0.06 if d.hall == "road" else 0.0) + Mind.temper(d).social * 0.06 + 0.005 * Stats.edge(d, "grace") + 0.005 * d.skills.talk + Reckon.tongue(d))
	return minf(0.3, v)

## What the best place further on would pay for one more lot, when so many are on the cart already. They go by what they
## have heard, which may be old. The way home counts too: at our own gate a thing is worth its usual price.
static func later(g: Dictionary, t: Dictionary, k: String, have: float, now: int) -> float:
	var top := Market.price(g, k) * 0.85 * pow(0.97, have)
	var stops: Array = line(g, t.line).get("stops", [])
	for i in range(now + 1, stops.size()):
		var s := Region.site(g, stops[i])
		var v := guess(g, s, k)
		if v < 0: v = Market.price(g, k) * 0.95
		top = maxf(top, v * (1.0 - due(g, s)) * pow(1.0 - 0.65 / size(s), have))
	return top

## Everything they do in one town.
static func stop(g: Dictionary, t: Dictionary, s: Dictionary) -> void:
	var l := line(g, t.line)
	if l.is_empty():
		_turn_home(g, t)
		return
	s.known = true
	Nine.came(g, s)
	_ours(g, func() -> void: _robbers(g, t, s))
	if t.party.is_empty(): return
	var sold := {}
	var bought := {}
	var got := 0.0
	var paid := 0.0
	var gave := {}
	var made := {}
	var made_got := 0.0
	if can_stop(g, s):
		var tax := due(g, s)
		var talk := tongue(t.party)
		var want := wants(g, s)
		for k: String in t.cargo.keys():
			while t.cargo.get(k, 0) > 0:
				var v := price(g, s, k) * (1.0 - tax) * (0.95 + talk * 0.5)
				var have: float = t.cargo[k] / float(Market.GOODS[k].lot)
				if v < later(g, t, k, have - 1, t.leg) * 1.02: break
				t.purse += v
				got += v
				_load(t, k, -1)
				push(g, s, k, 1)
				sold[k] = sold.get(k, 0) + 1
				if k in want: gave[k] = gave.get(k, 0) + 1
		if t.get("wares", {}):
			var ours := Wares.sell_at(g, t.wares, s, (1.0 - tax) * (0.95 + talk * 0.5))
			made = ours[0]
			t.purse += ours[1]
			made_got = ours[1]
		# They leave themselves something for the road.
		while lots(t) < room(t.ride, t.party.size()):
			var top := 0.12
			var best := ""
			var cost := 0.0
			for k: String in Market.GOODS:
				if sold.has(k): continue
				var c := price(g, s, k) * (1.0 + tax) * (1.05 - talk * 0.3)
				if c > t.purse: continue
				var gain := later(g, t, k, t.cargo.get(k, 0) / float(Market.GOODS[k].lot), t.leg) / c - 1.0
				if gain > top:
					top = gain
					best = k
					cost = c
			if not best: break
			t.purse -= cost
			paid += cost
			_load(t, best, 1)
			push(g, s, best, -1)
			bought[best] = bought.get(best, 0) + 1
		_name(g, s, 2.0 + (sold.size() + bought.size()) * 0.5)
		s.traded = g.time
		if s.sect: Sects.change(g, s.sect, 1, "Honest trade at their gate")
		_thanks(g, t, s, gave)
	see(g, s)
	t.book.append({"site": s.id, "sold": sold, "bought": bought, "got": got, "paid": paid, "wares": made, "for": made_got})
	# On to the next one, or home.
	t.leg += 1
	if t.leg < l.stops.size():
		t.from = s.id
		t.site = l.stops[t.leg]
		t.start = g.time
		t.at = g.time + leg(g, s.id, t.site, t.party, t.ride) * Data.HOUR
	else: _turn_home(g, t)
	_ours(g, func() -> void: _moment(g, t))

static func _turn_home(g: Dictionary, t: Dictionary) -> void:
	t.stage = "back"
	t.from = -1
	t.start = g.time
	t.at = g.time + leg(g, -1, t.site, t.party, t.ride) * Data.HOUR

## Whoever brings rice to a town without rice is not forgotten there.
static func _thanks(g: Dictionary, t: Dictionary, s: Dictionary, gave: Dictionary) -> void:
	var n: int = gave.values().reduce(func(a: int, b: int) -> int: return a + b, 0)
	if n < 2: return
	_name(g, s, minf(16, n * 3.0))
	g.fame += mini(3, 1 + n / 3)
	g.virtue = clampf(g.virtue + 1 + n / 3, -100, 100)
	Nine.stir(g, Nine.of(s), minf(6, n))
	g.trade.fed += 1
	var words := "They had run out of %s at %s. Our cart came just in time." % [Data.RES_NAME[gave.keys()[0]].to_lower(), s.name]
	Sim.say(g, words, "good")
	note(g, words)

## A cart is easier to carry off than to earn.
static func risk(g: Dictionary, t: Dictionary, s: Dictionary) -> float:
	var v := 0.05 + minf(0.12, (worth(g, t) + t.purse) * 0.0011)
	var a: Dictionary = Nine.affair(g, s.id) if Nine.on(g) else {}
	if a.get("id", "") == "bandits": v *= 2.5
	if t.ride in ["sword", "crane", "roc"]: v *= 0.35
	elif t.ride == "horse": v *= 0.7
	if s.get("relay", false) or of(g, s).branch: v *= 0.6
	return v

static func worth(g: Dictionary, t: Dictionary) -> float:
	var v := 0.0
	for k: String in t.cargo: v += t.cargo[k] / float(Market.GOODS[k].lot) * Market.price(g, k)
	return v + Wares.worth(g, t.get("wares", {}))

static func foe(g: Dictionary, s: Dictionary) -> float: return 10.0 + g.time / float(Data.DAY) * 0.35 + s.danger * 0.25

static func fight_odds(g: Dictionary, party: Array, s: Dictionary) -> int:
	return clampi(roundi(50 + (Region.might(party) / foe(g, s) - 1.0) * 45), 8, 96)

static func _robbers(g: Dictionary, t: Dictionary, s: Dictionary) -> void:
	if not Rng.chance(g, risk(g, t, s)): return
	match Reckon.peril(g):
		"beast": return Reckon.beasts(g, t, s)
		"storm": return Reckon.storm(g, t, s)
	if Rng.chance(g, fight_odds(g, t.party, s) / 100.0):
		for d: Dictionary in t.party:
			d.hp = maxf(5, d.hp * 0.85)
			Person.learn(d, "combat", 2.0)
		t.purse += 3.0
		Sim.say(g, "Robbers stopped our caravan before %s, and were sorry." % s.name, "good")
		note(g, "Robbers before %s, beaten off" % s.name)
		return
	var had := worth(g, t)
	for d: Dictionary in t.party: d.hp = maxf(5, d.hp * 0.55)
	for k: String in t.cargo.keys(): _load(t, k, -ceili(t.cargo[k] / float(Market.GOODS[k].lot) * 0.5))
	for k: String in t.get("wares", {}).keys(): t.wares[k] = int(t.wares[k] / 2)
	t.purse *= 0.6
	t.well = false
	Sim.say(g, "Robbers stopped our caravan before %s, and took half of it." % s.name, "bad")
	Bank.make_good(g, t, had - worth(g, t))
	note(g, "Robbed before %s" % s.name)

## They are home: what is left on the cart goes into the stores, and the purse back to where it came from.
static func home(g: Dictionary, t: Dictionary) -> void:
	var l := line(g, t.line)
	g.trade.runs += 1
	var gain: float = t.taking + t.get("left", 0.0) - t.put
	g.trade.made += gain
	if l.is_empty(): return
	l.trip = -1
	l.rest = g.time + Data.DAY
	l.runs += 1
	l.last = gain
	l.made += gain
	l.book = t.book
	note(g, ("The caravan of %s is home, %d spirit stones to the good" if gain >= 0 else "The caravan of %s is home, and has lost %d spirit stones") % [Lives.short(t.party[0]), absi(roundi(gain))])

## Just before Region._home empties the cart into the stores.
static func unload(g: Dictionary, t: Dictionary) -> void:
	var made := Wares.worth(g, t.get("wares", {}))
	t.left = (worth(g, t) - made) * 0.8 + made
	Wares.unload(g, t.get("wares", {}))
	t.taking = t.purse
	see_ours(g)

## Whoever has been on the road knows what they passed.
static func see_ours(g: Dictionary) -> void:
	for s: Dictionary in branches(g): see(g, s)

# --- something happens ---

static func _moment(g: Dictionary, t: Dictionary) -> void:
	if g.event or t.party.is_empty() or not Rng.chance(g, 0.22) or g.time - g.trade.get("last", -9999) < 4 * Data.DAY: return
	g.trade.last = g.time
	g.event = {"id": "trade", "cart": t.id, "m": Rng.pick(g, TradeLore.MOMENTS.keys()), "who": t.party[Rng.i(g, 0, t.party.size() - 1)].id, "house": Rng.pick(g, MartLore.HOUSES.keys())}

static func trip_of(g: Dictionary) -> Dictionary: return Region.trip(g, g.event.get("cart", -1))

static func over(g: Dictionary, e: Dictionary) -> bool:
	var t := Region.trip(g, e.get("cart", -1))
	return t.is_empty() or t.stage not in ["out", "back"] or t.party.is_empty()

static func fx_text(x: Dictionary) -> String:
	var out := []
	for k: String in x:
		match k:
			"purse": out.append("the caravan's purse %+d" % x[k])
			"hours": out.append("%d hours longer" % x[k] if x[k] > 0 else "%d hours shorter" % -x[k])
			"hp": out.append("wounds, %d%%" % -x[k])
			"load": out.append("losing %d%% of the load" % -x[k])
			"name": out.append("our name in the next town %+d" % x[k])
			"fame": out.append("fame %+d" % x[k])
			"virtue": out.append("virtue %+d" % x[k])
			"mood": out.append("their mood %+d" % x[k])
			"house": out.append("the house's opinion of us %+d" % x[k])
	return Items.cap(", ".join(out)) if out else "Nothing comes of it"

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	var m: Dictionary = TradeLore.MOMENTS[e.m]
	if over(g, e): return {"title": m.title, "text": "By the time you had decided, they were far down the road.", "options": [["Good", "", true]]}
	var t := trip_of(g)
	var d: Dictionary = t.party[0]
	for o: Dictionary in t.party: if o.id == e.who: d = o
	var opts := []
	for o: Array in m.opts:
		opts.append([o[0], fx_text(o[1]) if o.size() < 6 else "%d%%: %s. Otherwise: %s" % [o[3], _low(fx_text(o[1])), _low(fx_text(o[4]))], true])
	return {"title": m.title, "text": m.text % Lives.short(d) if "%s" in m.text else m.text, "options": opts, "who": d}

static func _low(s: String) -> String: return s.left(1).to_lower() + s.substr(1)

static func choose(g: Dictionary, i: int) -> void:
	var e: Dictionary = g.event
	var gone := over(g, e)
	var t := trip_of(g)
	g.event = {}
	if gone: return
	var m: Dictionary = TradeLore.MOMENTS[e.m]
	var o: Array = m.opts[clampi(i, 0, 2)]
	var luck := [true]
	if o.size() == 6: _ours(g, func() -> void: luck[0] = Rng.chance(g, o[3] / 100.0))
	_do(g, t, o[1] if luck[0] else o[4], e.house)
	Sim.say(g, "%s: %s" % [m.title, o[2] if luck[0] else o[5]], "good" if luck[0] else "bad")

static func _do(g: Dictionary, t: Dictionary, x: Dictionary, house: String) -> void:
	var s := Region.site(g, t.site)
	t.purse = maxf(0, t.purse + x.get("purse", 0))
	# Nobody arrives before now.
	t.at = maxi(g.time + 1, t.at + int(x.get("hours", 0)) * Data.HOUR)
	if x.has("load"): for k: String in t.cargo.keys(): _load(t, k, -ceili(t.cargo[k] / float(Market.GOODS[k].lot) * -x.load / 100.0))
	for d: Dictionary in t.party:
		if x.has("hp"): d.hp = maxf(5, d.hp * (1.0 + x.hp / 100.0))
		if x.has("mood"): Mind.remember(g, d, "journey", "A day on the road with the caravan", x.mood)
	if x.has("name") and Town.is_town(s): _name(g, s, x.name)
	g.fame = maxf(0, g.fame + x.get("fame", 0))
	if x.has("virtue"): g.virtue = clampf(g.virtue + x.virtue, -100, 100)
	if x.has("house") and g.has("mart"): Mart.house(g, house, x.house)

# --- a house of our own in a town ---

static func branches(g: Dictionary) -> Array: return towns(g).filter(func(s: Dictionary) -> bool: return not g.trade.towns.get(str(s.id), {}).get("branch", {}).is_empty())

static func branch_problem(g: Dictionary, s: Dictionary) -> String:
	if not can_stop(g, s): return "Nobody there will trade with us"
	if of(g, s).branch: return "We have a house there"
	if name_in(g, s) < TRUST: return "They do not know us well enough. Trade there first"
	return "" if Sim.can_afford(g, BRANCH) else "Costs %s" % Sim.cost_text(BRANCH)

static func open_branch(g: Dictionary, s: Dictionary) -> bool:
	if branch_problem(g, s): return false
	Sim.pay(g, BRANCH)
	of(g, s).branch = {"since": g.time, "till": 8.0, "has": {}, "tier": 1, "made": 0.0}
	see(g, s)
	Sim.say(g, "A house of our own has opened at %s. Its sign can be read from the ferry." % s.name, "good")
	note(g, "A house of our own at %s" % s.name)
	return true

static func close_branch(g: Dictionary, s: Dictionary) -> void:
	var b: Dictionary = of(g, s).branch
	if b.is_empty(): return
	Market.earn(g, "Houses in other towns", b.till)
	of(g, s).branch = {}
	note(g, "Our house at %s is closed" % s.name)

static func shelf(b: Dictionary) -> int: return 6 * b.tier

## A branch buys what is cheap in its town and waits until it is dear.
static func _branch(g: Dictionary, s: Dictionary) -> void:
	var b: Dictionary = of(g, s).branch
	var full: int = b.has.values().reduce(func(a: int, n: int) -> int: return a + n, 0)
	var usual := func(k: String) -> float: return Market.tastes(s).get(k, 1.0) * Market.price(g, k)
	for k: String in Market.GOODS:
		var v := price(g, s, k)
		if b.has.get(k, 0) > 0 and v > usual.call(k) * 1.12:
			b.has[k] -= 1
			b.till += v
			b.made += v
			push(g, s, k, 1.0)
		elif full < shelf(b) and v < usual.call(k) * 0.9 and b.till >= v + 2:
			b.has[k] = b.has.get(k, 0) + 1
			b.till -= v
			b.made -= v
			full += 1
			push(g, s, k, -1.0)
	# What people buy over the counter, day by day.
	var takes: float = size(s) * Hearth.size(g, s) * 0.035 * b.tier * (1.0 + clampf(name_in(g, s), 0, 100) * 0.004)
	b.till += takes
	b.made += takes
	_name(g, s, 0.1)
	if b.tier < 3 and b.till > 40 * b.tier:
		b.till -= 30 * b.tier
		b.tier += 1
		Sim.say(g, "Our house at %s has taken the building next door." % s.name, "good")
		note(g, "Our house at %s has grown" % s.name)
	see(g, s)

# --- every day ---

static func daily(g: Dictionary) -> void:
	if not open(g): return
	_ours(g, func() -> void: _day(g))
	for l: Dictionary in g.trade.lines.duplicate():
		if l.trip >= 0 and Region.trip(g, l.trip).is_empty(): l.trip = -1
		if l.trip < 0 and l.again and l.runs and g.time >= l.rest: set_out(g, l)

static func _day(g: Dictionary) -> void:
	# Now and then something fails altogether: a harvest, a mine, a mill.
	if Rng.chance(g, 0.3):
		var s: Dictionary = Rng.pick(g, towns(g))
		var k: String = Rng.pick(g, Market.GOODS.keys())
		of(g, s).luck[k] = 0.25
	for s: Dictionary in towns(g):
		var t := of(g, s)
		var was := wants(g, s)
		for k: String in Market.GOODS:
			# Every town has its fat years and its lean ones.
			t.luck[k] = clampf(lerpf(t.luck[k], 1.0, 0.03) * Rng.between(g, 0.78, 1.23), 0.25, 2.2)
			t.has[k] = clampf(lerpf(t.has[k], aim(g, s, k) * t.luck[k], BACK) * Rng.between(g, 0.97, 1.03), 0.1, 3.0)
		if t.branch: _branch(g, s)
		elif s.get("relay", false) and s.known: see(g, s)
		if t.name > 0: t.name = maxf(0, t.name - 0.05)
		var now := wants(g, s).filter(func(k: String) -> bool: return k not in was)
		if now and s.known and (age(g, s) >= 0 or Nine.of(s) == "cloud"):
			see(g, s)
			note(g, "%s has run out of %s" % [s.name, Data.RES_NAME[now[0]].to_lower()])
	# People talk, most of all where there is something to buy.
	var chance: float = 0.25 + (0.12 * g.mart.shops.size() if g.has("mart") and Mart.open(g) else 0.0)
	if Rng.chance(g, minf(0.9, chance)): hear(g)
	if g.trade.seen.is_empty(): for s: Dictionary in _near(g).slice(0, 3): see(g, s)
	if g.time % (5 * Data.DAY) < Data.DAY:
		var sent := 0.0
		for s: Dictionary in branches(g):
			var b: Dictionary = of(g, s).branch
			var over: float = maxf(0, b.till - 12)
			if b.tier < 3: over *= 0.5
			b.till -= over
			sent += over
		if sent >= 1: Market.earn(g, "Houses in other towns", sent)

## Those one has heard of, the nearest first.
static func _near(g: Dictionary) -> Array:
	var out: Array = towns(g).filter(func(s: Dictionary) -> bool: return s.known)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Vector2(a.x, a.y).distance_squared_to(Region.HOME) < Vector2(b.x, b.y).distance_squared_to(Region.HOME))
	return out

## Somebody who comes from there tells what things cost.
static func hear(g: Dictionary) -> void:
	var all := _near(g)
	if all: see(g, all[mini(Rng.i(g, 0, all.size() - 1), Rng.i(g, 0, all.size() - 1))])

# --- the carts of others ---

## What a cart between towns should carry: from where it is cheap to where it is dear. [from, to, good]
static func errand(g: Dictionary, among: Array) -> Array:
	var best := []
	var top := 0.0
	for i in 7:
		var a: Dictionary = Rng.pick(g, among)
		var b: Dictionary = Rng.pick(g, among)
		if a.id == b.id: continue
		for k: String in Market.GOODS:
			var v: float = (rate(g, b, k) - rate(g, a, k)) * Market.GOODS[k].base
			if v > top:
				top = v
				best = [a, b, k]
	return best
