class_name Spells
## Spells 神通: what a person can do from where they stand, by will alone. Everyone learns a few as they rise, and the
## master says where they fall. Each takes force 法力, which comes back with rest. Talismans are the master's own work and
## need no aim; a spell belongs to whoever learned it, and is as good as they are.

const FULL := 100.0
const SLOTS := [2, 4, 7, 10]  ## the stage at which each new spell can be learned
const WAIT := 3  ## days before someone who is not told chooses by themselves
const NEAR := 6.0  ## tiles a rain falls on

## aim: ground, ours (one of us at home), foe (someone attacking), place (on the World map), held (a prisoner).
const KINDS := {
	"rain": {"name": "Call rain", "han": "唤雨", "el": "water", "aim": "ground", "force": 40, "does": "Everything planted within six tiles grows by %d%%", "by": 14.0},
	"spring": {"name": "Hand of spring", "han": "回春", "el": "wood", "aim": "ours", "force": 35, "does": "Heals one of us by %d%% of their health, and gets them back on their feet", "by": 34.0},
	"unseen": {"name": "Walk unseen", "han": "隐身", "el": "water", "aim": "ours", "force": 45, "does": "For %d hours no enemy sees them, and a journey they are on goes better", "by": 14.0},
	"fold": {"name": "Fold the ground", "han": "缩地", "el": "earth", "aim": "ground", "force": 30, "does": "They stand somewhere else at once, with everyone within %d steps of them", "by": 2.0},
	"bolt": {"name": "Thunder in the palm", "han": "掌心雷", "el": "metal", "aim": "foe", "force": 30, "does": "One enemy takes %d%% of their ordinary blow", "by": 300.0},
	"flame": {"name": "True fire", "han": "三昧真火", "el": "fire", "aim": "foe", "force": 45, "does": "Everyone around that enemy burns for %d%% of an ordinary blow", "by": 170.0},
	"hold": {"name": "Stand still", "han": "定身", "el": "earth", "aim": "foe", "force": 35, "does": "One enemy cannot move for %d breaths. A captain shakes it off in half the time", "by": 4.0},
	"letter": {"name": "Flying message", "han": "传音", "el": "wood", "aim": "place", "force": 30, "does": "A sect warms to us by %d, and a village believes a little more", "by": 4.0},
	"eye": {"name": "Eye of a thousand miles", "han": "千里眼", "el": "metal", "aim": "place", "force": 45, "does": "Shows a place lost in the mist, or finds something new to look for %d days sooner", "by": 4.0},
	"soul": {"name": "Search a soul", "han": "搜魂", "el": "fire", "aim": "held", "force": 60, "does": "A prisoner hides nothing any more. It breaks something in them, and something in us", "by": 0.0},
}

static func fresh(d: Dictionary) -> void:
	for k: Array in [["spells", {}], ["force", FULL], ["unseen", 0], ["spell_at", 0]]: if not d.has(k[0]): d[k[0]] = k[1] if not k[1] is Dictionary else {}

static func room_for(d: Dictionary) -> int:
	return SLOTS.filter(func(s: int) -> bool: return d.stage >= s).size()

static func can_learn(d: Dictionary) -> bool:
	return d.spells.size() < room_for(d)

## Three that would suit them. The same three until one is taken.
static func offers(g: Dictionary, d: Dictionary) -> Array:
	var el: String = Data.LAWS[d.law].el if d.law else ""
	var dark: bool = d.path == "crooked" or Demonic.openly(d) or g.virtue <= -15
	var free: Array = KINDS.keys().filter(func(k: String) -> bool: return not d.spells.has(k) and (k != "soul" or d.stage >= 4 and (dark or d.stage >= 7)))
	var score := {}
	for k: String in free: score[k] = absi(hash("%d %s %d" % [d.id, k, d.spells.size()])) % 100 + (45 if KINDS[k].el == el else 0) + (30 if k == "soul" and dark else 0)
	free.sort_custom(func(a: String, b: String) -> bool: return score[a] > score[b])
	return free.slice(0, 3)

static func learn(g: Dictionary, d: Dictionary, k: String) -> bool:
	if not can_learn(d) or not offers(g, d).has(k): return false
	d.spells[k] = 0
	d.spell_at = 0
	d.force = FULL
	g.fx.append({"kind": "rise", "pos": d.pos, "who": d.id, "el": KINDS[k].el, "big": false})
	Mind.remember(g, d, "pride", "The first time I did it, nobody saw. The second time I made sure", 6)
	Sim.say(g, "%s has learned a spell: %s." % [d.name, KINDS[k].name], "good", d.id)
	return true

# --- how good it is ---

static func power(d: Dictionary, k: String) -> float:
	return 0.8 + 0.2 * Person.realm(d) + minf(0.4, d.spells.get(k, 0) * 0.02) + (0.2 if d.law and Data.LAWS[d.law].el == KINDS[k].el else 0.0) + maxf(0.0, Stats.edge(d, "sense")) * 0.01

static func does(d: Dictionary, k: String) -> String:
	var s: String = KINDS[k].does
	return s % reach(d, k) if "%d" in s else s

## The number a spell's words speak of, for this person.
static func reach(d: Dictionary, k: String) -> int:
	return roundi(KINDS[k].by * power(d, k))

## Everyone at home who knows this and could do it now, the best of them first.
static func who(g: Dictionary, k: String) -> Array:
	var out: Array = g.disciples.filter(func(d: Dictionary) -> bool: return problem(d, k) == "")
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return power(a, k) > power(b, k))
	return out

static func problem(d: Dictionary, k: String) -> String:
	if not d.spells.has(k): return "They do not know this spell"
	if d.downed: return "They are down"
	if Golden.hidden(d): return "They are behind a closed door"
	if d.force < KINDS[k].force: return "Not enough force: %d of %d" % [int(d.force), KINDS[k].force]
	return ""

# --- where it falls ---

## What a finger at this spot of the valley means for a spell: {"pos"} or {"id"}, or {} when there is nothing there.
static func target(g: Dictionary, k: String, at: Vector2) -> Dictionary:
	var them: Array = {"ours": g.disciples, "foe": g.enemies, "held": g.cell}.get(KINDS[k].aim, [])
	if KINDS[k].aim == "ground": return {"pos": at}
	var best := {}
	var near := 2.2
	for x: Dictionary in them:
		if (x.pos as Vector2).distance_to(at) >= near: continue
		near = x.pos.distance_to(at)
		best = {"id": x.id}
	return best

static func _of(list: Array, id: int) -> Dictionary:
	for x: Dictionary in list: if x.id == id: return x
	return {}

static func aim_problem(g: Dictionary, d: Dictionary, k: String, aim: Dictionary) -> String:
	var no := problem(d, k)
	if no: return no
	match KINDS[k].aim:
		"ground":
			if not aim.has("pos"): return "Choose a spot"
			var p := Vector2i((aim.pos as Vector2).floor())
			if p.x < 0 or p.y < 0 or p.x >= g.w or p.y >= g.h: return "Choose a spot"
			if k == "fold" and not World.reachable(g, p.x, p.y): return "Nobody can stand there"
			if k == "rain" and _under(g, aim.pos).is_empty(): return "Nothing is growing here"
		"ours":
			var o := _of(g.disciples, aim.get("id", -1))
			if o.is_empty(): return "Choose one of us"
			if k == "spring" and o.hp >= Person.max_hp(o) * 0.98: return "They are not hurt"
			if k == "unseen" and o.unseen > g.time + 2 * Data.HOUR: return "Nobody can see them as it is"
		"foe": if _of(g.enemies, aim.get("id", -1)).is_empty(): return "Choose an enemy"
		"held":
			var p := Captives.find(g, aim.get("id", -1))
			if p.is_empty(): return "Choose a prisoner"
			if p.searched: return "There is nothing left to find"
		"place":
			var s := Region.site(g, aim.get("site", -1))
			if s.is_empty(): return "Choose a place"
			if k == "eye": return "They have only just looked there" if s.known and (s.kind == "seat" or s.ready <= g.time) else ""
			if s.kind not in ["seat", "village"] or not s.known: return "Nobody lives there to read it"
			if s.get("wrote", -Data.DAY) > g.time - Data.DAY: return "They had a message only today"
	return ""

static func _under(g: Dictionary, at: Vector2) -> Array:
	return g.rooms.filter(func(r: Dictionary) -> bool: return r.done and r.type in ["field", "garden"] and r.growth >= 0 and r.growth < 1 and Vector2(World.room_rect(r).get_center()).distance_to(at) <= NEAR)

static func cast(g: Dictionary, d: Dictionary, k: String, aim: Dictionary) -> bool:
	if aim_problem(g, d, k, aim): return false
	var n := power(d, k)
	var at: Vector2 = aim.get("pos", d.pos)
	d.force -= KINDS[k].force
	match k:
		"rain":
			for r: Dictionary in _under(g, at): r.growth = minf(1, r.growth + reach(d, k) / 100.0)
			g.fx.append({"kind": "rain", "pos": at})
		"spring":
			var o := _of(g.disciples, aim.id)
			at = o.pos
			o.hp = minf(Person.max_hp(o), o.hp + Person.max_hp(o) * reach(d, k) / 100.0)
			if o.hp >= Person.max_hp(o) * 0.3: o.downed = false
			if o.id != d.id:
				Person.change_bond(g, d, o, 5)
				Mind.remember(g, o, "saved", "%s's hand on my back, and it stopped hurting" % Lives.short(d), 5, d.id)
		"unseen":
			var o := _of(g.disciples, aim.id)
			at = o.pos
			o.unseen = g.time + reach(d, k) * Data.HOUR
		"fold":
			var to := Vector2(Vector2i(at.floor()))
			var from: Vector2 = d.pos
			for o: Dictionary in g.disciples:
				if o.id != d.id and (o.downed or o.pos.distance_to(from) > reach(d, k)): continue
				var spot: Vector2 = to + (o.pos - from).limit_length(1.0).round()
				o.pos = spot if World.reachable(g, int(spot.x), int(spot.y)) else to
				if o.task.get("kind", "") in ["fight", "flee"]: o.task.path = []
				else: o.task = {}
			at = to
		"bolt":
			var e := _of(g.enemies, aim.id)
			at = e.pos
			g.fx.append({"pos": d.pos, "to": e.pos, "kind": "bolt"})
			Combat._hit_enemy(g, e, Person.attack(d) * reach(d, k) / 100.0, d, "metal")
		"flame":
			at = _of(g.enemies, aim.id).pos
			g.fx.append({"pos": d.pos, "to": at, "kind": "bolt", "el": "fire"})
			for e: Dictionary in g.enemies.duplicate(): if e.pos.distance_to(at) < 2.6: Combat._hit_enemy(g, e, Person.attack(d) * reach(d, k) / 100.0, d, "fire")
		"hold":
			var e := _of(g.enemies, aim.id)
			at = e.pos
			g.fx.append({"pos": d.pos, "to": at, "kind": "bolt", "el": "earth"})
			e.cool = maxi(0, e.cool) + roundi(12 * reach(d, k) * (0.5 if e.get("captain", false) else 1.0))
			e.still = g.time + roundi(12 * reach(d, k) * (0.5 if e.get("captain", false) else 1.0))
		"letter":
			var s := Region.site(g, aim.site)
			s.wrote = g.time
			if s.sect:
				Sects.change(g, s.sect, reach(d, k), "A message on the wind")
				Sim.say(g, "%s spoke to the wind, and the %s heard every word." % [d.name, Sects.ALL[s.sect].name], "good", d.id)
			else:
				Faith.warm(g, s, 6.0 * n)
				Sim.say(g, "%s spoke to the wind, and %s heard every word." % [d.name, s.name], "good", d.id)
		"eye":
			var s := Region.site(g, aim.site)
			if s.known: s.ready -= reach(d, k) * Data.DAY
			s.known = true
			Sim.say(g, "%s closed both eyes and saw %s, as if from the next hill." % [d.name, s.name], "good", d.id)
		"soul": Captives.search(g, d, aim.id)
	d.spells[k] = d.spells.get(k, 0) + 1
	g.casts += 1
	Person.learn(d, "arts", 0.6)
	if k != "soul" and KINDS[k].aim != "place": g.fx.append({"pos": at, "kind": "art", "text": KINDS[k].name, "el": KINDS[k].el, "power": "mend" if KINDS[k].aim == "ours" else "sweep"})
	return true

# --- by themselves ---

static func hourly(g: Dictionary) -> void:
	for d: Dictionary in Person.everyone(g):
		var kind: String = d.task.get("kind", "")
		d.force = minf(FULL, d.force + (5.0 if kind in ["sleep", "meditate"] else 2.0) * (1.0 + 0.1 * Person.realm(d)))
	for d: Dictionary in g.disciples:
		if can_learn(d) and (not d.spell_at or g.time >= d.spell_at) and offers(g, d):
			if not d.spell_at: d.spell_at = g.time + WAIT * Data.DAY
			elif g.time >= d.spell_at: learn(g, d, offers(g, d)[0])
		if g.enemies or d.task.get("kind", "") == "sleep": continue
		# Whoever has force to spare does not wait to be told.
		if problem(d, "spring") == "":
			for o: Dictionary in g.disciples:
				if not o.downed or not Rng.chance(g, 0.3): continue
				cast(g, d, "spring", {"id": o.id})
				break
		if d.force >= 95 and problem(d, "rain") == "" and Rng.chance(g, 0.08):
			for r: Dictionary in g.rooms:
				if r.type != "field" or not r.done or r.growth < 0.15 or r.growth > 0.8: continue
				cast(g, d, "rain", {"pos": Vector2(World.room_rect(r).get_center())})
				break

## In a battle that runs by itself, one of ours at a time casts what the moment asks for.
static func lead(g: Dictionary, ours: Array) -> void:
	if g.enemies.is_empty(): return
	var head := Battle.chief(g)
	for d: Dictionary in ours:
		for o: Dictionary in g.disciples: if problem(d, "spring") == "" and (o.downed or o.hp < Person.max_hp(o) * 0.4) and cast(g, d, "spring", {"id": o.id}): return
		if head and head.cool < 6 and problem(d, "hold") == "" and cast(g, d, "hold", {"id": head.id}): return
		for e: Dictionary in g.enemies: if problem(d, "flame") == "" and g.enemies.filter(func(x: Dictionary) -> bool: return x.pos.distance_to(e.pos) < 2.6).size() >= 2 and cast(g, d, "flame", {"id": e.id}): return
		if problem(d, "bolt") == "" and cast(g, d, "bolt", {"id": (head if head else g.enemies[0]).id}): return

static func hidden(g: Dictionary, d: Dictionary) -> bool:
	return d.get("unseen", 0) > g.time
