class_name Region
## The lands beyond the valley: places to find, and parties sent to them.

const HOME := Vector2(392, 430)  ## in the middle of the nine provinces, see Nine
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
	"rift": ["Thin place", "The air is worn through here. Dangerous, with the best finds, and now and then a secret realm opens.", 1.7], "seat": ["Sect seat", "Walk in as guests, or as something else.", 1.4],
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
		var far := (at + Nine.SHIFT).distance_to(HOME)
		s.merge({"id": i, "x": at.x, "y": at.y, "known": s.kind == "seat" or far < 105, "ready": 0, "visits": 0, "owner": "", "threat": {}, "danger": roundi((8 + far * 0.34) * KIND[s.kind][2])})
	return {"sites": sites, "trips": [], "done": 0}

static func site(g: Dictionary, id: int) -> Dictionary:
	if id >= Upper.FIRST: return Upper.site(g, id)
	return g.region.sites[id] if id >= 0 and id < g.region.sites.size() else {}

static func trip(g: Dictionary, id: int) -> Dictionary:
	for t: Dictionary in g.region.trips:
		if t.id == id: return t
	return {}

static func open(g: Dictionary) -> bool:
	return g.goal >= 3

## How hard a place is, for what the party means to do there.
static func danger(g: Dictionary, s: Dictionary, aim := "journey") -> int:
	if aim == "hold" and s.threat: return roundi(g.sects[s.threat.sect].power * 0.42)
	if aim == "seize" and s.owner not in ["", "us"]: return roundi(g.sects[s.owner].power * 0.5)
	if aim == "affair": return Nine.danger(g, s)
	return s.danger if s.kind != "seat" else roundi(g.sects[s.sect].power)

static func hours(s: Dictionary) -> int:
	var far := Vector2(s.x, s.y).distance_to(HOME)
	return mini(s.get("way", 9999), maxi(5, roundi(minf(far, Nine.CLOSE) * 0.16 + maxf(0, far - Nine.CLOSE) * 0.06)))

## How long the way is for these people.
static func road(s: Dictionary, party: Array, g := {}, ride := "") -> int:
	var n := Travel.hours(roundi(hours(s) / Tenets.mod(g, "road", 0.2)), ride if ride else Travel.best(g, party))
	if g: n = maxi(2, ceili(n * Relay.shorter(g, s)))
	return maxi(3, n / 2) if party.any(func(d: Dictionary) -> bool: return Relics.has(d, "shadow")) else n

static func might(party: Array) -> float:
	var v := 0.0
	for d: Dictionary in party: v += Person.might(d)
	return v

## Chance in percent that a party handles whatever the place throws at it.
## `own` is what `bearing` says of the party, for whoever asks about many places at once.
static func odds(g: Dictionary, party: Array, s: Dictionary, aim := "journey", own := []) -> int:
	if aim == "steal" and s.sect: return Lore.steal_odds(g, party, s.sect)
	if own.is_empty(): own = bearing(g, party)
	return clampi(own[0] + Elements.odds(party, Elements.site(s, aim)) + Beyond.help(g, s.id) + roundi(50 + (own[1] / maxf(1, danger(g, s, aim)) - 1) * 45), 6, 94)

## What a party brings along wherever it goes: [how well it sees and hides, its might].
static func bearing(g: Dictionary, party: Array) -> Array:
	var more := 0
	if party.any(func(d: Dictionary) -> bool: return Relics.has(d, "shadow")): more += 15
	if party.any(func(d: Dictionary) -> bool: return d.traits.has("farsight")): more += 12
	if party.any(func(d: Dictionary) -> bool: return Spells.hidden(g, d)): more += 12
	if party: more += roundi(party.reduce(func(v: float, d: Dictionary) -> float: return v + Stats.edge(d, "sense"), 0.0) / party.size() * 0.6)
	return [more, might(party)]

static func can_go(d: Dictionary) -> String:
	if d.downed: return "Down"
	if d.has("soul"): return "Their soul is somewhere else"
	if d.traits.has("treeborn"): return "Rooted here"
	if d.hp < Person.max_hp(d) * 0.6: return "Wounded"
	return ""

static func problem(g: Dictionary, ids: Array, s: Dictionary, aim := "journey") -> String:
	if not open(g): return "Reach the fourth goal first"
	if ids.is_empty(): return "Choose who goes"
	if ids.size() > PARTY: return "Three at most"
	if ids.size() >= g.disciples.size(): return "Someone must stay home"
	if g.enemies: return "The valley is under attack"
	if g.trib and ids.has(g.trib.who): return "They are standing under the storm"
	var trail := Relics.here(g, s.id)
	if aim == "journey" and trail:
		if Relics.entry(g, trail).get("rest", 0) > g.time: return "Let it settle for %d hours" % ceili((Relics.entry(g, trail).rest - g.time) / float(Data.HOUR))
	elif aim == "journey" and s.ready > g.time and not Hunt.here(g, s.id) and not Bygone.here(g, s.id): return "Nothing new there for %d days" % ceili((s.ready - g.time) / float(Data.DAY))
	if aim == "hold" and not s.threat: return "Nobody threatens it now"
	if aim == "rescue" and stranded(g, s.id).is_empty(): return "Nobody is lost there"
	if aim == "trade":
		if not Market.takes_trade(g, s): return "Nobody there will trade with us"
		if g.time - s.get("traded", -9999) < 4 * Data.DAY: return "They are still sorting our last cart"
		if Market.cargo(g, s, maxi(1, ids.size())).is_empty(): return "Nothing to spare for a cart"
	if aim == "seek" and Souls.sought(g).is_empty(): return "Nobody is waiting to be found"
	if aim == "steal" and (not s.sect or not Lore.open(g) or Lore.worth_stealing(g, s.sect).is_empty()): return "Nothing left to read there"
	if aim == "scout" and Renown.look_problem(g, s): return Renown.look_problem(g, s)
	if aim == "affair" and Nine.affair(g, s.id).is_empty(): return "Nothing is happening there now"
	if aim == "seize" and s.owner in ["", "us"]: return "Nobody to take it from"
	if g.region.trips.any(func(t: Dictionary) -> bool: return t.site == s.id and t.stage == "out" and t.aim != "meet"): return "A party is already on its way"
	for id: int in ids:
		var d := Person.find(g, id)
		if d.is_empty() or can_go(d): return "Someone is not fit to travel"
	return ""

## The trip that is stuck at a place and needs help.
static func stranded(g: Dictionary, site_id: int) -> Dictionary:
	for t: Dictionary in g.region.trips:
		if t.site == site_id and t.stage == "lost": return t
	return {}

static func send(g: Dictionary, ids: Array, site_id: int, aim := "journey", own := false, wish := "") -> bool:
	var s := site(g, site_id)
	if s.is_empty() or problem(g, ids, s, aim): return false
	var party := []
	for id: int in ids:
		var d := Person.find(g, id)
		d.task = {}
		d.roamed = g.time
		party.append(d)
		g.disciples.erase(d)
		if not own: Lives.kept(g, d, "journey")
	var id: int = g.next_id
	g.next_id += 1
	var ride := Travel.pick(g, party, aim, own, wish)
	g.region.trips.append({"id": id, "ride": ride, "party": party, "site": site_id, "stage": "out", "start": g.time, "at": g.time + road(s, party, g, ride) * Data.HOUR, "loot": {}, "finds": [], "road": Rng.chance(g, 0.3), "aim": aim, "own": own, "well": true, "cargo": {}, "taking": 0.0})
	if aim == "trade":
		var t: Dictionary = g.region.trips[-1]
		t.cargo = Market.cargo(g, s, Travel.load_of(ride, party.size()))
		for k: String in t.cargo: g.stock[k] -= t.cargo[k]
	var where: String = s.name if s.known else "the mist"
	if own: Rivalry.murmur(g, "away", ("%s has gone to %s for a few days of doing nothing. Elders are allowed." if party[0].rank == 3 else "%s packed a bag and left for %s. Nobody told them to.") % [names(party), where], "info", party[0].id)
	else: Sim.say(g, "%s set%s out for %s%s." % [names(party), "s" if party.size() == 1 else "", where, {"hold": " to defend it", "seize": " to take it", "rescue": " to bring someone home", "seek": " to look for a child who knows us", "scout": " to look for talent", "trade": " with a loaded cart", "affair": " to see what can be done", "fair": ", washed and on time, for the gathering"}.get(aim, "")], "info")
	return true

static func names(party: Array) -> String:
	var n: Array = party.map(func(d: Dictionary) -> String: return d.name.get_slice(" ", 1))
	if n.is_empty(): return "Nobody"
	return n[0] if n.size() == 1 else ", ".join(n.slice(0, -1)) + " and " + n[-1]

static func recall(g: Dictionary, id: int) -> void:
	var t := trip(g, id)
	if t.is_empty() or t.stage != "out" or t.own: return
	if t.aim == "line": return Trade._turn_home(g, t)
	t.stage = "back"
	t.at = g.time + (g.time - t.start)
	t.start = g.time

static func hourly(g: Dictionary) -> void:
	Afoot.wade(g)
	for t: Dictionary in g.region.trips.duplicate():
		# Behind the gate of a secret realm the hours of the valley do not pass.
		if not g.region.trips.has(t) or t.stage in ["inside", "kept", "siege"]: continue
		if t.stage == "roam":
			for d: Dictionary in t.party:
				d.hp = minf(Person.max_hp(d), d.hp + 0.4)
				Lives.hourly(g, d)
			Roam.hourly(g, t)
			continue
		for d: Dictionary in t.party:
			d.hp = minf(Person.max_hp(d), d.hp + 0.4)
			Lives.hourly(g, d)
		if t.stage == "camp":
			if g.feud and g.feud.ask == "" or not g.feud: War._turn_back(g, t)
			continue
		if t.stage == "lost":
			if g.time >= t.at:
				if t.get("captive", ""): War.released(g, t)
				else: _lost(g, t)
			continue
		if t.stage == "back":
			if g.time >= t.at: _home(g, t)
			continue
		if g.event or g.trib or g.bout or (g.enemies and not t.own): continue
		var s := site(g, t.site)
		if t.road and g.time > (t.start + t.at) / 2:
			t.road = false
			_story(g, t, s, "road")
			return
		if g.time >= t.at:
			if t.aim == "war": War.arrive(g, t)
			elif t.aim == "realm": Realm.arrive(g, t)
			elif t.aim == "meet": Afoot.meet(g, t)
			elif t.aim == "line": Trade.stop(g, t, s)
			else: _arrive(g, t, s)
			return

## A party the master sent asks the master what to do. Those who left by themselves decide by themselves.
static func _story(g: Dictionary, t: Dictionary, s: Dictionary, at: String) -> void:
	Tales.begin(g, Tales.pool(g, at, s), {"trip": t.id, "site": s.id, "sect": s.sect, "auto": t.own})

static func _arrive(g: Dictionary, t: Dictionary, s: Dictionary) -> void:
	if not s.known:
		s.known = true
		Sim.say(g, "%s found %s." % [names(t.party), s.name], "good")
	Nine.came(g, s)
	Trade.see(g, s)
	var chance := odds(g, t.party, s, t.aim)
	t.stage = "back"
	t.start = g.time
	t.at = g.time + road(s, t.party, g, t.get("ride", "foot")) * Data.HOUR
	var lost := stranded(g, s.id)
	if lost and lost.get("captive", "") and not Rng.chance(g, chance / 100.0):
		t.well = false
		for d: Dictionary in t.party: d.hp = maxf(4, d.hp * 0.4)
		Sects.change(g, lost.captive, -4, "We tried their cellar door")
		Sim.say(g, "%s got as far as the cellar door of the %s, and no further." % [names(t.party), Sects.ALL[lost.captive].name], "bad")
		return
	if lost:
		g.region.trips.erase(lost)
		for d: Dictionary in lost.party:
			t.party.append(d)
			d.hp = maxf(d.hp, Person.max_hp(d) * 0.4)
			for o: Dictionary in t.party:
				if o.id == d.id: continue
				Mind.remember(g, d, "saved", "%s came to %s for me" % [Lives.short(o), s.name], 10, o.id)
				Person.change_bond(g, o, d, 22)
			Lives.loyalty(g, d, 10, "They came back for me")
		Sim.say(g, "%s found %s alive at %s." % [names(t.party.slice(0, t.party.size() - lost.party.size())), names(lost.party), s.name], "good")
		t.finds += lost.finds
	match t.aim:
		"rescue": return
		"scout":
			Renown.look(g, t, s)
			return
		"seek":
			Souls.arrive(g, t, s)
			return
		"fair":
			Fairs.hold(g, t, s)
			return
		"trade":
			Market.sell_cargo(g, t, s)
			return
		"affair":
			Nine.settle(g, t, s, chance)
			return
		"steal":
			Lore.arrive(g, t, s, chance)
			return
		"hold", "seize":
			var won := Rng.chance(g, chance / 100.0)
			var foe: String = s.threat.sect if t.aim == "hold" and s.threat else s.owner
			if foe in ["", "us"]: return
			t.well = won
			for d: Dictionary in t.party: d.hp = maxf(4, d.hp * (0.8 if won else 0.35))
			if won:
				s.owner = "us"
				s.threat = {}
				g.sects[foe].power = maxf(20, g.sects[foe].power - 7)
				g.fame += 3
				Sim.say(g, "%s won %s from the %s." % [names(t.party), s.name, Sects.ALL[foe].name], "good")
			else:
				if t.aim == "hold": _taken(g, s)
				Sim.say(g, ("%s could not hold %s, and is limping home." if t.party.size() == 1 else "%s could not hold %s, and are limping home.") % [names(t.party), s.name], "bad")
			if t.aim == "seize": Concord.blame(g, 10, "We took land by force")
			Sects.change(g, foe, -14 if t.aim == "seize" else -5, "Blood at %s" % s.name)
			return
	s.visits += 1
	for d: Dictionary in t.party: Stats.grow(d, "luck", 0.25)
	s.ready = g.time + REST * Data.DAY
	if Rng.chance(g, 0.3 + chance * 0.004): t.finds.append([Rng.pick(g, t.party).id, Items.find(g, s)])
	var found := Arms.gather(g, s)
	Lore.wall(g, t, s)
	if found: t.stuff = t.get("stuff", []) + [found]
	if s.kind in ["vein", "ruin"]: t.loot.ore = t.loot.get("ore", 0) + Rng.i(g, 3, 6)
	if s.kind in ["lair", "vale"]: t.loot.hide = t.loot.get("hide", 0) + Rng.i(g, 2, 5)
	if s.kind in ["vale", "rift", "shrine"] and Rng.chance(g, 0.75): t.simples = t.get("simples", []) + [Furnace.herb(g, 0.35)]
	if {"lair": 0.4, "vale": 0.15, "rift": 0.2}.has(s.kind) and Rng.chance(g, {"lair": 0.4, "vale": 0.15, "rift": 0.2}[s.kind]): t.egg = Rng.pick(g, Data.ELS)
	if s.kind == "lair" and Rng.chance(g, 0.6): t.cores = t.get("cores", []) + [Rng.pick(g, Data.ELS)]
	if s.kind in ["ruin", "shrine", "rift"] and Rng.chance(g, 0.45): t.pages = t.get("pages", 0) + 1
	if s.kind == "vein" and Rng.chance(g, 0.4): t.star = t.get("star", 0) + 1
	if s.kind == "rift" and Rng.chance(g, 0.05):
		var wild: Array = Data.ELS.filter(func(e: String) -> bool: return not g.flames.has(e))
		if wild: t.flame = Rng.pick(g, wild)
	if Relics.arrive(g, t, s): return
	if Hunt.arrive(g, t, s): return
	if Bygone.arrive(g, t, s): return
	if t.own and Dawn.road(g, t.party[0], s): return
	_story(g, t, s, s.kind)
	# Going alone to a place that is too much for you can end there.
	if t.own and not t.well and not Relics.has(t.party[0], "shadow") and Rng.chance(g, 0.35 + g.hard * 0.1):
		t.stage = "lost"
		t.at = g.time + 5 * Data.DAY
		Sim.say(g, "Word from a woodcutter: %s is trapped at %s, and will not last a week." % [names(t.party), s.name], "bad")
		var d: Dictionary = t.party[0]
		var m := Board.make(g, Board.BOSS, "rescue", s.id, 1, mini(4, int(g.stock.spirit / 3)), names(t.party))
		m.who = d.id
		m.until = t.at
		Board.post(g, m)

static func _lost(g: Dictionary, t: Dictionary) -> void:
	var s := site(g, t.site)
	if g.region.trips.any(func(o: Dictionary) -> bool: return o.site == t.site and o.stage == "out" and o.aim != "meet"): return
	for d: Dictionary in t.party.duplicate():
		if Rng.chance(g, 0.3 + 0.15 * g.hard) and not Relics.saves(g, d) and not Fate.spares(g, d):
			d.fell_at = s.id
			Sim.say(g, "%s never came home from %s." % [d.name, s.name], "bad")
			t.party.erase(d)
			Person.remove(g, d, true)
		else:
			d.hp = 6.0
			Person.scar(g, d, "limp")
	if t.party.is_empty():
		g.region.trips.erase(t)
		return
	Sim.say(g, "%s crawled out of %s alone." % [names(t.party), s.name], "good")
	t.stage = "back"
	t.start = g.time
	t.at = g.time + hours(s) * Data.HOUR

static func _home(g: Dictionary, t: Dictionary) -> void:
	g.region.trips.erase(t)
	if t.aim == "line": Trade.unload(g, t)
	g.region.done += 1
	var at := Guests.edge(g)
	var s := site(g, t.site)
	for d: Dictionary in t.party:
		Titles.did(d, "road")
		d.pos = at
		d.food = maxf(d.food, 45)
		d.rest = maxf(d.rest, 40)
		g.disciples.append(d)
		Mind.remember(g, d, "journey", "Hours by the roadside" if t.aim == "meet" else "The road to %s" % s.name, 5 if t.well else -3)
		Person.learn(d, "combat", 1.2)
		for o: Dictionary in t.party:
			if o.id > d.id: Person.change_bond(g, d, o, 10)
	var purse := {}
	var rare := []
	for k: String in t.get("simples", []):
		Furnace.add(g, k)
		rare.append(Furnace.SIMPLES[k].name)
	for el: String in t.get("cores", []):
		Furnace.add_core(g, el)
		rare.append(Furnace.core_name(el))
	if t.get("pages", 0) and Laws.lost(g):
		Laws.page(g, t.pages)
		rare.append("%d torn pages of a lost law" % t.pages if t.pages > 1 else "a torn page of a lost law")
	for k: String in t.get("stuff", []):
		Arms.gain(g, k)
		rare.append(Arms.STUFF[k].name)
	if t.get("star", 0):
		g.star += t.star
		rare.append("star iron")
	if t.get("flame", ""): Furnace.catch_flame(g, t.flame)
	if t.get("egg", ""):
		var egg := Beasts.egg(g, t.egg, "Under %s's coat" % Lives.short(t.party[0]))
		if t.get("old", false): egg.old = true
	if t.well: Charts.hook(g, "trip")
	if t.well and t.aim == "journey" and s.kind == "village": Renown.thank(g, t.party[0], s.name, 0.2)
	var once := []
	for n: String in rare: if n not in once: once.append(n)
	if rare: Sim.say(g, "In the bottom of the sack: %s." % ", ".join(once.map(func(n: String) -> String: return n if rare.count(n) == 1 else "%s ×%d" % [n, rare.count(n)])), "good")
	# A cart that never arrived comes home full.
	for res: String in t.cargo: g.stock[res] += t.cargo[res]
	if t.taking: Market.earn(g, "Caravans", t.taking)
	for res: String in t.loot:
		# On their own journeys people keep the stones and share the rest.
		if t.own and res == "spirit": for d: Dictionary in t.party: d.purse += t.loot[res] / float(t.party.size())
		else:
			g.stock[res] += t.loot[res]
			purse[res] = t.loot[res]
	for p: String in t.get("pills", {}): g.pills[p] += t.pills[p]
	if t.get("hands", 0): Outer.join(g, t.hands, "%d new hands for the outer court.")
	if t.aim == "roam": Sim.say(g, "The road is behind you%s." % (". On the cart: " + Sim.cost_text(purse) if purse else ""), "good")
	else: Sim.say(g, "%s %s home from %s%s." % [names(t.party), "is" if t.party.size() == 1 else "are", "the road" if t.aim == "meet" else s.name, " with " + Sim.cost_text(purse) + " for the stores" if purse else ""], "good")
	for f: Array in t.finds:
		var d := Person.find(g, f[0])
		if d.is_empty(): d = t.party[0]
		Items.decide(g, d, f[1], t.own)
	Roam.home(g, t)
	if t.aim == "line": Trade.home(g, t)
	if t.aim not in ["fair", "trade", "war", "realm", "seek", "meet", "steal", "scout", "line"]: Admission.bring(g, t.party, t.own)
	for d: Dictionary in t.party.duplicate():
		if t.aim == "rescue" or t.well or t.aim == "journey": Board.did(g, d, t.aim, s.id)

static func reveal(g: Dictionary, n: int) -> int:
	var dark: Array = g.region.sites.filter(func(s: Dictionary) -> bool: return not s.known)
	dark.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return hours(a) < hours(b))
	for s: Dictionary in dark.slice(0, n): s.known = true
	return mini(n, dark.size())

# --- going because they want to ---

## Where someone would go by themselves, and with whom. {} when they would rather not.
static func dream(g: Dictionary, d: Dictionary) -> Dictionary:
	if Myself.is_me(d): return {}
	if not open(g) or g.enemies or g.raid_warned or can_go(d) or d.mission >= 0 or d.job: return {}
	if g.time - d.roamed < 5 * Data.DAY or d.stage < 1 or d.food < 35 or d.rest < 30: return {}
	var away: int = g.region.trips.reduce(func(n: int, t: Dictionary) -> int: return n + t.party.size(), 0)
	if Person.folk(g).size() < 4 or away >= 1 + (Person.folk(g).size() + away) / 3: return {}
	var t := Mind.temper(d)
	var with := {}
	var most := 0.0
	var kept := Mind.kept(g, d)
	for o: Dictionary in Person.folk(g):
		if o.id == d.id or can_go(o) or o.mission >= 0 or o.job or o.stage < 1 or not Mind._free(o): continue
		var v: float = d.bonds.get(o.id, 0.0) + kept.get(o.id, 0.0)
		var f := v + (30 if o.id in [d.partner, d.master, d.student] else 0)
		if f > 45 and (with.is_empty() or f > most):
			with = o
			most = v
	var party := [d]
	if with and Person.folk(g).size() >= 5: party.append(with)
	var best := {}
	var top := 0.0
	var ids: Array = party.map(func(x: Dictionary) -> int: return x.id)
	var own := bearing(g, party)
	for s: Dictionary in g.region.sites:
		if s.kind == "seat" or problem(g, ids, s): continue
		var risk := odds(g, party, s, "journey", own) if s.known else 45 + int(t.curious * 25)
		if risk < 58 - t.brave * 40: continue
		var v: float = risk * 0.5 + (25 if not s.known else 0) * t.curious + {"rift": 22, "ruin": 16, "lair": 14 * t.brave, "shrine": 12, "vein": 12, "vale": 8, "village": 6}[s.kind] - hours(s) * 0.7 + Rng.between(g, 0, 18)
		if v > top:
			top = v
			best = s
	return {"site": best.id, "with": with.id if party.size() > 1 else -1} if best else {}

# --- land ---

## Whether anybody could plant a banner here. A small sect's lodge belongs to the small sect.
static func claimable(s: Dictionary) -> bool: return LAND.has(s.kind) and not s.has("small")

## What a place is called, and what is said of it.
static func word(s: Dictionary) -> String:
	if s.has("small"): return "Small sect"
	return Nine.SORTS[s.sort][1] if s.has("sort") else KIND[s.kind][0]

static func about(s: Dictionary) -> String:
	if s.has("small"): return Concord.SMALL[s.small].text
	return Nine.SORTS[s.sort][2] if s.has("sort") else KIND[s.kind][1]

const LAND := {"vein": {"spirit": 1, "ore": 1}, "vale": {"herbs": 3, "hide": 1}, "village": {"rice": 4}, "shrine": {}}
const CLAIM := {"wood": 20, "stone": 20, "spirit": 4}

static func held(g: Dictionary, who := "us") -> Array:
	return g.region.sites.filter(func(s: Dictionary) -> bool: return s.owner == who)

static func claim_problem(g: Dictionary, s: Dictionary) -> String:
	if not claimable(s): return "Nobody can hold this place"
	if s.owner == "us": return "Already ours"
	if s.owner: return "The %s holds it" % Sects.ALL[s.owner].name
	if s.visits < 1: return "Send a party there first"
	if held(g).size() >= 1 + Person.everyone(g).size() / 3: return "We have too few people to hold more"
	if not Sim.can_afford(g, CLAIM): return "Needs %s" % Sim.cost_text(CLAIM)
	return ""

static func claim(g: Dictionary, s: Dictionary) -> bool:
	if claim_problem(g, s): return false
	Sim.pay(g, CLAIM)
	s.owner = "us"
	g.fame += 2
	Sim.say(g, "Our banner flies over %s." % s.name, "good")
	return true

static func give_up(g: Dictionary, s: Dictionary) -> void:
	if s.owner != "us": return
	var foe: String = s.threat.get("sect", "")
	s.owner = foe
	s.threat = {}
	if foe: Sects.change(g, foe, 6, "We left them %s" % s.name)

static func _taken(g: Dictionary, s: Dictionary) -> void:
	s.owner = s.threat.sect
	Sim.say(g, "The %s has taken %s." % [Sects.ALL[s.threat.sect].name, s.name], "bad")
	s.threat = {}
	for d: Dictionary in g.disciples: Person.feel(g, d, "We lost %s" % s.name, -6, 3)

static func daily(g: Dictionary) -> void:
	for s: Dictionary in g.region.sites:
		if s.owner != "us": continue
		for res: String in LAND[s.kind]:
			if Afoot.hurt(g, s): break
			if res == "spirit": Market.earn(g, "Land", LAND[s.kind][res])
			else: g.stock[res] += LAND[s.kind][res]
		if s.kind == "shrine": for d: Dictionary in g.disciples: d.insight = minf(100, d.insight + 0.6)
		if s.threat and g.time >= s.threat.until and not g.region.trips.any(func(t: Dictionary) -> bool: return t.site == s.id and t.aim == "hold" and t.stage == "out"): _taken(g, s)
	if g.goal < 6: return
	var share := Sects.share(g)
	for id: String in g.sects:
		var st: Dictionary = g.sects[id]
		var seat: Dictionary = g.region.sites.filter(func(s: Dictionary) -> bool: return s.sect == id)[0]
		var near := func(a: Dictionary, b: Dictionary) -> bool: return Vector2(a.x - seat.x, a.y - seat.y).length() < Vector2(b.x - seat.x, b.y - seat.y).length()
		if held(g, id).size() < 1 and Rng.chance(g, 0.04 * share):
			var free: Array = g.region.sites.filter(func(s: Dictionary) -> bool: return claimable(s) and s.owner == "")
			free.sort_custom(near)
			if free:
				free[0].owner = id
				if free[0].known: Sim.say(g, "The %s has raised its banner over %s." % [Sects.ALL[id].name, free[0].name], "info")
		if st.rel > 10 or War.quiet(g, id) or not Rng.chance(g, (0.05 + 0.03 * g.hard - st.rel * 0.0012) * share): continue
		var ours: Array = held(g).filter(func(s: Dictionary) -> bool: return not s.threat)
		if ours.is_empty(): continue
		ours.sort_custom(near)
		var s: Dictionary = ours[0]
		s.threat = {"sect": id, "until": g.time + int(3.5 * Data.DAY)}
		Sim.say(g, "The %s is marching on %s. We have three days to send someone." % [Sects.ALL[id].name, s.name], "bad")
		var m := Board.make(g, Board.BOSS, "hold", s.id, 1, mini(3, int(g.stock.spirit / 4)), "")
		m.until = s.threat.until
		Board.post(g, m)
