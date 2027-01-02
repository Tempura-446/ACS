class_name Larder
## What the sect eats and what its fields bring, worked out from the same numbers the valley runs on. It changes nothing:
## it is there so that the master can see, before opening the gate, how many mouths the land can feed.

const EATS := 45.0  ## how much hunger a day brings, awake by day and asleep by night
const BOWL := 70.0  ## what a warm meal fills
const RAW := 40.0  ## what a handful of raw rice fills
const POT := 0.75  ## rice in one bowl: three measures make four
const IDLE := 0.5  ## days a terrace waits for hands between harvest and sowing

## Rice needed each day: cooked if there is a kitchen, and what the outer court eats.
static func eats(g: Dictionary, cooked: bool) -> float:
	var v := 0.0
	for d: Dictionary in g.disciples: v += _mouth(d)
	return v / (BOWL / POT if cooked else RAW) + float(g.outer.n)

static func _mouth(d: Dictionary) -> float:
	if d.traits.has("toolborn"): return 0.0
	return EATS * [1.0, 0.85, 0.6, 0.3][mini(3, Person.realm(d))] * (1.0 - minf(0.8, Person.sum(d, "hunger"))) * (1.4 if d.traits.has("gluttonous") else 1.0)

## Rice each day from terraces that are tended, as warm as they are today, and from the hands of the outer court.
static func brings(g: Dictionary) -> float:
	var v := 0.0
	for r: Dictionary in g.rooms:
		if r.type != "field" or not r.done: continue
		var pace: float = Hardship.mod(g, "field", 1.0) * Climate.growth(Climate.air(g, r)) * FengShui.power(g, r)
		if pace > 0.02: v += 14.0 / (2.2 / pace + IDLE)
	if Outer.open(g): v += float(g.outer.jobs.get("farm", 0)) * Outer.JOBS.farm.per
	return v

static func cooked(g: Dictionary) -> bool: return Halls.has_room(g, "kitchen")

## How many people the land feeds as things stand.
static func feeds(g: Dictionary) -> int:
	return int(maxf(0, brings(g) - g.outer.n) / (EATS / (BOWL / POT if cooked(g) else RAW)))

## How many days the stores last if nothing more came in.
static func lasts(g: Dictionary) -> float:
	var full: float = g.stock.meals * BOWL + g.stock.rice * (BOWL / POT if cooked(g) else RAW)
	return full / maxf(1, eats(g, true) * BOWL / POT)

## What is running out: food for less than three days, or a store that has sunk far below what we said we would keep.
static func low(g: Dictionary) -> Array:
	var out := []
	if lasts(g) < 3: out.append("rice")
	for res: String in ["spirit", "wood", "stone"]: if g.targets[res] > 0 and g.stock[res] < g.targets[res] * 0.2: out.append(res)
	if g.stock.herbs < 3 and Halls.has_room(g, "alchemy"): out.append("herbs")
	return out

## How full a shelf is, from 0 to 1. Food is measured in days, goods by what we said we would keep.
static func full(g: Dictionary, res: String) -> float:
	match res:
		"rice": return clampf(lasts(g) / 10.0, 0, 1)
		"meals": return clampf(g.stock.meals / maxf(4, g.disciples.size() * 2.0), 0, 1)
	return clampf(g.stock[res] / maxf(1, float(g.targets.get(res, 20)) if g.targets.get(res, 1) > 0 else 60.0), 0, 1)
