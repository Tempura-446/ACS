class_name Stars
## The star terrace 观星台. Where one stands, the sky turns to us: every few days a sign comes up and lies over the valley for a
## while. Whoever keeps the terrace reads by night what is on its way, and each sign can be wrestled with once.
## Everything is kept in `g.stars`, with a random stream of its own.

const ROOM := "stars"
const COST := 6  ## spirit stones for one attempt
const AGE := 3  ## years a failed attempt takes from whoever reached up
## days: how long it lies over us. The other numbers are read by `sum`, the way fate cards are.
const SIGNS := {
	"pearls": {"name": "Five planets in a row", "han": "五星连珠", "good": true, "days": 3, "qi": 25, "text": "Five lights stand in one line, like beads on a thread. Qi comes to whoever sits still"},
	"scholar": {"name": "The Scholar's Star", "han": "文曲高照", "good": true, "days": 3, "insight": 4, "text": "The Scholar's Star is bright. Things that were hard yesterday are plain today"},
	"phoenix": {"name": "The Red Phoenix moves", "han": "红鸾星动", "good": true, "days": 2, "mood": 8, "bond": 15, "text": "The Red Phoenix has moved. People are kind to each other for no reason, and two of them more than kind"},
	"shower": {"name": "A rain of stars", "han": "星落如雨", "good": true, "days": 1, "ore": 8, "star": 1, "text": "Stars fall like rain. By morning there is iron lying about in the grass"},
	"wealth": {"name": "The Star of Wealth", "han": "财星入库", "good": true, "days": 4, "coin": 25, "text": "The Star of Wealth has come indoors. Whatever we sell goes for more"},
	"crown": {"name": "The Purple Star is clear", "han": "紫微明朗", "good": true, "days": 4, "take": 12, "text": "The star of emperors shines clear and steady. Blows aimed at us land a little beside"},
	"jupiter": {"name": "Jupiter overhead", "han": "岁星当头", "good": true, "days": 4, "work": 15, "text": "Jupiter stands right overhead. Every kind of work goes easily"},
	"comet": {"name": "A comet", "han": "彗星扫空", "good": false, "days": 5, "raid": 1.35, "text": "A comet drags its broom across the sky. Whoever attacks in these days comes in greater numbers"},
	"mars": {"name": "Mars in the Heart", "han": "荧惑守心", "good": false, "days": 3, "demon": 0.18, "text": "Mars has stopped in the Heart and will not go. Inner demons grow"},
	"dog": {"name": "The Dog eats the sun", "han": "天狗食日", "good": false, "days": 2, "qi": -25, "text": "The Dog has bitten into the sun. Qi runs thin"},
	"wolf": {"name": "The Greedy Wolf", "han": "贪狼入户", "good": false, "days": 2, "steal": 0.12, "text": "The Greedy Wolf has come in at the door. Things go missing from the store room"},
	"moon": {"name": "Dust on the moon", "han": "太阴蒙尘", "good": false, "days": 3, "mood": -7, "work": -10, "text": "The moon looks as if nobody had wiped it. Everybody sighs, and nothing gets done"},
	"killer": {"name": "Seven Killings", "han": "七杀照命", "good": false, "days": 4, "break": -15, "ward": -15, "text": "Seven Killings shines on us. It is a bad time for a breakthrough, and a worse one for a tribulation"},
	"venus": {"name": "Venus by day", "han": "太白昼见", "good": false, "days": 3, "hit": -12, "text": "Venus can be seen at noon. Our blades are blunt, and nobody knows why"},
}
## What can be tried: [name, han, what it does, how likely before anything else, for good signs or bad ones: 1, -1 or 0].
const WAYS := {
	"away": ["Push it aside", "移星", "It passes us by", 38, -1],
	"late": ["Hold it back", "延星", "It comes five days later", 62, 0],
	"call": ["Call it down tonight", "引星", "It comes at once", 58, 1],
	"long": ["Ask it to stay", "留星", "It stays twice as long", 48, 1],
	"swap": ["Change it for another", "换斗", "Another sign takes its place, good or bad", 54, 0],
}

static func fresh(g: Dictionary) -> void:
	if not g.has("stars"): g.stars = {"rng": hash(int(g.seed) * 83 + 3500) & 0xffffffff, "list": [], "on": {}, "who": -1, "n": 1, "seen": 0, "turned": 0, "failed": 0, "night": -1, "last": ""}

static func grade(g: Dictionary) -> int: return Works.best(g.get("rooms", []), ROOM) if g.away.is_empty() else Works.best(g.away.get("rooms", []), ROOM)

static func find(g: Dictionary, id: int) -> Dictionary:
	for x: Dictionary in g.stars.list: if x.id == id: return x
	return {}

# --- who keeps the terrace ---

static func eye(d: Dictionary) -> int:
	return roundi(d.stage * 3 + Stats.edge(d, "sense") * 2.5 + d.skills.qisense + d.skills.lore * 0.5 + d.insight * 0.1)

static func readers(g: Dictionary) -> Array:
	var out: Array = g.disciples.filter(func(d: Dictionary) -> bool: return d.stage >= 1 and not d.downed)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return eye(a) > eye(b) or eye(a) == eye(b) and a.id < b.id)
	return out

## Whoever was chosen, and if they are away, whoever sees best.
static func reader(g: Dictionary) -> Dictionary:
	var all := readers(g)
	for d: Dictionary in all: if d.id == g.stars.who: return d
	return all[0] if all else {}

static func read_odds(g: Dictionary) -> int:
	var d := reader(g)
	return clampi(38 + eye(d) + 8 * (grade(g) - 1), 10, 97) if d else 0

# --- what lies over us ---

## All that the sky, the things from above and those who came down add up to in one thing.
static func sum(g: Dictionary, what: String) -> float:
	var v := 0.0
	if g.has("stars") and g.stars.on: v += float(SIGNS[g.stars.on.id].get(what, 0.0))
	return v + Upper.sum(g, what)

## A share more or less, 1 without a sign.
static func times(g: Dictionary, what: String) -> float:
	return SIGNS[g.stars.on.id].get(what, 1.0) if g.has("stars") and g.stars.on else 1.0

## How far ahead the terrace looks: signs that are on their way.
static func far(g: Dictionary) -> int: return grade(g) + 1

static func _draw(g: Dictionary, at: int) -> Dictionary:
	var s: Dictionary = g.stars
	var bad: bool = Rng.chance(s, 0.52) and g.upper.throne != "leave"
	var taken: Array = s.list.map(func(x: Dictionary) -> String: return x.id_) + [s.last]
	var pool: Array = SIGNS.keys().filter(func(k: String) -> bool: return SIGNS[k].good != bad and k not in taken)
	var x := {"id": s.n, "id_": Rng.pick(s, pool), "at": at, "known": g.upper.throne == "sit", "tried": false, "days": 0.0}
	x.days = float(SIGNS[x.id_].days)
	s.n += 1
	return x

static func _fill(g: Dictionary) -> void:
	var s: Dictionary = g.stars
	while s.list.size() < far(g):
		var from: float = g.time + 2 * Data.DAY
		if s.on: from = maxf(from, s.on.until)
		for x: Dictionary in s.list: from = maxf(from, x.at + x.days * Data.DAY)
		s.list.append(_draw(g, int(from) + Rng.i(s, 3, 6) * Data.DAY))
	s.list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at < b.at)

static func hourly(g: Dictionary) -> void:
	var s: Dictionary = g.stars
	if s.on and g.time >= s.on.until:
		Sim.say(g, "The sign has passed: %s." % SIGNS[s.on.id].name, "info")
		s.on = {}
	if not grade(g):
		if s.list: s.list = []
		return
	_fill(g)
	if int(Brain.hour(g)) == 22: _read(g)
	if s.on or g.time < s.list[0].at: return
	_rise(g, s.list.pop_front())

static func _rise(g: Dictionary, x: Dictionary) -> void:
	var s: Dictionary = g.stars
	var k: Dictionary = SIGNS[x.id_]
	s.on = {"id": x.id_, "until": g.time + int(x.days * Data.DAY)}
	s.last = x.id_
	s.seen += 1
	Sim.say(g, "%s. %s." % [k.name, k.text], "good" if k.good else "bad")
	if k.has("mood"): for d: Dictionary in Person.everyone(g): Person.feel(g, d, k.name, k.mood, x.days)
	if k.has("ore"): g.stock.ore += k.ore
	if k.has("star"): g.star += k.star
	if k.has("bond"):
		var some: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return d.partner < 0)
		if some.size() > 1:
			var a: Dictionary = Rng.pick(s, some)
			var b: Dictionary = Rng.pick(s, some.filter(func(d: Dictionary) -> bool: return d.id != a.id))
			Person.change_bond(g, a, b, k.bond)
			Sim.say(g, "%s and %s stood on the wall and looked at it together." % [Lives.short(a), Lives.short(b)], "good")
	if k.has("steal"):
		var n := mini(30, int(g.stock.spirit * k.steal))
		g.stock.spirit -= n
		if n: Sim.say(g, "%d spirit stones are missing, and no lock is broken." % n, "bad")

## Once a night: the next sign nobody has made out yet.
static func _read(g: Dictionary) -> void:
	var s: Dictionary = g.stars
	var day := int(g.time / Data.DAY)
	if s.night == day or g.enemies: return
	s.night = day
	if g.stars.on.get("id", "") == "scholar": for d: Dictionary in g.disciples: d.insight = minf(100, d.insight + SIGNS.scholar.insight)
	var d := reader(g)
	if d.is_empty() or Sim.valley_sky(g) != "clear" and Rng.chance(s, 0.5): return
	for x: Dictionary in s.list:
		if x.known: continue
		if Rng.chance(s, read_odds(g) / 100.0):
			x.known = true
			Stats.grow(d, "sense", 0.15)
			d.insight = minf(100, d.insight + 1)
			Sim.say(g, "%s has read the sky: %s, in %d days." % [d.name, SIGNS[x.id_].name, maxi(1, ceili((x.at - g.time) / float(Data.DAY)))], "good" if SIGNS[x.id_].good else "bad", d.id)
		return

# --- turning it ---

static func ways(x: Dictionary) -> Array:
	var side := 1 if SIGNS[x.id_].good else -1
	return WAYS.keys().filter(func(k: String) -> bool: return WAYS[k][4] in [0, side])

static func why(g: Dictionary, way: String) -> Array:
	var d := reader(g)
	var out := [["To begin with", WAYS[way][3]]]
	if d.is_empty(): return out
	out.append([Cultivation.title(d), (d.stage - 4) * 3])
	out.append(["Will %d" % Stats.of(d, "will"), roundi(Stats.edge(d, "will") * 1.5)])
	out.append(["Sense %d" % Stats.of(d, "sense"), roundi(Stats.edge(d, "sense") * 1.5)])
	if grade(g) > 1: out.append(["A higher terrace", 8 * (grade(g) - 1)])
	if g.upper.gifts.has("needle"): out.append([Upper.GIFTS.needle.name, 15])
	if g.upper.throne == "sit": out.append(["Our name is written up there", 20])
	if d.demon >= 20: out.append(["Inner demon %d" % d.demon, -int(d.demon * 0.2)])
	return out.filter(func(w: Array) -> bool: return w[1] != 0)

static func odds(g: Dictionary, way: String) -> int: return Mind.total(why(g, way), 5, 88)

static func problem(g: Dictionary, x: Dictionary) -> String:
	if War.on(g) or Roam.on(g): return "Not while you are away"
	if not grade(g): return "Needs a star terrace"
	if x.is_empty() or not x.known: return "Nobody has made it out yet"
	if x.tried: return "It has been tried once, and the sky remembers"
	var d := reader(g)
	if d.is_empty() or d.stage < 4: return "It takes somebody at Foundation"
	if d.hp < Person.max_hp(d) * 0.5: return "%s is wounded" % Lives.short(d)
	if g.stock.spirit < COST: return "Needs %d spirit stones" % COST
	return ""

## Reach up and move it. Returns "" when nothing was tried, "good" or "bad".
static func turn(g: Dictionary, id: int, way: String) -> String:
	var x := find(g, id)
	if problem(g, x) or way not in ways(x): return ""
	var s: Dictionary = g.stars
	var d := reader(g)
	var name: String = SIGNS[x.id_].name
	g.stock.spirit -= COST
	x.tried = true
	g.fx.append({"kind": "rise", "pos": d.pos, "who": d.id, "el": "water", "big": true})
	if not Rng.chance(s, odds(g, way) / 100.0):
		s.failed += 1
		d.hp = maxf(5, d.hp - Person.max_hp(d) * 0.35)
		d.demon = minf(100, d.demon + 6)
		d.born -= AGE * Data.YEAR
		x.days = x.days * 0.5 if SIGNS[x.id_].good else x.days * 1.5
		Sim.say(g, "%s reached for %s, and the sky pushed back. Three years are gone, and it will %s." % [d.name, name, "not stay long" if SIGNS[x.id_].good else "stay longer"], "bad", d.id)
		return "bad"
	s.turned += 1
	Stats.grow(d, "will", 0.4)
	match way:
		"away": s.list.erase(x)
		"late": x.at += 5 * Data.DAY
		"call":
			s.list.erase(x)
			s.on = {}
		"long": x.days *= 2
		"swap":
			var other := _draw(g, x.at)
			other.known = true
			other.tried = true
			s.list[s.list.find(x)] = other
			name = "%s for %s" % [name, SIGNS[other.id_].name]
	Sim.say(g, {"away": "%s stood on the terrace until dawn, and %s went by to the north.", "late": "%s has held back %s for five days.", "call": "%s has called down %s.", "long": "%s has asked %s to stay, and it will.", "swap": "%s has changed %s."}[way] % [d.name, name], "good", d.id)
	if way == "call": _rise(g, x)
	_fill(g)
	return "good"

# --- what else can be seen from up there ---

## Everything that is on its way and has a date: [text, days, tone].
static func ahead(g: Dictionary) -> Array:
	var out := []
	var n := grade(g)
	if not n: return out
	var days := func(at: float) -> int: return maxi(0, ceili((at - g.time) / float(Data.DAY)))
	if g.next_raid > g.time and g.next_raid - g.time < (4 + 3 * n) * Data.DAY:
		var who := "Somebody will attack us"
		if n >= 2: who = "Beasts will come down on us" if g.raid_kind == "beast" else ("The %s will march on us" % Sects.ALL[g.raid_sect].name if g.raid_sect else "Fighters will march on us")
		if n >= 3 and g.raid_kind == "siege": who = "The %s will lay siege to us" % Sects.ALL[g.raid_sect].name if g.raid_sect else "We will be besieged"
		out.append([who, days.call(g.next_raid), "bad"])
	if g.age: out.append(["The %s ends" % Endless.AGES[g.age.id].name, days.call(g.age.until), "info"])
	if g.concord.get("next", 0) > g.time: out.append(["All sects sit down together", days.call(g.concord.next), "info"])
	if g.upper.turn_at > g.time: out.append(["The islands above drift apart and find new neighbours", days.call(g.upper.turn_at), "info"])
	out.sort_custom(func(a: Array, b: Array) -> bool: return a[1] < b[1])
	return out
