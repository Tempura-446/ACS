class_name Smithy
## Who needs a weapon, and the one forged by the master's own hand 亲手铸兵.
##
## The forge looks at who stands there with empty hands, and makes the kind that suits them, in simple work that costs little. What the
## master forges is another matter: choose for whom, what and of which stuff, keep the fire even, strike, and pull it from the water at
## the right moment. Great weapons are envied by heaven, and have to come through three bolts.
##
## g.smithy = {arm (simple weapons for everybody), day (when the master last forged), made}

const PLAIN := {"ore": 1, "wood": 2}  ## what a simple weapon for somebody costs
const KEEP := 10  ## ore and wood that stay in the stores whatever anybody needs
const COST := {"ore": 4, "wood": 3, "spirit": 4}
const STORM := 3  ## from this tier on heaven looks on
## When it leaves the water: [until this moment (0 to 1), name, 汉, what is told of it, stats].
const WATER := [
	[0.36, "Hard as glass", "刚", "Pulled out early: it bites deep", {"crit": 3.0, "attack": 0.01}],
	[0.66, "Hard and supple", "刚柔并济", "Pulled out at the right moment: the best of both", {"attack": 0.03, "crit": 1.0}],
	[2.0, "Supple as willow", "柔", "Left in long: it never fails whoever is hurt", {"last": 0.06, "health": 0.02}],
]

static func fresh(g: Dictionary) -> void:
	if not g.has("smithy"): g.smithy = {"arm": true, "day": -1, "made": 0}

# --- who needs what ---

## The kind somebody should carry: what their forms ask for, what they know already, or what they were born for.
static func suits(g: Dictionary, d: Dictionary) -> String:
	var v := {}
	for k: String in Arms.MANNER: v[k] = Arms.skill(d, k) * 0.06 + (2.0 if Arms.knack(d) == k else 0.0)
	for id: int in d.forms:
		if g.arts.has(id) and g.arts[id].type != "heart": for k: String in Canon.SCHOOLS[Arts.school(g.arts[id])].weapons: if v.has(k): v[k] += 1.6
	var best: String = Arms.knack(d)
	for k: String in v: if v[k] > v[best]: best = k
	return best

## Everybody with empty hands, whoever would stand in front first.
static func bare(g: Dictionary) -> Array:
	var out: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not d.gear.has("weapon") and not d.bag.any(func(it: Dictionary) -> bool: return it.slot == "weapon"))
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return [-a.rank, -a.stage, a.id] < [-b.rank, -b.stage, b.id])
	return out

## Whom the forge works for next, or {}. Orders from outside and the spare racks go first.
static func next(g: Dictionary) -> Dictionary:
	if not g.has("smithy") or not g.smithy.arm or not g.rules.borrow: return {}
	for k: String in PLAIN: if g.stock.get(k, 0) < PLAIN[k] + KEEP: return {}
	var all := bare(g)
	return all[0] if all else {}

## Simple work for one person. It comes from the sect, and goes straight into their hands.
static func arm(g: Dictionary, smith: Dictionary, d: Dictionary) -> Dictionary:
	Sim.pay(g, PLAIN)
	# Simple work is simple, and now and then something more.
	var tier := clampi(int(smith.skills.craft * 0.06 + Rng.between(g, 0, 0.9)), 0, 2)
	var it := Arms.finish(g, Items.make(g, "weapon", suits(g, d), tier, smith.name, Items.roll_grade(g, smith.skills.craft), Admission.best_root(d) if Rng.chance(g, 0.6) else ""), smith, "none")
	it.loan = true
	Items.wear(g, d, it)
	Person.learn(smith, "craft", 0.6)
	Titles.did(smith, "forge")
	g.crafted += 1
	Rivalry.murmur(g, "armed", "%s made %s for %s." % [smith.name, it.name, Lives.short(d)], "small", d.id)
	return it

# --- by the master's hand ---

static func problem(g: Dictionary, p := {}) -> String:
	if not Halls.has_room(g, "forge"): return "Build %s first" % Data.a_room("forge")
	if g.raiding: return "Not while they are at the gate"
	if g.smithy.day == int(g.time / Data.DAY): return "Your arms are tired. Tomorrow"
	if p.get("stuff", "") and g.arms.stuff.get(p.stuff, 0) < 1: return "None of it is left"
	return "" if Sim.can_afford(g, COST) else "Not enough in the stores"

## Where on the ladder it should land, by who helps at the bellows and how well it went (0 to 1).
static func reach(g: Dictionary, skill: float) -> float:
	var d := Arms.best_smith(g)
	return (Furnace.reach(g, d, 0) if d else 0.55) + 0.25 + (skill - 0.5) * 1.5

static func water(at: float) -> int:
	for i in WATER.size(): if at <= WATER[i][0]: return i
	return WATER.size() - 1

## p: {who, kind, stuff}. fire and blows from 0 to 1, pulled: when it left the water. Paid here, and the day is spent.
static func forge(g: Dictionary, p: Dictionary, fire: float, blows: float, pulled: float) -> Dictionary:
	if problem(g, p): return {}
	Sim.pay(g, COST)
	g.smithy.day = int(g.time / Data.DAY)
	g.smithy.made += 1
	g.crafted += 1
	var skill := fire * 0.45 + blows * 0.55
	var d := Person.find(g, p.get("who", -1))
	var helper := Arms.best_smith(g)
	var tier := clampi(floori(reach(g, skill) + Rng.between(g, 0.15, 0.7)), 1, 4)
	var it := Arms.finish(g, Items.make(g, "weapon", p.kind, tier, g.me.name, clampi(roundi(skill * 3.0), 0, 3), Admission.best_root(d) if d else ""), helper if helper else g.disciples[0], p.get("stuff", "") if p.get("stuff", "") else "none")
	it.water = water(pulled)
	it.hand = true
	if helper: Person.learn(helper, "craft", 1.5)
	return it

## Three bolts, each caught between 0 and 1. What comes through is better for it; what does not is a tier less, and dented.
static func storm(g: Dictionary, it: Dictionary, caught: Array) -> int:
	var n: int = caught.filter(func(x: float) -> bool: return x > 0.4).size()
	if n >= 2:
		it.forged = it.get("forged", 0) + (4 if n == 3 else 2)
		it.storm = true
		g.fame += 2 + it.tier
	elif n == 0:
		it.tier -= 1
		it.nick = 1
		it.words = it.get("words", []).slice(0, Arms.room_for(it.tier))
	return n

## Into the hand it was made for, or the stores.
static func hand_over(g: Dictionary, it: Dictionary, who: int) -> void:
	var d := Person.find(g, who)
	g.vault.append(it)
	if d:
		Items.give(g, d, it)
		Mind.remember(g, d, "taught", "The master stood at the anvil for me", 10)
	Sim.say(g, "%s came out of the water, %s, by the master's own hand." % [it.name, Items.tier_text(it)], "good", who)
