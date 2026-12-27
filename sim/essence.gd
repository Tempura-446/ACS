class_name Essence
## Things full of one element. The five materials 五行灵物 are ordinary goods in five ranks: worn, sold, given away, stolen, and above
## all built into rooms (see Refit). Set in a room as they are, they turn it too, but do much less. The six anchors 镇物 are legendary, one of each in the world. Set in any room, one of them turns the
## room to its element and does something more for the whole mountain.
##
## A material is a charm with `essence` set to its element, an anchor is a charm with `legend` set to its name. The one set in a room is
## r.anchor. g.anchors: offer {what, says, price, until}, next, ring (how strong the circle of five is, -1 for none), awake [legend], found, rng.

const TIERS := [["Dormant", "沉寂"], ["Waking", "初醒"], ["Bright", "通明"], ["Ancient", "太古"], ["Primal", "先天"]]
const KINDS := {
	"wood": {"name": "Evergreen Bough", "han": "长青枝", "kind": "root", "gives": {"health": 0.05}, "text": "Cut from a tree nobody can find, and still putting out leaves.", "aura": "Wounds close in it: %s%% of health an hour"},
	"fire": {"name": "Unquenched Ember", "han": "不灭火种", "kind": "gourd", "gives": {"work": 0.04}, "text": "It has been under a waterfall. The waterfall is gone.", "aura": "Everything done in it goes %d%% better"},
	"earth": {"name": "Growing Soil", "han": "息壤", "kind": "scale", "gives": {"armor": 0.025}, "text": "A handful of ground that is a little more than a handful every morning.", "aura": "Inner demons settle in it: -%s an hour"},
	"metal": {"name": "Autumn Iron", "han": "庚金", "kind": "needle", "gives": {"attack": 0.04}, "text": "It rings when somebody nearby tells a lie. Or when it is about to rain.", "aura": "Whoever is in it learns to fight and to guard, %s a day"},
	"water": {"name": "Deep Pearl", "han": "玄水珠", "kind": "mirror", "gives": {"insight": 0.08}, "text": "Put it to your ear, and something very far down turns over.", "aura": "Insight comes by itself in it: +%s an hour"},
}
const LEGENDS := {
	"ladder": {"name": "Branch of the Ladder Tree", "han": "建木枝", "el": "wood", "kind": "root", "gives": {"health": 0.2, "mood": 3}, "sums": {}, "more": "Everything planted in the valley grows 20% faster",
		"text": "People once climbed that tree to argue with heaven. Heaven cut it down, and missed a branch."},
	"crow": {"name": "Golden Crow's Feather", "han": "金乌羽", "el": "fire", "kind": "gourd", "gives": {"work": 0.12, "attack": 0.08}, "sums": {}, "more": "No room of ours is cold any more, and ward towers hit 25% harder",
		"text": "It fell out of the sun. The sun has not noticed yet."},
	"seal": {"name": "Seal of the Mountain", "han": "镇岳印", "el": "earth", "kind": "scale", "gives": {"armor": 0.1, "health": 0.08}, "sums": {"armor": 0.04}, "more": "Every building takes twice as much to wreck, and everyone takes 4% less damage",
		"text": "Whoever holds it owns the mountain. The mountain was not asked, but it has been polite about it."},
	"dawn": {"name": "The Sword Not Yet Drawn", "han": "太白剑胎", "el": "metal", "kind": "needle", "gives": {"attack": 0.16}, "sums": {"attack": 0.08}, "more": "Everyone hits 8% harder",
		"text": "A lump of white iron that means to be a sword one day. It is in no hurry, and it is already sharp."},
	"eye": {"name": "Eye of the Deep", "han": "归墟眼", "el": "water", "kind": "mirror", "gives": {"insight": 0.3, "qi": 4}, "sums": {"insight": 0.12, "qi": 4}, "more": "Everyone gains insight 12% faster and gathers Qi 4% faster",
		"text": "All rivers end in it. If you look long enough, it blinks first."},
	"stone": {"name": "Sky-Mending Stone", "han": "补天石", "el": "earth", "kind": "bell", "gives": {"mood": 8, "qi": 6}, "sums": {"mood": 4}, "more": "It takes whichever element you ask of it, and stands for a missing one in the circle of five. Mood +4 for everyone",
		"text": "There was one more than the sky needed. It has five colours, and is still a little hurt."},
}
const STEADY := 28  ## feng shui a room gains by an anchor that is awake
const LOOSE := [2, 4, 6, 9, 12]  ## the same for a material that was only set down there
const WORTH := [10, 24, 56, 120, 260]  ## in spirit stones
const FUSE := [4, 9, 18, 32, 60]
const TURN := [3, 7, 15, 28, 50]
const CORES := 3  ## beast cores of one element that can be pressed into a dormant material
const PRESS := 6
const HEAT := {"fire": 2.0, "water": -1.5}  ## degrees for each rank
const WAYS := {"trip": 0.14, "realm": 0.6, "captain": 0.35, "thunder": 0.45, "war": 0.7}
const LUCK := {"trip": 0.012, "realm": 0.09, "captain": 0.03, "thunder": 0.05, "war": 0.1}  ## for an anchor
const OPEN := 5  ## how far along the path the sect must be
const LATE := 10  ## the same, for the legendary ones

static func setup(g: Dictionary) -> void:
	g.anchors = {"offer": {}, "next": g.time + 5 * Data.DAY, "ring": -1, "awake": [], "found": 0, "rng": hash(int(g.seed) * 67 + 2551) & 0xffffffff}

static func open(g: Dictionary) -> bool: return g.goal >= OPEN or g.anchors.found > 0

# --- as goods ---

static func is_one(it: Dictionary) -> bool: return it.has("essence") or it.has("legend")

static func make(g: Dictionary, el: String, tier: int) -> Dictionary:
	g.next_id += 1
	tier = clampi(tier, 0, 4)
	return {"id": g.next_id - 1, "slot": "charm", "kind": KINDS[el].kind, "tier": tier, "grade": 1, "maker": "", "loan": false, "hidden": false, "name": name_of(el, tier), "essence": el, "el": el}

static func legend(g: Dictionary, k: String) -> Dictionary:
	g.next_id += 1
	return {"id": g.next_id - 1, "slot": "charm", "kind": LEGENDS[k].kind, "tier": 4, "grade": 3, "maker": "", "loan": false, "hidden": false, "name": LEGENDS[k].name, "legend": k, "el": LEGENDS[k].el}

static func name_of(el: String, tier: int) -> String: return "%s %s" % [TIERS[tier][0], KINDS[el].name]

static func stats(it: Dictionary, d: Dictionary) -> Dictionary:
	var out := {}
	if it.has("legend"): return LEGENDS[it.legend].gives.duplicate()
	for k: String in KINDS[it.essence].gives: out[k] = KINDS[it.essence].gives[k] * Data.TIER_MULT[it.tier] * Items.fit(d, it.el)
	return out

static func value(it: Dictionary) -> int: return 420 if it.has("legend") else WORTH[it.tier]

## The materials in the stores, of one element or of all.
static func goods(g: Dictionary, el := "") -> Array: return g.vault.filter(func(it: Dictionary) -> bool: return it.has("essence") and (el == "" or it.essence == el))

static func find(g: Dictionary, id: int) -> Dictionary:
	for it: Dictionary in g.vault: if it.id == id and is_one(it): return it
	return {}

## Every anchor that is somewhere with us: {name: the room it is set in, or {}}.
static func ours(g: Dictionary) -> Dictionary:
	var out := {}
	for it: Dictionary in g.vault: if it.has("legend"): out[it.legend] = {}
	for d: Dictionary in Person.everyone(g): for it: Dictionary in Items.all_of(d): if it.has("legend"): out[it.legend] = {}
	for r: Dictionary in g.rooms: if great(r): out[r.anchor.legend] = r
	return out

# --- in a room ---

static func element(r: Dictionary) -> String:
	if r.get("anchor", {}): return r.anchor.el
	var el := Refit.element(r)
	return el if el else FengShui.element(r.type, r.mat)

static func turned(r: Dictionary) -> bool: return r.has("anchor") or r.has("spec")

## Does a legendary anchor stand here?
static func great(r: Dictionary) -> bool: return r.has("anchor") and r.anchor.has("legend")

static func strike(r: Dictionary) -> String: return element(r) if turned(r) else Data.MATS[r.mat].el

## The rank a room counts with in the circle, 0 to 4, or -1 where the element does nothing of its own.
static func depth(r: Dictionary) -> int:
	if great(r): return 4
	return maxi(0, r.anchor.tier - 1) if r.has("anchor") else (r.spec.tier if r.has("spec") else -1)

## How strongly the element works on whoever is inside: 1 to 5 in a rebuilt room, half of that around a thing that was only set down.
static func strength(r: Dictionary) -> float:
	if great(r): return 5.0
	return (r.anchor.tier + 1) * 0.5 if r.has("anchor") else (r.spec.tier + 1.0 if r.has("spec") else 0.0)

## How it sits with what the room is for: [words, points], or [].
static func nature(r: Dictionary) -> Array:
	var own: String = Data.ROOMS[r.type].el
	var el: String = r.anchor.el
	if own == "" or r.has("spec"): return []
	if Data.GENERATES[el] == own: return ["The anchor feeds what this room is for", 8]
	if el == own: return ["The anchor is of the room's own kind", 5]
	if Data.CONTROLS[el] == own: return ["The anchor goes against what this room is for", -12]
	return ["The anchor draws on what this room is for", -4] if Data.GENERATES[own] == el else []

## Adds the anchor, or what the room was rebuilt with, to its feng shui. `total` is what it has without.
static func weigh(r: Dictionary, total: int, why: Array) -> void:
	if not r.get("anchor", {}):
		if r.has("spec"): why.append([Refit.LIST[r.spec.key].name, Refit.STEADY[r.spec.tier]])
		return
	var n := nature(r)
	if n: why.append(n)
	if not r.anchor.has("legend"): why.append([r.anchor.name, LOOSE[r.anchor.tier]])
	elif total + (n[1] if n else 0) < 0: why.append(["The %s sleeps: it wants a better place" % r.anchor.name, 0])
	else: why.append([r.anchor.name, STEADY])

## An anchor is proud, and sleeps where the feng shui is bad.
static func awake(g: Dictionary, r: Dictionary) -> bool: return r.done and (not great(r) or FengShui.score(g, r).score >= 0)

## How much better work goes in this room.
static func force(g: Dictionary, r: Dictionary) -> float:
	var v := Refit.force(r)
	if depth(r) >= 0 and element(r) == "fire" and not Refit.many(r) and awake(g, r): v += 0.04 * strength(r)
	if g.has("anchors"):
		if r.type in ["field", "garden"] and "ladder" in g.anchors.awake: v += 0.2
		if r.type == "tower" and "crow" in g.anchors.awake: v += 0.25
	return v

static func heat(r: Dictionary) -> float: return 0.0 if depth(r) < 0 or Refit.many(r) else HEAT.get(element(r), 0.0) * strength(r)

static func firm(g: Dictionary) -> float: return 2.0 if "seal" in g.anchors.awake else 1.0

static func aura_text(el: String, k: float) -> String:
	var v: Variant = {"wood": String.num(0.6 * k, 1), "fire": roundi(4 * k), "earth": String.num(0.15 * k, 2), "metal": String.num(0.24 * k, 2), "water": String.num(0.12 * k, 2)}[el]
	return KINDS[el].aura % v

static func hourly(g: Dictionary) -> void:
	for r: Dictionary in g.rooms:
		if depth(r) < 0 or Refit.many(r) or not awake(g, r): continue
		var k := strength(r)
		var el := element(r)
		var area := World.room_rect(r)
		for d: Dictionary in g.disciples:
			if not area.has_point(Vector2i(d.pos.round())): continue
			match el:
				"wood": d.hp = minf(Person.max_hp(d), d.hp + Person.max_hp(d) * 0.006 * k)
				"earth": d.demon = maxf(0, d.demon - 0.15 * k)
				"metal": for s: String in ["combat", "guard"]: Person.learn(d, s, 0.01 * k)
				"water": d.insight = minf(100, d.insight + 0.12 * k)
			# Whoever has the root for it breathes it in.
			if d.roots[el] >= 40: Cultivation.gain(g, d, Cultivation.need(d) * 0.00005 * k * d.roots[el] / 10.0)
	settle(g)
	_offers(g)

static func problem(g: Dictionary, r: Dictionary, it := {}) -> String:
	if War.on(g) or Roam.on(g): return "Not while you are away"
	if g.enemies: return "Not while we are under attack"
	if not r.done: return "The room has to stand first"
	if it and r.has("spec") and not it.has("legend"): return "This room holds more than that already"
	if it and Refit.element(r) and it.el != Refit.element(r) and it.get("legend", "") != "stone": return "This room was rebuilt for %s" % Data.EL_NAME[Refit.element(r)].to_lower()
	return ""

## Sets an anchor or a material in a room. Whatever was there goes back to the stores. The stone of five colours takes the element it is asked for.
static func place(g: Dictionary, r: Dictionary, id: int, el := "") -> bool:
	var it := find(g, id)
	if it.is_empty() or problem(g, r, it): return false
	take_out(g, r)
	g.vault.erase(it)
	if it.get("legend", "") == "stone": it.el = Refit.element(r) if Refit.element(r) else (el if el else element(r))
	r.anchor = it
	r.erase("power")
	settle(g)
	Sim.say(g, "The %s is set in the %s. It is a room of %s now." % [it.name, Refit.name_of(r).to_lower(), Data.EL_NAME[it.el].to_lower()], "good")
	return true

static func take_out(g: Dictionary, r: Dictionary) -> void:
	if not r.has("anchor"): return
	g.vault.append(r.anchor)
	r.erase("anchor")
	r.erase("power")
	settle(g)

## What the feng shui of a room would be with this one in it.
static func would(g: Dictionary, r: Dictionary, it: Dictionary, el := "") -> int:
	var x := r.duplicate()
	x.anchor = it.duplicate()
	if it.get("legend", "") == "stone": x.anchor.el = Refit.element(r) if Refit.element(r) else (el if el else element(r))
	return FengShui.score(g, x).score

# --- the circle of five ---

## Five rooms, five elements: the whole mountain breathes in a circle, as strongly as the weakest of them. Returns {el: rank}.
## The stone and the hall of five elements stand for one that is missing.
static func circle(g: Dictionary) -> Dictionary:
	var out := {}
	var wild := []
	for r: Dictionary in g.rooms:
		if depth(r) < 0 or not awake(g, r): continue
		if Refit.many(r) or r.get("anchor", {}).get("legend", "") == "stone": wild.append(depth(r))
		elif depth(r) > out.get(element(r), -1): out[element(r)] = depth(r)
	wild.sort()
	for el: String in Data.ELS: if not out.has(el) and wild: out[el] = wild.pop_back()
	return out

## Which anchors are awake, and whether the circle is closed.
static func settle(g: Dictionary) -> void:
	var up: Array = g.rooms.filter(func(r: Dictionary) -> bool: return great(r) and awake(g, r)).map(func(r: Dictionary) -> String: return r.anchor.legend)
	var c := circle(g)
	var n: int = c.values().min() if c.size() == 5 else -1
	var was: int = g.anchors.ring
	var gives := sums(g)
	g.anchors.awake = up
	g.anchors.ring = n
	if gives != sums(g): for d: Dictionary in Person.everyone(g): Arts.tally(g, d)
	if n > was: Sim.say(g, "Wood feeds fire, fire makes earth, earth bears metal, metal carries water, water raises wood. The circle of five is closed 五行归元.", "good")
	elif n < was: Sim.say(g, "The circle of five has weakened." if n >= 0 else "The circle of five is broken.", "bad")

static func ring_plus(n: int) -> Dictionary: return {} if n < 0 else {"qi": 4 + 3 * n, "insight": 0.04 + 0.03 * n, "work": 0.03 + 0.02 * n, "mood": 3 + n}

## What everyone has from the circle, the anchors and the rebuilt rooms.
static func sums(g: Dictionary) -> Dictionary:
	if not g.has("anchors"): return {}
	var out := ring_plus(g.anchors.ring)
	for k: String in g.anchors.awake: for s: String in LEGENDS[k].sums: out[s] = out.get(s, 0.0) + LEGENDS[k].sums[s]
	var more := Refit.sums(g)
	for s: String in more: out[s] = out.get(s, 0.0) + more[s]
	return out

# --- how they come to us ---

static func _tier(g: Dictionary, luck: float) -> int:
	var cap := 1 if g.goal < 8 else 2 if g.goal < 12 else 3 if g.goal < 17 else 4
	var t := 0
	while t < cap and Rng.chance(g.anchors, luck): t += 1
	return t

static func gain(g: Dictionary, it: Dictionary, how: String) -> Dictionary:
	g.vault.append(it)
	g.anchors.found += 1
	Sim.say(g, how % it.name, "good")
	return it

static func _any_left(g: Dictionary) -> String:
	var have := ours(g)
	var left := LEGENDS.keys().filter(func(k: String) -> bool: return not have.has(k))
	return Rng.pick(g.anchors, left) if left else ""

## After a journey, a realm, a beaten captain, a thunder or a war.
static func hook(g: Dictionary, way: String) -> void:
	if not g.has("anchors") or g.goal < OPEN: return
	if g.goal >= LATE and Rng.chance(g.anchors, LUCK[way]):
		var k := _any_left(g)
		if k:
			g.fame += 10
			gain(g, legend(g, k), "Nobody spoke for a while. In the middle of it all lay the %s, and there is only one.")
			return
	if not Rng.chance(g.anchors, WAYS[way] + (0.25 if g.anchors.found == 0 else 0.0)): return
	gain(g, make(g, Rng.pick(g.anchors, Data.ELS), _tier(g, 0.45 if way in ["realm", "war"] else 0.32)), {"trip": "At the bottom of a sack, wrapped in three shirts: the %s.", "realm": "The realm let go of one thing more: the %s.",
		"captain": "Their captain carried it in a lead box: the %s.", "thunder": "Where the lightning struck, something was left in the glass: the %s.", "war": "Under the floor of their great hall lay the %s."}[way])

static func _offers(g: Dictionary) -> void:
	var o: Dictionary = g.anchors.offer
	if o and g.time >= o.until:
		g.anchors.offer = {}
		return
	if o or g.time < g.anchors.next or g.goal < OPEN or g.enemies: return
	g.anchors.next = g.time + Rng.i(g.anchors, 5, 9) * Data.DAY
	var it := make(g, _wanted(g), _tier(g, 0.4))
	# One in five is not what the seller says it is, and the price is a little too good.
	var lie: bool = it.tier > 0 and Rng.chance(g.anchors, 0.2)
	var says: int = it.tier
	if lie: it = make(g, it.el, it.tier - 1)
	g.anchors.offer = {"what": it, "says": says, "price": roundi(WORTH[says] * Rng.between(g.anchors, 1.0, 1.3) * (0.8 if lie else 1.0)), "until": g.time + 2 * Data.DAY}
	Sim.say(g, "Somebody at the gate has a thing full of one element to sell, and keeps it under their coat.", "info")

## Sellers hear what a sect is short of, about half of the time.
static func _wanted(g: Dictionary) -> String:
	var line: Array = Data.ELS.duplicate()
	line.sort_custom(func(a: String, b: String) -> bool: return goods(g, a).size() < goods(g, b).size())
	return line[0] if Rng.chance(g.anchors, 0.5) else Rng.pick(g.anchors, Data.ELS)

static func says(o: Dictionary) -> String: return name_of(o.what.el, o.says)

static func buy(g: Dictionary) -> bool:
	var o: Dictionary = g.anchors.offer
	if o.is_empty() or g.stock.spirit < o.price: return false
	g.stock.spirit -= o.price
	g.anchors.offer = {}
	g.vault.append(o.what)
	g.anchors.found += 1
	if o.what.tier < o.says: Sim.say(g, "Out of its cloth it is only a %s. The seller is already over the hill." % o.what.name, "bad")
	else: Sim.say(g, "The %s is ours, and it is what they said it was." % o.what.name, "good")
	return true

static func press_problem(g: Dictionary, el: String) -> String:
	if g.cores.get(el, 0) < CORES: return "%d of %d beast cores" % [g.cores.get(el, 0), CORES]
	return "" if g.stock.spirit >= PRESS else "Needs %d spirit stones" % PRESS

## Three beast cores of one element, pressed until they stop being three.
static func press(g: Dictionary, el: String) -> bool:
	if press_problem(g, el): return false
	g.cores[el] -= CORES
	g.stock.spirit -= PRESS
	gain(g, make(g, el, 0), "Three beast cores went into the mould, and one thing came out: the %s.")
	return true

# --- three into one, and one into another ---

static func same(g: Dictionary, a: Dictionary) -> Array: return goods(g, a.essence).filter(func(x: Dictionary) -> bool: return x.tier == a.tier)

static func fuse_odds(g: Dictionary, a: Dictionary) -> int:
	var hand := 0.0
	for d: Dictionary in g.disciples: hand = maxf(hand, d.skills.craft)
	return clampi(70 - 10 * a.tier + int(hand * 2), 10, 95)

## The anchor that three primal ones may become, or "".
static func _above(g: Dictionary, el: String) -> String:
	for k: String in LEGENDS: if k != "stone" and LEGENDS[k].el == el and not ours(g).has(k): return k
	return ""

static func fuse_problem(g: Dictionary, a: Dictionary) -> String:
	if a.tier >= 4 and _above(g, a.essence) == "": return "Nothing is above it"
	if same(g, a).size() < 3: return "Needs three alike"
	return "" if g.stock.spirit >= FUSE[a.tier] else "Needs %d spirit stones" % FUSE[a.tier]

## Returns 1 when it worked, 0 when one of the three was lost, -1 when it could not be tried.
static func fuse(g: Dictionary, id: int) -> int:
	var a := find(g, id)
	if a.is_empty() or a.has("legend") or fuse_problem(g, a): return -1
	g.stock.spirit -= FUSE[a.tier]
	var three := same(g, a).slice(0, 3)
	if not Rng.chance(g.anchors, fuse_odds(g, a) / 100.0):
		g.vault.erase(three[2])
		Sim.say(g, "The third %s cracked in the fire. Two are left." % a.name, "bad")
		return 0
	for x: Dictionary in three: g.vault.erase(x)
	gain(g, make(g, a.el, a.tier + 1) if a.tier < 4 else legend(g, _above(g, a.essence)), "Three became one, and it is more than three: the %s.")
	return 1

static func turn_problem(g: Dictionary, a: Dictionary) -> String: return "" if g.stock.spirit >= TURN[a.tier] else "Needs %d spirit stones" % TURN[a.tier]

## Along the circle: wood into fire, fire into earth, and on.
static func turn(g: Dictionary, id: int) -> bool:
	var a := find(g, id)
	if a.is_empty() or a.has("legend") or turn_problem(g, a): return false
	g.stock.spirit -= TURN[a.tier]
	var was: String = a.name
	a.el = Data.GENERATES[a.el]
	a.essence = a.el
	a.kind = KINDS[a.el].kind
	a.name = name_of(a.el, a.tier)
	Sim.say(g, "The %s burned down, or grew, or sank, and is the %s now." % [was, a.name], "good")
	return true
