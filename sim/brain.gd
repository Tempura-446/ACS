class_name Brain
## What each disciple decides to do. The player sets priorities; this handles the chores.

const SPEED := 0.2
const DOING := {
	"build": "Building", "farm": "Farming", "cook": "Cooking", "gather": "Gathering", "alchemy": "Refining pills",
	"study": "Studying", "train": "Training", "meditate": "Meditating", "eat": "Eating", "sleep": "Sleeping",
	"fight": "Fighting", "rest": "Resting", "wander": "Strolling", "flee": "Falling back",
	"chat": "Talking with %s", "spar": "Sparring with %s", "teach": "Teaching %s", "tend": "Tending %s", "visit": "Taking the air", "mourn": "Burning incense",
	"vigil": "At the gate of Foundation", "witness": "Standing by, and hardly breathing",
	"forge": "Forging", "forage": "Looking for wild herbs", "watch": "Standing watch", "read": "Reading the mission board", "depart": "Packing for a journey", "write": "Writing an art of their own",
	"thaw": "Warming up", "shade": "Cooling off", "nurse": "Bringing soup to %s", "copy": "Copying texts", "hunt": "Hunting", "treat": "Dressing wounds for %s", "trade": "Minding the market stall", "vault": "Counting stones in the vault", "letters": "Writing to other sects",
	"court": "Standing in the great hall", "lesson": "In the teaching hall", "uphold": "Holding up the great formation", "penance": "Serving a sentence", "muster": "Called by the bell",
	"stall": "Standing behind a stall", "browse": "Looking at the stalls", "arena": "At the small contest", "haul": "Carrying things home", "port": "Fetching what lies out there",
	"drill": "At morning practice", "feast": "Out under the lanterns", "linger": "Sitting somewhere pleasant", "bear": "Taking %s to the healing house",
	"make": "At work in the workshop", "mend": "Mending what was broken", "row": "Having words with %s", "douse": "Putting out a fire",
}

static func describe(d: Dictionary, g := {}) -> String:
	if d.downed: return "Down, recovering"
	if d.task.is_empty(): return "Thinking"
	var doing: String = (Origins.TIME if Origins.TIME.has(d.task.hand) else Myself.HANDS)[d.task.hand].doing if d.task.kind == "hand" else (DOING[d.task.kind] if DOING.has(d.task.kind) else Callings.KINDS[d.task.kind].doing)
	if d.task.kind == "teach" and d.task.get("lead", true) == false: doing = "Learning from %s"
	if "%s" in doing: doing = doing % _whom(g, d.task.with)
	if d.task.kind == "visit": doing = "Visiting %s" % World.called(d.task.wonder).to_lower()
	return doing if d.task.path.is_empty() else "%s (on the way)" % doing

## The other one in what somebody does, or just a friend when they have left meanwhile.
static func _whom(g: Dictionary, id: int) -> String:
	var o := Person.find(g, id) if g else {}
	return Lives.short(o) if o else "a friend"

static func room(g: Dictionary, id: int) -> Dictionary:
	for r: Dictionary in g.rooms:
		if r.id == id: return r
	return {}

static func _occupied(g: Dictionary, id: int) -> int:
	var n := 0
	for d: Dictionary in Crowd.inside(g, id):
		if d.task.kind not in ["eat", "build"]: n += 1
	return n

static func builders(g: Dictionary, id: int) -> int:
	return Crowd.inside(g, id).filter(func(d: Dictionary) -> bool: return d.task.kind == "build").size()

static func _open(g: Dictionary, type: String, d: Dictionary) -> Array:
	return g.rooms.filter(func(r: Dictionary) -> bool:
		return r.type == type and r.done and _occupied(g, r.id) - int(d.task.get("room", -1) == r.id and d.task.kind != "build") < Works.seats(r))

static func _start(g: Dictionary, d: Dictionary, kind: String, to: Vector2i, left: float, extra := {}) -> void:
	d.task = {"kind": kind, "pos": to, "left": left, "path": World.path(g, d.pos, to), "room": -1}
	d.task.merge(extra, true)
	if kind in Mind.SOCIAL: Mind.plan_talk(g, d, d.task)
	Travel.start(d)
	Relay.start(g, d)

## A standing place in the room, chosen so companions do not overlap.
static func _spot(g: Dictionary, r: Dictionary) -> Vector2i:
	var def: Dictionary = Data.ROOMS[r.type]
	var n := _occupied(g, r.id) + builders(g, r.id)
	var spots := [Vector2i(0, 1), Vector2i(def.w - 1, 1), Vector2i(def.w / 2, def.h - 1), Vector2i(def.w / 2, 0), Vector2i(def.w - 1, def.h - 1), Vector2i(0, 0)]
	return Vector2i(r.x, r.y) + spots[n % 6]

static func pace(d: Dictionary) -> float:
	return SPEED * (1.0 + Person.realm(d) * 0.12 + d.skills.step * 0.01)

## Lightfoot 轻功: nobody strolls across a wide land. The longer the way ahead, the longer the leaps.
static func stride(ahead: int) -> float:
	return 1.0 + clampf((ahead - 8) / 16.0, 0.0, 1.0) * 0.8

## How many steps it takes to get to the nearest of these rooms, roughly.
static func _way_to(g: Dictionary, d: Dictionary, types: Array) -> float:
	var far := 999.0
	for r: Dictionary in g.rooms: if r.done and r.type in types: far = minf(far, _near(d, r))
	return 0.0 if far > 900 else far * 1.3 / (SPEED * stride(int(far)))

static func walk(g: Dictionary, d: Dictionary) -> bool:
	var path: Array = d.task.path
	if path.is_empty(): return true
	if d.task.has("hop"):
		if Relay.holds(g, d): return false
		path = d.task.path
		if path.is_empty(): return true
	var to := Vector2(path[0])
	d.pos = d.pos.move_toward(to, pace(d) * (2.2 if Travel.aloft(d) else stride(path.size()) * (1.5 if Travel.riding(d) else Commons.RUN if d.task.kind in ["drill", "feast"] else 1.0) * World.pace(g, d.pos)) * Goods.drag(g, d) * Flags.drag(g, d.pos, false))
	if d.pos.distance_to(to) < 0.01:
		if not Travel.aloft(d): Roads.tread(g, path[0])
		if d.task.has("hop") and path.size() == 1: return false
		path.pop_front()
		if d.has("load"): Haul.passing(g, d)
		elif g.has("goods"): Goods.along(g, d)
	return path.is_empty()

static func step(g: Dictionary, d: Dictionary) -> void:
	var alarm := Combat.alarm(g)
	if not Crowd.many(g): _body(g, d)
	elif (int(g.time) + int(d.id)) % 4 == 0: _body(g, d, 4.0)
	if Relay.riding(d): return  # nobody gets off up there
	if d.downed: return
	if alarm and Aegis.holds(g, d):
		Aegis.uphold(g, d)
		return
	if alarm and Combat.wants_to_fight(g, d):
		Combat.fight(g, d)
		return
	if alarm and Combat.falls_back(g, d): return
	if d.task.get("kind", "") in ["fight", "flee", "uphold"]: d.task = {}
	if g.has("keep") and g.keep.fires: Bastion.calls(g, d)
	if d.task.is_empty(): _decide(g, d)
	elif d.task.kind not in ["eat", "sleep"] and int(g.time) % 40 == 0 and (d.food < 15 or d.rest < 16 + minf(20, _way_to(g, d, ["dorm", "long"]) * 0.22)):
		d.task = {}
		_decide(g, d)
	if d.task.is_empty(): return  # waiting for a turn to think
	if walk(g, d): _work(g, d)
	else: Commons.drawn(g, d)
	Halls.clock(g, d)

## Makes up someone's mind, if there is time for it in this step.
static func _decide(g: Dictionary, d: Dictionary) -> void:
	if not Crowd.turn(g): return
	Crowd.look(g)
	if Haul.due(g, d) and not Goods.leave(g, d): _start(g, d, "haul", Haul.store(g, d), 1)
	else: _choose(g, d)
	Crowd.done()

## Hunger, sleep and wounds, for `n` steps at once.
static func _body(g: Dictionary, d: Dictionary, n := 1.0) -> void:
	var realm := Person.realm(d)
	var easier: float = [1.0, 0.85, 0.6, 0.3][mini(3, realm)]
	var asleep: bool = d.task.get("kind", "") == "sleep" and d.task.path.is_empty()
	easier *= 1.0 - minf(0.8, Person.sum(d, "hunger"))
	if d.traits.has("toolborn"): d.food = maxf(d.food, 60)  # metal does not get hungry
	d.food = maxf(0, d.food - 0.11 * n * easier * (1.4 if d.traits.has("gluttonous") else 1.0) * (0.5 if asleep else 1.0))
	if not asleep and not Relay.at_rest(d): d.rest = maxf(0, d.rest - 0.2 * n * easier)
	var heal := 0.03 * (3.0 if asleep or d.downed else 1.0) * (2.0 if d.law == "greenwood" else 1.0) * (2.0 if d.traits.has("lotusborn") else 1.0) * (1.0 + Person.sum(d, "heal"))
	if d.downed and g.rooms.any(func(r: Dictionary) -> bool: return r.type == "infirmary" and r.done): heal *= 3.0 * Works.FORCE[Works.best(g.rooms, "infirmary")] * Refit.best(g, "infirmary")
	if d.food <= 0: heal = -0.04
	if heal > 0: heal *= Heaven.heals(g) * (1.5 if Four.on(g, "dragon") else 1.0) * Wardens.gift(g, "heal")
	d.hp = clampf(d.hp + heal * n, 0, Person.max_hp(d))
	if d.food <= 0 and d.hp <= 0:
		Sim.say(g, "%s starved to death." % d.name, "bad")
		Person.remove(g, d, true)
		return
	if d.hp < Person.max_hp(d) * 0.5 and g.pills.heal > 0:
		d.hp = minf(Person.max_hp(d), d.hp + 60 * Furnace.swallow(g, d, "heal"))
	if d.downed and d.hp >= Person.max_hp(d) * 0.4:
		d.downed = false
	# Someone always brings food to the wounded.
	if d.downed and d.food < 20: _eat(g, d)
	# In a crowd, what somebody feels like is added up twice an hour. Between those times the mood goes on towards it.
	if n == 1.0 or not d.has("aim") or (int(g.time) + int(d.id)) % 12 == 0: d.aim = Person.mood_target(d)
	d.mood = move_toward(d.mood, d.aim, 0.06 * n)

static func _eat(g: Dictionary, d: Dictionary, trek := false, cold := false) -> bool:
	if g.stock.meals >= 1:
		g.stock.meals -= 1
		d.food = minf(100, d.food + 70)
		if trek: Person.feel(g, d, "A long walk for a warm meal", 2, 1)
		elif cold: Person.feel(g, d, "Something from the larder", 4, 1)
		else: Person.feel(g, d, "A warm meal", 6, 1)
	elif g.stock.rice >= 1:
		g.stock.rice -= 1
		d.food = minf(100, d.food + 40)
		Person.feel(g, d, "Plain raw rice", -4, 1)
	else:
		return false
	return true

static func hour(g: Dictionary) -> float:
	return float(int(g.time) % Data.DAY) / Data.HOUR

static func _choose(g: Dictionary, d: Dictionary) -> void:
	Habit.settle(g, d)
	var ready := Foresight.ready_for(g, d)
	var c := World.center(g)
	# Whoever has far to go sets out in time.
	if (d.food < 35 + minf(25, _way_to(g, d, Goods.LARDERS) * 0.11) or ready == "eat") and g.stock.meals + g.stock.rice >= 1:
		var k: Array = g.rooms.filter(func(r: Dictionary) -> bool: return r.done and r.type in Goods.LARDERS)
		var to := c
		k.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Goods.table(d, a) < Goods.table(d, b))
		if k: to = _spot(g, k[0])
		_start(g, d, "eat", to, 12, {"room": k[0].id if k else -1})
		if d.task.path.size() > Goods.HOT and Goods.open(g): d.task.trek = true
		if k and k[0].type == Goods.ROOM: d.task.cold = true
		return
	var h := hour(g)
	var dark: bool = h >= 22 - minf(3, _way_to(g, d, ["dorm", "long"]) / Data.HOUR) or h < 5
	if Halls.works_nights(d): dark = h >= 4 and h < 13
	if d.rest < 12 + minf(24, _way_to(g, d, ["dorm", "long"]) * 0.22) or (d.rest < 75 and dark) or ready == "sleep" or d.ill and d.rest < 85:
		Beds.go(g, d)
		return
	if d.hp < Person.max_hp(d) * 0.35:
		_start(g, d, "rest", c, 60)
		return
	if Court.called(g) and not Golden.hidden(d):
		Court.go(g, d)
		return
	if d.has("penance") and Justice.held(g, d):
		Justice.go(g, d)
		return

	if Beyond.empty(g, d):
		d.why = "nobody is at home in there"
		var seat := _seats(g, d)
		_start(g, d, "meditate", _spot(g, seat[0]) if seat else c + Vector2i(d.id % 5 - 2, 3), 60, {"room": seat[0].id if seat else -1})
		return
	if Myself.is_me(d) and (Hand.again(g, d) or Myself.choose(g, d)): return
	if Golden.hidden(d):
		d.why = "a core has to settle"
		var hall := _seats(g, d)
		_start(g, d, "meditate", _spot(g, hall[0]) if hall else c + Vector2i(d.id % 5 - 2, 3), 80, {"room": hall[0].id if hall else -1})
		return

	if Hand.again(g, d): return
	if Commons.invited(g, d):
		Commons.join(g, d)
		return
	if Bazaar.calls(g, d):
		Bazaar.go(g, d)
		return
	if Mart.calls(g, d):
		Mart.go(g, d)
		if d.task: return
	if Commons.calls(g, d):
		Commons.go(g, d)
		return
	if Contest.calls(g, d):
		Contest.go(g, d)
		return

	var opts := _practice(g, d)
	var paper := Board.find(g, d.mission)
	if paper:
		var duty := Board.task(g, d, paper)
		if duty: opts.append(duty)
	if d.job:
		var post := Halls.duty(g, d)
		if post: opts.append(post)
	for o: Dictionary in opts: Mind.weigh(g, d, o)
	var chore := _best_chore(g, d)
	if chore: opts.append(chore)
	var fun := {}
	for o: Dictionary in Foresight.options(g, d):
		Mind.weigh(g, d, o)
		opts.append(o)
	for o: Dictionary in Mind.options(g, d):
		Mind.weigh(g, d, o)
		if fun.is_empty() or o.score > fun.score: fun = o
	if fun: opts.append(fun)
	if opts.is_empty():
		d.why = "there is nothing that needs doing"
		var p := c + Vector2i(Rng.i(g, -5, 5), Rng.i(g, -5, 5))
		_start(g, d, "wander", p, 20)
		return
	var pickd := Mind.pick(g, d, opts)
	Habit.begin(g, d, pickd.kind)
	_start(g, d, pickd.kind, pickd.pos, pickd.left, pickd.extra)
	Foresight.speak(g, d)

## Places to sit and gather Qi: ordinary halls, and those of frost and fire.
static func _seats(g: Dictionary, d: Dictionary) -> Array:
	var out := []
	for type: String in Data.SEATS: out.append_array(_open(g, type, d))
	return out

static func _near(d: Dictionary, r: Dictionary) -> float:
	return d.pos.distance_to(Vector2(r.x + 1, r.y + 1))

static func _best_chore(g: Dictionary, d: Dictionary) -> Dictionary:
	var best := {}
	var top := -1e9
	var mouths: int = g.disciples.size()
	var hungry: bool = g.stock.rice + g.stock.meals < mouths * 2
	var found := []
	var p: Dictionary = d.prio
	if p.build:
		var broken := Bastion.job(g, d)
		if broken: found.append({"kind": "mend", "prio": p.build * 1.8, "note": "the wall stands open" if broken.has("tile") else "it was damaged", "pos": broken.pos, "left": 40, "extra": broken})
		for r: Dictionary in g.rooms:
			if Works.wanted(r) and builders(g, r.id) < 3:
				found.append({"kind": "build", "prio": p.build * Works.call_for(g, r), "note": "it is not finished", "pos": _spot(g, r), "left": 60, "extra": {"room": r.id}})
	if p.farm or hungry:
		for type: String in ["field", "garden"]:
			for r: Dictionary in _open(g, type, d):
				if type == "field" and g.stock.rice > mouths * 8 or type == "garden" and g.stock.herbs > 60: continue
				if r.growth < 0 and not Draft.leaves(g, r) or r.growth >= 1:
					found.append({"kind": "farm", "prio": maxf(1, p.farm) * (3.0 if hungry and type == "field" else 1.3), "pos": _spot(g, r), "left": 40, "extra": {"room": r.id}})
	if (p.cook or g.stock.meals < 1) and not Spirits.refuses(d, "cook") and g.stock.rice >= 3 and g.stock.meals < mouths * 4:
		for r: Dictionary in _open(g, "kitchen", d):
			found.append({"kind": "cook", "note": "people must eat", "prio": maxf(1, p.cook) * (2.5 if g.stock.meals < mouths else 1.2), "pos": _spot(g, r), "left": 40, "extra": {"room": r.id}})
	if p.alchemy:
		var pill := Sim.next_order(g)
		if pill:
			for r: Dictionary in _open(g, "alchemy", d):
				found.append({"kind": "alchemy", "prio": p.alchemy * (1.4 if g.pills[pill] else 2.0), "pos": _spot(g, r), "left": Data.PILLS[pill].work, "extra": {"room": r.id, "pill": pill}})
	if p.forge:
		var slot := Items.next_craft(g)
		if slot:
			for r: Dictionary in _open(g, Data.CRAFT[slot].room, d):
				found.append({"kind": "forge", "prio": p.forge * 1.4, "note": "the racks are empty", "pos": _spot(g, r), "left": Data.CRAFT[slot].work, "extra": {"room": r.id, "slot": slot}})
	var seated: bool = d.get("bench", -1) >= 0 and hour(g) >= 7 and hour(g) < 19
	if p.forge or seated:
		var made := Wares.task(g, d)
		if made:
			made.prio = 7.0 if seated else p.forge * (1.1 + minf(0.6, Wares.rounds(d, Wares.ware(g, room(g, made.extra.room))) * 0.06))
			if seated: made.note = "that is my bench"
			found.append(made)
	if p.gather and not Spirits.refuses(d, "gather"):
		var vowed := Four.vowed(g)
		for res: String in Crowd.goods(g):
			var full: bool = g.stock[res] + Haul.coming(g, res) >= Foresight.target(g, res)
			# With full stores nobody cuts wood, unless it stands in a court where it is in the way.
			if full and not Precinct.littered(g, res): continue
			var n := Crowd.nearest(g, d.pos, res, func(x: Dictionary) -> bool: return not (vowed and x.kind == "tree") and not Crowd.claimed(g, x.id, d.id))
			if n.is_empty() or full and Precinct.at(g, Vector2i(n.x, n.y)).is_empty(): continue
			var lack: float = maxf(0, 1.0 - float(g.stock[res]) / Foresight.target(g, res))
			found.append({"kind": "gather", "note": "the court has to be cleared" if full else "we are short of %s" % Data.RES_NAME[res].to_lower(), "prio": p.gather * (0.8 + lack * 0.6), "pos": Vector2i(n.x, n.y), "left": Data.NODES[n.kind].work, "extra": {"res": res, "node": n.id}})
	var heap := Goods.task(g, d) if p.gather or p.farm or hungry else {}
	if heap:
		heap.prio *= maxf(1, maxi(p.gather, p.farm)) * (1.5 if hungry and Goods.find(g, heap.extra.heap).res.has("rice") else 1.0) * 0.6
		found.append(heap)
	if (p.gather or p.farm) and not Spirits.refuses(d, "gather"):
		var asked := Hand.errand(g, d)
		if asked: found.append(asked)
	for f: Dictionary in found:
		Mind.weigh(g, d, f)
		var s: float = f.score * 100.0 - minf(40, d.pos.distance_to(Vector2(f.pos))) * 1.5
		if s > top:
			top = s
			best = f
	return best

static func _practice(g: Dictionary, d: Dictionary, asked := false) -> Array:
	var opts := []
	var p: Dictionary = d.prio
	if (p.meditate or asked) and Cultivation.grows(g, d) and not Cultivation.is_full(d):
		opts.append({"kind": "meditate", "prio": float(p.meditate)})
	if p.study and d.insight < 100:
		var r := _open(g, "library", d)
		if r: opts.append({"kind": "study", "prio": float(p.study), "pos": _spot(g, r[0]), "extra": {"room": r[0].id}})
	if p.train and (d.skills.combat < 20 or d.flesh.on and not Flesh.ripe(d)):
		var r := _open(g, "yard", d)
		if r: opts.append({"kind": "train", "prio": float(p.train), "pos": _spot(g, r[0]), "extra": {"room": r[0].id}})
	if Arts.may_write(g, d):
		var r := _open(g, "library", d)
		opts.append({"kind": "write", "prio": 1.5 + Mind.temper(d).driven, "pos": _spot(g, r[0]) if r else World.center(g) + Vector2i(d.id % 5 - 2, 3), "extra": {"room": r[0].id if r else -1}})
	for o: Dictionary in opts:
		o.left = 70
		if o.kind == "meditate":
			var hall := {}
			var best := -1.0
			var halls := _seats(g, d)
			var rates := Cultivation.qi_rates(g, d, halls)
			for i in halls.size():
				var r: Dictionary = halls[i]
				var q: float = rates[i] * (1.0 - clampf((_near(d, r) - 24) / 120.0, 0, 0.6))  # a hall on another peak is a long walk
				if q > best:
					best = q
					hall = r
			o.pos = _spot(g, hall) if hall else World.center(g) + Vector2i(d.id % 5 - 2, 2)
			o.extra = {"room": hall.id if hall else -1}
	return opts

## Which attribute a kind of day slowly shapes.
const HONES := {"train": "bone", "build": "bone", "gather": "bone", "farm": "bone", "study": "wit", "write": "wit", "copy": "wit", "watch": "sense", "alchemy": "sense", "forge": "sense", "make": "sense", "meditate": "will"}

static func _work(g: Dictionary, d: Dictionary) -> void:
	var t: Dictionary = d.task
	if t.is_empty(): return
	var r := room(g, t.room) if t.room >= 0 else {}
	if t.room >= 0 and r.is_empty():
		d.task = {}
		return
	if t.kind == "sleep" and Crowd.many(g):
		# A sleeping crowd is counted every fourth step, like its hunger.
		if (int(g.time) + int(d.id)) % 4 == 0: _sleep(g, d, t, r, 4.0)
		if t.left <= 0 and d.task == t: d.task = {}
		return
	var hand := "mine" if t.kind == "gather" and Crowd.node(g, t.node).get("kind", "tree") != "tree" else "gather"
	var speed := _swift(g, d, {"build": "build", "mend": "build", "farm": "farm", "cook": "cook"}.get(t.kind, hand)) if t.kind in BY_PACE else 1.0
	if HONES.has(t.kind): Stats.grow(d, HONES[t.kind], 0.0012)
	match t.kind:
		"hand":
			if Origins.TIME.has(t.hand) and not Cast.sit(g, d, t): return
			t.left -= 1
			if t.left <= 0:
				var o := Person.find(g, t.with)
				if o: Myself._ours(g, func() -> void: Myself.done(g, d, t.hand, o))
		"build":
			Person.learn(d, "build", 0.006)
			if Works.work(g, r, speed): t.left = 0
			t.left -= 1
		"mend":
			t.left -= speed
			Person.learn(d, "build", 0.006)
			if t.left <= 0: Bastion.mended(g, t)
		"douse": Bastion.douse(g, d)
		"row":
			# Nobody quarrels alone: they wait for the other, and go when the other does.
			var o := Person.find(g, t.with)
			if o.is_empty() or o.task.get("scene", -1) != t.scene: t.left = 0
			elif o.task.path.is_empty(): t.left -= 1
		"court", "penance", "lesson", "muster": t.left -= 1
		"haul":
			Haul.drop(g, d)
			t.left = 0
		"port":
			t.left -= 1
			if t.left <= 0: Goods.pick(g, d, t.heap)
		"farm":
			t.left -= speed
			Person.learn(d, "farm", 0.006)
			if t.left <= 0:
				if r.growth >= 1:
					if r.type == "field": Haul.take(g, d, "rice", 14 + (4 if Rng.chance(g, d.skills.farm * 0.025) else 0))
					else:
						Haul.take(g, d, "herbs", 7)
						if Rng.chance(g, 0.25): _rare(g, d, 0.1, Climate.air(g, r))
					r.growth = -1.0
					Haul.more(d)
				else:
					r.growth = 0.0
		"cook":
			t.left -= speed * FengShui.power(g, r)
			Person.learn(d, "cook", 0.006)
			if t.left <= 0 and g.stock.rice >= 3:
				g.stock.rice -= 3
				Titles.did(d, "cook")
				g.stock.meals += 4 + int(Rng.chance(g, d.skills.cook * 0.03))
		"gather":
			t.left -= speed
			Person.learn(d, hand, 0.006)
			if t.left <= 0:
				for n: Dictionary in [Crowd.node(g, t.node)]:
					if n and n.regrow <= g.time:
						var def: Dictionary = Data.NODES[n.kind]
						Haul.take(g, d, def.res, maxi(1, int(def.yield * (Hardship.mod(g, "vein", 1.0) if def.res == "spirit" else 1.0))))
						var more: float = Person.sum(d, "find") * def.yield
						if more > 0: Haul.take(g, d, def.res, int(more) + int(Rng.chance(g, fmod(more, 1.0))))
						Board.did(g, d, "gather", def.res, def.yield)
						if hand == "mine" and Rng.chance(g, d.skills.mine * 0.025): Haul.take(g, d, def.res, 1)
						if def.has("ore"):
							Haul.take(g, d, "ore", def.ore)
							Board.did(g, d, "gather", "ore", def.ore)
						n.regrow = Precinct.again(g, n)
						Haul.more(d)
						g.fx.append({"kind": "fell", "pos": Vector2(n.x, n.y), "node": n.id, "what": n.kind, "from": d.pos})
		"alchemy":
			t.left -= _pace(g, d, "alchemy") * FengShui.power(g, r) * Goods.at_hand(g, r) * (1.5 if d.law == "ember" else 1.0) * (1.0 + Person.sum(d, "brew"))
			Person.learn(d, "alchemy", 0.01)
			if t.left <= 0: _finish_pill(g, d, t.pill)
		"forge":
			t.left -= _pace(g, d, "craft") * FengShui.power(g, r) * Goods.at_hand(g, r)
			Person.learn(d, "craft", 0.01)
			if t.left <= 0: _finish_craft(g, d, t)
		"make": Wares.work(g, d, r, t)
		"forage":
			t.left -= speed
			Person.learn(d, "gather", 0.004)
			if t.left <= 0:
				Haul.take(g, d, "herbs", 3)
				Haul.more(d)
				if Rng.chance(g, 0.35): _rare(g, d, 0.1, Climate.outside(g))
				Board.did(g, d, "gather", "herbs", 3)
		"hunt":
			t.left -= speed
			Person.learn(d, "combat", 0.008)
			Person.learn(d, "beast", 0.004)
			if t.left <= 0:
				Haul.take(g, d, "hide", 1)
				Haul.more(d)
				if Rng.chance(g, 0.4): g.stock.meals += 2
				if Rng.chance(g, 0.04): d.hp = maxf(5, d.hp - 18)
		"copy":
			t.left -= 1
			d.insight = minf(100, d.insight + 0.025)
			Person.learn(d, "lore", 0.004)
			if t.left <= 0: Market.earn(g, "Copies sold", 0.45 * (1 + 0.25 * Halls.grade(d, "scripture") + 0.02 * d.skills.lore))
		"trade":
			t.left -= Works.force(r)
			if t.left <= 0 and not Market.trade(g, d): Market.earn(g, "Stall rents", 0.4)
		"vault":
			t.left -= 1
			Person.learn(d, "qisense", 0.006)
		"letters":
			t.left -= 1
			if t.left <= 0:
				var cold: Array = g.sects.keys().filter(func(id: String) -> bool: return g.sects[id].rel > -60 and g.sects[id].rel < 70)
				if cold: g.sects[Rng.pick(g, cold)].rel += 0.6 + 0.3 * Halls.grade(d, "road")
		"treat":
			t.left -= 1
			var o := Person.find(g, t.with)
			if o.is_empty() or o.hp >= Person.max_hp(o): t.left = 0
			elif d.pos.distance_to(o.pos) < 3.5:
				o.hp = minf(Person.max_hp(o), o.hp + 0.2 * (1 + d.skills.heal * 0.08))
				Person.learn(d, "heal", 0.02)
				# A master's light reaches whoever lies near.
				if d.skills.heal >= 12:
					for x: Dictionary in g.disciples: if x.id != o.id and x.hp < Person.max_hp(x) and x.pos.distance_to(o.pos) < 3.5: x.hp = minf(Person.max_hp(x), x.hp + 0.004 * d.skills.heal)
			if t.left <= 0 and t.get("own", false): Debts.cared(g, d, o, t.was)
		"watch":
			t.left -= 1
			if d.job: Person.learn(d, "combat", 0.006)
			Person.learn(d, "step", 0.006)
			if t.left <= 0: Board.did(g, d, "watch", "", 2)
		"write":
			t.left -= 1
			Arts.muse(g, d, 1.0 + (0.5 if r else 0.0) + (0.5 if d.traits.has("prodigy") else 0.0))
			if d.muse.is_empty(): t.left = 0
		"read":
			t.left -= 1
			if t.left <= 0:
				d.looked = g.time
				Board.choose(g, d)
		"depart":
			t.left -= 1
			if t.left <= 0:
				_depart(g, d, t)
				return
		"study":
			t.left -= 1
			if not t.has("begun"):
				t.begun = true
				var today := int(g.time / Data.DAY)
				if g.pills.clarity > 0 and d.get("clear_day", -1) != today and d.insight < 90 and not Furnace.wary(d):
					d.clear_day = today
					d.insight += 6 * Furnace.swallow(g, d, "clarity")
				Arts.practise(g, d, true, 0)
			d.insight = minf(100, d.insight + 0.07 * FengShui.power(g, r) * (1.4 if d.law == "tide" else 1.0) * (1.3 if d.traits.has("curious") else 1.0) * (1.0 + Person.sum(d, "insight")) * Callings.learned(g))
			Person.learn(d, "lore", 0.012)
			if t.left <= 0: Person.check_ambition(g, d)
		"train":
			t.left -= 1
			Person.learn(d, "combat", (0.04 if d.path == "sword" else 0.02) * FengShui.power(g, r))
			Person.learn(d, "guard", 0.015)
			Person.learn(d, "step", 0.008)
			Flesh.gain(d, 3.5 * FengShui.power(g, r))
			if t.left <= 0: Arts.practise(g, d, false, 9.0)
		"meditate":
			if not t.has("begun"):
				t.begun = true
				var today := int(g.time / Data.DAY)
				if g.pills.qi > 0 and d.pill_day != today and d.stage > 0 and need_left(d) > 30 and not Furnace.wary(d):
					d.pill_day = today
					Cultivation.gain(g, d, 30 * Furnace.swallow(g, d, "qi"))
			t.left -= 1
			if not t.has("rate") or int(t.left) % 10 == 0: t.rate = Cultivation.qi_rate(g, d, r)
			Cultivation.gain(g, d, t.rate)
			Person.learn(d, "qisense", 0.005)
			if Cultivation.is_full(d) and not Golden.hidden(d): t.left = 0
		"chat", "spar", "teach": Mind.together(g, d, t)
		"nurse": Foresight.nurse(g, d, t)
		"tend":
			t.left -= 1
			var o := Person.find(g, t.with)
			if o.is_empty() or not o.downed: t.left = 0
			elif d.pos.distance_to(o.pos) < 2.5:
				o.hp += 0.12
				if o.hp >= Person.max_hp(o) * 0.4:
					Mind.remember(g, o, "saved", "%s nursed me back" % d.name.get_slice(" ", 1), 9, d.id)
					Person.change_bond(g, d, o, 14)
		"visit":
			t.left -= 1
			match t.wonder:
				"spring":
					d.rest = minf(100, d.rest + 0.5)
					d.hp = minf(Person.max_hp(d), d.hp + 0.12)
				"stele": d.insight = minf(100, d.insight + 0.05)
			if t.left <= 0:
				Person.feel(g, d, ("Sat under %s" if t.wonder.begins_with("tree_") else "Visited %s") % World.called(t.wonder).to_lower(), 7 if t.wonder in ["elder", "shrine"] or t.wonder.begins_with("tree_") else 4, 1.5)
				Mind.fulfil(g, d, "visit")
				Board.did(g, d, "visit")
				if t.wonder == "shrine": d.demon = maxf(0, d.demon - 8)
				if d.oath.get("kind", "") == "rest" or t.has("for_mission"): Lives.kept(g, d, "rest")
		"browse":
			t.left -= 1
			if t.left <= 0:
				if t.has("shop"): Mart.visit(g, d, t)
				else: Bazaar.browse(g, d, t)
		"mourn":
			t.left -= 1
			if t.left <= 0:
				Person.feel(g, d, "Said goodbye", 9, 4)
				Mind.fulfil(g, d, "mourn")
				Souls.mourned(g)
		"eat":
			t.left -= 1
			if t.left <= 0: _eat(g, d, t.has("trek"), t.has("cold"))
		"sleep":
			_sleep(g, d, t, r, 1.0)
		_:
			if Commons.work(g, d, t): pass
			elif Callings.KINDS.has(t.kind): Callings.work(g, d, t)
			else: t.left -= 1
	if t.left <= 0 and d.task == t:
		if t.kind in ["meditate", "alchemy", "train", "study"]: Mind.fulfil(g, d, t.kind)
		if t.kind in ["meditate", "train", "study"]: Board.did(g, d, t.kind, "", 3.5)
		d.task = {}

static func _sleep(g: Dictionary, d: Dictionary, t: Dictionary, r: Dictionary, n: float) -> void:
	if r.is_empty() and (int(g.time) + int(d.id)) % 16 == 0:
		Beds.better(g, d)
		if d.task != t: return
	d.rest = minf(100, d.rest + (0.7 * FengShui.power(g, r) if r else 0.45) * n)
	if d.rest >= 100 or d.food <= 0 or (d.food < 10 and d.rest > 40):
		if r: Person.feel(g, d, "Slept in a real bed", 5, 1)
		else: Person.feel(g, d, "Slept on the ground", -10, 1)
		t.left = 0

static func need_left(d: Dictionary) -> float:
	return Cultivation.need(d) - d.qi

## Walks out of the valley, alone or with a friend.
static func _depart(g: Dictionary, d: Dictionary, t: Dictionary) -> void:
	d.task = {}
	var party := [d.id]
	if t.get("buddy", -1) >= 0 and Region.can_go(Person.find(g, t.buddy) if Person.find(g, t.buddy) else {"downed": true}) == "": party.append(t.buddy)
	Region.send(g, party, t.site, t.aim, t.mission < 0)

## Something in the basket that is not like the others.
static func _rare(g: Dictionary, d: Dictionary, great: float, air := INF) -> void:
	var k := Furnace.gather(g, great, air)
	Sim.say(g, "%s found %s among the weeds." % [d.name, Furnace.SIMPLES[k].name], "good", d.id)

static func _finish_craft(g: Dictionary, d: Dictionary, t: Dictionary) -> void:
	var it := Items.craft(g, d, t.slot)
	if it.is_empty() or it.loan: return
	var m := Board.find(g, d.mission)
	var by := Person.find(g, m.by) if m and m.kind == "craft" and m.what == t.slot else {}
	if by: Items.receive(g, by, it)
	else: g.vault.append(it)
	Board.did(g, d, "craft", t.slot)

static func _finish_pill(g: Dictionary, d: Dictionary, pill: String) -> void:
	var def: Dictionary = Data.PILLS[pill]
	if not Sim.can_afford(g, def.cost): return
	Sim.pay(g, def.cost)
	var slow := Relics.on(g, "cauldron")
	if slow or Rng.chance(g, (pill_chance(d, pill) + (12 if Four.has(g, "bird") else 0) + int(Wardens.gift(g, "pills"))) / 100.0):
		# A practised hand sometimes gets two from one furnace.
		var two := slow or Rng.chance(g, d.skills.alchemy * 0.02 + (0.2 if d.path == "cauldron" else 0.0))
		Furnace.store(g, pill, 2 if two else 1, Ling.bottled(g, clampi(Items.roll_grade(g, d.skills.alchemy) - 1, 0, 2)))
		d.brewed += 1
		Board.did(g, d, "brew", pill)
		Rivalry.murmur(g, "pill", "%s refined a %s." % [d.name, def.name[0].to_lower() + def.name.substr(1) if pill != "qi" else def.name], "info", d.id)
		Person.check_ambition(g, d)
	else:
		Sim.say(g, "The furnace cracked: %s ruined a %s." % [d.name, def.name[0].to_lower() + def.name.substr(1) if pill != "qi" else def.name], "bad", d.id)
	Person.learn(d, "alchemy", 0.8)

static func pill_chance(d: Dictionary, pill: String) -> int:
	return clampi(int((85 if d.path == "cauldron" else 75) + (20 if d.traits.has("emberear") else 0) + Halls.grade(d, "cauldron") * 4 + (d.skills.alchemy - Data.PILLS[pill].diff) * 5 + Stats.edge(d, "sense") * 0.8), 25, 98)

## How fast somebody works, with what fate adds to it.
## The work that goes faster in quick hands and is counted at every step.
const BY_PACE := ["build", "mend", "farm", "cook", "gather", "forage", "hunt"]
static var _swiftness := {}  ## number to [step, skill, pace]

## How fast someone works. In a crowd it is worked out anew every eighth step.
static func _swift(g: Dictionary, d: Dictionary, skill: String) -> float:
	if not Crowd.many(g): return _pace(g, d, skill)
	var was: Array = _swiftness.get(d.id, [])
	if was and was[1] == skill and g.time >= was[0] and g.time - was[0] < 8 and was[3] == d.look: return was[2]
	var v := _pace(g, d, skill)
	_swiftness[d.id] = [g.time, skill, v, d.look]
	return v

static func _pace(g: Dictionary, d: Dictionary, skill: String) -> float: return Person.work_speed(d, skill) * Tenets.pace(g, skill) * (1.0 + Fate.sum(g, "work") / 100.0)
