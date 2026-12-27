class_name War
## Open war with another sect: the reasons, the march, the battle on their mountain, and what is asked for afterwards.
## While that battle lasts the ground, the people and the clock of home are set aside in `g.away`, so that everything
## that knows how to fight in the valley knows how to fight there. When it is over they are put back untouched.

const PARTY := 6
const LAST := 420  ## how long a party can stand before a gate, in steps
const SHARE := 0.6  ## of a sect's strength, how much is at home when somebody knocks
const CALLED := [0.22, 0.33, 0.36]  ## and how many old friends they call in when somebody as strong as us is on the road
const TRUCE := 12  ## days of peace after a war
const EVEN := [1.4, 0.86, 0.82]  ## how a fight between equals leans towards us, by difficulty
static var weight := [1.1, 1.9, 1.7]  ## people who defend their own gate in a crowd get in each other's way, so there are more of them. Measured on real sects
const WAYS := {
	"gate": ["Up the main stair", "By day, under their ward towers, and those in the yard come quickly. A gate won like this is worth 5 fame more.", "the main stair"],
	"night": ["Over the wall at night", "Many of them sleep, and the towers see badly. Everyone arrives tired, and virtue suffers.", "the walls at night"],
	"path": ["Up the goat path", "Straight to their captain, away from the towers. The climb costs a sixth of everyone's health.", "the goat path"],
}
const LEAN := {"iron": "gate", "reed": "path", "cinder": "night", "moss": "gate", "kite": "path", "veil": "night"}
## What belongs to a place rather than to the sect: set aside during the battle, and put back afterwards.
const HOME := ["w", "h", "terrain", "vein", "nodes", "rooms", "floors", "walls", "decor", "flags", "wonders", "post", "disciples", "guests", "children", "enemies", "band", "raiding", "raid_kind", "raid_sect", "raid_ends", "plan", "array", "foretold", "time"]
const SIZE := 52
const CAMP := Vector2(26, 43)
const MAT := {"wood": "timber", "fire": "brick", "earth": "stone", "metal": "bronze", "water": "jade"}
const SIGN := {"wood": "blossom", "fire": "brazier", "earth": "lion", "metal": "pagoda", "water": "basin"}

## Is there a battle on somebody else's mountain right now?
static func on(g: Dictionary) -> bool:
	return not g.get("away", {}).is_empty()

static func foe(g: Dictionary) -> String:
	return g.feud.get("sect", "")

static func bowed(g: Dictionary, id: String) -> bool:
	return g.sects[id].get("bow", 0) > 0

## Those who will not raise a hand against us for now: they bow to us, or a peace has just been made.
static func quiet(g: Dictionary, id: String) -> bool:
	return bowed(g, id) or g.sects[id].get("truce", 0) > g.time or Concord.still(g, id)

# --- before ---

## Why nobody would blame us for this war, or "".
static func cause(g: Dictionary, id: String) -> String:
	if foe(g) == id and g.feud.by == "them": return "They declared this war"
	if g.region.trips.any(func(t: Dictionary) -> bool: return t.get("captive", "") == id): return "They hold our people"
	if g.region.sites.any(func(s: Dictionary) -> bool: return s.owner == "us" and s.threat.get("sect", "") == id): return "They are marching on our land"
	if g.time - g.sects[id].get("struck", -99999) < 20 * Data.DAY: return "They attacked us not long ago"
	return ""

## What stands in the way of a war with them at all, or "".
static func barred(g: Dictionary, id: String) -> String:
	if g.goal < 6: return "We are too few to think of war"
	if g.sects[id].ally: return "We are sworn allies"
	if bowed(g, id): return "They have bowed to us"
	if Envoys.hostage(g, id): return "One of theirs lives in our house"
	if Concord.still(g, id): return "The truce of the assembly holds for %d more days" % Concord.days(g, g.concord.truce)
	if quiet(g, id): return "We made peace. It holds for %d days" % ceili((g.sects[id].truce - g.time) / float(Data.DAY))
	if foe(g) not in ["", id]: return "One war at a time. We are fighting the %s" % Sects.ALL[foe(g)].name
	return ""

static func cost(n: int) -> Dictionary:
	return {"rice": 4 * n, "spirit": 1 + n}

static func party(g: Dictionary, ids: Array) -> Array:
	return ids.map(func(id: int) -> Dictionary: return Person.find(g, id)).filter(func(d: Dictionary) -> bool: return not d.is_empty())

static func problem(g: Dictionary, ids: Array, id: String) -> String:
	var no := barred(g, id)
	if no: return no
	if g.enemies or on(g): return "There is fighting already"
	if marching(g): return "Our people are already marching"
	if ids.size() < 3: return "Choose at least three"
	if ids.size() > PARTY: return "%d at most" % PARTY
	if ids.size() >= g.disciples.size(): return "Someone must stay home"
	if g.trib and ids.has(g.trib.who): return "They are standing under the storm"
	for x: int in ids:
		var d := Person.find(g, x)
		if d.is_empty() or Region.can_go(d): return "Someone is not fit to march"
	if not Sim.can_afford(g, cost(ids.size())): return "Needs %s" % Sim.cost_text(cost(ids.size()))
	return ""

## What they can put in our way, on the same scale as the strength of a party.
static func defence(g: Dictionary, id: String) -> int:
	return maxi(1, roundi(g.sects[id].power * SHARE + Sects.my_power(g) * CALLED[g.hard]))

static func balance(g: Dictionary, who: Array, id: String) -> float:
	return clampf(EVEN[g.hard] * Region.might(who) / defence(g, id), 0.35, 3.0)

static func forecast(g: Dictionary, who: Array, id: String) -> String:
	var v := balance(g, who, id)
	return "We are far stronger" if v > 1.45 else ("We have the edge" if v > 1.05 else ("An even fight" if v > 0.72 else ("They have the edge" if v > 0.5 else "They are far too strong for this party")))

## Who comes with us: sworn friends, those who bowed, and whoever is at war with them and does not dislike us.
static func friends(g: Dictionary, id: String) -> Array:
	return g.sects.keys().filter(func(o: String) -> bool:
		if o == id: return false
		var w := Sects.at_war(g, id)
		return g.sects[o].ally or bowed(g, o) or not w.is_empty() and Sects.other(w, id) == o and g.sects[o].rel >= 0)

static func declare(g: Dictionary, id: String, by := "us") -> bool:
	if barred(g, id) or foe(g): return false
	var why := cause(g, id)
	g.feud = {"sect": id, "by": by, "since": g.time, "until": g.time + 25 * Data.DAY, "score": 0, "ask": "", "just": why != "" or by == "them"}
	var st: Dictionary = g.sects[id]
	st.pact = false
	if by == "us":
		Sects.change(g, id, -20, "We declared war")
		Sim.say(g, "We are at war with the %s%s." % [Sects.ALL[id].name, ". " + why if why else ", and the others ask themselves who is next"], "bad")
		if why: return true
		g.virtue = maxf(-100, g.virtue - 5)
		Concord.blame(g, 25, "We started a war without a reason")
		for o: String in g.sects: if o != id and Sects.tie(g, o, id) > -30: Sects.change(g, o, -7, "We started a war with the %s" % Sects.ALL[id].name)
	else:
		Sects.change(g, id, -12, "They declared war")
		Sim.say(g, "The %s has declared war on us." % Sects.ALL[id].name, "bad")
		g.feud.ask = "called"
	return true

static func march(g: Dictionary, ids: Array, id: String) -> bool:
	if problem(g, ids, id): return false
	if foe(g) != id: declare(g, id)
	Sim.pay(g, cost(ids.size()))
	var who := party(g, ids)
	var strong := Region.might(who)
	var all := strong
	for d: Dictionary in g.disciples: if not ids.has(d.id): all += Person.might(d)
	for d: Dictionary in who:
		d.task = {}
		d.roamed = g.time
		g.disciples.erase(d)
		Lives.kept(g, d, "journey")
	var s := seat(g, id)
	g.region.trips.append({"id": g.next_id, "party": who, "site": s.id, "stage": "out", "start": g.time, "at": g.time + Region.road(s, who, g) * Data.HOUR, "loot": {}, "finds": [], "road": false, "aim": "war", "own": false, "well": true, "cargo": {}, "taking": 0.0, "foe": id})
	g.next_id += 1
	Sim.say(g, "%s march on the %s under our banner." % [Region.names(who), Sects.ALL[id].name], "info")
	_talked(g, id, strong / all)
	return true

## An army on the road is hard to hide. Somebody may come to see what it left behind.
static func _talked(g: Dictionary, id: String, gone: float) -> void:
	if gone < 0.4 or g.raid_warned or g.next_raid - g.time < 2 * Data.DAY or not Rng.chance(g, [0.0, 0.22, 0.35][g.hard]): return
	var near: Array = g.sects.keys().filter(func(o: String) -> bool: return o != id and g.sects[o].rel < 0 and not bowed(g, o))
	if near.is_empty(): return
	g.raid_sect = Rng.pick(g, near)
	g.raid_kind = "rival"
	g.next_raid = g.time + int(1.3 * Data.DAY)
	Sim.say(g, "Everyone saw our best leave by the pass. So did the %s." % Sects.ALL[g.raid_sect].name, "bad")

static func seat(g: Dictionary, id: String) -> Dictionary:
	return g.region.sites.filter(func(s: Dictionary) -> bool: return s.sect == id)[0]

# --- at the foot of the mountain ---

## They watch one way up more closely than the others: the one they lean to, or the one we came by before.
static func arrive(g: Dictionary, t: Dictionary) -> void:
	if foe(g) != t.foe:
		Sim.say(g, "%s reached the mountain and found no war there any more." % Region.names(t.party), "info")
		_turn_back(g, t)
		return
	t.stage = "camp"
	var st: Dictionary = g.sects[t.foe]
	var weight := {}
	for k: String in WAYS: weight[k] = 1.0 + (0.8 if LEAN.get(t.foe, "gate") == k else 0.0) + st.get("came", {}).get(k, 0.0) * [0.3, 1.2, 2.0][g.hard]
	var roll := Rng.between(g, 0, weight.values().reduce(func(a: float, b: float) -> float: return a + b, 0.0))
	t.watch = "gate"
	for k: String in WAYS:
		roll -= weight[k]
		if roll <= 0:
			t.watch = k
			break
	t.sure = Battle.certainty(g)
	t.said = t.watch if Rng.chance(g, t.sure / 100.0) else Rng.pick(g, WAYS.keys().filter(func(k: String) -> bool: return k != t.watch))
	# Their formation is settled as before any raid, without touching what the valley is getting ready for.
	var keep := [g.raid_kind, g.raid_sect, g.battle.foe]
	g.raid_kind = "rival"
	g.raid_sect = t.foe
	Battle.prepare(g)
	t.line = g.battle.foe
	g.raid_kind = keep[0]
	g.raid_sect = keep[1]
	g.battle.foe = keep[2]
	g.feud.ask = "foot"

static func camped(g: Dictionary) -> Dictionary:
	for t: Dictionary in g.region.trips: if t.aim == "war" and t.stage == "camp": return t
	return {}

## Is a party of ours on its way to a battle, or in one? Those held in a cellar are not.
static func marching(g: Dictionary) -> bool:
	return on(g) or g.region.trips.any(func(t: Dictionary) -> bool: return t.aim == "war" and t.stage in ["out", "camp"])

static func _turn_back(g: Dictionary, t: Dictionary) -> void:
	t.stage = "back"
	t.start = g.time
	t.at = g.time + Region.road(Region.site(g, t.site), t.party, g) * Data.HOUR

# --- questions put to the master ---

static func hourly(g: Dictionary) -> void:
	if not g.feud or g.feud.ask == "" or g.event or g.trib or g.bout or g.enemies or on(g): return
	g.event = {"id": "war", "tale": g.feud.ask, "sect": g.feud.sect}

## [key, label, what it does] for the question on the table.
static func options(g: Dictionary) -> Array:
	var id: String = g.event.sect
	var name: String = Sects.ALL[id].name
	var st: Dictionary = g.sects[id]
	var out := []
	match g.event.tale:
		"called":
			out.append(["fight", "Let them come", "The war is on for up to 25 days. They will attack more often, and we may march on them without blame"])
			if g.stock.spirit >= 10: out.append(["sorry", "Send ten spirit stones and an apology", "No war. Relations +15, everyone's mood -6"])
		"foot":
			for k: String in WAYS: out.append([k, WAYS[k][0], WAYS[k][1]])
			out.append(["home", "Turn back", "Nobody bleeds today. The war goes on"])
		"demand":
			var price := _price(g)
			if g.stock.spirit >= price: out.append(["pay", "Pay %d spirit stones" % price, "The war ends. Everyone's mood -10, relations +10"])
			out.append(["refuse", "Send the envoy home", "The war goes on, and they come again sooner. Everyone's mood +6"])
		"terms":
			var goods := tribute(g, id)
			out.append(["tribute", "Tribute", "%s. They hold a grudge" % Sim.cost_text(goods)])
			var relic := treasure(g, id)
			if relic: out.append(["relic", "%s, and nothing else" % Relics.name_of(g, relic), "The one thing they will never forgive. Relations -20"])
			elif Region.held(g, id): out.append(["land", "Their land at %s" % Region.held(g, id)[0].name, "It is ours from today. Relations -10"])
			if g.feud.get("won", false):
				if st.power < Sects.my_power(g) * 0.7: out.append(["bow", "They bow to us", "3 spirit stones every four days and two fighters when we need them, for as long as we are clearly stronger. The others like us less"])
				if st.power < 45: out.append(["end", "Put out their lamps", "The %s ends today. Fame +8, virtue -15, and every other sect remembers it" % name])
			out.append(["mercy", "Leave them their mountain", "Their grudge is forgotten, relations +30, virtue +8%s" % (", and they teach us a formation" if _new_form(g, id) else "")])
	return out

static func view(g: Dictionary) -> Dictionary:
	var id: String = g.event.sect
	var name: String = Sects.ALL[id].name
	var chief: String = Sects.ALL[id].leader
	var title := ""
	var text := ""
	match g.event.tale:
		"called":
			title = "A letter with a black seal"
			text = "%s of the %s writes in their own hand. There are eleven complaints, two of them true, and at the end one word: war." % [chief, name]
		"foot":
			var t := camped(g)
			title = "At the foot of their mountain"
			text = "%s lie in the grass below the %s. %s The scouts say they are watching %s most closely%s." % [Region.names(t.party), name, forecast(g, t.party, id) + ".", WAYS[t.said][2], "" if t.sure >= 100 else ", and are %d%% sure of it" % t.sure]
			if t.line: text += "\nIn the yard they drill the %s %s." % [Battle.FORMS[t.line.said].name, Battle.FORMS[t.line.said].han]
			if g.sects[id].get("came", {}): text += "\nThey have not forgotten how we came the last time."
		"demand":
			title = "They think they have won"
			text = "An envoy of the %s sits down without being asked and reads out what this war has cost them. They would like us to pay for it." % name
		"terms":
			title = "The %s asks for terms" % name
			text = ("%s stands in the broken gate with both hands empty, and waits to hear what we want." if g.feud.get("won", false) else "%s has lost enough people in our valley. An envoy asks what it would take to stop.") % chief
	return {"title": title, "text": text, "options": options(g).map(func(o: Array) -> Array: return [o[1], o[2], true])}

static func choose(g: Dictionary, i: int) -> void:
	var all := options(g)
	if i < 0 or i >= all.size(): return
	var id: String = g.event.sect
	var tale: String = g.event.tale
	var pick: String = all[i][0]
	g.event = {}
	g.feud.ask = ""
	var mood := func(text: String, v: int) -> void: for d: Dictionary in g.disciples: Person.feel(g, d, text, v, 4)
	match tale:
		"called":
			if pick == "fight":
				mood.call("We do not run from the %s" % Sects.ALL[id].name, 4)
				return
			g.stock.spirit -= 10
			mood.call("We apologised for nothing", -6)
			Sects.change(g, id, 15, "Our apology")
			_peace(g)
		"foot":
			var t := camped(g)
			if pick == "home": _turn_back(g, t)
			else: begin(g, t, pick)
		"demand":
			if pick == "pay":
				g.stock.spirit -= _price(g)
				mood.call("We paid them to stop", -10)
				Sects.change(g, id, 10, "We paid for peace")
				g.sects[id].wealth += 15
				_peace(g)
				return
			mood.call("We sent their envoy home", 6)
			g.feud.score = -1
			if not g.raid_warned: g.next_raid = maxi(g.time + int(1.5 * Data.DAY), g.next_raid - 2 * Data.DAY)
		"terms": _terms(g, id, pick)

static func _price(g: Dictionary) -> int:
	return 10 + int(g.time / Data.DAY / 10)

static func tribute(g: Dictionary, id: String) -> Dictionary:
	var st: Dictionary = g.sects[id]
	var out := {"spirit": 8 + int(st.wealth * 0.12)}
	for res: String in Sects.ALL[id].goods: out[res] = out.get(res, 0) + Sects.ALL[id].goods[res] * 2
	return out

## The one thing they are proudest of, if they have such a thing.
static func treasure(g: Dictionary, id: String) -> String:
	for x: String in Relics.with(g, "sect"): if Relics.entry(g, x).sect == id: return x
	return ""

static func _new_form(g: Dictionary, id: String) -> String:
	var k: String = Sects.ALL[id].get("form", Battle.HABIT.get(id, "sword"))
	return "" if g.battle.known.has(k) else k

static func _terms(g: Dictionary, id: String, pick: String) -> void:
	var st: Dictionary = g.sects[id]
	var name: String = Sects.ALL[id].name
	match pick:
		"tribute":
			var goods := tribute(g, id)
			for res: String in goods: g.stock[res] += goods[res]
			st.wealth = maxf(5, st.wealth - 25)
			Sects.change(g, id, -5, "They paid us for peace")
			Sim.say(g, "The %s pays for the war: %s." % [name, Sim.cost_text(goods)], "good")
		"relic":
			var x := treasure(g, id)
			Relics.win(g, x, "Taken from the %s in open war" % name)
			g.vault.append(Relics.piece(g, x))
			Sects.change(g, id, -20, "We took %s" % Relics.name_of(g, x))
			Sim.say(g, "%s is ours. Nobody at the gate of the %s watches it go." % [Relics.name_of(g, x), name], "good")
		"land":
			var s: Dictionary = Region.held(g, id)[0]
			s.owner = "us"
			s.known = true
			s.threat = {}
			Sects.change(g, id, -10, "We took %s" % s.name)
			Sim.say(g, "The %s leaves us %s." % [name, s.name], "good")
		"bow":
			st.bow = g.time
			st.ally = false
			Sects.change(g, id, 10, "They bowed")
			g.fame += 5
			for o: String in g.sects: if o != id: Sects.change(g, o, -5, "The %s bows to us" % name)
			Sim.say(g, "The %s bows. Their tribute comes every four days." % name, "good")
		"end":
			g.fame += 8
			g.virtue = maxf(-100, g.virtue - 15)
			for o: String in g.sects: if o != id: Sects.change(g, o, -12, "We put an end to the %s" % name)
			_free(g, id)
			Sects.fall(g, id, "us")
			g.feud = {}
			return
		"mercy":
			st.grudge = 0.0
			Sects.change(g, id, 30, "We left them their mountain")
			g.virtue = minf(100, g.virtue + 8)
			g.fame += 3
			var k := _new_form(g, id)
			if k: Battle.learn(g, k, "%s showed it to us, and said it was the least they could do" % Sects.ALL[id].leader)
			Sim.say(g, "We walked away from an open gate. People will tell that one for a while.", "good")
	_peace(g)

## The war is over, however it ended. Whoever they still hold comes home.
static func _peace(g: Dictionary) -> void:
	var id := foe(g)
	g.feud = {}
	_free(g, id)
	g.sects[id].truce = g.time + TRUCE * Data.DAY
	Sim.say(g, "The war with the %s is over." % Sects.ALL[id].name, "good")

static func peace_price(g: Dictionary) -> int:
	return maxi(4, 10 - 4 * int(g.feud.score))

static func offer(g: Dictionary) -> bool:
	if not g.feud or g.stock.spirit < peace_price(g) or marching(g): return false
	g.stock.spirit -= peace_price(g)
	Sects.change(g, foe(g), 12, "We asked for peace")
	_peace(g)
	return true

# --- how the war is going ---

## A battle was won or lost, here or there. Two ahead, and the other side starts to talk.
static func tally(g: Dictionary, id: String, v: int) -> void:
	if not g.feud or foe(g) != id: return
	g.feud.score += v
	g.feud.until = maxi(g.feud.until, g.time + 8 * Data.DAY)
	if g.feud.ask: return
	if g.feud.score >= 2: g.feud.ask = "terms"
	elif g.feud.score <= -2 and g.hard: g.feud.ask = "demand"

static func daily(g: Dictionary) -> void:
	for id: String in g.sects:
		var st: Dictionary = g.sects[id]
		if not bowed(g, id): continue
		if int((g.time - st.bow) / Data.DAY) % 4 == 0 and g.time > st.bow:
			Market.earn(g, "Land", 3)
			Sim.say(g, "Tribute from the %s: 3 spirit stones." % Sects.ALL[id].name, "info")
		if st.power > Sects.my_power(g) * 0.9 and Rng.chance(g, 0.15):
			st.bow = 0
			Sects.change(g, id, -20, "They stopped bowing")
			Sim.say(g, "The %s sends no more tribute. They have counted our fighters, and their own." % Sects.ALL[id].name, "bad")
	if g.feud:
		if g.time >= g.feud.until and g.feud.ask == "" and not marching(g):
			Sim.say(g, "Nobody remembers who should strike next.", "info")
			_peace(g)
		return
	if g.hard == 0 or g.goal < 8 or g.enemies: return
	var angry := Sects.most_hostile(g)
	if angry and g.sects[angry].rel <= -40 and g.sects[angry].power > Sects.my_power(g) * 0.75 and Rng.chance(g, 0.03 * g.hard): declare(g, angry, "them")

# --- the battle ---

## Their mountain, the same at every visit for as long as the same people live on it.
static func ground(g: Dictionary, id: String) -> Dictionary:
	var el: String = Sects.ALL[id].el
	var luck := RandomNumberGenerator.new()
	luck.seed = hash("%s %d %d" % [id, g.sects[id].get("gen", 0), int(g.seed)])
	var n := FastNoiseLite.new()
	n.seed = luck.randi() % 100000
	n.frequency = 0.11
	var walk := func(x: int, y: int) -> bool:
		var p := Vector2(x, y)
		if x >= 14 and x <= 38 and y >= 11 and y <= 31: return true
		if absf(x - 26) <= 2.4 + n.get_noise_2d(y * 3, 9) * 2 and y >= 31 and y <= 44: return true
		if ((p - CAMP) / Vector2(1.5, 1)).length() < 5.5 + n.get_noise_2d(x * 2, y * 2) * 2: return true
		for i in PATH.size() - 1: if Geometry2D.get_closest_point_to_segment(p, PATH[i], PATH[i + 1]).distance_to(p) < 1.5: return true
		return false
	var terrain := PackedByteArray()
	var vein := PackedFloat32Array()
	for y in SIZE:
		for x in SIZE:
			var wild := n.get_noise_2d(x, y)
			terrain.append(World.GRASS if walk.call(x, y) else (World.WATER if wild < (-0.02 if el == "water" else -0.33) else (World.GRASS if wild > 0.22 else World.ROCK)))
			vein.append(clampf(0.7 - Vector2(x - 26, y - 14).length() / 14.0, 0, 1))
	var out := {"w": SIZE, "h": SIZE, "terrain": terrain, "vein": vein, "nodes": [], "rooms": [], "floors": {}, "walls": {}, "decor": [], "flags": [], "wonders": [], "post": Vector2i(-99, -99), "guests": [], "children": []}
	for x in range(14, 39):
		if absi(x - 26) > 1: out.walls[Vector2i(x, 31)] = true
		out.walls[Vector2i(x, 11)] = true
	for y in range(12, 31):
		out.walls[Vector2i(14, y)] = true
		if absi(y - 15) > 1: out.walls[Vector2i(38, y)] = true
	for y in range(18, 41): for x in [25, 26, 27]: out.floors[Vector2i(x, y)] = "carpet" if y < 22 else "slate"
	var own := {"wood": "garden", "fire": "alchemy", "earth": "stage", "metal": "forge", "water": "library"}
	var plots := [["hall", 25, 14], [own[el], 17, 14], ["treasury", 32, 13], ["dorm", 17, 21], ["dorm", 33, 21], ["tower", 21, 27], ["tower", 30, 27]]
	if g.sects[id].power < 40: plots.pop_back()
	for p: Array in plots: out.rooms.append({"id": -1 - out.rooms.size(), "type": p[0], "mat": MAT[el], "x": p[1], "y": p[2], "progress": 1.0, "done": true, "growth": 0.8 if p[0] == "garden" else -1.0, "cool": 0})
	for p: Array in [[23, 33], [29, 33], [24, 19], [28, 19]]: out.decor.append({"kind": SIGN[el] if p[1] < 30 else "lion", "x": p[0], "y": p[1]})
	for y in SIZE:
		for x in SIZE:
			if terrain[y * SIZE + x] != World.GRASS or x > 13 and x < 39 and y > 10 and y < 32 or absi(x - 26) < 5 and y > 30 and y < 46: continue
			var near := false
			for i in PATH.size() - 1: near = near or Geometry2D.get_closest_point_to_segment(Vector2(x, y), PATH[i], PATH[i + 1]).distance_to(Vector2(x, y)) < 1.2
			if not near and luck.randf() < (0.6 if el == "wood" else 0.4): out.nodes.append({"id": -1 - out.nodes.size(), "kind": "tree", "x": x, "y": y, "regrow": 0})
	return out

const PATH := [Vector2(31, 43), Vector2(43, 39), Vector2(45, 26), Vector2(43, 16), Vector2(38, 15)]

## Sets home aside and puts other ground under these people's feet. sect: whose fighters are there, or "" for beasts.
static func aside(g: Dictionary, who: Array, land: Dictionary, sect: String, more: Dictionary) -> Dictionary:
	var keep := {"foe": g.battle.foe, "sect": sect, "stand": Vector2.ZERO, "idle": 0, "n": who.size()}
	keep.merge(more)
	for k: String in HOME: keep[k] = g[k]
	g.away = keep
	g.merge(land, true)
	g.edit_n += 1
	g.merge({"disciples": who, "enemies": [], "band": {"kind": "war", "seen": true, "next": 0, "waves": 0}, "raiding": true, "raid_kind": "rival" if sect else "beast", "raid_sect": sect, "raid_ends": g.time + LAST, "plan": "", "array": 0.0, "foretold": false}, true)
	return keep

## Home again, to the very moment they left it. Returns those who were away.
static func restore(g: Dictionary) -> Array:
	var a: Dictionary = g.away
	var who: Array = g.disciples
	Saga.scattered(g)
	for k: String in HOME: if a.has(k): g[k] = a[k]
	g.edit_n += 1
	g.battle.foe = a.foe
	g.away = {}
	for d: Dictionary in who: d.task = {}
	return who

## Their mountain, and our people at its foot.
static func begin(g: Dictionary, t: Dictionary, way: String) -> void:
	var id: String = t.foe
	var who: Array = t.party
	t.party = []
	var keep := aside(g, who, ground(g, id), id, {"trip": t.id, "way": way, "watch": t.watch})
	g.battle.foe = t.line
	var st: Dictionary = g.sects[id]
	if not st.has("came"): st.came = {}
	for k: String in st.came: st.came[k] *= 0.7
	st.came[way] = st.came.get(way, 0.0) + 1.0
	var at: Vector2 = {"gate": CAMP - Vector2(0, 3), "night": Vector2(26, 37), "path": Vector2(41, 15)}[way]
	Flags.theirs(g, id)
	# Spies, or someone with very good senses, can tell which of their flags matters.
	keep.eye = not Halls.holders(g, "spy").is_empty() or who.any(func(d: Dictionary) -> bool: return Stats.edge(d, "sense") >= 4 or d.skills.qisense >= 10)
	keep.stand = at
	keep.camp = at if way == "path" else CAMP
	for i in who.size():
		var d: Dictionary = who[i]
		d.pos = at + (Vector2((i % 3) - 1, i / 3) if way != "path" else Vector2(i / 3, (i % 3) - 1))
		d.task = {}
		d.cool = 0
		d.downed = false
		if way == "night": d.rest = maxf(5, d.rest - 30)
		if way == "path": d.hp *= 0.84
	if way == "night": g.virtue = maxf(-100, g.virtue - 2)
	Battle.begin(g)
	Combat._brace(g)
	_defenders(g, id, way, t.watch == way)
	for o: String in friends(g, id):
		for i in 2: g.guests.append({"id": g.next_id + i, "person": Guests.stranger(g, o), "title": Sects.ALL[o].fighter, "pos": at + Vector2(i * 2 - 1, 1.5), "path": [], "stage": "fight", "event": {}, "cool": 0, "power": 6 + g.sects[o].power * 0.08, "el": Sects.ALL[o].el})
		g.next_id += 2
		Sim.say(g, "The %s sends two fighters to stand with us." % Sects.ALL[o].name, "good")
	if t.watch == way:
		for d: Dictionary in who: d.hp *= 0.78 if way == "path" else 0.88
		Battle._mark(g, "They were waiting for us on the way up")
		Sim.say(g, "They were waiting. The first arrows come before anyone has given a sign.", "bad")
	else: Sim.say(g, "%s. The bell of the %s begins to ring." % [WAYS[way][0], Sects.ALL[id].name], "info")

## How many stand there, and how good they are, follows from their strength and ours. Half of them are where we come in.
static func _defenders(g: Dictionary, id: String, way: String, ready: bool) -> void:
	var foe_ := Combat.strength(g)
	var hit := 0.0
	var hp := 0.0
	for d: Dictionary in g.disciples:
		var rare: int = d.gear.values().filter(func(it: Dictionary) -> bool: return it.get("power", "") in ["first", "stagger", "gate", "eel", "dragon", "fox", "bird"]).size()
		hit += Person.attack(d) * 1.2 * Arts.worth(g, d) * (1.0 + Stats.crit(d) / 100.0 * (Stats.CRIT - 1.0)) * (1.0 + 0.2 * rare) + Beasts.might(Beasts.beside(g, d)) * 0.5
		hp += Person.max_hp(d) / (1.0 - Person.armor(d)) / (1.0 - minf(0.5, Stats.dodge(d) / 100.0))
	var total: float = sqrt(hit * hp / (foe_[0] * foe_[1])) / balance(g, g.disciples, id) * weight[g.hard]
	# Part of their strength stands in the ground, and can be pulled out of it.
	for x: Dictionary in Flags.figures(g): total *= 1.0 - 0.1 * x.power
	var n := clampi(roundi(total), g.disciples.size() + 1, [8, 10, 12][g.hard])
	var k := total / n
	var gate := Vector2(26, 29)
	var hall := Vector2(26, 19)
	var here := hall if way == "path" else gate
	var there := gate if way == "path" else hall
	var late: int = 0 if ready else {"gate": 40, "night": 110, "path": 60}[way]
	for i in n:
		var first := i % 2 == 0 and i < n - 1 or ready
		var spot := (here if first else there) + Vector2((i / 2 % 4) * 1.6 - 2.4, (i / 8) * 1.4)
		# The captain is with those who are not surprised.
		var life: float = foe_[0] * k
		g.enemies.append({"id": g.next_id, "kind": Sects.ALL[id].fighter, "el": Sects.ALL[id].el, "pos": spot, "post": here + (spot - (here if first else there)), "wake": g.time + (0 if first else late), "hp": life, "max_hp": life, "atk": foe_[1] * k, "human": true, "path": [], "cool": 0, "aim": "people", "loot": {}, "item": {}})
		g.next_id += 1
	Combat._head(g, Vector2i(here), n)
	Relics.arm(g)
	Battle.captain(g)
	if g.battle.foe: Battle.chief(g).pos = hall + Vector2(0, 1)

static func step(g: Dictionary) -> void:
	if Roam.walking(g): return Roam.step(g)
	g.time += 1
	var a: Dictionary = g.away
	var up: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed)
	if up.is_empty(): return _end(g, false, "Nobody of ours is standing")
	if g.enemies.is_empty(): return _end(g, true, "Nobody is left to hold the gate")
	if g.battle.foe.get("fled", false): return _end(g, true, "Their captain laid down the sword")
	if a.idle > 45: return _end(g, false, "We were driven back down the mountain")
	if g.time >= g.raid_ends: return _end(g, false, "The gate held until our people had to go")
	for d: Dictionary in g.disciples.duplicate():
		if not g.disciples.has(d): continue
		Brain._body(g, d)
		if d.downed: continue
		if Combat.wants_to_fight(g, d): Combat.fight(g, d)
		elif not Combat.falls_back(g, d): d.task = {}
		if g.enemies.is_empty(): return
	var ours: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed and d.task.get("kind", "") == "fight")
	a.idle = 0 if ours else a.idle + 1
	# Where the line stands is where it held last.
	if ours and g.battle.order not in ["hold", "back"]: a.stand = Battle._middle(ours)
	for u: Dictionary in g.guests: if u.stage == "fight" and (g.battle.order not in ["hold", "back"] or g.enemies.any(func(e: Dictionary) -> bool: return e.pos.distance_to(u.pos) < 4)): Guests._fight(g, u)
	if g.enemies.is_empty(): return
	Battle.tick(g)
	Flags.step(g)
	for e: Dictionary in g.enemies.duplicate(): if g.enemies.has(e): Combat._enemy(g, e)
	_towers(g)
	Realm.tick(g)

## Their ward towers do to us what ours do to them.
static func _towers(g: Dictionary) -> void:
	for r: Dictionary in g.rooms:
		if r.type != "tower": continue
		r.cool -= 1
		if r.cool > 0: continue
		var c := Vector2(r.x + 0.5, r.y + 0.5)
		for d: Dictionary in g.disciples:
			if d.downed or d.pos.distance_to(c) > 7: continue
			r.cool = 34 if g.away.way == "night" else 20
			g.fx.append({"pos": c, "to": d.pos, "kind": "bolt"})
			Combat._hurt(g, d, 5.0 + g.sects[g.raid_sect].power * 0.05, Sects.ALL[g.raid_sect].el)
			break

## Those who hold a mountain do not run down it at everyone who shouts. True while this one stays where they are.
static func waits(g: Dictionary, e: Dictionary, foe_: Dictionary) -> bool:
	if e.aim == "away" or not e.has("post"): return false
	var dist: float = e.pos.distance_to(foe_.pos)
	if g.time < e.wake:
		if dist > 5: return true
		e.wake = g.time
	var order: String = g.battle.foe.get("order", "")
	if Battle.chief(g).is_empty() or order in ["press", "hunt"] or order == "lure" and e.get("sally", false): return false
	if dist <= 1.6 or foe_.pos.distance_to(e.post) < 5.5: return false
	e.cool -= 1
	if e.pos.distance_to(e.post) > 1.0:
		if e.path.is_empty(): e.path = World.path(g, e.pos, Vector2i((e.post as Vector2).round()))
		Combat._go(g, e)
	else: e.path = []
	return true

static func retreat(g: Dictionary) -> void:
	if on(g): _end(g, false, "We called the retreat")

## Back to the valley, to the very moment they left it.
static func _end(g: Dictionary, won: bool, why: String) -> void:
	if Realm.fighting(g): return Realm.fought(g, won, why)
	if Roam.here(g): return Roam.fought(g, won, why)
	var a: Dictionary = g.away
	var id: String = a.sect
	var st: Dictionary = g.sects[id]
	var name: String = Sects.ALL[id].name
	Battle._mark(g, why)
	var left: float = g.enemies.reduce(func(v: float, e: Dictionary) -> float: return v + e.hp, 0.0) / maxf(1, g.battle.strength)
	Combat._over(g)
	if won: for e: Dictionary in g.enemies: if e.get("relic", ""): Relics.fell(g, e, {})
	Battle.over(g, won)
	g.battle.report.war = true
	var who := restore(g)
	var t := Region.trip(g, a.trip)
	t.party = who
	t.well = won
	_turn_back(g, t)
	if won:
		g.fame += 6
		Charts.hook(g, "war")
		if a.way == "gate":
			g.fame += 5
			for o: String in g.sects: if o != id: Sects.change(g, o, 3, "We took a gate by daylight")
		st.power = maxf(18, st.power * 0.78)
		for d: Dictionary in who:
			Titles.did(d, "raid")
			d.loyal = minf(100, d.loyal + 3)
			Mind.remember(g, d, "battle", "We stood in the gate of the %s" % name, 8)
			for o: Dictionary in who: if o.id > d.id: Person.change_bond(g, d, o, 6)
		Sim.say(g, "The mountain of the %s is open. %s." % [name, why], "good")
		_free(g, id)
		if g.feud:
			g.feud.won = true
			g.feud.score += 2
			g.feud.ask = "terms"
	else:
		st.power = maxf(18, st.power * (1.0 - 0.14 * clampf(1.0 - left, 0, 1)))
		Sim.say(g, "The %s held their mountain. %s." % [name, why], "bad")
		_taken(g, t, id)
		tally(g, id, -1)
	for d: Dictionary in t.party:
		d.downed = false
		d.hp = maxf(d.hp, Person.max_hp(d) * 0.15)
	if t.party.is_empty(): g.region.trips.erase(t)

# --- those who did not come back ---

const HELD := 10  ## days before they are sent home by themselves

static func _taken(g: Dictionary, t: Dictionary, id: String) -> void:
	var held: Array = t.party.filter(func(d: Dictionary) -> bool: return d.downed and Rng.chance(g, [0.2, 0.4, 0.55][g.hard]))
	if held.is_empty(): return
	for d: Dictionary in held:
		t.party.erase(d)
		d.downed = false
		d.hp = Person.max_hp(d) * 0.3
	var old := captives(g, id)
	if old: old.party.append_array(held)
	else:
		g.region.trips.append({"id": g.next_id, "party": held, "site": t.site, "stage": "lost", "start": g.time, "at": g.time + HELD * Data.DAY, "loot": {}, "finds": [], "road": false, "aim": "war", "own": false, "well": false, "cargo": {}, "taking": 0.0, "captive": id})
		g.next_id += 1
	Sim.say(g, "The %s holds %s. They can be bought back, fetched, or waited for." % [Sects.ALL[id].name, Region.names(held)], "bad")

static func captives(g: Dictionary, id: String) -> Dictionary:
	for t: Dictionary in g.region.trips: if t.get("captive", "") == id: return t
	return {}

static func ransom(g: Dictionary, t: Dictionary) -> int:
	return roundi(t.party.reduce(func(v: float, d: Dictionary) -> float: return v + 4 + Person.might(d) * 0.12, 0.0))

static func buy_back(g: Dictionary, id: String) -> bool:
	var t := captives(g, id)
	if t.is_empty() or g.stock.spirit < ransom(g, t): return false
	g.stock.spirit -= ransom(g, t)
	for d: Dictionary in t.party:
		Lives.loyalty(g, d, 10, "They paid for me")
		Mind.remember(g, d, "saved", "The master emptied the chest to have me back", 9)
	_free(g, id)
	return true

static func _free(g: Dictionary, id: String) -> void:
	var t := captives(g, id)
	if t.is_empty(): return
	t.erase("captive")
	t.well = true
	Sim.say(g, "%s %s on the way home from the %s." % [Region.names(t.party), "is" if t.party.size() == 1 else "are", Sects.ALL[id].name], "good")
	_turn_back(g, t)

## Nobody came for them. In the end they are shown the road.
static func released(g: Dictionary, t: Dictionary) -> void:
	for d: Dictionary in t.party:
		Lives.loyalty(g, d, -16, "Nobody came for me")
		Person.feel(g, d, "Ten days in their cellar", -14, 6)
		d.purse = 0
	_free(g, t.captive)
