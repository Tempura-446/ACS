class_name Rivalry
## Two who measure themselves by each other 较劲. It begins over something small, goes on for a week or two, and ends in a friendship,
## in respect, or in a feud. Meanwhile both get up earlier. Whoever is near the master is seen at it in the valley, and the master has a
## say. The others find their own way through it, and it is told in a line.
##
## g.duels: {rng, next (no new one before), list, past [[a, b, how, day]]}
## one of them: {a, b, k (see OVER), won [by a, by b], n (beats so far), lean (below 0 apart, above 0 together), at (next beat), since}

const LEAST := 10  ## people there have to be before anybody compares
const BEATS := 4
## What it is over, and the skill that decides it.
const OVER := {
	"combat": "who is the better blade", "alchemy": "whose pills are rounder", "craft": "whose work lasts longer", "qisense": "who hears the mountain first",
	"cook": "whose pot is scraped out first", "farm": "whose field is greener", "talk": "whom people listen to",
}
const TALES := [["race_dawn"], ["race_strap", "race_ahead", "race_praise", "race_bowl"], ["race_strap", "race_ahead", "race_praise", "race_bowl"], ["race_last"]]

static func fresh(g: Dictionary) -> void:
	if g.has("duels"): return
	g.duels = {"rng": hash(int(g.seed) * 211 + 977) & 0xffffffff, "next": int(g.time) + 2 * Data.DAY, "list": [], "past": []}
	if g.time > 0: Person.sift(g)

static func _ours(g: Dictionary, what: Callable) -> void:
	var keep: int = g.rng
	g.rng = g.duels.rng
	what.call()
	g.duels.rng = g.rng
	g.rng = keep

## The one somebody is part of, or {}.
static func of(g: Dictionary, id: int) -> Dictionary:
	if g.has("duels"): for r: Dictionary in g.duels.list: if id in [r.a, r.b]: return r
	return {}

static func between(g: Dictionary, a: int, b: int) -> Dictionary:
	var r := of(g, a)
	return r if r and b in [r.a, r.b] else {}

## Whom somebody measures themselves by, or {}.
static func other(g: Dictionary, d: Dictionary) -> Dictionary:
	var r := of(g, d.id)
	return Person.any(g, r.b if r.a == d.id else r.a) if r else {}

static func over(r: Dictionary) -> String: return OVER[r.k]

static func near(g: Dictionary, r: Dictionary) -> bool: return [r.a, r.b].any(func(id: int) -> bool: return Tray._close(g, id))

static func daily(g: Dictionary) -> void:
	dawn(g)
	if not g.has("duels"): return
	var all: Array = Person.folk(g)
	for r: Dictionary in g.duels.list.duplicate():
		if Person.any(g, r.a).is_empty() or Person.any(g, r.b).is_empty(): g.duels.list.erase(r)
		elif g.time >= r.at: _ours(g, func() -> void: _beat(g, r))
	if all.size() >= LEAST and g.goal >= 4 and g.time >= g.duels.next and g.duels.list.size() < clampi(1 + all.size() / 20, 1, 5): _ours(g, func() -> void: _begin(g, all))

static func _may(g: Dictionary, a: Dictionary, b: Dictionary) -> bool:
	if a.id == b.id or Myself.is_me(a) or Myself.is_me(b) or a.get("spouse", false) or b.get("spouse", false) or absi(int(a.stage) - int(b.stage)) > 1 or a.feud >= 0 or b.feud >= 0: return false
	var v: float = a.bonds.get(b.id, 0.0)
	return v > -30 and v < 40 and not Person.tied(a, b) and of(g, a.id).is_empty() and of(g, b.id).is_empty() and not g.duels.past.any(func(p: Array) -> bool: return a.id in p and b.id in p)

## Of some pairs that could, the one that has the most reason to. Those near the master are looked at oftener.
static func _begin(g: Dictionary, all: Array) -> void:
	g.duels.next = g.time + int(Rng.between(g, 2.0, 4.0) * Data.DAY)
	var dear: Array = all.filter(func(d: Dictionary) -> bool: return Cast.close(g, d))
	var best := []
	var most := 0.0
	for i in 40:
		var a: Dictionary = Rng.pick(g, dear if dear and i % 2 else all)
		var b: Dictionary = Rng.pick(g, all)
		if not _may(g, a, b): continue
		var v := 1.0 - Person.click(a, b) + (0.5 if a.stage == b.stage else 0.0) + (0.4 if a.traits.has("proud") or b.traits.has("proud") else 0.0) + (0.3 if a.path != "" and a.path == b.path else 0.0) + (0.5 if a in dear else 0.0) + Rng.between(g, 0, 0.5)
		if v > most:
			most = v
			best = [a, b]
	if best: start(g, best[0], best[1])

static func start(g: Dictionary, a: Dictionary, b: Dictionary) -> Dictionary:
	# It is about what both of them are good at.
	var k := "combat"
	var high := -1.0
	for s: String in OVER:
		var v := minf(a.skills.get(s, 0), b.skills.get(s, 0))
		if v > high:
			high = v
			k = s
	var r := {"a": a.id, "b": b.id, "k": k, "won": [0, 0], "n": 0, "lean": (1 if Person.click(a, b) > 0.5 else 0) - (1 if a.traits.has("proud") and b.traits.has("proud") else 0), "at": int(g.time), "since": int(g.time)}
	g.duels.list.append(r)
	return r

static func _beat(g: Dictionary, r: Dictionary) -> void:
	var a := Person.find(g, r.a)
	var b := Person.find(g, r.b)
	r.at = g.time + Data.DAY
	# Both have to be here and on their feet.
	if a.is_empty() or b.is_empty() or a.downed or b.downed or g.raiding or g.raid_warned: return
	var asked := near(g, r)
	if asked and g.event: return
	r.at = g.time + int(Rng.between(g, 1.5, 2.5) * Data.DAY)
	var first := true
	if r.n:
		first = Rng.chance(g, clampf(0.5 + (a.skills.get(r.k, 0) - b.skills.get(r.k, 0)) * 0.06, 0.2, 0.8))
		r.won[0 if first else 1] += 1
	# It is told from the side of whoever is ahead.
	var who := a if first else b
	var low := b if first else a
	var step: int = mini(r.n, BEATS - 1)
	r.n += 1
	if asked:
		Tales.begin(g, TALES[step], {"who": who.id, "other": low.id})
		return
	r.lean += Rng.i(g, -2, 2)
	if step == BEATS - 1: end(g, r)

## Nobody said anything, or somebody else said it: then it goes the way it goes. The number of an answer that can be given.
static func drift(g: Dictionary, v: Dictionary) -> int:
	var out := [0]
	_ours(g, func() -> void: out[0] = Rng.pick(g, range(v.options.size()).filter(func(i: int) -> bool: return v.options[i][2])))
	return out[0]

## What the master said to it. o: {race, settle} of the answer, see Tales.
static func answer(g: Dictionary, e: Dictionary, o: Dictionary) -> void:
	var r := between(g, e.who, e.get("other", -1))
	if r.is_empty(): return
	r.lean += o.get("race", 0)
	if o.get("settle", false): end(g, r)

static func end(g: Dictionary, r: Dictionary) -> void:
	g.duels.list.erase(r)
	var a := Person.any(g, r.a)
	var b := Person.any(g, r.b)
	var v: float = a.bonds.get(b.id, 0.0)
	var how: String = "friend" if r.lean >= 2 else ("foe" if r.lean <= -2 else "even")
	var said := ""
	match how:
		"friend":
			Person.change_bond(g, a, b, maxf(12, 62 - v))
			for x: Array in [[a, b], [b, a]]: Mind.remember(g, x[0], "friend", "Nobody knows my work as well as %s does" % Lives.short(x[1]), 10, x[1].id)
			said = "%s and %s have stopped counting. Now they cannot be found without each other."
		"foe":
			Person.change_bond(g, a, b, minf(-12, -62 - v))
			for x: Array in [[a, b], [b, a]]:
				Mind.remember(g, x[0], "rival", "%s would do anything to be ahead of me" % Lives.short(x[1]), -9, x[1].id)
				x[0].feud = x[1].id
			said = "%s and %s do not even count any more. Each only waits for the other to fall."
		_:
			Person.change_bond(g, a, b, clampf(25 - v, 0, 60))
			said = "%s and %s have bowed to each other. Both know now how good they are."
	for d: Dictionary in [a, b]: d.insight = minf(100, d.insight + (4 if how == "foe" else 10))
	g.duels.past.append([a.id, b.id, how, int(g.time / Data.DAY)])
	if g.duels.past.size() > 40: g.duels.past.pop_front()
	Sim.say(g, said % [a.name, b.name], "bad" if how == "foe" else ("good" if near(g, r) else "small"), a.id)

# --- what is only worth a word ---

const WORD := {"friend": "%d new friendships", "layer": "%d a layer further", "learn": "%d arts begun", "mark": "%d marks set", "aim": "%d small wishes fulfilled", "rank": "%d new robes", "pill": "%d pills from the fire", "armed": "%d armed by our forge", "away": "%d gone for a walk of several days"}

## Small news. Among many, only what concerns those near the master is told one by one. The rest is counted, and told at dawn.
static func murmur(g: Dictionary, kind: String, text: String, tone := "info", who := -1) -> void:
	if not Crowd.many(g) or who >= 0 and (Tray._close(g, who) or Person.any(g, who).get("mine", false)):
		Sim.say(g, text, tone, who)
		return
	g.murmur = g.get("murmur", {})
	g.murmur[kind] = g.murmur.get(kind, 0) + 1
	Sim.keep(g, text, tone, who)

static func dawn(g: Dictionary) -> void:
	var m: Dictionary = g.get("murmur", {})
	if m.is_empty(): return
	Sim.say(g, "Yesterday on the mountain: %s." % ", ".join(WORD.keys().filter(func(k: String) -> bool: return m.has(k)).map(func(k: String) -> String: return WORD[k] % m[k])), "info")
	g.murmur = {}
