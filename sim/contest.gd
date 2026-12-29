class_name Contest
## The small contest 小比: every ten days the outer court shows what it has learned, for a place in the inner one. They
## fight, craft or debate until two are left. Somebody wins, somebody does not forget it.
## g.life.contest: {day, by, who, last, state, a, b, word, bet, on}

const EVERY := 10
const AT := 7  ## the day of the ten
const NOTICE := 2
const FEW := 5
const FINAL := 10  ## the hour when two are left
const OVER := 16
const RINGS := {
	"fight": {"name": "The blade", "han": "比武", "text": "Practice swords, one bout after another."},
	"craft": {"name": "The hand", "han": "比艺", "text": "The same lump of ore and the same three herbs for everybody."},
	"debate": {"name": "The word", "han": "论道", "text": "One question, two cushions, and a very patient elder."},
}
const PRIZE := [0, 5, 12]
const BET := 4

static func open(g: Dictionary) -> bool: return Halls.open(g) and entrants(g).size() >= FEW

static func today(g: Dictionary) -> int: return int(g.time / Data.DAY)

static func days_left(g: Dictionary) -> int: return posmod(AT - today(g) % EVERY, EVERY)

## The outer court, and the youngest of the inner one when it is small.
static func entrants(g: Dictionary) -> Array:
	var all: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return not d.downed and d.ill.is_empty() and not d.has("penance") and not Golden.hidden(d))
	var out: Array = all.filter(func(d: Dictionary) -> bool: return d.rank == 0)
	return out if out.size() >= FEW else out + all.filter(func(d: Dictionary) -> bool: return d.rank == 1 and d.stage <= 2)

static func skill(d: Dictionary, by: String) -> float:
	match by:
		"fight": return Person.might(d)
		"craft": return 6 + maxf(maxf(d.skills.craft, d.skills.alchemy), maxf(d.skills.build, d.skills.cook)) * 1.6 + Stats.of(d, "sense") * 0.5
	return 6 + d.skills.talk * 0.9 + d.skills.lore * 0.9 + d.insight * 0.08 + Stats.of(d, "wit") * 0.5

static func odds(g: Dictionary) -> int:
	var c: Dictionary = g.life.contest
	var a := skill(Person.any(g, c.a), c.by) * (1.15 if c.word == c.a else 1.0)
	var b := skill(Person.any(g, c.b), c.by) * (1.15 if c.word == c.b else 1.0)
	return clampi(roundi(50 + (a - b) / maxf(1.0, a + b) * 220), 8, 92)

static func now(g: Dictionary) -> bool: return g.life.contest.get("state", "") == "final"

static func daily(g: Dictionary) -> void:
	var c: Dictionary = g.life.contest
	if c.is_empty() and open(g) and not War.on(g) and days_left(g) <= NOTICE and days_left(g) > 0:
		g.life.contest = {"day": today(g) + days_left(g), "by": RINGS.keys()[g.life.bouts % 3], "state": "called", "a": -1, "b": -1, "word": -1, "bet": -1, "prize": 1, "who": []}
		Sim.say(g, "In %d days the outer court holds its small contest. This time it is decided by this: %s." % [days_left(g), RINGS[g.life.contest.by].name.to_lower()], "info")
	elif c and today(g) > c.day: g.life.contest = {}

static func hourly(g: Dictionary) -> void:
	var c: Dictionary = g.life.contest
	if c.is_empty() or today(g) != c.day or g.enemies or War.on(g): return
	var h := int(Brain.hour(g))
	if c.state == "called" and h >= FINAL: _rounds(g, c)
	elif c.state == "final" and h >= OVER: finish(g)

## Everything up to the last two is over quickly.
static func _rounds(g: Dictionary, c: Dictionary) -> void:
	var left := entrants(g)
	if left.size() < 2:
		g.life.contest = {}
		return
	c.who = left.map(func(d: Dictionary) -> int: return d.id)
	while left.size() > 2:
		# The best of the day meet last: seeds by skill, and a good deal of luck in every bout.
		left.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return skill(x, c.by) > skill(y, c.by))
		var on := []
		var n: int = left.size()
		var out := mini(n / 2, n - 2)
		for i in out:
			var x: Dictionary = left[i]
			var y: Dictionary = left[n - 1 - i]
			on.append(x if skill(x, c.by) * Rng.between(g.life, 0.7, 1.3) >= skill(y, c.by) * Rng.between(g.life, 0.7, 1.3) else y)
		for i in range(out, n - out): on.append(left[i])
		left = on
	c.a = left[0].id
	c.b = left[1].id
	c.state = "final"
	for d: Dictionary in Person.folk(g): Person.feel(g, d, "Everybody was at the contest", 3, 1)
	Sim.say(g, "The small contest is down to two: %s and %s. The last bout is this afternoon." % [left[0].name, left[1].name], "info", c.a)

## In the last two hours of it, a good part of the sect stands around the ring.
static func calls(g: Dictionary, d: Dictionary) -> bool:
	if not now(g) or today(g) != g.life.contest.day or Brain.hour(g) < OVER - 2 or Myself.is_me(d) or d.has("penance") or d.ill: return false
	return d.id in [g.life.contest.a, g.life.contest.b] or int(d.id) % 3 == 0

static func ground(g: Dictionary) -> Vector2i:
	for r: Dictionary in g.rooms: if r.type == "yard" and r.done: return Vector2i(r.x + 1, r.y + 1)
	return Bazaar.ground(g)

static func go(g: Dictionary, d: Dictionary) -> void:
	var c: Dictionary = g.life.contest
	var p := ground(g)
	if d.id != c.a and d.id != c.b:
		var to := p + Vector2i((Vector2.from_angle(int(d.id) * 0.7) * (3.0 + int(d.id) % 2)).round())
		if World.reachable(g, to.x, to.y): p = to
	elif d.id == c.b: p.x += 1
	Brain._start(g, d, "arena", p, maxf(4, OVER * Data.HOUR - int(g.time) % Data.DAY))
	d.why = "everybody is there"

## A word in private before the last bout. Everybody will know.
static func whisper(g: Dictionary, id: int) -> bool:
	if not now(g) or g.life.contest.word >= 0: return false
	g.life.contest.word = id
	var d := Person.any(g, id)
	Lives.loyalty(g, d, 4, "The master believed in me")
	Person.feel(g, d, "The master believes in me", 8, 2)
	return true

static func bet(g: Dictionary, id: int) -> bool:
	if not now(g) or g.life.contest.bet >= 0 or g.stock.spirit < BET: return false
	Market.spend(g, "Wagers", BET)
	g.life.contest.bet = id
	return true

static func pays(g: Dictionary, id: int) -> int:
	var o: int = odds(g) if id == g.life.contest.a else 100 - odds(g)
	return maxi(BET + 1, roundi(BET * 92.0 / o))

static func finish(g: Dictionary) -> void:
	var c: Dictionary = g.life.contest
	var a := Person.any(g, c.a)
	var b := Person.any(g, c.b)
	g.life.contest = {}
	if a.is_empty() or b.is_empty(): return
	g.life.contest = c
	var won := Rng.chance(g.life, odds(g) / 100.0)
	var top := a if won else b
	var low := b if won else a
	var back := pays(g, top.id) if c.bet == top.id else 0
	g.life.contest = {}
	g.life.bouts += 1
	g.life.last = {"top": top.name, "low": low.name, "by": c.by, "day": today(g), "n": c.who.size()}
	var gift := mini(PRIZE[c.prize], int(g.stock.spirit))
	if gift: Market.spend(g, "Prizes", gift)
	top.purse += gift
	Titles.did(top, "contest")
	top.insight = minf(100, top.insight + 10)
	Person.feel(g, top, "Won the small contest", 14, 5)
	Mind.remember(g, top, "pride", "I won the small contest", 7)
	Lives.loyalty(g, top, 4, "I showed them what I can do")
	Sim.say(g, ("%s won the small contest against %s, and %d spirit stones." % [top.name, low.name, gift]) if gift else "%s won the small contest against %s." % [top.name, low.name], "good", top.id)
	if back:
		Market.earn(g, "Wagers", back)
		Sim.say(g, "The wager came in: %d spirit stones." % back, "good")
	if top.rank == 0 and Lives.may_rise(g, top): Lives.promote(g, top)
	elif top.rank == 0: top.placed_for = true  # the place is kept until they have begun to cultivate
	if c.word == top.id:
		Lives.loyalty(g, low, -6, "The master had chosen before we began")
		for d: Dictionary in Person.folk(g): if d.id not in [top.id, low.id]: d.loyal = maxf(0, d.loyal - 0.7)
	# Most shake hands. Some do not.
	var sore: float = 0.2 + (0.4 if low.traits.has("proud") else 0.0) + (0.2 if c.word == top.id else 0.0) - (0.2 if low.traits.has("serene") else 0.0) - low.bonds.get(top.id, 0.0) * 0.004
	if Rng.chance(g.life, sore):
		Person.change_bond(g, low, top, -24)
		Mind.remember(g, low, "slight", "%s took my place in front of everyone" % Lives.short(top), -8, top.id)
		Sim.say(g, "%s left the yard without a bow, and has not forgotten it." % low.name, "bad", low.id)
	else:
		Person.change_bond(g, low, top, 8)
		low.insight = minf(100, low.insight + 5)
		Mind.remember(g, low, "spar", "%s beat me, and helped me up" % Lives.short(top), 3, top.id)

## A place that was won waits for whoever won it.
static func turns(g: Dictionary, d: Dictionary) -> void:
	if d.get("placed_for", false) and Lives.may_rise(g, d):
		d.erase("placed_for")
		if d.rank == 0: Lives.promote(g, d)
