class_name Nine
## The nine provinces 九州: the wide lands around the home valley, what stands in each of them, how their people fare,
## and what is happening there while we are busy with something else (州中大事).

const SHIFT := Vector2(196, 216)  ## the old map lies in the middle of the new one
const CLOSE := 180.0  ## beyond this the great roads begin, and people travel faster

## heart: about where it lies. seats: which sects are at home there. mood is asked for in `mood`.
const LANDS := {
	"cloud": {"name": "Cloud Province", "han": "云州", "heart": Vector2(392, 430), "el": "wood", "wants": "ore", "seats": ["kite", "ink"], "lodges": ["moth"],
		"text": "Home. Low hills, morning fog, and more tea houses than temples."},
	"frost": {"name": "Frost Province", "han": "霜州", "heart": Vector2(392, 128), "el": "metal", "wants": "rice", "seats": ["crane"], "lodges": ["bell"],
		"text": "Snow for seven months, and mud for the other five. People here do not waste words, because they freeze."},
	"night": {"name": "Night Province", "han": "夜州", "heart": Vector2(656, 138), "el": "fire", "wants": "herbs", "seats": ["night"], "lodges": ["needle"],
		"text": "Mountains so steep that the sun is seen for two hours a day. Lamp oil is dearer than wine."},
	"marsh": {"name": "Marsh Province", "han": "泽州", "heart": Vector2(662, 430), "el": "water", "wants": "wood", "seats": ["reed"], "lodges": ["willow"],
		"text": "A thousand lakes and as many heron. Every road here is a boat."},
	"brine": {"name": "Brine Province", "han": "溟州", "heart": Vector2(650, 724), "el": "water", "wants": "stone", "seats": ["scale"], "lodges": [],
		"text": "Where the land runs out. Salt, islands, and a sea that nobody has crossed twice."},
	"flame": {"name": "Flame Province", "han": "炎州", "heart": Vector2(392, 736), "el": "fire", "wants": "rice", "seats": ["cinder"], "lodges": ["crow"],
		"text": "Red earth, black glass and hot springs. The ground coughs once a year, and the people cough back."},
	"rouge": {"name": "Rouge Province", "han": "绯州", "heart": Vector2(132, 726), "el": "wood", "wants": "hide", "seats": ["silk"], "lodges": ["gourd"],
		"text": "Mulberry trees, dye works and matchmakers. Everybody is somebody's cousin."},
	"iron": {"name": "Iron Province", "han": "铁州", "heart": Vector2(122, 430), "el": "metal", "wants": "herbs", "seats": ["iron"], "lodges": ["fox"],
		"text": "Mines, forges and grey dust. A handshake here leaves a mark."},
	"crag": {"name": "Crag Province", "han": "岩州", "heart": Vector2(130, 136), "el": "earth", "wants": "wood", "seats": ["moss", "maw"], "lodges": ["brick"],
		"text": "Stone standing on stone. The oldest villages are older than the oldest books, and say so."},
}
## What the new places are called on a sheet. The rules know them by an older kind, so that everything that can happen there still can.
const SORTS := {
	"city": ["village", "Walled city", "Markets on every corner, and somebody who knows somebody."],
	"ferry": ["village", "Ferry", "Everyone crosses here sooner or later, and everyone talks while they wait."],
	"abbey": ["shrine", "Old abbey", "Nobody lives here now, but somebody sweeps the steps."],
	"spring": ["shrine", "Spirit spring", "The water remembers being a cloud."],
	"pass": ["shrine", "High pass", "Wind, snow, and names cut into the rock."],
	"hermit": ["shrine", "Hermit's hut", "Somebody very old lives here and does not want visitors. Bring tea."],
	"isle": ["vale", "Island", "Herbs that never learned to be afraid of a sickle."],
	"wood": ["vale", "Old forest", "Trees that have seen three dynasties and disliked two."],
	"cave": ["vein", "Crystal cave", "Spirit stones in the walls, and something breathing further in."],
	"field": ["ruin", "Old battlefield", "Broken blades still stand in rows, waiting for an order."],
	"den": ["lair", "Monster den", "The bones at the door are arranged by size."],
	"gate": ["shrine", "Far gate", "Two pillars with nothing between them. Once it is open, the whole province lies a short walk from here."],
}
## Everything beyond the old valley roads: [province, sort, name, x, y].
const PLACES := [
	["cloud", "city", "White Terrace", 330, 318], ["cloud", "hermit", "Old Mole's Hut", 474, 520], ["cloud", "gate", "Gate of the First Step", 446, 330],
	["frost", "city", "Hoarfrost City", 352, 70], ["frost", "pass", "Goose Turning Pass", 430, 196], ["frost", "spring", "The Warm Eye", 300, 168], ["frost", "field", "Field of Ten Thousand Arrows", 486, 92], ["frost", "den", "White Ape Cliff", 404, 32], ["frost", "gate", "Gate of Falling Snow", 366, 150],
	["night", "city", "Lantern City", 604, 92], ["night", "cave", "The Star Cellar", 716, 60], ["night", "den", "Hollow of Many Wings", 738, 168], ["night", "abbey", "Abbey of the Late Moon", 566, 184], ["night", "gate", "Gate of the Unlit Lamp", 660, 210],
	["marsh", "city", "Thousand Bridge City", 636, 366], ["marsh", "ferry", "Mandarin Ferry", 584, 450], ["marsh", "isle", "Lotus Seed Isle", 736, 330], ["marsh", "spring", "Dragon Whisker Spring", 742, 470], ["marsh", "gate", "Gate of Still Water", 676, 520],
	["brine", "city", "Saltmouth", 598, 672], ["brine", "isle", "Isle of the Sleeping Whale", 734, 640], ["brine", "isle", "Coral Terrace", 738, 800], ["brine", "abbey", "Lighthouse of the Nine Monks", 560, 808], ["brine", "gate", "Gate of the Ninth Wave", 664, 790],
	["flame", "city", "Vermilion City", 340, 668], ["flame", "cave", "The Glass Throat", 436, 790], ["flame", "den", "Salamander Steps", 356, 818], ["flame", "field", "The Burned Parade", 470, 690], ["flame", "gate", "Gate of Red Clouds", 400, 700],
	["rouge", "city", "Brocade City", 172, 660], ["rouge", "ferry", "Peach Leaf Ferry", 220, 742], ["rouge", "wood", "Wood of a Thousand Knots", 60, 668], ["rouge", "hermit", "House of the Last Matchmaker", 98, 806], ["rouge", "gate", "Gate of Paired Swallows", 190, 812],
	["iron", "city", "Anvil City", 168, 366], ["iron", "cave", "The Nine Mile Shaft", 52, 396], ["iron", "field", "Field of Bent Spears", 96, 510], ["iron", "wood", "Rustleaf Forest", 206, 470], ["iron", "gate", "Gate of Hammers", 130, 330],
	["crag", "city", "Stone Drum City", 186, 92], ["crag", "pass", "Ladder to Heaven", 66, 72], ["crag", "abbey", "Abbey of Ten Thousand Steps", 54, 206], ["crag", "den", "Den of the Hill Eater", 212, 206], ["crag", "gate", "Gate of Leaning Rocks", 120, 226],
]
## Where the great sects and the small ones stand in a new world.
const SEATS := {"iron": [104, 436], "reed": [686, 418], "cinder": [404, 742], "moss": [158, 158], "kite": [470, 404], "crane": [394, 108], "ink": [310, 506], "night": [676, 132], "scale": [664, 716], "silk": [128, 734], "maw": [92, 132], "veil": [560, 742]}
const CAPITAL := Vector2(367, 485)  ## where the mortal court sits, and where all sects meet: both well clear of any place one can walk to
const ASSEMBLY := Vector2(277, 20)
const LODGES := {"moth": [326, 420], "bell": [456, 142], "needle": [622, 160], "willow": [612, 494], "crow": [478, 824], "gourd": [60, 752], "fox": [60, 330], "brick": [122, 40]}

# --- drawing the map ---

static func _dice(g: Dictionary, what: String) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = hash("nine %s %d" % [what, int(g.seed)])
	return r

## Makes the map of a game nine times as wide. What was known stays where it was. In a new world the great sects sit in their own provinces.
static func grow(g: Dictionary, new := false) -> void:
	if g.region.has("nine"): return
	for s: Dictionary in g.region.sites:
		s.x += SHIFT.x
		s.y += SHIFT.y
	for t: Dictionary in g.region.trips: if t.has("meet"):
		t.meet.x += SHIFT.x
		t.meet.y += SHIFT.y
	var dice := _dice(g, "map")
	if new: for s: Dictionary in g.region.sites: if SEATS.has(s.sect): _stand(g, s, Vector2(SEATS[s.sect][0], SEATS[s.sect][1]), dice)
	g.region.nine = {"rng": dice.randi(), "mood": {}, "affairs": [], "next": g.time + 6 * Data.DAY, "gates": [], "seen": ["cloud"], "past": []}
	for k: String in LANDS: g.region.nine.mood[k] = 50.0
	for p: Array in PLACES: _add(g, {"kind": SORTS[p[1]][0], "sort": p[1], "name": p[2], "sect": ""}, Vector2(p[3], p[4]), dice)
	for k: String in LODGES: _add(g, {"kind": "village", "sort": "lodge", "name": Concord.SMALL[k].name, "sect": "", "small": k}, Vector2(LODGES[k][0], LODGES[k][1]), dice)

## Finds free ground near a spot: no two places may hide each other.
static func _stand(g: Dictionary, s: Dictionary, near: Vector2, dice: RandomNumberGenerator) -> void:
	var best := near
	var most := -INF
	for i in 40:
		var p := (near + Vector2.from_angle(dice.randf() * TAU) * dice.randf_range(0, 10.0 + i)).clamp(Vector2(34, 34), RegionMap.SIZE - Vector2(34, 34)).round()
		var room := p.distance_to(Region.HOME) * 0.8
		for o: Dictionary in g.region.sites: if o != s and o.has("x"): room = minf(room, p.distance_to(Vector2(o.x, o.y)))
		var v := minf(room, 40.0) * 2 - p.distance_to(near) * 0.5
		if v > most:
			most = v
			best = p
	s.x = best.x
	s.y = best.y

static func _add(g: Dictionary, s: Dictionary, near: Vector2, dice: RandomNumberGenerator) -> Dictionary:
	_stand(g, s, near, dice)
	var far := minf(Vector2(s.x, s.y).distance_to(Region.HOME), 380.0)
	s.merge({"id": g.region.sites.size(), "known": false, "ready": 0, "visits": 0, "owner": "", "threat": {}, "danger": roundi((8 + far * 0.34) * Region.KIND[s.kind][2])})
	g.region.sites.append(s)
	return s

## A sect that nobody here had heard of puts its mountain on the map.
static func seat(g: Dictionary, id: String) -> Dictionary:
	var at: Array = SEATS.get(id, [392, 200])
	var s := _add(g, {"kind": "seat", "name": Sects.ALL[id].name, "sect": id}, Vector2(at[0], at[1]), _dice(g, id))
	s.known = true
	return s

# --- where things are ---

## Which province a point of the map lies in. The borders follow the hills, so they are never quite straight.
static func at(p: Vector2) -> String:
	var q := p + Vector2(sin(p.y * 0.031) * 14 + sin(p.y * 0.083) * 6, sin(p.x * 0.027 + 1.4) * 14 + sin(p.x * 0.079) * 6)
	var got := "cloud"
	var far := INF
	for k: String in LANDS:
		var d: float = q.distance_squared_to(LANDS[k].heart)
		if d < far:
			far = d
			got = k
	return got

static func of(s: Dictionary) -> String: return at(Vector2(s.x, s.y))

static func on(g: Dictionary) -> bool: return g.region.has("nine")

static func sites(g: Dictionary, k: String) -> Array:
	return g.region.sites.filter(func(s: Dictionary) -> bool: return of(s) == k)

## Somebody of ours has been there and come back.
static func seen(g: Dictionary, k: String) -> bool:
	return g.region.nine.seen.has(k)

## The sect whose word counts most there, or "".
static func lord(g: Dictionary, k: String) -> String:
	var best := ""
	for s: Dictionary in sites(g, k): if s.sect and g.sects.has(s.sect) and (best == "" or g.sects[s.sect].power > g.sects[best].power): best = s.sect
	return best

static func mood(g: Dictionary, k: String) -> float: return g.region.nine.mood[k] if on(g) else 50.0

static func word(v: float) -> String:
	return "In flower" if v >= 75 else ("Thriving" if v >= 55 else ("Uneasy" if v >= 35 else ("Suffering" if v >= 18 else "In ruins")))

static func stir(g: Dictionary, k: String, by: float) -> void:
	if on(g): g.region.nine.mood[k] = clampf(g.region.nine.mood[k] + by, 0, 100)

## What a cart is worth there: a province in flower pays more, and pays best for what it lacks.
static func trade(g: Dictionary, s: Dictionary, cargo: Dictionary) -> float:
	if not on(g): return 1.0
	var k := of(s)
	var v := remap(mood(g, k), 0, 100, 0.8, 1.2)
	if k != "cloud" and cargo.has(LANDS[k].wants): v += 0.25
	return v

## A party has come to a place: the province is no longer hearsay, and a far gate opens for those who find it.
static func came(g: Dictionary, s: Dictionary) -> void:
	if not on(g): return
	var n: Dictionary = g.region.nine
	var k := of(s)
	if not n.seen.has(k):
		n.seen.append(k)
		g.fame += 2
		for o: Dictionary in sites(g, k): if o.get("sort", "") == "city": o.known = true
		Sim.say(g, "Our people have set foot in %s %s." % [LANDS[k].name, LANDS[k].han], "good")
	for id: String in Far.SECTS: if not g.sects.has(id) and LANDS[k].seats.has(id) and g.goal >= Far.SECTS[id].goal - 4: Far.meet(g, id)
	if s.get("sort", "") == "gate" and not n.gates.has(s.id):
		n.gates.append(s.id)
		for o: Dictionary in g.region.sites:
			var way := 6 + roundi(Vector2(o.x - s.x, o.y - s.y).length() * 0.1)
			if way < Region.hours(o): o.way = way
		Sim.say(g, "The %s has opened for us. %s now lies a few hours from home." % [s.name, LANDS[k].name], "good")

# --- what happens there: 州中大事 ---

## where: the kinds of place it happens at. hard: how dangerous it is, against what the place itself is. good and bad are what follows
## when we settle it and when nobody does. rel: what the sect that leads the province thinks of our help.
const AFFAIRS := {
	"flood": {"han": "大水", "name": "The river has left its bed", "where": ["village"], "hard": 0.5, "text": "Half the fields are under water, and the other half are full of cows.", "good": {"mood": 14, "virtue": 3, "fame": 3, "rel": 4}, "won": "Our people built a dyke overnight, and stayed for breakfast", "bad": {"mood": -14}, "lost": "The water went down by itself, and took the harvest with it"},
	"plague": {"han": "时疫", "name": "A sickness is going from door to door", "where": ["village"], "hard": 0.6, "text": "It begins with a sneeze and ends with a green tongue.", "good": {"mood": 16, "virtue": 4, "fame": 3, "rel": 6}, "won": "The last sick child asked our healers when they would come again", "bad": {"mood": -18, "power": -4}, "lost": "It burned itself out. There are many white ribbons on the doors"},
	"bandits": {"han": "匪患", "name": "Bandits have taken the road", "where": ["village", "shrine"], "hard": 1.0, "text": "They have printed their own toll receipts.", "good": {"mood": 10, "fame": 5, "spirit": 5}, "won": "The bandits have found other work, most of them as witnesses", "bad": {"mood": -10, "wealth": -8}, "lost": "The bandits have bought a house and call themselves a guild now"},
	"beast": {"han": "妖兽", "name": "Something large is walking at night", "where": ["lair", "vale"], "hard": 1.15, "text": "It has eaten a bridge. Nobody knows why it would want a bridge.", "good": {"mood": 9, "fame": 6, "hide": 8, "herbs": 4}, "won": "It is asleep under a hill now, and the hill has been told", "bad": {"mood": -12, "power": -5}, "lost": "It went back where it came from, much fatter"},
	"mine": {"han": "矿脉", "name": "A new vein has been struck", "where": ["vein"], "hard": 0.9, "text": "Three families, two sects and a goat all claim to have found it first.", "good": {"mood": 4, "spirit": 9, "ore": 8}, "won": "We showed them how to share it, and took our share for the trouble", "bad": {"wealth": 18}, "lost": "The strongest took it, as usual"},
	"treasure": {"han": "异宝", "name": "A pillar of light stands over the hills", "where": ["ruin", "rift", "shrine"], "hard": 1.3, "text": "Everyone within three hundred li is pretending to be out for a walk.", "good": {"fame": 8, "spirit": 8, "find": 1}, "won": "Our people came back tired, singed, and with something wrapped in a coat", "bad": {"power": 6}, "lost": "Somebody else found what was under the light"},
	"wedding": {"han": "联姻", "name": "Two great houses are marrying", "where": ["village"], "hard": 0.35, "text": "There will be nine hundred guests and one very small bridge.", "good": {"mood": 6, "fame": 3, "rel": 8}, "won": "Our gift was the second best, which was exactly right", "bad": {"mood": 4}, "lost": "They were married without us, and it rained"},
	"heretic": {"han": "邪修", "name": "Someone is buying shadows", "where": ["village", "ruin"], "hard": 1.2, "text": "He pays well. Those who sold theirs have stopped laughing.", "good": {"mood": 12, "virtue": 3, "fame": 6, "pages": 1}, "won": "The shadows were given back. One or two got the wrong one", "bad": {"mood": -15}, "lost": "He moved on when nobody had any left to sell"},
	"drought": {"han": "大旱", "name": "It has not rained since spring", "where": ["village", "vale"], "hard": 0.55, "text": "The rain dancers have asked for more wages, on account of the dust.", "good": {"mood": 15, "virtue": 4, "rel": 4}, "won": "It rained on the third day, on everyone but the rain dancers", "bad": {"mood": -13, "wealth": -6}, "lost": "The wells are dry, and the young people have gone to the cities"},
	"scholar": {"han": "论道", "name": "A great debate has been called", "where": ["shrine", "village"], "hard": 0.7, "text": "The question is whether a door is open or merely not closed. It has lasted nine days.", "good": {"fame": 6, "pages": 1, "rel": 4}, "won": "Our speaker won by saying nothing at the right time", "bad": {}, "lost": "They ended it when the wine ran out"},
	"refugees": {"han": "流民", "name": "The roads are full of people with bundles", "where": ["village"], "hard": 0.4, "text": "They would like to stop walking, and nobody has told them where.", "good": {"mood": 8, "virtue": 5, "hands": 2}, "won": "Most of them found a village. A few found us", "bad": {"mood": -8}, "lost": "They walked on, into somebody else's province"},
	"grave": {"han": "古墓", "name": "A tomb has opened its own door", "where": ["ruin"], "hard": 1.25, "text": "From the inside.", "good": {"fame": 5, "pages": 1, "ore": 6, "find": 1}, "won": "The door is shut again, and what was behind it has been thanked", "bad": {"mood": -9}, "lost": "The door closed by itself. Nobody counted who was inside"},
	"duel": {"han": "斗剑", "name": "A wandering sword takes on all comers", "where": ["shrine", "village", "ruin"], "hard": 1.1, "text": "Eleven wins, no losses, and an excellent hat.", "good": {"fame": 9}, "won": "The hat is ours, and the road home was very merry", "bad": {"power": -2}, "lost": "After thirty wins the stranger yawned and went south"},
	"market": {"han": "集市", "name": "The wandering market has pitched its tents", "where": ["village", "vale"], "hard": 0.4, "text": "It is never in the same place twice, and it never says goodbye.", "good": {"mood": 4, "spirit": 4, "find": 1}, "won": "We bought something useful from a woman with three elbows", "bad": {"mood": 3}, "lost": "In the morning there was only trampled grass"},
}

static func affair(g: Dictionary, site: int) -> Dictionary:
	if on(g): for a: Dictionary in g.region.nine.affairs: if a.site == site: return a
	return {}

static func danger(g: Dictionary, s: Dictionary) -> int:
	var a := affair(g, s.id)
	return maxi(8, roundi(minf(s.danger, 150) * (AFFAIRS[a.id].hard if a else 1.0))) if s.kind != "seat" else roundi(s.danger)

## Something begins somewhere. Only places we have heard of, since nobody brings news from a place without a name.
static func begin(g: Dictionary) -> Dictionary:
	var n: Dictionary = g.region.nine
	var id: String = Rng.pick(n, AFFAIRS.keys().filter(func(k: String) -> bool: return not n.past.has(k)))
	var free: Array = g.region.sites.filter(func(s: Dictionary) -> bool: return s.known and s.kind in AFFAIRS[id].where and not s.has("small") and affair(g, s.id).is_empty() and s.owner != "us")
	if free.is_empty(): return {}
	var s: Dictionary = Rng.pick(n, free)
	var a := {"id": id, "site": s.id, "until": g.time + (Rng.i(n, 5, 8) * Data.DAY) + 2 * Region.hours(s) * Data.HOUR / 2}
	n.affairs.append(a)
	n.past.append(id)
	n.past = n.past.slice(-6)
	Sim.say(g, "News from %s: %s, near %s." % [LANDS[of(s)].name, _low(AFFAIRS[id].name), s.name], "info")
	return a

static func _low(t: String) -> String: return t[0].to_lower() + t.substr(1)

static func _follows(g: Dictionary, k: String, what: Dictionary) -> void:
	stir(g, k, what.get("mood", 0))
	var top := lord(g, k)
	if top:
		g.sects[top].power = maxf(20, g.sects[top].power + what.get("power", 0))
		g.sects[top].wealth = clampf(g.sects[top].get("wealth", 50.0) + what.get("wealth", 0), 0, 200)
	g.fame += what.get("fame", 0)
	g.virtue += what.get("virtue", 0)

## Our people have reached the place where it is happening.
static func settle(g: Dictionary, t: Dictionary, s: Dictionary, chance: int) -> void:
	var a := affair(g, s.id)
	if a.is_empty():
		Sim.say(g, "%s came to %s too late. It is over." % [Region.names(t.party), s.name], "info")
		return
	var def: Dictionary = AFFAIRS[a.id]
	var k := of(s)
	if not Rng.chance(g, chance / 100.0):
		t.well = false
		for d: Dictionary in t.party: d.hp = maxf(4, d.hp * (0.75 if def.hard < 0.7 else 0.45))
		g.fame += 1
		Sim.say(g, "%s did what they could at %s, and it was not enough." % [Region.names(t.party), s.name], "bad")
		return
	if a.id in ["flood", "plague", "bandits", "beast", "heretic"]: Renown.thank(g, Rng.pick(g.renown, t.party), s.name, 0.75)
	g.region.nine.affairs.erase(a)
	_follows(g, k, def.good)
	var top := lord(g, k)
	if top and def.good.get("rel", 0): Sects.change(g, top, def.good.rel, "We helped in %s" % LANDS[k].name)
	for r: String in ["spirit", "ore", "hide", "herbs"]: if def.good.has(r): t.loot[r] = t.loot.get(r, 0) + def.good[r]
	if def.good.has("pages"): t.pages = t.get("pages", 0) + def.good.pages
	if def.good.has("hands"): t.hands = t.get("hands", 0) + def.good.hands
	if def.good.has("find"): t.finds.append([Rng.pick(g, t.party).id, Items.find(g, s)])
	for d: Dictionary in t.party: Mind.remember(g, d, "journey", "What we did at %s" % s.name, 7)
	Sim.say(g, "%s: %s." % [s.name, _low(def.won)], "good")

static func daily(g: Dictionary) -> void:
	if not on(g) or not Region.open(g): return
	var n: Dictionary = g.region.nine
	for k: String in n.mood: n.mood[k] = move_toward(n.mood[k], 50.0, 0.25)
	for w: Dictionary in g.wars:
		for id: String in [w.a, w.b]: for s: Dictionary in g.region.sites: if s.sect == id: stir(g, of(s), -0.8)
	for a: Dictionary in n.affairs.duplicate():
		var s := Region.site(g, a.site)
		if g.time < a.until or g.region.trips.any(func(t: Dictionary) -> bool: return t.site == a.site and t.aim == "affair" and t.stage == "out"): continue
		n.affairs.erase(a)
		_follows(g, of(s), AFFAIRS[a.id].bad)
		Sim.say(g, "%s: %s." % [s.name, _low(AFFAIRS[a.id].lost)], "info")
	if g.time >= n.next and n.affairs.size() < 3:
		n.next = g.time + Rng.i(n, 3, 6) * Data.DAY
		begin(g)
