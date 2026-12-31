class_name Vigil
## A breakthrough that is lived through 护关: they sit down on open ground, whoever is close comes and stands round them, and
## for some breaths it is open. The master can do one thing for them, once.
##
## g.vigil: who, pill, at (where), until (0 until they have sat down), help ("", "lend", "call", "speak"), more (what the
## help adds), late (when to give up waiting), eyes [ids of those who watch]. Empty when nobody is at the gate.

const LONG := 44  ## steps from sitting down to the answer
const MOST := 9  ## how many come to watch
const BEST := 95
const HELPS := ["lend", "call", "speak"]
## What those who watch say under their breath.
const WAITING := ["Do not cough. Nobody cough.", "Their hands have stopped shaking.", "I counted wrong. I am starting again.", "Is it supposed to smell of rain?", "Come on. Come on.", "I have never heard the yard so quiet."]

static func on(g: Dictionary) -> bool: return g.has("vigil") and not g.vigil.is_empty()

static func problem(g: Dictionary, d: Dictionary) -> String:
	if not Cultivation.can_break(d): return "Fill their Qi first"
	if on(g): return "Somebody is at the gate already"
	if g.enemies: return "Wait until the valley is safe"
	if not g.disciples.has(d) or Relay.riding(d): return "They are not at home"
	return ""

static func _free(g: Dictionary, p: Vector2i) -> bool: return World.reachable(g, p.x, p.y) and not World.room_at(g, p)

## The nearest open place, not under a roof.
static func _open(g: Dictionary, from: Vector2i) -> Vector2i:
	for r in 9:
		for y in range(-r, r + 1): for x in range(-r, r + 1):
			if maxi(absi(x), absi(y)) != r: continue
			var p := from + Vector2i(x, y)
			var room := 0
			if _free(g, p):
				for s: Vector2i in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]: room += int(_free(g, p + s))
				if room >= 3: return p
	return from

static func begin(g: Dictionary, d: Dictionary, pill: bool) -> bool:
	if problem(g, d): return false
	var at := _open(g, Vector2i(d.pos.round()))
	g.vigil = {"who": d.id, "pill": pill and g.pills.foundation > 0, "at": at, "until": 0, "help": "", "more": 0, "late": g.time + 8 * Data.HOUR, "eyes": []}
	Brain._start(g, d, "vigil", at, 9999)
	g.vigil.eyes = _ring(g, at, d, false)
	return true

## Those who care, and those who happen to be near, stand in a ring. At once when `there`, otherwise they walk.
static func _ring(g: Dictionary, at: Vector2i, d: Dictionary, there: bool, wide := 2.4) -> Array:
	var come: Array = g.disciples.filter(func(o: Dictionary) -> bool:
		return o.id != d.id and not o.downed and not Relay.riding(o) and o.task.get("kind", "") not in ["sleep", "fight", "flee", "haul"] and (o.pos.distance_to(Vector2(at)) < 26 or o.bonds.get(d.id, 0.0) >= 40))
	come.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.pos.distance_to(Vector2(at)) - a.bonds.get(d.id, 0.0) * 0.2 < b.pos.distance_to(Vector2(at)) - b.bonds.get(d.id, 0.0) * 0.2)
	var out := []
	var taken := {}
	for i in MOST:
		if out.size() >= come.size(): break
		var p := Vector2i((Vector2(at) + Vector2.from_angle(TAU * i / MOST) * wide).round())
		if taken.has(p) or not _free(g, p): continue
		taken[p] = true
		var o: Dictionary = come[out.size()]
		if there:
			o.pos = Vector2(p)
			o.task = {}
		else: Brain._start(g, o, "witness", p, 9999)
		out.append(o.id)
	return out

## Those round an altar before the first strike. The storm holds the world still, so they are there already.
static func attend(g: Dictionary, d: Dictionary) -> void: _ring(g, Vector2i(d.pos), d, true, 4.0)

static func _release(g: Dictionary) -> void:
	for o: Dictionary in Person.everyone(g): if o.task.get("kind", "") in ["vigil", "witness"]: o.task = {}
	g.vigil = {}

static func step(g: Dictionary) -> void:
	if not on(g): return
	var v: Dictionary = g.vigil
	var d := Person.find(g, v.who)
	if d.is_empty() or not Cultivation.can_break(d):
		_release(g)
		return
	if g.enemies or g.raiding or g.time > v.late:
		_release(g)
		Sim.say(g, "%s opened their eyes and got up. It has to wait for a quieter day." % d.name, "info", d.id)
		return
	# Hunger and other people's plans do not get them up again.
	if d.task.get("kind", "") != "vigil": Brain._start(g, d, "vigil", v.at, 9999)
	if v.until == 0:
		if d.pos.distance_to(Vector2(v.at)) > 0.6: return
		# A little time for the others to come, but nobody is waited for.
		if not v.has("sat"): v.sat = int(g.time)
		var here: int = v.eyes.filter(func(id: int) -> bool: return Person.find(g, id).get("pos", Vector2.INF).distance_to(Vector2(v.at)) < 4.5).size()
		if here * 2 < v.eyes.size() and g.time - v.sat < 40: return
		v.until = g.time + LONG
	var left: int = v.until - g.time
	if left in [LONG - 10, LONG / 3] and v.eyes:
		var h := absi(hash([v.who, left, int(g.time)]))
		g.fx.append({"kind": "mutter", "who": v.eyes[h % v.eyes.size()], "text": WAITING[h / 7 % WAITING.size()], "pos": Vector2(v.at)})
	if left <= 0: _end(g, d)

static func _end(g: Dictionary, d: Dictionary) -> void:
	var v: Dictionary = g.vigil.duplicate(true)
	_release(g)
	var won := Cultivation.attempt(g, d, v.pill, v.more)
	var near: Array = v.eyes.map(func(id: int) -> Dictionary: return Person.find(g, id)).filter(func(o: Dictionary) -> bool: return not o.is_empty())
	for o: Dictionary in near:
		if won:
			Person.feel(g, o, "I was there when it happened", 6, 3)
			o.insight = minf(100, o.insight + 4)
			Person.change_bond(g, o, d, 3)
		else: o.demon = minf(100, o.demon + 2)
	if not won and v.help == "call":
		var o := friend(g, d)
		if o:
			o.hp = maxf(4, o.hp * 0.6)
			Mind.remember(g, d, "saved", "%s held on to me when it broke" % Lives.short(o), 9, o.id)
	g.done_vigil = {"who": d.id, "won": won}

# --- the one thing the master can do ---

static func friend(g: Dictionary, d: Dictionary) -> Dictionary:
	var out := {}
	for o: Dictionary in g.disciples:
		if o.id == d.id or o.downed or Myself.is_me(o): continue
		if o.bonds.get(d.id, 0.0) >= 25 and (out.is_empty() or o.bonds[d.id] > out.bonds[d.id]): out = o
	return out

## What it adds in percent points. Words help only from somebody they trust, and do harm from a stranger.
static func gain(g: Dictionary, k: String) -> int:
	var d := Person.find(g, g.vigil.who)
	var n := 0
	match k:
		"lend": n = 8
		"call": n = 3 + int(friend(g, d).get("bonds", {}).get(d.id, 0.0) * 0.07)
		"speak": n = clampi(int((Cast.trust(g, d) - 12) * 0.35), -6, 12)
	return mini(n, BEST - chance(g))

static func barred(g: Dictionary, k: String) -> String:
	if not on(g) or g.vigil.help: return "Once is all"
	if chance(g) >= BEST: return "They need nobody for this"
	var d := Person.find(g, g.vigil.who)
	var me := Myself.of(g)
	match k:
		"lend":
			if me.is_empty() or me.id == d.id or not g.disciples.has(me): return "You are not here to do it"
			if me.qi < Cultivation.need(me) * 0.2: return "You have too little Qi yourself"
		"call": if friend(g, d).is_empty(): return "Nobody is that close to them"
		"speak": if Myself.is_me(d): return "You are not here to do it"
	return ""

static func help(g: Dictionary, k: String) -> bool:
	if barred(g, k): return false
	var d := Person.find(g, g.vigil.who)
	g.vigil.more = gain(g, k)
	g.vigil.help = k
	match k:
		"lend":
			var me := Myself.of(g)
			me.qi *= 0.5
			me.rest = maxf(0, me.rest - 25)
			g.fx.append({"kind": "bolt", "pos": me.pos, "to": d.pos, "el": Data.LAWS[me.law].el if me.law else "wood", "with": ""})
			Cast.warm(g, d, 4)
		"call":
			var o := friend(g, d)
			Brain._start(g, o, "witness", Vector2i(g.vigil.at) + Vector2i(1, 0) if _free(g, Vector2i(g.vigil.at) + Vector2i(1, 0)) else Vector2i(o.pos), 9999)
			g.fx.append({"kind": "mutter", "who": o.id, "text": "I am here. Go on.", "pos": o.pos})
		"speak": g.fx.append({"kind": "rise", "pos": Vector2(g.vigil.at), "who": d.id, "el": Data.LAWS[d.law].el if d.law else "wood", "big": false})
	return true

static func chance(g: Dictionary) -> int:
	return clampi(Cultivation.odds(g, Person.find(g, g.vigil.who), g.vigil.pill and g.pills.foundation > 0).chance + g.vigil.more, 5, BEST)
