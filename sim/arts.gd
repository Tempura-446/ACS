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
const MUSE := 260.0  ## steps of work before an art is finished

static func fresh(g: Dictionary) -> void:
	g.arts = {}
	g.shelf = []
	for a: Array in [["metal", "strike", "Woodcutter's Fist"], ["wood", "step", "Falling Leaf Step"], ["earth", "ward", "Gatekeeper's Bell"]]:
		var id := invent(g, "form", a[0], 0, "", a[1])
		g.arts[id].name = a[2]
		g.shelf.append(id)

static func invent(g: Dictionary, type: String, el: String, tier: int, author: String, power := "", grade := -1) -> int:
	var id: int = g.next_id
	g.next_id += 1
	tier = clampi(tier, 0, 4)
	var a := {"id": id, "type": type, "el": el, "tier": tier, "grade": grade if grade >= 0 else Items.roll_grade(g), "author": author, "secret": false, "power": "", "gift": ""}
	if type == "form": a.power = power if power else Rng.pick(g, Data.POWERS.keys())
	else: a.gift = Rng.pick(g, ["insight", "health", "attack", "mood", "work", "armor"])
	for _i in 30:
		a.name = "%s %s %s" % [Rng.pick(g, WORDS[el][0]), Rng.pick(g, WORDS[el][1]), Data.POWERS[a.power][2] if type == "form" else Rng.pick(g, HEARTS)]
		if not g.arts.values().any(func(o: Dictionary) -> bool: return o.name == a.name): break
	g.arts[id] = a
	return id

static func type_name(a: Dictionary) -> String:
	return "Heart method 心法" if a.type == "heart" else "Form 功法"

static func power(a: Dictionary, mastery := 100.0, d := {}) -> int:
	var k: float = Items.mult(a) * Items.fit(d, a.el) * (0.55 + mastery / 220.0)
	return roundi({"strike": 170 + 50 * k, "sweep": 70 + 40 * k, "bolt": 90 + 45 * k, "ward": 9 + 8 * k, "mend": 8 + 7 * k, "step": minf(85, 30 + 14 * k), "roar": 60 + 45 * k}[a.power])

static func effects(a: Dictionary, mastery := 100.0, d := {}) -> Dictionary:
	var fit := Items.fit(d, a.el)
	if a.type == "heart":
		var m: float = Items.mult(a) * fit
		var out := {"qi": roundi(HEART_QI[a.tier] * Data.GRADE_MULT[a.get("grade", 1)] * fit)}
		out[a.gift] = {"insight": 0.06, "health": 0.04, "attack": 0.04, "mood": 1.5, "work": 0.04, "armor": 0.015}[a.gift] * m
		return out
	return {"attack": 0.03 * Items.mult(a) * fit * mastery / 100.0}

## How well a form is known, in the words the manuals use.
static func depth(mastery: float) -> String:
	return "Perfected 圆满" if mastery >= 100 else ("Great success 大成" if mastery >= 66 else ("Small success 小成" if mastery >= 33 else "Beginner 入门"))

static func describe(a: Dictionary, d := {}) -> String:
	var s := Items.stat_text(effects(a, 100.0, d))
	return "%s, %s. %s%s." % [type_name(a), Data.EL_NAME[a.el].to_lower(), Data.POWERS[a.power][1] % power(a, 100.0, d) + ". " if a.type == "form" else "", s]

# --- learning ---

static func rank_for(d: Dictionary, a: Dictionary) -> float:
	return Items.rank(a) + (Items.fit(d, a.el) - 1) * 6

static func room_for(d: Dictionary) -> int:
	return 1 + Person.realm(d)

static func suits(d: Dictionary, a: Dictionary) -> bool:
	return a.type == "form" or d.law != "" and Data.LAWS[d.law].el == a.el

static func wants(g: Dictionary, d: Dictionary, id: int) -> bool:
	var a: Dictionary = g.arts[id]
	if a.type == "heart": return suits(d, a) and (d.heart < 0 or rank_for(d, g.arts[d.heart]) < rank_for(d, a))
	if d.forms.has(id): return false
	return d.forms.size() < room_for(d) or rank_for(d, _weakest(g, d)) < rank_for(d, a)

static func _weakest(g: Dictionary, d: Dictionary) -> Dictionary:
	var low := {}
	for id: int in d.forms:
		if low.is_empty() or rank_for(d, g.arts[id]) < rank_for(d, low): low = g.arts[id]
	return low

static func learn(g: Dictionary, d: Dictionary, id: int) -> bool:
	if not wants(g, d, id): return false
	if g.arts[id].type == "heart": d.heart = id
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
		if (g.arts[id].type == "heart") == heart and wants(g, d, id) and (best.is_empty() or rank_for(d, g.arts[id]) > rank_for(d, best)): best = g.arts[id]
	if best and learn(g, d, best.id): Sim.say(g, "%s has begun to learn %s." % [d.name, best.name], "info", d.id)
	if heart: return
	Person.learn(d, "arts", 0.5)
	for id: int in d.forms:
		d.forms[id] = minf(100, d.forms[id] + by / Data.TIER_MULT[g.arts[id].tier])
	tally(g, d)

## Adds up everything that makes someone more than their body: gear, beast, arts and path.
static func tally(g: Dictionary, d: Dictionary) -> void:
	var sum := {}
	var add := func(st: Dictionary) -> void:
		for k: String in st: if Data.STAT.has(k) or Laws.DEEDS.has(k): sum[k] = sum.get(k, 0.0) + st[k]
	for it: Dictionary in d.gear.values(): add.call(Items.stats(it, d))
	if d.heart >= 0: add.call(effects(g.arts[d.heart], 100.0, d))
	for id: int in d.forms: add.call(effects(g.arts[id], d.forms[id], d))
	if d.path: add.call(Data.PATHS[d.path])
	add.call(Arms.sums(d))
	add.call(Laws.sums(d))
	add.call(Flesh.sums(d))
	add.call(Golden.sums(d))
	add.call(Zodiac.sums(g, d))
	add.call(Lineage.sums(d))
	add.call(Essence.sums(g))
	add.call(Tenets.sums(g))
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
	var id := invent(g, d.muse.type, Data.LAWS[d.law].el, tier, d.name)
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

## How much their arts add to plain blows, as a factor. An estimate for whoever has to face them.
static func worth(g: Dictionary, d: Dictionary) -> float:
	if d.forms.is_empty(): return 1.0
	var v := 0.0
	for id: int in d.forms:
		var a: Dictionary = g.arts[id]
		var p := power(a, d.forms[id], d) / 100.0
		v += {"strike": p, "bolt": p, "sweep": p * 2.0, "roar": p * 0.7, "ward": p * 6.0, "mend": p * 6.0}.get(a.power, 1.0)
	return 1.0 + v / d.forms.size() * 10.0 / (70 - mini(6, Person.realm(d)) * 8)

## Called each step of a fight; now and then the Qi is ready and an art is loosed.
static func loose(g: Dictionary, d: Dictionary, foe: Dictionary, dist: float) -> void:
	if d.forms.is_empty(): return
	d.charge = d.get("charge", 0) + 1
	if d.charge < (70 - mini(6, Person.realm(d)) * 8) * (1.0 - minf(0.6, Person.sum(d, "flow"))) or dist > 6: return
	var id: int = Rng.pick(g, d.forms.keys())
	var a: Dictionary = g.arts[id]
	if dist > 2.4 and a.power in ["strike", "sweep", "roar"]: return
	d.charge = 0
	d.forms[id] = minf(100, d.forms[id] + 2.0)
	var p: float = power(a, d.forms[id], d) / 100.0 * (0.94 + d.skills.arts * 0.02)
	Person.learn(d, "arts", 0.4)
	g.fx.append({"pos": d.pos, "kind": "art", "text": a.name, "el": a.el, "power": a.power})
	match a.power:
		"strike":
			Combat._swing(g, d, foe.pos, a.el, 1.9)
			Combat._hit_enemy(g, foe, Person.attack(d) * p, d, a.el)
		"bolt":
			g.fx.append({"pos": d.pos, "to": foe.pos, "kind": "bolt", "el": a.el, "with": Combat.arm(d)})
			Combat._hit_enemy(g, foe, Person.attack(d) * p, d, a.el)
		"sweep", "roar":
			for e: Dictionary in g.enemies.duplicate():
				if e.pos.distance_to(d.pos) > 3.2: continue
				if a.power == "sweep":
					Combat._swing(g, d, e.pos, a.el, 1.3)
					Combat._hit_enemy(g, e, Person.attack(d) * p, d, a.el)
				# Nobody is startled twice in a row, or five voices could hold an army still for good.
				elif g.time - e.get("awed", -999) > 45:
					e.awed = g.time
					e.cool += int(16 * p)
		"ward": d.ward = Person.max_hp(d) * p
		"step": d.slip = p
		"mend":
			var low := d
			for o: Dictionary in g.disciples:
				if not o.downed and o.pos.distance_to(d.pos) < 6 and o.hp / Person.max_hp(o) < low.hp / Person.max_hp(low): low = o
			low.hp = minf(Person.max_hp(low), low.hp + Person.max_hp(d) * p)
