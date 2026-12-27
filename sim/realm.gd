class_name Realm
## Secret realms 秘境. Every few weeks the air folds at one of the thin places, and for three days there is a gate.
## Behind it lies a map of chambers that leads to a heart. Time stands still outside; what runs out inside is the air.
## Another sect is always in there too, on its way to the same heart.

const PARTY := 4
const DEPTH := 5  ## rows of chambers before the heart
const NOTICE := 36  ## hours between the first signs and the opening
const OPEN := 3  ## days
const AIR := 12
## Five realms, each with a law of its own that everything inside obeys.
const LIST := {
	"wood": {"name": "The Bamboo Sea", "han": "青冥竹海", "law": "What is cut here grows back", "does": "After every chamber everyone recovers 8% of their health. So do the guardians: they have 12% more of it.", "text": "Bamboo to the edge of sight, moving like water, with no wind to move it."},
	"fire": {"name": "The Furnace Palace", "han": "离火宫", "law": "The air burns", "does": "There is 2 less air, and whatever is found here is better.", "text": "A palace whose lamps were never put out. The floor is warm, then hot."},
	"earth": {"name": "The Tomb of Fields", "han": "厚土陵", "law": "Nothing passes lightly", "does": "Nobody can slip past a guardian. Carved stones teach half as much again.", "text": "Fields under a stone sky, ploughed in straight lines by somebody long gone."},
	"metal": {"name": "The Hill of Swords", "han": "万剑冢", "law": "Every blade is awake", "does": "Our people fight as if on a tiger marrow pill, and the guardians strike a fifth harder.", "text": "Ten thousand swords stand in the ground, and turn a little as you pass."},
	"water": {"name": "The Well of Stars", "han": "星渊", "law": "The water lies", "does": "One sign in three shows the wrong chamber. The heart offers a fourth gift.", "text": "Black water with stars in it. There are none above."},
}
const KINDS := {
	"guard": ["A guardian", "Something large breathes in the dark, slowly, as if it had been doing so for a thousand years."],
	"seal": ["A sealed door", "A formation of five elements bars the way. Light runs along its lines and back again."],
	"spring": ["A spirit spring", "Water that gives off its own light. The air is easier here."],
	"text": ["Carved stones", "A wall of characters, cut by one hand over what must have been a lifetime."],
	"heap": ["An old storeroom", "Shelves, boxes, and a skeleton sitting very upright with a ledger on its knees."],
	"garden": ["A forgotten garden", "Somebody planted this in rows. Nobody has weeded it since."],
	"mirror": ["The heart mirror", "A bronze mirror as tall as a door. Whoever stands before it sees someone they know, and it is not a friend."],
	"ghost": ["A lingering soul", "What is left of an old master sits by a cold stove, and is glad of the company."],
	"heart": ["The heart of the realm", "All the paths end here."],
	"bare": ["An empty chamber", "Footprints in the dust, a broken box. Someone was here before us."],
}
const GIFTS := {
	"treasure": ["Take the treasure", "One piece far better than anything else in here"], "art": ["Take the scripture", "An art of the element of this realm, for our shelves"],
	"flame": ["Carry the fire home", "%s %s. %s"],
	"pool": ["Send someone into the pool", "%s: Qi for this stage filled, Bone and Will +1"], "seed": ["Take the seed of the realm", "One spirit stone a day for as long as the sect stands. At most three can grow with us"],
}
const BODY := {"wood": "Mist lynx", "fire": "Ash wolf", "earth": "Stone boar", "metal": "Sword shade", "water": "Star lynx"}
const KEEPER := {"wood": "The Green Patience", "fire": "Last Lamp", "earth": "The Ploughman", "metal": "Nine Hundred Edges", "water": "What Drank the Moon"}
const CREW := 1.28  ## people spread their blows less well than one great beast, so a rival party is made larger
static var weight := [0.8, 1.0, 1.03]  ## how hard the fights are for a party of equal strength, by difficulty. Measured

# --- when and where ---

static func fighting(g: Dictionary) -> bool:
	return g.away.get("realm", false)

static func inside(g: Dictionary) -> bool:
	return not g.realm.is_empty() and g.realm.state == "in"

static func open(g: Dictionary) -> bool:
	return not g.realm.is_empty() and g.realm.state == "open"

static func name_of(g: Dictionary) -> String:
	return LIST[g.realm.el].name

static func hourly(g: Dictionary) -> void:
	if g.realm.is_empty():
		if g.time < g.next_realm: return
		if g.goal < 5 or not Region.open(g): g.next_realm = g.time + Data.DAY
		else: _stir(g)
		return
	var r: Dictionary = g.realm
	if r.state == "near" and g.time >= r.opens:
		r.state = "open"
		r.shuts = g.time + OPEN * Data.DAY
		Region.site(g, r.site).known = true
		Sim.say(g, "%s %s has opened at %s. The gate will stand for %d days." % [name_of(g), LIST[r.el].han, Region.site(g, r.site).name, OPEN], "good")
		_released(g)
	elif r.state in ["open", "done"] and g.time >= r.shuts and not coming(g): _shut(g)

## The first signs, a day and a half before.
static func _stir(g: Dictionary) -> void:
	var places: Array = g.region.sites.filter(func(s: Dictionary) -> bool: return s.kind == "rift")
	var last: String = g.get("realm_last", "")
	var el: String = Rng.pick(g, Data.ELS.filter(func(e: String) -> bool: return e != last))
	g.realm_last = el
	g.realm = {"el": el, "site": Rng.pick(g, places).id, "state": "near", "opens": g.time + NOTICE * Data.HOUR, "shuts": g.time + 999 * Data.DAY, "force": 0.0}
	Sim.say(g, "The air folds over %s, and birds fly round something nobody can see. A secret realm 秘境 will open there in a day and a half." % Region.site(g, g.realm.site).name, "good")

static func _shut(g: Dictionary) -> void:
	var r: Dictionary = g.realm
	if r.state == "open":
		# Whoever stays at home reads about it afterwards.
		var id: String = Rng.pick(g, g.sects.keys())
		g.sects[id].power += 4
		g.sects[id].wealth += 10
		Sim.say(g, "The gate at %s closes without us. The %s came out of it singing." % [Region.site(g, r.site).name, Sects.ALL[id].name], "info")
	else: Sim.say(g, "The gate at %s has closed. The birds fly straight again." % Region.site(g, r.site).name, "info")
	g.realm = {}
	g.realms += 1
	g.next_realm = g.time + int(Rng.between(g, 12, 18) * Data.DAY)

static func daily(g: Dictionary) -> void:
	if g.seeds: Market.earn(g, "Realm seeds", g.seeds)

static func coming(g: Dictionary) -> bool:
	return g.region.trips.any(func(t: Dictionary) -> bool: return t.aim == "realm" and t.stage in ["out", "inside"])

static func hours_left(g: Dictionary) -> int:
	return maxi(0, ceili(((g.realm.opens if g.realm.state == "near" else g.realm.shuts) - g.time) / float(Data.HOUR)))

# --- who goes ---

static func problem(g: Dictionary, ids: Array) -> String:
	if g.realm.is_empty(): return "There is no gate now"
	if g.realm.state == "near": return "It opens in %d hours" % hours_left(g)
	if g.realm.state != "open" or coming(g): return "It lets one party of each sect in, and ours has gone"
	if g.enemies or War.on(g): return "There is fighting already"
	if ids.is_empty(): return "Choose who goes"
	if ids.size() > PARTY: return "Four at most"
	if ids.size() >= g.disciples.size(): return "Someone must stay home"
	if g.trib and ids.has(g.trib.who): return "They are standing under the storm"
	for id: int in ids:
		var d := Person.find(g, id)
		if d.is_empty() or Region.can_go(d): return "Someone is not fit to travel"
	if Region.road(Region.site(g, g.realm.site), War.party(g, ids), g) >= hours_left(g): return "They would not get there in time"
	return ""

static func send(g: Dictionary, ids: Array) -> bool:
	if problem(g, ids): return false
	var s := Region.site(g, g.realm.site)
	var who := War.party(g, ids)
	for d: Dictionary in who:
		d.task = {}
		d.roamed = g.time
		g.disciples.erase(d)
		Lives.kept(g, d, "journey")
	g.region.trips.append({"id": g.next_id, "party": who, "site": s.id, "stage": "out", "start": g.time, "at": g.time + Region.road(s, who, g) * Data.HOUR, "loot": {}, "finds": [], "road": false, "aim": "realm", "own": false, "well": true, "cargo": {}, "taking": 0.0})
	g.next_id += 1
	Sim.say(g, "%s set out for the gate at %s." % [Region.names(who), s.name], "info")
	return true

## What the realm measures itself against: the four strongest of the sect, whoever was sent.
static func force(g: Dictionary) -> float:
	var all: Array = Person.everyone(g).map(func(d: Dictionary) -> float: return Person.might(d))
	all.sort()
	all.reverse()
	return all.slice(0, PARTY).reduce(func(v: float, x: float) -> float: return v + x, 0.0)

static func arrive(g: Dictionary, t: Dictionary) -> void:
	if not open(g):
		Sim.say(g, "%s found no gate at %s, only birds." % [Region.names(t.party), Region.site(g, t.site).name], "info")
		War._turn_back(g, t)
		return
	if g.event or g.enemies or War.on(g):
		# Trouble at home first. They wait outside, and the gate waits for them.
		t.at = g.time + Data.HOUR
		return
	t.stage = "inside"
	var r: Dictionary = g.realm
	r.merge({"state": "in", "trip": t.id, "at": -1, "mode": "path", "air": AIR - (2 if r.el == "fire" else 0), "said": LIST[r.el].text, "force": force(g), "allies": "", "foe": "", "steps": 0.0}, true)
	r.rooms = _lay(g, r.el)
	var ids: Array = g.sects.keys().filter(func(id: String) -> bool: return not War.bowed(g, id))
	var id: String = Rng.pick(g, ids if ids else g.sects.keys())
	r.rival = {"sect": id, "at": -1, "state": "in", "might": r.force * clampf(0.62 + g.sects[id].power / maxf(1, Sects.my_power(g)) * 0.12, 0.62, 0.95)}
	# They came through the gate an hour before us.
	r.steps = 1.0
	_rival(g)
	r.rooms[r.rival.at].seen = true
	_look(g)
	Sim.say(g, "%s went through the gate of %s." % [Region.names(t.party), name_of(g)], "info")
	g.event = {"id": "realm"}

static func party(g: Dictionary) -> Array:
	return Region.trip(g, g.realm.trip).get("party", []) if g.realm.get("trip", 0) else []

# --- the map ---

static func _lay(g: Dictionary, el: String) -> Array:
	var rows := []
	var out := []
	for row in DEPTH:
		var n := Rng.i(g, 2, 3)
		var ids := []
		for i in n:
			ids.append(out.size())
			var pool := ["seal", "spring", "text", "heap", "heap", "garden", "mirror", "ghost"]
			if row: pool += ["guard", "guard", "guard"]
			var mine: Array = pool.filter(func(k: String) -> bool: return not ids.any(func(j: int) -> bool: return j < out.size() and out[j].kind == k))
			out.append({"row": row, "x": (i + 1.0) / (n + 1.0), "kind": Rng.pick(g, mine), "to": [], "sign": "", "done": false, "el": Rng.pick(g, Data.ELS)})
		rows.append(ids)
	# Somewhere on the way there is always water, and always something that wants to fight.
	for need: Array in [["spring", 2, 3], ["guard", 1, 4]]:
		if not out.any(func(c: Dictionary) -> bool: return c.kind == need[0]): out[Rng.pick(g, rows[Rng.i(g, need[1], need[2])])].kind = need[0]
	rows.append([out.size()])
	out.append({"row": DEPTH, "x": 0.5, "kind": "heart", "to": [], "sign": "heart", "done": false, "el": el})
	for row in DEPTH:
		var next: Array = rows[row + 1]
		for i: int in rows[row]:
			for j: int in next: if absf(out[i].x - out[j].x) < 0.3 or next.size() == 1: out[i].to.append(j)
		for j: int in next:
			if not rows[row].any(func(i: int) -> bool: return out[i].to.has(j)): out[_near(out, rows[row], out[j].x)].to.append(j)
		for i: int in rows[row]: if out[i].to.is_empty(): out[i].to.append(_near(out, next, out[i].x))
	return out

static func _near(rooms: Array, ids: Array, x: float) -> int:
	return ids.reduce(func(a: int, b: int) -> int: return a if absf(rooms[a].x - x) <= absf(rooms[b].x - x) else b)

static func ways(g: Dictionary) -> Array:
	var r: Dictionary = g.realm
	if r.at >= 0: return r.rooms[r.at].to
	return range(r.rooms.size()).filter(func(i: int) -> bool: return r.rooms[i].row == 0)

static func here(g: Dictionary) -> Dictionary:
	return g.realm.rooms[g.realm.at] if g.realm.at >= 0 else {}

## The next chambers give themselves away by sound and smell. Good senses reach further, and farsight sees everything.
static func _look(g: Dictionary) -> void:
	var r: Dictionary = g.realm
	var who := party(g)
	var row: int = here(g).get("row", -1)
	var far := who.any(func(d: Dictionary) -> bool: return d.traits.has("farsight"))
	var sense: int = who.reduce(func(v: int, d: Dictionary) -> int: return maxi(v, Stats.edge(d, "sense")), 0)
	for c: Dictionary in r.rooms:
		if c.sign or c.row <= row: continue
		if c.row == row + 1 or far or c.row == row + 2 and Rng.chance(g, 0.25 + sense * 0.06):
			var lies: bool = r.el == "water" and Rng.chance(g, 0.33)
			c.sign = Rng.pick(g, KINDS.keys().filter(func(k: String) -> bool: return k not in ["heart", "bare", c.kind])) if lies else c.kind

## Air the way out costs from here.
static func way_out(g: Dictionary) -> int:
	return ceili((here(g).get("row", -1) + 1) / 2.0)

static func _spend(g: Dictionary, n: int) -> void:
	g.realm.air -= n
	for i in n: _rival(g)

# --- the others ---

## They go on while we do. Where they have been there is nothing left.
static func _rival(g: Dictionary) -> void:
	var r: Dictionary = g.realm
	var v: Dictionary = r.rival
	if v.state != "in": return
	r.steps += [0.6, 0.72, 0.82][g.hard]
	if r.steps < 1: return
	r.steps -= 1.0
	if v.at >= 0 and r.rooms[v.at].kind == "heart":
		# The keeper holds them up for a while.
		v.busy = v.get("busy", 0) + 1
		if v.busy < 2: return
		v.state = "gone"
		r.rooms[v.at].taken = true
		return
	var to: Array = r.rooms[v.at].to if v.at >= 0 else range(r.rooms.size()).filter(func(i: int) -> bool: return r.rooms[i].row == 0)
	v.at = Rng.pick(g, to)
	var c: Dictionary = r.rooms[v.at]
	if c.kind == "heart" or v.at == r.at: return
	c.done = true
	if c.kind in ["heap", "garden", "guard", "seal"]: c.kind = "bare"
	c.sign = c.kind

static func met(g: Dictionary) -> bool:
	return g.realm.rival.state == "in" and g.realm.rival.at == g.realm.at

static func _best(g: Dictionary, f: Callable) -> Dictionary:
	return party(g).reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if f.call(a) >= f.call(b) else b)

static func _mean(g: Dictionary, f: Callable) -> float:
	var who := party(g)
	return who.reduce(func(v: float, d: Dictionary) -> float: return v + f.call(d), 0.0) / maxi(1, who.size())

## How strong whatever stands in this chamber is, on the same scale as a party.
static func danger(g: Dictionary) -> int:
	var r: Dictionary = g.realm
	if r.foe == "rival": return maxi(1, roundi(r.rival.might * (0.95 if here(g).get("kind", "") == "heart" else 1.0)))
	return maxi(1, roundi(r.force * (0.85 if here(g).kind == "heart" else 0.42 + 0.07 * here(g).row) * [0.8, 1.0, 1.06][g.hard]))

static func forecast(g: Dictionary, foe: String) -> String:
	var was: String = g.realm.foe
	g.realm.foe = foe
	var d := danger(g)
	g.realm.foe = was
	var ours := roundi(Region.might(party(g)) * _mean(g, func(x: Dictionary) -> float: return 0.35 + 0.65 * x.hp / Person.max_hp(x)) * (1.25 if g.realm.allies else 1.0))
	var v := float(ours) / d
	return "Strength %d against our %d as we stand. %s" % [d, ours, "We are far stronger" if v > 1.5 else ("We have the edge" if v > 1.12 else ("An even fight" if v > 0.88 else ("They have the edge" if v > 0.65 else "Far too strong for us")))]

static func seal_odds(d: Dictionary, el: String) -> int:
	var own := Elements.strikes(d)
	return clampi(48 + (26 if Elements.beats(own, el) else (-16 if Elements.beats(el, own) else 0)) + Stats.edge(d, "sense") * 3 + int(d.skills.arts), 10, 95)

static func mirror_odds(d: Dictionary) -> int:
	return clampi(52 + Stats.edge(d, "will") * 5 - int(d.demon * 0.3), 10, 95)

static func slip_odds(g: Dictionary) -> int:
	return clampi(38 + roundi(_mean(g, func(d: Dictionary) -> float: return Stats.edge(d, "sense") * 3 + d.skills.step * 2.0)), 10, 85)

static func bluff_odds(g: Dictionary) -> int:
	var d := _best(g, func(x: Dictionary) -> float: return x.skills.talk + Stats.edge(x, "grace"))
	return clampi(34 + int(d.skills.talk * 2 + Stats.edge(d, "grace") * 3 + g.sects[g.realm.rival.sect].rel * 0.2), 8, 85)

## How likely someone is to be out before the gate closes, when the air is not enough.
static func dash_odds(g: Dictionary, d: Dictionary) -> int:
	return clampi(30 + int(45.0 * maxi(0, g.realm.air) / maxi(1, way_out(g))) + int(d.skills.step * 2) + Stats.edge(d, "luck") * 2, 15, 95)

# --- what can be done ---

## [key, label, what it does] for where they stand. The last one always leads out.
static func options(g: Dictionary) -> Array:
	var r: Dictionary = g.realm
	var c := here(g)
	var out := []
	var leader := func(k: String) -> Dictionary: return _best(g, func(d: Dictionary) -> float: return Stats.edge(d, k))
	match r.mode:
		"path":
			for i: int in ways(g):
				if r.air < 1: break
				var x: Dictionary = r.rooms[i]
				var side: String = "Ahead" if ways(g).size() == 1 else ("Left" if x.x < 0.4 else ("Right" if x.x > 0.6 else "Straight on"))
				out.append(["go%d" % i, "%s: %s" % [side, KINDS[x.sign][0].to_lower() if x.sign else "nobody can tell"], "1 air"])
			var b := scout(g)
			if b and r.get("scouted", -9) < c.get("row", -1) - 1 and r.air > way_out(g): out.append(["scout", "Send %s ahead" % Beasts.call_name(b), ("No air. " if b.form == "cloud" else "1 air. ") + "Shows the next two rows as they are" + ("" if b.form in ["cloud", "nose"] else ". One time in six it comes back hurt")])
			out.append(_leave_text(g))
		"meet":
			var s: Dictionary = g.sects[r.rival.sect]
			out.append(["fight", "Draw swords", forecast(g, "rival") + ". Whoever loses is out, and leaves half of what they found. Relations -10"])
			if s.rel >= 0 or s.ally: out.append(["join", "Walk on together", "Two of theirs fight beside us. At the heart they choose a gift too. Relations +8"])
			out.append(["bluff", "Tell them the ceiling is coming down", "%d%%: they turn back. Otherwise it comes to a fight" % bluff_odds(g)])
			out.append(["wait", "Let them go first", "2 air"])
		"gift":
			for k: String in r.gifts: out.append([k, GIFTS[k][0], _gift_text(g, k)])
		"room":
			match c.kind:
				"guard", "heart":
					out.append(["fight", "Fight it", forecast(g, "guard") + ". " + Elements.text(c.el)])
					if c.kind == "guard" and r.el != "earth": out.append(["slip", "Slip past", "%d%%: it sleeps on. Otherwise it wakes, and everyone starts the fight with 15%% less health" % slip_odds(g)])
					if c.kind == "guard":
						var who := _best(g, func(d: Dictionary) -> float: return d.skills.beast)
						out.append(["calm", "Let %s hold out a hand" % Lives.short(who), "%d%%: one of its young comes with us. Otherwise it wakes, and everyone starts the fight with 15%% less health" % Beasts.calm_odds(g, who, 12)])
					out.append(_leave_text(g))
				"seal":
					var who := party(g).duplicate()
					who.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return seal_odds(a, c.el) > seal_odds(b, c.el))
					for d: Dictionary in who.slice(0, 2): out.append(["seal%d" % d.id, "Let %s open it" % Lives.short(d), "%d%%: insight +15 and 4 spirit stones. Otherwise everyone loses 22%% health" % seal_odds(d, c.el)])
					out.append(["round", "Find another way round", "2 air"])
				"spring":
					out.append(["drink", "Drink", "Everyone recovers 35% health"])
					out.append(["breathe", "Sit until the breath is quiet", "3 more air"])
					out.append(["bathe", "Let %s bathe" % Lives.short(leader.call("bone")), "Bone +1, and Qi"])
				"text":
					out.append(["read", "Let %s read it" % Lives.short(leader.call("wit")), "Insight +%d for them, +%d for the others" % ([36, 15] if r.el == "earth" else [24, 10])])
					out.append(["copy", "Take a rubbing", "1 air. A manual to bring home"])
				"heap":
					out.append(["one", "Take one good thing", "Nothing stirs"])
					out.append(["all", "Empty the shelves", "Two things and 6 spirit stones. One time in two the ceiling objects: everyone loses 25% health"])
				"garden":
					out.append(["pick", "Pick what is ripe", "14 herbs, and a rare one"])
					var d := _best(g, func(x: Dictionary) -> float: return x.skills.farm)
					out.append(["root", "Let %s dig for the old root" % Lives.short(d), "1 air. %d%%: half a stage of Qi for whoever is furthest behind. Otherwise 4 herbs" % clampi(45 + int(d.skills.farm * 3), 45, 90)])
				"mirror":
					var d: Dictionary = leader.call("will")
					out.append(["look", "Let %s face it" % Lives.short(d), "%d%%: inner demon -30, Will +1. Otherwise inner demon +20" % mirror_odds(d)])
					out.append(["cover", "Cover it with a coat", "Everyone's mood +4"])
				"ghost":
					var d := _pupil(g)
					out.append(["learn", "Ask to be taught", "1 air. %s: %s +3" % [Lives.short(d), Stats.SKILLS[_craft(d)].name.to_lower()]])
					out.append(["promise", "Promise to burn incense for them", "Virtue +4, and a little luck for everyone"])
	return out

static func _gift_text(g: Dictionary, k: String) -> String:
	if k == "flame":
		var f: Dictionary = Furnace.FLAMES[g.realm.el]
		return GIFTS.flame[1] % [f.name, f.han, f.does]
	return GIFTS[k][1] % Lives.short(_pupil(g)) if "%s" in GIFTS[k][1] else GIFTS[k][1]

static func _leave_text(g: Dictionary) -> Array:
	var need := way_out(g)
	var short: bool = g.realm.air < need
	return ["out", "Leave the realm", "The gate is close by" if need == 0 else ("%d air. Everyone gets out" % need if not short else "%d air, and there are %d. Not everyone may get out: %s" % [need, maxi(0, g.realm.air), ", ".join(party(g).map(func(d: Dictionary) -> String: return "%s %d%%" % [Lives.short(d), dash_odds(g, d)]))])]

## Whom this realm would teach: the one whose root for its element is best.
static func _pupil(g: Dictionary) -> Dictionary:
	return _best(g, func(d: Dictionary) -> float: return d.roots[g.realm.el])

static func _craft(d: Dictionary) -> String:
	return Stats.BATTLE.reduce(func(a: String, b: String) -> String: return a if d.skills[a] >= d.skills[b] else b)

static func view(g: Dictionary) -> Dictionary:
	var r: Dictionary = g.realm
	var title: String = name_of(g)
	var text: String = r.said
	if r.mode == "meet":
		title = "The %s" % Sects.ALL[r.rival.sect].name
		text += " " + ("They stand before the heart, out of breath, and turn round." if here(g).kind == "heart" else "Lanterns ahead. They have seen ours as well.")
	elif r.mode == "gift":
		title = KINDS.heart[0]
		text += " The realm holds out both hands, and lets us take from one."
	elif r.mode == "room":
		title = KINDS[here(g).kind][0]
		text += " " + KINDS[here(g).kind][1]
		if here(g).kind == "seal": text += " It is %s %s." % [Data.EL_NAME[here(g).el].to_lower(), Elements.HAN[here(g).el]]
	return {"title": title, "text": text.strip_edges(), "options": options(g).map(func(o: Array) -> Array: return [o[1], o[2], true])}

# --- doing it ---

static func choose(g: Dictionary, i: int) -> void:
	var all := options(g)
	if i < 0 or i >= all.size(): return
	act(g, all[i][0])

static func act(g: Dictionary, k: String) -> void:
	if not inside(g) or fighting(g) or not options(g).any(func(o: Array) -> bool: return o[0] == k): return
	var r: Dictionary = g.realm
	var c := here(g)
	r.said = ""
	if k == "out": return _leave(g)
	if k == "scout": return _scout(g)
	if r.mode == "path": return _enter(g, int(k.trim_prefix("go")))
	if r.mode == "meet": return _meet(g, k)
	if r.mode == "gift": return _gift(g, k)
	if k == "fight": return _battle(g, "guard")
	var t := Region.trip(g, r.trip)
	var who := party(g)
	var all := who.duplicate()
	var hurt := func(part: float) -> void: for d: Dictionary in all: d.hp = maxf(3, d.hp - Person.max_hp(d) * part)
	var name := func(d: Dictionary) -> String: return Lives.short(d)
	match k:
		"slip":
			if not Rng.chance(g, slip_odds(g) / 100.0):
				hurt.call(0.15)
				return _battle(g, "guard")
			r.said = "One foot, then the other. It did not wake."
		"calm":
			var d := _best(g, func(x: Dictionary) -> float: return x.skills.beast)
			Person.learn(d, "beast", 1.0)
			if not Rng.chance(g, Beasts.calm_odds(g, d, 12) / 100.0):
				hurt.call(0.15)
				return _battle(g, "guard")
			var b := Beasts.make(g, Beasts.EL_KIND[c.el], 1)
			b.gift = maxi(1, b.gift)
			b.like = d.id
			b.trust = 40.0
			t.finds.append([d.id, b])
			r.said = "It breathed on %s's palm for a long time. Then something small climbed out from behind it and followed them." % name.call(d)
		"round":
			_spend(g, 2)
			r.said = "There was a way round, long, low and full of spiders."
		"drink":
			for d: Dictionary in who: d.hp = minf(Person.max_hp(d), d.hp + Person.max_hp(d) * 0.35)
			r.said = "It tastes of snow and of something green."
		"breathe":
			r.air += 3
			r.said = "They sat until nobody could hear anybody breathe."
		"bathe":
			var d := _best(g, func(x: Dictionary) -> float: return Stats.edge(x, "bone"))
			d.six.bone += 1
			Cultivation.gain(g, d, Cultivation.need(d) * 0.2)
			r.said = "%s came out of the water steaming, and one finger taller." % name.call(d)
		"read":
			var best := _best(g, func(x: Dictionary) -> float: return Stats.edge(x, "wit"))
			for d: Dictionary in who: d.insight = minf(100, d.insight + (24 if d == best else 10) * (1.5 if r.el == "earth" else 1.0))
			r.said = "%s read it aloud. By the end nobody was looking at the wall." % name.call(best)
		"copy":
			_spend(g, 1)
			var it := Items.manual(g, Arts.invent(g, "heart" if Rng.chance(g, 0.4) else "form", r.el, _tier(g, 0.0), ""))
			t.finds.append([_best(g, func(x: Dictionary) -> float: return x.skills.lore).id, it])
			r.said = "Ink, paper, patience: %s." % it.name
		"one": r.said = "Under a cloth: %s." % _found(g, t, 6.0)
		"all":
			var got := [_found(g, t, 0.0), _found(g, t, 0.0)]
			t.loot.spirit = t.loot.get("spirit", 0) + 6
			r.said = "%s and %s." % got
			if Rng.chance(g, 0.5):
				hurt.call(0.25)
				r.said += " Then the ceiling came down."
		"pick":
			t.loot.herbs = t.loot.get("herbs", 0) + 14
			var herb := Furnace.gather(g, 0.4)
			r.said = "Sleeves, hats and one boot full of herbs, and at the very back %s." % Furnace.SIMPLES[herb].name
		"root":
			_spend(g, 1)
			var d := _best(g, func(x: Dictionary) -> float: return x.skills.farm)
			if Rng.chance(g, clampi(45 + int(d.skills.farm * 3), 45, 90) / 100.0):
				var low := _best(g, func(x: Dictionary) -> float: return -x.stage * 10.0 - x.qi / Cultivation.need(x))
				Cultivation.gain(g, low, Cultivation.need(low) * 0.5)
				r.said = "It was shaped like an old man, and it complained. %s ate it before it could finish." % name.call(low)
			else:
				t.loot.herbs = t.loot.get("herbs", 0) + 4
				r.said = "The root ran away. It truly did."
		"look":
			var d := _best(g, func(x: Dictionary) -> float: return Stats.edge(x, "will"))
			if Rng.chance(g, mirror_odds(d) / 100.0):
				d.demon = maxf(0, d.demon - 30)
				d.six.will += 1
				r.said = "%s looked until the other one looked away." % name.call(d)
			else:
				d.demon = minf(100, d.demon + 20)
				r.said = "%s will not say who it was." % name.call(d)
		"cover":
			for d: Dictionary in who: Person.feel(g, d, "We did not look", 4, 3)
			r.said = "The coat moved once. They walked faster."
		"learn":
			_spend(g, 1)
			var d := _pupil(g)
			d.skills[_craft(d)] = minf(100, d.skills[_craft(d)] + 3)
			r.said = "The old one corrected %s's elbow with a hand that was not there." % name.call(d)
		"promise":
			g.virtue = minf(100, g.virtue + 4)
			for d: Dictionary in who: Stats.grow(d, "luck", 0.4)
			r.said = "Someone will have to buy incense. The stove was warm when they left."
		_:
			var d := Person.any(g, int(k.trim_prefix("seal")))
			if Rng.chance(g, seal_odds(d, c.el) / 100.0):
				d.insight = minf(100, d.insight + 15)
				t.loot.spirit = t.loot.get("spirit", 0) + 4
				r.said = "%s touched five lines in the right order, and the door remembered being open." % name.call(d)
			else:
				hurt.call(0.22)
				r.said = "The door opened after all, all at once and towards us."
	_cleared(g)

## A chamber is behind us. In the bamboo even wounds grow over.
static func _cleared(g: Dictionary) -> void:
	var r: Dictionary = g.realm
	here(g).done = true
	r.mode = "path"
	if r.el == "wood": for d: Dictionary in party(g): d.hp = minf(Person.max_hp(d), d.hp + Person.max_hp(d) * 0.08)
	_look(g)
	# They may have come in behind us.
	if met(g): r.mode = "meet"

## The beast that could go ahead of this party, or {}. A crane before all others.
static func scout(g: Dictionary) -> Dictionary:
	var all: Array = party(g).map(func(d: Dictionary) -> Dictionary: return Beasts.beside(g, d)).filter(func(b: Dictionary) -> bool: return not b.is_empty())
	for b: Dictionary in all: if b.form == "cloud": return b
	return all[0] if all else {}

static func _scout(g: Dictionary) -> void:
	var r: Dictionary = g.realm
	var b := scout(g)
	var row: int = here(g).get("row", -1)
	r.scouted = row
	for c: Dictionary in r.rooms: if c.row > row and c.row <= row + 2: c.sign = c.kind
	r.said = "%s ran ahead, and came back telling everything with its ears." % Beasts.call_name(b)
	if b.form not in ["cloud", "nose"] and Rng.chance(g, 0.17):
		b.hurt = g.time + 2 * Data.DAY
		r.said = "%s came back limping, but it came back, and it had seen what lies ahead." % Beasts.call_name(b)
	if b.form != "cloud": _spend(g, 1)
	if met(g): r.mode = "meet"

static func _enter(g: Dictionary, i: int) -> void:
	var r: Dictionary = g.realm
	r.at = i
	_spend(g, 1)
	var c := here(g)
	c.sign = c.kind
	if met(g):
		r.mode = "meet"
		return
	if c.get("taken", false):
		# Those who were quicker have left what they could not carry.
		r.said = "The %s was here first. The keeper lies on its side, and one shelf is not quite empty." % Sects.ALL[r.rival.sect].name
		var t := Region.trip(g, r.trip)
		_found(g, t, 10.0)
		c.kind = "bare"
		c.sign = "bare"
		return _cleared(g)
	if c.done or c.kind == "bare":
		r.said = KINDS.bare[1] if c.kind == "bare" else "The %s has been here, and left little to do." % Sects.ALL[r.rival.sect].name
		return _cleared(g)
	r.mode = "room"

static func _meet(g: Dictionary, k: String) -> void:
	var r: Dictionary = g.realm
	var id: String = r.rival.sect
	match k:
		"fight": return _battle(g, "rival")
		"join":
			r.allies = id
			r.rival.state = "with"
			Sects.change(g, id, 8, "We walked through %s together" % name_of(g))
			r.said = "They share their lamp oil. It turns out somebody's cousin knows somebody's cousin."
		"bluff":
			if not Rng.chance(g, bluff_odds(g) / 100.0): return _battle(g, "rival")
			r.rival.state = "gone"
			r.said = "They looked at the ceiling, thanked us, and went home."
		"wait":
			_spend(g, 2)
			if met(g): r.rival.state = "gone"
			r.said = "Their lanterns went round the corner, one after the other."
	_after_meeting(g)

static func _after_meeting(g: Dictionary) -> void:
	var c := here(g)
	if c.kind == "heart" and not c.get("taken", false) and not g.realm.allies:
		# They had already dealt with what sleeps here.
		g.realm.said += " The keeper of the heart was down before we came."
		return _offer(g)
	if c.get("taken", false):
		c.kind = "bare"
		c.sign = "bare"
		c.done = true
	if c.done or c.kind == "bare": return _cleared(g)
	g.realm.mode = "room"

# --- what is found ---

static func _tier(g: Dictionary, more: float) -> int:
	return clampi(floori((14 + g.time / Data.DAY * 0.5 + more + (24 if g.realm.el == "fire" else 0)) / 32.0 + Rng.between(g, -0.4, 0.9)), 0, 4)

static func _found(g: Dictionary, t: Dictionary, more: float) -> String:
	var slot: String = Rng.pick(g, ["weapon", "armor", "charm", "manual", "beast"])
	var tier := _tier(g, more)
	var it := Items.manual(g, Arts.invent(g, "form", g.realm.el, tier, "")) if slot == "manual" else Items.make(g, slot, Rng.pick(g, Data.GEAR[slot].keys()), tier, "", -1, g.realm.el if slot in ["weapon", "armor"] else "")
	t.finds.append([Rng.pick(g, t.party).id, it])
	Zodiac.on_road(g, 12, t)
	return "%s (%s)" % [it.name, Items.tier_text(it)]

static func _offer(g: Dictionary) -> void:
	var r: Dictionary = g.realm
	var all: Array = GIFTS.keys().filter(func(k: String) -> bool: return (k != "seed" or g.seeds < 3) and (k != "flame" or not g.flames.has(r.el)))
	while all.size() > (4 if r.el == "water" else 3): all.erase(Rng.pick(g, all))
	if r.allies:
		var theirs: String = Rng.pick(g, all)
		all.erase(theirs)
		r.said += " Our friends of the %s choose first, and choose %s." % [Sects.ALL[r.allies].name, {"treasure": "the treasure", "art": "the scripture", "pool": "the pool", "seed": "the seed", "flame": "the fire"}[theirs]]
	r.gifts = all
	r.mode = "gift"

static func _gift(g: Dictionary, k: String) -> void:
	var r: Dictionary = g.realm
	var t := Region.trip(g, r.trip)
	match k:
		"treasure":
			var slot: String = Rng.pick(g, ["weapon", "armor", "charm"])
			var it := Items.make(g, slot, Rng.pick(g, Data.GEAR[slot].keys()), _tier(g, 38.0), "", 3, r.el if slot != "charm" else "")
			t.finds.append([_best(g, func(d: Dictionary) -> float: return Person.might(d)).id, it])
			r.said = "%s (%s) weighs less than it should." % [it.name, Items.tier_text(it)]
		"art":
			var id := Arts.invent(g, "heart" if Rng.chance(g, 0.5) else "form", r.el, _tier(g, 38.0), "", "", 3)
			Arts.shelve(g, id)
			r.said = "%s. They took turns learning it by heart, in case the paper would not come along." % g.arts[id].name
			Sim.say(g, "%s from %s stands on our shelves." % [g.arts[id].name, name_of(g)], "good")
		"pool":
			var d := _pupil(g)
			for x: String in ["bone", "will"]: d.six[x] += 1
			d.qi = maxf(d.qi, Cultivation.need(d) * 0.98)
			Cultivation.gain(g, d, Cultivation.need(d) * 0.05)
			d.hp = Person.max_hp(d)
			r.said = "%s went under, and the pool went dark. They came up on the other side of something." % Lives.short(d)
		"flame":
			Furnace.catch_flame(g, r.el)
			r.said = "It fitted into a lantern, in the end, once it had looked everyone in the eye."
		"seed":
			g.seeds += 1
			r.said = "It is the size of a plum stone, and there is weather inside."
	r.won = true
	Charts.hook(g, "realm")
	if t: t.pages = t.get("pages", 0) + 2
	g.fame += 6
	here(g).done = true
	r.mode = "path"
	Sim.say(g, "%s reached the heart of %s." % [Region.names(t.party), name_of(g)], "good")

# --- fights ---

const SIDE := 27

## A round floor somewhere under or between. What lies around it follows the element.
static func ground(g: Dictionary, el: String) -> Dictionary:
	var n := FastNoiseLite.new()
	n.seed = Rng.i(g, 0, 99999)
	n.frequency = 0.13
	var terrain := PackedByteArray()
	var vein := PackedFloat32Array()
	var mid := Vector2(13, 13)
	var out := {"w": SIDE, "h": SIDE, "terrain": terrain, "vein": vein, "nodes": [], "rooms": [], "floors": {}, "walls": {}, "decor": [], "flags": [], "wonders": [], "post": Vector2i(-99, -99), "guests": [], "children": []}
	for y in SIDE:
		for x in SIDE:
			var far := Vector2(x, y).distance_to(mid) + n.get_noise_2d(x * 2, y * 2) * 2.5
			terrain.append(World.GRASS if far < 10.5 and x > 0 and y > 0 and x < SIDE - 1 and y < SIDE - 1 else (World.WATER if el == "water" or el == "fire" and far > 13 else World.ROCK))
			vein.append(clampf(1.1 - far / 10.0, 0, 1))
			if far >= 8.4 and far < 10.2 and el == "wood" and (x + y * 3) % 2: out.nodes.append({"id": -1 - out.nodes.size(), "kind": "tree", "x": x, "y": y, "regrow": 0})
			elif far < 4.6: out.floors[Vector2i(x, y)] = "carpet" if far < 2 else "slate"
	out.terrain = terrain
	out.vein = vein
	for i in 6:
		var p := Vector2i((mid + Vector2.from_angle(i * TAU / 6 + 0.5) * 7).round())
		if terrain[p.y * SIDE + p.x] == World.GRASS: out.decor.append({"kind": War.SIGN[el] if el != "metal" else "lantern" if Data.DECOR.has("lantern") else "pagoda", "x": p.x, "y": p.y})
	return out

static func _battle(g: Dictionary, foe: String) -> void:
	var r: Dictionary = g.realm
	var t := Region.trip(g, r.trip)
	var who: Array = t.party
	var sect: String = r.rival.sect if foe == "rival" else ""
	r.foe = foe
	var much := danger(g)
	t.party = []
	g.event = {}
	var keep := War.aside(g, who, ground(g, r.el), sect, {"trip": t.id, "way": "realm", "realm": true})
	g.battle.foe = {}
	keep.stand = Vector2(13, 18)
	keep.camp = Vector2(13, 20)
	for i in who.size():
		var d: Dictionary = who[i]
		d.merge({"pos": Vector2(11.5 + i, 19), "task": {}, "cool": 0, "downed": false}, true)
		if r.el == "metal": d.tiger = true
	Battle.begin(g)
	Combat._brace(g)
	_stand(g, much, sect)
	if r.allies and foe == "guard": for i in 2: _friend(g, r.allies, Vector2(11 + i * 4, 20))
	Sim.say(g, "The %s will not let us pass." % Sects.ALL[sect].name if sect else "%s wakes." % g.enemies[0].name, "bad")

static func _friend(g: Dictionary, id: String, at: Vector2) -> void:
	g.guests.append({"id": g.next_id, "person": Guests.stranger(g, id), "title": Sects.ALL[id].fighter, "pos": at, "path": [], "stage": "fight", "event": {}, "cool": 0, "power": 6 + g.sects[id].power * 0.08, "el": Sects.ALL[id].el})
	g.next_id += 1

## Who stands there. All of them together are worth `much`, measured in blows given and taken against what we could give and take.
## What our people here are worth in a fight, counted in ordinary enemies of the strength `f`.
static func worth(g: Dictionary, f: Array) -> float:
	var hit := 0.0
	var hp := 0.0
	for d: Dictionary in g.disciples:
		hit += Person.attack(d) * 1.2 * Arts.worth(g, d) * (1.0 + Stats.crit(d) / 100.0 * (Stats.CRIT - 1.0)) + Beasts.might(Beasts.beside(g, d)) * 0.5
		hp += Person.max_hp(d) / (1.0 - Person.armor(d)) / (1.0 - minf(0.5, Stats.dodge(d) / 100.0))
	return sqrt(hit * hp / (f[0] * f[1]))

static func _stand(g: Dictionary, much: int, sect: String) -> void:
	var f := Combat.strength(g)
	var all: float = worth(g, f) * much / maxf(1, Region.might(g.disciples)) * weight[g.hard] * (CREW if sect else 1.0)
	var r: Dictionary = g.realm
	var c := here(g)
	var add := func(kind: String, life: float, blow: float, at: Vector2) -> Dictionary:
		if r.el == "wood" and not sect: life *= 1.12
		if r.el == "metal": blow *= 1.2
		var e := {"id": g.next_id, "kind": kind, "el": Sects.ALL[sect].el if sect else c.el, "pos": at, "hp": life * f[0], "max_hp": life * f[0], "atk": blow * f[1], "human": sect != "", "path": [], "cool": 0, "aim": "people", "loot": {}, "item": {}}
		g.next_id += 1
		g.enemies.append(e)
		return e
	if sect:
		var n := clampi(roundi(all), 4, 6)
		for i in n: add.call(Sects.ALL[sect].fighter, all / n, all / n, Vector2(11 + i % 3 * 2, 7 + i / 3))
		Combat._head(g, Vector2i(13, 7), n)
		Relics.arm(g)
		Battle.captain(g)
		return
	# One that has slept too long, and those that sleep beside it.
	var heart: bool = c.kind == "heart"
	var big: Dictionary = add.call(BODY[c.el], all * 0.56, all * 0.5, Vector2(13, 7))
	big.merge({"name": KEEPER[c.el] if heart else "Guardian", "size": 1.9 if heart else 1.55, "breath": g.time + 50})
	for i in (3 if heart else 2): add.call(BODY[c.el], all * (0.15 if heart else 0.22), all * (0.17 if heart else 0.25), Vector2(10 + i * 3, 8))

## A great one draws breath where everyone can see it, and lets it out over whoever has not stepped back.
static func tick(g: Dictionary) -> void:
	if not fighting(g): return
	for e: Dictionary in g.enemies:
		if not e.has("breath") or g.time < e.breath: continue
		var near: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed and d.pos.distance_to(e.pos) < 3.2)
		if not e.get("drawing", false):
			if near.is_empty(): continue
			e.drawing = true
			e.breath = g.time + 22
			g.fx.append({"pos": e.pos, "text": "draws breath", "kind": "hurt"})
			return
		e.drawing = false
		e.breath = g.time + [120, 90, 75][g.hard]
		g.fx.append({"pos": e.pos, "kind": "art", "text": "breath", "el": e.el, "power": "sweep"})
		for d: Dictionary in near: Combat._hurt(g, d, e.atk * 1.9, e.el)
		return

static func drawing(g: Dictionary) -> bool:
	return fighting(g) and g.enemies.any(func(e: Dictionary) -> bool: return e.get("drawing", false))

## The fight is over, one way or the other, and the lamps are lit again.
static func fought(g: Dictionary, won: bool, _why: String) -> void:
	var r: Dictionary = g.realm
	Combat._over(g)
	Battle.over(g, won)
	g.battle.unseen = false
	var who := War.restore(g)
	var t := Region.trip(g, r.trip)
	t.party = who
	if who.is_empty():
		t.well = false
		return _gone(g, t)
	var id: String = r.rival.sect
	g.event = {"id": "realm"}
	if not won:
		if r.foe == "rival": Sects.change(g, id, 4, "They beat us in %s" % name_of(g))
		return _thrown(g, t)
	var down: Array = who.filter(func(d: Dictionary) -> bool: return d.downed)
	for d: Dictionary in down:
		d.downed = false
		d.hp = maxf(d.hp, Person.max_hp(d) * 0.15)
	for d: Dictionary in who:
		Mind.remember(g, d, "battle", "We fought side by side in %s" % name_of(g), 6)
		for o: Dictionary in who: if o.id > d.id: Person.change_bond(g, d, o, 5)
	r.said = "%s had to be carried the last few steps. " % Region.names(down) if down else ""
	if r.foe == "rival":
		r.rival.state = "gone"
		Sects.change(g, id, -10, "Swords in %s" % name_of(g))
		r.said += "They went, and left what they had found: %s." % _found(g, t, 6.0)
		return _after_meeting(g)
	if here(g).kind == "heart":
		r.said += "%s lies down, and does not mind." % KEEPER[here(g).el]
		return _offer(g)
	r.said += "Where it slept: %s." % _found(g, t, 12.0)
	Furnace.add_core(g, here(g).el)
	r.said += " Its core is still warm."
	if Rng.chance(g, 0.3):
		t.egg = here(g).el
		r.said += " So is the egg it was lying on."
	_cleared(g)

# --- out again ---

static func _leave(g: Dictionary) -> void:
	var r: Dictionary = g.realm
	var t := Region.trip(g, r.trip)
	if r.air < way_out(g): _strand(g, t, t.party.filter(func(d: Dictionary) -> bool: return not Rng.chance(g, dash_odds(g, d) / 100.0)))
	_gone(g, t)

## Beaten: the realm puts them outside, without half of what they carried. Those who were down may not be found in time.
static func _thrown(g: Dictionary, t: Dictionary) -> void:
	t.well = false
	t.finds = t.finds.slice(0, t.finds.size() / 2)
	for k: String in t.loot: t.loot[k] = t.loot[k] / 2
	_strand(g, t, t.party.filter(func(d: Dictionary) -> bool: return d.downed and Rng.chance(g, [0.1, 0.3, 0.45][g.hard])))
	for d: Dictionary in t.party:
		d.downed = false
		d.hp = maxf(d.hp, Person.max_hp(d) * 0.15)
	Sim.say(g, "%s was too much for them." % name_of(g), "bad")
	_gone(g, t)

static func _strand(g: Dictionary, t: Dictionary, held: Array) -> void:
	if held.is_empty(): return
	for d: Dictionary in held:
		t.party.erase(d)
		d.downed = false
		d.hp = Person.max_hp(d) * 0.5
	g.region.trips.append({"id": g.next_id, "party": held, "site": t.site, "stage": "kept", "start": g.time, "at": g.time, "loot": {}, "finds": [], "road": false, "aim": "realm", "own": false, "well": true, "cargo": {}, "taking": 0.0, "el": g.realm.el})
	g.next_id += 1
	Sim.say(g, "The gate closed behind the others. %s %s still inside, and will be until the next one opens." % [Region.names(held), "is" if held.size() == 1 else "are"], "bad")

static func _gone(g: Dictionary, t: Dictionary) -> void:
	g.event = {}
	g.realm.state = "done"
	if t.party.is_empty():
		g.region.trips.erase(t)
		return
	# What the missing carried is carried by someone else.
	for f: Array in t.finds: if not t.party.any(func(d: Dictionary) -> bool: return d.id == f[0]): f[0] = t.party[0].id
	for d: Dictionary in t.party:
		Titles.did(d, "realm")
		Mind.remember(g, d, "journey", "What we saw in %s" % name_of(g), 7 if t.well else -4)
	Sim.say(g, "%s came out of %s%s." % [Region.names(t.party), name_of(g), " with %d things in a sack" % t.finds.size() if t.finds.size() > 1 else (" with %s" % t.finds[0][1].name if t.finds else "")], "good" if t.well else "bad")
	War._turn_back(g, t)

## Those who stayed behind walk out of the next gate. For them it was longer.
static func _released(g: Dictionary) -> void:
	for t: Dictionary in g.region.trips:
		if t.stage != "kept": continue
		for d: Dictionary in t.party:
			var years := Rng.i(g, 3, 8)
			d.born -= years * Data.YEAR
			for x: String in ["will", "sense"]: d.six[x] += 1
			d.insight = minf(100, d.insight + 30)
			d.hp = Person.max_hp(d)
			Cultivation.gain(g, d, Cultivation.need(d))
			Mind.remember(g, d, "home", "%d years behind a closed gate" % years, -6)
			Sim.say(g, "%s walked out of the gate. For us it was days; for them it was %d years, and they did not waste them." % [d.name, years], "good", d.id)
		t.site = g.realm.site
		War._turn_back(g, t)

# --- for those who play without looking ---

## What a careful leader would do. Used by the bot and by nobody else.
static func sensible(g: Dictionary) -> int:
	var all := options(g)
	var keys := all.map(func(o: Array) -> String: return o[0])
	var r: Dictionary = g.realm
	var fit := _mean(g, func(d: Dictionary) -> float: return d.hp / Person.max_hp(d))
	var at := func(k: String) -> int: return keys.find(k)
	var even := func(foe: String) -> bool:
		r.foe = foe
		return Region.might(party(g)) * (0.35 + 0.65 * fit) > danger(g) * 0.95
	match r.mode:
		"path":
			if r.get("won", false) or r.air - 1 < ceili((here(g).get("row", -1) + 2) / 2.0) or fit < 0.35: return keys.size() - 1
			var best := keys.size() - 1
			var top := -1.0
			if keys.has("scout") and r.air > ceili((here(g).get("row", -1) + 2) / 2.0) + 2: return at.call("scout")
			for i in keys.size() - 1:
				if not keys[i].begins_with("go"): continue
				var c: Dictionary = r.rooms[int(keys[i].trim_prefix("go"))]
				var v: float = {"heap": 5.0, "spring": 3.0 + (1 - fit) * 6, "garden": 3.0, "ghost": 3.5, "text": 3.0, "mirror": 2.0, "seal": 2.0, "guard": 4.0 * fit, "heart": 9.0, "bare": 1.0, "": 2.5}[c.sign]
				if v > top:
					top = v
					best = i
			return best
		"meet": return at.call("join") if keys.has("join") else (at.call("fight") if even.call("rival") else at.call("wait"))
		"gift": return 0
	for k: String in ["drink" if fit < 0.7 else "breathe", "read", "one", "pick", "look", "promise"]: if keys.has(k): return at.call(k)
	if keys.has("fight"): return at.call("fight") if even.call("guard") else (at.call("slip") if keys.has("slip") else keys.size() - 1)
	return 0
