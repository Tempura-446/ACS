class_name Heads
## Those who lead 堂主: every hall can be told what matters and given a purse, and whoever leads it does it in their own
## manner, well or badly. Elders also want things for themselves, and two of them may want the same chair.
## g.life.heads[hall]: {aim, pay, till, boost, until, report}. g.life.aims[id]: {kind, what, from, since}.

const AIMS := {
	"": {"name": "As they see fit", "text": "They lead in their own manner."},
	"goods": {"name": "More of everything", "text": "Work goes 10% faster. People tire of it."},
	"skill": {"name": "Better hands", "text": "Work goes 5% slower, and everyone learns their craft faster."},
	"peace": {"name": "A quiet house", "text": "Work goes 5% slower. People grow closer and are in better spirits."},
}
## How somebody leads: [name, what they make of a hall, how they spend its purse].
const MANNERS := {
	"strict": ["Strict", "Work 6% faster, spirits lower", "Better tools, to the last coin"],
	"kind": ["Kind", "Spirits higher, work 2% slower", "Tea, cakes and new blankets"],
	"bold": ["Bold", "Everyone learns faster", "Teachers, books and bets on the young"],
	"easy": ["Easy-going", "Nothing changes much", "Half of it, and the rest is forgotten in a drawer"],
	"greedy": ["Light-fingered", "Work 3% slower", "Some of it, and nobody knows about the rest"],
}
const WISHES := {
	"hall": "Raise the hall by a level",
	"pupil": "See a pupil of theirs reach the inner court",
	"chest": "Put thirty spirit stones aside for the old days",
	"rise": "Take one more step on the Way",
	"chair": "Lead the hall themselves",
}
const PAY := [0, 3, 6, 10]
const LONG := 20  ## days before somebody wants something else
const QUARREL := 5  ## days two people wait to hear who gets the chair

static func fresh(g: Dictionary) -> void:
	for h: String in Halls.HALLS: if not g.life.heads.has(h): g.life.heads[h] = {"aim": "", "pay": 0, "till": 0.0, "boost": 0.0, "until": 0, "report": "", "want": -1, "asked": 0, "missing": 0}

static func manner(d: Dictionary) -> String:
	var t := Mind.temper(d)
	if Bazaar.crook(d) > 0.3: return "greedy"
	var v := {"strict": t.driven + (0.2 if d.traits.has("diligent") else 0.0) + (0.15 if d.traits.has("proud") else 0.0), "kind": t.social + (0.3 if d.traits.has("warm") else 0.0), "bold": t.brave + (0.2 if d.traits.has("reckless") else 0.0), "easy": 0.45 + (0.2 if d.traits.has("dreamer") else 0.0) + (0.2 if d.traits.has("serene") else 0.0)}
	return v.keys().reduce(func(a: String, b: String) -> String: return a if v[a] >= v[b] else b)

# --- the day ---

static func daily(g: Dictionary) -> void:
	for d: Dictionary in g.disciples: d.crew = Circles.pace(g, d)
	if not Halls.open(g) or War.on(g): return
	for h: String in Halls.HALLS: _day(g, h)
	if int(g.time / Data.DAY) % Data.SEASON_DAYS == 0: for h: String in Halls.HALLS: _payday(g, h)
	_wishes(g)

static func _day(g: Dictionary, h: String) -> void:
	var by := Elders.leader(g, h)
	var x: Dictionary = g.life.heads[h]
	var folk: Array = Halls.members(g, h).filter(func(d: Dictionary) -> bool: return g.disciples.has(d))
	if by.is_empty() or folk.size() < 2: return
	var m := manner(by)
	var work: float = {"strict": 0.06, "kind": -0.02, "greedy": -0.03}.get(m, 0.0) + {"goods": 0.10, "skill": -0.05, "peace": -0.05}.get(x.aim, 0.0) + (x.boost if g.time < x.until else 0.0)
	var mood: int = {"strict": -3, "kind": 4}.get(m, 0) + {"goods": -4, "peace": 4}.get(x.aim, 0)
	var learn: float = (0.25 if m == "bold" else 0.0) + (0.5 if x.aim == "skill" else 0.0)
	for d: Dictionary in folk:
		d.crew += work
		if mood: Person.feel(g, d, "How our hall is led", mood, 1.4)
		if learn and Halls.turn(d): Person.learn(d, Halls.JOBS[Halls.turn(d).id].skill, learn)
	if x.aim == "peace":
		for _i in 3:
			var a: Dictionary = Rng.pick(g.life, folk)
			var b: Dictionary = Rng.pick(g.life, folk)
			if a.id != b.id: Person.change_bond(g, a, b, 2)

## The purse is filled, spent, and accounted for. Mostly.
static func _payday(g: Dictionary, h: String) -> void:
	var x: Dictionary = g.life.heads[h]
	var by := Elders.leader(g, h)
	var folk: Array = Halls.members(g, h)
	if by.is_empty() or folk.is_empty() or not g.disciples.has(by): return
	var got := mini(x.pay, int(g.stock.spirit))
	if got: Market.spend(g, "Purses of the halls", got)
	x.till += got
	x.missing = 0
	if x.till < 1:
		x.report = "No purse, and nothing to report."
		return
	var m := manner(by)
	var all: float = x.till
	var spent := all
	if m == "easy": spent = ceilf(all * 0.5)
	elif m == "greedy":
		x.missing = maxi(1, roundi(all * 0.4))
		by.purse += x.missing
		spent = all - x.missing
	x.till = all - spent - x.missing
	var each := spent / maxf(3.0, folk.size())
	match m:
		"kind", "easy":
			for d: Dictionary in folk: Person.feel(g, d, "Our hall looks after us", clampi(3 + roundi(each * 6), 3, 11), 4)
			x.report = "%d spent on tea, cakes and blankets." % int(spent)
		"bold":
			for d: Dictionary in folk:
				d.insight = minf(100, d.insight + clampf(each * 6, 1, 8))
				if d.hall and d.hall == h: Person.learn(d, {"works": "build", "hearth": "farm", "cauldron": "alchemy", "anvil": "craft", "blade": "combat", "scripture": "lore", "road": "talk"}[h], clampf(each * 2, 0.4, 2.5))
			x.report = "%d spent on teachers and books." % int(spent)
		_:
			x.boost = clampf(each * 0.12, 0.02, 0.12)
			x.until = g.time + 5 * Data.DAY
			x.report = "%d spent on better tools: work goes %d%% faster until payday." % [int(spent), roundi(x.boost * 100)]
	if x.missing:
		# Good order finds it out more often than not.
		var seen := 0.35 + (0.3 if Justice.open(g) else 0.0) + (0.2 if Steward.aide(g) else 0.0)
		if Rng.chance(g.life, seen):
			x.report += " %d cannot be accounted for." % x.missing
			Sim.say(g, "The books of the %s do not add up: %d spirit stones cannot be accounted for. %s says it was the mice." % [Halls.HALLS[h].name, x.missing, by.name], "bad", by.id)
			if Justice.open(g): Justice.bring(g, "purse", by.id, -1, x.missing)
		else: x.missing = 0

# --- what they want for themselves ---

static func wish_text(g: Dictionary, d: Dictionary) -> String:
	var w: Dictionary = g.life.aims.get(d.id, {})
	return WISHES[w.kind] if w else ""

static func part(g: Dictionary, d: Dictionary) -> float:
	var w: Dictionary = g.life.aims.get(d.id, {})
	if w.is_empty(): return 0.0
	match w.kind:
		"hall":
			var lv := Halls.level(g, w.what)
			if lv > w.from: return 1.0
			var lo: float = Halls.LEVEL_AT[lv]
			return clampf((g.halls[w.what].done - lo) / (Halls.LEVEL_AT[lv + 1] - lo), 0, 1) if lv + 1 < Halls.LEVEL_AT.size() else 1.0
		"pupil":
			var o := Person.any(g, w.what)
			return 0.0 if o.is_empty() else (1.0 if o.rank > w.from else minf(0.95, (o.stage + o.qi / Cultivation.need(o)) / maxf(1.0, Data.RANK_STAGE[mini(3, w.from + 1)])))
		"chest": return d.purse / 30.0
		"rise": return 1.0 if d.stage > w.from else d.qi / Cultivation.need(d)
		"chair": return 1.0 if g.halls[w.what].head == d.id else 0.0
	return 0.0

static func _wishes(g: Dictionary) -> void:
	for id: int in g.life.aims.keys():
		var d := Person.any(g, id)
		if d.is_empty() or d.rank < 3: g.life.aims.erase(id)
	for d: Dictionary in Person.folk(g):
		if d.rank < 3: continue
		var w: Dictionary = g.life.aims.get(d.id, {})
		if w.is_empty():
			if Rng.chance(g.life, 0.5): _wish(g, d)
			continue
		if part(g, d) >= 1:
			g.life.aims.erase(d.id)
			Lives.loyalty(g, d, 5, "I have what I wanted here")
			Person.feel(g, d, "I have what I wanted", 10, 5)
			d.insight = minf(100, d.insight + 10)
			if w.kind == "hall": for o: Dictionary in Halls.members(g, w.what): Person.feel(g, o, "Our hall has made a name", 5, 3)
			Sim.say(g, "Elder %s has done what they set out to do: %s." % [d.name, WISHES[w.kind].to_lower()], "good", d.id)
		elif g.time - w.since > LONG * Data.DAY:
			g.life.aims.erase(d.id)
			Person.feel(g, d, "It came to nothing", -5, 3)
	_chairs(g)

static func _wish(g: Dictionary, d: Dictionary) -> void:
	var t := Mind.temper(d)
	var some := {"chest": 0.4 + Bazaar.crook(d) * 2 if d.purse < 24 else 0.0, "rise": 0.8 + t.driven if Cultivation.grows(g, d) and not Cultivation.is_full(d) else 0.0}
	if d.hall:
		if Elders.leader(g, d.hall).get("id", -1) == d.id: some.hall = 1.2 + t.driven if Halls.level(g, d.hall) + 1 < Halls.LEVEL_AT.size() else 0.0
		elif Halls.head_problem(g, d.hall, d) == "": some.chair = 0.6 + t.driven + (0.6 if d.traits.has("proud") else 0.0)
	var young: Array = Person.folk(g).filter(func(o: Dictionary) -> bool: return o.master == d.id and o.rank < 1)
	if young: some.pupil = 1.4 + t.social
	var k: String = some.keys()[Rng.weighted(g.life, some.values())]
	if some[k] <= 0: return
	var what: Variant = d.hall if k in ["hall", "chair"] else (young[0].id if k == "pupil" else 0)
	g.life.aims[d.id] = {"kind": k, "what": what, "from": Halls.level(g, d.hall) if k == "hall" else (young[0].rank if k == "pupil" else d.stage), "since": g.time}

## Two for one chair: whoever leads the hall, and an elder who would rather do it themselves.
static func rivals(g: Dictionary, h: String) -> Array:
	var x: Dictionary = g.life.heads[h]
	var a := Elders.leader(g, h)
	var b := Person.any(g, x.want)
	return [a, b] if a and b and a.id != b.id and b.hall == h and x.asked else []

static func _chairs(g: Dictionary) -> void:
	for h: String in Halls.HALLS:
		var x: Dictionary = g.life.heads[h]
		if x.want >= 0:
			var two := rivals(g, h)
			if two.is_empty(): x.merge({"want": -1, "asked": 0}, true)
			elif g.time - x.asked > QUARREL * Data.DAY:
				x.merge({"want": -1, "asked": 0}, true)
				g.life.aims.erase(two[1].id)
				Person.change_bond(g, two[0], two[1], -20)
				for d: Dictionary in two: Lives.loyalty(g, d, -4, "Nobody would say who leads this hall")
				Sim.say(g, "Nobody decided who leads the %s, so %s and %s decided not to speak to each other." % [Halls.HALLS[h].name, two[0].name, two[1].name], "bad", two[1].id)
			continue
		for id: int in g.life.aims:
			var w: Dictionary = g.life.aims[id]
			var d := Person.find(g, id)
			if w.kind != "chair" or w.what != h or d.is_empty() or g.time - w.since < 2 * Data.DAY: continue
			x.want = id
			x.asked = g.time
			if rivals(g, h): Sim.say(g, "%s would like to lead the %s, and has said so in front of %s." % [d.name, Halls.HALLS[h].name, Elders.leader(g, h).name], "info", id)
			break

## The master says who it is.
static func seat(g: Dictionary, h: String, id: int) -> bool:
	var two := rivals(g, h)
	if two.is_empty() or not two.any(func(d: Dictionary) -> bool: return d.id == id): return false
	var d: Dictionary = two[0] if two[0].id == id else two[1]
	var o: Dictionary = two[1] if two[0].id == id else two[0]
	g.life.heads[h].merge({"want": -1, "asked": 0}, true)
	g.life.aims.erase(two[1].id)
	if g.halls[h].head != d.id:
		if Halls.head_problem(g, h, d) == "": Halls.set_head(g, h, d)
		else: Lives.loyalty(g, d, 4, "The master stood by me")
	Lives.loyalty(g, o, -6, "The master chose somebody else")
	Person.change_bond(g, d, o, -10)
	return true
