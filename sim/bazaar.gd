class_name Bazaar
## The disciples' own market 弟子坊市: on the evening of every payday people lay out what they made or found, and buy what
## they need from each other. Some of it is a bargain, some of it is a fake, and the sect may take its share.
## g.life holds this and everything else people do with each other: debts, favours, circles, contests, and what heads want.

const EVERY := 5  ## days between two markets
const OPENS := 17
const CLOSES := 22
const FEW := 8  ## people it takes for a market
const STALLS := 8
const TAX := [0, 10, 20]  ## percent the sect may take
const LINES := 14  ## deals kept to read
## need: what makes someone want one more. The number is how much more than the price it is worth to them.
const PILLS := ["qi", "heal", "calm", "clarity"]
const ODD := ["A lump of black iron that hums", "A cracked jade slip", "A box that does not open", "Half a bronze mirror", "A beggar's bowl, very old", "A sword too rusty to draw", "Somebody's lucky coin", "A stone that is always warm"]
const CALLS := ["Look with your hands, pay with your purse!", "Made last night, still warm!", "For you, brother, half. For him, double.", "My grandmother wept when I sold this."]

static func fresh(g: Dictionary) -> void:
	if not g.has("life"): g.life = {}
	for k: Array in [["rng", int(g.seed) + 3301], ["next", 1], ["tax", 0], ["ban", false], ["stalls", []], ["deals", []], ["day", -1], ["turn", 0], ["cut", 0.0], ["duped", []],
		["debts", []], ["favours", {}], ["circles", []], ["heads", {}], ["aims", {}], ["contest", {}], ["bouts", 0], ["rest", -1], ["tried", {}]]: if not g.life.has(k[0]): g.life[k[0]] = k[1]
	Heads.fresh(g)

static func number(g: Dictionary) -> int:
	g.life.next += 1
	return g.life.next - 1

static func open(g: Dictionary) -> bool: return Halls.open(g) and Person.folk(g).size() >= FEW

static func today(g: Dictionary) -> bool: return int(g.time / Data.DAY) % EVERY == 0 and g.time >= Data.DAY

static func days_left(g: Dictionary) -> int:
	if today(g) and Brain.hour(g) < CLOSES: return 0
	return EVERY - int(g.time / Data.DAY) % EVERY

static func on(g: Dictionary) -> bool: return not g.life.stalls.is_empty()

## Where the stalls stand: before the market hall if there is one, otherwise in the middle of everything.
static func ground(g: Dictionary) -> Vector2i:
	for r: Dictionary in g.rooms: if r.type == "market" and r.done: return Vector2i(r.x + 1, r.y + Data.ROOMS.market.h + 1)
	return World.center(g) + Vector2i(0, 4)

## Open ground for one stall: under no roof, on no tree, and three steps from the next one.
static func spot(g: Dictionary, taken: Array) -> Vector2i:
	var c := ground(g)
	var full := {}
	var roofs := {}
	for n: Dictionary in g.nodes: if absi(n.x - c.x) < 24 and absi(n.y - c.y) < 24: full[Vector2i(n.x, n.y)] = true
	for r: Dictionary in g.rooms:
		var area := World.room_rect(r)
		for y in area.size.y: for x in area.size.x: roofs[area.position + Vector2i(x, y)] = true
	for x: Dictionary in g.decor + g.wonders + Giants.of(g): full[Vector2i(x.x, x.y)] = true
	# Best with nothing tall in front of it, so that it can be seen.
	# Along a way if there is one, with its back to the grass and its buyers on the stones.
	var way := {}
	for p: Vector2i in g.floors: if absi(p.x - c.x) < 16 and absi(p.y - c.y) < 16: way[p] = true
	for lane: bool in ([true, false] if way else [false]): for wide: int in [4, 0]: for far in (14 if lane else 22): for y in range(-far, far + 1): for x in range(-far, far + 1):
		if maxi(absi(x), absi(y)) != far: continue
		var p := c + Vector2i(x, y)
		if lane and (way.has(p) or not way.has(p + Vector2i(0, 1)) and not way.has(p + Vector2i(0, 2))): continue
		if taken.any(func(o: Vector2i) -> bool: return maxi(absi(o.x - p.x), absi(o.y - p.y)) < 3): continue
		if [Vector2i.ZERO, Vector2i(0, 1), Vector2i(0, 2)].all(func(o: Vector2i) -> bool: return not full.has(p + o) and not roofs.has(p + o) and World.reachable(g, p.x + o.x, p.y + o.y)) and range(wide).all(func(i: int) -> bool: return range(wide).all(func(j: int) -> bool: return not roofs.has(p + Vector2i(i, j)))): return p
	return World.center(g)

# --- the evening ---

static func hourly(g: Dictionary) -> void:
	if War.on(g): return
	var h := int(Brain.hour(g))
	if on(g) and (h >= CLOSES or h < OPENS or g.enemies): close(g)
	elif not on(g) and h == OPENS and today(g) and open(g) and not g.enemies and g.life.day != int(g.time / Data.DAY): begin(g)
	if on(g): _gong(g, h)

## Word goes round: every hour a third of those who are doing nothing pressing look up from it.
static func _gong(g: Dictionary, h: int) -> void:
	for d: Dictionary in g.disciples:
		if d.task.is_empty() or int(d.id) % 3 != h % 3 and stall_of(g, d.id).is_empty() or d.task.kind in ["stall", "browse", "tend", "treat", "nurse", "eat", "sleep"]: continue
		if d.task.has("for_job") or d.task.has("for_mission") or not Mind.reachable(d) or not calls(g, d): continue
		d.task = {}

## How far someone can be trusted not to sell a thing for what it is not: 0 is a saint, 1 a scoundrel.
static func crook(d: Dictionary) -> float:
	return clampf((40.0 - d.loyal) / 60.0 + (0.4 if d.path == "crooked" else 0.0) + (0.15 if d.traits.has("gluttonous") else 0.0) - (0.2 if d.traits.has("warm") else 0.0) - 0.1, 0.0, 0.9)

static func begin(g: Dictionary) -> void:
	var l: Dictionary = g.life
	l.day = int(g.time / Data.DAY)
	l.deals = []
	l.turn = 0
	l.cut = 0.0
	l.tried = {}
	var all := []
	for d: Dictionary in Person.folk(g):
		d.erase("browsed")
		if d.downed or d.ill or d.has("penance") or Golden.hidden(d): continue
		if l.ban and crook(d) < 0.25: continue  # what is forbidden is left to those who do not mind
		var goods := _wares(g, d)
		if goods: all.append({"who": d.id, "name": d.name, "goods": goods})
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.goods.size() > b.goods.size())
	all = all.slice(0, 3 if l.ban else STALLS - 1)
	if not l.ban and Rng.chance(l, 0.35 + minf(0.4, g.fame * 0.004)): all.append(_stranger(g))
	var taken := Mart.spots(g)
	for x: Dictionary in all:
		x.pos = spot(g, taken)
		taken.append(x.pos)
	l.stalls = all
	if all.is_empty(): return
	if l.ban: Sim.say(g, "The market is forbidden. After dark, behind the wood pile, somebody is selling all the same.", "bad")
	else: Sim.say(g, "The disciples' market is open: %d stalls until late." % all.size(), "good")

## What one person has to sell tonight. What they make for it is paid for: the materials come out of our stores.
static func _wares(g: Dictionary, d: Dictionary) -> Array:
	var l: Dictionary = g.life
	var out := []
	for it: Dictionary in d.bag:
		if out.size() >= 3 or it.loan or it.has("kin") or it.get("hidden", false) or it.get("unique", "") or it.slot not in Arms.WORN or Items.better(d, it): continue
		out.append({"kind": "gear", "it": it, "ask": maxi(1, roundi(Items.value(it) * Rng.between(l, 0.6, 1.2)))})
	var bad := crook(d)
	if d.skills.alchemy >= 4 and Halls.has_room(g, "alchemy") and Rng.chance(l, 0.75):
		var p: String = Rng.pick(l, PILLS.filter(func(k: String) -> bool: return Data.PILLS[k].diff <= d.skills.alchemy * 0.6))
		var n := 1 + int(d.skills.alchemy / 6.0)
		var herbs: int = Data.PILLS[p].cost.herbs * n
		var due := Market.price(g, "herbs") * herbs / float(Market.GOODS.herbs.lot)
		if g.stock.herbs - herbs >= maxi(20, Steward.kept(g, "herbs")) and d.purse >= due:
			g.stock.herbs -= herbs
			d.purse -= due
			Market.earn(g, "Sold to disciples", due)
			out.append({"kind": "pill", "id": p, "n": n, "ask": maxi(1, roundi(Market.pill_price(g, p) * Rng.between(l, 0.9, 1.4))), "fake": Rng.chance(l, bad * 0.5)})
	if d.skills.craft >= 5 and Halls.has_room(g, "forge") and Rng.chance(l, 0.4):
		var due := Market.price(g, "ore") * 5.0 / Market.GOODS.ore.lot if Market.GOODS.has("ore") else 2.0
		if g.stock.ore >= maxi(12, Steward.kept(g, "ore")) + 5 and d.purse >= due:
			g.stock.ore -= 5
			d.purse -= due
			Market.earn(g, "Sold to disciples", due)
			var it := Arms.roll(g, "weapon" if Rng.chance(l, 0.4) else "armor", clampi(int(d.skills.craft / 7.0), 0, 2), d.name)
			d.bag.append(it)
			out.append({"kind": "gear", "it": it, "ask": maxi(2, roundi(Items.value(it) * Rng.between(l, 0.8, 1.2)))})
	if d.skills.cook >= 4 and g.stock.rice >= Person.folk(g).size() * 6 and Rng.chance(l, 0.5):
		g.stock.rice -= 3
		out.append({"kind": "food", "n": 5, "ask": 1})
	if Rng.chance(l, 0.06 + (0.12 if d.traits.has("curious") else 0.0)): out.append(_odd(g))
	return out

## Something nobody can name. Mostly it is worth nothing.
static func _odd(g: Dictionary) -> Dictionary:
	var l: Dictionary = g.life
	var it := {}
	if Rng.chance(l, 0.3): it = Arms.roll(g, Rng.pick(l, ["weapon", "armor", "charm"]), 1 + int(Rng.chance(l, 0.35)) + int(Rng.chance(l, 0.1)))
	return {"kind": "odd", "text": Rng.i(l, 0, ODD.size() - 1), "it": it, "ask": Rng.i(l, 2, 6)}

static func _stranger(g: Dictionary) -> Dictionary:
	var l: Dictionary = g.life
	var tier := clampi(1 + int(Rng.f(l) * 1.4 + g.fame / 90.0), 1, 3)
	var it := Arms.roll(g, Rng.pick(l, ["weapon", "armor", "charm"]), tier)
	return {"who": -1, "name": "A pedlar from outside", "goods": [{"kind": "gear", "it": it, "ask": maxi(3, roundi(Items.value(it) * Rng.between(l, 1.0, 1.4)))}, _odd(g)]}

static func good_name(w: Dictionary) -> String:
	match w.kind:
		"gear": return w.it.name
		"pill": return Data.PILLS[w.id].name
		"food": return "Sesame cakes"
	return ODD[w.text]

static func close(g: Dictionary) -> void:
	var l: Dictionary = g.life
	l.stalls = []
	if l.cut >= 1: Sim.say(g, "The market is over: %d things changed hands, and %d spirit stones came to the stores." % [l.turn, int(l.cut)], "info")
	elif l.turn: Sim.say(g, "The market is over: %d things changed hands." % l.turn, "info")
	for d: Dictionary in g.disciples: if d.task.get("kind", "") in ["stall", "browse"]: d.task = {}

# --- people at the market ---

## Whoever has a stall stands behind it. The others stroll over once or twice, if there is anything in their purse.
static func calls(g: Dictionary, d: Dictionary) -> bool:
	if not on(g) or Myself.is_me(d) or d.downed or d.ill or d.has("penance"): return false
	return not stall_of(g, d.id).is_empty() or d.purse >= 1 and d.get("browsed", 0) < 3 and d.rest > 20

static func stall_of(g: Dictionary, id: int) -> Dictionary:
	for s: Dictionary in g.life.stalls: if s.who == id: return s
	return {}

static func go(g: Dictionary, d: Dictionary) -> void:
	var mine := stall_of(g, d.id)
	if mine:
		Brain._start(g, d, "stall", mine.pos, 60)
		d.why = "it is market day"
		return
	d.browsed = d.get("browsed", 0) + 1
	var i := Rng.i(g.life, 0, g.life.stalls.size() - 1)
	var p: Vector2i = g.life.stalls[i].pos
	Brain._start(g, d, "browse", p + Vector2i(0, 2) if World.reachable(g, p.x, p.y + 2) else p, 26, {"stall": g.life.stalls[i].who})
	d.why = "it is market day"

## Whether the seller still has it: people go home, and wear or give away what they have.
static func there(g: Dictionary, s: Dictionary, w: Dictionary) -> bool:
	if s.who < 0: return true
	var by := Person.find(g, s.who)
	return not by.is_empty() and (w.kind != "gear" or by.bag.has(w.it))

## What a thing is worth to somebody, in spirit stones.
static func want(g: Dictionary, d: Dictionary, w: Dictionary) -> float:
	match w.kind:
		"gear": return Items.value(w.it) * 1.25 if Items.better(d, w.it) else 0.0
		"food": return 2.0 if d.mood < 85 else 0.0
		"odd": return 6.0 * clampf(0.3 + Mind.temper(d).curious * 0.7 + Stats.edge(d, "sense") * 0.04, 0, 1.3)
		"pill":
			if d.get("pack", {}).get(w.id, 0) >= 2 or Furnace.wary(d): return 0.0
			var need := 0.0
			match w.id:
				"qi": need = 1.5 if d.stage > 0 and Cultivation.grows(g, d) and Brain.need_left(d) > 30 else 0.0
				"heal": need = 1.7 if d.hp < Person.max_hp(d) * 0.7 else (1.15 if d.get("pack", {}).get("heal", 0) == 0 else 0.0)
				"calm": need = 2.0 if d.demon > 35 else 0.0
				"clarity": need = 1.3 if d.insight < 70 else 0.0
			return Market.pill_price(g, w.id) * need
	return 0.0

## What it costs this buyer, once both have said what they had to say.
static func price(g: Dictionary, d: Dictionary, s: Dictionary, w: Dictionary) -> int:
	var by := Person.find(g, s.who)
	var v: float = w.ask
	if by:
		var f := Mind.feeling(g, by, d)
		if by.partner == d.id: v *= 0.3
		elif f >= 40: v *= 0.7
		elif Circles.same(g, by.id, d.id): v *= 0.8
		elif f <= -30: v *= 1.5
		v *= 1.0 + clampf((by.skills.talk - d.skills.talk) * 0.02, -0.2, 0.2)
	return maxi(1, roundi(v))

static func browse(g: Dictionary, d: Dictionary, t: Dictionary) -> void:
	var s := {}
	for x: Dictionary in g.life.stalls: if x.who == t.stall: s = x
	if s.is_empty(): return
	# The best thing they can pay for, and the best thing there is. What somebody wants badly enough is worth a debt.
	var best := {}
	var top := -1.0
	var dream := {}
	var more := -1.0
	for w: Dictionary in s.goods:
		if not there(g, s, w): continue
		var ask := price(g, d, s, w)
		var gain := want(g, d, w) - ask
		if gain < 0: continue
		if d.purse >= ask and gain > top:
			best = w
			top = gain
		elif d.purse < ask and gain > more:
			dream = w
			more = gain
	if dream and more > top:
		var ask := price(g, d, s, dream)
		if more >= ask * 0.24 and d.purse >= ask * 0.3 and Debts.borrow(g, d, ask - d.purse, "to buy %s" % good_name(dream), s.who): best = dream
	if best.is_empty(): return
	var cost := price(g, d, s, best)
	if d.purse < cost: return
	d.purse -= cost
	_pay(g, s, cost)
	var name := good_name(best)
	hand(g, d, s, best)
	g.life.turn += 1
	var by := Person.find(g, s.who)
	if by:
		Person.learn(by, "talk", 0.3)
		Person.change_bond(g, by, d, 1.5)
		if Rng.chance(g.life, 0.4): g.fx.append({"pos": by.pos, "kind": "say", "who": by.id, "with": d.id, "text": Rng.pick(g.life, CALLS), "second": false, "reply": ""})
	note(g, "%s bought this from %s for %d: %s" % [Lives.short(d), Lives.short(by) if by else "the pedlar", cost, name])

static func note(g: Dictionary, text: String) -> void:
	g.life.deals.push_front(text)
	g.life.deals = g.life.deals.slice(0, LINES)

static func _pay(g: Dictionary, s: Dictionary, cost: float) -> void:
	var by := Person.any(g, s.who)
	var cut: float = 0.0 if g.life.ban else cost * TAX[g.life.tax] / 100.0
	if cut:
		Market.earn(g, "Stall rents", cut)
		g.life.cut += cut
	if by: by.purse += cost - cut

## Gives the buyer what they paid for, or what they got instead.
static func hand(g: Dictionary, d: Dictionary, s: Dictionary, w: Dictionary) -> void:
	var by := Person.any(g, s.who)
	match w.kind:
		"gear":
			s.goods.erase(w)
			if by:
				by.bag.erase(w.it)
				w.it.erase("price")
			Items.receive(g, d, w.it)
			Person.feel(g, d, "Bought %s with my own money" % w.it.name, 7, 3)
		"pill":
			w.n -= 1
			if w.n <= 0: s.goods.erase(w)
			if not w.get("fake", false):
				if not d.has("pack"): d.pack = {}
				d.pack[w.id] = d.pack.get(w.id, 0) + 1
			else: g.life.duped.append({"who": d.id, "by": s.who, "what": Data.PILLS[w.id].name, "paid": w.ask, "at": g.time + Rng.i(g.life, 1, 3) * Data.DAY})
		"food":
			w.n -= 1
			if w.n <= 0: s.goods.erase(w)
			d.food = minf(100, d.food + 25)
			Person.feel(g, d, "Sesame cakes from the market", 5, 1.5)
		"odd":
			s.goods.erase(w)
			if w.it:
				Items.receive(g, d, w.it)
				Person.feel(g, d, "A find at the market", 14, 4)
				Sim.say(g, "%s paid %d for something nobody could name. Under the rust it was %s (%s)." % [d.name, w.ask, w.it.name, Items.tier_text(w.it)], "good", d.id)
			else: Person.feel(g, d, "It really was just a lump of iron", -3, 1)

# --- afterwards ---

## What people carry for themselves is taken when they need it.
static func turns(g: Dictionary, d: Dictionary) -> void:
	var p: Dictionary = d.get("pack", {})
	if p.is_empty() or Furnace.wary(d): return
	var took := ""
	if p.get("heal", 0) and d.hp < Person.max_hp(d) * 0.6:
		took = "heal"
		d.hp = minf(Person.max_hp(d), d.hp + 60)
	elif p.get("calm", 0) and d.demon > 45:
		took = "calm"
		d.demon = maxf(0, d.demon - 40)
	elif p.get("qi", 0) and d.pill_day != int(g.time / Data.DAY) and Cultivation.grows(g, d) and Brain.need_left(d) > 30:
		took = "qi"
		d.pill_day = int(g.time / Data.DAY)
		Cultivation.gain(g, d, 30)
	elif p.get("clarity", 0) and d.insight < 90:
		took = "clarity"
		d.insight = minf(100, d.insight + 6)
	if not took: return
	d.toxin = minf(100, d.get("toxin", 0.0) + 4)
	p[took] -= 1
	if p[took] <= 0: p.erase(took)

static func daily(g: Dictionary) -> void:
	if g.life.ban and Person.folk(g).size() >= FEW and int(g.time / Data.DAY) % EVERY == 1:
		for d: Dictionary in Person.folk(g): Person.feel(g, d, "Not even a market is allowed here", -3, 3)
	for x: Dictionary in g.life.duped.duplicate():
		if g.time < x.at: continue
		g.life.duped.erase(x)
		var d := Person.any(g, x.who)
		var by := Person.any(g, x.by)
		if d.is_empty() or by.is_empty(): continue
		Person.feel(g, d, "I was sold chalk for medicine", -8, 4)
		Mind.remember(g, d, "slight", "%s sold me a fake" % Lives.short(by), -8, by.id)
		Person.change_bond(g, d, by, -22)
		Sim.say(g, "What %s bought at the market was chalk with sugar on it. It came from %s." % [d.name, by.name], "bad", by.id)
		if Justice.open(g) and Justice.bring(g, "cheat", by.id, d.id, x.paid): continue
		Debts.add(g, by, d, x.paid, "the money back for a fake")

# --- the master at the market ---

static func can_buy(g: Dictionary, s: Dictionary, w: Dictionary) -> String:
	if s not in g.life.stalls or w not in s.goods or not there(g, s, w): return "Sold already"
	return "" if g.stock.spirit >= w.ask else "Not enough spirit stones"

## For the sect: gear goes to the stores, pills to the medicine chest.
static func buy(g: Dictionary, s: Dictionary, w: Dictionary) -> String:
	if can_buy(g, s, w): return ""
	Market.spend(g, "Bought at market", w.ask)
	_pay(g, s, w.ask)
	g.life.turn += 1
	var by := Person.any(g, s.who)
	note(g, "You bought this from %s for %d: %s" % [Lives.short(by) if by else "the pedlar", w.ask, good_name(w)])
	if by: Lives.loyalty(g, by, 2, "The master bought from my stall")
	match w.kind:
		"gear":
			s.goods.erase(w)
			if by: by.bag.erase(w.it)
			w.it.erase("price")
			g.vault.append(w.it)
			return "%s is in the stores." % w.it.name
		"odd":
			s.goods.erase(w)
			if w.it.is_empty(): return "At home, under a better lamp, it is a lump of iron."
			g.vault.append(w.it)
			return "Under the rust it was %s." % w.it.name
	w.n -= 1
	if w.n <= 0: s.goods.erase(w)
	if w.kind == "food":
		var me := Myself.here(g)
		if me: Person.feel(g, me, "Sesame cakes from the market", 5, 1.5)
		return "They are still warm."
	if w.get("fake", false):
		w.fake = false
		if by:
			Lives.loyalty(g, by, -6, "The master caught me at it")
			Sim.say(g, "The master bit into a pill at %s's stall, and it was chalk. It got very quiet around that stall." % Lives.short(by), "bad", by.id)
			for d: Dictionary in Person.folk(g): if d.id != by.id: d.loyal = minf(100, d.loyal + 0.5)
		return "You bite into it, and it is chalk. Everybody has seen it."
	Furnace.store(g, w.id, 1, 0)
	return "It is in the medicine chest."

static func haggle_odds(g: Dictionary) -> int:
	var me := Myself.here(g)
	return clampi(45 + int(me.skills.talk * 3 + Stats.edge(me, "grace") * 2) if me else 45, 20, 90)

## Once for each thing. It gets cheaper, or the price goes up out of spite.
static func haggle(g: Dictionary, w: Dictionary) -> bool:
	if w.get("tried", false) or w.ask <= 1: return false
	w.tried = true
	var yes := Rng.chance(g.life, haggle_odds(g) / 100.0)
	w.ask = maxi(1, floori(w.ask * 0.7)) if yes else ceili(w.ask * 1.2)
	return yes
