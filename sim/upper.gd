class_name Upper
## The upper realm 上界: three heavens of drifting islands behind the gate on the star terrace. Whoever is past the golden core
## can go there on foot, with the rules of Roam under their feet. Those who rose before us live there. Everything is kept in
## `g.upper`, with a random stream of its own; its places have numbers from FIRST on, next to those of Region.

const FIRST := 1000
const STAGE := 8  ## Nascent Soul: past the golden core
const TOLL := 25  ## spirit stones to open the gate
const REST := 8  ## days before it opens again
const DRIFT := 20  ## days before the islands change places
const STAY := 12  ## days somebody from above can stay with us
const HAN := ["", "一重天", "二重天", "三重天"]
const NAMES := ["", "The first heaven", "The second heaven", "The third heaven"]
## Places: heaven, ground, name. `warden` keeps the stair to the next heaven.
const PLACES := [
	[1, "cloud", "The Landing", "land"], [1, "town", "White Jade City", "city"], [1, "peach", "The Long Summer Orchard", ""], [1, "cloud", "Crane Shallows", ""], [1, "court", "The Stair of One Question", "warden"],
	[2, "star", "The Ford of Stars", ""], [2, "star", "Fallen Star Foundry", ""], [2, "court", "The Old Court", ""], [2, "peach", "The Garden Nobody Waters", ""], [2, "court", "The Bridge of Swords", "warden"],
	[3, "void", "The Sea Without a Shore", ""], [3, "peach", "The House of Those Who Stayed", ""], [3, "void", "The Empty Throne", "throne"],
]
const NEED := [0.0, 210.0, 330.0, 470.0]  ## how strong a party must be for an even fight
const HOURS := [0, 5, 7, 9]
const BEASTS := {"Ash wolf": "Thunder wolf", "Stone boar": "Jade boar", "Mist lynx": "Cloud lynx", "Sword shade": "Guard without a face", "Star lynx": "Star lynx"}
const MANY := {"Ash wolf": "Thunder wolves", "Stone boar": "Jade boars", "Mist lynx": "Cloud lynxes", "Sword shade": "Guards without faces", "Star lynx": "Star lynxes"}
const THINGS := ["jade", "risen", "warden", "throne", "trove"]
## What the time between two drifts is like. road: how long the roads are, risk: how strong what lives there is, jade: how much more of it lies about.
const AIRS := {
	"calm": {"name": "Still air", "han": "风平云静", "text": "The clouds lie flat, and one can hear people sweeping three islands away"},
	"wind": {"name": "The hard wind", "han": "罡风大作", "text": "A wind with edges blows between the islands. Every road takes half as long again, and it lays jade bare", "road": 1.5, "jade": 1},
	"feud": {"name": "Two palaces at odds", "han": "两宫相争", "text": "Two palaces have stopped speaking to each other. Their guards are everywhere, and stronger, and carry jade", "risk": 1.15, "spoil": 1},
	"feast": {"name": "The peach feast", "han": "蟠桃盛会", "text": "Everyone is on the way to the feast or back from it. People are glad to see us, and the sky market sells for less", "warm": 4, "price": 0.75},
	"fall": {"name": "Stars coming loose", "han": "星辰松动", "text": "Stars come loose and drop on the islands. Iron from the sky lies about for anyone to pick up", "star": 0.5},
}
## What can be brought home for good, for sky jade. The numbers are read by `sum`, the way fate cards are.
const GIFTS := {
	"river": {"name": "A jar of the River of Stars", "han": "一瓮星河水", "cost": 10, "qi": 10, "text": "Everyone at home gathers Qi 10% faster"},
	"lamp": {"name": "A lamp nobody lit", "han": "无人点的灯", "cost": 8, "text": "Everyone's inner demons lose 2 every night"},
	"scale": {"name": "A white jade scale", "han": "白玉秤", "cost": 8, "coin": 12, "text": "Whatever we sell brings 12% more"},
	"brick": {"name": "A brick of the old court", "han": "旧天庭的砖", "cost": 10, "take": 6, "text": "Our people take 6% less from every blow"},
	"feather": {"name": "A crane's feather", "han": "天鹤羽", "cost": 10, "break": 8, "ward": 8, "text": "Breakthroughs are 8% likelier, and lightning is softer by as much"},
	"peach": {"name": "A peach stone", "han": "蟠桃核", "cost": 14, "text": "It grows behind the kitchen. Every twenty days it bears, and everyone at home is three years younger"},
	"needle": {"name": "A needle that finds stars", "han": "定星针", "cost": 12, "text": "Turning a sign on the star terrace succeeds 15% more often"},
	"step": {"name": "A step of the stair", "han": "天阶石", "cost": 15, "text": "The gate opens for nothing, and rests only half as long"},
}
## People who rose long before our time. want: what they miss from below; the rest is how they are.
const ANCIENTS := {
	"drinker": {"name": "The Drinker", "han": "醉客", "heaven": 1, "want": ["rice", 20], "skill": "talk", "seems": "Somebody asleep on a cloud, with an empty cup", "text": "\"Up here they make wine out of dew,\" they say. \"It tastes of good manners. Twenty measures of honest rice, and I will show you what a drink is.\""},
	"kite": {"name": "The Kite Flier", "han": "放鸢人", "heaven": 1, "want": ["wood", 20], "skill": "step", "seems": "Somebody holding a string that goes down instead of up", "text": "The string runs through a hole in the cloud. \"Down there is wind,\" they say. \"I need new spars. Timber from up here weighs nothing, and will not fly.\""},
	"gardener": {"name": "The Gardener", "han": "种药人", "heaven": 1, "want": ["herbs", 20], "skill": "alchemy", "seems": "Somebody scolding a row of flowers", "text": "\"Nothing dies here,\" they say. \"So nothing smells of anything. Bring me herbs that have seen a winter.\""},
	"mender": {"name": "The Sky Mender", "han": "补天匠", "heaven": 2, "want": ["ore", 15], "skill": "craft", "seems": "Somebody with a hammer, looking up at a crack", "text": "\"It has leaked since before my time,\" they say, and nod at the crack. \"Star iron is too fine for it. I need plain ore, from a plain hill.\""},
	"guard": {"name": "The Sword Keeper", "han": "守剑人", "heaven": 2, "want": ["hide", 10], "skill": "combat", "seems": "Somebody sitting very straight, with a sword across the knees", "text": "The scabbard has fallen to pieces. \"Nobody up here owns a cow,\" they say. It seems to have been on their mind for eight hundred years."},
	"clerk": {"name": "The Clerk", "han": "天书吏", "heaven": 2, "want": ["spirit", 20], "skill": "lore", "seems": "Somebody writing, without looking down", "text": "\"You are not in the book until next spring,\" they say without looking up. \"Twenty stones, and I shall have made a mistake.\""},
	"window": {"name": "The One at the Window", "han": "望乡人", "heaven": 3, "want": ["rice", 30], "skill": "heal", "seems": "Somebody at a window that looks down", "text": "Far below the window, very small, somebody is lighting a stove. \"That was my village,\" they say. \"I should like to smell rice cooking. That is all.\""},
	"player": {"name": "The Player", "han": "弈者", "heaven": 3, "want": ["stone", 30], "skill": "qisense", "seems": "Somebody in front of a board without stones", "text": "\"We finished the last game,\" they say, \"and threw the stones at each other. River stones are best. They have been somewhere.\""},
}

static func fresh(g: Dictionary) -> void:
	if not g.has("upper"): g.upper = {"rng": hash(int(g.seed) * 89 + 3535) & 0xffffffff, "sites": [], "next": 0, "heaven": 1, "jade": 0, "gifts": {}, "bear": 0, "folk": [], "home": [], "visits": 0, "turn": 0, "turn_at": 0, "air": "calm", "throne": "", "stayed": 0, "paid": 0, "asked": -1}

static func is_place(id: int) -> bool: return id >= FIRST

static func site(g: Dictionary, id: int) -> Dictionary:
	return g.upper.sites[id - FIRST] if g.has("upper") and id - FIRST < g.upper.sites.size() else {}

## Has the gate ever been opened?
static func known(g: Dictionary) -> bool: return not g.upper.sites.is_empty()

## Is our party up there now?
static func here(g: Dictionary) -> bool: return Roam.here(g) and is_place(g.roam.site)

static func on(g: Dictionary) -> bool: return Roam.on(g) and g.roam.get("up", false)

static func air(g: Dictionary) -> Dictionary: return AIRS[g.upper.air]

static func sum(g: Dictionary, what: String) -> float:
	if not g.has("upper"): return 0.0
	var v := 0.0
	for k: String in g.upper.gifts: v += float(GIFTS[k].get(what, 0.0))
	if what == "qi": v += 8.0 * g.upper.home.size()
	if what == "qi" and g.upper.throne == "take": v += 15.0
	return v

# --- the gate ---

## Those who can go through on their own feet.
static func able(g: Dictionary) -> Array:
	return g.disciples.filter(func(d: Dictionary) -> bool: return d.stage >= STAGE and not Myself.is_me(d) and Region.can_go(d) == "")

static func toll(g: Dictionary) -> int: return 0 if g.upper.gifts.has("step") else TOLL

static func gate_problem(g: Dictionary) -> String:
	if War.on(g) or Roam.on(g): return "Not while you are away"
	if not Stars.grade(g): return "Needs a star terrace"
	if g.upper.next > g.time: return "The gate rests for %d days" % ceili((g.upper.next - g.time) / float(Data.DAY))
	if able(g).is_empty(): return "It opens only for somebody past the golden core"
	return ""

static func problem(g: Dictionary, ids: Array, packs := 0, stones := 0) -> String:
	var no := gate_problem(g)
	if no: return no
	for id: int in ids: if Person.find(g, id).get("stage", 0) < STAGE: return "The gate lets nobody through who is not past the golden core"
	return Roam.problem(g, ids, packs, stones + toll(g))

static func _build(g: Dictionary) -> void:
	var u: Dictionary = g.upper
	for i in PLACES.size():
		var p: Array = PLACES[i]
		u.sites.append({"id": FIRST + i, "kind": "village" if p[3] == "city" else "rift", "ground": p[1], "name": p[2], "sect": "", "heaven": p[0], "role": p[3], "x": 0.0, "y": 0.0, "known": i == 0, "ready": 0, "visits": 0, "owner": "", "threat": {}, "danger": [0, 74, 104, 136][p[0]]})
	for k: String in ANCIENTS:
		var d := Person.create(g, Vector2.ZERO)
		d.stage = Endless.TOP
		d.law = Rng.pick(u, ["greenwood", "ember", "mountain", "blade", "tide"])
		d.skills[ANCIENTS[k].skill] = 18.0
		u.folk.append({"id": d.id, "kind": k, "person": d, "trust": 10.0, "at": -1, "talked": -9999, "taught": -9999, "gave": false, "gift": false, "down": false})
	u.turn_at = g.time + DRIFT * Data.DAY
	_lay(g)
	sync(g)

## Where the islands lie until the next drift, and who lives on which.
static func _lay(g: Dictionary) -> void:
	var u: Dictionary = g.upper
	for h in [1, 2, 3]:
		var here_: Array = u.sites.filter(func(s: Dictionary) -> bool: return s.heaven == h)
		var spin := Rng.f(u) * TAU
		var places := range(here_.size())
		for i in range(places.size() - 1, 0, -1):
			var j := Rng.i(u, 0, i)
			var t: int = places[i]
			places[i] = places[j]
			places[j] = t
		for i in here_.size():
			var at := Region.HOME + Vector2.from_angle(spin + places[i] * TAU / here_.size()) * 60 + Vector2(0, -160 * h)
			here_[i].x = at.x
			here_[i].y = at.y
	for f: Dictionary in u.folk: f.at = -1
	for f: Dictionary in u.folk: _house(g, f)

static func _house(g: Dictionary, f: Dictionary) -> void:
	var u: Dictionary = g.upper
	var h: int = ANCIENTS[f.kind].heaven if ANCIENTS.has(f.kind) else Rng.i(u, 1, u.heaven)
	var free: Array = u.sites.filter(func(s: Dictionary) -> bool: return s.heaven == h and s.role in ["", "land"])
	var least: int = free.map(func(s: Dictionary) -> int: return u.folk.filter(func(o: Dictionary) -> bool: return o.at == s.id).size()).min()
	free = free.filter(func(s: Dictionary) -> bool: return u.folk.filter(func(o: Dictionary) -> bool: return o.at == s.id).size() == least)
	f.at = Rng.pick(u, free).id

## Everyone of ours who rose has a house up there. Whoever fell down again has none.
static func sync(g: Dictionary) -> void:
	var u: Dictionary = g.upper
	if u.sites.is_empty(): return
	u.folk = u.folk.filter(func(f: Dictionary) -> bool: return ANCIENTS.has(f.kind) or g.sky.any(func(s: Dictionary) -> bool: return s.get("person", {}).get("id", -1) == f.id))
	for s: Dictionary in g.sky:
		var d: Dictionary = s.get("person", {})
		if d.is_empty() or u.folk.any(func(f: Dictionary) -> bool: return f.id == d.id): continue
		var f := {"id": d.id, "kind": "ours", "person": d, "trust": clampf(s.loyal * 0.7 + 10, 5, 80), "at": -1, "talked": -9999, "taught": -9999, "gave": false, "gift": false, "down": false}
		_house(g, f)
		u.folk.append(f)

static func set_out(g: Dictionary, ids: Array, packs: int, stones: int, deputy := -1) -> bool:
	if problem(g, ids, packs, stones): return false
	if not known(g): _build(g)
	sync(g)
	g.stock.spirit -= toll(g)
	if not Roam.set_out(g, ids, FIRST, packs, stones, deputy): return false
	g.roam.up = true
	g.roam.wish = false
	g.upper.visits += 1
	Sim.say(g, "The gate of heaven stands open over the terrace. On the other side somebody is sweeping.", "good")
	return true

## Home again. The gate wants its rest.
static func home(g: Dictionary, t: Dictionary) -> void:
	var u: Dictionary = g.upper
	u.next = g.time + (REST * Data.DAY / (2 if u.gifts.has("step") else 1))
	u.jade += t.get("jade", 0)
	if t.get("jade", 0): Sim.say(g, "%d pieces of sky jade are in the box now." % u.jade, "good")
	for f: Dictionary in u.folk:
		if not f.get("coming", false): continue
		f.coming = false
		_arrive(g, f)

# --- roads ---

static func roads(g: Dictionary, id: int) -> Array:
	var s := site(g, id)
	var some: Array = g.upper.sites.filter(func(o: Dictionary) -> bool: return o.heaven == s.heaven)
	var mid := Region.HOME + Vector2(0, -160 * s.heaven)
	some.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return (Vector2(a.x, a.y) - mid).angle() < (Vector2(b.x, b.y) - mid).angle())
	var i := some.find_custom(func(o: Dictionary) -> bool: return o.id == id)
	var out := [some[(i + 1) % some.size()].id, some[(i - 1 + some.size()) % some.size()].id]
	# A stair joins one heaven to the next, once its keeper has stepped aside.
	if s.role == "warden" and g.upper.heaven > s.heaven: out.append(FIRST + PLACES.find_custom(func(p: Array) -> bool: return p[0] == s.heaven + 1))
	if s.heaven > 1 and PLACES[id - FIRST - 1][0] < s.heaven: out.append(id - 1)
	if s.role == "land": out.push_front(-1)
	var once := []
	for x: int in out: if x not in once: once.append(x)
	return once

static func hours(g: Dictionary, a: int, b: int) -> int:
	if a < 0 or b < 0:
		var s := site(g, maxi(a, b))
		return 2 if s.get("role", "land") == "land" else HOURS[s.heaven] + 2
	return roundi(HOURS[maxi(site(g, a).heaven, site(g, b).heaven)] * air(g).get("road", 1.0))

## How hard a place is for this party: 1 is an even fight.
static func risk(g: Dictionary, id: int) -> float:
	return clampf(NEED[site(g, id).heaven] * [0.9, 1.05, 1.15][g.hard] * air(g).get("risk", 1.0) / maxf(1, Region.might(Roam.party(g))), 0.55, 1.3)

# --- what lies about up there ---

static func stock(g: Dictionary, s: Dictionary) -> Dictionary:
	var out: Dictionary = Lands.BIOMES[Lands.biome(s)].stock.duplicate()
	if out.is_empty(): return out
	out.jade = 1.4 + 0.5 * s.heaven + air(g).get("jade", 0)
	return out

## People, keepers of stairs, and what stands in only one place.
static func things(g: Dictionary, store: Dictionary, s: Dictionary, land: Dictionary, at: Vector2) -> void:
	store.things = store.things.filter(func(x: Dictionary) -> bool: return x.k != "risen")
	for f: Dictionary in g.upper.folk:
		if f.at == s.id and not f.down: Roam._drop(g, store, land, "risen", at, {"who": f.id})
	var one: String = {"warden": "warden", "throne": "throne", "city": "trove"}.get(s.role, "")
	if one == "" or store.things.any(func(x: Dictionary) -> bool: return x.k == one): return
	if one == "trove": Roam._put(g, store, one, land.post, {"seen": true})
	else: Roam._drop(g, store, land, one, at, {"done": one == "warden" and g.upper.heaven > s.heaven or one == "throne" and g.upper.throne != ""})

static func folk(g: Dictionary, id: int) -> Dictionary:
	for f: Dictionary in g.upper.folk: if f.id == id: return f
	return {}

static func title(f: Dictionary) -> String: return ANCIENTS[f.kind].name if ANCIENTS.has(f.kind) else f.person.name

## How somebody up there is drawn: [face, name].
static func face(g: Dictionary, x: Dictionary) -> Array:
	if x.k == "warden": return [{"look": 4210 + g.roam.site, "law": "blade", "stage": 9, "mood": 60, "scars": [], "focus": "balanced"}, "The keeper of the stair"]
	if x.k == "trove": return [{"look": 7317, "law": "", "stage": 0, "mood": 70, "scars": [], "focus": "balanced"}, "The sky market"]
	if x.k != "risen": return []
	var f := folk(g, x.who)
	return [f.person, title(f)] if f else []

static func jade(g: Dictionary) -> int: return g.upper.jade + (Roam.trip(g).get("jade", 0) if on(g) else 0)

static func gain(g: Dictionary, n: int) -> void:
	var t := Roam.trip(g)
	t.jade = t.get("jade", 0) + n

static func _pay(g: Dictionary, n: int) -> void:
	var t := Roam.trip(g)
	var from := mini(n, t.get("jade", 0))
	if from: t.jade -= from
	g.upper.jade -= n - from

static func price(g: Dictionary, k: String) -> int: return maxi(1, roundi(GIFTS[k].cost * air(g).get("price", 1.0)))

# --- meeting ---

static func meet(g: Dictionary, x: Dictionary) -> void:
	if x.k == "jade":
		Roam._gone(g, x)
		var n := 1 + int(Rng.chance(g.upper, 0.35)) + int(Rng.chance(g.upper, 0.12 * site(g, g.roam.site).heaven))
		gain(g, n)
		if Rng.chance(g.upper, air(g).get("star", 0.0)): Roam.trip(g).star = Roam.trip(g).get("star", 0) + 1
		Roam._got(g, x, "Sky jade +%d" % n)
		return
	if x.k == "risen":
		var f := folk(g, x.who)
		if f.is_empty(): return
		if g.time - f.talked > Data.DAY and air(g).get("warm", 0): f.trust = minf(100, f.trust + air(g).warm)
		g.event = {"id": "upper", "mode": "risen", "thing": x.id, "who": f.id, "face": f.person, "said": ""}
		return
	g.event = {"id": "upper", "mode": x.k, "thing": x.id, "said": ""}

static func warmth(f: Dictionary) -> String:
	return "They would do a great deal for us" if f.trust >= 75 else ("They are glad when we come" if f.trust >= 45 else ("They are civil" if f.trust >= 20 else "They look past us"))

static func wants(f: Dictionary) -> Array: return ANCIENTS[f.kind].want if ANCIENTS.has(f.kind) else ["rice", 10]

## Whoever would learn most from this one.
static func pupil(g: Dictionary, f: Dictionary) -> Dictionary:
	var k := skill(f)
	return Roam._best(g, func(d: Dictionary) -> float: return 20.0 - d.skills[k] - (50 if Myself.is_me(d) and g.disciples.size() > 1 else 0))[0]

static func skill(f: Dictionary) -> String:
	if ANCIENTS.has(f.kind): return ANCIENTS[f.kind].skill
	var best := "combat"
	for k: String in Stats.SKILLS: if f.person.skills.get(k, 0.0) > f.person.skills[best]: best = k
	return best

static func seats(g: Dictionary) -> int: return maxi(1, Stars.grade(g))

static func coming(g: Dictionary) -> int: return g.upper.folk.filter(func(f: Dictionary) -> bool: return f.down or f.get("coming", false)).size()

static func _ask_odds(g: Dictionary) -> int:
	var d: Dictionary = Roam._best(g, func(o: Dictionary) -> float: return Stats.of(o, "will"))[0]
	return clampi(roundi(34 + Stats.edge(d, "will") * 3 + d.insight * 0.2 + g.virtue * 0.15 - 8 * (site(g, g.roam.site).heaven - 1)), 6, 92)

## [key, words, what it does, whether it can be done, why not].
static func options(g: Dictionary) -> Array:
	var e: Dictionary = g.event
	var out := []
	match e.mode:
		"risen":
			var f := folk(g, e.who)
			var w := wants(f)
			var d := pupil(g, f)
			out.append(["talk", "Sit down and tell them about home", "One hour. They warm to us", g.time - f.talked > Data.DAY, "They have heard it all today"])
			if not f.gave: out.append(["give", "Give them what they miss", "Lose %s. They will not forget it" % Sim.cost_text({w[0]: w[1]}), Roam.trip(g).loot.get(w[0], 0) >= w[1], "We carry too little of it"])
			out.append(["learn", "Ask them to teach %s" % Lives.short(d), "%s +3, insight +12" % Stats.SKILLS[skill(f)].name, f.trust >= 30 and g.time - f.taught > 10 * Data.DAY, "Not to strangers" if f.trust < 30 else "What they said last time has not sunk in yet"])
			out.append(["down", "Ask them to come down for a while", "They stay with us for %d days, and teach" % STAY, f.trust >= 55 and coming(g) < seats(g) and not f.get("coming", false), "They have promised already" if f.get("coming", false) else "They do not trust us enough" if f.trust < 55 else "The terrace cannot hold the gate for more"])
			if f.trust >= 75 and not f.gift: out.append(["gift", "Ask for something to remember them by", "A thing of their own", true])
			if f.kind == "ours" and f.person.get("stayed", false): out.append(["back", "Ask them to come home for good", "They walk back with us", f.trust >= 60 and g.disciples.size() <= Roam.PARTY + 1, "They are happy here" if f.trust < 60 else "There are too many of us on the road"])
			out.append(["stay", "Say goodbye", "Nothing changes", true])
		"warden":
			var much := risk(g, g.roam.site) * 1.1
			out.append(["fight", "Draw", Roam.odds_text(g, much), true])
			out.append(["answer", "Answer the question", "%d%%: the way is open. Otherwise: they will not hear another word until the islands drift" % _ask_odds(g), thing_turn(g) != g.upper.turn, "They have asked, and we have answered"])
			out.append(["stay", "Go back down", "Nothing changes", true])
		"trove":
			for k: String in GIFTS:
				if not g.upper.gifts.has(k): out.append(["buy_" + k, GIFTS[k].name, "%d sky jade. %s" % [price(g, k), GIFTS[k].text], jade(g) >= price(g, k), "We have %d sky jade" % jade(g)])
			out.append(["stay", "Go back out", "Nothing changes", true])
		"throne":
			out.append(["sit", "Sit down on it, just once", "The sect's name is written up there. Every sign is known to us, and turning one succeeds 20% more often", true])
			out.append(["take", "Take the seal from its arm", "Everyone at home gathers Qi 15% faster. Whoever wants it comes to our gate: attacks are 15% larger", true])
			out.append(["leave", "Turn it to face the wall", "Nobody sits there any more. No bad sign will ever rise over us again", true])
			out.append(["stay", "Not today", "Nothing changes", true])
		"wish":
			var d := Person.find(g, e.who)
			out.append(["let", "Let them stay", "They live up here from now on, send jade now and then, and can be visited", true])
			out.append(["ask", "Ask them to come home", "They come. They will think of it for a while", d.loyal >= 40, "They have made up their mind"])
	return out

static func thing_turn(g: Dictionary) -> int: return Roam.thing(g, g.event.get("thing", -1)).get("asked", -1)

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	var title_ := ""
	var text := ""
	match e.mode:
		"risen":
			var f := folk(g, e.who)
			title_ = title(f)
			if e.said: text = e.said
			elif f.kind == "ours": text = "%s is mending a roof, and nearly falls off it. \"You have grown old,\" they say. \"Or I have not. Did you bring any of our own rice?\"" % f.person.name
			else: text = "%s. %s" % [ANCIENTS[f.kind].seems, ANCIENTS[f.kind].text] if not f.gave else "%s puts everything down and comes to meet us." % title_
			text += "\n%s." % warmth(f)
		"warden":
			title_ = "The keeper of the stair"
			text = "The stair goes up into the light, and somebody stands on the third step. \"One question,\" they say, \"or one blade. What did you leave behind, down there, that you still carry?\""
		"trove":
			title_ = "The sky market 天市"
			text = "%s\nWe have %d sky jade." % [e.said if e.said else "A cloth on the ground, and eight things on it. The old woman behind it has no scales. \"It costs what it costs,\" she says.", jade(g)]
		"throne":
			title_ = "The empty throne"
			text = "It is smaller than one would think, and there is dust on it. Nobody has sat here for a long time, and everything went on regardless. A seal hangs from one arm by a red cord."
		"wish":
			title_ = "Somebody stands still"
			text = "At the gate %s has stopped. \"I should like to stay,\" they say, without turning round. \"I have been listening to how quiet it is.\"" % Person.find(g, e.who).get("name", "")
	return {"title": title_, "text": text, "options": options(g).map(func(o: Array) -> Array: return [o[1], o[2], o[3]] + ([o[4]] if o.size() > 4 else []))}

static func choose(g: Dictionary, i: int) -> void:
	var all := options(g)
	if i < 0 or i >= all.size() or not all[i][3]: return
	act(g, all[i][0])

static func act(g: Dictionary, k: String) -> void:
	var e: Dictionary = g.event
	var x := Roam.thing(g, e.get("thing", -1))
	var u: Dictionary = g.upper
	if k == "stay":
		g.event = {}
		return
	match e.mode:
		"risen": _risen(g, folk(g, e.who), k)
		"warden":
			g.event = {}
			if k == "fight":
				Roam._brawl(g, "Sword shade", 3 + site(g, g.roam.site).heaven, risk(g, g.roam.site) * 1.1, Vector2(x.x, x.y), {"why": "warden", "thing": x.id})
				return
			if Rng.chance(u, _ask_odds(g) / 100.0): _open_stair(g, x, "They listen to the end, and step aside. \"Go up,\" they say. \"Carry it carefully.\"")
			else:
				x.asked = u.turn
				Sim.say(g, "\"That is what you think you carry,\" says the keeper, and says nothing more.", "bad")
		"trove":
			var key := k.trim_prefix("buy_")
			_pay(g, price(g, key))
			u.gifts[key] = g.time
			if key == "peach": u.bear = g.time + DRIFT * Data.DAY
			e.said = "Ours: %s." % GIFTS[key].name
			Sim.say(g, "%s goes home with us. %s." % [GIFTS[key].name, GIFTS[key].text], "good")
		"throne":
			g.event = {}
			u.throne = k
			Roam._gone(g, x)
			g.fame += 25
			g.fx.append({"kind": "ascend", "pos": Roam.lead(g).pos, "who": -1})
			if k == "sit": for s: Dictionary in g.stars.list: s.known = true
			if k == "leave": g.stars.list = g.stars.list.filter(func(s: Dictionary) -> bool: return Stars.SIGNS[s.id_].good)
			Sim.say(g, {"sit": "It is cold, and a little too high. For one breath you can see every roof there is, and under one of them somebody has let the rice burn. It is ours.",
				"take": "The cord does not break. It lets go. All the way down one can feel somebody counting.",
				"leave": "It is heavier than it looks, and it takes all of us. Afterwards the light is just light."}[k], "good")
		"wish":
			g.event = {}
			var d := Person.find(g, e.who)
			if d.is_empty(): return Roam.depart(g, -1)
			if k == "let": _stay(g, d)
			else:
				Person.feel(g, d, "I could have stayed up there", -8, 6)
				Lives.loyalty(g, d, 5, "You asked me to come home")
			Roam.depart(g, -1)

static func _risen(g: Dictionary, f: Dictionary, k: String) -> void:
	var e: Dictionary = g.event
	var t := Roam.trip(g)
	var u: Dictionary = g.upper
	match k:
		"talk":
			f.talked = g.time
			g.time += Data.HOUR
			f.trust = minf(100, f.trust + 9)
			for d: Dictionary in g.disciples: d.insight = minf(100, d.insight + 2)
			e.said = Rng.pick(u, ["They want to know everything: who married, what rice costs, whether the bridge still leans. It does.", "They laugh in the right places, and once in a wrong one. For an hour nobody is anywhere else.", "\"And the dog?\" they ask. There has always been a dog. They are glad to hear it."])
		"give":
			var w := wants(f)
			Roam.gain(g, w[0], -w[1])
			f.gave = true
			f.trust = minf(100, f.trust + 32)
			gain(g, 2)
			e.said = "They hold it for a while without saying anything. Then they press two pieces of sky jade into our hands, and close our fingers over them."
		"learn":
			var d := pupil(g, f)
			f.taught = g.time
			g.time += 4 * Data.HOUR
			var s := skill(f)
			d.skills[s] = minf(20, d.skills[s] + 3)
			d.insight = minf(100, d.insight + 12)
			Cultivation.gain(g, d, 80)
			Mind.remember(g, d, "taught", "%s taught me, above the clouds" % title(f), 9)
			e.said = "It takes four hours, and most of it is silence. %s comes back walking differently." % Lives.short(d)
		"down":
			f.coming = true
			e.said = "They look at the hole in the clouds for a long time. \"Twelve days,\" they say. \"Then somebody will notice.\" They will come through the gate with us."
		"gift":
			f.gift = true
			var it := Arms.roll(g, Rng.pick(u, ["weapon", "armor"]), 4)
			Roam.keep(g, it, Myself.here(g))
			e.said = "\"I never use it,\" they say, and it is plain that they do. Ours now: %s." % it.name
		"back":
			g.event = {}
			for y: Dictionary in Roam.things(g): if y.k == "risen" and y.who == f.id: Roam._gone(g, y)
			u.folk.erase(f)
			g.sky = g.sky.filter(func(s: Dictionary) -> bool: return s.get("person", {}).get("id", -1) != f.id)
			var d: Dictionary = f.person
			d.erase("stayed")
			d.merge({"pos": Roam.lead(g).pos, "task": {}, "job": {}, "downed": false, "moodlets": [], "food": 80.0, "rest": 80.0}, true)
			d.hp = Person.max_hp(d)
			g.disciples.append(d)
			Person.feel(g, d, "Home again", 14, 8)
			Sim.say(g, "%s packs one bag, looks round once, and comes along." % d.name, "good", d.id)

static func _open_stair(g: Dictionary, x: Dictionary, text: String) -> void:
	var s := site(g, g.roam.site)
	g.upper.heaven = maxi(g.upper.heaven, s.heaven + 1)
	Roam._gone(g, x)
	gain(g, 3 + s.heaven)
	g.fame += 10
	var next: Dictionary = g.upper.sites[PLACES.find_custom(func(p: Array) -> bool: return p[0] == s.heaven + 1)]
	next.known = true
	# The road up is there at once.
	var ways := Lands.exits(g, s.id)
	var store: Dictionary = g.lands[str(s.id)]
	store.things = store.things.filter(func(y: Dictionary) -> bool: return y.k != "way")
	for to: int in ways: Roam._put(g, store, "way", ways[to], {"to": to, "seen": true})
	Sim.say(g, text, "good")
	Sim.say(g, "%s lies open, and %d pieces of sky jade lie on the step." % [NAMES[g.upper.heaven], 3 + s.heaven], "good")

## A fight up there is over, and we won it.
static func won(g: Dictionary, what: Dictionary, x: Dictionary) -> void:
	if what.why == "warden": _open_stair(g, x, "The keeper picks up the pieces of the sword. \"That is an answer too,\" they say.")
	elif what.why in ["den", "prowl", "camp"]:
		var n := int(what.why == "den") + int(air(g).get("spoil", 0)) + int(Rng.chance(g.upper, 0.35))
		if n:
			gain(g, n)
			Sim.say(g, "%d pieces of sky jade lay where they fell." % n, "good")

# --- those who want to stay ---

## Before the last step home somebody may stop. Returns whether they did.
static func wish(g: Dictionary) -> bool:
	if not on(g) or g.roam.get("wish", true) or not here(g): return false
	g.roam.wish = true
	if g.upper.visits < 2: return false
	var some: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not Myself.is_me(d) and not d.downed and d.id != g.upper.asked)
	if some.is_empty() or not Rng.chance(g.upper, 0.3): return false
	var d: Dictionary = Rng.pick(g.upper, some)
	g.upper.asked = d.id
	g.event = {"id": "upper", "mode": "wish", "thing": -1, "who": d.id, "face": d, "said": ""}
	return true

static func _stay(g: Dictionary, d: Dictionary) -> void:
	d.stayed = true
	d.task = {}
	g.upper.stayed += 1
	g.sky.append({"name": d.name, "look": d.look, "law": d.law, "loyal": maxf(70, d.loyal), "person": d.duplicate(true), "at": g.time})
	Person.remove(g, d, false)
	for o: Dictionary in Person.everyone(g): Person.feel(g, o, "%s stayed above the clouds" % Lives.short(d), -2, 4)
	sync(g)
	Sim.say(g, "%s stays. When the gate closes they are still waving, with the wrong hand, as always." % d.name, "info")

# --- those who come down ---

static func _arrive(g: Dictionary, f: Dictionary) -> void:
	f.down = true
	g.upper.home.append({"id": f.id, "until": g.time + STAY * Data.DAY})
	_stand(g, f)
	for d: Dictionary in Person.everyone(g): Person.feel(g, d, "Somebody has come down to us from above", 6, 4)
	Sim.say(g, "%s has come down with us, and will stay for %d days. By evening a crowd has gathered, and pretends to be sweeping." % [title(f), STAY], "good")

## They are to be seen on the terrace.
static func _stand(g: Dictionary, f: Dictionary) -> void:
	if g.guests.any(func(u: Dictionary) -> bool: return u.get("above", -1) == f.id): return
	var at := Vector2(World.center(g)) + Vector2(0, 2)
	for r: Dictionary in g.rooms: if r.type == Stars.ROOM and r.done: at = Vector2(r.x + 1, r.y + 1)
	g.guests.append({"id": g.next_id, "person": f.person, "title": title(f), "pos": at, "path": [], "stage": "stand", "event": {}, "cool": 0, "above": f.id})
	g.next_id += 1

static func _leave(g: Dictionary, h: Dictionary) -> void:
	var f := folk(g, h.id)
	g.upper.home.erase(h)
	g.guests = g.guests.filter(func(u: Dictionary) -> bool: return u.get("above", -1) != h.id)
	if f.is_empty(): return
	f.down = false
	f.trust = minf(100, f.trust + 5)
	Sim.say(g, "%s has gone back up. On the terrace lies a cup, washed and turned over." % title(f), "info")

## What one of them does in a day: everyone listens a little, and one listens closely.
static func _teach(g: Dictionary, f: Dictionary) -> void:
	for d: Dictionary in g.disciples: d.insight = minf(100, d.insight + 1.5)
	var some: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return not d.downed)
	if some.is_empty(): return
	var d: Dictionary = Rng.pick(g.upper, some)
	var k := skill(f)
	d.skills[k] = minf(20, d.skills[k] + 1)
	Cultivation.gain(g, d, 60)
	Mind.remember(g, d, "taught", "A morning on the terrace with %s" % title(f), 6)
	Sim.say(g, "%s spent the morning on the terrace with %s. %s +1." % [d.name, title(f), Stats.SKILLS[k].name], "good", d.id)

# --- the days go by ---

static func hourly(g: Dictionary) -> void:
	var u: Dictionary = g.upper
	for h: Dictionary in u.home.duplicate():
		var f := folk(g, h.id)
		if g.time >= h.until or f.is_empty(): _leave(g, h)
		elif int(Brain.hour(g)) == 9: _teach(g, f)

static func daily(g: Dictionary) -> void:
	var u: Dictionary = g.upper
	if u.gifts.has("lamp"): for d: Dictionary in g.disciples: d.demon = maxf(0, d.demon - 2)
	if u.gifts.has("peach") and g.time >= u.bear:
		u.bear = g.time + DRIFT * Data.DAY
		for d: Dictionary in g.disciples: d.born = mini(d.born + 3 * Data.YEAR, g.time - 16 * Data.YEAR) if g.time - d.born > 16 * Data.YEAR else d.born
		Sim.say(g, "The peach tree behind the kitchen has borne fruit. Everyone at home is three years younger, and sticky.", "good")
	if u.sites.is_empty(): return
	sync(g)
	if u.stayed and g.time >= u.paid:
		var n: int = u.folk.filter(func(f: Dictionary) -> bool: return f.person.get("stayed", false)).size()
		if u.paid and n:
			u.jade += n
			Sim.say(g, "A parcel lay on the star terrace this morning: %d sky jade, and a note that says only that the roof is finished." % n, "good")
		u.paid = g.time + 10 * Data.DAY
	if g.time >= u.turn_at and not on(g): _drift(g)

static func _drift(g: Dictionary) -> void:
	var u: Dictionary = g.upper
	u.turn += 1
	u.turn_at = g.time + DRIFT * Data.DAY
	u.air = Rng.pick(u, AIRS.keys().filter(func(k: String) -> bool: return k != u.air))
	_lay(g)
	for s: Dictionary in u.sites: if g.lands.has(str(s.id)): g.lands[str(s.id)].at = -9999
	Sim.say(g, "High above, the islands have drifted apart and found new neighbours. %s." % air(g).text, "info")

# --- for those who play without looking ---

static func sensible(g: Dictionary) -> int:
	var all := options(g)
	var keys := all.map(func(o: Array) -> String: return o[0])
	var want: Array = {"risen": ["give", "back", "gift", "learn", "down", "talk", "stay"], "warden": ["fight" if Roam.fit(g) / (risk(g, g.roam.site) * 1.1) > 0.95 else "answer", "stay"], "throne": [["sit", "take", "leave"][int(g.seed) % 3]], "wish": ["ask", "let"], "trove": GIFTS.keys().map(func(k: String) -> String: return "buy_" + k) + ["stay"]}[g.event.mode]
	for k: String in want: if keys.has(k) and all[keys.find(k)][3]: return keys.find(k)
	return all.size() - 1
