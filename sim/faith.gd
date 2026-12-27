class_name Faith
## The way of incense 香火神道. A village under our wing comes to believe in us, builds shrines, and burns incense to one of
## us. That person gathers Qi from it, and has to answer what is asked of them; people stop believing in those who do not.

const OPEN := 6  ## the goal from which villages look up to the mountain
const WING := {"rice": 10}
const SHRINES := [20, 50, 80]  ## faith at which the next one goes up
const NAMES := ["No shrine yet", "A shelf with a bowl", "A roadside shrine", "A temple"]
const DREAM := 45  ## force it takes to answer in a dream
const LAST := 2.5  ## days they wait for an answer
const TURN := 60.0  ## the most Qi that faith adds, in percent

## text, what we can send, and the spells that answer it.
const PRAYERS := {
	"drought": {"name": "They pray for rain", "text": "The ponds at %s are cracked mud, and the frogs have gone to stay with relatives.", "cost": {"rice": 12}, "spells": ["rain"]},
	"fever": {"name": "They pray for the sick", "text": "Half of %s is in bed with a fever, and the other half is carrying water.", "cost": {"herbs": 6}, "spells": ["spring"]},
	"wolves": {"name": "They pray to be safe", "text": "Something has been taking goats at %s. Last night it tried a door.", "cost": {"spirit": 3}, "spells": ["bolt", "flame", "hold"]},
	"child": {"name": "They pray for a child", "text": "A child from %s went up into the mist after a kite, and has not come down.", "cost": {"meals": 4}, "spells": ["eye", "unseen"]},
	"feud": {"name": "They pray for peace", "text": "Two families at %s have stopped speaking, and share a well.", "cost": {"spirit": 2}, "spells": ["letter"]},
	"bridge": {"name": "They pray for a bridge", "text": "The river has taken the bridge at %s, with the bridge's own shrine on it.", "cost": {"wood": 16}, "spells": ["fold"]},
}
## What saved-up incense can do: name, incense, what happens.
const MIRACLES := {
	"harvest": ["A golden harvest", 40, "Every terrace and garden ripens at once"],
	"mend": ["Warm hands", 25, "Everyone at home is healed, and the struck down stand up"],
	"heart": ["A quiet heart", 30, "The one they pray to: inner demon -40 and insight +15"],
	"mist": ["Mist over the pass", 45, "The next attack loses its way for two days"],
	"call": ["Somebody hears it", 60, "A gifted pilgrim comes to stay. Needs a free bed"],
}

static func fresh(g: Dictionary) -> void:
	if not g.has("faith"): g.faith = {}
	for k: Array in [["who", -1], ["incense", 0.0], ["prayers", []], ["next", 0], ["answered", 0], ["missed", 0], ["n", 0], ["miracles", 0]]: if not g.faith.has(k[0]): g.faith[k[0]] = k[1]
	for s: Dictionary in g.region.sites: for k: Array in [["wing", false], ["faith", 0.0], ["shrine", 0]]: if not s.has(k[0]): s[k[0]] = k[1]

static func open(g: Dictionary) -> bool:
	return g.goal >= OPEN or g.has("oath") and g.oath.kind == "temple"

static func villages(g: Dictionary) -> Array:
	return g.region.sites.filter(func(s: Dictionary) -> bool: return s.get("wing", false))

static func chosen(g: Dictionary) -> Dictionary:
	return Person.any(g, g.faith.who) if g.faith.who >= 0 else {}

static func problem(g: Dictionary, s: Dictionary) -> String:
	if s.kind != "village": return "Nobody lives there"
	if not open(g): return "Nobody has heard of us yet"
	if s.wing: return "They are under our wing"
	if s.owner not in ["", "us"]: return "The %s holds it" % Sects.ALL[s.owner].name
	if s.visits < 1: return "Send a party there first"
	if not Sim.can_afford(g, WING): return "Needs %s" % Sim.cost_text(WING)
	return ""

static func shelter(g: Dictionary, s: Dictionary) -> bool:
	if problem(g, s): return false
	Sim.pay(g, WING)
	s.wing = true
	s.faith = maxf(s.faith, 10.0)
	g.virtue = minf(100, g.virtue + 2)
	if not g.faith.next: g.faith.next = g.time + 2 * Data.DAY
	Sim.say(g, "%s is under our wing. An old man has put a bowl of rice on a wall and is looking up at the mountain." % s.name, "good")
	return true

static func warm(g: Dictionary, s: Dictionary, v: float) -> void:
	if s.kind != "village": return
	s.faith = clampf(s.faith + (v * Tenets.mod(g, "incense", 0.5) if v > 0 else v), 0, 100)
	while s.wing and s.shrine < SHRINES.size() and s.faith >= SHRINES[s.shrine]:
		s.shrine += 1
		g.fame += 2
		Sim.say(g, "%s has built us something: %s." % [s.name, NAMES[s.shrine].to_lower()], "good")
	while s.shrine > 0 and s.faith < SHRINES[s.shrine - 1] * 0.5: s.shrine -= 1

static func choose(g: Dictionary, id: int) -> bool:
	if id == g.faith.who or Person.any(g, id).is_empty(): return false
	var old := chosen(g)
	if old:
		g.faith.incense *= 0.5
		Lives.loyalty(g, old, -5, "They took my name off the shrine")
	g.faith.who = id
	var d := Person.any(g, id)
	Lives.loyalty(g, d, 5, "They burn incense to me")
	Mind.remember(g, d, "pride", "Somebody I have never met lit a stick of incense and said my name", 7)
	Sim.say(g, "From today the incense is burnt for %s." % d.name, "good", id)
	return true

## How much faster the one they pray to gathers Qi, in percent.
static func qi(g: Dictionary, d: Dictionary) -> int:
	if g.faith.who != d.id: return 0
	return roundi(minf(TURN, villages(g).reduce(func(v: float, s: Dictionary) -> float: return v + s.faith * (0.16 + 0.03 * s.shrine), 0.0)))

static func yield_(g: Dictionary) -> float:
	return villages(g).reduce(func(v: float, s: Dictionary) -> float: return v + s.faith * 0.05 * (1.0 + 0.3 * s.shrine), 0.0)

# --- prayers ---

static func prayer(g: Dictionary, id: int) -> Dictionary:
	for p: Dictionary in g.faith.prayers: if p.id == id: return p
	return {}

static func text(g: Dictionary, p: Dictionary) -> String:
	return PRAYERS[p.kind].text % Region.site(g, p.site).name

## Whoever could answer this with a spell now, and with which: [person, spell], or [].
static func caster(g: Dictionary, p: Dictionary) -> Array:
	for k: String in PRAYERS[p.kind].spells:
		var them := Spells.who(g, k)
		if them: return [them[0], k]
	return []

static func dream_odds(g: Dictionary) -> int:
	var d := chosen(g)
	return clampi(50 + d.stage * 5 + roundi(Stats.edge(d, "sense") * 1.5), 20, 95) if d else 0

static func dream_problem(g: Dictionary) -> String:
	var d := chosen(g)
	if d.is_empty(): return "Nobody has been chosen"
	if d.force < DREAM: return "Not enough force: %d of %d" % [int(d.force), DREAM]
	return ""

## how: "give" sends goods, "spell" casts one, "dream" has the chosen one speak to them asleep.
static func answer(g: Dictionary, id: int, how: String) -> bool:
	var p := prayer(g, id)
	if p.is_empty(): return false
	var s := Region.site(g, p.site)
	match how:
		"give":
			var cost: Dictionary = PRAYERS[p.kind].cost
			if not Sim.can_afford(g, cost): return false
			Sim.pay(g, cost)
			_done(g, p, 8.0, "Our people carried it down to %s, and stayed for tea." % s.name)
		"spell":
			var x := caster(g, p)
			if x.is_empty(): return false
			var d: Dictionary = x[0]
			d.force -= Spells.KINDS[x[1]].force
			d.spells[x[1]] += 1
			g.casts += 1
			_done(g, p, 13.0, "%s did it from here, and at %s they are still talking about it." % [d.name, s.name])
		"dream":
			if dream_problem(g): return false
			var d := chosen(g)
			d.force -= DREAM
			if not Rng.chance(g, dream_odds(g) / 100.0):
				Sim.say(g, "%s spoke to them in a dream. Everyone at %s woke up craving plums, and nothing else." % [d.name, s.name], "bad", d.id)
				return true
			d.insight = minf(100, d.insight + 4)
			_done(g, p, 15.0, "%s spoke to them in a dream, and in the morning all of %s knew what to do." % [d.name, s.name])
	return true

static func _done(g: Dictionary, p: Dictionary, v: float, words: String) -> void:
	g.faith.prayers.erase(p)
	g.faith.answered += 1
	g.faith.incense += 6
	g.virtue = minf(100, g.virtue + 1)
	Sim.say(g, words, "good")
	warm(g, Region.site(g, p.site), v)
	var d := chosen(g)
	if d and Cultivation.grows(g, d): d.qi = minf(Cultivation.need(d), d.qi + Cultivation.need(d) * 0.03)

static func _missed(g: Dictionary, p: Dictionary) -> void:
	g.faith.prayers.erase(p)
	g.faith.missed += 1
	var s := Region.site(g, p.site)
	warm(g, s, -14)
	Sim.say(g, "Nobody answered %s. The incense there has gone out." % s.name, "bad")
	var d := chosen(g)
	if d:
		d.qi *= 0.94
		Person.feel(g, d, "They stopped saying my name", -8, 3)
	if s.faith <= 0:
		s.wing = false
		Sim.say(g, "%s looks to someone else now." % s.name, "bad")

static func daily(g: Dictionary) -> void:
	if g.faith.who >= 0 and chosen(g).is_empty(): g.faith.who = -1
	for s: Dictionary in villages(g):
		if s.owner not in ["", "us"]:
			s.wing = false
			s.faith *= 0.5
			g.faith.prayers = g.faith.prayers.filter(func(p: Dictionary) -> bool: return p.site != s.id)
			Sim.say(g, "The %s has forbidden incense at %s." % [Sects.ALL[s.owner].name, s.name], "bad")
			continue
		warm(g, s, (1.6 if s.owner == "us" else 1.0) * (1.0 - s.faith / 130.0) - (0.8 if g.virtue < -20 else 0.0))
	if g.faith.who < 0: return
	g.faith.incense = minf(200, g.faith.incense + yield_(g))
	var d := chosen(g)
	if villages(g): d.insight = minf(100, d.insight + 0.4)

static func hourly(g: Dictionary) -> void:
	for p: Dictionary in g.faith.prayers.duplicate(): if g.time >= p.until: _missed(g, p)
	var them := villages(g)
	if them.is_empty() or g.time < g.faith.next: return
	g.faith.next = g.time + int(Rng.between(g, 2.4, 4.2) / (0.7 + 0.3 * them.size()) * Data.DAY)
	if g.faith.prayers.size() >= 2: return
	var s: Dictionary = Rng.pick(g, them)
	if g.faith.prayers.any(func(p: Dictionary) -> bool: return p.site == s.id): return
	var k: String = Rng.pick(g, PRAYERS.keys())
	g.faith.n += 1
	g.faith.prayers.append({"id": g.faith.n, "kind": k, "site": s.id, "until": g.time + int(LAST * Data.DAY)})
	Sim.say(g, "Incense from %s. %s" % [s.name, PRAYERS[k].text % s.name], "info")

# --- miracles ---

static func miracle_problem(g: Dictionary, k: String) -> String:
	if g.faith.incense < MIRACLES[k][1]: return "Incense: %d of %d" % [int(g.faith.incense), MIRACLES[k][1]]
	match k:
		"harvest": if not g.rooms.any(func(r: Dictionary) -> bool: return r.done and r.growth >= 0 and r.growth < 1): return "Nothing is growing"
		"heart": if chosen(g).is_empty(): return "Nobody has been chosen"
		"mist": if g.raid_warned or g.raiding: return "They are already on the road"
		"call": if Admission.free_beds(g) < 1: return "No free bed"
	return ""

static func miracle(g: Dictionary, k: String) -> bool:
	if War.on(g) or miracle_problem(g, k): return false
	g.faith.incense -= MIRACLES[k][1]
	g.faith.miracles += 1
	match k:
		"harvest": for r: Dictionary in g.rooms: if r.done and r.growth >= 0: r.growth = 1.0
		"mend":
			for d: Dictionary in g.disciples:
				d.hp = Person.max_hp(d)
				d.downed = false
		"heart":
			var d := chosen(g)
			d.demon = maxf(0, d.demon - 40)
			d.insight = minf(100, d.insight + 15)
		"mist":
			if g.trap == g.next_raid: g.trap += 2 * Data.DAY
			g.next_raid += 2 * Data.DAY
		"call":
			var d := Admission.applicant(g)
			var el := Admission.best_root(d)
			d.roots[el] = maxi(d.roots[el], Rng.i(g, 78, 96))
			Admission.join(g, d)
			d.loyal = 80.0
	Sim.say(g, "A miracle: %s." % MIRACLES[k][0].to_lower(), "good")
	return true
