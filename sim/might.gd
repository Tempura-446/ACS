class_name Might
## Great powers 大神通: what stories are told about. Only a few people ever wake one, each is held by one person of the house
## at a time, and none is ever taught. A power gathers for days and is spent in one breath. Whoever cannot wait can force it,
## and may pay for that. The masters of other houses have them too, and theirs can be broken off, or met with one of ours.
##
## d.might: {k, at, n, charge, keep, full}   g.might: {rng, next, casts, scars, foe, beans, burn, gold}

const FULL := 100.0
const LEAST := 40.0  ## nobody can force a power that has gathered less than this
const NEED := 4  ## the stage at which one can wake
const BREATH := 12  ## steps
const GATHER := 8  ## breaths an enemy master needs
const BREAK := 0.16  ## of their health lost while they gather breaks it off
const SCARS := 10
const LASTS := 7  ## days a mark stays on the ground
const GRACE := 5  ## days within which the dead can still hear

## el, aim: none, foe, rock (a cliff), dead. war: used in a fight, or in peace. fed: work that gathers it faster.
const LIST := {
	"giant": {"name": "As tall as the sky", "han": "法天象地", "el": "earth", "aim": "none", "war": true, "fed": ["build", "mend", "train"], "by": 9, "does": "For %d breaths they stand taller than the roofs. Their blows strike three times as hard and hit everyone in reach, blows on them do half, and every enemy looks at them", "line": "The mountain has stood up"},
	"swords": {"name": "Ten thousand swords", "han": "万剑归宗", "el": "metal", "aim": "none", "war": true, "fed": ["forge", "train", "spar"], "by": 210, "does": "Every blade on the mountain rises, and falls on every enemy for %d%% of an ordinary blow", "line": "Every sword on this mountain knows one name"},
	"beans": {"name": "Beans into soldiers", "han": "撒豆成兵", "el": "wood", "aim": "none", "war": true, "fed": ["farm", "cook"], "by": 24, "does": "A handful of beans gets up as six soldiers and fights for %d breaths", "line": "A handful of beans, a company of men"},
	"sleeve": {"name": "The world in a sleeve", "han": "袖里乾坤", "el": "water", "aim": "foe", "war": true, "fed": ["read", "study"], "by": 45, "does": "One enemy is gone into their sleeve. A captain only with less than %d%% of their health left. People come out again in our cells", "line": "There is room in here for one more"},
	"stars": {"name": "The stars change places", "han": "斗转星移", "el": "metal", "aim": "none", "war": true, "fed": ["watch", "meditate"], "by": 8, "does": "For %d breaths every blow meant for one of us lands on whoever struck it", "line": "What you send up comes down on you"},
	"ice": {"name": "A thousand miles of ice", "han": "冰封千里", "el": "water", "aim": "none", "war": true, "fed": ["meditate", "alchemy"], "by": 5, "does": "Every enemy freezes for %d breaths, a captain for half as long. Whoever is frozen is easier to hurt", "line": "The river forgot to move"},
	"skyfire": {"name": "Fire from heaven", "han": "天火焚野", "el": "fire", "aim": "foe", "war": true, "fed": ["cook", "alchemy", "forge"], "by": 60, "does": "Fire falls round one enemy and goes on burning for ten breaths, each for %d%% of an ordinary blow. The ground remembers it", "line": "Somebody left the door of the sun open"},
	"mountain": {"name": "Move a mountain", "han": "移山", "el": "earth", "aim": "rock", "war": false, "fed": ["build", "gather"], "by": 3, "does": "The cliffs within %d steps of a spot walk away, and leave level ground and their stone", "line": "The mountain was in the way, so it left"},
	"flowers": {"name": "Flowers in a moment", "han": "花开顷刻", "el": "wood", "aim": "none", "war": false, "fed": ["farm", "gather"], "by": 0, "does": "Everything planted ripens at once, and every felled tree stands again", "line": "Spring came, looked round, and stayed"},
	"double": {"name": "A second body", "han": "身外化身", "el": "water", "aim": "none", "war": false, "fed": ["read", "study", "write"], "by": 2, "does": "For %d days there are two of them: they work twice as fast, and strike twice", "line": "I will be right back. I am also staying"},
	"return": {"name": "Call back the dead", "han": "起死回生", "el": "wood", "aim": "dead", "war": false, "fed": ["tend", "alchemy"], "by": 15, "does": "Somebody who died within the last five days opens their eyes. It costs %d years of life and all the Qi gathered in this stage", "line": "Not yet. Come back and finish your tea"},
	"gold": {"name": "Stone into jade", "han": "点石成玉", "el": "metal", "aim": "none", "war": false, "fed": ["forge", "gather"], "by": 90, "does": "Up to %d stone turn into spirit stones, three for one. One time in three, half of them are stones again within the week", "line": "Do not look at it too closely until Thursday"},
	"road": {"name": "Golden light over the earth", "han": "纵地金光", "el": "metal", "aim": "none", "war": false, "fed": ["watch", "visit"], "by": 0, "does": "Everyone who is on the road arrives, wherever they were going", "line": "A thousand miles is one step, taken properly"},
	"sun": {"name": "Turn back the sun", "han": "回天返日", "el": "fire", "aim": "none", "war": false, "fed": ["tend", "meditate"], "by": 0, "does": "The hours of the day are given back: everyone at home is well, rested and fed, and has all their force again", "line": "Today has not happened yet"},
}
const THEIRS := {"metal": "swords", "earth": "giant", "fire": "skyfire", "water": "stars", "wood": "giant"}

## How it began. The first that fits is told.
const CAUSES := {
	"break": "Since the breakthrough something has been standing behind them. This morning it sat down inside.",
	"near": "They were struck down, and lay looking at the sky. The sky, they say, looked back.",
	"past": "They have put down what they carried up the mountain. There was room underneath, and it was not empty.",
	"many": "They have done the same small spell so often that it has begun to do them.",
	"still": "It was a day like any other. They reached for the teapot, and the whole mountain leaned over to help.",
}

static func fresh(g: Dictionary) -> void:
	if not g.has("might"): g.might = {"rng": hash(int(g.seed) * 67 + 2203) & 0xffffffff, "next": 0, "casts": 0, "scars": [], "foe": {}, "beans": {}, "burn": [], "gold": {}}

static func of(d: Dictionary) -> Dictionary: return d.get("might", {})

static func _ours(g: Dictionary, what: Callable) -> void:
	var keep: int = g.rng
	g.rng = g.might.rng
	what.call()
	g.might.rng = g.rng
	g.rng = keep

# --- how one wakes ---

static func holders(g: Dictionary) -> Array:
	return Person.everyone(g).filter(func(d: Dictionary) -> bool: return not of(d).is_empty())

## How many a house of this size can have.
static func most(g: Dictionary) -> int: return clampi(1 + Person.everyone(g).size() / 18, 1, 7)

static func ripe(d: Dictionary) -> bool: return d.stage >= NEED and of(d).is_empty() and not d.downed

static func cause(d: Dictionary) -> String:
	if d.get("woke", "") in CAUSES: return d.woke
	if d.get("inner", {}).get("end", ""): return "past"
	if d.get("spells", {}).values().any(func(n: int) -> bool: return n >= 20): return "many"
	return "still"

## Something happened to them after which a power may wake. Whoever has lived through something goes before the others.
static func stir(d: Dictionary, why: String) -> void:
	if ripe(d) or d.stage >= NEED and of(d).is_empty(): d.woke = why

static func open(g: Dictionary) -> Array:
	var held := holders(g).map(func(d: Dictionary) -> String: return d.might.k)
	return LIST.keys().filter(func(k: String) -> bool: return k not in held)

## Three that lie near them: their element, and what they do all day.
static func offers(g: Dictionary, d: Dictionary) -> Array:
	var el := Elements.own(d)
	var left_ := open(g)
	var score := {}
	for k: String in left_: score[k] = absi(hash("%d %d %s" % [g.seed, d.id, k])) % 100 + (35 if LIST[k].el == el else 0) + (20 if Data.GENERATES.get(el, "") == LIST[k].el else 0)
	left_.sort_custom(func(a: String, b: String) -> bool: return score[a] > score[b])
	var out: Array = left_.slice(0, 3)
	# One for a fight and one for the days between, so that it is a choice.
	for war: bool in [true, false]:
		if out.size() < 3 or out.any(func(k: String) -> bool: return LIST[k].war == war): continue
		for k: String in left_: if LIST[k].war == war:
			out[2] = k
			break
	return out

static func hourly(g: Dictionary) -> void:
	for d: Dictionary in Person.everyone(g):
		var m := of(d)
		if m.is_empty(): continue
		var was: float = m.charge
		m.charge = minf(FULL, m.charge + pace(d))
		if was < FULL and m.charge >= FULL and not m.full:
			m.full = true
			if g.disciples.has(d): Sim.say(g, "%s has gathered enough for %s." % [d.name, LIST[m.k].name], "good", d.id)
	_ours(g, func() -> void: _hour(g))

## What a power gathers in an hour. A fast one takes four days, a slow one a week.
static func pace(d: Dictionary) -> float:
	return (1.0 if d.task.get("kind", "") in LIST[d.might.k].fed else 0.55) * (1.0 + 0.08 * Person.realm(d))

static func _hour(g: Dictionary) -> void:
	var m: Dictionary = g.might
	m.scars = m.scars.filter(func(s: Dictionary) -> bool: return g.time - s.t < LASTS * Data.DAY)
	if m.gold and g.time >= m.gold.at:
		var n := mini(g.stock.spirit, m.gold.n)
		m.gold = {}
		if n:
			g.stock.spirit -= n
			g.stock.stone += n
			Sim.say(g, "%d of our spirit stones were ordinary stones again this morning." % n, "bad")
	if g.enemies.is_empty() and not g.raiding and not War.on(g): over(g)  # however the fight came to an end
	var them: Array = g.disciples.filter(ripe)
	if them.is_empty() or holders(g).size() >= most(g): return
	if not m.next: m.next = g.time + int(Rng.between(g, 1.0, 2.5) * Data.DAY)
	var h := Brain.hour(g)
	if g.time < m.next or h < 7 or h > 21 or g.enemies or War.on(g) or Karma._busy(g) or g.raid_warned or Myself.shut(g): return
	them.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var x := _near(a)
		var y := _near(b)
		return x > y if x != y else a.id < b.id)
	wake(g, Rng.pick(g, them.slice(0, 3)))

static func _near(d: Dictionary) -> int:
	return (40 if d.get("woke", "") else 0) + d.stage * 5 + mini(20, d.get("spells", {}).values().reduce(func(v: int, n: int) -> int: return v + n, 0))

static func wake(g: Dictionary, d: Dictionary) -> void:
	g.might.next = g.time + int(Rng.between(g, 5.0, 9.0) * Data.DAY)
	g.event = {"id": "might", "who": d.id, "why": cause(d), "of": offers(g, d)}
	g.fx.append({"kind": "rise", "pos": d.pos, "who": d.id, "el": Elements.own(d) if Elements.own(d) else "metal", "big": true})

static func view(g: Dictionary) -> Dictionary:
	var d := Person.any(g, g.event.who)
	var opts: Array = g.event.of.map(func(k: String) -> Array: return ["%s %s" % [LIST[k].name, LIST[k].han], does(d, k) + ".", true])
	opts.append(["Let it go back to sleep", "Insight +25, inner demon -20. Another one may wake later.", true])
	return {"title": "Something has woken in %s" % d.name, "text": "%s It will take one shape and keep it. Nobody else in the house will ever have the same one while they live." % CAUSES[g.event.why], "options": opts}

static func choose(g: Dictionary, i: int) -> void:
	var e: Dictionary = g.event
	var d := Person.any(g, e.who)
	g.event = {}
	if d.is_empty(): return
	d.erase("woke")
	if i >= e.of.size():
		d.insight = minf(100, d.insight + 25)
		d.demon = maxf(0, d.demon - 20)
		return
	give(g, d, e.of[i])

static func give(g: Dictionary, d: Dictionary, k: String) -> void:
	d.might = {"k": k, "at": g.time, "n": 0, "charge": FULL, "keep": false, "full": true}
	Mind.remember(g, d, "pride", "It has a name, and the name is mine", 9)
	Sim.say(g, "A great power has woken in %s: %s." % [d.name, LIST[k].name], "good", d.id)
	for o: Dictionary in g.disciples: if o.id != d.id and Rng.chance(g, 0.3): Mind.remember(g, o, "awe", "The day %s woke up different" % Lives.short(d), 4, d.id)

# --- how good it is ---

static func power(d: Dictionary, k: String) -> float:
	return 0.76 + 0.08 * Person.realm(d) + minf(0.4, of(d).get("n", 0) * 0.05) + (0.12 if Elements.own(d) == LIST[k].el else 0.0)

## The number its words speak of. What it costs, and how near death somebody has to be, does not change with practice.
static func reach(d: Dictionary, k: String) -> int:
	if k in ["return", "double"]: return LIST[k].by
	return maxi(1, roundi(LIST[k].by * power(d, k)))

static func does(d: Dictionary, k: String) -> String:
	var s: String = LIST[k].does
	return s % reach(d, k) if "%d" in s else s

## The danger of forcing it before it has gathered, in percent.
static func risk(d: Dictionary) -> int: return clampi(roundi(FULL - of(d).get("charge", 0.0)), 0, 100)

static func problem(g: Dictionary, d: Dictionary) -> String:
	var m := of(d)
	if m.is_empty(): return "They have no great power"
	if d.downed: return "They are down"
	if Golden.hidden(d): return "They are behind a closed door"
	if not g.disciples.has(d): return "They are away"
	if m.charge < LEAST: return "It has hardly begun to gather: %d of %d" % [int(m.charge), int(FULL)]
	if LIST[m.k].war and g.enemies.is_empty(): return "It is kept for a fight"
	if not LIST[m.k].war and (g.enemies or War.on(g) or Roam.here(g)): return "Not in the middle of a fight" if g.enemies else "Only at home"
	match m.k:
		"flowers": if not g.rooms.any(func(r: Dictionary) -> bool: return r.done and r.growth >= 0 and r.growth < 1) and not g.nodes.any(func(n: Dictionary) -> bool: return n.kind == "tree" and n.regrow > g.time): return "Nothing here is waiting to grow"
		"gold": if g.stock.stone < 15: return "There is not enough stone"
		"road": if travellers(g).is_empty(): return "Nobody is on the road"
		"return": if dead(g).is_empty(): return "Nobody died within the last five days"
		"double": if doubled(g, d): return "There are two of them already"
	return ""

static func aim_problem(g: Dictionary, d: Dictionary, aim: Dictionary) -> String:
	var no := problem(g, d)
	if no: return no
	match LIST[d.might.k].aim:
		"foe":
			var e := Spells._of(g.enemies, aim.get("id", -1))
			if e.is_empty(): return "Choose an enemy"
			if d.might.k == "sleeve" and e.get("captain", false) and e.hp > e.max_hp * swallow(d): return "A captain does not fit yet. Bring them below %d%% of their health first" % roundi(swallow(d) * 100)
		"rock": if not aim.has("pos") or cliffs(g, d, Vector2i((aim.pos as Vector2).floor())).is_empty(): return "Tap a cliff"
		"dead": if not dead(g).any(func(t: Dictionary) -> bool: return t.id == aim.get("id", -1)): return "Choose somebody"
	return ""

static func swallow(d: Dictionary) -> float: return minf(0.8, reach(d, "sleeve") / 100.0)

static func travellers(g: Dictionary) -> Array:
	return g.region.trips.filter(func(t: Dictionary) -> bool: return t.stage in ["out", "back"] and t.aim not in ["war", "realm"] and t.at > g.time + Data.HOUR)

static func dead(g: Dictionary) -> Array:
	return g.tablets.filter(func(t: Dictionary) -> bool: return t.state == "rest" and not t.person.is_empty() and not t.person.get("old", false) and g.time - t.at < GRACE * Data.DAY)

static func doubled(g: Dictionary, d: Dictionary) -> bool: return d.get("twin", 0) > g.time

## The cliff tiles that would go. Ground that holds something else stays, and so does the edge of the world.
static func cliffs(g: Dictionary, d: Dictionary, at: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var r := reach(d, "mountain")
	var held := {}
	for n: Dictionary in g.nodes: held[Vector2i(n.x, n.y)] = true
	for w: Dictionary in g.wonders: held[Vector2i(w.x, w.y)] = true
	for y in range(at.y - r, at.y + r + 1):
		for x in range(at.x - r, at.x + r + 1):
			var p := Vector2i(x, y)
			if x < 3 or y < 3 or x >= g.w - 3 or y >= g.h - 3 or held.has(p) or Vector2(p - at).length() > r + 0.3: continue
			if World.at(g, x, y) == World.ROCK: out.append(p)
	return out

# --- the moment itself ---

static func cast(g: Dictionary, d: Dictionary, aim := {}) -> bool:
	if aim_problem(g, d, aim): return false
	var m := of(d)
	var k: String = m.k
	var danger := risk(d)
	m.charge = 0.0
	m.full = false
	m.n += 1
	g.might.casts += 1
	_ours(g, func() -> void:
		var clash := _duel(g, d) if LIST[k].war else 0
		var at: Vector2 = Spells._of(g.enemies, aim.get("id", -1)).get("pos", d.pos) if LIST[k].aim == "foe" else aim.get("pos", d.pos)
		g.fx.append({"kind": "might", "k": k, "who": d.id, "pos": d.pos, "to": at, "foe": false})
		if clash >= 0: _do(g, d, k, aim)
		if danger and Rng.chance(g, danger / 100.0): _backlash(g, d)
		_awe(g, d, k))
	Person.learn(d, "arts", 3.0)
	return true

static func _do(g: Dictionary, d: Dictionary, k: String, aim: Dictionary) -> void:
	var by := Person.attack(d) * reach(d, k) / 100.0
	match k:
		"giant":
			d.tall = g.time + reach(d, k) * BREATH
			d.hp = minf(Person.max_hp(d), d.hp + Person.max_hp(d) * 0.3)
		"swords":
			for e: Dictionary in g.enemies.duplicate(): Combat._hit_enemy(g, e, by * Rng.between(g, 0.85, 1.15), d, "metal")
			for i in 4: _scar(g, "swords", d.pos + Vector2(Rng.between(g, -5, 5), Rng.between(g, -5, 5)))
		"beans":
			var men := []
			for i in 6: men.append({"pos": d.pos + Vector2.from_angle(i * TAU / 6.0) * 1.3, "cool": i * 2})
			g.might.beans = {"who": d.id, "until": g.time + reach(d, k) * BREATH, "men": men}
		"sleeve":
			var e := Spells._of(g.enemies, aim.id)
			g.enemies.erase(e)
			Combat._give_back(g, e)
			Battle.fell(g, e, d)
			_taken(g, e, d)
		"stars": g.might.turned = g.time + reach(d, k) * BREATH
		"ice":
			for e: Dictionary in g.enemies:
				var n := roundi(BREATH * reach(d, k) * (0.5 if e.get("captain", false) else 1.0))
				e.still = maxi(e.get("still", 0), g.time + n)
				e.cool = maxi(0, e.cool) + n
				e.glass = e.still
				Spells.wet(g, e, "water")
			_scar(g, "ice", d.pos)
		"skyfire":
			var at: Vector2 = Spells._of(g.enemies, aim.id).pos
			g.might.burn.append({"pos": at, "until": g.time + 10 * BREATH, "by": by, "who": d.id, "foe": false})
			_scar(g, "fire", at)
		"mountain": _walk_off(g, d, Vector2i((aim.pos as Vector2).floor()))
		"flowers":
			for r: Dictionary in g.rooms: if r.done and r.growth >= 0: r.growth = 1.0
			for n: Dictionary in g.nodes: if n.kind == "tree": n.regrow = mini(n.regrow, g.time)
			for o: Dictionary in g.disciples: Person.feel(g, o, "The whole valley in flower", 8, 3)
		"double": d.twin = g.time + reach(d, k) * Data.DAY
		"return": _recall(g, d, aim.id)
		"gold":
			var n: int = mini(g.stock.stone, reach(d, k)) / 3
			g.stock.stone -= n * 3
			g.stock.spirit += n
			if Rng.chance(g, 0.33): g.might.gold = {"n": n / 2, "at": g.time + int(Rng.between(g, 3, 7) * Data.DAY)}
			Sim.say(g, "%d stone went into %s's hands, and %d spirit stones came out." % [n * 3, Lives.short(d), n], "good", d.id)
		"road":
			for t: Dictionary in travellers(g):
				t.at = g.time
				t.road = false
			Sim.say(g, "A golden line ran over the hills, and everyone on the road was where they wanted to be.", "good", d.id)
		"sun":
			for o: Dictionary in g.disciples:
				o.hp = Person.max_hp(o)
				o.downed = false
				o.food = maxf(o.food, 90)
				o.rest = maxf(o.rest, 95)
				o.force = Spells.FULL
				Person.feel(g, o, "The same morning twice", 6, 2)
			g.cast.used = 0

static func _taken(g: Dictionary, e: Dictionary, d: Dictionary) -> void:
	var n: int = g.cell.size()
	# Out of a sleeve nobody runs away: where there is room for them, they are there.
	if e.human and e.get("exile", -1) < 0: for _i in 40:
		if g.cell.size() > n: break
		Captives.take(g, e, d)
	if g.cell.size() == n: Sim.say(g, "%s is gone. %s shook out the sleeve over the next valley." % [e.get("name", "The " + (e.kind as String).to_lower() if e.kind else "The enemy"), d.name], "good", d.id)
	if e.get("exile", -1) >= 0: Saga.down(g, e.exile)

static func _walk_off(g: Dictionary, d: Dictionary, at: Vector2i) -> void:
	var them := cliffs(g, d, at)
	var t: PackedByteArray = g.terrain.duplicate()
	for p: Vector2i in them: t[p.y * int(g.w) + p.x] = World.GRASS
	g.terrain = t
	g.edit_n += 1
	g.stock.stone += them.size() * 2
	_scar(g, "rock", Vector2(at))
	Sim.say(g, "A cliff walked away, and left %d stone and level ground." % (them.size() * 2), "good", d.id)

## Who died is here again, with everything they were, and without what they owned.
static func _recall(g: Dictionary, d: Dictionary, id: int) -> void:
	var t := Souls.find(g, id)
	var o: Dictionary = t.person.duplicate(true)
	o.merge(Lives.fresh(g))
	o.merge({"task": {}, "moodlets": [], "wish": {}}, true)
	Stats.fresh(o)
	Halls.fresh(o)
	Lore.person(o)
	o.merge({"pos": d.pos + Vector2(1, 0), "downed": false, "master": -1, "partner": -1, "job": {}, "mission": -1, "despair": 0}, true)
	g.tablets.erase(t)
	g.fallen.erase(o.name)
	var e := Kin.entry(g, id)
	if e:
		e.end = 0
		e.how = ""
	g.cast.book = g.cast.book.filter(func(b: Dictionary) -> bool: return b.id != id)
	g.disciples.append(o)
	Arts.tally(g, o)
	o.hp = Person.max_hp(o) * 0.4
	for x: Dictionary in g.disciples:
		if x.id == id: continue
		x.moodlets = x.moodlets.filter(func(q: Dictionary) -> bool: return q.text != "Mourning %s" % o.name)
		Person.feel(g, x, "%s came back to us" % Lives.short(o), 14, 6)
		if o.bonds.get(x.id, 0.0): x.bonds[id] = o.bonds[x.id]
	Mind.remember(g, o, "saved", "%s's voice, and then the roof of our own hall" % Lives.short(d), 10, d.id)
	Person.change_bond(g, d, o, 40)
	d.born -= LIST["return"].by * Data.YEAR
	d.qi = 0.0
	Sim.say(g, "%s opened their eyes and asked what day it was." % o.name, "good", id)

static func _backlash(g: Dictionary, d: Dictionary) -> void:
	d.hp = maxf(1, d.hp * 0.3)
	d.demon = minf(100, d.demon + 14)
	d.qi *= 0.7
	g.fx.append({"kind": "broke", "pos": d.pos, "who": d.id})
	if Rng.chance(g, 0.3): Person.scar(g, d, "meridian")
	Sim.say(g, "%s forced it, and it took its price: seven tenths of their health, and some of their Qi." % d.name, "bad", d.id)

static func _awe(g: Dictionary, d: Dictionary, k: String) -> void:
	for o: Dictionary in g.disciples:
		if o.id == d.id or o.downed or o.task.get("kind", "") == "sleep" or o.pos.distance_to(d.pos) > 14 or not Rng.chance(g, 0.35): continue
		Mind.remember(g, o, "awe", "I saw it with my own eyes: %s" % LIST[k].name.to_lower(), 5, d.id)
		Person.feel(g, o, "Saw a great power", 5, 2)
	if of(d).n in [1, 5, 15]:
		g.fame += 2
		Sim.say(g, "They are telling it in the villages already: %s, and %s." % [d.name, LIST[k].name.to_lower()], "good", d.id)

static func _scar(g: Dictionary, k: String, at: Vector2) -> void:
	if War.on(g) or Roam.here(g): return
	g.might.scars.append({"k": k, "pos": at, "t": g.time})
	if g.might.scars.size() > SCARS: g.might.scars.pop_front()

# --- while it lasts ---

static func tall(g: Dictionary, x: Dictionary) -> bool: return x.get("tall", 0) > g.time

static func turned(g: Dictionary) -> bool: return g.has("might") and g.might.get("turned", 0) > g.time

static func step(g: Dictionary) -> void:
	var m: Dictionary = g.might
	if m.foe: _gather(g)
	if m.beans: _march(g)
	if m.burn and int(g.time) % BREATH == 0: _burns(g)

static func _march(g: Dictionary) -> void:
	var b: Dictionary = g.might.beans
	var d := Person.find(g, b.who)
	if g.time >= b.until or d.is_empty():
		g.might.beans = {}
		return
	for p: Dictionary in b.men:
		if g.enemies.is_empty(): return
		var e := {}
		var far := 1e9
		for x: Dictionary in g.enemies:
			if p.pos.distance_squared_to(x.pos) >= far: continue
			far = p.pos.distance_squared_to(x.pos)
			e = x
		p.cool -= 1
		if far > 1.7:
			p.pos = p.pos.move_toward(e.pos, 0.24)
			continue
		if p.cool > 0: continue
		p.cool = 14
		g.fx.append({"kind": "swing", "pos": p.pos, "to": e.pos, "with": "spear", "el": "wood", "foe": false, "big": 0.8})
		e.cool = maxi(e.cool, 0) + 3
		Combat._hit_enemy(g, e, Person.attack(d) * 0.4, d, "wood")

static func _burns(g: Dictionary) -> void:
	for f: Dictionary in g.might.burn.duplicate():
		if g.time >= f.until:
			g.might.burn.erase(f)
			continue
		if f.foe:
			for d: Dictionary in g.disciples.duplicate(): if not d.downed and d.pos.distance_to(f.pos) < 2.8: Combat._hurt(g, d, f.by, "fire")
			continue
		var d := Person.any(g, f.who)
		for e: Dictionary in g.enemies.duplicate(): if e.pos.distance_to(f.pos) < 3.2: Combat._hit_enemy(g, e, f.by, d, "fire")

## Called when a fight is over, however it ended.
static func over(g: Dictionary) -> void:
	if not g.has("might"): return
	g.might.merge({"foe": {}, "beans": {}, "burn": [], "turned": 0}, true)
	for d: Dictionary in g.disciples: d.erase("tall")

# --- the masters of other houses ---

## Whether whoever leads this raid has one. Nobody is asked before they have seen what a power is.
static func arm(g: Dictionary) -> void:
	if not g.has("might"): return
	g.might.foe = {}
	var head := Battle.chief(g)
	if head.is_empty() or not head.human or War.on(g) or Realm.fighting(g) or g.raid_kind not in ["rival", "siege"] or g.time < [60, 32, 22][g.hard] * Data.DAY: return
	_ours(g, func() -> void:
		var who := Peers.find(g, head.get("peer", -1))
		var sure: bool = who and who.k != ""
		if not sure and not Rng.chance(g, (0.6 if g.raid_kind == "siege" else 0.3) + 0.05 * g.hard): return
		g.might.foe = {"id": head.id, "k": who.k if sure else THEIRS.get(head.get("el", ""), "swords"), "from": g.time + int(Rng.between(g, 7, 14)) * BREATH, "until": 0, "hp": 0.0}
		Sim.say(g, "Their captain carries no weapon, and the others keep well away from them.", "bad"))

static func gathering(g: Dictionary) -> bool: return g.has("might") and not g.might.foe.is_empty() and g.might.foe.until > g.time

static func left(g: Dictionary) -> int: return ceili((g.might.foe.until - g.time) / float(BREATH))

static func _gather(g: Dictionary) -> void:
	var f: Dictionary = g.might.foe
	var e := Spells._of(g.enemies, f.id)
	if e.is_empty():
		if f.until: Sim.say(g, "Whatever their captain was gathering has gone back into the ground.", "good")
		g.might.foe = {}
		return
	if not f.until:
		# Not while there is nobody to see it, and not across half the valley.
		if g.time < f.from or not g.disciples.any(func(d: Dictionary) -> bool: return not d.downed and d.pos.distance_to(e.pos) < 11): return
		f.until = g.time + GATHER * BREATH
		f.hp = e.hp
		Sim.say(g, "Their captain is gathering a great power: %s. Hold them still, hurt them badly, or answer with one of ours, within %d breaths." % [LIST[f.k].name, GATHER], "bad")
		g.fx.append({"kind": "gather", "pos": e.pos, "k": f.k, "id": e.id})
		return
	if e.get("still", 0) > g.time or f.hp - e.hp > e.max_hp * BREAK:
		_broken(g, e, "The great power broke off, and most of it went into whoever had called it.")
		return
	if g.time < f.until: return
	g.might.foe = {}
	g.fx.append({"kind": "might", "k": f.k, "who": e.id, "pos": e.pos, "to": e.pos, "foe": true})
	_ours(g, func() -> void: _theirs(g, e, f.k))

static func _broken(g: Dictionary, e: Dictionary, text: String) -> void:
	g.might.foe = {}
	Sim.say(g, text, "good")
	g.fx.append({"kind": "broke", "pos": e.pos, "who": e.id})
	Combat._hit_enemy(g, e, e.max_hp * 0.22 / Battle.PACE, {})

static func _theirs(g: Dictionary, e: Dictionary, k: String) -> void:
	match k:
		"giant":
			e.tall = g.time + 9 * BREATH
			e.hp = minf(e.max_hp * 1.2, e.hp + e.max_hp * 0.35)
		"swords": for d: Dictionary in g.disciples.duplicate(): if not d.downed: Combat._hurt(g, d, e.atk * Rng.between(g, 1.3, 2.0), "metal", e)
		"skyfire":
			var at: Vector2 = e.pos
			var top := 0
			for d: Dictionary in g.disciples:
				var n: int = g.disciples.filter(func(o: Dictionary) -> bool: return not o.downed and o.pos.distance_to(d.pos) < 2.8).size()
				if n <= top: continue
				top = n
				at = d.pos
			g.might.burn.append({"pos": at, "until": g.time + 8 * BREATH, "by": e.atk * 0.55, "who": -1, "foe": true})
			_scar(g, "fire", at)
		"stars": g.might.theirs = g.time + 6 * BREATH
	Sim.say(g, "Their captain's great power has come down on us: %s." % LIST[k].name, "bad")

## How two powers stand against each other when they meet, in percent for us.
static func odds(g: Dictionary, d: Dictionary) -> int:
	var f: Dictionary = g.might.foe
	var mine: String = LIST[d.might.k].el
	var other: String = LIST[f.k].el
	var level := clampi(1 + int(Combat.pressure(g) / 32.0), 2, 7)
	return clampi(50 + 11 * (Person.realm(d) - level) + (20 if Elements.beats(mine, other) else (-20 if Elements.beats(other, mine) else 0)) + mini(15, of(d).n * 3), 10, 92)

## 1: ours went through theirs. -1: neither came to anything. 0: there was nothing to meet.
static func _duel(g: Dictionary, d: Dictionary) -> int:
	if not gathering(g): return 0
	var e := Spells._of(g.enemies, g.might.foe.id)
	if e.is_empty(): return 0
	g.fx.append({"kind": "clash", "pos": d.pos, "to": e.pos, "a": LIST[d.might.k].el, "b": LIST[g.might.foe.k].el})
	if Rng.chance(g, odds(g, d) / 100.0):
		_broken(g, e, "Two great powers met over the valley, and only %s's came down." % d.name)
		return 1
	g.might.foe = {}
	d.hp = maxf(1, d.hp - Person.max_hp(d) * 0.25)
	Sim.say(g, "Two great powers met over the valley and put each other out. %s is on one knee." % d.name, "info", d.id)
	return -1

# --- by themselves ---

## In a battle that runs by itself they are used when it matters, and never forced.
static func lead(g: Dictionary) -> void:
	if g.enemies.is_empty(): return
	var need: bool = gathering(g) or g.enemies.size() >= 4 or g.raid_kind == "siege" or not Battle.chief(g).is_empty()
	if not need: return
	for d: Dictionary in g.disciples.duplicate():
		var m := of(d)
		if m.is_empty() or m.keep or m.charge < FULL or not LIST[m.k].war or problem(g, d): continue
		var aim := {}
		if LIST[m.k].aim == "foe":
			var head := Battle.chief(g)
			for e: Dictionary in [head] + g.enemies: if e and not aim and aim_problem(g, d, {"id": e.id}) == "": aim = {"id": e.id}
		if cast(g, d, aim): return
