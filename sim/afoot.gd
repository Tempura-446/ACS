class_name Afoot
## Who else is on the roads 行路众生: carts between towns, envoys with gifts, armies of the sects at war, tides of beasts, and
## whoever is on the way to us. They all go from place to place, take hours for it, and can be met by a party of ours.
## All of it has a luck and numbers of its own (see `_ours`), so a world made before this plays out as it would have.

const KINDS := {
	"cart": "Two mules, one driver, and a price for everything.",
	"envoy": "A letter with three seals, and a present wrapped in red.",
	"army": "Marching in step, with somebody else's name on the banner.",
	"tide": "Everything with teeth has come down from the hills and walks the same way.",
	"raid": "They are on the road to our gate.",
	"threat": "They mean to put their banner where ours stands.",
}
## What a party can do about them: [label, what it means].
const WAYS := {
	"guard": ["See them safely through", "They pay for a quiet road, and their masters hear of it."],
	"rob": ["Rob them", "Their goods are ours. So is the shame."],
	"greet": ["Ride with them a while", "Good company on the road is remembered."],
	"join": ["Fight beside them", "They will strike harder. The other side will know who helped."],
	"harry": ["Harry them on the way", "Broken wheels, stolen boots, arrows at night. They arrive weaker."],
	"hunt": ["Thin the herd", "Hides and cores, and villages that sleep again."],
}
const REST := 12  ## hours a tide stays in one place
const AID := {"rice": 12, "wood": 8}
const DAYS := [16, 13, 10]  ## between two beast tides

static func fresh(g: Dictionary) -> void:
	if not g.has("afoot"): g.afoot = {"rng": absi(hash("%d afoot" % int(g.seed))) & 0xffffffff, "n": 1, "list": [], "tide": maxi(g.time, 14 * Data.DAY) + (3 + absi(int(g.seed)) % 6) * Data.DAY, "marched": 0, "met": 0}

static func open(g: Dictionary) -> bool:
	return Region.open(g)

static func by_id(g: Dictionary, id: int) -> Dictionary:
	for m: Dictionary in g.afoot.list: if m.id == id: return m
	return {}

## Runs something with the luck of the roads instead of the luck of the valley.
static func _ours(g: Dictionary, what: Callable) -> void:
	var keep: int = g.rng
	g.rng = g.afoot.rng
	what.call()
	g.afoot.rng = g.rng
	g.rng = keep

# --- where they are ---

static func pos(g: Dictionary, m: Dictionary, when := -1.0) -> Vector2:
	var t: float = g.time if when < 0 else when
	return Lands.trail(Lands.spot(g, m.from), Lands.spot(g, m.to), (t - m.start) / maxf(1.0, m.at - m.start))

static func hours_left(g: Dictionary, m: Dictionary) -> int:
	return maxi(0, ceili((m.at - g.time) / float(Data.HOUR)))

## Word only comes from roads we know. Nobody can hide a march on our own land.
static func seen(g: Dictionary, m: Dictionary) -> bool:
	if m.kind in ["raid", "threat"] or Beyond.senses(g): return true
	var p := pos(g, m)
	return p.distance_to(Region.HOME) < 90 or g.region.sites.any(func(s: Dictionary) -> bool: return s.known and p.distance_to(Vector2(s.x, s.y)) < 48)

static func all_seen(g: Dictionary) -> Array:
	return g.afoot.list.filter(func(m: Dictionary) -> bool: return seen(g, m)) if open(g) else []

static func _the(id: String) -> String: return "the %s" % Sects.ALL[id].name

static func name_of(g: Dictionary, m: Dictionary) -> String:
	match m.kind:
		"cart": return "Caravan of the %s" % Sects.ALL[m.sect].name if m.sect else "Cart of %s" % MartLore.HOUSES[m.house].name if m.get("house", "") else "Cart from %s" % Roam.name_at(g, m.home)
		"envoy": return "Envoy of the %s" % Sects.ALL[m.sect].name
		"army": return "War band of the %s" % Sects.ALL[m.sect].name
		"tide": return "Beast tide 兽潮"
		"raid": return "Beasts on their way to us" if not m.sect else "The %s, on their way to us" % Sects.ALL[m.sect].name
	return "The %s, marching on %s" % [Sects.ALL[m.sect].name, Roam.name_at(g, m.to)]

static func to_name(g: Dictionary, m: Dictionary) -> String:
	return "our own gate" if m.to < 0 else (Roam.name_at(g, m.to) if Region.site(g, m.to).known else "somewhere in the mist")

static func trouble(g: Dictionary, m: Dictionary) -> bool:
	return m.get("trouble", 0) > g.time

## One line about where they are and what they are doing.
static func line(g: Dictionary, m: Dictionary) -> String:
	if trouble(g, m): return "Stopped by bandits. They can hold out for %d hours." % ceili((m.trouble - g.time) / float(Data.HOUR))
	if m.start > g.time: return "Resting at %s. Moves on in %d hours." % [Roam.name_at(g, m.from), ceili((m.start - g.time) / float(Data.HOUR))]
	return "Bound for %s, %d hours away." % [to_name(g, m), hours_left(g, m)]

# --- setting out ---

static func add(g: Dictionary, kind: String, from: int, to: int, more := {}) -> Dictionary:
	var m := {"id": g.afoot.n, "kind": kind, "sect": "", "from": from, "to": to, "home": from, "start": g.time, "at": g.time + Lands.hours(g, from, to) * Data.HOUR, "goods": {}, "might": 0.0, "help": 0.0, "met": false}
	g.afoot.n += 1
	m.merge(more, true)
	g.afoot.list.append(m)
	return m

static func seat(g: Dictionary, sect: String) -> int:
	for s: Dictionary in g.region.sites: if s.sect == sect: return s.id
	return -1

static func _kinds(g: Dictionary, kind: String) -> Array:
	return g.afoot.list.filter(func(m: Dictionary) -> bool: return m.kind == kind)

## Goods agreed on between a sect and us. They are ours when they come through the gate, and not before.
static func caravan(g: Dictionary, sect: String) -> void:
	add(g, "cart", seat(g, sect), -1, {"sect": sect, "goods": Sects.ALL[sect].goods.duplicate(), "might": 18 + g.sects[sect].power * 0.12})

static func daily(g: Dictionary) -> void:
	if not open(g): return
	_ours(g, func() -> void:
		_carts(g)
		_envoys(g)
		_armies(g)
		_tides(g))
	_shadows(g)

static func _towns(g: Dictionary) -> Array:
	return g.region.sites.filter(func(s: Dictionary) -> bool: return Town.is_town(s) and not hurt(g, s))

static func _carts(g: Dictionary) -> void:
	var towns := _towns(g)
	if towns.size() < 2: return
	for i in 2:
		if _kinds(g, "cart").size() >= 6 or not Rng.chance(g, 0.6): continue
		# From where a thing is cheap to where it is dear, and most of them for one of the great houses.
		var x := Trade.errand(g, towns)
		if x.is_empty(): continue
		var n := Rng.i(g, 2, 4)
		add(g, "cart", x[0].id, x[1].id, {"goods": {x[2]: Market.GOODS[x[2]].lot * n}, "might": 10.0 + g.time / float(Data.DAY) * 0.3, "house": Rng.pick(g, MartLore.HOUSES.keys()) if Rng.chance(g, 0.7) else ""})
		Trade.push(g, x[0], x[2], -n)

static func _envoys(g: Dictionary) -> void:
	if _kinds(g, "envoy").size() >= 2 or not Rng.chance(g, 0.3): return
	var a: String = Rng.pick(g, g.sects.keys())
	if g.sects[a].rel >= 10 and Rng.chance(g, 0.4):
		add(g, "envoy", seat(g, a), -1, {"sect": a})
		return
	var b: String = Rng.pick(g, g.sects.keys().filter(func(x: String) -> bool: return x != a))
	if not Sects.at_war(g, a) and Sects.tie(g, a, b) > -45: add(g, "envoy", seat(g, a), seat(g, b), {"sect": a})

## A war is fought on the roads: one side marches, then the other.
static func _armies(g: Dictionary) -> void:
	for w: Dictionary in g.wars:
		if _kinds(g, "army").any(func(m: Dictionary) -> bool: return m.sect in [w.a, w.b]): continue
		var a: String = w.b if w.get("last", "") == w.a else w.a
		w.last = a
		var b := Sects.other(w, a)
		var land := Region.held(g, b)
		var to: int = land[0].id if land and Rng.chance(g, 0.6) else seat(g, b)
		add(g, "army", seat(g, a), to, {"sect": a, "foe": b, "might": g.sects[a].power * 0.42})

static func _tides(g: Dictionary) -> void:
	if g.goal < 6 or g.time < g.afoot.tide or _kinds(g, "tide"): return
	g.afoot.tide = g.time + int(Rng.between(g, 0.8, 1.3) * DAYS[g.hard] * Data.DAY)
	var from: Array = g.region.sites.filter(func(s: Dictionary) -> bool: return s.kind in ["lair", "rift"])
	var s: Dictionary = Rng.pick(g, from)
	var beast: String = Rng.pick(g, Roam.WILD[Lands.biome(s)])
	var m := add(g, "tide", s.id, s.id, {"beast": beast, "way": [s.id], "left": Rng.i(g, 3, 4), "might": (22 + g.time / float(Data.DAY) * 0.9) * [0.8, 1.0, 1.25][g.hard]})
	if not _onward(g, m): g.afoot.list.erase(m)
	else: Sim.say(g, "A beast tide has come down from %s and is moving from place to place." % (s.name if s.known else "somewhere in the mist"), "bad")

## The next stop of a tide: a road it has not walked yet. Beasts can smell a town.
static func _onward(g: Dictionary, m: Dictionary) -> bool:
	var ways: Array = Lands.roads(g, m.to).filter(func(id: int) -> bool: return id >= 0 and not m.way.has(id))
	if m.left <= 0 or ways.is_empty(): return false
	var towns: Array = ways.filter(func(id: int) -> bool: return Town.is_town(Region.site(g, id)) or Region.site(g, id).owner == "us")
	var to: int = Rng.pick(g, towns if towns and Rng.chance(g, 0.6) else ways)
	m.from = m.to
	m.to = to
	m.way.append(to)
	m.left -= 1
	m.start = g.time + REST * Data.HOUR
	m.at = m.start + int(Lands.hours(g, m.from, to) * 1.5) * Data.HOUR
	return true

## Those on their way to us or to our land are kept in step with the raid or the threat they stand for.
static func _shadows(g: Dictionary) -> void:
	var keep := []
	for s: Dictionary in g.region.sites:
		if not s.threat or s.owner != "us": continue
		var m := _shadow(g, "threat", s.threat.sect, s.id, seat(g, s.threat.sect), s.threat.until)
		m.might = float(Region.danger(g, s, "hold"))
		keep.append(m)
	if (g.raid_warned or g.foretold) and not g.enemies and not g.raiding and g.next_raid > g.time and g.next_raid - g.time < 3 * Data.DAY:
		var who: String = g.raid_sect if g.raid_kind != "beast" else ""
		var den := -1
		for s: Dictionary in g.region.sites: if s.kind == "lair" and (den < 0 or Region.hours(s) < Region.hours(Region.site(g, den))): den = s.id
		var m := _shadow(g, "raid", who, -1, seat(g, who) if who else den, g.next_raid)
		m.might = g.sects[who].power * 0.42 if who else Combat.pressure(g) * 0.9 + 16
		m.met = g.trap > 0 and g.trap == g.next_raid
		keep.append(m)
	g.afoot.list = g.afoot.list.filter(func(m: Dictionary) -> bool: return m.kind not in ["raid", "threat"] or keep.has(m))

static func _shadow(g: Dictionary, kind: String, sect: String, to: int, from: int, at: int) -> Dictionary:
	for m: Dictionary in g.afoot.list:
		if m.kind == kind and m.sect == sect and m.to == to:
			m.at = at
			return m
	return add(g, kind, from, to, {"sect": sect, "start": mini(g.time, at - Lands.hours(g, from, to) * Data.HOUR), "at": at})

# --- on the way ---

static func hourly(g: Dictionary) -> void:
	if not open(g): return
	_shadows(g)
	_ours(g, func() -> void: _all_go(g))

static func _all_go(g: Dictionary) -> void:
	for m: Dictionary in g.afoot.list.duplicate():
		if not g.afoot.list.has(m) or m.kind in ["raid", "threat"]: continue
		if m.has("trouble"):
			if g.time < m.trouble:
				_wait(m, Data.HOUR)
				continue
			_lost(g, m, "Bandits emptied it")
			continue
		if g.time < m.start: continue
		_wait(m, int(Skies.slow(g, pos(g, m)) * Data.HOUR))
		if m.kind == "cart" and _in_danger(g, m): continue
		if g.time >= m.at: _arrive(g, m)

static func _wait(m: Dictionary, steps: int) -> void:
	m.start += steps
	m.at += steps

## Parties of ours are slowed by the same weather. Those with an appointment set out early enough.
static func wade(g: Dictionary) -> void:
	for t: Dictionary in g.region.trips:
		if t.stage not in ["out", "back", "roam"] or t.aim in ["fair", "war", "realm", "hold", "rescue"] or g.time >= t.at or t.stage == "roam" and (Roam.here(g) or Upper.on(g)): continue
		var by := int(Skies.slow(g, trip_pos(g, t)) * Data.HOUR)
		# Nobody has left later than now.
		t.start = mini(g.time, t.start + by)
		t.at += by

static func trip_ends(g: Dictionary, t: Dictionary) -> Array:
	if t.has("meet"): return [Region.HOME, Vector2(t.meet.x, t.meet.y)]
	if t.stage == "roam": return [Lands.spot(g, t.site if Roam.here(g) else g.roam.from), Lands.spot(g, t.site)]
	return [Lands.spot(g, t.get("from", -1)), Lands.spot(g, t.site)]

static func trip_pos(g: Dictionary, t: Dictionary) -> Vector2:
	var e := trip_ends(g, t)
	var u: float = (g.time - t.start) / maxf(1.0, t.at - t.start)
	return Lands.trail(e[0], e[1], 1.0 - u if t.stage == "back" else u)

## Beasts and armies on the same road are bad for trade, and so are men with sticks.
static func _in_danger(g: Dictionary, m: Dictionary) -> bool:
	var p := pos(g, m)
	for o: Dictionary in g.afoot.list:
		if o.kind in ["tide", "army"] and pos(g, o).distance_to(p) < 20 and Rng.chance(g, 0.12):
			_lost(g, m, "It met the beast tide" if o.kind == "tide" else "Soldiers needed the mules")
			return true
	if m.met or g.goal < 5 or m.at - g.time < 4 * Data.HOUR or not Rng.chance(g, 0.007): return false
	m.trouble = g.time + 22 * Data.HOUR
	if m.sect and m.to < 0 or seen(g, m): Sim.say(g, "%s has been stopped by bandits. Whoever goes there within the day may still save it." % name_of(g, m), "bad")
	return true

static func _lost(g: Dictionary, m: Dictionary, why: String) -> void:
	g.afoot.list.erase(m)
	for k: String in m.goods: if g.market.now.has(k): Market._nudge(g, k, 1.06)
	if m.to < 0 and m.sect: Sim.say(g, "The caravan from the %s will not come. %s." % [Sects.ALL[m.sect].name, why], "bad")

static func _arrive(g: Dictionary, m: Dictionary) -> void:
	var s := Region.site(g, m.to)
	if m.kind != "tide": g.afoot.list.erase(m)
	match m.kind:
		"cart":
			if m.to < 0:
				for res: String in m.goods: g.stock[res] += m.goods[res]
				Sim.say(g, "A caravan from the %s brings %s." % [Sects.ALL[m.sect].name, Sim.cost_text(m.goods)], "good")
			else:
				for k: String in m.goods:
					Market._nudge(g, k, 0.98)
					Trade.push(g, s, k, m.goods[k] / float(Market.GOODS[k].lot))
		"envoy":
			if m.to < 0:
				Sects.change(g, m.sect, 3, "Their envoy drank our tea")
				Sim.say(g, "An envoy of the %s drank two cups of tea, said nothing important, and left pleased." % Sects.ALL[m.sect].name, "good")
			elif s.sect and s.sect != m.sect: Sects._tie(g, m.sect, s.sect, 6)
		"army": _clash(g, m, s)
		"tide": _trample(g, m, s)

## An army reaches the land or the gate it marched on.
static func _clash(g: Dictionary, m: Dictionary, s: Dictionary) -> void:
	# The war may have ended, or the land changed hands, while they were walking.
	if Sects.at_war(g, m.sect).is_empty() or Sects.at_war(g, m.sect) != Sects.at_war(g, m.foe) or s.sect != m.foe and s.owner != m.foe: return
	var won := Rng.chance(g, chance(g, m))
	var loser: String = m.foe if won else m.sect
	g.sects[loser].power = maxf(22, g.sects[loser].power - 2)
	if won and s.sect: g.sects[m.foe].wealth = maxf(0, g.sects[m.foe].wealth - 8)
	elif won: s.owner = m.sect
	if not s.known: return
	if s.sect: Sim.say(g, ("The %s has broken into the outer yards of the %s." if won else "The %s stood before the gate of the %s for a day, and went home.") % [Sects.ALL[m.sect].name, Sects.ALL[m.foe].name], "info")
	else: Sim.say(g, ("The %s has taken %s from the %s." if won else "The %s could not take %s from the %s.") % [Sects.ALL[m.sect].name, s.name, Sects.ALL[m.foe].name], "info")

## Whether an army will win where it is going, 0 to 1.
static func chance(g: Dictionary, m: Dictionary) -> float:
	return clampf(0.5 + (g.sects[m.sect].power - g.sects[m.foe].power) / 160.0 - 0.06 + m.help, 0.1, 0.9)

static func _trample(g: Dictionary, m: Dictionary, s: Dictionary) -> void:
	if s.sect:
		# A sect has walls, and people on them.
		g.sects[s.sect].power = maxf(22, g.sects[s.sect].power - 2)
		m.might *= 0.7
	elif s.kind == "village" or s.owner:
		s.hurt = g.time + 5 * Data.DAY
		Market._nudge(g, "rice", 1.05)
		if s.known: Sim.say(g, ("The beast tide has gone through our land at %s. Nothing will come from there for five days, unless somebody helps." if s.owner == "us" else "The beast tide has gone through %s. Nothing will come from there for five days, unless somebody helps.") % s.name, "bad" if s.owner == "us" else "info")
	if m.might > 12 and _onward(g, m): return
	g.afoot.list.erase(m)
	Sim.say(g, "The beast tide has gone back into the hills.", "info")

# --- a trampled place ---

static func hurt(g: Dictionary, s: Dictionary) -> bool:
	return s.get("hurt", 0) > g.time

static func aid_problem(g: Dictionary, s: Dictionary) -> String:
	if not hurt(g, s): return "They need nothing now"
	return "" if Sim.can_afford(g, AID) else "Needs %s" % Sim.cost_text(AID)

static func aid(g: Dictionary, s: Dictionary) -> bool:
	if aid_problem(g, s): return false
	Sim.pay(g, AID)
	s.hurt = 0
	g.virtue = minf(100, g.virtue + 4)
	g.fame += 2
	Sim.say(g, "Our rice and timber reached %s. They are putting the roofs back on, and singing about us, badly." % s.name, "good")
	return true

# --- going to meet them ---

static func ways(g: Dictionary, m: Dictionary) -> Array:
	match m.kind:
		"cart": return ["guard"] if m.to < 0 and m.sect else ["guard", "rob"]
		"envoy": return ["greet"]
		"army": return ["join", "harry"]
		"tide": return ["hunt"]
	return ["harry"]

## What the party will be up against. 0 when nobody means to fight.
static func danger(g: Dictionary, m: Dictionary, how: String) -> int:
	if how == "greet" or how == "guard" and not trouble(g, m): return 0
	if how == "guard": return roundi(14 + g.time / float(Data.DAY) * 0.7)
	if how == "join": return roundi(g.sects[m.foe].power * 0.3)
	return maxi(8, roundi(m.might))

static func odds(g: Dictionary, party: Array, m: Dictionary, how: String) -> int:
	var spot := intercept(g, party, m)
	return _odds(g, party, m, how, spot.at if spot else pos(g, m)) if danger(g, m, how) else 100

## Where our people can catch them on this stretch of road, and in how many hours: {} when they cannot.
static func intercept(g: Dictionary, party: Array, m: Dictionary) -> Dictionary:
	var fast: bool = party.any(func(d: Dictionary) -> bool: return Relics.has(d, "shadow"))
	var most := ceili(((m.trouble if trouble(g, m) else m.at) - g.time) / float(Data.HOUR))
	for h in range(1, most + 1):
		var p := pos(g, m) if trouble(g, m) else pos(g, m, float(g.time + h * Data.HOUR))
		if maxi(2, roundi(p.distance_to(Region.HOME) * (0.08 if fast else 0.16))) <= h: return {"at": p, "hours": h}
	return {}

static func problem(g: Dictionary, ids: Array, m: Dictionary, how: String) -> String:
	if m.is_empty() or not seen(g, m): return "They are out of sight"
	if not ways(g, m).has(how): return "Not with them"
	if ids.is_empty(): return "Choose who goes"
	if ids.size() > Region.PARTY: return "Three at most"
	if ids.size() >= g.disciples.size(): return "Someone must stay home"
	if g.enemies: return "The valley is under attack"
	if g.trib and ids.has(g.trib.who): return "They are standing under the storm"
	if m.met: return "We have met them already"
	if g.region.trips.any(func(t: Dictionary) -> bool: return t.has("meet") and t.meet.id == m.id and t.stage == "out"): return "A party is already on its way"
	var party := ids.map(func(id: int) -> Dictionary: return Person.find(g, id))
	if party.any(func(d: Dictionary) -> bool: return d.is_empty() or Region.can_go(d) != ""): return "Someone is not fit to travel"
	if intercept(g, party, m).is_empty(): return "Too far off to catch on this road"
	return ""

static func send(g: Dictionary, ids: Array, id: int, how: String) -> bool:
	var m := by_id(g, id)
	if problem(g, ids, m, how): return false
	var party := ids.map(func(i: int) -> Dictionary: return Person.find(g, i))
	var spot := intercept(g, party, m)
	for d: Dictionary in party:
		d.task = {}
		d.roamed = g.time
		g.disciples.erase(d)
		Lives.kept(g, d, "journey")
	var near := maxi(0, m.to)
	g.region.trips.append({"id": g.next_id, "party": party, "site": near, "stage": "out", "start": g.time, "at": g.time + spot.hours * Data.HOUR, "loot": {}, "finds": [], "road": false, "aim": "meet", "own": false, "well": true, "cargo": {}, "taking": 0.0,
		"meet": {"id": id, "how": how, "x": spot.at.x, "y": spot.at.y, "name": name_of(g, m)}})
	g.next_id += 1
	Sim.say(g, "%s set%s out to wait by the road." % [Region.names(party), "s" if party.size() == 1 else ""], "info")
	return true

## A party reaches the spot where it meant to meet somebody.
static func meet(g: Dictionary, t: Dictionary) -> void:
	var m := by_id(g, t.meet.id)
	var way: int = t.at - t.start
	t.stage = "back"
	t.start = g.time
	t.at = g.time + way
	if m.is_empty() or m.met or not ways(g, m).has(t.meet.how):
		Sim.say(g, "%s found nothing but wheel tracks and cold ashes." % Region.names(t.party), "info")
		return
	var how: String = t.meet.how
	var who := Region.names(t.party)
	var fight := danger(g, m, how)
	m.met = true
	g.afoot.met += 1
	var won := fight == 0
	_ours(g, func() -> void: g.afoot.roll = Rng.f(g))
	if fight: won = g.afoot.roll < _odds(g, t.party, m, how, Vector2(t.meet.x, t.meet.y)) / 100.0
	t.well = won
	if fight:
		for d: Dictionary in t.party:
			d.hp = maxf(4, d.hp * (0.82 if won else 0.4))
			Person.learn(d, "combat", 1.5)
	if m.has("trouble") and won: m.erase("trouble")
	match how:
		"guard":
			if not won:
				_lost(g, m, "Bandits emptied it")
				Sim.say(g, "%s came too few and too tired. The bandits took the cart, and one of our coats." % who, "bad")
				return
			var pay := 3 if fight else 1
			t.loot.spirit = pay
			g.fame += 1
			if fight: g.virtue = minf(100, g.virtue + 3)
			if m.sect: Sects.change(g, m.sect, 6 if fight else 2, "We kept their cart safe")
			Sim.say(g, ("%s chased the bandits into a bog. The driver paid %d and cried a little." if fight else "%s walked beside the cart until the road was quiet, for %d.") % [who, pay], "good")
		"rob":
			g.virtue = maxf(-100, g.virtue - 8)
			var home := Region.site(g, m.home)
			if home.sect: Sects.change(g, home.sect, -10, "We robbed their cart")
			if won:
				g.afoot.list.erase(m)
				for res: String in m.goods: t.loot[res] = t.loot.get(res, 0) + m.goods[res]
			Sim.say(g, ("%s took the whole cart. The driver looked at our robes, and will remember them." if won else "%s came back with bruises the shape of a wheel spoke. The driver saw our robes.") % who, "bad")
		"greet":
			var v := 3 + int(t.party.reduce(func(a: float, d: Dictionary) -> float: return maxf(a, Mind.temper(d).social), 0.0) * 3)
			Sects.change(g, m.sect, v, "Good company on the road")
			Sim.say(g, "%s shared a fire with the envoy of the %s, and three stories that are not for repeating." % [who, Sects.ALL[m.sect].name], "good")
		"join", "harry":
			_side(g, m, how, won, who)
		"hunt":
			if won:
				m.might *= 0.45
				t.loot.hide = 6
				t.cores = [Roam.EL[m.beast], Roam.EL[m.beast]]
				g.fame += 4
				g.virtue = minf(100, g.virtue + 4)
				g.afoot.list.erase(m)
				Sim.say(g, "%s broke the beast tide on the road. The villages can sleep again." % who, "good")
			else:
				m.might *= 0.8
				m.met = false
				Sim.say(g, "%s cut into the beast tide, and it closed behind them. They got out over the rocks." % who, "bad")

static func _odds(g: Dictionary, party: Array, m: Dictionary, how: String, where: Vector2) -> int:
	var d := maxi(1, danger(g, m, how))
	var more := 10 if Skies.at(g, where) == "fog" else 0
	if party.any(func(x: Dictionary) -> bool: return Relics.has(x, "shadow") or Spells.hidden(g, x)): more += 12
	return clampi(more + roundi(50 + (Region.might(party) / d - 1) * 45), 6, 94)

## Taking sides in somebody's march, or against it.
static func _side(g: Dictionary, m: Dictionary, how: String, won: bool, who: String) -> void:
	if m.kind == "raid":
		if won: g.trap = g.next_raid
		if m.sect: Sects.change(g, m.sect, -3, "Arrows on the road to us")
		Sim.say(g, ("%s cut their ropes and drove off their pack beasts. They will arrive tired." if won and m.sect else "%s led half of them in a circle all night. They will arrive tired." if won else "%s got close, but not unseen. They come on as before.") % who, "good" if won else "bad")
		return
	if m.kind == "threat":
		var s := Region.site(g, m.to)
		Sects.change(g, m.sect, -5, "Blood on the road to %s" % s.name)
		if won:
			s.threat = {}
			g.fame += 3
			g.sects[m.sect].power = maxf(20, g.sects[m.sect].power - 5)
			g.afoot.list.erase(m)
			Sim.say(g, "%s stopped them in a narrow place. %s is still ours." % [who, s.name], "good")
		else: Sim.say(g, "%s could not stop them. They are still marching on %s." % [who, s.name], "bad")
		return
	var good := how == "join"
	m.help += (0.25 if won else 0.05) * (1.0 if good else -1.0)
	Sects.change(g, m.sect, 10 if good else -14, "We fought beside them" if good else "We harried their march")
	Sects.change(g, m.foe, -12 if good else 9, "We fought beside the %s" % Sects.ALL[m.sect].name if good else "We harried their enemies")
	Sim.say(g, ("%s marched in front of the %s, and fought like ten." if good and won else "%s marched with the %s, and needed carrying half of the way." if good else "%s took the wheels off every cart of the %s." if won else "%s ran from the rear guard of the %s.") % [who, Sects.ALL[m.sect].name], "good" if won else "bad")
