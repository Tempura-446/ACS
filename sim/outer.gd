class_name Outer
## The outer court 外门: mortals who farm, haul, cook and sweep so that disciples can sit still. They are looked after
## as a group: how many do what, what they are paid, who keeps an eye on them. Now and then one of them turns out to be more.

const BEDS := 8  ## hands to one court
const RICE := 1.0  ## what one of them eats in a day
const JOBS := {
	"farm": {"name": "Fields", "han": "种田", "make": "rice", "per": 3.4, "text": "Rice, more in autumn, little in winter"},
	"wood": {"name": "Timber", "han": "伐木", "make": "wood", "per": 3.6, "text": "Timber, up to what the stores hold"},
	"stone": {"name": "Quarry", "han": "采石", "make": "stone", "per": 3.2, "text": "Stone, up to what the stores hold"},
	"herbs": {"name": "Herb picking", "han": "采药", "make": "herbs", "per": 1.0, "text": "Herbs from the slopes"},
	"cook": {"name": "Kitchen", "han": "炊事", "make": "meals", "per": 9.0, "text": "Warm meals from our rice. Needs a kitchen"},
	"care": {"name": "Sweeping and washing", "han": "洒扫", "make": "", "per": 0.0, "text": "Everyone at home is happier and heals faster"},
}
const PAY := [["Food and a roof", 0.0, -16], ["Fair wages", 0.16, 6], ["Generous wages", 0.36, 18]]
const FULL := {"wood": 160, "stone": 160, "rice": 200, "herbs": 80}

static func fresh(g: Dictionary) -> void:
	if not g.has("outer"): g.outer = {"n": 0, "jobs": {}, "mood": 60.0, "pay": 1, "head": -1, "made": {}, "part": {}, "owed": 0.0, "talent": g.time + 6 * Data.DAY, "talk": g.time + 5 * Data.DAY, "called": -9999, "raised": 0, "strike": 0, "waiting": []}
	for j: String in JOBS: if not g.outer.jobs.has(j): g.outer.jobs[j] = 0

static func courts(g: Dictionary) -> int:
	return g.rooms.filter(func(r: Dictionary) -> bool: return r.type == "outer" and r.done).size()

## Counted at home, also while the master is somewhere else.
static func _rooms(g: Dictionary) -> Array:
	return g.away.rooms if War.on(g) else g.rooms

static func open(g: Dictionary) -> bool:
	return _rooms(g).any(func(r: Dictionary) -> bool: return r.type == "outer" and r.done)

static func most(g: Dictionary) -> int:
	return BEDS * _rooms(g).filter(func(r: Dictionary) -> bool: return r.type == "outer" and r.done).size()

static func room_left(g: Dictionary) -> int:
	return maxi(0, most(g) - g.outer.n)

static func idle(g: Dictionary) -> int:
	var v: int = g.outer.n
	for j: String in JOBS: v -= g.outer.jobs[j]
	return v

static func head(g: Dictionary) -> Dictionary:
	return Person.find(g, g.outer.head)

## Somebody who is good with people gets more done with the same hands, and hears the grumbling before it grows.
static func gift(d: Dictionary) -> int:
	return clampi(roundi(6 + Stats.edge(d, "grace") * 1.5 + d.skills.talk * 0.8 + Stats.edge(d, "will") * 0.5), 0, 35)

# --- coming and going ---

static func join(g: Dictionary, n: int, why := "") -> int:
	n = mini(n, room_left(g))
	if n < 1: return 0
	var o: Dictionary = g.outer
	o.n += n
	# New ones go where they are needed most, until somebody says otherwise.
	for i in n: _place(g)
	if why: Sim.say(g, why % n, "good")
	return n

static func _place(g: Dictionary) -> void:
	var o: Dictionary = g.outer
	var want := {"farm": 3.0, "wood": 1.0, "stone": 0.8, "herbs": 0.7, "cook": 1.0 if Goals._has(g, "kitchen") else 0.0, "care": 0.6}
	var best := "farm"
	for j: String in JOBS: if want[j] / (o.jobs[j] + 1.0) > want[best] / (o.jobs[best] + 1.0): best = j
	o.jobs[best] += 1

static func leave(g: Dictionary, n: int) -> void:
	var o: Dictionary = g.outer
	n = mini(n, o.n)
	var free := idle(g)
	o.n -= n
	for i in maxi(0, n - free):
		var big: String = JOBS.keys().reduce(func(a: String, b: String) -> String: return a if o.jobs[a] >= o.jobs[b] else b)
		o.jobs[big] -= 1

static func set_job(g: Dictionary, j: String, by: int) -> bool:
	var o: Dictionary = g.outer
	if by > 0 and idle(g) < 1 or by < 0 and o.jobs[j] < 1: return false
	o.jobs[j] += by
	return true

static func call_problem(g: Dictionary) -> String:
	if not open(g): return "Build an outer court first"
	if room_left(g) < 1: return "Every mat in the court is taken"
	if g.time - g.outer.called < 5 * Data.DAY: return "The crier is still on the road"
	if g.stock.spirit < 3: return "Needs 3 spirit stones"
	return ""

## Sends a crier down to the villages. People come the day after.
static func call_for(g: Dictionary) -> bool:
	if call_problem(g): return false
	Market.spend(g, "The outer court", 3)
	g.outer.called = g.time
	g.outer.waiting.append({"at": g.time + Data.DAY, "n": Rng.i(g, 2, 3) + int(g.fame > 25) + int(g.outer.mood > 65)})
	Sim.say(g, "A crier goes down to the villages: the mountain has work, and rice.", "info")
	return true

## Those the gate turned away on admission day may still stay, with a broom.
static func turned_away(g: Dictionary, n: int) -> void:
	if not open(g) or n < 1: return
	join(g, ceili(n * 0.6), "%d of those who were turned away stay in the outer court. A broom is a beginning, they say.")

# --- the work ---

static func _air(g: Dictionary, j: String) -> float:
	var s: String = Cultivation.season(g)[0]
	if j == "farm": return {"Winter": 0.35, "Autumn": 1.35, "Summer": 1.1}.get(s, 1.0)
	return {"Winter": 0.6}.get(s, 1.0) if j == "herbs" else 1.0

static func pace(g: Dictionary) -> float:
	var o: Dictionary = g.outer
	if o.strike > g.time: return 0.0
	var h := head(g)
	return lerpf(0.6, 1.15, clampf(o.mood / 80.0, 0, 1)) * (1.0 + (gift(h) * 0.01 if h else 0.0))

## A day's work of one job, as it stands.
static func makes(g: Dictionary, j: String) -> float:
	return g.outer.jobs[j] * JOBS[j].per * pace(g) * _air(g, j)

static func wages(g: Dictionary) -> float:
	return g.outer.n * PAY[g.outer.pay][1]

## Why they feel as they do: [reason, points].
static func reasons(g: Dictionary) -> Array:
	var o: Dictionary = g.outer
	var out := [["Work and a roof", 48], [PAY[o.pay][0], PAY[o.pay][2]]]
	if g.stock.rice + g.stock.meals < 1: out.append(["Empty bowls", -45])
	elif g.stock.meals >= o.n: out.append(["Warm meals", 6])
	var h := head(g)
	if h: out.append(["%s looks after them" % Lives.short(h), clampi(roundi(gift(h) * 0.5), 1, 14)])
	elif o.n > 5: out.append(["Nobody speaks for them", -8])
	if o.raised: out.append(["One of us wears a disciple's robe", mini(12, o.raised * 4)])
	if g.stock.spirit < 1 and o.pay: out.append(["Wages are late", -20])
	if g.virtue < -20: out.append(["What people say about this mountain", -8])
	elif g.virtue > 30: out.append(["What people say about this mountain", 6])
	return out

static func aim(g: Dictionary) -> float:
	return clampf(reasons(g).reduce(func(v: float, r: Array) -> float: return v + r[1], 0.0), 0, 100)

static func hourly(g: Dictionary) -> void:
	var o: Dictionary = g.outer
	if o.n < 1 and o.waiting.is_empty(): return
	for w: Dictionary in o.waiting.duplicate():
		if g.time >= w.at:
			o.waiting.erase(w)
			join(g, w.n, "%d people with bundles stand at the gate and ask where the brooms are.")
	if g.enemies or o.n < 1: return
	o.mood = move_toward(o.mood, aim(g), 1.2)
	# They eat what everybody eats, but the disciples' supper comes first.
	o.owed += o.n * RICE / 24.0
	while o.owed >= 1.0:
		o.owed -= 1.0
		if g.stock.rice >= 1: g.stock.rice -= 1
		elif g.stock.meals > g.disciples.size(): g.stock.meals -= 1
		else: o.mood = maxf(0, o.mood - 1.5)
	var h := Brain.hour(g)
	if h < 6 or h >= 20: return
	for j: String in JOBS:
		if j == "care" or o.jobs[j] < 1: continue
		var res: String = JOBS[j].make
		if j == "cook":
			if not Goals._has(g, "kitchen") or g.stock.rice < 6 or g.stock.meals >= (g.disciples.size() + 2) * 5: continue
		elif g.stock[res] >= maxi(FULL[res], g.targets.get(res, 0)): continue
		o.part[j] = o.part.get(j, 0.0) + makes(g, j) / 14.0
		# Four bowls from three measures of rice, as in our own kitchen.
		var lot := 4 if j == "cook" else 1
		while o.part[j] >= lot:
			o.part[j] -= lot
			if j == "cook":
				if g.stock.rice < 3: break
				g.stock.rice -= 3
			g.stock[res] += lot
			o.made[res] = o.made.get(res, 0) + lot
	if o.jobs.care and o.strike <= g.time:
		var good := care(g)
		for d: Dictionary in g.disciples:
			d.hp = minf(Person.max_hp(d), d.hp + 0.25 * good)
			if int(h) == 8: Person.feel(g, d, "Clean floors and folded robes", good, 1)

## How much brighter the house is for being swept.
static func care(g: Dictionary) -> int:
	return clampi(roundi(8.0 * g.outer.jobs.care * pace(g) / maxf(3, g.disciples.size())), 1, 8)

static func daily(g: Dictionary) -> void:
	var o: Dictionary = g.outer
	if o.n < 1 or not open(g): return
	var cost := wages(g)
	if cost > 0:
		if g.stock.spirit >= ceili(cost): Market.earn(g, "The outer court", -cost)
		else: o.mood = maxf(0, o.mood - 6)
	var over: int = o.n - most(g)
	if over > 0:
		leave(g, over)
		Sim.say(g, "%d of the hands have nowhere to sleep, and go home." % over, "bad")
	var h := head(g)
	if h:
		Person.learn(h, "talk", 1.0)
		Stats.grow(h, "grace", 0.08)
		# It is an honour, and it eats the best hour of the morning.
		h.qi = maxf(0, h.qi - 2)
	elif o.head >= 0 and Person.any(g, o.head).is_empty(): o.head = -1
	if o.mood < 22 and Rng.chance(g, 0.5):
		leave(g, 1)
		Sim.say(g, "Somebody from the outer court left before dawn, and swept the steps on the way down.", "bad")
	elif o.mood > 58 and room_left(g) > 0 and Rng.chance(g, 0.14): join(g, 1, "%d more for the outer court. A cousin, naturally.")
	_matter(g)

# --- what comes up ---

const LINE := ["counted the stars in the wash bucket, and got the number right", "swept the training yard in the steps of the Falling Leaf form, and did not know it", "has been keeping one leaf in the air all morning, by looking at it", "carried a boulder out of the field, set it down, and only then asked if it was heavy", "corrected a character on the scripture pavilion's sign", "sat down for a moment on a ley line, and got up three hours later with frost in their hair"]

static func _matter(g: Dictionary) -> void:
	var o: Dictionary = g.outer
	if g.event or g.enemies or g.trib or g.bout: return
	if o.mood < 30 and o.n >= 4 and o.strike < g.time and g.time > o.talk:
		o.talk = g.time + 5 * Data.DAY
		g.event = {"id": "outer", "mode": "strike"}
		return
	if g.time >= o.talent and o.n >= 3:
		o.talent = g.time + Rng.i(g, 6, 10) * Data.DAY
		var p := talent(g)
		g.event = {"id": "outer", "mode": "talent", "recruit": p, "face": p, "line": Rng.i(g, 0, LINE.size() - 1)}
		return
	if g.time >= o.talk and o.n >= 4 and g.disciples.size() > 2 and Rng.chance(g, 0.35):
		o.talk = g.time + 6 * Data.DAY
		var all: Array = g.disciples.duplicate()
		all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Mind.temper(a).social < Mind.temper(b).social)
		g.event = {"id": "outer", "mode": "bucket", "who": all[Rng.i(g, 0, mini(2, all.size() - 1))].id}

## Someone who has carried water for a year is no stranger to hard work, and may be a good deal more than that.
static func talent(g: Dictionary) -> Dictionary:
	var p := Admission.applicant(g)
	if Rng.chance(g, 0.35):
		var el := Admission.best_root(p)
		p.roots[el] = clampi(p.roots[el] + Rng.i(g, 8, 25), 3, 99)
	for k: String in ["farm", "cook", "gather"]: p.skills[k] = Rng.between(g, 3, 8)
	p.loyal = clampf(p.loyal + 12, 0, 100)
	return p

static func options(g: Dictionary) -> Array:
	var e: Dictionary = g.event
	match e.mode:
		"talent":
			var free := Admission.free_beds(g) > 0
			return [["take", "Give them a disciple's robe", "Gain a disciple, and the outer court is proud" if free else "No free bed", free],
				["book", "Lend them a book, and leave them where they are", "Outer court mood +8. They may surprise us on admission day", true],
				["stay", "Everyone has a good day now and then", "Outer court mood -4", true]]
		"strike":
			var cost := maxi(4, ceili(g.outer.n * 0.6))
			return [["pay", "Pay them, and say sorry", "Lose %d spirit stones. Outer court mood +30" % cost, g.stock.spirit >= cost],
				["feast", "Eat with them", "Lose 12 rice. Outer court mood +18, everyone's mood +4", g.stock.rice >= 12],
				["wait", "Wait it out", "No work for two days, and %d of them leave" % ceili(g.outer.n * 0.25), true]]
	var n: String = Lives.short(Person.find(g, e.who)) if Person.find(g, e.who) else "Somebody"
	return [["sorry", "%s carries water with them for a day" % n, "%s's mood -8, footwork and grace grow. Outer court mood +12" % n, true],
		["coin", "Pay for the bucket", "Lose 1 spirit stone. Outer court mood +4", g.stock.spirit >= 1],
		["stay", "Disciples are disciples", "%s's mood +4. Outer court mood -12" % n, true]]

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	var o := {"title": "", "text": ""}
	match e.mode:
		"talent":
			var p: Dictionary = e.recruit
			var el := Admission.best_root(p)
			o = {"title": "Behind the broom", "text": "%s of the outer court %s. The root stone says %s, %d%s." % [p.name, LINE[e.line], Data.EL_NAME[el].to_lower(), p.roots[el], ", and then it cracked" if p.traits.has("prodigy") else ""]}
		"strike": o = {"title": "Brooms against the wall", "text": "This morning %d brooms are leaning against the wall of the outer court, in a very straight line. Nobody is shouting. That is what worries the cook." % g.outer.n}
		"bucket":
			var n: String = Person.find(g, e.who).get("name", "Somebody")
			o = {"title": "A bucket on the stairs", "text": "%s was in a hurry, and somebody from the outer court was in the way. There is water on eleven steps, and the whole court is looking at you." % n}
	o.options = options(g).map(func(x: Array) -> Array: return x.slice(1))
	return o

static func choose(g: Dictionary, i: int) -> void:
	var all := options(g)
	if i < 0 or i >= all.size() or not all[i][3]: return
	var k: String = all[i][0]
	var e: Dictionary = g.event
	var o: Dictionary = g.outer
	g.event = {}
	var warm := func(v: float) -> void: o.mood = clampf(o.mood + v, 0, 100)
	match e.mode:
		"talent":
			match k:
				"take":
					leave(g, 1)
					o.raised += 1
					Admission.join(g, e.recruit)
					Mind.remember(g, e.recruit, "home", "I came for the rice, and they gave me a robe", 9)
					warm.call(10)
				"book":
					warm.call(8)
					g.outer.reader = e.recruit
					Sim.say(g, "%s reads by the kitchen fire until the oil runs out." % e.recruit.name, "good")
				_: warm.call(-4)
		"strike":
			match k:
				"pay":
					Market.spend(g, "The outer court", maxi(4, ceili(o.n * 0.6)))
					warm.call(30)
					Sim.say(g, "The brooms are gone from the wall before the tea is cold.", "good")
				"feast":
					g.stock.rice -= 12
					warm.call(18)
					for d: Dictionary in g.disciples: Person.feel(g, d, "We ate with the outer court", 4, 2)
					Sim.say(g, "One long table, and nobody can say afterwards where the outer court ended.", "good")
				"wait":
					var gone := ceili(o.n * 0.25)
					leave(g, gone)
					o.strike = g.time + 2 * Data.DAY
					warm.call(8)
					Sim.say(g, "For two days nobody cooks but us. %d of them do not come back." % gone, "bad")
		"bucket":
			var d := Person.find(g, e.who)
			match k:
				"sorry":
					warm.call(12)
					if d:
						Person.feel(g, d, "I carried water all day", -8, 2)
						Person.learn(d, "step", 6)
						Stats.grow(d, "grace", 0.6)
				"coin":
					Market.spend(g, "The outer court", 1)
					warm.call(4)
				_:
					warm.call(-12)
					if d: Person.feel(g, d, "The master took my side", 4, 2)

## On admission day the one with the borrowed book steps out of the outer court and stands with the others.
static func reader(g: Dictionary) -> Dictionary:
	var p: Dictionary = g.outer.get("reader", {})
	if p.is_empty(): return {}
	g.outer.reader = {}
	Admission.season(p, 1 + int(Rng.chance(g, 0.5)))
	p.insight = 25.0
	return p

## Everyone in the outer court whose sheet the rules must keep up to date.
static func people_of(g: Dictionary) -> Array:
	var p: Dictionary = g.get("outer", {}).get("reader", {})
	return [p] if p else []
