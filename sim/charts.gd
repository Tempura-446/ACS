class_name Charts
## Formation charts 阵图: which mountain guarding formation it is. There are five tiers of them, as with arts, and no two
## games hold the same ones. A chart is found where the danger is, one out of three, each copy with a quality and a quirk of
## its own; then it wants the right materials, and a steady hand to lay it.

const KINDS := {
	"plain": {"tier": 0, "el": "earth", "name": "Lesser Round Formation", "han": "小周天阵", "text": "What every sect knows. It holds, and does nothing else."},
	"mist": {"tier": 1, "el": "water", "name": "Lost in Clouds Formation", "han": "云雾迷踪大阵", "text": "Whoever beats at the light loses their way in it, and strikes a third less often."},
	"ridge": {"tier": 1, "el": "earth", "name": "Mountain-bearing Formation", "han": "厚土载山大阵", "text": "Its pillars bear twice as much."},
	"spring": {"tier": 1, "el": "wood", "name": "Returning Spring Formation", "han": "万木回春大阵", "text": "It fills twice as fast, and Qi under it gathers 6% faster still."},
	"swords": {"tier": 2, "el": "metal", "name": "Ten Thousand Swords Formation", "han": "万剑诛邪大阵", "text": "Every two hours blades of light fall on the three closest to it."},
	"mirror": {"tier": 2, "el": "water", "name": "Still Water Mirror Formation", "han": "水镜返照大阵", "text": "A third of every blow against it goes back to whoever struck."},
	"flame": {"tier": 2, "el": "fire", "name": "Burning Plain Formation", "han": "赤焰焚野大阵", "text": "Every two hours it burns everyone who stands close to it."},
	"wheel": {"tier": 2, "el": "wood", "name": "Turning Elements Formation", "han": "五行轮转大阵", "text": "Blows that carry an element wear it a third less."},
	"stars": {"tier": 3, "el": "water", "name": "All Stars of Heaven Formation", "han": "周天星斗大阵", "text": "By night, blows wear it half as much."},
	"dragon": {"tier": 3, "el": "earth", "name": "Dragon Vein Formation", "han": "地脉锁龙大阵", "text": "The mountain feeds it. It takes no spirit stones to keep up, and its pillars mend by themselves after a raid."},
	"thunder": {"tier": 3, "el": "fire", "name": "Nine Heavens Thunder Formation", "han": "九霄神雷大阵", "text": "Every three hours lightning finds the strongest of those who stand close to it."},
	"primal": {"tier": 4, "el": "earth", "name": "Primal Breath Formation", "han": "混元一气大阵", "text": "Once in every raid, when it breaks, it closes again, half full."},
	"void": {"tier": 4, "el": "metal", "name": "Great Void Sword Domain", "han": "太虚剑域", "text": "It strikes back twice as hard, and every two hours blades of light fall on the three closest to it."},
}
const HOLDS := [1, 2, 3, 2, 1]  ## how many of each tier exist in one game
const STRONG := [1.0, 1.15, 1.35, 1.6, 1.95]
const RENT := [1.0, 1.15, 1.4, 1.8, 2.3]
const HALL := [1, 1, 1, 2, 3]  ## the grade of great hall it needs
const RISK := [0, 8, 24, 40, 55]
const WHOLE := [["Damaged copy", "残本", 0.92], ["Whole copy", "全本", 1.0], ["The first hand", "真迹", 1.1]]
const QUIRKS := {
	"firm": {"name": "Close-woven", "text": "Bears 12% more", "strong": 1.12},
	"thrift": {"name": "Frugal", "text": "Costs 40% less to keep up", "rent": 0.6},
	"swift": {"name": "Quick to gather", "text": "Fills half again as fast", "fill": 1.5},
	"wide": {"name": "Far-reaching", "text": "Pillars may stand 2 tiles further out", "far": 2.0},
	"deep": {"name": "Deep-rooted", "text": "Pillars bear 40% more", "hold": 1.4},
	"hungry": {"name": "Ravenous", "text": "Bears 22% more, and costs 60% more to keep up", "strong": 1.22, "rent": 1.6},
	"few": {"name": "Few and strong", "text": "One pillar fewer, and bears 15% more", "strong": 1.15, "pillars": -1},
	"many": {"name": "Many-pillared", "text": "One pillar more", "pillars": 1},
	"easy": {"name": "Clearly drawn", "text": "Laid more easily, by 20%, and bears 5% less", "strong": 0.95, "odds": 20},
}
## Where charts come from, from easy to hard. `odds` are for the tiers mortal to heaven.
const WAYS := {
	"pedlar": {"name": "A travelling chart seller", "text": "Comes by our gate now and then, and wants spirit stones", "hard": 1, "odds": [0, 85, 15, 0, 0]},
	"study": {"name": "Our own study", "text": "A formation master with a scripture pavilion works one out in time", "hard": 1, "odds": [0, 70, 30, 0, 0]},
	"friend": {"name": "A friendly sect", "text": "Friends can be asked, once they like us well enough", "hard": 2, "odds": [0, 55, 42, 3, 0]},
	"trip": {"name": "The world outside", "text": "Expeditions sometimes come upon one", "hard": 2, "odds": [0, 55, 38, 7, 0], "chance": 0.04, "scrap": 0.08, "jade": 0.07},
	"captain": {"name": "A fallen captain's sleeve", "text": "Whoever leads a raid may carry one", "hard": 3, "odds": [0, 42, 46, 12, 0], "chance": 0.09, "scrap": 0.16, "jade": 0.14},
	"scraps": {"name": "Scraps put together", "text": "Four scraps make one chart whole", "hard": 3, "odds": [0, 0, 62, 32, 6]},
	"realm": {"name": "The heart of a secret realm", "text": "Those who built the realms knew more than we do", "hard": 4, "odds": [0, 0, 48, 42, 10], "chance": 0.35, "scrap": 0.7, "jade": 0.8, "sand": 0.3},
	"war": {"name": "Another sect's mountain", "text": "Win a war at their gate, and their charts lie open", "hard": 5, "odds": [0, 0, 32, 53, 15], "chance": 1.0, "jade": 1.0, "sand": 0.6},
	"thunder": {"name": "The heavenly tribulation", "text": "Some who live through it have seen how heaven draws", "hard": 5, "odds": [0, 0, 0, 65, 35], "chance": 0.35, "scrap": 1.0, "sand": 0.75},
}
const RARE := {
	"jade": {"name": "Mountain-root jade", "han": "镇山玉髓", "text": "Grows where a mountain holds its breath. It can stand in for any herb or beast core a formation wants."},
	"sand": {"name": "Star sand", "han": "星辰砂", "text": "Falls on nights without wind. Warm for a hundred years."},
}
const SCRAPS := 4
const STUDY := 130.0
const GIFT := 15  ## spirit stones a friend is brought when asked
const ASK := 50  ## how well a sect has to like us

static func fresh(g: Dictionary) -> void:
	if not g.has("charts"): g.charts = {}
	var c: Dictionary = g.charts
	for k: Array in [["known", [_plain()]], ["now", ""], ["offers", []], ["scraps", 0], ["jade", 0], ["sand", 0], ["study", 0.0], ["studied", 0], ["asked", {}], ["ware", {}], ["dry", 0], ["found", 0], ["tries", {}], ["again", true]]:
		if not c.has(k[0]): c[k[0]] = k[1]
	if g.aegis.laid and not c.now: c.now = "plain"
	if not c.has("pool"):
		# Which ones this world holds is settled with the world, and does not touch the dice of the game.
		var dice := RandomNumberGenerator.new()
		dice.seed = hash([g.seed, "charts"])
		c.pool = []
		for t in HOLDS.size():
			var all: Array = KINDS.keys().filter(func(k: String) -> bool: return KINDS[k].tier == t)
			while all.size() > HOLDS[t]: all.remove_at(dice.randi_range(0, all.size() - 1))
			c.pool.append_array(all)

static func _plain() -> Dictionary: return {"kind": "plain", "whole": 1, "quirk": "", "bill": {"res": Aegis.LAY, "herbs": {}, "cores": {}, "jade": 0, "sand": 0}, "drawn": false, "fine": false}

# --- the one that is laid ---

static func of(g: Dictionary, kind: String) -> Dictionary:
	for c: Dictionary in g.charts.known: if c.kind == kind: return c
	return {}

static func now(g: Dictionary) -> Dictionary: return of(g, g.charts.now)

static func tier(c: Dictionary) -> int: return KINDS[c.kind].tier if c else 0

static func does(g: Dictionary, kind: String) -> bool: return g.charts.now == kind

## What its quirk makes of something, or `plain`.
static func quirk(g: Dictionary, what: String, plain: float) -> float:
	var c := now(g)
	return QUIRKS[c.quirk].get(what, plain) if c and c.quirk else plain

static func strength(c: Dictionary) -> float:
	if c.is_empty(): return 1.0
	return STRONG[tier(c)] * WHOLE[c.whole][2] * (QUIRKS[c.quirk].get("strong", 1.0) if c.quirk else 1.0) * (1.1 if c.fine else 1.0)

static func rent(g: Dictionary) -> float: return 0.0 if does(g, "dragon") else RENT[tier(now(g))] * quirk(g, "rent", 1.0)

static func fill(g: Dictionary) -> float: return quirk(g, "fill", 1.0) * (2.0 if does(g, "spring") else 1.0)

# --- finding them ---

static func open(g: Dictionary) -> bool: return g.goal >= Aegis.GOAL

## Which element stands behind an element.
static func _before(el: String) -> String: return Data.GENERATES.find_key(el)

static func _herbs(el: String, power: int) -> String:
	for k: String in Furnace.SIMPLES: if Furnace.SIMPLES[k].el == el and (Furnace.SIMPLES[k].power > 1) == (power > 1): return k
	return ""

## What laying it takes. It grows with the tier, follows the element, and is a little different for every copy.
static func _bill(g: Dictionary, kind: String) -> Dictionary:
	var t: int = KINDS[kind].tier
	var el: String = KINDS[kind].el
	var other: String = _before(el)
	var some := func(v: float) -> int: return maxi(1, roundi(v * Rng.between(g, 0.8, 1.2)))
	var out := {"res": {"spirit": some.call([20, 24, 38, 60, 95][t]), "stone": some.call([30, 40, 50, 70, 90][t])}, "herbs": {}, "cores": {}, "jade": 0, "sand": 0}
	match t:
		1:
			out.herbs[_herbs(el, 1)] = 1
			out.res[Rng.pick(g, ["ore", "hide", "herbs"])] = some.call(8)
		2:
			out.herbs[_herbs(el if Rng.chance(g, 0.6) else other, 3)] = 1
			out.cores[el] = 1
			out.res.ore = some.call(10)
		3:
			out.herbs[_herbs(el, 3)] = Rng.i(g, 1, 2)
			out.cores[el] = Rng.i(g, 1, 2)
			out.cores[other] = 1
			out.res.ore = some.call(16)
			out.jade = 1
		4:
			out.herbs[_herbs(el, 3)] = 2
			out.herbs[_herbs(other, 3)] = 1
			out.cores[el] = Rng.i(g, 2, 3)
			out.cores[other] = Rng.i(g, 1, 2)
			out.res.ore = some.call(24)
			out.jade = 2
			out.sand = Rng.i(g, 1, 2)
	return out

static func copy(g: Dictionary, kind: String) -> Dictionary:
	return {"kind": kind, "whole": Rng.weighted(g, [35.0, 48.0, 17.0]), "quirk": Rng.pick(g, QUIRKS.keys()), "bill": _bill(g, kind), "drawn": false, "fine": false}

## One roll: a formation this world holds, that we neither know nor have in hand. {} when there is none left.
static func _roll(g: Dictionary, way: String, but: Array) -> Dictionary:
	var left: Array = g.charts.pool.filter(func(k: String) -> bool: return of(g, k).is_empty() and k not in but)
	if left.is_empty(): return {}
	var odds: Array = WAYS[way].odds.duplicate()
	for t in odds.size(): if not left.any(func(k: String) -> bool: return KINDS[k].tier == t): odds[t] = 0
	var t := 0
	if odds.max() > 0: t = Rng.weighted(g, odds)
	else:
		# Nothing left of what this place gives: scraps are the better part of it.
		return {}
	return copy(g, Rng.pick(g, left.filter(func(k: String) -> bool: return KINDS[k].tier == t)))

## Charts to choose from, up to three. Returns false when there was nothing new.
static func find(g: Dictionary, way: String) -> bool:
	var picks := []
	for i in 3:
		var c := _roll(g, way, picks.map(func(x: Dictionary) -> String: return x.kind))
		if c: picks.append(c)
	g.charts.dry = 0
	if picks.is_empty() or g.charts.offers.size() >= 3:
		_scrap(g, 2)
		return false
	g.charts.offers.append({"id": g.next_id, "way": way, "picks": picks})
	g.next_id += 1
	g.charts.found += 1
	Sim.say(g, "Formation charts have come to light: %s. We can keep one." % WAYS[way].name.to_lower(), "good")
	return true

static func _scrap(g: Dictionary, n: int) -> void:
	g.charts.scraps += n
	Sim.say(g, "%d scraps of a formation chart go into the drawer." % n if n > 1 else "A scrap of a formation chart goes into the drawer.", "info")

static func give(g: Dictionary, what: String, n := 1) -> void:
	g.charts[what] += n
	Sim.say(g, "%s ×%d. Great formations are made of such things." % [RARE[what].name, n], "good")

## Something has been lived through where charts can be found. Luck owes more to those it has passed over.
static func hook(g: Dictionary, way: String) -> void:
	Essence.hook(g, way)
	Forms.hook(g, way)
	if not open(g): return
	var w: Dictionary = WAYS[way]
	for k: String in RARE: if w.get(k, 0.0) and Rng.chance(g, w[k]): give(g, k)
	if Rng.chance(g, w.chance + 0.015 * mini(10, g.charts.dry) + Fate.sum(g, "find") / 100.0): find(g, way)
	else:
		g.charts.dry += 1
		if Rng.chance(g, w.get("scrap", 0.0)) and _left(g, "scraps"): _scrap(g, 1)

static func offer(g: Dictionary, id: int) -> Dictionary:
	for o: Dictionary in g.charts.offers: if o.id == id: return o
	return {}

## Keeps one of them. The others are gone. With i < 0 all of them are cut up for scraps.
static func take(g: Dictionary, id: int, i: int) -> bool:
	var o := offer(g, id)
	if o.is_empty() or i >= o.picks.size(): return false
	g.charts.offers.erase(o)
	if i < 0:
		_scrap(g, 2)
		return true
	var c: Dictionary = o.picks[i]
	g.charts.known.append(c)
	for x: Dictionary in g.charts.offers.duplicate():
		x.picks = x.picks.filter(func(y: Dictionary) -> bool: return y.kind != c.kind)
		if x.picks.is_empty(): g.charts.offers.erase(x)
	Sim.say(g, "We hold the chart of the %s." % KINDS[c.kind].name, "good")
	return true

static func piece(g: Dictionary) -> bool:
	if g.charts.scraps < SCRAPS or g.charts.offers.size() >= 3 or not _left(g, "scraps"): return false
	g.charts.scraps -= SCRAPS
	return find(g, "scraps")

## Does this way still lead to something new?
static func _left(g: Dictionary, way: String) -> bool:
	return g.charts.pool.any(func(k: String) -> bool: return WAYS[way].odds[KINDS[k].tier] > 0 and of(g, k).is_empty())

static func ask_problem(g: Dictionary, sect: String) -> String:
	var s: Dictionary = g.sects[sect]
	if War.on(g) or Roam.on(g): return "Not while you are away"
	if g.charts.asked.get(sect, 0) < 0: return "They have shown us what they had"
	if s.rel < ASK and not s.ally: return "They do not like us well enough"
	if g.charts.asked.get(sect, 0) > g.time: return "Again in %d days" % ceili((g.charts.asked[sect] - g.time) / float(Data.DAY))
	if g.charts.offers.size() >= 3 or not _left(g, "friend"): return "There is nothing they could show us"
	return "" if g.stock.spirit >= GIFT else "Needs %d spirit stones" % GIFT

static func ask_odds(g: Dictionary, sect: String) -> int: return clampi(int(g.sects[sect].rel) - 10 + 15 * int(g.sects[sect].ally), 20, 90)

static func ask(g: Dictionary, sect: String) -> bool:
	if ask_problem(g, sect): return false
	Market.spend(g, "Formations", GIFT)
	if Rng.chance(g, ask_odds(g, sect) / 100.0) and find(g, "friend"):
		g.charts.asked[sect] = -1
		return true
	g.charts.asked[sect] = g.time + 8 * Data.DAY
	Sects.change(g, sect, -3, "We asked to see their charts")
	Sim.say(g, "The %s pour the tea, praise the weather, and do not mention charts." % Sects.ALL[sect].name, "info")
	return true

static func buy(g: Dictionary) -> bool:
	var w: Dictionary = g.charts.ware
	if w.is_empty() or g.stock.spirit < w.price: return false
	Market.spend(g, "Formations", w.price)
	if w.what == "chart":
		if of(g, w.chart.kind).is_empty(): g.charts.known.append(w.chart)
		Sim.say(g, "We hold the chart of the %s." % KINDS[w.chart.kind].name, "good")
	elif w.what == "herb": Furnace.add(g, w.key)
	elif w.what == "core": Furnace.add_core(g, w.key)
	else: give(g, w.what)
	g.charts.ware = {}
	return true

## What a seller has with them. Word gets around: half the time it is something we have been looking for.
static func _ware(g: Dictionary) -> Dictionary:
	var need := []
	for x: Dictionary in g.charts.known:
		if x.drawn: continue
		for k: String in x.bill.herbs: if g.simples.get(k, 0) < x.bill.herbs[k]: need.append(["herb", k])
		for k: String in x.bill.cores: if g.cores.get(k, 0) < x.bill.cores[k]: need.append(["core", k])
	if need and Rng.chance(g, 0.5):
		var it: Array = Rng.pick(g, need)
		return {"what": it[0], "key": it[1], "price": Rng.i(g, 10, 15) if it[0] == "herb" else Rng.i(g, 14, 20)}
	var v := Rng.f(g)
	if v > 0.94: return {"what": "sand", "price": Rng.i(g, 46, 62)}
	if v > 0.75: return {"what": "jade", "price": Rng.i(g, 16, 24)}
	var one := _roll(g, "pedlar", [])
	return {"what": "chart", "chart": one, "price": Rng.i(g, 24, 36) if tier(one) < 2 else Rng.i(g, 60, 85)} if one else {}

static func ware_name(w: Dictionary) -> Array:
	match w.what:
		"herb": return [Furnace.SIMPLES[w.key].name, Furnace.SIMPLES[w.key].han, Furnace.SIMPLES[w.key].text]
		"core": return [Furnace.core_name(w.key), "", "Still warm. One of our charts asks for it."]
	return [RARE[w.what].name, RARE[w.what].han, RARE[w.what].text]

static func daily(g: Dictionary) -> void:
	if not Aegis.open(g) or not Aegis.home(g): return
	var c: Dictionary = g.charts
	if c.ware and g.time >= c.ware.until: c.ware = {}
	elif c.ware.is_empty() and Rng.chance(g, 0.12):
		var w := _ware(g)
		if w:
			w.until = g.time + 3 * Data.DAY
			c.ware = w
			Sim.say(g, "A chart seller waits at the gate with a long case on their back.", "info")
	var wise: Array = Halls.holders(g, "arraymaster")
	if wise and Halls.has_room(g, "library") and c.offers.size() < 3 and _left(g, "study"):
		c.study += wise.reduce(func(v: float, d: Dictionary) -> float: return v + 4.0 + d.skills.qisense * 0.3, 0.0) * Rng.between(g, 0.6, 1.4)
		if c.study >= study_goal(g):
			c.study = 0.0
			c.studied += 1
			find(g, "study")

static func study_goal(g: Dictionary) -> float: return STUDY * (1.0 + 0.6 * g.charts.studied)

# --- laying one ---

## What laying it takes now: [name, needed, there]. One that has been laid before only wants spirit stones.
static func wants(g: Dictionary, c: Dictionary) -> Array:
	var out := []
	for r: String in c.bill.res: if not c.drawn or r == "spirit": out.append([Data.RES_NAME[r], c.bill.res[r], g.stock[r]])
	if c.drawn: return out
	for k: String in c.bill.herbs: out.append([Furnace.SIMPLES[k].name, c.bill.herbs[k], g.simples.get(k, 0)])
	for k: String in c.bill.cores: out.append([Furnace.core_name(k), c.bill.cores[k], g.cores.get(k, 0)])
	for k: String in RARE: if c.bill[k]: out.append([RARE[k].name, c.bill[k], g.charts[k]])
	return out

## Herbs and cores that are not there. Jade beyond what the formation itself wants can stand in for each of them.
static func gaps(g: Dictionary, c: Dictionary) -> int:
	if c.drawn: return 0
	var n := 0
	for k: String in c.bill.herbs: n += maxi(0, c.bill.herbs[k] - g.simples.get(k, 0))
	for k: String in c.bill.cores: n += maxi(0, c.bill.cores[k] - g.cores.get(k, 0))
	return n

static func missing(g: Dictionary, c: Dictionary) -> bool:
	for r: String in c.bill.res: if (not c.drawn or r == "spirit") and g.stock[r] < c.bill.res[r]: return true
	return not c.drawn and (g.charts.sand < c.bill.sand or g.charts.jade < c.bill.jade + gaps(g, c))

static func lay_problem(g: Dictionary, c: Dictionary) -> String:
	if not Aegis.home(g): return "Not here"
	if not Court.grade(g): return "Needs a great hall"
	if g.enemies or g.raiding: return "Not while we are under attack"
	if g.charts.now == c.kind and g.aegis.laid: return "It is laid"
	if Court.grade(g) < HALL[tier(c)]: return "Needs a great hall of grade %d" % HALL[tier(c)]
	return "Something is still missing" if missing(g, c) else ""

## Who draws it: a formation master, or whoever has the best sense for Qi and half the certainty.
static func hand(g: Dictionary) -> Array:
	var best := {}
	var top := -1.0
	for d: Dictionary in g.disciples:
		if d.downed: continue
		var v: float = d.skills.qisense * (1.0 if d in Halls.holders(g, "arraymaster") else 0.5)
		if v > top:
			top = v
			best = d
	return [best, maxf(0, top)]

static func odds(g: Dictionary, c: Dictionary) -> int:
	if c.drawn or tier(c) == 0: return 100
	return clampi(roundi(92 - RISK[tier(c)] + hand(g)[1] * 1.3 + (QUIRKS[c.quirk].get("odds", 0) if c.quirk else 0) + 12 * g.charts.tries.get(c.kind, 0)), 15, 97)

static func _pay(g: Dictionary, c: Dictionary, part: float) -> void:
	for r: String in c.bill.res: if not c.drawn or r == "spirit": g.stock[r] -= ceili(c.bill.res[r] * part)
	if c.drawn: return
	# The rarest things survive a failure.
	if part >= 1: g.charts.jade -= gaps(g, c)
	for k: String in c.bill.herbs: g.simples[k] = maxi(0, g.simples.get(k, 0) - ceili(c.bill.herbs[k] * part))
	for k: String in c.bill.cores: g.cores[k] = maxi(0, g.cores.get(k, 0) - ceili(c.bill.cores[k] * part))
	if part >= 1: for k: String in RARE: g.charts[k] -= c.bill[k]

## "" when it could not be tried, else "well", "fine" or "failed".
static func lay(g: Dictionary, kind: String) -> String:
	var c := of(g, kind)
	if c.is_empty() or lay_problem(g, c): return ""
	var name: String = KINDS[kind].name
	var who: Dictionary = hand(g)[0]
	if not Rng.chance(g, odds(g, c) / 100.0):
		_pay(g, c, 0.5)
		g.charts.tries[kind] = g.charts.tries.get(kind, 0) + 1
		if who:
			who.hp = maxf(1, who.hp - Person.max_hp(who) * 0.25)
			Person.learn(who, "qisense", 3)
		Sim.say(g, "The last line would not close. Half of what the %s needed is ash, and we know better how not to do it." % name, "bad")
		return "failed"
	_pay(g, c, 1.0)
	var fine: bool = not c.drawn and tier(c) > 0 and Rng.chance(g, 0.12 + hand(g)[1] * 0.004)
	c.fine = c.fine or fine
	c.drawn = true
	if g.aegis.up: Aegis.lower(g)
	g.charts.now = kind
	g.aegis.merge({"laid": true, "power": 0.4, "crack": 0}, true)
	while g.aegis.pillars.size() > Aegis.limit(g): g.aegis.pillars.pop_back()
	if who: Person.learn(who, "qisense", 2 + 3 * tier(c))
	g.fame += 2 * tier(c)
	if tier(c) == 0: Sim.say(g, "The heart of a great formation is set beneath the great hall. Now it needs pillars around the sect.", "good")
	else: Sim.say(g, "The %s lies under the great hall%s." % [name, ", drawn as if in one breath. It bears a tenth more" if fine else ""], "good")
	return "fine" if fine else "well"

# --- in a raid ---

static func _burn(g: Dictionary, e: Dictionary, part: float, el: String) -> void:
	g.fx.append({"pos": Aegis.heart(g), "to": e.pos, "kind": "bolt"})
	Combat._hit_enemy(g, e, e.max_hp * part / Battle.PACE, {}, el)

## What it does by itself while it is up.
static func step(g: Dictionary) -> void:
	if not g.enemies or not Aegis.up(g) or int(g.time) % 20: return
	var hour := int(g.time / Data.HOUR)
	var near := Aegis.near(g)
	if near.is_empty(): return
	match g.charts.now:
		"swords", "void":
			if hour % 2: return
			near.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Aegis.edge(g, a.pos) < Aegis.edge(g, b.pos))
			for e: Dictionary in near.slice(0, 3): _burn(g, e, 0.07, "metal")
		"flame": if hour % 2 == 0: for e: Dictionary in near: _burn(g, e, 0.045, "fire")
		"thunder":
			if hour % 3: return
			near.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.hp > b.hp)
			_burn(g, near[0], 0.16, "fire")

## How much of a blow it feels.
static func soften(g: Dictionary, el: String) -> float:
	if does(g, "wheel") and el in Data.ELS: return 0.67
	var h := Brain.hour(g)
	return 0.5 if does(g, "stars") and (h < 6 or h >= 19) else 1.0
