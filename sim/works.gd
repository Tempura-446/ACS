class_name Works
## Buildings that are raised to a higher grade, and buildings carried to another place.
## A room stays in use while it is raised. `r.grade` is absent for the first grade, `r.up` is how far the work has come.

const TOP := 3
const NAMES := ["", "Mortal grade", "Spirit grade", "Immortal grade"]
const HAN := ["", "凡阶", "灵阶", "仙阶"]
const GOAL := [0, 0, 8, 10]  ## how far along the path the sect must be
const FORCE := [0.0, 1.0, 1.15, 1.3]  ## how much better everything done in it goes
const QI := [0, 0, 12, 25]
const WARD := [0, 0, 5, 10]
const GUARD := [0.0, 3.0, 4.0, 5.0]  ## what a thief can carry past thick walls is divided by this
const SKIN := [0.0, 0.0, 0.1, 0.2]  ## how much more of the weather stays outside
const FIRM := [0.0, 1.0, 1.5, 2.0]  ## how much more it takes to wreck it
const LONG := [0.0, 0.0, 1.0, 1.6]  ## days of work, against building it the first time

## One word for what a kind of room gives: work done, seats, people housed and so on.
const GIVES := {
	"dorm": ["force", "bed", "skin"], "long": ["force", "bed", "skin"], "field": ["force"], "kitchen": ["force", "seat"], "garden": ["force"], "alchemy": ["force"], "forge": ["force"], "loom": ["force"], "workshop": ["force", "seat"], "bank": ["force"],
	"hall": ["qi", "seat", "skin"], "frost": ["qi", "seat"], "kiln": ["qi", "seat"], "yard": ["force", "seat"], "library": ["force", "seat", "skin"], "tower": ["force"],
	"market": ["force", "seat"], "ancestral": ["peace", "seat", "skin"], "infirmary": ["mend", "seat", "skin"], "outer": ["hands"], "treasury": ["guard"], "den": ["beasts"], "relay": ["perch"], "depot": ["carts"],
	"cell": ["prisoner"], "stage": ["bout"], "altar": ["ward"], "great": ["court"], "teach": ["lecture"], "law": ["force", "seat"], "guest": ["guest"], "stars": ["stars"],
	"bell": ["marvel"], "lamps": ["marvel"], "mirror": ["marvel"], "swordwall": ["marvel"], "seasons": ["marvel"],
}

static func grade(r: Dictionary) -> int: return r.get("grade", 1)

static func force(r: Dictionary) -> float: return FORCE[grade(r)]

## How many can use the room at once.
static func seats(r: Dictionary) -> int:
	var n: int = Data.ROOMS[r.type].cap
	return n + ((grade(r) - 1) * bunk(r.type) if "seat" in GIVES.get(r.type, []) or "bed" in GIVES.get(r.type, []) else 0)

## What one grade more adds in beds or seats.
static func bunk(type: String) -> int: return {"long": 4, "dorm": 2}.get(type, 1)

## The best grade among finished rooms of a kind, 0 without one.
static func best(rooms: Array, type: String) -> int:
	var v := 0
	for r: Dictionary in rooms: if r.type == type and r.done: v = maxi(v, grade(r))
	return v

## What the finished rooms of a kind hold together: `each` for one, and `more` for every grade above the first.
static func room(rooms: Array, type: String, each: int, more: int) -> int:
	var v := 0
	for r: Dictionary in rooms: if r.type == type and r.done: v += each + more * (grade(r) - 1)
	return v

static func title(r: Dictionary) -> String: return "%s %s" % [NAMES[grade(r)], HAN[grade(r)]]

## What a room of this kind has at grade `n` that a plain one has not.
static func gains(type: String, n: int) -> Array:
	var out := []
	for k: String in GIVES.get(type, []):
		match k:
			"force": out.append(("Hits %d%% harder" if type == "tower" else ("Grows %d%% faster" if type in ["field", "garden"] else ("People sleep %d%% faster" if type in ["dorm", "long"] else "Everything done here goes %d%% better"))) % roundi((FORCE[n] - 1) * 100))
			"qi": out.append("Whoever sits here gathers Qi with +%d%%" % QI[n])
			"seat": out.append("Room for %d at once" % (Data.ROOMS[type].cap + n - 1))
			"bed": out.append("%d beds" % (Data.ROOMS[type].cap + (n - 1) * bunk(type)))
			"skin": out.append("Walls keep out %d%% more of the weather" % roundi(SKIN[n] * 100))
			"peace": out.append("Offerings give the dead %d%% more peace" % roundi((FORCE[n] - 1) * 100))
			"mend": out.append("The struck down recover %d%% faster still" % roundi((FORCE[n] - 1) * 100))
			"hands": out.append("Mats for %d hands" % (Outer.BEDS + 2 * (n - 1)))
			"guard": out.append(["", "", "Thieves carry off only a quarter as much", "Thieves carry off only a fifth as much"][n])
			"perch": out.append("%d perches" % (1 + n))
			"carts": out.append("room for %d ox carts" % (1 + n))
			"beasts": out.append("Room for %d more beasts" % (2 * (n - 1)))
			"prisoner": out.append("Room for %d prisoners" % (Captives.EACH + n - 1))
			"bout": out.append("Bouts here teach %d%% more" % roundi((FORCE[n] - 1) * 100))
			"stars":
				out.append("%d signs can be read ahead" % (n + 1))
				out.append("Reading and turning them succeeds %d%% more often" % (8 * (n - 1)))
				out.append("%d can come down from above at once" % n)
			"court":
				out.append("Other buildings may be raised to %s" % NAMES[n])
				out.append("What warms other sects to us works %d%% better" % Court.WELCOME[n])
				out.append("Those who come to the gate have %d%% better roots" % Court.GIFTED[n])
				out.append("A talk on the Dao gives +%d%% Qi for a day" % Court.TALK[n])
				out.append("Up to %d seats for each post" % Court.SEATS[n])
			"lecture":
				out.append("Room for %d hearers" % Lecture.SEATS[n])
				out.append("Everyone may have %d more pupils" % n)
				out.append("Room for %d peaks" % mini(Lineage.MOST, n + 1))
			"guest": out.append("Rooms for %d guests of other sects" % (n + 1))
			"marvel": out.append(Marvels.gain(type, n))
			"ward": out.append("Softens the lightning by %d points more" % WARD[n])
	out.append("Takes %d%% more to wreck" % roundi((FIRM[n] - 1) * 100))
	return out

static func cost(r: Dictionary, n: int) -> Dictionary:
	var units: int = Data.ROOMS[r.type].units
	var out := {}
	for res: String in Data.MATS[r.mat].cost: out[res] = maxi(1, roundi(Data.MATS[r.mat].cost[res] * units * LONG[n] * 0.8))
	for x: Array in [["spirit", [0, 0, 0.5, 1.2][n]], ["ore", [0, 0, 0.25, 0.6][n]]]: out[x[0]] = out.get(x[0], 0) + ceili(units * x[1])
	return out

## "" when the work can begin.
static func problem(g: Dictionary, r: Dictionary) -> String:
	if Roam.here(g) or War.on(g): return "Not out here"
	if not GIVES.has(r.type): return "It is as good as it will ever be"
	if grade(r) >= TOP: return "There is no higher grade"
	if not r.done: return "Finish it first"
	if r.has("up") or r.has("remake"): return "The work is under way"
	var n := grade(r) + 1
	if g.goal < GOAL[n]: return "Not before this: %s" % Goals.LIST[GOAL[n] - 1][0]
	if r.type != "great" and best(g.rooms, "great") < n: return "The great hall must reach %s first" % NAMES[n] if best(g.rooms, "great") else "Build the great hall first"
	return short(g, cost(r, n))

static func short(g: Dictionary, price: Dictionary) -> String:
	for res: String in price: if g.stock[res] < price[res]: return "Need %d more %s" % [price[res] - g.stock[res], Data.RES_NAME[res].to_lower()]
	return ""

static func begin(g: Dictionary, id: int) -> bool:
	var r := Brain.room(g, id)
	if r.is_empty() or problem(g, r): return false
	Sim.pay(g, cost(r, grade(r) + 1))
	r.up = 0.0
	return true

## Everything that was set aside comes back.
static func stop(g: Dictionary, id: int) -> void:
	var r := Brain.room(g, id)
	if r.is_empty() or not r.has("up"): return
	var back := cost(r, grade(r) + 1)
	for res: String in back: g.stock[res] += back[res]
	_free(g, r, true)
	r.erase("up")

## Does this room want builders?
static func wanted(r: Dictionary) -> bool: return not r.done or r.has("up") or r.has("remake")

## How loudly it calls for builders. A specialty room that has waited for days calls louder, so that it is not forgotten behind the next
## new roof. So does a new roof that has stood open for half a day: with few hands it would wait behind every chat.
## In a large sect somebody always comes by, and people may sit and gather Qi.
static func call_for(g: Dictionary, r: Dictionary) -> float:
	if not r.done:
		var few := clampf((18.0 - Person.folk(g).size()) / 10.0, 0.0, 1.0)
		return 1.6 * (1.0 + few * clampf(((g.time - r.get("since", g.time)) / float(Data.DAY) - 0.4) * 0.8, 0.0, 0.8))
	return 1.1 if r.has("up") else 1.6 * (1.0 + clampf((g.time - r.remake.since) / Data.DAY * 0.25, 0.0, 1.0))

## One step of a builder's work. True when nothing is left to do here.
static func work(g: Dictionary, r: Dictionary, speed: float) -> bool:
	var units: float = Data.ROOMS[r.type].units * (Marvels.SLOW if Marvels.is_one(r.type) else 1.0)
	if not r.done:
		r.progress += speed / (units * 10.0)
		if r.progress >= 1:
			r.progress = 1.0
			r.done = true
			r.erase("moved")
			r.erase("ruin")
			if Marvels.is_one(r.type): Marvels.raised(g, r)
			else: Sim.say(g, "The %s is finished." % Data.ROOMS[r.type].name.to_lower(), "good")
	elif r.has("up"):
		r.up += speed / (units * 10.0 * LONG[grade(r) + 1])
		if r.up >= 1:
			r.erase("up")
			r.grade = grade(r) + 1
			r.erase("power")
			Sim.say(g, "The %s now stands at %s." % [Data.ROOMS[r.type].name.to_lower(), title(r)], "good")
			if Marvels.is_one(r.type): Marvels.raised(g, r)
			else: g.fx.append({"pos": Vector2(World.room_rect(r).get_center()), "text": HAN[r.grade], "kind": "up"})
	elif r.has("remake"): Refit.work(g, r, speed)
	return not wanted(r)

## What was put into raising it so far.
static func spent(r: Dictionary) -> Dictionary:
	var out := {}
	for n in range(2, grade(r) + 1):
		var c := cost(r, n)
		for res: String in c: out[res] = out.get(res, 0) + c[res]
	return out

# --- carrying a building to another place ---

static func move_problem(g: Dictionary, r: Dictionary, x: int, y: int) -> String:
	if Roam.here(g) or War.on(g): return "Not out here"
	if g.enemies: return "Not while we are under attack"
	if r.x == x and r.y == y: return "It stands here already"
	return World.place_problem(g, r.type, x, y, r.id)

## Nothing is lost but the crop and the days it takes to put it up again.
static func move(g: Dictionary, id: int, x: int, y: int) -> bool:
	var r := Brain.room(g, id)
	if r.is_empty() or move_problem(g, r, x, y): return false
	_free(g, r)
	r.x = x
	r.y = y
	if r.done:
		r.progress = 0.5
		r.moved = true
	r.done = false
	r.growth = -1.0
	for k: String in ["power", "air", "old"]: r.erase(k)
	Sim.settle(g, r)
	g.edit_n += 1
	Roads.built(g, r)
	return true

static func _free(g: Dictionary, r: Dictionary, only_builders := false) -> void:
	for d: Dictionary in g.disciples: if d.task.get("room", -1) == r.id and (not only_builders or d.task.kind == "build"): d.task = {}
