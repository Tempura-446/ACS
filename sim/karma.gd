class_name Karma
## Cause and effect 因果: the few decisions that weigh something, what comes of them days later, and how much a sect can take.
##
## The questions themselves are tales (see Tales.LIST, "matter" and "due"). Here is when they come, which small things
## settle themselves, what a decision leaves hanging over everybody for some days, and the falls of the gate.
##
## g.karma: on (matters come, small things settle), toll (a game made for danger: thin stores, an early attack, and a gate that
## can fall for good), ask (small things are asked after all), tend (every fire is tended by hand), next (the next matter),
## yokes ([{k, v, until}]), falls (how often the gate has fallen), n (matters decided)

const EVERY := [2.2, 3.2]  ## days between two matters
const STAND := [5, 3, 2]  ## the fall that ends the sect: Gentle, True, Merciless
const FIRST := [8.0, 5.0, 4.0]  ## the day of the first attack
const FEWER := [0.85, 0.65, 0.5]  ## what is left of the usual stores on the first morning
const GRIP := [1.5, 3.0, 3.3]  ## how much more an attack weighs, once the first weeks are over
const REST := 6  ## days in which nobody comes back after the gate has fallen
const HEAVY := ["then", "recruit", "raid", "storm", "wed", "duel", "betray", "release", "depart", "partways", "part", "house", "gone", "relic", "student"]
const LIGHT := ["manuscript", "herbs", "quarrel", "rain", "merchant", "comet"]  ## of the older events, those anybody could settle
const YOKES := {
	"work": ["everyone works %d%% faster for %d days", "everyone works %d%% slower for %d days"],
	"qi": ["Qi gathers %d%% faster for %d days", "Qi gathers %d%% slower for %d days"],
	"grow": ["fields grow %d%% faster for %d days", "fields grow %d%% slower for %d days"],
	"raid": ["attackers are %d%% stronger for %d days", "attackers are %d%% weaker for %d days"],
}

static func fresh(g: Dictionary) -> void:
	if not g.has("karma"): g.karma = {"on": false, "toll": false, "ask": false, "tend": false, "next": 0, "yokes": [], "falls": 0, "n": 0}

static func on(g: Dictionary) -> bool: return g.karma.on
static func toll(g: Dictionary) -> bool: return g.karma.toll

## A new sect: little in the stores, and not long until somebody comes to look at it.
static func begin(g: Dictionary) -> void:
	g.karma.merge({"on": true, "toll": true, "next": int(0.9 * Data.DAY)}, true)
	for res: String in ["wood", "stone", "rice", "meals", "herbs"]: g.stock[res] = roundi(g.stock[res] * FEWER[g.hard])
	g.next_raid = int(FIRST[g.hard] * Data.DAY)

## A sect from before all this. It gets the decisions, but nobody changes what it has to survive.
static func join(g: Dictionary) -> void:
	g.karma.merge({"on": true, "next": int(g.time) + Data.DAY}, true)

# --- when ---

static func _busy(g: Dictionary) -> bool:
	return g.event or g.trib or g.bout or g.enemies or g.disciples.is_empty() or War.on(g) or Roam.here(g) or not _quiet_gate(g)

static func _quiet_gate(g: Dictionary) -> bool:
	return not g.guests.any(func(u: Dictionary) -> bool: return u.stage == "in")

## Once an hour: what comes back comes when it is due, by daylight, and one thing at a time.
static func hourly(g: Dictionary) -> void:
	g.karma.yokes = g.karma.yokes.filter(func(y: Dictionary) -> bool: return y.until > g.time)
	var work := mod(g, "work")
	for d: Dictionary in Person.everyone(g): if work != 1.0 or d.has("yoke"): d.yoke = work
	# Whoever wants to know what is coming hears of it early enough to do something.
	if toll(g) and not g.enemies and not g.raid_warned and g.karma.get("heard", -1) != g.next_raid and not Heaven.great(g) and g.next_raid - g.time < 2.5 * Data.DAY:
		g.karma.heard = g.next_raid
		Sim.say(g, "Birds are going up beyond the pass. Something is gathering, and will be here in about two days.", "bad")
	if not on(g) or _busy(g): return
	var h := int(Brain.hour(g))
	if h < 7 or h > 20 or g.time - g.get("heard", -9999) < 4 * Data.HOUR: return
	for x: Dictionary in g.later:
		if x.at > g.time or not Tales.LIST[x.id].at == "due": continue
		g.later.erase(x)
		var e := {"sect": x.get("sect", "")}
		if g.disciples.any(func(d: Dictionary) -> bool: return d.id == x.who): e.who = x.who
		if e.sect and not g.sects.has(e.sect): return
		return Tales.begin(g, [x.id], e)
	if g.time < g.karma.next or g.raid_warned and g.next_raid - g.time < Data.DAY / 2: return
	g.karma.next = g.time + int(Rng.between(g, EVERY[0], EVERY[1]) * Data.DAY)
	var day := int(g.time / Data.DAY)
	var ids := Tales.pool(g, "matter").filter(func(id: String) -> bool: return day >= Tales.LIST[id].get("day", 0) and day <= Tales.LIST[id].get("till", 9999))
	if not g.told.has("tracks") and "tracks" in ids: ids = ["tracks"]
	Tales.begin(g, ids, {})

## How large the stakes are by now: stores grow, and so does what is asked of them.
static func scale(g: Dictionary) -> float: return 1.0 + minf(60.0, g.time / float(Data.DAY)) * 0.1

# --- what settles itself ---

## Whether this question is one that somebody else can answer.
static func small(g: Dictionary) -> bool:
	if not on(g) or g.karma.ask or not g.event: return false
	var e: Dictionary = g.event
	if e.id in LIGHT: return true
	if e.id == "concord": return e.what not in ["meet", "doom"] and not e.has("vein")
	if not Tales.LIST.has(e.id) or Roam.here(g): return false
	var t: Dictionary = Tales.LIST[e.id]
	return not t.has("ask") and t.at not in ["matter", "due", "roam", "past"] and not t.options.any(_heavy)

static func _heavy(o: Dictionary) -> bool:
	return HEAVY.any(func(k: String) -> bool: return k != "then" and o.has(k)) or _heavy(o.win) or _heavy(o.fail) if o.has("chance") else HEAVY.any(func(k: String) -> bool: return k != "then" and o.has(k))

## Whoever it concerns answers it the way they are.
static func settle(g: Dictionary) -> void:
	var v := Events.view(g)
	var d := Person.find(g, g.event.get("who", -1))
	if d.is_empty() or Myself.is_me(d): d = Person.someone(g)
	var best := Roam.lean(g, v, d)
	var did: String = v.options[best][0]
	var heard: int = g.get("heard", -9999)
	Events.choose(g, best)
	g.event = {}
	g.heard = heard
	g.standing.did.append({"t": g.time, "text": v.title, "how": did})
	Sim.say(g, "%s. %s settled it: %s." % [v.title, Lives.short(d), did[0].to_lower() + did.substr(1)], "info")

# --- what hangs over everybody ---

static func yoke(g: Dictionary, k: String, v: float, days: float) -> void:
	g.karma.yokes.append({"k": k, "v": v, "until": g.time + int(days * Data.DAY)})

static func mod(g: Dictionary, k: String) -> float:
	var v := Deeds.mod(g, k)
	for y: Dictionary in g.karma.yokes: if y.k == k and y.until > g.time: v *= y.v
	return clampf(v, 0.3, 2.5)

static func yoke_text(k: String, v: float, days: float) -> String:
	return YOKES[k][0 if v > 1 else 1] % [roundi(absf(v - 1) * 100), maxi(1, ceili(days))]

## What we have set going and not yet heard the end of, the soonest first: [text, days].
static func threads(g: Dictionary) -> Array:
	var out: Array = g.later.filter(func(x: Dictionary) -> bool: return Tales.LIST[x.id].has("omen")).map(func(x: Dictionary) -> Array:
		return [Tales.LIST[x.id].omen.replace("{sect}", Sects.ALL[x.sect].name if x.get("sect", "") else "sect"), maxi(0, int((x.at - g.time) / Data.DAY))])
	out.sort_custom(func(a: Array, b: Array) -> bool: return a[1] < b[1])
	return out

static func when(days: int) -> String: return "Any day now" if days < 1 else "In a few days" if days < 5 else "Not for a while"

# --- the gate ---

## How much heavier attacks are in a game made for danger. The first one is small, and the weight grows until the third week.
static func grip(g: Dictionary) -> float:
	return lerpf(1.0, GRIP[g.hard], clampf(g.time / (20.0 * Data.DAY), 0, 1)) if toll(g) else 1.0

## The first bands are small, but they never come alone.
static func pack(g: Dictionary) -> int: return [0, 1, 2][g.hard] if toll(g) and g.raids < 3 else 0

static func left(g: Dictionary) -> int: return STAND[g.hard] - g.karma.falls

## An attack that nobody beat back has broken the gate when half of us are on the ground, or walked off with what is ours.
static func broken(g: Dictionary) -> bool:
	return g.band.get("lost", false) or g.disciples.filter(func(d: Dictionary) -> bool: return d.downed).size() * 2 >= g.disciples.size()

## The gate did not hold. Each fall costs more than the one before, and the last one ends it.
static func fell(g: Dictionary) -> void:
	if not toll(g) or g.lost: return
	g.karma.falls += 1
	wreck(g)
	for res: String in ["rice", "meals", "herbs", "spirit"]: g.stock[res] = int(g.stock[res] * 0.75)
	yoke(g, "work", 0.8, 5)
	if g.karma.falls >= 2:
		wreck(g)
		var some: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return not Myself.is_me(d))
		if some and g.hard and g.karma.falls < STAND[g.hard]:
			var d: Dictionary = Rng.pick(g, some)
			Sim.say(g, "%s was taken when the gate fell, and nobody saw which way they went." % d.name, "bad")
			Person.remove(g, d, false)
	g.karma.quiet = int(g.time) + REST * Data.DAY
	g.next_raid = maxi(g.next_raid, g.karma.quiet)
	# A defeat is not a famine as well: whoever lies wounded is carried in and fed.
	for d: Dictionary in g.disciples:
		if d.downed:
			d.food = maxf(d.food, 55)
			d.hp = maxf(d.hp, Person.max_hp(d) * 0.2)
	if left(g) <= 0:
		g.lost = true
		Sim.say(g, "The gate fell once too often. Whoever could still walk went down the stair in the dark.", "bad")
	else: Sim.say(g, warning(g), "bad")

## Nobody climbs up here again while there is nothing left to take, whatever else has been set in motion.
static func spared(g: Dictionary) -> bool:
	if g.time < g.next_raid or g.time >= g.karma.get("quiet", 0): return false
	g.next_raid = g.karma.quiet
	g.raid_warned = false
	return true

static func warning(g: Dictionary) -> String:
	return "The gate has fallen. If it falls once more, the sect is lost." if left(g) == 1 else "The gate has fallen. The sect can bear that %d more times." % (left(g) - 1)

static func standing(g: Dictionary) -> String:
	return "If the gate falls once more, the sect is lost" if left(g) == 1 else "The gate has fallen %s. We can bear %d more" % ["once" if g.karma.falls == 1 else "%d times" % g.karma.falls, left(g) - 1]

## A won fight mends one fall.
static func held(g: Dictionary) -> void:
	if g.karma.falls > 0:
		g.karma.falls -= 1
		Sim.say(g, "We held, and people have begun to believe in the gate again.", "good")

static func wreck(g: Dictionary) -> void:
	var some: Array = g.rooms.filter(func(r: Dictionary) -> bool: return r.done and r.type != "great")
	if some.is_empty(): return
	var r: Dictionary = Rng.pick(g, some)
	r.done = false
	r.harm = 0.0
	r.progress = 0.45
	Sim.say(g, "The %s lies in ruins. It must be rebuilt." % Data.ROOMS[r.type].name.to_lower(), "bad")
	for d: Dictionary in g.disciples: if d.task.get("room", -1) == r.id: d.task = {}
