class_name Sects
## The neighbouring sects, five of them until a sixth wakes (see Demonic): what they think of us, how strong they are, and what they do about it.

const FOUNDING := {
	"iron": {"name": "Iron Lotus", "side": -1, "el": "metal", "base": -25, "start": -12, "leader": "Gan Tieshan", "look": 1221, "fighter": "Iron Lotus blade", "goods": {"spirit": 4}, "desc": "Conquerors in grey gauntlets. They respect strength and little else."},
	"reed": {"name": "Reed Court", "side": 1, "el": "water", "base": 20, "start": 15, "leader": "Ye Lianqing", "look": 1144, "fighter": "Reed Court sword", "goods": {"herbs": 10}, "desc": "Healers and scribes on a lake. Slow to anger, slower to forget."},
	"cinder": {"name": "Cinder Hall", "side": -1, "el": "fire", "base": 5, "start": 5, "leader": "Rong Baiyan", "look": 1326, "fighter": "Cinder Hall adept", "goods": {"spirit": 3, "herbs": 4}, "desc": "Pill makers who will sell to anyone, at a price."},
	"moss": {"name": "Mossback Grotto", "side": 1, "el": "earth", "base": 10, "start": 0, "leader": "Ku Yanshi", "look": 1035, "fighter": "Mossback monk", "goods": {"stone": 22}, "desc": "Hermits who move once a year and mean it."},
	"kite": {"name": "Kite Pavilion", "side": 0, "el": "wood", "base": -5, "start": -4, "leader": "Fei Qiuyue", "look": 1067, "fighter": "Kite Pavilion duellist", "goods": {"wood": 24}, "desc": "Duellists and pranksters. Your best teapot is not safe."},
}
## Who sits on each of the five peaks now. A sect that falls leaves its place, its trade and its enemies to the next,
## so this follows the game being played: see `wake`.
static var ALL: Dictionary = FOUNDING.duplicate(true)
const FIRST := ["Ninth", "Hollow", "Silver", "Salt", "Thorn", "Lantern", "Bitter", "Drum", "Paper", "Winter", "Copper", "Heron"]
const LAST := ["Court", "Terrace", "Gate", "Brotherhood", "Hall", "Pavilion", "School"]
const TEMPERS := [
	[-1, -18, "They have maps of everybody else's land, and are proud of the detail."], [-1, -4, "Lenders in silk. Every kindness is written down."],
	[1, 14, "They took in those the war left over, and have not finished counting them."], [1, 6, "They ring a bell at dawn and argue about it until noon."],
	[0, 0, "Nobody knows who founded them, and they enjoy being asked."], [0, -8, "Young, loud and in a hurry. Their gate was painted yesterday."],
]

## Puts the names of this game's sects in place. Called whenever a game is made or opened.
static func wake(g: Dictionary) -> void:
	ALL = FOUNDING.duplicate(true)
	if g.sects.has(Demonic.SECT): ALL[Demonic.SECT] = Demonic.VEIL.duplicate(true)
	for id: String in Far.SECTS: if g.sects.has(id): ALL[id] = Far.SECTS[id].duplicate(true)
	for id: String in g.sects: 
		ALL[id].merge(g.sects[id].get("now", {}), true)
		ALL[id].merge(g.sects[id].get("chief", {}), true)

static func fresh(g: Dictionary) -> Dictionary:
	var out := {}
	ALL = FOUNDING.duplicate(true)  # whatever game was open before this one
	for id: String in ALL: out[id] = {"rel": float(ALL[id].start), "power": Rng.between(g, 45, 75), "pact": false, "ally": false, "gift": -9999, "caravan": 0, "notes": [], "grudge": 0.0, "ties": {}}
	return out

static func leader(id: String) -> Dictionary:
	return {"look": ALL[id].look, "law": {"wood": "greenwood", "fire": "ember", "earth": "mountain", "metal": "blade", "water": "tide"}[ALL[id].el], "stage": 5, "mood": 60, "scars": [], "focus": "balanced"}

## How much of its mountain a sect has built, 0 to 1. It grows with what is in the chest and falls with every lost war.
static func built(g: Dictionary, id: String) -> float:
	var st: Dictionary = g.sects[id]
	return st.built if st.has("built") else clampf((st.power + st.get("wealth", 50.0) - 60.0) / 120.0, 0.1, 0.8)

## The more sects there are, the less each of them looks at us alone.
static func share(g: Dictionary) -> float: return 5.0 / maxf(5, g.sects.size())

static func stance(st: Dictionary) -> String:
	if st.ally: return "Sworn ally"
	if st.rel >= 25: return "Friendly"
	if st.rel > -15: return "Neutral"
	return "Cold" if st.rel > -40 else "Hostile"

## Every change is noted, so the player can always see why a sect feels as it does.
static func change(g: Dictionary, id: String, v: float, note: String) -> void:
	var st: Dictionary = g.sects[id]
	if v > 0: v *= Court.welcome(g)
	st.rel = clampf(st.rel + v, -100, 100)
	st.notes.push_front([note, roundi(v)])
	st.notes = st.notes.slice(0, 5)
	# Injuries are remembered long after the smile returns.
	st.grudge = clampf(st.grudge - v * (0.6 if v < 0 else 0.25), 0, 100)
	if st.ally and st.rel < 35:
		st.ally = false
		Sim.say(g, "The %s ends our alliance." % ALL[id].name, "bad")
	if st.pact and st.rel < 5:
		st.pact = false
		Sim.say(g, "The %s recalls its caravans." % ALL[id].name, "bad")

static func my_power(g: Dictionary) -> float:
	var v := 0.0
	for d: Dictionary in Person.everyone(g): v += Person.might(d)
	# A daughter house stands too far off to frighten anyone here, unless it keeps the watch.
	if g.peak and g.peak.lean != "watch": for d: Dictionary in g.peak.people: v -= Person.might(d)
	return v + g.rooms.filter(func(r: Dictionary) -> bool: return r.type == "tower" and r.done).size() * 12

static func most_hostile(g: Dictionary) -> String:
	var got := ""
	for id: String in g.sects:
		if not War.quiet(g, id) and g.sects[id].rel <= -30 + g.sects[id].grudge * 0.15 and (got == "" or g.sects[id].rel < g.sects[got].rel): got = id
	return got

const GIFT := {"spirit": 5}

## "" when the player may do this now, otherwise what is missing.
static func problem(g: Dictionary, id: String, act: String) -> String:
	var st: Dictionary = g.sects[id]
	if War.foe(g) == id: return "We are at war with them"
	match act:
		"gift":
			if g.time - st.gift < 3 * Data.DAY: return "They have our last gift still"
			if not Sim.can_afford(g, GIFT): return "Need 5 spirit stones"
		"pact":
			if st.pact: return "Caravans already run"
			if st.rel < 25: return "Needs relations of 25"
		"ally":
			if st.ally: return "Already sworn"
			if st.rel < 60: return "Needs relations of 60"
	return ""

static func act(g: Dictionary, id: String, what: String) -> bool:
	if problem(g, id, what): return false
	var st: Dictionary = g.sects[id]
	match what:
		"gift":
			Sim.pay(g, GIFT)
			st.gift = g.time
			change(g, id, 12, "Our gift")
		"pact":
			st.pact = true
			st.caravan = g.time + 2 * Data.DAY
			Sim.say(g, "Caravans will now come from the %s." % ALL[id].name, "good")
		"ally":
			st.ally = true
			Sim.say(g, "We are sworn allies of the %s. They will send fighters when we are attacked." % ALL[id].name, "good")
			for o: String in g.sects:
				if o != id and g.sects[o].rel < 0: change(g, o, -8, "Our alliance with the %s" % ALL[id].name)
	return true

static func tie(g: Dictionary, a: String, b: String) -> float:
	return g.sects[a].ties.get(b, 0.0)

static func _tie(g: Dictionary, a: String, b: String, v: float) -> void:
	for p: Array in [[a, b], [b, a]]: g.sects[p[0]].ties[p[1]] = clampf(tie(g, p[0], p[1]) + v, -100, 100)

static func at_war(g: Dictionary, id: String) -> Dictionary:
	for w: Dictionary in g.wars: if id in [w.a, w.b]: return w
	return {}

static func other(w: Dictionary, id: String) -> String:
	return w.b if w.a == id else w.a

# --- falling and rising ---

## One sect ends and another raises its banner over the same peak.
static func fall(g: Dictionary, id: String, by := "", head := {}) -> void:
	var was: String = ALL[id].name
	var st: Dictionary = g.sects[id]
	var name := ""
	while name == "" or ALL.values().any(func(a: Dictionary) -> bool: return a.name == name or a.name.get_slice(" ", 0) == name.get_slice(" ", 0)): name = "%s %s" % [Rng.pick(g, FIRST), Rng.pick(g, LAST)]
	var kind: Array = Rng.pick(g, TEMPERS)
	var chief: String = head.get("name", "%s %s" % [Rng.pick(g, Data.NAME_A), Rng.pick(g, Data.NAME_B)])
	st.now = {"name": name, "side": kind[0], "base": kind[1], "start": kind[1], "el": Rng.pick(g, Data.ELS), "leader": chief, "look": head.get("look", Rng.i(g, 0, 9999)), "fighter": name + " sword", "desc": kind[2], "form": Rng.pick(g, ["sword", "crane", "tortoise"])}
	Peers.scattered(g, id, by)
	for k: String in ["chief", "folk", "built"]: st.erase(k)
	if g.has("treasures"): Relics.spoils(g, id, by)
	if War.foe(g) == id: g.feud = {}
	Concord.fell(g, id)
	st.gen = st.get("gen", 0) + 1
	st.merge({"rel": float(kind[1]), "power": Rng.between(g, 45, 70), "pact": false, "ally": false, "gift": -9999, "caravan": 0, "notes": [], "grudge": 0.0, "ties": {}, "wealth": 50.0, "seen": {}, "ways": {}, "came": {}, "bow": 0, "truce": 0, "struck": -99999}, true)
	for o: String in g.sects: if o != id: g.sects[o].ties.erase(id)
	g.wars = g.wars.filter(func(w: Dictionary) -> bool: return id not in [w.a, w.b])
	for s: Dictionary in g.region.sites:
		if s.owner == id: s.owner = by
		if s.threat.get("sect", "") == id: s.threat = {}
		if s.sect == id: s.name = name
	for x: Dictionary in g.exiles: if x.sect == id: x.sect = ""
	wake(g)
	if g.raid_sect == id and not g.raiding:
		g.raid_sect = ""
		g.raid_kind = "beast"
	if head: return
	Sim.say(g, "The %s is no more%s. Before the ashes were cold the %s had raised its banner on the same peak, under %s." % [was, ": %s has taken what was left" % ("our own sect" if by == "us" else "the " + ALL[by].name) if by else ", eaten hollow from the inside", name, chief], "bad")
	if g.event.is_empty() and Admission.free_beds(g) > 0: Tales.begin(g, ["ashes"], {"sect": id, "was": was})

static func weakest(g: Dictionary) -> String:
	return g.sects.keys().reduce(func(a: String, b: String) -> String: return a if g.sects[a].power + g.sects[a].wealth <= g.sects[b].power + g.sects[b].wealth else b)

## Once in a long while the weakest sect does not last the winter.
static func _fate(g: Dictionary) -> void:
	if not g.endless or Admission.days_left(g) != Admission.YEAR or g.time < 60 * Data.DAY or not Rng.chance(g, 0.4): return
	var low := weakest(g)
	if g.sects[low].ally or g.sects[low].pact or g.raiding: return
	var w := at_war(g, low)
	fall(g, low, other(w, low) if w else "")

static func daily(g: Dictionary) -> void:
	_fate(g)
	for id: String in g.sects:
		var st: Dictionary = g.sects[id]
		st.rel = move_toward(st.rel, ALL[id].base + Peers.tilt(g, id) + Demonic.tilt(g, id) + Tenets.tilt(g, id) - st.grudge * 0.5, 0.4)
		st.grudge = maxf(0, st.grudge - 0.35)
		# Blades cost money: a rich sect grows, a poor one stands still.
		st.power += Rng.between(g, 0.3, 1.3) * [0.8, 1.0, 1.25][g.hard] * (0.5 + st.wealth / 100.0) * clampf(1.75 - st.power / 200.0, 0.1, 1.0)
		if st.pact and g.time >= st.caravan:
			st.caravan = g.time + 4 * Data.DAY
			Afoot.caravan(g, id)
	if g.goal < 3: return
	_wars(g)
	if g.event: return
	# A hungry sect looks for people who are unhappy where they are.
	if g.goal >= 6 and Rng.chance(g, 0.12):
		var sad: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return d.loyal < 42 and d.stage >= 1 and d.job.is_empty())
		if sad: Tales.begin(g, ["poach"], {"who": Rng.pick(g, sad).id, "sect": Rng.pick(g, g.sects.keys().filter(func(s: String) -> bool: return not g.sects[s].ally))})

## The five have quarrels, wars and friendships of their own.
static func _wars(g: Dictionary) -> void:
	for w: Dictionary in g.wars.duplicate():
		var a_won: bool = g.sects[w.a].power * Rng.f(g) > g.sects[w.b].power * Rng.f(g)
		var low: String = w.b if a_won else w.a
		var top := other(w, low)
		g.sects[low].power = maxf(20, g.sects[low].power - Rng.between(g, 2, 6))
		g.sects[top].power += 1
		if g.time < w.until: continue
		g.wars.erase(w)
		_tie(g, w.a, w.b, 25)
		var lands := Region.held(g, low)
		if lands: lands[0].owner = top
		if Rng.chance(g, 0.4): Relics.spoils(g, low, top)
		# Nobody rebuilds from nothing.
		if g.sects[low].power <= 24 and g.time > 50 * Data.DAY and g.goal >= 19 and not g.sects[low].ally and not g.raiding:
			fall(g, low, top)
			continue
		Sim.say(g, "The war is over: the %s has humbled the %s%s." % [ALL[top].name, ALL[low].name, " and taken %s" % lands[0].name if lands else ""], "info")
	if not Rng.chance(g, 0.3): return
	var a: String = Rng.pick(g, g.sects.keys())
	var b: String = Rng.pick(g, g.sects.keys().filter(func(x: String) -> bool: return x != a))
	var v := Rng.between(g, -42, 24)
	_tie(g, a, b, v)
	if v < 0: Sim.say(g, Rng.pick(g, ["The %s and the %s have quarrelled over a spirit mine.", "A duel at the ford: the %s and the %s will not say who began it.", "Someone from the %s burned a gatehouse of the %s."]) % [ALL[a].name, ALL[b].name], "info")
	else: Sim.say(g, Rng.pick(g, ["The %s and the %s traded brides, bells and compliments.", "The %s sent healers to the %s."]) % [ALL[a].name, ALL[b].name], "info")
	if tie(g, a, b) > -45 or at_war(g, a) or at_war(g, b): return
	g.wars.append({"a": a, "b": b, "until": g.time + 8 * Data.DAY})
	Sim.say(g, "War: the %s has marched on the %s." % [ALL[a].name, ALL[b].name], "bad")
	if g.event.is_empty() and g.goal >= 5 and g.time >= g.next_plea:
		g.next_plea = g.time + 30 * Data.DAY
		var ask := a if g.sects[a].rel >= g.sects[b].rel else b
		Tales.begin(g, ["callarms"], {"sect": ask, "foe": b if ask == a else a})
