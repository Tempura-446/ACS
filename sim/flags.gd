class_name Flags
## Formations drawn on the ground with flags 阵旗. Flags close enough to one another join into one figure. What elements
## they have decides what it does; how they stand decides how well. Lit, a formation burns spirit stones.
## The flags of whoever owns the ground lie in g.flags; on another sect's mountain those are theirs (see War).

const LINK := 9.5  ## tiles between two flags of one figure
const APART := 3.0  ## and no closer than this
const COST := {"stone": 6, "spirit": 2}
const MEND := {"stone": 2, "spirit": 1}
const HOLD := 60.0  ## what it takes to pull one down
const BURN := 6  ## hours one filling lasts
const PATTERNS := {
	"five": {"name": "Five Elements Great Formation", "han": "五行大阵", "need": {"wood": 1, "fire": 1, "earth": 1, "metal": 1, "water": 1}, "text": "Half of everything the others do."},
	"kill": {"name": "Killing Ground", "han": "绝杀阵", "need": {"metal": 2, "fire": 1}, "text": "Blades of light cut whoever comes inside."},
	"thunder": {"name": "Thunder Call", "han": "引雷阵", "need": {"fire": 2, "wood": 1}, "text": "Lightning strikes the strongest enemy inside, again and again."},
	"wall": {"name": "Thick Earth Formation", "han": "厚土阵", "need": {"earth": 2, "metal": 1}, "text": "Our people inside take less from every blow, and the ground holds the enemy's feet."},
	"mist": {"name": "Lost Path Mist", "han": "迷踪阵", "need": {"water": 2, "wood": 1}, "text": "Attackers inside walk slowly, and in circles."},
	"spring": {"name": "Qi Gathering Formation", "han": "聚灵阵", "need": {"wood": 1, "earth": 1, "water": 1}, "text": "Qi flows faster for whoever meditates inside, and wounds close by themselves."},
}
const SIDE := {"wood": Vector2(1, 0), "fire": Vector2(0, 1), "metal": Vector2(-1, 0), "water": Vector2(0, -1)}
const SIDE_NAME := {"wood": "east", "fire": "south", "metal": "west", "water": "north", "earth": "anywhere"}
const THEIRS := {"wood": "mist", "water": "mist", "fire": "thunder", "metal": "kill", "earth": "wall"}

static var _key := 0
static var _kept: Array = []

static func fresh(g: Dictionary) -> void:
	for k: Array in [["flags", []], ["flag_auto", true], ["met", []]]: if not g.has(k[0]): g[k[0]] = k[1]

static func open(g: Dictionary) -> bool:
	return g.goal >= 8

static func limit(g: Dictionary) -> int:
	return mini(14, 5 + int(g.goal >= 12) * 2 + int(g.goal >= 18) * 2 + 2 * Halls.holders(g, "arraymaster").size() + int(Beasts.has_form(g, "chart")))

static func at(g: Dictionary, p: Vector2i) -> Dictionary:
	for f: Dictionary in g.get("flags", []): if f.x == p.x and f.y == p.y: return f
	return {}

static func where(f: Dictionary) -> Vector2:
	return Vector2(f.x, f.y)

## "" when a flag can stand here.
static func problem(g: Dictionary, p: Vector2i) -> String:
	if not open(g): return "Not learned yet"
	if War.on(g): return "Not here"
	if g.flags.size() >= limit(g): return "We can hold %d flags at once" % limit(g)
	if not World.reachable(g, p.x, p.y) or World.room_at(g, p) or not Below.at(g, p).is_empty() or not World.wonder_at(g, p).is_empty() or g.post == p or g.walls.has(p) or not Sim.decor_at(g, p).is_empty() or not Aegis.at(g, p).is_empty(): return "Nothing can stand here"
	for f: Dictionary in g.flags: if where(f).distance_to(Vector2(p)) < APART: return "Too close to another flag"
	return ""

## What one more flag here would make: the figure it would belong to, or {}.
static func would(g: Dictionary, el: String, p: Vector2i) -> Dictionary:
	var more: Array = g.flags.filter(func(f: Dictionary) -> bool: return not f.down) + [{"id": -7, "el": el, "x": p.x, "y": p.y, "down": false, "until": 0}]
	for x: Dictionary in _find({"flags": more, "vein": g.vein, "w": g.w}): if -7 in x.ids: return x
	return {}

static func plant(g: Dictionary, el: String, p: Vector2i) -> Dictionary:
	var f := {"id": g.next_id, "el": el, "x": p.x, "y": p.y, "hold": HOLD, "down": false, "until": 0, "auto": false}
	g.next_id += 1
	# A flag added to a lit figure burns with the rest of it.
	for o: Dictionary in g.flags: if where(o).distance_to(where(f)) <= LINK and o.until > g.time: f.merge({"until": o.until, "auto": o.auto}, true)
	g.flags.append(f)
	return f

static func remove(g: Dictionary, f: Dictionary) -> void:
	g.flags.erase(f)

# --- figures ---

## Every figure on this ground: {flags, hull, mid, kind, power, why, eye, lit}. Those of fewer than three flags do nothing.
static func figures(g: Dictionary) -> Array:
	if g.get("flags", []).is_empty(): return []
	var key: int = hash([g.flags.map(func(f: Dictionary) -> Array: return [f.id, f.el, f.x, f.y, f.down]), g.seed, g.w])
	if key != _key:
		_key = key
		_kept = _find(g)
	for x: Dictionary in _kept:
		# The flags themselves are looked up each time: a loaded game has the same ones, but not the same dictionaries.
		x.flags = g.flags.filter(func(f: Dictionary) -> bool: return f.id in x.ids)
		x.lit = x.flags.any(func(f: Dictionary) -> bool: return f.until > g.time)
	return _kept

static func _find(g: Dictionary) -> Array:
	var left: Array = g.flags.filter(func(f: Dictionary) -> bool: return not f.down)
	var out := []
	while left:
		var some := [left.pop_back()]
		var i := 0
		while i < some.size():
			for f: Dictionary in left.duplicate():
				if where(f).distance_to(where(some[i])) > LINK: continue
				some.append(f)
				left.erase(f)
			i += 1
		if some.size() < 3: continue
		some.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.id < b.id)
		var x := judge(g, some)
		# The eye 阵眼: the flag it can least do without.
		var low := 1e9
		for f: Dictionary in some:
			var rest := some.filter(func(o: Dictionary) -> bool: return o != f)
			var v: float = judge(g, rest).worth if rest.size() >= 3 else -0.1 * _reach(f, x.mid)
			if v < low:
				low = v
				x.eye = f.id
		x.ids = some.map(func(f: Dictionary) -> int: return f.id)
		out.append(x)
	return out

static func _reach(f: Dictionary, mid: Vector2) -> float:
	return where(f).distance_to(mid)

static func kind_of(some: Array) -> String:
	var n := {}
	for f: Dictionary in some: n[f.el] = n.get(f.el, 0) + 1
	var best := ""
	var top := 0.0
	for k: String in PATTERNS:
		var need: Dictionary = PATTERNS[k].need
		if need.keys().any(func(e: String) -> bool: return n.get(e, 0) < need[e]): continue
		# The one that most of these flags belong to.
		var mine: float = need.keys().reduce(func(v: int, e: String) -> int: return v + n[e], 0) / float(some.size()) + need.size() * 0.01
		if mine > top:
			top = mine
			best = k
	return best

## How well flags stand together, with the reasons.
static func judge(g: Dictionary, some: Array) -> Dictionary:
	var mid: Vector2 = some.reduce(func(v: Vector2, f: Dictionary) -> Vector2: return v + where(f), Vector2.ZERO) / some.size()
	var kind := kind_of(some)
	var hull := Geometry2D.convex_hull(PackedVector2Array(some.map(where)))
	var why := [["%d flags" % some.size(), 14 + 6 * mini(8, some.size())]]
	# Round, like a drum: the gaps between them, seen from the middle.
	var turn: Array = some.map(func(f: Dictionary) -> float: return (where(f) - mid).angle())
	turn.sort()
	var wide := 0.0
	for i in turn.size(): wide = maxf(wide, fposmod(turn[(i + 1) % turn.size()] - turn[i], TAU))
	var even := clampf(1.0 - (wide - TAU / turn.size()) / PI, 0, 1)
	var far: Array = some.map(func(f: Dictionary) -> float: return _reach(f, mid))
	even *= clampf(far.min() / maxf(1, far.max()) + 0.35, 0, 1)
	why.append(["An even ring" if even > 0.75 else "An uneven ring", roundi(even * 30 - 8)])
	# Each element has its own side of the sky.
	var home := 0.0
	for f: Dictionary in some:
		if f.el == "earth": home += 0.6
		elif _reach(f, mid) > 0.5: home += maxf(0, (where(f) - mid).normalized().dot(SIDE[f.el]))
	if roundi(home / some.size() * 28): why.append(["Elements on their own sides", roundi(home / some.size() * 28)])
	# Going round, one element feeds the next, or fights it.
	var ring := some.duplicate()
	ring.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return (where(a) - mid).angle() < (where(b) - mid).angle())
	var flow := 0
	for i in ring.size():
		var a: String = ring[i].el
		var b: String = ring[(i + 1) % ring.size()].el
		if Data.GENERATES[a] == b or Data.GENERATES[b] == a: flow += 1
		elif Data.CONTROLS[a] == b or Data.CONTROLS[b] == a: flow -= 1
	if flow: why.append(["Neighbours feed one another" if flow > 0 else "Neighbours fight one another", clampi(flow * 5, -15, 20)])
	var vein: float = some.reduce(func(v: float, f: Dictionary) -> float: return v + g.vein[f.y * g.w + f.x], 0.0) / some.size()
	if roundi(vein * 22): why.append(["Flags on a ley line", roundi(vein * 22)])
	if far.max() > 9.0: why.append(["Spread thin", -roundi((far.max() - 9.0) * 6)])
	var v := 0
	for w: Array in why: v += w[1]
	var power := clampf(v / 100.0, 0.15, 1.25) if kind else 0.0
	return {"flags": some, "mid": mid, "hull": hull, "kind": kind, "power": power, "why": why, "eye": -1, "lit": false, "ids": [], "worth": power * (1.0 + some.size() * 0.02)}

## The master's hands and the tortoise's back add to what the flags do by themselves.
static func hands(g: Dictionary) -> Array:
	var out := []
	if War.on(g): return out
	var best: float = Halls.holders(g, "arraymaster").reduce(func(v: float, d: Dictionary) -> float: return maxf(v, d.skills.qisense), 0.0)
	if best >= 1: out.append(["Our formation master", roundi(4 + best)])
	if Beasts.has_form(g, "chart"): out.append(["The chart on the tortoise's back", 16])
	if roundi(g.array * 0.15): out.append(["The great formation is tuned", roundi(g.array * 0.15)])
	return out

static func power(g: Dictionary, x: Dictionary) -> float:
	var v := 1.0
	for w: Array in hands(g): v += w[1] / 100.0
	return x.power * v

static func inside(x: Dictionary, p: Vector2) -> bool:
	return x.hull.size() > 3 and Geometry2D.is_point_in_polygon(p, x.hull)

## What this kind of figure gives of one effect: all, half, or nothing.
static func _part(x: Dictionary, kind: String) -> float:
	return 1.0 if x.kind == kind else (0.5 if x.kind == "five" else 0.0)

# --- burning ---

static func price(x: Dictionary) -> int:
	return maxi(1, ceili(x.flags.size() / 3.0))

static func light(g: Dictionary, x: Dictionary, auto := false) -> bool:
	if x.lit or not x.kind or g.stock.spirit < price(x): return false
	Market.spend(g, "Formations", price(x))
	for f: Dictionary in x.flags: f.merge({"until": g.time + BURN * Data.HOUR, "auto": auto}, true)
	x.lit = true
	return true

static func douse(g: Dictionary, x: Dictionary) -> void:
	for f: Dictionary in x.flags: f.until = 0
	x.lit = false

static func broken(g: Dictionary) -> Array:
	return g.flags.filter(func(f: Dictionary) -> bool: return f.down)

static func mend(g: Dictionary, free := false) -> bool:
	var all := broken(g)
	if all.is_empty() or not free and not Sim.can_afford(g, MEND): return false
	if not free: Sim.pay(g, MEND)
	all[0].merge({"down": false, "hold": HOLD, "until": 0}, true)
	return true

## Once an hour: fill what is burning, or let it go dark.
static func hourly(g: Dictionary) -> void:
	for x: Dictionary in figures(g):
		if not x.lit: continue
		var left := 0
		for f: Dictionary in x.flags: left = maxi(left, f.until - g.time)
		if left > Data.HOUR: continue
		if x.flags[0].auto and g.enemies.is_empty(): douse(g, x)
		elif g.stock.spirit >= price(x):
			Market.spend(g, "Formations", price(x))
			for f: Dictionary in x.flags: f.until = g.time + (BURN + 1) * Data.HOUR
		else:
			douse(g, x)
			Sim.say(g, "The %s has gone dark. There are no spirit stones left to feed it." % (PATTERNS[x.kind].name if x.kind else "Formation"), "bad")

# --- in a raid ---

static func alarm(g: Dictionary) -> void:
	if not g.flag_auto or g.band.get("kind", "") == "thief": return
	for x: Dictionary in figures(g):
		if x.kind != "" and light(g, x, true): Sim.say(g, "The flags are lit: %s." % PATTERNS[x.kind].name, "info")

## How well these people remember our flags, 0 to 0.8. Moved flags have to be learned again.
static func known(g: Dictionary, sect: String) -> float:
	var mem: Dictionary = g.sects.get(sect, {}).get("flags", {})
	if mem.is_empty() or g.flags.is_empty() or War.on(g): return 0.0
	var v := 0.0
	for f: Dictionary in g.flags: v += minf(1.0, mem.get(_mark(f), 0.0) * 0.4)
	return minf(0.8, v / g.flags.size())

static func _mark(f: Dictionary) -> String:
	return "%s %d %d" % [f.el, f.x, f.y]

## Where our flags stand now, for someone about to carry it away in their head.
static func marks(g: Dictionary) -> Array:
	return [] if War.on(g) else g.flags.map(_mark)

## Someone who lived here tells a sect what they remember. True when some of it still holds.
static func told(g: Dictionary, sect: String, seen: Array) -> bool:
	if not g.sects.has(sect) or seen.is_empty(): return false
	var mem: Dictionary = g.sects[sect].get("flags", {})
	for k: String in seen: mem[k] = maxf(mem.get(k, 0.0), 1.6)
	g.sects[sect].flags = mem
	return g.flags.any(func(f: Dictionary) -> bool: return _mark(f) in seen)

static func remember(g: Dictionary, sect: String) -> void:
	if not g.sects.has(sect) or War.on(g): return
	var seen: Array = []
	for f: Dictionary in g.flags: if f.get("met", -1) == g.battle.start: seen.append(f)
	var mem: Dictionary = g.sects[sect].get("flags", {})
	for k: String in mem.keys():
		mem[k] *= 0.8
		if mem[k] < 0.15: mem.erase(k)
	for f: Dictionary in seen: mem[_mark(f)] = mem.get(_mark(f), 0.0) + 1.0
	g.sects[sect].flags = mem
	if seen: g.battle.marks.append([g.time - g.battle.start, "They will remember where our flags stood"])

## 1 against beasts; less against people who have walked into it before.
static func _bite(g: Dictionary) -> float:
	return 1.0 if g.raid_kind == "beast" or War.on(g) else 1.0 - 0.6 * known(g, g.raid_sect)

static func ours(g: Dictionary) -> bool:
	return not War.on(g)

## Where the last raids met our people, newest first: {x, y, who}. Flags are worth most there.
static func _meet(g: Dictionary) -> void:
	if g.enemies.is_empty() or War.on(g) or int(g.time) % 5 or g.met and g.met[0].at == g.battle.start: return
	if g.band.get("kind", "") == "thief": return
	for e: Dictionary in g.enemies:
		if not g.disciples.any(func(d: Dictionary) -> bool: return not d.downed and d.pos.distance_to(e.pos) < 2.0): continue
		g.met.push_front({"x": e.pos.x, "y": e.pos.y, "who": g.raid_kind, "at": g.battle.start})
		g.met = g.met.slice(0, 6)
		return

## Every step while there are enemies.
static func step(g: Dictionary) -> void:
	_meet(g)
	if g.get("flags", []).is_empty() or g.enemies.is_empty(): return
	if g.band.get("kind", "") == "thief" and not g.band.get("seen", true): return
	var bite := _bite(g)
	for x: Dictionary in figures(g):
		if not x.lit: continue
		var foes: Array = (g.enemies if ours(g) else g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed)).filter(func(e: Dictionary) -> bool: return inside(x, e.pos))
		if foes: for f: Dictionary in x.flags: f.met = g.battle.start
		var p := power(g, x) * bite
		if ours(g):
			_cut(g, x, foes.duplicate(), p)
			var heal := _part(x, "spring") * p
			if heal: for d: Dictionary in g.disciples: if not d.downed and inside(x, d.pos): d.hp = minf(Person.max_hp(d), d.hp + Person.max_hp(d) * 0.0004 * heal)
		else: _cut_us(g, x, foes, p)
	if ours(g) and int(g.time) % 30 == 0: _breakers(g)

static func _cut(g: Dictionary, x: Dictionary, foes: Array, p: float) -> void:
	var lost := _part(x, "mist") * p
	if lost: for e: Dictionary in foes:
		if e.aim == "away" or e.get("astray", 0) > g.time or not Rng.chance(g, 0.012 * lost): continue
		e.astray = g.time + 26
		e.path = World.path(g, e.pos, Vector2i((x.mid + Vector2.from_angle(Rng.between(g, 0, TAU)) * 4).round()))
	var cut := _part(x, "kill") * p
	if cut and int(g.time) % 24 == 0:
		for e: Dictionary in foes: if g.enemies.has(e): Combat._hit_enemy(g, e, e.max_hp * 0.034 * cut, {}, "metal")
	var bolt := _part(x, "thunder") * p
	if bolt and foes and int(g.time) % 40 == 0:
		var e: Dictionary = foes.filter(func(o: Dictionary) -> bool: return g.enemies.has(o)).reduce(func(a: Variant, b: Dictionary) -> Dictionary: return b if a == null or b.hp > a.hp else a, null) if foes.any(func(o: Dictionary) -> bool: return g.enemies.has(o)) else {}
		if e:
			g.fx.append({"pos": x.mid, "to": e.pos, "kind": "bolt", "el": Flags.by_id(g, x.eye).get("el", "metal")})
			Combat._hit_enemy(g, e, e.max_hp * 0.13 * bolt, {}, "wood")

static func _cut_us(g: Dictionary, x: Dictionary, foes: Array, p: float) -> void:
	var cut := _part(x, "kill") * p
	if cut and int(g.time) % 24 == 0: for d: Dictionary in foes: if not d.downed: d.hp = maxf(1, d.hp - Person.max_hp(d) * 0.028 * cut)
	var bolt := _part(x, "thunder") * p
	if bolt and foes and int(g.time) % 40 == 0:
		var d: Dictionary = foes.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if a.hp > b.hp else b)
		g.fx.append({"pos": x.mid, "to": d.pos, "kind": "bolt"})
		d.hp = maxf(1, d.hp - Person.max_hp(d) * 0.1 * bolt)

## The part of a blow that finds its mark: in the mist of others, some of ours go wide.
static func aim(g: Dictionary, p: Vector2) -> float:
	if g.get("flags", []).is_empty() or ours(g): return 1.0
	var v := 1.0
	for x: Dictionary in figures(g): if x.lit and inside(x, p): v = minf(v, 1.0 - 0.2 * _part(x, "mist") * power(g, x))
	return v

## How fast someone moves there: those the formation was drawn against are slowed.
static func drag(g: Dictionary, p: Vector2, foe: bool) -> float:
	if g.get("flags", []).is_empty() or foe != ours(g): return 1.0
	var v := 1.0
	for x: Dictionary in figures(g):
		if not x.lit or not inside(x, p): continue
		v = minf(v, 1.0 - minf(0.65, (_part(x, "mist") * 0.45 + _part(x, "wall") * 0.25) * power(g, x) * (_bite(g) if foe else 1.0)))
	return v

## What gets through to someone the formation protects.
static func shield(g: Dictionary, p: Vector2, foe: bool) -> float:
	if g.get("flags", []).is_empty() or foe == ours(g): return 1.0
	var v := 1.0
	for x: Dictionary in figures(g): if x.lit and inside(x, p): v = minf(v, 1.0 - minf(0.4, 0.22 * _part(x, "wall") * power(g, x)))
	return v

## Percent of Qi for someone sitting here.
static func flow(g: Dictionary, p: Vector2) -> int:
	if g.get("flags", []).is_empty() or War.on(g): return 0
	var v := 0
	for x: Dictionary in figures(g): if x.lit and inside(x, p): v = maxi(v, roundi(24 * _part(x, "spring") * power(g, x)))
	return v

## A captain who has seen flags before sends someone to pull down the right one. One who has not may send them to the wrong one.
static func _breakers(g: Dictionary) -> void:
	if g.hard == 0 or g.raid_kind == "beast" or not Battle.on(g) or Battle.chief(g).is_empty() or g.battle.foe.get("fled", false): return
	var lit: Array = figures(g).filter(func(x: Dictionary) -> bool: return x.lit and x.kind != "spring" and g.enemies.any(func(e: Dictionary) -> bool: return inside(x, e.pos) or e.pos.distance_to(x.mid) < 11))
	if lit.is_empty(): return
	var most := 1 + int(g.enemies.size() >= 6) + int(g.hard == 2)
	if g.enemies.filter(func(e: Dictionary) -> bool: return e.aim == "flag").size() >= most: return
	var x: Dictionary = lit[0]
	var foe: Dictionary = g.battle.foe
	if foe.get("eye", -1) not in x.ids:
		foe.eye = x.eye if Rng.chance(g, [0.0, 0.4, 0.65][g.hard] + known(g, g.raid_sect) * 0.5) else Rng.pick(g, x.ids)
		Sim.say(g, "Their captain points at one of our flags.", "bad")
	var f: Dictionary = x.flags.filter(func(o: Dictionary) -> bool: return o.id == foe.eye)[0]
	var hand := {}
	for e: Dictionary in g.enemies:
		if e.get("captain", false) or e.aim in ["away", "flag"] or e.get("item", {}): continue
		if hand.is_empty() or e.pos.distance_to(where(f)) < hand.pos.distance_to(where(f)): hand = e
	if hand.is_empty(): return
	hand.merge({"plain": hand.get("plain", hand.aim), "aim": "flag", "flag": f.id, "path": []}, true)
	hand.erase("goal")

static func by_id(g: Dictionary, id: int) -> Dictionary:
	for f: Dictionary in g.get("flags", []): if f.id == id and not f.down: return f
	return {}

## A pull at a flag. True when it has come down.
static func pull(g: Dictionary, f: Dictionary, much: float) -> bool:
	f.hold -= much
	g.fx.append({"pos": where(f), "text": "crack", "kind": "hurt"})
	if f.hold > 0: return false
	var was := {}
	for x: Dictionary in figures(g): if f.id in x.ids: was = {"kind": x.kind, "name": PATTERNS[x.kind].name if x.kind else "", "ids": x.ids, "lit": x.lit}
	f.merge({"down": true, "hold": 0.0}, true)
	if War.on(g): g.battle.marks.append([g.time - g.battle.start, "We pulled down one of their flags"])
	else: g.battle.marks.append([g.time - g.battle.start, "They pulled down our %s flag" % Data.EL_NAME[f.el].to_lower()])
	if was.is_empty() or not was.kind: return true
	var still := figures(g).any(func(x: Dictionary) -> bool: return x.kind == was.kind and x.ids.any(func(i: int) -> bool: return i in was.ids))
	var mine := ours(g)
	if not mine and not still:
		# What they leaned on is gone, and they feel it.
		for e: Dictionary in g.enemies:
			e.atk *= 0.85
			e.cool = maxi(0, e.cool) + 16
	if still: Sim.say(g, ("The %s flag is down. The %s holds, but thinner." if mine else "Their %s flag is down. The %s holds, but thinner.") % [Data.EL_NAME[f.el].to_lower(), was.name], "bad" if mine else "good")
	else: Sim.say(g, ("The %s flag is down, and the %s with it." if mine else "Their %s flag is down, and the %s with it.") % [Data.EL_NAME[f.el].to_lower(), was.name], "bad" if mine else "good")
	return true

# --- on their mountain ---

## The flags another sect has around its gate, better drawn the stronger it is.
static func theirs(g: Dictionary, sect: String) -> void:
	g.flags = []
	var strong: float = g.sects[sect].power / 100.0
	var need: Dictionary = PATTERNS[THEIRS[Sects.ALL[sect].el]].need
	var els := []
	for e: String in need: for i in need[e]: els.append(e)
	if strong > 0.6: els.append(els[0])
	if strong > 0.85: els.append(els[-1])
	var mid := (Mounts.mark(sect, "gate") + Mounts.mark(sect, "hall")) / 2
	els.sort_custom(func(a: String, b: String) -> bool: return _turn(a) < _turn(b))
	for i in els.size():
		var p := mid + Vector2.from_angle(i * TAU / els.size() + 0.4) * (Vector2(4.6, 4.2) if els.size() == 3 else Vector2(6.5, 5))
		var f := plant(g, els[i], _free(g, Vector2i(p.round())))
		f.until = g.time + 99 * Data.DAY

static func _turn(el: String) -> float:
	return fposmod(SIDE[el].angle(), TAU) if SIDE.has(el) else 0.8

static func _free(g: Dictionary, p: Vector2i) -> Vector2i:
	for r in 5: for y in range(-r, r + 1): for x in range(-r, r + 1):
		var q := p + Vector2i(x, y)
		if World.reachable(g, q.x, q.y) and not World.room_at(g, q) and Sim.decor_at(g, q).is_empty() and not g.walls.has(q) and at(g, q).is_empty(): return q
	return p

## The flag of theirs that our people would go for: the eye, if the scouts have watched, or whichever is nearest.
static func target(g: Dictionary) -> Dictionary:
	if not War.on(g): return {}
	for x: Dictionary in figures(g):
		if not x.lit: continue
		if g.away.get("eye", false): return by_id(g, x.eye)
		var from: Vector2 = Battle._middle(g.disciples)
		return x.flags.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if where(a).distance_to(from) <= where(b).distance_to(from) else b)
	return {}

## Two of ours leave the line for a flag. True while this one is about it.
static func sent(g: Dictionary, d: Dictionary) -> bool:
	if not War.on(g) or not g.battle.get("flags", true) or g.battle.order == "back": return false
	var f := target(g)
	if f.is_empty(): return false
	var up: Array = g.disciples.filter(func(o: Dictionary) -> bool: return not o.downed and Combat.wants_to_fight(g, o))
	if up.size() < 2: return false
	up.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return where(f).distance_to(a.pos) < where(f).distance_to(b.pos))
	if d not in up.slice(0, 1 + int(up.size() >= 5)): return false
	# They push through, unless they are badly hurt or the captain stands in the way.
	if d.hp < Person.max_hp(d) * 0.4: return false
	if d.task.get("kind", "") != "fight": d.task = {"kind": "fight", "path": [], "room": -1, "left": 1, "pos": Vector2i.ZERO}
	d.cool -= 1
	if d.pos.distance_to(where(f)) <= 1.5:
		d.task.path = []
		if d.cool <= 0:
			d.cool = 10
			pull(g, f, 20.0 * (2.0 if Beasts.beside(g, d).get("form", "") == "iron" else 1.0) * (1.0 + d.skills.qisense * 0.03))
	else:
		if d.task.path.is_empty() or int(g.time) % 10 == d.id % 10: d.task.path = World.path(g, d.pos, Vector2i(f.x, f.y))
		Brain.walk(g, d)
	return true
