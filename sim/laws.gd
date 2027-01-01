class_name Laws
## Every law has a tree. Each stage gives a mark to set in it: two branches, one for fighting and one for the quiet life,
## and a crown above them. Five laws anyone may begin with. Five more were lost, and are put together from torn pages.
## What a mark gives is added up in d.sum by Arts.tally, next to gear and arts.

const PAGES := 3  ## torn pages to a lost law
const WAIT := 3  ## days before someone sets a free mark by themselves
const ORDER := ["a1", "a2", "a3", "b1", "b2", "b3", "z"]
const COST := {"a1": 1, "a2": 1, "a3": 2, "b1": 1, "b2": 1, "b3": 2, "z": 3}

## What law marks and a tempered body can do beyond the everyday things gear does. %d is the number, times what follows.
const DEEDS := {
	"find": ["Brings home %d%% more of what they gather", 100], "heal": ["Wounds close %d%% faster", 100], "crit": ["Critical blows +%d%%", 1], "dodge": ["Dodges %d%% more blows", 1], "trib": ["Tribulation strikes hurt %d%% less", 1],
	"core": ["+%d towards a golden core", 1], "break": ["Breakthrough odds +%d%%", 1], "wide": ["One blow in five also hits everyone near, for %d%%", 100], "drink": ["Heals for %d%% of the damage dealt", 100],
	"thorns": ["Gives back %d%% of every blow", 100], "ward": ["Starts a fight behind a shield worth %d%% of their health", 100], "flow": ["Arts come ready %d%% sooner", 100], "calm": ["Inner demon -%d a day", 1],
	"pure": ["Pill poison -%d a day", 1], "brew": ["Refines pills %d%% faster", 100], "years": ["Lives %d years longer", 1], "hunger": ["Needs %d%% less food and sleep", 100], "share": ["Everyone in the same hall gathers Qi %d%% faster", 1],
	"first": ["The first blow of a fight lands %d%% harder", 100], "last": ["Hits %d%% harder when below half health", 100], "rise": ["Stands up again once in a fight", 1],
}

## law: {mark: [name, what it gives]}
const TREE := {
	"greenwood": {"a1": ["Thorned Bark", {"thorns": 0.15}], "a2": ["Strangling Vine", {"attack": 0.08, "dodge": 3}], "a3": ["Ten Thousand Roots", {"health": 0.12, "heal": 0.5}],
		"b1": ["Sap Rising", {"heal": 0.5, "qi": 5}], "b2": ["Evergreen", {"years": 30, "hunger": 0.2}], "b3": ["Forest of One", {"share": 10, "qi": 8}], "z": ["Withered Wood Blooms", {"rise": 1, "qi": 8}]},
	"ember": {"a1": ["Burning Palm", {"attack": 0.08}], "a2": ["Sparks on Dry Grass", {"wide": 0.4}], "a3": ["Noonday", {"attack": 0.12, "crit": 5}],
		"b1": ["Banked Coals", {"brew": 0.25, "qi": 4}], "b2": ["The Furnace Within", {"pure": 4, "qi": 8}], "b3": ["Pure Yang", {"qi": 10, "core": 5}], "z": ["The Unsleeping Flame", {"last": 0.35, "qi": 12}]},
	"mountain": {"a1": ["Feet in the Ground", {"armor": 0.03}], "a2": ["The Turtle's Patience", {"ward": 0.12}], "a3": ["The Cliff Does Not Step Aside", {"armor": 0.04, "thorns": 0.2}],
		"b1": ["Deep Silt", {"health": 0.08, "qi": 4}], "b2": ["Quarry Breath", {"qi": 8, "work": 0.08}], "b3": ["Nine Terraces", {"trib": 8, "core": 6}], "z": ["The Mountain Waits", {"health": 0.15, "armor": 0.04}]},
	"blade": {"a1": ["Drawn Once", {"first": 0.6}], "a2": ["Thin as Paper", {"crit": 8}], "a3": ["Nothing in Between", {"attack": 0.16}],
		"b1": ["Whetstone", {"work": 0.08, "attack": 0.04}], "b2": ["The Sheath", {"calm": 1, "qi": 8}], "b3": ["Cold Clarity", {"insight": 0.2, "break": 6, "core": 4}], "z": ["White Rainbow", {"attack": 0.14, "crit": 8}]},
	"tide": {"a1": ["Give Way", {"dodge": 5}], "a2": ["Undertow", {"attack": 0.06, "drink": 0.05}], "a3": ["The Wave Behind the Wave", {"flow": 0.25}],
		"b1": ["Still Surface", {"insight": 0.15, "calm": 1}], "b2": ["Long River", {"qi": 10}], "b3": ["Moon on the Water", {"insight": 0.2, "core": 5}], "z": ["All Rivers Come Home", {"qi": 14, "drink": 0.06}]},
	"herbal": {"a1": ["Bitter Leaf", {"drink": 0.05}], "a2": ["Poisoned Thorn", {"attack": 0.1}], "a3": ["Flowers on the Far Bank", {"wide": 0.5, "attack": 0.05}],
		"b1": ["Tasting a Hundred", {"brew": 0.3, "insight": 0.08}], "b2": ["Medicine in the Blood", {"pure": 5, "heal": 0.6}], "b3": ["The Spring That Lasts", {"years": 60, "health": 0.1}], "z": ["Every Weed a Cure", {"qi": 14, "health": 0.12, "brew": 0.4}]},
	"crows": {"a1": ["The First Crow", {"attack": 0.08}], "a2": ["The Second Crow", {"wide": 0.5}], "a3": ["The Third Crow", {"attack": 0.12, "first": 0.4}],
		"b1": ["Warm Stone", {"heal": 0.3, "qi": 5}], "b2": ["Halo", {"ward": 0.1, "qi": 6}], "b3": ["The Sun Goes Home", {"calm": 1, "trib": 8, "core": 4}], "z": ["Three Crows at Noon", {"wide": 0.6, "attack": 0.12}]},
	"springs": {"a1": ["Grave Silence", {"flow": 0.15}], "a2": ["The Weight of the Dead", {"attack": 0.1}], "a3": ["Paying the Ferry", {"drink": 0.08, "first": 0.3}],
		"b1": ["Cool Clay", {"armor": 0.03, "heal": 0.3}], "b2": ["Roots of the Range", {"qi": 10}], "b3": ["Nothing Is Wasted", {"health": 0.12, "core": 5}], "z": ["The Springs Give Back", {"rise": 1, "health": 0.08}]},
	"rain": {"a1": ["First Drops", {"flow": 0.15}], "a2": ["Downpour", {"wide": 0.5}], "a3": ["Ten Thousand Points", {"flow": 0.25, "crit": 6}],
		"b1": ["Clouds Gather", {"qi": 6, "insight": 0.08}], "b2": ["Counting the Drops", {"crit": 5, "dodge": 3}], "b3": ["After the Rain", {"calm": 2, "qi": 10, "core": 4}], "z": ["The Sky Is a Quiver", {"flow": 0.3, "attack": 0.1}]},
	"mirror": {"a1": ["Which One Is Real", {"dodge": 4}], "a2": ["Broken Reflection", {"thorns": 0.2, "crit": 5}], "a3": ["The Moon Strikes Back", {"thorns": 0.3, "attack": 0.08}],
		"b1": ["Looking In", {"insight": 0.15, "break": 5}], "b2": ["The Far Shore of Sleep", {"hunger": 0.3, "qi": 8}], "b3": ["No Dust on It", {"calm": 2, "core": 7}], "z": ["Flower in the Mirror", {"dodge": 5, "qi": 14}]},
}

static func fresh(g: Dictionary) -> void:
	if not g.has("laws"): g.laws = Data.LAWS.keys().filter(func(l: String) -> bool: return not Data.LAWS[l].has("lost"))
	if not g.has("pages"): g.pages = 0

static func person(d: Dictionary) -> void:
	for k: Array in [["tree", []], ["marks", 0], ["free", 0]]: if not d.has(k[0]): d[k[0]] = k[1].duplicate() if k[1] is Array else k[1]

## A law somebody in the valley can teach, best first for this person. Lost ones are only offered once they are found.
static func known(g: Dictionary, l: String) -> bool:
	return g.laws.has(l)

# --- marks ---

static func spent(d: Dictionary) -> int:
	return d.tree.reduce(func(n: int, k: String) -> int: return n + COST[k], 0)

## Marks still to be set: one for every stage, and what revelations gave.
static func points(d: Dictionary) -> int:
	return maxi(0, d.stage + d.marks - spent(d)) if d.law else 0

static func open(d: Dictionary, k: String) -> bool:
	if not d.law or d.tree.has(k): return false
	if k == "z": return d.tree.has("a3") or d.tree.has("b3")
	return k[1] == "1" or d.tree.has(k[0] + str(int(k[1]) - 1))

static func may(d: Dictionary, k: String) -> bool:
	return open(d, k) and points(d) >= COST[k]

## Why a mark cannot be set, in words, or "".
static func problem(d: Dictionary, k: String) -> String:
	if d.tree.has(k): return "Already set"
	if not open(d, k): return "Finish one of the branches first" if k == "z" else "Set the one below it first"
	if points(d) < COST[k]: return "Needs %d marks, and %d are free" % [COST[k], points(d)]
	return ""

static func set_mark(g: Dictionary, d: Dictionary, k: String) -> bool:
	if not may(d, k): return false
	d.tree.append(k)
	d.free = 0
	Arts.tally(g, d)
	g.fx.append({"kind": "layer", "pos": d.pos, "who": d.id, "el": Data.LAWS[d.law].el, "text": TREE[d.law][k][0]})
	return true

static func forget(d: Dictionary) -> void:
	d.tree = []
	d.free = 0

## Everything the marks give, added together.
static func sums(d: Dictionary) -> Dictionary:
	var out := {}
	if not d.get("law", ""): return out
	_add(out, Data.LAWS[d.law].get("gives", {}))
	for k: String in d.get("tree", []): _add(out, TREE[d.law][k][1])
	return out

static func _add(to: Dictionary, st: Dictionary) -> void:
	for k: String in st: to[k] = to.get(k, 0.0) + st[k]

## What a set of gifts comes to in words.
static func text(st: Dictionary) -> String:
	var out := []
	for k: String in st:
		if DEEDS.has(k) and "%d" in DEEDS[k][0] and roundi(st[k] * DEEDS[k][1]) == 0: continue
		if DEEDS.has(k): out.append(DEEDS[k][0] % roundi(st[k] * DEEDS[k][1]) if "%d" in DEEDS[k][0] else DEEDS[k][0])
		else: out.append(Items.stat_text({k: st[k]}))
	return ". ".join(out)

## What they would set next if nobody told them: fighters climb one branch, the rest the other, and then the crown.
static func fancy(d: Dictionary) -> String:
	var fights: bool = d.focus == "guard" or d.path in ["sword", "body"] or d.traits.has("reckless")
	var order: Array = ["a1", "a2", "a3", "z", "b1", "b2", "b3"] if fights else ["b1", "b2", "b3", "z", "a1", "a2", "a3"]
	for k: String in order: if open(d, k): return k
	return ""

static func daily(g: Dictionary) -> void:
	for d: Dictionary in Person.everyone(g):
		if points(d) == 0: continue
		var k := fancy(d)
		if k == "" or points(d) < COST[k]: continue
		d.free += 1
		if d.free > WAIT and set_mark(g, d, k): Rivalry.murmur(g, "mark", "%s has set a mark in their law by themselves: %s." % [d.name, TREE[d.law][k][0]], "info", d.id)

# --- lost laws ---

static func lost(g: Dictionary) -> Array:
	return Data.LAWS.keys().filter(func(l: String) -> bool: return not g.laws.has(l))

static func page(g: Dictionary, n := 1) -> void:
	if lost(g).is_empty(): return
	g.pages += n

## Whoever could put the pages in order: the deepest mind at home.
static func reader(g: Dictionary) -> Dictionary:
	var best := {}
	for d: Dictionary in g.disciples: if not d.downed and (best.is_empty() or d.insight > best.insight): best = d
	return best

static func restore_problem(g: Dictionary, l: String) -> String:
	if known(g, l): return "We have it already"
	if g.pages < PAGES: return "%d of %d torn pages" % [g.pages, PAGES]
	var d := reader(g)
	if d.is_empty() or d.insight < 40: return "Someone needs 40 insight to read them"
	return ""

static func restore(g: Dictionary, l: String) -> bool:
	if restore_problem(g, l): return false
	var d := reader(g)
	d.insight -= 20
	g.pages -= PAGES
	g.laws.append(l)
	g.fame += 6
	Mind.remember(g, d, "pride", "I put a lost law back together", 9)
	Sim.say(g, "%s laid the torn pages side by side, and on the third night they made sense. The %s is whole again." % [d.name, Data.LAWS[l].name], "good", d.id)
	return true
