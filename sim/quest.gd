class_name Quest
## The sect's undertaking 宏愿: something the master says aloud before everyone, with a day by which it will be done.
## Three are on the table at any time. It gives the days between two great goals a direction of our own choosing.

const OPEN := 8  ## the goal from which there is somebody to say it to
const DAYS := 10
## how many, and what it says. `n` is how many the first time; it grows by `more` for every one we have kept.
const KINDS := {
	"raids": {"n": 1, "more": 0.2, "most": 2, "name": "Hold the pass", "text": "Beat back %d attack%s"},
	"trips": {"n": 2, "more": 0.5, "most": 5, "name": "See the world", "text": "Bring %d parties home"},
	"craft": {"n": 3, "more": 0.7, "most": 8, "name": "Fill the racks", "text": "Make %d weapons, robes or charms"},
	"tasks": {"n": 2, "more": 0.5, "most": 6, "name": "Keep our word", "text": "See %d missions finished"},
	"people": {"n": 1, "more": 0.2, "most": 3, "name": "Open the gate", "text": "Have %d more of us than today"},
	"rise": {"n": 2, "more": 0.4, "most": 5, "name": "Climb", "text": "Rise %d stages in cultivation between us"},
	"brew": {"n": 4, "more": 1.0, "most": 14, "name": "Keep the fire lit", "text": "Refine %d pills"},
	"land": {"n": 1, "more": 0.0, "most": 1, "name": "Plant a banner", "text": "Hold %d more place%s beyond the valley"},
	"answer": {"n": 2, "more": 0.4, "most": 5, "name": "Hear them", "text": "Answer %d prayers"},
	"casts": {"n": 5, "more": 1.0, "most": 14, "name": "Show what we can do", "text": "Cast %d spells"},
	"insight": {"n": 40, "more": 10.0, "most": 120, "name": "Study until the lamps go out", "text": "Gain %d insight between us"},
}
const GIFTS := {
	"stones": "Spirit stones: %d", "wisdom": "Everyone's insight +%d", "heart": "Everyone's loyalty +%d, and fame +8", "herbs": "%d herbs, and two rare ones", "pages": "Torn pages of a lost law: %d", "tools": "%d ore and hides, and a lump of star iron",
}

static func fresh(g: Dictionary) -> void:
	if not g.has("quest"): g.quest = {"offers": [], "now": {}, "next": g.time + Data.DAY, "done": 0, "missed": 0}
	if not g.has("casts"): g.casts = 0

static func open(g: Dictionary) -> bool:
	return g.goal >= OPEN

static func count(g: Dictionary, k: String) -> float:
	match k:
		"raids": return g.raids
		"trips": return g.region.done
		"craft": return g.crafted
		"tasks": return g.tasks_done
		"people": return Person.everyone(g).size()
		"rise": return Person.everyone(g).reduce(func(v: int, d: Dictionary) -> int: return v + d.stage, 0)
		"brew": return Person.everyone(g).reduce(func(v: int, d: Dictionary) -> int: return v + d.brewed, 0)
		"land": return Region.held(g).size()
		"answer": return g.faith.answered
		"casts": return g.casts
		"insight": return Person.everyone(g).reduce(func(v: float, d: Dictionary) -> float: return v + d.insight, 0.0)
	return 0

static func _can(g: Dictionary, k: String) -> bool:
	match k:
		"raids": return g.next_raid - g.time < 8 * Data.DAY
		"craft": return Halls.has_room(g, "forge") or Halls.has_room(g, "loom")
		"brew": return Halls.has_room(g, "alchemy")
		"people": return Admission.free_beds(g) > 0
		"land": return g.region.sites.any(func(s: Dictionary) -> bool: return Region.LAND.has(s.kind) and s.owner == "" and s.visits > 0) and Region.held(g).size() < 1 + Person.everyone(g).size() / 3
		"answer": return not Faith.villages(g).is_empty()
		"casts": return g.disciples.filter(func(d: Dictionary) -> bool: return not d.spells.is_empty()).size() >= 1
	return true

static func _offer(g: Dictionary) -> void:
	var last: String = g.quest.get("last", "")
	var kinds: Array = KINDS.keys().filter(func(k: String) -> bool: return k != last and _can(g, k))
	var gifts: Array = GIFTS.keys()
	g.quest.offers = []
	for i in 3:
		if kinds.is_empty(): break
		var k: String = Rng.pick(g, kinds)
		var gift: String = Rng.pick(g, gifts)
		kinds.erase(k)
		gifts.erase(gift)
		g.quest.offers.append({"kind": k, "n": mini(KINDS[k].most, int(KINDS[k].n + KINDS[k].more * g.quest.done)), "gift": gift})

static func worth(g: Dictionary, gift: String) -> int:
	var k: int = mini(10, g.quest.done)
	return {"stones": 14 + 4 * k, "wisdom": 8 + k, "heart": 5 + k / 2, "herbs": 12 + 3 * k, "pages": 1 + k / 4, "tools": 6 + 2 * k}[gift]

static func gift_text(g: Dictionary, x: Dictionary) -> String:
	return GIFTS[x.gift] % worth(g, x.gift)

static func text(x: Dictionary) -> String:
	var s: String = KINDS[x.kind].text
	return s % [x.n, "" if x.n == 1 else "s"] if s.count("%") == 2 else s % x.n

static func done(g: Dictionary) -> int:
	var x: Dictionary = g.quest.now
	return clampi(int(count(g, x.kind) - x.base + 0.001), 0, x.n) if x else 0

static func days_left(g: Dictionary) -> int:
	return maxi(0, ceili((g.quest.now.until - g.time) / float(Data.DAY))) if g.quest.now else 0

static func swear(g: Dictionary, i: int) -> bool:
	if g.quest.now or i < 0 or i >= g.quest.offers.size(): return false
	var x: Dictionary = g.quest.offers[i]
	g.quest.now = {"kind": x.kind, "n": x.n, "gift": x.gift, "base": count(g, x.kind), "until": g.time + DAYS * Data.DAY}
	g.quest.offers = []
	g.quest.last = x.kind
	Sim.say(g, "You said it aloud, before everyone: %s, within %d days." % [KINDS[x.kind].name.to_lower(), DAYS], "good")
	return true

static func hourly(g: Dictionary) -> void:
	var q: Dictionary = g.quest
	if q.now:
		if done(g) >= q.now.n: _kept(g)
		elif g.time >= q.now.until:
			Sim.say(g, "The day has come, and it is not done: %s." % KINDS[q.now.kind].name.to_lower(), "bad")
			for d: Dictionary in g.disciples: Person.feel(g, d, "We said we would, and did not", -5, 3)
			q.missed += 1
			q.now = {}
			q.next = g.time + 2 * Data.DAY
	elif q.offers.is_empty() and open(g) and g.time >= q.next: _offer(g)

static func _kept(g: Dictionary) -> void:
	var x: Dictionary = g.quest.now
	var n := worth(g, x.gift)
	match x.gift:
		"stones": Market.earn(g, "Gifts", n)
		"wisdom": for d: Dictionary in Person.everyone(g): d.insight = minf(100, d.insight + n)
		"heart":
			for d: Dictionary in Person.everyone(g): Lives.loyalty(g, d, n, "We did what we said")
			g.fame += 8
		"herbs":
			g.stock.herbs += n
			for i in 2: Furnace.gather(g, 0.7)
		"pages": Laws.page(g, n)
		"tools":
			g.stock.ore += n
			g.stock.hide += n
			g.star += 1
	for d: Dictionary in g.disciples: Person.feel(g, d, "We did what we said", 7, 3)
	g.fame += 3
	Sim.say(g, "It is done, as we said it would be: %s. %s." % [KINDS[x.kind].name.to_lower(), gift_text(g, x)], "good")
	g.quest.done += 1
	g.quest.now = {}
	g.quest.next = g.time + Data.DAY
