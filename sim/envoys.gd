class_name Envoys
## The guest court 迎客院 and who lives in it: envoys, who make friends and tell us how their sect will vote; spies, who look
## exactly like envoys; and hostages 质子, whose sect leaves us in peace while they are here. `g.envoys.list`.

const ROOM := "guest"
const TREATY := {"spirit": 10}
const STAY := 14  ## days an envoy stays
const HELD := 20  ## and a hostage

static func setup(g: Dictionary) -> void:
	g.envoys = {"rng": hash(int(g.seed) * 79 + 2929) & 0xffffffff, "list": [], "n": 1, "caught": 0, "hosted": 0}

static func grade(g: Dictionary) -> int: return Works.best(g.get("rooms", []), ROOM)

static func places(g: Dictionary) -> int: return grade(g) + 1 if grade(g) else 0

static func find(g: Dictionary, id: int) -> Dictionary:
	for x: Dictionary in g.envoys.list: if x.id == id: return x
	return {}

static func from(g: Dictionary, sect: String) -> Array: return g.get("envoys", {}).get("list", []).filter(func(x: Dictionary) -> bool: return x.sect == sect)

static func staying(g: Dictionary, sect: String) -> bool: return from(g, sect).any(func(x: Dictionary) -> bool: return x.kind != "hostage")

static func hostage(g: Dictionary, sect: String) -> bool: return from(g, sect).any(func(x: Dictionary) -> bool: return x.kind == "hostage")

static func gone(g: Dictionary, sect: String) -> void:
	if g.has("envoys"): g.envoys.list = g.envoys.list.filter(func(x: Dictionary) -> bool: return x.sect != sect)

## What we call somebody to their face, as long as we do not know better.
static func word(x: Dictionary) -> String: return "Hostage" if x.kind == "hostage" else ("Spy" if x.known else "Envoy")

static func add(g: Dictionary, sect: String, kind: String) -> Dictionary:
	var e: Dictionary = g.envoys
	var x := {"id": e.n, "sect": sect, "kind": kind, "known": false, "name": "%s %s" % [Rng.pick(e, Data.NAME_A), Rng.pick(e, Data.NAME_B)], "look": Rng.i(e, 0, 9999), "since": g.time, "until": g.time + (HELD if kind == "hostage" else STAY) * Data.DAY, "turned": false, "warm": 0.0}
	e.n += 1
	e.list.append(x)
	e.hosted += 1
	return x

static func treaty_problem(g: Dictionary, sect: String) -> String:
	if not grade(g): return "Needs a guest court"
	if hostage(g, sect): return "One of theirs lives here already"
	if g.envoys.list.size() >= places(g): return "Every room of the guest court is taken"
	if War.foe(g) == sect: return "We are at war with them"
	if g.sects[sect].rel < -60: return "They would sooner send us a snake"
	if not Sim.can_afford(g, TREATY): return "Needs %s" % Sim.cost_text(TREATY)
	return ""

## A child of theirs lives with us for a while, and nobody raises a hand meanwhile.
static func treaty(g: Dictionary, sect: String) -> bool:
	if treaty_problem(g, sect): return false
	Sim.pay(g, TREATY)
	var x := add(g, sect, "hostage")
	Sects.change(g, sect, 4, "One of theirs lives with us")
	Sim.say(g, "%s of the %s has moved into the guest court, with one trunk and no expression." % [x.name, Sects.ALL[sect].name], "good")
	return true

static func send_home(g: Dictionary, id: int) -> void:
	var x := find(g, id)
	if x.is_empty(): return
	g.envoys.list.erase(x)
	Sects.change(g, x.sect, 5 if x.kind == "hostage" else -2, "We sent them home early")

static func daily(g: Dictionary) -> void:
	if not g.has("envoys"): return
	var e: Dictionary = g.envoys
	while e.list.size() > places(g) and e.list: e.list.pop_back()
	for x: Dictionary in e.list.duplicate():
		if War.foe(g) == x.sect and x.kind != "hostage":
			e.list.erase(x)
			Sim.say(g, "%s left the guest court in the night, by the window." % x.name, "info")
			continue
		if x.kind == "envoy" or x.turned: g.sects[x.sect].rel = minf(100, g.sects[x.sect].rel + 0.35 * (0.8 + 0.2 * grade(g)))
		if x.kind == "hostage": x.warm += 1.0 + 0.5 * grade(g) + Rng.f(e)
		if x.kind == "spy" and not x.known and Rng.chance(e, 0.05 + 0.04 * grade(g)):
			x.known = true
			Concord._ask(g, {"what": "spy", "guest": x.id, "sect": x.sect, "who": Tenets._best(g, "talk").get("id", -1)})
		if g.time < x.until: continue
		if x.kind == "hostage" and x.warm >= 38 and not x.get("asked", false):
			x.asked = true
			x.until = g.time + 4 * Data.DAY
			Concord._ask(g, {"what": "stay", "guest": x.id, "sect": x.sect})
			continue
		_leaves(g, x)
	if not grade(g) or e.list.size() >= places(g) or not Rng.chance(e, 0.16): return
	var them: Array = g.sects.keys().filter(func(id: String) -> bool: return from(g, id).is_empty() and g.sects[id].rel > -35 and War.foe(g) != id)
	if them.is_empty(): return
	var id: String = Rng.pick(e, them)
	var x := add(g, id, "spy" if Rng.chance(e, 0.14 + (0.25 if g.sects[id].rel < 0 else 0.0) + (0.1 if Sects.ALL[id].side < 0 else 0.0)) else "envoy")
	Sim.say(g, "An envoy of the %s has moved into the guest court: %s." % [Sects.ALL[id].name, x.name], "info")

static func _leaves(g: Dictionary, x: Dictionary) -> void:
	g.envoys.list.erase(x)
	match x.kind:
		"envoy":
			Sects.change(g, x.sect, 6, "Their envoy slept well here")
			Sim.say(g, "%s goes home to the %s and speaks well of the pillows." % [x.name, Sects.ALL[x.sect].name], "good")
		"hostage":
			Sects.change(g, x.sect, 8, "Their hostage came home in good health")
			Sim.say(g, "%s goes home to the %s, a little taller." % [x.name, Sects.ALL[x.sect].name], "good")
		"spy":
			if x.known or x.turned: return
			var n := mini(g.stock.spirit, 6 + int(g.time / Data.DAY / 20))
			g.stock.spirit -= n
			g.sects[x.sect].power += 3
			Sim.say(g, "%s has gone home to the %s. So have %d spirit stones, and a drawing of our gate." % [x.name, Sects.ALL[x.sect].name, n], "bad")

static func plain(g: Dictionary) -> Array:
	if g.event.what == "stay": return [["Give them a bed and a robe", {"do": {"rel": -14, "mood": 2}, "then": "keep"}], ["Send them home with presents", {"cost": {"spirit": 5}, "do": {"rel": 14}, "then": "home"}], ["A treaty is a treaty", {"do": {"rel": 6}, "then": "home"}]]
	return [["Let %s offer them better pay", {"skill": "talk", "do": {"power": -6, "fame": 2}, "bad": {"rel": -4}, "then": "turn", "lose": "out"}], ["Leave a false map on the table", {"do": {"power": -4}, "then": "fooled"}], ["Show them the gate, in front of everyone", {"do": {"rel": -7, "fame": 2}, "then": "out"}]]

static func title_of(g: Dictionary) -> Array:
	var x := find(g, g.event.guest)
	if g.event.what == "stay": return ["The guest court 迎客院", "%s of the %s has lived here as a hostage, and was to go home today. The trunk is packed. %s is sitting on it, and asks whether there might be another way." % [x.name, Sects.ALL[x.sect].name, Lives.short(x)]]
	return ["A guest who counts the steps", "%s is an envoy of the %s, and was found asleep over a drawing of our store room. It is a very good drawing." % [x.name, Sects.ALL[x.sect].name]]

static func then(g: Dictionary, e: Dictionary, what: String) -> void:
	var x := find(g, e.guest)
	if x.is_empty(): return
	match what:
		"turn":
			x.turned = true
			x.kind = "envoy"
			g.envoys.caught += 1
		"out", "fooled":
			g.envoys.list.erase(x)
			g.envoys.caught += 1
		"home":
			g.envoys.list.erase(x)
		"keep":
			g.envoys.list.erase(x)
			var d := Person.create(g, Vector2(World.center(g)))
			d.name = x.name
			d.look = x.look
			d.skills.talk = maxf(d.skills.talk, 4)
			g.disciples.append(d)
			Sim.say(g, "%s joins the sect." % d.name, "good", d.id)
