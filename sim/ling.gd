class_name Ling
## Spirit goods 灵品: what our workshops make when a cultivator puts some of their own Qi into the work.
## Every one of them does something for cultivation. They are used by themselves, where they are needed, unless it is forbidden.

const KEEP := 12  ## pieces of a kind before a workshop goes back to ordinary work
const RANK := 1  ## the hand must have come this far

static func fresh(g: Dictionary) -> void:
	if not g.has("dao"): g.dao = {"rng": hash(int(g.seed) * 101 + 3203) & 0xffffffff}
	for x: Array in [["have", {}], ["use", {}], ["full", {}], ["made", 0], ["used", 0]]:
		if not g.dao.has(x[0]): g.dao[x[0]] = x[1].duplicate() if x[1] is Dictionary else x[1]
	for k: String in DaoLore.LING:
		if not g.dao.have.has(k): g.dao.have[k] = [0, 0, 0, 0, 0]
		if not g.dao.use.has(k): g.dao.use[k] = true

static func name_of(k: String) -> String: return DaoLore.LING[k].name

static func does(k: String, q: int) -> String: return DaoLore.LING[k].does % DaoLore.LING[k].by[q]

static func count(g: Dictionary, k: String) -> int:
	var n := 0
	for v: int in g.dao.have[k]: n += v
	return n

# --- making them ---

static func able(d: Dictionary, k: String) -> bool: return d.stage >= 1 and Wares.rank(d, k) >= RANK

## Why no spirit goods come out of this workshop, or "".
static func problem(g: Dictionary, r: Dictionary) -> String:
	var k := Wares.ware(g, r)
	if count(g, k) >= KEEP: return "Enough of it is in store"
	if not Person.everyone(g).any(func(d: Dictionary) -> bool: return able(d, k) and (d.get("bench", -1) == r.id or d.get("bench", -1) < 0)): return "It takes a cultivator who is at least an apprentice of this craft"
	return "" if Sim.can_afford(g, DaoLore.LING[k]["in"]) else "Not enough to make it from"

## True when this round became a spirit round. Whoever works gives a little of their own Qi.
static func made(g: Dictionary, d: Dictionary, r: Dictionary, k: String) -> bool:
	if not r.get("ling", false) or not able(d, k) or count(g, k) >= KEEP or not Sim.can_afford(g, DaoLore.LING[k]["in"]): return false
	Sim.pay(g, DaoLore.LING[k]["in"])
	var o := odds(g, d, r, k)
	for i in int(DaoLore.LING[k].out): g.dao.have[k][Wares._roll(g, o)] += 1
	g.dao.made += int(DaoLore.LING[k].out)
	if not Cultivation.is_full(d): d.qi = maxf(0, d.qi - Cultivation.need(d) * 0.004)
	Titles.did(d, "forge")
	Wares.practise(g, d, k, 1.4)
	return true

static func odds(g: Dictionary, d: Dictionary, r: Dictionary, k: String) -> Array: return Wares.spread(Wares.aim(g, d, r, k) - 0.7 + d.stage * 0.13)

# --- using them ---

static func best(g: Dictionary, k: String) -> int:
	for q in range(4, -1, -1): if g.dao.have[k][q] > 0: return q
	return -1

## What the best one of a kind would give right now. 0: there is none, or it is not to be touched.
static func power(g: Dictionary, k: String) -> int:
	if not g.has("dao") or not g.dao.use[k]: return 0
	var q := best(g, k)
	return DaoLore.LING[k].by[q] if q >= 0 else 0

## Uses up the best one, and gives back what it did.
static func spend(g: Dictionary, k: String) -> int:
	var v := power(g, k)
	if v:
		g.dao.have[k][best(g, k)] -= 1
		g.dao.used += 1
	return v

## A new pill goes into a jade bottle, if there is one.
static func bottled(g: Dictionary, grade: int) -> int:
	var v := spend(g, "china")
	return mini(3, grade + 1) if v and Rng.chance(g, v / 100.0) else grade

static func cups(g: Dictionary) -> int: return ceili(g.disciples.size() / 15.0)

static func drink(g: Dictionary, d: Dictionary) -> void:
	var v := spend(g, "tea")
	if not v: return
	d.insight = minf(100, d.insight + v)
	d.toxin = maxf(0, d.get("toxin", 0.0) - v)
	Person.feel(g, d, "A cup of dawn tea, and the hill was suddenly clear", 4, 1.5)

static func toast(g: Dictionary, d: Dictionary) -> void:
	var v := spend(g, "wine")
	if not v: return
	if d.law and Cultivation.grows(g, d) and not Cultivation.is_full(d): Cultivation.gain(g, d, Cultivation.need(d) * v / 100.0)
	d.hp = minf(Person.max_hp(d), d.hp + 6 + v * 3)
	d.demon = minf(100, d.demon + 1.5)
	Person.feel(g, d, "Flame wine, all the way down", 3, 1)

static func dress(g: Dictionary, d: Dictionary) -> void:
	var v := spend(g, "silk")
	if v: d.robe = v

## Once a day the tea, the wine and the robes find whoever needs them most.
static func share_out(g: Dictionary) -> void:
	for i in cups(g):
		if power(g, "tea"):
			var who := {}
			for d: Dictionary in g.disciples: if d.stage >= 1 and d.insight < 90 and (who.is_empty() or _near(d) > _near(who)): who = d
			if who: drink(g, who)
		if power(g, "wine"):
			var who := {}
			for d: Dictionary in g.disciples: if d.stage >= 1 and d.demon < 45 and _thirst(d) > 0 and (who.is_empty() or _thirst(d) > _thirst(who)): who = d
			if who: toast(g, who)
	if power(g, "silk"): for d: Dictionary in g.disciples:
		if d.stage >= 6 and not d.has("robe") and Cultivation.grows(g, d) and Cultivation.step(d) >= 2: dress(g, d)

static func _near(d: Dictionary) -> float: return (60 if d.stage == 3 else 0) + Cultivation.step(d) * 20 + d.insight * 0.2 - 30 * int(d.moodlets.any(func(m: Dictionary) -> bool: return str(m.get("text", "")).begins_with("A cup of dawn")))

static func _thirst(d: Dictionary) -> float: return (60 if d.hp < Person.max_hp(d) * 0.6 else 0) + (0.0 if Cultivation.is_full(d) else 40.0 - d.stage * 4.0) - 50 * int(d.moodlets.any(func(m: Dictionary) -> bool: return str(m.get("text", "")).begins_with("Flame wine")))

# --- selling them ---

## Wandering cultivators pay four times what the same thing costs without Qi in it, and less for every one more.
static func price(g: Dictionary, k: String, q: int) -> float:
	return WareLore.LIST[k].base * WareLore.QUALITY[q][1] * 4.0 * (1.0 + g.wares.seal[k] * 0.004) * exp(-g.dao.full.get(k, 0.0) * 0.14) * (float(WareLore.LIST[k].out) / DaoLore.LING[k].out * 0.5 + 0.35)

static func sell(g: Dictionary, k: String, q: int) -> bool:
	if g.dao.have[k][q] <= 0: return false
	var v := price(g, k, q)
	g.dao.have[k][q] -= 1
	g.dao.full[k] = g.dao.full.get(k, 0.0) + 1.0
	Reckon.got(g, "Spirit goods", v)
	return true
