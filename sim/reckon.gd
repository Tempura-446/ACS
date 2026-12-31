class_name Reckon
## Cause and debt 因果: what wealth does to those who have it. Virtue, hunger and broken oaths are weighed at every breakthrough
## and in every tribulation, stones can be burnt to get through one, a full vault gathers Qi and eyes, and whoever trades for
## long stands in the red dust of the world 红尘, until they make a Way of it 以商入道.

const REACH := 9  ## how far the Qi of the vault goes
const OATH := 15  ## what our own broken oath costs the master

static func fresh(g: Dictionary) -> void:
	Ling.fresh(g)
	for x: Array in [["hunger", 0.0], ["broken", []], ["sworn", {}], ["offer", 0], ["seat", []], ["last", 0], ["told", ""], ["talk", false], ["small", 0.0], ["log", []]]:
		if not g.dao.has(x[0]): g.dao[x[0]] = x[1].duplicate() if x[1] is Dictionary or x[1] is Array else x[1]

static func _ours(g: Dictionary, what: Callable) -> void:
	var world: int = g.rng
	g.rng = g.dao.rng
	what.call()
	g.dao.rng = g.rng
	g.rng = world

static func open(g: Dictionary) -> bool: return g.has("dao") and (Wares.open(g) or Bank.open(g))

static func note(g: Dictionary, text: String) -> void:
	g.dao.log.push_front([g.time, text])
	if g.dao.log.size() > 16: g.dao.log.pop_back()

static func got(g: Dictionary, what: String, v: float) -> void:
	g.dao.small += v
	var whole := floori(g.dao.small)
	g.dao.small -= whole
	if whole: Market.earn(g, what, whole)

# --- what is weighed ---

## Everything that stands behind somebody when they reach for the next realm, in points.
static func weighed(g: Dictionary, d: Dictionary) -> Array:
	if not g.has("dao"): return []
	var out := []
	var v := clampi(int(g.virtue * (0.06 if g.virtue > 0 else 0.12)), -12, 6)
	if v: out.append([DaoLore.PEOPLE.virtue[0 if v > 0 else 1], v])
	var h := mini(8, ceili(g.dao.hunger / 3.0))
	if h: out.append(["People went hungry for our rice", -h])
	if g.dao.sworn: out.append(["We broke a heart oath", -OATH if Myself.is_me(d) else -4])
	if d.get("barter", 0): out.append(["The Way of trade", way(d) * 3])
	elif int(d.get("dust", 0.0) * 0.12): out.append(["Red dust", -int(d.dust * 0.12)])
	return out

static func incense(g: Dictionary) -> int: return Ling.power(g, "incense")

# --- burning wealth ---

static func offer(g: Dictionary) -> Array: return DaoLore.OFFER[clampi(g.dao.offer, 0, 3)]

static func can_offer(g: Dictionary) -> bool: return offer(g)[0] > 0 and g.stock.spirit >= offer(g)[0]

## What softens a tribulation besides everything that did so before.
static func wards(g: Dictionary, d: Dictionary) -> Array:
	if not g.has("dao"): return []
	var out := weighed(g, d)
	if can_offer(g): out.append(["Stones burnt on the altar", offer(g)[1]])
	if d.get("robe", 0): out.append(["Ice silk robe", d.robe])
	if incense(g) > 1: out.append(["Soul calming incense", incense(g) / 2])
	return out

## The tribulation begins: what was laid on the altar burns.
static func begun(g: Dictionary) -> void:
	if can_offer(g):
		var n: int = offer(g)[0]
		Market.spend(g, "Burnt for heaven", n)
		Sim.say(g, "%d spirit stones went up in one white flame." % n, "info")
	g.dao.offer = 0
	Ling.spend(g, "incense")

## In the middle of it, stones can be thrown at the sky. Every time it asks for twice as many.
static func burn_cost(t: Dictionary) -> int: return 15 * (1 << int(t.get("burnt", 0)))

static func can_burn(g: Dictionary, t: Dictionary) -> bool: return g.stock.spirit >= burn_cost(t)

static func burn(g: Dictionary, t: Dictionary) -> void:
	Market.spend(g, "Burnt for heaven", burn_cost(t))
	t.burnt = int(t.get("burnt", 0)) + 1

# --- heart oaths ---

static func broke(g: Dictionary, o: Dictionary) -> void:
	if not g.has("dao") or g.dao.broken.size() >= 6: return
	g.dao.broken.append({"who": Bank.who_text(o), "sum": int(o.owe), "at": g.time + int(Rng.between(g, 5, 13) * Data.DAY)})

## We could not keep an oath of our own.
static func forsworn(g: Dictionary, house: String, owe: int) -> void:
	g.dao.sworn = {"house": house, "owe": owe + (g.dao.sworn.owe if g.dao.sworn else 0), "at": g.time}
	Sim.say(g, "The master swore on their heart, and did not pay. There is a thin black line on their hand.", "bad", g.me.id if g.has("me") else -1)
	note(g, "We broke our heart oath to %s" % MartLore.HOUSES[house].name)

static func atone(g: Dictionary) -> bool:
	var s: Dictionary = g.dao.sworn
	if s.is_empty() or g.stock.spirit < s.owe: return false
	Market.spend(g, "Loan repaid", s.owe)
	Mart.house(g, s.house, 12)
	g.dao.sworn = {}
	Sim.say(g, "What was sworn has been paid. The black line is gone.", "good")
	note(g, "Our heart oath has been kept after all")
	return true

# --- the vault ---

## Many stones in one place breathe, and whoever meditates close by breathes with them.
static func vault_qi(g: Dictionary, r: Dictionary) -> int:
	if not g.has("dao") or not g.dao.seat or r.is_empty(): return 0
	if absf(r.x - g.dao.seat[0]) > REACH or absf(r.y - g.dao.seat[1]) > REACH: return 0
	return mini(15, int(sqrt(maxf(0, g.stock.spirit)) * 0.7))

## What makes raiders hurry: under 1 means sooner.
static func lure(g: Dictionary) -> float:
	if not g.has("dao") or not g.dao.seat: return 1.0
	return 0.75 if g.stock.spirit >= 900 else 0.87 if g.stock.spirit >= 400 else 1.0

# --- the road ---

## What waits beside the road: robbers, beasts, or a storm of Qi.
static func peril(g: Dictionary) -> String:
	if not g.has("dao") or g.time < 12 * Data.DAY: return "robbers"
	return ["robbers", "beast", "storm"][Rng.weighted(g, [50, 28, 22])]

static func beasts(g: Dictionary, t: Dictionary, s: Dictionary) -> void:
	if Rng.chance(g, Trade.fight_odds(g, t.party, s) / 100.0):
		for d: Dictionary in t.party:
			d.hp = maxf(5, d.hp * 0.88)
			Person.learn(d, "combat", 2.0)
		g.stock.hide += 4
		Sim.say(g, "Beasts came out of the wood before %s, and our caravan is bringing home their hides." % s.name, "good")
		Trade.note(g, "Beasts before %s, beaten off" % s.name)
		return
	var had := Trade.worth(g, t)
	for d: Dictionary in t.party: d.hp = maxf(5, d.hp * 0.5)
	for k: String in t.cargo.keys():
		var part := 0.8 if k in ["rice", "herbs", "hide"] else 0.25
		Trade._load(t, k, -int(t.cargo[k] / float(Market.GOODS[k].lot) * part))
	t.well = false
	Sim.say(g, "Beasts fell on our caravan before %s. What can be eaten has been eaten." % s.name, "bad")
	Bank.make_good(g, t, had - Trade.worth(g, t))
	Trade.note(g, "Beasts before %s" % s.name)

static func storm_odds(party: Array) -> int:
	var top := 0
	for d: Dictionary in party: top = maxi(top, d.stage)
	return clampi(30 + top * 9, 30, 92)

static func storm(g: Dictionary, t: Dictionary, s: Dictionary) -> void:
	if Rng.chance(g, storm_odds(t.party) / 100.0):
		for d: Dictionary in t.party:
			d.insight = minf(100, d.insight + 5)
			if d.law and not Cultivation.is_full(d): Cultivation.gain(g, d, Cultivation.need(d) * 0.05)
		Sim.say(g, "A Qi storm caught our caravan before %s. They sat down in the middle of it, and breathed." % s.name, "good")
		Trade.note(g, "A Qi storm before %s, and nobody ran" % s.name)
		return
	var had := Trade.worth(g, t)
	for d: Dictionary in t.party:
		d.hp = maxf(5, d.hp * 0.8)
		d.demon = minf(100, d.demon + 6)
	for k: String in t.cargo.keys(): Trade._load(t, k, -int(t.cargo[k] / float(Market.GOODS[k].lot) * 0.34))
	t.well = false
	Sim.say(g, "A Qi storm tore a third of the load off our carts before %s." % s.name, "bad")
	Bank.make_good(g, t, had - Trade.worth(g, t))
	Trade.note(g, "A Qi storm before %s" % s.name)

# --- red dust ---

## How far somebody has come on the Way of trade: 0 is not at all.
static func way(d: Dictionary) -> int:
	if not d.get("barter", 0): return 0
	var out := 0
	for x: Array in DaoLore.WAY: if d.get("deals", 0.0) >= x[1]: out += 1
	return out

static func dust_text(d: Dictionary) -> String:
	for x: Array in DaoLore.DUST: if d.get("dust", 0.0) >= x[0]: return x[1]
	return DaoLore.DUST[-1][1]

static func qi(d: Dictionary) -> Array:
	if d.get("barter", 0): return [["The Way of trade", way(d) * 5]]
	var v := int(d.get("dust", 0.0) * 0.2)
	return [["Red dust", -v]] if v else []

## The world teaches one to talk. Whoever has made a Way of it is listened to.
static func tongue(d: Dictionary) -> float: return d.get("dust", 0.0) * 0.0007 + way(d) * 0.02

static func trades(g: Dictionary, d: Dictionary) -> float:
	if g.region.trips.any(func(t: Dictionary) -> bool: return t.has("cargo") and t.party.any(func(o: Dictionary) -> bool: return o.id == d.id)): return 1.6
	if d.job.get("id", "") in ["trader", "keeper"]: return 1.0
	return 0.0

static func _dust(g: Dictionary) -> void:
	var greedy: bool = not g.bank.hoard.is_empty() and g.bank.hoard.by == "" and g.bank.hoard.res in ["rice", "herbs"]
	for d: Dictionary in Person.everyone(g):
		var v := trades(g, d)
		if v:
			d.dust = minf(100, d.get("dust", 0.0) + v * 2.2)
			if d.get("barter", 0):
				var was := way(d)
				d.deals = d.get("deals", 0.0) + v
				if d.law and not Cultivation.is_full(d): Cultivation.gain(g, d, Cultivation.need(d) * 0.003 * was)
				if way(d) > was: _step(g, d)
		elif d.get("dust", 0.0) > 0: d.dust = maxf(0, d.dust - (2.0 if d.focus == "cultivate" else 1.0))
		if greedy and d.get("barter", 0): d.demon = minf(100, d.demon + 1.5)

static func _step(g: Dictionary, d: Dictionary) -> void:
	var x: Array = DaoLore.WAY[way(d) - 1]
	d.insight = minf(100, d.insight + 15)
	Mind.remember(g, d, "pride", x[2], 8)
	Sim.say(g, "%s has gone a step further on the Way of trade: %s." % [d.name, x[0]], "good", d.id)
	note(g, "%s: %s" % [Lives.short(d), x[0]])

# --- something happens ---

static func can_happen(g: Dictionary, m: String) -> bool:
	match m:
		"ledger": return absf(g.virtue) >= 15
		"copper": return Ling.count(g, "tea") + Wares.count(g, "tea") > 0
		"bones": return g.trade.lines.size() > 0
		"cloud": return g.stock.spirit >= 350
		"scale": return Bank.open(g)
	return false

static func _merchant(g: Dictionary) -> Dictionary:
	var out := {}
	for d: Dictionary in g.disciples: if d.stage >= 2 and not d.get("barter", 0) and not d.has("asked_way") and d.get("dust", 0.0) >= 40 and (out.is_empty() or d.dust > out.dust): out = d
	return out

static func _moment(g: Dictionary) -> void:
	if g.event: return
	for x: Dictionary in g.dao.broken:
		if g.time < x.at: continue
		g.dao.broken.erase(x)
		g.event = {"id": "dao", "m": "breaker", "name": x.who, "sum": x.sum}
		return
	if g.time - g.dao.last < 7 * Data.DAY: return
	var d := _merchant(g)
	if d and Rng.chance(g, 0.35):
		d.asked_way = true
		g.dao.last = g.time
		g.event = {"id": "dao", "m": "abacus", "who": d.id}
		return
	if not Rng.chance(g, 0.22): return
	var can := DaoLore.MOMENTS.keys().filter(func(m: String) -> bool: return m != g.dao.told and can_happen(g, m))
	if can.is_empty(): return
	g.dao.last = g.time
	g.dao.told = Rng.pick(g, can)
	g.event = {"id": "dao", "m": g.dao.told}

static func over(g: Dictionary, e: Dictionary) -> bool:
	if e.m == "breaker": return false
	if e.m == "abacus": return Person.any(g, e.who).is_empty()
	return not can_happen(g, e.m)

static func fx_text(x: Dictionary, sum := 0) -> String:
	var out := []
	for f: String in x:
		match f:
			"silver": out.append("spirit stones %+d" % x[f])
			"back": out.append("spirit stones %+d" % ceili(sum * x[f] / 100.0))
			"fame": out.append("fame %+d" % x[f])
			"virtue": out.append("virtue %+d" % x[f])
			"insight": out.append("everyone's insight %+d" % x[f])
			"own": out.append("insight %+d" % x[f])
			"demon": out.append("everyone's inner demon %+d" % x[f])
			"mood": out.append("everybody's mood %+d" % x[f])
			"join": out.append("they join the sect")
			"way": out.append("the dust helps from now on, and hoarding rice hurts")
			"dust": out.append("the red dust falls away")
	return Items.cap(", ".join(out)) if out else "Nothing comes of it"

static func _low(s: String) -> String: return s.left(1).to_lower() + s.substr(1)

static func _pays(g: Dictionary, x: Dictionary) -> bool: return g.stock.spirit + minf(0, x.get("silver", 0)) >= 0

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	var m: Dictionary = DaoLore.MOMENTS[e.m]
	if over(g, e): return {"title": m.title, "text": "It has settled itself in the meantime.", "options": [["Good", "", true]]}
	var opts := []
	for o: Array in m.opts: opts.append([o[0], fx_text(o[1], e.get("sum", 0)) if o.size() < 6 else "%d%%: %s. Otherwise: %s" % [o[3], _low(fx_text(o[1], e.get("sum", 0))), _low(fx_text(o[4], e.get("sum", 0)))], _pays(g, o[1])])
	var name: String = e.get("name", "")
	if e.has("who"): name = Person.any(g, e.who).name
	return {"title": m.title, "text": m.text % name if name else m.text, "options": opts}

static func choose(g: Dictionary, i: int) -> void:
	var e: Dictionary = g.event
	if over(g, e):
		g.event = {}
		return
	var m: Dictionary = DaoLore.MOMENTS[e.m]
	var o: Array = m.opts[clampi(i, 0, 2)]
	if not _pays(g, o[1]): return
	g.event = {}
	var luck := [true]
	_ours(g, func() -> void:
		if o.size() == 6: luck[0] = Rng.chance(g, o[3] / 100.0)
		_do(g, e, o[1] if luck[0] else o[4]))
	Sim.say(g, "%s: %s" % [m.title, o[2] if luck[0] else o[5]], "good" if luck[0] else "bad")

static func _do(g: Dictionary, e: Dictionary, x: Dictionary) -> void:
	var n: int = x.get("silver", 0) + ceili(e.get("sum", 0) * x.get("back", 0) / 100.0)
	if n > 0: got(g, "Cause and debt", n)
	elif n < 0: Market.spend(g, "Cause and debt", -n)
	g.fame = maxf(0, g.fame + x.get("fame", 0))
	g.virtue = clampf(g.virtue + x.get("virtue", 0), -100, 100)
	for d: Dictionary in Person.everyone(g):
		if x.has("insight"): d.insight = clampf(d.insight + x.insight, 0, 100)
		if x.has("demon"): d.demon = clampf(d.demon + x.demon, 0, 90)
		if x.has("mood"): Person.feel(g, d, "Carried stores from one end to the other", x.mood, 1.5)
	if x.has("join"):
		var d := Person.create(g, Vector2(World.center(g)))
		if not Person.everyone(g).any(func(o: Dictionary) -> bool: return o.name == e.name) and " " in e.name: d.name = e.name
		d.demon = 30.0
		if not d.scars.has("demon"): d.scars.append("demon")
		Admission.join(g, d)
		Mind.remember(g, d, "master", "They saw my hand, and gave me a broom", 9)
	if e.has("who"):
		var d := Person.any(g, e.who)
		if x.has("way"):
			d.barter = 1
			d.deals = 0.0
			note(g, "%s: %s" % [Lives.short(d), DaoLore.WAY[0][0]])
		if x.has("dust"): d.dust = 0.0
		if x.has("own"): d.insight = minf(100, d.insight + x.own)

# --- every day ---

static func daily(g: Dictionary) -> void:
	if not g.has("dao"): return
	var v := Bank.house(g)
	g.dao.seat = [v.x, v.y] if v else []
	if not open(g): return
	_ours(g, func() -> void: _day(g))

static func _day(g: Dictionary) -> void:
	for k: String in g.dao.full.keys():
		g.dao.full[k] = maxf(0, g.dao.full[k] - 0.6)
	var c: Dictionary = g.bank.hoard
	if c and c.by == "" and c.dear > 0 and c.res in ["rice", "herbs"]: g.dao.hunger = minf(24, g.dao.hunger + 1)
	else: g.dao.hunger = maxf(0, g.dao.hunger - 0.25)
	if g.dao.sworn and Myself.of(g): Myself.of(g).demon = minf(95, Myself.of(g).demon + 2)
	if lure(g) < 1 and not g.dao.talk:
		g.dao.talk = true
		Sim.say(g, "Far away people have begun to talk about what lies in our vault. Some of them own ladders.", "bad")
	Ling.share_out(g)
	_dust(g)
	_moment(g)
