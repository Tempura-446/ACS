class_name Flesh
## Body cultivation 体修: the other way up. Training, sparring and blows taken temper the flesh, and a bath of medicines
## then lifts one of six parts by a rank. It is slower to gather Qi beside it, and it asks nothing of one's roots.

const TOP := 5
## part: [name, the element of its bath, what one rank gives]
const PARTS := {
	"skin": ["Skin", "metal", {"armor": 0.012}],
	"sinew": ["Sinews", "wood", {"attack": 0.045}],
	"bone": ["Bones", "earth", {"health": 0.05}],
	"blood": ["Blood", "fire", {"heal": 0.25, "last": 0.03}],
	"organs": ["Organs", "water", {"hunger": 0.06, "pure": 1, "work": 0.02}],
	"marrow": ["Marrow", "", {"qi": 3, "trib": 2, "core": 1}],
}
## From how many ranks, the name, and what comes with it.
const REALMS := [
	[0, "Mortal flesh", {}],
	[3, "Bronze Skin", {"armor": 0.02}],
	[8, "Iron Bone", {"health": 0.08}],
	[14, "Jade Marrow", {"core": 5, "years": 40}],
	[20, "Golden Body", {"rise": 1}],
	[27, "Undying Body", {"trib": 20, "drink": 0.05}],
]
const BREATH := -30  ## what it costs in Qi, in percent

static func fresh(d: Dictionary) -> void:
	if not d.has("flesh"): d.flesh = {"on": false, "xp": 0.0, "full": 0, "ranks": {"skin": 0, "sinew": 0, "bone": 0, "blood": 0, "organs": 0, "marrow": 0}}

static func ranks(d: Dictionary) -> int:
	var n := 0
	if d.has("flesh"): for k: Variant in d.flesh.ranks: n += int(d.flesh.ranks[k])
	return n

static func place(d: Dictionary) -> int:
	var n := ranks(d)
	if n < REALMS[1][0]: return 0
	var at := 0
	for i in REALMS.size(): if n >= REALMS[i][0]: at = i
	return at

static func title(d: Dictionary) -> String:
	return REALMS[place(d)][1]

static func need(d: Dictionary) -> float:
	return 40.0 + 6.0 * ranks(d)

static func ripe(d: Dictionary) -> bool:
	return d.flesh.on and d.flesh.xp >= need(d) and ranks(d) < TOP * PARTS.size()

static func gain(d: Dictionary, xp: float) -> void:
	if d.flesh.on: d.flesh.xp = minf(need(d), d.flesh.xp + xp * (1.0 + 0.03 * Stats.edge(d, "bone")) * (1.5 if d.path == "body" else 1.0))

static func sums(d: Dictionary) -> Dictionary:
	var out := {}
	if not d.has("flesh"): return out
	for p: String in PARTS: for k: String in PARTS[p][2]: if d.flesh.ranks[p]: out[k] = out.get(k, 0.0) + PARTS[p][2][k] * d.flesh.ranks[p]
	for i in range(1, place(d) + 1): Laws._add(out, REALMS[i][2])
	return out

## Whether this road suits them better than the other: strong bones and thin roots.
static func suits(d: Dictionary) -> bool:
	return Stats.of(d, "bone") >= 13 and d.roots.values().max() < 75 or d.path == "body"

static func turn(d: Dictionary, on: bool) -> void:
	d.flesh.on = on
	if on:
		Person.set_prio(d, "train", 3)
		Person.set_prio(d, "meditate", mini(2, d.prio.meditate))
	d.task = {}

# --- the bath ---

static func cost(d: Dictionary, part: String) -> Dictionary:
	var n: int = d.flesh.ranks[part]
	var out := {"herbs": 5 + 3 * n, "hide": 1 + n}
	if n >= 2: out.spirit = 2 * n
	return out

## From the fourth rank on a bath wants a beast's core in it: of the part's own element, or any at all for the marrow.
static func core_for(g: Dictionary, d: Dictionary, part: String) -> String:
	if d.flesh.ranks[part] < 3: return ""
	if PARTS[part][1]: return PARTS[part][1]
	return Data.ELS.reduce(func(a: String, b: String) -> String: return a if g.cores.get(a, 0) >= g.cores.get(b, 0) else b)

static func problem(g: Dictionary, d: Dictionary, part: String) -> String:
	var n: int = d.flesh.ranks[part]
	if n >= TOP: return "Nothing left to temper"
	if part == "marrow" and d.flesh.ranks.keys().any(func(p: String) -> bool: return p != "marrow" and d.flesh.ranks[p] <= n): return "Every other part must be ahead of it"
	if not ripe(d): return "The body is not ready yet"
	if Person.find(g, d.id).is_empty(): return "On the road"
	if d.downed or d.hp < Person.max_hp(d) * 0.7: return "Too badly hurt"
	if g.enemies: return "Not while there is fighting"
	if not Sim.can_afford(g, cost(d, part)): return "Short of materials"
	var el := core_for(g, d, part)
	if el and g.cores.get(el, 0) < 1: return "Needs %s" % Furnace.a_core(el) if PARTS[part][1] else "Needs a beast core"
	return ""

static func temper(g: Dictionary, d: Dictionary, part: String) -> bool:
	if problem(g, d, part): return false
	Sim.pay(g, cost(d, part))
	var el := core_for(g, d, part)
	if el: g.cores[el] -= 1
	var was := place(d)
	d.flesh.xp = 0.0
	d.flesh.full = 0
	d.flesh.ranks[part] += 1
	Arts.tally(g, d)
	d.hp = maxf(5, d.hp - Person.max_hp(d) * 0.4)
	d.task = {}
	g.fx.append({"kind": "layer", "pos": d.pos, "who": d.id, "el": el if el else "earth", "text": PARTS[part][0]})
	Person.feel(g, d, "The medicine bath", -4, 0.5)
	if place(d) > was:
		g.fame += 2 * place(d)
		Mind.remember(g, d, "pride", "My body reached %s" % title(d), 8)
		Sim.say(g, "%s climbed out of the bath, and the tub cracked. Their body has reached %s." % [d.name, title(d)], "good", d.id)
	else: Sim.say(g, "%s sat in the medicine bath until the water was clear. %s, rank %d." % [d.name, PARTS[part][0], d.flesh.ranks[part]], "info", d.id)
	return true

## The part they would choose: the one furthest behind, by what their days are like.
static func fancy(g: Dictionary, d: Dictionary) -> String:
	var fights: bool = d.focus == "guard" or d.prio.guard >= 2
	var best := ""
	for p: String in (["sinew", "bone", "skin", "blood", "marrow", "organs"] if fights else ["bone", "organs", "marrow", "skin", "blood", "sinew"]):
		if problem(g, d, p) == "" and (best == "" or d.flesh.ranks[p] < d.flesh.ranks[best]): best = p
	return best

static func daily(g: Dictionary) -> void:
	for d: Dictionary in g.disciples:
		if not ripe(d): continue
		d.flesh.full += 1
		if d.flesh.full < 2: continue
		var p := fancy(g, d)
		if p: temper(g, d, p)
