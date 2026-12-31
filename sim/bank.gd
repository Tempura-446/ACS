class_name Bank
## Stones and oaths 灵石庄. People leave spirit stones with us and carry home a note with our qi in it. We lend against heart
## oaths, hold shares in the spirit veins of the great houses, hoard what will be dear, and wait for the ebb.
##
## g.bank: paper (stones that notes of ours stand for), trust, credit, pays, asks (who wants a loan), loans, owed (what we owe the
## houses), veins {house: {worth, mood, was, ours, paid}}, hoard {res, lots, paid, dear, by}, war {a, b, until, back, res}, heat, omen, ebb, log

const ROOM := "bank"
const LAND := 20  ## loads of one thing that can be bought up in the whole land
const LOAD := 5  ## lots in one load
const BLOCK := 10  ## shares that change hands at once
const OF := 60  ## shares of a house that are for sale at all
const COVER := 0.75  ## of a loss that an escort talisman makes good
const ASKED := 4  ## days somebody waits for an answer
const EBB := 5
const FEE := 0.007  ## what the array round the shelves gathers in a day, out of stones that lie still

static func fresh(g: Dictionary) -> void:
	if not g.has("bank"): g.bank = {"rng": hash(int(g.seed) * 89 + 3101) & 0xffffffff, "n": 0}
	var b: Dictionary = g.bank
	for x: Array in [["paper", 0.0], ["trust", 30.0], ["credit", 40.0], ["pays", 1], ["asks", []], ["loans", []], ["owed", []], ["veins", {}], ["hoard", {}], ["war", {}], ["heat", 10.0], ["omen", 0], ["ebb", 0], ["ebbs", 0], ["log", []], ["last", 0], ["told", ""], ["mark", false], ["lent", 0], ["made", 0.0]]:
		if not b.has(x[0]): b[x[0]] = x[1].duplicate() if x[1] is Dictionary or x[1] is Array else x[1]
	for id: String in MartLore.HOUSES: if not b.veins.has(id): b.veins[id] = {"worth": 300.0, "mood": 1.0, "was": 3.0, "ours": 0, "paid": 0.0}

## Its own dice, so that the rest of the world stays what it was.
static func _ours(g: Dictionary, what: Callable) -> void:
	var world: int = g.rng
	g.rng = g.bank.rng
	what.call()
	g.bank.rng = g.rng
	g.rng = world

static func open(g: Dictionary) -> bool: return g.has("bank") and Mart.open(g)

static func house(g: Dictionary) -> Dictionary:
	for r: Dictionary in g.rooms: if r.type == ROOM and r.done: return r
	return {}

static func note(g: Dictionary, text: String) -> void:
	g.bank.log.push_front([g.time, text])
	if g.bank.log.size() > 20: g.bank.log.pop_back()

static func ebbing(g: Dictionary) -> bool: return g.has("bank") and g.bank.ebb > g.time

static func keeper(g: Dictionary) -> Dictionary:
	var all := Halls.holders(g, "keeper")
	return all[0] if all else {}

static func _word(list: Array, v: float) -> String:
	for x: Array in list: if v >= x[0]: return x[1]
	return list[-1][1]

static func trust_text(g: Dictionary) -> String: return _word(BankLore.TRUST, g.bank.trust)

static func credit_text(g: Dictionary) -> String: return _word(BankLore.CREDIT, g.bank.credit)

static func _trust(g: Dictionary, v: float) -> void: g.bank.trust = clampf(g.bank.trust + v, 0, 100)

static func _credit(g: Dictionary, v: float) -> void: g.bank.credit = clampf(g.bank.credit + v, 0, 100)

# --- our notes ---

## How much of what our notes promise lies in the vault, 1 or more when all of it does.
static func cover(g: Dictionary) -> float: return 9.0 if g.bank.paper < 1 else g.stock.spirit / float(g.bank.paper)

## The strongest of us, by realm. A note is trusted as far as the qi in it.
static func strength(g: Dictionary) -> int:
	var top := 0
	for d: Dictionary in Person.everyone(g): top = maxi(top, Person.realm(d))
	return top

## Where trust in our notes is heading: [why, how much].
static func why(g: Dictionary) -> Array:
	var out := [["The qi of our strongest is in every note", strength(g) * 9], ["Our fame", mini(18, int(g.fame * 0.12))]]
	var d := keeper(g)
	if d: out.append(["%s keeps the vault" % Lives.short(d), 6 + mini(10, int(d.skills.qisense * 0.8))])
	var r := house(g)
	if r: out.append(["The vault itself", 4 + 4 * Works.grade(r)])
	out.append(["Whether we pay what we owe", roundi((g.bank.credit - 40) * 0.25)])
	var c := cover(g)
	if g.bank.paper >= 1: out.append(["Stones enough behind the notes", 12] if c >= 0.6 else (["Few stones behind the notes", -14] if c < 0.3 else ["Some stones behind the notes", 3]))
	if ebbing(g): out.append(["The tide is out", -20])
	return out

static func aim(g: Dictionary) -> float:
	var v := 0.0
	for x: Array in why(g): v += x[1]
	return clampf(v, 0, 100)

## How many stones' worth of our notes the land will hold.
static func most(g: Dictionary) -> int:
	var r := house(g)
	return 0 if r.is_empty() else roundi((20 + g.bank.trust * 2.4) * (1.0 + 0.3 * Works.grade(r)))

## Notes that come back in a day, as a part of all.
static func back(g: Dictionary) -> float:
	if house(g).is_empty(): return 0.3
	return 0.035 + (0.05 if g.bank.trust < 35 else 0.0) + (0.04 if cover(g) < 0.3 else 0.0) + (0.16 if ebbing(g) else 0.0)

static func _notes(g: Dictionary) -> void:
	var b: Dictionary = g.bank
	if house(g): b.trust = clampf(lerpf(b.trust, aim(g), 0.07), 0, 100)
	if b.paper > 0:
		var due := ceili(b.paper * back(g) * Rng.between(g, 0.6, 1.4))
		_redeem(g, mini(due, ceili(b.paper)))
	if house(g).is_empty() or ebbing(g): return
	if b.paper > 0: _got(g, "The vault", b.paper * FEE)
	var left := most(g) - float(b.paper)
	if left > 0 and b.trust >= 12:
		var come := minf(left, (1.0 + b.trust * 0.055) * BankLore.PAYS[b.pays][2] * Rng.between(g, 0.4, 1.5))
		var n := floori(come)
		if n > 0:
			b.paper += n
			g.stock.spirit += n
			g.market.book["Left with us"] = g.market.book.get("Left with us", 0.0) + n
	if int(g.time / Data.DAY) % 10 == 0 and b.paper > 0: b.paper += b.paper * BankLore.PAYS[b.pays][1]

## People bring notes and want stones.
static func _redeem(g: Dictionary, n: int) -> bool:
	var pay := mini(n, maxi(0, int(g.stock.spirit)))
	if pay: Market.spend(g, "Paid for our notes", pay)
	g.bank.paper = maxf(0, g.bank.paper - pay)
	if pay >= n: return true
	_trust(g, -14)
	_credit(g, -6)
	g.fame = maxf(0, g.fame - 2)
	Sim.say(g, "Somebody came with our note, and there was nothing in the vault. By evening everybody knew.", "bad")
	note(g, "We could not pay for our own notes")
	return false

# --- lending ---

static func limit(g: Dictionary) -> int: return 2 + (2 + Works.grade(house(g)) if house(g) else 0)

static func _name(g: Dictionary) -> String: return "%s %s" % [Rng.pick(g, Data.NAME_A), Rng.pick(g, Data.NAME_B)]

static func _ask(g: Dictionary) -> void:
	var b: Dictionary = g.bank
	if house(g).is_empty() or b.asks.size() >= 3 or not Rng.chance(g, 0.45): return
	var kinds := ["rogue", "rogue", "town"]
	var shops: Array = g.mart.shops.filter(func(s: Dictionary) -> bool: return s.owner == "them" and not _has(g, "shop", str(s.id)))
	if shops: kinds.append("shop")
	var sects: Array = g.sects.keys().filter(func(id: String) -> bool: return g.sects[id].rel > 0 and not Sects.at_war(g, id) and not _has(g, "sect", id))
	if sects: kinds.append("sect")
	var k: String = Rng.pick(g, kinds)
	var x: Dictionary = BankLore.ASKS[k]
	var ref := ""
	var who := ""
	match k:
		"rogue": who = _name(g)
		"town":
			var at := Trade.towns(g).filter(func(s: Dictionary) -> bool: return s.known and Trade.can_stop(g, s) and not _has(g, "town", str(s.id)))
			if at.is_empty(): return
			var s: Dictionary = Rng.pick(g, at)
			ref = str(s.id)
			who = s.name
		"shop":
			var s: Dictionary = Rng.pick(g, shops)
			ref = str(s.id)
			who = Mart.keeper(s)
		"sect":
			ref = Rng.pick(g, sects)
			who = Sects.ALL[ref].name
	var sum := Rng.i(g, x.sum[0], x.sum[1])
	var p: String = Rng.pick(g, BankLore.PLEDGES[k])
	b.n += 1
	b.asks.append({"id": b.n, "k": k, "ref": ref, "who": who, "why": Rng.i(g, 0, 2), "sum": sum, "days": Rng.i(g, x.days[0], x.days[1]), "pledge": p, "of": 0 if p == "oath" else maxi(1, roundi(sum * Rng.between(g, 0.4, 0.9) / Market.GOODS[p].base * Market.GOODS[p].lot)), "luck": Rng.i(g, -14, 10), "until": g.time + ASKED * Data.DAY})

static func _has(g: Dictionary, k: String, ref: String) -> bool: return (g.bank.asks + g.bank.loans).any(func(o: Dictionary) -> bool: return o.k == k and o.ref == ref)

static func who_text(o: Dictionary) -> String: return "The %s" % o.who if o.k == "sect" else o.who

static func shop(g: Dictionary, o: Dictionary) -> Dictionary: return Mart.shop(g, int(o.ref)) if o.k == "shop" else {}

static func site(g: Dictionary, o: Dictionary) -> Dictionary: return Region.site(g, int(o.ref)) if o.k == "town" else {}

## What speaks for getting it back, and what against: [why, points].
static func reasons(g: Dictionary, o: Dictionary, term := 1) -> Array:
	var out := []
	match o.k:
		"rogue": out.append(["A wandering cultivator owns what they carry", 0])
		"town":
			var s := site(g, o)
			out.append(["What they think of us", clampi(roundi(Trade.name_in(g, s) * 0.2), -10, 12)])
			if Afoot.hurt(g, s): out.append(["The town has been raided", -14])
			elif Trade.wants(g, s): out.append(["The town is short of something", -7])
		"shop":
			var s := shop(g, o)
			if s: out.append(["How the shop is doing", clampi(roundi(s.purse * 0.8), -14, 10)])
		"sect":
			var st: Dictionary = g.sects[o.ref]
			out.append(["What is in their chest", clampi(roundi((st.wealth - 50) * 0.25), -14, 14)])
			out.append(["What they think of us", clampi(roundi(st.rel * 0.12), -10, 12)])
	if o.pledge == "oath": out.append(["A heart oath 心魔誓", BankLore.OATH])
	else: out.append(["They leave a pledge", 6])
	if BankLore.TERMS[term][2]: out.append([BankLore.TERMS[term][0], BankLore.TERMS[term][2]])
	if ebbing(g): out.append(["The tide is out", -22])
	return out

static func sure(g: Dictionary, o: Dictionary, term := 1) -> int:
	var v: int = BankLore.ASKS[o.k].sure + o.luck
	for x: Array in reasons(g, o, term): v += x[1]
	return clampi(v, 5, 97)

## What we can tell. A keeper of the vault feels what is behind the words, anybody else only guesses.
static func seems(g: Dictionary, o: Dictionary, term := 1) -> int:
	var v := sure(g, o, term)
	if keeper(g): return v
	return clampi(roundi((v - o.luck) / 10.0) * 10, 10, 90)

static func back_of(o: Dictionary, term: int) -> int: return ceili(o.sum * (1.0 + BankLore.TERMS[term][1]))

static func lend_problem(g: Dictionary, o: Dictionary, paper: bool) -> String:
	if g.bank.loans.size() >= limit(g): return "We have lent to enough people"
	if not paper: return "" if g.stock.spirit >= o.sum else "Not enough spirit stones"
	if house(g).is_empty(): return "We have no vault"
	return "" if g.bank.paper + o.sum <= most(g) else "Nobody would take so many notes of ours"

## In stones out of the vault, or in notes, which cost nothing until somebody brings them back.
static func lend(g: Dictionary, o: Dictionary, term: int, paper: bool) -> bool:
	if lend_problem(g, o, paper) or not g.bank.asks.has(o): return false
	g.bank.asks.erase(o)
	if paper: g.bank.paper += o.sum
	else: Market.spend(g, "Lent out", o.sum)
	o.term = term
	o.owe = back_of(o, term)
	o.due = g.time + o.days * Data.DAY
	o.more = 0
	g.bank.loans.append(o)
	g.bank.lent += 1
	g.virtue = clampf(g.virtue + BankLore.TERMS[term][3], -100, 100)
	match o.k:
		"shop":
			var s := shop(g, o)
			if s: s.purse += o.sum * 0.25
		"town": Trade._name(g, site(g, o), [6, 3, -1][term])
		"sect":
			Sects.change(g, o.ref, [7, 4, 0][term], "We lent them spirit stones")
			g.sects[o.ref].wealth = minf(150, g.sects[o.ref].wealth + o.sum * 0.15)
	note(g, "%s has borrowed %d from us" % [who_text(o), o.sum])
	return true

static func refuse(g: Dictionary, o: Dictionary) -> void: g.bank.asks.erase(o)

static func gone(g: Dictionary, o: Dictionary) -> bool: return o.k == "shop" and shop(g, o).is_empty()

static func pledge_text(o: Dictionary) -> String: return "A heart oath 心魔誓" if o.pledge == "oath" else Sim.cost_text({o.pledge: o.of})

static func _loans(g: Dictionary) -> void:
	var b: Dictionary = g.bank
	b.asks = b.asks.filter(func(o: Dictionary) -> bool: return o.until > g.time and not gone(g, o))
	for o: Dictionary in b.loans.duplicate():
		if g.time < o.due: continue
		if not gone(g, o) and Rng.chance(g, sure(g, o, o.term) / 100.0): _paid(g, o)
		elif o.more == 0 and not gone(g, o):
			# Everybody asks for time once.
			o.more = 1
			o.due = g.time + 5 * Data.DAY
			o.luck -= 6
			o.owe = ceili(o.owe * 1.08)
			Sim.say(g, "%s cannot pay yet, and asks for five days more." % who_text(o), "info")
		else: _lost(g, o)

static func _paid(g: Dictionary, o: Dictionary) -> void:
	var b: Dictionary = g.bank
	b.loans.erase(o)
	# Half of it comes back in our own notes.
	var paper := minf(b.paper, o.owe * 0.5)
	b.paper -= paper
	Market.earn(g, "Loans paid back", o.owe - paper)
	b.made += o.owe - o.sum
	match o.k:
		"rogue": g.fame += 1
		"town": Trade._name(g, site(g, o), 3)
		"sect": Sects.change(g, o.ref, 3, "They paid us back")
		"shop": shop(g, o).regard = minf(100, shop(g, o).regard + 8)
	Sim.say(g, "%s has paid back %d spirit stones." % [who_text(o), o.owe], "good")
	note(g, "%s has paid back %d" % [who_text(o), o.owe])

static func _lost(g: Dictionary, o: Dictionary) -> void:
	var b: Dictionary = g.bank
	b.loans.erase(o)
	b.made -= o.sum
	if o.pledge == "oath":
		b.mark = true
		Reckon.broke(g, o)
		Sim.say(g, "%s could not pay. The heart oath will not let go of them." % who_text(o), "bad")
	else:
		g.stock[o.pledge] += o.of
		Sim.say(g, "%s could not pay. We keep the pledge: %s." % [who_text(o), Sim.cost_text({o.pledge: o.of})], "bad")
	if o.k == "sect": Sects.change(g, o.ref, -6, "They owe us, and do not like it")
	if o.k == "town": Trade._name(g, site(g, o), -3)
	note(g, "%s could not pay %d" % [who_text(o), o.owe])

## A debt may be let go at any time.
static func forgive(g: Dictionary, o: Dictionary) -> void:
	g.bank.loans.erase(o)
	g.bank.made -= o.sum
	g.virtue = clampf(g.virtue + 3, -100, 100)
	g.fame += 1
	match o.k:
		"town": Trade._name(g, site(g, o), 14)
		"sect": Sects.change(g, o.ref, 14, "We let a debt go")
		"shop":
			var s := shop(g, o)
			if s: s.regard = minf(100, s.regard + 25)
	Sim.say(g, "We have let %s off. It will not be forgotten." % who_text(o), "good")

# --- what we owe the houses ---

static func rate(g: Dictionary, id: String) -> float: return clampf(0.24 - g.mart.houses[id] * 0.0012 - (g.bank.credit - 40) * 0.0014, 0.08, 0.4)

static func can_borrow(g: Dictionary, id: String) -> int: return maxi(0, roundi((24 + g.mart.houses[id] * 0.5 + g.bank.credit * 0.7) / 5.0) * 5)

static func debt(g: Dictionary, id: String) -> Dictionary:
	for o: Dictionary in g.bank.owed: if o.house == id: return o
	return {}

static func borrow_problem(g: Dictionary, id: String) -> String:
	if debt(g, id): return "We owe them already"
	if g.mart.houses[id] <= -30: return "They want nothing to do with us"
	if g.bank.omen or ebbing(g): return "Nobody lends while the tide goes out"
	return "" if can_borrow(g, id) >= 10 else "They have heard about us"

## Against a heart oath of the master they lend half as much again, and ask for half as much on top.
static func on_oath(g: Dictionary, id: String) -> int: return 0 if g.dao.sworn else roundi(can_borrow(g, id) * 1.5 / 5.0) * 5

static func owes(g: Dictionary, id: String, sum: int, oath: bool) -> int: return ceili(sum * (1.0 + rate(g, id) * (0.5 if oath else 1.0)))

static func borrow(g: Dictionary, id: String, sum: int, oath := false) -> bool:
	if borrow_problem(g, id) or sum > (on_oath(g, id) if oath else can_borrow(g, id)) or sum <= 0: return false
	g.bank.owed.append({"house": id, "sum": sum, "owe": owes(g, id, sum, oath), "until": g.time + 15 * Data.DAY, "oath": oath})
	g.stock.spirit += sum
	g.market.book["Borrowed"] = g.market.book.get("Borrowed", 0.0) + sum
	note(g, "We have borrowed %d from %s" % [sum, MartLore.HOUSES[id].name])
	return true

static func repay(g: Dictionary, o: Dictionary) -> bool:
	if not g.bank.owed.has(o) or g.stock.spirit < o.owe: return false
	g.bank.owed.erase(o)
	Market.spend(g, "Loan repaid", o.owe)
	_credit(g, 8)
	Mart.house(g, o.house, 5)
	note(g, "We have paid %s back" % MartLore.HOUSES[o.house].name)
	return true

static func _owed(g: Dictionary) -> void:
	for o: Dictionary in g.bank.owed.duplicate():
		if g.time < o.until: continue
		if repay(g, o):
			Sim.say(g, "%s has been paid, to the last stone." % MartLore.HOUSES[o.house].name, "info")
			continue
		g.bank.owed.erase(o)
		if o.get("oath", false):
			Reckon.forsworn(g, o.house, o.owe)
			_credit(g, -20)
			Mart.house(g, o.house, -20)
			continue
		var left: float = o.owe - maxi(0, int(g.stock.spirit))
		if g.stock.spirit > 0: Market.spend(g, "Loan repaid", int(g.stock.spirit))
		# First our shares, then whatever is worth carrying away. They leave us half of everything, and all the rice.
		var v: Dictionary = g.bank.veins[o.house]
		var n := mini(v.ours, ceili(left / share(g, o.house)))
		v.ours -= n
		left -= n * share(g, o.house)
		var took := {}
		for k: String in ["ore", "hide", "herbs", "wood", "stone"]:
			if left <= 0: break
			var lots := mini(int(g.stock[k] * 0.5 / Market.GOODS[k].lot), ceili(left / (Market.price(g, k) * 0.7)))
			if lots <= 0: continue
			took[k] = lots * int(Market.GOODS[k].lot)
			g.stock[k] -= took[k]
			left -= lots * Market.price(g, k) * 0.7
		_credit(g, -28)
		_trust(g, -12)
		g.fame = maxf(0, g.fame - 5)
		Mart.house(g, o.house, -30)
		Sim.say(g, "%s came for what we owe, and carried it out of our stores%s." % [MartLore.HOUSES[o.house].name, ": " + Sim.cost_text(took) if took else ""], "bad")
		note(g, "We could not pay %s" % MartLore.HOUSES[o.house].name)

# --- shares in the veins ---

static func share(g: Dictionary, id: String) -> float:
	var v: Dictionary = g.bank.veins[id]
	return maxf(0.3, v.worth * v.mood / 100.0)

static func block(g: Dictionary, id: String, buying: bool) -> int:
	return ceili(share(g, id) * BLOCK * 1.04) if buying else maxi(1, floori(share(g, id) * BLOCK * 0.95))

static func share_problem(g: Dictionary, id: String, buying: bool) -> String:
	var v: Dictionary = g.bank.veins[id]
	if not buying: return "" if v.ours >= BLOCK else "We own nothing here"
	if v.ours + BLOCK > OF: return "The rest is not for sale"
	if g.mart.houses[id] <= -60: return "They want nothing to do with us"
	return "" if g.stock.spirit >= block(g, id, true) else "Not enough spirit stones"

static func deal(g: Dictionary, id: String, buying: bool) -> bool:
	if share_problem(g, id, buying): return false
	var v: Dictionary = g.bank.veins[id]
	var n := block(g, id, buying)
	if buying:
		Market.spend(g, "Shares", n)
		v.paid += n
		v.ours += BLOCK
		v.mood *= 1.03
	else:
		_got(g, "Shares", n)
		v.paid -= v.paid * BLOCK / float(v.ours)
		v.ours -= BLOCK
		v.mood *= 0.97
	return true

static func seat(g: Dictionary, id: String) -> Array:
	for x: Array in BankLore.SEATS: if g.bank.veins[id].ours >= x[0]: return x
	return BankLore.SEATS[-1]

static func pays(g: Dictionary, id: String) -> float:
	var v: Dictionary = g.bank.veins[id]
	return v.ours * v.worth / 100.0 * 0.05 * (1.5 if v.ours >= 50 else 1.0)

## Stones that belong to what we own already. Whatever sells better for a good name does not touch them.
static func _got(g: Dictionary, what: String, v: float) -> void:
	g.market.small += v
	var whole := floori(g.market.small)
	g.market.small -= whole
	g.stock.spirit += whole
	g.market.book[what] = g.market.book.get(what, 0.0) + v

static func _veins(g: Dictionary) -> void:
	var b: Dictionary = g.bank
	var day := int(g.time / Data.DAY)
	for id: String in b.veins:
		var v: Dictionary = b.veins[id]
		v.was = share(g, id)
		var goods := 0.0
		var res: Array = MartLore.HOUSES[id].res
		for k: String in res: goods += g.market.now[k] / res.size()
		v.worth = clampf(lerpf(v.worth, 300.0 * pow(goods, 0.5), 0.03) * Rng.between(g, 0.985, 1.016), 90, 900)
		v.mood = clampf(lerpf(v.mood, 0.9 + b.heat * 0.006 if not ebbing(g) else 0.55, 0.1) * Rng.between(g, 0.965, 1.04), 0.25, 2.4)
		if Rng.chance(g, 0.035):
			var x: Array = Rng.pick(g, BankLore.LUCK)
			v.worth = clampf(v.worth * x[1], 90, 900)
			note(g, x[0] % MartLore.HOUSES[id].name)
			if v.ours: Sim.say(g, x[0] % MartLore.HOUSES[id].name + ".", "good" if x[1] > 1 else "bad")
		if v.ours >= 50: Mart.house(g, id, 0.4)
		if v.ours >= 20 and day % 3 == 0 and Trade.open(g): Trade.hear(g)
	if day % 10 == 5:
		var sum := 0.0
		for id: String in b.veins: sum += pays(g, id)
		if sum > 0:
			_got(g, "From the veins", sum)
			Sim.say(g, "Our part of what the veins gave: %d spirit stones." % roundi(sum), "good")

# --- two houses at each other's throat ---

static func war_problem(g: Dictionary, id: String) -> String:
	if g.bank.veins[id].ours < 50: return "Only the first chair decides that"
	return "There is a price war already" if g.bank.war else ""

static func begin_war(g: Dictionary, a: String, back := "") -> void:
	var c: String = MartLore.HOUSES[a].foe
	var both := []
	for k: String in MartLore.HOUSES[a].res + MartLore.HOUSES[c].res: if k not in both: both.append(k)
	g.bank.war = {"a": a, "b": c, "until": g.time + 7 * Data.DAY, "back": back, "res": both}

static func war_odds(g: Dictionary, id: String) -> int:
	var w: Dictionary = g.bank.war
	var o: String = w.b if id == w.a else w.a
	return clampi(roundi(50 + (g.bank.veins[id].worth - g.bank.veins[o].worth) * 0.1) + (18 if w.back == id else 0) - (18 if w.back == o else 0), 10, 90)

static func _war(g: Dictionary) -> void:
	var b: Dictionary = g.bank
	if b.war.is_empty() or g.time < b.war.until: return
	var win: String = b.war.a if Rng.chance(g, war_odds(g, b.war.a) / 100.0) else b.war.b
	var out: String = b.war.b if win == b.war.a else b.war.a
	b.veins[win].worth = minf(900, b.veins[win].worth * 1.2)
	b.veins[out].worth = maxf(90, b.veins[out].worth * 0.72)
	if b.war.back: Mart.house(g, b.war.back, 14)
	Sim.say(g, "The price war is over. %s has won, and %s is counting what is left." % [MartLore.HOUSES[win].name, MartLore.HOUSES[out].name], "info")
	note(g, "%s has won the price war" % MartLore.HOUSES[win].name)
	b.war = {}

# --- hoarding ---

static func part(g: Dictionary) -> float: return g.bank.hoard.lots / float(LAND) if g.bank.hoard else 0.0

## What a hoard and a price war do to the price of a thing: [why, factor]. Market.pull asks.
static func pull(g: Dictionary, k: String) -> Array:
	if not g.has("bank"): return []
	var out := []
	var c: Dictionary = g.bank.hoard
	if c and c.res == k and c.lots > 0: out.append(["We are holding it back" if c.by == "" else "%s is holding it back" % MartLore.HOUSES[c.by].name, 1.0 + 0.6 * part(g) + c.dear])
	if g.bank.war and k in g.bank.war.res: out.append(["Two houses are at a price war", 0.72])
	return out

static func load_price(g: Dictionary, k: String, buying: bool) -> int:
	var at := part(g) if g.bank.hoard and g.bank.hoard.res == k else 0.0
	return ceili(Market.price(g, k) * LOAD * (1.0 + 0.35 * at) * 1.04) if buying else maxi(1, floori(Market.price(g, k) * LOAD * (1.0 + 0.35 * at) * 0.96))

static func hoard_problem(g: Dictionary, k: String) -> String:
	var c: Dictionary = g.bank.hoard
	if c and c.by: return "%s has bought it all up" % MartLore.HOUSES[c.by].name if c.res == k else "One hoard at a time"
	if c and c.res != k: return "One hoard at a time"
	if c and c.lots >= LAND: return "There is no more of it to be had"
	return "" if g.stock.spirit >= load_price(g, k, true) else "Not enough spirit stones"

static func hoard(g: Dictionary, k: String) -> bool:
	if hoard_problem(g, k): return false
	var n := load_price(g, k, true)
	Market.spend(g, "The hoard", n)
	if g.bank.hoard.is_empty(): g.bank.hoard = {"res": k, "lots": 0, "paid": 0.0, "dear": 0.0, "by": "", "since": g.time}
	g.bank.hoard.lots += 1
	g.bank.hoard.paid += n
	Market._nudge(g, k, 1.01)
	return true

static func release(g: Dictionary) -> bool:
	var c: Dictionary = g.bank.hoard
	if c.is_empty() or c.by or c.lots <= 0: return false
	var n := load_price(g, c.res, false)
	_got(g, "The hoard", n)
	c.paid -= c.paid / c.lots
	c.lots -= 1
	Market._nudge(g, c.res, 0.987)
	if c.lots <= 0: g.bank.hoard = {}
	return true

## Bring a load home instead of selling it.
static func fetch(g: Dictionary) -> bool:
	var c: Dictionary = g.bank.hoard
	if c.is_empty() or c.by or c.lots <= 0: return false
	g.stock[c.res] += LOAD * int(Market.GOODS[c.res].lot)
	c.paid -= c.paid / c.lots
	c.lots -= 1
	if c.lots <= 0: g.bank.hoard = {}
	return true

## Another house holds something back, and we open our own stores to everybody.
static func flood_problem(g: Dictionary) -> String:
	var c: Dictionary = g.bank.hoard
	return "" if g.stock[c.res] >= LOAD * Market.GOODS[c.res].lot else "Not enough %s" % Data.RES_NAME[c.res].to_lower()

static func flood(g: Dictionary) -> bool:
	var c: Dictionary = g.bank.hoard
	if c.is_empty() or not c.by or flood_problem(g): return false
	Market.earn(g, "The hoard", load_price(g, c.res, false))
	g.stock[c.res] -= LOAD * int(Market.GOODS[c.res].lot)
	c.lots -= 3
	g.fame += 1
	Market._nudge(g, c.res, 0.97)
	Mart.house(g, c.by, -4)
	if c.lots <= 0:
		Sim.say(g, "The hoard of %s is broken, and people know who did it." % MartLore.HOUSES[c.by].name, "good")
		g.fame += 4
		g.virtue = clampf(g.virtue + 4, -100, 100)
		g.bank.veins[c.by].worth *= 0.85
		g.bank.hoard = {}
	return true

static func _hoard(g: Dictionary) -> void:
	var b: Dictionary = g.bank
	if b.hoard.is_empty():
		if g.goal >= 6 and Rng.chance(g, 0.012):
			var id: String = Rng.pick(g, MartLore.HOUSES.keys())
			var k: String = Rng.pick(g, MartLore.HOUSES[id].res)
			b.hoard = {"res": k, "lots": Rng.i(g, 10, 15), "paid": 0.0, "dear": 0.0, "by": id, "since": g.time}
			Sim.say(g, "%s has bought up all the %s in the land, and is waiting." % [MartLore.HOUSES[id].name, Data.RES_NAME[k].to_lower()], "info")
		return
	var c: Dictionary = b.hoard
	if part(g) >= 0.4:
		c.dear = minf(0.6, c.dear + 0.06)
		if c.res == "rice" or c.res == "herbs":
			for s: Dictionary in Trade.towns(g):
				Trade.push(g, s, c.res, -0.3)
				if c.by == "" and s.known: Trade._name(g, s, -0.4)
			if c.by == "" and Rng.chance(g, 0.5): g.virtue = clampf(g.virtue - 1, -100, 100)
	else: c.dear = maxf(0, c.dear - 0.05)
	# From far away carts come with more of it, and somebody always sells from the back door.
	if g.time > c.since + 8 * Data.DAY and Rng.chance(g, 0.16):
		c.lots -= 1
		if c.by == "": note(g, "Somebody has sold a load of ours out of the back door")
	if c.lots <= 0 or c.by and g.time > c.since + 14 * Data.DAY:
		if c.by: Sim.say(g, "%s has sold what it was holding back." % MartLore.HOUSES[c.by].name, "info")
		b.hoard = {}

# --- the escort talisman ---

## What a house asks for its talisman, as a part of what the caravan carries.
static func fee(g: Dictionary, id: String) -> float: return clampf(0.07 - g.mart.houses[id] * 0.0004 + (0.03 if g.wars else 0.0), 0.03, 0.14)

static func sign_on(g: Dictionary, l: Dictionary, t: Dictionary) -> void:
	var id: String = l.get("cover", "")
	if not id or g.mart.houses[id] <= -30: return
	var n := maxi(1, ceili(Trade.worth(g, t) * fee(g, id)))
	if g.stock.spirit < n: return
	Market.spend(g, "Escort talismans", n)
	t.put += n
	t.cover = id

## The caravan has lost this much. The house whose talisman burned makes most of it good.
static func make_good(g: Dictionary, t: Dictionary, lost: float) -> void:
	var id: String = t.get("cover", "")
	if not id or lost <= 0: return
	t.cover = ""
	if ebbing(g):
		Sim.say(g, "The talisman burned, but %s pays nobody while the tide is out." % MartLore.HOUSES[id].name, "bad")
		return
	t.purse += lost * COVER
	Mart.house(g, id, -3)
	Sim.say(g, "The escort talisman burned. %s makes good %d spirit stones." % [MartLore.HOUSES[id].name, roundi(lost * COVER)], "good")

# --- the ebb ---

static func heat_text(g: Dictionary) -> String:
	if ebbing(g): return "The tide is out 灵潮退"
	if g.bank.omen: return "The tide is turning"
	return _word([[70, "Everybody lends, and everybody is rich"], [40, "Stones flow easily"], [-1, "People are careful"]], g.bank.heat)

static func warned(g: Dictionary) -> bool: return g.bank.omen > 0 or g.bank.heat >= 62 and g.bank.veins.values().any(func(v: Dictionary) -> bool: return v.ours >= 20)

static func _tide(g: Dictionary) -> void:
	var b: Dictionary = g.bank
	if b.ebb:
		if g.time >= b.ebb:
			b.ebb = 0
			b.heat = 5.0
			Sim.say(g, "The spirit tide is coming back 灵潮起. In the vault the stones are warm again.", "good")
			note(g, "The tide has turned")
		return
	if b.omen:
		var day := int((g.time - b.omen) / Data.DAY)
		if day < 5:
			Sim.say(g, BankLore.OMENS[(b.ebbs * 2 + day) % BankLore.OMENS.size()] + ".", "info")
			return
		b.omen = 0
		b.ebb = g.time + EBB * Data.DAY
		b.ebbs += 1
		for id: String in b.veins:
			b.veins[id].mood *= 0.62
			b.veins[id].worth *= Rng.between(g, 0.78, 0.95)
		_trust(g, -8)
		for o: Dictionary in b.owed: o.until = mini(o.until, g.time + 2 * Data.DAY)
		_ruin(g)
		Sim.say(g, "The spirit tide goes out 灵潮退. All over the land people want real stones, and want them today.", "bad")
		note(g, "The tide went out")
		return
	var lent := 0.0
	for o: Dictionary in b.loans: lent += o.sum
	b.heat = clampf(b.heat + Rng.between(g, 0.3, 1.7) + lent * 0.004, 0, 100)
	if b.heat >= 65 and Rng.chance(g, 0.1): b.omen = g.time

## Now and then one of the four does not live through it.
static func _ruin(g: Dictionary) -> void:
	var b: Dictionary = g.bank
	var weak := ""
	for id: String in b.veins: if not weak or b.veins[id].worth < b.veins[weak].worth: weak = id
	if b.veins[weak].worth > 215 or not Rng.chance(g, 0.5): return
	var v: Dictionary = b.veins[weak]
	var got: float = v.ours * share(g, weak) * 0.4
	if v.ours: _got(g, "Shares", got)
	v.ours = 0
	v.paid = 0.0
	v.worth = 240.0
	g.mart.houses[weak] *= 0.5
	Sim.say(g, "%s has closed its doors. Its creditors opened them again the next day, with new people behind the counter%s." % [MartLore.HOUSES[weak].name, ". Our shares brought %d spirit stones" % roundi(got) if got else ""], "bad")
	note(g, "%s has gone under" % MartLore.HOUSES[weak].name)

# --- something happens ---

static func can_happen(g: Dictionary, m: String) -> bool:
	var b: Dictionary = g.bank
	match m:
		"forger", "ghost": return b.paper >= 25
		"queue": return b.paper >= 20 and (ebbing(g) or b.trust < 34)
		"tooth", "step", "nephew": return not house(g).is_empty() and not ebbing(g)
		"vault": return b.paper >= 15 and g.stock.spirit >= 20
		"bowl": return not b.hoard.is_empty() and b.hoard.by == "" and b.hoard.res == "rice" and b.hoard.lots >= 8
		"mark": return b.mark
		"war": return b.war.is_empty() and g.goal >= 6
	return false

static func _moment(g: Dictionary) -> void:
	var b: Dictionary = g.bank
	if g.event: return
	var pick := ""
	if ebbing(g) and b.get("queued", 0) < b.ebbs and can_happen(g, "queue"):
		b.queued = b.ebbs
		pick = "queue"
	elif g.time - b.last < 6 * Data.DAY or not Rng.chance(g, 0.3): return
	else:
		var can := (BankLore.MOMENTS.keys() + ["war"]).filter(func(m: String) -> bool: return m != b.told and can_happen(g, m))
		if can.is_empty(): return
		pick = Rng.pick(g, can)
	b.last = g.time
	b.told = pick
	g.event = {"id": "bank", "m": pick}
	if pick == "war": g.event.house = Rng.pick(g, ["ox", "bell"])

static func over(g: Dictionary, e: Dictionary) -> bool: return not can_happen(g, e.m)

static func _low(s: String) -> String: return s.left(1).to_lower() + s.substr(1)

static func fx_text(g: Dictionary, x: Dictionary) -> String:
	var out := []
	for f: String in x:
		match f:
			"silver": out.append("spirit stones %+d" % x[f])
			"run": out.append("paying out %d spirit stones" % ceili(g.bank.paper * x[f] / 100.0))
			"trust": out.append("trust in our notes %+d" % x[f])
			"credit": out.append("our word %+d" % x[f])
			"paper": out.append("notes in the land %+d" % x[f])
			"fame": out.append("fame %+d" % x[f])
			"virtue": out.append("virtue %+d" % x[f])
			"hoard": out.append("%d loads of the hoard" % x[f])
			"hurt": out.append("one of us is hurt")
	return Items.cap(", ".join(out)) if out else "Nothing comes of it"

static func _pays(g: Dictionary, x: Dictionary) -> bool: return g.stock.spirit + minf(0, x.get("silver", 0)) - (ceili(g.bank.paper * x.run / 100.0) if x.has("run") else 0) >= 0

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	var m: Dictionary = BankLore.WAR if e.m == "war" else BankLore.MOMENTS[e.m]
	if over(g, e): return {"title": m.title, "text": "It has settled itself in the meantime.", "options": [["Good", "", true]]}
	if e.m == "war":
		var a: Dictionary = MartLore.HOUSES[e.house]
		var c: Dictionary = MartLore.HOUSES[a.foe]
		var opts := []
		for x: Dictionary in [a, c]: opts.append(["Stand with %s" % x.name, "Spirit stones -15, and they win more easily. They will not forget it, and the others will not either", g.stock.spirit >= 15])
		opts.append(["We buy cheaply, and say nothing", "Nothing comes of it", true])
		return {"title": m.title, "text": m.text % [a.name, c.name], "options": opts}
	var opts := []
	for o: Array in m.opts: opts.append([o[0], fx_text(g, o[1]) if o.size() < 6 else "%d%%: %s. Otherwise: %s" % [o[3], _low(fx_text(g, o[1])), _low(fx_text(g, o[4]))], _pays(g, o[1])])
	return {"title": m.title, "text": m.text, "options": opts}

static func choose(g: Dictionary, i: int) -> void:
	var e: Dictionary = g.event
	if over(g, e):
		g.event = {}
		return
	if e.m == "war":
		var foe: String = MartLore.HOUSES[e.house].foe
		if i < 2 and g.stock.spirit < 15: return
		g.event = {}
		var side: String = ["", e.house, foe][i + 1] if i < 2 else ""
		begin_war(g, e.house, side)
		if side:
			Market.spend(g, "The price war", 15)
			Mart.house(g, side, 6)
			Mart.house(g, MartLore.HOUSES[side].foe, -8)
		return
	var m: Dictionary = BankLore.MOMENTS[e.m]
	var o: Array = m.opts[clampi(i, 0, 2)]
	if not _pays(g, o[1]): return
	g.event = {}
	var luck := [true]
	_ours(g, func() -> void:
		if o.size() == 6: luck[0] = Rng.chance(g, o[3] / 100.0)
		_do(g, o[1] if luck[0] else o[4]))
	if e.m == "mark": g.bank.mark = false
	Sim.say(g, "%s: %s" % [m.title, o[2] if luck[0] else o[5]], "good" if luck[0] else "bad")

static func _do(g: Dictionary, x: Dictionary) -> void:
	if x.has("silver"):
		if x.silver > 0: _got(g, "The vault", x.silver)
		else: Market.spend(g, "The vault", mini(-int(x.silver), maxi(0, int(g.stock.spirit))))
	if x.has("paper"): g.bank.paper += x.paper
	if x.has("run"): _redeem(g, ceili(g.bank.paper * x.run / 100.0))
	_trust(g, x.get("trust", 0))
	_credit(g, x.get("credit", 0))
	g.fame = maxf(0, g.fame + x.get("fame", 0))
	if x.has("virtue"): g.virtue = clampf(g.virtue + x.virtue, -100, 100)
	if x.has("hoard") and g.bank.hoard:
		g.bank.hoard.paid *= maxf(0, g.bank.hoard.lots + x.hoard) / g.bank.hoard.lots
		g.bank.hoard.lots += x.hoard
		if g.bank.hoard.lots <= 0: g.bank.hoard = {}
	if x.has("hurt") and g.disciples:
		var d: Dictionary = Rng.pick(g, g.disciples)
		d.hp = maxf(5, d.hp - x.hurt)

# --- every day ---

static func daily(g: Dictionary) -> void:
	if not open(g) and not (g.has("bank") and (g.bank.paper > 0 or g.bank.owed or g.bank.loans)): return
	_ours(g, func() -> void: _day(g))

static func _day(g: Dictionary) -> void:
	_tide(g)
	_veins(g)
	_war(g)
	_hoard(g)
	_notes(g)
	_loans(g)
	_owed(g)
	_ask(g)
	_moment(g)
