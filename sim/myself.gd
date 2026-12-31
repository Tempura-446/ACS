class_name Myself
## The master as somebody who lives here 掌门亲临: a body with roots, skills and wounds that walks, sits, teaches, heals and fights.
## They are one of `g.disciples`, marked `me`, so whatever is true for everybody is true for them. What only holds between a
## master and their people (loyalty, wages, halls, courting, trials) goes by `Person.folk`, which leaves them out.
## All of it has a luck of its own (`g.own`), so the rest of the world falls out as it would have.

const HANDS := {
	"guide": {"name": "Guide their hand 指点", "doing": "Teaching %s by hand", "desc": "They learn what you know best, and gather insight and Qi. You must stand higher than they do."},
	"heal": {"name": "Heal them with your own Qi 运功疗伤", "doing": "Healing %s", "desc": "Closes half of their wounds at once. It costs you a little health and Qi."},
	"spar": {"name": "Cross swords 切磋", "doing": "Sparring with %s", "desc": "Both learn to fight. Pupils remember the day they beat you."},
}
const ORDERS := {
	"": ["As I please 随心", "You live like everyone else, by the work you have set for yourself."],
	"meditate": ["Sit and gather Qi 打坐", "Whenever you are awake and fed."],
	"train": ["Train with the sword 练剑", "Needs a training yard."],
	"study": ["Read 参悟", "Needs a library."],
}
const SHUT := [3, 6, 10]  ## days one can stay behind closed doors
const DEEP := 30  ## how much faster Qi gathers there, in percent
const DARE := 12  ## days between two challenges, at least
const LEAD := 2  ## the stage a new master begins with

static func of(g: Dictionary) -> Dictionary:
	return Person.any(g, g.get("me", {}).get("id", -1))

static func here(g: Dictionary) -> Dictionary:
	return Person.find(g, g.get("me", {}).get("id", -1))

static func _ours(g: Dictionary, what: Callable) -> void:
	var keep: int = g.rng
	g.rng = g.own.rng
	what.call()
	g.own.rng = g.rng
	g.rng = keep

## Gives the master a body, in a new game and in one that was begun when they were only a voice.
static func fresh(g: Dictionary) -> void:
	if not g.has("own"): g.own = {"rng": (int(g.seed) * 48271 + 77) & 0xffffffff, "dare": g.time + 9 * Data.DAY, "won": 0, "lost": 0}
	if of(g) or g.lost: return
	_ours(g, func() -> void:
		var top := LEAD
		# Whoever has led a sect for years has not stood still all the while.
		for d: Dictionary in Person.everyone(g): top = maxi(top, mini(6, d.stage))
		if g.me.has("stage"): top = maxi(LEAD, g.me.stage)
		var d := Person.create(g, Vector2(World.center(g)) + Vector2(0, -1))
		d.name = g.me.name
		d.look = g.me.look
		d.roots = g.me.roots.duplicate()
		d.born = g.me.born
		d.sign = Zodiac.sign_at(g, d.born)
		d.stage = top
		d.law = Master.face(g).law
		for k: String in ["combat", "talk", "lore", "qisense", "guard"]: d.skills[k] = maxf(d.skills[k], 5.0 + top)
		d.insight = 30.0
		take_seat(g, d)
		d.prio.merge({"meditate": 2, "train": 2, "study": 2, "guard": 3}, true)
		d.focus = "custom"
		Arts.tally(g, d)
		d.hp = Person.max_hp(d)
		# A game saved in the middle of a journey or a war: they are at home, not out there with the others.
		var home: Array = g.away.disciples if g.get("away", {}).has("disciples") else g.disciples
		if home != g.disciples and home: d.pos = home[0].pos
		home.append(d))

## Whoever sits in the chair is nobody's disciple any more.
static func take_seat(g: Dictionary, d: Dictionary) -> void:
	d.me = true
	d.merge({"rank": 3, "loyal": 100.0, "oath": {}, "notes": [], "mission": -1, "job": {}, "hall": "", "feud": -1, "master": -1}, true)
	for k: String in ["shift", "penance", "packing", "passed", "mine", "spouse"]: d.erase(k)
	g.me.id = d.id
	g.me.order = ""
	g.me.shut = {}

## The master is called and looks as the player chose.
static func wear_name(g: Dictionary) -> void:
	var d := of(g)
	if d: d.merge({"name": g.me.name, "look": g.me.look}, true)

static func is_me(d: Dictionary) -> bool: return d.get("me", false)

## What the rest of the game reads about the master follows the body.
static func hourly(g: Dictionary) -> void:
	var d := of(g)
	if d.is_empty(): return
	g.me.stage = d.stage
	g.me.law = d.law
	d.loyal = 100.0
	if shut(g) and (g.time >= g.me.shut.until or g.enemies or g.disciples.find(d) < 0): open_doors(g)

static func rank_text(d: Dictionary) -> String:
	return "Master of the sect" if is_me(d) else Data.RANKS[d.rank]

# --- what they do all day ---

static func shut(g: Dictionary) -> bool: return not g.me.get("shut", {}).is_empty()

static func order(g: Dictionary, k: String) -> void:
	g.me.order = k
	var d := here(g)
	if d and d.task.get("kind", "") not in ["eat", "sleep", "fight"]: d.task = {}

## Go and stand there for a while.
static func walk_to(g: Dictionary, p: Vector2i) -> bool:
	var d := here(g)
	if d.is_empty() or d.downed or shut(g) or not World.reachable(g, p.x, p.y): return false
	Brain._start(g, d, "wander", p, 60)
	return not d.task.path.is_empty() or d.pos.distance_to(Vector2(p)) < 1.5

## What the master means to do now, before anything else but food and sleep. Returns whether that settled it.
static func choose(g: Dictionary, d: Dictionary) -> bool:
	var k: String = "meditate" if shut(g) else g.me.get("order", "")
	if not k: return false
	for o: Dictionary in Brain._practice(g, d, true):
		if o.kind != k: continue
		d.why = "the doors are closed" if shut(g) else "they mean to"
		Brain._start(g, d, k, o.pos, o.left, o.extra)
		return true
	return false

# --- with their own hands ---

static func hand_problem(g: Dictionary, k: String, d: Dictionary) -> String:
	var m := here(g)
	if m.is_empty(): return "You are not at home"
	if m.downed: return "You cannot stand"
	if shut(g): return "You are behind closed doors"
	if not g.disciples.has(d): return "They are away"
	if g.enemies: return "Not while we are under attack"
	if g.time - g.me.acted < Data.DAY / 2: return "You have given today away already"
	match k:
		"guide": if d.stage >= m.stage: return "They stand as high as you do"
		"heal":
			if d.hp > Person.max_hp(d) * 0.85: return "They are well"
			if m.hp < Person.max_hp(m) * 0.4: return "You need healing yourself"
		"spar": if d.downed or d.hp < Person.max_hp(d) * 0.5 or m.hp < Person.max_hp(m) * 0.5: return "Not with these wounds"
	return ""

## Goes to them. The rest happens when the master gets there.
static func lend(g: Dictionary, k: String, d: Dictionary) -> bool:
	if hand_problem(g, k, d): return false
	g.me.acted = g.time
	Brain._start(g, here(g), "hand", Vector2i(d.pos.round()), 12, {"with": d.id, "hand": k})
	return true

static func done(g: Dictionary, m: Dictionary, k: String, d: Dictionary) -> void:
	if Origins.TIME.has(k): return Cast.done(g, m, k, d)
	var n := Lives.short(d)
	match k:
		"guide":
			var best: String = m.skills.keys().reduce(func(a: String, b: String) -> String: return a if m.skills[a] - d.skills.get(a, 0.0) >= m.skills[b] - d.skills.get(b, 0.0) else b)
			Person.learn(d, best, 2.5)
			d.insight = minf(100, d.insight + 6 + (m.stage - d.stage))
			if Cultivation.grows(g, d): Cultivation.gain(g, d, Cultivation.need(d) * 0.04)
			Lives.loyalty(g, d, 4, "The master guided my hand")
			Mind.remember(g, d, "taught", "The master corrected my grip, and did not sigh", 7, m.id)
			Sim.say(g, "You spent an afternoon with %s. They learned %s." % [d.name, Stats.SKILLS[best].name.to_lower()], "good", d.id)
		"heal":
			d.hp = minf(Person.max_hp(d), d.hp + Person.max_hp(d) * 0.5)
			if d.downed and d.hp >= Person.max_hp(d) * 0.4: d.downed = false
			m.hp = maxf(5, m.hp - Person.max_hp(m) * 0.12)
			m.qi = maxf(0, m.qi - Cultivation.need(m) * 0.02)
			Lives.loyalty(g, d, 7, "The master healed me with their own Qi")
			Mind.remember(g, d, "saved", "The master's hand on my back, and the pain going out like a lamp", 9, m.id)
			Sim.say(g, "You closed %s's wounds with your own Qi." % n, "good", d.id)
		"spar":
			var won := Person.might(m) * Rng.between(g, 0.8, 1.2) >= Person.might(d) * Rng.between(g, 0.8, 1.2)
			for x: Dictionary in [m, d]: Person.learn(x, "combat", 1.6)
			for x: Dictionary in [m, d]: Person.learn(x, "guard", 0.8)
			m.hp = maxf(5, m.hp * 0.93)
			d.hp = maxf(5, d.hp * 0.9)
			if won: Person.feel(g, d, "Crossed swords with the master", 6, 2)
			else:
				Person.feel(g, d, "I beat the master", 14, 4)
				Mind.remember(g, d, "pride", "The master's sword on the ground, and the master laughing", 9, m.id)
			Sim.say(g, "You crossed swords with %s, and %s." % [d.name, "won" if won else "lost. They will be telling it for years"], "good", d.id)
	Person.change_bond(g, m, d, 6)

# --- behind closed doors 闭关 ---

static func shut_problem(g: Dictionary) -> String:
	var d := here(g)
	if d.is_empty(): return "You are not at home"
	if shut(g): return "The doors are closed"
	if d.downed: return "You cannot stand"
	if Roam.on(g): return "You are on the road"
	if g.enemies or g.raid_warned: return "Not with a raid on its way"
	if not Cultivation.grows(g, d): return "There is nothing left to gather. The next step is a leap"
	if Roam.deputies(g, [d.id]).is_empty(): return "Someone must keep the seal"
	return ""

## The doors close. An elder answers whatever anybody could answer, as they do when the master is on the road.
static func close_doors(g: Dictionary, days: int, deputy := -1) -> bool:
	if shut_problem(g): return false
	var d := here(g)
	var them := Roam.deputies(g, [d.id])
	var who: Dictionary = them[0]
	for o: Dictionary in them: if o.id == deputy: who = o
	g.me.shut = {"until": g.time + days * Data.DAY, "since": g.time, "deputy": who.id, "letters": []}
	d.shut = true
	d.task = {}
	Sim.say(g, "You close the doors behind you. %s keeps the seal for %d days." % [who.name, days], "good", who.id)
	return true

static func open_doors(g: Dictionary) -> void:
	if not shut(g): return
	var s: Dictionary = g.me.shut
	var d := of(g)
	var n := int((g.time - s.since) / float(Data.DAY))
	g.me.shut = {}
	if d:
		d.erase("shut")
		if n >= 3: d.insight = minf(100, d.insight + n * 2)
		if d.task.get("kind", "") == "meditate": d.task = {}
	var who := Person.any(g, s.deputy)
	if who and n: Lives.loyalty(g, who, 3, "The master left the valley to me")
	Sim.say(g, "The doors open. %s" % ("You have sat for %d days, and the light is very loud." % n if n else "You have barely sat down."), "good")

# --- struck down, and dared ---

## Everyone sees the master fall. It costs a name, not the game.
static func struck(g: Dictionary) -> void:
	g.fame = maxi(0, g.fame - 2)
	for o: Dictionary in Person.folk(g): Person.feel(g, o, "I saw the master fall", -7, 2)

static func daily(g: Dictionary) -> void:
	if not g.has("own") or g.time < g.own.dare or g.goal < 6 or g.event or g.trib or g.bout or g.enemies or g.raid_warned or Roam.on(g) or War.on(g) or shut(g): return
	var m := here(g)
	if m.is_empty() or m.downed or m.hp < Person.max_hp(m) * 0.6: return
	_ours(g, func() -> void:
		if not Rng.chance(g, 0.2): return
		var cold: Array = g.sects.keys().filter(func(id: String) -> bool: return not g.sects[id].ally and g.sects[id].rel < 25)
		if cold.is_empty(): return
		g.own.dare = g.time + DARE * Data.DAY + Rng.i(g, 0, 8) * Data.DAY
		var id: String = Rng.pick(g, cold)
		# They come because they think they can win, and are about as often wrong as right.
		var might: float = Person.might(m) * Rng.between(g, 0.75, 1.35) * [0.9, 1.0, 1.1][g.hard]
		g.event = {"id": "dare", "sect": id, "might": might, "name": Rng.pick(g, Data.NAME_B)})

static func odds(g: Dictionary, d: Dictionary, might: float) -> int:
	return clampi(roundi(50 + (Person.might(d) / maxf(1.0, might) - 1.0) * 90), 5, 95)

static func second(g: Dictionary) -> Dictionary:
	var out := {}
	for d: Dictionary in Person.folk(g): if not d.downed and d.hp > Person.max_hp(d) * 0.6 and (out.is_empty() or Person.might(d) > Person.might(out)): out = d
	return out

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	var m := here(g)
	var s := second(g)
	var opts := [["Meet them yourself", "%d%%: fame +6, and every eye here on you. Otherwise: you are carried in, fame -4" % (odds(g, m, e.might) if m else 0), not m.is_empty()],
		["Send %s" % (Lives.short(s) if s else "someone"), "%d%%: fame +3. Otherwise: fame -3" % (odds(g, s, e.might) if s else 0), not s.is_empty()],
		["Have tea brought, and decline", "Fame -2. Nobody is hurt", true]]
	return {"title": "Your name, called at the gate", "text": "%s of the %s has come alone, with one sword and no letter, and asks for the master of this mountain. By name. Twice." % [e.name, Sects.ALL[e.sect].name], "options": opts}

static func answer(g: Dictionary, i: int) -> void:
	var e: Dictionary = g.event
	g.event = {}
	var foe := "%s of the %s" % [e.name, Sects.ALL[e.sect].name]
	var d := here(g) if i == 0 else second(g)
	if i < 0 or i > 1 or d.is_empty():
		g.fame = maxi(0, g.fame - 2)
		Sim.say(g, "%s drank the tea, bowed, and will tell it everywhere." % foe, "info")
		return
	_ours(g, func() -> void:
		var won := Rng.chance(g, odds(g, d, e.might) / 100.0)
		Person.learn(d, "combat", 2.5)
		if won:
			g.own.won += 1
			d.hp = maxf(5, d.hp * Rng.between(g, 0.6, 0.9))
			g.fame += 6 if i == 0 else 3
			Sects.change(g, e.sect, 3, "They bow to a better sword")
			for o: Dictionary in Person.folk(g): Person.feel(g, o, "I saw the master win" if i == 0 else "One of ours won at the gate", 9 if i == 0 else 5, 3)
			Sim.say(g, ("You beat %s in front of the whole mountain." if i == 0 else Lives.short(d) + " beat %s in front of the whole mountain.") % foe, "good", d.id)
		else:
			g.own.lost += 1
			d.hp = Person.max_hp(d) * 0.15
			d.downed = true
			d.task = {}
			g.fame = maxi(0, g.fame - (4 if i == 0 else 3))
			if i == 0: for o: Dictionary in Person.folk(g): Person.feel(g, o, "I saw the master fall", -7, 2)
			if Rng.chance(g, 0.15): Person.scar(g, d, "limp")
			Sim.say(g, ("%s beat you, and helped you up." if i == 0 else "%s beat " + Lives.short(d) + ", and helped them up.") % foe, "bad", d.id))
