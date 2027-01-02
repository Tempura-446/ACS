class_name Combat

## What clever enemies look for before they come, what our scouts notice of it, and what helps against it.
const PLANS := {
	"night": {"name": "They mean to come at night", "sign": "They were asking which lamps go out first.", "tip": "Night watchmen and ward towers see them coming. Let people sleep early."},
	"purse": {"name": "They are after the stores", "sign": "They were counting carts at our store house.", "tip": "A treasury keeps two thirds safe. Spend what you do not want to lose."},
	"wounded": {"name": "They will go for the wounded", "sign": "They wanted to know who here still limps.", "tip": "Mending pills now. Take Guard off anyone who is hurt."},
	"flank": {"name": "They will come from two sides", "sign": "They were seen on both ridges at once.", "tip": "A closed wall, two ward towers far apart, and people who will fight."},
	"fire": {"name": "They have brought oil", "sign": "Their mules carry nothing but oil and rope.", "tip": "They go for buildings. A wall keeps them out for a while, and fire does not cross where there is room between the houses."},
	"relic": {"name": "They have come for one thing", "sign": "They were asking where we keep {relic}.", "tip": "They go for whoever wears it, or for the stores. If they get hold of it, bring them down before they reach the pass."},
	"away": {"name": "They know who is away", "sign": "They counted who left by the pass, and who has not come back.", "tip": "Call parties home. If two or more are missing, they bring more fighters."},
}

## What of ours is worth coming for: legends at home that can be carried off, as {item, who}.
## What the fighters of each sect carry, and how far each weapon reaches. The rest reach as far as an arm does.
const ARMS := {"Iron Lotus blade": "sword", "Reed Court sword": "sword", "Cinder Hall adept": "fan", "Mossback monk": "hammer", "Kite Pavilion duellist": "spear", "Drowned Bell shade": "flute", "Thief": "knife",
	"Snow Crane sister": "zither", "Inkstone scholar": "pen", "Red Thread weaver": "whip", "Nightless lampbearer": "parasol", "Level Scales warden": "halberd", "Hungry Mountain glutton": "axe"}

static func wanted(g: Dictionary) -> Array:
	var out := []
	for id: String in Relics.with(g, "ours"):
		var f := Relics.find(g, id)
		if f and not Relics.bound(f.item) and (f.where == "vault" or f.where == "worn" and g.disciples.has(f.who)): out.append(f)
	return out

## How tempting each weak spot looks today.
static func weak_spots(g: Dictionary) -> Dictionary:
	var towers: int = g.rooms.filter(func(r: Dictionary) -> bool: return r.type == "tower" and r.done).size()
	var away: int = g.region.trips.reduce(func(n: int, t: Dictionary) -> int: return n + t.party.size(), 0)
	var hurt: int = g.disciples.filter(func(d: Dictionary) -> bool: return d.hp < Person.max_hp(d) * 0.6).size()
	return {
		"night": 34 - 20 * Halls.holders(g, "nightwatch").size() - 7 * towers,
		"purse": g.stock.spirit * 0.5 + g.vault.size() * 2 - (18 if Halls.has_room(g, "treasury") else 0) - 8 * Halls.holders(g, "guard").size(),
		"wounded": hurt * 14, "flank": 30 - 11 * towers - (14 if Bastion.holds(g) else 0), "fire": g.rooms.size() * 0.6 + Bastion.risky(g) * 1.4 - 6 * towers, "away": away * 13,
		"relic": 70 if g.treasures.get("grab", 0) == g.next_raid else 11 * wanted(g).size() + (20 if Court.hung(g) else 0),
	}

static func sign_text(g: Dictionary) -> String:
	var all := wanted(g)
	return PLANS[g.plan].sign.format({"relic": all[0].item.name if all else "our treasures"})

## A day before a raid by people, they settle on a plan. Beasts and the gentle world have none.
static func scout(g: Dictionary) -> void:
	g.plan = ""
	if g.raid_kind == "beast": g.raid_beast = Rng.pick(g, Elements.BEASTS.keys())
	Battle.prepare(g)
	var sent: bool = g.treasures.get("grab", 0) == g.next_raid and g.raid_kind != "beast"
	if g.raid_kind == "beast" or (g.hard == 0 or g.raids < 2 or g.hard == 1 and not Rng.chance(g, 0.55)) and not sent: return
	if Relics.home(g, "wake"):
		if sent: g.plan = "relic"
		return
	var spots := weak_spots(g)
	var top := 6.0
	for k: String in spots:
		var v: float = spots[k] + Rng.between(g, 0, 12)
		if v > top:
			top = v
			g.plan = k
	if g.plan == "night":
		var h := Brain.hour(g)
		g.next_raid = g.time + int(fposmod(24.0 - h, 24.0) * Data.HOUR) + (0 if fposmod(24.0 - h, 24.0) > 9 else Data.DAY)

## Thieves are only fought once somebody has seen them. People on watch see twice as far.
static func alarm(g: Dictionary) -> bool:
	if g.enemies.is_empty(): return false
	if g.band.get("kind", "") != "thief" or g.band.seen: return true
	var bell := Relics.home(g, "wake")
	if bell:
		g.band.seen = true
		Sim.say(g, "The bell rang by itself: thieves!", "bad", bell.id)
		return true
	for d: Dictionary in g.disciples:
		if d.downed: continue
		var kind: String = d.task.get("kind", "")
		var sight := 15.0 if kind == "watch" else (2.5 if kind == "sleep" else 6.0)
		for e: Dictionary in g.enemies:
			if d.pos.distance_to(e.pos) > sight: continue
			g.band.seen = true
			Sim.say(g, "%s raised the alarm: thieves!" % d.name, "bad", d.id)
			return true
	return false

## While this many who know what they are doing stand in the line, beginners keep out of it.
const ENOUGH := 6
static var _firm := 0  ## how many of those there are, counted once in a while
static var _firm_of := {}
static var _firm_at := -1

## Somebody who has hardly begun to cultivate leaves raiders to the others, once there are enough others. Whoever was told to guard, was
## given a place or belongs to a team stands there all the same. Thieves are chased by everybody.
static func too_green(g: Dictionary, d: Dictionary) -> bool:
	if d.stage > 1 or d.prio.guard >= 3 or Myself.is_me(d) or War.on(g) or g.band.get("kind", "") == "thief": return false
	if Battle.station(g, d) or Teams.of(g, d.id): return false
	if not is_same(_firm_of, g) or _firm_at != int(g.time) / 20:
		_firm_of = g
		_firm_at = int(g.time) / 20
		_firm = 0
		for o: Dictionary in g.disciples: if o.stage > 1 and not o.downed and o.prio.guard > 0 and o.hp > Person.max_hp(o) * 0.4: _firm += 1
	return _firm >= ENOUGH

static func wants_to_fight(g: Dictionary, d: Dictionary) -> bool:
	if Golden.hidden(d) or Beyond.empty(g, d) or Aegis.holds(g, d): return false
	if Battle.station(g, d) == "back" and g.band.get("kind", "") != "thief": return false
	# Whoever was carried out of the last one steps back sooner in this one.
	var wary: float = 0.08 * d.scare.get("fight", 0.0)
	if War.on(g): return d.hp >= Person.max_hp(d) * (lerpf(0.28, 0.1, Mind.temper(d).brave) + wary)
	if too_green(g, d): return false
	# Brave people fight on when the timid have already fallen back.
	if d.prio.guard <= 0 or d.hp < Person.max_hp(d) * (lerpf(0.34, 0.12, Mind.temper(d).brave) + wary): return false
	return not d.traits.has("timid") or d.prio.guard >= 3

## Anyone who will not fight keeps away from the enemy, and shelters by a ward tower if there is one.
static func falls_back(g: Dictionary, d: Dictionary) -> bool:
	var near := 1e9
	for e: Dictionary in g.enemies: near = minf(near, d.pos.distance_to(e.pos))
	var fleeing: bool = d.task.get("kind", "") == "flee"
	if near > (9.0 if fleeing else 5.0): return false
	if not fleeing or d.task.path.is_empty() or int(g.time) % 20 == d.id % 20:
		var best := World.center(g)
		var top := -1e9
		var spots: Array = [Vector2i((g.away.camp as Vector2).round())] if War.on(g) else g.rooms.filter(func(r: Dictionary) -> bool: return r.type == "tower" and r.done).map(func(r: Dictionary) -> Vector2i: return Vector2i(r.x, r.y))
		var court: Variant = Bastion.refuge(g) if not War.on(g) else null
		if court != null: spots.push_front(Vector2i((court as Vector2).round()))
		for i in 8: spots.append(Vector2i((d.pos + Vector2.from_angle(i * TAU / 8) * 8).round()))
		for i: int in spots.size():
			var p: Vector2i = spots[i]
			if not World.reachable(g, p.x, p.y): continue
			var safe := 1e9
			for e: Dictionary in g.enemies: safe = minf(safe, e.pos.distance_to(Vector2(p)))
			if i < spots.size() - 8: safe += 6
			safe -= d.pos.distance_to(Vector2(p)) * 0.3
			if safe > top:
				top = safe
				best = p
		d.task = {"kind": "flee", "path": World.path(g, d.pos, best), "room": -1, "left": 1, "pos": best}
	Brain.walk(g, d)
	return true

## What someone strikes with, for whoever draws it: a kind of weapon, "fist", or "claw".
static func arm(x: Dictionary) -> String:
	if x.has("skills"): return x.gear.weapon.kind if x.get("gear", {}).has("weapon") else "fist"
	if not x.get("human", false): return "claw"
	return ARMS.get(x.get("kind", ""), "sword")

static func reach(x: Dictionary) -> float:
	return Arms.MANNER.get(arm(x), {}).get("reach", 1.6)

static func _swing(g: Dictionary, x: Dictionary, at: Vector2, el: String, big := 1.0) -> void:
	var foe: bool = not x.has("skills")
	if not foe and x.gear.has("weapon"): big *= 1.0 + 0.12 * x.gear.weapon.tier
	g.fx.append({"kind": "swing", "pos": x.pos, "to": at, "with": arm(x), "el": el, "foe": foe, "big": big, "id": x.id})

## Who needs help and who has enough of it, looked at a few times a second. Each enemy gets how badly the friend beside
## them is doing, and how many of us are on them already.
static func _survey(g: Dictionary) -> void:
	var lit: Array = Flags.figures(g).filter(func(x: Dictionary) -> bool: return x.lit) if Flags.ours(g) else []
	for e: Dictionary in g.enemies:
		e.inside = lit.any(func(x: Dictionary) -> bool: return Flags.inside(x, e.pos))
		e.press = 0.0
		e.crowd = 0
		for d: Dictionary in g.disciples:
			if d.downed: continue
			var far: float = d.pos.distance_to(e.pos)
			if d.task.get("kind", "") == "fight" and far < 2.0: e.crowd += 1
			if far > 2.5: continue
			var left: float = d.hp / Person.max_hp(d)
			if left < 0.5 and (0.5 - left) * 6.0 > e.press:
				e.press = (0.5 - left) * 6.0
				e.pressed = d.id

## How much more someone wants to be at this enemy than the distance says: to get between them and a hurt friend, to stay
## out of a crowd, to fight where our flags burn, and to leave to others what struck them down before.
static func judge(d: Dictionary, e: Dictionary) -> float:
	var v := 0.0
	if e.get("press", 0.0) > 0 and e.pressed != d.id: v += e.press * (1.0 + clampf(d.bonds.get(e.pressed, 0.0), -30, 100) * 0.01 + (0.8 if e.pressed == d.partner else 0.0))
	# Our own flags do half the work: whoever has walked into them is the one to hit.
	if e.get("inside", false): v += 2.5
	if d.pos.distance_to(e.pos) > 2.0: v -= maxi(0, e.get("crowd", 0) - 2) * 1.6
	return v - 2.0 * d.scare.get("el_" + e.get("el", ""), 0.0)

## Where flags burn, they stand in the middle of them and let the enemy do the walking.
static func _lure(g: Dictionary, d: Dictionary, foe: Dictionary) -> bool:
	if foe.get("inside", false) or foe.get("path", []).is_empty() or not Flags.ours(g): return false
	for x: Dictionary in Flags.figures(g):
		if not x.lit or foe.pos.distance_to(x.mid) > 13: continue
		d.cool -= 1
		if d.pos.distance_to(x.mid) < 1.6:
			d.task.path = []
			return true
		if d.task.path.is_empty() or int(g.time) % 10 == d.id % 10: d.task.path = World.path(g, d.pos, Vector2i((x.mid as Vector2).round()))
		Brain.walk(g, d)
		return true
	return false

## Whom to go for: finish the wounded first, help whoever is being mobbed, and go for those our element beats.
static func _pick(g: Dictionary, d: Dictionary, at: Vector2) -> Dictionary:
	var foe := {}
	var least := 1e9
	var hit := Elements.strikes(d)
	var skin := Elements.guards(d)
	var mine := arm(d)
	var suits := {}  ## element to how much better we stand against it
	var pulled: bool = Battle.on(g) and (g.battle.order in ["captain", "protect"] or Battle.station(g, d) == "stores")
	var two: bool = Siege.on(g) and g.away.duel
	var sent := Baton.mark(g, d.id)
	if sent and not (two and Siege.barred(g, d.id, sent.id)): return sent
	for e: Dictionary in g.enemies:
		if two and Siege.barred(g, d.id, e.id): continue
		var el: String = e.get("el", "")
		if not suits.has(el): suits[el] = (Elements.edge(hit, el) - Elements.edge(el, skin)) * 4
		var worth: float = at.distance_to(e.pos) - (1.0 - e.hp / e.max_hp) * 2.5 - suits[el] - judge(d, e) - (Clash.edge(mine, arm(e)) - 1.0) * 6.0
		if pulled: worth -= Battle.pull(g, d, e)
		if e.has("storm") and at.distance_to(e.pos) < Bastion.OVER: worth -= 5.0
		if worth < least:
			least = worth
			foe = e
	return foe

static func fight(g: Dictionary, d: Dictionary) -> void:
	if Siege.on(g) and Siege.shut(g) and not Siege.inside(g, d.pos):
		if d.task.get("kind", "") != "fight": d.task = {"kind": "fight", "path": [], "room": -1, "left": 1, "pos": Vector2i.ZERO}
		if Siege.works(g, d): return
	if Flags.sent(g, d): return
	if d.task.get("kind", "") != "fight": d.task = {"kind": "fight", "path": [], "room": -1, "left": 1, "pos": Vector2i.ZERO}
	# Nobody changes their mind at every step: whom to go for and where to stand hold for three.
	var foe := {}
	if (int(g.time) + d.id) % 3 and d.task.has("foe"):
		for e: Dictionary in g.enemies: if e.id == d.task.foe: foe = e
	if foe.is_empty():
		var seat: Variant = Zhen.seat(Zhen.mine(g, "us", d.id), d.id)
		foe = _pick(g, d, d.pos if seat == null else seat)
		if foe.is_empty():
			d.task.path = []
			return
		d.task.foe = foe.id
		d.task.post = null if seat != null or Baton.mark(g, d.id) else Battle.post(g, d)
	var post: Variant = d.task.post
	var best: float = d.pos.distance_to(foe.pos)
	# In a formation everyone fights from their own place.
	var fig := Zhen.mine(g, "us", d.id)
	var own: Variant = Zhen.seat(fig, d.id)
	# On a narrow stair not every place of a figure has ground under it.
	if own != null and Siege.on(g) and not World.reachable(g, roundi(own.x), roundi(own.y)): own = null
	# A place that would lie beyond the shut gate is not taken.
	if own != null and Bastion.holds(g) and Bastion.inside(g, d.pos) and not Bastion.inside(g, own): own = null
	# There is room for one figure at a gate. The other teams line the wall beside it.
	if own != null and not is_same(fig, Zhen.of(g, "us")) and Bastion.rally(g) != null: own = null
	var arm := reach(d)
	# Behind a shut gate whoever has no place in a figure stands at the wall, and all of them strike across it.
	var wait: Variant = Bastion.waits(g, d, foe) if own == null else null
	arm = maxf(arm, Bastion.arm(g, d, foe))
	if Might.tall(g, d): arm = maxf(arm, 3.2)
	if own != null:
		Zhen.go(g, d, own)
		best = d.pos.distance_to(foe.pos)
		if d.pos.distance_to(own) < Zhen.NEAR and arm < Bastion.OVER: arm += Zhen.FAR + Forms.gift(fig.form, "reach")
		if best > arm:
			Arts.loose(g, d, foe, best)
			d.cool -= 1
			return
	# Someone with a place to hold does not leave it for an enemy who is not coming.
	if wait == null and post != null and best > reach(d) and foe.pos.distance_to(post) > Battle.reach(g, d):
		d.cool -= 1
		if d.pos.distance_to(post) > (0.8 if g.battle.order in ["hold", "free"] and Battle.station(g, d) == "" else 1.5):
			if d.task.path.is_empty() or int(g.time) % 10 == d.id % 10: d.task.path = World.path(g, d.pos, Vector2i((post as Vector2).round()))
			Brain.walk(g, d)
		else: d.task.path = []
		return
	if wait != null and best > arm:
		Arts.loose(g, d, foe, best)
		d.cool -= 1
		if d.pos.distance_to(wait) > 0.4:
			if d.task.path.is_empty() or int(g.time) % 10 == d.id % 10: d.task.path = World.path(g, d.pos, Vector2i((wait as Vector2).round()))
			Brain.walk(g, d)
		else: d.task.path = []
		return
	Arts.loose(g, d, foe, best)
	if not g.enemies.has(foe): return
	if post == null and best > reach(d) + 0.6 and _lure(g, d, foe): return
	Fabao.act(g, d, foe, best)
	_thunder(g, d)
	if not g.enemies.has(foe): return
	if best <= arm:
		if own == null: d.task.path = []
		if d.cool <= 0:
			var way := Arms.manner(d)
			d.cool = way.get("cool", 10)
			var blow := Person.attack(d) * Arms.weight(d, foe) * Clash.edge(Combat.arm(d), Combat.arm(foe)) * Rng.between(g, 0.8, 1.2) * (1.12 if g.band.get("woken", false) else 1.0) * (1.08 if g.foretold and g.raiding and g.band.get("kind", "") != "thief" else 1.0)
			if Relics.spares(g, d, foe):
				_lets_go(g, d, foe)
				return
			if Relics.has(d, "first") and not d.get("drawn", false):
				d.drawn = true
				blow *= 5
			if not d.get("begun", false):
				d.begun = true
				blow *= 1.0 + Person.sum(d, "first")
			if d.get("ambush", 0):
				if d.ambush > g.time:
					blow *= 4
					d.unseen = 0
				d.erase("ambush")
			if Might.tall(g, d): blow *= 3
			if Relics.has(d, "stagger"): for e: Dictionary in g.enemies: if e.pos.distance_to(foe.pos) < 2.2: e.cool = maxi(e.cool, 0) + 12
			var clean := Rng.chance(g, (Stats.crit(d) + way.get("crit", 0.0)) / 100.0)
			if clean: g.fx.append({"pos": foe.pos, "text": Pact.cry(g, d), "kind": "hit"})
			blow *= (Stats.CRIT if clean else 1.0) * (Bastion.ACROSS if best > reach(d) + 1.5 and Bastion.arm(g, d, foe) > 0 else 1.0)
			_swing(g, d, foe.pos, Elements.strikes(d), 1.5 if clean else 1.0)
			_hit_enemy(g, foe, blow, d, Elements.strikes(d), clean)
			if Might.tall(g, d): for e: Dictionary in g.enemies.duplicate(): if e != foe and e.pos.distance_to(d.pos) < 3.6: _hit_enemy(g, e, blow * 0.6, d, Elements.strikes(d))
			if Might.doubled(g, d) and g.enemies.has(foe):
				_swing(g, d, foe.pos, Elements.strikes(d))
				_hit_enemy(g, foe, blow * 0.6, d, Elements.strikes(d))
			for e: Dictionary in Arms.struck(g, d, foe, blow): _hit_enemy(g, e, blow * 0.45, d, Elements.strikes(d))
			if Person.sum(d, "drink"): d.hp = minf(Person.max_hp(d), d.hp + blow * Person.sum(d, "drink"))
			if Person.sum(d, "wide") and Rng.chance(g, 0.2):
				for e: Dictionary in g.enemies.duplicate(): if e != foe and e.pos.distance_to(foe.pos) < 2.2: _hit_enemy(g, e, blow * Person.sum(d, "wide"), d, Elements.strikes(d))
			Beasts.strike(g, d, foe)
			Clash.blow(g, d)
			Person.learn(d, "combat", 0.05)
	else:
		# Meet attackers near home rather than chasing them across the valley.
		var to := Vector2i(foe.pos.round())
		if d.task.path.is_empty() or int(g.time) % 10 == d.id % 10:
			d.task.path = World.path(g, d.pos, to) if War.on(g) or foe.pos.distance_to(Vector2(World.center(g))) < 13 or Battle.on(g) and (g.battle.order in ["charge", "captain"] or Baton.mark(g, d.id)) else World.path(g, d.pos, World.center(g))
		Brain.walk(g, d)
	d.cool -= 1

## The blade will not leave its sheath, and the other one sees it.
static func _lets_go(g: Dictionary, d: Dictionary, e: Dictionary) -> void:
	g.enemies.erase(e)
	_give_back(g, e)
	Sim.say(g, "%s reached for %s, and it would not be drawn. %s looked at them for a long moment, and walked back down the pass." % [d.name, d.gear.weapon.name, e.get("name", "The other")], "good", d.id)
	Relics.note(g, d.gear.weapon.unique, "Would not be drawn against %s" % e.get("name", "an old friend"))

## A dragon beside its friend, and the weather that comes with it.
static func _thunder(g: Dictionary, d: Dictionary) -> void:
	var age := Relics.beast_age(d, "dragon")
	if age < 0 or g.enemies.is_empty(): return
	d.storm = d.get("storm", 0) + 1
	if d.storm < 80 - age * 11: return
	d.storm = 0
	var e: Dictionary = Rng.pick(g, g.enemies)
	g.fx.append({"pos": d.pos, "to": e.pos, "kind": "bolt"})
	_hit_enemy(g, e, Person.attack(d) * (0.5 + 0.35 * age), d, "wood")

static func _hit_enemy(g: Dictionary, e: Dictionary, dmg: float, by: Dictionary, el := "", clean := false) -> void:
	var k := Elements.edge(el, e.get("el", ""))
	if by and Battle.evens(g, by): k = maxf(k, 1.0)
	dmg *= k * (Battle.ours(g, by, e) if by else 1.0) * (Battle.PACE if Battle.on(g) else 1.0) * Flags.shield(g, e.pos, true) * (Flags.aim(g, by.pos) * (1.0 + Fate.sum(g, "hit") / 100.0) if by else 1.0)
	if by: dmg *= Bygone.hit(g, by) * Zodiac.beside(g, by) * (1.1 if Four.on(g, "tiger") else 1.0) * Wardens.gift(g, "hit")
	if Bastion.climbs(g, e.pos): dmg *= Bastion.BARE
	if e.get("glass", 0) > g.time: dmg *= 1.5
	if e.get("tall", 0) > g.time: dmg *= 0.6
	if by and g.has("might") and g.might.get("theirs", 0) > g.time:
		dmg *= 0.65
		_hurt(g, by, dmg * 0.25, el)
	e.hp -= dmg
	g.fx.append({"pos": e.pos, "text": str(roundi(dmg)), "kind": "hit", "el": el if k > 1 else "", "weak": k < 1,
		"id": e.id, "share": dmg / maxf(1, e.get("max_hp", 1.0)), "clean": clean, "fell": e.hp <= 0 and g.enemies.has(e), "chief": e.get("captain", false), "human": e.get("human", false), "from": by.pos if by else e.pos, "with": arm(by) if by else "", "me": not by.is_empty() and by.has("skills") and Myself.is_me(by)})
	Battle.note_hit(g, by, dmg, e.hp <= 0)
	Bastion.note(g, e.pos, dmg, true, e.hp <= 0)
	if e.hp > 0 or not g.enemies.has(e): return
	Battle.fell(g, e, by)
	g.enemies.erase(e)
	if e.get("story", false): Story.fell(g)
	elif not Peers.fell(g, e, by): Captives.take(g, e, by)
	if e.get("exile", -1) >= 0: Saga.down(g, e.exile)
	_give_back(g, e)
	Relics.fell(g, e, by)
	if by:
		by.kills += 1
		Relics.slew(g, by)
		Pact.slew(g, by)
		if e.human: by.demon = minf(100, by.demon + 1.5)
		Person.check_ambition(g, by)
	if e.human:
		g.stock.spirit += 2
		if Rng.chance(g, 0.12): g.vault.append(Arms.roll(g, "weapon", clampi(int(g.time / Data.DAY / 30.0) + Rng.i(g, 0, 1), 0, 3)))
	else:
		g.stock.herbs += 2
		g.stock.hide += 1
		if g.has("arms") and Rng.chance(g.arms, 0.07): Arms.gain(g, Rng.pick(g.arms, ["bone", "horn", "spider", "firefeather"]))
		if e.get("el", "") in Data.ELS and Rng.chance(g, 0.16): Furnace.add_core(g, e.el)
		if Rng.chance(g, 0.5): g.stock.spirit += 1

static func _give_back(g: Dictionary, e: Dictionary) -> void:
	for res: String in e.get("loot", {}): g.stock[res] += e.loot[res]
	if e.get("item", {}): g.vault.append(e.item)

static func step(g: Dictionary) -> void:
	if g.enemies.is_empty() and g.raiding:
		if g.band.waves <= 0: _won(g)
		elif not g.band.next:
			g.band.next = g.time + 3 * Data.HOUR
			Sim.say(g, "They fall back to their fires. There are more of them: %s." % ("one more wave" if g.band.waves == 1 else "%d more waves" % g.band.waves), "bad")
		elif g.time >= g.band.next:
			g.band.waves -= 1
			g.band.next = 0
			_spawn(g, g.band.kind)
		return
	if g.enemies.is_empty():
		if g.time >= g.next_raid and not Karma.spared(g):
			g.band = {"kind": g.raid_kind, "seen": true, "next": 0, "waves": (1 + g.hard) if g.raid_kind == "siege" else 0}
			g.treasures.blood = g.time
			g.band.woken = not Relics.home(g, "wake").is_empty()
			Battle.begin(g)
			Bastion.begin(g)
			_spawn(g, g.raid_kind)
			Guests.call_allies(g)
			_brace(g)
			Callings.brace(g)
			Flags.alarm(g)
			Aegis.alarm(g)
		elif g.time >= g.next_thief and Brain.hour(g) >= 23:
			g.next_thief = g.time + int(Rng.between(g, 7, 12) * Data.DAY / [0.6, 1.0, 1.5][g.hard])
			if g.goal >= 6 and g.next_raid - g.time > Data.DAY / 2 and not Relics.on(g, "banner"):
				g.band = {"kind": "thief", "seen": false, "next": 0, "waves": 0}
				_spawn(g, "thief")
		return
	if Battle.on(g): Battle.tick(g)
	if int(g.time) % 5 == 0: _survey(g)
	Flags.step(g)
	Aegis.step(g)
	Charts.step(g)
	Might.step(g)
	Beasts.watch(g)
	if g.enemies.is_empty(): return
	for e: Dictionary in g.enemies.duplicate():
		_enemy(g, e)
		if not g.raiding: return
	for r: Dictionary in g.rooms:
		if r.type != "tower" or not r.done or not g.band.get("seen", true): continue
		r.cool -= 1
		if r.cool > 0: continue
		var c := Vector2(r.x + 0.5, r.y + 0.5)
		for e: Dictionary in g.enemies:
			if Bastion.sees(g, r, e.pos):
				r.cool = 14
				g.fx.append({"pos": c, "to": e.pos, "kind": "bolt"})
				_hit_enemy(g, e, (8.0 * FengShui.power(g, r) + g.time / Data.DAY * 0.1) * (1.0 + g.array * 0.005) * Bastion.cross(g, r, e.pos), {}, Essence.strike(r))
				break
	if g.enemies.is_empty(): return
	if g.time >= g.raid_ends:
		# Before a wall that nobody broke through they lose the day, and we do not.
		if Bastion.holds(g) and g.band.get("kind", "") != "thief" and not g.band.get("lost", false) and not g.enemies.any(func(e: Dictionary) -> bool: return Bastion.inside(g, e.pos)):
			Sim.say(g, "They have stood before our walls for a whole day. Now they go home.", "good")
			g.enemies = []
			_won(g)
			return
		_leave(g, "The attackers withdraw.")

## Fighters take what will help them before the first blow.
static func _brace(g: Dictionary) -> void:
	for d: Dictionary in g.disciples:
		if Person.sum(d, "ward") and wants_to_fight(g, d): d.ward += Person.max_hp(d) * Person.sum(d, "ward")
		if g.pills.vigor > 0 and wants_to_fight(g, d):
			Furnace.swallow(g, d, "vigor")
			d.tiger = true

static func _over(g: Dictionary) -> void:
	Might.over(g)
	Arms.after_fight(g)
	for d: Dictionary in g.disciples:
		d.tiger = false
		d.ward = 0.0
		d.slip = 0.0
		d.drawn = false
		d.lifted = false
		d.begun = false
		d.risen = false
	Talisman.rest(g)

static func _won(g: Dictionary) -> void:
	_over(g)
	if g.band.get("kind", "") == "thief":
		g.raiding = false
		Sim.say(g, "The thieves are caught, and everything is back where it belongs." if not g.band.get("lost", false) else "The rest of the thieves are caught.", "good")
		return
	Battle.over(g, true)
	Tenets.beaten(g)
	if g.band.get("night", false): Year.seen_out(g)
	elif g.raid_kind == "beast": Beasts.wounded(g)
	_turn(g)
	Karma.held(g)
	g.raids += 1
	Bygone.held(g)
	g.fame += 5 if g.band.get("kind", "") == "siege" else 1
	if g.raid_kind in ["rival", "siege"]: Zodiac.turn_up(g, 14, "One of them dropped something green in the grass: %s.")
	Sim.say(g, "The siege is broken." if g.band.get("kind", "") == "siege" else "The attackers are beaten back.", "good")
	var fought: Array = g.disciples.filter(func(d: Dictionary) -> bool: return d.task.get("kind", "") == "fight")
	for d: Dictionary in fought: Titles.did(d, "raid")
	for d: Dictionary in g.disciples:
		Person.feel(g, d, "We held the mountain", 6, 2)
		for o: Dictionary in fought:
			if fought.has(d) and o.id > d.id:
				Person.change_bond(g, d, o, 4)
				Mind.remember(g, d, "battle", "%s stood beside me in the fight" % o.name.get_slice(" ", 1), 5, o.id)
				Mind.remember(g, o, "battle", "%s stood beside me in the fight" % d.name.get_slice(" ", 1), 5, d.id)
	if g.raid_kind in ["rival", "siege"]:
		g.sects[g.raid_sect].power = maxf(20, g.sects[g.raid_sect].power - (4 if g.band.get("fled", false) else 8))
		Sects.change(g, g.raid_sect, 8, "We beat their raiders")
		g.sects[g.raid_sect].struck = g.time
		War.tally(g, g.raid_sect, 1)
		Campaign.raided(g, true)
	Peers.over(g, true)
	_schedule(g)
	Campaign.after_raid(g)
	Story.after(g, true)

static func _schedule(g: Dictionary) -> void:
	g.raiding = false
	g.foretold = false
	g.array *= 0.5
	g.plan = ""
	Saga.scattered(g)
	g.next_raid = g.time + int(Rng.between(g, 5, 8) * [1.25, 1.0, 0.8][g.hard] * (1.0 + 0.3 * mini(3, g.band.get("dead", 0))) * (1.9 if Relics.on(g, "banner") else 1.0) * Heaven.gap(g) * Bygone.gap(g) * Reckon.lure(g) * Data.DAY)
	g.raid_warned = false
	g.raid_sect = Sects.most_hostile(g)
	g.raid_kind = "rival" if g.raid_sect and Rng.chance(g, [0.5, 0.7, 0.75][g.hard]) else "beast"
	# A sect at war with us has other things on its mind than waiting.
	if g.feud and g.raid_sect != g.feud.sect and Rng.chance(g, 0.65):
		g.raid_sect = g.feud.sect
		g.raid_kind = "rival"
	# Sects that are not our friends come to see what we are worth, without waiting to hate us.
	if not g.raid_sect and g.hard and g.time > 14 * Data.DAY and Rng.chance(g, 0.4):
		var near: Array = g.sects.keys().filter(func(id: String) -> bool: return g.sects[id].rel < 12 and not War.quiet(g, id))
		if near:
			g.raid_sect = Rng.pick(g, near)
			g.raid_kind = "rival"
	if g.raid_sect and g.sects[g.raid_sect].rel <= -45 and g.time > [40, 26, 16][g.hard] * Data.DAY and Rng.chance(g, 0.45): g.raid_kind = "siege"

static func _leave(g: Dictionary, text: String, robbed := false) -> void:
	for e: Dictionary in g.enemies.duplicate():
		if e.get("loot", {}) or e.get("item", {}): g.band.lost = true
		Relics.stolen(g, e.get("item", {}), g.band.get("kind", ""))
	Battle.over(g, false)
	if g.band.get("kind", "") != "thief": Peers.over(g, false)
	g.enemies = []
	if g.raid_kind in ["rival", "siege"] and g.band.get("kind", "") != "thief":
		g.sects[g.raid_sect].struck = g.time
		War.tally(g, g.raid_sect, -1)
		Campaign.raided(g, false)
	_over(g)
	var broken: bool = robbed or Karma.broken(g)
	if g.band.get("kind", "") == "thief": g.raiding = false
	else:
		_schedule(g)
		Campaign.after_raid(g)
	Sim.say(g, text, "info")
	if broken and g.band.get("kind", "") != "thief": Karma.fell(g)
	Story.after(g, false, robbed)

## Where an attacker is heading: a person, the stores, a building, or away with what they took.
static func _prey(g: Dictionary, e: Dictionary) -> Dictionary:
	var foe := {}
	var best := 1e9
	# What is the same for all of them is asked once: in a great battle this runs over thousands of pairs.
	var at: Vector2 = e.pos
	var weak: bool = e.aim == "weak"
	var picky: bool = g.hard == 2 and e.human
	var now: float = g.time
	var mark: int = g.battle.foe.mark if Battle.on(g) and g.battle.foe.get("order", "") == "hunt" else -1
	var two: bool = Siege.on(g) and g.away.duel
	var wall := Siege.shut(g)
	for d: Dictionary in g.disciples:
		if d.downed or two and Siege.barred(g, d.id, e.id): continue
		var dist: float = at.distance_to(d.pos)
		if wall and not Siege.inside(g, d.pos): dist += 30
		# Some hunt the weakest they can see instead of the nearest.
		if weak and dist < 16: dist = dist * 0.3 + d.hp / 12.0
		# On Merciless, people also go for whoever their element beats.
		elif picky and (dist - 4 < best or mark == d.id): dist += Elements.standing(d, e.get("el", "")) * 4
		if mark >= 0 and mark == d.id: dist = dist * 0.4 - 1
		if d.get("unseen", 0) > now: dist += 60
		if d.get("tall", 0) > now: dist = dist * 0.3 - 2
		if dist < best:
			best = dist
			foe = d
	return foe

static func _enemy(g: Dictionary, e: Dictionary) -> void:
	# Among many, an enemy looks about every third step and keeps to whom it chose in between.
	var foe := {}
	if Crowd.many(g) and (int(g.time) + int(e.id)) % 3 and e.has("prey"): foe = Person.find(g, e.prey)
	if foe.is_empty() or foe.downed: foe = _prey(g, e)
	e.prey = foe.get("id", -1)
	if e.aim == "relic": foe = _keeper(g, e, foe)
	if foe.is_empty() and g.band.get("kind", "") != "thief" and not (Aegis.up(g) and not Aegis.inside(g, e.pos)):
		_rob(g)
		return
	if War.on(g) and (Siege.waits(g, e, foe) or War.waits(g, e, foe)): return
	e.cool -= 1
	if e.has("bleed") and int(g.time) % 8 == 0:
		var b: Dictionary = e.bleed
		b.left -= 1
		if b.left <= 0: e.erase("bleed")
		_hit_enemy(g, e, b.by, Person.find(g, b.who))
		if not g.enemies.has(e): return
	if e.get("still", 0) > g.time: return
	if foe and Battle.on(g) and Battle.rests(g, e):
		var from: Vector2 = e.pos - foe.pos
		if e.path.is_empty() and from.length() < 7: e.path = World.path(g, e.pos, Vector2i((e.pos + from.normalized() * 4).round().clamp(Vector2.ONE, Vector2(g.w - 2, g.h - 2))))
		if from.length() > 1.4 or e.cool > 0:
			_go(g, e)
			return
	var dist: float = e.pos.distance_to(foe.pos) if foe else 99.0
	var to := Vector2i(foe.pos.round()) if foe else World.center(g)
	if e.aim == "flag" and Flags.by_id(g, e.get("flag", -1)).is_empty():
		e.aim = e.get("plain", "people")
		e.erase("goal")
	if e.aim == "pillar" and (not Aegis.up(g) or Aegis.by_id(g, e.get("pillar", -1)).is_empty()): e.aim = e.get("plain", "people")
	if Aegis.stops(g, e, foe) or Bastion.stops(g, e, foe): return
	var shut := Bastion.rush(g, e)
	if e.get("astray", 0) > g.time and dist > 1.4:
		_go(g, e)
		return
	if e.aim in ["stores", "rooms", "away", "flag", "town"]:
		# Someone blocking the way has to be dealt with, except by a thief already running.
		if dist > 1.4 or e.aim == "away" or foe.task.get("kind", "") != "fight":
			if not e.has("goal"):
				var next: Variant = Below.mark_for(g, e) if e.aim == "town" else _mark(g, e)
				if next == null:
					# They have had enough of the town, or there is nothing left of it.
					e.aim = e.get("plain", "people")
					e.path = []
					return
				e.goal = next
			to = e.goal
			dist = e.pos.distance_to(Vector2(to))
			if dist <= 1.2:
				_reached(g, e)
				return
			dist = 99.0
	if e.aim == "pillar" and dist > 1.4:
		to = Vector2i(Aegis.where(Aegis.by_id(g, e.pillar)))
		dist = 99.0
	var arm := 1.4
	var fig := Zhen.mine(g, "them", e.id) if e.aim == "people" and Battle.on(g) and not shut else {}
	var own: Variant = Zhen.seat(fig, e.id)
	if own != null and Siege.on(g) and not World.reachable(g, roundi(own.x), roundi(own.y)): own = null
	if own != null:
		to = Vector2i((own as Vector2).round())
		if e.pos.distance_to(own) < 2.5 and World.reachable(g, to.x, to.y):
			e.path = []
			var step: Vector2 = e.pos.move_toward(own, 0.15 * World.pace(g, e.pos) * Flags.drag(g, e.pos, true))
			if not Bastion.bars(g, e, step): e.pos = step
			if e.pos.distance_to(own) < Zhen.NEAR: arm += Zhen.THEIRS[g.hard] + Forms.gift(fig.form, "reach")
	if dist <= arm and foe:
		e.path = []
		if e.cool <= 0:
			e.cool = 12
			var blow: float = e.atk * Rng.between(g, 0.8, 1.2) * (2.2 if Might.tall(g, e) else 1.0)
			if e.get("power", "") == "first" and not e.get("drawn", false):
				e.drawn = true
				blow *= 2.5
			if e.get("power", "") == "stagger": foe.cool += 8
			blow = Lore.strikes(g, e, foe, blow) * Clash.edge(Combat.arm(e), Combat.arm(foe))
			Clash.blow(g, e)
			_swing(g, e, foe.pos, e.get("el", ""), 1.3 if e.get("captain", false) else 1.0)
			_hurt(g, foe, blow, e.get("el", ""), e)
			if Relics.has(foe, "eel"): _hit_enemy(g, e, blow * 0.4, foe, "water")
			if Person.sum(foe, "thorns") and g.enemies.has(e): _hit_enemy(g, e, blow * Person.sum(foe, "thorns"), foe)
			if foe.downed and g.plan == "relic" and g.enemies.has(e): _snatch(g, e, foe)
		return
	if own != null and e.path.is_empty() and e.pos.distance_to(own) < 2.5: return
	if own == null and Battle.on(g) and not shut and e.aim == "people" and not Siege.apart(g, e.id) and Battle.behind(g, e, dist): return
	if e.path.is_empty() or int(g.time + e.id) % 12 == 0: e.path = Bastion.path(g, e.pos, to)
	_go(g, e)

static func _go(g: Dictionary, e: Dictionary) -> void:
	if e.path.is_empty(): return
	var step: Vector2 = e.pos.move_toward(Vector2(e.path[0]), (0.2 if e.kind == "Thief" else 0.15) * World.pace(g, e.pos) * Flags.drag(g, e.pos, true) * (Bastion.RUBBLE if Bastion.climbs(g, e.pos) else 1.0))
	if Bastion.bars(g, e, step): return
	e.pos = step
	if e.pos.distance_to(Vector2(e.path[0])) < 0.01: e.path.pop_front()

## Those sent for a treasure go for whoever wears it, and for the stores when it lies there.
static func _keeper(g: Dictionary, e: Dictionary, near: Dictionary) -> Dictionary:
	for f: Dictionary in wanted(g):
		if f.where == "vault":
			e.aim = "stores"
			return near
		if not f.who.downed: return f.who
	e.aim = "people"
	return near

static func _snatch(g: Dictionary, e: Dictionary, d: Dictionary) -> void:
	for it: Dictionary in d.gear.values():
		if not it.get("unique", "") or Relics.bound(it): continue
		Items._drop(g, d, it)
		_carry(g, e, it)
		return

static func _carry(g: Dictionary, e: Dictionary, it: Dictionary) -> void:
	it.loan = false
	e.item = it
	e.aim = "away"
	e.erase("goal")
	e.path = []
	Sim.say(g, "They have %s, and are running for the pass!" % it.name, "bad")

static func _mark(g: Dictionary, e: Dictionary) -> Vector2i:
	if e.aim == "away": return Vector2i(Guests.edge(g))
	if e.aim == "flag":
		var f := Flags.by_id(g, e.get("flag", -1))
		return Vector2i(f.x, f.y) if f else World.center(g)
	var done: Array = g.rooms.filter(func(r: Dictionary) -> bool: return r.done and (r.type not in ["altar", "stars"]))
	var seat := Court.hall(g)
	if e.aim == "stores":
		if g.plan == "relic" and Court.hung(g): return Vector2i(seat.x + 2, seat.y + 1)
		var store: Array = done.filter(func(r: Dictionary) -> bool: return r.type == "treasury")
		if store.is_empty(): store = done.filter(func(r: Dictionary) -> bool: return r.type == "kitchen")
		if store: return Vector2i(store[0].x, store[0].y + 1)
		return World.center(g)
	done.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return e.pos.distance_squared_to(Vector2(a.x, a.y)) < e.pos.distance_squared_to(Vector2(b.x, b.y)))
	if done.is_empty(): return World.center(g)
	# Whoever lays siege wants the heart of the sect.
	if g.raid_kind == "siege" and seat and seat.done: done[0] = seat
	e.room = done[0].id
	return Vector2i(done[0].x + 1, done[0].y + 1)

static func _reached(g: Dictionary, e: Dictionary) -> void:
	if e.cool > 0: return
	match e.aim:
		"town": Below.sacks(g, e)
		"away":
			g.enemies.erase(e)
			g.band.fled = true
			if g.band.get("kind", "") != "thief" and not e.loot and not e.get("item", {}): return
			g.band.lost = true
			var took := Sim.cost_text(e.loot)
			if e.get("item", {}): took = e.item.name + (", " + took if took else "")
			Relics.stolen(g, e.get("item", {}), g.band.kind)
			Sim.say(g, "%s got away with %s." % ["A thief" if e.kind == "Thief" else "One of them", took if took else "nothing"], "bad")
			if g.enemies.is_empty() and g.band.kind == "thief": g.raiding = false
		"flag":
			e.cool = 10
			var f := Flags.by_id(g, e.get("flag", -1))
			if f.is_empty() or Flags.pull(g, f, 11.0):
				g.battle.foe.erase("eye")
				e.aim = e.get("plain", "people")
				e.erase("goal")
		"stores":
			e.cool = 10
			e.busy = e.get("busy", 0) + 1
			if e.busy < 4: return
			if g.plan == "relic":
				for f: Dictionary in wanted(g):
					if f.where != "vault": continue
					g.vault.erase(f.item)
					_carry(g, e, f.item)
					return
			var part: float = [0.08, 0.12, 0.16][g.hard] * (1.5 if g.plan == "purse" else 1.0) / (Works.GUARD[Works.best(g.rooms, "treasury")] * Refit.best(g, "treasury") if Works.best(g.rooms, "treasury") else 1.0)
			e.loot = {}
			for res: String in ["spirit", "herbs", "rice", "ore"]:
				var n := int(g.stock[res] * part + 0.5)
				if n:
					g.stock[res] -= n
					e.loot[res] = n
			if g.vault and part > 0.1 and Rng.chance(g, 0.35):
				e.item = Rng.pick(g, g.vault)
				g.vault.erase(e.item)
			e.aim = "away"
			e.erase("goal")
			e.path = []
		"rooms":
			e.cool = 12
			var r := Brain.room(g, e.get("room", -1))
			if r.is_empty() or not r.done:
				e.erase("goal")
				return
			r.harm = r.get("harm", 0.0) + e.atk * 1.4
			g.fx.append({"pos": e.pos, "text": "crack", "kind": "hurt"})
			if g.plan == "fire" and Rng.chance(g, 0.3): Bastion.kindle(g, r)
			if r.harm < Bastion._limit(g, r): return
			Bastion.wreck(g, r)
			e.erase("goal")

static func _rob(g: Dictionary) -> void:
	if War.on(g): return
	for res: String in g.stock: g.stock[res] = int(g.stock[res] * 0.7)
	_leave(g, "With nobody left standing, the attackers carry off a third of the stores.", true)

static func _hurt(g: Dictionary, d: Dictionary, raw: float, el := "", from := {}) -> void:
	if from and Might.turned(g):
		g.fx.append({"pos": from.pos, "text": "turned back", "kind": "hit"})
		_hit_enemy(g, from, raw, {}, el)
		return
	if Might.tall(g, d): raw *= 0.5
	raw *= Beyond.taken(g, d)
	var k := Elements.edge(el, Elements.guards(d))
	if Battle.evens(g, d): k = minf(k, 1.0)
	raw *= (1.0 - Fate.sum(g, "take") / 100.0) * k * Battle.theirs(g, d, from) * (Battle.PACE if Battle.on(g) else 1.0)
	if g.disciples.any(func(o: Dictionary) -> bool: return not o.downed and Relics.has(o, "gate") and o.pos.distance_to(d.pos) < 5.5): raw *= 0.6
	if d.slip > 0 and Rng.chance(g, d.slip):
		d.slip = maxf(0, d.slip - 0.25)
		g.fx.append({"pos": d.pos, "text": "miss", "kind": "hit"})
		return
	if Arms.turns(g, d):
		g.fx.append({"pos": d.pos, "text": "miss", "kind": "hit"})
		return
	if Rng.chance(g, Stats.dodge(d) / 100.0):
		g.fx.append({"pos": d.pos, "text": "dodge", "kind": "hit"})
		Person.learn(d, "step", 0.4)
		return
	if g.raiding: raw *= 1.0 - g.array * 0.0015
	raw *= (1.1 if Zodiac.perilous(g, d) else 1.0) * (0.92 if Four.on(g, "tortoise") else 1.0) * Wardens.gift(g, "take") * Heaven.hit(g)
	var dmg := Beasts.cover(g, d, raw * (1.0 - Person.armor(d)) * Flags.shield(g, d.pos, false) * Bastion.shelter(g, d))
	if dmg <= 0: return
	Person.learn(d, "guard", 0.15)
	var fig := Zhen.mine(g, "us", d.id) if Battle.on(g) else {}
	var part := Forms.gift(fig.form, "share") if fig and fig.up else 0.0
	if part:
		# The links carry it on. Nobody falls from a wound that was not theirs.
		var by := Zhen.beside(g, fig, d, Zhen.ours(g))
		for o: Dictionary in by: o.hp = maxf(minf(o.hp, 1), o.hp - dmg * part / by.size())
		if by: dmg *= 1.0 - part
	if d.ward > 0:
		var held := minf(d.ward, dmg)
		d.ward -= held
		dmg -= held
	d.hp -= dmg
	Bastion.note(g, d.pos, dmg, false, false)
	Flesh.gain(d, dmg * 0.35)
	var felt := {"pos": d.pos, "text": str(roundi(dmg)), "kind": "hurt", "el": el if k > 1 else "", "weak": k < 1,
		"id": d.id, "share": dmg / maxf(1, Person.max_hp(d)), "from": from.pos if from else d.pos, "with": arm(from) if from else "", "me": Myself.is_me(d)}
	g.fx.append(felt)
	if d.hp > 0: return
	if Relics.beast_age(d, "bird") >= 3 and not d.get("lifted", false):
		d.lifted = true
		d.hp = Person.max_hp(d) * 0.5
		Sim.say(g, "%s went down in a ring of fire, and stood up in it." % d.name, "good", d.id)
		return
	if Person.sum(d, "rise") and not d.get("risen", false):
		d.risen = true
		d.hp = Person.max_hp(d) * 0.45
		Sim.say(g, "%s went down, and got up again as if nobody had told them." % d.name, "good", d.id)
		return
	d.hp = 0.0
	d.downed = true
	felt.fell = true
	Beyond.struck(g, d)
	Might.stir(d, "near")
	Bastion.note(g, d.pos, 0.0, false, true)
	if Myself.is_me(d): Myself.struck(g)
	Habit.lesson(d, "fight", 0.8)
	if el: Habit.lesson(d, "el_" + el, 0.6)
	d.task = {}
	if Rng.chance(g, [0.01, 0.045, 0.1][g.hard] * Heaven.dies(g) * (1.0 if g.raids < 3 else 2.2) * pow(0.5, g.band.get("dead", 0)) * clampf(1.0 - 0.05 * Stats.edge(d, "luck"), 0.4, 1.5)) and not Relics.on(g, "seed") and not Relics.saves(g, d) and not Fate.spares(g, d):
		# Every death in a raid makes the next one less likely: they came for the stores, not for a massacre.
		g.band.dead = g.band.get("dead", 0) + 1
		Sim.say(g, ("%s died in the secret realm." if Realm.fighting(g) else "%s died on the road, far from home." if Roam.here(g) else "%s was killed on their mountain." if War.on(g) else "%s was killed defending the sect.") % d.name, "bad")
		Person.remove(g, d, true)
	else:
		Sim.say(g, "%s has been struck down." % d.name, "bad", d.id)
		if Rng.chance(g, 0.25): Person.scar(g, d, "limp")

## How far along the enemy is: the calendar, held back when the sect has been brought low, so that one lost raid is not the end.
static func pressure(g: Dictionary) -> float:
	var day: float = g.time / float(Data.DAY)
	return (minf(day, day * 0.35 + Sects.my_power(g) * 0.17) if Heaven.pity(g) else day) * Endless.mod(g, "raid", 1.0) * Heaven.size(g) * (1.0 + g.tide) * (g.omen if g.raid_kind == "beast" else 1.0) * (1.0 + 0.07 * Relics.weight(g)) * Story.weight(g) * Karma.grip(g)

## Raiders talk. A sect that buried people is left with less worth taking; on Merciless, one that never bleeds draws bigger bands.
static func _turn(g: Dictionary) -> void:
	var dead: int = g.band.get("dead", 0)
	if dead and Heaven.pity(g): g.tide = maxf(-0.5, minf(0.0, g.tide) - 0.14 * mini(3, dead))
	elif g.tide < 0: g.tide = minf(0.0, g.tide + 0.12)
	elif g.hard == 2: g.tide = minf(0.3, g.tide + 0.05)

## Health and blow of an ordinary attacker today.
static func strength(g: Dictionary) -> Array:
	var day := pressure(g)
	var k := sqrt(Karma.mod(g, "raid"))  # half of what a decision changed shows in their health, half in their blows
	return [(26 + day * 2.3) * [0.75, 1.1, 1.25][g.hard] * Heaven.health(g) * k, (4 + day * 0.21) * [0.7, 1.25, 1.35][g.hard] * k]

static func size(g: Dictionary) -> int:
	return clampi(1 + int(pressure(g) / 11.0 * [0.7, 1.05, 1.65][g.hard]) + _crowd(g) / 8 + Karma.pack(g), 1, 8 + _crowd(g) / 6)

## A large sect is worth a larger raid.
static func _crowd(g: Dictionary) -> int: return maxi(0, g.disciples.size() - 14)

static func _spawn(g: Dictionary, what: String) -> void:
	var day := pressure(g)
	var c := Vector2(World.center(g))
	var at := Vector2i.ZERO
	var home := Wide.home(g)
	for _i in 3000:
		var p := home.position + Vector2i(Rng.i(g, 1, home.size.x - 2), Rng.i(g, 1, home.size.y - 2))
		if World.reachable(g, p.x, p.y) and Vector2(p).distance_to(c) > at.distance_to(Vector2i(c)) * float(at != Vector2i.ZERO) and Vector2(p).distance_to(c) < 19 and _road(g, p) <= 28:
			at = p
			if Vector2(p).distance_to(c) > 14: break
	var outside := Bastion.landing(g, what in ["rival", "siege"])
	if outside != Vector2i.ZERO: at = outside
	if what == "siege" and Campaign.tents(g) and g.raid_sect == Campaign.now(g).foe: at = Campaign.now(g).field
	var low := Below.landing(g, what) if not (what == "siege" and Campaign.tents(g)) else Vector2i.ZERO
	if low != Vector2i.ZERO: at = low
	if at == Vector2i.ZERO: at = World.center(g)
	var human: bool = what != "beast"
	var kind: String = "Thief" if what == "thief" else (Sects.ALL[g.raid_sect].fighter if human else (g.raid_beast if g.raid_beast else Rng.pick(g, Elements.BEASTS.keys())))
	g.raid_beast = ""
	g.band.beast = Beasts.BODY.get(kind, "") if what == "beast" else ""
	var el: String = "" if what == "thief" else (Sects.ALL[g.raid_sect].el if human else Elements.BEASTS[kind])
	var k := {"Ash wolf": [1.0, 1.0], "Stone boar": [1.5, 0.8], "Mist lynx": [0.75, 1.3], "Thief": [0.8, 0.7]}.get(kind, [1.15, 1.15]) as Array
	var n := size(g)
	if what == "thief": n = 1 + int(day / 25.0)
	var plan: String = g.plan if what in ["rival", "siege"] else ""
	if plan == "away" and g.region.trips.reduce(func(v: int, t: Dictionary) -> int: return v + t.party.size(), 0) >= 2: n += 2
	n = mini(n, [8, 9, 12][g.hard] + _crowd(g) / 6)
	if what != "thief" and g.raids > 1: n += Heaven.more(g)
	var band := Battle.muster(g, n) if human and what != "thief" else [n, 1.0]
	n = roundi(band[0] * (Campaign.press(g) if human and what != "thief" else 1.0))
	# Clever attackers do not all run at the nearest sword.
	var aims: Array = {"thief": ["stores"], "beast": {"Mist lynx": ["weak"], "Stone boar": ["people", "rooms"]}.get(kind, ["people"]), "rival": ["people", "stores", "people", "weak"], "siege": ["people", "rooms", "weak", "people"]}[what]
	aims = {"purse": ["stores"], "wounded": ["weak"], "fire": ["rooms", "rooms", "people"], "relic": ["relic", "relic", "people"]}.get(plan, aims)
	if g.hard == 0 and what != "thief" or g.raids < 2 and what == "beast": aims = ["people"]
	var other := _across(g, at) if plan == "flank" else at
	for i in n:
		var hp: float = strength(g)[0] * k[0] * band[1] * (0.84 if g.trap and g.trap == g.next_raid else 1.0)
		g.enemies.append({"id": g.next_id, "kind": kind, "el": el, "pos": Vector2(other if i % 2 else at) + Vector2(0.3 * (i % 3), 0.3 * (i / 3)), "hp": hp, "max_hp": hp, "atk": strength(g)[1] * k[1] * band[1], "human": human, "path": [], "cool": 0, "aim": aims[i % aims.size()], "loot": {}, "item": {}})
		g.next_id += 1
	if human and what != "thief":
		_head(g, at, n)
		Relics.arm(g)
		Battle.captain(g)
		Might.arm(g)
		Beyond.arm(g)
	if low != Vector2i.ZERO: Below.aims(g)
	if what != "thief" and Relics.home(g, "wind"):
		for e: Dictionary in g.enemies: e.hp *= 0.75
		Sim.say(g, "The wind on the pass turned round and looked at them. They arrive bent double.", "good")
	if Year.tonight(g) and what == "beast": Year.walk(g)
	g.omen = 1.0
	g.raiding = true
	g.raid_ends = g.time + Data.DAY
	if what == "thief": return
	Sim.say(g, "%s! %d %s in the valley." % ["The %s %s" % [Sects.ALL[g.raid_sect].name, "lays siege to us" if what == "siege" else "attacks"] if human else "Beasts attack", n, kind if n == 1 else {"Ash wolf": "Ash wolves", "Mist lynx": "Mist lynxes"}.get(kind, kind + "s")], "bad")
	g.fx.append({"pos": Vector2(at), "kind": "raid"})

## Steps from a place to the middle of the valley, round ridges and over fords.
static func _road(g: Dictionary, p: Vector2i) -> int: return World.path(g, p, World.center(g)).size()

## The far side of the valley from where the first of them stand.
static func _across(g: Dictionary, at: Vector2i) -> Vector2i:
	var c := World.center(g)
	var want := c * 2 - at
	var best := at
	for y in range(want.y - 6, want.y + 7):
		for x in range(want.x - 6, want.x + 7):
			if World.reachable(g, x, y) and Vector2(x - want.x, y - want.y).length() < Vector2(best - want).length() and _road(g, Vector2i(x, y)) <= 34: best = Vector2i(x, y)
	return best

## Someone we used to know, walking in front.
static func _head(g: Dictionary, at: Vector2i, n: int) -> void:
	_old_friend(g)
	Story.head(g)
	Peers.lead(g)

static func _old_friend(g: Dictionary) -> void:
	var x := Saga.leader(g)
	if x.is_empty() or g.enemies.any(func(e: Dictionary) -> bool: return e.get("exile", -1) == x.id): return
	var d: Dictionary = x.person
	var e: Dictionary = g.enemies[-1]
	e.merge({"exile": x.id, "name": d.name, "aim": "people", "hp": maxf(e.hp * 1.5, Person.max_hp(d) * 1.6)}, true)
	e.max_hp = e.hp
	if Elements.own(d): e.el = Elements.own(d)
	e.atk = maxf(e.atk * 1.2, Person.attack(d) * 0.8)
	Sim.say(g, "%s is walking in front of them, and does not look away." % d.name, "bad")
