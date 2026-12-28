class_name Wardens
## The guardian beasts of a mountain 护山灵兽, in four tiers below the four guardians (see Four), who stand above them all. Stone ones can
## be carved. The others come to look at us, each weighing something of its own, and stay if they are content. They are kept with
## spirit stones, grow closer with time, and one of them can be called in a battle at home. Whoever came stays as long as the
## last formation of the sect stands (see Grand).
##
## g.wardens: rng (its own), pool [keys this world holds], kept {key: {bond, since}}, guest {k, until, tried}, called (the battle one came in last)

const LIST := {
	"lion": {"name": "Stone Lions", "han": "石狮", "char": "狮", "tier": 0, "el": "earth", "do": "wall", "gift": ["take", 0.98], "price": {"stone": 40}, "carve": true,
		"text": "A pair of them, one paw on a ball and one on a cub. Someone has to carve the eyes last."},
	"turtle": {"name": "Tablet Turtle", "han": "赑屃", "char": "赑", "tier": 0, "el": "water", "do": "still", "gift": ["take", 0.98], "price": {"stone": 50}, "carve": true,
		"text": "The dragon's son who likes to carry heavy things. Give it a tablet with our name on it, and it will not move again."},
	"hound": {"name": "Heavenly Hound", "han": "天狗", "char": "狗", "tier": 0, "el": "metal", "do": "bite", "gift": ["hit", 1.02], "price": {"meals": 12}, "weighs": "fame",
		"text": "White-headed, and it barks at things nobody else can see. They say it once bit the moon."},
	"deer": {"name": "White Deer", "han": "白鹿", "char": "鹿", "tier": 1, "el": "wood", "do": "mend", "gift": ["heal", 1.1], "price": {"herbs": 20}, "weighs": "virtue",
		"text": "It only walks where people are kind to each other, and it is in no hurry to decide."},
	"bifang": {"name": "Bifang", "han": "毕方", "char": "毕", "tier": 1, "el": "fire", "do": "fire", "gift": ["pills", 3.0], "price": {"wood": 60}, "weighs": "alchemy",
		"text": "A blue crane with red marks and one leg. Where it is seen, something burns that nobody lit."},
	"dangkang": {"name": "Dangkang", "han": "当康", "char": "康", "tier": 1, "el": "earth", "do": "wall", "gift": ["grow", 1.06], "price": {"rice": 40}, "weighs": "farm",
		"text": "A tusked boar that calls out its own name. In the year it is seen, the harvest is good."},
	"xiezhi": {"name": "Xiezhi", "han": "獬豸", "char": "獬", "tier": 2, "el": "metal", "do": "bite", "gift": ["hit", 1.04], "price": {"spirit": 40}, "weighs": "virtue",
		"text": "One horn, and it knows who is lying. It has already looked at each of us once."},
	"fox": {"name": "Nine-tailed Fox", "han": "九尾狐", "char": "狐", "tier": 2, "el": "fire", "do": "haze", "gift": ["take", 0.96], "price": {"spirit": 35, "meals": 20}, "weighs": "fame",
		"text": "It sat by the gate as a traveller for three days before anyone counted the shadows behind it."},
	"baize": {"name": "Baize", "han": "白泽", "char": "泽", "tier": 2, "el": "wood", "do": "mend", "gift": ["know", 15.0], "price": {"spirit": 45}, "weighs": "insight",
		"text": "It can speak, and knows the name of everything that has ever frightened anyone. It asks questions first."},
	"kui": {"name": "Kui Ox", "han": "夔牛", "char": "夔", "tier": 3, "el": "water", "do": "thunder", "gift": ["hit", 1.06], "price": {"spirit": 90, "ore": 30}, "weighs": "combat",
		"text": "Grey, without horns, on a single leg. When it walks into the sea there is wind and rain, and its voice is thunder."},
	"kunpeng": {"name": "Kunpeng", "han": "鲲鹏", "char": "鹏", "tier": 3, "el": "water", "do": "haze", "gift": ["take", 0.94], "price": {"spirit": 120}, "weighs": "qisense",
		"text": "Yesterday it was a fish in the northern dark. This morning its wing lies over half the valley, and it is not even stretched."},
	"taotie": {"name": "Taotie", "han": "饕餮", "char": "饕", "tier": 3, "el": "earth", "do": "feast", "gift": ["hit", 1.08], "price": {"meals": 60, "rice": 60, "spirit": 40}, "weighs": "sin",
		"text": "A mouth with a beast somewhere behind it. It has eaten nearly everything once, and remembers what was good."},
}
const TIERS := ["Mortal tier", "Yellow tier", "Profound tier", "Earth tier", "Heaven tier"]
const HOLDS := [2, 2, 2, 2]  ## how many of each tier one world holds
const GOAL := [5, 6, 9, 13]
const ODDS := [70, 55, 40, 26]  ## percent that it stays, before what it weighs
const MIGHT := [0.3, 0.45, 0.65, 0.85]  ## against one of the four guardians
const COMES := 0.07  ## each day, while none of them is here
const STAYS := 4  ## days
const DAYS := 5  ## between two feedings
const DO := {
	"wall": ["Everyone gets a shell of light that takes blows for them", "blows on us grow weaker"],
	"bite": ["It goes for their strongest", "the formation strikes harder"],
	"still": ["None of them can move for a while", "now and then one of them is held fast"],
	"mend": ["Everyone gets back part of their health", "everyone in it slowly heals"],
	"fire": ["Fire falls on all of them", "all of them burn"],
	"haze": ["Half of them lose their way for a while", "now and then one of them loses their way"],
	"thunder": ["Thunder strikes their three strongest, and stuns them", "the formation strikes harder"],
	"feast": ["It takes a bite out of all of them, and we grow stronger by it", "it eats of them, and feeds us"],
}
const GIFT := {"take": "At home everyone takes %d%% less damage", "hit": "At home everyone hits %d%% harder", "heal": "Wounds close %d%% faster", "pills": "Pills succeed %d%% more often",
	"grow": "Everything planted grows %d%% faster", "know": "Our scouts are %d%% surer of what they saw"}
const WEIGHS := {"fame": "It weighs how well we are known", "virtue": "It weighs how good we have been", "sin": "It weighs how bad we have been", "alchemy": "It weighs our best pill maker", "farm": "It weighs our best gardener",
	"insight": "It weighs what we have understood", "combat": "It weighs our best fighter", "qisense": "It weighs our best sense for Qi"}

static func fresh(g: Dictionary) -> void:
	if g.has("wardens"): return
	g.wardens = {"rng": hash([g.seed, "wardens"]) & 0xffffffff, "pool": [], "kept": {}, "guest": {}, "called": -1}
	for t in HOLDS.size():
		var all: Array = LIST.keys().filter(func(k: String) -> bool: return LIST[k].tier == t)
		# There is always one that only needs a chisel.
		if t == 0: all.erase("lion")
		var has: Array = ["lion"] if t == 0 else []
		while has.size() < HOLDS[t] and all: has.append(all.pop_at(Rng.i(g.wardens, 0, all.size() - 1)))
		g.wardens.pool.append_array(has)

static func has(g: Dictionary, k: String) -> bool: return g.wardens.kept.has(k)

## A mountain has room for one, and for one more with every grade of the great hall.
static func most(g: Dictionary) -> int: return 1 + Court.grade(g)

static func price(k: String) -> String:
	return ", ".join(LIST[k].price.keys().map(func(r: String) -> String: return "%d %s" % [LIST[k].price[r], Data.RES_NAME[r].to_lower()]))

static func _best(g: Dictionary, skill: String) -> float: return g.disciples.reduce(func(v: float, d: Dictionary) -> float: return maxf(v, d.skills.get(skill, 0.0)), 0.0)

## What it finds when it looks at us, in percent added to its patience.
static func weigh(g: Dictionary, k: String) -> float:
	match LIST[k].get("weighs", ""):
		"fame": return minf(25, g.fame * 0.12)
		"virtue": return clampf(g.virtue * 0.35, -30, 30)
		"sin": return clampf(-g.virtue * 0.35, -20, 30)
		"insight": return minf(25, g.disciples.reduce(func(v: float, d: Dictionary) -> float: return v + d.insight, 0.0) / maxi(1, g.disciples.size()) * 0.4)
		"": return 0.0
	return minf(28, _best(g, LIST[k].weighs) * 1.8)

static func odds(g: Dictionary, k: String) -> int:
	return 100 if LIST[k].get("carve", false) else clampi(roundi(ODDS[LIST[k].tier] + weigh(g, k)), 5, 95)

static func here(g: Dictionary, k: String) -> bool: return LIST[k].get("carve", false) and g.goal >= GOAL[LIST[k].tier] or g.wardens.guest.get("k", "") == k

static func problem(g: Dictionary, k: String) -> String:
	if has(g, k): return "It lives here"
	if k not in g.wardens.pool: return "Nobody has seen one in this world"
	if not here(g, k): return "It is not here"
	if War.on(g) or Roam.on(g): return "Not while you are away"
	if g.wardens.kept.size() >= most(g): return "The mountain has no room for another. A greater hall makes room"
	if not LIST[k].get("carve", false) and g.wardens.guest.tried == int(g.time / Data.DAY): return "Not again today"
	for r: String in LIST[k].price: if g.stock.get(r, 0) < LIST[k].price[r]: return "Needs %s" % price(k)
	return ""

## We put down what it likes, and wait. True when it stays.
static func offer(g: Dictionary, k: String) -> bool:
	if problem(g, k): return false
	var x: Dictionary = LIST[k]
	for r: String in x.price: g.stock[r] -= x.price[r]
	if not Rng.chance(g.wardens, odds(g, k) / 100.0):
		g.wardens.guest.tried = int(g.time / Data.DAY)
		Sim.say(g, "The %s took what we had put down, looked at us, and did not come closer." % x.name, "info")
		return false
	g.wardens.kept[k] = {"bond": 40.0, "since": g.time}
	if g.wardens.guest.get("k", "") == k: g.wardens.guest = {}
	g.fame += 2 + 2 * x.tier
	Sim.say(g, "The %s guards our mountain now." % x.name, "good")
	for d: Dictionary in g.disciples: Person.feel(g, d, "A guardian looks after us", 2 + x.tier, 3)
	g.fx.append({"kind": "ascend", "pos": Aegis.heart(g)})
	return true

static func release(g: Dictionary, k: String) -> void:
	if g.wardens.kept.erase(k): Sim.say(g, "The %s has left the mountain. Nobody saw it go." % LIST[k].name, "info")

## Spirit stones every five days.
static func food(k: String) -> int: return 0 if LIST[k].get("carve", false) else 1 + 2 * LIST[k].tier

static func daily(g: Dictionary) -> void:
	if War.on(g) or Roam.on(g): return
	var w: Dictionary = g.wardens
	for k: String in w.kept.keys():
		var x: Dictionary = w.kept[k]
		if int((g.time - x.since) / Data.DAY) % DAYS == DAYS - 1 and food(k):
			if g.stock.spirit >= food(k): Market.spend(g, "Guardians", food(k))
			else: x.bond -= 16
		x.bond = minf(100, x.bond + 1)
		if x.bond <= 0: release(g, k)
	if w.guest and g.time >= w.guest.until: w.guest = {}
	if w.guest or not Rng.chance(w, COMES): return
	var out: Array = w.pool.filter(func(k: String) -> bool: return not has(g, k) and not LIST[k].get("carve", false) and g.goal >= GOAL[LIST[k].tier] and (k != "taotie" or g.virtue < 20))
	if out.is_empty(): return
	var k: String = out[Rng.weighted(w, out.map(func(o: String) -> int: return [5, 4, 2, 1][LIST[o].tier]))]
	w.guest = {"k": k, "until": g.time + STAYS * Data.DAY, "tried": -1}
	Sim.say(g, "Something is watching our gate: a %s. It may stay, if it likes us." % LIST[k].name, "good")

# --- what they give ---

## Everything they do for one thing, as a factor. `know` and `pills` are added instead.
static func gift(g: Dictionary, what: String) -> float:
	var sum := what in ["know", "pills"]
	var v := 0.0 if sum else 1.0
	if not g.has("wardens") or g.wardens.kept.is_empty() or War.on(g) or Roam.here(g): return v
	for k: String in g.wardens.kept:
		if LIST[k].gift[0] != what: continue
		if sum: v += LIST[k].gift[1]
		else: v *= LIST[k].gift[1]
	return v

static func gift_text(k: String) -> String:
	var x: Array = LIST[k].gift
	return GIFT[x[0]] % (int(x[1]) if x[0] in ["know", "pills"] else roundi(absf(x[1] - 1.0) * 100))

## How strong its help is, against one of the four guardians.
static func might(g: Dictionary, k: String) -> float: return MIGHT[LIST[k].tier] * (0.6 + g.wardens.kept[k].bond * 0.004)

# --- the call ---

static func call_problem(g: Dictionary, k: String) -> String:
	if not has(g, k): return "It does not live here"
	if War.on(g) or Roam.here(g): return "It does not leave the mountain"
	if not Battle.on(g): return "Only in battle"
	if g.wardens.called == int(g.battle.get("start", -2)): return "One of them has come already"
	return ""

static func call_down(g: Dictionary, k: String) -> bool:
	if call_problem(g, k): return false
	g.wardens.called = int(g.battle.start)
	var x: Dictionary = LIST[k]
	var p := might(g, k)
	g.battle.came.append({"do": x.do, "p": p, "name": x.name})
	g.wardens.kept[k].bond = minf(100, g.wardens.kept[k].bond + 4)
	g.fx.append({"kind": "warden", "k": k, "pos": Aegis.heart(g) if x.do in ["wall", "mend"] else Battle._middle(g.enemies)})
	Sim.say(g, "The %s comes down over the mountain. %s." % [x.name, DO[x.do][0]], "good")
	Battle._mark(g, "The %s came" % x.name)
	var ours: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed)
	var by_hp: Array = g.enemies.duplicate()
	by_hp.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.hp > b.hp)
	match x.do:
		"wall": for d: Dictionary in ours: d.ward = maxf(d.ward, Person.max_hp(d) * 0.45 * p)
		"mend": for d: Dictionary in ours: d.hp = minf(Person.max_hp(d), d.hp + Person.max_hp(d) * 0.5 * p)
		"still": for e: Dictionary in g.enemies: e.still = g.time + int(45 * p)
		"bite": Combat._hit_enemy(g, by_hp[0], by_hp[0].hp * 0.5 * p / Battle.PACE, {})
		"fire": for e: Dictionary in by_hp: if g.enemies.has(e): Combat._hit_enemy(g, e, e.max_hp * 0.2 * p / Battle.PACE, {})
		"haze": for i in by_hp.size(): if i % 2 and not by_hp[i].get("captain", false): by_hp[i].astray = g.time + int(70 * p)
		"thunder":
			for e: Dictionary in by_hp.slice(0, 3):
				e.cool = maxi(0, e.cool) + 24
				if g.enemies.has(e): Combat._hit_enemy(g, e, e.max_hp * 0.3 * p / Battle.PACE, {})
		"feast":
			for e: Dictionary in by_hp: if g.enemies.has(e): Combat._hit_enemy(g, e, e.max_hp * 0.12 * p / Battle.PACE, {})
			for d: Dictionary in ours: d.hp = minf(Person.max_hp(d), d.hp + Person.max_hp(d) * 0.2 * p)
	return true

## Left to themselves they call the strongest, once it goes badly.
static func lead(g: Dictionary, ours: Array) -> void:
	if ours.is_empty() or g.wardens.kept.is_empty(): return
	var well: float = ours.reduce(func(v: float, d: Dictionary) -> float: return v + d.hp / Person.max_hp(d), 0.0) / ours.size()
	if well > 0.65: return
	var all: Array = g.wardens.kept.keys()
	all.sort_custom(func(a: String, b: String) -> bool: return might(g, a) > might(g, b))
	for k: String in all: if call_down(g, k): return
