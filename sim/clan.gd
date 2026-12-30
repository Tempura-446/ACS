class_name Clan
## Families and generations 家族传承. A family begins with the first child of two people. It has a name, a head, old blood that
## grows stronger or thinner from one generation to the next, an art it teaches its own, a thing it hands down, wishes, and
## opinions about the other families. Children are brought up here, not only waited for.
##
## g.clans: {list {id: family}, n (the last number given), rift {"a|b": 0 to 100}, next (the next matter), kid (when we were last asked
## about a child), met {person: when somebody was last introduced to them}, rng}
## A family: id, name, same (how many of the name there were already: they are told apart by where they live), since, first (those it began with), head, standing, content,
## art {bent, xp, open}, relic (number of the thing it hands down), wish, next, rite, great, log [[t, text]], end
## A person: clan (-1 for none), blood {k, v}. A child besides: way, did [what it has lived through], tutor (who teaches it).

const SULK := 25.0
const WAIT := 7  ## days a wish is left open
const RITE := {"rice": 10, "herbs": 4, "spirit": 3}
const RITES := 10  ## days between two rites
const GIFTS := {"sword": {"ore": 5}, "shield": {"hide": 6}, "pill": {"herbs": 8}, "forge": {"ore": 5}, "heal": {"herbs": 8}, "field": {"wood": 20}, "book": {"spirit": 5}, "voice": {"rice": 15}, "": {"rice": 15}}
const GREAT := 0.35  ## a family that is this much of the sect makes the others uneasy
const ASKS := [1, 4, 8, 13]  ## ages at which something happens that matters
const REST := 3  ## days between two introductions of the same person
const XP := 14.0  ## what the first level of a family art takes. Every further one takes as much more

static func fresh(g: Dictionary) -> void:
	if g.has("clans"): return
	g.clans = {"rng": hash(int(g.seed) * 101 + 2707) & 0xffffffff, "list": {}, "n": 0, "rift": {}, "next": g.time + 3 * Data.DAY, "kid": -99999, "met": {}}
	# Parents and children of an older save are families already.
	for c: Dictionary in Person.everyone(g) + g.children:
		if c.get("clan", -1) >= 0: continue
		var up: Array = c.parents.map(func(id: int) -> Dictionary: return Person.any(g, id)).filter(func(d: Dictionary) -> bool: return not d.is_empty())
		if c.get("mine", false) and Myself.of(g): up.append(Myself.of(g))
		if up: settle(g, c, up[0], up[1] if up.size() > 1 else {}, true)
	for c: Dictionary in g.clans.list.values(): c.wish = {}

static func _ours(g: Dictionary, what: Callable) -> void:
	var keep: int = g.rng
	g.rng = g.clans.rng
	what.call()
	g.clans.rng = g.rng
	g.rng = keep

# --- who belongs together ---

static func on(g: Dictionary) -> bool: return g.has("clans") and not g.clans.list.is_empty()

static func at(g: Dictionary, id: int) -> Dictionary: return g.clans.list.get(id, {}) if g.has("clans") else {}

static func of(g: Dictionary, d: Dictionary) -> Dictionary: return at(g, d.get("clan", -1))

static func called(c: Dictionary) -> String: return ClanLore.SAME[c.get("same", 0)] % c.name

## The same in the middle of a sentence.
static func _the(c: Dictionary) -> String: return "the" + called(c).substr(3)

static func members(g: Dictionary, id: int) -> Array:
	return Person.everyone(g).filter(func(d: Dictionary) -> bool: return d.get("clan", -1) == id)

static func young(g: Dictionary, id: int) -> Array:
	return g.children.filter(func(d: Dictionary) -> bool: return d.get("clan", -1) == id)

## Those with somebody left, the highest first.
static func alive(g: Dictionary) -> Array:
	if not on(g): return []
	var out: Array = g.clans.list.values().filter(func(c: Dictionary) -> bool: return not c.end)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.standing > b.standing if a.standing != b.standing else a.id < b.id)
	return out

static func head(g: Dictionary, c: Dictionary) -> Dictionary: return Person.any(g, c.head)

static func gens(g: Dictionary, c: Dictionary) -> int:
	return (members(g, c.id) + young(g, c.id)).reduce(func(n: int, d: Dictionary) -> int: return maxi(n, d.get("born_as", 1)), 1)

static func grade(c: Dictionary) -> int:
	var n := 0
	for i in ClanLore.STANDING.size(): if c.standing >= ClanLore.STANDING[i][0]: n = i
	return n

static func rank_name(c: Dictionary) -> String: return ClanLore.STANDING[grade(c)][1]

static func share(g: Dictionary, c: Dictionary) -> float:
	return members(g, c.id).size() / maxf(1.0, Person.everyone(g).size())

static func content_text(v: float) -> String:
	return "They would open their last jar for you" if v >= 80 else ("They speak well of you at their own table" if v >= 55 else ("They bow, and say nothing" if v >= SULK else "They close the door when you walk by"))

static func note(g: Dictionary, c: Dictionary, text: String) -> void:
	c.log.push_front([g.time, text])
	c.log = c.log.slice(0, 24)

static func content(c: Dictionary, v: float) -> void: c.content = clampf(c.content + v, 0, 100)

static func rise(g: Dictionary, c: Dictionary, v: float) -> void:
	var was := grade(c)
	c.standing = maxf(0, c.standing + v)
	if grade(c) <= was: return
	note(g, c, ClanLore.STANDING[grade(c)][1])
	Sim.say(g, "%s has risen: %s." % [called(c), rank_name(c).to_lower()], "good", c.head)
	for d: Dictionary in members(g, c.id): Arts.tally(g, d)

static func surname(d: Dictionary) -> String:
	var s: String = d.name
	return s[0] if s.length() < 5 and s.unicode_at(0) > 0x2fff else s.get_slice(" ", 0)

static func _nth(g: Dictionary, name: String) -> int:
	var had: Array = g.clans.list.values().filter(func(o: Dictionary) -> bool: return o.name == name and not o.end).map(func(o: Dictionary) -> int: return o.same)
	for i in ClanLore.SAME.size(): if i not in had: return i
	return ClanLore.SAME.size() - 1

static func _found(g: Dictionary, name: String, first: Dictionary) -> Dictionary:
	g.clans.n += 1
	var c := {"id": g.clans.n, "name": name, "same": _nth(g, name), "since": g.time, "first": first.id, "head": first.id, "standing": 6.0,
		"content": 55.0, "art": {}, "relic": -1, "wish": {}, "next": g.time + Rng.i(g.clans, 5, 9) * Data.DAY, "rite": -99999, "great": -99999, "log": [], "end": 0}
	g.clans.list[c.id] = c
	first.clan = c.id
	first.born_as = 1
	return c

## A child has been born, or taken in. Whichever name it bears, that is its family.
static func settle(g: Dictionary, c: Dictionary, a: Dictionary, b: Dictionary, quiet := false) -> void:
	if not g.has("clans"): return
	var sides := [a, b].filter(func(d: Dictionary) -> bool: return not d.is_empty())
	var homes: Array = sides.filter(func(d: Dictionary) -> bool: return not of(g, d).is_empty())
	var name := surname(c)
	var home := {}
	if homes.is_empty():
		var root: Dictionary = sides[0]
		for d: Dictionary in sides: if surname(d) == name: root = d
		home = _found(g, name, root)
		if not quiet:
			note(g, home, "It began with %s and %s" % [Lives.short(root), Lives.short(c)])
			Sim.say(g, "%s and their child are a family now, the first of the name %s on this mountain." % [Region.names(sides), name], "good", root.id)
	else:
		var root: Dictionary = homes[0]
		for d: Dictionary in homes: if surname(d) == name: root = d
		home = of(g, root)
		if not quiet: note(g, home, "%s was born" % Lives.short(c))
	for d: Dictionary in sides: if of(g, d).is_empty(): _marries_in(d, home)
	c.clan = home.id
	c.name = "%s %s" % [home.name, Lives.short(c)] if " " in c.name else c.name
	c.born_as = 1 + sides.reduce(func(n: int, d: Dictionary) -> int: return maxi(n, d.get("born_as", 1) if d.get("clan", -1) == home.id else 1), 1)
	if not c.has("way"): c.way = "free"
	if not c.has("did"): c.did = []
	if quiet: return
	rise(g, home, 6)
	content(home, 5)
	# Two houses, one cradle.
	if homes.size() == 2 and homes[0].clan != homes[1].clan and g.event.is_empty(): g.event = {"id": "clan", "k": "name", "kid": c.id, "a": homes[0].clan, "b": homes[1].clan}

static func _marries_in(d: Dictionary, home: Dictionary) -> void:
	d.clan = home.id
	if not d.has("born_as"): d.born_as = 1

## One of a family has taken the high seat.
static func seated(g: Dictionary, d: Dictionary, house: int) -> void:
	var c := of(g, d)
	if c.is_empty(): return
	c.head = d.id
	var again: bool = house == c.id
	note(g, c, "%s took the high seat, %s" % [Lives.short(d), "as one of theirs did before" if again else "the first of the name"])
	rise(g, c, 40 if again else 25)
	content(c, 10)
	if again:
		for o: Dictionary in alive(g): if o.id != c.id: content(o, -8)

## Called after every wedding.
static func wedded(g: Dictionary, a: Dictionary, b: Dictionary) -> void:
	if not g.has("clans"): return
	var x := of(g, a)
	var y := of(g, b)
	for c: Dictionary in [x, y]:
		if c.is_empty(): continue
		if c.wish.get("kind", "") == "match": _granted(g, c)
		note(g, c, "%s and %s were married" % [Lives.short(a), Lives.short(b)])
	if x and y:
		if x.id == y.id: return
		push(g, x.id, y.id, -35)
		rise(g, x, 3)
		rise(g, y, 3)
	elif x: _marries_in(b, x)
	elif y: _marries_in(a, y)

## Somebody has died or left. Called while they are still here.
static func gone(g: Dictionary, d: Dictionary, died: bool) -> void:
	var c := of(g, d)
	if c.is_empty(): return
	note(g, c, "%s died" % Lives.short(d) if died else "%s left the mountain" % Lives.short(d))
	if not died: rise(g, c, -8)
	var left: Array = members(g, c.id).filter(func(o: Dictionary) -> bool: return o.id != d.id)
	_pass_on(g, c, d, left, died)
	if c.head == d.id:
		c.head = _next_head(left).get("id", -1)
		if left.size() >= 3 and g.event.is_empty() and not g.enemies:
			var able: Dictionary = left.reduce(func(x: Dictionary, y: Dictionary) -> Dictionary: return x if Person.might(x) >= Person.might(y) else y)
			var old: Dictionary = left.reduce(func(x: Dictionary, y: Dictionary) -> Dictionary: return x if x.born <= y.born else y)
			if able.id != old.id: g.event = {"id": "clan", "k": "head", "a": c.id, "old": old.id, "able": able.id}
	if left.is_empty() and young(g, c.id).is_empty():
		c.end = g.time
		c.wish = {}
		Sim.say(g, "Nobody is left of %s. Somebody still sweeps in front of their door." % _the(c), "bad")

static func _next_head(all: Array) -> Dictionary:
	if all.is_empty(): return {}
	return all.reduce(func(x: Dictionary, y: Dictionary) -> Dictionary: return x if [x.rank, x.stage, -x.born] >= [y.rank, y.stage, -y.born] else y)

# --- old blood ---

## Nearly everybody comes of ordinary people. In one of nine something old is asleep, too weak to be of use to anybody but
## their children. It follows from who they are and needs no dice.
static func blood(g: Dictionary, d: Dictionary) -> Dictionary:
	if d.has("blood"): return d.blood
	var h := absi(hash([int(g.seed), int(d.id), int(d.look), "blood"]))
	var pure: Array = ClanLore.BLOODS.keys().filter(func(k: String) -> bool: return not ClanLore.BLOODS[k].has("of"))
	d.blood = {"k": pure[h / 9 % pure.size()], "v": float(10 + h / 131 % 14)} if h % 9 == 0 else {"k": "", "v": 0.0}
	return d.blood

static func purity(v: float) -> int:
	var n := 0
	for x: Array in ClanLore.GRADES: if v >= x[0]: n += 1
	return n

static func blood_text(d: Dictionary) -> String:
	var b: Dictionary = d.get("blood", {})
	if b.get("k", "") == "": return "Ordinary people, as far back as anybody can say"
	var n := purity(b.v)
	if n == 0: return "Something old is asleep in their blood"
	return "Blood of the %s, %d of 100: %s" % [ClanLore.BLOODS[b.k].name, int(b.v), ClanLore.GRADES[n - 1][1].to_lower()]

static func blood_sums(d: Dictionary) -> Dictionary:
	var b: Dictionary = d.get("blood", {})
	if b.get("v", 0.0) < ClanLore.GRADES[0][0]: return {}
	var x: Dictionary = ClanLore.BLOODS[b.k]
	var out := {}
	for k: String in x.plus: out[k] = x.plus[k] * b.v / 100.0
	if purity(b.v) >= 3: for k: String in x.more: out[k] = out.get(k, 0.0) + x.more[k]
	return out

## What the children of two people may have in their blood: [[kind, chance in percent, about how strong]], the likeliest first.
static func may_have(g: Dictionary, a: Dictionary, b: Dictionary) -> Array:
	var x: Dictionary = blood(g, a)
	var y: Dictionary = blood(g, b) if b.has("id") else {"k": "", "v": 0.0}
	var up := (Person.realm(a) + Person.realm(b)) * 4.0
	if x.k == "" and y.k == "": return []
	if x.k == y.k: return [[x.k, 100, minf(100, maxf(x.v, y.v) + 13 + up)]]
	var both := mixed(x.k, y.k)
	if both: return [[both, 40, minf(100, (x.v + y.v) * 0.5 + 6 + up)], [x.k, 30, x.v * 0.95 + up], [y.k, 30, y.v * 0.95 + up]]
	if x.k == "" or y.k == "":
		var z := x if x.k else y
		return [[z.k, 85, minf(100, z.v * 0.95 + up)]]
	var p := clampi(roundi(100 * x.v / (x.v + y.v)), 15, 85)
	var out := [[x.k, p, minf(100, x.v * 0.95 + up)], [y.k, 100 - p, minf(100, y.v * 0.95 + up)]]
	if out[1][1] > out[0][1]: out.reverse()
	return out

static func mixed(a: String, b: String) -> String:
	for k: String in ClanLore.BLOODS: if ClanLore.BLOODS[k].has("of") and a in ClanLore.BLOODS[k].of and b in ClanLore.BLOODS[k].of and a != b: return k
	return ""

static func inherit(g: Dictionary, c: Dictionary, a: Dictionary, b: Dictionary) -> void:
	if not g.has("clans"): return
	var r: Dictionary = g.clans
	c.blood = {"k": "", "v": 0.0}
	var left := Rng.f(r) * 100
	for x: Array in may_have(g, a, b):
		left -= x[1]
		if left > 0: continue
		c.blood = {"k": x[0], "v": clampf(x[2] + Rng.between(r, -9, 9), 5, 100)}
		break
	# Whoever stands high enough is the first of something.
	var realms := Person.realm(a) + Person.realm(b)
	if c.blood.k == "" and realms >= 2 and Rng.chance(r, 0.05 * realms):
		var el := Admission.best_root(c)
		var fits: Array = ClanLore.BLOODS.keys().filter(func(k: String) -> bool: return ClanLore.BLOODS[k].el == el and not ClanLore.BLOODS[k].has("of"))
		c.blood = {"k": Rng.pick(r, fits), "v": Rng.between(r, 24, 38)}
	# A side of one of the parents, more often than not.
	if Rng.chance(r, 0.6):
		var from: Dictionary = b if b.has("traits") and Rng.chance(r, 0.5) else a
		var pass_: Array = from.traits.filter(func(t: String) -> bool: return Data.TRAITS.keys().find(t) < Data.BORN and t not in Data.RARE_TRAITS and t not in c.traits)
		if pass_:
			c.traits[0] = Rng.pick(r, pass_)
			c.after = [from.id, c.traits[0]]
	Arts.tally(g, c)

# --- what a family is worth to its own ---

static func sums(g: Dictionary, d: Dictionary) -> Dictionary:
	if not g.has("clans"): return {}
	blood(g, d)
	var out := blood_sums(d)
	var c := of(g, d)
	if c:
		var up: int = ClanLore.STANDING[grade(c)][2]
		if up and c.content >= SULK: out.mood = out.get("mood", 0.0) + up
		for it: Dictionary in d.gear.values():
			if it.get("kin", {}).get("clan", -1) == c.id: for k: String in ["attack", "health"]: out[k] = out.get(k, 0.0) + relic_worth(it)
	for o: Dictionary in g.clans.list.values():
		if o.end or not o.art or not o.art.open and o.id != d.get("clan", -1): continue
		var part := art_level(o) * (1.0 if o.id == d.get("clan", -1) else 0.4)
		for k: String in ClanLore.ARTS[o.art.bent].plus: out[k] = out.get(k, 0.0) + ClanLore.ARTS[o.art.bent].plus[k] * part
	return out

static func relic_worth(it: Dictionary) -> float: return 0.03 * mini(6, it.kin.gens)

# --- a family's own art ---

static func art_level(c: Dictionary) -> int:
	if not c.art: return 0
	return clampi(floori((sqrt(1.0 + 8.0 * c.art.xp / XP) - 1.0) / 2.0) + 1, 1, ClanLore.LEVELS)

static func _art_at(n: int) -> float: return XP * n * (n - 1) / 2.0

static func art_part(c: Dictionary) -> float:
	var n := art_level(c)
	return 1.0 if n >= ClanLore.LEVELS else (c.art.xp - _art_at(n)) / (_art_at(n + 1) - _art_at(n))

static func art_name(c: Dictionary) -> String: return "The %s family's %s" % [c.name, ClanLore.ARTS[c.art.bent].book]

## Whoever could set one down: [person, bent], or [].
static func writer(g: Dictionary, c: Dictionary) -> Array:
	var best := []
	var top := 0.0
	for d: Dictionary in members(g, c.id):
		for k: String in ClanLore.ARTS:
			var v: float = d.skills[ClanLore.ARTS[k].skill]
			if v > top:
				top = v
				best = [d, k]
	return best

static func art_problem(g: Dictionary, c: Dictionary) -> String:
	if c.art: return "They have one already"
	var w := writer(g, c)
	if w.is_empty() or w[0].skills[ClanLore.ARTS[w[1]].skill] < 8: return "Somebody of theirs has to reach skill 8 in something first"
	if c.standing < 18: return "They have to have been a family for a while longer"
	return ""

static func write(g: Dictionary, c: Dictionary) -> void:
	var w := writer(g, c)
	c.art = {"bent": w[1], "xp": 0.0, "open": false}
	rise(g, c, 6)
	content(c, 8)
	note(g, c, "%s wrote down what the family knows" % Lives.short(w[0]))
	Sim.say(g, "%s has written down what their family knows, so that nobody has to learn it from the beginning: %s." % [w[0].name, _low(art_name(c))], "good", w[0].id)
	for d: Dictionary in members(g, c.id): Arts.tally(g, d)

static func _low(s: String) -> String: return s[0].to_lower() + s.substr(1)

static func _practise(g: Dictionary, c: Dictionary) -> void:
	var a: Dictionary = ClanLore.ARTS[c.art.bent]
	var was := art_level(c)
	for d: Dictionary in members(g, c.id):
		c.art.xp += 0.25 + d.skills[a.skill] * 0.05
		Person.learn(d, a.skill, 0.12 * was)
	if art_level(c) == was: return
	rise(g, c, 4)
	Sim.say(g, "%s has reached level %d." % [art_name(c), art_level(c)], "good", c.head)
	for d: Dictionary in Person.everyone(g) if c.art.open else members(g, c.id): Arts.tally(g, d)

## What was one family's belongs to everybody, two fifths as strong. It cannot be taken back.
static func open_problem(c: Dictionary) -> String:
	if not c.art or c.art.open: return "Everybody may read it already"
	if art_level(c) < 3: return "Not before it has reached level 3"
	if c.content < 50: return "They would rather burn it"
	return ""

static func open_art(g: Dictionary, c: Dictionary) -> void:
	c.art.open = true
	content(c, -22)
	rise(g, c, 12)
	note(g, c, "The master opened their book to everybody")
	Sim.say(g, "%s lies in the library now, open to everybody. The family has bowed, and gone home early." % art_name(c), "good", c.head)
	for d: Dictionary in Person.everyone(g): Arts.tally(g, d)

# --- a thing handed down ---

static func relic(g: Dictionary, c: Dictionary) -> Array:
	if c.relic < 0: return []
	for d: Dictionary in Person.everyone(g): for it: Dictionary in Items.all_of(d): if it.id == c.relic: return [it, d]
	for it: Dictionary in g.vault: if it.id == c.relic: return [it, {}]
	return []

static func _pass_on(g: Dictionary, c: Dictionary, d: Dictionary, left: Array, died: bool) -> void:
	var held := relic(g, c)
	var it: Dictionary = {}
	if held and held[1] and held[1].id == d.id: it = held[0]
	elif held.is_empty() and died and left:
		# The first thing worth keeping.
		for x: Dictionary in d.gear.values():
			if x.slot in ["beast", "manual"] or x.loan or x.get("unique", "") or x.tier < 1 or Zodiac.is_jade(x) or Essence.is_one(x): continue
			if it.is_empty() or Items.rank(x) > Items.rank(it): it = x
	if it.is_empty(): return
	Items._drop(g, d, it)
	it.loan = false
	if not it.has("kin"): it.kin = {"clan": c.id, "gens": 0, "hands": [Lives.short(d)]}
	c.relic = it.id
	var kids: Array = left.filter(func(o: Dictionary) -> bool: return d.id in o.parents)
	# Whoever is left behind keeps it for the children.
	var widowed: Array = left.filter(func(o: Dictionary) -> bool: return o.id == d.partner)
	var to: Dictionary = widowed[0] if widowed else _next_head(kids if kids else left)
	if to.is_empty():
		Items._offer(g, it)
		return
	if widowed.is_empty(): it.kin.gens += 1
	it.kin.hands.append(Lives.short(to))
	if it.slot != "manual" and to.gear.has(it.slot):
		var old: Dictionary = to.gear[it.slot]
		to.gear.erase(it.slot)
		if old.loan:
			old.loan = false
			Items._offer(g, old)
		else: to.bag.append(old)
	to.gear[it.slot] = it
	Arts.tally(g, to)
	rise(g, c, 4)
	Mind.remember(g, to, "pride", "%s's %s is mine to carry now" % [Lives.short(d), it.name], 8, d.id)
	note(g, c, "%s passed from %s to %s" % [it.name, Lives.short(d), Lives.short(to)])
	Sim.say(g, "%s passes to %s. Everyone in %s has held it once." % [it.name, to.name, _the(c)], "info", to.id)

## What was a family's has gone over a counter.
static func sold(g: Dictionary, it: Dictionary) -> void:
	if not it.has("kin"): return
	var c := at(g, it.kin.clan)
	if c.is_empty() or c.end or c.relic != it.id: return
	c.relic = -1
	content(c, -30)
	rise(g, c, -10)
	note(g, c, "%s was sold" % it.name)
	if c.wish.get("kind", "") == "back": c.wish = {}
	for d: Dictionary in members(g, c.id): Lives.loyalty(g, d, -6, "The master sold %s" % it.name)
	Sim.say(g, "%s has heard what became of %s." % [called(c), it.name], "bad", c.head)

static func relic_text(g: Dictionary, it: Dictionary) -> String:
	var c := at(g, it.kin.clan)
	var said := "%s, through the hands of %s" % ["%s has handed it down" % called(c) if c else "A family that is no more handed it down", ", ".join(it.kin.hands)]
	return said + ("\nTo one of the family it gives %s" % Items.stat_text({"attack": relic_worth(it), "health": relic_worth(it)}).to_lower() if relic_worth(it) else "")

# --- the table for the ancestors ---

static func rite_problem(g: Dictionary, c: Dictionary) -> String:
	if g.time - c.rite < RITES * Data.DAY: return "Again in %d days" % ceili((c.rite + RITES * Data.DAY - g.time) / float(Data.DAY))
	return "" if Sim.can_afford(g, RITE) else "Not enough in the stores"

static func rite(g: Dictionary, c: Dictionary) -> void:
	if rite_problem(g, c): return
	Sim.pay(g, RITE)
	c.rite = g.time
	if c.wish.get("kind", "") == "rite": _granted(g, c)
	content(c, 10)
	rise(g, c, 4)
	for d: Dictionary in members(g, c.id) + young(g, c.id):
		if blood(g, d).k and d.blood.v < 84: d.blood.v = minf(84, d.blood.v + 3)
		Person.feel(g, d, "We laid a table for those before us", 7, 4)
		Arts.tally(g, d)
	note(g, c, "A table was laid for the ancestors")
	Sim.say(g, "%s laid a table for those who came before. One cup was empty afterwards, and nobody had touched it." % called(c), "good", c.head)

# --- wishes ---

static func wish_problem(g: Dictionary, c: Dictionary) -> String:
	match c.wish.get("kind", ""):
		"gift": return "" if Sim.can_afford(g, GIFTS[c.art.get("bent", "")]) else "Not enough in the stores"
		"seat": return "Raise somebody of theirs to a higher rank"
		"match": return "Somebody of theirs has to marry"
		"rite": return "Lay the table for them"
		"tutor": return "" if young(g, c.id) and Myself.here(g) else "There is no child of theirs, or you are not at home"
		"back":
			var x := relic(g, c)
			return "" if x and x[1].is_empty() else "It is not in our stores"
	return "They want nothing"

static func wish_text(c: Dictionary) -> String:
	return ClanLore.WISHES[c.wish.kind].name + (": " + Sim.cost_text(GIFTS[c.art.get("bent", "")]) if c.wish.kind == "gift" else "")

static func grant(g: Dictionary, c: Dictionary) -> bool:
	if c.wish.is_empty() or ClanLore.WISHES[c.wish.kind].act == "" or wish_problem(g, c): return false
	match c.wish.kind:
		"gift": Sim.pay(g, GIFTS[c.art.get("bent", "")])
		"tutor":
			var k: Dictionary = young(g, c.id)[0]
			k.insight = minf(100, k.insight + 12)
			k.six.wit = mini(18, k.six.wit + 1)
			Cast.warm(g, k, 10)
			Sim.say(g, "You sat with %s until the lamp went out. They asked for one more, four times." % Lives.short(k), "good")
		"back":
			var it: Dictionary = relic(g, c)[0]
			g.vault.erase(it)
			var to := head(g, c)
			if to.is_empty(): to = members(g, c.id)[0]
			Items.receive(g, to, it)
			Arts.tally(g, to)
	_granted(g, c)
	return true

static func _granted(g: Dictionary, c: Dictionary) -> void:
	c.wish = {}
	c.next = g.time + Rng.i(g.clans, 7, 12) * Data.DAY
	content(c, 16)
	rise(g, c, 2)
	Sim.say(g, "%s has what they asked for, and will not forget it soon." % called(c), "good", c.head)

static func _may_wish(g: Dictionary, c: Dictionary, k: String) -> bool:
	match k:
		"gift": return true
		"seat": return members(g, c.id).any(func(d: Dictionary) -> bool: return Lives.may_rise(g, d))
		"match": return members(g, c.id).any(func(d: Dictionary) -> bool: return single(g, d))
		"rite": return g.time - c.rite >= RITES * Data.DAY
		"tutor": return young(g, c.id).any(func(d: Dictionary) -> bool: return age(g, d) >= 5)
		"back": return wish_problem(g, {"id": c.id, "relic": c.relic, "wish": {"kind": "back"}, "art": c.art}) == ""
	return false

static func _wishes(g: Dictionary, c: Dictionary) -> void:
	if c.wish:
		if c.wish.kind == "seat" and _seats(g, c) > c.wish.had: _granted(g, c)
		elif g.time >= c.wish.until:
			c.wish = {}
			c.next = g.time + Rng.i(g.clans, 7, 12) * Data.DAY
			content(c, -12)
			Sim.say(g, "%s has stopped waiting for an answer." % called(c), "bad", c.head)
	elif g.time >= c.next and members(g, c.id).size():
		var some: Array = ClanLore.WISHES.keys().filter(func(k: String) -> bool: return _may_wish(g, c, k))
		c.wish = {"kind": "back" if "back" in some else Rng.pick(g.clans, some), "until": g.time + WAIT * Data.DAY, "had": _seats(g, c)}
		Sim.say(g, "%s has a wish. %s." % [called(c), wish_text(c)], "info", c.head)

static func _seats(g: Dictionary, c: Dictionary) -> int: return members(g, c.id).reduce(func(n: int, d: Dictionary) -> int: return n + d.rank, 0)

# --- between families ---

static func _key(a: int, b: int) -> String: return "%d|%d" % [mini(a, b), maxi(a, b)]

static func rift(g: Dictionary, a: int, b: int) -> float: return g.clans.rift.get(_key(a, b), 0.0)

static func push(g: Dictionary, a: int, b: int, v: float) -> void:
	if a == b: return
	var now := clampf(rift(g, a, b) + v, 0, 100)
	if now <= 0: g.clans.rift.erase(_key(a, b))
	else: g.clans.rift[_key(a, b)] = now

static func rift_text(v: float) -> String:
	return "They cross the yard so as not to meet" if v >= 70 else ("They count each other's guests" if v >= 40 else "They are polite to each other, very")

## The two that get on worst, or [].
static func worst(g: Dictionary, least := 30.0) -> Array:
	var all := alive(g)
	var out := []
	for i in all.size(): for j in range(i + 1, all.size()):
		var v := rift(g, all[i].id, all[j].id)
		if v >= least and members(g, all[i].id) and members(g, all[j].id):
			least = v
			out = [all[i], all[j]]
	return out

static func _rub(g: Dictionary) -> void:
	var all := alive(g)
	_words(g, all.filter(func(c: Dictionary) -> bool: return not members(g, c.id).is_empty()))
	for i in all.size(): for j in range(i + 1, all.size()):
		var a: Dictionary = all[i]
		var b: Dictionary = all[j]
		var v := -0.6
		var ours := members(g, a.id)
		var theirs := members(g, b.id)
		if ours.is_empty() or theirs.is_empty(): continue
		for d: Dictionary in ours:
			if theirs.any(func(o: Dictionary) -> bool: return o.id == d.feud): v += 4
			if theirs.any(func(o: Dictionary) -> bool: return o.id == d.partner): v -= 2
		# Two that stand equally high look at each other the most.
		if grade(a) > 0 and grade(a) == grade(b): v += 1.6
		push(g, a.id, b.id, v * (0.7 if Halls.holders(g, "arbiter") else 1.0))
		if rift(g, a.id, b.id) >= 50 and Rng.chance(g.clans, 0.4): Person.change_bond(g, Rng.pick(g.clans, ours), Rng.pick(g.clans, theirs), -8)

## Now and then two houses have words. Those who have had words before have them more easily.
static func _words(g: Dictionary, all: Array) -> void:
	if all.size() < 2 or not Rng.chance(g.clans, 0.22): return
	var two := worst(g, 5.0)
	if two.is_empty() or Rng.chance(g.clans, 0.4):
		var i := Rng.i(g.clans, 0, all.size() - 1)
		two = [all[i], all[(i + Rng.i(g.clans, 1, all.size() - 1)) % all.size()]]
	push(g, two[0].id, two[1].id, Rng.between(g.clans, 7, 16))
	var over: String = Rng.pick(g.clans, ClanLore.WORDS)
	note(g, two[0], over % _the(two[1]))
	note(g, two[1], over % _the(two[0]))

# --- finding somebody for somebody 说媒 ---

static func single(g: Dictionary, d: Dictionary) -> bool:
	return d.partner < 0 and not Myself.is_me(d) and not d.get("spouse", false) and Lives.age(g, d) >= 20 and Lives.age(g, d) <= 60 and Master.heart(g, d.id).get("state", "met") == "met"

## Why two people cannot be introduced, or "".
static func bars(g: Dictionary, a: Dictionary, b: Dictionary) -> String:
	if a.id == b.id: return "The same person"
	if not single(g, a) or not single(g, b): return "Not free"
	if related(g, a, b): return "Family already"
	if a.master == b.id or b.master == a.id: return "Teacher and pupil"
	if absi(Lives.age(g, a) - Lives.age(g, b)) > 15: return "Too many years between them"
	return ""

## Whether two people share a parent or a grandparent, or one comes of the other.
static func related(g: Dictionary, a: Dictionary, b: Dictionary) -> bool:
	if Souls.bars(g, a, b): return true
	var up := func(d: Dictionary) -> Dictionary:
		var out := {d.id: true}
		var row: Array = d.parents + ([Kin.ME] if d.get("mine", false) else [])
		for _i in 2:
			var more := []
			for p: int in row:
				out[p] = true
				more.append_array(Kin.entry(g, p).get("parents", []))
			row = more
		return out
	var x: Dictionary = up.call(a)
	return up.call(b).keys().any(func(id: int) -> bool: return x.has(id))

## Whether they will get on is up to them. The master can only pour the tea.
static func match_odds(g: Dictionary, a: Dictionary, b: Dictionary) -> int:
	var v: float = 6 + Person.click(a, b) * 34 + maxf(0, a.bonds.get(b.id, 0.0)) * 0.45 + Zodiac.fit(a.sign, b.sign) * 5
	var x := of(g, a)
	var y := of(g, b)
	if x and y and x.id != y.id: v -= rift(g, x.id, y.id) * 0.25
	if a.bonds.get(b.id, 0.0) < -10: v -= 25
	return clampi(roundi(v), 2, 85)

## Those somebody could be introduced to: [person, chance], the likeliest first.
static func matches(g: Dictionary, d: Dictionary) -> Array:
	var out: Array = Person.folk(g).filter(func(o: Dictionary) -> bool: return bars(g, d, o) == "").map(func(o: Dictionary) -> Array: return [o, match_odds(g, d, o)])
	out.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
	return out

static func intro_problem(g: Dictionary, d: Dictionary) -> String:
	var t: int = g.clans.met.get(d.id, -99999)
	return "" if g.time - t >= REST * Data.DAY else "They would like to be left in peace for %d days" % ceili((t + REST * Data.DAY - g.time) / float(Data.DAY))

## Returns what came of it, for the player to read.
static func introduce(g: Dictionary, a: Dictionary, b: Dictionary) -> String:
	if bars(g, a, b) or intro_problem(g, a) or intro_problem(g, b) or g.event: return ""
	for d: Dictionary in [a, b]: g.clans.met[d.id] = g.time
	if Rng.chance(g.clans, match_odds(g, a, b) / 100.0):
		Person.change_bond(g, a, b, maxf(10, 60 - a.bonds.get(b.id, 0.0)))
		Tales.begin(g, ["courting"], {"who": a.id, "other": b.id})
		return "The tea went cold, and neither of them noticed."
	Person.change_bond(g, a, b, 4)
	return Rng.pick(g.clans, ["They were very polite to each other. That was all.", "They talked about the weather until there was none left.", "%s thanked you, and asked you not to do it again." % Lives.short(a)])

# --- children ---

## How many children the mountain has room for at once.
static func room(g: Dictionary) -> int: return 3 + mini(7, Person.everyone(g).size() / 14)

static func age(g: Dictionary, c: Dictionary) -> int: return int((g.time - c.since) / float(Data.DAY)) if c.has("since") else Lives.age(g, c)

static func kid(g: Dictionary, id: int) -> Dictionary:
	for c: Dictionary in g.children: if c.id == id: return c
	return {}

## A child whose life the master is asked about. The others are brought up by their parents, who tell us afterwards.
static func close(g: Dictionary, c: Dictionary) -> bool:
	return c.get("mine", false) or c.get("eye", false) or c.parents.any(func(p: int) -> bool: return Cast.close(g, Person.any(g, p)) if Person.any(g, p) else false)

static func set_way(g: Dictionary, c: Dictionary, k: String) -> void: c.way = k

## Who could teach a child: the best of those with something to teach, and never more than three.
static func tutors(g: Dictionary, c: Dictionary) -> Array:
	var need: Array = way_skills(g, c)
	var worth := func(d: Dictionary) -> float: return need.reduce(func(v: float, k: String) -> float: return maxf(v, d.skills[k]), 0.0)
	var all: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return Lives.age(g, d) >= 20 and worth.call(d) >= 5 and not g.children.any(func(o: Dictionary) -> bool: return o.id != c.id and o.get("tutor", -1) == d.id))
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return worth.call(a) > worth.call(b))
	return all.slice(0, 3)

static func way_skills(g: Dictionary, c: Dictionary) -> Array:
	var home := of(g, c)
	return [ClanLore.ARTS[home.art.bent].skill] if c.get("way", "") == "home" and home and home.art else ClanLore.WAYS[c.get("way", "free")].skill

static func _grow(g: Dictionary, c: Dictionary) -> void:
	var r: Dictionary = g.clans
	if not c.has("way"): c.way = Rng.pick(r, ClanLore.WAYS.keys())
	if not c.has("did"): c.did = []
	var w: Dictionary = ClanLore.WAYS[c.way]
	var by := Person.any(g, c.get("tutor", -1))
	for k: String in way_skills(g, c):
		var more: float = by.skills[k] / 25.0 if by else 0.0
		var home := of(g, c)
		if c.way == "home" and home and home.art: more += 0.1 * art_level(home)
		c.skills[k] = minf(12, c.skills[k] + 0.22 + more * 0.5)
	if by: Person.change_bond(g, by, c, 2.5)
	# Three points in a childhood, and no more: the rest is who they are.
	if age(g, c) % 6 == 5 and c.get("shaped", -1) != age(g, c):
		c.shaped = age(g, c)
		_six(c, Rng.pick(r, w.six), 1)
	if age(g, c) >= 1 and "grab" not in c.did and not close(g, c): _grab(g, c, "", false)
	if close(g, c): return
	for i in range(1, ASKS.size()):
		if age(g, c) >= ASKS[i] and c.did.size() <= i:
			var m := _moment(g, c)
			var o: Array = Rng.pick(r, ClanLore.MOMENTS[m].opts)
			c.did.append(m)
			_do(g, c, o[1])

static func _six(c: Dictionary, k: String, n: int) -> void: c.six[k] = clampi(c.six[k] + n, 1, 18)

## Something that has not happened to them yet, and as few others as possible.
static func _moment(g: Dictionary, c: Dictionary) -> String:
	var some: Array = ClanLore.MOMENTS.keys().filter(func(k: String) -> bool: return ClanLore.MOMENTS[k].from <= maxi(4, age(g, c)) and k not in c.did)
	var told := func(k: String) -> int: return g.children.reduce(func(n: int, o: Dictionary) -> int: return n + int(k in o.get("did", [])), 0)
	var least: int = some.reduce(func(n: int, k: String) -> int: return mini(n, told.call(k)), 99)
	return Rng.pick(g.clans, some.filter(func(k: String) -> bool: return told.call(k) == least))

## The three things lying nearest to a child, by what is in it already.
static func laid(g: Dictionary, c: Dictionary) -> Array:
	var all: Array = ClanLore.GRAB.keys().filter(func(k: String) -> bool: return k != "seal")
	all.sort_custom(func(a: String, b: String) -> bool: return pull(c, a) > pull(c, b))
	var out: Array = all.slice(0, 2)
	out.append(all[2 + absi(hash([int(c.id), int(c.look)])) % (all.size() - 2)])
	return out

static func pull(c: Dictionary, k: String) -> int:
	var x: Dictionary = ClanLore.GRAB[k]
	return clampi(26 + (c.six[x.six] - 10) * 4 + c.flair[x.skill] * 14, 12, 85)

static func _grab(g: Dictionary, c: Dictionary, near: String, aloud := true) -> void:
	c.did.append("grab")
	var got := near
	if near == "" or not Rng.chance(g.clans, minf(0.95, (pull(c, near) + 25) / 100.0)): got = "seal" if Rng.chance(g.clans, 0.06) else Rng.pick(g.clans, laid(g, c))
	var x: Dictionary = ClanLore.GRAB[got]
	c.grab = got
	c.flair[x.skill] = mini(3, c.flair[x.skill] + 1)
	_six(c, x.six, 2 if got == "seal" else 1)
	c.skills[x.skill] = minf(12, c.skills[x.skill] + 1)
	if of(g, c): note(g, of(g, c), "%s reached for %s" % [Lives.short(c), x.name])
	if aloud: Sim.say(g, "%s reached for %s. %s" % [Lives.short(c), x.name, x.text], "good")

static func fx_text(x: Dictionary) -> String:
	var out := []
	for k: String in x.get("six", {}): out.append("%s +%d" % [Stats.SIX[k].name.to_lower(), x.six[k]])
	for k: String in x.get("skill", {}): out.append("%s improves" % Stats.SKILLS[k].name.to_lower())
	if x.has("best"): out.append("what they do best improves")
	if x.has("trust"): out.append("closeness to you %+d" % x.trust)
	if x.has("mood"): out.append("their parents' mood %+d" % x.mood)
	if x.has("blood"): out.append("old blood +%d, if there is any" % x.blood)
	if x.has("standing"): out.append("the family's standing %+d" % x.standing)
	if x.has("virtue"): out.append("virtue %+d" % x.virtue)
	if x.has("gain"): out.append("gain " + Sim.cost_text(x.gain))
	var s := ", ".join(out)
	return s[0].to_upper() + s.substr(1)

static func _do(g: Dictionary, c: Dictionary, x: Dictionary) -> void:
	for k: String in x.get("six", {}): _six(c, k, x.six[k])
	for k: String in x.get("skill", {}): c.skills[k] = minf(12, c.skills[k] + x.skill[k])
	if x.has("best"):
		var top: String = c.skills.keys().reduce(func(a: String, b: String) -> String: return a if c.skills[a] >= c.skills[b] else b)
		c.skills[top] = minf(12, c.skills[top] + x.best)
	if x.has("trust"): Cast.warm(g, c, x.trust)
	if x.has("mood"): for p: int in c.parents: if Person.any(g, p): Person.feel(g, Person.any(g, p), "%s, again" % Lives.short(c), x.mood, 3)
	if x.has("blood") and blood(g, c).k: c.blood.v = minf(100, c.blood.v + x.blood)
	if x.has("standing") and of(g, c): rise(g, of(g, c), x.standing)
	if x.has("virtue"): g.virtue = clampf(g.virtue + x.virtue, -100, 100)
	for res: String in x.get("gain", {}): g.stock[res] += x.gain[res]

## They have put on the robe.
static func grown(g: Dictionary, c: Dictionary) -> void:
	if not g.has("clans"): return
	var by := Person.any(g, c.get("tutor", -1))
	if by and Lineage.problem(g, by.id, c) == "": Lineage.take(g, by.id, c)
	for k: String in ["tutor", "shaped", "eye"]: c.erase(k)
	var home := of(g, c)
	if home:
		rise(g, home, 4 + purity(blood(g, c).v) * 3)
		note(g, home, "%s put on the robe" % Lives.short(c))
		if home.head < 0: home.head = c.id
	if purity(blood(g, c).v) >= 2: Sim.say(g, "The root stone changed colour when %s touched it. %s." % [Lives.short(c), blood_text(c)], "good", c.id)
	Arts.tally(g, c)

# --- every day ---

static func daily(g: Dictionary) -> void:
	for c: Dictionary in g.children: _grow(g, c)
	for c: Dictionary in alive(g):
		var ours := members(g, c.id)
		if ours.is_empty(): continue
		if not ours.any(func(d: Dictionary) -> bool: return d.id == c.head): c.head = _next_head(ours).id
		content_drift(c)
		var held := relic(g, c)
		if held and held[1] and held[1].get("clan", -1) != c.id: content(c, -1.5)
		if c.content < SULK: for d: Dictionary in ours: Lives.loyalty(g, d, -0.4, "")
		if c.art: _practise(g, c)
		for d: Dictionary in ours:
			# Whoever goes up a realm takes the name along.
			var n := Person.realm(d)
			if n > d.get("known_as", n): rise(g, c, 6 * n)
			d.known_as = n
		c.standing += minf(0.6, 0.08 * ours.size())
		_wishes(g, c)
		if int(g.time / Data.DAY) % Data.SEASON_DAYS == 0 and c.content >= 50 and ClanLore.STANDING[grade(c)][3]:
			Market.earn(g, "From the families", ClanLore.STANDING[grade(c)][3])
	_rub(g)
	if g.event or g.enemies or g.guests.any(func(u: Dictionary) -> bool: return u.stage != "tour") or g.raid_warned or Saga._busy(g): return
	if _ask_kid(g): return
	if g.time < g.clans.next or not on(g): return
	g.clans.next = g.time + Rng.i(g.clans, 4, 7) * Data.DAY
	_matter(g)

static func content_drift(c: Dictionary) -> void: c.content = move_toward(c.content, 50.0, 0.5)

static func _ask_kid(g: Dictionary) -> bool:
	if g.time - g.clans.kid < 1.5 * Data.DAY: return false
	for c: Dictionary in g.children:
		if not close(g, c) or not c.has("did"): continue
		if age(g, c) >= 1 and "grab" not in c.did: g.event = {"id": "clan", "k": "grab", "kid": c.id}
		else:
			for i in range(1, ASKS.size()):
				if age(g, c) >= ASKS[i] and c.did.size() <= i and g.event.is_empty(): g.event = {"id": "clan", "k": "moment", "kid": c.id, "m": _moment(g, c)}
		if g.event:
			g.clans.kid = g.time
			return true
	return false

static func _matter(g: Dictionary) -> void:
	var some := []
	var bad := worst(g)
	if bad: some.append({"id": "clan", "k": "rift", "a": bad[0].id, "b": bad[1].id, "why": Rng.i(g.clans, 0, ClanLore.CAUSES.size() - 1)})
	var two := lovers(g)
	if two: some.append({"id": "clan", "k": "lovers", "who": two[0].id, "other": two[1].id, "a": two[0].clan, "b": two[1].clan})
	for c: Dictionary in alive(g):
		if share(g, c) >= GREAT and Person.everyone(g).size() >= 12 and g.time - c.great > 25 * Data.DAY: some.append({"id": "clan", "k": "great", "a": c.id})
		if art_problem(g, c) == "": some.append({"id": "clan", "k": "art", "a": c.id, "who": writer(g, c)[0].id})
	var free: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return g.disciples.has(d) and single(g, d) and of(g, d) and Lives.age(g, d) <= 40)
	var from: Array = g.sects.keys().filter(func(id: String) -> bool: return g.sects[id].rel >= 15)
	if free and from and Admission.free_beds(g) > 0: some.append({"id": "clan", "k": "suitor", "who": Rng.pick(g.clans, free).id, "sect": Rng.pick(g.clans, from)})
	var empty := couples(g)
	if empty and g.children.size() < room(g): some.append({"id": "clan", "k": "basket", "who": empty[0].id})
	some = some.filter(func(e: Dictionary) -> bool: return e.k != g.clans.get("last", ""))
	if some.is_empty(): return
	var e: Dictionary = Rng.pick(g.clans, some)
	g.clans.last = e.k
	if e.k == "suitor": e.recruit = _suitor(g, e)
	g.event = e

## Two who like each other more than their families do.
static func lovers(g: Dictionary) -> Array:
	for a: Dictionary in g.disciples:
		if not of(g, a) or not single(g, a): continue
		for id: int in a.bonds:
			var b := Person.find(g, id) if a.bonds[id] >= 25 and id > a.id else {}
			if b and of(g, b) and b.clan != a.clan and rift(g, a.clan, b.clan) >= 30 and bars(g, a, b) == "": return [a, b]
	return []

## Married, without a child in the house or on the way to being grown: one of each couple.
static func couples(g: Dictionary) -> Array:
	return g.disciples.filter(func(d: Dictionary) -> bool: return d.partner > d.id and Person.find(g, d.partner) and not (g.children + Person.everyone(g)).any(func(c: Dictionary) -> bool: return d.id in c.parents))

static func _suitor(g: Dictionary, e: Dictionary) -> Dictionary:
	var out := []
	_ours(g, func() -> void:
		var d := Person.create(g, Vector2(World.center(g)))
		Admission.season(d, Rng.i(g, 2, 5))
		var to := Person.any(g, e.who)
		d.born = g.time - maxi(20, Lives.age(g, to) + Rng.i(g, -4, 4)) * Data.YEAR
		var pure: Array = ClanLore.BLOODS.keys().filter(func(k: String) -> bool: return not ClanLore.BLOODS[k].has("of"))
		d.blood = {"k": Rng.pick(g, pure), "v": float(Rng.i(g, 34, 58))}
		out.append(d))
	return out[0]

# --- matters for the master ---

static func _over(g: Dictionary, e: Dictionary) -> bool:
	if e.has("kid") and kid(g, e.kid).is_empty(): return true
	for k: String in ["a", "b"]: if e.has(k) and (at(g, e[k]).is_empty() or at(g, e[k]).end): return true
	for k: String in ["who", "other", "old", "able"]: if e.has(k) and Person.any(g, e[k]).is_empty(): return true
	if e.k == "lovers": return bars(g, Person.any(g, e.who), Person.any(g, e.other)) != ""
	if e.k == "suitor": return not single(g, Person.any(g, e.who))
	if e.k == "art": return art_problem(g, at(g, e.a)) != ""
	if e.k == "basket": return Person.any(g, Person.any(g, e.who).partner).is_empty()
	if e.k == "grab": return "grab" in kid(g, e.kid).did
	return e.k == "rift" and (members(g, e.a).is_empty() or members(g, e.b).is_empty())

static func suit_odds(g: Dictionary, d: Dictionary, r: Dictionary) -> int: return clampi(roundi(28 + Person.click(d, r) * 45 + Zodiac.fit(d.sign, r.sign) * 5), 10, 85)

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	if _over(g, e): return {"title": "A family matter 家事", "text": "There was something to decide here. Time has done it for you.", "options": [["Let it rest", "Nobody asks again", true]]}
	var c: Dictionary = kid(g, e.kid) if e.has("kid") else {}
	var n: String = Lives.short(c) if c else ""
	var a := at(g, e.get("a", -1))
	var b := at(g, e.get("b", -1))
	var s: Dictionary = g.stock
	match e.k:
		"name":
			return {"title": "Two houses, one cradle", "text": "%s and %s are both standing at the cradle, with presents. The child is asleep. It has no family name yet, and everybody is being very friendly." % [called(a), _the(b)],
				"options": [["Call the child %s %s" % [a.name, n], "%s is glad. The other family is not" % called(a), true], ["Call the child %s %s" % [b.name, n], "%s is glad. The other family is not" % called(b), true],
					["Let the parents decide", "Either name. Nobody can blame you", true]]}
		"grab":
			var out := laid(g, c)
			return {"title": "One year old 抓周", "text": "%s has been set down in the middle of a red cloth, and everything a life could be is lying round the edge. The whole family is holding its breath and pretending not to push anything closer." % n,
				"options": out.map(func(k: String) -> Array: return ["Put %s within reach" % ClanLore.GRAB[k].name, "%d%%: they take it. A gift for %s, and %s +1" % [mini(95, pull(c, k) + 25), Stats.SKILLS[ClanLore.GRAB[k].skill].name.to_lower(), Stats.SIX[ClanLore.GRAB[k].six].name.to_lower()], true]) + [["Move nothing", "They take what they like. It may be something nobody has laid there", true]]}
		"moment":
			var m: Dictionary = ClanLore.MOMENTS[e.m]
			return {"title": m.title, "text": m.text % n, "options": m.opts.map(func(o: Array) -> Array: return [o[0], fx_text(o[1]), true])}
		"head":
			var old := Person.any(g, e.old)
			var able := Person.any(g, e.able)
			return {"title": "An empty chair at the head of the table", "text": "%s has to be led by somebody. By age it would be %s. By everything else it would be %s. They have asked you to say it, so that none of them has to." % [called(a), Lives.short(old), Lives.short(able)],
				"options": [["%s, the eldest" % Lives.short(old), "The family is content. %s says nothing" % Lives.short(able), true], ["%s, the strongest" % Lives.short(able), "The family's standing +12. %s takes it badly" % Lives.short(old), true], ["Let them vote", "They grow used to doing without you", true]]}
		"art":
			var w := writer(g, a)
			var x: Dictionary = ClanLore.ARTS[w[1]]
			return {"title": "What the family knows 家学", "text": "%s has filled a book with small writing, and has now stopped before the first page. Is it to be a family's book, or the sect's?" % Lives.short(w[0]),
				"options": [["Let it stay in the family", "%s. %s. For all of theirs, and more with every level" % [art_name({"name": a.name, "art": {"bent": w[1]}}), Items.stat_text(x.plus)], true],
					["Ask for it for our shelves", "Everyone's insight +8. The family will not ask you again for a long time", true], ["Tell them to wait", "They will ask again", true]]}
		"rift":
			return {"title": "Two families at odds", "text": "%s Now %s and %s will not sit at one table, and there is only one table." % [ClanLore.CAUSES[e.why], _the(a), _the(b)],
				"options": [["Take the side of %s" % _the(a), "They are glad of it, and the others are not", true], ["Take the side of %s" % _the(b), "They are glad of it, and the others are not", true],
					["Lay one long table for both", "Lose 14 rice, 3 spirit stones. It is nearly forgotten", s.rice >= 14 and s.spirit >= 3], ["Send their best to the yard", "They fight it out. It clears the air, or it does not", true]]}
		"lovers":
			var x := Person.any(g, e.who)
			var y := Person.any(g, e.other)
			return {"title": "The wrong name", "text": "%s and %s have been seen on the wall between the two houses, one on each side of it, talking. Their families have not spoken for a long time. They have asked you what they should do, and are holding hands while they ask." % [Lives.short(x), Lives.short(y)],
				"options": [["Marry them, in front of everybody", "%d%%: it makes peace between the families. Otherwise both are furious with you" % peace_odds(g, e), true], ["Marry them quietly", "Nobody is told until there is a child. Virtue -2", true], ["Tell them to forget it", "Both lose 14 loyalty. The families are glad", true]]}
		"great":
			return {"title": "One name on every door 一家独大", "text": "%s are %d of us now. They have the best seats at dinner without anybody having decided it. The others have begun to stop talking when one of them comes in." % [called(a), members(g, a.id).size()],
				"options": [["Send a branch of them out 分家", "The youngest couple founds a house of its own. The family is hurt, the others are relieved", not _branch(g, a).is_empty()], ["Remind them whose mountain it is", "The family is less content. Everybody else's loyalty +3", true],
					["Let them be great", "The family's standing +20 and more content. Everybody else's loyalty -4", true]]}
		"suitor":
			var d := Person.any(g, e.who)
			var r: Dictionary = e.recruit
			return {"title": "A red letter from another mountain 联姻", "text": "The %s would like to be family. They have sent %s, aged %d, with a small bag and a good coat. %s. Whether %s likes them is another question." % [Sects.ALL[e.sect].name, r.name, Lives.age(g, r), blood_text(r), Lives.short(d)],
				"options": [["Let the two of them take a walk", "%d%%: they marry, %s stays with us, and relations with the %s +15. Otherwise relations -3" % [suit_odds(g, d, r), Lives.short(r), Sects.ALL[e.sect].name], true], ["Send a present back, and an excuse", "Lose 4 spirit stones. Relations +4", s.spirit >= 4], ["Say that nobody here is given away", "Relations -4. %s's loyalty +8" % Lives.short(d), true]]}
		"basket":
			var d := Person.any(g, e.who)
			var o := Person.any(g, d.partner)
			return {"title": "A basket at the gate", "text": "There is a child in it, a few days old, looking at the sky with great interest. No letter. The blanket has been washed very often. %s and %s have picked it up, and are not putting it down." % [Lives.short(d), Lives.short(o)],
				"options": [["Let them keep it", "The child is theirs from today. Nobody knows what is in its blood", true], ["Look for whoever left it", "Virtue +5. We find somebody who needed help, and give it: lose 6 rice", s.rice >= 6], ["Carry it down to the village", "The two of them lose 6 loyalty", true]]}
	return {"title": "", "text": "", "options": [["Continue", "", true]]}

static func peace_odds(g: Dictionary, e: Dictionary) -> int: return clampi(roundi(80 - rift(g, e.a, e.b) * 0.5 + (at(g, e.a).content + at(g, e.b).content - 100) * 0.2), 15, 90)

## The young couple a branch would begin with: the lowest in rank who are married, and not the head.
static func _branch(g: Dictionary, c: Dictionary) -> Array:
	if members(g, c.id).size() < 4: return []
	for d: Dictionary in members(g, c.id):
		var o := Person.any(g, d.partner)
		if o and o.get("clan", -1) == c.id and c.head not in [d.id, o.id] and not d.get("me", false): return [d, o]
	return []

static func choose(g: Dictionary, i: int) -> void:
	var v := view(g)
	if i < 0 or i >= v.options.size() or not v.options[i][2]: return
	var e: Dictionary = g.event
	g.event = {}
	if _over(g, e): return
	var c: Dictionary = kid(g, e.kid) if e.has("kid") else {}
	var a := at(g, e.get("a", -1))
	var b := at(g, e.get("b", -1))
	var who := Person.any(g, e.get("who", -1))
	match e.k:
		"name":
			var to := a if i == 0 or i == 2 and Rng.chance(g.clans, 0.5) else b
			var other := b if to.id == a.id else a
			c.clan = to.id
			c.name = "%s %s" % [to.name, Lives.short(c)]
			c.born_as = 1 + c.parents.reduce(func(n: int, id: int) -> int: return maxi(n, Person.any(g, id).get("born_as", 1) if Person.any(g, id).get("clan", -1) == to.id else 1), 1)
			note(g, to, "%s bears our name" % Lives.short(c))
			if i < 2:
				content(to, 10)
				content(other, -10)
				push(g, a.id, b.id, 6)
			else: push(g, a.id, b.id, -6)
			Sim.say(g, "The child is called %s." % c.name, "good")
		"grab": _grab(g, c, laid(g, c)[i] if i < 3 else "")
		"moment":
			var o: Array = ClanLore.MOMENTS[e.m].opts[i]
			c.did.append(e.m)
			_do(g, c, o[1])
			if of(g, c): note(g, of(g, c), "%s: %s" % [Lives.short(c), ClanLore.MOMENTS[e.m].title.to_lower()])
			Sim.say(g, "%s: %s" % [Lives.short(c), o[2]], "good")
		"head":
			var old := Person.any(g, e.old)
			var able := Person.any(g, e.able)
			var won := old if i == 0 or i == 2 and Rng.chance(g.clans, 0.5) else able
			a.head = won.id
			if i == 0:
				content(a, 8)
				Lives.loyalty(g, able, -2, "The master went by age")
			elif i == 1:
				rise(g, a, 12)
				Lives.loyalty(g, old, -8, "The master passed over my grey hair")
			else: content(a, -4)
			note(g, a, "%s took the chair at the head of the table" % Lives.short(won))
			Sim.say(g, "%s leads %s from today." % [won.name, _the(a)], "good", won.id)
		"art":
			if i == 0: write(g, a)
			elif i == 1:
				for d: Dictionary in Person.everyone(g): d.insight = minf(100, d.insight + 8)
				content(a, -14)
				g.clans.next = g.time + 12 * Data.DAY
				Sim.say(g, "The book stands on our shelves. The family has not said anything, all of them, at once.", "info")
			else: content(a, -2)
		"rift": _judge(g, a, b, i)
		"lovers":
			var o := Person.any(g, e.other)
			if i == 2:
				for d: Dictionary in [who, o]: Lives.loyalty(g, d, -14, "The master sent us home by different ways")
				Person.change_bond(g, who, o, -20)
				for x: Dictionary in [a, b]: content(x, 5)
				return
			var peace: bool = i == 0 and Rng.chance(g.clans, peace_odds(g, e) / 100.0)
			var was := rift(g, a.id, b.id)
			Lives.wed(g, who, o, true)
			if i == 1:
				push(g, a.id, b.id, was - rift(g, a.id, b.id))
				g.virtue = clampf(g.virtue - 2, -100, 100)
			elif peace:
				push(g, a.id, b.id, -100)
				Sim.say(g, "The two oldest of both houses drank out of one cup, and one of them wept into it. Nobody remembers what it was about.", "good", who.id)
			else:
				push(g, a.id, b.id, was + 15 - rift(g, a.id, b.id))
				for x: Dictionary in [a, b]: content(x, -14)
				Sim.say(g, "Both families came to the wedding, sat with their backs to each other, and left before the soup.", "bad", who.id)
		"great":
			a.great = g.time
			var rest: Array = Person.everyone(g).filter(func(d: Dictionary) -> bool: return d.get("clan", -1) != a.id)
			if i == 0: _split(g, a)
			elif i == 1:
				content(a, -18)
				for d: Dictionary in rest: Lives.loyalty(g, d, 3, "The master looks after the small names too")
			else:
				content(a, 14)
				rise(g, a, 20)
				for d: Dictionary in rest: Lives.loyalty(g, d, -4, "One name on every door")
		"suitor":
			var r: Dictionary = e.recruit
			if i == 0:
				if Rng.chance(g.clans, suit_odds(g, who, r) / 100.0):
					Renown.mark(r, "tale", {}, "A red letter from another mountain")
					g.disciples.append(r)
					Person.change_bond(g, who, r, 50)
					Lives.wed(g, who, r, true)
					Sects.change(g, e.sect, 15, "A wedding between our houses")
				else:
					Sects.change(g, e.sect, -3, "The walk was a short one")
					Sim.say(g, "They came back after a quarter of an hour, by different paths. %s took the good coat home again." % Lives.short(r), "info", who.id)
			elif i == 1:
				g.stock.spirit -= 4
				Sects.change(g, e.sect, 4, "A present, and an excuse")
			else:
				Sects.change(g, e.sect, -4, "Nobody here is given away")
				Lives.loyalty(g, who, 8, "The master did not give me away")
		"basket":
			var o := Person.any(g, who.partner)
			if i == 0: _keep(g, who, o)
			elif i == 1:
				g.stock.rice -= 6
				g.virtue = clampf(g.virtue + 5, -100, 100)
				Sim.say(g, "It was a girl from the ferry, alone, and ashamed, and very hungry. Both of them have a roof now.", "good", who.id)
			else: for d: Dictionary in [who, o]: Lives.loyalty(g, d, -6, "The master sent the basket away")

static func _keep(g: Dictionary, d: Dictionary, o: Dictionary) -> void:
	_ours(g, func() -> void:
		var c := Person.create(g, d.pos)
		c.since = g.time
		c.sign = Zodiac.now(g)
		c.purse = 0.0
		c.loyal = 70.0
		c.mem = []
		c.name = "%s %s" % [surname(d if Rng.chance(g, 0.5) else o), Lives.short(c)]
		c.parents = [d.id, o.id]
		c.found = true
		var pure: Array = ClanLore.BLOODS.keys()
		c.blood = {"k": Rng.pick(g, pure), "v": float(Rng.i(g, 28, 62))} if Rng.chance(g, 0.3) else {"k": "", "v": 0.0}
		g.children.append(c)
		settle(g, c, d, o)
		for p: Dictionary in [d, o]:
			Mind.remember(g, p, "child", "%s was in the basket, and looked at us" % Lives.short(c), 10)
			Person.feel(g, p, "A child in the house", 14, 8)
			Lives.loyalty(g, p, 8, "The master let us keep the child")
		Sim.say(g, "%s and %s have carried the basket home. The child is called %s." % [Lives.short(d), Lives.short(o), c.name], "good", d.id))

static func _judge(g: Dictionary, a: Dictionary, b: Dictionary, i: int) -> void:
	match i:
		0, 1:
			var up := a if i == 0 else b
			var low := b if i == 0 else a
			content(up, 12)
			content(low, -16)
			rise(g, up, 4)
			push(g, a.id, b.id, -18)
			for d: Dictionary in members(g, low.id): Person.feel(g, d, "The master took their side", -7, 4)
			Sim.say(g, "You have spoken for %s. The others have understood you very well." % _the(up), "info")
		2:
			g.stock.rice -= 14
			g.stock.spirit -= 3
			push(g, a.id, b.id, -55)
			for d: Dictionary in members(g, a.id) + members(g, b.id): Person.feel(g, d, "The long table", 7, 3)
			Sim.say(g, "By the third jar they were telling each other whose grandparents had run faster.", "good")
		3:
			var best := func(c: Dictionary) -> Dictionary: return members(g, c.id).reduce(func(x: Dictionary, y: Dictionary) -> Dictionary: return x if Person.might(x) >= Person.might(y) else y)
			var x: Dictionary = best.call(a)
			var y: Dictionary = best.call(b)
			var won := Lives.duel(g, x, y, false)
			var up := a if won.id == x.id else b
			rise(g, up, 8)
			var sore: bool = (y if won.id == x.id else x).traits.has("proud") or Rng.chance(g.clans, 0.3)
			push(g, a.id, b.id, 12 if sore else -40)
			Sim.say(g, "It was not forgotten in the yard. It was only counted." if sore else "They bowed to each other with split lips, and meant it.", "bad" if sore else "good", won.id)

static func _split(g: Dictionary, a: Dictionary) -> void:
	var two := _branch(g, a)
	var c := _found(g, a.name, two[0])
	two[1].clan = c.id
	for k: Dictionary in g.children + Person.everyone(g): if two[0].id in k.parents or two[1].id in k.parents: if k.get("clan", -1) == a.id and k.id != a.head: k.clan = c.id
	c.standing = a.standing * 0.3
	if a.art: c.art = {"bent": a.art.bent, "xp": a.art.xp * 0.5, "open": a.art.open}
	a.standing *= 0.75
	content(a, -10)
	push(g, a.id, c.id, 15)
	note(g, a, "%s went to live behind their own gate" % Region.names(two))
	note(g, c, "%s left the old house with a lamp and a pot" % Region.names(two))
	for d: Dictionary in Person.everyone(g): if d.get("clan", -1) != a.id: Lives.loyalty(g, d, 2, "The master looks after the small names too")
	Sim.say(g, "%s have left the old house with a lamp and a pot. Their gate is forty steps away. It is a beginning." % Region.names(two), "good", two[0].id)
	for d: Dictionary in members(g, a.id) + members(g, c.id): Arts.tally(g, d)

## Whether nobody but the master should answer it.
static func heavy(e: Dictionary) -> bool: return e.k in ["name", "lovers", "great", "head", "suitor", "art"]
