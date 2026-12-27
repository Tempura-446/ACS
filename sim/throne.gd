class_name Throne
## The mortal court 朝廷: a house that sits on a chair of gold and rules everybody who cannot fly. It taxes, it begs, and
## one day it falls. `g.throne`: the house, its temper, how much of the mandate of heaven 天命 it has left, and what it thinks of us.

const OPEN := 6
const HOUSES := [["Yan", "炎"], ["Shuo", "朔"], ["Heng", "衡"], ["Lan", "岚"], ["Tai", "泰"], ["Ning", "宁"], ["Rui", "瑞"], ["Zhao", "昭"]]
const TEMPERS := {
	"greedy": {"name": "The throne counts its coins", "tax": 1.4, "text": "The emperor has three scales beside the bed, and weighs the breakfast"},
	"pious": {"name": "The throne burns incense", "tax": 0.8, "text": "The emperor asks the stars before crossing a carpet, and asks us when it is cloudy"},
	"warlike": {"name": "The throne sharpens its spears", "tax": 1.15, "text": "The emperor sleeps in armour, and so does whoever sleeps nearby"},
	"weak": {"name": "The throne is lent to its ministers", "tax": 1.0, "text": "The emperor is nine years old and very good at kites"},
}
const TITLE := 60  ## favour at which we are named teacher of the realm 国师
const ANGER := -60
const ASKS := {
	"rain": {"text": "It has not rained in three provinces since spring. The court has tried drums. It now kindly tries us.", "options": [["Let %s call the clouds", {"skill": "lore", "do": {"favour": 16, "mandate": 9, "fame": 4}, "bad": {"favour": -4, "mandate": -3}}], ["Send rice instead", {"cost": {"rice": 18}, "do": {"favour": 10, "mandate": 6, "virtue": 3}}], ["Recommend the drums", {"do": {"favour": -9, "mandate": -5}}]]},
	"prince": {"text": "The crown prince has eaten something that shines. He still shines. Six physicians have been dismissed, two of them entirely.", "options": [["Send %s with a clean needle", {"skill": "heal", "do": {"favour": 18, "mandate": 6, "stones": 6}, "bad": {"favour": -10}}], ["Send good herbs and good wishes", {"cost": {"herbs": 9}, "do": {"favour": 9, "mandate": 3}}], ["Suggest curtains", {"do": {"favour": -8, "mandate": -3}}]]},
	"rebels": {"text": "A general has remembered that his grandfather was cheated of a crown. He has eighty thousand men who remember it too.", "options": [["Send %s to take his flag", {"skill": "combat", "do": {"favour": 20, "mandate": 14, "fame": 5}, "bad": {"favour": 4, "hurt": 0.4}}], ["Send spirit stones for the soldiers' pay", {"cost": {"spirit": 9}, "do": {"favour": 12, "mandate": 8}}], ["Mortals settle their own quarrels", {"do": {"favour": -8, "mandate": -10}}]]},
	"omen": {"text": "A minister would like a comet, next month, over the palace of a certain other minister. He has brought a map.", "options": [["Arrange it", {"do": {"stones": 14, "favour": 6, "virtue": -7, "mandate": -6}}], ["Let %s explain the stars to him until he leaves", {"skill": "talk", "do": {"favour": 5, "virtue": 3, "mandate": 3}, "bad": {"favour": -7}}], ["Tell the other minister", {"do": {"favour": -4, "virtue": 2, "mandate": -2}}]]},
	"ghost": {"text": "Something weeps in the palace well at night. The court has moved the well twice. It is not the well.", "options": [["Let %s sit beside it until morning", {"skill": "lore", "do": {"favour": 14, "mandate": 7, "insight": 3}, "bad": {"favour": 2, "hurt": 0.3}}], ["Send a box of talismans", {"cost": {"spirit": 5}, "do": {"favour": 7, "mandate": 3}}], ["Everyone weeps sometimes", {"do": {"favour": -7, "mandate": -4}}]]},
	"canal": {"text": "The court wants a canal, and there is a mountain in it. Could somebody look at the mountain?", "options": [["Send %s to ask the mountain to move over", {"skill": "build", "do": {"favour": 15, "mandate": 8, "stones": 5}, "bad": {"favour": -5}}], ["Send stone and good advice", {"cost": {"stone": 22}, "do": {"favour": 10, "mandate": 5}}], ["We like the mountain", {"do": {"favour": -6}}]]},
}

static func setup(g: Dictionary) -> void:
	g.throne = {"rng": hash(int(g.seed) * 73 + 2828) & 0xffffffff, "house": 0, "temper": "greedy", "mandate": 60.0, "favour": 0.0, "tax": 0, "ask": 0, "since": g.time, "falls": 0, "paid": 0, "title": false, "chaos": 0, "last": ""}
	_crown(g)
	g.throne.mandate = Rng.between(g.throne, 40, 75)

static func _crown(g: Dictionary) -> void:
	var t: Dictionary = g.throne
	t.house = (t.house + Rng.i(t, 1, HOUSES.size() - 1)) % HOUSES.size()
	t.temper = Rng.pick(t, TEMPERS.keys())
	t.since = g.time
	t.mandate = Rng.between(t, 65, 90)

static func open(g: Dictionary) -> bool: return g.has("throne") and g.goal >= OPEN

static func house(g: Dictionary) -> String: return "House of %s" % HOUSES[g.throne.house][0]

static func word(g: Dictionary) -> String:
	var v: float = g.throne.favour
	return "Teacher of the realm 国师" if g.throne.title else ("Welcome at court" if v >= 25 else ("One name on a long list" if v > -20 else ("Disobedient" if v > ANGER else "Outlaws")))

static func mandate_word(g: Dictionary) -> String:
	var v: float = g.throne.mandate
	return "Heaven smiles on it" if v >= 70 else ("Heaven looks elsewhere" if v >= 40 else ("There is grass on the palace roof" if v >= 20 else "It will not see another spring"))

static func please(g: Dictionary, v: float) -> void:
	var t: Dictionary = g.throne
	t.favour = clampf(t.favour + v, -100, 100)
	if t.favour >= TITLE and not t.title:
		t.title = true
		g.fame += 8
		Sim.say(g, "The throne names us teacher of the realm 国师.", "good")
	elif t.favour < 30 and t.title:
		t.title = false
		Sim.say(g, "The throne has found another teacher.", "bad")

## A good name at court opens city gates; chaos in the land closes every shop.
static func sells(g: Dictionary) -> float:
	if not g.has("throne") or not open(g): return 1.0
	return (1.08 if g.throne.title else 1.0) * (0.88 if g.throne.chaos > g.time else 1.0)

static func tax(g: Dictionary) -> int:
	return maxi(3, roundi((3 + g.time / Data.DAY * 0.05 + g.rooms.size() * 0.12) * TEMPERS[g.throne.temper].tax * (0.6 if g.throne.title else 1.0)))

static func daily(g: Dictionary) -> void:
	if not open(g): return
	var t: Dictionary = g.throne
	if not t.tax:
		t.tax = g.time + Rng.i(t, 2, 4) * Data.DAY
		t.ask = g.time + Rng.i(t, 7, 10) * Data.DAY
	t.mandate = clampf(t.mandate - 0.35 - Rng.f(t) * 0.5, 0, 100)
	t.favour = move_toward(t.favour, 0, 0.15)
	if t.mandate < 10: return _fall(g)
	if g.time >= t.tax:
		t.tax = g.time + 14 * Data.DAY
		if t.favour <= ANGER:
			t.favour = -25.0
			Sim.say(g, "The throne has struck our name from the list of sects.", "bad")
			Concord.condemn(g, "an edict of the throne")
		else: Concord._ask(g, {"what": "tax", "n": tax(g), "who": Tenets._best(g, "talk").get("id", -1)})
	elif g.time >= t.ask:
		t.ask = g.time + Rng.i(t, 13, 19) * Data.DAY
		var k: String = Rng.pick(t, ASKS.keys().filter(func(x: String) -> bool: return x != t.last))
		t.last = k
		Concord._ask(g, {"what": "beg", "k": k, "who": Tenets._best(g, Concord._skill(ASKS[k])).get("id", -1)})

static func _fall(g: Dictionary) -> void:
	var t: Dictionary = g.throne
	t.falls += 1
	t.chaos = g.time + 9 * Data.DAY
	t.mandate = 30.0
	Sim.say(g, "The capital burns. The %s is falling." % house(g), "bad")
	Concord._ask(g, {"what": "fall", "who": Tenets._best(g, "combat").get("id", -1)}, true)

static func plain(g: Dictionary) -> Array:
	var e: Dictionary = g.event
	match e.what:
		"tax": return [["Pay %d spirit stones" % e.n, {"cost": {"spirit": int(e.n)}, "do": {"favour": 8}}], ["Let %s go through the figures with them", {"skill": "talk", "do": {"favour": 3, "stones": -int(e.n / 2)}, "bad": {"favour": -5, "stones": -int(e.n)}}],
			["Show them the clouds, and ask which one is theirs", {"do": {"favour": -16, "blame": 6}}]]
		"fall": return [["Send %s to stand beside the old house", {"skill": "combat", "do": {"favour": 30, "mandate": 35, "fame": 6}, "bad": {"hurt": 0.45, "fame": 2}, "lose": "new"}], ["Open the gate to those who flee", {"cost": {"rice": 20}, "do": {"hands": 3, "virtue": 6, "mood": 3}, "then": "new"}],
			["Send the rebels a seal and twelve spirit stones", {"cost": {"spirit": 12}, "do": {"virtue": -2}, "then": "ours"}], ["Shut the gate, and wait for the smoke to clear", {"do": {"virtue": -3}, "then": "new"}]]
	return ASKS[e.k].options

static func title_of(g: Dictionary) -> Array:
	var e: Dictionary = g.event
	var name := "The mortal court 朝廷"
	match e.what:
		"tax": return [name, "A collector of the %s has climbed all the way up, and needs a moment. Whoever owns land owes tax, he says, and a mountain is land. %s." % [house(g), TEMPERS[g.throne.temper].text]]
		"fall": return ["A house falls 改朝换代", "Smoke stands over the capital, and three armies are walking towards it. The %s has lost the mandate of heaven. Everyone will remember where we stood tonight." % house(g)]
	return [name, ASKS[e.k].text]

static func then(g: Dictionary, _e: Dictionary, what: String) -> void:
	if what not in ["new", "ours"]: return
	var t: Dictionary = g.throne
	_crown(g)
	t.title = false
	t.favour = 35.0 if what == "ours" else t.favour * 0.2
	t.tax = g.time + 14 * Data.DAY
	Sim.say(g, "A new house sits on the throne: the %s. %s." % [house(g), TEMPERS[t.temper].text], "info")
