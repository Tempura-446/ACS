class_name Grand
## The last formation of a sect 镇宗绝阵. Every great sect has one of its own, and shows it to nobody twice. It holds nearly
## everyone, strikes by itself wherever the enemy stands, eats spirit stones as long as it is up, and leaves whoever stood in it with
## nothing. It cannot leave the mountain. A guardian that came in the same battle stays with it (see Wardens, Four).
##
## g.grand: kind, rank 0–3, work (what is left of the drawing, 0 when nobody draws), next (when it can be raised again), leave (may they
## raise it without the master), offer [three kinds]. In a battle: g.battle.great {side: {since, beat, until, spent}}, g.battle.came [{do, p, name}]

const KINDS := {
	"swords": {"name": "Ten Thousand Swords Bow to the Hall", "han": "万剑朝宗阵", "el": "metal", "strike": "Swords fall", "text": "Swords fall on five of them at once."},
	"fire": {"name": "Fire That Boils the Sea", "han": "焚天煮海阵", "el": "fire", "strike": "The sky burns", "text": "Everyone on the field burns, near or far."},
	"wave": {"name": "The Sea Out of Its Bed", "han": "沧海横流阵", "el": "water", "strike": "A wall of water", "text": "Waves strike three of them, and throw them back."},
	"shell": {"name": "The Mountain That Does Not Move", "han": "不动山岳阵", "el": "earth", "strike": "The mountain leans", "text": "Those inside can hardly be hurt. Its blows are light."},
	"soul": {"name": "The Call That Takes the Soul", "han": "摄魂夺魄阵", "el": "water", "strike": "A name is called", "text": "Takes life from three of them and gives it to us. It wakes inner demons."},
	"stars": {"name": "Stars Fall in Their Courses", "han": "周天星落阵", "el": "metal", "strike": "A star falls", "text": "All of it on one of them, and their captain first."},
	"life": {"name": "Life Without End", "han": "生生不息阵", "el": "wood", "strike": "Vines close", "text": "Everyone inside heals, faster than most can wound them. Its blows are light."},
	"mist": {"name": "A Sea of Cloud in the Great Void", "han": "太虚云海阵", "el": "wood", "strike": "The cloud closes", "text": "They lose their way in it, two at a time."},
}
const OF_SECT := {
	"iron": ["swords", "Iron Lotus of Ten Thousand Blades", "铁莲万刃阵"], "reed": ["wave", "A Thousand Waves of the Reed Sea", "芦海千波阵"], "cinder": ["fire", "Cinders That Burn the Sky", "焚天烬火阵"],
	"moss": ["shell", "The Moss Mountain Does Not Stir", "不动苔山阵"], "kite": ["mist", "A Thousand Kites Hide the Sky", "千鸢迷天阵"], "veil": ["soul", "The Drowned Bell Calls", "沉钟摄魂阵"],
	"crane": ["life", "Cranes Above the Nine Skies", "鹤唳九霄阵"], "ink": ["stars", "The Word in Ten Thousand Scrolls", "万卷天书阵"], "silk": ["mist", "Red Threads Bind Every Fate", "红线缚命阵"],
	"night": ["fire", "Lamps That Leave No Night", "无夜焚灯阵"], "scale": ["stars", "The Scales Hold Down the Peaks", "天衡镇岳阵"], "maw": ["soul", "The Mountain That Eats the Earth", "饕山噬地阵"],
}
const BEAST := {"wood": "mend", "fire": "fire", "metal": "bite", "water": "wall", "earth": "wall"}
const RANKS := ["", "First grade", "Second grade", "Third grade"]
const GOAL := [12, 15, 18]
const HALL := [1, 2, 3]  ## the grade the great hall must have
const COST := [{"spirit": 60, "stone": 80, "ore": 20}, {"spirit": 150, "stone": 150, "ore": 50}, {"spirit": 320, "stone": 260, "ore": 100}]
const WORK := [300.0, 600.0, 1000.0]
const HOLDS := [49, 81, 121]  ## people
const LEAST := 16
const RAISE := [60, 120, 220]  ## spirit stones when it goes up
const RUN := [12, 20, 32]  ## and for every hour it stands
const REST := 20  ## days before it can be raised again
const BEAT := 12  ## steps between two blows
const HIT := [2.2, 2.7, 3.3]
const TIRED := 0.12  ## rest it takes from everyone in it, each step
const THEIRS := [1.0, 0.95, 0.9]  ## what is left of our blows against it, by difficulty
const FOE := [0.15, 0.3, 0.45]

static func fresh(g: Dictionary) -> void:
	for k: Array in [["great", {}], ["came", []]]: if not g.battle.has(k[0]): g.battle[k[0]] = k[1]
	if g.has("grand"): return
	g.grand = {"kind": "", "rank": 0, "work": 0.0, "next": 0, "leave": false, "offer": []}
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([g.seed, "grand"])
	var all := KINDS.keys()
	while g.grand.offer.size() < 3: g.grand.offer.append(all.pop_at(dice.randi_range(0, all.size() - 1)))

static func open(g: Dictionary) -> bool: return g.goal >= GOAL[0] or g.grand.rank > 0

## What it is called: ours, or another sect's: [name, 名].
static func title(g: Dictionary, sect := "") -> Array:
	if sect: return [OF_SECT[sect][1], OF_SECT[sect][2]] if OF_SECT.has(sect) else [KINDS.stars.name, KINDS.stars.han]
	return [KINDS[g.grand.kind].name, KINDS[g.grand.kind].han] if g.grand.kind else ["The last formation", "镇宗绝阵"]

# --- drawing it ---

static func draw_problem(g: Dictionary) -> String:
	var r: int = g.grand.rank
	if g.grand.work > 0: return "It is being drawn"
	if r >= 3: return "It is whole"
	if Court.grade(g) < HALL[r]: return "The great hall has to be of grade %d" % HALL[r]
	if g.goal < GOAL[r]: return "Our sect is too young for it"
	if Halls.holders(g, "arraymaster").is_empty(): return "Only a formation master can draw it"
	for res: String in COST[r]: if g.stock.get(res, 0) < COST[r][res]: return "Needs %s" % cost(r)
	return ""

static func cost(r: int) -> String:
	return ", ".join(COST[r].keys().map(func(k: String) -> String: return "%d %s" % [COST[r][k], Data.RES_NAME[k].to_lower()]))

static func draw(g: Dictionary, kind := "") -> bool:
	if draw_problem(g) or g.grand.rank == 0 and kind not in g.grand.offer: return false
	if g.grand.rank == 0: g.grand.kind = kind
	for res: String in COST[g.grand.rank]: g.stock[res] -= COST[g.grand.rank][res]
	g.grand.work = WORK[g.grand.rank]
	Sim.say(g, "Our formation master has begun to draw the %s. It will take a while." % title(g)[0], "good")
	return true

## A formation master at work on it.
static func work(g: Dictionary, d: Dictionary, much: float) -> void:
	g.grand.work -= much
	if g.grand.work > 0: return
	g.grand.work = 0.0
	g.grand.rank += 1
	g.fame += 10
	Sim.say(g, "%s laid down the brush. The %s is ours. May we never need it." % [d.name, title(g)[0]], "good", d.id)

static func daily(_g: Dictionary) -> void: pass

# --- in a battle ---

static func begin(g: Dictionary) -> void:
	g.battle.great = {}
	g.battle.came = []

static func standing(g: Dictionary, side: String) -> bool: return g.battle.get("great", {}).has(side)

static func most(g: Dictionary, side: String) -> int: return HOLDS[maxi(1, g.grand.rank) - 1] if side == "us" else HOLDS[0]

static func problem(g: Dictionary) -> String:
	var r: int = g.grand.rank
	if r == 0: return "We have none"
	if War.on(g) or Roam.here(g): return "It does not leave the mountain"
	if not Battle.on(g): return "Only in battle"
	if standing(g, "us"): return "It stands already"
	if g.time < g.grand.next: return "The ground has to rest %d more days" % ceili((g.grand.next - g.time) / float(Data.DAY))
	if Zhen.ours(g).size() < LEAST: return "Needs %d who will fight" % LEAST
	if g.stock.spirit < RAISE[r - 1] + RUN[r - 1]: return "Needs %d spirit stones" % (RAISE[r - 1] + RUN[r - 1])
	return ""

static func raise(g: Dictionary) -> bool:
	if problem(g): return false
	var r: int = g.grand.rank
	Market.spend(g, "Formations", RAISE[r - 1])
	g.battle.great.us = {"since": g.time, "beat": g.time + BEAT * 2, "until": 1 << 40, "spent": RAISE[r - 1]}
	g.grand.next = g.time + REST * Data.DAY
	g.fx.append({"kind": "grand", "pos": Aegis.heart(g), "el": KINDS[g.grand.kind].el, "text": title(g)[1], "foe": false})
	Battle._mark(g, "We raised the %s" % title(g)[0])
	Sim.say(g, "The great bell is struck nine times. Everyone goes to their place: the %s!" % title(g)[0], "good")
	return true

static func lower(g: Dictionary, side: String, why: String) -> void:
	if not standing(g, side): return
	var x: Dictionary = g.battle.great[side]
	var f := _fig(g, side)
	g.battle.great.erase(side)
	if side == "them":
		Sim.say(g, "%s. The %s goes out." % [why, title(g, g.raid_sect)[0]], "good")
		return
	for d: Dictionary in g.disciples: if f and d.id in f.who: d.merge({"rest": minf(d.rest, 15.0), "qi": d.qi * 0.7}, true)
	Sim.say(g, "%s. The %s goes out. It ate %d spirit stones, and nobody who stood in it can lift their arms." % [why, title(g)[0], x.spent], "info")

static func _fig(g: Dictionary, side: String) -> Dictionary:
	for f: Dictionary in Zhen.all(g, side): if f.form == "grand": return f
	return {}

## Where it is laid out: near the hall it guards, towards the enemy, where the most of its places can be stood on.
static func ground(g: Dictionary, side: String, f: Dictionary) -> Vector2:
	var c := Vector2(World.center(g))
	if side == "them": c = Mounts.mark(g.away.sect, "hall") + Vector2(0, 3)
	var best := c
	var top := -1e9
	for r: float in [0.0, 4.0, 8.0]:
		for a in 1 if r == 0 else 8:
			var p := c + (f.way as Vector2).rotated(a * TAU / 8) * r
			var v := -p.distance_to(c + f.way * 4) * 0.4
			for i in f.who.size():
				var s := p + Zhen.spot("grand", i, f.who.size(), f.way) * Zhen.WIDE
				v += float(World.reachable(g, roundi(s.x), roundi(s.y)))
			if v > top:
				top = v
				best = p
	return best

## How much a blow on someone in our own is weakened further, by its grade, its kind and the guardians that stand with it.
static func shield(g: Dictionary, form: String) -> float:
	if form != "grand": return 1.0
	return [1.0, 0.92, 0.84][g.grand.rank - 1] * (0.6 if g.grand.kind == "shell" else 1.0) * (1.0 - 0.3 * minf(1.0, helps(g, ["wall"])))

## What the guardians that came add up to, for these kinds of help.
static func helps(g: Dictionary, kinds: Array) -> float:
	return g.battle.came.reduce(func(v: float, x: Dictionary) -> float: return v + (x.p if x.do in kinds else 0.0), 0.0)

static func tick(g: Dictionary) -> void:
	if not standing(g, "them"): _theirs(g)
	for side: String in g.battle.great.keys():
		var x: Dictionary = g.battle.great[side]
		var f := _fig(g, side)
		if side == "us":
			var r: int = g.grand.rank
			if g.battle.foe.get("fled", false) or g.enemies.all(func(e: Dictionary) -> bool: return e.aim == "away"): return lower(g, side, "They are leaving")
			if (g.time - x.since) % Data.HOUR == Data.HOUR - 1:
				if g.stock.spirit < RUN[r - 1]: return lower(g, side, "The last spirit stone has turned to dust")
				Market.spend(g, "Formations", RUN[r - 1])
				x.spent += RUN[r - 1]
			if g.time - x.since > 20 and f.is_empty(): return lower(g, side, "Too few are left to hold it")
			if f: for d: Dictionary in g.disciples: if d.id in f.who: d.rest = maxf(5, d.rest - TIRED)
		elif g.time >= x.until or f.is_empty() and g.time - x.since > 20: return lower(g, side, "Their spirit stones have burned out" if g.time >= x.until else "Their formation has nobody left to lead it")
		if f and f.up and g.time >= x.beat:
			x.beat = g.time + BEAT
			_beat(g, side, f)

## A sect on its own mountain, with half of its people down, holds nothing back. Only great sects have the stones for it.
static func _theirs(g: Dictionary) -> void:
	if g.hard == 0 or not War.on(g) or Roam.here(g) or Realm.fighting(g) or g.battle.get("last", -1) == g.battle.start: return
	if int(g.time) % 10 or not OF_SECT.has(g.raid_sect) or g.sects[g.raid_sect].power < 60 or g.battle.foe.get("fled", false) or Battle.chief(g).is_empty() or Zhen.theirs(g).size() < 5: return
	if g.enemies.reduce(func(v: float, e: Dictionary) -> float: return v + e.hp, 0.0) > g.battle.strength * 0.6: return
	g.battle.last = g.battle.start
	g.battle.great.them = {"since": g.time, "beat": g.time + BEAT * 3, "until": g.time + int(clampf(50 + g.sects[g.raid_sect].power * 0.4, 60, 140)), "spent": 0}
	# Waiting it out is a fair answer, so it does not eat into the time we have.
	g.raid_ends += g.battle.great.them.until - g.time
	var t := title(g, g.raid_sect)
	g.fx.append({"kind": "grand", "pos": Battle.chief(g).pos, "el": KINDS[OF_SECT[g.raid_sect][0]].el, "text": t[1], "foe": true})
	Battle._mark(g, "They raised the %s" % t[0])
	Sim.say(g, "Every bell on their mountain rings. They raise the %s. It cannot last: fall back and wait, or take their captain." % t[0], "bad")

## One blow of it.
static func _beat(g: Dictionary, side: String, f: Dictionary) -> void:
	var foe := side == "them"
	var kind: String = OF_SECT[g.raid_sect][0] if foe else g.grand.kind
	var us := Battle.standing(g, foe, f)
	if us.is_empty(): return
	var all: Array = (g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed) if foe else g.enemies.filter(func(e: Dictionary) -> bool: return e.aim != "away"))
	# Theirs reaches no further than their yard. Ours reaches wherever we can see.
	all = all.filter(func(x: Dictionary) -> bool: return x.pos.distance_to(f.at) < (13.0 if foe else 32.0))
	if all.is_empty(): return
	var beast: String = BEAST[Sects.ALL[g.raid_sect].el] if foe and g.hard == 2 else ""
	var sum: float = us.reduce(func(v: float, x: Dictionary) -> float: return v + (x.atk if foe else Person.attack(x)), 0.0) * (FOE[g.hard] if foe else HIT[g.grand.rank - 1])
	sum *= 1.0 + (0.2 * float(beast == "bite") if foe else 0.35 * helps(g, ["bite", "thunder"]))
	var first: Callable = func(x: Dictionary) -> float: return -1e6 if x.get("captain", false) else (x.hp if foe else -x.hp)
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return first.call(a) < first.call(b))
	var many: int = {"swords": 5, "fire": 99, "wave": 3, "shell": 1, "soul": 3, "stars": 1, "life": 2, "mist": 3}[kind]
	var part: float = {"swords": 1.1, "shell": 0.45, "soul": 0.85, "life": 0.4, "mist": 0.5, "wave": 0.85}.get(kind, 1.0)
	var near := all.slice(0, many)
	var blow := sum * part / near.size()
	var lead: Dictionary = us.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return b if b.id == f.who[0] else a)
	var el: String = KINDS[kind].el
	g.fx.append({"kind": "joint", "pos": f.at, "from": us.slice(0, 9).map(func(x: Dictionary) -> Vector2: return x.pos), "to": near.slice(0, 6).map(func(x: Dictionary) -> Vector2: return x.pos), "el": el, "foe": foe, "text": KINDS[kind].strike, "with": ["sword"]})
	for x: Dictionary in near:
		if foe:
			if not Aegis.takes(g, f.at, x.pos, blow): Combat._hurt(g, x, blow, el)
		elif g.enemies.has(x): Combat._hit_enemy(g, x, blow, lead, el)
		if kind == "wave":
			var to: Vector2 = x.pos + (x.pos - f.at).normalized() * 2
			x.cool = maxi(0, x.cool) + 6
			if World.reachable(g, roundi(to.x), roundi(to.y)): x.pos = to
	if kind == "mist" and not foe: for x: Dictionary in near.slice(0, 2): if not x.get("captain", false): x.astray = g.time + 20
	var heal: float = {"soul": 0.012, "life": 0.03}.get(kind, 0.0)
	heal += 0.015 * float(beast == "mend") if foe else 0.03 * helps(g, ["mend"]) + 0.015 * helps(g, ["feast"])
	for x: Dictionary in us:
		var whole: float = x.max_hp if foe else Person.max_hp(x)
		x.hp = minf(whole, x.hp + whole * heal)
		if kind == "soul" and not foe: x.demon = minf(100, x.demon + 0.15)
	if foe: return
	var burn := 0.015 * helps(g, ["fire"]) + 0.008 * helps(g, ["feast"])
	if burn: for x: Dictionary in all: if g.enemies.has(x): Combat._hit_enemy(g, x, x.max_hp * burn / Battle.PACE, {}, "fire")
	for k: String in ["still", "haze"]:
		if g.enemies.is_empty() or not Rng.chance(g, helps(g, [k])): continue
		var x: Dictionary = Rng.pick(g, g.enemies)
		if not x.get("captain", false): x["still" if k == "still" else "astray"] = g.time + 14

## Left to themselves they raise it only when they may, and only when all else has failed.
static func lead(g: Dictionary, ours: Array) -> void:
	if not g.grand.leave or ours.is_empty() or problem(g): return
	if ours.reduce(func(v: float, d: Dictionary) -> float: return v + d.hp / Person.max_hp(d), 0.0) / ours.size() < 0.45: raise(g)
