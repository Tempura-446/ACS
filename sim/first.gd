class_name First
## The first days 开山头几日: three founders with a past who do not agree, somebody wounded at dusk, whoever hunts them, and one
## wonder at sunrise. Begun by Main for a new game only. Who they are is drawn anew each time.
##
## g.first: on, rng, who {a, b, c: id}, past {a, b, c: key}, flags [..], next (index into the order), stranger {key, person},
## fight {next_raid, raids} while the dogs are here, seen [scenes]

static func begin(g: Dictionary) -> void:
	g.first = {"on": true, "rng": hash(int(g.seed) * 107 + 3401) & 0xffffffff, "who": {}, "past": {}, "flags": [], "next": 0, "stranger": {}, "fight": {}, "seen": []}
	var three: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not Myself.is_me(d)).slice(0, 3)
	if three.size() < 3:
		g.first.on = false
		return
	_ours(g, func() -> void:
		for i in 3:
			var part: String = "abc"[i]
			var d: Dictionary = three[i]
			var k: String = Rng.pick(g, FirstLore.FOUNDERS[part].keys())
			var f: Array = FirstLore.FOUNDERS[part][k]
			g.first.who[part] = d.id
			g.first.past[part] = k
			d.traits = f[1].duplicate()
			for el: String in Data.ELS: d.roots[el] = mini(d.roots[el], 45)
			d.roots[f[2]] = Rng.i(g, 84, 94) if part == "c" else Rng.i(g, 62, 76)
			d.skills[f[3]] = maxf(d.skills[f[3]], 5.0)
			# Their past goes on where Cast tells it, once they trust the master.
			Cast.of(g, d).k = k
		_bond(g, "a", "b", -14)
		_bond(g, "b", "c", 16)
		var s: String = Rng.pick(g, FirstLore.STRANGERS.keys())
		var x: Array = FirstLore.STRANGERS[s]
		var p := Person.create(g, Vector2(World.center(g)))
		p.traits = x[4].duplicate()
		p.stage = x[1]
		p.roots[x[2]] = maxi(p.roots[x[2]], 78)
		p.law = Steward.best_law(p)
		p.skills[x[3]] = maxf(p.skills[x[3]], 7.0)
		p.demon = x[5]
		p.hp = Person.max_hp(p) * 0.6
		g.first.stranger = {"key": s, "person": p})
	# Nothing else speaks while this is told.
	g.next_event = maxi(g.next_event, int(4.2 * Data.DAY))
	if g.karma.has("next"): g.karma.next = maxi(g.karma.next, int(4.6 * Data.DAY))

static func on(g: Dictionary) -> bool: return g.has("first") and g.first.on

static func _ours(g: Dictionary, what: Callable) -> void:
	var keep: int = g.rng
	g.rng = g.first.rng
	what.call()
	g.first.rng = g.rng
	g.rng = keep

static func who(g: Dictionary, part: String) -> Dictionary: return Person.any(g, int(g.first.who.get(part, -1)))

static func _bond(g: Dictionary, x: String, y: String, v: float) -> void:
	var a := who(g, x)
	var b := who(g, y)
	if a and b: Person.change_bond(g, a, b, v)

static func has(g: Dictionary, flag: String) -> bool: return flag in g.first.flags

## Which scene comes next, "" when all has been told.
static func scene(g: Dictionary) -> String:
	match int(g.first.next):
		0: return "gate"
		1: return "words"
		2: return "stranger"
		3: return "night" if has(g, "in") else "alone"
		4: return "stone"
		5: return "wakes" if has(g, "in") and not has(g, "sold") else "token"
		6: return "name"
	return ""

## Whether everybody it is about is still here.
static func _whole(g: Dictionary) -> bool:
	return ["a", "b", "c"].all(func(p: String) -> bool: return not who(g, p).is_empty())

static func step(g: Dictionary) -> void:
	if not g.has("first"): return
	if g.first.fight and g.enemies.is_empty() and not g.raiding: _after(g)
	if not on(g): return
	if g.event or g.trib or g.bout or g.enemies or War.on(g) or Roam.here(g): return
	var k := scene(g)
	if k == "" or not _whole(g):
		g.first.on = false
		return
	if g.time < FirstLore.SCENES[k].at * Data.HOUR: return
	# The sun comes up only once a day, and strangers only at dusk: whoever was late waits for the hour, but not for ever.
	if k == "stone" and Brain.hour(g) > 8 and g.time < 100 * Data.HOUR: return
	# The last one waits until no attack is near.
	if k == "name" and (g.next_raid - g.time < Data.DAY or Brain.hour(g) < 6 or Brain.hour(g) > 11): return
	g.event = {"id": "first", "m": k}

## The dogs do not count as an attack on the sect: the first real one comes when it would have come.
static func _after(g: Dictionary) -> void:
	for k: String in g.first.fight: g[k] = g.first.fight[k]
	g.first.fight = {}
	g.raid_warned = false

static func _fight(g: Dictionary, n: int) -> void:
	g.first.fight = {"next_raid": g.next_raid, "raids": g.raids, "raid_kind": g.raid_kind, "raid_sect": g.raid_sect, "fame": g.fame}
	g.raid_beast = "Ash wolf"
	g.raid_kind = "beast"
	g.band = {"kind": "beast", "seen": true, "next": 0, "waves": 0, "woken": false}
	Battle.begin(g)
	Bastion.begin(g)
	var said: int = g.log.size()
	Combat._spawn(g, "beast")
	g.log = g.log.slice(0, said)
	Combat._brace(g)
	g.enemies = g.enemies.slice(0, 1)
	var one: Dictionary = g.enemies[0]
	one.hp = 22.0 + 2.0 * g.time / Data.DAY
	one.max_hp = one.hp
	one.atk *= 0.6
	for i in n - 1:
		var e: Dictionary = one.duplicate(true)
		e.id = g.next_id
		g.next_id += 1
		e.pos += Vector2(0.4 * (i + 1), 0.3)
		g.enemies.append(e)
	Sim.say(g, "Grey dogs come through the broken gate." if n > 1 else "A grey dog comes through the broken gate.", "bad")

# --- on the card ---

static func _fill(g: Dictionary, s: String) -> String:
	var m := {}
	for p: String in ["a", "b", "c"]:
		var d := who(g, p)
		m[p] = Lives.short(d) if d else "Somebody"
		m["l" + p] = FirstLore.FOUNDERS[p][g.first.past[p]][0] % d.get("name", "Somebody")
	m.n = Lives.short(g.first.stranger.person)
	return s.format(m)

static func fx_text(g: Dictionary, x: Dictionary) -> String:
	var out := []
	for f: String in x:
		match f:
			"spirit", "wood", "stone", "herbs", "meals": out.append("%s %+d" % [Data.RES_NAME[f].to_lower(), x[f]])
			"fame": out.append("fame %+d" % x[f])
			"virtue": out.append("virtue %+d" % x[f])
			"insight": out.append("everyone's insight %+d" % x[f])
			"demon": out.append("everyone's inner demon %+d" % x[f])
			"mood": out.append("everybody's mood %+d" % x[f])
			"own": out.append("%s's insight %+d" % [Lives.short(who(g, "c")), x[f]])
			"ownmood": out.append("%s's mood %+d" % [Lives.short(who(g, "c")), x[f]])
			"bonds": out.append("all bonds %+d" % x[f])
			"side": out.append("%s will remember it" % Lives.short(who(g, x[f])))
			"gift": out.append("%s: %s, for life" % [Lives.short(who(g, "c")), Data.TRAITS[x[f]][0].to_lower()])
			"fight": out.append("a fight at the gate")
			"join": out.append("%s joins the sect" % Lives.short(g.first.stranger.person))
	return Items.cap(", ".join(out)) if out else "Nothing happens"

static func _low(g: Dictionary, s: String) -> String:
	return s if s.begins_with(Lives.short(who(g, "c"))) else s.left(1).to_lower() + s.substr(1)

## How likely an answer is to go well: a path that was swept, or a slip of jade in the sleeve, make it likelier.
static func odds(g: Dictionary, k: String, o: Array) -> int:
	return o[3] + (35 if k == "night" and has(g, "hidden") or k == "stone" and has(g, "slip") else 0)

static func _pays(g: Dictionary, x: Dictionary) -> bool:
	return ["wood", "stone", "herbs", "meals"].all(func(r: String) -> bool: return g.stock[r] + minf(0, x.get(r, 0)) >= 0)

static func view(g: Dictionary) -> Dictionary:
	var k: String = g.event.m
	var s: Dictionary = FirstLore.SCENES[k]
	var text: String = FirstLore.STRANGERS[g.first.stranger.key][0] if k == "wakes" else s.text
	var opts := []
	for o: Array in s.opts:
		var what := fx_text(g, o[1])
		if o.size() > 3: what = "%d%%: %s. Otherwise: %s" % [odds(g, k, o), _low(g, what), _low(g, fx_text(g, o[4]))]
		opts.append([_fill(g, o[0]), what, _pays(g, o[1])])
	return {"title": s.title, "text": _fill(g, text), "options": opts}

static func choose(g: Dictionary, i: int) -> void:
	var k: String = g.event.m
	var s: Dictionary = FirstLore.SCENES[k]
	var o: Array = s.opts[clampi(i, 0, s.opts.size() - 1)]
	if not _pays(g, o[1]): return
	g.event = {}
	g.heard = g.time
	g.first.next += 1
	g.first.seen.append(k)
	var luck := [true]
	_ours(g, func() -> void: if o.size() > 3: luck[0] = Rng.chance(g, odds(g, k, o) / 100.0))
	_ours(g, func() -> void: _do(g, o[1] if luck[0] else o[4]))
	Sim.say(g, _fill(g, o[2] if luck[0] else o[5]), "good" if luck[0] and o[1].get("virtue", 0) >= 0 else "bad")
	if k == "stone":
		var c := who(g, "c")
		g.fx.append({"kind": "ascend", "pos": c.pos, "who": c.id})
	if scene(g) == "": g.first.on = false

static func _do(g: Dictionary, x: Dictionary) -> void:
	for r: String in ["spirit", "wood", "stone", "herbs", "meals"]: g.stock[r] = maxi(0, g.stock[r] + x.get(r, 0))
	g.fame = maxf(0, g.fame + x.get("fame", 0))
	g.virtue = clampf(g.virtue + x.get("virtue", 0), -100, 100)
	for f: String in x.get("flag", "").split(" ", false): g.first.flags.append(f)
	var c := who(g, "c")
	for d: Dictionary in Person.everyone(g):
		if x.has("insight"): d.insight = clampf(d.insight + x.insight, 0, 100)
		if x.has("demon"): d.demon = clampf(d.demon + x.demon, 0, 90)
		if x.has("mood"): Person.feel(g, d, "The first days on the mountain", x.mood, 2)
	if x.has("own"): c.insight = minf(100, c.insight + x.own)
	if x.has("ownmood"): Person.feel(g, c, "It was in my hand", x.ownmood, 2)
	if x.has("bonds"): for p: Array in [["a", "b"], ["b", "c"], ["a", "c"]]: _bond(g, p[0], p[1], x.bonds)
	if x.has("side"):
		for p: String in ["a", "b"]:
			var d := who(g, p)
			if x.side == "c": continue
			Lives.loyalty(g, d, 8 if p == x.side else -5, "The master took my side" if p == x.side else "The master took the other side")
		if x.side == "c":
			c.insight = minf(100, c.insight + 8)
			Lives.loyalty(g, c, 6, "The master asked me first")
	if x.has("gift") and not c.traits.has(x.gift):
		c.traits.append(x.gift)
		Mind.remember(g, c, "pride", "I held the shadow of a sword", 10)
	if x.has("join"):
		var d: Dictionary = g.first.stranger.person
		Admission.join(g, d)
		Mind.remember(g, d, "master", "They carried me in, and did not ask", 9)
		Lives.loyalty(g, d, 12, "They took me in")
	if x.has("fight"): _fight(g, x.fight)
