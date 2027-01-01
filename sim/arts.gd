class_name Arts
## Cultivation arts. A heart method (心法) deepens a law; a form (功法) is a fighting art with a power inside it.
## Every art lives in g.arts by number. g.shelf lists those anyone here may read; d.forms is {art: mastery}, d.heart one art or -1.

const WORDS := {
	"wood": [["Verdant", "Ten Thousand Leaf", "Willow", "Rooted", "Spring Rain"], ["Pine", "Vine", "Orchard", "Branch"]],
	"fire": [["Crimson", "Cinder", "Red Lantern", "Unsleeping", "Sunward"], ["Ember", "Phoenix", "Furnace", "Flame"]],
	"earth": [["Patient", "Yellow Clay", "Buried", "Nine Terrace", "Unmoved"], ["Mountain", "Tortoise", "Stone", "Mound"]],
	"metal": [["White", "Cold Edge", "Falling Star", "Autumn", "Unsheathed"], ["Blade", "Needle", "Bell", "Tiger"]],
	"water": [["Deep", "Moonlit", "Returning", "Silent", "Ninth Wave"], ["Tide", "River", "Heron", "Lake"]],
}
const HEARTS := ["Scripture", "Breathing", "Canon", "Heart Verse", "Sutra"]
const HEART_QI := [4, 9, 15, 23, 34]
const TWO := 0.45  ## how much of itself the second half of a joined art brings
const MUSE := 260.0  ## steps of work before an art is finished

static func fresh(g: Dictionary) -> void:
	g.arts = {}
	g.shelf = []
	for a: Array in [["metal", "strike", "Woodcutter's Fist"], ["wood", "step", "Falling Leaf Step"], ["earth", "ward", "Gatekeeper's Bell"]]:
		var id := invent(g, "form", a[0], 0, "", a[1])
		g.arts[id].name = a[2]
		g.shelf.append(id)

## An art nobody has written down for us yet may be one from the book (see Canon); each of those is found once in a game.
static func invent(g: Dictionary, type: String, el: String, tier: int, author: String, power := "", grade := -1, dice := {}, school := "") -> int:
	if dice.is_empty(): dice = g
	var id: int = g.next_id
	g.next_id += 1
	tier = clampi(tier, 0, 4)
	var a := {"id": id, "type": type, "el": el, "tier": tier, "grade": grade if grade >= 0 else Items.roll_grade(dice), "author": author, "secret": false, "power": "", "gift": "", "canon": "", "school": "", "gap": 0, "from": ""}
	var k := _named(g, a, school, dice) if author == "" and power == "" else ""
	if k:
		a.canon = k
		a.name = (Canon.HEARTS if type == "heart" else Canon.FORMS)[k][0]
		if type == "form":
			a.school = Canon.FORMS[k][2]
			a.power = Canon.FORMS[k][4]
	else:
		if type == "form":
			a.school = school if school else Canon.HOME[power] if power else Rng.pick(dice, Canon.SCHOOLS.keys())
			a.power = power if power else Rng.pick(dice, Canon.SCHOOLS[a.school].powers)
		else: a.gift = Rng.pick(dice, ["insight", "health", "attack", "mood", "work", "armor"])
		for _i in 30:
			a.name = "%s %s %s" % [Rng.pick(dice, WORDS[el][0]), Rng.pick(dice, WORDS[el][1]), Canon.SCHOOLS[a.school].noun if type == "form" else Rng.pick(dice, HEARTS)]
			if not g.arts.values().any(func(o: Dictionary) -> bool: return o.name == a.name): break
	g.arts[id] = a
	return id

static func _named(g: Dictionary, a: Dictionary, school: String, dice: Dictionary) -> String:
	var used := {}
	for o: Dictionary in g.arts.values(): if o.type == a.type and o.get("canon", ""): used[o.canon] = true
	var book: Dictionary = Canon.HEARTS if a.type == "heart" else Canon.FORMS
	var free: Array = book.keys().filter(func(k: String) -> bool:
		var b: Array = book[k]
		return not used.has(k) and (b[2] == a.el and b[3] == a.tier if a.type == "heart" else b[3] == a.el and b[5] == a.tier and (school == "" or b[2] == school)))
	return Rng.pick(dice, free) if free and Rng.chance(dice, 0.85) else ""

static func type_name(a: Dictionary) -> String:
	return "Heart method 心法" if a.type == "heart" else "%s %s" % [Canon.SCHOOLS[school(a)].name, Canon.SCHOOLS[school(a)].han]

static func school(a: Dictionary) -> String:
	return a.school if a.get("school", "") else Canon.HOME[a.power]

## What somebody holds in the hand, against what the school is for: 1 fits, -1 does not, 0 it does not matter.
static func in_hand(d: Dictionary, a: Dictionary) -> int:
	var weapons: Array = Canon.SCHOOLS[school(a)].weapons
	if weapons.is_empty() or not d.has("gear"): return 0
	return 1 if weapons.has(d.gear.weapon.kind if d.gear.has("weapon") else "") else -1

const HAND := {1: 1.2, 0: 1.0, -1: 0.85}

static func power(a: Dictionary, mastery := 100.0, d := {}, kind := "") -> int:
	var k: float = Items.mult(a) * Items.fit(d, a.el) * (0.55 + mastery / 220.0) * HAND[in_hand(d, a)] * (1.0 - a.get("gap", 0) / 250.0)
	return roundi({"strike": 170 + 50 * k, "sweep": 70 + 40 * k, "bolt": 90 + 45 * k, "ward": 9 + 8 * k, "mend": 8 + 7 * k, "step": minf(85, 30 + 14 * k), "roar": 60 + 45 * k,
		"pierce": 120 + 42 * k, "flurry": 58 + 18 * k, "seal": 80 + 30 * k, "drain": 100 + 38 * k, "circle": 4 + 3.2 * k}[kind if kind else a.power])

static func effects(a: Dictionary, mastery := 100.0, d := {}) -> Dictionary:
	var fit := Items.fit(d, a.el)
	if a.type == "heart":
		var out := {"qi": roundi(HEART_QI[a.tier] * Data.GRADE_MULT[a.get("grade", 1)] * fit)}
		if a.get("canon", ""):
			var gives: Dictionary = Canon.HEARTS[a.canon][4]
			for k: String in gives: out[k] = out.get(k, 0.0) + gives[k] * Data.GRADE_MULT[a.grade] * fit
			return out
		out[a.gift] = {"insight": 0.06, "health": 0.04, "attack": 0.04, "mood": 1.5, "work": 0.04, "armor": 0.015}[a.gift] * Items.mult(a) * fit
		return out
	var st := {}
	var of: Dictionary = Canon.SCHOOLS[school(a)].gives
	for k: String in of: st[k] = of[k] * Items.mult(a) * fit * mastery / 100.0
	return st

## How well a form is known, in the words the manuals use.
static func depth(mastery: float) -> String:
	return "Perfected 圆满" if mastery >= 100 else ("Great success 大成" if mastery >= 66 else ("Small success 小成" if mastery >= 33 else "Beginner 入门"))

static func describe(a: Dictionary, d := {}) -> String:
	var s := Items.stat_text(effects(a, 100.0, d))
	var does := ""
	if a.type == "form":
		does = Data.POWERS[a.power][1] % power(a, 100.0, d) + ". "
		if a.get("two", ""): does += Data.POWERS[a.two][1] % roundi(power(a, 100.0, d, a.two) * TWO) + ". "
	return "%s, %s. %s%s." % [type_name(a), Data.EL_NAME[a.el].to_lower(), does, s]

# --- learning ---

static func rank_for(d: Dictionary, a: Dictionary) -> float:
	return Items.rank(a) + (Items.fit(d, a.el) - 1) * 6 - a.get("gap", 0) / 12.0 + ([-1.0, 0.0, 2.0][in_hand(d, a) + 1] if a.type == "form" else 0.0)

static func room_for(d: Dictionary) -> int:
	return 1 + Person.realm(d)

static func suits(d: Dictionary, a: Dictionary) -> bool:
	return a.type == "form" or d.law != "" and Data.LAWS[d.law].el == a.el

static func wants(g: Dictionary, d: Dictionary, id: int) -> bool:
	var a: Dictionary = g.arts[id]
	if a.type == "heart": return Lore.slot_for(g, d, id) != ""
	if d.forms.has(id): return false
	return d.forms.size() < room_for(d) or rank_for(d, _weakest(g, d)) < rank_for(d, a)

static func _weakest(g: Dictionary, d: Dictionary) -> Dictionary:
	var low := {}
	for id: int in d.forms:
		if low.is_empty() or rank_for(d, g.arts[id]) < rank_for(d, low): low = g.arts[id]
	return low

static func learn(g: Dictionary, d: Dictionary, id: int) -> bool:
	if not wants(g, d, id): return false
	if g.arts[id].type == "heart": Lore.take_up(g, d, id, Lore.slot_for(g, d, id))
	else:
		if d.forms.size() >= room_for(d): d.forms.erase(_weakest(g, d).id)
		d.forms[id] = 5.0
	tally(g, d)
	return true

static func shelve(g: Dictionary, id: int) -> void:
	g.arts[id].secret = false
	if not g.shelf.has(id): g.shelf.append(id)

## Reading or training: pick up whatever good thing lies on the shelf, then deepen what is known.
static func practise(g: Dictionary, d: Dictionary, heart: bool, by: float) -> void:
	var best := {}
	for id: int in g.shelf:
		if (g.arts[id].type == "heart") == heart and Lore.may_read(g, d, id) and wants(g, d, id) and (best.is_empty() or rank_for(d, g.arts[id]) > rank_for(d, best)): best = g.arts[id]
	if best and learn(g, d, best.id): Rivalry.murmur(g, "learn", "%s has begun to learn %s." % [d.name, best.name], "info", d.id)
	if heart: return
	Person.learn(d, "arts", 0.5)
	for id: int in d.forms:
		deepen(g, d, id, by / Data.TIER_MULT[g.arts[id].tier])
	tally(g, d)

## Nobody can perfect what is not all there.
static func deepen(g: Dictionary, d: Dictionary, id: int, by: float) -> void:
	d.forms[id] = maxf(d.forms[id], minf(100 - g.arts[id].get("gap", 0), d.forms[id] + by))

## Adds up everything that makes someone more than their body: gear, beast, arts and path.
## The same for several people. What the whole sect has in common is added up once for all of them.
static func tally_all(g: Dictionary, some: Array) -> void:
	var common := _common(g)
	for d: Dictionary in some: tally(g, d, common)

static func _common(g: Dictionary) -> Array: return [Essence.sums(g), Tenets.sums(g)]

static func tally(g: Dictionary, d: Dictionary, common := []) -> void:
	if common.is_empty(): common = _common(g)
	var sum := {}
	var add := func(st: Dictionary) -> void:
		for k: String in st: if Data.STAT.has(k) or Laws.DEEDS.has(k): sum[k] = sum.get(k, 0.0) + st[k]
	for it: Dictionary in d.gear.values(): add.call(Items.stats(it, d))
	add.call(Lore.hearts(g, d))
	for id: int in d.forms: add.call(effects(g.arts[id], d.forms[id], d))
	if d.path: add.call(Data.PATHS[d.path])
	add.call(Arms.sums(d))
	add.call(Pact.sums(d))
	add.call(Laws.sums(d))
	add.call(Flesh.sums(d))
	add.call(Golden.sums(d))
	add.call(Zodiac.sums(g, d))
	add.call(Lineage.sums(d))
	add.call(Cast.sums(d))
	add.call(Clan.sums(g, d))
	add.call(common[0])
	add.call(common[1])
	add.call(Concord.sums(g, d))
	if Heir.GIFTS.has(g.me.get("gift", "none")): add.call(Heir.GIFTS[g.me.gift][1])
	d.sum = sum
	d.hp = minf(d.hp, Person.max_hp(d))

# --- writing new ones ---

static func may_write(g: Dictionary, d: Dictionary) -> bool:
	if d.muse: return true
	if d.stage < (1 if d.traits.has("prodigy") else 4) or not d.law: return false
	return d.insight >= 30 and g.time - d.mused > (9 + 5 * d.get("wrote", 0)) / Tenets.mod(g, "letters", 0.5) * Data.DAY

static func tier_guess(d: Dictionary) -> float:
	return -0.5 + d.insight / 34.0 + maxi(0, d.stage - 3) * 0.32 + (0.7 if d.traits.has("prodigy") else 0.0) + (0.3 if d.path == "heart" else 0.0)

static func muse(g: Dictionary, d: Dictionary, power_: float) -> void:
	if d.muse.is_empty(): d.muse = {"type": "heart" if Rng.chance(g, 0.45) else "form", "have": 0.0}
	d.muse.have += power_
	if d.muse.have < MUSE: return
	var tier := clampi(floori(tier_guess(d) + Rng.between(g, -0.7, 0.7)) + (0 if Relics.home(g, "line").is_empty() else 1), 0, 4)
	var id := invent(g, d.muse.type, Data.LAWS[d.law].el, tier, d.name, "", -1, {}, _own_school(g, d))
	var a: Dictionary = g.arts[id]
	d.muse = {}
	d.mused = g.time
	d.insight *= 0.55
	d.wrote = d.get("wrote", 0) + 1
	g.written += 1
	g.fame += tier * 2
	learn(g, d, id)
	Mind.remember(g, d, "pride", "I wrote %s, and it is good" % a.name, 9)
	Person.feel(g, d, "Something new under heaven", 14, 5)
	if d.loyal + (15 if d.traits.has("warm") else 0) - (15 if d.traits.has("proud") else 0) >= 45:
		shelve(g, id)
		Sim.say(g, "%s has written a new %s: %s, %s. A copy lies on our shelves." % [d.name, "heart method" if a.type == "heart" else "form", a.name, Items.tier_text(a)], "good", d.id)
	else:
		a.secret = true
		Sim.say(g, "%s has written something new, and is not saying what." % d.name, "info", d.id)

## People write about what they hold in their hands.
static func _own_school(g: Dictionary, d: Dictionary) -> String:
	var kind: String = d.gear.weapon.kind if d.gear.has("weapon") else ""
	var fits: Array = Canon.SCHOOLS.keys().filter(func(k: String) -> bool: return Canon.SCHOOLS[k].weapons.has(kind))
	return Rng.pick(g, fits) if fits and Rng.chance(g, 0.6) else ""

## Secret arts someone wrote and has not shared.
static func secrets(g: Dictionary, d: Dictionary) -> Array:
	return g.arts.values().filter(func(a: Dictionary) -> bool: return a.secret and a.author == d.name)

static func share_odds(d: Dictionary) -> int:
	return clampi(int(d.loyal * 1.1 - 10 + (12 if d.traits.has("warm") else 0) - (12 if d.traits.has("proud") else 0)), 3, 95)

static func ask_share(g: Dictionary, d: Dictionary, id: int) -> bool:
	if not Rng.chance(g, share_odds(d) / 100.0):
		Lives.loyalty(g, d, -3, "The master pressed me about my art")
		return false
	shelve(g, id)
	return true

# --- in a fight ---

const WEIGHT := {"strike": 1.0, "bolt": 1.0, "sweep": 2.0, "roar": 0.7, "step": 1.2, "ward": 6.0, "mend": 6.0, "pierce": 1.6, "flurry": 3.0, "seal": 1.5, "drain": 1.3, "circle": 14.0}
const CLOSE := ["strike", "sweep", "roar", "pierce", "flurry", "seal", "drain"]  ## what has to be within arm's reach

## How much their arts add to plain blows, as a factor. An estimate for whoever has to face them.
static func worth(g: Dictionary, d: Dictionary) -> float:
	if d.forms.is_empty(): return 1.0
	var v := 0.0
	for id: int in d.forms:
		var a: Dictionary = g.arts[id]
		var p := power(a, d.forms[id], d) / 100.0
		v += WEIGHT.get(a.power, 1.0) * p + (WEIGHT.get(a.two, 1.0) * p * TWO if a.get("two", "") else 0.0)
	return 1.0 + v / d.forms.size() * 10.0 / (70 - mini(6, Person.realm(d)) * 8)

## Called each step of a fight; now and then the Qi is ready and an art is loosed.
static func loose(g: Dictionary, d: Dictionary, foe: Dictionary, dist: float) -> void:
	if d.forms.is_empty(): return
	d.charge = d.get("charge", 0) + 1
	if d.charge < (70 - mini(6, Person.realm(d)) * 8) * (1.0 - minf(0.6, Person.sum(d, "flow"))) or dist > 6: return
	var id: int = Rng.pick(g, d.forms.keys())
	var a: Dictionary = g.arts[id]
	if dist > maxf(2.4, Combat.reach(d)) and a.power in CLOSE: return
	d.charge = 0
	deepen(g, d, id, 2.0)
	var skill: float = 0.94 + d.skills.arts * 0.02
	Person.learn(d, "arts", 0.4)
	g.fx.append({"pos": d.pos, "kind": "art", "text": a.name, "el": a.el, "power": a.power})
	var perfect: bool = d.forms[id] >= 100
	_cast(g, d, foe, a, a.power, power(a, d.forms[id], d) / 100.0 * skill * (Stats.CRIT if perfect and school(a) == "sword" else 1.0))
	if a.get("two", "") and g.enemies.has(foe): _cast(g, d, foe, a, a.two, power(a, d.forms[id], d, a.two) / 100.0 * skill * TWO)
	if perfect: _true(g, d, foe, a)

static func _near(g: Dictionary, at: Vector2, far: float) -> Array:
	return g.disciples.filter(func(o: Dictionary) -> bool: return not o.downed and o.pos.distance_to(at) < far)

static func _cast(g: Dictionary, d: Dictionary, foe: Dictionary, a: Dictionary, what: String, p: float) -> void:
	var hit := Person.attack(d) * p
	match what:
		"strike":
			Combat._swing(g, d, foe.pos, a.el, 1.9)
			Combat._hit_enemy(g, foe, hit, d, a.el)
		"bolt":
			g.fx.append({"pos": d.pos, "to": foe.pos, "kind": "bolt", "el": a.el, "with": Combat.arm(d)})
			Combat._hit_enemy(g, foe, hit, d, a.el)
		"sweep", "roar":
			for e: Dictionary in g.enemies.duplicate():
				if e.pos.distance_to(d.pos) > 3.2: continue
				if what == "sweep":
					Combat._swing(g, d, e.pos, a.el, 1.3)
					Combat._hit_enemy(g, e, hit, d, a.el)
				# Nobody is startled twice in a row, or five voices could hold an army still for good.
				elif g.time - e.get("awed", -999) > 45:
					e.awed = g.time
					e.cool += int(16 * p)
		"pierce":
			var way: Vector2 = (foe.pos - d.pos).normalized()
			var behind: Array = g.enemies.filter(func(e: Dictionary) -> bool:
				var off: Vector2 = e.pos - foe.pos
				return e != foe and off.length() < 3.0 and off.dot(way) > off.length() * 0.6)
			g.fx.append({"pos": d.pos, "to": foe.pos + way * 2.0, "kind": "bolt", "el": a.el, "with": Combat.arm(d)})
			for e: Dictionary in [foe] + behind.slice(0, 2): Combat._hit_enemy(g, e, hit, d, a.el)
		"flurry":
			for i in 3:
				var at: Array = [foe] if g.enemies.has(foe) else g.enemies.filter(func(e: Dictionary) -> bool: return e.pos.distance_to(d.pos) < 2.6)
				if at.is_empty(): break
				Combat._swing(g, d, at[0].pos, a.el, 1.2)
				Combat._hit_enemy(g, at[0], hit, d, a.el)
		"seal":
			_hold(g, foe, 12)
			Combat._hit_enemy(g, foe, hit, d, a.el)
		"drain":
			Combat._swing(g, d, foe.pos, a.el, 1.3)
			Combat._hit_enemy(g, foe, hit, d, a.el)
			d.hp = minf(Person.max_hp(d), d.hp + hit / 3.0)
		"circle": for o: Dictionary in _near(g, d.pos, 4.5): o.ward = maxf(o.ward, Person.max_hp(o) * p)
		"ward": d.ward = maxf(d.ward, Person.max_hp(d) * p)
		"step": d.slip = maxf(d.slip, p)
		"mend":
			var low := d
			for o: Dictionary in _near(g, d.pos, 6): if o.hp / Person.max_hp(o) < low.hp / Person.max_hp(low): low = o
			low.hp = minf(Person.max_hp(low), low.hp + Person.max_hp(d) * p)

## Those who lead shake it off in half the time, and nobody is held twice in a row.
static func _hold(g: Dictionary, e: Dictionary, steps: int) -> void:
	if g.time - e.get("held", -999) < 45: return
	e.held = g.time
	e.still = maxi(e.get("still", 0), int(g.time) + (steps / 2 if e.get("captain", false) else steps))

## What a school gives to those who have perfected an art of it: its true meaning 真意.
static func _true(g: Dictionary, d: Dictionary, foe: Dictionary, a: Dictionary) -> void:
	var alive: bool = g.enemies.has(foe)
	match school(a):
		"saber": if alive: foe.bleed = {"left": 6, "by": Person.attack(d) * 0.12, "who": d.id}
		"palm": if alive: foe.cool = maxi(foe.cool, 0) + 9
		"finger": if alive: _hold(g, foe, 10)
		"spear": if alive: Combat._hit_enemy(g, foe, Person.attack(d) * foe.hp / maxf(1, foe.max_hp), d, a.el)
		"step": d.charge = 25
		"body": d.ward = maxf(d.ward, Person.max_hp(d) * 0.08)
		"sound": for o: Dictionary in _near(g, d.pos, 6): if o != d: o.charge = o.get("charge", 0) + 8
		"soul": d.demon = maxf(0, d.demon - 0.5)
		"array": for o: Dictionary in _near(g, d.pos, 4.5): o.ward = maxf(o.ward, Person.max_hp(o) * 0.05)
