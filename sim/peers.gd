class_name Peers
## The rivers and lakes 江湖恩怨: people of other houses who have met us, and have not forgotten it. Whoever leads a raid is somebody.
## They have a temper, an opinion of us, and often one of ours they measure themselves by. They go home, grow, and come back:
## for a duel, with a warning, with one bag and nowhere to sleep, or to sit in the high seat of a house we have to live beside.
##
## g.peers: {rng, n, next, list, now {id, by}, ask [ids], rank {name: place}, top, day}. All dice are of its own.
## One of them: {id, sect, name, look, temper, stage, grow, feel -100..100, eye (one of ours, or -1), eyed (their name), won, lost
## (from where they stand), state, back, k (a great power), owe, sworn, seat, of (whom they mourn), blood, at, since, told [[t, text]]}
## state: home, shut (behind a stone door until `back`), held (our cell), road (their house is gone), gone (dead), ours.

const MOST := 26
const APART := 4.0  ## days between two matters, whoever brings them
const REST := 7  ## days before the same person brings another
const FRIEND := 45  ## from here on nobody leads others against us
const FOE := -20
const TEMPERS := {
	"proud": {"name": "Proud", "desc": "Cannot bear to have lost, and bears a kindness worse", "spare": -8, "shame": -35, "beat": -8, "gift": 3},
	"honest": {"name": "Straightforward", "desc": "Says it to your face, and keeps count of what is owed", "spare": 35, "shame": -22, "beat": 12, "gift": 5},
	"cruel": {"name": "Ruthless", "desc": "Takes mercy for a mistake", "spare": 4, "shame": -30, "beat": -14, "gift": 3},
	"sly": {"name": "Devious", "desc": "Smiles a little too late", "spare": 14, "shame": -25, "beat": -6, "gift": 9},
	"gentle": {"name": "Soft-hearted", "desc": "Would rather have been a gardener", "spare": 40, "shame": -16, "beat": 5, "gift": 10},
	"wild": {"name": "Unruly", "desc": "Loves a good fight, and whoever gives them one", "spare": 25, "shame": -20, "beat": 16, "gift": 6},
}
## What they think of us, from the worst to the best: [from, words].
const WORDS := [[-100, "Will not rest while we live"], [-75, "Hates us"], [-45, "Holds it against us"], [-12, "Is making up their mind"], [15, "Thinks well of us"], [FRIEND, "A friend, whatever their house says"], [75, "Would stand beside us"]]
const ACTS := {
	"gift": {"name": "Send a gift", "desc": "Something small and well chosen", "cost": {"spirit": 3}, "rest": 3},
	"duel": {"name": "Send a challenge", "desc": "A duel at the ford, and an end to the talking", "cost": {}, "rest": 6},
	"ask": {"name": "Ask them to come over", "desc": "Only somebody who thinks very well of us would hear it out", "cost": {}, "rest": 8},
}

static func fresh(g: Dictionary) -> void:
	if g.has("peers"): return
	g.peers = {"rng": hash(int(g.seed) * 89 + 2301) & 0xffffffff, "n": 0, "next": maxi(int(g.time), 7 * Data.DAY) + Data.DAY, "list": [], "now": {}, "ask": [], "rank": {}, "top": 0, "day": -1}

static func _ours(g: Dictionary, what: Callable) -> void:
	var keep: int = g.rng
	g.rng = g.peers.rng
	what.call()
	g.peers.rng = g.rng
	g.rng = keep

static func find(g: Dictionary, id: int) -> Dictionary:
	for p: Dictionary in g.get("peers", {}).get("list", []): if p.id == id: return p
	return {}

static func alive(g: Dictionary) -> Array:
	return g.peers.list.filter(func(p: Dictionary) -> bool: return p.state not in ["gone", "ours"])

static func house(g: Dictionary, p: Dictionary) -> String: return Sects.ALL[p.sect].name if g.sects.has(p.sect) else "nobody"

static func word(p: Dictionary) -> String:
	var out: String = WORDS[0][1]
	for w: Array in WORDS: if p.feel >= w[0]: out = w[1]
	return out

static func short(p: Dictionary) -> String: return p.name.get_slice(" ", 1)

## Their face, for a portrait or a figure.
static func face(p: Dictionary) -> Dictionary:
	return {"look": p.look, "law": {"wood": "greenwood", "fire": "ember", "earth": "mountain", "metal": "blade", "water": "tide"}[p.el], "stage": p.stage, "mood": 60, "scars": [], "focus": "guardian"}

static func strength(g: Dictionary, stage: int) -> float: return (14 + 7.4 * stage) * [1.0, 1.12, 1.24][g.hard]

static func might(g: Dictionary, p: Dictionary) -> int:
	return roundi(strength(g, p.stage) * (1.0 + 0.04 * mini(6, p.won + p.lost) + (0.12 if p.k else 0.0)))

static func note(g: Dictionary, p: Dictionary, text: String) -> void:
	p.told.append([int(g.time), text])
	if p.told.size() > 14: p.told.remove_at(1)

static func warm(p: Dictionary, v: float) -> void: p.feel = clampf(p.feel + v, -100, 100)

## Whoever of ours they measure themselves by, if that person is still here.
static func eye(g: Dictionary, p: Dictionary) -> Dictionary: return Person.any(g, p.eye) if p.eye >= 0 else {}

## Those who measure themselves by this one of ours.
static func rivals(g: Dictionary, d: Dictionary) -> Array:
	return alive(g).filter(func(p: Dictionary) -> bool: return p.eye == d.id) if g.has("peers") else []

static func _mark(p: Dictionary, d: Dictionary) -> void:
	p.eye = d.id
	p.eyed = Lives.short(d)

# --- who they are ---

## The people one only hears about grow as well, though nobody is there to see it.
static func usual(g: Dictionary, f: Dictionary) -> int: return clampi(f.stage + int(g.time / Data.DAY / 40.0), 0, 12)

static func _make(g: Dictionary, sect: String, f: Dictionary) -> Dictionary:
	g.peers.n += 1
	var p := {"id": g.peers.n, "sect": sect, "name": f.name, "look": f.look, "el": Sects.ALL[sect].el, "temper": Rng.pick(g, TEMPERS.keys()), "stage": usual(g, f), "grow": 0.0, "feel": clampf(g.sects[sect].rel * 0.3, -18, 18), "eye": -1, "eyed": "",
		"won": 0, "lost": 0, "state": "home", "back": 0, "k": "", "owe": false, "sworn": false, "seat": false, "of": "", "blood": false, "at": g.time, "since": g.time, "told": []}
	g.peers.list.append(p)
	# Nobody keeps count of everyone they ever met: whoever meant least is forgotten first.
	if g.peers.list.size() > MOST:
		var low: Dictionary = g.peers.list.filter(func(o: Dictionary) -> bool: return o.id != p.id and not o.seat and o.state != "held").reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if _weight(a) <= _weight(b) else b)
		g.peers.list.erase(low)
	return p

static func _weight(p: Dictionary) -> float: return absf(p.feel) + 8 * (p.won + p.lost) + (40 if p.eye >= 0 else 0) - (60 if p.state in ["gone", "ours"] else 0)

## One of the people a house is known for, as somebody who has met us.
static func of(g: Dictionary, sect: String, f: Dictionary) -> Dictionary:
	for p: Dictionary in g.peers.list: if p.sect == sect and p.name == f.name: return p
	return _make(g, sect, f)

static func known(g: Dictionary, sect: String, name: String) -> Dictionary:
	for p: Dictionary in g.get("peers", {}).get("list", []): if p.sect == sect and p.name == name: return p
	return {}

## Their place at home is taken by somebody else.
static func _replace(g: Dictionary, p: Dictionary) -> void:
	if not g.sects.has(p.sect): return
	var folk := Rivals.faces(g, p.sect)
	for i in folk.size(): if folk[i].name == p.name: folk[i] = Rivals._person(g, folk[i].role)

# --- in front of a raid ---

## Whoever walks in front of them is somebody. Called when the enemies of a raid, or of a war, have been put in their places.
static func lead(g: Dictionary) -> void:
	if not g.has("peers"): return
	g.peers.now = {}
	if Realm.fighting(g) or Roam.here(g) or g.enemies.size() < 2: return
	var sect: String = War.foe(g) if War.on(g) else g.raid_sect
	if not g.sects.has(sect) or g.enemies.any(func(e: Dictionary) -> bool: return e.has("name") or e.get("story", false)): return
	_ours(g, func() -> void: _lead(g, sect))

static func _lead(g: Dictionary, sect: String) -> void:
	var p := {}
	var old: Array = alive(g).filter(func(x: Dictionary) -> bool: return x.sect == sect and x.state == "home" and x.feel < FRIEND and not x.sworn and (not x.seat or War.on(g)))
	old.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.feel < b.feel)
	if old and (old[0].feel <= FOE or Rng.chance(g, 0.55)): p = old[0]
	if p.is_empty():
		var them: Array = Rivals.faces(g, sect).filter(func(f: Dictionary) -> bool: return known(g, sect, f.name).is_empty())
		if them.is_empty(): return
		var high: bool = g.raid_kind == "siege" or War.on(g)
		var fit: Array = them.filter(func(f: Dictionary) -> bool: return (f.role in ["First elder", "Elder of the law"]) == high)
		p = of(g, sect, Rng.pick(g, fit if fit else them))
	var e: Dictionary = g.enemies[-1]
	e.name = p.name
	e.peer = p.id
	e.el = p.el
	# They have thought about the last time.
	e.hp *= 1.35 + 0.06 * mini(5, p.lost) + (0.1 if p.k else 0.0)
	e.max_hp = e.hp
	e.atk *= 1.08 + 0.02 * mini(5, p.lost)
	g.peers.now = {"id": p.id, "by": -1, "fell": false}
	var met: int = p.won + p.lost
	if met == 0: Sim.say(g, "%s of the %s is leading them." % [p.name, house(g, p)], "info")
	elif p.lost > p.won and eye(g, p): Sim.say(g, "%s of the %s is leading them, and is looking for %s." % [p.name, house(g, p), p.eyed], "bad", p.eye)
	else: Sim.say(g, "%s of the %s is leading them again." % [p.name, house(g, p)], "bad")

## Their captain went down. True when somebody has to decide what becomes of them, so that nobody else does.
static func fell(g: Dictionary, e: Dictionary, by: Dictionary) -> bool:
	if not e.has("peer") or g.peers.now.get("id", -1) != e.peer: return false
	g.peers.now.fell = true
	g.peers.now.by = by.id if by else -1
	return true

## The fight is over.
static func over(g: Dictionary, held: bool) -> void:
	if not g.has("peers") or g.peers.now.is_empty(): return
	var now: Dictionary = g.peers.now
	g.peers.now = {}
	var p := find(g, now.id)
	if p.is_empty(): return
	var by := Person.any(g, now.by)
	var down: Array = g.disciples.filter(func(d: Dictionary) -> bool: return d.downed)
	if held:
		p.lost += 1
		if by: _mark(p, by)
		if now.fell and not War.on(g):
			note(g, p, "Came with a raid, and was struck down by %s" % Lives.short(by) if by else "Came with a raid, and was struck down")
			p.state = "held"
			p.back = g.time + Data.DAY
			g.peers.ask.append(p.id)
			return
		warm(p, -6)
		note(g, p, "Led others against us, and was beaten")
		_shut(g, p, 4, 8)
	else:
		p.won += 1
		warm(p, 3)
		if p.eye < 0 and down: _ours(g, func() -> void: _mark(p, Rng.pick(g, down)))
		note(g, p, "Led others against us, and went home singing")

static func _shut(g: Dictionary, p: Dictionary, low: float, high: float) -> void:
	_ours(g, func() -> void:
		p.state = "shut"
		p.back = g.time + int(Rng.between(g, low, high) * Data.DAY))

# --- what they do with their days ---

static func daily(g: Dictionary) -> void:
	if not g.has("peers"): return
	_ours(g, func() -> void: _day(g))
	if int(g.time / Data.DAY) % 10 == 0 and Region.open(g): _count(g)

static func _day(g: Dictionary) -> void:
	for p: Dictionary in alive(g):
		if p.state == "held":
			if p.id in g.peers.ask or g.event.get("p", -1) == p.id or g.cell.any(func(c: Dictionary) -> bool: return c.get("peer", -1) == p.id): continue
			p.state = "home" if p.sect else "road"
			note(g, p, "Got away from us in the night")
			continue
		var d := eye(g, p)
		if p.eye >= 0 and d.is_empty() and not p.eyed in g.fallen.map(func(n: String) -> String: return n.get_slice(" ", 1)): p.eye = -1
		# Whoever has somebody to catch up with does not sleep much, and whoever is ahead sleeps well.
		var pace: float = 1.0 / (5.0 + 2.6 * p.stage)
		if d: pace *= 2.2 if d.stage > p.stage else (0.35 if p.stage > d.stage + 1 else 1.0)
		if p.state == "shut": pace *= 1.6
		p.grow += pace * Rng.between(g, 0.6, 1.4)
		if p.grow >= 1 and p.stage < 12:
			p.grow = 0.0
			p.stage += 1
			if d: _passed(g, p, d)
		if p.state == "shut" and g.time >= p.back:
			p.state = "home" if p.sect else "road"
			if p.stage >= Might.NEED and not p.k and p.lost > 0 and Rng.chance(g, 0.4): p.k = Might.THEIRS[p.el]
			if absf(p.feel) >= 20: Sim.say(g, "%s of the %s has come out from behind the stone door, at %s." % [p.name, house(g, p), Data.STAGES[p.stage].name] if p.sect else "%s has come out from behind the stone door, at %s." % [p.name, Data.STAGES[p.stage].name], "info")
			note(g, p, "Came out from behind a stone door with a great power" if p.k else "Came out from behind a stone door")
		# Small things are forgotten. The others are not.
		if absf(p.feel) < 35 and not p.seat: p.feel = move_toward(p.feel, 0, 0.15)

## Two who measure themselves by each other, and one of them has just gone ahead.
static func _passed(g: Dictionary, p: Dictionary, d: Dictionary) -> void:
	if p.stage != d.stage + 1: return
	d.insight = minf(100, d.insight + 6)
	Person.feel(g, d, "%s got there first" % short(p), -3, 2)
	Sim.say(g, "Word has come that %s has reached %s before %s did. %s went out to train without a word." % [p.name, Data.STAGES[p.stage].name, Lives.short(d), Lives.short(d)], "info", d.id)

## What the one in the high seat thinks of us is what their house comes to think of us.
static func tilt(g: Dictionary, id: String) -> float:
	for p: Dictionary in g.get("peers", {}).get("list", []): if p.seat and p.sect == id and p.state != "gone": return p.feel * 0.35
	return 0.0

## The high seat of a house has passed to somebody. Called by Rivals.
static func seated(g: Dictionary, id: String, name: String) -> void:
	if not g.has("peers"): return
	for p: Dictionary in g.peers.list:
		if p.sect == id and p.seat:
			p.seat = false
			p.state = "gone"
			note(g, p, "Left the high seat to somebody else")
	var p := known(g, id, name)
	if p.is_empty() or p.state in ["gone", "ours"]: return
	p.seat = true
	p.stage = mini(12, p.stage + 1)
	note(g, p, "Took the high seat of the %s" % Sects.ALL[id].name)
	if absf(p.feel) >= 15: g.peers.ask.append(-p.id)

## A house has fallen, and those who lived in it are still somewhere.
static func scattered(g: Dictionary, id: String, by: String) -> void:
	if not g.has("peers"): return
	for p: Dictionary in alive(g):
		if p.sect != id: continue
		p.sect = ""
		p.seat = false
		if p.state != "held": p.state = "road"
		if by == "us":
			warm(p, -45)
			p.blood = true
		note(g, p, "Lost their house, and blames us for it" if by == "us" else "Lost their house")

# --- what they come for ---

static func _busy(g: Dictionary) -> bool:
	return g.lost or g.event or g.trib or g.bout or g.enemies or g.raiding or War.on(g) or Roam.here(g) or g.disciples.is_empty() or g.guests.any(func(u: Dictionary) -> bool: return u.stage == "in")

static func hourly(g: Dictionary) -> void:
	if not g.has("peers") or _busy(g): return
	while g.peers.ask:
		var id: int = g.peers.ask.pop_front()
		var p := find(g, absi(id))
		if p.is_empty() or p.state in ["gone", "ours"]: continue
		_open(g, p, "fallen" if id > 0 else "seat")
		return
	# They come to see the master, and wait until the master is there to be seen.
	if g.time < g.peers.next or g.raid_warned or Events.breath(g) or Roam.on(g) or Myself.shut(g): return
	var h := int(Brain.hour(g))
	if h < 7 or h > 18: return
	_ours(g, func() -> void:
		g.peers.next = g.time + int(Rng.between(g, 0.7, 1.35) * APART * Data.DAY)
		_matter(g))

## Those of ours who can stand up and hold a sword, the strongest first.
static func able(g: Dictionary) -> Array:
	var out: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed and d.hp > Person.max_hp(d) * 0.5 and not Golden.hidden(d))
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Person.might(a) > Person.might(b))
	return out

## What somebody could come to us with today, or "".
static func wants(g: Dictionary, p: Dictionary) -> String:
	if p.state not in ["home", "road"] or g.time - p.at < REST * Data.DAY: return ""
	var d := eye(g, p)
	if p.eye >= 0 and d.is_empty(): return "grave"
	if p.state == "home" and p.sect == g.raid_sect and g.raid_kind != "beast" and (p.owe or p.feel >= FRIEND) and g.next_raid - g.time < 3.5 * Data.DAY and not g.foretold: return "warn"
	if p.blood and able(g): return "avenge"
	if p.state == "road": return "refuge" if p.feel > FOE else ""
	if p.seat: return ""
	if d and p.feel >= 70 and not p.sworn: return "swear"
	if d and d in able(g) and (p.feel <= FOE or p.lost > 0 and p.temper in ["proud", "wild", "honest"]): return "challenge"
	if d and p.feel >= 12: return "letter"
	return ""

static func _matter(g: Dictionary) -> void:
	var all: Array = alive(g).filter(func(p: Dictionary) -> bool: return wants(g, p) != "")
	# Until a few of them have a face, somebody new comes to look at us.
	if Region.open(g) and alive(g).size() < 3 + int(g.time / Data.DAY / 12.0) and (all.is_empty() or Rng.chance(g, 0.35)) and _stranger(g): return
	if all.is_empty(): return
	var p: Dictionary = all[Rng.weighted(g, all.map(func(x: Dictionary) -> float: return (10.0 + absf(x.feel)) * (4.0 if wants(g, x) in ["warn", "grave"] else 1.0)))]
	_open(g, p, wants(g, p))

## Somebody young from another house, and one of ours who is about as good.
static func _stranger(g: Dictionary) -> bool:
	var near: Array = g.sects.keys().filter(func(id: String) -> bool: return g.sects[id].rel > -45 and War.foe(g) != id and id != Demonic.SECT)
	if near.is_empty(): return false
	var sect: String = Rng.pick(g, near)
	var them: Array = Rivals.faces(g, sect).filter(func(f: Dictionary) -> bool: return f.role in ["First disciple", "Rising talent"] and known(g, sect, f.name).is_empty())
	var free: Array = able(g).filter(func(d: Dictionary) -> bool: return not Myself.is_me(d) and rivals(g, d).is_empty())
	if them.is_empty() or free.is_empty(): return false
	var p := of(g, sect, Rng.pick(g, them))
	var d: Dictionary = free[Rng.i(g, 0, mini(3, free.size() - 1))]
	p.stage = clampi(d.stage + Rng.i(g, 0, 1), 0, 12)
	_mark(p, d)
	_open(g, p, "meet")
	return true

## Whoever brings something comes up the stair with it. Letters and bad news come by themselves.
static func _open(g: Dictionary, p: Dictionary, what: String) -> void:
	p.at = g.time
	var e := {"id": "peer", "what": what, "p": p.id, "who": p.eye if eye(g, p) else -1, "face": face(p)}
	if what in ["meet", "challenge", "avenge", "refuge", "swear", "grave"]: Guests.arrive(g, face(p).merged({"name": p.name}), p.name, e)
	else: g.event = e

## Who goes out to them: whoever they came for if that one can stand, otherwise the best we have.
static func _ready(g: Dictionary, p: Dictionary) -> Array:
	var them := able(g)
	var d := eye(g, p)
	if d and d in them:
		them.erase(d)
		them.push_front(d)
	return them

static func odds(g: Dictionary, p: Dictionary, d: Dictionary) -> int:
	return clampi(roundi(50 + (Person.might(d) / float(might(g, p)) - 1) * 40) + Elements.odds([d], p.el, 14), 10, 88)

static func talk(g: Dictionary, p: Dictionary) -> int:
	var d := Captives.asker(g)
	return clampi(roundi(45 + (d.skills.talk * 3 if d else 0) + p.feel * 0.4), 10, 90)

static func _feel(p: Dictionary, k: String) -> int: return TEMPERS[p.temper][k]

const STAKES := {"meet": "Whoever loses is bruised, and nobody minds", "challenge": "Win: fame +4. Lose: fame -2 and a wound", "avenge": "Win: their life is in your hands. Lose: a wound that may never heal"}

static func _said(g: Dictionary, p: Dictionary) -> String:
	if p.lost > p.won: return "“The last time I went home on somebody's back. I have thought about it every day since.”"
	if p.won > p.lost: return "“I have beaten you once. I should like to know whether it was luck.”"
	return "“We have never finished what we began.”"

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	var p := find(g, e.p)
	var n: String = p.name
	var d := Person.any(g, e.who)
	var them := _ready(g, p)
	var out := []
	var home := house(g, p)
	var send := func(what: String) -> void:
		if them: out.append(["Send %s out to them" % Lives.short(them[0]), "Strength %d against %d. %s." % [Person.might(them[0]), might(g, p), STAKES[what]], true])
		if what != "meet" and them.size() > 1 and Person.might(them[1]) > Person.might(them[0]): out.append(["Send %s, who is stronger" % Lives.short(them[1]), "Strength %d against %d. What they think of us -8." % [Person.might(them[1]), might(g, p)], true])
	match e.what:
		"meet":
			send.call("meet")
			out.append(["Show them round", "What they think of us +10, relations with the %s +3" % home, true])
			out.append(["Ask what they are really here for", "What they think of us -6, everyone's loyalty +1", true])
			return {"title": "Somebody has come to look at us", "text": "%s of the %s is about as old as %s, about as good, and has already noticed it." % [n, home, p.eyed], "options": out}
		"challenge":
			send.call("challenge")
			out.append(["Offer them tea", "%d%%: what they think of us +12. Otherwise: they leave the cup where it is, fame -2" % talk(g, p), true])
			out.append(["Keep the gate shut", "Fame -3, what they think of us -5", true])
			return {"title": "%s is at the gate 问剑" % short(p), "text": _said(g, p), "options": out}
		"avenge":
			send.call("avenge")
			out.append(["Go out yourself, without a sword, and hear them", "%d%%: it ends here. Otherwise: they will be back, what they think of us -10" % maxi(8, talk(g, p) - 15), true])
			out.append(["Keep the gate shut", "Fame -5, and they will be back", true])
			return {"title": "A white headband at the gate 寻仇", "text": "%s has come for %s, and has brought nothing for the way back." % [n, p.of] if p.of else "%s had a house once. Everybody here knows what became of it." % n, "options": out}
		"fallen":
			var room := Captives.room_left(g) > 0
			var kind := _feel(p, "spare")
			return {"title": "%s lies in the grass" % short(p), "text": "The others have run. Somebody has to say what happens now, and everybody is looking at you.", "options": [
				["Help them up, and let them go", "What they think of us %+d, virtue +3%s" % [kind, ", and they owe us a life" if kind > 10 else ""], true],
				["Keep their weapon, and let them walk", "A weapon for the stores, fame +3, what they think of us %+d" % _feel(p, "shame"), true],
				["To the cell", "They can be asked, won over or sold. What they think of us -10", room, "No room in the cell"],
				["End it here", "They will never come back. Virtue -6, relations with the %s -14, and somebody will remember it" % home if p.sect else "They will never come back. Virtue -6, and somebody will remember it", true]]}
		"warn":
			return {"title": "A stone through the window", "text": "There is paper round it, in the hand of %s. The %s will be here on day %d, and this is the road they will take." % [n, home, int(g.next_raid / Data.DAY) + 1], "options": [
				["Wait for them on that road", "The attackers are weaker by a sixth", true],
				["Ask for three more days", "The attack comes 3 days later, what they think of us -6", true],
				["Burn the paper, so that nobody finds it", "What they think of us +10", true]]}
		"letter":
			var w := Lives.short(d)
			return {"title": "A letter for %s" % w, "text": "It is from %s of the %s. It is four pages long, and three of them are about swords." % [n, home], "options": [
				["Let them write to each other", "%s's mood +6 and insight +6, what they think of us +8" % w, true],
				["Read it first", "The next raid is foretold, %s's loyalty -5, what they think of us -8" % w, true],
				["No letters from other houses", "Everyone's loyalty +1, %s's loyalty -4, what they think of us -12" % w, true]]}
		"refuge":
			var bed := Admission.free_beds(g) > 0
			return {"title": "%s has one bag" % short(p), "text": "There is no house to go home to any more, and they have not asked for anything yet." if not p.sect else "They have left the %s, and have not asked for anything yet." % home, "options": [
				["There is a bed for them", "Gain a disciple at %s%s" % [Data.STAGES[p.stage].name, ", relations with the %s -10" % home if p.sect else ""], bed, "No free bed"],
				["Give them silver for the road", "Lose 4 spirit stones, virtue +3, what they think of us +12", g.stock.spirit >= 4],
				["This is not an inn", "What they think of us -30", true]]}
		"swear":
			var w := Lives.short(d)
			return {"title": "Two cups and one jar 结义", "text": "%s has come to ask %s to be family. They say that neither of them has beaten the other for good, and that they are tired of trying." % [n, w], "options": [
				["Pour for both of them", "They will never march against us. %s's mood +10, relations with the %s +10" % [w, home] if p.sect else "They will never march against us. %s's mood +10" % w, true],
				["Not with one of theirs", "Everyone's loyalty +2, %s's loyalty -6, what they think of us -30" % w, true]]}
		"grave":
			return {"title": "Somebody at the tablet of %s" % p.eyed, "text": "%s has poured two cups, and drunk one. They only heard of it this week." % n, "options": [
				["Drink the other one with them", "What they think of us +25", true],
				["Leave them alone with it", "What they think of us +10, virtue +1", true],
				["Ask them to go", "What they think of us -25", true]]}
		"seat":
			var good: bool = p.feel >= 0
			return {"title": "%s sits in the high seat" % short(p), "text": ("The %s has a new master, and we know the face. What they think of us is good." if good else "The %s has a new master, and we know the face. What they think of us is not good.") % home, "options": [
				["Send something with our good wishes", "Lose 6 spirit stones, what they think of us +15, relations with the %s +10" % home, g.stock.spirit >= 6],
				["Ask for peace between the houses", "%d%%: 15 days of peace. Otherwise: nothing changes" % clampi(roundi(40 + p.feel * 0.5 + (25 if p.owe else 0)), 5, 95), true],
				["Remind them how we met", "Fame +4, what they think of us -15", true]]}
	return {"title": n, "text": "", "options": [["Continue", "", true]]}

static func choose(g: Dictionary, i: int) -> void:
	var v := view(g)
	if i < 0 or i >= v.options.size() or not v.options[i][2]: return
	var e: Dictionary = g.event
	var p := find(g, e.p)
	var d := Person.any(g, e.who)
	var them := _ready(g, p)
	g.event = {}
	_ours(g, func() -> void: _answer(g, e.what, p, d, them, i))

static func _answer(g: Dictionary, what: String, p: Dictionary, d: Dictionary, them: Array, i: int) -> void:
	match what:
		"meet", "challenge", "avenge":
			var other: bool = what != "meet" and them.size() > 1 and Person.might(them[1]) > Person.might(them[0])
			var n := (1 if them else 0) + int(other)
			if i < n:
				if i == 1: warm(p, -8)
				duel(g, p, them[i], what)
			else: _aside(g, p, what, i - n)
		"fallen": _judge(g, p, i)
		"warn": _warned(g, p, i)
		"letter": _letter(g, p, d, i)
		"refuge": _refuge(g, p, i)
		"swear":
			if i == 0:
				p.sworn = true
				p.owe = false
				warm(p, 20)
				Person.feel(g, d, "Sworn family with %s" % short(p), 10, 6)
				Mind.remember(g, d, "pride", "%s and I drank from the same jar" % short(p), 9)
				if p.sect: Sects.change(g, p.sect, 10, "%s and %s are sworn family" % [short(p), Lives.short(d)])
				note(g, p, "Swore to be family with %s" % Lives.short(d))
			else:
				_all(g, 2, "The master keeps our house to ourselves")
				Lives.loyalty(g, d, -6, "The master would not let me have a friend")
				warm(p, -30)
				note(g, p, "Was sent away with a full jar")
		"grave":
			warm(p, [25, 10, -25][i])
			if i == 1: g.virtue = minf(100, g.virtue + 1)
			p.eye = -1
			note(g, p, "Came to the grave of %s" % p.eyed)
		"seat": _seat(g, p, i)

static func _all(g: Dictionary, v: float, why: String) -> void: for d: Dictionary in g.disciples: Lives.loyalty(g, d, v, why)

static func _fame(g: Dictionary, v: int) -> void: g.fame = maxi(0, g.fame + v)

static func _aside(g: Dictionary, p: Dictionary, what: String, i: int) -> void:
	match [what, i]:
		["meet", 0]:
			warm(p, 10)
			Sects.change(g, p.sect, 3, "%s was shown round" % short(p))
			note(g, p, "Was shown round our mountain")
		["meet", 1]:
			warm(p, -6)
			_all(g, 1, "The master keeps an eye on strangers")
			note(g, p, "Was asked what they really wanted")
		["challenge", 0]:
			if Rng.chance(g, talk(g, p) / 100.0):
				warm(p, 12)
				Sim.say(g, "%s sat down, and stayed until the pot was empty." % p.name, "good")
				note(g, p, "Came to fight, and stayed for tea")
			else:
				_fame(g, -2)
				Sim.say(g, "%s left the cup where it was." % p.name, "bad")
				note(g, p, "Came to fight, and was offered tea")
		["avenge", 0]:
			if Rng.chance(g, maxi(8, talk(g, p) - 15) / 100.0):
				p.blood = false
				p.feel = maxf(p.feel, -15)
				Sim.say(g, "%s listened to the end, untied the white headband, and left it on the gate." % p.name, "good")
				note(g, p, "Came for blood, and went home without it")
			else:
				warm(p, -10)
				Sim.say(g, "%s listened to the end. It was not enough." % p.name, "bad")
		_:
			_fame(g, -3 if what == "challenge" else -5)
			if what == "challenge": warm(p, -5)
			Sim.say(g, "%s stood before the shut gate until dark, and then went home." % p.name, "bad")
			note(g, p, "Stood before our shut gate until dark")

## What becomes of somebody who lost everything on our grass.
static func _judge(g: Dictionary, p: Dictionary, i: int) -> void:
	match i:
		0:
			var kind := _feel(p, "spare")
			warm(p, kind)
			g.virtue = minf(100, g.virtue + 3)
			if kind > 10:
				p.owe = true
				p.blood = false
			Sim.say(g, "%s got up, looked at the hand that had helped, and went down the stair." % p.name, "info")
			note(g, p, "Was helped up and let go")
			_shut(g, p, 5, 9)
		1:
			warm(p, _feel(p, "shame"))
			_fame(g, 3)
			g.vault.append(Arms.roll(g, "weapon", clampi(p.stage / 3, 0, 3)))
			Sim.say(g, "%s walked home with an empty scabbard. By evening the whole province had heard of it." % p.name, "info")
			note(g, p, "Walked home with an empty scabbard")
			_shut(g, p, 6, 10)
		2:
			warm(p, -10)
			p.state = "held"
			Captives.hold(g, p.name, p.sect, p.stage, true, {"peer": p.id, "look": p.look})
			note(g, p, "Was put in our cell")
		3:
			var home := p.sect as String
			p.state = "gone"
			g.virtue = maxf(-100, g.virtue - 6)
			note(g, p, "Died on our mountain")
			Sim.say(g, "%s did not get up again. Nobody said anything on the way back to the houses." % p.name, "bad")
			if not home: return
			Sects.change(g, home, -14, "%s died here" % p.name)
			_replace(g, p)
			_mourn(g, p)

## Somebody loved them.
static func _mourn(g: Dictionary, p: Dictionary) -> void:
	var o := _make(g, p.sect, {"name": Rivals._name(g), "look": Rng.i(g, 0, 9999), "stage": 0})
	o.merge({"stage": maxi(1, p.stage - 1), "feel": -75.0, "of": p.name, "blood": true, "eye": p.eye, "eyed": p.eyed, "at": g.time - REST * Data.DAY}, true)
	_shut(g, o, 7, 13)
	note(g, o, "Was the pupil of %s" % p.name)
	Sim.say(g, "At the %s somebody has cut their hair for %s. Their name is %s." % [house(g, p), p.name, o.name], "bad")

static func _warned(g: Dictionary, p: Dictionary, i: int) -> void:
	p.owe = false
	g.foretold = true
	match i:
		0: g.trap = g.next_raid
		1:
			g.next_raid += 3 * Data.DAY
			warm(p, -6)
		2: warm(p, 10)
	Sim.say(g, "The %s will be here on day %d." % [house(g, p), int(g.next_raid / Data.DAY) + 1], "good")
	note(g, p, "Warned us of a raid by their own house")

static func _letter(g: Dictionary, p: Dictionary, d: Dictionary, i: int) -> void:
	match i:
		0:
			Person.feel(g, d, "A letter from %s" % short(p), 6, 4)
			d.insight = minf(100, d.insight + 6)
			warm(p, 8)
			note(g, p, "Writes to %s" % Lives.short(d))
		1:
			g.foretold = true
			Lives.loyalty(g, d, -5, "The master read my letter")
			warm(p, -8)
			Sim.say(g, "Between the lines about swords: %s, about day %d." % ["beasts from the hills" if g.raid_kind == "beast" else "raiders of the %s" % Sects.ALL[g.raid_sect].name, int(g.next_raid / Data.DAY) + 1], "good")
			note(g, p, "Learned that we read their letters")
		2:
			_all(g, 1, "The master keeps our house to ourselves")
			Lives.loyalty(g, d, -4, "The master burned my letter")
			warm(p, -12)
			note(g, p, "Had a letter sent back in ashes")

static func _refuge(g: Dictionary, p: Dictionary, i: int) -> void:
	match i:
		0: join(g, p)
		1:
			g.stock.spirit -= 4
			g.virtue = minf(100, g.virtue + 3)
			warm(p, 12)
			note(g, p, "Took our silver, and went on")
		2:
			warm(p, -30)
			note(g, p, "Was told that this is not an inn")

static func _seat(g: Dictionary, p: Dictionary, i: int) -> void:
	match i:
		0:
			g.stock.spirit -= 6
			warm(p, 15)
			Sects.change(g, p.sect, 10, "We wished their new master well")
		1:
			if Rng.chance(g, clampi(roundi(40 + p.feel * 0.5 + (25 if p.owe else 0)), 5, 95) / 100.0):
				g.sects[p.sect].truce = maxi(int(g.sects[p.sect].get("truce", 0)), int(g.time) + 15 * Data.DAY)
				p.owe = false
				Sim.say(g, "There is peace with the %s for fifteen days." % house(g, p), "good")
			else: Sim.say(g, "The answer of the %s was a blank sheet, folded twice." % house(g, p), "bad")
		2:
			_fame(g, 4)
			warm(p, -15)

## They become one of ours, with everything they can do.
static func join(g: Dictionary, p: Dictionary) -> Dictionary:
	var d := Admission.applicant(g)
	d.name = p.name
	d.look = p.look
	d.roots[p.el] = maxi(d.roots[p.el], 72)
	d.law = ""
	Admission.season(d, p.stage)
	d.loyal = clampf(45 + p.feel * 0.35, 25, 85)
	Renown.mark(d, "peer")
	Admission.join(g, d)
	if p.sect:
		Sects.change(g, p.sect, -10, "%s stayed with us" % p.name)
		_replace(g, p)
	left(g, p, d)
	return d

## Whatever way it happened, somebody who was theirs is ours.
static func left(g: Dictionary, p: Dictionary, d: Dictionary) -> void:
	p.state = "ours"
	p.seat = false
	note(g, p, "Became one of us")
	var o := eye(g, p)
	if o and o.id != d.id: Person.change_bond(g, o, d, 20)
	p.eye = -1

## Out of our cell again. how: sell, gift, swap, go, search, won.
static func freed(g: Dictionary, c: Dictionary, how: String) -> void:
	var p := find(g, c.get("peer", -1))
	if p.is_empty(): return
	if how == "won": return left(g, p, c.person)
	if how == "dead":
		p.state = "gone"
		note(g, p, "Died in our cell")
		_ours(g, func() -> void: _mourn(g, p))
		return
	if c.searched:
		p.stage = maxi(0, p.stage - 3)
		p.feel = -90.0
		p.blood = true
	else: warm(p, {"gift": 30, "go": 25, "swap": 5}.get(how, 0) + c.trust * 0.25)
	if how in ["gift", "go"] and p.feel > 0: p.owe = true
	note(g, p, "Came out of our cell without a name" if c.searched else "Came out of our cell")
	_shut(g, p, 3, 6)

# --- a duel ---

## Two people and everybody watching. It is fought like a bout of the great contest: the first to three.
static func duel(g: Dictionary, p: Dictionary, d: Dictionary, why: String) -> void:
	d.task = {}
	g.bout = {"who": d.id, "round": 0, "result": "", "peer": p.id, "why": why, "foes": [{"sect": p.sect if p.sect else g.sects.keys()[0], "el": p.el, "name": p.name, "look": p.look, "stage": p.stage, "might": float(might(g, p))}]}
	Cup._open(g)
	g.bout.last = "Everybody who could leave their work has come to watch."

## Called by Cup when one of them has three.
static func fought(g: Dictionary, d: Dictionary, won: bool) -> void:
	var b: Dictionary = g.bout
	var p := find(g, b.peer)
	b.result = "won" if won else "lost"
	Person.learn(d, "combat", 1.5)
	d.insight = minf(100, d.insight + (5 if won else 8))
	var mild: bool = b.why == "meet"
	_mark(p, d)
	if won:
		p.lost += 1
		warm(p, _feel(p, "beat") if not mild else maxi(4, _feel(p, "beat")))
		if not mild: _fame(g, 4)
		Person.feel(g, d, "Won a duel", 9, 3)
		Mind.remember(g, d, "pride", "I beat %s in front of everyone" % short(p), 7)
		b.last = "%s puts the sword down first, and bows. It is not a deep bow." % p.name if p.feel < 0 else "%s puts the sword down first, laughs, and bows." % p.name
		note(g, p, "Lost a duel against %s" % Lives.short(d))
		if b.why == "avenge":
			p.state = "held"
			p.back = g.time + Data.DAY
			g.peers.ask.append(p.id)
		elif not mild: _shut(g, p, 3, 6)
	else:
		p.won += 1
		warm(p, 5)
		d.hp = maxf(3, d.hp * {"meet": 0.75, "challenge": 0.5}.get(b.why, 0.15))
		if not mild: _fame(g, -2)
		Person.feel(g, d, "Lost a duel", -6 if not mild else -2, 3)
		Mind.remember(g, d, "slight", "%s beat me in front of everyone" % short(p), -5)
		b.last = "%s helps %s up. The lesson gave 8 insight." % [p.name, Lives.short(d)] if b.why != "avenge" else "%s stands over %s for a long time, and then goes home." % [p.name, Lives.short(d)]
		note(g, p, "Won a duel against %s" % Lives.short(d))
		if b.why == "avenge":
			p.blood = false
			p.feel = maxf(p.feel, -40)
			_ours(g, func() -> void: if Rng.chance(g, 0.4): Person.scar(g, d, "limp"))
	Sim.say(g, ("%s has beaten %s of the %s." if won else "%s has lost to %s of the %s.") % [d.name, p.name, house(g, p)] if p.sect else ("%s has beaten %s." if won else "%s has lost to %s.") % [d.name, p.name], "good" if won else "bad", d.id)

# --- what we can do ---

static func problem(g: Dictionary, p: Dictionary, k: String) -> String:
	if p.state != "home" and p.state != "road": return "Nobody can reach them now"
	if _busy(g) or g.raid_warned: return "Not now"
	if p.get("did", {}).get(k, -99999) > g.time - ACTS[k].rest * Data.DAY: return "Too soon after the last time"
	if not Sim.can_afford(g, ACTS[k].cost): return "Needs %s" % Sim.cost_text(ACTS[k].cost)
	if k == "duel" and able(g).is_empty(): return "Nobody can go"
	if k == "duel" and p.sworn: return "They are family"
	if k == "ask":
		if p.seat: return "They have a house of their own to lead"
		if p.feel < FRIEND: return "They do not think well enough of us"
		if Admission.free_beds(g) < 1: return "No free bed"
	return ""

static func ask_odds(p: Dictionary) -> int: return clampi(roundi((p.feel - 35) * 1.1 + (15 if p.owe else 0) + (25 if not p.sect else 0)), 5, 90)

static func act(g: Dictionary, p: Dictionary, k: String, who := -1) -> bool:
	if problem(g, p, k): return false
	if not p.has("did"): p.did = {}
	p.did[k] = g.time
	Sim.pay(g, ACTS[k].cost)
	_ours(g, func() -> void: _act(g, p, k, who))
	return true

static func _act(g: Dictionary, p: Dictionary, k: String, who: int) -> void:
	match k:
		"gift":
			warm(p, _feel(p, "gift"))
			note(g, p, "Had a gift from us")
		"duel":
			var them := _ready(g, p)
			var pick: Array = them.filter(func(d: Dictionary) -> bool: return d.id == who)
			note(g, p, "Had a challenge from us")
			duel(g, p, pick[0] if pick else them[0], "challenge")
		"ask":
			if Rng.chance(g, ask_odds(p) / 100.0): join(g, p)
			else:
				warm(p, -4)
				Sim.say(g, "%s wrote back: not yet." % p.name, "info")
				note(g, p, "Was asked to come over, and said not yet")

# --- the ranking 江湖榜 ---

## Everybody under heaven who is known for what they can do: {name, sect, stage, n, id (ours), p (somebody we know), face}.
static func ranking(g: Dictionary) -> Array:
	var out := []
	for d: Dictionary in Person.everyone(g): out.append({"name": d.name, "sect": "us", "stage": d.stage, "n": roundi(Person.might(d)), "id": d.id, "p": -1, "face": d})
	for id: String in g.sects:
		var head := known(g, id, Sects.ALL[id].leader)
		if head.is_empty() or not head.seat:
			var s := clampi(7 + int(g.time / Data.DAY / 40.0), 0, 12)
			out.append({"name": Sects.ALL[id].leader, "sect": id, "stage": s, "n": roundi(strength(g, s) * (0.95 + g.sects[id].power / 600.0)), "id": -1, "p": -1, "face": Sects.leader(id).merged({"stage": s}, true)})
		for f: Dictionary in Rivals.faces(g, id):
			if known(g, id, f.name): continue
			var s := usual(g, f)
			out.append({"name": f.name, "sect": id, "stage": s, "n": roundi(strength(g, s) * (0.9 + f.fame / 250.0)), "id": -1, "p": -1, "face": Sects.leader(id).merged({"look": f.look, "stage": s}, true)})
	for p: Dictionary in alive(g): out.append({"name": p.name, "sect": p.sect, "stage": p.stage, "n": might(g, p), "id": -1, "p": p.id, "face": face(p)})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.n > b.n if a.n != b.n else a.name < b.name)
	return out

## Written down every ten days, so that one can see who has gone up. The first of ours among the best ten is an occasion.
static func _count(g: Dictionary) -> void:
	var all := ranking(g)
	var best := 0
	g.peers.rank = {}
	for i in mini(30, all.size()):
		g.peers.rank[all[i].name] = i + 1
		if all[i].sect == "us" and best == 0: best = i + 1
	if best == 0 or g.peers.top and best >= g.peers.top: return
	var was: int = g.peers.top
	g.peers.top = best
	if best > 20 or was and was <= 20 and best > 10 or was and was <= 10 and best > 1: return
	var d := Person.any(g, all[best - 1].id)
	g.fame += 3 if best > 10 else (6 if best > 1 else 15)
	Sim.say(g, "The new ranking of all under heaven is on every tavern wall. %s of our house stands at number %d." % [d.name, best], "good", d.id)
	Mind.remember(g, d, "pride", "My name is on every tavern wall", 8)
