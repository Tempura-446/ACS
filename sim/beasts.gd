class_name Beasts
## Spirit beasts. A beast is an item of the slot "beast": in g.den while it belongs to nobody, in d.gear.beast at someone's side.
## The legendary ones (see Relics) live by rules of their own and are left out of all this.

const NEED := [24.0, 45.0, 75.0, 120.0]  ## growth for each order
const TEMPERS := {
	"bold": {"name": "Bold", "text": "Bites a fifth harder, and is hurt more often."},
	"gentle": {"name": "Gentle", "text": "Trusts sooner, and bites a little softer."},
	"sly": {"name": "Sly", "text": "Often slips out of a blow. Steals now and then."},
	"lazy": {"name": "Lazy", "text": "Eats every other day, and grows a little slower."},
	"proud": {"name": "Proud", "text": "Grows faster. Trusts slowly, and will not touch plain rice."},
	"playful": {"name": "Playful", "text": "Whoever plays with it is happier for longer."},
}
const DIETS := {
	"graze": {"name": "Finds its own", "text": "Costs nothing, and adds nothing", "cost": {}, "grow": 0.0, "trust": 0.0},
	"rice": {"name": "Spirit rice", "text": "1 rice a day. Growth +1", "cost": {"rice": 1}, "grow": 1.0, "trust": 0.6},
	"herbs": {"name": "Herbs", "text": "1 herb a day. Growth +2.5", "cost": {"herbs": 1}, "grow": 2.5, "trust": 1.0},
	"pills": {"name": "Qi pills", "text": "1 Qi gathering pill a day. Growth +5", "cost": {}, "grow": 5.0, "trust": 1.0},
}
## The first change of form 化形: two roads for each kind.
const FORMS := {
	"flame": {"kind": "wolf", "name": "Flame-mane wolf", "han": "焰鬃狼", "plus": {"attack": 0.04}, "text": "Its bites burn: half as much again."},
	"moon": {"kind": "wolf", "name": "Moon-howl wolf", "han": "啸月狼", "plus": {"health": 0.04}, "text": "Its howl stops whoever it goes for in mid-stride."},
	"shadow": {"kind": "lynx", "name": "Shadow lynx", "han": "影猞猁", "plus": {"attack": 0.04}, "text": "Hits twice as hard while an enemy is still unhurt."},
	"mist": {"kind": "lynx", "name": "Cloud-step lynx", "han": "踏云猞猁", "plus": {"armor": 0.02}, "text": "Leads its friend out of the way of one blow in eight."},
	"iron": {"kind": "boar", "name": "Iron-tusk boar", "han": "铁牙猪", "plus": {"armor": 0.03}, "text": "Knocks enemies off their feet, and breaks formation flags in half the time."},
	"nose": {"kind": "boar", "name": "Treasure-nose boar", "han": "寻宝猪", "plus": {"work": 0.05}, "text": "Digs up rare herbs, ore and spirit stones around the valley."},
	"blade": {"kind": "crane", "name": "Sword-feather crane", "han": "剑羽鹤", "plus": {"attack": 0.05}, "text": "Its wings catch a second enemy standing near the first."},
	"cloud": {"kind": "crane", "name": "Cloud-riding crane", "han": "凌云鹤", "plus": {"qi": 4}, "text": "Scouts secret realms without using any air, and always comes back."},
	"shell": {"kind": "tortoise", "name": "Dark-armour tortoise", "han": "玄甲龟", "plus": {"armor": 0.03}, "text": "Takes one blow in four upon its shell."},
	"chart": {"kind": "tortoise", "name": "River-chart tortoise", "han": "洛书龟", "plus": {"insight": 0.05}, "text": "The lines on its back are a chart. Our formations are a sixth stronger."},
}
## The second, at the last step: back into the blood, or out into the light.
const RISES := {
	"blood": {"name": "Old blood", "han": "返祖", "plus": {"attack": 0.03, "health": 0.03}, "text": "Something much older looks out of its eyes. It fights a third harder."},
	"mind": {"name": "Open mind", "han": "通灵", "plus": {"insight": 0.04, "qi": 3}, "text": "It understands every word, and answers some. One day it may ask for more."},
}
const DUTIES := {"side": ["At their side", "Fights beside them, and scouts secret realms"], "guard": ["Guards the garden", "Stays at home and goes for whoever comes near the beast garden, thieves too"]}
const EL_KIND := {"wood": "lynx", "fire": "wolf", "earth": "boar", "metal": "crane", "water": "tortoise"}
const BODY := {"Ash wolf": "wolf", "Stone boar": "boar", "Mist lynx": "lynx"}
const GIFT := [["ordinary", "凡种"], ["good", "良种"], ["rare", "异种"]]
const PACT := 50  ## trust before a contract of blood
const HATCH := 100.0

static func fresh(g: Dictionary) -> void:
	for k: Array in [["den", []], ["eggs", []], ["freed", 0], ["changed", 0], ["walked", 0]]: if not g.has(k[0]): g[k[0]] = k[1]
	for b: Dictionary in all(g): fill(g, b)

## Whatever a beast needs that it was not born with: those found before 0.13 were things to wear.
static func fill(g: Dictionary, b: Dictionary) -> Dictionary:
	if b.has("temper") or b.get("unique", ""): return b
	var h := absi(hash([b.id, b.name]))
	b.merge({"temper": TEMPERS.keys()[h % 6], "trust": 30.0, "like": -1, "fond": {}, "diet": "rice", "taste": ["rice", "herbs", "pills"][h / 7 % 3], "form": "", "rise": "", "pact": false, "duty": "side", "hp": 1.0, "hurt": 0, "broken": "", "gift": [0, 0, 0, 1, 1, 2][h / 31 % 6], "fed": -1, "risen": 0, "since": g.time})
	if b.temper == "proud" and b.diet == "rice": b.diet = "herbs"
	b.grown = b.get("grown", 0) * 2.7
	return b

static func make(g: Dictionary, kind: String, tier := 0) -> Dictionary:
	return Items.make(g, "beast", kind, tier)

# --- where they are ---

static func common(b: Dictionary) -> bool:
	return not b.is_empty() and not b.get("unique", "")

## The common beast at someone's side, or {}.
static func of(d: Dictionary) -> Dictionary:
	var b: Dictionary = d.get("gear", {}).get("beast", {})
	return b if common(b) and b.has("temper") else {}

static func all(g: Dictionary) -> Array:
	var out: Array = g.get("den", []).duplicate()
	for d: Dictionary in Person.everyone(g): if d.gear.has("beast") and common(d.gear.beast): out.append(d.gear.beast)
	return out

static func find(g: Dictionary, id: int) -> Dictionary:
	for b: Dictionary in all(g): if b.id == id: return b
	return {}

static func owner(g: Dictionary, b: Dictionary) -> Dictionary:
	for d: Dictionary in Person.everyone(g): if d.gear.get("beast", {}).get("id", -1) == b.id: return d
	return {}

static func garden(g: Dictionary) -> Dictionary:
	for r: Dictionary in g.rooms: if r.type == "den" and r.done: return r
	return {}

static func room_for(g: Dictionary) -> int:
	return 3 + Works.room(g.rooms, "den", 5, 2)

static func call_name(b: Dictionary) -> String:
	return b.name.get_slice(" the ", 0)

## "ash wolf", "Flame-mane wolf".
static func kind_name(b: Dictionary) -> String:
	return FORMS[b.form].name if b.get("form", "") else Data.GEAR.beast[b.kind].name

static func element(b: Dictionary) -> String:
	return Data.KIND_EL.get(b.kind, "wood")

static func well(g: Dictionary, b: Dictionary) -> bool:
	return b.get("hurt", 0) <= g.time

static func join(g: Dictionary, b: Dictionary) -> void:
	b.loan = false
	b.hidden = false
	b.erase("price")
	fill(g, b)
	g.den.append(b)

# --- what it is worth ---

## Added to the numbers of its kind; see Items.stats.
static func extra(b: Dictionary) -> Dictionary:
	var out := {}
	for k: Dictionary in [FORMS.get(b.get("form", ""), {}), RISES.get(b.get("rise", ""), {})]:
		for s: String in k.get("plus", {}): out[s] = out.get(s, 0.0) + k.plus[s]
	return out

## The weight of one bite.
static func might(b: Dictionary) -> float:
	if b.is_empty(): return 0.0
	return (3.0 + b.tier * 3.4) * {"bold": 1.2, "gentle": 0.9}.get(b.temper, 1.0) * (0.7 + b.trust * 0.004) * (1.15 if b.form else 1.0) * (1.33 if b.rise == "blood" else 1.0)

## The beast that would go into a fight beside this person, or {}.
static func beside(g: Dictionary, d: Dictionary) -> Dictionary:
	var b := of(d)
	return b if b and b.pact and b.duty == "side" and well(g, b) else {}

static func has_form(g: Dictionary, form: String) -> bool:
	return all(g).any(func(b: Dictionary) -> bool: return b.get("form", "") == form and well(g, b))

# --- growing up ---

static func pace(g: Dictionary, b: Dictionary) -> float:
	return (3.0 if garden(g) else 1.4) * {"lazy": 0.85, "proud": 1.15}.get(b.temper, 1.0) * [1.0, 1.2, 1.45][b.gift] * (0.55 if b.broken else 1.0)

static func full(b: Dictionary) -> bool:
	return b.tier < 4 and b.grown >= NEED[b.tier]

## Whether it stands before a change of form: "form", "rise" or "".
static func awaits(b: Dictionary) -> String:
	if not common(b) or not b.has("temper"): return ""
	if b.form == "" and (b.tier >= 2 or b.tier == 1 and full(b)): return "form"
	if b.form and b.rise == "" and (b.tier >= 4 or b.tier == 3 and full(b)): return "rise"
	return ""

static func roads(b: Dictionary) -> Array:
	match awaits(b):
		"form": return FORMS.keys().filter(func(k: String) -> bool: return FORMS[k].kind == b.kind)
		"rise": return RISES.keys()
	return []

## The change itself. Old friends of the sect who grew up before 0.13 only choose; the young ones also gain an order.
static func change(g: Dictionary, b: Dictionary, road: String) -> bool:
	if road not in roads(b): return false
	var d := owner(g, b)
	var first := awaits(b) == "form"
	if full(b) and b.tier in [1, 3]:
		b.tier += 1
		b.grown = 0.0
	b["form" if first else "rise"] = road
	if first: b.name = "%s the %s" % [call_name(b), FORMS[road].name]
	else: b.risen = g.time
	b.trust = minf(100, b.trust + 8)
	g.changed += 1
	if d:
		Arts.tally(g, d)
		Mind.remember(g, d, "beast", "%s changed in front of my eyes" % call_name(b), 9)
	var at: Vector2 = d.pos if d and g.disciples.has(d) else _spot(g)
	g.fx.append({"kind": "rise", "pos": at, "who": d.get("id", -1), "el": element(b), "big": not first})
	Sim.say(g, ("A night of light over the beast garden. In the morning %s stands there: %s." % [call_name(b), kind_name(b)]) if first else ("%s went up to the ridge alone, and came down different: %s." % [call_name(b), RISES[road].name.to_lower()]), "good", d.get("id", -1))
	return true

static func _spot(g: Dictionary) -> Vector2:
	var r := garden(g)
	return Vector2(r.x + 1.5, r.y + 1) if r else Vector2(World.center(g))

static func grow(g: Dictionary, b: Dictionary, n: float) -> void:
	if b.tier >= 4: return
	b.grown = minf(b.grown + n * Tenets.mod(g, "kin", 0.5), NEED[b.tier])
	if not full(b) or awaits(b): return
	b.grown = 0.0
	b.tier += 1
	var d := owner(g, b)
	if d: Arts.tally(g, d)
	Sim.say(g, "%s has grown into a spirit beast of the %s." % [b.name, Items.tier_text(b)], "good", d.get("id", -1))

static func fond(g: Dictionary, b: Dictionary, n: float) -> void:
	if n > 0: n *= Tenets.mod(g, "kin", 0.5)
	b.trust = clampf(b.trust + n * ({"gentle": 1.4, "proud": 0.7}.get(b.temper, 1.0) if n > 0 else 1.0) * (0.6 if b.broken and n > 0 else 1.0), 0, 100)

static func daily(g: Dictionary) -> void:
	_gather(g)
	_eggs(g)
	var crowd: bool = g.den.size() > room_for(g)
	for b: Dictionary in all(g):
		fill(g, b)
		var d := owner(g, b)
		if well(g, b): b.hp = minf(1.0, b.hp + 0.35)
		_eat(g, b)
		grow(g, b, pace(g, b))
		if d: fond(g, b, 1.4 if b.like == d.id else 0.7)
		elif crowd: fond(g, b, -1.5)
		elif garden(g): fond(g, b, 0.5)
		_habits(g, b, d)
	if g.freed and Rng.chance(g, 0.02 * g.freed):
		g.freed -= 1
		egg(g, "", "Someone we once let go has left this in the straw")
	_asks(g)

## Beasts nobody keeps at their side live in the garden, not on a shelf or in a bag.
static func _gather(g: Dictionary) -> void:
	for it: Dictionary in g.vault.duplicate():
		if it.slot != "beast" or not common(it): continue
		g.vault.erase(it)
		join(g, it)
	for d: Dictionary in g.disciples: for it: Dictionary in d.bag.duplicate():
		if it.slot != "beast" or not common(it) or it.has("price") or it.hidden: continue
		d.bag.erase(it)
		join(g, it)
		it.like = d.id

static func _eat(g: Dictionary, b: Dictionary) -> void:
	if b.temper == "lazy" and int(g.time / Data.DAY + b.id) % 2: return
	var k: String = b.diet
	var ate: bool = k != "graze" and (g.pills.qi > 0 if k == "pills" else Sim.can_afford(g, DIETS[k].cost))
	if not ate:
		fond(g, b, 0.0 if k == "graze" else -0.8)
		return
	if k == "pills": g.pills.qi -= 1
	else: Sim.pay(g, DIETS[k].cost)
	grow(g, b, DIETS[k].grow)
	fond(g, b, DIETS[k].trust * (2.0 if b.taste == k else 1.0))

## What they get up to by themselves.
static func _habits(g: Dictionary, b: Dictionary, d: Dictionary) -> void:
	var home: bool = d.is_empty() or g.disciples.has(d)
	if not home or not well(g, b): return
	if b.form == "nose" and Rng.chance(g, 0.3):
		match Rng.i(g, 0, 2):
			0:
				var k := Furnace.herb(g, 0.2)
				Furnace.add(g, k)
				Sim.say(g, "%s dug up %s and would not let go of it for an hour." % [call_name(b), Furnace.SIMPLES[k].name], "good")
			1: g.stock.ore += 3
			_: g.stock.spirit += 2
	if b.temper == "sly" and g.stock.rice >= 6 and Rng.chance(g, 0.04):
		g.stock.rice -= 3
		Sim.say(g, "Three measures of rice are gone, and %s has flour on its nose." % call_name(b), "info")
	if d.is_empty() and b.trust < 8 and Rng.chance(g, 0.2):
		g.den.erase(b)
		Sim.say(g, "%s was gone in the morning. It had not been happy here." % b.name, "bad")

# --- feeding by hand ---

static func fed(g: Dictionary, b: Dictionary) -> bool:
	return b.fed == int(g.time / Data.DAY)

## What a core would do: [growth, trust, words].
static func core_worth(b: Dictionary, el: String) -> Array:
	var own := element(b)
	if el == own: return [20, 2, "Its own element"]
	if Data.GENERATES[el] == own: return [28, 3, "%s feeds %s" % [Data.EL_NAME[el], Data.EL_NAME[own]]]
	if Data.CONTROLS[el] == own: return [5, -10, "%s harms %s: it will be ill" % [Data.EL_NAME[el], Data.EL_NAME[own]]]
	return [10, 1, "Goes down well enough"]

static func feed_core(g: Dictionary, b: Dictionary, el: String) -> bool:
	if fed(g, b) or b.tier >= 4 or awaits(b) or g.cores.get(el, 0) < 1: return false
	g.cores[el] -= 1
	b.fed = int(g.time / Data.DAY)
	var w := core_worth(b, el)
	if w[1] < 0: b.hurt = g.time + Data.DAY
	grow(g, b, w[0])
	fond(g, b, w[1])
	return true

static func feed_elixir(g: Dictionary, b: Dictionary, e: Dictionary) -> bool:
	if fed(g, b) or b.tier >= 4 or awaits(b) or not g.elixirs.has(e): return false
	g.elixirs.erase(e)
	b.fed = int(g.time / Data.DAY)
	grow(g, b, 14.0 + 7 * e.grade)
	fond(g, b, 2)
	return true

# --- people ---

static func keeper(g: Dictionary) -> Dictionary:
	var best := {}
	for d: Dictionary in g.disciples: if not d.downed and (best.is_empty() or d.skills.beast + Stats.edge(d, "sense") * 0.5 > best.skills.beast + Stats.edge(best, "sense") * 0.5): best = d
	return best

## Someone spent an hour with a beast. The one who comes most often becomes its favourite.
static func play(g: Dictionary, d: Dictionary) -> void:
	var b := of(d)
	if b.is_empty():
		if g.den.is_empty(): return
		b = Rng.pick(g, g.den)
	b.fond[d.id] = b.fond.get(d.id, 0) + 1
	var was: int = b.like
	if b.like < 0 or Person.any(g, b.like).is_empty() or b.fond[d.id] > b.fond.get(b.like, 0): b.like = d.id
	fond(g, b, 1.6 if b.like == d.id else 0.9)
	Person.learn(d, "beast", 0.25)
	Person.feel(g, d, "An hour with %s" % call_name(b), 5, 2.0 if b.temper == "playful" else 1.0)
	if b.like == d.id and was != d.id and Person.any(g, was): Mind.remember(g, d, "beast", "%s came to me first" % call_name(b), 5)

static func may_keep(g: Dictionary, b: Dictionary, d: Dictionary) -> String:
	if not g.den.has(b): return "It is at someone's side already"
	if d.gear.has("beast"): return "%s has a beast already" % Lives.short(d)
	if b.temper == "proud" and d.stage < 1 + b.tier: return "It looks past %s. They are not strong enough for it" % Lives.short(d)
	return ""

static func entrust(g: Dictionary, b: Dictionary, d: Dictionary) -> bool:
	if may_keep(g, b, d): return false
	g.den.erase(b)
	d.gear.beast = b
	b.loan = true
	b.trust = minf(100, b.trust + 6) if b.like == d.id else b.trust * 0.8
	if b.like < 0: b.like = d.id
	Arts.tally(g, d)
	Lives.loyalty(g, d, 3, "The master trusted me with %s" % call_name(b))
	return true

static func fetch(g: Dictionary, b: Dictionary) -> bool:
	var d := owner(g, b)
	if d.is_empty() or b.pact or not g.disciples.has(d): return false
	d.gear.erase("beast")
	Arts.tally(g, d)
	join(g, b)
	Lives.loyalty(g, d, -4, "They took %s away from me" % call_name(b))
	return true

static func pact_problem(g: Dictionary, b: Dictionary) -> String:
	var d := owner(g, b)
	if d.is_empty(): return "It has to be at someone's side first"
	if b.pact: return "They are bound already"
	if b.broken: return "It was bound to %s, and will not be bound again" % b.broken
	if d.get("severed", ""): return "%s will not cut that finger twice" % Lives.short(d)
	if b.tier < 1: return "Too young. It has to be of the second order"
	if b.trust < PACT: return "It does not trust them enough yet: %d of %d" % [b.trust, PACT]
	if not g.disciples.has(d): return "They are away"
	return ""

## A drop of blood from each. 血契
static func bind(g: Dictionary, b: Dictionary) -> bool:
	if pact_problem(g, b): return false
	var d := owner(g, b)
	b.pact = true
	b.loan = false
	b.like = d.id
	b.trust = minf(100, b.trust + 15)
	Person.feel(g, d, "Bound in blood", 12, 5)
	Mind.remember(g, d, "beast", "%s and I are one life now" % call_name(b), 10)
	g.fx.append({"kind": "rise", "pos": d.pos, "who": d.id, "el": element(b), "big": false})
	Sim.say(g, "%s and %s are bound by blood. What happens to one, the other will feel." % [d.name, call_name(b)], "good", d.id)
	return true

static func rename(b: Dictionary, name: String) -> void:
	name = name.strip_edges().left(12).replace("[", "").replace("]", "")
	if name: b.name = "%s the %s" % [name, FORMS[b.form].name if b.form else Data.GEAR.beast[b.kind].name]

static func release(g: Dictionary, b: Dictionary) -> bool:
	if not g.den.has(b): return false
	g.den.erase(b)
	g.freed += 1
	g.virtue = minf(100, g.virtue + 2)
	Sim.say(g, "%s stopped at the edge of the trees, looked back once, and was gone." % b.name, "info")
	return true

# --- when one of the two is gone ---

## Called for each common beast of someone who has died. True when it has been seen to.
static func orphan(g: Dictionary, d: Dictionary, b: Dictionary) -> bool:
	if not common(b) or not b.get("pact", false): return false
	b.pact = false
	b.broken = Lives.short(d)
	b.like = -1
	b.trust *= 0.5
	join(g, b)
	Sim.say(g, "%s lies down where %s used to sleep, and does not eat for three days. It will never be quite the same." % [call_name(b), Lives.short(d)], "bad")
	return true

static func dies(g: Dictionary, d: Dictionary, b: Dictionary) -> void:
	d.gear.erase("beast")
	d.severed = call_name(b)
	d.demon = minf(100, d.demon + 25)
	Arts.tally(g, d)
	Mind.remember(g, d, "loss", "%s died for me" % call_name(b), -12)
	Person.feel(g, d, "Mourning %s" % call_name(b), -20, 6)
	Sim.say(g, "%s is dead. %s sat with it until the lamps burned out. A part of them went with it." % [b.name, d.name], "bad", d.id)

# --- in a fight ---

## Its bite, when the one it is bound to lands a blow.
static func strike(g: Dictionary, d: Dictionary, e: Dictionary) -> void:
	var b := beside(g, d)
	if b.is_empty() or not g.enemies.has(e) or not Rng.chance(g, 0.55): return
	var dmg := might(b) * Rng.between(g, 0.8, 1.2)
	match b.form:
		"flame": dmg *= 1.5
		"moon": if Rng.chance(g, 0.3): e.cool = maxi(e.cool, 0) + 10
		"shadow": if e.hp >= e.max_hp * 0.98: dmg *= 2.0
		"iron": e.cool = maxi(e.cool, 0) + 4
		"blade":
			for o: Dictionary in g.enemies.duplicate():
				if o == e or o.pos.distance_to(e.pos) > 2.4: continue
				Combat._hit_enemy(g, o, dmg * 0.6, {}, element(b))
				break
	b.leap = g.time
	Combat._hit_enemy(g, e, dmg, {}, element(b))

## A blow on its way to its friend. Returns what is left of it.
static func cover(g: Dictionary, d: Dictionary, dmg: float) -> float:
	var b := beside(g, d)
	if b.is_empty(): return dmg
	if b.form == "mist" and Rng.chance(g, 0.125): return 0.0
	if not Rng.chance(g, 0.25 if b.form == "shell" else (0.14 if b.temper == "bold" else 0.08)): return dmg
	if b.temper == "sly" and Rng.chance(g, 0.5): return dmg * 0.5
	b.hp -= dmg * (0.4 if b.form == "shell" else 1.0) / (40.0 + b.tier * 30.0)
	g.fx.append({"pos": d.pos, "text": call_name(b), "kind": "hit"})
	if b.hp > 0: return 0.0
	b.hp = 0.0
	b.hurt = g.time + 4 * Data.DAY
	if Rng.chance(g, [0.0, 0.05, 0.12][g.hard]): dies(g, d, b)
	else:
		fond(g, b, 3)
		Sim.say(g, "%s threw itself in front of %s, and has to be carried home. It will need four days." % [call_name(b), Lives.short(d)], "bad", d.id)
	return 0.0

## Those who watch the garden: the ones nobody keeps, and those told to stay.
static func guards(g: Dictionary) -> Array:
	var out: Array = g.den.filter(func(b: Dictionary) -> bool: return b.has("temper") and b.tier >= 1 and b.trust >= 30 and well(g, b))
	for d: Dictionary in g.disciples:
		var b := of(d)
		if b and b.pact and b.duty == "guard" and well(g, b): out.append(b)
	return out

static func watch(g: Dictionary) -> void:
	var r := garden(g)
	if r.is_empty() or War.on(g) or g.enemies.is_empty(): return
	var c := Vector2(r.x + 1.5, r.y + 1)
	var near: Array = g.enemies.filter(func(e: Dictionary) -> bool: return e.pos.distance_to(c) < 8)
	if near.is_empty(): return
	var all_ := guards(g)
	if all_.is_empty(): return
	if g.band.get("kind", "") == "thief" and not g.band.seen:
		g.band.seen = true
		Sim.say(g, "%s smelled them first: thieves!" % call_name(all_[0]), "bad")
	for b: Dictionary in all_:
		if g.time < b.get("next", 0): continue
		b.next = g.time + 16
		b.leap = g.time
		var e: Dictionary = near[(b.id + int(g.time / 16)) % near.size()]
		b.at = e.pos
		if g.enemies.has(e): Combat._hit_enemy(g, e, might(b) * 0.8, {}, element(b))
		if g.enemies.is_empty(): return

# --- eggs ---

static func egg(g: Dictionary, el := "", from := "") -> Dictionary:
	var x := {"id": g.next_id, "el": el if el else Rng.pick(g, Data.ELS), "heat": 0.0, "who": -1, "since": g.time}
	g.next_id += 1
	g.eggs.append(x)
	if from: Sim.say(g, "%s: an egg, %s, and warm." % [from, {"wood": "green as moss", "fire": "red as a coal", "earth": "brown as a field", "metal": "white as frost", "water": "black as a well"}[x.el]], "good")
	return x

static func _eggs(g: Dictionary) -> void:
	for x: Dictionary in g.eggs.duplicate():
		var d := Person.find(g, x.who)
		x.heat += (12.0 if garden(g) else 5.0) + (11.0 + Stats.edge(d, "grace") if d else 0.0)
		if x.heat < HATCH: continue
		g.eggs.erase(x)
		var b := make(g, EL_KIND[x.el])
		b.trust = 40.0 + (15 if d else 0)
		b.like = d.get("id", -1)
		if x.get("old", false): b.gift = mini(2, maxi(1, b.gift) + 1)
		if d: Mind.remember(g, d, "beast", "%s opened its eyes and looked at me" % call_name(b), 8)
		if d and not d.gear.has("beast"):
			d.gear.beast = b
			Arts.tally(g, d)
		else: join(g, b)
		Sim.say(g, "The %s egg has hatched. %s blinks at the light%s." % [Data.EL_NAME[x.el].to_lower(), b.name, ", and then at %s" % Lives.short(d) if d else ""], "good", d.get("id", -1))

# --- meetings ---

static func calm_odds(g: Dictionary, d: Dictionary, wild := 0) -> int:
	if d.is_empty(): return 0
	return clampi(28 - wild + int(d.skills.beast * 3) + Stats.edge(d, "sense") * 2 + Stats.edge(d, "grace") + (8 if d.traits.has("warm") else 0) + (8 if of(d) else 0), 5, 85)

## After beasts have been beaten back, one of them is sometimes still lying there.
static func wounded(g: Dictionary) -> void:
	if g.event or g.goal < 8 or not g.band.get("beast", "") or not Rng.chance(g, 0.4): return
	var d := keeper(g)
	if d: g.event = {"id": "beast", "tale": "wounded", "kind": g.band.beast, "who": d.id}

static func _asks(g: Dictionary) -> void:
	if g.event: return
	for b: Dictionary in all(g):
		if b.get("rise", "") != "mind" or b.tier < 4 or b.trust < 80 or g.time - maxi(b.risen, b.get("asked", 0)) < 18 * Data.DAY: continue
		var d := owner(g, b)
		if d and not g.disciples.has(d) or not Rng.chance(g, 0.2): continue
		b.asked = g.time
		g.event = {"id": "beast", "tale": "human", "beast": b.id, "who": d.get("id", -1)}
		return

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	if e.tale == "wounded":
		var d := Person.any(g, e.who)
		var n := Lives.short(d) if d else "Someone"
		return {"title": "Still breathing", "text": "When the others had gone, one %s was still lying by the wall. It showed its teeth, but it did not get up." % Data.GEAR.beast[e.kind].name,
			"options": [["Let %s go to it" % n, "%d%%: it comes home with us. Otherwise %s is bitten" % [calm_odds(g, d), n], not d.is_empty()], ["Bind the wound and let it go", "Lose 2 herbs, virtue +4. Beasts remember", g.stock.herbs >= 2], ["End it quickly", "Gain a beast core and 2 hides", true]]}
	var b := find(g, e.beast)
	var c := call_name(b) if b else "It"
	return {"title": "A stranger in the beast garden 化人", "text": "There is a young person sitting in the straw where %s slept. They have its eyes. \"I have listened to all of you for so long,\" they say. \"May I stay? As one of you, this time.\"" % c,
		"options": [["Welcome them as a disciple", "%s takes human shape and joins the sect" % c, not b.is_empty()], ["Tell them the world is wide", "%s goes to see it. Virtue +10, fame +5" % c, true], ["Ask them to wait a little", "They will ask again", true]]}

static func choose(g: Dictionary, i: int) -> void:
	var v := view(g)
	if i < 0 or i >= v.options.size() or not v.options[i][2]: return
	var e: Dictionary = g.event
	g.event = {}
	if e.tale == "wounded":
		var d := Person.any(g, e.who)
		match i:
			0:
				if Rng.chance(g, calm_odds(g, d) / 100.0):
					var b := make(g, e.kind, Rng.i(g, 0, 1))
					b.like = d.id
					b.hurt = g.time + 2 * Data.DAY
					b.trust = 38.0
					join(g, b)
					Person.learn(d, "beast", 1.5)
					Sim.say(g, "%s sat down beside it and talked about nothing until it put its head down. We will call it %s." % [d.name, call_name(b)], "good", d.id)
				else:
					d.hp = maxf(5, d.hp - Person.max_hp(d) * 0.35)
					Person.learn(d, "beast", 0.8)
					Sim.say(g, "It bit %s to the bone, and ran." % d.name, "bad", d.id)
			1:
				g.stock.herbs -= 2
				g.virtue = minf(100, g.virtue + 4)
				g.freed += 1
				Sim.say(g, "It limped into the trees without looking back.", "info")
			2:
				Furnace.add_core(g, Data.KIND_EL[e.kind])
				g.stock.hide += 2
		return
	var b := find(g, e.beast)
	if b.is_empty() or i == 2: return
	var d := owner(g, b)
	if d:
		d.gear.erase("beast")
		Arts.tally(g, d)
	else: g.den.erase(b)
	if i == 1:
		g.virtue = minf(100, g.virtue + 10)
		g.fame += 5
		if d: Mind.remember(g, d, "beast", "%s went to see the world, and waved" % call_name(b), 6)
		Sim.say(g, "%s bowed at the gate the way people do, a little too low, and went to see the sea." % call_name(b), "good")
		return
	_human(g, b, d)

static func _human(g: Dictionary, b: Dictionary, d: Dictionary) -> void:
	var p := Person.create(g, d.pos if d and g.disciples.has(d) else _spot(g))
	for el: String in p.roots: p.roots[el] = mini(p.roots[el], 45)
	p.roots[element(b)] = 96
	p.law = ""
	Admission.season(p, 5)
	p.traits = [p.traits[0], "beastborn"]
	p.was = call_name(b)
	p.skills.combat = maxf(p.skills.combat, 9)
	p.skills.beast = maxf(p.skills.beast, 12)
	p.loyal = 95.0
	Arts.tally(g, p)
	p.hp = Person.max_hp(p)
	g.disciples.append(p)
	if d:
		Person.change_bond(g, p, d, 80)
		Mind.remember(g, d, "beast", "%s has hands now, and still leans on me" % call_name(b), 10, p.id)
	g.walked += 1
	g.fame += 10
	g.fx.append({"kind": "rise", "pos": p.pos, "who": p.id, "el": element(b), "big": true})
	Sim.say(g, "%s took human shape. They have chosen the name %s, and keep forgetting to use the stairs." % [call_name(b), p.name], "good", p.id)
