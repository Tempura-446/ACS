class_name Deeds
## Deeds within reach 近功: three small things the sect could do next, always three that fit what it is already able to do.
##
## The great goals are days apart. Between them there is a ladder of ordinary firsts, tens and hundreds: the tenth pill, the
## third roof with two storeys, the first wedding. Whatever is nearest is shown, a small gift comes with each, and
## every fourth one is a stroke of fortune 机缘: one of three things to choose, and most of those are kept for good.
##
## g.deeds: rung {track: how many of its steps are done}, now (the three shown), done, luck (choices not yet made, [[k, k, k]]),
## boons {k: how often}, book ([[track, step, day]], the newest first), rng

const SHOWN := 3
const EVERY := 4  ## a stroke of fortune after this many deeds

## track: [name, what to do, the steps, from which goal on it is offered, what the gift is made of]
const LIST := {
	"folk": ["More bowls on the table", "Have %d people in the sect", [5, 8, 12, 18, 26, 36, 50, 70, 100], 0, "rice"],
	"rooms": ["Smoke from many chimneys", "Have %d buildings standing", [7, 10, 14, 19, 25, 32, 40, 50, 65], 3, "wood"],
	"brew": ["The pill book", "Refine %d pills", [3, 8, 16, 30, 50, 80, 120, 200], 6, "herbs"],
	"craft": ["The maker's mark", "Make %d weapons, robes or charms", [2, 6, 12, 22, 36, 60, 100], 8, "ore"],
	"raids": ["They went home again", "Beat back %d attacks", [1, 2, 4, 6, 9, 13, 18, 25], 6, "spirit"],
	"trips": ["Dust on our shoes", "Bring %d parties home", [1, 3, 6, 10, 15, 22, 30, 45], 3, "spirit"],
	"tasks": ["A good word in the villages", "Finish %d missions", [1, 4, 8, 14, 22, 32, 50], 4, "spirit"],
	"steps": ["Every breath a step", "Rise %d stages in cultivation between us", [3, 8, 15, 25, 38, 55, 80, 120, 180], 4, "herbs"],
	"base": ["Pillars of the house", "Have %d people at Foundation or above", [1, 2, 4, 7, 11, 16, 25], 8, "spirit"],
	"gold": ["Lights that do not go out", "Have %d people with a golden core", [1, 2, 4, 7, 12], 16, "spirit"],
	"wise": ["They read at night", "Bring %d people to 50 insight", [1, 3, 6, 10, 16, 25], 8, "herbs"],
	"hands": ["A trade is worth a field", "Bring %d people to skill 10 in anything", [1, 3, 6, 10, 16, 25, 40], 4, "wood"],
	"friends": ["Two cups, one pot", "Have %d pairs of close friends", [1, 4, 8, 15, 25, 40, 70], 2, "rice"],
	"wed": ["Red paper on the door", "Have %d married couples", [1, 2, 4, 6, 10], 5, "rice"],
	"fame": ["What they say at the inn", "Reach a fame of %d", [15, 40, 80, 140, 220, 320, 450, 700], 4, "spirit"],
	"land": ["Banners in the wind", "Hold %d places beyond the valley", [1, 2, 3, 5, 7], 8, "stone"],
	"ally": ["Tea with the neighbours", "Be on good terms with %d sects", [1, 2, 4, 6, 9], 5, "spirit"],
	"spells": ["Fire at the fingertips", "Know %d spells between us", [1, 4, 9, 16, 26, 40], 8, "herbs"],
	"casts": ["Not only for show", "Cast %d spells", [5, 20, 50, 100, 200], 9, "herbs"],
	"arts": ["Names of our own", "Write %d arts of our own", [1, 3, 6, 10, 16], 11, "spirit"],
	"raised": ["A second storey", "Raise %d buildings by a grade", [1, 3, 6, 10, 16], 7, "stone"],
	"courts": ["Walls that keep the quiet", "Close %d courts", [1, 2, 4, 6], 6, "stone"],
	"realms": ["Through the crack in the air", "Walk %d secret realms", [1, 2, 4, 7, 11], 9, "spirit"],
	"beasts": ["Paws on the stair", "Keep %d spirit beasts", [1, 2, 4, 7, 11], 9, "rice"],
	"lessons": ["The master's voice", "Hold %d lectures", [1, 4, 10, 20, 35], 8, "herbs"],
	"prayers": ["Somebody was listening", "Answer %d prayers", [1, 4, 10, 20, 35], 9, "rice"],
}
## How the first step reads where it is a single one.
const ONE := {
	"raids": "Beat back an attack", "trips": "Bring a party home", "tasks": "Finish a mission", "base": "Bring somebody to Foundation",
	"gold": "Form a golden core", "wise": "Bring somebody to 50 insight", "hands": "Bring somebody to skill 10 in anything",
	"friends": "See two people become close friends", "wed": "Hold a wedding", "land": "Hold a place beyond the valley",
	"ally": "Be on good terms with another sect", "spells": "Learn a spell", "arts": "Write an art of our own",
	"raised": "Raise a building by a grade", "courts": "Close a court", "realms": "Walk a secret realm", "beasts": "Keep a spirit beast",
	"lessons": "Hold a lecture", "prayers": "Answer a prayer",
}
## What one step up is worth, and how much more every further one.
const WORTH := {"rice": [14, 8], "wood": [14, 8], "stone": [12, 8], "herbs": [6, 4], "ore": [6, 4], "spirit": [3, 2]}

## Strokes of fortune: [name, what it does, whether it is kept for good]. %s is a number.
const BOONS := {
	"work": ["Steady hands", "Everyone works %d%% faster, for good", 4],
	"qi": ["A deeper breath", "Qi gathers %d%% faster for everyone, for good", 4],
	"grow": ["Black earth", "Fields and gardens grow %d%% faster, for good", 7],
	"raid": ["A name to be careful of", "Attackers are %d%% weaker, for good", 4],
	"insight": ["The page that was missing", "Everyone's insight +%d", 7],
	"loyal": ["A night nobody forgets", "Everyone's loyalty +%d", 6],
	"stones": ["A jar under the floor", "Spirit stones: %d", 14],
	"gear": ["Something in the river", "A fine piece of gear, better than we could make", 0],
	"herbs": ["The slope after the rain", "%d herbs, and three rare ones", 14],
	"past": ["Bright eyes in the crowd", "Somebody gifted walks up to the gate within a day", 0],
}
const KEPT := ["work", "qi", "grow", "raid"]
const MOST := 6  ## how often one of those can come

static func fresh(g: Dictionary) -> void:
	if g.has("deeds"): return
	g.deeds = {"rung": {}, "now": [], "done": 0, "luck": [], "boons": {}, "book": [], "rng": hash(int(g.seed) * 97 + 2501) & 0xffffffff}
	# A sect from before this was thought of has done what it has done.
	if g.time > 0: for k: String in LIST: g.deeds.rung[k] = LIST[k][2].filter(func(n: int) -> bool: return have(g, k) >= n).size()

# --- counting ---

static func have(g: Dictionary, k: String) -> int:
	var folk := Person.everyone(g)
	var some := func(f: Callable) -> int: return folk.filter(f).size()
	match k:
		"folk": return folk.size()
		"rooms": return g.rooms.filter(func(r: Dictionary) -> bool: return r.done).size()
		"brew": return folk.reduce(func(v: int, d: Dictionary) -> int: return v + d.brewed, 0)
		"craft": return g.crafted
		"raids": return g.raids
		"trips": return g.region.done
		"tasks": return g.tasks_done
		"steps": return folk.reduce(func(v: int, d: Dictionary) -> int: return v + d.stage, 0)
		"base": return some.call(func(d: Dictionary) -> bool: return d.stage >= 4)
		"gold": return some.call(func(d: Dictionary) -> bool: return Person.realm(d) >= 2)
		"wise": return some.call(func(d: Dictionary) -> bool: return d.insight >= 50)
		"hands": return some.call(func(d: Dictionary) -> bool: return d.skills.values().any(func(v: float) -> bool: return v >= 10))
		"friends": return folk.reduce(func(v: int, d: Dictionary) -> int: return v + Person.friends(d), 0) / 2
		"wed": return some.call(func(d: Dictionary) -> bool: return d.partner >= 0 and d.has("wed")) / 2
		"fame": return int(g.fame)
		"land": return Region.held(g).size()
		"ally": return g.sects.values().filter(func(s: Dictionary) -> bool: return s.rel >= 25).size()
		"spells": return folk.reduce(func(v: int, d: Dictionary) -> int: return v + d.spells.size(), 0)
		"casts": return g.casts
		"arts": return g.written
		"raised": return g.rooms.filter(func(r: Dictionary) -> bool: return r.done and Works.grade(r) >= 2).size()
		"courts": return g.courts.filter(func(c: Dictionary) -> bool: return Precinct.closed(g, c)).size()
		"realms": return g.realms
		"beasts": return Beasts.all(g).size()
		"lessons": return g.lecture.held
		"prayers": return g.faith.answered
	return 0

static func rung(g: Dictionary, k: String) -> int: return g.deeds.rung.get(k, 0)

## How many the next step asks for, or 0 when a track has come to its end.
static func need(g: Dictionary, k: String) -> int:
	var steps: Array = LIST[k][2]
	return steps[rung(g, k)] if rung(g, k) < steps.size() else 0

static func text(g: Dictionary, k: String) -> String:
	var n := need(g, k)
	return ONE[k] if n == 1 and ONE.has(k) else LIST[k][1] % n if n else ""

static func share(g: Dictionary, k: String) -> float:
	var n := need(g, k)
	return clampf(have(g, k) / float(n), 0, 1) if n else 1.0

static func gift(g: Dictionary, k: String) -> Dictionary:
	var what: String = LIST[k][4]
	return {what: WORTH[what][0] + WORTH[what][1] * rung(g, k)}

# --- choosing which three ---

static func _open(g: Dictionary, k: String) -> bool:
	if g.goal < LIST[k][3] or need(g, k) == 0: return false
	match k:
		"trips", "land": return Region.open(g)
		"tasks": return Halls.open(g)
		"brew": return Halls.has_room(g, "alchemy")
		"craft": return Halls.has_room(g, "forge") or Halls.has_room(g, "loom")
		"prayers": return Faith.open(g)
		"wise": return Halls.has_room(g, "library")
		"casts": return have(g, "spells") > 0
		"lessons": return Lineage.grade(g) > 0
	return true

## Fills the empty places with whatever is nearest, but never two of the same kind of gift where it can be helped.
static func fill(g: Dictionary) -> void:
	var now: Array = g.deeds.now
	now.assign(now.filter(func(k: String) -> bool: return LIST.has(k) and _open(g, k)))
	while now.size() < SHOWN:
		var rest: Array = LIST.keys().filter(func(k: String) -> bool: return not k in now and _open(g, k))
		if rest.is_empty(): return
		var same: Array = now.map(func(k: String) -> String: return LIST[k][4])
		var last: String = g.deeds.book[0][0] if g.deeds.book else ""
		var score := {}
		for k: String in rest: score[k] = share(g, k) - (0.25 if LIST[k][4] in same else 0.0) - (0.4 if k == last else 0.0) - rung(g, k) * 0.04 + Rng.f(g.deeds) * 0.3
		now.append(rest.reduce(func(a: String, b: String) -> String: return a if score[a] >= score[b] else b))

## The one that is nearest to being done.
static func nearest(g: Dictionary) -> String:
	return g.deeds.now.reduce(func(a: String, b: String) -> String: return a if share(g, a) >= share(g, b) else b) if g.deeds.now else ""

## Where to go for it, in the words of Goals.next.
static func where(k: String) -> String:
	return {"folk": "people", "rooms": "page:build", "brew": "stores:Pills", "craft": "stores:Armoury", "raids": "battle", "trips": "world", "tasks": "board", "steps": "people", "base": "people", "gold": "people", "wise": "people", "hands": "people",
		"friends": "people", "wed": "people", "fame": "board", "land": "world", "ally": "world", "spells": "people", "casts": "people", "arts": "people", "raised": "page:build", "courts": "page:courts", "realms": "world", "beasts": "page:beasts", "lessons": "page:teach", "prayers": "page:faith"}[k]

# --- the hours ---

static func hourly(g: Dictionary) -> void:
	if g.goal < 2 or War.on(g): return
	fill(g)
	for k: String in g.deeds.now.duplicate():
		if have(g, k) < need(g, k): continue
		_reach(g, k)
		return  # one an hour: each of them deserves its own line

static func _reach(g: Dictionary, k: String) -> void:
	var what := text(g, k)
	var got := gift(g, k)
	for res: String in got:
		if res == "spirit": Market.earn(g, "Gifts", got[res])
		else: g.stock[res] += got[res]
	g.deeds.book.push_front([k, rung(g, k), int(g.time / Data.DAY)])
	while g.deeds.book.size() > 40: g.deeds.book.pop_back()
	g.deeds.rung[k] = rung(g, k) + 1
	# Whatever was passed long ago is not handed out one by one.
	while need(g, k) and have(g, k) >= need(g, k): g.deeds.rung[k] += 1
	g.deeds.done += 1
	g.deeds.now.erase(k)
	Sim.say(g, "%s: %s. Gift: %s." % [LIST[k][0], what[0].to_lower() + what.substr(1), Sim.cost_text(got)], "good")
	if g.deeds.done % EVERY == 0: _luck(g)
	fill(g)

# --- strokes of fortune ---

static func _luck(g: Dictionary) -> void:
	var some: Array = BOONS.keys().filter(func(k: String) -> bool: return k not in KEPT or g.deeds.boons.get(k, 0) < MOST)
	if Admission.free_beds(g) < 1: some.erase("past")
	var three := []
	# One of them is always something that stays.
	var stay: Array = some.filter(func(k: String) -> bool: return k in KEPT)
	if stay: three.append(Rng.pick(g.deeds, stay))
	while three.size() < 3:
		var k: String = Rng.pick(g.deeds, some)
		if k not in three: three.append(k)
	g.deeds.luck.append(three)

static func size(g: Dictionary, k: String) -> int:
	if k in KEPT or k == "loyal" or k == "insight": return BOONS[k][2]
	return BOONS[k][2] + 2 * mini(12, int(g.deeds.done / EVERY))

static func boon_text(g: Dictionary, k: String) -> String:
	var s: String = BOONS[k][1]
	return s % size(g, k) if "%d" in s else s

static func take(g: Dictionary, i: int) -> bool:
	if g.deeds.luck.is_empty() or i < 0 or i >= g.deeds.luck[0].size(): return false
	var k: String = g.deeds.luck.pop_front()[i]
	var n := size(g, k)
	g.deeds.boons[k] = g.deeds.boons.get(k, 0) + 1
	match k:
		"insight": for d: Dictionary in Person.everyone(g): d.insight = minf(100, d.insight + n)
		"loyal": for d: Dictionary in Person.everyone(g): Lives.loyalty(g, d, n, "A night nobody forgets")
		"stones": Market.earn(g, "Gifts", n)
		"gear": _found(g)
		"herbs":
			g.stock.herbs += n
			for j in 3: Furnace.gather(g, 0.8)
		"past": g.deeds.guest = int(g.time) + Rng.i(g.deeds, 6, 20) * Data.HOUR
	Sim.say(g, "A stroke of fortune, %s: %s." % [BOONS[k][0].to_lower(), boon_text(g, k)[0].to_lower() + boon_text(g, k).substr(1)], "good")
	return true

## Runs with our own dice, so that what the river brings changes nobody's weather.
static func _found(g: Dictionary) -> void:
	var was: int = g.rng
	g.rng = g.deeds.rng
	var top: int = g.vault.reduce(func(v: int, it: Dictionary) -> int: return maxi(v, it.tier) if it.slot == "weapon" else v, 0)
	var slot: String = Rng.pick(g, ["weapon", "armor"])
	g.vault.append(Items.make(g, slot, Rng.pick(g, Data.GEAR[slot].keys()), mini(4, maxi(1 + int(g.time / Data.DAY / 20.0), top)), "", 3))
	g.deeds.rng = g.rng
	g.rng = was

## Whoever was seen in the crowd stands at the gate.
static func _guest(g: Dictionary) -> void:
	if g.time < g.deeds.get("guest", INF) or g.event or g.enemies or Events.beds(g) <= Person.everyone(g).size(): return
	g.deeds.erase("guest")
	var was: int = g.rng
	g.rng = g.deeds.rng
	var d := Renown.stranger(g)
	var best: String = Data.ELS.reduce(func(a: String, b: String) -> String: return a if d.roots[a] >= d.roots[b] else b)
	d.roots[best] = maxi(d.roots[best], Rng.i(g, 74, 92))
	g.deeds.rng = g.rng
	g.rng = was
	g.event = {"id": "wanderer", "who": Person.someone(g).id, "recruit": d}

static func daily(g: Dictionary) -> void:
	# What nobody comes any nearer to makes room for something else after six days.
	if g.time - g.deeds.get("turned", 0) < 6 * Data.DAY or g.deeds.now.size() < SHOWN: return
	g.deeds.turned = g.time
	g.deeds.now.erase(g.deeds.now.reduce(func(a: String, b: String) -> String: return a if share(g, a) <= share(g, b) else b))
	fill(g)

## What fortune adds to something that Karma.mod asks about.
static func mod(g: Dictionary, k: String) -> float:
	var n: int = g.deeds.boons.get(k, 0) if g.has("deeds") else 0
	if n == 0: return 1.0
	return 1.0 + n * BOONS[k][2] / 100.0 * (-1.0 if k == "raid" else 1.0)
