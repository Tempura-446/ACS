class_name Lives
## What happens between people over the years: loyalty and promises, love and children, teachers and students,
## feuds, inner demons, rank, age and leaving.

const GROWN := 18  ## children of the mountain grow a year in a day until they are this old
const TALK_GAP := int(0.4 * 480)

## Everything a master can say. gap: days before it means anything again.
const WORDS := {
	"praise": {"name": "Praise", "desc": "Lifts mood and loyalty, if it is deserved", "gap": 2.0},
	"scold": {"name": "Scold", "desc": "They work harder for a day. The proud resent it", "gap": 2.0},
	"why": {"name": "Ask why", "desc": "Hear what moves them, and what they think of you", "gap": 0.0},
	"comfort": {"name": "Comfort", "desc": "Quiets grief and inner demons", "gap": 2.0},
}
const OATHS := {
	"gift": {"name": "A gift from the stores", "days": 6}, "rank": {"name": "A higher rank", "days": 10},
	"journey": {"name": "A journey beyond the valley", "days": 8}, "rest": {"name": "A day of rest", "days": 3},
}

static func fresh(g: Dictionary) -> Dictionary:
	return {"loyal": 50.0, "purse": 3.0, "rank": 0, "partner": -1, "master": -1, "student": -1, "parents": [], "feud": -1, "demon": 0.0, "path": "", "fork": 0,
		"born": g.time - (Rng.i(g, 48, 66) if Rng.chance(g, 0.18) else Rng.i(g, 18, 36)) * Data.YEAR - Rng.i(g, 0, Data.YEAR - 1), "gear": {}, "bag": [], "forms": {}, "heart": -1, "lesser": -1, "layers": {}, "seen": {}, "balanced": "", "sum": {}, "muse": {}, "mused": -99 * Data.DAY, "ward": 0.0, "slip": 0.0,
		"oath": {}, "told": {}, "mission": -1, "roamed": g.time, "refused": 0, "notes": []}

static func short(d: Dictionary) -> String:
	return d.name.get_slice(" ", 1)

static func age(g: Dictionary, d: Dictionary) -> int:
	return int((g.time - d.born) / float(Data.YEAR))

## Loyalty moves for a reason, and the last few reasons are kept for the player to read.
static func loyalty(g: Dictionary, d: Dictionary, v: float, note: String) -> void:
	if d.get("me", false): return
	if v > 0 and (note.contains("master") or note.contains("Raised")): d.heard = g.time
	if v > 0 and note.contains("master"): Cast.warm(g, d, minf(v, 5) * 0.6)
	d.loyal = clampf(d.loyal + v, 0, 100)
	if note:
		d.notes.push_front([note, roundi(v)])
		d.notes = d.notes.slice(0, 5)

static func loyal_text(d: Dictionary) -> String:
	return "Would die for you" if d.loyal >= 85 else ("Devoted" if d.loyal >= 65 else ("Loyal enough" if d.loyal >= 45 else ("Restless" if d.loyal >= 25 else "One foot out of the gate")))

# --- the master speaks ---

static func can_say(g: Dictionary, d: Dictionary, what: String) -> bool:
	return g.time - d.told.get(what, -999999) >= WORDS[what].gap * Data.DAY

## How far loyalty has sunk because the master has not spoken to someone, given them anything or raised them in days.
static func neglect(g: Dictionary, d: Dictionary) -> float:
	return clampf((g.time - d.get("heard", g.time)) / float(Data.DAY) - 4, 0, 20) * (2.0 if d.traits.has("proud") else 1.6)

## Speaks to a disciple. Returns what they answer; the numbers follow from who they are.
static func tell(g: Dictionary, d: Dictionary, what: String) -> String:
	if not can_say(g, d, what): return "You said as much already, master."
	d.told[what] = g.time
	var t := Mind.temper(d)
	match what:
		"praise":
			var earned: bool = d.mission >= 0 or d.last.any(func(k: String) -> bool: return k not in Mind.LEISURE) or d.kills > 0
			loyalty(g, d, 4 if earned else 1, "The master praised me")
			Person.feel(g, d, "Praised by the master", 9 if earned else 3, 2)
			if earned: Mind.remember(g, d, "master", "The master noticed my work", 5)
			return Rng.pick(g, ["I only did what was in front of me. But thank you.", "Say it again where the others can hear."] if earned else ["For what? I have been strolling all day.", "You are too kind. Truly. I did nothing."])
		"scold":
			var proud: bool = d.traits.has("proud")
			loyalty(g, d, -9 if proud else -3, "The master scolded me")
			Person.feel(g, d, "Scolded by the master", -11 if proud else -5, 1.5)
			d.spur = g.time + Data.DAY
			Mind.remember(g, d, "master", "The master scolded me", -6 if proud else -2)
			return Rng.pick(g, ["In front of everyone. I will remember that.", "I heard you. The whole valley heard you."] if proud else ["You are right. I will start again.", "Yes, master. At once."])
		"comfort":
			var sad: bool = d.mood < 50 or d.demon > 30 or d.mem.any(func(m: Dictionary) -> bool: return m.kind == "loss")
			d.demon = maxf(0, d.demon - 15)
			if Demonic.on(d): d.fell.depth = maxf(1, d.fell.depth - 4)
			loyalty(g, d, 5 if sad else 0, "The master sat with me")
			Person.feel(g, d, "The master sat with me", 10 if sad else 3, 2.5)
			return Rng.pick(g, ["I had not said it aloud until now.", "Stay a little. The tea is still warm."] if sad else ["I am well, master. Are you?", "Is something wrong? You are being gentle."])
	return why(g, d, t)

static func why(g: Dictionary, d: Dictionary, t: Dictionary) -> String:
	var now := "I am %s%s." % [Brain.describe(d, g).to_lower().replace(" (on the way)", ""), " because %s" % d.why if d.why else ""]
	var heart := ""
	if d.oath: heart = "You promised me %s. I am still waiting." % OATHS[d.oath.kind].name.to_lower()
	elif d.demon > 60: heart = "There is a voice under my own voice. It is getting better at sounding like me."
	elif d.feud >= 0: heart = "And keep %s away from me." % short(Person.any(g, d.feud)) if Person.any(g, d.feud) else ""
	elif d.loyal < 30: heart = "Since you ask, other gates are open to me."
	elif d.loyal > 75: heart = "There is nowhere else I would rather do it."
	elif d.wish and not d.wish.done: heart = "Today I would like to %s." % (d.wish.text[0].to_lower() + d.wish.text.substr(1))
	elif t.curious > 0.6: heart = "But I keep looking at the pass."
	else: heart = "It is a good enough day."
	return now + " " + heart

static func promise(g: Dictionary, d: Dictionary, kind: String) -> String:
	if d.oath: return "You owe me one promise already."
	d.oath = {"kind": kind, "until": g.time + int(OATHS[kind].days * Data.DAY)}
	loyalty(g, d, 5, "The master made me a promise")
	Person.feel(g, d, "A promise from the master", 6, 3)
	return Rng.pick(g, ["I will hold you to that.", "Then I will wait. I am good at waiting.", "%d days, master. I can count." % OATHS[kind].days])

## Something happened that might be what was promised.
static func kept(g: Dictionary, d: Dictionary, kind: String) -> void:
	if d.oath.get("kind", "") != kind: return
	d.oath = {}
	loyalty(g, d, 14, "The master kept a promise")
	Mind.remember(g, d, "master", "The master keeps promises", 8)

# --- rank and path ---

## Elders sit in chairs, and there are only so many of those.
static func may_rise(g: Dictionary, d: Dictionary) -> bool:
	return not Myself.is_me(d) and d.rank < 3 and d.stage >= Data.RANK_STAGE[d.rank + 1] and (d.rank < 2 or Elders.has_seat(g))

static func promote(g: Dictionary, d: Dictionary) -> void:
	if not may_rise(g, d): return
	d.rank += 1
	d.erase("passed")
	loyalty(g, d, 10, "Raised to %s" % Data.RANKS[d.rank].to_lower())
	Person.feel(g, d, "Raised to %s" % Data.RANKS[d.rank].to_lower(), 14, 5)
	kept(g, d, "rank")
	var said: String = "%s is now %s of the sect." % [d.name, "an elder" if d.rank == 3 else "an " + Data.RANKS[d.rank].to_lower() if d.rank == 1 else "a " + Data.RANKS[d.rank].to_lower()]
	if d.rank >= 3: Sim.say(g, said, "good", d.id)
	else: Rivalry.murmur(g, "rank", said, "small", d.id)
	for o: Dictionary in g.disciples:
		if o.id != d.id and o.traits.has("proud") and o.rank < d.rank and o.stage >= d.stage: Mind.remember(g, o, "slight", "%s was raised above me" % short(d), -5, d.id)

static func choose_path(g: Dictionary, d: Dictionary, path: String) -> void:
	if d.path or d.stage < 4: return
	d.path = path
	d.fork = 0
	Arts.tally(g, d)
	Sim.say(g, "%s has chosen %s." % [d.name, Data.PATHS[path].name], "bad" if path == "crooked" else "good", d.id)

## The way someone would go if nobody advised them.
static func leaning(d: Dictionary) -> String:
	var t := Mind.temper(d)
	var v := {"sword": t.brave + d.skills.combat * 0.06, "cauldron": (d.skills.alchemy + d.skills.craft) * 0.07 + t.driven * 0.3, "heart": t.social * 0.6 + d.insight * 0.006 + (0.4 if d.traits.has("serene") else 0.0), "body": 0.45 + (0.5 if d.traits.has("hardy") else 0.0), "crooked": t.driven * 0.5 + (50 - d.loyal) * 0.015 + d.demon * 0.01}
	var best := "body"
	for k: String in v: if v[k] > v[best]: best = k
	return best

# --- time passing ---

static func hourly(g: Dictionary, d: Dictionary) -> void:
	# An inner demon feeds on what goes wrong, and starves on company.
	# Higher realms leave more room for one.
	var v := -0.1 + (0.18 if d.stage >= 4 else 0.0) + (0.06 if d.stage >= 6 else 0.0)
	if d.mood < 25: v += 0.5
	if d.mem.any(func(m: Dictionary) -> bool: return m.kind == "loss" and g.time - m.t < 5 * Data.DAY): v += 0.3
	if d.path == "crooked": v += 0.42
	if d.feud >= 0: v += 0.1
	if d.traits.has("serene"): v -= 0.15
	if d.path == "heart": v -= 0.2
	if d.traits.has("stillwater"): v -= 1.0
	v -= 0.012 * Stats.edge(d, "will")
	if d.partner >= 0: v -= 0.08
	v -= Person.sum(d, "calm") / 24.0
	d.demon = clampf(d.demon + v + 0.06 * d.scars.count("demon"), 0, 100)
	d.demon = minf(100, d.demon + Endless.mod(g, "demon", 0.0))
	if d.demon > 55 and g.pills.calm > 0:
		d.demon = maxf(0, d.demon - 40 * Furnace.swallow(g, d, "calm"))
	if d.demon >= 100 and g.disciples.has(d) and g.event.is_empty() and g.trib.is_empty() and g.bout.is_empty() and g.enemies.is_empty():
		d.demon = 60.0
		Tales.begin(g, ["demon"], {"who": d.id})
	if d.scars and g.pills.renewal > 0:
		Furnace.swallow(g, d, "renewal")
		Sim.say(g, "%s took a bone renewal pill. The %s is gone." % [d.name, Data.SCARS[d.scars[-1]][0].to_lower()], "good", d.id)
		d.scars.pop_back()
	if d.oath and g.time > d.oath.until:
		Sim.say(g, "You promised %s: %s. The day has passed." % [d.name, OATHS[d.oath.kind].name.to_lower()], "bad", d.id)
		d.oath = {}
		loyalty(g, d, -18, "The master broke a promise")
		Mind.remember(g, d, "master", "The master's promises are weather", -8)
		d.demon = minf(100, d.demon + 8)
	if d.stage >= 4 and not d.path:
		if not d.fork: d.fork = g.time + 3 * Data.DAY
		elif g.time > d.fork: choose_path(g, d, leaning(d))
	for k: String in ["partner", "master", "student", "feud"]:
		if d[k] >= 0 and Person.any(g, d[k]).is_empty(): d[k] = -1

const AT_ONCE := 6  ## how many lives of a crowd are looked at in one go

## A crowd is looked at in several goes: true as long as somebody is left.
static func daily(g: Dictionary) -> bool:
	var ids: Array = g.get("lives_due", [])
	if ids.is_empty(): ids = g.disciples.map(func(d: Dictionary) -> int: return d.id)
	var now: Array = ids.slice(0, AT_ONCE) if Crowd.many(g) else ids
	g.lives_due = ids.slice(now.size())
	for id: int in now:
		var d := Person.find(g, id)
		if d.is_empty() or Myself.is_me(d): continue
		d.loyal = move_toward(d.loyal, clampf(8 + d.mood * 0.5 + d.rank * 5 - (12 if d.path == "crooked" else 0) - neglect(g, d), 5, 85), 1.4)
		if not d.has("heard"): d.heard = g.time
		if neglect(g, d) >= 8 and d.notes.all(func(n: Array) -> bool: return n[0] != "The master has forgotten me"): loyalty(g, d, -3, "The master has forgotten me")
		if may_rise(g, d):
			d.passed = d.get("passed", 0) + 1
			if d.passed == 4: loyalty(g, d, -5, "Nobody has noticed my rank")
		d.refused = 0
		Items.borrow(g, d)
		_love(g, d)
		_teacher(g, d)
		_feud(g, d)
		if _years(g, d): continue
		_leave(g, d)
	if g.lives_due: return true
	_children(g)
	return false

# --- love ---

## Whether two people could fall for each other: a fixed spark, grown people, and no ties that forbid it.
static func spark(g: Dictionary, a: Dictionary, b: Dictionary) -> bool:
	return a.partner < 0 and b.partner < 0 and _drawn(g, a, b)

static func _drawn(g: Dictionary, a: Dictionary, b: Dictionary) -> bool:
	if absi(hash(mini(a.look, b.look) * 7919 + maxi(a.look, b.look) * 13)) % 100 >= 45: return false
	if age(g, a) < 20 or age(g, b) < 20 or absi(age(g, a) - age(g, b)) > 15: return false
	if a.master == b.id or b.master == a.id or Souls.bars(g, a, b): return false
	for x: Dictionary in [a, b]: if Myself.is_me(x) or x.get("spouse", false) or Master.heart(g, x.id).get("state", "met") != "met": return false
	return not (a.id in b.parents or b.id in a.parents or a.parents.any(func(p: int) -> bool: return p in b.parents) or g.has("clans") and (a.parents or b.parents) and Clan.related(g, a, b))

static func _love(g: Dictionary, d: Dictionary) -> void:
	if g.event: return
	if d.partner >= 0:
		_stray(g, d)
		return
	for o: Dictionary in g.disciples:
		if o.id <= d.id or d.bonds.get(o.id, 0.0) < 55 or not spark(g, d, o) or not Rng.chance(g, 0.3): continue
		Tales.begin(g, ["courting"], {"who": d.id, "other": o.id})
		return

## A marriage gone cold, and someone else who is not.
static func _stray(g: Dictionary, d: Dictionary) -> void:
	if d.bonds.get(d.partner, 0.0) > 45 or not Rng.chance(g, 0.12): return
	for o: Dictionary in g.disciples:
		if o.id in [d.id, d.partner] or o.partner == d.id or d.bonds.get(o.id, 0.0) < 50 or not _drawn(g, d, o): continue
		Tales.begin(g, ["stray"], {"who": d.id, "other": o.id})
		return

static func part(g: Dictionary, d: Dictionary) -> void:
	var o := Person.any(g, d.partner)
	d.partner = -1
	if o.is_empty(): return
	o.partner = -1
	Person.feel(g, o, "My marriage is over", -20, 7)
	o.demon = minf(90, o.demon + 15)
	Person.change_bond(g, d, o, -45)
	Mind.remember(g, o, "slight", "%s left me for someone else" % short(d), -10, d.id)
	Sim.say(g, "%s and %s are no longer married." % [d.name, o.name], "bad", d.id)

static func wed(g: Dictionary, a: Dictionary, b: Dictionary, blessed: bool) -> void:
	a.partner = b.id
	b.partner = a.id
	a.wed = g.time
	b.wed = g.time
	for x: Array in [[a, b], [b, a]]:
		Mind.remember(g, x[0], "love", "%s and I share one lamp now" % short(x[1]), 10, x[1].id)
		Person.feel(g, x[0], "Newly married", 16, 8)
		loyalty(g, x[0], 9 if blessed else -4, "The master blessed us" if blessed else "We married without a blessing")
	Person.change_bond(g, a, b, 20)
	Clan.wedded(g, a, b)
	Sim.say(g, "%s and %s are married%s." % [a.name, b.name, "" if blessed else ", at night, by the shrine"], "good", a.id)

static func _children(g: Dictionary) -> void:
	for a: Dictionary in g.disciples:
		var b := Person.find(g, a.partner)
		if b.is_empty() or b.id < a.id or age(g, a) > 60 or g.children.any(func(c: Dictionary) -> bool: return a.id in c.parents): continue
		if g.time - a.get("wed", 0) < 5 * Data.DAY or g.children.size() >= Clan.room(g) or not Rng.chance(g, 0.12): continue
		_child(g, a, b)
		break
	for c: Dictionary in g.children.duplicate():
		if g.time - c.since < GROWN * Data.DAY: continue
		g.children.erase(c)
		var home := Vector2(World.center(g))
		for id: int in c.parents: if Person.find(g, id): home = Person.find(g, id).pos
		c.pos = home
		c.erase("since")
		c.born = g.time - GROWN * Data.YEAR
		c.hp = Person.max_hp(c)
		g.disciples.append(c)
		Sim.say(g, "%s is grown, and asks for a disciple's robe." % c.name, "good", c.id)
		Clan.grown(g, c)
		for id: int in c.parents:
			var p := Person.find(g, id)
			if p:
				Person.change_bond(g, p, c, 60)
				Mind.remember(g, p, "pride", "%s put on the robe today" % short(c), 9, c.id)

static func _child(g: Dictionary, a: Dictionary, b: Dictionary) -> void:
	var c := born(g, a, b)
	c.parents = [a.id, b.id]
	Clan.settle(g, c, a, b)
	for p: Dictionary in [a, b]:
		Mind.remember(g, p, "child", "%s was born on this mountain" % short(c), 10)
		Person.feel(g, p, "A child in the house", 14, 8)
	Sim.say(g, "%s and %s have a child: %s. Children of the mountain grow a year in a day." % [short(a), short(b), c.name], "good", a.id)

## Roots run in families, and the children of cultivators start ahead: the higher the parents stand, the further.
static func born(g: Dictionary, a: Dictionary, b: Dictionary) -> Dictionary:
	var c := Person.create(g, a.pos)
	var house: String = (a if Rng.chance(g, 0.5) else b).name
	# A master named in Chinese has no space between surname and name.
	c.name = "%s %s" % [house[0] if house.length() < 5 and house.unicode_at(0) > 0x2fff else house.get_slice(" ", 0), short(c)]
	c.since = g.time
	c.sign = Zodiac.now(g)
	Arts.tally(g, c)
	c.purse = 0.0
	c.loyal = 65.0
	c.mem = []
	var realms := Person.realm(a) + Person.realm(b)
	for e: String in Data.ELS: c.roots[e] = clampi(int(maxf(a.roots[e], b.roots[e]) * 0.7 + Rng.i(g, 0, 28) + realms * 2), 5, 99)
	for k: String in c.skills: c.skills[k] += a.skills[k] * 0.15 + b.get("skills", a.skills)[k] * 0.15
	# Attributes and talent come down from both sides, with a little of their own.
	for k: String in Stats.SIX: c.six[k] = clampi(roundi((a.six[k] + b.get("six", a.six)[k]) * 0.35 + c.six[k] * 0.3 + realms * 0.5), 1, 18)
	for k: String in Stats.SKILLS: c.flair[k] = maxi(c.flair[k], maxi(a.flair[k], b.get("flair", a.flair)[k]) - 1)
	var gifted: bool = a.traits.has("prodigy") or b.get("traits", []).has("prodigy")
	if not c.traits.has("prodigy") and Rng.chance(g, 0.06 * realms + (0.2 if gifted else 0.0)): c.traits.append("prodigy")
	Clan.inherit(g, c, a, b)
	g.children.append(c)
	Souls.enter(g, c)
	return c

# --- teachers ---

static func _teacher(g: Dictionary, d: Dictionary) -> void:
	if d.stage > 3: return
	for o: Dictionary in g.disciples:
		if d.bonds.get(o.id, 0.0) < 25 or Lineage.problem(g, o.id, d) or not Rng.chance(g, 0.35): continue
		Lineage.take(g, o.id, d)
		return

# --- feuds ---

static func _feud(g: Dictionary, d: Dictionary) -> void:
	if d.feud < 0:
		var kept := Mind.kept(g, d)
		for o: Dictionary in g.disciples:
			if o.id > d.id and o.feud < 0 and d.bonds.get(o.id, 0.0) + kept.get(o.id, 0.0) <= -50:
				d.feud = o.id
				o.feud = d.id
				Sim.say(g, "It is a feud now between %s and %s." % [d.name, o.name], "bad", d.id)
				return
		return
	var o := Person.find(g, d.feud)
	if o.is_empty() or o.id < d.id: return
	if d.bonds.get(o.id, 0.0) > -20:
		d.feud = -1
		o.feud = -1
		Sim.say(g, "%s and %s have let it go." % [d.name, o.name], "good", d.id)
	elif g.event.is_empty() and not d.downed and not o.downed and Rng.chance(g, 0.18): Tales.begin(g, ["feudduel"], {"who": d.id, "other": o.id})

## A duel in earnest. Returns the winner.
static func duel(g: Dictionary, a: Dictionary, b: Dictionary, to_blood: bool) -> Dictionary:
	var won: bool = Person.might(a) * Rng.between(g, 0.7, 1.3) > Person.might(b) * Rng.between(g, 0.7, 1.3)
	var top := a if won else b
	var low := b if won else a
	low.hp = maxf(3, low.hp * (0.3 if to_blood else 0.7))
	top.hp = maxf(3, top.hp * 0.75)
	Mind.remember(g, low, "slight" if to_blood else "spar", "%s beat me in front of everyone" % short(top), -6 if to_blood else -1, top.id)
	Person.feel(g, top, "Won a duel", 9, 3)
	Pact.live(g, top, "duel")
	if to_blood and Rng.chance(g, 0.3): Person.scar(g, low, "limp")
	Sim.say(g, "%s defeated %s." % [top.name, low.name], "info", top.id)
	return top

# --- endings ---

## How long someone may expect to live.
static func lifespan(d: Dictionary) -> int:
	return roundi(Data.LIFESPAN[Person.realm(d)] * (1.5 if d.traits.has("longbreath") else 1.0) * (6.0 if d.traits.has("treeborn") else 1.0) * (1.0 + 0.01 * Stats.edge(d, "bone")) + Person.sum(d, "years"))

static func _years(g: Dictionary, d: Dictionary) -> bool:
	var left: int = lifespan(d) - age(g, d)
	if left == 2 and not d.get("old", false):
		d.old = true
		Sim.say(g, "%s is %d, and has begun giving things away. A higher realm would give them more years." % [d.name, age(g, d)], "bad", d.id)
	if left > 0 or not Rng.chance(g, 0.3): return false
	Sim.say(g, "%s died in their sleep at %d, with the window open." % [d.name, age(g, d)], "bad")
	Person.remove(g, d, true)
	return true

## Those with no loyalty left do not always say goodbye.
static func _leave(g: Dictionary, d: Dictionary) -> void:
	# A signature holds people through a bad week, though not through empty pay packets.
	if d.job and not d.job.owed:
		d.erase("packing")
		return
	if d.loyal >= 28 or g.disciples.size() < 3 or d.get("spouse", false) or d.partner >= 0 and Rng.chance(g, 0.5):
		d.erase("packing")
		return
	if not d.get("packing", 0):
		d.packing = 1
		Mind.remember(g, d, "restless", "I counted the steps to the gate", -4)
		return
	d.packing += 1
	if d.packing < 4 or not Rng.chance(g, 0.35): return
	var sect: String = Rng.pick(g, g.sects.keys().filter(func(s: String) -> bool: return not g.sects[s].ally))
	if Demonic.on(d) and Demonic.sect(g): sect = Demonic.SECT
	betray(g, d, sect)

static func betray(g: Dictionary, d: Dictionary, sect: String) -> void:
	var took := ""
	g.vault.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Items.rank(a) > Items.rank(b))
	var glass := not Relics.home(g, "bone").is_empty()
	if g.vault and Rng.chance(g, 0.6) and not glass:
		var it: Dictionary = g.vault.pop_front()
		took = it.name
		if it.get("unique", ""): Relics.goes(g, it.unique, sect, "Stolen by %s, who took it to the %s" % [d.name, Sects.ALL[sect].name])
	var coins := 0 if glass else mini(int(g.stock.spirit), 6)
	g.stock.spirit -= coins
	g.sects[sect].power += Person.might(d) * 0.35
	Sim.say(g, "%s left in the night for the %s, with %d spirit stones%s." % [d.name, Sects.ALL[sect].name, coins, " and %s" % took if took else ""], "bad")
	for o: Dictionary in g.disciples:
		if o.id != d.id and d.bonds.get(o.id, 0.0) > 25: Mind.remember(g, o, "slight", "%s left without a word" % short(d), -6)
	Saga.leave(g, d, sect, "foe")
	Person.remove(g, d, false)
