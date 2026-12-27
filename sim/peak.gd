class_name Peak
## A daughter house on land we hold. It is led from here by letters and carts, and it has a will of its own.

const COST := {"wood": 60, "stone": 60, "spirit": 25}
const MOST := 8  ## people it can shelter
const LEANS := {
	"field": ["Terraces", "2 rice a day for each person there, and herbs"], "vein": ["Mines", "Spirit stones and ore every day"],
	"books": ["Copying house", "Insight for everyone, here and there"], "watch": ["Watchtower", "Two of its fighters come to every attack on us"],
}
const ACTS := {"letter": ["Write to them", "Closeness +8. Once every two days"], "cart": ["Send a cart", "Lose 15 rice, 4 spirit stones. Closeness +16"], "visit": ["Go yourself", "Takes your half day. Closeness +22"]}
const NAMES := ["Little %s", "%s-over-the-Water", "Lower %s", "%s Spur"]

static func here(g: Dictionary) -> Array:
	return g.peak.people if g.peak else []

static func problem(g: Dictionary) -> String:
	if g.peak: return "One daughter house is enough to worry about"
	if g.goal < 18 and not g.endless: return "Win a name in the world first"
	if sites(g).is_empty(): return "We hold no land to build on"
	if g.disciples.size() < 8: return "Needs 8 people at home"
	if heads(g).is_empty(): return "Needs a core disciple or elder to lead it"
	if not Sim.can_afford(g, COST): return "Needs %s" % Sim.cost_text(COST)
	return ""

static func sites(g: Dictionary) -> Array:
	return Region.held(g).filter(func(s: Dictionary) -> bool: return s.threat.is_empty())

static func may_go(d: Dictionary) -> bool:
	return not d.downed and d.job.is_empty() and d.mission < 0 and not d.get("spouse", false)

static func heads(g: Dictionary) -> Array:
	return Person.folk(g).filter(func(d: Dictionary) -> bool: return d.rank >= 2 and may_go(d))

## Raises the house. ids: who goes, the first of them to lead.
static func found(g: Dictionary, site: int, ids: Array, lean: String) -> bool:
	if problem(g) or ids.size() < 2 or ids.size() > 5 or g.disciples.size() - ids.size() < 3: return false
	var s := Region.site(g, site)
	var people := ids.map(func(id: int) -> Dictionary: return Person.find(g, id))
	if s not in sites(g) or people.any(func(d: Dictionary) -> bool: return d.is_empty() or not may_go(d)) or people[0].rank < 2: return false
	Sim.pay(g, COST)
	g.peak = {"site": site, "name": Rng.pick(g, NAMES) % g.sect, "head": people[0].id, "people": [], "lean": lean, "bond": 75.0, "since": g.time, "wrote": -9999, "next": g.time + Rng.i(g, 6, 10) * Data.DAY, "grow": g.time + 8 * Data.DAY}
	for d: Dictionary in people: _go(g, d)
	g.fame += 10
	g.housed = true
	Lives.loyalty(g, people[0], 15, "The master gave me a mountain")
	Sim.say(g, "%s stands at %s. %s has gone to lead it, with %d others." % [g.peak.name, s.name, people[0].name, people.size() - 1], "good")
	return true

static func _go(g: Dictionary, d: Dictionary) -> void:
	g.disciples.erase(d)
	d.task = {}
	d.erase("packing")
	d.despair = 0
	g.peak.people.append(d)
	if g.cup.who == d.id: g.cup.who = -1

static func send(g: Dictionary, d: Dictionary) -> bool:
	if g.peak.is_empty() or g.peak.people.size() >= MOST or not may_go(d) or g.disciples.size() < 4: return false
	_go(g, d)
	Sim.say(g, "%s has moved to %s." % [d.name, g.peak.name], "info")
	return true

static func recall(g: Dictionary, d: Dictionary) -> bool:
	if g.peak.is_empty() or d not in g.peak.people: return false
	g.peak.people.erase(d)
	_back(g, d)
	Sim.say(g, "%s has come back from %s." % [d.name, g.peak.name], "info", d.id)
	if g.peak.people.is_empty():
		Sim.say(g, "%s stands empty. The last one out left a lamp in the window." % g.peak.name, "bad")
		g.peak = {}
	elif g.peak.head == d.id:
		_lead(g)
		g.peak.bond = maxf(0, g.peak.bond - 8)
	return true

static func _back(g: Dictionary, d: Dictionary) -> void:
	d.pos = Vector2(World.center(g))
	d.heard = g.time
	d.roamed = g.time
	d.food = 70.0
	d.rest = 80.0
	d.hp = Person.max_hp(d)
	g.disciples.append(d)

static func _lead(g: Dictionary) -> void:
	g.peak.head = g.peak.people.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if a.rank * 100 + a.stage >= b.rank * 100 + b.stage else b).id

## The place itself was lost: whoever was there walks home.
static func lost(g: Dictionary) -> void:
	for d: Dictionary in g.peak.people:
		_back(g, d)
		d.hp *= 0.5
	Sim.say(g, "%s has fallen. Its people came home on foot, carrying the sign." % g.peak.name, "bad")
	g.peak = {}

static func act_problem(g: Dictionary, what: String) -> String:
	match what:
		"letter": if g.time - g.peak.wrote < 2 * Data.DAY: return "Your last letter is still on the road"
		"cart": if not Sim.can_afford(g, {"rice": 15, "spirit": 4}): return "Needs 15 rice, 4 spirit stones"
		"visit": if g.time - g.me.acted < Data.DAY / 2: return "You have given today away already"
	return ""

static func act(g: Dictionary, what: String) -> bool:
	if g.peak.is_empty() or act_problem(g, what): return false
	match what:
		"letter": g.peak.wrote = g.time
		"cart": Sim.pay(g, {"rice": 15, "spirit": 4})
		"visit":
			g.me.acted = g.time
			for d: Dictionary in g.peak.people: Lives.loyalty(g, d, 4, "The master came to see us")
	g.peak.bond = minf(100, g.peak.bond + {"letter": 8, "cart": 16, "visit": 22}[what])
	return true

static func bond_text(g: Dictionary) -> String:
	var b: float = g.peak.bond
	return "One house with two roofs" if b >= 70 else ("They write when they need something" if b >= 40 else ("They have stopped asking permission" if b >= 22 else "They are choosing a name of their own"))

static func yields(g: Dictionary) -> Dictionary:
	var n: int = here(g).size()
	match g.peak.get("lean", ""):
		"field": return {"rice": n * 2, "herbs": ceili(n / 2.0)}
		"vein": return {"spirit": ceili(n * 0.4), "ore": ceili(n / 2.0)}
	return {}

static func daily(g: Dictionary) -> void:
	if g.peak.is_empty(): return
	var p: Dictionary = g.peak
	var s := Region.site(g, p.site)
	if s.owner != "us":
		lost(g)
		return
	p.bond = maxf(0, p.bond - 1.3)
	if not p.people.any(func(d: Dictionary) -> bool: return d.id == p.head): _lead(g)
	var out := yields(g)
	for res: String in out:
		if res == "spirit": Market.earn(g, p.name, out[res])
		else: g.stock[res] += out[res]
	for d: Dictionary in p.people:
		d.heard = g.time
		d.hp = Person.max_hp(d)
		d.moodlets = d.moodlets.filter(func(m: Dictionary) -> bool: return m.until > g.time)
		d.loyal = move_toward(d.loyal, clampf(30 + p.bond * 0.6, 10, 90), 1.0)
		d.demon = maxf(0, d.demon - 1)
		Cultivation.gain(g, d, 16)
	if p.lean == "books": for d: Dictionary in Person.everyone(g): d.insight = minf(100, d.insight + 0.8)
	if g.time >= p.grow and p.people.size() < MOST:
		p.grow = g.time + Rng.i(g, 9, 15) * Data.DAY
		var d := Admission.applicant(g)
		p.people.append(d)
		Sim.say(g, "%s has taken in someone new: %s." % [p.name, d.name], "good")
	if g.time < p.next or Saga._busy(g): return
	p.next = g.time + Rng.i(g, 7, 12) * Data.DAY
	Tales.begin(g, ["peaksplit"] if p.bond < 22 else ["peakasks", "peakproud", "peakquarrel", "peakwell", "peakguest", "peakharvest", "peakghost", "peakcook", "peaksuitor"].filter(func(x: String) -> bool: return not g.peak.get("said", []).has(x)), {"who": p.head, "sect": Sects.weakest(g)})
	# Six letters pass before one comes round again.
	p.said = (p.get("said", []) + [g.last_event]).slice(-6)

## They take their own name, and a place among the five.
static func part(g: Dictionary, kindly: bool) -> void:
	var p: Dictionary = g.peak
	var head := Person.any(g, p.head)
	var id := Sects.weakest(g)
	var was: String = Sects.ALL[id].name
	Region.site(g, p.site).owner = ""
	for d: Dictionary in p.people.duplicate(): Person.remove(g, d, false)
	g.peak = {}
	Sects.fall(g, id, "", head)
	g.sects[id].rel = 60.0 if kindly else -45.0
	g.sects[id].grudge = 0.0 if kindly else 20.0
	Sim.say(g, "%s has cut the knot. Its people walked to the empty halls of the %s and raised a banner of their own there: the %s, under %s." % [p.name, was, Sects.ALL[id].name, head.name], "good" if kindly else "bad")
