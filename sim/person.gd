class_name Person
## A disciple's creation, body, mood and bonds.

## Takes a trait away. Another side of them shows instead: everybody has two at least.
static func lose(r: Dictionary, d: Dictionary, what: String) -> void:
	d.traits.erase(what)
	while d.traits.size() < 2:
		var t: String = Rng.pick(r, Data.TRAITS.keys().slice(0, Data.BORN))
		if t != what and t not in d.traits and t not in Data.RARE_TRAITS: d.traits.append(t)

## The second thing one would say about them. Sects from before 1.5 may know people with only one.
static func other_side(d: Dictionary) -> String: return d.traits[mini(1, d.traits.size() - 1)]

static func create(g: Dictionary, at: Vector2) -> Dictionary:
	var name := ""
	# Given names are what the player sees, so they are kept apart while there are enough to go round.
	var names := {}
	var given := {}
	for o: Dictionary in everyone(g):
		names[o.name] = true
		given[o.name.get_slice(" ", 1)] = true
	for _i in 60:
		name = "%s %s" % [Rng.pick(g, Data.NAME_A), Rng.pick(g, Data.NAME_B)]
		if not names.has(name) and not (_i < 40 and given.has(name.get_slice(" ", 1))) and not g.fallen.has(name):
			break
	var traits := []
	while traits.size() < 2:
		var t: String = Rng.pick(g, Data.TRAITS.keys().slice(0, Data.BORN))
		if not traits.has(t) and t not in Data.RARE_TRAITS:
			traits.append(t)
	# A famous sect draws deeper roots and, now and then, a prodigy.
	var fame: int = g.get("fame", 0)
	if Rng.chance(g, 0.05 + minf(0.12, fame * 0.002)): traits.append("prodigy")
	var roots := {}
	for e: String in Data.ELS:
		roots[e] = Rng.i(g, 5, 45)
	roots[Rng.pick(g, Data.ELS)] = mini(99, Rng.i(g, 60, 95) + mini(15, fame / 8))
	var d := {
		"id": g.next_id, "name": name, "look": Rng.i(g, 0, 9999), "traits": traits, "roots": roots,
		"ambition": Rng.pick(g, Data.AMBITIONS.keys()), "ambition_done": false,
		"pos": at, "hp": 60.0, "food": Rng.between(g, 70, 95), "rest": Rng.between(g, 75, 100), "mood": 60.0, "moodlets": [],
		"stage": 0, "qi": 0.0, "law": "", "insight": 0.0, "scars": [],
		"skills": {"labor": Rng.between(g, 0, 4), "alchemy": Rng.between(g, 0, 4), "combat": Rng.between(g, 0, 4), "craft": Rng.between(g, 0, 4)}, "arms": {},
		"focus": "balanced", "prio": {}, "bonds": {}, "task": {}, "downed": false, "cool": 0, "despair": 0,
		"kills": 0, "brewed": 0, "core": "", "pill_day": -1,
		"mem": [], "wish": {}, "last": [], "why": "", "since": g.time,
	}
	_own_face(g, d)
	d.merge(Lives.fresh(g))
	Halls.fresh(d)
	Stats.fresh(d)
	d.made = g.time
	Zodiac.mark(g, d, d.born)
	g.next_id += 1
	set_focus(d, "balanced")
	Mind.remember(g, d, "home", "The day I found this mountain", 5)
	Arts.tally(g, d)
	d.hp = max_hp(d)
	return d

## Nobody arrives with the face of someone who is here already, as long as there are faces left.
static func _own_face(g: Dictionary, d: Dictionary) -> void:
	var seen := {}
	for o: Dictionary in everyone(g): seen[Portraits.resolved_file(Portraits.pick(o))] = true
	for _i in 60:
		if not seen.has(Portraits.resolved_file(Portraits.pick(d))): return
		d.look = (d.look + 1) % 10000

static func set_focus(d: Dictionary, focus: String) -> void:
	d.focus = focus
	for i in Data.JOBS.size():
		d.prio[Data.JOBS[i]] = Data.FOCI[focus].prio[i]
	d.task = {}

static func set_prio(d: Dictionary, job: String, v: int) -> void:
	d.prio[job] = v
	d.focus = "custom"

static var _stood := {}  ## number to place in the list of disciples

static func find(g: Dictionary, id: int) -> Dictionary:
	# People rarely change places in the list, so first look where they stood the last time.
	var all: Array = g.disciples
	var at: int = _stood.get(id, -1)
	if at >= 0 and at < all.size() and all[at].id == id: return all[at]
	for i in all.size():
		if all[i].id == id:
			_stood[id] = i
			return all[i]
	return {}

## Those at home who answer to the master, which is everybody but the master.
static func folk(g: Dictionary) -> Array:
	return g.disciples.filter(func(d: Dictionary) -> bool: return not d.get("me", false))

## One of the disciples by chance, or the master when nobody else is left.
static func someone(g: Dictionary) -> Dictionary:
	var all := folk(g)
	return Rng.pick(g, all if all else g.disciples)

## Those at home, those on the road, and those in the daughter house.
static func everyone(g: Dictionary) -> Array:
	var out: Array = g.disciples + g.get("away", {}).get("disciples", [])
	for t: Dictionary in g.region.trips: out.append_array(t.party)
	return out + Peak.here(g)

## Someone at home or on the road, or {}.
static func any(g: Dictionary, id: int) -> Dictionary:
	if id < 0: return {}
	var d := find(g, id)
	if d: return d
	for o: Dictionary in everyone(g):
		if o.id == id: return o
	return {}

## What gear, arts and path add, kept up to date by Arts.tally.
static func sum(d: Dictionary, key: String) -> float:
	return d.sum.get(key, 0.0) + Stats.adds(d, key)

## One number for how much of a match someone is in a fight.
static func might(d: Dictionary) -> float:
	return attack(d) + max_hp(d) / 12.0

## The strongest first. Everybody is weighed once, not once for each time two of them are compared.
static func strongest(list: Array) -> Array:
	var force := {}
	for d: Dictionary in list: force[d.id] = might(d)
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return force[a.id] > force[b.id])
	return list

static func realm(d: Dictionary) -> int:
	return Data.STAGES[d.stage].realm

static var _full := {}  ## number to full health, while `_fight` holds
static var _fight := false

## In a fight, and in a crowd, everybody's full health is asked for many times in one step. Until `rested` it is worked out once for each.
static func fighting() -> void:
	_full = {}
	_fight = true

static func rested() -> void: _fight = false

static func max_hp(d: Dictionary) -> float:
	if not _fight: return _max_hp(d)
	var id: int = d.get("id", -1)
	if id < 0: return _max_hp(d)
	if not _full.has(id): _full[id] = _max_hp(d)
	return _full[id]

static func _max_hp(d: Dictionary) -> float:
	var v: float = 60.0 + Cultivation.level(d) * 20.0
	if d.traits.has("hardy"): v *= 1.2
	if d.traits.has("adamant"): v *= 1.25
	if d.law == "mountain": v *= 1.2
	if d.traits.has("beastborn"): v *= 1.2
	return v * (1.0 + sum(d, "health")) * pow(0.9, d.scars.count("limp"))

static func attack(d: Dictionary) -> float:
	var v: float = 4.0 + d.skills.combat * 0.9 + Cultivation.level(d) * 3.0
	if d.traits.has("reckless"): v *= 1.2
	if d.traits.has("swordheart"): v *= 1.3
	if d.law == "blade": v *= 1.35
	if d.law == "ember": v *= 1.1
	if d.get("tiger", false): v *= 1.25
	v *= 1.0 + Demonic.bite(d) + Husk.bite(d)
	if d.traits.has("toolborn"): v *= 1.15
	if d.sum.get("last", 0.0) and d.hp < max_hp(d) * 0.5: v *= 1.0 + d.sum.last
	v *= 1.0 + Court.by_rule(d, "attack") / 100.0
	return v * (1.0 + sum(d, "attack") + d.skills.qisense * 0.005 + (d.skills.beast * 0.01 if d.gear.has("beast") else 0.0))

static func armor(d: Dictionary) -> float:
	return clampf(d.stage * 0.05 + d.skills.guard * 0.01 + sum(d, "armor") + (0.08 if d.traits.has("adamant") else 0.0), 0.0, 0.6)

static func work_speed(d: Dictionary, skill: String) -> float:
	var v: float = 0.7 + d.skills[skill] * 0.05
	if d.traits.has("diligent"): v *= 1.25
	if d.traits.has("dreamer"): v *= 0.85
	if skill == "alchemy" and d.traits.has("emberear"): v *= 1.3
	if d.mood < 25: v *= 0.7
	v *= d.get("yoke", 1.0)
	if d.get("spur", 0) > 0: v *= 1.2
	if d.get("twin", 0) > 0: v *= 2.0
	v *= Climate.work(d) * (1.0 + Court.by_rule(d, "work") / 100.0)
	if d.task.has("for_job"): v *= 1.0 + d.job.get("boost", 0.0)
	v *= 1.0 + d.get("crew", 0.0) + d.get("kit", 0.0)
	return v * (1.0 + sum(d, "work")) * Lineage.pace(d, skill)

static func learn(d: Dictionary, skill: String, xp: float) -> void:
	d.skills[skill] = minf(20.0, d.skills[skill] + xp * (1.0 + 0.4 * d.flair[skill]) * maxf(0.5, 1.0 + 0.04 * Stats.edge(d, "wit")) / (1.0 + d.skills[skill] * 0.6))

static func feel(g: Dictionary, d: Dictionary, text: String, val: int, days: float) -> void:
	d.moodlets = d.moodlets.filter(func(m: Dictionary) -> bool: return m.text != text)
	d.moodlets.append({"text": text, "val": val, "until": g.time + int(days * Data.DAY)})

static func friends(d: Dictionary) -> int:
	var n := 0
	for id: int in d.bonds: if d.bonds[id] >= 40: n += 1
	return n

## Family, and those who share a lamp or a lesson. They take no room away from friends.
static func tied(a: Dictionary, b: Dictionary) -> bool:
	var pa: Array = a.get("parents", [])
	var pb: Array = b.get("parents", [])
	return a.get("partner", -1) == b.id or a.get("master", -1) == b.id or b.get("master", -1) == a.id or a.id in pb or b.id in pa or pa.any(func(p: int) -> bool: return p in pb)

## Nobody has a heart for everybody: how many close friends somebody can have.
static func room(d: Dictionary) -> int: return 3 + (1 if d.traits.has("warm") else 0) + (1 if Mind.temper(d).social > 0.7 else 0)

## The friend who has to make room for a new one. {full, id, v}: id is the one who means least.
static func _least(g: Dictionary, d: Dictionary) -> Dictionary:
	var n := 0
	var out := {"full": false, "id": -1, "v": 999.0}
	for id: int in d.bonds:
		if d.bonds[id] < 40: continue
		var o := any(g, id)
		if o.is_empty() or o.get("me", false) or tied(d, o): continue
		n += 1
		if d.bonds[id] < out.v: out.merge({"id": id, "v": d.bonds[id]}, true)
	out.full = n >= room(d)
	return out

## Whether there is room for a friendship between them. Something great between two people makes its own.
static func _room(g: Dictionary, a: Dictionary, b: Dictionary, v: float) -> bool:
	if a.get("me", false) or b.get("me", false) or tied(a, b): return true
	var out := []
	for d: Dictionary in [a, b]:
		var x := _least(g, d)
		if not x.full: continue
		if v < 10 or x.v >= 70: return false
		out.append([d, any(g, x.id)])
	for p: Array in out:
		p[0].bonds[p[1].id] = 38.0
		p[1].bonds[p[0].id] = 38.0
	return true

## For a sect from before there was such a thing as room: everybody keeps the friends who mean the most.
static func sift(g: Dictionary) -> void:
	var all := {}
	for d: Dictionary in everyone(g): all[d.id] = d
	var pairs := []
	for d: Dictionary in all.values():
		for id: int in d.bonds: if id > d.id and d.bonds[id] >= 40 and all.has(id) and not (d.get("me", false) or all[id].get("me", false) or tied(d, all[id])): pairs.append([d.bonds[id], d, all[id]])
	pairs.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0] if x[0] != y[0] else [x[1].id, x[2].id] < [y[1].id, y[2].id])
	var n := {}
	for p: Array in pairs:
		if n.get(p[1].id, 0) < room(p[1]) and n.get(p[2].id, 0) < room(p[2]):
			for d: Dictionary in [p[1], p[2]]: n[d.id] = n.get(d.id, 0) + 1
		else:
			p[1].bonds[p[2].id] = 38.0
			p[2].bonds[p[1].id] = 38.0

static func rivals(d: Dictionary) -> int:
	var n := 0
	for id: int in d.bonds: if d.bonds[id] <= -30: n += 1
	return n

## What the mood is drifting towards, itemised.
static func mood_reasons(d: Dictionary) -> Array:
	var out := [["Everyday life", 50]]
	if d.traits.has("serene"): out.append(["Serene", 10])
	var f := friends(d)
	if f: out.append(["Close friends", mini(15, f * 6)])
	var r := rivals(d)
	if r: out.append(["Rivals", maxi(-15, r * -5)])
	if d.food < 20: out.append(["Hungry", -20])
	if d.rest < 15: out.append(["Exhausted", -12])
	if d.hp < max_hp(d) * 0.5: out.append(["In pain", -10])
	var demons: int = d.scars.count("demon")
	if demons: out.append(["Heart demon", -8 * demons])
	if d.ambition_done: out.append(["Ambition fulfilled", 12])
	if sum(d, "mood") >= 1: out.append(["Good things about them", int(sum(d, "mood"))])
	if d.demon >= 40: out.append(["An inner demon stirs", int(d.demon * -0.15)])
	if d.feud >= 0: out.append(["A feud", -5])
	if d.get("faithful", 0): out.append(["What this sect believes", d.faithful])
	if d.get("severed", ""): out.append(["Half of them is gone", -4])
	out.append_array(d.get("court", {}).get("mood", []))
	for m: Dictionary in d.moodlets:
		out.append([m.text, m.val])
	# The more somebody has to be glad of, the less the next thing adds, and the same goes for sorrow. Without this a long
	# game makes everybody blissful whatever happens, and one bad night breaks a whole sect.
	var glad := 0.0
	var sad := 0.0
	for r_: Array in out.slice(1):
		if r_[1] > 0: glad += r_[1]
		else: sad -= r_[1]
	var used := roundi(_wear(glad, 15, 32) - glad)
	var numb := roundi(sad - _wear(sad, 25, 32))
	if used: out.append(["One gets used to good things", used])
	if numb: out.append(["After so much grief, more hardly hurts", numb])
	return out

## Counts in full up to `free`, then less and less, and never more than `free` + `more`.
static func _wear(v: float, free: float, more: float) -> float:
	return v if v <= free else free + more * (1.0 - exp((free - v) / more))

static func mood_target(d: Dictionary) -> float:
	var s := 0.0
	for r: Array in mood_reasons(d):
		s += r[1]
	return clampf(s, 0, 100)

static func check_ambition(g: Dictionary, d: Dictionary) -> void:
	if d.ambition_done:
		return
	var ok := false
	match d.ambition:
		"ascend": ok = realm(d) >= 2
		"alchemist": ok = d.brewed >= 8
		"slayer": ok = d.kills >= 5
		"friend": ok = friends(d) >= 2
		"scholar": ok = d.insight >= 60
	if ok:
		d.ambition_done = true
		d.insight = minf(100, d.insight + 20)
		Rivalry.murmur(g, "aim", "%s fulfilled an ambition: %s. Insight +20." % [d.name, Data.AMBITIONS[d.ambition][0].to_lower()], "small", d.id)

## How naturally two people get on, 0 to 1. Fixed for each pair.
static func click(a: Dictionary, b: Dictionary) -> float:
	return float(hash(mini(a.look, b.look) * 10007 + maxi(a.look, b.look)) % 100) / 100.0

## Called once an hour: people who share a place grow closer, or don't.
static func mingle(g: Dictionary) -> void:
	var own := {}
	# Among many, a quarter of the pairs is looked at each hour, for four hours at once.
	var part := 4 if Crowd.many(g) else 1
	var turn := int(g.time / Data.HOUR) % part
	for p: Array in Crowd.pairs(g, 3.0):
		var a: Dictionary = p[0]
		var b: Dictionary = p[1]
		if a.downed or b.downed or (int(a.id) + int(b.id)) % part != turn: continue
		for t: Dictionary in p:
			if not own.has(t.id): own[t.id] = [Climate.strain(t) > 4, 0.02 * Stats.edge(t, "grace"), 0.35 if t.traits.has("warm") else 0.0, -0.3 if t.traits.has("proud") else 0.0]
		var v := click(a, b) * 0.8 - 0.2 + Zodiac.warmth(a, b)
		if own[a.id][0] and own[b.id][0]: v -= 0.25  # heat shortens tempers
		for t: Dictionary in p:
			v += own[t.id][1]
			v += own[t.id][2]
			v += own[t.id][3]
		_bond(g, a, b, v * part)

static func _bond(g: Dictionary, a: Dictionary, b: Dictionary, v: float) -> void:
	var old: float = a.bonds.get(b.id, 0.0)
	var now := clampf(old + v, -100, 100)
	if old < 40 and now >= 40 and not _room(g, a, b, v): now = 39.0
	a.bonds[b.id] = now
	b.bonds[a.id] = now
	if old < 40 and now >= 40:
		for x: Array in [[a, b], [b, a]]: Mind.remember(g, x[0], "friend", "%s became a true friend" % x[1].name.get_slice(" ", 1), 8, x[1].id)
		Rivalry.murmur(g, "friend", "%s and %s have become close friends." % [a.name, b.name], "good" if a.get("mine", false) or b.get("mine", false) or Myself.is_me(a) or Myself.is_me(b) else "small", a.id)
	elif old > -30 and now <= -30:
		for x: Array in [[a, b], [b, a]]: Mind.remember(g, x[0], "rival", "%s crossed me once too often" % x[1].name.get_slice(" ", 1), -8, x[1].id)
		Sim.say(g, "%s and %s have become rivals." % [a.name, b.name], "bad", a.id)

static func change_bond(g: Dictionary, a: Dictionary, b: Dictionary, v: float) -> void:
	_bond(g, a, b, v)

static func scar(g: Dictionary, d: Dictionary, id: String) -> void:
	d.scars.append(id)
	d.hp = minf(d.hp, max_hp(d))
	Sim.say(g, "%s is left with a lasting scar: %s." % [d.name, Data.SCARS[id][0].to_lower()], "bad", d.id)

static func remove(g: Dictionary, d: Dictionary, died: bool) -> void:
	Haul.drop(g, d)
	if d.get("me", false):
		# On the road somebody always finds the master in time.
		if died and Roam.on(g):
			d.merge({"hp": 1.0, "downed": true}, true)
			return
		# The seat does not stay empty: somebody takes it, or it is over.
		if not Heir.succeed(g, "fell" if died else "aside"): g.lost = true
		return
	Kin.gone(g, d, died)
	Clan.gone(g, d, died)
	Cast.gone(g, d, died)
	Lineage.gone(g, d, died)
	g.disciples.erase(d)
	Peak.here(g).erase(d)
	Husk.adrift(g, d, died)
	if died:
		Saga.bury(g, d)
		Souls.bury(g, d)
	# A question about someone who is no longer here does not need an answer.
	if g.event and d.id in [g.event.get("who", -1), g.event.get("other", -1)]: g.event = {}
	if g.bout and g.bout.who == d.id: g.bout = {}
	var paper := Board.find(g, d.mission)
	if paper:
		paper.taken = -1
		if paper.order: Board.remove(g, paper)
	Items.inherit(g, d, died)
	for o: Dictionary in everyone(g):
		var b: float = o.bonds.get(d.id, 0.0)
		o.bonds.erase(d.id)
		if died:
			feel(g, o, "Mourning %s" % d.name, -22 if b >= 40 else -8, 6)
			Mind.remember(g, o, "loss", "We lost %s" % d.name.get_slice(" ", 1), -10 if b >= 40 else -5)
		if died and d.id in [o.partner, o.master]: o.demon = minf(100, o.demon + 30)
	if died:
		g.fallen.append(d.name)
	if everyone(g).all(func(o: Dictionary) -> bool: return o.get("me", false)):
		g.lost = true
