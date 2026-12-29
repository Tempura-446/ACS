class_name Town
## Towns 坊市, for those who walk into them: three shops whose keepers remember how they were treated, an inn full of talk,
## an auction every few days, and a board with paid errands. Prices follow the markets of the whole region.
## Everything is paid from what the travellers carry, and everything bought goes into their sack.

const RESTOCK := 4  ## days until a shop has something new
const SALE := 6  ## days between auctions
const LOAD := 8  ## lots of goods one person can carry
const ROLES := {
	"store": {"name": "General store", "han": "杂货铺", "buys": ["wood", "stone", "rice", "herbs", "ore", "hide", "manual"]},
	"herbs": {"name": "Medicine shop", "han": "药铺", "buys": ["herbs", "rice"]},
	"smith": {"name": "Smithy", "han": "铁铺", "buys": ["ore", "wood", "weapon", "armor", "charm"]},
	"inn": {"name": "Inn", "han": "客栈", "buys": []},
	"sale": {"name": "Auction hall", "han": "拍卖行", "buys": []},
}
## How hard to push: [what we say, how much off, base chance in percent, regard lost when it fails].
const PUSH := [["Ask nicely", 0.08, 72, 1], ["Shake your head and look at the door", 0.15, 46, 4], ["Name a price that is an insult", 0.25, 20, 11]]

static func fresh(g: Dictionary) -> void:
	if not g.has("towns"): g.towns = {}

static func is_town(s: Dictionary) -> bool:
	return s.get("kind", "") in ["village", "seat"]

static func at(g: Dictionary) -> Dictionary:
	return g.towns.get(str(g.roam.site), {}) if Roam.on(g) else {}

## Everyone who keeps a shop somewhere, for the rules that look after people's sheets.
static func people_of(g: Dictionary) -> Array:
	var out := []
	for t: Dictionary in g.get("towns", {}).values(): for p: Dictionary in t.keepers.values(): out.append(p.person)
	return out

static func keeper(g: Dictionary, site: int, role: String) -> Dictionary:
	return g.towns.get(str(site), {}).get("keepers", {}).get(role, {})

# --- a town comes to life the first time somebody walks in ---

static func _open(g: Dictionary, s: Dictionary) -> Dictionary:
	var key := str(s.id)
	if g.towns.has(key): return g.towns[key]
	var t := {"keepers": {}, "jobs": [], "posted": -9999, "sale": {"at": g.time + Rng.i(g, 0, SALE - 1) * Data.DAY, "lots": []}, "pupil": {}, "heard": -9999}
	var lean: float = g.sects[s.sect].rel * 0.25 if s.sect else 0.0
	for r: String in ROLES:
		var p := Person.create(g, Vector2.ZERO)
		# Two keepers of one name would be one too many.
		for again in 6:
			if not t.keepers.values().any(func(k: Dictionary) -> bool: return Lives.short(k.person) == Lives.short(p)): break
			p = Person.create(g, Vector2.ZERO)
		p.born = g.time - Rng.i(g, 28, 66) * Data.YEAR
		t.keepers[r] = {"person": p, "regard": lean + Rng.between(g, -4, 6), "mem": [], "stock": [], "at": -9999, "cut": 0.0, "cut_at": -9999, "shut": 0, "sold": {}}
	g.towns[key] = t
	return t

## The doors of the shops, and the board on the square.
static func stalls(g: Dictionary, store: Dictionary, s: Dictionary, land: Dictionary) -> void:
	if not is_town(s): return
	_open(g, s)
	for r: Dictionary in land.rooms:
		var role: String = r.get("door", "house")
		if not ROLES.has(role): continue
		var def: Dictionary = Data.ROOMS[r.type]
		if Lands.peak(s):
			Roam._put(g, store, "sale" if role == "sale" else "keeper", _doorstep(land, r), {"role": role, "seen": true})
			continue
		# In front of the side that faces the square.
		var c := Vector2(r.x + (def.w - 1) / 2.0, r.y + (def.h - 1) / 2.0)
		var out := Vector2i(roundi(c.x), r.y + def.h if c.y < 17 else r.y - 1)
		if absf(c.y - 17) < absf(c.x - 18): out = Vector2i(r.x + def.w if c.x < 18 else r.x - 1, roundi(c.y))
		Roam._put(g, store, "sale" if role == "sale" else "keeper", out, {"role": role, "seen": true})
	if not Upper.is_place(s.id): Roam._put(g, store, "board", land.post, {"seen": true})

## A free tile before the front of a house.
static func _doorstep(land: Dictionary, r: Dictionary) -> Vector2i:
	var def: Dictionary = Data.ROOMS[r.type]
	for k: int in [0, 1, -1, 2, -2, 3]:
		var t := Vector2i(r.x + def.w / 2 + k, r.y + def.h)
		if t.x < r.x or t.x >= r.x + def.w or land.walls.has(t) or land.terrain[t.y * land.w + t.x] != World.GRASS or World.room_at(land, t): continue
		if land.decor.all(func(o: Dictionary) -> bool: return Vector2i(o.x, o.y) != t): return t
	return Vector2i(r.x + def.w / 2, r.y + def.h)

static func people(g: Dictionary, s: Dictionary) -> void:
	if not is_town(s): return
	if Lands.peak(s):
		var heart := Vector2i(Mounts.mark(Lands.peak(s), "square"))
		# In the morning they are at practice, like us 晨课. The others have somewhere to go.
		var early: bool = Brain.hour(g) >= 6 and Brain.hour(g) < 11
		if early: for i in 8: _folk(g, heart + Vector2i(i % 4 * 2 - 3, i / 4 * 2 - 1), s.sect, "drill")
		for i in 9:
			var t := heart + Vector2i(Rng.i(g, -7, 7), Rng.i(g, -5, 5))
			if not World.reachable(g, t.x, t.y) or World.room_at(g, t) or World.path(g, Vector2(heart), t).is_empty(): continue
			_folk(g, t, s.sect, "")
		return
	for i in 7:
		var p := Vector2i(18 + Rng.i(g, -9, 9), 17 + Rng.i(g, -1, 1)) if i % 2 else Vector2i(18 + Rng.i(g, -1, 1), 17 + Rng.i(g, -9, 9))
		if not World.reachable(g, p.x, p.y): continue
		g.guests.append({"id": g.next_id, "person": Guests.stranger(g, s.sect if i == 0 else ""), "title": "", "pos": Vector2(p), "path": [], "stage": "folk", "event": {}, "cool": 0})
		g.next_id += 1

static func _folk(g: Dictionary, t: Vector2i, sect: String, act: String) -> void:
	if not World.reachable(g, t.x, t.y) or World.room_at(g, t): return
	g.guests.append({"id": g.next_id, "person": Guests.stranger(g, sect), "title": "", "pos": Vector2(t), "path": [], "stage": "folk", "event": {}, "cool": 0, "act": act, "home": t, "wait": Rng.i(g, 20, 160)})
	g.next_id += 1

## People out there have lives too: they stroll about, stop, and stroll on.
static func live(g: Dictionary, u: Dictionary) -> void:
	if not u.has("home") or u.get("act", "") == "drill": return
	u.wait -= 1
	if u.wait > 0: return
	u.wait = Rng.i(g, 60, 220)
	var to: Vector2i = u.home + Vector2i(Rng.i(g, -6, 6), Rng.i(g, -5, 5))
	if World.reachable(g, to.x, to.y) and not World.room_at(g, to): u.path = World.path(g, u.pos, to)

static func arrive(g: Dictionary, s: Dictionary) -> void:
	if not is_town(s): return
	var t := _open(g, s)
	for r: String in t.keepers: _restock(g, s, r)
	_lots(g, s, t)
	if not Upper.is_place(s.id): _post(g, s, t)
	# Letters find their own way as soon as they are inside the gate.
	for o: Dictionary in g.towns.values():
		for j: Dictionary in o.jobs:
			if j.state == "taken" and j.kind == "letter" and j.to == s.id: _paid(g, o, j, "The letter is in the right hands")
	var till := sale_in(g, t)
	if till <= 0: Sim.say(g, "Drums from the auction hall: they are selling today.", "good")
	elif till <= 2 * Data.DAY: Sim.say(g, "There is an auction in %d hours." % ceili(till / float(Data.HOUR)), "info")

# --- goods. {k, what, n, price, item} ---

static func _site(g: Dictionary) -> Dictionary:
	return Region.site(g, g.roam.site)

static func good_name(o: Dictionary) -> String:
	match o.k:
		"res": return "%d %s" % [o.n, Data.RES_NAME[o.what].to_lower()]
		"pack": return Roam.food(o.n)
		"simple": return Furnace.SIMPLES[o.what].name
		"pill": return "%d %s" % [o.n, Data.PILLS[o.what].name.to_lower()]
		"item": return o.item.name
		"star": return "Star iron"
		"core": return Furnace.core_name(o.what)
		"egg": return "A warm egg"
		"map": return "A map of the hills"
		"page": return "A torn page of a lost law"
		"cure": return "A doctor's hour"
	return ""

static func good_text(g: Dictionary, o: Dictionary) -> String:
	match o.k:
		"res": return "Goods for our stores"
		"pack": return "We carry food for %d now" % g.roam.packs
		"simple": return "%s\n%s" % [Furnace.SIMPLES[o.what].han, Furnace.SIMPLES[o.what].text]
		"pill": return Data.PILLS[o.what].desc if Data.PILLS[o.what].has("desc") else "For our medicine chest"
		"item": return "%s. %s" % [Items.cap(Items.tier_text(o.item)), Items.describe(g, o.item)]
		"star": return "A stone that fell from the sky. Smiths dream of it"
		"core": return "For the furnace, or for setting into a weapon"
		"egg": return "It moves when nobody is looking"
		"map": return "Two places nobody has told us about"
		"page": return "Half a diagram, and a thumbprint in soup"
		"cure": return "Every wound of the party is seen to"
	return ""

static func _good(k: String, price: float, what := "", n := 1, item := {}) -> Dictionary:
	return {"k": k, "what": what, "n": n, "price": price, "item": item}

static func _restock(g: Dictionary, s: Dictionary, role: String) -> void:
	var p: Dictionary = g.towns[str(s.id)].keepers[role]
	if g.time - p.at < RESTOCK * Data.DAY: return
	p.at = g.time
	p.sold = {}
	var out := []
	var tastes := Market.tastes(s)
	var good := clampi(1 + int(Rng.chance(g, 0.35)) + int(s.sect != "" and Rng.chance(g, 0.4)), 1, 3) + (1 if Upper.is_place(s.id) else 0)
	match role:
		"store":
			out.append(_good("pack", 2, "", 3))
			var all: Array = Market.GOODS.keys().filter(func(k: String) -> bool: return tastes.get(k, 1.0) <= 1.0)
			for i in 2:
				var k: String = all[(i + int(p.at / Data.DAY)) % all.size()]
				if out.any(func(o: Dictionary) -> bool: return o.what == k): continue
				out.append(_good("res", Market.price(g, k) * tastes.get(k, 1.0) * 3 * 1.05, k, Market.GOODS[k].lot * 3))
			if g.region.sites.any(func(x: Dictionary) -> bool: return not x.known): out.append(_good("map", 5))
			if Rng.chance(g, 0.4): out.append(_good("page", 9))
			var book := Items.manual(g, Arts.invent(g, "heart" if Rng.chance(g, 0.4) else "form", Rng.pick(g, Data.ELS), good, ""))
			out.append(_good("item", Items.value(book) * 1.7, "", 1, book))
		"herbs":
			out.append(_good("cure", 2))
			for i in 2:
				var k := Furnace.herb(g, 0.35)
				out.append(_good("simple", 2.5 if Furnace.SIMPLES[k].power < 3 else 8.0, k))
			for k: String in ["heal", Rng.pick(g, ["qi", "calm", "clarity"])]: out.append(_good("pill", Market.pill_price(g, k) * 1.3 * 2, k, 2))
			if Rng.chance(g, 0.3): out.append(_good("core", 7, Rng.pick(g, Data.ELS)))
		"smith":
			for i in 3:
				var slot: String = ["weapon", "armor", "charm"][i]
				var it := Arms.roll(g, slot, clampi(good - int(i == 1), 1, 3))
				out.append(_good("item", Items.value(it) * g.market.now.arms * 1.6, "", 1, it))
			out.append(_good("res", Market.price(g, "ore") * tastes.get("ore", 1.0) * 2 * 1.05, "ore", 6))
			if Rng.chance(g, 0.25): out.append(_good("star", 16))
		"inn":
			var t: Dictionary = g.towns[str(s.id)]
			t.pupil = Admission.applicant(g) if Rng.chance(g, 0.3) else {}
	p.stock = out

## Into the sack with it.
static func _take(g: Dictionary, o: Dictionary) -> void:
	var t := Roam.trip(g)
	match o.k:
		"res": Roam.gain(g, o.what, o.n)
		"pack": g.roam.packs = mini(Roam.MOST, g.roam.packs + o.n)
		"simple": t.simples = t.get("simples", []) + [o.what]
		"pill":
			if not t.has("pills"): t.pills = {}
			t.pills[o.what] = t.pills.get(o.what, 0) + o.n
		"item": Roam.keep(g, o.item)
		"star": t.star = t.get("star", 0) + 1
		"core": t.cores = t.get("cores", []) + [o.what]
		"egg": t.egg = o.what
		"map": Sim.say(g, "%d new places marked on the map." % Region.reveal(g, 2), "good")
		"page": t.pages = t.get("pages", 0) + 1
		"cure": for d: Dictionary in g.disciples: d.hp = Person.max_hp(d)

# --- what a keeper thinks of us ---

static func _mind(g: Dictionary, p: Dictionary, v: float, text := "") -> void:
	p.regard = clampf(p.regard + v, -100, 100)
	if not text: return
	p.mem = p.mem.filter(func(m: Array) -> bool: return m[0] != text)
	p.mem.push_front([text, v, g.time])
	p.mem = p.mem.slice(0, 4)

static func regard_text(p: Dictionary) -> String:
	var v: float = p.regard
	return "An old friend" if v >= 50 else ("Glad to see us" if v >= 20 else ("Polite" if v >= -8 else ("Cool" if v >= -30 else "Would rather serve a dog")))

## What they pay or ask, compared to a stranger.
static func rate(p: Dictionary) -> float:
	return 1.0 - clampf(p.regard, -60, 60) * 0.0028

const HELLO := {
	"store": "Shelves to the ceiling, and a ladder on wheels. Whatever it is, they have two of it.",
	"herbs": "Four hundred small drawers without a single label. It smells of rain and liquorice.",
	"smith": "Two hammers, one anvil, and an apprentice who has burnt off an eyebrow.",
	"inn": "Low beams, loud tables, and a kettle that has not been cold since the last dynasty.",
	"sale": "Lacquered chairs in rows, a small gavel, and people being careful not to scratch their noses.",
}

static func greeting(g: Dictionary, p: Dictionary) -> String:
	if p.mem:
		var m: Array = p.mem[0]
		var days := int((g.time - m[2]) / float(Data.DAY))
		if days >= 1: return "\"You again,\" says %s. \"%s. I have not forgotten.\"" % [Lives.short(p.person), m[0]]
	if p.regard >= 20: return "%s puts down everything and comes round the counter." % Lives.short(p.person)
	if p.regard < -8: return "%s goes on counting something for quite a while." % Lives.short(p.person)
	return "%s bows, and looks at your shoes to see how far you have come." % Lives.short(p.person)

# --- walking up to somebody ---

static func meet(g: Dictionary, x: Dictionary) -> void:
	var s := _site(g)
	if x.k == "board":
		g.event = {"id": "town", "mode": "board", "thing": x.id}
		return
	var p := keeper(g, s.id, x.role)
	if p.is_empty(): return
	if p.shut > g.time or p.regard < -40:
		Sim.say(g, "%s sees you coming and puts up the shutters." % p.person.name, "bad")
		return
	if x.role == "sale":
		if sale_in(g, at(g)) > 0 or at(g).sale.lots.is_empty():
			Sim.say(g, "The hall is shut. The next auction is in %d hours." % maxi(1, ceili(sale_in(g, at(g)) / float(Data.HOUR))), "info")
			return
		_next_lot(g, p)
		return
	g.event = {"id": "town", "mode": "inn" if x.role == "inn" else "shop", "role": x.role, "thing": x.id, "face": p.person, "said": greeting(g, p)}

static func here(g: Dictionary) -> Dictionary:
	return keeper(g, g.roam.site, g.event.get("role", ""))

# --- buying and selling ---

static func cut(g: Dictionary, p: Dictionary) -> float:
	return p.cut if g.time - p.cut_at < Data.DAY else 0.0

static func price(g: Dictionary, p: Dictionary, o: Dictionary) -> int:
	return maxi(1, roundi(o.price * rate(p) * (1.0 - cut(g, p))))

static func load_of(g: Dictionary) -> float:
	var v := 0.0
	var l: Dictionary = Roam.trip(g).loot
	for k: String in l: if Market.GOODS.has(k): v += l[k] / float(Market.GOODS[k].lot)
	return v

static func room(g: Dictionary) -> int:
	return g.disciples.size() * LOAD

static func buy_problem(g: Dictionary, p: Dictionary, o: Dictionary) -> String:
	if Roam.purse(g) < price(g, p, o): return "Too dear for our purse"
	if o.k == "pack" and g.roam.packs >= Roam.MOST: return "We cannot carry more food"
	if o.k == "res" and load_of(g) + o.n / float(Market.GOODS[o.what].lot) > room(g): return "We cannot carry more"
	if o.k == "cure" and Roam.fit(g) > 0.98: return "Nobody is hurt"
	if o.k == "egg" and Roam.trip(g).get("egg", ""): return "We are carrying an egg already"
	return ""

static func buy(g: Dictionary, i: int) -> bool:
	var p := here(g)
	if i < 0 or i >= p.stock.size(): return false
	var o: Dictionary = p.stock[i]
	if buy_problem(g, p, o): return false
	var cost := price(g, p, o)
	Roam.pay(g, cost)
	_take(g, o)
	if o.k not in ["pack", "cure"]: p.stock.remove_at(i)
	if o.k == "res": Market._nudge(g, o.what, 1.05)
	_mind(g, p, 1.0 + minf(4, cost * 0.12), "You spent good money here" if cost >= 12 else "")
	g.event.said = "Ours: %s." % good_name(o)
	return true

## What they would take off our hands: [{k, what, n, price, item}].
static func sells(g: Dictionary) -> Array:
	var p := here(g)
	var out := []
	var t := Roam.trip(g)
	var tastes := Market.tastes(_site(g))
	for k: String in ROLES[g.event.role].buys:
		if Market.GOODS.has(k):
			var n: int = Market.GOODS[k].lot * 2
			if t.loot.get(k, 0) < n: continue
			out.append(_good("res", Market.price(g, k) * tastes.get(k, 1.0) * 2 * 0.95 * pow(0.85, p.sold.get(k, 0)), k, n))
		else:
			for f: Array in t.finds: if f[1].slot == k and not f[1].get("unique", ""): out.append(_good("item", Items.value(f[1]) * (0.62 if k == "manual" else 0.62 * g.market.now.arms), "", 1, f[1]))
	for o: Dictionary in out: o.price = maxi(1, roundi(o.price * (2.0 - rate(p))))
	return out

static func sell(g: Dictionary, i: int) -> bool:
	var all := sells(g)
	if i < 0 or i >= all.size(): return false
	var o: Dictionary = all[i]
	var p := here(g)
	var t := Roam.trip(g)
	if o.k == "res":
		Roam.gain(g, o.what, -o.n)
		p.sold[o.what] = p.sold.get(o.what, 0) + 1
		Market._nudge(g, o.what, 0.96)
	else: t.finds = t.finds.filter(func(f: Array) -> bool: return f[1].id != o.item.id)
	Roam.gain(g, "spirit", o.price)
	_mind(g, p, 0.6)
	g.event.said = "Sold: %s." % good_name(o)
	return true

static func _tongue(g: Dictionary) -> Dictionary:
	return Roam._best(g, func(d: Dictionary) -> float: return d.skills.talk + Stats.edge(d, "grace"))[0]

static func push_odds(g: Dictionary, p: Dictionary, i: int) -> int:
	var d := _tongue(g)
	return clampi(roundi(PUSH[i][2] + d.skills.talk * 1.6 + Stats.edge(d, "grace") * 1.5 + p.regard * 0.2 - Mind.temper(p.person).driven * 12), 4, 93)

## Once a day, and it is remembered.
static func haggle(g: Dictionary, i: int) -> bool:
	var p := here(g)
	if g.time - p.cut_at < Data.DAY: return false
	var d := _tongue(g)
	var won := Rng.chance(g, push_odds(g, p, i) / 100.0)
	p.cut_at = g.time
	p.cut = PUSH[i][1] if won else 0.0
	Person.learn(d, "talk", 1.5)
	if won:
		_mind(g, p, -0.5 * i)
		g.event.said = ["\"For you,\" says %s, and crosses something out.", "%s sighs like a man selling his own mother, and nods.", "%s stares, and then laughs until the drawers rattle. \"Done. Do not tell anyone.\""][i] % Lives.short(p.person)
		return true
	_mind(g, p, -PUSH[i][3], "" if i == 0 else "You haggled as if I were a thief")
	g.event.said = "%s did not hear that." % Lives.short(p.person)
	if i == 2:
		p.shut = g.time + Data.DAY
		Sim.say(g, "%s opens the door for you, from the inside, and closes it again behind you." % p.person.name, "bad")
		g.event = {}
	return false

# --- the inn ---

static func _bed(g: Dictionary) -> int:
	return maxi(1, ceili(g.disciples.size() * 0.6 * rate(here(g))))

static func _inn_options(g: Dictionary) -> Array:
	var p := here(g)
	var t := at(g)
	var cost := _bed(g)
	var out := [["bed", "Beds for the night", "Lose %d spirit stones. Everyone is well and rested by morning" % cost, Roam.purse(g) >= cost],
		["listen", "Buy a drink for whoever talks most", "Lose 1 spirit stone. Hear something true", Roam.purse(g) >= 1 and g.time - t.heard > 6 * Data.HOUR, "They have talked enough for one evening" if Roam.purse(g) >= 1 else "You do not have enough"],
		["round", "A round for the whole room", "Lose 4 spirit stones. Every shop in town thinks better of us", Roam.purse(g) >= 4],
		["pack", "Food for 3 camps", "Lose %d spirit stones" % maxi(1, roundi(2 * rate(p))), Roam.purse(g) >= maxi(1, roundi(2 * rate(p))) and g.roam.packs < Roam.MOST]]
	var till := sale_in(g, t)
	if till > 0 and till <= 3 * Data.DAY: out.append(["wait", "Stay until the auction", "%d hours. Lose %d spirit stones" % [ceili(till / float(Data.HOUR)), cost * ceili(till / float(Data.DAY))], Roam.purse(g) >= cost * ceili(till / float(Data.DAY))])
	if t.pupil: out.append(["pupil", "Ask %s, who pours the tea, to come along" % Lives.short(t.pupil), "Gain a disciple. Their best root is %s, %d" % [Data.EL_NAME[Admission.best_root(t.pupil)].to_lower(), t.pupil.roots[Admission.best_root(t.pupil)]], Admission.free_beds(g) > 0])
	if Outer.open(g) and not Upper.here(g): out.append(["hire", "Hire two hands for the outer court", "Lose 3 spirit stones. They walk home with us", Roam.purse(g) >= 3 and Outer.room_left(g) - Roam.trip(g).get("hands", 0) >= 2, "No mats left in the court" if Roam.purse(g) >= 3 else "You do not have enough"])
	out.append(["stay", "Go back out", "Nothing changes", true])
	return out

static func _sleep(g: Dictionary, hours: int) -> void:
	g.time += hours * Data.HOUR
	g.roam.camped = g.time
	for d: Dictionary in g.disciples:
		d.hp = Person.max_hp(d)
		d.rest = 100.0
		d.food = 95.0
		Person.feel(g, d, "A real bed at an inn", 7, 2)
		for o: Dictionary in g.disciples: if o.id > d.id: Person.change_bond(g, d, o, 3)

static func _inn(g: Dictionary, k: String) -> void:
	var p := here(g)
	var t := at(g)
	var e: Dictionary = g.event
	match k:
		"bed":
			Roam.pay(g, _bed(g))
			_sleep(g, roundi(fposmod(6 - Brain.hour(g), 24)) if Brain.hour(g) >= 14 or Brain.hour(g) < 5 else 8)
			_mind(g, p, 2)
			e.said = "Clean sheets, thin walls, and a cock that believes in itself."
		"listen":
			Roam.pay(g, 1)
			t.heard = g.time
			e.said = rumour(g)
		"round":
			Roam.pay(g, 4)
			for r: String in t.keepers: _mind(g, t.keepers[r], 5, "You bought the whole room a drink")
			for d: Dictionary in g.disciples: Person.feel(g, d, "A round for the whole room", 5, 2)
			e.said = "Somebody proposes your health, and then the health of your horse, which you do not have."
		"pack":
			Roam.pay(g, maxi(1, roundi(2 * rate(p))))
			g.roam.packs = mini(Roam.MOST, g.roam.packs + 3)
			e.said = "Flat bread, pickles, and a sausage nobody will discuss."
		"wait":
			var till := sale_in(g, t)
			Roam.pay(g, _bed(g) * ceili(till / float(Data.DAY)))
			_sleep(g, ceili(till / float(Data.HOUR)))
			e.said = "The days go by with cards and soup. This morning there are drums."
		"pupil":
			var d: Dictionary = t.pupil
			t.pupil = {}
			Admission.join(g, d)
			d.pos = Roam.lead(g).pos
			Mind.remember(g, d, "home", "Somebody asked me my name at the inn", 9)
			e.said = "The apron is still swinging on its nail."
		"hire":
			Roam.pay(g, 3)
			Roam.trip(g).hands = Roam.trip(g).get("hands", 0) + 2
			e.said = "Two sisters with one bundle between them. They will walk behind, they say, and not get in the way."

## Something true, that is worth a drink.
static func rumour(g: Dictionary) -> String:
	var all := []
	for h: Dictionary in g.hermits:
		if h.state == "hidden" and not h.told: all.append(["h", h])
	for s: Dictionary in g.region.sites:
		if not s.known: all.append(["s", s])
		var x := Relics.here(g, s.id)
		if x and s.known: all.append(["r", s])
	for n: Dictionary in g.market.news: all.append(["n", n])
	for id: String in g.sects: if g.sects[id].grudge > 35: all.append(["g", id])
	var t := at(g)
	if t.sale.lots and sale_in(g, t) > 0: all.append(["a", t.sale.lots[-1]])
	if all.is_empty(): return "Everybody talks at once, and it is all about somebody's cousin."
	var r: Array = Rng.pick(g, all)
	match r[0]:
		"h":
			r[1].told = true
			var s := Region.site(g, r[1].site)
			s.known = true
			return "\"At %s,\" the carter says, \"there is %s. My grandfather met the same one, and they looked no younger then.\"" % [s.name, Roam._low(Roam.HERMITS[r[1].kind].seems)]
		"s":
			r[1].known = true
			return "\"You have never heard of %s?\" They draw the way in spilled wine. It is on our map now." % r[1].name
		"r": return "\"Lights over %s, three nights running,\" somebody says. \"Not lanterns. I know lanterns.\"" % r[1].name
		"n": return "\"%s,\" the carter says. \"Buy, sell, or stay out of it, as you like.\"" % r[1].text
		"g": return "\"The %s talks about you,\" the innkeeper says while wiping a clean cup. \"Not kindly, and not quietly.\"" % Sects.ALL[r[1]].name
		"a": return "\"I carried a box into the auction hall,\" says a porter. \"%s. I looked.\"" % good_name(r[1])
	return ""

## Somebody in the street.
const TALK := ["Fresh dumplings! Yesterday's are also available.", "Mind the ox.", "You are from the mountain? My aunt wanted to be from the mountain.", "Is it true that you do not eat?", "If you see a grey cat, it is mine.", "The bridge is safe. The other bridge is not.",
	"They say it will rain. They said so last week, too.", "Buy something from my brother. He is shy.", "I had a sword once. It was mostly for the bread.", "The stars have been odd this year, do you not think?"]

static func chat(g: Dictionary, u: Dictionary) -> String:
	if u.get("said", 0) >= 1: return "They have already told you about the ox."
	u.said = 1
	var tastes := Market.tastes(_site(g))
	if Rng.chance(g, 0.35):
		var k: String = Rng.pick(g, tastes.keys())
		return ("We always need %s here, and pay for it." if tastes[k] > 1 else "Nobody here pays for %s. We make it ourselves.") % Data.RES_NAME[k].to_lower()
	return Rng.pick(g, TALK)

# --- the auction ---

static func sale_in(g: Dictionary, t: Dictionary) -> int:
	return t.sale.at - g.time

## Three lots, and when they have been sold, or a day has gone by, the next sale is six days off.
static func _lots(g: Dictionary, s: Dictionary, t: Dictionary) -> void:
	while g.time > t.sale.at + Data.DAY:
		t.sale = {"at": t.sale.at + SALE * Data.DAY, "lots": []}
	if t.sale.lots or t.sale.get("done", false): return
	var pool := ["weapon", "armor", "charm", "manual", "simple", "star", "egg", "page"]
	for i in 3:
		var k: String = Rng.pick(g, pool)
		pool.erase(k)
		var tier := clampi(1 + i + int(Rng.chance(g, 0.3)), 1, 4)
		match k:
			"weapon", "armor", "charm":
				var it := Arms.roll(g, k, tier)
				t.sale.lots.append(_good("item", Items.value(it) * g.market.now.arms, "", 1, it))
			"manual":
				var it := Items.manual(g, Arts.invent(g, "form", Sects.ALL[s.sect].el if s.sect else Rng.pick(g, Data.ELS), tier, ""))
				t.sale.lots.append(_good("item", Items.value(it), "", 1, it))
			"simple": t.sale.lots.append(_good("simple", 10, Rng.pick(g, Furnace.SIMPLES.keys().filter(func(x: String) -> bool: return Furnace.SIMPLES[x].power >= 3))))
			"star": t.sale.lots.append(_good("star", 15))
			"egg": t.sale.lots.append(_good("egg", 14, Rng.pick(g, Data.ELS)))
			"page": t.sale.lots.append(_good("page", 9))

const BIDDERS := ["A widow with a jade ring", "A salt merchant", "Somebody's nephew", "A monk who should not be here", "A very quiet collector", "A steward in grey"]

static func _next_lot(g: Dictionary, p: Dictionary) -> void:
	var t := at(g)
	if t.sale.lots.is_empty():
		t.sale.done = true
		g.event = {}
		Sim.say(g, "The gavel goes back into its box.", "info")
		return
	var o: Dictionary = t.sale.lots[0]
	var names := BIDDERS.duplicate()
	var them := []
	for i in 2 + int(o.price > 20):
		var n: String = Rng.pick(g, names)
		names.erase(n)
		them.append({"name": n, "limit": o.price * Rng.between(g, 0.55, 1.35), "out": false})
	g.event = {"id": "town", "mode": "sale", "role": "sale", "face": p.person, "bid": maxi(1, roundi(o.price * 0.4)), "by": -1, "them": them, "said": "", "round": 0}

## What a face gives away to somebody who watches it.
static func tell(b: Dictionary, bid: int) -> String:
	if b.out: return "the fan is folded"
	var v: float = bid / b.limit
	return "eyes on the ceiling, quite at ease" if v < 0.55 else ("fingers counting under the table" if v < 0.8 else "has not blinked for a while")

static func _raise(g: Dictionary, by: float) -> int:
	return maxi(g.event.bid + 1, ceili(g.event.bid * (1.0 + by)))

static func _sale_options(g: Dictionary) -> Array:
	var small := _raise(g, 0.1)
	var big := _raise(g, 0.4)
	return [["small", "Bid %d" % small, "A small step", Roam.purse(g) >= small], ["big", "Bid %d" % big, "A big step. Some lose their nerve", Roam.purse(g) >= big], ["pass", "Let it go", "On to the next lot", true]]

static func _sale(g: Dictionary, k: String) -> void:
	var e: Dictionary = g.event
	var t := at(g)
	var p := here(g)
	if k == "pass":
		var o: Dictionary = t.sale.lots.pop_front()
		Sim.say(g, "%s goes to somebody else." % Items.cap(good_name(o)), "info")
		_next_lot(g, p)
		return
	e.bid = _raise(g, 0.1 if k == "small" else 0.4)
	e.by = -1
	e.round += 1
	var up := []
	for i: int in e.them.size():
		var b: Dictionary = e.them[i]
		if b.out: continue
		if k == "big": b.limit *= Rng.between(g, 0.78, 1.0)
		if _raise(g, 0.1) > b.limit or k == "big" and Rng.chance(g, 0.18): b.out = true
		else: up.append(i)
	if up:
		var i: int = Rng.pick(g, up)
		e.bid = _raise(g, 0.1)
		e.by = i
		e.said = "%s bids %d." % [e.them[i].name, e.bid]
		return
	var won: Dictionary = t.sale.lots.pop_front()
	Roam.pay(g, e.bid)
	_take(g, won)
	_mind(g, p, 3, "You bid like somebody who means it")
	Sim.say(g, "Sold to the mountain: %s, for %d spirit stones." % [good_name(won), e.bid], "good")
	_next_lot(g, p)

# --- the board ---

static func _post(g: Dictionary, s: Dictionary, t: Dictionary) -> void:
	t.jobs = t.jobs.filter(func(j: Dictionary) -> bool: return j.state == "taken" and j.until > g.time or j.state == "open" and g.time - t.posted < 5 * Data.DAY)
	if g.time - t.posted < 5 * Data.DAY: return
	t.posted = g.time
	var wild: Array = g.region.sites.filter(func(x: Dictionary) -> bool: return not is_town(x))
	wild.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Vector2(a.x, a.y).distance_to(Vector2(s.x, s.y)) < Vector2(b.x, b.y).distance_to(Vector2(s.x, s.y)))
	var others: Array = g.region.sites.filter(func(x: Dictionary) -> bool: return is_town(x) and x.id != s.id)
	var kinds := ["bring", "letter", "den", "lost"]
	kinds.erase(Rng.pick(g, kinds))
	for k: String in kinds:
		var j := {"id": g.next_id, "kind": k, "state": "open", "from": s.id, "role": Rng.pick(g, ["store", "herbs", "smith", "inn"]), "until": g.time + 14 * Data.DAY, "to": s.id, "what": "", "n": 0, "pay": 0}
		g.next_id += 1
		match k:
			"bring":
				j.what = Rng.pick(g, ["herbs", "ore", "hide", "wood"])
				j.n = Market.GOODS[j.what].lot * 3
				j.pay = ceili(Market.price(g, j.what) * 3 * 1.9)
			"letter":
				j.to = Rng.pick(g, others).id
				j.pay = 3 + roundi(Lands.hours(g, s.id, j.to) * 0.25)
			"den":
				j.to = wild[Rng.i(g, 0, 2)].id
				j.pay = 6 + roundi(Region.site(g, j.to).danger * 0.16)
			"lost":
				j.to = wild[Rng.i(g, 0, 3)].id
				j.pay = 5 + roundi(Region.site(g, j.to).danger * 0.1)
				j.what = str(Rng.i(g, 0, LOST.size() - 1))
		t.jobs.append(j)

static func job_title(g: Dictionary, j: Dictionary) -> String:
	match j.kind:
		"bring": return "Wanted: %d %s" % [j.n, Data.RES_NAME[j.what].to_lower()]
		"letter": return "A letter for %s" % Region.site(g, j.to).name
		"den": return "Clear the den at %s" % Region.site(g, j.to).name
	return "Find %s, last seen at %s" % [LOST[int(j.what)][0], Region.site(g, j.to).name]

static func _job(g: Dictionary, id: int) -> Array:
	for t: Dictionary in g.towns.values(): for j: Dictionary in t.jobs: if j.id == id: return [t, j]
	return []

## Errands we have said yes to and not yet seen through.
static func taken(g: Dictionary) -> Array:
	var out := []
	for t: Dictionary in g.get("towns", {}).values(): out.append_array(t.jobs.filter(func(j: Dictionary) -> bool: return j.state == "taken" and j.until > g.time))
	return out

static func _paid(g: Dictionary, t: Dictionary, j: Dictionary, text: String) -> void:
	j.state = "done"
	Roam.gain(g, "spirit", j.pay)
	g.fame += 1
	_mind(g, t.keepers[j.role], 14, "You did what you said you would")
	Sim.say(g, "%s. %d spirit stones, as agreed." % [text, j.pay], "good")

static func _board_options(g: Dictionary) -> Array:
	var out := []
	for j: Dictionary in at(g).jobs:
		if j.state == "done": continue
		var pay := "%d spirit stones, and %s will remember it" % [j.pay, Lives.short(at(g).keepers[j.role].person)]
		if j.kind == "bring": out.append([str(j.id), job_title(g, j), pay + ". We carry %d" % Roam.trip(g).loot.get(j.what, 0), Roam.trip(g).loot.get(j.what, 0) >= j.n])
		elif j.state == "open": out.append([str(j.id), job_title(g, j), pay, true])
		else: out.append([str(j.id), job_title(g, j), pay, false, "We have said yes to this one"])
	out.append(["stay", "Go on", "Nothing changes", true])
	return out

static func _board(g: Dictionary, k: String) -> void:
	var got := _job(g, int(k))
	var j: Dictionary = got[1]
	if j.kind == "bring":
		Roam.gain(g, j.what, -j.n)
		_paid(g, got[0], j, "Delivered")
	else:
		j.state = "taken"
		Region.site(g, j.to).known = true
		Sim.say(g, "We take the job: %s." % Roam._low(job_title(g, j)), "info")
	g.event = {"id": "town", "mode": "board", "thing": g.event.thing}

## Puts what the errands are about into the places they are about.
static func errands(g: Dictionary, store: Dictionary, s: Dictionary, land: Dictionary, from: Vector2) -> void:
	var live := taken(g)
	store.things = store.things.filter(func(x: Dictionary) -> bool: return not x.has("job") or live.any(func(j: Dictionary) -> bool: return j.id == x.job))
	for j: Dictionary in live:
		if j.to != s.id or j.kind not in ["den", "lost"] or store.things.any(func(x: Dictionary) -> bool: return x.get("job", -1) == j.id): continue
		if j.kind == "den": Roam._drop(g, store, land, "den", from, {"job": j.id, "n": 3})
		else: Roam._drop(g, store, land, "lost", from, {"job": j.id})

static func hunted(g: Dictionary, x: Dictionary) -> void:
	if not x.has("job"): return
	var got := _job(g, x.job)
	if got: _paid(g, got[0], got[1], "The herdsmen have been watching from the ridge, and come down with a purse")

## [who, why they went, would rather not go back]
const LOST := [
	["the miller's boy", "\"I followed a fox,\" he says. \"It was a good fox. Then it was dark.\"", false],
	["a bride", "\"I am not lost,\" she says, and shows you a very well packed bag. \"I am eleven days early for somewhere else.\"", true],
	["a tax clerk", "\"I took a short cut,\" the clerk says with dignity, from halfway up a tree.", false],
	["an old schoolmaster", "\"They will have told you I am confused,\" the old man says. \"I wanted to see the sea once more. Which way is it?\"", true],
	["a potter's daughter", "\"The clay is better here,\" she says. Her basket weighs more than she does.", false],
]

static func _lost(g: Dictionary, x: Dictionary) -> Array:
	var got := _job(g, x.get("job", -1))
	return LOST[int(got[1].what)] if got else LOST[0]

static func lost_text(g: Dictionary, x: Dictionary) -> String:
	return _lost(g, x)[1]

static func lost_options(g: Dictionary, x: Dictionary) -> Array:
	var got := _job(g, x.get("job", -1))
	var out := [["back", "See them safely to the road home", "Gain %d spirit stones" % (got[1].pay if got else 0), true]]
	if _lost(g, x)[2]: out.append(["free", "You never saw them", "No pay. Everyone's mood +6, and virtue +3", true])
	out.append(["stay", "Not now", "They will wait a little", true])
	return out

static func found(g: Dictionary, x: Dictionary, k: String) -> void:
	var got := _job(g, x.get("job", -1))
	Roam._gone(g, x)
	if got.is_empty(): return
	if k == "back": return _paid(g, got[0], got[1], "A cousin with a cart is waiting at the crossroads")
	got[1].state = "done"
	_mind(g, got[0].keepers[got[1].role], -5, "You came back without them")
	g.virtue = minf(100, g.virtue + 3)
	for d: Dictionary in g.disciples: Person.feel(g, d, "We never saw anybody", 6, 2)
	Sim.say(g, "They go round the next bend without looking back. You never saw them.", "good")

# --- as an event ---

static func options(g: Dictionary) -> Array:
	match g.event.mode:
		"inn": return _inn_options(g)
		"sale": return _sale_options(g)
		"board": return _board_options(g)
	var p := here(g)
	var out := []
	for i: int in p.stock.size():
		var o: Dictionary = p.stock[i]
		out.append(["buy%d" % i, good_name(o), "Lose %d spirit stones" % price(g, p, o), buy_problem(g, p, o) == ""])
	out.append(["stay", "Go back out", "Nothing changes", true])
	return out

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	var title: String = "The job board" if e.mode == "board" else ROLES[e.role].name
	var text: String = e.get("said", "")
	match e.mode:
		"board": text = "Paper over paper over paper. Some of it is very old, and one is a recipe."
		"sale":
			var o: Dictionary = at(g).sale.lots[0]
			title = good_name(o)
			var last := "The bidding starts at %d." % e.bid if e.round == 0 else str(e.said)
			text = "%s\n%s\n%s\nWe carry %d spirit stones." % [good_text(g, o), last, "\n".join(e.them.map(func(b: Dictionary) -> String: return "%s: %s." % [b.name, tell(b, e.bid)])), Roam.purse(g)]
		"inn": text = "%s\n%s\nWe carry %d spirit stones." % [HELLO.inn, e.said, Roam.purse(g)]
	return {"title": title, "text": text, "options": options(g).map(func(o: Array) -> Array: return o.slice(1))}

static func choose(g: Dictionary, i: int) -> void:
	var all := options(g)
	if i < 0 or i >= all.size() or not all[i][3]: return
	act(g, all[i][0])

static func act(g: Dictionary, k: String) -> void:
	if k == "stay":
		g.event = {}
		return
	match g.event.mode:
		"inn": _inn(g, k)
		"sale": _sale(g, k)
		"board": _board(g, k)
		"shop": buy(g, int(k.trim_prefix("buy")))

## What somebody who does not look closely would do.
static func sensible(g: Dictionary) -> int:
	var all := options(g)
	var keys := all.map(func(o: Array) -> String: return o[0])
	var want := []
	match g.event.mode:
		"inn":
			if Roam.fit(g) < 0.8: want.append("bed")
			if g.roam.packs < 3: want.append("pack")
			want.append_array(["pupil", "listen"])
			if g.time % 3 == 0: want.append("hire")
		"sale": want = ["small"] if g.event.bid < at(g).sale.lots[0].price * 1.05 else ["pass"]
		"board": want = keys.slice(0, -1)
		"shop":
			for i: int in here(g).stock.size():
				var o: Dictionary = here(g).stock[i]
				if o.k in ["simple", "star", "page", "item"] and price(g, here(g), o) < Roam.purse(g) * 0.5: want.append("buy%d" % i)
	for k: String in want: if keys.has(k) and all[keys.find(k)][3]: return keys.find(k)
	return all.size() - 1
