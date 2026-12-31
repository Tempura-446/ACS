class_name Cast
## People one remembers 人物. How close somebody is to the master 亲近, what they were before the mountain and how that ends 身世,
## the small habits one notices about them 癖好, an hour spent together 相处, and the book in which a life is kept 列传.
##
## A person has `inner`: plain (a number in Origins.PLAIN), quirk, saw, love, hate, knows [kinds of company tried], trust 0 to 100,
## k (their story in Origins.LIST, "" until it begins), sect, n (chapters told), did [[tale, option]], lean (what earlier answers are
## worth on the last day), at (last chapter), end, eye (the master keeps an eye on them), met (the last day in company).
## g.cast: {rng, next (chapter), told {story: how often}, book [lives], day, used}. All dice are of its own.

const STEPS := [20, 45, 75]  ## closeness at which each chapter is told
const WORDS := ["A stranger to you", "Knows you a little", "Talks freely with you", "Trusts you", "Would tell you anything"]
const APART := 2.5  ## days between two chapters, whoever tells them
const REST := 3  ## days before the same person goes on
const HOURS := 2  ## times a day the master has an hour for somebody
const EYES := 8  ## people the master can keep an eye on, besides their own pupils
const LIVES := 40  ## lives the book holds
const GAIN := [12.0, 7.0, 2.0]  ## closeness from company they love, like well enough, or sit through

static func fresh(g: Dictionary) -> void:
	if g.has("cast"): return
	g.cast = {"rng": hash(int(g.seed) * 61 + 2101) & 0xffffffff, "next": g.time + Data.DAY, "told": {}, "book": [], "day": -1, "used": 0}
	for d: Dictionary in Person.everyone(g):
		# The day somebody came was not written down before 2.1, but the first thing they remember of us was.
		if not d.has("since"): d.since = d.story[0].t if d.get("story", []) else d.mem[0].t if d.mem else 0
		if d.has("inner") or Myself.is_me(d): continue
		# Whoever has been here for long is no stranger.
		of(g, d).trust = clampf((d.loyal - 50) * 0.3, 0, 15) + (8.0 if Lineage.is_me(g, d.master) else 0.0) if g.time - d.get("since", g.time) > 5 * Data.DAY else 0.0

static func _ours(g: Dictionary, what: Callable) -> void:
	var keep: int = g.rng
	g.rng = g.cast.rng
	what.call()
	g.cast.rng = g.rng
	g.rng = keep

## Who somebody is follows from their number and face, so it needs no dice and is the same however late one asks.
static func of(g: Dictionary, d: Dictionary) -> Dictionary:
	if d.has("inner"): return d.inner
	var h := absi(hash([int(g.seed), int(d.id), int(d.look), "inner"]))
	var ways: Array = Origins.TIME.keys()
	var love := h / 7 % ways.size()
	d.inner = {"plain": h % Origins.PLAIN.size(), "quirk": Origins.QUIRKS.keys()[h / 31 % Origins.QUIRKS.size()], "saw": false, "love": ways[love], "hate": ways[(love + 1 + h / 97 % (ways.size() - 1)) % ways.size()],
		"knows": [], "trust": 0.0, "k": "", "sect": "", "n": 0, "did": [], "lean": 0, "at": -99999, "end": "", "eye": false, "met": -1}
	return d.inner

## Children of the mountain have no life before it, and neither has a root that learned to walk.
static func has_past(d: Dictionary) -> bool:
	return d.parents.is_empty() and not d.get("mine", false) and not d.traits.any(func(t: String) -> bool: return t in ["beastborn", "herbborn", "treeborn", "toolborn", "lotusborn", "twicelived"])

# --- closeness ---

static func warm(g: Dictionary, d: Dictionary, v: float) -> void:
	if Myself.is_me(d) or not g.has("cast"): return
	var i := of(g, d)
	i.trust = clampf(i.trust + v, 0, 100)

static func trust(g: Dictionary, d: Dictionary) -> float: return of(g, d).trust

static func step(v: float) -> int:
	var n := 0 if v < 8 else 1
	for s: int in STEPS: if v >= s: n += 1
	return n

static func word(g: Dictionary, d: Dictionary) -> String: return WORDS[step(trust(g, d))]

static func pupil(g: Dictionary, d: Dictionary) -> bool: return Lineage.is_me(g, d.master)

## The ones that stand out: the master's own pupils, and whoever the master keeps an eye on.
static func close(g: Dictionary, d: Dictionary) -> bool:
	return not Myself.is_me(d) and (d.get("inner", {}).get("eye", false) or pupil(g, d))

static func circle(g: Dictionary) -> Array:
	var out: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return close(g, d))
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return trust(g, a) > trust(g, b) if trust(g, a) != trust(g, b) else a.id < b.id)
	return out

static func watched(g: Dictionary) -> int:
	return Person.folk(g).filter(func(d: Dictionary) -> bool: return d.get("inner", {}).get("eye", false)).size()

static func watch(g: Dictionary, d: Dictionary) -> bool:
	var i := of(g, d)
	if not i.eye and watched(g) >= EYES: return false
	i.eye = not i.eye
	return true

static func _low(s: String) -> String: return s[0].to_lower() + s.substr(1)

## The latest thing that happened to somebody, in one line.
static func news(g: Dictionary, d: Dictionary) -> String:
	if d.mem and g.time - d.mem[-1].t < 1.5 * Data.DAY: return d.mem[-1].text
	if d.plan: return "Has set their heart on this: %s" % _low(Plans.name_of(g, d))
	return "Nothing new, and seems content with that" if d.mood >= 50 else "Nothing new, and does not look happy about it"

## People one has not got to know, and why one might: [person, reason]. Different every time somebody is chosen.
static func worth(g: Dictionary) -> Array:
	var all: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return not close(g, d))
	if all.is_empty(): return []
	var out := []
	var add := func(d: Dictionary, why: String) -> void: if d and out.size() < 4 and not out.any(func(x: Array) -> bool: return x[0].id == d.id): out.append([d, why])
	var top := func(v: Callable, least: float) -> Dictionary:
		var best := {}
		var most := least
		for d: Dictionary in all:
			var x: float = v.call(d)
			if x > most:
				most = x
				best = d
		return best
	add.call(top.call(func(d: Dictionary) -> float: return trust(g, d) - STEPS[of(g, d).n] if of(g, d).n < 3 and has_past(d) else -99.0, -6.0), "Seems to have something to tell you")
	add.call(top.call(func(d: Dictionary) -> float: return 30.0 - d.loyal, 0.0), "Is thinking of the road out")
	add.call(top.call(func(d: Dictionary) -> float: return d.kills, 2.0), "Has stood between us and trouble more than once")
	add.call(top.call(func(d: Dictionary) -> float: return Person.friends(d), 2.0), "Everybody's friend")
	add.call(top.call(func(d: Dictionary) -> float: return Admission.worth(d), -99.0), "More gifted than most, and nobody has said so")
	add.call(top.call(func(d: Dictionary) -> float: return d.get("since", 0), 0.0), "Newly come, and still finding the well")
	return out

# --- an hour together ---

static func left(g: Dictionary) -> int:
	return HOURS - (g.cast.used if g.cast.day == int(g.time / Data.DAY) else 0)

static func time_problem(g: Dictionary, k: String, d: Dictionary) -> String:
	var m := Myself.here(g)
	if m.is_empty(): return "You are not at home"
	if m.downed: return "You cannot stand"
	if Myself.shut(g): return "You are behind closed doors"
	if not g.disciples.has(d): return "They are away"
	if g.enemies: return "Not while we are under attack"
	if d.downed: return "They cannot stand"
	if of(g, d).met == int(g.time / Data.DAY): return "You have had your hour together today"
	if left(g) <= 0: return "You have no more time for company today"
	if m.task.get("kind", "") == "hand": return "You are on your way to somebody"
	if not Sim.can_afford(g, Origins.TIME[k].cost): return "Needs %s" % Sim.cost_text(Origins.TIME[k].cost)
	return ""

## The master goes to find them. What comes of it happens there.
static func spend(g: Dictionary, k: String, d: Dictionary) -> bool:
	if time_problem(g, k, d): return false
	Sim.pay(g, Origins.TIME[k].cost)
	var day := int(g.time / Data.DAY)
	g.cast.used = g.cast.used + 1 if g.cast.day == day else 1
	g.cast.day = day
	of(g, d).met = day
	Brain._start(g, Myself.here(g), "hand", Vector2i(d.pos.round()), 24, {"with": d.id, "hand": k})
	return true

## Finds them wherever they have got to, and has them sit down as well. Returns whether the hour has begun.
static func sit(g: Dictionary, m: Dictionary, t: Dictionary) -> bool:
	if t.get("sat", false): return true
	var d := Person.find(g, t.with)
	if d.is_empty() or d.downed:
		t.left = 0
		return false
	if m.pos.distance_to(d.pos) > 2.3 and t.get("tries", 0) < 12:
		t.tries = t.get("tries", 0) + 1
		t.path = World.path(g, m.pos, Vector2i(d.pos.round()))
		return false
	t.sat = true
	if d.task.get("kind", "") not in ["sleep", "fight", "flee", "eat"]:
		d.task = {"kind": "chat", "with": m.id, "met": true, "lead": false, "pos": Vector2i(d.pos.round()), "left": t.left + 2, "path": [], "room": -1}
	return true

## How much they like it: 0 they love it, 1 well enough, 2 not at all.
static func taste(g: Dictionary, d: Dictionary, k: String) -> int:
	var i := of(g, d)
	return 0 if k == i.love else 2 if k == i.hate else 1

static func done(g: Dictionary, m: Dictionary, k: String, d: Dictionary) -> void:
	var i := of(g, d)
	var way: Dictionary = Origins.TIME[k]
	var t := taste(g, d, k)
	if k not in i.knows: i.knows.append(k)
	warm(g, d, GAIN[t])
	Person.feel(g, d, ["The best hour of the week", "An hour with the master", "A long hour with the master"][t], [10, 6, 1][t] + way.plus.get("mood", 0), 2)
	if t < 2:
		Lives.loyalty(g, d, 3 - t, "The master had time for me")
		Person.change_bond(g, m, d, 5 - t * 2)
	if t == 0: Mind.remember(g, d, "master", "An hour with the master, and nobody wanted anything", 7, m.id)
	d.demon = clampf(d.demon + way.plus.get("demon", 0), 0, 100)
	d.insight = minf(100, d.insight + way.plus.get("learn", 0))
	if way.plus.has("rest"): for x: Dictionary in [m, d]: x.rest = minf(100, x.rest + way.plus.rest)
	g.fx.append({"pos": d.pos, "kind": "mutter", "who": d.id, "text": way.says[t]})
	Sim.say(g, "An hour with %s. %s." % [d.name, ["They love this, and were sorry to stop", "They enjoyed it", "This is not for them, but they stayed"][t]], "good" if t < 2 else "info", d.id)
	if not i.saw and Rng.chance(g, 0.5): notice(g, d)

# --- habits ---

## The first time one sees somebody do the thing they always do.
static func notice(g: Dictionary, d: Dictionary) -> void:
	of(g, d).saw = true
	Sim.say(g, Origins.QUIRKS[of(g, d).quirk].notice % Lives.short(d), "info", d.id)

static func _habit(g: Dictionary) -> void:
	var up: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not Myself.is_me(d) and not d.downed and d.task.get("kind", "") not in ["sleep", "fight", "flee", "chat", "spar", "teach"])
	if up.is_empty(): return
	var near: Array = up.filter(func(d: Dictionary) -> bool: return close(g, d))
	var d: Dictionary = Rng.pick(g, near if near and Rng.chance(g, 0.5) else up)
	var q: Dictionary = Origins.QUIRKS[of(g, d).quirk]
	g.fx.append({"pos": d.pos, "kind": "mutter", "who": d.id, "text": q.say})
	if q.self: Person.feel(g, d, "Did what they always do", q.self, 1)
	for res: String in q.gain: g.stock[res] += q.gain[res]
	if q.near:
		for o: Dictionary in g.disciples:
			if o.id == d.id or Myself.is_me(o) or o.pos.distance_to(d.pos) > 5: continue
			Person.feel(g, o, ("%s made me smile" if q.near > 0 else "%s is doing it again") % Lives.short(d), q.near, 1)
			break
	if not of(g, d).saw: notice(g, d)

# --- what they were ---

static func ready(g: Dictionary, d: Dictionary) -> bool:
	var i := of(g, d)
	return i.n < 3 and i.trust >= STEPS[i.n] and g.time - i.at >= REST * Data.DAY and not d.downed and has_past(d)

static func hourly(g: Dictionary) -> void:
	var h := int(Brain.hour(g))
	if h < 8 or h > 20 or War.on(g): return
	_ours(g, func() -> void:
		if not g.enemies and Rng.chance(g, 0.22): _habit(g)
		if g.time < g.cast.next or Karma._busy(g) or g.raid_warned or Myself.shut(g) or Myself.here(g).is_empty() or g.time - g.get("heard", -9999) < 4 * Data.HOUR: return
		var them: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not Myself.is_me(d) and ready(g, d))
		if them.is_empty(): return
		them.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return trust(g, a) > trust(g, b) if trust(g, a) != trust(g, b) else a.id < b.id)
		tell(g, them[0]))

## The next chapter of somebody's life.
static func tell(g: Dictionary, d: Dictionary) -> void:
	var i := of(g, d)
	if not i.k: _begin(g, d)
	i.at = g.time
	g.cast.next = g.time + int(APART * Data.DAY)
	Tales.begin(g, ["past_%s%d" % [i.k, i.n + 1]], {"who": d.id, "sect": i.sect})

## No two people in the house carry the same story, and none is heard twice while another is left.
static func _begin(g: Dictionary, d: Dictionary) -> void:
	var i := of(g, d)
	var held := Person.everyone(g).map(func(o: Dictionary) -> String: return o.get("inner", {}).get("k", ""))
	var all: Array = Origins.LIST.keys()
	var open: Array = all.filter(func(k: String) -> bool: return k not in held)
	if open.is_empty(): open = all
	var least: int = open.reduce(func(v: int, k: String) -> int: return mini(v, g.cast.told.get(k, 0)), 9999)
	i.k = Rng.pick(g, open.filter(func(k: String) -> bool: return g.cast.told.get(k, 0) == least))
	g.cast.told[i.k] = g.cast.told.get(i.k, 0) + 1
	if Origins.LIST[i.k].sect:
		var dark: Array = g.sects.keys().filter(func(s: String) -> bool: return Sects.ALL[s].side < 0)
		i.sect = Rng.pick(g, dark if dark and i.k == "ash" else g.sects.keys())

static func percent(g: Dictionary, d: Dictionary) -> int:
	var i := of(g, d)
	return clampi(roundi(12 + i.trust * 0.55 + i.lean), 10, 95)

## Called by Tales for the parts of an answer that only concern the two of them.
static func answer(g: Dictionary, d: Dictionary, o: Dictionary) -> void:
	warm(g, d, o.get("close", 0))
	of(g, d).lean += o.get("lean", 0)
	if o.has("end"): _end(g, d, o.end)

## Called by Tales when an answer to a chapter was chosen.
static func chose(g: Dictionary, id: String, d: Dictionary, n: int) -> void:
	var i := of(g, d)
	if not i.k: i.k = id.trim_prefix("past_").left(-1)
	i.did.append([id, n])
	i.n += 1

static func ending(d: Dictionary) -> Dictionary:
	var i: Dictionary = d.get("inner", {})
	return Origins.LIST[i.k].ends[i.end] if i.get("end", "") else {}

static func _end(g: Dictionary, d: Dictionary, end: String) -> void:
	of(g, d).end = end
	var x := ending(d)
	Arts.tally(g, d)
	d.hp = minf(d.hp, Person.max_hp(d))
	Mind.remember(g, d, "pride", "The master was there on the last day of it", 9)
	Might.stir(d, "past")
	Sim.say(g, "%s will be known by another name now: %s." % [d.name, x.name], "good", d.id)
	g.event = {"id": "cast", "who": d.id}

## What the last chapter leaves on somebody for good.
static func sums(d: Dictionary) -> Dictionary: return ending(d).get("plus", {})

static func view(g: Dictionary) -> Dictionary:
	var d := Person.any(g, g.event.who)
	var x := ending(d)
	return {"title": x.name, "text": x.text, "options": [["Write it in the book of lives", "%s, from now on: %s" % [Lives.short(d), Items.stat_text(x.plus)], true]]}

static func choose(g: Dictionary, _i: int) -> void: g.event = {}

# --- the book of lives ---

## A life in a few plain sentences, oldest first.
static func life(g: Dictionary, d: Dictionary) -> Array:
	var i := of(g, d)
	var out := []
	if has_past(d): out.append("%s. Came to the mountain on day %d, aged %d." % [Origins.PLAIN[i.plain], int(maxf(0, d.get("since", 0)) / Data.DAY) + 1, maxi(0, int((d.get("since", 0) - d.born) / float(Data.YEAR)))])
	else: out.append("Knew no other home than this mountain.")
	if d.get("came", {}): out.append(Renown.why(d) + ".")
	if i.saw: out.append(Origins.QUIRKS[i.quirk].notice % Lives.short(d))
	if i.n: out.append("One evening they told the master the rest: %s." % Origins.LIST[i.k].name.to_lower())
	if i.end: out.append(ending(d).text)
	if d.master != -1 and Lineage.name_of(g, d.master): out.append("Learned from %s." % Lineage.name_of(g, d.master))
	var own := Lineage.pupils(g, d.id)
	if own: out.append("Taught %s." % Region.names(own))
	var kin := Kin.entry(g, d.id)
	for w: int in kin.get("wed", []) if kin else []:
		var e := Kin.entry(g, w)
		if e: out.append("Married %s." % e.name)
	if d.kills: out.append("Drove %d attackers from the gate." % d.kills)
	if d.ambition_done: out.append("Got what they had always wanted: %s." % Data.AMBITIONS[d.ambition][1].to_lower())
	if d.title: out.append("People call them %s." % Titles.full(d))
	out.append("Stands at %s." % Cultivation.title(d))
	return out

## Whether somebody will be missed enough to be written down.
static func noted(g: Dictionary, d: Dictionary) -> bool:
	return trust(g, d) >= STEPS[0] or close(g, d) or d.rank >= 2 or d.stage >= 4 or d.title != ""

## Called while they can still be described.
static func gone(g: Dictionary, d: Dictionary, died: bool) -> void:
	if Myself.is_me(d) or not g.has("cast") or not noted(g, d): return
	var lines := life(g, d)
	lines[-1] = "Stood at %s." % Cultivation.title(d)
	lines.append("Died on day %d, aged %d." % [int(g.time / Data.DAY) + 1, Lives.age(g, d)] if died else "Left the mountain on day %d." % (int(g.time / Data.DAY) + 1))
	g.cast.book.append({"id": d.id, "name": d.name, "face": Kin.note(g, d).face, "mark": ending(d).get("name", ""), "died": died, "at": g.time, "lines": lines})
	if g.cast.book.size() > LIVES: g.cast.book.pop_front()

static func daily(g: Dictionary) -> void:
	for d: Dictionary in Person.folk(g): if pupil(g, d): warm(g, d, 1.0)
	# Said once, to a master who has not thought of it.
	if g.cast.day < 0 and not g.cast.get("told_so", false) and g.time >= 3 * Data.DAY:
		g.cast.told_so = true
		var them: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not Myself.is_me(d) and not d.downed)
		if them: Sim.say(g, "%s is sitting by the well alone. An hour with the master would do them good: open their page, and choose Talk." % them[0].name, "info", them[0].id)
