class_name Furnace
## The pill furnace 丹炉 and the forge 器炉, worked by hand. Orders in Stores still fill themselves; this is for what
## orders cannot make: better grades, recipes nobody has written down, and blades with a beast's core in them.
## One firing is a handful of breaths. Each breath the work wants a certain heat, the fire leans one way or the other,
## and somebody has to decide what to do about it.

## What can go into a pill besides common herbs. heat: how hot it makes the work want to be. power: how much it gives.
const SIMPLES := {
	"vine": {"name": "Greenthread", "han": "青丝藤", "el": "wood", "heat": -1, "power": 1, "text": "Grows a hand's length while you look away."},
	"ginseng": {"name": "Old Man Root", "han": "千年参", "el": "wood", "heat": 0, "power": 3, "text": "Has a face. Do not let it see the knife."},
	"lotus": {"name": "Ember Lotus", "han": "赤焰莲", "el": "fire", "air": "hot", "heat": 2, "power": 1, "text": "Opens at noon, and singes the bees."},
	"crow": {"name": "Suncrow Berry", "han": "金乌果", "el": "fire", "air": "hot", "heat": 1, "power": 3, "text": "Ripens on the one branch that never has a shadow."},
	"yam": {"name": "Yellow Essence", "han": "黄精", "el": "earth", "heat": 0, "power": 1, "text": "Plain, sweet and patient."},
	"marrow": {"name": "Stone Marrow", "han": "石髓", "el": "earth", "heat": -1, "power": 3, "text": "Drips from a cave roof once in sixty years."},
	"frond": {"name": "Silver Frond", "han": "银叶草", "el": "metal", "heat": 1, "power": 1, "text": "Rings faintly in the wind."},
	"swordgrass": {"name": "Swordheart Grass", "han": "剑心草", "el": "metal", "heat": 1, "power": 3, "text": "Grows only where a blade has been buried."},
	"orchid": {"name": "Frost Orchid", "han": "寒霜兰", "el": "water", "air": "cold", "heat": -2, "power": 1, "text": "Wilts if you breathe on it kindly."},
	"dew": {"name": "Moon Dew", "han": "月华露", "el": "water", "air": "cold", "heat": -1, "power": 3, "text": "Gathered before the cock crows, or not at all."},
}
## Pills nobody sells. Two herbs of one element always wash the marrow; what any other pair makes differs from valley to valley.
const ELIXIRS := {
	"root": {"name": "Marrow-washing pill", "han": "洗髓丹", "does": "%s root +%d", "by": 8.0},
	"age": {"name": "Long Spring pill", "han": "长春丹", "does": "%d years younger", "by": 5.0},
	"bone": {"name": "Iron Bone pill", "han": "铁骨丹", "does": "Bone +%d", "by": 1.0},
	"wit": {"name": "Opened Window pill", "han": "启慧丹", "does": "Wit +%d", "by": 1.0},
	"sense": {"name": "Gathered Mind pill", "han": "凝神丹", "does": "Sense +%d", "by": 1.0},
	"grace": {"name": "Unfading Face pill", "han": "驻颜丹", "does": "Grace +%d", "by": 1.0},
	"sorrow": {"name": "Forget-sorrow pill", "han": "忘忧丹", "does": "Bad memories fade, inner demon -%d", "by": 25.0},
	"clear": {"name": "Clear Vein pill", "han": "清毒丹", "does": "Pill poison -%d", "by": 40.0},
	"sea": {"name": "Sea of Qi pill", "han": "聚元丹", "does": "%d%% of a stage of Qi at once", "by": 30.0},
	"truth": {"name": "Asking the Way pill", "han": "悟道丹", "does": "Insight +%d", "by": 20.0},
	"slag": {"name": "Black slag", "han": "丹渣", "does": "Good for nothing", "by": 0.0},
}
const MIXED := ["age", "bone", "wit", "sense", "grace", "sorrow", "clear", "sea", "truth", "slag"]
const STRONG := [0.7, 1.0, 1.3, 1.7, 2.2]  ## what a pill does, by grade; the last is one that lightning has struck and spared
const POISON := [16, 11, 7, 3, 0]
const FINER := [1.0, 1.15, 1.3, 1.5, 1.8]  ## the same for the pills everyone knows

## Fires that were burning before there were people. One can be lit at a time.
const FLAMES := {
	"plain": {"name": "Charcoal and bellows", "han": "凡火", "el": "", "does": "An honest fire"},
	"wood": {"name": "Green Hollow Flame", "han": "青木灵焰", "el": "wood", "does": "The work ripens a fifth faster"},
	"fire": {"name": "Noon Crow Flame", "han": "金乌真火", "el": "fire", "does": "Heat follows your hand: the fire hardly leans by itself"},
	"earth": {"name": "The Patient Coal", "han": "厚土炭心", "el": "earth", "does": "The work forgives a third more error"},
	"metal": {"name": "White Edge Flame", "han": "庚金白焰", "el": "metal", "does": "Gear from the forge comes out most of a tier better"},
	"water": {"name": "The Cold Lamp", "han": "幽冥冷火", "el": "water", "does": "Half the dross, and no pill poison in what it makes"},
}
## What a beast's core does in a blade or a robe, for a mortal tool. It grows with the tier like everything else.
const CORES := {"wood": {"health": 0.05}, "fire": {"attack": 0.05}, "earth": {"armor": 0.025}, "metal": {"attack": 0.025, "armor": 0.012}, "water": {"qi": 4.0}}
const MOVES := {"cool": ["Vent it", -3.0], "bank": ["Bank it", -1.5], "hold": ["Hold it steady", 0.0], "feed": ["Feed it", 1.5], "fan": ["Fan it", 3.0]}
const ORDER := ["cool", "bank", "hold", "feed", "fan"]
const BREATHS := 8
const WIDE := 1.35  ## how far from the right heat still counts
const COLD := 6.0
const HOT := 26.0
const REST := 12  ## hours before the same fire can be worked by hand again
const LEAST := 30  ## the quality below which there is nothing in the pot
const GRADE_AT := [30, 50, 70, 90]

static func fresh(g: Dictionary) -> void:
	for k: Array in [["simples", {}], ["cores", {}], ["star", 0], ["flames", ["plain"]], ["flame", "plain"], ["book", {}], ["elixirs", []], ["finer", {}], ["hearth", {}], ["peddler", {}], ["struck", 0]]:
		if not g.has(k[0]): g[k[0]] = k[1]

# --- what there is to work with ---

static func add(g: Dictionary, k: String, n := 1) -> void:
	g.simples[k] = g.simples.get(k, 0) + n

static func add_core(g: Dictionary, el: String, n := 1) -> void:
	g.cores[el] = g.cores.get(el, 0) + n

## A rare herb from somewhere. rare: how likely it is one of the great ones.
## `air`: how warm it is where it grows. The herbs of frost come up only in the cold, those of fire only in the heat.
static func herb(g: Dictionary, rare: float, air := INF) -> String:
	var great := Rng.chance(g, rare)
	var pool: Array = SIMPLES.keys().filter(func(x: String) -> bool: return (SIMPLES[x].power == 3) == great)
	if air != INF:
		var sort := "cold" if air < COLD else ("hot" if air > HOT else "")
		var own: Array = pool.filter(func(x: String) -> bool: return sort != "" and SIMPLES[x].get("air", "") == sort)
		pool = pool.filter(func(x: String) -> bool: return not SIMPLES[x].has("air")) + own + own
	return Rng.pick(g, pool)

static func gather(g: Dictionary, rare: float, air := INF) -> String:
	var k := herb(g, rare, air)
	add(g, k)
	return k

static func daily(g: Dictionary) -> void:
	for d: Dictionary in Person.everyone(g):
		var t: float = d.get("toxin", 0.0)
		if t <= 0: continue
		d.toxin = maxf(0, t - clampf(5.0 + Stats.edge(d, "bone") * 0.25, 3, 9) - Person.sum(d, "pure"))
		if d.toxin > 65 and g.disciples.has(d) and Rng.chance(g, 0.35):
			d.hp = maxf(5, d.hp - Person.max_hp(d) * 0.3)
			Person.feel(g, d, "Pill poison", -10, 2)
			Sim.say(g, "%s has black lips this morning. That is pill poison, and only time or a Clear Vein pill helps." % d.name, "bad", d.id)
	if g.peddler and g.time >= g.peddler.until: g.peddler = {}
	if g.goal >= 5 and g.peddler.is_empty() and Rng.chance(g, 0.4):
		var rare := Rng.chance(g, 0.3)
		var what := herb(g, 1.0 if rare else 0.0)
		g.peddler = {"what": what, "price": Rng.i(g, 9, 13) if rare else Rng.i(g, 2, 4), "n": 1 if rare else 3, "until": g.time + 2 * Data.DAY}
		Sim.say(g, "A herb seller has put a basket down at the gate: %s." % SIMPLES[what].name, "info")

static func buy(g: Dictionary) -> bool:
	if g.peddler.is_empty() or g.stock.spirit < g.peddler.price: return false
	Market.spend(g, "Rare herbs", g.peddler.price)
	add(g, g.peddler.what)
	g.peddler.n -= 1
	if g.peddler.n <= 0: g.peddler = {}
	return true

# --- pills everyone knows, by grade ---

## g.finer holds the grades above low of the pills in the cupboard, best last. The count itself stays in g.pills.
static func _trim(g: Dictionary, p: String) -> Array:
	var all: Array = g.finer.get(p, [])
	while all.size() > g.pills[p]: all.pop_front()
	return all

static func store(g: Dictionary, p: String, n: int, grade: int) -> void:
	_trim(g, p)
	g.pills[p] += n
	if grade < 1: return
	if not g.finer.has(p): g.finer[p] = []
	for i in n: g.finer[p].append(grade)
	g.finer[p].sort()

## How good the best one in the cupboard is.
static func best(g: Dictionary, p: String) -> int:
	var all := _trim(g, p)
	return all[-1] if all else 0

## Someone takes one. Returns how much more it does than a plain one.
static func swallow(g: Dictionary, d: Dictionary, p: String) -> float:
	var grade := best(g, p)
	if grade: g.finer[p].pop_back()
	g.pills[p] -= 1
	d.toxin = minf(100, d.get("toxin", 0.0) + [5, 4, 2, 1, 0][grade])
	return FINER[grade]

## Whether they would rather not have another one just now.
static func wary(d: Dictionary) -> bool:
	return d.get("toxin", 0.0) >= 40

# --- recipes ---

static func pair(a: String, b: String) -> String:
	return "+".join([a, b] if Data.ELS.find(a) <= Data.ELS.find(b) else [b, a])

## What two elements make in this valley.
static func makes(g: Dictionary, key: String) -> String:
	var two := key.split("+")
	if two[0] == two[1]: return "root"
	var all := MIXED.duplicate()
	var r := RandomNumberGenerator.new()
	r.seed = hash("furnace %d" % int(g.seed))
	for i in range(all.size() - 1, 0, -1):
		var j := r.randi_range(0, i)
		var x: String = all[i]
		all[i] = all[j]
		all[j] = x
	var keys := []
	for i in Data.ELS.size(): for j in range(i + 1, Data.ELS.size()): keys.append(pair(Data.ELS[i], Data.ELS[j]))
	return all[keys.find(key)]

static func pair_of(mix: Array) -> String:
	return pair(SIMPLES[mix[0]].el, SIMPLES[mix[1]].el) if mix.size() >= 2 else ""

static func does(k: String, el: String, grade: int) -> String:
	var v := maxi(1, roundi(ELIXIRS[k].by * STRONG[grade]))
	if k == "slag": return ELIXIRS.slag.does
	return ELIXIRS[k].does % ([Data.EL_NAME[el], v] if k == "root" else v)

## A practised nose has an idea before the fire is lit.
static func hunch(g: Dictionary, d: Dictionary, key: String) -> String:
	if g.book.has(key): return ""
	if d.skills.alchemy + Stats.edge(d, "wit") < 9: return "Nobody has tried this"
	return {"root": "It smells of rain on bare rock: something in the marrow", "age": "It smells of a year long gone", "bone": "The body will feel this one", "sorrow": "The heart will feel this one", "clear": "The body will feel this one", "sea": "The Qi will feel this one",
		"slag": "It smells of nothing at all, which is a bad sign"}.get(makes(g, key), "The mind will feel this one" if makes(g, key) != "grace" else "It smells of plum blossom")

static func grade_text(grade: int) -> String:
	return "lightning-marked" if grade == 4 else "%s grade" % Data.GRADES[grade][0]

static func stamp(grade: int) -> String:
	return "丹纹" if grade == 4 else Data.GRADES[grade][1]

static func resist(d: Dictionary, k: String) -> int:
	return d.get("eaten", {}).get(k, 0)

## Gives a pill of our own making to someone. The second of a kind does less than the first, and the third less again.
static func give(g: Dictionary, d: Dictionary, e: Dictionary) -> String:
	if not g.elixirs.has(e) or d.is_empty(): return ""
	g.elixirs.erase(e)
	var had := resist(d, e.kind)
	var m: float = STRONG[e.grade] / (1.0 + had)
	if not d.has("eaten"): d.eaten = {}
	d.eaten[e.kind] = had + 1
	var n := Lives.short(d)
	var v: float = ELIXIRS[e.kind].by * m
	if e.kind != "clear": d.toxin = minf(100, d.get("toxin", 0.0) + (0 if e.get("pure", false) else POISON[e.grade]))
	var out := ""
	match e.kind:
		"root":
			var was: int = d.roots[e.el]
			d.roots[e.el] = mini(100, was + maxi(1, roundi(v)))
			out = "%s spent the night in the bath house, and the water had to be changed four times. %s root %d, now %d." % [n, Data.EL_NAME[e.el], was, d.roots[e.el]]
		"age":
			var years := mini(maxi(1, roundi(v)), maxi(0, Lives.age(g, d) - 20))
			d.born += years * Data.YEAR
			out = "%s looks %d years younger, and is asked for proof at the gate." % [n, years] if years else "%s is young already. It tasted of peaches." % n
		"bone", "wit", "sense", "grace":
			# Bodies change in whole steps or not at all.
			var up := floori(m) + (1 if Rng.chance(g, m - floori(m)) else 0)
			d.six[e.kind] = d.six.get(e.kind, 10) + up
			out = "%s: %s +%d." % [n, Stats.SIX[e.kind].name, up] if up else "%s waited all evening for something to happen." % n
		"sorrow":
			d.demon = maxf(0, d.demon - v)
			d.moodlets = d.moodlets.filter(func(x: Dictionary) -> bool: return x.val >= 0)
			Person.feel(g, d, "Forgot something heavy", 10, 4)
			out = "%s woke up humming, and cannot say what the matter was." % n
		"clear":
			d.toxin = maxf(0, d.get("toxin", 0.0) - v)
			out = "%s was sick twice, and feels wonderful." % n
		"sea":
			Cultivation.gain(g, d, Cultivation.need(d) * v / 100.0)
			out = "The windows of %s's room rattled until morning." % n
		"truth":
			d.insight = minf(100, d.insight + v)
			out = "%s stared at a teacup for two hours and then said: oh." % n
	Arts.tally(g, d)
	d.hp = minf(d.hp, Person.max_hp(d))
	Lives.loyalty(g, d, 3 + e.grade, "The master gave me %s" % e.name)
	Sim.say(g, out, "good", d.id)
	return out

static func name_recipe(g: Dictionary, key: String, name: String) -> void:
	name = name.strip_edges().left(24)
	if name == "" or not g.book.has(key): return
	for e: Dictionary in g.elixirs: if e.get("key", "") == key: e.name = name
	g.book[key].name = name

# --- lighting it ---

static func masters(g: Dictionary, gear := false) -> Array:
	var skill := "craft" if gear else "alchemy"
	var out: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed and d.hp > Person.max_hp(d) * 0.4)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.skills[skill] > b.skills[skill])
	return out

static func room_for(gear_slot: String) -> String:
	return Data.CRAFT[Arms.family(gear_slot)].room if gear_slot else "alchemy"

static func cost(p: Dictionary) -> Dictionary:
	match p.kind:
		"pill": return Data.PILLS[p.what].cost
		"try": return {"herbs": 6}
	return {"ore": 5, "wood": 4, "spirit": 2} if p.what == "weapon" else {"hide": 4, "wood": 4, "spirit": 2}

## p: {kind pill/try/gear, what, who, mix [herbs], shape, core, star}
static func problem(g: Dictionary, p: Dictionary) -> String:
	var gear: bool = p.kind == "gear"
	var need := room_for(p.what if gear else "")
	if not g.rooms.any(func(r: Dictionary) -> bool: return r.type == need and r.done): return "Build %s first" % Data.a_room(need)
	if g.event or War.on(g): return "Not now"
	if g.enemies: return "The valley is under attack"
	var ready: int = g.hearth.get("gear" if gear else "pill", 0)
	if ready > g.time: return "The stones are still hot. %d hours more" % ceili((ready - g.time) / float(Data.HOUR))
	var d := Person.find(g, p.get("who", -1))
	if d.is_empty() or d.downed: return "Choose who tends the fire"
	if p.kind == "try" and p.mix.size() < 2: return "Choose two herbs at least"
	if p.mix.size() > 3: return "Three herbs at most"
	for k: String in p.mix: if g.simples.get(k, 0) < p.mix.count(k): return "Not enough %s" % SIMPLES[k].name
	if p.get("core", "") and g.cores.get(p.core, 0) < 1: return "No such core in the stores"
	if p.get("star", 0) > g.star: return "Not enough star iron"
	if not Sim.can_afford(g, cost(p)): return "Not enough in the stores"
	return ""

static func skill_of(g: Dictionary) -> float:
	var d := Person.any(g, g.work.who)
	return d.skills["craft" if g.work.kind == "gear" else "alchemy"] if d else 0.0

static func light(g: Dictionary, p: Dictionary) -> bool:
	if problem(g, p): return false
	Sim.pay(g, cost(p))
	for k: String in p.mix: g.simples[k] -= 1
	if p.get("core", ""): g.cores[p.core] -= 1
	g.star -= p.get("star", 0)
	g.hearth["gear" if p.kind == "gear" else "pill"] = g.time + REST * Data.HOUR
	var lean := 0.0
	var power := 0.0
	for k: String in p.mix:
		lean += SIMPLES[k].heat * 0.6
		power += SIMPLES[k].power
	if p.kind == "gear": lean = {"wood": -0.6, "fire": 1.2, "earth": 0.0, "metal": 0.8, "water": -1.2}.get(p.get("core", ""), 0.5)
	g.work = p.duplicate(true)
	g.work.merge({"flame": g.flame, "heat": 3.5, "base": clampf(5.0 + lean, 3.0, 7.0), "power": power, "essence": 0.0, "dross": 0.0, "crack": 0.0, "breath": 0, "stage": "fire", "said": "The fire takes. The lid settles.", "last": "", "path": [], "won": {}}, true)
	# What the work will want, breath by breath, was settled when the herbs went in.
	var at: float = g.work.base
	for i in BREATHS + 1:
		g.work.path.append(at)
		at = clampf(at + Rng.pick(g, [-2.0, -1.2, 0.0, 1.2, 2.0]), 1.6, 8.6)
	_lean(g)
	g.event = {"id": "work"}
	# A thing we have made before is left to the one who makes it. Only the lightning still asks.
	if Karma.on(g) and not g.karma.tend:
		act(g, "auto")
		if g.work.stage == "done": act(g, "take")
	return true

static func lit(g: Dictionary) -> bool:
	return g.event.get("id", "") == "work"

## Which way the fire will go by itself during the next breath.
static func _lean(g: Dictionary) -> void:
	g.work.lean = Rng.pick(g, [-2.0, -1.0, 0.0, 1.0, 2.0]) * (0.25 if g.work.flame == "fire" else 1.0)

## What a good eye makes of it.
static func sign(g: Dictionary) -> String:
	var v: float = g.work.lean
	if sharp(g): return "It will run %.1f %s" % [absf(v), "hotter" if v > 0 else "cooler"] if absf(v) > 0.1 else "It will keep to its place"
	return "The flame licks upward. It means to run hot" if v > 0.6 else ("The flame draws in. It means to sink" if v < -0.6 else "The flame stands straight")

## Whether whoever tends it can tell how much, and not only which way.
static func sharp(g: Dictionary) -> bool:
	var d := Person.any(g, g.work.who)
	return not d.is_empty() and skill_of(g) + Stats.edge(d, "sense") >= 9

static func want(g: Dictionary) -> float:
	return g.work.path[g.work.breath]

static func wide(g: Dictionary) -> float:
	return WIDE * (1.33 if g.work.flame == "earth" else 1.0) * (1.0 - 0.1 * maxi(0, g.work.breath - 4))

static func quality(g: Dictionary) -> int:
	return clampi(roundi(g.work.essence - g.work.dross * 0.6), 0, 100)

static func grade_at(q: int) -> int:
	return GRADE_AT.filter(func(x: int) -> bool: return q >= x).size() - 1

static func can_open(g: Dictionary) -> bool:
	return g.work.stage == "fire" and g.work.breath >= 3

## [key, label, what it does]
static func options(g: Dictionary) -> Array:
	var w: Dictionary = g.work
	match w.stage:
		"done": return [["take", "Bank the fire", "And wash your face"]]
		"storm": return [["strike", "Let it strike", "%d%%: the pill keeps the mark of the lightning. Otherwise it is lost, and %s is hurt" % [storm_odds(g), Lives.short(Person.any(g, w.who))]], ["shelter", "Throw a coat over the furnace", "The storm passes. The pill is a grade lower"]]
	var out: Array = ORDER.map(func(k: String) -> Array: return [k, MOVES[k][0], "Heat %+.1f" % MOVES[k][1] if MOVES[k][1] else "Let the fire do what it means to"])
	if can_open(g): out.append(["open", "Open the lid", _so_far(g)])
	out.append(["auto", "Leave it to %s" % Lives.short(Person.any(g, w.who)), "They see it through by themselves"])
	return out

static func _so_far(g: Dictionary) -> String:
	var q := quality(g)
	return "Nothing has formed yet" if q < LEAST else "As it is now: %s" % grade_text(grade_at(q))

static func view(g: Dictionary) -> Dictionary:
	return {"title": title(g), "text": g.work.said, "options": options(g).map(func(o: Array) -> Array: return [o[1], o[2], true])}

static func title(g: Dictionary) -> String:
	var w: Dictionary = g.work
	match w.kind:
		"pill": return Data.PILLS[w.what].name
		"try": return g.book[pair_of(w.mix)].name if g.book.has(pair_of(w.mix)) else "Something new"
	return shape_name(w.what, w.shape)

static func shape_name(slot: String, shape: String) -> String:
	var n: String = Data.GEAR[slot][shape].name
	return ("An " if n[0] in "aeiou" else "A ") + n

static func choose(g: Dictionary, i: int) -> void:
	var all := options(g)
	if i >= 0 and i < all.size(): act(g, all[i][0])

static func act(g: Dictionary, k: String) -> void:
	if not lit(g) or not options(g).any(func(o: Array) -> bool: return o[0] == k): return
	match k:
		"take":
			g.event = {}
			g.work = {}
		"open": _open(g)
		"strike": _struck(g)
		"shelter":
			g.work.grade -= 1
			_finish(g, "The storm grumbled round the roof twice, and lost interest.")
		"auto":
			while g.work.stage == "fire": _breathe(g, "open" if _enough(g) else by_themselves(g))
		_: _breathe(g, k)

static func _breathe(g: Dictionary, k: String) -> void:
	if k == "open": return _open(g)
	var w: Dictionary = g.work
	w.last = k
	w.heat = clampf(w.heat + MOVES[k][1] + w.lean + Rng.between(g, -0.6, 0.6), 0, 10)
	w.breath += 1
	var off: float = w.heat - want(g)
	var room := wide(g)
	var ripe: float = (9.6 + skill_of(g) * 0.22 + minf(3, w.power * 0.5)) * (1.2 if w.flame == "wood" else 1.0)
	var foul := 0.5 if w.flame == "water" else 1.0
	if absf(off) <= room:
		w.essence += ripe * (1.0 - 0.35 * absf(off) / room)
		w.crack = maxf(0, w.crack - 5)
		w.said = Rng.pick(g, ["The lid hums, low and even.", "A thread of scent, then another.", "Exactly so. Nobody dares to speak."])
	elif off > 0:
		w.dross += 5.0 * (off - room) * foul
		w.crack += 9.0 * (off - room) + 4
		w.essence += ripe * 0.35
		w.said = Rng.pick(g, ["Too hot. The lid jumps on its seat.", "Too hot. Something in there has begun to blacken."])
	else:
		w.dross += 3.0 * (-off - room) * foul
		w.essence += ripe * 0.25
		w.said = Rng.pick(g, ["Too cool. It sulks.", "Too cool. The scent goes flat."])
	if w.crack >= 100: return _burst(g)
	if w.breath >= BREATHS: return _open(g)
	_lean(g)

static func _enough(g: Dictionary) -> bool:
	return can_open(g) and (quality(g) >= 98 or g.work.crack >= 65)

## What whoever tends the fire would do. Good hands choose well more often.
static func by_themselves(g: Dictionary) -> String:
	if Rng.chance(g, clampf(0.45 - skill_of(g) * 0.022, 0.05, 0.5)): return Rng.pick(g, ORDER)
	return right(g)

static func right(g: Dictionary) -> String:
	var w: Dictionary = g.work
	var lean: float = w.lean if sharp(g) else signf(w.lean) * (1.5 if absf(w.lean) > 0.6 else 0.0)
	var goal: float = w.path[w.breath + 1] - w.heat - lean
	return ORDER.reduce(func(a: String, b: String) -> String: return a if absf(MOVES[a][1] - goal) <= absf(MOVES[b][1] - goal) else b)

# --- what comes out ---

static func _burst(g: Dictionary) -> void:
	var w: Dictionary = g.work
	var d := Person.any(g, w.who)
	if d:
		d.hp = maxf(4, d.hp - Person.max_hp(d) * 0.3)
		Person.learn(d, "craft" if w.kind == "gear" else "alchemy", 1.0)
		Person.feel(g, d, "It blew up", -8, 2)
	w.stage = "done"
	w.won = {}
	w.said = "The furnace went up through the roof, and most of it came down again. %s has no eyebrows." % Lives.short(Person.any(g, w.who)) if w.kind != "gear" else "The blank split from end to end with a scream. %s dropped the tongs just in time." % Lives.short(Person.any(g, w.who))
	Sim.say(g, "The fire got away from %s. Nothing is left of the work." % Person.any(g, w.who).name, "bad", w.who)

static func _open(g: Dictionary) -> void:
	var w: Dictionary = g.work
	var q := quality(g)
	var d := Person.any(g, w.who)
	Person.learn(d, "craft" if w.kind == "gear" else "alchemy", 1.6)
	if q < LEAST:
		w.stage = "done"
		w.said = "Cinders, and a smell. The fire was never where it was wanted." if w.kind != "gear" else "It looks like a blade that somebody described over a wall. Back into the scrap."
		Sim.say(g, "%s opened the lid on nothing worth keeping." % d.name, "info", d.id)
		return
	w.grade = grade_at(q)
	# The very best are noticed.
	if w.grade == 3 and w.kind != "gear" and not (w.kind == "try" and makes(g, pair_of(w.mix)) == "slag"):
		w.stage = "storm"
		w.said = "The lid lifts by itself. Over the roof, out of a clear sky, clouds are coiling. Heaven has smelled it, and does not approve."
		return
	_finish(g, "")

static func storm_odds(g: Dictionary) -> int:
	var d := Person.any(g, g.work.who)
	return clampi(42 + roundi(skill_of(g) * 1.5) + Stats.edge(d, "will") * 2 + (10 if d.traits.has("skyfriend") else 0), 20, 90)

static func _struck(g: Dictionary) -> void:
	var w: Dictionary = g.work
	if Rng.chance(g, storm_odds(g) / 100.0):
		w.grade = 4
		g.struck += 1
		g.fame += 5
		return _finish(g, "One stroke, white from end to end. When they could see again, there was a line on the pill like a river on a map.")
	var d := Person.any(g, w.who)
	d.hp = maxf(4, d.hp - Person.max_hp(d) * 0.35)
	w.stage = "done"
	w.said = "One stroke, and the furnace was empty and very clean. %s will hear bells for a week." % Lives.short(d)
	Sim.say(g, "Pill lightning took what %s had made." % d.name, "bad", d.id)

static func _finish(g: Dictionary, said: String) -> void:
	var w: Dictionary = g.work
	var d := Person.any(g, w.who)
	w.stage = "done"
	var out := ""
	match w.kind:
		"pill":
			var n: int = mini(4, w.grade + 1) + (1 if w.power >= 3 else 0)
			w.grade = Ling.bottled(g, w.grade) if w.grade < 4 else 4
			store(g, w.what, n, w.grade)
			d.brewed += 1
			Board.did(g, d, "brew", w.what)
			w.won = {"pill": w.what, "n": n, "grade": w.grade}
			out = "%s, %d of them, %s." % [Data.PILLS[w.what].name, n, grade_text(w.grade)]
		"try":
			var key := pair_of(w.mix)
			var kind := makes(g, key)
			var new: bool = not g.book.has(key)
			var el: String = key.get_slice("+", 0)
			if new: g.book[key] = {"kind": kind, "name": ELIXIRS[kind].name, "made": 0}
			if kind == "slag":
				w.won = {}
				out = "Black slag. These two will never agree, and now we know it."
			else:
				g.book[key].made += 1
				var n := 2 if w.grade >= 2 else 1
				for i in n:
					g.elixirs.append({"id": g.next_id, "kind": kind, "key": key, "name": g.book[key].name, "el": el if kind == "root" else "", "grade": w.grade, "pure": w.flame == "water", "maker": d.name})
					g.next_id += 1
				d.brewed += 1
				w.won = {"elixir": kind, "n": n, "grade": w.grade, "new": new, "key": key, "el": el}
				out = "%s, %d of them, %s. %s." % [g.book[key].name, n, grade_text(w.grade), does(kind, el, w.grade)]
				if new:
					g.fame += 2
					Mind.remember(g, d, "pride", "I found a pill nobody had written down", 7)
					Sim.say(g, "%s found a new recipe: %s." % [d.name, g.book[key].name], "good", d.id)
		"gear":
			var it := _piece(g, d)
			g.vault.append(it)
			g.crafted += 1
			Titles.did(d, "forge")
			w.won = {"item": it.id}
			out = "%s, a %s. %s." % [it.name, Items.tier_text(it), Items.describe(g, it)]
			if it.tier >= 3:
				g.fame += it.tier
				Mind.remember(g, d, "pride", "I made %s with these hands" % it.name, 8)
	w.said = (said + " " + out).strip_edges()
	Person.check_ambition(g, d)
	Sim.say(g, "%s worked the fire by hand: %s" % [d.name, out], "good", d.id)

# --- the forge ---

## Where on the ladder a piece will land on average, before the fire has its say.
static func reach(g: Dictionary, d: Dictionary, star: int) -> float:
	return d.skills.craft * 0.13 + 0.55 + star * 0.5 + (0.6 if d.path == "cauldron" else 0.0) + (0.9 if d.traits.has("makerhand") else 0.0) + (0.7 if g.flame == "metal" else 0.0)

static func _piece(g: Dictionary, d: Dictionary) -> Dictionary:
	var w: Dictionary = g.work
	var tier := clampi(floori(reach(g, d, w.get("star", 0)) + (w.grade - 1) * 0.35 + Rng.between(g, 0.1, 0.8)), 0, 4)
	if w.get("core", ""): tier = maxi(1, tier)
	var iron := Ling.spend(g, "tools")
	if iron and Rng.chance(g, iron / 100.0): tier = mini(4, tier + 1)
	var it := Items.make(g, w.what, w.shape, tier, d.name, w.grade, w.get("core", ""))
	if w.get("core", ""): it.core = w.core
	return Arms.finish(g, it, d, w.get("stuff", ""))

static func can_melt(it: Dictionary) -> bool:
	return it.slot in ["weapon"] + Arms.BODY and not it.get("unique", "") and not it.get("famed", "") and not it.has("kin")

static func melts_to(it: Dictionary) -> Dictionary:
	return {"ore" if it.slot == "weapon" else "hide": 1 + it.tier * 2, "star": maxi(0, it.tier - 1)}

static func melt(g: Dictionary, it: Dictionary) -> void:
	if not g.vault.has(it) or not can_melt(it): return
	g.vault.erase(it)
	var got := melts_to(it)
	g.star += got.star
	got.erase("star")
	for k: String in got: g.stock[k] += got[k]
	if it.get("core", ""): add_core(g, it.core)
	if it.get("stuff", ""): Arms.gain(g, it.stuff)
	Sim.say(g, "%s went back into the fire." % it.name, "info")

static func can_set(it: Dictionary) -> bool:
	return can_melt(it) and it.tier >= 1 and not it.get("core", "")

static func set_core(g: Dictionary, it: Dictionary, el: String) -> void:
	if not can_set(it) or g.cores.get(el, 0) < 1: return
	g.cores[el] -= 1
	it.core = el
	it.el = el
	for d: Dictionary in Person.everyone(g): if d.gear.get(it.slot, {}) == it: Arts.tally(g, d)

static func core_name(el: String) -> String:
	return "%s beast core" % Data.EL_NAME[el]

## "a wood beast core", "an earth beast core", for the middle of a sentence.
static func a_core(el: String) -> String:
	return ("an " if el == "earth" else "a ") + core_name(el).to_lower()

static func core_stats(it: Dictionary) -> Dictionary:
	var out := {}
	var el: String = it.get("core", "")
	if el: for k: String in CORES[el]: out[k] = CORES[el][k] * Items.mult(it)
	return out

# --- flames ---

static func has_flame(g: Dictionary, k: String) -> bool:
	return g.flames.has(k)

static func catch_flame(g: Dictionary, k: String) -> void:
	if g.flames.has(k): return
	g.flames.append(k)
	g.flame = k
	g.fame += 4
	Sim.say(g, "%s %s burns in our furnace now, and in no other." % [FLAMES[k].name, FLAMES[k].han], "good")

# --- for those who play without looking ---

static func sensible(g: Dictionary) -> int:
	var keys := options(g).map(func(o: Array) -> String: return o[0])
	if g.work.stage == "storm": return keys.find("strike" if storm_odds(g) >= 60 else "shelter")
	if g.work.stage == "done": return 0
	if _enough(g): return keys.find("open")
	return keys.find(right(g))
