class_name Travel
## How people get about 行旅: on foot, on horseback, in a carriage, or standing on their own blade. On the wide map the party picks the
## fastest way it has unless the master says otherwise; at home whoever can fly does so when the way is long.
## g.stable: {horses, carts}. A trip carries its way of travelling as t.ride.

const RIDES := {
	"foot": {"name": "On foot 步行", "fast": 1.0},
	"carriage": {"name": "By carriage 马车", "fast": 1.25, "text": "One carriage and one horse for up to four, and room for more goods."},
	"horse": {"name": "On horseback 骑马", "fast": 1.5, "text": "A horse for everybody."},
	"pair": {"name": "Two to a sword 携人御剑", "fast": 1.7, "text": "Whoever can fly takes along one who cannot."},
	"crane": {"name": "On a cloud crane 乘鹤", "fast": 1.9, "text": "Two to a crane, from our station."},
	"roc": {"name": "On a mountain roc 乘鹏", "fast": 2.0, "text": "Up to eight in one cabin, and room for more goods."},
	"sword": {"name": "On the sword 御剑", "fast": 2.2, "text": "From Foundation on, with a weapon to stand on."},
	"void": {"name": "Through the void 踏虚", "fast": 40.0, "text": "Somebody at Void Refining takes the others by the hand. They are there in two hours, however far it is."},
}
const PRICE := {"horses": {"spirit": 6, "rice": 10}, "carts": {"wood": 30, "ore": 6}}
const SEATS := 4
const LONG := 13  ## tiles from which a flier at home does not bother to walk
const MOST := 12

static func fresh(g: Dictionary) -> void:
	if not g.has("stable"): g.stable = {"horses": 0, "carts": 0}

static func flies(d: Dictionary) -> bool:
	return Person.realm(d) >= 2 and not d.get("downed", false) and not d.get("gear", {}).get("weapon", {}).is_empty()

static func _used(g: Dictionary, what: String) -> int:
	var n := 0
	for t: Dictionary in g.get("region", {}).get("trips", []):
		if t.get("ride", "") == "carriage": n += 1
		elif t.get("ride", "") == "horse" and what == "horses": n += t.party.size()
	return n

static func spare(g: Dictionary, what: String) -> int: return maxi(0, g.get("stable", {}).get(what, 0) - _used(g, what))

## Every way these people could go, slowest first.
static func ways(g: Dictionary, party: Array) -> Array:
	var out := ["foot"]
	if party.is_empty(): return out
	var fly: int = party.filter(flies).size()
	if party.size() <= SEATS and spare(g, "carts") > 0 and spare(g, "horses") > 0: out.append("carriage")
	if spare(g, "horses") >= party.size(): out.append("horse")
	if fly < party.size() and fly * 2 >= party.size(): out.append("pair")
	for k: String in ["crane", "roc"]: if Relay.carries(g, k, party.size()): out.append(k)
	if fly == party.size(): out.append("sword")
	if party.size() <= SEATS and party.any(func(d: Dictionary) -> bool: return d.stage >= Beyond.LIST.home.stage and not d.get("downed", false)): out.append("void")
	return out

## What they choose by themselves. A trader takes the carriage if there is one, since it is the goods that pay.
static func best(g: Dictionary, party: Array, aim := "", own := false) -> String:
	var all := ways(g, party)
	if own: return "void" if "void" in all else ("sword" if "sword" in all else "foot")
	return "carriage" if aim == "trade" and "carriage" in all else all[-1]

static func pick(g: Dictionary, party: Array, aim: String, own: bool, wish: String) -> String:
	return wish if wish in ways(g, party) else best(g, party, aim, own)

static func hours(n: int, ride: String) -> int: return maxi(2, ceili(n / RIDES.get(ride, RIDES.foot).fast))

## How many people's worth of goods goes along.
static func load_of(ride: String, people: int) -> int: return people + (2 if ride in ["carriage", "roc"] else 0)

static func buy_problem(g: Dictionary, what: String) -> String:
	if g.stable[what] >= MOST: return "The stable is full"
	return "" if Sim.can_afford(g, PRICE[what]) else "Costs %s" % Sim.cost_text(PRICE[what])

static func buy(g: Dictionary, what: String) -> bool:
	if buy_problem(g, what): return false
	Sim.pay(g, PRICE[what])
	g.stable[what] += 1
	Sim.say(g, "A horse for the stable. It has already bitten somebody." if what == "horses" else "A carriage stands behind the store, and smells of new wood.", "good")
	return true

## At home: a long way ahead, and a sword to stand on.
static func start(d: Dictionary) -> void:
	if d.task.get("path", []).size() >= LONG and d.task.get("kind", "") not in ["fight", "wander"] and flies(d): d.task.air = true
	if d.task.get("path", []).size() < RIDE or d.task.get("kind", "") in ["fight", "flee"]: return
	var on := steed(d)
	if not on: return
	d.task.steed = on
	if on in ["crane", "bird", "dragon"]: d.task.air = true
	else: d.task.erase("air")

## Whoever has risen to elder, and the master, ride their own beast at home once it is grown 坐骑. A crane flies.
const RIDE := 8
static func steed(d: Dictionary) -> String:
	var b: Dictionary = d.get("gear", {}).get("beast", {})
	if b.is_empty() or b.get("duty", "") == "guard" or b.get("tier", 1) < 2 or d.get("rank", 0) < 3 and not Myself.is_me(d): return ""
	return b.kind

static func riding(d: Dictionary) -> bool: return d.get("task", {}).get("steed", "") != "" and d.task.get("path", []).size() > 1 and not d.get("downed", false)

static func aloft(d: Dictionary) -> bool: return d.get("task", {}).get("air", false) and d.task.get("path", []).size() > 1 and not d.get("downed", false)
