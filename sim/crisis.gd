class_name Crisis
## Real crises 危局: three or four in a game, once the early decisions are used up. Each is heard of a day and a half before it
## comes, costs much whichever way one answers, and is heard of once more afterwards.
##
## g.crisis: rng, next (when), now ({k, who, sect, n} once the omen has been seen, {}), seen [keys], later [{at, key, sect}]

const FIRST := [17.0, 21.0]  ## the day of the first one
const EVERY := [15.0, 21.0]  ## days between two
const OMEN := 1.5
const MANY := 4  ## of the six, how many come before a game without an end begins

static func begin(g: Dictionary, soon := false) -> void:
	if g.has("crisis"): return
	g.crisis = {"rng": hash(int(g.seed) * 131 + 3517) & 0xffffffff, "next": 0, "now": {}, "seen": [], "later": []}
	_ours(g, func() -> void: g.crisis.next = int(g.time + Rng.between(g, 5.0, 9.0) * Data.DAY) if soon else int(Rng.between(g, FIRST[0], FIRST[1]) * Data.DAY))

static func _ours(g: Dictionary, what: Callable) -> void:
	var keep: int = g.rng
	g.rng = g.crisis.rng
	what.call()
	g.crisis.rng = g.rng
	g.rng = keep

# --- when ---

## Whom and what it would be about today, {} when it cannot happen.
static func about(g: Dictionary, k: String) -> Dictionary:
	var ours: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not Myself.is_me(d) and not d.downed)
	if ours.size() < 5: return {}
	var best := func(f: Callable) -> Dictionary: return ours.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if f.call(a) >= f.call(b) else b)
	var out := {"k": k, "who": -1, "sect": "", "n": 0}
	var all := Person.everyone(g).size()
	match k:
		"vein": out.who = best.call(func(d: Dictionary) -> float: return Person.might(d)).id
		"plague":
			if all < 10: return {}
			out.who = best.call(func(d: Dictionary) -> float: return d.skills.heal).id
			out.n = ceili(all * 0.3)
			var kind: Array = g.sects.keys().filter(func(s: String) -> bool: return g.sects[s].rel > -40 and War.foe(g) != s)
			if kind.is_empty(): return {}
			out.sect = kind.reduce(func(a: String, b: String) -> String: return a if g.sects[a].rel >= g.sects[b].rel else b)
		"demand":
			if War.foe(g): return {}
			var may: Array = g.sects.keys().filter(func(s: String) -> bool: return g.sects[s].rel < 25 and not War.barred(g, s) and not War.quiet(g, s))
			if may.is_empty(): return {}
			out.sect = may.reduce(func(a: String, b: String) -> String: return a if g.sects[a].rel <= g.sects[b].rel else b)
			out.who = best.call(func(d: Dictionary) -> float: return float(d.roots.values().max())).id
		"split":
			if all < 14: return {}
			var head: Dictionary = best.call(func(d: Dictionary) -> float: return (100.0 - d.loyal) + d.stage * 8.0)
			out.who = head.id
			out.n = maxi(2, all / 7)
		"mouth":
			var one: Dictionary = best.call(func(d: Dictionary) -> float: return d.stage * 30.0 + d.demon)
			if one.stage < 3: return {}
			out.who = one.id
		"flood":
			if g.stock.rice < all: return {}
			out.who = best.call(func(d: Dictionary) -> float: return d.skills.talk).id
	return out

static func _calm(g: Dictionary) -> bool:
	return not (g.event or g.trib or g.bout or g.enemies or g.raiding or g.lost or War.on(g) or Roam.here(g) or First.on(g) or g.has("vigil") and g.vigil)

static func hourly(g: Dictionary) -> void:
	if not g.has("crisis") or not _calm(g): return
	var h := Brain.hour(g)
	if h < 7 or h > 20: return
	for x: Dictionary in g.crisis.later:
		if x.at > g.time: continue
		g.crisis.later.erase(x)
		_echo(g, x)
		return
	if g.crisis.now:
		if g.time < g.crisis.next: return
		# Who it is about may have gone, or the sect made peace in the meantime.
		var now: Dictionary = g.crisis.now
		var still := about(g, now.k)
		g.crisis.now = {}
		var same: bool = not still.is_empty() and (now.who < 0 or g.disciples.any(func(d: Dictionary) -> bool: return d.id == now.who and not d.downed))
		_ours(g, func() -> void: g.crisis.next = int(g.time + (Rng.between(g, EVERY[0], EVERY[1]) if same else 2.0) * Data.DAY))
		if not same: return
		g.crisis.seen.append(now.k)
		g.event = {"id": "crisis", "m": now.k, "who": now.who, "sect": now.sect, "n": mini(now.n, still.n)}
		return
	if g.time < g.crisis.next - OMEN * Data.DAY or g.next_raid - g.crisis.next > 0 and g.next_raid - g.crisis.next < Data.DAY / 3: return
	if g.crisis.seen.size() >= MANY:
		if not g.endless: return
		if g.crisis.seen.size() >= CrisisLore.LIST.size(): g.crisis.seen = g.crisis.seen.slice(-2)
	var can := CrisisLore.LIST.keys().filter(func(k: String) -> bool: return not k in g.crisis.seen and not about(g, k).is_empty())
	if can.is_empty(): return
	_ours(g, func() -> void: g.crisis.now = about(g, Rng.pick(g, can)))
	g.crisis.next = maxi(g.crisis.next, int(g.time + OMEN * Data.DAY))
	Sim.say(g, _fill(g, CrisisLore.LIST[g.crisis.now.k].omen, g.crisis.now), "bad")

# --- what it costs ---

## What an answer does, with today's numbers. `well` is false when it goes wrong.
static func fx(g: Dictionary, e: Dictionary, i: int, well := true) -> Dictionary:
	var all := Person.everyone(g).size()
	match [e.m, i, well]:
		["vein", 0, _]: return {"yoke": [["qi", 0.5, 14.0]]}
		["vein", 1, _]: return {"yoke": [["qi", 2.4, 5.0], ["qi", 0.75, 45.0]], "demon": 4}
		["vein", 2, true]: return {"yoke": [["qi", 1.15, 40.0]], "own": 35, "scar": "meridian"}
		["vein", 2, false]: return {"yoke": [["qi", 0.75, 20.0]], "gone": "dies"}
		["plague", 0, _]: return {"sick": e.n, "yoke": [["work", 0.75, 8.0]], "mood": -8}
		["plague", 1, _]: return {"herbs": -maxi(all, g.stock.herbs)}
		["plague", 2, _]: return {"spirit": -maxi(6, all / 2), "fame": -8, "rel": 12, "power": 12}
		["demand", 0, _]: return {"gone": "friend", "rel": 25, "loyal": -8, "fame": -6}
		["demand", 1, _]: return {"war": true, "loyal": 8, "own_loyal": 25, "yoke": [["raid", 1.2, 12.0]]}
		["demand", 2, true]: return {"fame": 14, "own": 20, "own_loyal": 20, "rel": -6}
		["demand", 2, false]: return {"gone": "foe", "fame": -8, "rel": 5}
		["split", 0, _]: return {"split": e.n, "gone": "friend", "virtue": 8}
		["split", 1, _]: return {"own_loyal": 45, "loyal": -5, "yoke": [["work", 0.8, 14.0]]}
		["split", 2, _]: return {"virtue": -12, "mood": -12, "loyal": -12, "demon": 7}
		["mouth", 0, _]: return {"drain": 1, "demon": 6, "own_calm": 1, "own_loyal": 25}
		["mouth", 1, _]: return {"sealed": 1, "own_calm": 1}
		["mouth", 2, true]: return {"own": 60, "own_calm": 1, "awe": 8}
		["mouth", 2, false]: return {"gone": "foe", "hurt": mini(5, all / 3), "mood": -10}
		["flood", 0, _]: return {"rice": -int(g.stock.rice * 0.8), "meals": -int(g.stock.meals * 0.8), "gain": 3, "fame": 14, "virtue": 12}
		["flood", 1, _]: return {"gain": 4, "gifted": 1, "virtue": -14, "mood": -8, "fame": -5}
		["flood", 2, _]: return {"rice": -int(g.stock.rice * 0.35), "virtue": 5, "yoke": [["work", 0.9, 5.0]]}
	return {}

static func fx_text(g: Dictionary, e: Dictionary, x: Dictionary) -> String:
	var one := Lives.short(Person.any(g, e.who)) if not Person.any(g, e.who).is_empty() else "Somebody"
	var out := []
	for f: String in x:
		match f:
			"spirit", "rice", "herbs", "meals": out.append("%s %+d" % [Data.RES_NAME[f].to_lower(), x[f]])
			"fame": out.append("fame %+d" % x[f])
			"virtue": out.append("virtue %+d" % x[f])
			"demon": out.append("everyone's inner demon %+d" % x[f])
			"mood": out.append("everybody's mood %+d" % x[f])
			"awe": out.append("everyone's insight %+d" % x[f])
			"loyal": out.append("everybody's loyalty %+d" % x[f])
			"rel": out.append("%s %+d" % [Sects.ALL[e.sect].name, x[f]])
			"power": out.append("the %s grows stronger" % Sects.ALL[e.sect].name)
			"war": out.append("war with the %s" % Sects.ALL[e.sect].name)
			"own": out.append("%s's insight %+d" % [one, x[f]])
			"own_loyal": out.append("%s's loyalty %+d" % [one, x[f]])
			"own_calm": out.append("%s's mind is clear" % one)
			"scar": out.append("%s keeps a scar" % one)
			"sealed": out.append("%s loses a whole stage" % one)
			"gone": out.append(("%s dies" if x[f] == "dies" else "%s leaves us") % one)
			"split": out.append("%d more people leave us" % x[f])
			"sick": out.append("%d people fall ill" % x[f])
			"hurt": out.append("%d people are badly hurt" % x[f])
			"drain": out.append("everybody loses the Qi of their stage")
			"gain": out.append(("%d gifted people join us" if x.has("gifted") else "%d people join us") % x[f] if x[f] > 1 else "somebody joins us")
			"yoke": for y: Array in x[f]: out.append(Karma.yoke_text(y[0], y[1], y[2]))
	return ", ".join(out)

static func _pays(g: Dictionary, x: Dictionary) -> bool:
	return ["spirit", "rice", "herbs", "meals"].all(func(r: String) -> bool: return g.stock[r] + mini(0, x.get(r, 0)) >= 0)

## How likely the dangerous answer is to go well: it asks something of the one who does it.
static func odds(g: Dictionary, e: Dictionary, o: Array) -> int:
	var d := Person.any(g, e.who)
	match e.m:
		"vein": return clampi(o[2] - 24 + d.stage * 6, 25, 85)
		"demand": return clampi(o[2] - 20 + d.stage * 6 + int(d.skills.combat), 15, 85)
		"mouth": return clampi(o[2] + 15 - int(d.demon * 0.3), 25, 80)
	return o[2]

static func _fill(g: Dictionary, s: String, e: Dictionary) -> String:
	var d := Person.any(g, e.get("who", -1))
	return s.format({"who": Lives.short(d) if d else "Somebody", "sect": Sects.ALL[e.sect].name if e.get("sect", "") else "sect", "n": e.get("n", 0)})

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	var s: Dictionary = CrisisLore.LIST[e.m]
	if e.who >= 0 and Person.any(g, e.who).is_empty(): return {"title": _fill(g, s.title, e), "text": "It has settled itself in the meantime.", "options": [["Good", "", true]]}
	var opts := []
	for i in s.opts.size():
		var o: Array = s.opts[i]
		var x := fx(g, e, i)
		var what := fx_text(g, e, x)
		if o.size() > 2: what = "%d%%: %s. Otherwise: %s" % [odds(g, e, o), what, fx_text(g, e, fx(g, e, i, false))]
		opts.append([_fill(g, o[0], e), Items.cap(what), _pays(g, x)])
	return {"title": _fill(g, s.title, e), "text": _fill(g, s.text, e), "options": opts}

static func choose(g: Dictionary, i: int) -> void:
	var e: Dictionary = g.event
	if e.who >= 0 and Person.any(g, e.who).is_empty():
		g.event = {}
		return
	var o: Array = CrisisLore.LIST[e.m].opts[clampi(i, 0, 2)]
	if not _pays(g, fx(g, e, i)): return
	g.event = {}
	g.heard = g.time
	g.karma.n += 1
	var well := [true]
	_ours(g, func() -> void: if o.size() > 2: well[0] = Rng.chance(g, odds(g, e, o) / 100.0))
	# The words first: afterwards whoever it is about may not be here any more.
	Sim.say(g, _fill(g, o[1] if well[0] else o[3], e), "good" if well[0] else "bad", e.who)
	_ours(g, func() -> void: _do(g, e, fx(g, e, i, well[0])))
	var key: String = e.m + str(i)
	if CrisisLore.ECHO.has(key): g.crisis.later.append({"at": g.time + int(CrisisLore.ECHO[key][0] * Data.DAY), "key": key, "sect": e.sect})

static func _echo(g: Dictionary, x: Dictionary) -> void:
	var c: Array = CrisisLore.ECHO[x.key]
	var e := {"m": "", "who": -1, "sect": x.sect, "n": 0}
	var good: bool = not c[2].keys().any(func(f: String) -> bool: return f == "demon" or c[2][f] is int and c[2][f] < 0)
	Sim.say(g, _fill(g, c[1], e), "good" if good else "bad")
	_ours(g, func() -> void: _do(g, e, c[2]))

static func _do(g: Dictionary, e: Dictionary, x: Dictionary) -> void:
	var why := "What we did when it mattered"
	var d := Person.any(g, e.who)
	for r: String in ["spirit", "rice", "herbs", "meals"]: if x.has(r): g.stock[r] = maxi(0, g.stock[r] + x[r])
	g.fame = maxf(0, g.fame + x.get("fame", 0))
	g.virtue = clampf(g.virtue + x.get("virtue", 0), -100, 100)
	for y: Array in x.get("yoke", []): Karma.yoke(g, y[0], y[1], y[2])
	for o: Dictionary in Person.everyone(g):
		if x.has("mood"): Person.feel(g, o, why, x.mood, 5)
		if x.has("demon"): o.demon = clampf(o.demon + x.demon, 0, 90)
		if x.has("awe"): o.insight = minf(100, o.insight + x.awe)
		if x.has("loyal"): Lives.loyalty(g, o, x.loyal, why)
		if x.has("drain"): o.qi = 0.0
	if e.sect and g.sects.has(e.sect):
		if x.has("rel"): Sects.change(g, e.sect, x.rel, why)
		if x.has("power"): g.sects[e.sect].power += x.power
		if x.has("war"): War.declare(g, e.sect, "them")
	var others: Array = g.disciples.filter(func(o: Dictionary) -> bool: return o.id != e.who and not Myself.is_me(o))
	if x.has("sick"): for o: Dictionary in _some(g, others, x.sick): Climate.sicken(g, o, "chill")
	if x.has("hurt"): for o: Dictionary in _some(g, others, x.hurt): o.hp = maxf(4, o.hp * 0.3)
	if d:
		if x.has("own"): d.insight = minf(100, d.insight + x.own)
		if x.has("own_calm"): d.demon = 0.0
		if x.has("own_loyal"): Lives.loyalty(g, d, x.own_loyal, why)
		if x.has("scar"): Person.scar(g, d, x.scar)
		if x.has("sealed"):
			d.stage = maxi(1, d.stage - 1)
			d.qi = 0.0
			d.hp = minf(d.hp, Person.max_hp(d))
		if e.m == "mouth": g.fx.append({"kind": "broke" if x.has("gone") else "rise", "pos": d.pos, "who": d.id, "el": "water", "big": true})
	if x.has("split"):
		# Those who go are the ones who liked it least here.
		others.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.loyal < b.loyal)
		for o: Dictionary in others.filter(func(p: Dictionary) -> bool: return p.partner < 0).slice(0, x.split): _part(g, o, "", "friend")
	if d and x.has("gone"):
		if x.gone == "dies": Person.remove(g, d, true)
		else: _part(g, d, e.sect if e.m == "demand" else "", x.gone)
	for i in x.get("gain", 0):
		var p := Person.create(g, Vector2(World.center(g)))
		if x.has("gifted"):
			var el: String = Rng.pick(g, Data.ELS)
			p.roots[el] = maxi(p.roots[el], Rng.i(g, 72, 88))
		Admission.join(g, p)

static func _part(g: Dictionary, d: Dictionary, sect: String, mood: String) -> void:
	Saga.leave(g, d, sect, mood)
	Person.remove(g, d, false)

static func _some(g: Dictionary, from: Array, n: int) -> Array:
	var left := from.duplicate()
	var out := []
	while left and out.size() < n: out.append(left.pop_at(Rng.i(g, 0, left.size() - 1)))
	return out
