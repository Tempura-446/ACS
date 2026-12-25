class_name Region
## The lands beyond the valley: places to find, and parties sent to them.

const HOME := Vector2(196, 214)  ## on a map 392 wide and 430 high
const SPOTS := [[60, 60], [140, 44], [226, 54], [316, 50], [350, 122], [272, 118], [186, 112], [96, 124], [40, 170], [120, 188], [282, 186], [348, 214], [46, 250], [118, 268], [270, 266], [340, 300], [62, 330], [136, 350], [206, 304], [278, 358], [208, 394], [342, 384], [50, 396]]
const PLACES := [
	["ruin", "The Drowned Library"], ["ruin", "Hall of Broken Bells"], ["ruin", "Nine Step Tomb"],
	["lair", "Boarback Ridge"], ["lair", "The Lynx Stair"], ["lair", "Ash Wolf Hollow"],
	["vale", "Blue Lantern Vale"], ["vale", "Sleeping Orchard"], ["vale", "Heron Marsh"],
	["vein", "The Singing Mine"], ["vein", "Glass Gully"],
	["village", "Salt Bridge"], ["village", "Persimmon Market"], ["village", "Lower Teeth"],
	["shrine", "Shrine of the Patient Turtle"], ["shrine", "The Empty Pillar"],
	["rift", "The Door in the Rain"], ["rift", "Mirror Lake"],
]
const KIND := {
	"ruin": ["Ruin", "Old halls, old traps. Treasure and scripture.", 1.15], "lair": ["Beast lair", "Dangerous. Herbs, spirit stones and glory.", 1.3],
	"vale": ["Wild valley", "Rare herbs, if nothing has eaten them.", 0.75], "vein": ["Spirit vein", "Spirit stones in the rock.", 0.95],
	"village": ["Village", "People, trade and gossip. Sometimes a new disciple.", 0.5], "shrine": ["Shrine", "Quiet places that give insight.", 0.7],
	"rift": ["Secret realm", "The most dangerous places, and the best treasures.", 1.7], "seat": ["Sect seat", "Walk in as guests, or as something else.", 1.4],
}
const REST := 9  ## days before a place is worth visiting again
const PARTY := 3

static func fresh(g: Dictionary) -> Dictionary:
	var spots := SPOTS.duplicate()
	for i in range(spots.size() - 1, 0, -1):
		var j := Rng.i(g, 0, i)
		var t: Array = spots[i]
		spots[i] = spots[j]
		spots[j] = t
	var sites := []
	for id: String in Sects.ALL: sites.append({"kind": "seat", "name": Sects.ALL[id].name, "sect": id})
	for p: Array in PLACES: sites.append({"kind": p[0], "name": p[1], "sect": ""})
	for i in sites.size():
		var s: Dictionary = sites[i]
		var at := Vector2(spots[i][0], spots[i][1])
		var far := at.distance_to(HOME)
		s.merge({"id": i, "x": at.x, "y": at.y, "known": s.kind == "seat" or far < 105, "ready": 0, "visits": 0, "danger": roundi((8 + far * 0.34) * KIND[s.kind][2])})
	return {"sites": sites, "trips": [], "done": 0}

static func site(g: Dictionary, id: int) -> Dictionary:
	return g.region.sites[id] if id >= 0 and id < g.region.sites.size() else {}

static func trip(g: Dictionary, id: int) -> Dictionary:
	for t: Dictionary in g.region.trips:
		if t.id == id: return t
	return {}

static func open(g: Dictionary) -> bool:
	return g.goal >= 3

static func danger(g: Dictionary, s: Dictionary) -> int:
	return s.danger if s.kind != "seat" else roundi(g.sects[s.sect].power)

static func hours(s: Dictionary) -> int:
	return maxi(5, roundi(Vector2(s.x, s.y).distance_to(HOME) * 0.16))

static func might(party: Array) -> float:
	var v := 0.0
	for d: Dictionary in party: v += Person.might(d)
	return v

## Chance in percent that a party handles whatever the place throws at it.
static func odds(g: Dictionary, party: Array, s: Dictionary) -> int:
	return clampi(roundi(50 + (might(party) / maxf(1, danger(g, s)) - 1) * 45), 6, 94)

static func can_go(d: Dictionary) -> String:
	if d.downed: return "Down"
	if d.hp < Person.max_hp(d) * 0.6: return "Wounded"
	return ""

static func problem(g: Dictionary, ids: Array, s: Dictionary) -> String:
	if not open(g): return "Reach the fourth goal first"
	if ids.is_empty(): return "Choose who goes"
	if ids.size() > PARTY: return "Three at most"
	if ids.size() >= g.disciples.size(): return "Someone must stay home"
	if g.enemies: return "The valley is under attack"
	if s.ready > g.time: return "Nothing new there for %d days" % ceili((s.ready - g.time) / float(Data.DAY))
	if g.region.trips.any(func(t: Dictionary) -> bool: return t.site == s.id): return "A party is already on its way"
	for id: int in ids:
		var d := Person.find(g, id)
		if d.is_empty() or can_go(d): return "Someone is not fit to travel"
	return ""

static func send(g: Dictionary, ids: Array, site_id: int) -> bool:
	var s := site(g, site_id)
	if s.is_empty() or problem(g, ids, s): return false
	var party := []
	for id: int in ids:
		var d := Person.find(g, id)
		d.task = {}
		party.append(d)
		g.disciples.erase(d)
	var id: int = g.next_id
	g.next_id += 1
	g.region.trips.append({"id": id, "party": party, "site": site_id, "stage": "out", "start": g.time, "at": g.time + hours(s) * Data.HOUR, "loot": {}, "road": Rng.chance(g, 0.4)})
	Sim.say(g, "%s set%s out for %s." % [names(party), "s" if party.size() == 1 else "", s.name if s.known else "the mist"], "info")
	return true

static func names(party: Array) -> String:
	var n: Array = party.map(func(d: Dictionary) -> String: return d.name.get_slice(" ", 1))
	return n[0] if n.size() == 1 else ", ".join(n.slice(0, -1)) + " and " + n[-1]

static func recall(g: Dictionary, id: int) -> void:
	var t := trip(g, id)
	if t.is_empty() or t.stage != "out": return
	t.stage = "back"
	t.at = g.time + (g.time - t.start)
	t.start = g.time

static func hourly(g: Dictionary) -> void:
	for t: Dictionary in g.region.trips.duplicate():
		for d: Dictionary in t.party: d.hp = minf(Person.max_hp(d), d.hp + 0.4)
		if t.stage == "back":
			if g.time >= t.at: _home(g, t)
			continue
		if g.event or g.trib or g.enemies: continue
		var s := site(g, t.site)
		if t.road and g.time > (t.start + t.at) / 2:
			t.road = false
			Tales.begin(g, Tales.pool(g, "road", s), {"trip": t.id, "site": s.id, "sect": s.sect})
			return
		if g.time >= t.at:
			if not s.known:
				s.known = true
				Sim.say(g, "%s found %s." % [names(t.party), s.name], "good")
			s.visits += 1
			s.ready = g.time + REST * Data.DAY
			t.stage = "back"
			t.start = g.time
			t.at = g.time + hours(s) * Data.HOUR
			Tales.begin(g, Tales.pool(g, s.kind, s), {"trip": t.id, "site": s.id, "sect": s.sect})
			return

static func _home(g: Dictionary, t: Dictionary) -> void:
	g.region.trips.erase(t)
	g.region.done += 1
	var at := Guests.edge(g)
	var s := site(g, t.site)
	for i: int in t.party.size():
		var d: Dictionary = t.party[i]
		d.pos = at
		d.food = maxf(d.food, 45)
		d.rest = maxf(d.rest, 40)
		g.disciples.append(d)
		Mind.remember(g, d, "journey", "The road to %s" % s.name, 5)
		for o: Dictionary in t.party:
			if o.id > d.id: Person.change_bond(g, d, o, 10)
	for res: String in t.loot: g.stock[res] += t.loot[res]
	Sim.say(g, "%s %s home from %s%s." % [names(t.party), "is" if t.party.size() == 1 else "are", s.name, " with " + Sim.cost_text(t.loot) if t.loot else ""], "good")

static func reveal(g: Dictionary, n: int) -> int:
	var dark: Array = g.region.sites.filter(func(s: Dictionary) -> bool: return not s.known)
	dark.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return hours(a) < hours(b))
	for s: Dictionary in dark.slice(0, n): s.known = true
	return mini(n, dark.size())
