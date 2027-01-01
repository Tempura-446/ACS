class_name Battle
## Command on both sides of a raid. We choose places, a formation, orders and one act of the master's own.
## The other side has a captain who does the same with what they can see. Nobody on either side reads the other's mind.

const FORMS := Forms.LIST
const PACE := 0.7  ## blows in a commanded battle are softer on both sides, so that orders have time to matter
const GAIN := 1.18  ## for the formation that beats the other
const LOSS := 0.87
const ORDERS := {
	"free": ["Fight freely", "Each fights as they think best."],
	"hold": ["Hold", "Stand together where the enemy must come. Takes 8% less. Does not chase."],
	"charge": ["Charge", "Go to them at once. Hits 15% harder, takes 10% more."],
	"captain": ["Take the captain", "Everyone goes for the one who gives the orders. Without them their formation breaks. Without a captain they hit 25% softer, and some run."],
	"back": ["Fall back", "To the towers. Takes 28% less and catches breath, but hardly hits."],
	"protect": ["Protect someone", "Stand around one person. They take 40% less while a friend is near."],
}
const FOE := {
	"lure": ["Draw them out", "Half of them turn towards the stores. Charge while they are split."],
	"brace": ["Close ranks", "Shoulder to shoulder, waiting for us to run onto their blades. Hold, and let them come."],
	"screen": ["Guard the captain", "Two stand before the captain, who takes 40% less. The others are fewer now: charge them."],
	"press": ["Press on", "They hit harder, and the captain is left with few around them. Hold, or take the captain."],
	"hunt": ["Pick one", "They all go for %s. Protect them."],
}
## Where their order meets ours: [our blows, their blows]. "" is any order not named. Checked by tests/train.gd -- matrix.
const MEET := {
	"lure": {"": [1.0, 1.0], "charge": [1.2, 0.85], "hold": [1.0, 1.25], "protect": [1.0, 1.15]},
	"brace": {"": [0.86, 0.92], "charge": [0.72, 1.0], "hold": [0.98, 0.8]},
	"screen": {"": [1.0, 0.9], "charge": [1.25, 0.82], "captain": [1.0, 1.12]},
	"press": {"": [1.06, 1.12], "hold": [1.25, 1.02], "captain": [1.35, 0.9], "back": [1.0, 1.25]},
	"hunt": {"": [1.0, 1.08], "protect": [1.1, 0.88], "charge": [1.0, 1.15]},
}
const JOINT := 80.0  ## steps a formation has to hold together before it strikes as one 合击
const ACTS := {
	"sword": ["A sword from the peak", "Strikes the captain, and everyone near them, for a third of their strength."],
	"bell": ["The mountain bell", "They stop for two breaths, and lose their orders."],
	"spring": ["Breath of spring", "Everyone still standing recovers a third of their health."],
}
const STATIONS := {"": "At will", "gate": "Gate", "stores": "Stores", "eye": "Weak flag", "heart": "Formation", "alone": "Alone", "back": "Stay back"}
const HABIT := {"iron": "sword", "reed": "crane", "cinder": "sword", "moss": "tortoise", "kite": "crane", "veil": "crane", "crane": "crane", "ink": "tortoise", "silk": "crane", "night": "sword", "scale": "tortoise", "maw": "sword"}
const SKILL := [0.2, 0.6, 0.9]  ## how often a sect prepares for what it has seen, by difficulty

static func fresh() -> Dictionary:
	return {"stations": {}, "form": "tortoise", "choose": "", "known": {"tortoise": 20.0}, "books": {}, "book": "", "ware": {}, "asked": {}, "study": 0.0, "auto": true, "order": "free", "ward": -1, "act": "sword", "used": false,
		"foe": {}, "now": {}, "tally": {}, "marks": [], "start": 0, "report": {}, "unseen": false, "auto_next": 0, "held": "", "strength": 0.0, "teams": [], "rest": ""}

static func on(g: Dictionary) -> bool:
	return g.raiding and not g.enemies.is_empty() and g.band.get("kind", "") != "thief"

static func beats(a: String, b: String) -> bool:
	return Forms.beats(a, b)

static func answer(form: String) -> String:
	for k: String in Forms.ALWAYS: if beats(k, form): return k
	return ""

# --- before ---

## What a sect prepares: what it likes, or an answer to what it has seen us do. It has only ever seen us in raids.
static func prepare(g: Dictionary) -> void:
	g.battle.foe = {}
	if g.raid_kind == "beast" or not g.raid_sect: return
	var form: String = Sects.ALL[g.raid_sect].get("form", HABIT.get(g.raid_sect, "sword"))
	var why := "habit"
	var most := usual(g, g.raid_sect)
	if most and answer(most) and Rng.chance(g, minf(0.9, SKILL[g.hard] * 0.6 + g.sects[g.raid_sect].seen[most] * 0.1 * g.hard)):
		form = answer(most)
		why = "seen"
	form = Forms.better(g, g.raid_sect, form, muster(g, Combat.size(g))[0])
	form = Story.form(g, form)
	var sure := certainty(g)
	var said := form
	if g.hard and not Rng.chance(g, sure / 100.0): said = Rng.pick(g, g.battle.pool.filter(func(k: String) -> bool: return FORMS[k].way != FORMS[form].way and FORMS[k].tier <= maxi(1, FORMS[form].tier)))
	g.battle.foe = {"form": form, "said": said, "sure": sure, "why": why, "order": "", "next": 0, "acted": false}

## How far the scouts can be trusted, in percent. Diviners, spies and a formation master see through a show.
static func certainty(g: Dictionary) -> int:
	if g.hard == 0 or g.foretold: return 100
	return mini(100, 70 + int(Wardens.gift(g, "know")) + 12 * Halls.holders(g, "spy").size() + 12 * Halls.holders(g, "arraymaster").size() + 6 * Halls.holders(g, "nightwatch").size())

## The formation a sect has seen from us most often, or "".
static func usual(g: Dictionary, sect: String) -> String:
	var seen: Dictionary = g.sects[sect].get("seen", {})
	var top := ""
	for k: String in seen: if seen[k] >= 0.9 and (top == "" or seen[k] > seen[top]): top = k
	return top

## Everyone who would stand and fight if they came now.
static func line(g: Dictionary) -> Array:
	return g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed and Combat.wants_to_fight(g, d))

## Why a formation cannot be used, or "".
static func problem(g: Dictionary, form: String, who := line(g)) -> String:
	if who.size() < FORMS[form].need: return "Needs %d who will fight" % FORMS[form].need
	if form == "five":
		var els := {}
		for d: Dictionary in who: els[Elements.strikes(d)] = true
		els.erase("")
		if els.size() < 3: return "Needs three elements among the fighters"
	return ""

static func station(g: Dictionary, d: Dictionary) -> String:
	var at: String = g.battle.stations.get(d.id, "")
	return "" if War.on(g) and at != "alone" else at

## Another sect counts our fighters from the ridge before it marches, and sends enough for a real fight if it can:
## more people first, then better ones. A sect we have beaten often has fewer to send. Returns [how many, how much better].
static func muster(g: Dictionary, n: int) -> Array:
	if g.hard == 0 or g.raid_kind == "beast" or not g.sects.has(g.raid_sect): return [n, 1.0]
	var want: float = _weigh(g, n) / [9.0, 0.6, 0.75][g.hard]
	want = clampf(want, 1.0, 1.0 + [0.0, 2.8, 3.0][g.hard] * clampf(g.sects[g.raid_sect].power / 100.0, 0.2, 1.2))
	var more := clampi(roundi(n * want), n, maxi(n, mini(line(g).size() + 1, [8, 8, 11][g.hard] + maxi(0, line(g).size() - 12) / 3)))
	return [more, maxf(1.0, want * n / more)]

## How a raid of this size would go, as a number around 1. A guess, and shown as one.
static func balance(g: Dictionary) -> float:
	var n := Combat.size(g)
	var m := muster(g, n)
	return _weigh(g, n) * n / (m[0] * m[1])

static func _weigh(g: Dictionary, n: int) -> float:
	var hit := 0.0
	var hp := 0.0
	for d: Dictionary in line(g):
		hit += Person.attack(d) * 1.2 + Beasts.might(Beasts.beside(g, d)) * 0.5
		hp += d.hp / (1.0 - Person.armor(d))
	var foe := Combat.strength(g)
	for r: Dictionary in g.rooms: if r.type == "tower" and r.done: hit += 6
	# What they remember of our flags, they bring people for.
	return sqrt(maxf(0.01, hit * hp) / maxf(1.0, n * foe[0] * n * foe[1])) * (1.0 + 0.3 * Flags.known(g, g.raid_sect))

static func forecast(g: Dictionary) -> String:
	var v := balance(g)
	return "They look weaker than us" if v > 1.8 else ("We have the edge" if v > 1.25 else ("An even fight" if v > 0.8 else ("They have the edge" if v > 0.5 else "They look much stronger than us")))

# --- the fight ---

static func begin(g: Dictionary) -> void:
	g.battle.drawn = {}
	Baton.clear(g)
	Clash.begin(g)
	Grand.begin(g)
	g.battle.figs = Zhen.fresh()
	var b: Dictionary = g.battle
	b.merge({"order": "free", "ward": -1, "used": false, "tally": {}, "marks": [], "start": g.time, "now": {}, "auto_next": 0, "held": "", "strength": 0.0, "empty": 0}, true)
	b.form = b.choose if b.known.has(b.choose) and problem(g, b.choose) == "" else pick_form(g)

## The one among them who gives the orders. An old friend of ours walking in front is always that one.
static func captain(g: Dictionary) -> void:
	var foe: Dictionary = g.battle.foe
	if foe.is_empty():
		prepare(g)
		foe = g.battle.foe
	g.battle.strength = 0.0
	if foe.is_empty() or g.enemies.size() < 2: return
	var e: Dictionary = g.enemies[-1]
	for x: Dictionary in g.enemies: if x.get("exile", -1) >= 0: e = x
	e.captain = true
	if not e.has("name"):
		e.name = "Captain"
		e.hp *= 1.35
		e.max_hp = e.hp
		e.atk *= 1.08
	foe.merge({"order": "", "next": g.time + [60, 35, 20][g.hard], "acted": false, "fled": false, "mark": -1, "won": false, "saw": ""}, true)
	for x: Dictionary in g.enemies: g.battle.strength += x.max_hp

static func chief(g: Dictionary) -> Dictionary:
	for e: Dictionary in g.enemies: if e.get("captain", false): return e
	return {}

static func _middle(all: Array) -> Vector2:
	return all.reduce(func(v: Vector2, x: Dictionary) -> Vector2: return v + x.pos, Vector2.ZERO) / maxi(1, all.size())

static func tick(g: Dictionary) -> void:
	var b: Dictionary = g.battle
	var ours: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed and d.task.get("kind", "") == "fight")
	var foe: Dictionary = b.foe
	var head := chief(g)
	Baton.tick(g)
	Clash.tick(g)
	Zhen.tick(g)
	b.now = {"us": _first(g, "us"), "them": _first(g, "them")}
	if b.now.us and b.now.us != "grand": b.held = b.now.us
	for side: String in ["us", "them"]:
		for f: Dictionary in Zhen.all(g, side):
			if f.form == "grand": continue
			_joint(g, side, f)
			if not f.up: continue
			_gifts(g, side, f)
			if side == "us": b.known[f.form] = minf(100, b.known.get(f.form, 0.0) + 0.03)
	Grand.tick(g)
	if b.auto and g.time >= b.auto_next:
		b.auto_next = g.time + 40
		_lead(g, ours)
		Aegis.lead(g)
		Talisman.lead(g, ours)
		Four.lead(g, ours)
		Wardens.lead(g, ours)
		Grand.lead(g, ours)
		Might.lead(g)
		Spells.lead(g, ours)
	if foe and head: _command(g, foe, head, ours)
	# Nobody left who will fight them: the field is theirs, and so are the stores.
	b.empty = 0 if ours else b.get("empty", 0) + 1
	if b.empty > 25 and not War.on(g) and g.hard and foe and not foe.get("won", false):
		foe.won = true
		_mark(g, "Nobody was left to stand in their way")
		Sim.say(g, "Nobody stands in their way. They walk to our stores.", "bad")
		for e: Dictionary in g.enemies:
			if e.aim == "away": continue
			e.aim = "stores"
			e.erase("goal")
	if b.order == "back":
		for d: Dictionary in ours: d.hp = minf(Person.max_hp(d), d.hp + Person.max_hp(d) * 0.0015)

## The first figure on this side that stands, by its formation, or "".
static func _first(g: Dictionary, side: String) -> String:
	for f: Dictionary in Zhen.all(g, side): if f.up: return f.form
	return ""

## What a formation does by itself for those who stand in it, and to those who walk into it.
static func _gifts(g: Dictionary, side: String, f: Dictionary) -> void:
	var form: String = f.form
	var foe := side == "them"
	var mend := Forms.gift(form, "mend")
	if mend:
		for x: Dictionary in standing(g, foe, f):
			var most: float = x.max_hp if foe else Person.max_hp(x)
			x.hp = minf(most, x.hp + most * mend)
			if not foe: x.demon = minf(100, x.demon + Forms.gift(form, "wild"))
	var near := Forms.gift(form, "daze")
	if near and int(g.time) % 3 == 0:
		var at: Vector2 = f.at
		for x: Dictionary in g.disciples if foe else g.enemies: if x.pos.distance_to(at) < near + 1.5: x.cool += 1

# --- as one ---

## Those who stand in the formation, on one side.
static func standing(g: Dictionary, foe: bool, f: Dictionary) -> Array:
	if not f: return []
	return (Zhen.theirs(g) if foe else Zhen.ours(g)).filter(func(x: Dictionary) -> bool: return x.id in f.who and Zhen.in_place(f, x))

## Whoever the array turns under: their captain, or the strongest of ours.
static func leads(all: Array) -> Dictionary:
	var best := {}
	for x: Dictionary in all:
		if x.get("captain", false): return x
		if best.is_empty() or (Person.might(x) > Person.might(best) if x.has("stage") else x.hp > best.hp): best = x
	return best

## A formation that holds together gathers light, and lets it go in one blow. It works the same for both sides.
static func _joint(g: Dictionary, side: String, f: Dictionary) -> void:
	var b: Dictionary = g.battle
	var form: String = f.form
	if not f.up:
		f.light = maxf(0, f.light - 2)
		return
	f.light = minf(JOINT, f.light + maxf(1.0, Forms.gift(form, "gather")))
	if f.light < JOINT: return
	var foe := side == "them"
	var us := standing(g, foe, f)
	if us.size() < 3: return
	var lead := leads(us)
	var near: Array = (g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed and not Spells.hidden(g, d)) if foe else g.enemies).filter(func(x: Dictionary) -> bool: return x.pos.distance_to(lead.pos) < 9 or us.any(func(u: Dictionary) -> bool: return u.pos.distance_to(x.pos) < 5))
	if near.is_empty(): return
	var first: Callable = func(x: Dictionary) -> float: return x.pos.distance_to(lead.pos) - (4.0 if x.get("captain", false) or foe and x.id == b.foe.get("mark", -1) else 0.0)
	near.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return first.call(x) < first.call(y))
	near = near.slice(0, FORMS[form].strike[1])
	f.light = 0.0
	var el: String = lead.get("el", "") if foe else Elements.strikes(lead)
	var blow: float = us.reduce(func(v: float, x: Dictionary) -> float: return v + (x.atk if foe else Person.attack(x)), 0.0) * FORMS[form].strike[0]
	g.fx.append({"kind": "joint", "pos": lead.pos, "from": us.map(func(x: Dictionary) -> Vector2: return x.pos), "to": near.map(func(x: Dictionary) -> Vector2: return x.pos), "el": el, "foe": foe, "text": FORMS[form].strike[2], "with": us.map(func(x: Dictionary) -> String: return Combat.arm(x)), "lead": Combat.arm(lead)})
	_mark(g, ("They struck as one: %s" if foe else "We struck as one: %s") % FORMS[form].strike[2].to_lower())
	if foe:
		blow *= [0.5, 0.8, 1.0][g.hard]
		if FORMS[form].way == "shell": for x: Dictionary in us: x.hp = minf(x.max_hp, x.hp + x.max_hp * 0.05)
		for d: Dictionary in near: if g.disciples.has(d) and not Aegis.takes(g, lead.pos, d.pos, blow): Combat._hurt(g, d, blow, el)
	else:
		blow *= much(g, form)
		if FORMS[form].way == "shell": for d: Dictionary in us: d.ward = maxf(d.ward, Person.max_hp(d) * 0.1)
		for e: Dictionary in near: if g.enemies.has(e): Combat._hit_enemy(g, e, blow, lead, Elements.answer(e.get("el", "")) if FORMS[form].has("evens") and e.get("el", "") else el)

# --- their captain ---

static func _command(g: Dictionary, foe: Dictionary, head: Dictionary, ours: Array) -> void:
	# An art of their own, once, when they are pressed.
	if g.hard and not foe.acted and head.hp < head.max_hp * 0.6 and g.disciples.any(func(d: Dictionary) -> bool: return not d.downed and d.pos.distance_to(head.pos) < 3):
		foe.acted = true
		g.fx.append({"pos": head.pos, "kind": "art", "text": "%s's art" % head.name, "el": head.el if head.get("el", "") else "metal", "power": "sweep"})
		for d: Dictionary in g.disciples.duplicate(): if not d.downed and d.pos.distance_to(head.pos) < 3 and not Aegis.takes(g, head.pos, d.pos, head.atk): Combat._hurt(g, d, head.atk * 1.4, head.get("el", ""))
	var left: float = g.enemies.reduce(func(v: float, e: Dictionary) -> float: return v + e.hp, 0.0)
	# Nobody sensible dies for a store house.
	if g.hard and not foe.fled and not Story.final(g) and left < g.battle.strength * 0.28 and g.enemies.size() > 1:
		foe.fled = true
		if War.on(g): return
		for e: Dictionary in g.enemies:
			e.aim = "away"
			e.erase("goal")
			e.path = []
		_mark(g, "Their captain called them back")
		Sim.say(g, "Their captain raises an open hand. They are leaving, with their wounded.", "good")
		return
	if foe.fled or foe.get("won", false) or g.time < foe.next: return
	foe.next = g.time + [80, 45, 28][g.hard]
	Captain.watch(g)
	var order: String = g.battle.get("force", "")
	if order == "": order = Captain.choose(g, head, ours)
	if order == "hunt": foe.mark = _weakest(g, head, ours)
	if order == foe.order: return
	foe.order = order
	for i: int in g.enemies.size():
		var e: Dictionary = g.enemies[i]
		if e.aim in ["away", "flag", "pillar"] or e.get("captain", false): continue
		if War.on(g):
			e.sally = order == "lure" and i % 2 == 1
			continue
		if not e.has("plain"): e.plain = e.aim
		var turned := "stores" if order == "lure" and i % 2 else ("people" if order in ["brace", "screen", "press", "hunt"] else e.plain as String)
		if turned != e.aim:
			e.aim = turned
			e.erase("goal")
	Sim.say(g, "Their captain gives a sign: %s." % FOE[order][0].to_lower(), "info")

## Who they would all go for: near, hurt, thinly guarded, and of the element theirs beats.
static func _weakest(g: Dictionary, head: Dictionary, ours: Array) -> int:
	var best := {}
	var low := 1e9
	for d: Dictionary in ours:
		var v: float = d.hp / (1.0 - Person.armor(d)) * (1.0 + Elements.standing(d, head.get("el", ""))) + d.pos.distance_to(head.pos) * 6
		if v < low:
			low = v
			best = d
	return best.get("id", -1)

## A captain stays a few steps behind the line while there is one, and hits back at whoever gets through.
static func behind(g: Dictionary, e: Dictionary, dist: float) -> bool:
	return e.get("captain", false) and dist > 1.6 and dist < 5 and g.battle.foe and not g.battle.foe.get("fled", false) and g.enemies.filter(func(o: Dictionary) -> bool: return o != e and o.aim != "away" and not o.get("resting", false)).size() >= 2

## The badly hurt step behind the others for a while, once each. True while they do.
static func rests(g: Dictionary, e: Dictionary) -> bool:
	if not e.get("resting", false):
		if g.hard == 0 or e.get("rested", false) or e.get("captain", false) or e.aim == "away" or e.hp > e.max_hp * 0.28 or not g.battle.foe or chief(g).is_empty() or g.enemies.size() < 3: return false
		e.resting = true
		e.rested = true
	e.hp += e.max_hp * 0.002
	if e.hp > e.max_hp * 0.45 or chief(g).is_empty(): e.resting = false
	return true

static func screened(g: Dictionary, e: Dictionary) -> bool:
	return e.get("captain", false) and g.battle.foe.get("order", "") == "screen" and g.enemies.filter(func(o: Dictionary) -> bool: return o != e and o.pos.distance_to(e.pos) < 3).size() >= 1

# --- what it does to a blow ---

static func _form(form: String, key: String, against: String, much: float) -> float:
	if form == "": return 1.0
	var v: float = 1.0 + (Forms.info(form)[key] - 1.0) * much
	if key == "hit": v *= GAIN if beats(form, against) else (LOSS if beats(against, form) else 1.0)
	return v

## From half to all of what a formation can do, with practice and a charged array.
static func much(g: Dictionary, form: String) -> float:
	return 1.0 if form == "grand" else 0.55 + g.battle.known.get(form, 0.0) * 0.004 + g.array * 0.002

static func _meet(g: Dictionary, side: int) -> float:
	var o: String = g.battle.foe.get("order", "")
	if o == "" or chief(g).is_empty(): return 1.0
	return MEET[o].get(g.battle.order, MEET[o][""])[side]

## A blow of ours.
static func ours(g: Dictionary, d: Dictionary, e: Dictionary) -> float:
	if not on(g): return 1.0
	var b: Dictionary = g.battle
	var us := Zhen.form_of(g, "us", d.get("id", -1))
	var them := Zhen.form_of(g, "them", e.get("id", -1))
	var v := (Teams.loner(g, d) if us == "" else 1.0) * _form(us, "hit", them, much(g, us)) * _form(them, "take", "", [0.5, 0.8, 1.0][g.hard])
	v *= {"charge": 1.15, "back": 0.7}.get(b.order, 1.0)
	v *= _meet(g, 0)
	if them == "grand": v *= Grand.THEIRS[g.hard]
	elif them: v *= 1.0 - (Forms.gift(them, "miss") + Forms.gift(them, "share") * 0.25) * [0.5, 0.8, 1.0][g.hard]
	if b.order == "captain" and e.get("captain", false): v *= 1.3
	return v * (0.6 if screened(g, e) else 1.0) * Siege.ours(g, d, e)

## A blow of theirs. Whoever struck it is not always known: then it is as good as their main line makes it.
static func theirs(g: Dictionary, d: Dictionary, e := {}) -> float:
	if not on(g): return 1.0
	var b: Dictionary = g.battle
	var us := Zhen.form_of(g, "us", d.id)
	var them: String = Zhen.form_of(g, "them", e.id) if e else b.now.get("them", "")
	var v := _form(them, "hit", us, [0.5, 0.8, 1.0][g.hard]) * _form(us, "take", "", much(g, us)) * Grand.shield(g, us)
	v *= {"hold": 0.92, "charge": 1.1, "back": 0.72}.get(b.order, 1.0)
	v *= _meet(g, 1)
	if us: v *= 1.0 - Forms.gift(us, "miss") * much(g, us)
	# Without anyone to follow, they fight worse.
	if b.foe and chief(g).is_empty(): v *= 0.75
	if b.order == "protect" and b.ward == d.id and g.disciples.any(func(o: Dictionary) -> bool: return o.id != d.id and not o.downed and o.pos.distance_to(d.pos) < 3): v *= 0.6
	return v

## In a formation that holds every element nobody has a weak side.
static func evens(g: Dictionary, d: Dictionary) -> bool:
	return on(g) and Forms.gift(Zhen.form_of(g, "us", d.get("id", -1)), "evens") > 0

# --- our side ---

static func order(g: Dictionary, k: String, ward := -1) -> void:
	g.battle.auto = false
	# A word to everybody takes back what single teams were told.
	if Baton.told(g):
		Baton.clear(g)
		g.battle.order = ""
	_say(g, k, ward)

static func _say(g: Dictionary, k: String, ward := -1) -> void:
	if g.battle.order == k and g.battle.ward == ward: return
	g.battle.order = k
	g.battle.ward = ward
	for d: Dictionary in g.disciples: if d.task.get("kind", "") == "fight": d.task.path = []

## When the master leaves it to them, the steadiest among them decides. Sound, and never clever.
static func _lead(g: Dictionary, ours: Array) -> void:
	if ours.is_empty(): return
	var well: float = ours.reduce(func(v: float, d: Dictionary) -> float: return v + d.hp / Person.max_hp(d), 0.0) / ours.size()
	var foe: Dictionary = g.battle.foe
	var head := chief(g)
	if not g.battle.used and (well < 0.5 or head and head.hp > head.max_hp * 0.5 and g.time > g.battle.start + 80):
		if well < 0.5: g.battle.act = "spring"
		act(g)
	# They read the enemy's signs about as often as not. A master who watches does better.
	var sign: String = foe.get("order", "") if head and foe else ""
	if well < 0.35 and ours.size() > 1: _say(g, "back")
	elif sign == "" or Rng.chance(g, 0.5): _say(g, "free" if head or not foe else "charge")
	elif sign == "hunt" and g.disciples.any(func(d: Dictionary) -> bool: return d.id == foe.mark and not d.downed): _say(g, "protect", foe.mark)
	else: _say(g, {"lure": "charge", "screen": "charge"}.get(sign, "hold"))

## Our best answer among what we know, going by what the scouts said.
static func pick_form(g: Dictionary) -> String:
	var best := "tortoise"
	var top := -1.0
	for k: String in g.battle.known:
		if k != "tortoise" and problem(g, k): continue
		var v := worth(g, k)
		if v > top:
			top = v
			best = k
	return best

## How good a formation is for us, against what the scouts saw.
static func worth(g: Dictionary, k: String) -> float:
	var said: String = g.battle.foe.get("said", "")
	return 1.0 + g.battle.known[k] * 0.003 + (0.5 if beats(k, said) else (-0.5 if beats(said, k) else 0.0)) + (0.1 if FORMS[k].way == "wheel" else 0.0) + 0.14 * FORMS[k].tier

## The master's own hand, once in a raid. Where a sign was drawn (`path`, in tiles) it works there: a cut takes whoever stands on it, the
## bell holds those inside the ring for longer, and spring does most along its way.
static func act(g: Dictionary, path := []) -> bool:
	var b: Dictionary = g.battle
	if b.used or not on(g): return false
	b.used = true
	var head := chief(g)
	var at: Vector2 = head.pos if head else _middle(g.enemies)
	_mark(g, "The master: %s" % ACTS[b.act][0].to_lower())
	match b.act:
		"sword":
			var hit: Array = Baton.cut(g.enemies, path) if path else g.enemies.filter(func(e: Dictionary) -> bool: return e.pos.distance_to(at) < 3.5)
			if path: at = _middle(hit) if hit else path[path.size() / 2]
			g.fx.append({"pos": at, "kind": "art", "text": ACTS.sword[0], "el": "metal", "power": "sweep"})
			for e: Dictionary in hit: Combat._hit_enemy(g, e, e.max_hp * 0.34 / PACE, {})
		"bell":
			var caught: Array = Baton.inside(g.enemies, path) if path else []
			if caught: at = _middle(caught)
			g.fx.append({"pos": at, "kind": "art", "text": ACTS.bell[0], "el": "earth", "power": "roar"})
			for e: Dictionary in caught: e.cool = maxi(0, e.cool) + 35
			for e: Dictionary in g.enemies: e.cool = maxi(0, e.cool) + 45
			b.foe.order = ""
			b.foe.next = g.time + 120
		"spring":
			var near: Array = Baton.along(g.disciples, path) if path else []
			for d: Dictionary in g.disciples:
				if d.downed: continue
				d.hp = minf(Person.max_hp(d), d.hp + Person.max_hp(d) * (0.33 if not path else (0.45 if d in near else 0.25)))
				g.fx.append({"pos": d.pos, "kind": "art", "text": "+", "el": "wood", "power": "mend"})
	Sim.say(g, "From the peak: %s." % ACTS[b.act][0].to_lower(), "good")
	return true

## Where our people should be when nothing is in reach, or null when they are free to go.
static func post(g: Dictionary, d: Dictionary) -> Variant:
	if not on(g): return null
	var own: Variant = Baton.place(g, d.id)
	if own != null: return own
	var b: Dictionary = g.battle
	var c: Vector2 = g.away.stand if War.on(g) else Vector2(World.center(g))
	if b.order == "protect":
		var w := Person.find(g, b.ward)
		if w and w.id != d.id: return w.pos
	if b.order == "back":
		if War.on(g): return g.away.camp
		var court: Variant = Bastion.refuge(g)
		if court != null: return court
		var t: Array = g.rooms.filter(func(r: Dictionary) -> bool: return r.type == "tower" and r.done)
		return Vector2(t[0].x, t[0].y + 2) if t else c
	if b.order == "charge" or station(g, d) == "alone": return null
	if station(g, d) == "stores":
		for type: String in ["treasury", "kitchen"]: for r: Dictionary in g.rooms: if r.type == type and r.done: return Vector2(r.x, r.y + 1)
		return c
	if station(g, d) == "eye" and b.order == "free":
		for x: Dictionary in Flags.figures(g): if x.lit:
			var f := Flags.by_id(g, x.eye)
			if f: return Flags.where(f)
	if b.order == "hold" or station(g, d) == "gate" and b.order == "free":
		var at: Vector2 = c if War.on(g) else c + (_middle(g.enemies) - c).limit_length(5)
		return at
	return null

## How far from their place they will go for an enemy.
static func reach(g: Dictionary, d: Dictionary) -> float:
	return 2.0 if g.battle.order == "back" or Baton.place(g, d.id) != null else (7.0 if station(g, d) == "gate" else 4.5)

## How much an order makes this enemy worth going for, in tiles.
static func pull(g: Dictionary, d: Dictionary, e: Dictionary) -> float:
	if not on(g): return 0.0
	if g.battle.order == "captain" and e.get("captain", false): return 3.5
	if g.battle.order == "protect":
		var w := Person.find(g, g.battle.ward)
		if w: return 6.0 - minf(6.0, e.pos.distance_to(w.pos))
	return 2.0 if station(g, d) == "stores" and e.aim == "stores" else 0.0

# --- afterwards ---

static func _mark(g: Dictionary, text: String) -> void:
	g.battle.marks.append([g.time - g.battle.start, text])

static func note_hit(g: Dictionary, by: Dictionary, dmg: float, down: bool) -> void:
	if not on(g) or by.is_empty(): return
	if not g.battle.tally.has(by.id): g.battle.tally[by.id] = {"name": by.name, "hit": 0.0, "down": 0}
	g.battle.tally[by.id].hit += dmg
	if down: g.battle.tally[by.id].down += 1

## The captain is down: their formation, their orders and some of their courage with them.
static func fell(g: Dictionary, e: Dictionary, by: Dictionary) -> void:
	if not e.get("captain", false) or g.battle.foe.is_empty(): return
	var foe: Dictionary = g.battle.foe
	foe.order = ""
	for o: Dictionary in g.enemies:
		if o == e: continue
		o.cool = maxi(0, o.cool) + 24
		if o.aim != "away" and o.has("plain"): o.aim = o.plain
		if Rng.chance(g, [0.6, 0.4, 0.3][g.hard]):
			o.aim = "away"
			o.path = []
			o.erase("goal")
	_mark(g, "%s brought down the captain" % (Lives.short(by) if by else "We"))
	Sim.say(g, "Their captain is down%s. Their line comes apart." % (", by %s's hand" % by.name if by else ""), "good")
	if Aegis.home(g): Charts.hook(g, "captain")
	if not g.battle.known.has(foe.form) and Rng.chance(g, 0.5): Forms.give(g, foe.form, "It was drawn on a cloth in the captain's sleeve")

static func learn(g: Dictionary, form: String, how: String) -> void:
	g.battle.known[form] = 10.0
	Sim.say(g, "We have learned the %s %s. %s." % [FORMS[form].name, FORMS[form].han, how], "good")

## A formation master draws, walks it out, and draws again.
static func study(g: Dictionary, d: Dictionary, skill: float) -> void:
	var b: Dictionary = g.battle
	b.known[b.form] = minf(100, b.known.get(b.form, 0.0) + 0.6)
	Forms.study(g, d, 4 + skill * 0.4)

static func over(g: Dictionary, won: bool) -> void:
	var b: Dictionary = g.battle
	if g.band.get("kind", "") == "thief" or not b.start: return
	if g.raid_kind != "beast": Flags.remember(g, g.raid_sect)
	Aegis.over(g)
	var best: Array = b.tally.values()
	best.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x.hit > y.hit)
	var human: bool = g.raid_kind != "beast"
	var foe: Dictionary = b.foe
	var held: String = b.get("held", "")
	var lines := []
	if held and foe and foe.form:
		if beats(held, foe.form): lines.append(["Our %s beat their %s" % [FORMS[held].name, FORMS[foe.form].name], "good"])
		elif beats(foe.form, held): lines.append(["Their %s beat our %s" % [FORMS[foe.form].name, FORMS[held].name], "bad"])
	if foe and foe.said != foe.form: lines.append(["The scouts were shown a false formation", "bad"])
	if human and held and g.sects.has(g.raid_sect):
		var st: Dictionary = g.sects[g.raid_sect]
		if not st.has("seen"): st.seen = {}
		for k: String in st.seen: st.seen[k] *= 0.75
		st.seen[held] = st.seen.get(held, 0.0) + 1.0
		lines.append(["The %s will remember our %s" % [Sects.ALL[g.raid_sect].name, FORMS[held].name], "info"])
	if held: b.known[held] = minf(100, b.known.get(held, 0.0) + 5)
	b.report = {"won": won, "day": int(g.time / Data.DAY) + 1, "who": Sects.ALL[g.raid_sect].name if human and g.raid_sect else "Beasts", "best": best.slice(0, 4), "marks": b.marks.slice(-6), "lines": lines,
		"down": g.disciples.filter(func(d: Dictionary) -> bool: return d.downed).map(func(d: Dictionary) -> String: return Lives.short(d)), "dead": g.band.get("dead", 0), "where": Bastion.account(g, won)}
	b.unseen = human
	b.start = 0
	Baton.clear(g)
	b.now = {}
	b.figs = Zhen.fresh()
	b.foe = {}
