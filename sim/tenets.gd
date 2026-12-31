class_name Tenets
## The way of a sect 道统: up to three beliefs that a sect swears to. Each changes a rule, wants a certain building, draws certain
## people and offends others. How well it is kept is its zeal, and its zeal is its strength.
##
## g.oath: kind (what the sect was founded as), held ([{id, zeal, since, last}]), offer ([[id, why]]), next (when the masters may think
## of new ones), rest (no new oath before this), trial and duel (when the next test of a belief comes), was (yesterday's deeds, to
## see what is new), kept and broken (counts), rng (its own numbers). Nothing here draws from the dice of the rest of the game.

const SLOTS := [5, 8, 10]  ## the goals at which one more belief can be sworn
const EASE := 40  ## above this, zeal sinks a little every day
const START := 50.0
const STALE := 9  ## days without a deed before a belief begins to fade
const REST := 6  ## days after an oath, or after breaking one
const FOES := {"mercy": ["fang"], "fang": ["mercy", "hearth"], "hearth": ["fang"], "silence": ["coin", "road"], "coin": ["silence"], "road": ["silence"]}

## sect: what people call a sect that puts this first. plus: for everyone, at zeal 50. seat: the building it wants. deeds: what keeps
## it, and by how much. breaks: what hurts it. sides: how dark, middling and upright sects take it. who: the kind of people it draws.
const LIST := {
	"sword": {"name": "The blade is the Way", "han": "以剑证道", "sect": "Sword sect", "sign": "剑宗", "el": "metal", "plus": {"attack": 0.1}, "seat": "yard", "deeds": {"raids": 9, "bouts": 9, "duels": 7}, "breaks": {"bowed": 14}, "sides": [6, 6, 0], "who": "sword",
		"rule": "Strangers come to the gate to cross blades with us, for stones and a name", "keep": "Win duels, bouts of the contest and battles at home", "breaks_text": "Bowing to a challenger"},
	"mercy": {"name": "No hand let fall", "han": "慈悲度人", "sect": "Healing sect", "sign": "医宗", "el": "wood", "plus": {"heal": 0.3}, "seat": "infirmary", "deeds": {"freed": 10, "won_over": 12, "answered": 5}, "breaks": {"searched": 25}, "sides": [-8, 0, 14], "who": "heal",
		"rule": "Prisoners are won over far more easily", "keep": "Let prisoners go or win them over, and answer prayers", "breaks_text": "Tearing the memory out of a prisoner"},
	"kin": {"name": "Everything that breathes", "han": "万灵同道", "sect": "Sect of beasts", "sign": "妖宗", "el": "wood", "plus": {"health": 0.08}, "seat": "den", "deeds": {"changed": 12, "folk": 14, "beasts": 6}, "breaks": {"crowded": 2}, "sides": [4, 0, -8], "who": "beast",
		"rule": "Spirit beasts grow and trust half as fast again", "keep": "Take in beasts, see them change, and welcome those who become people", "breaks_text": "More beasts than the garden holds"},
	"incense": {"name": "Smoke that carries names", "han": "香火愿力", "sect": "Temple", "sign": "神庙", "el": "fire", "plus": {"insight": 0.08}, "seat": "great", "deeds": {"answered": 9, "miracles": 8, "shrines": 6}, "breaks": {"missed": 12}, "sides": [-2, 0, 6], "who": "kind",
		"rule": "Villages come to believe half as fast again, and leave spirit stones with the incense", "keep": "Answer prayers, work miracles, and let shrines be built", "breaks_text": "A prayer nobody answered"},
	"silence": {"name": "The closed gate", "han": "清静无为", "sect": "Hermit sect", "sign": "隐宗", "el": "water", "plus": {"qi": 14}, "seat": "hall", "deeds": {"stages": 6}, "breaks": {"abroad": 2}, "sides": [0, 2, 4], "who": "still",
		"rule": "Less happens to us, and whatever we sell brings a tenth less", "keep": "Rise in cultivation", "breaks_text": "More than a third of us abroad at once"},
	"hearth": {"name": "One pot, one roof", "han": "同门如手足", "sect": "House of kin", "sign": "世家", "el": "earth", "plus": {"mood": 7}, "seat": "kitchen", "deeds": {"weddings": 10, "children": 12, "ties": 2}, "breaks": {"fallen": 12, "left": 9}, "sides": [-4, 2, 6], "who": "warm",
		"rule": "Everybody grows more loyal by the day", "keep": "Friendships, weddings and children", "breaks_text": "Losing one of our own, to death or to the road"},
	"coin": {"name": "Every road has a price", "han": "货通天下", "sect": "Merchant sect", "sign": "商宗", "el": "metal", "plus": {"work": 0.06}, "seat": "market", "deeds": {"orders": 9, "caravans": 5}, "breaks": {"debt": 3}, "sides": [6, 4, -4], "who": "trade",
		"rule": "Whatever we sell brings a sixth more", "keep": "Deliver what was ordered, and trade with other places", "breaks_text": "Owing somebody money"},
	"cauldron": {"name": "The fire is handed on", "han": "丹火传灯", "sect": "Pill sect", "sign": "丹宗", "el": "fire", "plus": {}, "seat": "alchemy", "deeds": {"brewed": 1.6, "recipes": 12}, "breaks": {}, "sides": [6, 2, 2], "who": "alchemy",
		"rule": "Pills are refined a quarter faster", "keep": "Refine pills, and find new recipes", "breaks_text": ""},
	"fang": {"name": "The strong eat", "han": "弱肉强食", "sect": "Warring sect", "sign": "霸宗", "el": "fire", "plus": {"attack": 0.07, "qi": 7}, "seat": "tower", "deeds": {"raids": 9, "searched": 9, "land": 10}, "breaks": {"freed": 9}, "sides": [14, 0, -16], "who": "fierce",
		"rule": "Beaten attackers leave their purses behind, and the gentle like it here less each day", "keep": "Win battles, take land, and get what prisoners know", "breaks_text": "Letting a prisoner go"},
	"elders": {"name": "The chairs of the dead", "han": "慎终追远", "sect": "Ancestral sect", "sign": "祖庭", "el": "earth", "plus": {"insight": 0.06, "armor": 0.02}, "seat": "ancestral", "deeds": {"offerings": 2, "peace": 8}, "breaks": {"unquiet": 2}, "sides": [-2, 0, 8], "who": "old",
		"rule": "Our dead find peace sooner, and inner demons grow quiet", "keep": "Bring offerings to the dead", "breaks_text": "Dead who have no peace"},
	"letters": {"name": "Write it down", "han": "述而后作", "sect": "Scholars' sect", "sign": "书院", "el": "water", "plus": {"insight": 0.12}, "seat": "library", "deeds": {"written": 14, "lessons": 5}, "breaks": {}, "sides": [-2, 4, 6], "who": "lore",
		"rule": "People write arts of their own sooner", "keep": "Write arts, and hold lessons in the teaching hall", "breaks_text": ""},
	"road": {"name": "Ten thousand miles", "han": "行万里路", "sect": "Wandering sect", "sign": "游方", "el": "wood", "plus": {"dodge": 3}, "seat": "outer", "deeds": {"trips": 7, "walks": 8, "realms": 6}, "breaks": {}, "sides": [0, 10, 2], "who": "step",
		"rule": "The road is a sixth shorter for our parties", "keep": "Journeys, secret realms and your own walks", "breaks_text": ""},
}

## Two beliefs that carry each other.
const ACCORDS := [
	{"of": ["sword", "road"], "name": "Knights of the road", "han": "游侠", "plus": {"attack": 0.05}},
	{"of": ["sword", "fang"], "name": "The killing edge", "han": "杀伐", "plus": {"attack": 0.08}},
	{"of": ["mercy", "cauldron"], "name": "The gourd on the door", "han": "悬壶济世", "plus": {"heal": 0.3, "health": 0.05}},
	{"of": ["mercy", "incense"], "name": "A boat for everyone", "han": "普度众生", "plus": {"mood": 4, "insight": 0.05}},
	{"of": ["kin", "hearth"], "name": "Fur and sleeve at one table", "han": "人妖同席", "plus": {"health": 0.08, "mood": 3}},
	{"of": ["coin", "road"], "name": "Bells on the pass", "han": "驼铃古道", "plus": {"work": 0.06}},
	{"of": ["silence", "elders"], "name": "The living and the dead are quiet", "han": "守墓人", "plus": {"qi": 9}},
	{"of": ["letters", "elders"], "name": "An unbroken line of ink", "han": "道藏", "plus": {"insight": 0.1}},
]

## What a sect can be founded as. first: the belief it is born with.
const KINDS := {
	"plain": {"name": "Not decided yet", "han": "未定", "first": "", "text": "Three people out of the mist. What they believe will show"},
	"sword": {"name": "A sword sect", "han": "剑宗", "first": "sword", "plus": {"attack": 0.05}, "opens": ["yard"], "text": "One of the three is born to the blade, and the training yard can be built at once. Challengers come twice as often, and pills take a quarter longer"},
	"yao": {"name": "A sect of beasts in human form", "han": "妖宗", "first": "kin", "plus": {"health": 0.05, "work": -0.08}, "opens": ["den"], "text": "All three were beasts once, and two young beasts came with them. The beast garden can be built at once. They are clumsy with tools, and upright sects do not trust them"},
	"temple": {"name": "A temple of incense", "han": "神庙", "first": "incense", "plus": {"attack": -0.1, "insight": 0.05}, "opens": [], "text": "One village prays to you from the first day, and leaves spirit stones with its incense. Nobody here was ever taught to hit anyone"},
	"dark": {"name": "A sect of the demonic way", "han": "魔门", "first": "fang", "plus": {}, "opens": ["tower"], "text": "You walk the demonic way from the first day, and one of the three is already on it. The upright sects will come to put an end to it"},
}

## What tests a belief. Every option has a price or a chance; the last can always be taken.
## do: zeal, stones, fame, virtue, mood, insight, loyal, hurt (one person), and any goods. odds: a skill that decides it, and what a failure does.
const TRIALS := {
	"sword": {"text": "Somebody has nailed a sword to the gate, through the plaque. There is a note: it can be had back by whoever pulls it out with two fingers.", "options": [
		["Let %s try", {"skill": "combat", "do": {"zeal": 14, "fame": 4}, "bad": {"zeal": -4, "hurt": 0.3}}], ["Hang our own plaque below it", {"do": {"zeal": 3, "mood": 3}}], ["Take the gate off its hinges, sword and all", {"do": {"zeal": -8, "wood": 10}}]]},
	"mercy": {"text": "Four people carry in a fifth on a door. He robbed all of them last winter, they say, and he is only a little bit dead.", "options": [
		["Give him the good herbs", {"cost": {"herbs": 6}, "do": {"zeal": 14, "virtue": 5, "fame": 2}}], ["Let %s try without", {"skill": "heal", "do": {"zeal": 11, "virtue": 3}, "bad": {"zeal": -3, "mood": -4}}], ["Say that the physician is out", {"do": {"zeal": -12}}]]},
	"kin": {"text": "Hunters stand at the gate with a net. What is in it has gold eyes and is trying not to look at anybody.", "options": [
		["Buy the net, and what is in it", {"cost": {"spirit": 8}, "do": {"zeal": 14, "beast": 1}}], ["Let %s talk them out of it", {"skill": "talk", "do": {"zeal": 12, "beast": 1}, "bad": {"zeal": -4}}], ["It is their trade", {"do": {"zeal": -12, "stones": 3}}]]},
	"incense": {"text": "Sixty pilgrims have come up the steps on their knees. They are very moved, and nobody has thought about lunch.", "options": [
		["Feed them all", {"cost": {"rice": 14}, "do": {"zeal": 13, "stones": 6, "fame": 3}}], ["Let %s speak to them until they forget it", {"skill": "talk", "do": {"zeal": 12, "stones": 4}, "bad": {"zeal": -5}}], ["Show them the view, and the way down", {"do": {"zeal": -9, "stones": 2}}]]},
	"silence": {"text": "A troupe of actors is caught by the rain below the gate. They promise to be quiet. They have eleven drums.", "options": [
		["Leave the gate shut", {"do": {"zeal": 12, "virtue": -2}}], ["Let them in, without the drums", {"do": {"zeal": 2, "mood": 3}}], ["Let them in", {"do": {"zeal": -10, "mood": 9}}]]},
	"hearth": {"text": "Two of ours have not spoken for three days. It is about a bowl. Everybody has an opinion about the bowl.", "options": [
		["Buy two new bowls", {"cost": {"spirit": 2}, "do": {"zeal": 7, "mood": 3}}], ["Let %s cook, and seat them side by side", {"skill": "cook", "do": {"zeal": 13, "mood": 7}, "bad": {"zeal": -2, "mood": -3}}], ["Break the bowl in front of everyone", {"do": {"zeal": -7, "insight": 3}}]]},
	"coin": {"text": "A merchant offers a sealed cart, contents unknown, at half of what the contents are worth. He is sweating, but it is a warm day.", "options": [
		["Let %s look at him while he talks", {"skill": "talk", "do": {"zeal": 13, "stones": 14}, "bad": {"zeal": -2, "stones": -7}}], ["Offer him a quarter, and a chair", {"do": {"zeal": 6, "stones": 2}}], ["We do not buy what we cannot see", {"do": {"zeal": -6}}]]},
	"cauldron": {"text": "An old furnace master has died on the road, and his last fire is still burning in a pot. It will not live through the night without somebody.", "options": [
		["Feed it the best we have", {"cost": {"herbs": 8, "wood": 10}, "do": {"zeal": 15, "insight": 4}}], ["Let %s sit up with it", {"skill": "alchemy", "do": {"zeal": 12, "insight": 3}, "bad": {"zeal": -3, "hurt": 0.35}}], ["Let it go out, with a bow", {"do": {"zeal": -9, "virtue": 1}}]]},
	"fang": {"text": "The next village has stopped greeting us. They have also bought a dog.", "options": [
		["Collect something for our trouble", {"do": {"zeal": 13, "stones": 9, "virtue": -8}}], ["Send %s to stand in the square for an afternoon", {"skill": "combat", "do": {"zeal": 10, "stones": 4, "virtue": -3}, "bad": {"zeal": -6, "hurt": 0.3}}], ["Greet them first", {"do": {"zeal": -12, "virtue": 4}}]]},
	"elders": {"text": "Rain has got into the oldest tablet. The name on it could now be one of three people, and all of them were difficult.", "options": [
		["Carve all three, in good stone", {"cost": {"stone": 14}, "do": {"zeal": 14, "mood": 2}}], ["Let %s read what is left", {"skill": "lore", "do": {"zeal": 12, "insight": 4}, "bad": {"zeal": -5}}], ["Turn it to the wall", {"do": {"zeal": -11}}]]},
	"letters": {"text": "A scholar offers us his library in exchange for one book that he does not have. He has listed those that he does have. The list is a book.", "options": [
		["Have a fair copy made for him", {"cost": {"spirit": 5}, "do": {"zeal": 11, "insight": 6}}], ["Let %s find the gap in the list", {"skill": "lore", "do": {"zeal": 14, "insight": 6}, "bad": {"zeal": -3}}], ["Lend him nothing", {"do": {"zeal": -8}}]]},
	"road": {"text": "The oldest map in the store has a road on it that nobody has ever found. This morning there is a milestone where it should begin.", "options": [
		["Pack for ten days", {"cost": {"meals": 5}, "do": {"zeal": 14, "stones": 7, "insight": 2}}], ["Let %s run ahead and look", {"skill": "step", "do": {"zeal": 12, "stones": 5}, "bad": {"zeal": -2, "hurt": 0.3}}], ["Correct the map", {"do": {"zeal": -8, "insight": 2}}]]},
}
const STAKE := 6  ## spirit stones a challenger puts down

static func setup(g: Dictionary) -> void:
	g.oath = {"kind": "plain", "held": [], "offer": [], "next": 0, "rest": 0, "trial": 0, "duel": 0, "was": {}, "kept": 0, "broken": 0, "duels": 0, "bowed": 0, "rng": hash(int(g.seed) * 67 + 2626) & 0xffffffff}

# --- what we hold ---

static func of(g: Dictionary, k: String) -> Dictionary:
	for t: Dictionary in g.get("oath", {}).get("held", []): if t.id == k: return t
	return {}

static func has(g: Dictionary, k: String) -> bool: return not of(g, k).is_empty()

## From a half to one and a half: a belief nobody lives by does little.
static func force(t: Dictionary) -> float: return 0.0 if t.is_empty() else 0.5 + t.zeal / 100.0

static func strength(g: Dictionary, k: String) -> float: return force(of(g, k))

## How much a rule adds, as a factor: 1.0 without the belief.
static func mod(g: Dictionary, k: String, by: float) -> float: return 1.0 + by * strength(g, k)

static func slots(g: Dictionary) -> int: return SLOTS.filter(func(n: int) -> bool: return g.goal >= n).size()

static func room(g: Dictionary) -> bool: return g.oath.held.size() < maxi(slots(g), 1 if g.oath.kind != "plain" else 0)

static func first(g: Dictionary) -> String: return g.oath.held[0].id if g.oath.held else ""

## What people call us: "Sword sect", or "" while nobody can tell.
static func called(g: Dictionary) -> String:
	if g.creed: return "Demonic sect"
	return LIST[first(g)].sect if first(g) else ""

static func sign_of(g: Dictionary) -> String:
	if g.creed: return "魔门"
	return LIST[first(g)].sign if first(g) else ""

## The key a picture of us goes by: for robes, gates and ornaments.
static func dress(g: Dictionary) -> String: return "dark" if g.creed else first(g)

static func accords(g: Dictionary) -> Array:
	return ACCORDS.filter(func(a: Dictionary) -> bool: return has(g, a.of[0]) and has(g, a.of[1]))

static func gives(k: String, f := 1.0) -> Dictionary:
	var out := {}
	for s: String in LIST[k].plus: out[s] = LIST[k].plus[s] * f
	return out

## All of it, for everyone here.
static func sums(g: Dictionary) -> Dictionary:
	var out := {}
	if not g.has("oath"): return out
	var add := func(plus: Dictionary, f: float) -> void: for s: String in plus: out[s] = out.get(s, 0.0) + plus[s] * f
	add.call(KINDS[g.oath.kind].get("plus", {}), 1.0)
	for t: Dictionary in g.oath.held: add.call(LIST[t.id].plus, force(t))
	for a: Dictionary in accords(g): add.call(a.plus, minf(strength(g, a.of[0]), strength(g, a.of[1])))
	return out

static func pace(g: Dictionary, skill: String) -> float:
	if skill != "alchemy" or not g.has("oath"): return 1.0
	return mod(g, "cauldron", 0.25) * (0.8 if g.oath.kind == "sword" else 1.0)

static func sells(g: Dictionary) -> float: return mod(g, "coin", 0.16) * mod(g, "silence", -0.1) if g.has("oath") else 1.0

static func news(g: Dictionary) -> float: return mod(g, "silence", 0.35) if g.has("oath") else 1.0

## Buildings a sect was born knowing.
static func opens(g: Dictionary, type: String) -> bool: return g.has("oath") and type in KINDS[g.oath.kind].get("opens", [])

static func seated(g: Dictionary, k: String) -> int: return Works.best(g.rooms, LIST[k].seat)

## How a sect's feelings lean because of what we believe.
static func tilt(g: Dictionary, id: String) -> float:
	if not g.has("oath"): return 0.0
	var v := -14.0 if g.oath.kind == "yao" and Sects.ALL[id].side == 1 else 0.0
	for t: Dictionary in g.oath.held: v += LIST[t.id].sides[Sects.ALL[id].side + 1] * force(t)
	return clampf(v, -35, 35)

# --- who agrees ---

## How somebody takes to a belief, about -2 to 2, by what they are.
static func suits(d: Dictionary, k: String) -> int:
	var v := 0
	var t: Array = d.traits
	match k:
		"sword": v = int(t.has("swordheart")) * 2 + int(d.path == "sword") * 2 + int(t.has("reckless")) - int(t.has("timid")) * 2
		"mercy": v = int(t.has("warm")) + int(t.has("serene")) + int(d.path == "heart") - int(t.has("reckless")) - int(d.path == "crooked") * 2
		"kin": v = int(Spirits.folk(d) != "") * 2 + int(d.gear.has("beast")) - int(t.has("proud"))
		"incense": v = int(t.has("warm")) + int(t.has("serene")) - int(t.has("curious")) - int(d.path == "crooked")
		"silence": v = int(t.has("serene")) + int(t.has("dreamer")) + int(t.has("stillwater")) - int(t.has("warm")) - int(t.has("curious"))
		"hearth": v = int(t.has("warm")) * 2 + int(t.has("gluttonous")) - int(t.has("proud"))
		"coin": v = int(d.skills.talk >= 6) * 2 + int(t.has("diligent")) - int(t.has("serene")) - int(d.path == "heart")
		"cauldron": v = int(d.path == "cauldron") * 2 + int(t.has("emberear")) + int(t.has("diligent")) - int(t.has("reckless"))
		"fang": v = int(d.path == "crooked") * 2 + int(t.has("reckless")) + int(t.has("proud")) + int(Demonic.on(d)) - int(t.has("timid")) * 2 - int(t.has("serene")) * 2 - int(t.has("warm"))
		"elders": v = int(t.has("serene")) + int(t.has("twicelived")) + int(t.has("diligent")) - int(t.has("reckless")) - int(t.has("curious"))
		"letters": v = int(t.has("curious")) * 2 + int(d.path == "heart") - int(t.has("reckless")) - int(t.has("gluttonous"))
		"road": v = int(t.has("curious")) + int(t.has("hardy")) + int(t.has("reckless")) - int(t.has("timid")) - int(t.has("treeborn")) * 2
	return clampi(v, -2, 2)

## What the beliefs of this house do to somebody's mood, stamped on them once a day.
static func _stamp(g: Dictionary, d: Dictionary) -> void:
	var v := 0
	for t: Dictionary in g.oath.held: v += suits(d, t.id)
	if v: d.faithful = clampi(v * 2, -8, 8)
	else: d.erase("faithful")

## People who come to the gate have heard what we are.
static func draw(g: Dictionary, d: Dictionary) -> void:
	if not g.has("oath") or not g.oath.held or not Rng.chance(g.oath, 0.45): return
	var t: Dictionary = Rng.pick(g.oath, g.oath.held)
	var give := func(s: String, least: float) -> void: d.skills[s] = maxf(d.skills[s], least + Rng.between(g.oath, 0, 3))
	var mark := func(x: String, over: String) -> void:
		if d.traits.has(x): return
		d.traits.erase(over)
		if d.traits.size() > 2: d.traits.remove_at(1)
		d.traits.append(x)
	match LIST[t.id].who:
		"sword":
			give.call("combat", 5)
			if Rng.chance(g.oath, 0.08): mark.call("swordheart", "timid")
			else: Person.lose(g.oath, d, "timid")
		"heal": give.call("heal", 5)
		"beast":
			give.call("beast", 4)
			if Rng.chance(g.oath, 0.35): mark.call("beastborn", "timid")
		"kind": mark.call("serene" if Rng.chance(g.oath, 0.5) else "warm", "proud")
		"still": mark.call("serene", "reckless")
		"warm": mark.call("warm", "proud")
		"trade": give.call("talk", 6)
		"alchemy": give.call("alchemy", 5)
		"fierce":
			give.call("combat", 4)
			mark.call("reckless", "timid")
		"old": d.insight = maxf(d.insight, 12)
		"lore":
			give.call("lore", 5)
			mark.call("curious", "gluttonous")
		"step": give.call("step", 5)
	d.drawn = t.id
	d.hp = Person.max_hp(d)

# --- choosing ---

## What we have done so far, all of it in numbers.
static func deeds(g: Dictionary) -> Dictionary:
	var all := Person.everyone(g)
	var at_peace: int = g.get("tablets", []).filter(func(t: Dictionary) -> bool: return t.peace >= 60).size()
	return {
		"raids": g.raids, "bouts": g.cup.won, "duels": g.oath.duels, "bowed": g.oath.bowed, "freed": g.held.back, "won_over": g.held.won, "searched": g.held.searched, "answered": g.faith.answered, "missed": g.faith.missed,
		"miracles": g.faith.miracles, "shrines": g.region.sites.reduce(func(n: int, s: Dictionary) -> int: return n + s.get("shrine", 0), 0), "changed": g.changed, "folk": g.folk, "beasts": Beasts.all(g).size(),
		"stages": all.reduce(func(n: int, d: Dictionary) -> int: return n + d.stage, 0), "weddings": all.filter(func(d: Dictionary) -> bool: return d.has("wed")).size(), "children": g.children.size(),
		"ties": all.reduce(func(n: int, d: Dictionary) -> int: return n + Person.friends(d), 0) / 2, "fallen": g.fallen.size(), "left": g.exiles.size(), "orders": g.market.get("filled", 0), "caravans": g.market.get("carts", 0),
		"brewed": all.reduce(func(n: int, d: Dictionary) -> int: return n + d.brewed, 0), "recipes": g.elixirs.size(), "land": Region.held(g).size(), "offerings": g.get("offered", 0), "peace": at_peace,
		"written": g.written, "lessons": g.lecture.held, "trips": g.region.done, "walks": g.walks, "realms": g.realms,
	}

const WHY := {
	"raids": "We have beaten off %d attacks", "bouts": "We have won %d bouts on the stage", "freed": "We let %d prisoners go", "won_over": "%d prisoners stayed with us", "answered": "We have answered %d prayers", "searched": "We have taken what %d prisoners knew",
	"changed": "%d beasts have changed among us", "folk": "%d who were never people live among us", "beasts": "%d beasts live with us", "stages": "Together we stand %d stages high", "weddings": "%d weddings under our roof", "children": "%d children run about here",
	"ties": "%d friendships hold this place together", "orders": "We have delivered %d orders", "caravans": "Our carts have been out %d times", "brewed": "We have refined %d pills", "recipes": "We have found %d recipes", "land": "We hold %d places beyond the valley",
	"offerings": "We have brought %d offerings to the dead", "peace": "%d of our dead have found peace", "written": "We have written %d arts", "lessons": "%d lessons were held here", "trips": "%d journeys have come home", "walks": "You have walked the world %d times", "realms": "We have been in %d secret realms",
	"shrines": "%d shrines stand along the road", "miracles": "We have worked %d miracles",
}

## How strongly what we have done speaks for a belief, and what says so most loudly.
static func lean(g: Dictionary, k: String, done := {}) -> Array:
	if done.is_empty(): done = deeds(g)
	var v := 1.0
	var top := 0.0
	var why := ""
	for x: String in LIST[k].deeds:
		var w: float = minf(6.0, done[x] * LIST[k].deeds[x] / (30.0 if x != "stages" else 90.0))
		v += w
		if done[x] > 0 and w > top:
			top = w
			why = WHY.get(x, "") % done[x] if WHY.has(x) else ""
	if seated(g, k): v += 0.8
	if why: return [v, why]
	for d: Dictionary in g.disciples: if suits(d, k) > 0: return [v, "%s would live by it gladly" % Lives.short(d)]
	if seated(g, k): return [v, "Our %s was built for it" % Data.ROOMS[LIST[k].seat].name.to_lower()]
	return [v, "%s keeps thinking about it" % g.me.name]

## What it gives, as the middle of a sentence.
static func sums_text(st: Dictionary) -> String:
	return ", ".join(st.keys().map(func(x: String) -> String:
		var t := Items.stat_text({x: st[x]})
		return t.left(1).to_lower() + t.substr(1)).filter(func(t: String) -> bool: return t != ""))

static func clash(g: Dictionary, k: String) -> String:
	for t: Dictionary in g.oath.held: if k in FOES.get(t.id, []): return t.id
	return ""

## Three beliefs laid out, the likelier the more we have lived that way already.
static func lay(g: Dictionary) -> void:
	var pool: Array = LIST.keys().filter(func(k: String) -> bool: return not has(g, k) and clash(g, k) == "" and (k != "incense" or Faith.open(g)))
	var done := deeds(g)
	var out := []
	while out.size() < 3 and pool:
		var line: Array = pool.map(func(k: String) -> float: return lean(g, k, done)[0])
		var at: float = Rng.between(g.oath, 0, line.reduce(func(a: float, b: float) -> float: return a + b, 0.0))
		var i := 0
		while i < pool.size() - 1 and at > line[i]:
			at -= line[i]
			i += 1
		out.append([pool[i], lean(g, pool[i], done)[1]])
		pool.remove_at(i)
	g.oath.offer = out
	g.oath.next = g.time + 8 * Data.DAY

static func swear_problem(g: Dictionary, k: String) -> String:
	if has(g, k): return "We have sworn that already"
	if not room(g):
		var n := slots(g)
		return "Not before this: %s" % Goals.LIST[SLOTS[n] - 1][0] if n < SLOTS.size() else "Three are enough for any sect"
	if g.time < g.oath.rest: return "The last oath is still in the air. Wait %d days" % ceili((g.oath.rest - g.time) / float(Data.DAY))
	if clash(g, k): return "It cannot stand beside this: %s" % LIST[clash(g, k)].name
	if not g.oath.offer.any(func(o: Array) -> bool: return o[0] == k): return "Nobody has thought of it"
	return ""

static func swear(g: Dictionary, k: String) -> bool:
	if swear_problem(g, k): return false
	_take(g, k, START)
	g.oath.offer = []
	g.oath.rest = g.time + REST * Data.DAY
	Sim.say(g, "The %s has sworn an oath 道统: %s." % [g.sect, LIST[k].name], "good")
	for d: Dictionary in Person.everyone(g):
		var v := suits(d, k)
		if v: Lives.loyalty(g, d, v * 4, "I would have sworn it alone" if v > 0 else "I did not come here to swear that")
	for a: Dictionary in accords(g): if k in a.of: Sim.say(g, "Two of our beliefs carry each other: %s." % a.name, "good")
	return true

static func _take(g: Dictionary, k: String, zeal: float) -> void:
	g.oath.held.append({"id": k, "zeal": zeal, "since": g.time, "last": g.time})
	if g.oath.trial < g.time: g.oath.trial = g.time + Rng.i(g.oath, 4, 7) * Data.DAY
	if k == "sword": g.oath.duel = g.time + Rng.i(g.oath, 2, 4) * Data.DAY
	g.oath.was = deeds(g)
	settle(g)

static func give_up_text(k: String) -> String: return "Fame -4, and whoever believed in it loses faith in us"

static func give_up(g: Dictionary, k: String, faded := false) -> bool:
	var t := of(g, k)
	if t.is_empty(): return false
	g.oath.held.erase(t)
	g.oath.broken += 1
	g.oath.rest = g.time + REST * Data.DAY
	g.fame = maxi(0, g.fame - 4)
	for d: Dictionary in Person.everyone(g):
		var v := suits(d, k)
		if v: Lives.loyalty(g, d, -4 * v, "They took it down as if it had been a curtain" if v > 0 else "Nobody asks me to believe that any more")
	Sim.say(g, ("Nobody remembers when we last meant it: %s. The oath is gone." if faded else "The oath was taken back in front of everyone: %s.") % LIST[k].name, "bad")
	settle(g)
	return true

static func settle(g: Dictionary) -> void:
	_settle(g, g.disciples)

static func _settle(g: Dictionary, some: Array) -> void:
	for d: Dictionary in some: _stamp(g, d)
	Arts.tally_all(g, some)

# --- keeping it ---

## Each change with its reason, so that the page can always say why a belief stands where it stands.
static func warm(g: Dictionary, k: String, v: float, why: String) -> void:
	var t := of(g, k)
	if t.is_empty() or v == 0: return
	t.zeal = clampf(t.zeal + v, 0, 100)
	if v > 0:
		t.last = g.time
		g.oath.kept += 1
	t.notes = ([[why, roundi(v)]] + t.get("notes", [])).slice(0, 4)

const SAYS := {
	"raids": "We held the mountain", "bouts": "A bout won on the stage", "duels": "A challenger was beaten", "bowed": "We bowed to a challenger", "freed": "A prisoner went free", "won_over": "A prisoner stayed", "searched": "A prisoner's memory was torn out",
	"answered": "A prayer was answered", "missed": "A prayer went unanswered", "miracles": "A miracle", "shrines": "A new shrine", "changed": "A beast changed its form", "folk": "Somebody new took human shape", "beasts": "One more beast", "stages": "Someone rose a stage",
	"weddings": "A wedding", "children": "A child", "ties": "New friendships", "fallen": "We lost one of our own", "left": "One of ours walked away", "orders": "An order was delivered", "caravans": "The carts came home", "brewed": "Pills were refined", "recipes": "A new recipe",
	"land": "One more place is ours", "offerings": "Offerings for the dead", "peace": "One of our dead found peace", "written": "A new art was written", "lessons": "A lesson was held", "trips": "A journey came home", "walks": "You walked the world", "realms": "A secret realm",
	"crowded": "The beast garden is too small", "abroad": "Too many of us are away", "debt": "We owe money", "unquiet": "Our dead have no peace",
}

static func _state(g: Dictionary, x: String) -> bool:
	match x:
		"crowded": return g.den.size() > Beasts.room_for(g)
		"abroad": return Person.everyone(g).size() >= 4 and Person.everyone(g).size() - g.disciples.size() > Person.everyone(g).size() / 3.0
		"debt": return not g.market.loan.is_empty()
		"unquiet": return g.get("tablets", []).any(func(t: Dictionary) -> bool: return t.peace < 20)
	return false

static func daily(g: Dictionary) -> void:
	if not g.has("oath"): return
	var o: Dictionary = g.oath
	if o.held:
		var now := deeds(g)
		for t: Dictionary in o.held.duplicate():
			var x: Dictionary = LIST[t.id]
			for k: String in x.deeds:
				var n: int = now[k] - o.was.get(k, now[k])
				if n > 0: warm(g, t.id, minf(18, n * x.deeds[k]) * (1.3 if seated(g, t.id) else 0.8) * [0.9, 0.7, 0.45][mini(2, int(t.zeal / 34))], SAYS[k])
			for k: String in x.breaks:
				if now.has(k):
					var n: int = now[k] - o.was.get(k, now[k])
					if n > 0: warm(g, t.id, -minf(30, n * x.breaks[k]), SAYS[k])
				elif _state(g, k): warm(g, t.id, -x.breaks[k], SAYS[k])
			if g.time - t.last > STALE * Data.DAY: t.zeal = maxf(0, t.zeal - 1.5)
			if t.zeal > EASE: t.zeal -= (t.zeal - EASE) * 0.03  # what burns high has to be fed
			if t.zeal <= 0: give_up(g, t.id, true)
		o.was = now
		_rules(g)
	Sim.each(g, g.disciples, func(some: Array) -> void: _settle(g, some))
	if room(g) and slots(g) and g.time >= o.next and g.time >= o.rest: lay(g)

## What beliefs do by themselves, once a day.
static func _rules(g: Dictionary) -> void:
	if has(g, "hearth"): for d: Dictionary in g.disciples: d.loyal = minf(100, d.loyal + 0.35 * strength(g, "hearth"))
	if has(g, "fang"): for d: Dictionary in g.disciples: if suits(d, "fang") < 0: d.loyal = maxf(0, d.loyal - 0.5)
	if has(g, "elders"):
		for t: Dictionary in g.get("tablets", []): t.peace = minf(100, t.peace + 0.6 * strength(g, "elders"))
		for d: Dictionary in g.disciples: d.demon = maxf(0, d.demon - 0.6 * strength(g, "elders"))
	if has(g, "incense"):
		var v: float = Faith.villages(g).reduce(func(n: float, s: Dictionary) -> float: return n + s.faith, 0.0) * 0.012 * strength(g, "incense")
		if v > 0: Market.earn(g, "Incense", v)

## Whoever attacks a sect that lives by its teeth leaves something behind.
static func beaten(g: Dictionary) -> void:
	if not has(g, "fang") or g.raid_kind == "beast": return
	var n := roundi((3 + g.time / Data.DAY / 25.0) * strength(g, "fang"))
	Market.earn(g, "Taken in battle", n)
	Sim.say(g, "They ran, and their purses did not: %d spirit stones." % n, "good")

# --- being tested ---

static func hourly(g: Dictionary) -> void:
	if not g.has("oath") or not g.oath.held or g.event or g.trib or g.bout or g.enemies or g.raid_warned or War.on(g) or Roam.here(g) or g.disciples.is_empty(): return
	var h := int(Brain.hour(g))
	if h < 8 or h > 17: return
	var o: Dictionary = g.oath
	if has(g, "sword") and g.time >= o.duel:
		o.duel = g.time + int(Rng.between(o, 6, 10) * (0.5 if o.kind == "sword" else 1.0) * Data.DAY)
		if not _able(g).is_empty(): return _challenge(g)
	if g.time < o.trial: return
	o.trial = g.time + Rng.i(o, 8, 13) * Data.DAY
	var t: Dictionary = Rng.pick(o, o.held)
	var who := _best(g, _skill(t.id))
	g.event = {"id": "oath", "tenet": t.id, "who": who.id if who else -1}

static func _skill(k: String) -> String:
	for x: Array in TRIALS[k].options: if x[1].has("skill"): return x[1].skill
	return "talk"

static func _able(g: Dictionary) -> Array:
	return g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed and d.hp > Person.max_hp(d) * 0.5 and not Golden.hidden(d))

static func _best(g: Dictionary, skill: String) -> Dictionary:
	return _able(g).reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return b if a.is_empty() or b.skills[skill] > a.skills[skill] else a, {})

static func _challenge(g: Dictionary) -> void:
	var o: Dictionary = g.oath
	var them: Array = _able(g)
	Person.strongest(them)
	var sect: String = Rng.pick(o, g.sects.keys())
	var might: float = Person.might(them[0]) * Rng.between(o, 0.6, 1.25)
	# The one who would learn most from it: young, and willing.
	var young: Array = them.slice(1).filter(func(d: Dictionary) -> bool: return not d.traits.has("timid") and Person.might(d) > might * 0.35)
	g.event = {"id": "oath", "tenet": "duel", "sect": sect, "might": might, "name": "%s, %s" % [Rng.pick(o, Data.NAME_B), Rng.pick(o, Cup.STYLE)], "look": Rng.i(o, 0, 9999), "who": them[0].id, "young": young.back().id if young else -1}

static func duel_odds(g: Dictionary, d: Dictionary, e: Dictionary) -> int:
	return clampi(roundi(50 + (Person.might(d) / e.might - 1) * 55 + d.skills.combat) + Elements.odds([d], Sects.ALL[e.sect].el, 10), 5, 95) if g.sects.has(e.sect) else 50

static func trial_odds(d: Dictionary, skill: String) -> int:
	return clampi(roundi(38 + d.skills[skill] * 5), 10, 92) if d else 0

static func do_text(what: Dictionary, k: String) -> String:
	var out := []
	for x: String in what:
		var v: float = what[x]
		var n := "%+d" % int(v)
		match x:
			"zeal": out.append("zeal %s" % n)
			"stones": out.append("%s spirit stones" % n)
			"hurt": out.append("they come home hurt")
			"beast": out.append("a young beast")
			"fame", "virtue", "insight": out.append("%s %s" % [x, n])
			"mood": out.append("everyone's mood %s" % n)
			_: out.append("%s %s" % [n, Data.RES_NAME[x].to_lower()])
	return Items.cap(", ".join(out)) if out else k

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	if e.tenet == "duel":
		var d := Person.any(g, e.who)
		var y := Person.any(g, e.young) if e.young >= 0 else {}
		var win := "Win: %d spirit stones, fame +3 and a stronger belief. Lose: fame -2 and a sore back"
		return {"title": "Someone at the gate 问剑", "text": "%s has come from the %s with one sword and no luggage. “I am told that this is where people settle things.”" % [e.name, Sects.ALL[e.sect].name],
			"options": [["Send %s" % Lives.short(d) if d else "Send somebody", "%d%%. %s" % [duel_odds(g, d, e), win % STAKE] if d else "Nobody can go", not d.is_empty()],
				["Let %s learn something" % Lives.short(y) if y else "Let a young one learn something", "%d%%. Insight +8 either way, and twice the fame for winning" % duel_odds(g, y, e) if y else "Nobody young is up to it", not y.is_empty()],
				["Bow, and offer tea", "They leave without a scratch, and tell everyone. The belief suffers", true]]}
	var t: Dictionary = TRIALS[e.tenet]
	var d := Person.any(g, e.who) if e.who >= 0 else {}
	var out := []
	for x: Array in t.options:
		var how: Dictionary = x[1]
		var label: String = x[0] % Lives.short(d) if "%s" in x[0] and d else x[0].replace("%s", "somebody")
		if how.has("skill"): out.append([label, "%d%%. %s. Otherwise: %s" % [trial_odds(d, how.skill), do_text(how.do, ""), do_text(how.bad, "nothing").to_lower()] if d else "Nobody can go", not d.is_empty()])
		elif how.has("cost"): out.append([label, "Costs %s. %s" % [Sim.cost_text(how.cost), do_text(how.do, "")], Sim.can_afford(g, how.cost)])
		else: out.append([label, do_text(how.do, "Nothing comes of it"), true])
	return {"title": LIST[e.tenet].name, "text": t.text, "options": out}

static func choose(g: Dictionary, i: int) -> void:
	var v := view(g)
	if i < 0 or i >= v.options.size() or not v.options[i][2]: return
	var e: Dictionary = g.event
	g.event = {}
	if e.tenet == "duel": return _fight(g, e, i)
	var how: Dictionary = TRIALS[e.tenet].options[i][1]
	var d := Person.any(g, e.who) if e.who >= 0 else {}
	if how.has("cost"): Sim.pay(g, how.cost)
	var well: bool = not how.has("skill") or Rng.chance(g.oath, trial_odds(d, how.skill) / 100.0)
	if how.has("skill"): Person.learn(d, how.skill, 1.5)
	_do(g, e.tenet, how.do if well else how.bad, d)
	if how.has("skill"): Sim.say(g, ("%s did it, and people will be telling it for a year." if well else "%s tried. Everyone agrees that it was brave.") % d.name, "good" if well else "bad", d.id)

static func _do(g: Dictionary, k: String, what: Dictionary, d: Dictionary) -> void:
	for x: String in what:
		var v: float = what[x]
		match x:
			"zeal": warm(g, k, v, "A test of it" if v > 0 else "We looked away")
			"stones":
				if v > 0: Market.earn(g, "Gifts", v)
				else: g.stock.spirit = maxi(0, g.stock.spirit + int(v))
			"fame": g.fame = maxi(0, g.fame + int(v))
			"virtue": g.virtue = clampf(g.virtue + v, -100, 100)
			"mood": for o: Dictionary in g.disciples: Person.feel(g, o, "What we stand for", int(v), 3)
			"insight": for o: Dictionary in g.disciples: o.insight = minf(100, o.insight + v)
			"hurt": if d: d.hp = maxf(3, d.hp - Person.max_hp(d) * v)
			"beast": Beasts.join(g, Beasts.make(g, Rng.pick(g.oath, Beasts.EL_KIND.values())))
			_: g.stock[x] += int(v)

static func _fight(g: Dictionary, e: Dictionary, i: int) -> void:
	if i == 2:
		g.oath.bowed += 1
		g.fame = maxi(0, g.fame - 3)
		Sim.say(g, "%s drank the tea, looked at the plaque, and left. Everyone looked at their feet." % e.name, "bad")
		return
	var d := Person.any(g, e.who if i == 0 else e.young)
	var won: bool = Rng.chance(g.oath, duel_odds(g, d, e) / 100.0)
	Person.learn(d, "combat", 2.0)
	if i == 1: d.insight = minf(100, d.insight + 8)
	d.hp = maxf(3, d.hp * (0.8 if won else 0.45))
	if won:
		g.oath.duels += 1
		g.fame += 3 if i == 0 else 6
		Market.earn(g, "Duels", STAKE)
		Person.feel(g, d, "Won a duel", 9, 3)
		Mind.remember(g, d, "pride", "I met %s at our gate, and they bowed first" % e.name, 6)
		Sim.say(g, "%s beat %s at the gate, in front of everyone who could find a place on the wall." % [d.name, e.name], "good", d.id)
	else:
		g.fame = maxi(0, g.fame - 2)
		Person.feel(g, d, "Lost a duel at our own gate", -5, 2)
		Sim.say(g, "%s lost to %s, who said something kind about it, which was worse." % [d.name, e.name], "bad", d.id)

# --- beginnings ---

static func begin(g: Dictionary, kind: String) -> void:
	if not KINDS.has(kind) or kind == "plain": return
	g.oath.kind = kind
	var d: Dictionary = g.disciples[0]
	match kind:
		"sword":
			d.traits.erase("timid")
			if d.traits.size() > 1: d.traits.remove_at(1)
			d.traits.append("swordheart")
			d.skills.combat = maxf(d.skills.combat, 8)
			d.roots.metal = maxi(d.roots.metal, 75)
			Items.wear(g, d, Items.make(g, "weapon", Data.GEAR.weapon.keys()[0], 1))
		"yao":
			for x: Dictionary in g.disciples:
				if x.traits.size() > 1: x.traits.remove_at(1)
				x.traits.append("beastborn")
				x.skills.beast = maxf(x.skills.beast, 5)
			for k: String in ["wolf", "lynx"]: Beasts.join(g, Beasts.make(g, k))
			g.stock.hide += 4
		"temple":
			var s := _village(g)
			if s:
				s.known = true
				s.visits = 1
				s.wing = true
				s.faith = 38.0
				s.shrine = 1
			g.faith.who = d.id
			d.skills.talk = maxf(d.skills.talk, 7)
			d.insight = 20.0
		"dark":
			g.creed = "demonic"
			g.dark.book = "kept"
			g.virtue = -30.0
			Demonic.awaken(g)
			Demonic.take(g, d, "creed", true)
			d.loyal = maxf(d.loyal, 75)
			g.dark.crusade = g.time + 20 * Data.DAY
			for id: String in g.sects: g.sects[id].rel = clampf(g.sects[id].rel + (45.0 if id == Demonic.sect(g) else [8.0, -8.0, -25.0][Sects.ALL[id].side + 1]), -100, 100)
	_take(g, KINDS[kind].first, 60.0)
	g.oath.duel = g.time + 5 * Data.DAY
	g.oath.trial = g.time + 7 * Data.DAY
	g.oath.rest = 0
	for x: Dictionary in g.disciples: x.hp = Person.max_hp(x)

static func _village(g: Dictionary) -> Dictionary:
	var all: Array = g.region.sites.filter(func(s: Dictionary) -> bool: return s.kind == "village")
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Vector2(a.x, a.y).distance_to(Region.HOME) < Vector2(b.x, b.y).distance_to(Region.HOME))
	return all[0] if all else {}
