class_name Hand
## The Master's Hand 御物: what it means when somebody is picked up and set down at a place, a tree or a person.
## Nobody has to obey. A place says how well they would do there, their face says whether they want to.
## What was agreed to is kept up for half a day, unless hunger, sleep or danger come first.

const LONG := Data.DAY / 2
## What is done in a room: the kind of task, the skill that counts, and the paper on the board it is most like.
const ROOMS := {
	"field": ["farm", "farm", "gather"], "garden": ["farm", "farm", "gather"], "kitchen": ["cook", "cook", "gather"],
	"alchemy": ["alchemy", "alchemy", "brew"], "forge": ["forge", "craft", "craft"], "loom": ["forge", "craft", "craft"],
	"workshop": ["make", "craft", "craft"], "library": ["study", "lore", "study"], "yard": ["train", "combat", "train"],
	"hall": ["meditate", "", "meditate"], "frost": ["meditate", "", "meditate"], "kiln": ["meditate", "", "meditate"],
	"market": ["trade", "talk", "gather"], "bank": ["vault", "qisense", "gather"], "infirmary": ["treat", "heal", "company"],
	"dorm": ["sleep", "", "rest"], "long": ["sleep", "", "rest"],
}
const NAMES := {
	"build": "Build", "farm": "Work the field", "cook": "Cook a meal", "alchemy": "Refine pills", "forge": "Work the forge", "make": "Make goods", "study": "Study", "train": "Train",
	"meditate": "Meditate", "trade": "Mind the stall", "vault": "Keep the vault", "treat": "Heal the hurt", "tend": "Heal the hurt", "sleep": "Sleep", "gather": "Gather",
	"chat": "Sit and talk", "spar": "Spar", "teach": "Teach", "stand": "Set down here",
	"settle": "Let them see to it", "take": "Send them there",
}

## Why somebody cannot be picked up now, or "".
static func problem(g: Dictionary, d: Dictionary) -> String:
	if d.downed: return "They cannot stand"
	if Combat.alarm(g) or d.task.get("kind", "") in ["fight", "flee", "uphold"]: return "They have to fight"
	if d.has("aboard") or d.has("cart") or d.task.has("hop") or d.task.get("kind", "") in ["depart", "bear"]: return "They are on their way"
	if Beyond.empty(g, d): return "Their soul is somewhere else"
	if Golden.hidden(d) or Myself.is_me(d) and Myself.shut(g): return "They have shut the door"
	if d.has("penance"): return "They are serving their penance"
	return ""

# --- what a place means ---

## What setting `d` down in a room would mean: {kind, skill, like, room, fit, no}. `no` is why it cannot be done.
static func at_room(g: Dictionary, d: Dictionary, r: Dictionary, halls := {}) -> Dictionary:
	if Works.wanted(r):
		return _offer(d, "build", "build", "gather", {"room": r.id}, "Enough hands are at it" if Brain.builders(g, r.id) - int(_in(d, r) and d.task.kind == "build") >= 3 else "")
	if not ROOMS.has(r.type): return {}
	var w: Array = ROOMS[r.type]
	var no := ""
	var kind: String = w[0]
	var to := {"room": r.id}
	if kind == "sleep":
		if d.rest >= 90: no = "They are wide awake"
		elif Beds.spare(g, r, d.id) < 0: no = "Every bed is taken"
	elif kind == "treat":
		var o := _worst(g, d)
		if o.is_empty(): no = "Nobody is hurt"
		else:
			kind = "tend" if o.downed else "treat"
			to.who = o.id
	elif Brain._occupied(g, r.id) - int(_in(d, r) and d.task.kind != "build") >= Works.seats(r): no = "There is no room for one more"
	else: no = _idle(g, d, r, kind)
	return _offer(d, kind, w[1], w[2], to, no, (halls if halls else air(g, d)).get(r.id, 1) if kind == "meditate" else -1)

## A tree or a stone.
static func at_node(g: Dictionary, d: Dictionary, n: Dictionary) -> Dictionary:
	var no := ""
	if n.regrow > g.time: no = "It has to grow back first"
	elif n.kind == "tree" and Four.vowed(g): no = "We gave our word to leave the trees alone"
	return _offer(d, "gather", "gather" if n.kind == "tree" else "mine", "gather", {"node": n.id, "res": Data.NODES[n.kind].res}, no)

## Another person: the hurt are healed, juniors are taught, rivals cross swords, and friends sit down together.
static func at_person(g: Dictionary, d: Dictionary, o: Dictionary) -> Dictionary:
	if o.id == d.id: return {}
	var to := {"who": o.id}
	if o.downed or o.hp < Person.max_hp(o) * 0.6: return _offer(d, "tend" if o.downed else "treat", "heal", "company", to, "")
	var no := "" if Mind.reachable(o) or o.task.get("kind", "") in Mind.SOCIAL else "They have no time now"
	var f := Mind.feeling(g, d, o)
	var young: bool = Lives.age(g, d) < 16 or Lives.age(g, o) < 16
	if d.stage >= o.stage + 3: return _offer(d, "teach", "lore", "teach", to, no)
	if f <= -15 and not young: return _offer(d, "spar", "combat", "spar", to, no)
	return _offer(d, "chat", "talk", "company", to, no, clampi(roundi(50 + f * 0.5), 1, 99))

## Bare ground: they are set down and go on with their day.
static func at_ground(g: Dictionary, p: Vector2i) -> Dictionary:
	return {"kind": "stand", "at": p, "fit": -1, "no": ""} if World.reachable(g, p.x, p.y) else {}

static func _in(d: Dictionary, r: Dictionary) -> bool: return d.task.get("room", -1) == r.id

static func _offer(d: Dictionary, kind: String, skill: String, like: String, to: Dictionary, no: String, fit := -1) -> Dictionary:
	if fit < 0 and skill: fit = clampi(roundi((Person.work_speed(d, skill) - 0.7) * 75 + 15 - (15 if d.rest < 30 else 0) - (15 if d.hp < Person.max_hp(d) * 0.6 else 0)), 1, 99)
	return to.merged({"kind": kind, "skill": skill, "like": like, "no": no, "fit": fit})

## How good the air of every hall is for them, against the best one we have.
static func air(g: Dictionary, d: Dictionary) -> Dictionary:
	var all: Array = g.rooms.filter(func(o: Dictionary) -> bool: return o.done and o.type in Data.SEATS)
	var rates := Cultivation.qi_rates(g, d, all)
	var out := {}
	for i in all.size(): out[all[i].id] = clampi(roundi(95.0 * rates[i] / maxf(0.001, rates.max())), 1, 99)
	return out

static func _worst(g: Dictionary, d: Dictionary) -> Dictionary:
	var out := {}
	for o: Dictionary in g.disciples:
		if o.id != d.id and o.hp < Person.max_hp(o) * 0.85 and (out.is_empty() or o.hp / Person.max_hp(o) < out.hp / Person.max_hp(out)): out = o
	return out

## Why there is nothing to do in a finished room, or "".
static func _idle(g: Dictionary, d: Dictionary, r: Dictionary, kind: String) -> String:
	match kind:
		"farm":
			if r.growth >= 0 and r.growth < 1: return "It is still growing"
		"cook":
			if g.stock.rice < 3: return "There is no rice"
		"alchemy":
			if _pill(g) == "": return "There are not enough herbs"
		"forge":
			if not Sim.can_afford(g, Items.craft_cost(g, _slot(r))): return "There is not enough to work with"
		"make": return Wares.problem(g, r)
		"study":
			if d.insight >= 100: return "There is nothing left to read"
		"meditate":
			if Cultivation.is_full(d) or not Cultivation.grows(g, d): return "They are full of Qi"
	return ""

static func _slot(r: Dictionary) -> String: return "weapon" if r.type == "forge" else "armor"

## The pill that was ordered, or else the one we have fewest of.
static func _pill(g: Dictionary) -> String:
	var out := Sim.next_order(g)
	if out: return out
	for p: String in Data.PILLS:
		if g.pills.has(p) and Sim.can_afford(g, Data.PILLS[p].cost) and (out == "" or g.pills[p] < g.pills[out]): out = p
	return out

# --- yes or no ---

## Every reason for and against, as on the board, but for an ordinary piece of work on an ordinary day.
static func reasons(g: Dictionary, d: Dictionary, o: Dictionary) -> Array:
	if o.kind in ["stand", "sleep"] or Myself.is_me(d): return []
	var what: Variant = o.who if o.has("who") else {"brew": "vigor", "craft": "weapon", "gather": "wood"}.get(o.like, "")
	var why := Board.reasons(g, d, {"id": -2, "by": Board.BOSS, "kind": o.like, "what": what, "n": 1, "pay": 0, "item": {}, "official": true}, true)
	why.append(["It will not take long", 20])
	if o.kind == d.task.get("kind", ""): why.append(["I was doing it anyway", 30])
	if d.task.get("kind", "") == "sleep": why.append(["I was asleep", -25])
	return why

## How likely they are to agree, from 0 to 100.
static func odds(g: Dictionary, d: Dictionary, o: Dictionary) -> int:
	return 100 if o.kind in ["stand", "sleep"] or Myself.is_me(d) else Mind.total(reasons(g, d, o), 3, 97)

## Sets them down. Returns {yes, line}; `line` is what they say to it.
static func drop(g: Dictionary, d: Dictionary, o: Dictionary) -> Dictionary:
	var stop := problem(g, d)
	if stop or o.is_empty() or o.no: return {"yes": false, "line": stop if stop else o.get("no", "")}
	if o.kind == "stand":
		_land(d, Vector2(o.at))
		return {"yes": true, "line": ""}
	var why := reasons(g, d, o)
	if not Rng.chance(g, odds(g, d, o) / 100.0):
		d.refused += 1
		var bad: Array = why.filter(func(w: Array) -> bool: return w[1] < 0)
		bad.sort_custom(func(a: Array, b: Array) -> bool: return a[1] < b[1])
		return {"yes": false, "line": bad[0][0] if bad else "Not today"}
	if o.has("scene"):
		var s := Scenes.find(g, o.scene)
		_land(d, Vector2(Scenes._yard(g, Scenes.spot(g, s))))
		var said := Scenes.send(g, d, s)
		return {"yes": said != "", "line": said if said else "Time has settled it"}
	d.led = {"kind": o.kind, "room": o.get("room", -1), "res": o.get("res", ""), "node": o.get("node", -1), "who": o.get("who", -1), "until": g.time + LONG}
	var t := _task(g, d, d.led)
	if t.is_empty():
		d.erase("led")
		return {"yes": false, "line": "There is nothing to do here"}
	_land(d, Vector2(t.pos) if World.reachable(g, t.pos.x, t.pos.y) else d.pos)
	d.led.at = d.pos
	Brain._start(g, d, t.kind, t.pos, t.left, t.extra)
	if o.kind in ["sleep", "tend", "treat", "chat", "spar", "teach"]: d.erase("led")  # done once, and done
	return {"yes": true, "line": "" if Myself.is_me(d) else Rng.pick(g, ["Yes, master.", "At once.", "Gladly."])}

static func _land(d: Dictionary, p: Vector2) -> void:
	d.task = {}
	d.pos = p

## The next round of what was agreed to, chosen in place of anything else. False when the half day is over or nothing is left.
static func again(g: Dictionary, d: Dictionary) -> bool:
	if not d.has("led"): return false
	var t := _task(g, d, d.led) if g.time < d.led.until else {}
	if t.is_empty():
		d.erase("led")
		return false
	d.why = "the master set me down here"
	Habit.begin(g, d, t.kind)
	Brain._start(g, d, t.kind, t.pos, t.left, t.extra)
	return true

static func _task(g: Dictionary, d: Dictionary, l: Dictionary) -> Dictionary:
	if l.who >= 0:
		var o := Person.find(g, l.who)
		if o.is_empty(): return {}
		return {"kind": l.kind, "pos": Vector2i(o.pos.round()), "left": 40, "extra": {"with": o.id, "tries": 0} if l.kind in Mind.SOCIAL else {"with": o.id}}
	if l.res:
		var n := Crowd.node(g, l.node)
		if n.is_empty() or n.regrow > g.time:
			# The next one stands near where the last one stood.
			var vowed := Four.vowed(g)
			n = Crowd.nearest(g, l.get("at", d.pos), l.res, func(x: Dictionary) -> bool: return not (vowed and x.kind == "tree") and not Crowd.claimed(g, x.id, d.id))
			if n.is_empty() or Vector2(n.x, n.y).distance_to(l.get("at", d.pos)) > 24: return {}
			l.node = n.id
		return {"kind": "gather", "pos": Vector2i(n.x, n.y), "left": Data.NODES[n.kind].work, "extra": {"res": l.res, "node": n.id}}
	var r := Brain.room(g, l.room)
	if r.is_empty(): return {}
	if l.kind == "sleep":
		var i := Beds.spare(g, r, d.id)
		return {} if i < 0 else {"kind": "sleep", "pos": Beds.tile(r, i), "left": 400, "extra": {"room": r.id, "bed": i}}
	if l.kind == "farm" and _idle(g, d, r, "farm"):
		for x: Dictionary in Brain._open(g, r.type, d): if not _idle(g, d, x, "farm"): r = x
		l.room = r.id
	var o := at_room(g, d, r)
	if o.is_empty() or o.no or o.kind != l.kind: return {}
	var out := {"kind": l.kind, "pos": Brain._spot(g, r), "left": 60, "extra": {"room": r.id}}
	match l.kind:
		"alchemy":
			out.extra.pill = _pill(g)
			out.left = Data.PILLS[out.extra.pill].work
		"forge":
			out.extra.slot = _slot(r)
			out.left = Data.CRAFT[out.extra.slot].work
		"make": out.left = Wares.work_of(g, r)
	return out

# --- pointing at the land 指点 ---
# A tree that was circled, ripe rice that was swiped over and goods that were tapped come before other chores.

## Whether the hand may point at this: a tree or stone that is ready, a ripe field or a heap of goods.
static func may_mark(g: Dictionary, n: Dictionary) -> bool:
	return n.regrow <= g.time and not (n.kind == "tree" and Four.vowed(g))

static func marks(g: Dictionary) -> Dictionary: return g.get("marks", {})

## Marks trees and stones, fields and heaps, by number. Returns whoever goes there at once.
static func point(g: Dictionary, nodes: Array, fields: Array, heaps: Array) -> Array:
	if not g.has("marks"): g.marks = {}
	for id: int in nodes:
		var n := Crowd.node(g, id)
		if n and may_mark(g, n): g.marks[id] = g.time
	for r: Dictionary in g.rooms: if fields.has(r.id) and r.done and r.growth >= 1: r.wish = true
	if g.has("goods"): for h: Dictionary in g.goods.heaps: if heaps.has(h.id): h.wish = true
	var many := clampi(ceili((nodes.size() + fields.size() * 2 + heaps.size()) / 3.0), 1, 6)
	var near: Array = g.disciples.filter(func(d: Dictionary) -> bool: return _idler(g, d))
	var at := Vector2.ZERO
	var first: Dictionary = Crowd.node(g, nodes[0]) if nodes else {}
	if first: at = Vector2(first.x, first.y)
	elif fields: at = Vector2(Brain.room(g, fields[0]).x, Brain.room(g, fields[0]).y)
	elif heaps and Goods.find(g, heaps[0]): at = Vector2(Goods.find(g, heaps[0]).x, Goods.find(g, heaps[0]).y)
	near.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.pos.distance_squared_to(at) < b.pos.distance_squared_to(at))
	var out := []
	for d: Dictionary in near:
		if out.size() >= many: break
		var t := errand(g, d)
		if t.is_empty(): continue
		d.why = "the master pointed at it"
		Brain._start(g, d, t.kind, t.pos, t.left, t.extra)
		out.append(d.id)
	return out

static func unmark(g: Dictionary, nodes: Array) -> void:
	for id: int in nodes: marks(g).erase(id)

## Whoever can be called away without leaving anything unfinished.
static func _idler(g: Dictionary, d: Dictionary) -> bool:
	return problem(g, d) == "" and not Myself.is_me(d) and not d.has("led") and not d.has("load") and d.food >= 30 and d.rest >= 25 and not Spirits.refuses(d, "gather") \
		and d.task.get("kind", "wander") in ["wander", "linger", "visit", "gather", "port", "meditate"] and not d.task.has("for_job") and not d.task.has("for_mission")

## The nearest thing the master pointed at that nobody has taken on, in the shape of Brain's chores.
static func errand(g: Dictionary, d: Dictionary) -> Dictionary:
	var best := {}
	var far := pow(Wide.FAR, 2)
	for id: int in marks(g).keys():
		var n := Crowd.node(g, id)
		if n.is_empty() or not may_mark(g, n):
			g.marks.erase(id)
			continue
		var l: float = d.pos.distance_squared_to(Vector2(n.x, n.y))
		if l < far and not Crowd.claimed(g, id, d.id):
			far = l
			best = {"kind": "gather", "pos": Vector2i(n.x, n.y), "left": Data.NODES[n.kind].work, "extra": {"res": Data.NODES[n.kind].res, "node": id}}
	for r: Dictionary in g.rooms:
		if not r.has("wish"): continue
		if r.growth < 1: r.erase("wish")
		elif d.pos.distance_squared_to(Vector2(r.x, r.y)) < far and Brain._occupied(g, r.id) - int(_in(d, r)) < Works.seats(r):
			far = d.pos.distance_squared_to(Vector2(r.x, r.y))
			best = {"kind": "farm", "pos": Brain._spot(g, r), "left": 40, "extra": {"room": r.id}}
	if g.has("goods") and not d.has("load"): for h: Dictionary in g.goods.heaps:
		if not h.has("wish") or d.pos.distance_squared_to(Vector2(h.x, h.y)) >= far: continue
		if g.disciples.any(func(o: Dictionary) -> bool: return o.id != d.id and o.task.get("heap", -1) == h.id): continue
		far = d.pos.distance_squared_to(Vector2(h.x, h.y))
		best = {"kind": "port", "pos": Vector2i(h.x, h.y), "left": 5, "extra": {"heap": h.id}}
	if best:
		best.prio = 7.0
		best.note = "the master pointed at it"
	return best
