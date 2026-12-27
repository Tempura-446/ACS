class_name Fabao
## Refining things into magic treasures 炼制法宝. Anything will do: a sword from the racks, a beast's core, a frying pan.
## Someone at Foundation feeds it their Qi for some days, and three times on the way it takes a rune, of which we choose
## one out of three. After that it is an ordinary treasure to every other rule (an item in the "charm" slot, of the kind
## "fabao"), only it grows with whoever carries it, and in a fight it gets up and does something by itself.

const KIND := "fabao"
const TOP := 9
const RUNE_AT := [3, 6, 9]  ## the levels at which a grown treasure takes one more
const WAIT := 1.0  ## days before whoever carries it chooses a rune by themselves

## Things that lie about the place: [name, the room it comes from, what it leans to, what it does in a fight, element].
const THINGS := {
	"brick": ["Brick", "", "attack", "stun", "earth"], "broom": ["Broom", "", "qi", "sweep", "wood"], "shoe": ["Old Shoe", "", "mood", "strike", "earth"], "umbrella": ["Paper Umbrella", "", "armor", "cover", "water"],
	"pillow": ["Porcelain Pillow", "dorm", "insight", "stun", "earth"], "hoe": ["Hoe", "field", "work", "strike", "wood"], "wok": ["Wok", "kitchen", "armor", "cover", "metal"], "censer": ["Incense Burner", "hall", "qi", "cover", "fire"],
	"can": ["Watering Can", "garden", "health", "mend", "water"], "pestle": ["Pestle", "alchemy", "work", "stun", "earth"], "dummy": ["Training Dummy", "yard", "attack", "strike", "wood"], "tile": ["Roof Tile", "tower", "armor", "sweep", "earth"],
	"abacus": ["Abacus", "market", "work", "sweep", "wood"], "inkstone": ["Inkstone", "library", "insight", "stun", "water"], "needles": ["Needle Case", "infirmary", "health", "mend", "metal"], "tongs": ["Fire Tongs", "forge", "attack", "strike", "fire"],
	"shuttle": ["Shuttle", "loom", "attack", "sweep", "wood"], "padlock": ["Padlock", "treasury", "armor", "cover", "metal"], "bowl": ["Food Bowl", "den", "health", "mend", "earth"], "gong": ["Gong", "stage", "attack", "stun", "metal"],
	"rod": ["Spent Lightning Rod", "altar", "attack", "strike", "fire"],
}
const WORTH := {"attack": 0.095, "armor": 0.05, "health": 0.1, "qi": 7.0, "work": 0.095, "insight": 0.19, "mood": 5.0}
## What it does when it gets up: [name, how it is said].
const POWERS := {
	"strike": ["Flies out", "Flies at one enemy for %d%% of a normal hit"], "sweep": ["Circles", "Circles through everyone near for %d%% of a normal hit"], "stun": ["Knocks", "Hits for %d%% of a normal hit, and stuns"],
	"cover": ["Covers", "Puts a shield worth %d%% of their health before them"], "mend": ["Mends", "Heals the worst hurt friend near by %d%% of their health"],
}
## Runes. The first kind gives like gear does, and grows with the tier. The second changes how it behaves.
const RUNES := {
	"keen": ["Keen", {"attack": 0.04}], "plated": ["Plated", {"armor": 0.018}], "deep": ["Fathomless", {"qi": 4.0}], "lively": ["Lively", {"health": 0.05}], "lucid": ["Lucid", {"insight": 0.09}], "handy": ["Handy", {"work": 0.05}],
	"thirsty": ["Thirsty", {"drink": 0.03}], "guardian": ["Sheltering", {"ward": 0.06}], "sudden": ["Sudden", {"first": 0.25}], "quiet": ["Stilling", {"calm": 1}], "stormfast": ["Stormfast", {"trib": 5}],
	"swift": ["Swift", {}], "heavy": ["Heavy", {}], "echo": ["Echoing", {}], "kindred": ["Kindred", {}],
}
const DOES := {"swift": "Gets up a quarter sooner", "heavy": "What it does is a third stronger", "echo": "One time in three, does it twice", "kindred": "Grows twice as fast"}

static func is_one(it: Dictionary) -> bool:
	return it.get("kind", "") == KIND

# --- making one ---

static func open(g: Dictionary) -> bool:
	return Goals.unlocked(g, "forge") and Person.everyone(g).any(func(d: Dictionary) -> bool: return d.stage >= 4)

## Everything that could be turned into one now: {key, name, stat, power, el, soul, item}. soul: how much of a treasure it is already.
static func things(g: Dictionary) -> Array:
	var out := []
	for k: String in THINGS:
		var t: Array = THINGS[k]
		if t[1] == "" or g.rooms.any(func(r: Dictionary) -> bool: return r.type == t[1] and r.done): out.append({"key": k, "name": t[0], "stat": t[2], "power": t[3], "el": t[4], "soul": 0.0})
	for el: String in Data.ELS: if g.cores.get(el, 0): out.append({"key": "core_" + el, "name": Furnace.core_name(el), "stat": "attack", "power": "strike", "el": el, "soul": 0.5})
	for k: String in Furnace.SIMPLES: if g.simples.get(k, 0): out.append({"key": "herb_" + k, "name": Furnace.SIMPLES[k].name, "stat": "health", "power": "mend", "el": Furnace.SIMPLES[k].el, "soul": 0.45 if Furnace.SIMPLES[k].power == 3 else 0.15})
	for it: Dictionary in g.vault:
		if it.slot not in ["weapon", "armor", "charm"] or it.get("unique", "") or is_one(it) or Essence.is_one(it): continue
		var st := "attack"
		for x: String in WORTH: if Data.GEAR[it.slot][it.kind].has(x): st = x if it.slot == "charm" else st
		if it.slot == "armor": st = "armor"
		var el := Items.element(it)
		out.append({"key": "item_%d" % it.id, "name": it.name, "stat": st, "power": "cover" if st == "armor" else ("mend" if st == "health" else ("sweep" if it.kind in ["fan", "spear", "bell"] else ("stun" if it.kind in ["hammer", "gourd"] else "strike"))), "el": el if el in Data.ELS else "earth", "soul": it.tier * 0.4 + Items.grade(it) * 0.08, "item": it.id, "was": it.kind})
	return out

static func thing(g: Dictionary, key: String) -> Dictionary:
	for t: Dictionary in things(g): if t.key == key: return t
	return {}

static func cost(_star: int) -> Dictionary:
	return {"spirit": 10, "ore": 4}

static func makers(g: Dictionary) -> Array:
	var out: Array = g.disciples.filter(func(d: Dictionary) -> bool: return d.stage >= 4)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return skill(a) > skill(b))
	return out

static func skill(d: Dictionary) -> float:
	return d.skills.craft * 0.06 + (d.stage - 4) * 0.28 + (0.4 if d.path == "cauldron" else 0.0) + (0.6 if d.traits.has("makerhand") else 0.0) + Halls.grade(d, "anvil") * 0.1

## The tier it is heading for, before luck.
static func reach(d: Dictionary, t: Dictionary, star: int) -> float:
	return 1.7 + skill(d) + t.soul + star * 0.35

static func tier_for(d: Dictionary, t: Dictionary, star: int, luck := 0.0) -> int:
	return clampi(floori(reach(d, t, star) + luck), 2, 4)

static func problem(g: Dictionary, key: String, who: int, star := 0) -> String:
	if g.refine: return "One at a time"
	if key == "" or thing(g, key).is_empty(): return "Choose something to refine"
	var d := Person.find(g, who)
	if d.is_empty() or d.stage < 4: return "Someone at Foundation has to feed it"
	if star > g.star: return "Not enough star iron"
	if not Sim.can_afford(g, cost(star)): return "Needs %s" % Sim.cost_text(cost(star))
	return ""

static func begin(g: Dictionary, key: String, who: int, star := 0) -> bool:
	if problem(g, key, who, star): return false
	var t := thing(g, key)
	Sim.pay(g, cost(star))
	g.star -= star
	if key.begins_with("core_"): g.cores[t.el] -= 1
	elif key.begins_with("herb_"): g.simples[key.trim_prefix("herb_")] -= 1
	elif t.has("item"): g.vault = g.vault.filter(func(it: Dictionary) -> bool: return it.id != t.item)
	g.refine = {"who": who, "thing": t, "star": star, "have": 0.0, "runes": [], "offer": [], "since": 0}
	Sim.say(g, "%s carried %s into the forge, and closed the door behind them." % [Person.find(g, who).name, t.name], "info", who)
	return true

## How much of the work an hour does, in percent.
static func pace(d: Dictionary) -> float:
	return 1.3 + d.skills.craft * 0.05 + (d.stage - 4) * 0.2

static func hours_left(g: Dictionary) -> int:
	var d := Person.any(g, g.refine.who)
	return ceili((100 - g.refine.have) / pace(d)) if d else 0

static func hourly(g: Dictionary) -> void:
	for d: Dictionary in g.disciples:
		var it := of(d)
		if it: grow(g, d, it, 1.0)
	if g.refine.is_empty(): return
	var r: Dictionary = g.refine
	if r.offer:
		if g.time - r.since > WAIT * Data.DAY: choose(g, _fancy(r.offer, r.thing.stat))
		return
	var d := Person.find(g, r.who)
	if d.is_empty():
		if Person.any(g, r.who): return
		var next := makers(g)
		if next.is_empty(): return
		r.who = next[0].id
		Sim.say(g, "%s has taken over the refining." % next[0].name, "info", r.who)
		return
	if d.downed: return
	r.have += pace(d)
	Person.learn(d, "craft", 0.05)
	if r.have < 100.0 / 3 * (r.runes.size() + 1): return
	r.offer = _deal(g, r.runes)
	r.since = g.time
	Sim.say(g, "The %s has gone quiet, and is waiting for a rune." % r.thing.name, "good", d.id)

static func _deal(g: Dictionary, have: Array) -> Array:
	var pool: Array = RUNES.keys().filter(func(k: String) -> bool: return not (DOES.has(k) and have.has(k)))
	var out := []
	while out.size() < 3:
		var k: String = Rng.pick(g, pool)
		pool.erase(k)
		out.append(k)
	return out

static func _fancy(offer: Array, stat: String) -> String:
	for k: String in offer: if RUNES[k][1].has(stat): return k
	for k: String in ["echo", "heavy", "swift", "keen", "deep"]: if offer.has(k): return k
	return offer[0]

static func rune_text(k: String, it := {}) -> String:
	if DOES.has(k): return DOES[k]
	return Laws.text(_rune(k, it))

static func _rune(k: String, it: Dictionary) -> Dictionary:
	var out := {}
	var m: float = Data.TIER_MULT[it.tier] / Data.TIER_MULT[2] if it else 1.0
	for s: String in RUNES[k][1]: out[s] = RUNES[k][1][s] * m
	return out

## The rune for the piece in the forge. The third one finishes it.
static func choose(g: Dictionary, k: String) -> bool:
	var r: Dictionary = g.refine
	if r.is_empty() or not r.offer.has(k): return false
	r.runes.append(k)
	r.offer = []
	if r.runes.size() >= 3: _finish(g)
	return true

static func _finish(g: Dictionary) -> void:
	var r: Dictionary = g.refine
	g.refine = {}
	var d := Person.any(g, r.who)
	var t: Dictionary = r.thing
	var tier := tier_for(d, t, r.star, Rng.between(g, -0.25, 0.45)) if d else 2
	var it := {"id": g.next_id, "slot": "charm", "kind": KIND, "tier": tier, "grade": Items.roll_grade(g, d.skills.craft + r.star * 3 if d else 6.0), "maker": d.name if d else "", "loan": false, "hidden": false, "el": t.el,
		"name": t.name if t.has("item") else "%s %s" % [Rng.pick(g, Arts.WORDS[t.el][0]), t.name],
		"fab": {"key": t.key if not t.has("item") else "item", "form": t.get("was", ""), "stat": t.stat, "power": t.power, "lv": 1, "xp": 0.0, "runes": r.runes, "offer": [], "since": 0, "natal": -1, "kills": 0}}
	g.next_id += 1
	g.vault.append(it)
	g.crafted += 1
	g.fame += tier
	if d:
		Person.learn(d, "craft", 2.0)
		Titles.did(d, "forge")
		Mind.remember(g, d, "pride", "I woke %s" % it.name, 9)
	Sim.say(g, "%s opened its eyes, in a manner of speaking. It is a %s now, and lies in our stores." % [it.name, Items.tier_text(it)], "good", d.id if d else -1)

# --- living with one ---

static func of(d: Dictionary) -> Dictionary:
	var it: Dictionary = d.gear.get("charm", {})
	return it if is_one(it) else {}

static func natal(d: Dictionary) -> bool:
	var it := of(d)
	return not it.is_empty() and it.fab.natal == d.id

static func need(it: Dictionary) -> float:
	return 26.0 * it.fab.lv

static func grow(g: Dictionary, d: Dictionary, it: Dictionary, xp: float) -> void:
	var f: Dictionary = it.fab
	if f.offer:
		if g.time - f.since > WAIT * Data.DAY: etch(g, d, it, _fancy(f.offer, f.stat))
		return
	if f.lv >= TOP: return
	f.xp += xp * (2.0 if f.runes.has("kindred") else 1.0) * (1.5 if f.natal == d.id else 1.0)
	if f.xp < need(it): return
	f.xp = 0.0
	f.lv += 1
	Arts.tally(g, d)
	if f.lv in RUNE_AT:
		f.offer = _deal(g, f.runes)
		f.since = g.time
		Sim.say(g, "%s has grown to its level %d, and wants a rune." % [it.name, f.lv], "good", d.id)

static func etch(g: Dictionary, d: Dictionary, it: Dictionary, k: String) -> bool:
	if not it.fab.offer.has(k): return false
	it.fab.runes.append(k)
	it.fab.offer = []
	if d: Arts.tally(g, d)
	return true

## Binding a treasure to one's life 本命: it grows faster and gives a fifth more, but only in those hands.
static func bind_problem(d: Dictionary, it: Dictionary) -> String:
	if it.fab.natal == d.id: return "Bound already"
	if it.loan: return "It is only lent"
	if d.stage < 4: return "Only from Foundation on"
	if d.hp < Person.max_hp(d) * 0.7: return "Too badly hurt"
	return ""

static func bind(g: Dictionary, d: Dictionary, it: Dictionary) -> bool:
	if bind_problem(d, it): return false
	it.fab.natal = d.id
	d.hp = maxf(5, d.hp - Person.max_hp(d) * 0.4)
	Arts.tally(g, d)
	Mind.remember(g, d, "pride", "%s is part of me now" % it.name, 8)
	Sim.say(g, "%s let three drops of heart's blood fall on %s, and it drank them." % [d.name, it.name], "good", d.id)
	return true

static func rename(g: Dictionary, it: Dictionary, name: String) -> void:
	name = name.strip_edges().left(24)
	if name: it.name = name

## What it gives, before what the holder's roots add.
static func stats(it: Dictionary, d := {}) -> Dictionary:
	var f: Dictionary = it.fab
	var k: float = Items.mult(it) * (1.0 + 0.07 * (f.lv - 1)) * (1.2 if d and f.natal == d.get("id", -2) else 1.0) * (1.12 if f.get("kept", false) else 1.0)
	var out := {f.stat: WORTH[f.stat] * k}
	for r: String in f.runes: Laws._add(out, _rune(r, it))
	return out

static func force(it: Dictionary, d := {}) -> int:
	var f: Dictionary = it.fab
	var k: float = (Items.mult(it) * (1.0 + 0.06 * (f.lv - 1))) * (1.33 if f.runes.has("heavy") else 1.0) * Items.fit(d, it.el)
	return roundi({"strike": 60 + 38 * k, "sweep": 25 + 22 * k, "stun": 40 + 26 * k, "cover": 4 + 3.5 * k, "mend": 5 + 4 * k}[f.power])

static func text(it: Dictionary, d := {}) -> String:
	return POWERS[it.fab.power][1] % force(it, d)

# --- in a fight ---

static func act(g: Dictionary, d: Dictionary, foe: Dictionary, dist: float) -> void:
	var it := of(d)
	if it.is_empty() or dist > 7: return
	d.lift = d.get("lift", 0) + 1
	if d.lift < (68 if it.fab.runes.has("swift") else 90): return
	d.lift = 0
	grow(g, d, it, 1.0)
	_do(g, d, foe, it)
	if it.fab.runes.has("echo") and Rng.chance(g, 0.34): _do(g, d, foe, it)

static func _do(g: Dictionary, d: Dictionary, foe: Dictionary, it: Dictionary) -> void:
	var p: float = force(it, d) / 100.0
	g.fx.append({"pos": d.pos, "kind": "art", "text": it.name, "el": it.el, "power": {"strike": "bolt", "stun": "strike", "sweep": "sweep", "cover": "ward", "mend": "mend"}[it.fab.power]})
	match it.fab.power:
		"strike", "stun":
			if not g.enemies.has(foe): return
			g.fx.append({"pos": d.pos, "to": foe.pos, "kind": "bolt", "el": it.el, "with": it.kind if Data.GEAR.weapon.has(it.get("kind", "")) else "orb"})
			if it.fab.power == "stun" and g.time - foe.get("awed", -999) > 45:
				foe.awed = g.time
				foe.cool = maxi(foe.cool, 0) + 14
			Combat._hit_enemy(g, foe, Person.attack(d) * p, d, it.el)
		"sweep": for e: Dictionary in g.enemies.duplicate(): if e.pos.distance_to(foe.pos) < 3.0: Combat._hit_enemy(g, e, Person.attack(d) * p, d, it.el)
		"cover": d.ward = maxf(d.ward, Person.max_hp(d) * p)
		"mend":
			var low := d
			for o: Dictionary in g.disciples: if not o.downed and o.pos.distance_to(d.pos) < 6 and o.hp / Person.max_hp(o) < low.hp / Person.max_hp(low): low = o
			low.hp = minf(Person.max_hp(low), low.hp + Person.max_hp(low) * p)
