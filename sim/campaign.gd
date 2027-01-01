class_name Campaign
## A war with an army 宗门大战. Eight to sixty of ours march in teams, each with a leader, a formation and a task. Below the other mountain
## they pitch their tents, and a war of several days begins: scouting, small places to take, food that has to last, friends who come late,
## and one storm after another on the wall (see Siege). Whoever wins says what becomes of the other house, and hears of it again later.
## A strong sect that hates us does the same to us.
##
## g.host: {rng, draft {teams, days}, now {}, later [{at, what, sect, …}], next (no siege of ours before)}
## now, our own: {by "us", foe, trip, stage "road" or "camp", teams [{id, lead, who, form, job}], rice, since, busy {what, until, team},
##   seen {}, watch, posts {}, force (what is left of theirs, 0..1), gate (0..1), ward (0..1), shaken, inner, friends {sect: "far" or "here"},
##   storms, tired (no storm before), convoy, asked {}, night, told [[time, text, tone]]}
## now, theirs: {by "them", foe, stage "road" or "camp", at, until, force, lost (storms they won), beat, storms, next, busy, posts {}, asked {}, told}

const LEAST := 8
const MOST := 60
const HOME := 4  ## who have to stay behind, at the very least
const NEED := 14  ## people a sect has to have before anybody talks of an army
const GOAL := 8
const TEAM := 12
const FOOD := 0.6  ## rice for one person and one day
const DAYS := [4, 7, 10]
const JOBS := {
	"gate": ["Break the gate", "Stands before the wall and breaks it in. Takes what is thrown from above."],
	"cliff": ["Climb the cliff", "Goes up behind the mountain, arrives tired, and lifts the bar from within."],
	"guard": ["Guard the camp", "Stays by the tents and the rice. Keeps off whoever comes at night."],
	"reserve": ["Stay in reserve", "Waits below, and comes up fresh when it is called."],
}
const POSTS := {
	"tower": ["The lookout", "From here they see everyone who climbs the cliff. Without it they are not ready for us there.", 6],
	"road": ["The supply road", "Everything they eat comes along it. Without it they lose 6% of their strength a day, and cannot mend the gate.", 8],
	"spring": ["The spring of the formation", "It feeds their great formation. Without it only half of the light is left.", 8],
}
const SCOUT := 4  ## hours
const REST := 14  ## hours before people can storm a wall again
const COUNT := [0.4, 0.62, 0.68]  ## how much of our own strength they find among old friends and hired hands
const LAST := 14  ## days
const TERMS := 0.3  ## with less than this left, they send somebody out to talk

static func fresh(g: Dictionary) -> void:
	if g.has("host"): return
	g.host = {"rng": hash(int(g.seed) * 97 + 2401) & 0xffffffff, "draft": {"teams": [], "days": 1}, "now": {}, "later": [], "next": 0}

static func _ours(g: Dictionary, what: Callable) -> void:
	var keep: int = g.rng
	g.rng = g.host.rng
	what.call()
	g.host.rng = g.rng
	g.rng = keep

static func now(g: Dictionary) -> Dictionary: return g.get("host", {}).get("now", {})
static func ours(g: Dictionary) -> bool: return now(g).get("by", "") == "us"
static func theirs(g: Dictionary) -> bool: return now(g).get("by", "") == "them"
static func camped(g: Dictionary) -> bool: return ours(g) and now(g).stage == "camp"
static func trip(g: Dictionary) -> Dictionary: return Region.trip(g, now(g).trip) if ours(g) else {}
static func open(g: Dictionary) -> bool: return g.has("host") and (g.goal >= GOAL and Person.everyone(g).size() >= NEED or not now(g).is_empty())
static func note(g: Dictionary, text: String, tone := "info") -> void:
	now(g).told.append([int(g.time), text, tone])
	if now(g).told.size() > 24: now(g).told.pop_front()
static func name_of(id: String) -> String: return Sects.ALL[id].name
static func fit(d: Dictionary) -> bool: return not d.downed and d.hp >= Person.max_hp(d) * 0.4

# --- raising it ---

static func able(g: Dictionary) -> Array:
	var out: Array = g.disciples.filter(func(d: Dictionary) -> bool: return Region.can_go(d) == "" and not (g.trib and g.trib.who == d.id))
	var v := {}
	for d: Dictionary in out: v[d.id] = Person.might(d)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return v[a.id] > v[b.id])
	return out

static func going(g: Dictionary) -> Array:
	var out := []
	for t: Dictionary in g.host.draft.teams: out.append_array(t.who)
	return out

static func team_of(teams: Array, id: int) -> Dictionary:
	for t: Dictionary in teams: if id in t.who: return t
	return {}

## A sound army of n people: half of them for the gate, the nimble for the cliff, and somebody by the tents.
static func levy(g: Dictionary, n: int) -> void:
	var all := able(g)
	n = clampi(n, 0, mini(MOST, mini(all.size(), g.disciples.size() - HOME)))
	var teams := []
	if n >= LEAST:
		var who: Array = all.slice(0, n)
		var climb := clampi(roundi(n * 0.24), 3, TEAM)
		var stay := clampi(roundi(n * 0.12), 1, TEAM)
		var wait := clampi(roundi(n * 0.16), 0, TEAM) if n >= 16 else 0
		var front := n - climb - stay - wait
		# The best climb and break, the least of them watch the rice.
		var guard: Array = who.slice(n - stay)
		who = who.slice(0, n - stay)
		var cliff := []
		var rest := []
		for i in who.size():
			if i % 3 == 1 and cliff.size() < climb: cliff.append(who[i])
			else: rest.append(who[i])
		while cliff.size() < climb: cliff.append(rest.pop_back())
		var parts := ceili(front / float(TEAM))
		for k in parts: teams.append(_team(teams.size(), rest.slice(0, front).filter(func(d: Dictionary) -> bool: return rest.find(d) % parts == k), "gate"))
		teams.append(_team(teams.size(), cliff, "cliff"))
		if wait: teams.append(_team(teams.size(), rest.slice(front), "reserve"))
		teams.append(_team(teams.size(), guard, "guard"))
	g.host.draft.teams = teams

static func _team(i: int, who: Array, job: String) -> Dictionary:
	return {"id": i, "lead": who[0].id if who else -1, "who": who.map(func(d: Dictionary) -> int: return d.id), "form": "", "job": job}

static func add_team(g: Dictionary) -> void:
	var teams: Array = g.host.draft.teams
	for i in Teams.MOST: if not teams.any(func(t: Dictionary) -> bool: return t.id == i):
		teams.append(_team(i, [], "gate"))
		return

## Moves somebody into a team, or home with team -1. The first to join leads it.
static func put(g: Dictionary, id: int, team: int) -> bool:
	var teams: Array = g.host.draft.teams
	var to := {}
	for t: Dictionary in teams: if t.id == team: to = t
	if to and id not in to.who and (to.who.size() >= TEAM or going(g).size() >= MOST and team_of(teams, id).is_empty()): return false
	for t: Dictionary in teams:
		t.who.erase(id)
		if t.lead == id: t.lead = t.who[0] if t.who else -1
	if to:
		to.who.append(id)
		if to.lead < 0: to.lead = id
	return true

## Whoever left, fell or cannot go any more is taken off the lists.
static func tidy(g: Dictionary) -> void:
	var can := {}
	for d: Dictionary in able(g): can[d.id] = true
	for t: Dictionary in g.host.draft.teams:
		t.who = t.who.filter(func(id: int) -> bool: return can.has(id))
		if t.lead not in t.who: t.lead = t.who[0] if t.who else -1

static func cost(g: Dictionary) -> Dictionary:
	var n := going(g).size()
	return {"rice": ceili(n * FOOD * DAYS[g.host.draft.days]), "spirit": 2 + n / 10}

static func barred(g: Dictionary, id: String) -> String:
	var no := War.barred(g, id)
	if no: return no
	if g.goal < GOAL: return "We are too few to think of war"
	if ours(g): return "Our army is already in the field"
	if theirs(g): return "They stand before our own gate"
	if War.marching(g): return "Our people are already marching"
	if Person.everyone(g).size() < NEED: return "An army needs a sect of %d people" % NEED
	return ""

static func problem(g: Dictionary, id: String) -> String:
	var no := barred(g, id)
	if no: return no
	if g.enemies or War.on(g): return "There is fighting already"
	if Roam.here(g): return "You are on a journey of your own"
	var n := going(g).size()
	if n < LEAST: return "An army is at least %d people" % LEAST
	if g.disciples.size() - n < HOME: return "At least %d must stay home" % HOME
	if g.host.draft.teams.any(func(t: Dictionary) -> bool: return t.who.any(func(x: int) -> bool: return Region.can_go(Person.find(g, x)) != "" if Person.find(g, x) else true)): return "Someone is not fit to march"
	if not g.host.draft.teams.any(func(t: Dictionary) -> bool: return t.job in ["gate", "cliff"] and t.who.size() > 2): return "Somebody has to storm the mountain"
	if not Sim.can_afford(g, cost(g)): return "Needs %s" % Sim.cost_text(cost(g))
	return ""

## What they can put on the wall, on the scale of our own strength.
static func defence(g: Dictionary, id: String, force := 1.0) -> int:
	return maxi(1, roundi((g.sects[id].power + Sects.my_power(g) * COUNT[g.hard]) * force))

static func balance(g: Dictionary, who: Array, c: Dictionary) -> float:
	return clampf(War.EVEN[g.hard] * Region.might(who) / maxf(1, defence(g, c.foe, c.get("force", 1.0))), 0.3, 3.5)

static func forecast(v: float) -> String:
	return "We are far stronger" if v > 1.5 else ("We have the edge" if v > 1.08 else ("An even fight" if v > 0.78 else ("They have the edge" if v > 0.52 else "They are far too strong for this army")))

static func march(g: Dictionary, id: String) -> bool:
	tidy(g)
	if problem(g, id): return false
	var ids := going(g)
	var teams: Array = g.host.draft.teams.filter(func(t: Dictionary) -> bool: return not t.who.is_empty()).duplicate(true)
	if War.foe(g) != id: War.declare(g, id)
	var price := cost(g)
	Sim.pay(g, price)
	var who := War.party(g, ids)
	var strong := Region.might(who)
	var all := Sects.my_power(g)
	for d: Dictionary in who:
		d.task = {}
		d.roamed = g.time
		g.disciples.erase(d)
		Lives.kept(g, d, "journey")
	var s := War.seat(g, id)
	var ride := Travel.best(g, who)
	g.region.trips.append({"id": g.next_id, "ride": ride, "party": who, "site": s.id, "stage": "out", "start": g.time, "at": g.time + roundi(Region.road(s, who, g, ride) * 1.25) * Data.HOUR, "loot": {}, "finds": [], "road": false, "aim": "war", "own": false, "well": true, "cargo": {}, "taking": 0.0, "foe": id, "host": true})
	g.host.now = {"by": "us", "foe": id, "trip": g.next_id, "stage": "road", "teams": teams, "rice": float(price.rice), "since": g.time, "busy": {}, "seen": {}, "watch": "", "posts": {}, "force": 1.0, "gate": 1.0, "ward": 1.0,
		"shaken": false, "inner": false, "friends": {}, "storms": 0, "tired": 0, "convoy": 0, "asked": {}, "night": 0, "told": []}
	g.next_id += 1
	g.host.draft.teams = []
	g.feud.until = g.time + 25 * Data.DAY
	Sim.say(g, "%d of ours leave by the main gate in %d teams, under one banner. The %s will see them from far off." % [who.size(), teams.size(), name_of(id)], "info")
	note(g, "%d of ours set out in %d teams." % [who.size(), teams.size()])
	War._talked(g, id, strong / maxf(1, all))
	return true

# --- below their mountain ---

## They have come to the foot of it.
static func arrive(g: Dictionary, t: Dictionary) -> void:
	var c := now(g)
	if War.foe(g) != t.foe or c.is_empty() or c.get("trip", -1) != t.id:
		Sim.say(g, "The army reached the mountain and found no war there any more.", "info")
		if c.get("trip", -1) == t.id: g.host.now = {}
		War._turn_back(g, t)
		return
	t.stage = "siege"
	_ours(g, func() -> void: _arrive(g, c, t))

static func _arrive(g: Dictionary, c: Dictionary, t: Dictionary) -> void:
	c.stage = "camp"
	c.since = g.time
	c.night = int(g.time / Data.DAY)
	c.watch = "cliff" if Rng.chance(g, {"path": 0.55, "night": 0.4}.get(War.LEAN.get(c.foe, "gate"), 0.3)) else "gate"
	for o: String in War.friends(g, c.foe): c.friends[o] = "far"
	Sim.say(g, "Our tents stand below the %s. From the wall somebody counts them." % name_of(c.foe), "info")
	note(g, "The tents are up, %d paces below their wall." % 300)

static func people(g: Dictionary, team: Dictionary) -> Array:
	var t := trip(g)
	return t.party.filter(func(d: Dictionary) -> bool: return d.id in team.who) if t else []

## One line about the war for the top of the screen, or "".
static func word(g: Dictionary) -> String:
	var c := now(g)
	if c.is_empty() or War.on(g): return ""
	var name := name_of(c.foe)
	if c.by == "us": return "Our army is on the road to the %s." % name if c.stage == "road" else ("Our army camps below the %s. There is rice for %d days." % [name, int(hungry(g))])
	return "The %s marches on us with everyone." % name if c.stage == "road" else "The %s camps below our gate." % name

static func by_id(c: Dictionary, id: int) -> Dictionary:
	for x: Dictionary in c.teams: if x.id == id: return x
	return {}

static func title(x: Dictionary) -> String: return Teams.NAMES[x.id][0]

## In percent: whether these people manage something that is this hard.
static func odds(who: Array, hard: float) -> int:
	return clampi(roundi(50 + (Region.might(who) / maxf(1, hard) - 1) * 45), 6, 94) if who else 0

static func post_odds(g: Dictionary, c: Dictionary, x: Dictionary, k: String) -> int:
	return odds(people(g, x).filter(fit), defence(g, c.foe, c.force) * {"tower": 0.1, "road": 0.17, "spring": 0.21}[k])

static func scout_odds(g: Dictionary, x: Dictionary) -> int:
	var best := 0.0
	for d: Dictionary in people(g, x).filter(fit): best = maxf(best, Stats.edge(d, "sense") * 3 + d.skills.qisense + (15 if d.traits.has("farsight") else 0) + (15 if d.job.get("id", "") == "spy" else 0))
	return clampi(roundi(52 + best * 1.6), 50, 94)

const LOOK := ["watch", "cliff", "ward", "force"]

static func act_problem(g: Dictionary, what: String, team := -1) -> String:
	var c := now(g)
	if not camped(g): return "Not now"
	if War.on(g) or g.event: return "Not now"
	if Roam.here(g): return "You are on a journey of your own"
	if c.busy and what not in ["home", "food"]: return "They are still busy"
	match what:
		"scout": if LOOK.all(func(k: String) -> bool: return c.seen.has(k)): return "There is nothing more to find out"
		"tower", "road", "spring": if c.posts.has(what): return "It is ours"
		"storm", "dark":
			if g.enemies or g.raiding: return "There is fighting at home"
			if g.time < c.tired: return "They need %d more hours of rest" % ceili((c.tired - g.time) / float(Data.HOUR))
			if _front(g, c).size() < 3: return "Nobody is fit to storm a wall"
		"food":
			if c.convoy: return "A convoy is on its way"
			if g.stock.rice < ration(g): return "Needs %d rice" % ration(g)
		"talk": if c.asked.has("talk") and g.time - c.asked.talk < Data.DAY: return "They have only just said no"
	if what in ["scout", "tower", "road", "spring"] and team >= 0 and people(g, by_id(c, team)).filter(fit).is_empty(): return "Nobody of them can stand"
	return ""

static func _front(g: Dictionary, c: Dictionary) -> Array:
	var out := []
	for x: Dictionary in c.teams: if x.job in ["gate", "cliff"]: out.append_array(people(g, x).filter(fit))
	return out

## Four days of rice for everyone who is out there.
static func ration(g: Dictionary) -> int: return ceili(trip(g).get("party", []).size() * FOOD * 4)

static func hungry(g: Dictionary) -> float: return now(g).rice / maxf(0.1, trip(g).get("party", []).size() * FOOD)

static func act(g: Dictionary, what: String, team := -1) -> bool:
	if act_problem(g, what, team): return false
	var c := now(g)
	var x := by_id(c, team)
	match what:
		"scout":
			c.busy = {"what": "scout", "until": g.time + SCOUT * Data.HOUR, "team": team}
			note(g, "%s goes to look at the wall." % title(x))
		"tower", "road", "spring":
			c.busy = {"what": what, "until": g.time + POSTS[what][2] * Data.HOUR, "team": team}
			note(g, "%s sets out for %s." % [title(x), _low(POSTS[what][0])])
		"food":
			g.stock.rice -= ration(g)
			c.convoy = g.time + Region.road(War.seat(g, c.foe), [], g, "foot") * Data.HOUR
			c.carts = ration(g)
			note(g, "Word goes home for rice.")
		"talk": _ours(g, func() -> void: _talk(g, c))
		"home": home(g, "The drums call everyone back. The tents come down.")
		"storm", "dark": storm(g, "night" if what == "dark" else "day")
	return true

static func _low(s: String) -> String: return s.left(1).to_lower() + s.substr(1)

static func _talk(g: Dictionary, c: Dictionary) -> void:
	c.asked.talk = g.time
	if c.force < TERMS * 2 and Rng.chance(g, 1.2 - c.force * 1.6):
		note(g, "Their gate opens a hand's breadth. They want to talk.", "good")
		g.feud.ask = "terms"
	else: note(g, "They sent our envoy back with a bowl of cold tea.", "bad")

static func storm(g: Dictionary, when: String) -> void:
	var c := now(g)
	c.storms += 1
	c.tired = g.time + REST * Data.HOUR
	Siege.begin(g, c, trip(g), when)

## Everybody goes home, and whatever was going on up there goes on without us.
static func home(g: Dictionary, why: String) -> void:
	var t := trip(g)
	var c := now(g)
	g.host.now = {}
	if t and t.stage != "back":
		War._turn_back(g, t)
		if c.get("rice", 0) >= 1: t.loot.rice = int(c.rice)
	if why: Sim.say(g, why, "info")

static func hourly(g: Dictionary) -> void:
	if not g.has("host"): return
	if g.host.later: _later(g)
	var c := now(g)
	if c.is_empty(): return
	if c.by == "them": return _ours(g, func() -> void: _besieged(g, c))
	var t := trip(g)
	if t.is_empty() or t.stage == "back" or t.party.is_empty() and not War.on(g):
		g.host.now = {}
		return
	if c.stage != "camp" or War.on(g): return
	if War.foe(g) != c.foe: return home(g, "There is nothing left to fight for. The army comes home.")
	for d: Dictionary in t.party:
		d.hp = minf(Person.max_hp(d), d.hp + Person.max_hp(d) * 0.012 * (0.4 if c.rice <= 0 else 1.0))
		d.food = maxf(d.food, 45)
		d.rest = minf(100, d.rest + 2)
		Lives.hourly(g, d)
	_ours(g, func() -> void: _hour(g, c, t))

static func _hour(g: Dictionary, c: Dictionary, t: Dictionary) -> void:
	var h := int(Brain.hour(g))
	c.rice = maxf(0, c.rice - t.party.size() * FOOD / 24.0)
	if c.convoy and g.time >= c.convoy: _carts(g, c)
	if c.busy and g.time >= c.busy.until: _done(g, c)
	if c.rice <= 0 and h == 12:
		c.starved = c.get("starved", 0) + 1
		note(g, "The last pot has been scraped clean.", "bad")
		for d: Dictionary in t.party: Person.feel(g, d, "Hungry before a strange wall", -8, 2)
		if c.starved >= 3: return home(g, "There is nothing left to eat. The army comes home on empty stomachs.")
	if h == 6:
		if c.posts.has("road"): c.force = maxf(0.12, c.force - 0.06)
		else: c.gate = minf(1.0, c.gate + 0.12)
		for o: String in c.friends: if c.friends[o] == "far" and Rng.chance(g, 0.45 if g.sects[o].ally else 0.3):
			c.friends[o] = "here"
			note(g, "Banners on the road at dawn: the %s has come after all." % name_of(o), "good")
			Sim.say(g, "The %s has sent three fighters to our camp." % name_of(o), "good")
	if g.time - c.since > LAST * Data.DAY: return home(g, "Two weeks before the same wall are enough. The army comes home.")
	if g.event or g.feud.ask: return
	if c.force <= TERMS and not c.asked.has("terms"):
		c.asked.terms = g.time
		g.feud.ask = "terms"
		note(g, "Somebody comes out with a white cloth on a stick.", "good")
		return
	if h == 1 and int(g.time / Data.DAY) > c.night:
		c.night = int(g.time / Data.DAY)
		return _night(g, c, t)
	if h in [10, 17] and g.time - c.since > 10 * Data.HOUR: _matter(g, c, t)

static func _done(g: Dictionary, c: Dictionary) -> void:
	var what: String = c.busy.what
	var x := by_id(c, c.busy.team)
	var who := people(g, x).filter(fit)
	c.busy = {}
	if who.is_empty(): return
	if what == "scout":
		var left := LOOK.filter(func(k_: String) -> bool: return not c.seen.has(k_))
		if left.is_empty(): return note(g, "The scouts are back. They saw what we already know.")
		if not Rng.chance(g, scout_odds(g, x) / 100.0):
			var d: Dictionary = Rng.pick(g, who)
			d.hp = maxf(Person.max_hp(d) * 0.2, d.hp - Person.max_hp(d) * 0.3)
			note(g, "They were seen on the way back. %s has an arrow in the shoulder, and we know nothing new." % Lives.short(d), "bad")
			return
		var k: String = Rng.pick(g, left)
		c.seen[k] = true
		note(g, {"watch": "Most of them wait %s." % ("on top of the cliff" if c.watch == "cliff" else "behind the gate"), "cliff": "There is a path up the cliff that goats use. The climb will cost less.",
			"ward": "The scouts have drawn every flag of their formation.", "force": "The scouts counted cooking fires: %d%% of their strength is left." % roundi(c.force * 100)}[k], "good")
		return
	var won := Rng.chance(g, post_odds(g, c, x, what) / 100.0)
	for d: Dictionary in who: d.hp = maxf(Person.max_hp(d) * 0.15, d.hp - Person.max_hp(d) * Rng.between(g, 0.05, 0.18 if won else 0.4))
	if not won:
		note(g, "%s came back from %s without it." % [title(x), _low(POSTS[what][0])], "bad")
		return
	c.posts[what] = true
	c.force -= 0.04
	if what == "spring": c.ward = 0.5
	if what == "tower" and c.watch == "cliff": c.watch = "gate"
	for d: Dictionary in who: Mind.remember(g, d, "battle", "We took %s in one night" % _low(POSTS[what][0]), 5)
	note(g, "%s has taken %s." % [title(x), _low(POSTS[what][0])], "good")

static func _guards(g: Dictionary, c: Dictionary) -> Array:
	var out := []
	for x: Dictionary in c.teams: if x.job == "guard": out.append_array(people(g, x).filter(fit))
	return out

static func _carts(g: Dictionary, c: Dictionary) -> void:
	c.convoy = 0
	var guard := odds(_guards(g, c), defence(g, c.foe, c.force) * 0.12)
	if not c.posts.has("road") and Rng.chance(g, 0.45 * (1.0 - guard / 100.0)):
		c.rice += c.carts * 0.3
		note(g, "Our carts were set on by people from the mountain. A third of the rice came through.", "bad")
		return
	c.rice += c.carts
	note(g, "The carts from home are here, with %d rice and a letter." % c.carts, "good")

## They do not sleep any better than we do.
static func _night(g: Dictionary, c: Dictionary, t: Dictionary) -> void:
	if not Rng.chance(g, 0.3 + 0.15 * g.hard): return
	var guard := _guards(g, c)
	var v := odds(guard, defence(g, c.foe, c.force) * 0.13)
	if guard and Rng.chance(g, v / 100.0):
		c.force = maxf(0.12, c.force - 0.06)
		for d: Dictionary in guard: Mind.remember(g, d, "battle", "They came at night, and we were awake", 5)
		note(g, "They came down at night, straight into %s. Few of them climbed back." % _names(c, "guard"), "good")
		return
	var part := Rng.between(g, 0.2, 0.4)
	c.rice *= 1.0 - part
	for d: Dictionary in t.party: if Rng.chance(g, 0.3): d.hp = maxf(Person.max_hp(d) * 0.15, d.hp - Person.max_hp(d) * Rng.between(g, 0.1, 0.25))
	note(g, "They came down at night. Tents burned, and %d%% of the rice with them." % roundi(part * 100), "bad")
	Sim.say(g, "Our camp below the %s was attacked at night." % name_of(c.foe), "bad")

static func _names(c: Dictionary, job: String) -> String:
	var all: Array = c.teams.filter(func(x: Dictionary) -> bool: return x.job == job)
	return title(all[0]) if all else "nobody"

# --- matters before the wall ---

static func _busy(g: Dictionary) -> bool:
	return g.event or g.trib or g.bout or g.enemies or g.raiding or Myself.shut(g) or Roam.on(g)

static func _matter(g: Dictionary, c: Dictionary, t: Dictionary) -> void:
	if _busy(g) or not Rng.chance(g, 0.5): return
	var them: Array = Peers.alive(g).filter(func(p: Dictionary) -> bool: return p.sect == c.foe and p.state in ["home", "shut"]) if g.has("peers") else []
	var some := []
	var kind: Array = them.filter(func(p: Dictionary) -> bool: return p.owe or p.feel >= 25)
	if kind and not c.asked.has("lamp") and c.gate > 0: some.append(["lamp", kind[0]])
	elif not c.asked.has("lamp") and c.gate > 0 and them and c.storms > 0: some.append(["lamp", Rng.pick(g, them)])
	var foes: Array = them.filter(func(p: Dictionary) -> bool: return p.eye >= 0 and t.party.any(func(d: Dictionary) -> bool: return d.id == p.eye and fit(d)))
	if foes and not c.asked.has("call"): some.append(["call", foes[0]])
	elif not c.asked.has("call") and t.party.any(fit): some.append(["call", {}])
	if not c.asked.has("rain"): some.append(["rain", {}])
	if not c.asked.has("village"): some.append(["village", {}])
	if some.is_empty(): return
	var x: Array = Rng.pick(g, some)
	var p: Dictionary = x[1]
	c.asked[x[0]] = g.time
	var who := -1
	if x[0] == "call":
		if p.is_empty():
			var faces := Rivals.faces(g, c.foe)
			if faces.is_empty(): return
			p = Peers.of(g, c.foe, Rng.pick(g, faces)) if g.has("peers") else {}
			if p.is_empty(): return
		var named: Array = t.party.filter(func(d: Dictionary) -> bool: return d.id == p.eye and fit(d))
		if named.is_empty(): named = t.party.filter(fit).slice(0, 1)
		if named.is_empty(): return
		who = named[0].id
	g.event = {"id": "host", "tale": x[0], "sect": c.foe, "p": p.get("id", -1), "who": who}

static func strongest(g: Dictionary) -> Dictionary:
	var t := trip(g)
	return t.get("party", []).filter(fit).reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return b if a.is_empty() or Person.might(b) > Person.might(a) else a, {})

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	var name := name_of(e.sect) if g.sects.has(e.sect) else ""
	var p := Peers.find(g, e.get("p", -1))
	var d := Person.any(g, e.get("who", -1))
	var title_ := ""
	var text := ""
	var out := []
	match e.tale:
		"lamp":
			title_ = "A lamp in the gatehouse"
			text = "An arrow without a point lands beside the fire. The note on it is from %s of the %s. \"When the lamp over the gate goes out tonight, push.\"" % [p.name, name]
			if p.owe: text += "\nWe once spared their life."
			out = [["Trust them", "The gate stands open at our next storm. Unless it is a trap", true], ["Burn the note", "Nobody will know who wrote it", true], ["Show it to their elders", "Their strength falls by a tenth. %s will not forget it" % Peers.short(p), true]]
		"call", "dare":
			var best := strongest(g)
			if e.tale == "call":
				title_ = "Somebody comes out alone"
				text = "%s of the %s walks out of the gate with one sword and calls a name across the field: %s." % [p.name, name, Lives.short(d)]
				out = [["%s goes" % Lives.short(d), "Chance to win: %d%%. Their courage falls with whoever loses" % Peers.odds(g, p, d), true]]
				if best and best.id != d.id: out.append(["Send %s instead" % Lives.short(best), "Chance to win: %d%%. %s will be ashamed" % [Peers.odds(g, p, best), Lives.short(d)], true])
				out.append(["Nobody goes", "They laugh from the wall. Everyone's mood -4", true])
			else:
				title_ = "In the middle of it all"
				text = "%s stops in the thick of the fight, wipes the blade, and points it at %s. \"You and I. The others can wait.\"" % [p.name, Lives.short(d)]
				out = [["Clear a circle", "They fight each other, and nobody else touches them. Whoever wins lifts everyone behind them", true], ["This is a war, not a ford", "Nobody stops. They fight 5% harder", true]]
		"rain":
			title_ = "Three days of rain"
			text = "The tents stand in water, and so does the rice. The path up the cliff has become a stream. The wall looks exactly as before."
			out = [["Move the tents uphill", "Everyone is tired: no storm for ten hours", true], ["Stay where we are", "A quarter of the rice spoils", true]]
		"village":
			title_ = "The village below the mountain"
			text = "An old woman and four children stand at the edge of the camp. The %s took the harvest for the siege. They ask for nothing. They only look at the pots." % name
			out = [["Feed them", "%d rice. Virtue +5, and they know a thing or two about the mountain" % _bowl(g), now(g).get("rice", 0.0) >= _bowl(g)], ["Send them away", "Virtue -3", true], ["Take what they have left", "Rice for one more day. Virtue -10", true]]
		"coming":
			title_ = "They are coming with everyone"
			text = "%s of the %s has read out a list of everything we ever did to them. It took an hour. Now the whole mountain is on the road, with carts and ladders, and will be here in %d days." % [Sects.ALL[e.sect].leader, name, ceili((now(g).get("at", g.time) - g.time) / float(Data.DAY))]
			out = [["Shut the gate and wait", "Everyone's mood +4. They will stay for days, and storm the wall more than once", true]]
			if g.stock.spirit >= 15: out.append(["Meet them with fifteen spirit stones", "They turn round, and tell everyone. Fame -5", true])
		"branch":
			title_ = "A letter from the branch"
			text = "It is well written and very polite. They pay what they owe, and they keep our rules. They would like to take down the board with our name on it."
			out = [["Give them back their name", "Relations +35, fame +6, virtue +6. They pay nothing any more, and remember it", true], ["Send people and money", "8 spirit stones. The branch stays quiet for a long time", g.stock.spirit >= 8], ["The board stays", "They pay half as much again. It may end badly", true]]
		"belt":
			title_ = "The old belt"
			text = "%s came to us from the %s after the war. Tonight they are packing. Under the bed there was still the old belt, washed and folded." % [d.get("name", "Somebody"), Sects.ALL[e.sect].name]
			out = [["Let them go", "They leave. Relations +12, and everyone sees that our gate opens both ways", true], ["Sit with them until morning", "%d%% that they stay, and mean it" % _stay(d), true], ["Lock the gate", "They stay. Loyalty -20", true]]
	return {"title": title_, "text": text, "options": out}

static func _bowl(g: Dictionary) -> int: return maxi(4, ceili(trip(g).get("party", []).size() * FOOD * 0.8))

static func _stay(d: Dictionary) -> int: return clampi(roundi(35 + d.get("loyal", 40) * 0.6), 20, 92)

static func choose(g: Dictionary, i: int) -> void:
	var e: Dictionary = g.event
	var o: Array = view(g).options
	if i < 0 or i >= o.size() or not o[i][2]: return
	g.event = {}
	if e.tale == "dare": return Siege.dare(g, i == 0, Peers.find(g, e.p), Person.find(g, e.who))
	_ours(g, func() -> void: _choose(g, e, i, o))

static func _choose(g: Dictionary, e: Dictionary, i: int, o: Array) -> void:
	var c := now(g)
	var t := trip(g)
	var p := Peers.find(g, e.get("p", -1))
	var d := Person.any(g, e.get("who", -1))
	var all := func(text: String, v: float) -> void: for x: Dictionary in Person.everyone(g): Person.feel(g, x, text, v, 3)
	if e.tale in ["lamp", "call", "rain", "village"] and (c.get("by", "") != "us" or t.is_empty()): return
	match e.tale:
		"lamp":
			if i == 0:
				var true_: bool = p.owe or p.feel >= 25 and p.temper != "sly" or Rng.chance(g, 0.25 if p.temper == "sly" else 0.4)
				if true_:
					c.inner = true
					p.owe = false
					Peers.note(g, p, "Put out a lamp over their own gate for us")
					note(g, "At midnight the lamp over the gate goes out. It is time to push.", "good")
				else:
					for x: Dictionary in _front(g, c): x.hp = maxf(Person.max_hp(x) * 0.2, x.hp - Person.max_hp(x) * Rng.between(g, 0.1, 0.3))
					Peers.warm(p, -5)
					Peers.note(g, p, "Wrote us a note, and laughed about it")
					note(g, "The lamp went out, and the arrows came. Nobody had ever meant to open that gate.", "bad")
			elif i == 2:
				c.force = maxf(0.12, c.force - 0.1)
				Peers.warm(p, -40)
				Peers.note(g, p, "Was betrayed by us to their own elders")
				g.virtue = maxf(-100, g.virtue - 4)
				note(g, "Behind the wall they are looking for traitors now.", "good")
		"call":
			if i == o.size() - 1:
				all.call("They laughed at us from the wall", -4)
				note(g, "%s stood there until dusk. Nobody went." % Peers.short(p), "bad")
				return
			var x := d if i == 0 else strongest(g)
			if x.is_empty(): return
			if i > 0: Person.feel(g, d, "Somebody else went in my place", -10, 5)
			if Rng.chance(g, Peers.odds(g, p, x) / 100.0):
				x.hp = maxf(Person.max_hp(x) * 0.3, x.hp - Person.max_hp(x) * Rng.between(g, 0.1, 0.35))
				p.lost += 1
				Peers._mark(p, x)
				Peers.warm(p, Peers.TEMPERS[p.temper].beat)
				Peers._shut(g, p, 4, 8)
				Peers.note(g, p, "Lost to %s before their own gate" % Lives.short(x))
				c.shaken = true
				c.force = maxf(0.12, c.force - 0.05)
				Titles.did(x, "raid")
				Mind.remember(g, x, "battle", "Before both armies I struck %s down" % Peers.short(p), 9)
				note(g, "%s won before both armies. On the wall nobody says a word." % Lives.short(x), "good")
			else:
				x.hp = Person.max_hp(x) * 0.2
				p.won += 1
				Peers._mark(p, x)
				Peers.note(g, p, "Beat %s before both armies" % Lives.short(x))
				for y: Dictionary in t.party: Person.feel(g, y, "We lost the duel before the gate", -5, 3)
				note(g, "%s was carried back. On the wall they are singing." % Lives.short(x), "bad")
		"rain":
			if i == 0: c.tired = maxi(int(c.tired), int(g.time) + 10 * Data.HOUR)
			else: c.rice *= 0.75
			note(g, "The tents were moved uphill in the rain." if i == 0 else "The rain stopped. A quarter of the rice is mould.")
		"village":
			match i:
				0:
					c.rice -= _bowl(g)
					g.virtue = minf(100, g.virtue + 5)
					var some: Array = LOOK.filter(func(k: String) -> bool: return not c.seen.has(k))
					if some: c.seen[Rng.pick(g, some)] = true
					note(g, "The old woman ate last. Then she drew the mountain in the dust, with everything on it.", "good")
				1: g.virtue = maxf(-100, g.virtue - 3)
				2:
					g.virtue = maxf(-100, g.virtue - 10)
					c.rice += t.party.size() * FOOD
					note(g, "Four sacks. Nobody in the camp looks at anybody else.", "bad")
		"coming":
			if i == 0: all.call("We will be here when they come", 4)
			else:
				g.stock.spirit -= 15
				g.fame = maxi(0, g.fame - 5)
				g.host.now = {}
				g.host.next = g.time + 40 * Data.DAY
				all.call("We paid them to turn round", -8)
				if War.foe(g) == e.sect: War._peace(g)
		"branch": _board(g, e.sect, i)
		"belt":
			if d.is_empty(): return
			match i:
				0:
					Sects.change(g, e.sect, 12, "We let %s go home" % Lives.short(d))
					for x: Dictionary in g.disciples: if x.id != d.id: Lives.loyalty(g, x, 3, "Our gate opens both ways")
					Sim.say(g, "%s bowed three times at the gate, and went home." % d.name, "info")
					Person.remove(g, d, false)
				1:
					if Rng.chance(g, _stay(d) / 100.0):
						Lives.loyalty(g, d, 35, "Somebody sat with me until morning")
						Sim.say(g, "In the morning %s asked for a belt of ours." % d.name, "good", d.id)
					else:
						Sim.say(g, "In the morning the bed of %s was empty. The blanket was folded." % d.name, "bad")
						Person.remove(g, d, false)
				2: Lives.loyalty(g, d, -20, "The gate was locked")

# --- after a storm ---

## Called by War when the ground has been put away again. who: those who were up there.
static func fought(g: Dictionary, t: Dictionary, won: bool, share: float, a: Dictionary) -> void:
	var c := now(g)
	g.battle.teams = a.teams
	t.stage = "siege"
	if c.is_empty(): return
	c.inner = false
	c.shaken = false
	c.gate = 0.0 if a.hold <= 0 else a.hold / a.most
	c.tired = g.time + REST * Data.HOUR
	for x: Dictionary in c.teams:
		x.who = x.who.filter(func(id: int) -> bool: return t.party.any(func(d: Dictionary) -> bool: return d.id == id))
		if x.lead not in x.who: x.lead = x.who[0] if x.who else -1
	c.teams = c.teams.filter(func(x: Dictionary) -> bool: return not x.who.is_empty())
	if won:
		c.force = 0.0
		g.feud.host = true
		note(g, "The mountain is ours.", "good")
		home(g, "")
		return
	c.force = maxf(0.12, c.force * (0.45 + 0.55 * share))
	note(g, "The %s storm did not carry the mountain. %d%% of their strength is left." % [["first", "second", "third", "fourth", "fifth"][mini(4, c.storms - 1)], roundi(c.force * 100)], "bad")
	if t.party.size() < LEAST / 2: home(g, "Too few are left to hold a camp. The army comes home.")

# --- what we ask for, and what comes of it ---

## More to ask for when a whole army stands in their yard: [key, label, what it does].
static func terms(g: Dictionary, id: String) -> Array:
	if not g.feud.get("host", false) or not g.feud.get("won", false): return []
	var out := []
	if not g.sects.values().any(func(st: Dictionary) -> bool: return st.has("branch")): out.append(["branch", "A branch of ours", "Our board goes up over their gate. 5 spirit stones every four days and two fighters when we need them. They will want their name back one day. The others like us less"])
	out.append(["folk", "Whoever wants to come with us", "Two to four of theirs join the sect. Some will look back. Relations -10"])
	return out

static func settle(g: Dictionary, id: String, pick: String) -> void:
	var st: Dictionary = g.sects[id]
	match pick:
		"branch":
			st.branch = g.time
			st.bow = g.time
			st.ally = false
			g.fame += 8
			for o: String in g.sects: if o != id: Sects.change(g, o, -8, "The %s is a branch of ours now" % name_of(id))
			Sim.say(g, "Our board hangs over the gate of the %s." % name_of(id), "good")
			_ours(g, func() -> void: _owe(g, 24, 36, {"what": "branch", "sect": id}))
		"folk":
			Sects.change(g, id, -10, "Some of theirs went with us")
			_ours(g, func() -> void:
				for i in Rng.i(g, 2, 4):
					var d := Admission.applicant(g)
					d.law = ""
					Admission.season(d, clampi(Rng.i(g, 1, 4), 0, 6))
					d.roots[Sects.ALL[id].el] = maxi(d.roots[Sects.ALL[id].el], 55)
					d.loyal = Rng.between(g, 28, 48)
					Renown.mark(d, "met")
					Admission.join(g, d)
					if i == 0: _owe(g, 9, 18, {"what": "belt", "sect": id, "who": d.id}))
		"mercy": _ours(g, func() -> void: _owe(g, 15, 30, {"what": "thanks", "sect": id}))
		"end": pass

static func _owe(g: Dictionary, low: float, high: float, x: Dictionary) -> void:
	x.at = g.time + int(Rng.between(g, low, high) * Data.DAY)
	g.host.later.append(x)

static func _later(g: Dictionary) -> void:
	if _busy(g) or g.raid_warned or War.on(g): return
	for x: Dictionary in g.host.later.duplicate():
		if g.time < x.at: continue
		g.host.later.erase(x)
		if not g.sects.has(x.sect): continue
		match x.what:
			"branch": if g.sects[x.sect].has("branch"): g.event = {"id": "host", "tale": "branch", "sect": x.sect}
			"belt": if g.disciples.any(func(d: Dictionary) -> bool: return d.id == x.who): g.event = {"id": "host", "tale": "belt", "sect": x.sect, "who": x.who}
			"thanks":
				if g.sects[x.sect].rel < 0: continue
				var goods := {"spirit": 6}
				for res: String in Sects.ALL[x.sect].goods: goods[res] = goods.get(res, 0) + Sects.ALL[x.sect].goods[res]
				for res: String in goods: g.stock[res] += goods[res]
				Sects.change(g, x.sect, 10, "They have not forgotten the open gate")
				Sim.say(g, "A cart from the %s: %s. \"For the gate you did not walk through.\"" % [name_of(x.sect), Sim.cost_text(goods)], "good")
		return

static func _board(g: Dictionary, id: String, i: int) -> void:
	var st: Dictionary = g.sects[id]
	match i:
		0:
			loosen(st)
			Sects.change(g, id, 35, "We gave them back their name")
			g.fame += 6
			g.virtue = minf(100, g.virtue + 6)
			Sim.say(g, "The board comes down. The %s has its own name again." % name_of(id), "good")
			_owe(g, 15, 30, {"what": "thanks", "sect": id})
		1:
			g.stock.spirit -= 8
			_owe(g, 50, 70, {"what": "branch", "sect": id})
			Sects.change(g, id, 10, "We looked after the branch")
		2:
			st.tight = true
			Sects.change(g, id, -20, "The board stays")
			if Rng.chance(g, 0.4):
				loosen(st)
				Sects.change(g, id, -40, "They burned the board")
				st.power = minf(140, st.power + 15)
				Sim.say(g, "They burned the board in the yard, and sent us the nails. The %s is free, and hates us." % name_of(id), "bad")
			else: _owe(g, 18, 28, {"what": "branch", "sect": id})

static func loosen(st: Dictionary) -> void:
	st.erase("branch")
	st.erase("tight")
	st.bow = 0

## What a house that bows brings every four days.
static func due(st: Dictionary) -> int: return 3 if not st.has("branch") else (8 if st.has("tight") else 5)

# --- and they do it to us ---

## Whoever is strong and hates us may come with everyone.
static func daily(g: Dictionary) -> void:
	if not g.has("host"): return
	for id: String in g.sects: if g.sects[id].has("branch") and not War.bowed(g, id):
		loosen(g.sects[id])
		Sim.say(g, "The %s has taken our board down. It is no branch of ours any more." % name_of(id), "bad")
	# Nobody raises a whole army against a handful. It was the tenth goal once, but goals say nothing about our size any more.
	if now(g) or g.hard == 0 or g.goal < 10 or Burden.form(g) < 4 or g.time < g.host.next or g.time < 45 * Data.DAY or g.disciples.size() < NEED + 2 or _busy(g) or g.raid_warned or War.marching(g): return
	_ours(g, func() -> void:
		var id := War.foe(g)
		if id == "":
			id = Sects.most_hostile(g)
			if id == "" or War.barred(g, id): return
		if g.sects[id].rel > -40 or g.sects[id].power < Sects.my_power(g) * 0.045 + 30: return
		if Rng.chance(g, 0.05 * g.hard): come(g, id))

static func come(g: Dictionary, id: String) -> void:
	if War.foe(g) == "":
		if not War.declare(g, id, "them"): return
		g.feud.ask = ""
	g.host.next = g.time + 60 * Data.DAY
	g.host.now = {"by": "them", "foe": id, "stage": "road", "at": g.time + 3 * Data.DAY, "until": 0, "force": 1.0, "lost": 0, "beat": 0, "storms": 0, "next": 0, "busy": {}, "posts": {}, "asked": {}, "told": []}
	g.feud.until = g.time + 20 * Data.DAY
	g.next_raid = maxi(int(g.next_raid), int(g.time) + 5 * Data.DAY)
	g.raid_warned = false
	g.event = {"id": "host", "tale": "coming", "sect": id}

const RAID := {
	"burn": ["Burn their carts", "A few of ours at night. Their strength falls by a sixth, or ours come back bleeding", 6],
	"word": ["Send for help", "4 spirit stones for fast horses. Whoever likes us may come, and they lose a tenth of their courage", 10],
	"field": ["Bring in the harvest", "For two days they find nothing to eat, and take nothing of ours", 4],
}

static func strike_party(g: Dictionary) -> Array:
	return able(g).filter(func(d: Dictionary) -> bool: return not Myself.is_me(d)).slice(0, 6)

## Their tents below our gate, to be looked at: [what, where].
static func tents(g: Dictionary) -> Array:
	var c := now(g)
	if c.get("by", "") != "them" or c.stage != "camp" or c.get("field", Vector2i.ZERO) == Vector2i.ZERO or not Bastion.home(g): return []
	if not c.has("tents"):
		c.tents = []
		for x: Array in [["banner", Vector2(0, 0)], ["tent", Vector2(-3, 1)], ["tent", Vector2(3, 1)], ["rack", Vector2(1, 2)], ["tent", Vector2(0, 4)], ["tent", Vector2(-4, 4)], ["tent", Vector2(4, 4)]]:
			var p: Vector2 = Vector2(c.field) + x[1]
			if World.reachable(g, roundi(p.x), roundi(p.y)) and not Bastion.inside(g, p): c.tents.append([x[0], p])
	return c.tents

static func answer_odds(g: Dictionary, k: String) -> int:
	var c := now(g)
	match k:
		"burn": return clampi(odds(strike_party(g), defence(g, c.foe, c.force) * 0.27) - 15 * c.get("burns", 0), 5, 90)
		"word": return clampi(25 + 14 * g.sects.keys().filter(func(o: String) -> bool: return o != c.foe and g.sects[o].rel >= 40).size(), 20, 90)
	return 100

static func answer_problem(g: Dictionary, k: String) -> String:
	var c := now(g)
	if not theirs(g) or c.stage != "camp": return "Not now"
	if c.busy: return "They are still busy"
	if g.enemies or g.event or Roam.here(g): return "There is fighting already"
	match k:
		"burn":
			if c.asked.has("burn") and g.time - c.asked.burn < Data.DAY: return "They are awake now. Tomorrow night"
			if strike_party(g).size() < 3: return "Nobody is fit to go"
		"word":
			if c.posts.has("word"): return "Word has gone out"
			if g.stock.spirit < 4: return "Needs 4 spirit stones"
		"field": if c.posts.get("field", 0) > g.time: return "The barns are full"
	return ""

static func answer(g: Dictionary, k: String) -> bool:
	if answer_problem(g, k): return false
	var c := now(g)
	if k == "word":
		g.stock.spirit -= 4
		c.posts.word = true
	c.asked[k] = g.time
	c.busy = {"what": k, "until": g.time + RAID[k][2] * Data.HOUR}
	note(g, {"burn": "Six shadows went over the wall.", "word": "Two riders left by the goat path.", "field": "Everyone is out in the fields with sickles."}[k])
	return true

static func give_way(g: Dictionary) -> bool:
	var fee := War.peace_price(g) + 6
	if not theirs(g) or g.stock.spirit < fee or g.enemies: return false
	g.stock.spirit -= fee
	var id: String = now(g).foe
	Sects.change(g, id, 10, "We paid for peace")
	g.host.now = {}
	War._peace(g)
	return true

static func _besieged(g: Dictionary, c: Dictionary) -> void:
	if War.on(g) or Roam.here(g): return
	if War.foe(g) != c.foe or not g.sects.has(c.foe):
		g.host.now = {}
		return
	if c.stage == "road":
		if g.time < c.at or g.event or g.enemies or g.raiding: return
		c.stage = "camp"
		c.until = g.time + 7 * Data.DAY
		c.next = g.time + int(1.2 * Data.DAY)
		c.field = Bastion.landing(g, true)
		Sim.say(g, "Their tents stand below our gate. We count the fires twice, and get the same number.", "bad")
		note(g, "Their tents are up below our gate.", "bad")
		return
	if g.enemies or g.raiding: return
	if c.busy and g.time >= c.busy.until: _answered(g, c)
	if int(Brain.hour(g)) == 9 and c.posts.get("field", 0) < g.time:
		var rice := int(g.stock.rice * 0.06)
		if rice:
			g.stock.rice -= rice
			note(g, "They cut our fields this morning: %d rice." % rice, "bad")
	if c.force <= 0.35 or g.time >= c.until or c.lost >= 2: return _leaves(g, c)
	if g.time >= c.next and not g.raid_warned and g.event.is_empty() and g.next_raid - g.time > Data.DAY / 2:
		c.storms += 1
		c.next = g.time + int(2.4 * Data.DAY)
		g.raid_sect = c.foe
		g.raid_kind = "siege"
		g.next_raid = g.time + 8 * Data.HOUR
		note(g, "They are drawing up. They will come within hours.", "bad")

static func _answered(g: Dictionary, c: Dictionary) -> void:
	var k: String = c.busy.what
	c.busy = {}
	match k:
		"burn":
			var who := strike_party(g)
			var won := Rng.chance(g, answer_odds(g, "burn") / 100.0)
			c.burns = c.get("burns", 0) + 1
			for d: Dictionary in who: d.hp = maxf(Person.max_hp(d) * 0.2, d.hp - Person.max_hp(d) * Rng.between(g, 0.05, 0.15 if won else 0.45))
			if won:
				c.force -= 0.17
				note(g, "Their carts burned until morning. All of ours came back.", "good")
			else: note(g, "They were awake. Ours came back over the wall with fewer teeth.", "bad")
		"word":
			if Rng.chance(g, answer_odds(g, "word") / 100.0):
				c.force -= 0.12
				note(g, "Strange banners on the ridge behind them. They sleep worse now.", "good")
			else: note(g, "The riders came back. Everybody was very sorry.", "bad")
		"field":
			c.posts.field = g.time + 2 * Data.DAY
			note(g, "The harvest is in, green as it is.", "good")

## How many more come than in any other raid. Asked by Combat.
static func press(g: Dictionary) -> float:
	var c := now(g)
	return 1.0 if c.get("by", "") != "them" or c.stage != "camp" or g.raid_sect != c.foe else 0.75 + 0.6 * c.force

## A storm on our own wall is over. Asked by Combat before it plans the next raid.
static func raided(g: Dictionary, held: bool) -> void:
	var c := now(g)
	if c.get("by", "") != "them" or c.stage != "camp" or g.raid_sect != c.foe: return
	if held:
		c.beat += 1
		c.force -= 0.3
		note(g, "We threw them back from the wall.", "good")
	else:
		c.lost += 1
		note(g, "They got in, and took what they could carry.", "bad")
	# Nobody else picks a quarrel while an army stands here.
	g.host.after = true

static func after_raid(g: Dictionary) -> void:
	if not g.get("host", {}).get("after", false): return
	g.host.erase("after")
	g.next_raid = maxi(int(g.next_raid), int(now(g).get("until", g.time)) + 3 * Data.DAY)

static func _leaves(g: Dictionary, c: Dictionary) -> void:
	var id: String = c.foe
	var st: Dictionary = g.sects[id]
	var held: bool = c.lost < 2
	g.host.now = {}
	if held:
		g.fame += 8 + 2 * c.beat
		st.power = maxf(20, st.power * (0.7 + 0.2 * c.force))
		for d: Dictionary in g.disciples:
			Person.feel(g, d, "A whole army stood before our gate, and went home", 10, 6)
			d.loyal = minf(100, d.loyal + 4)
		Sim.say(g, "In the morning the field below our gate is empty, apart from the holes of their tents. The siege is over.", "good")
		if c.beat and g.feud: g.feud.ask = "terms"
	else:
		Sim.say(g, "They have what they came for. An envoy stays behind.", "bad")
		if g.feud: g.feud.ask = "demand"
