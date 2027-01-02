class_name Relics
## Things there is only one of. Legendary treasures (传世灵宝) each have a name, a past and a real power. A mythical treasure (先天至宝)
## changes the whole mountain, has a spirit (器灵) that chooses its owner, and makes heaven and the other sects take notice.
##
## g.treasures.list[id].at says where one is: "unheard" (nobody speaks of it), "rumour" (a trail leads to it), "prize" (of the contest),
## "sect" (a rival has it), "ours", "lost" (somewhere out there, until the trail is warm again) or "gone" (it has left the world).
## The thing itself is an ordinary item with `unique` set; it lies wherever items lie, and is made afresh when it changes hands.

const LEGEND := {
	"snowless": {"name": "Snowless", "han": "不沾雪", "slot": "weapon", "kind": "sword", "power": "first", "kinds": ["ruin", "rift"],
		"story": "A narrow grey sword that has never been wet. It will not leave its sheath against anyone its owner still loves.",
		"past": "Forged for a widow who never told the smith whom it was for.",
		"clues": ["A drunk swordsman swore that no snow lies on one certain grave at {place}.", "The grave was empty. The scabbard-maker's bill inside it was addressed to {place}."],
		"guard": "A sword stands in the floor of the last hall. Forty blades lie around it, all cut through at the same height."},
	"argument": {"name": "The Old Argument", "han": "旧辩", "slot": "weapon", "kind": "hammer", "power": "stagger", "kinds": ["vein", "lair"],
		"story": "Two smiths could not agree on a hammer, so they made one together and never spoke again. Whatever it hits stops to think.",
		"past": "Two smiths carried one end each up a mountain, and only the hammer came down.",
		"clues": ["Miners at {place} hear something knocking from inside the rock, twice, and then a pause, as if waiting for an answer.", "The knocking has moved. They hear it at {place} now."],
		"guard": "It is wedged between two stone figures who are still leaning towards each other, shouting."},
	"lastgate": {"name": "Last Gate", "han": "守门", "slot": "weapon", "kind": "spear", "power": "gate", "kinds": ["ruin", "shrine"],
		"story": "A gatekeeper's spear, worn smooth by one pair of hands. People standing near it are harder to hurt.",
		"past": "One gatekeeper held a pass with it for nine days, so that a village could finish packing.",
		"clues": ["A puppet play at {place} tells of a gatekeeper who would not leave. The puppet's spear is much too good for a puppet.", "The puppeteer's grandmother copied it from a carving at {place}."],
		"guard": "Someone in old armour is standing in the last doorway. They have been dead for a long time, and are not letting anyone past."},
	"borrowed": {"name": "Borrowed Wind", "han": "借东风", "slot": "weapon", "kind": "fan", "power": "wind", "kinds": ["shrine", "vale"],
		"story": "Eight ribs, seven winds. The eighth was borrowed and has not been given back.",
		"past": "A strategist burned a fleet with it, then apologised to the river.",
		"clues": ["All the washing at {place} blows east, whatever the weather.", "A kite with no string has hung over {place} since spring."],
		"guard": "A storm the size of a room, turning quietly. The fan is in the middle of it, half open."},
	"riversong": {"name": "What the River Kept", "han": "河留曲", "slot": "weapon", "kind": "flute", "power": "song", "kinds": ["vale", "rift"],
		"story": "A flute of drowned jade. Played at dusk, it lets people put down what they have been carrying.",
		"past": "A boatman played it every evening to someone on the other bank.",
		"clues": ["Ferrymen at {place} stop rowing at dusk, and cannot say why.", "The song comes down the water from {place}, one bar short."],
		"guard": "It lies in clear water, an arm's length down. The water is deeper than an arm, and somebody is humming."},
	"ninefold": {"name": "Nine Returns", "han": "九归衣", "slot": "armor", "kind": "robe", "power": "nine", "kinds": ["ruin", "rift"],
		"story": "A plain white robe with nine old tears, each sewn up in red. It has died eight times.",
		"past": "Eight owners. All eight died at home, in bed, very old and a little surprised.",
		"clues": ["The tailor at {place} was paid in gold to mend one tear, and told not to look at the other eight.", "The customer's horse knew only one road, and it leads to {place}."],
		"guard": "It hangs on a stand, and the air in front of it is full of needles that are not falling."},
	"eelskin": {"name": "Skin of the Thunder Eel", "han": "雷鳗甲", "slot": "armor", "kind": "mail", "power": "eel", "kinds": ["lair", "vale"],
		"story": "Black scales that hum before rain. Lightning goes through it as if it were an old friend's house.",
		"past": "The eel was killed by a single fisherman, who was cooking for the rest of his life.",
		"clues": ["Nobody at {place} will touch the old net on the quay. It bites.", "The net was cut from something that still sheds its skin at {place}."],
		"guard": "The skin is on the far side of a pool. The rest of the eel is in the pool."},
	"nobody": {"name": "Nobody's Shadow", "han": "无人影", "slot": "armor", "kind": "cloak", "power": "shadow", "kinds": ["ruin", "lair"],
		"story": "A cloak the colour of the road. Whoever wears it is not followed, not stopped and not lost.",
		"past": "A messenger wore it through three wars. Neither side remembers a messenger.",
		"clues": ["The toll keeper at {place} counted nine travellers and ten sets of footprints.", "The tenth set ends in the middle of a room at {place}."],
		"guard": "The room is empty. All of you agree on that. One of you keeps counting the others."},
	"firstbell": {"name": "The Bell That Wakes First", "han": "先觉钟", "slot": "charm", "kind": "bell", "power": "wake", "kinds": ["shrine", "ruin"],
		"story": "A hand bell without a clapper. It rings by itself, a little before it is needed.",
		"past": "A temple burned to the ground without losing one monk. They were all outside, complaining about the bell.",
		"clues": ["Dogs at {place} bark an hour before the thunder.", "They look towards {place} when they do it."],
		"guard": "The bell began to ring when you were still two valleys away. Whatever lives here has had time to get ready."},
	"unfinished": {"name": "Brush of the Unfinished Line", "han": "未竟笔", "slot": "charm", "kind": "brush", "power": "line", "kinds": ["ruin", "shrine"],
		"story": "It stops in the middle of a stroke and waits until you mean it.",
		"past": "A sage wrote one sentence with it over sixty years, and died before the last word.",
		"clues": ["A wall at {place} has a poem on it that grows by one word each winter.", "The ink is ground from a stone found only at {place}."],
		"guard": "A single line of ink runs across the floor, up the wall and over the ceiling. It is moving."},
	"drunkard": {"name": "The Drunkard's Gourd", "han": "醉仙葫", "slot": "charm", "kind": "gourd", "power": "cup", "kinds": ["vale", "lair"],
		"story": "It holds one cup of wine, and has held it for four hundred years. Each morning the cup is full again.",
		"past": "An immortal lost it at dice, and has been looking for the winner ever since.",
		"clues": ["An old man at {place} drinks alone, never pays, and has buried three innkeepers.", "He refills it, he says, from a spring at {place}. He was laughing when he said it."],
		"guard": "A very old man sits on a very large sleeping tiger, and asks what you would like to play for."},
	"boneglass": {"name": "The Mirror That Remembers", "han": "照骨镜", "slot": "charm", "kind": "mirror", "power": "bone", "kinds": ["rift", "ruin"],
		"story": "It shows the face you had when you last told the truth. Nobody keeps a secret long in the same house.",
		"past": "An emperor had it buried on the day after his wedding.",
		"clues": ["A bride at {place} looked into a pedlar's mirror, and walked home to her mother.", "The pedlar sold it to the first person who asked him no questions, at {place}."],
		"guard": "A corridor of mirrors. In every one of them you are a little further ahead."},
	"dragonling": {"name": "Thimble", "han": "小雷龙", "slot": "beast", "kind": "dragon", "power": "dragon", "kinds": ["lair", "rift"], "form": "young dragon",
		"story": "A dragon that could once sleep in a teacup. It does not know yet how large it is going to be.",
		"past": "Its egg was used as a doorstop for two hundred years.",
		"clues": ["It has rained on one house at {place} for a month, and on no other.", "The cloud came from {place}, and went back there to sulk."],
		"guard": "Something small is asleep in a nest of melted coins. It is snoring thunder."},
	"ninetail": {"name": "Lady Persimmon", "han": "九尾狐", "slot": "beast", "kind": "fox", "power": "fox", "kinds": ["vale", "shrine"], "form": "white fox",
		"story": "One tail for now. She has a great deal to say about manners, and steals eggs.",
		"past": "Three scholars wrote poems to her mother. None of them passed the examination.",
		"clues": ["Every egg at {place} is gone, and in each nest lies a polite note.", "The paper of the notes is temple paper, from {place}."],
		"guard": "A white fox kit is sitting on the altar with her tail round her feet, exactly as if she had sent for you."},
	"embers": {"name": "Cinnabar", "han": "朱雀雏", "slot": "beast", "kind": "bird", "power": "bird", "kinds": ["rift", "vein"], "form": "vermilion chick",
		"story": "A chick the colour of a coal. It has been ash twice already, and was annoyed both times.",
		"past": "A charcoal burner raised its last self, and was warm every winter of his life.",
		"clues": ["The snow at {place} has a round hole in it that does not close.", "There is another hole like it at {place}, with a feather at the bottom."],
		"guard": "A nest of glowing coals, and in the coals an egg, and in the egg somebody knocking."},
}

const MYTH := {
	"cauldron": {"name": "The Unhurried Cauldron", "han": "不急鼎", "slot": "charm", "kind": "gourd", "power": "cauldron", "kinds": ["rift"], "spirit": "Granny Slow",
		"story": "It was old when the first furnace was lit. Nothing in it has ever burned, because it does not see what the hurry is.",
		"past": "The first medicine was made in it, for a headache.",
		"loves": "pills being refined", "taste": "alchemy",
		"clues": ["Every furnace in the lowlands went out on the same night. At {place} they were still warm in the morning.", "The ash at {place} was swept into one word: north.", "There is a door at {place} that was not there last year. It smells of soup."],
		"guard": "A kitchen, very clean. A cauldron as tall as a child, and a voice from inside it asking whether you have washed your hands.",
		"lines": [["Hm. You came. Sit. Not there, that is hot.", "I have not decided about you."], ["Your alchemist stirs like a person being chased.", "In my day we waited for herbs to be ready to tell us."], ["Eat something. You look like a fast.", "I like this mountain. The mornings here take their time."]]},
	"banner": {"name": "The Valley That Was Not There", "han": "无谷旗", "slot": "charm", "kind": "scale", "power": "banner", "kinds": ["rift"], "spirit": "The Quartermaster",
		"story": "A bare banner of undyed silk. While it flies, people looking for you remember something they had to do elsewhere.",
		"past": "A whole kingdom is said to be behind it. Nobody has gone to check, or remembers why not.",
		"loves": "quiet: no blood on our own ground for five days", "taste": "guard",
		"clues": ["Three maps show {place}. On the fourth and oldest there is only a neat hole.", "The mapmaker's last letter was sent from {place}, and is mostly about flags.", "You have walked past {place} four times today. This time you stopped."],
		"guard": "A drill ground in white fog. An officer without a face reads out a list of names, and stops at yours.",
		"lines": [["State your business. Shorter.", "This valley leaks. I counted eleven ways in."], ["Two of your lookouts were asleep. I have not reported it. Yet.", "You may stand at ease. I will not."], ["Nobody will find you here. That was an order, and I gave it to the road.", "Good ground. Good people. Do not tell them I said so."]]},
	"waterclock": {"name": "The Clock of Still Water", "han": "止水漏", "slot": "charm", "kind": "mirror", "power": "hours", "kinds": ["rift"], "spirit": "Little Later",
		"story": "A water clock whose drops fall upwards when nobody is looking. Around it the years come in, look about, and go away again.",
		"past": "It was set going when there was not yet anything to be late for.",
		"loves": "somebody of sixty or more living here", "taste": "calm",
		"clues": ["A woman at {place} turned forty again this spring, for the third time.", "The cocks at {place} crow at midnight, and the sun has begun to listen to them.", "At {place} a single drop of water hangs in the air, and has been hanging since your grandmother's time."],
		"guard": "A child sits by the clock, swinging their feet. They say you are early, and also that you are late, and that they have been looking forward to it.",
		"lines": [["You ask me that tomorrow, too.", "Were you always this short? Oh, no. Not yet."], ["I moved Tuesday a little. You will not miss it.", "The old ones here tell the best stories. They have so much of it, all in the wrong order."], ["I looked ahead. It is mostly fine. Do not look so worried.", "I will stay until later. I am always staying until later."]]},
	"seed": {"name": "Seed of the First Tree", "han": "元初种", "slot": "charm", "kind": "root", "power": "seed", "kinds": ["rift"], "spirit": "Mother Moss",
		"story": "It has not made up its mind to sprout. Everything near it is so hopeful that it grows instead.",
		"past": "The first bird was looking for somewhere to sit.",
		"loves": "herb gardens and rice terraces in the valley", "taste": "warm",
		"clues": ["The fence posts at {place} are in flower.", "At {place} a dead orchard came back overnight, and brought friends.", "All the roots under {place} point the same way: down, to one spot, like people round a stove."],
		"guard": "Green dark, and the sound of something very large breathing in its sleep. The seed is lying in its open palm.",
		"lines": [["Mm? Oh. A warm one. Come closer.", "You step on so many things, and never say sorry."], ["Somebody here talks to the beans. I like that one.", "Do not pull at people. They come up when they come up."], ["Nobody under my leaves dies of an arrow. I will not have it.", "Rest. I will hold the hill for a while."]]},
	"blankbook": {"name": "The Book with Nothing In It", "han": "无字天书", "slot": "charm", "kind": "brush", "power": "book", "kinds": ["rift"], "spirit": "Reader",
		"story": "Every page is white. People close it after an hour, get up, and suddenly understand their mothers.",
		"past": "It was finished before writing began, and has never been improved.",
		"loves": "insight: it wants the sect to know more each day", "taste": "insight",
		"clues": ["Every book in the library at {place} was found open at the page with the mistake.", "A monk at {place} has been smiling for eleven days and will only say, \"Oh, of course.\"", "At {place} there is a reading room with one chair. The lamp is lit. It has been waiting."],
		"guard": "The book lies open. As you lean in, it begins to read you, starting with the parts you skip.",
		"lines": [["Chapter one: somebody who thinks they are in chapter nine.", "Do go on. I was just getting to know your flaws."], ["Your people underline too much. But they read.", "You skipped something this morning. You know which thing."], ["I have been read by emperors. You ask better questions.", "I would like to know how this one ends. I will stay for that."]]},
}

const POWER := {
	"first": "The first blow in every fight lands five times as hard. Never drawn against someone its owner loves", "stagger": "Whoever it hits, and everyone beside them, loses their next blow",
	"gate": "Everyone within five tiles takes 40% less damage", "wind": "Attackers reach the valley with a quarter of their strength blown out of them",
	"song": "Every evening the inner demons of everyone at home grow quieter by 6", "nine": "Once a year it takes its wearer's death instead of them",
	"eel": "Gives back 40% of every blow. Tribulation strikes hurt 25% less", "shadow": "Parties with its wearer travel twice as fast, are never trapped, and have odds 15 better",
	"wake": "Thieves are seen at once, raiders never catch us unready, and everyone hits 12% harder in defence of the valley", "line": "Arts written here come out one tier higher",
	"cup": "Every morning it heals whoever is worst hurt, completely", "bone": "Nobody hides what they bring home, and nobody who leaves can take anything of ours",
	"dragon": "Strikes attackers with thunder, more often as it grows. Once grown, it waters the terraces", "fox": "Quiets its friend's inner demon. From five tails on, gives up a tail once a year to save its friend's life",
	"bird": "Everyone at home mends faster. Once grown, it lifts its friend back up the first time they fall in a raid",
	"cauldron": "No pill is ever spoiled here, and every batch gives two", "banner": "Raids come about half as often, and thieves cannot find the way in", "hours": "Everyone gathers Qi 30% faster, and nobody here grows any older",
	"seed": "Everything planted grows twice as fast, and nobody struck down in the valley dies of it", "book": "Everyone gains 1.5 insight a day, and sudden revelations come far more often",
}
## What a master smith may call the one piece they will be remembered for: [name, han, power].
const MADE := {
	"weapon": [["The Nail in the Sky", "天钉", "first"], ["Second Opinion", "再议", "stagger"], ["Doorkeeper's Patience", "门神", "gate"], ["Ask the North Wind", "问北风", "wind"], ["The Last Straight Line", "直线", "first"]],
	"armor": [["A Coat for Bad Weather", "风雨衣", "eel"], ["The Tenth Stitch", "十针", "nine"], ["Long Way Home", "归途", "shadow"], ["Grandmother's Opinion", "祖训", "eel"]],
}
const GROW := [6, 15, 26, 40]  ## days at its friend's side before each step

# --- the list ---

static func def(g: Dictionary, id: String) -> Dictionary:
	if LEGEND.has(id): return LEGEND[id]
	if MYTH.has(id): return MYTH[id]
	return g.treasures.list.get(id, {}).get("def", {})

static func entry(g: Dictionary, id: String) -> Dictionary:
	return g.treasures.list.get(id, {})

static func name_of(g: Dictionary, id: String) -> String:
	return def(g, id).get("name", "")

static func is_myth(id: String) -> bool:
	return MYTH.has(id)

static func bound(it: Dictionary) -> bool:
	return it.get("unique", "") != "" and it.slot == "beast"

## Sets the world out once. Uses numbers of its own, so nothing else in a new valley changes.
static func setup(g: Dictionary) -> void:
	var own := {"rng": hash(int(g.seed) * 31 + 77) & 0xffffffff}
	var list := {}
	g.treasures = {"list": list, "next": g.time + Rng.i(own, 6, 12) * Data.DAY, "ask": g.time + 30 * Data.DAY, "awake": [], "myths": 0, "union": 0}
	var ids: Array = LEGEND.keys()
	for i in range(ids.size() - 1, 0, -1):
		var j := Rng.i(own, 0, i)
		var t: String = ids[i]
		ids[i] = ids[j]
		ids[j] = t
	for id: String in LEGEND.keys() + MYTH.keys():
		list[id] = {"at": "unheard", "site": -1, "trail": [], "step": 0, "sect": "", "until": 0, "who": -1, "name": "", "log": [], "kills": 0, "used": -99999, "grown": 0.0}
	var gear: Array = ids.filter(func(id: String) -> bool: return LEGEND[id].slot != "beast")
	var strong: Array = g.sects.keys()
	strong.sort_custom(func(a: String, b: String) -> bool: return g.sects[a].power > g.sects[b].power)
	for i in 3:
		list[gear[i]].merge({"at": "sect", "sect": strong[i]}, true)
		note(g, gear[i], "Kept by the %s, in a hall nobody is shown" % Sects.ALL[strong[i]].name)
	list[gear[3]].at = "prize"

static func note(g: Dictionary, id: String, text: String) -> void:
	var log: Array = entry(g, id).log
	log.append([g.time, text])
	if log.size() > 14: log.remove_at(1)

static func with(g: Dictionary, at: String) -> Array:
	return g.treasures.list.keys().filter(func(id: String) -> bool: return g.treasures.list[id].at == at)

## The thing itself, ready to be put into someone's hands.
static func piece(g: Dictionary, id: String) -> Dictionary:
	var d := def(g, id)
	var e := entry(g, id)
	var it := {"id": g.next_id, "slot": d.slot, "kind": d.kind, "tier": grade_of(e) if d.slot == "beast" else 4, "grade": 3, "maker": d.get("maker", ""), "loan": false, "hidden": false,
		"name": d.name, "unique": id, "power": d.power, "myth": is_myth(id)}
	g.next_id += 1
	return it

static func grade_of(e: Dictionary) -> int:
	var n := 0
	for v: int in GROW: if e.grown >= v: n += 1
	return n

## Where one of ours is right now: {item, who, where}. {} when it is nowhere.
static func find(g: Dictionary, id: String) -> Dictionary:
	for it: Dictionary in g.vault: if it.get("unique", "") == id: return {"item": it, "who": {}, "where": "vault"}
	for d: Dictionary in Person.everyone(g):
		for it: Dictionary in d.gear.values(): if it.get("unique", "") == id: return {"item": it, "who": d, "where": "worn"}
		for it: Dictionary in d.bag: if it.get("unique", "") == id: return {"item": it, "who": d, "where": "bag"}
	for t: Dictionary in g.region.trips:
		for f: Array in t.finds: if f[1].get("unique", "") == id: return {"item": f[1], "who": Person.any(g, f[0]), "where": "road"}
	for e: Dictionary in g.enemies: if e.item.get("unique", "") == id: return {"item": e.item, "who": {}, "where": "raid"}
	for m: Dictionary in g.board: if m.item and m.item.get("unique", "") == id: return {"item": m.item, "who": {}, "where": "board"}
	return {}

static func remove(g: Dictionary, id: String) -> void:
	var f := find(g, id)
	if f.is_empty(): return
	match f.where:
		"vault": g.vault.erase(f.item)
		"worn", "bag": Items._drop(g, f.who, f.item)
		"road": for t: Dictionary in g.region.trips: t.finds = t.finds.filter(func(x: Array) -> bool: return x[1] != f.item)
		"raid": for e: Dictionary in g.enemies: if e.item == f.item: e.item = {}
		"board": for m: Dictionary in g.board: if m.item == f.item: m.item = {}

# --- powers ---

## Whether someone wears a thing with this power.
static func has(d: Dictionary, power: String) -> bool:
	for it: Dictionary in d.gear.values(): if it.get("power", "") == power: return true
	return false

## Whoever is at home, on their feet, and wears it. {} for nobody.
static func home(g: Dictionary, power: String) -> Dictionary:
	for d: Dictionary in g.disciples: if not d.downed and has(d, power): return d
	return {}

## Mythical powers work only while the spirit is content, with the person it chose. Settled once an hour.
static func on(g: Dictionary, id: String) -> bool:
	return g.treasures.awake.has(id)

static func beast_age(d: Dictionary, power: String) -> int:
	var b: Dictionary = d.gear.get("beast", {})
	return b.tier if b.get("power", "") == power else -1

## How many mythical treasures are on this mountain. Heaven counts them too.
static func weight(g: Dictionary) -> int:
	return with(g, "ours").filter(is_myth).size()

## Death comes for someone. True when something takes it instead of them.
static func saves(g: Dictionary, d: Dictionary) -> bool:
	for it: Dictionary in d.gear.values():
		var id: String = it.get("unique", "")
		if not id: continue
		var e := entry(g, id)
		if g.time - e.used < Admission.YEAR * Data.DAY: continue
		if it.power == "nine":
			e.used = g.time
			note(g, id, "Died in place of %s" % d.name)
			Sim.say(g, "%s should be dead. %s has one more tear in it." % [d.name, it.name], "good", d.id)
			return true
		if it.power == "fox" and it.tier >= 2:
			e.used = g.time
			note(g, id, "Gave up a tail for %s" % d.name)
			Sim.say(g, "%s should be dead. %s is one tail short, and will not discuss it." % [d.name, it.name], "good", d.id)
			return true
	return Four.saves(g, d)

static func power_text(it: Dictionary) -> String:
	return POWER.get(it.get("power", ""), "")

## "Snowless would not leave its sheath": an old friend among the attackers is let go.
static func spares(g: Dictionary, d: Dictionary, e: Dictionary) -> bool:
	if e.get("exile", -1) < 0 or not has(d, "first"): return false
	var x := Saga.find(g, e.exile)
	return not x.is_empty() and d.bonds.get(e.exile, x.person.bonds.get(d.id, 0.0)) >= 25

# --- changing hands ---

static func win(g: Dictionary, id: String, how: String) -> void:
	var e := entry(g, id)
	e.merge({"at": "ours", "sect": "", "trail": [], "step": 0, "site": -1, "since": g.time}, true)
	note(g, id, how)
	g.fame += 15 if is_myth(id) else 6
	if is_myth(id):
		g.treasures.myths = g.treasures.myths + 1
		e.spirit = {"trust": 35.0, "who": -1, "asked": 0, "spoke": -99999, "gift": -99999, "met": false}
		g.treasures.union = g.time + Rng.i(g, 9, 14) * Data.DAY

## A rival has it now.
static func goes(g: Dictionary, id: String, sect: String, how: String) -> void:
	remove(g, id)
	entry(g, id).merge({"at": "sect", "sect": sect, "who": -1}, true)
	note(g, id, how)

## Nobody has it. After a while people begin to talk again.
static func adrift(g: Dictionary, id: String, site: int, how: String) -> void:
	remove(g, id)
	entry(g, id).merge({"at": "lost", "site": site, "sect": "", "who": -1, "trail": [], "until": g.time + Rng.i(g, 10, 20) * Data.DAY}, true)
	note(g, id, how)

static func gone(g: Dictionary, id: String, how: String) -> void:
	remove(g, id)
	entry(g, id).merge({"at": "gone", "sect": "", "who": -1}, true)
	note(g, id, how)
	g.treasures.awake.erase(id)

## An attacker got out of the valley with something.
static func stolen(g: Dictionary, it: Dictionary, kind: String) -> void:
	var id: String = it.get("unique", "")
	if not id: return
	if kind in ["rival", "siege"] and g.raid_sect:
		goes(g, id, g.raid_sect, "Carried off by the %s" % Sects.ALL[g.raid_sect].name)
		Sim.say(g, "%s is in the hands of the %s." % [it.name, Sects.ALL[g.raid_sect].name], "bad")
	else:
		adrift(g, id, _place(g, def(g, id).get("kinds", ["ruin"])), "Stolen by a thief in the night")
		Sim.say(g, "%s is gone into the hills with a thief who does not know what it is." % it.name, "bad")

## Someone who carried one is no longer here. Returns true when the matter is settled and nobody else need inherit it.
static func parted(g: Dictionary, d: Dictionary, it: Dictionary, died: bool) -> bool:
	var id: String = it.get("unique", "")
	if not id: return false
	if d.has("fell_at"):
		adrift(g, id, d.fell_at, "Lost at %s with %s" % [Region.site(g, d.fell_at).name, d.name])
		return true
	if bound(it):
		_grieve(g, d, id, died)
		return true
	if died: return false
	var x := Saga.find(g, d.id)
	if x.is_empty() or it.loan: return false
	if x.sect: goes(g, id, x.sect, "Went over to the %s with %s" % [Sects.ALL[x.sect].name, d.name])
	else: adrift(g, id, _place(g, ["village", "shrine", "ruin"]), "Went out of the gate with %s" % d.name)
	Sim.say(g, "%s went with them." % it.name, "bad")
	return true

## A beast that has lost its friend goes to whoever they loved best, or back to the hills.
static func _grieve(g: Dictionary, d: Dictionary, id: String, died: bool) -> void:
	var next := {}
	for o: Dictionary in Person.everyone(g):
		if o.id != d.id and o.bonds.get(d.id, 0.0) >= 35 and (next.is_empty() or o.bonds[d.id] > next.bonds.get(d.id, 0.0)): next = o
	var n := name_of(g, id)
	var how := "Mourned %s" % d.name if died else "Watched %s go" % d.name
	if next:
		note(g, id, "%s, then chose %s" % [how, next.name])
		Items.receive(g, next, piece(g, id))
		Sim.say(g, "%s lay by the gate for three days. On the fourth it followed %s home." % [n, Lives.short(next)], "info", next.id)
	else:
		adrift(g, id, _place(g, def(g, id).kinds), "%s, then went back to the hills" % how)
		Sim.say(g, "%s lay by the gate for three days, and then was not there." % n, "bad")

static func _place(g: Dictionary, kinds: Array) -> int:
	var all: Array = g.region.sites.filter(func(s: Dictionary) -> bool: return s.kind in kinds)
	return Rng.pick(g, all).id if all else Rng.pick(g, g.region.sites.filter(func(s: Dictionary) -> bool: return s.kind != "seat")).id

## A smith's one great piece. {} when this is not the day.
static func forge(g: Dictionary, d: Dictionary, slot: String, tier: int) -> Dictionary:
	if tier < 3 or d.skills.craft < 14 or d.get("masterpiece", ""): return {}
	if not Rng.chance(g, 0.06 + (0.05 if d.path == "cauldron" else 0.0) + (0.08 if d.traits.has("makerhand") else 0.0) + (0.03 if g.smith.fine == 2 else 0.0)): return {}
	var taken: Array = g.treasures.list.keys().map(func(k: String) -> String: return name_of(g, k))
	var free: Array = MADE[slot].filter(func(m: Array) -> bool: return m[0] not in taken)
	if free.is_empty(): return {}
	var m: Array = Rng.pick(g, free)
	var id := "made%d" % g.next_id
	g.treasures.list[id] = {"at": "ours", "site": -1, "trail": [], "step": 0, "sect": "", "until": 0, "who": -1, "name": "", "log": [], "kills": 0, "used": -99999, "grown": 0.0, "since": g.time,
		"def": {"name": m[0], "han": m[1], "slot": slot, "kind": Rng.pick(g, {"first": ["sword"], "stagger": ["hammer"], "gate": ["spear"], "wind": ["fan"]}.get(m[2], ["robe", "mail", "cloak"])), "power": m[2], "kinds": ["ruin", "vein"], "maker": d.name,
			"story": "%s made it in one night, and could not say afterwards how. Nobody makes two." % d.name, "past": "", "clues": ["Somebody at {place} paid for a horse with a thing far too good for a horse.", "The horse dealer lost it at {place}, on a bet about the weather."], "guard": "It has been hung on a nail in an empty hut, in the only spot where the light falls."}}
	d.masterpiece = id
	note(g, id, "Made by %s, on this mountain" % d.name)
	g.fame += 10
	Mind.remember(g, d, "pride", "I made %s. I will never make another" % m[0], 10)
	Person.feel(g, d, "The work of a lifetime", 25, 20)
	g.fx.append({"kind": "rise", "pos": d.pos, "who": d.id, "el": "metal", "big": true})
	Sim.say(g, "The forge went quiet at midnight. %s came out at dawn with %s 传世, and sat down on the step, and cried." % [d.name, m[0]], "good", d.id)
	return piece(g, id)

## The contest gives away something real the first time we win, and again every third title.
static func prize(g: Dictionary) -> String:
	var held := with(g, "prize")
	if held: return held[0]
	if g.cup.titles % 3 != 1: return ""
	var free: Array = with(g, "unheard").filter(func(id: String) -> bool: return not is_myth(id) and def(g, id).slot != "beast")
	return Rng.pick(g, free) if free else ""

# --- rumours and trails ---

## The site a trail points to next, or -1.
static func next_stop(e: Dictionary) -> int:
	return e.trail[e.step] if e.at == "rumour" and e.step < e.trail.size() else -1

## The trail that leads through a place, or "".
static func here(g: Dictionary, site: int) -> String:
	for id: String in g.treasures.list: if g.treasures.list[id].at == "rumour" and next_stop(g.treasures.list[id]) == site: return id
	return ""

static func clue(g: Dictionary, id: String) -> String:
	var e := entry(g, id)
	var words: Array = def(g, id).clues
	return words[clampi(e.step, 0, words.size() - 1)].format({"place": Region.site(g, next_stop(e)).get("name", "somewhere")})

## People begin to talk about one.
static func rumour(g: Dictionary, id: String) -> void:
	var e := entry(g, id)
	var d := def(g, id)
	var last: int = e.site if e.site >= 0 else _place(g, d.kinds)
	var stops := []
	for i in d.clues.size() - 1:
		var free: Array = g.region.sites.filter(func(s: Dictionary) -> bool: return s.kind != "seat" and s.id != last and not stops.has(s.id) and here(g, s.id) == "")
		free.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.danger < b.danger)
		stops.append(Rng.pick(g, free.slice(0, 7)).id)
	stops.append(last)
	e.merge({"at": "rumour", "trail": stops, "step": 0, "site": last, "until": g.time + (60 if is_myth(id) else 34) * Data.DAY}, true)
	Region.site(g, stops[0]).known = true
	g.event = {"id": "relic", "tale": "rumour", "t": id}
	Sim.say(g, "A rumour of %s: %s" % [d.name, clue(g, id)], "good")

static func _rumours(g: Dictionary) -> void:
	for id: String in with(g, "rumour"):
		var e := entry(g, id)
		if g.time < e.until or g.region.trips.any(func(t: Dictionary) -> bool: return t.site == next_stop(e) and t.stage == "out"): continue
		if is_myth(id):
			e.merge({"at": "gone", "trail": []}, true)
			note(g, id, "Waited, and was not found, and closed the door behind it")
			Sim.say(g, "The trail of %s has gone cold. It will not come again in our lifetime." % name_of(g, id), "bad")
		elif def(g, id).slot == "beast":
			e.merge({"at": "unheard", "trail": []}, true)
			Sim.say(g, "Nobody has seen %s for weeks. The hills have closed over it." % name_of(g, id), "info")
		else:
			var who: String = Rng.pick(g, g.sects.keys())
			goes(g, id, who, "Found by the %s at %s" % [Sects.ALL[who].name, Region.site(g, e.site).name])
			Sim.say(g, "The %s followed the same rumour, and was quicker: %s is theirs." % [Sects.ALL[who].name, name_of(g, id)], "bad")
	for id: String in with(g, "lost"): if g.time >= entry(g, id).until and entry(g, id).site < 0: entry(g, id).site = _place(g, def(g, id).kinds)
	if g.event or g.time < g.treasures.next or g.goal < 9 or not Region.open(g) or with(g, "rumour").size() >= 2: return
	g.treasures.next = g.time + Rng.i(g, 12, 21) * Data.DAY
	# Once in a long life, and never more than twice, the talk is of something older.
	if g.endless and MYTH.keys().filter(func(id: String) -> bool: return entry(g, id).at != "unheard").size() < 2 and g.time > 90 * Data.DAY and with(g, "ours").size() >= 2 and Rng.chance(g, 0.3):
		rumour(g, Rng.pick(g, with(g, "unheard").filter(is_myth)))
		return
	var free: Array = with(g, "unheard").filter(func(id: String) -> bool: return not is_myth(id)) + with(g, "lost").filter(func(id: String) -> bool: return g.time >= entry(g, id).until)
	if free.is_empty(): return
	var id: String = Rng.pick(g, free)
	# We are not the only ones listening.
	if with(g, "ours").size() >= 2 and def(g, id).slot != "beast" and Rng.chance(g, 0.4):
		var who: String = Rng.pick(g, g.sects.keys())
		goes(g, id, who, "Brought home by the %s, who told nobody until it was hung" % Sects.ALL[who].name)
		Sim.say(g, "The %s has hung %s in its great hall, and invited everyone to look at it from a distance." % [Sects.ALL[who].name, name_of(g, id)], "info")
		return
	rumour(g, id)

## A party has reached a place on a trail. Returns false when there is nothing here for them.
static func arrive(g: Dictionary, t: Dictionary, s: Dictionary) -> bool:
	var id := here(g, s.id)
	if not id: return false
	var e := entry(g, id)
	if e.step < e.trail.size() - 1:
		e.step += 1
		e.until = maxi(e.until, g.time + 16 * Data.DAY)
		Region.site(g, next_stop(e)).known = true
		for d: Dictionary in t.party: d.insight = minf(100, d.insight + 4)
		if t.own: Sim.say(g, "A letter from %s, about %s. %s" % [Region.names(t.party), name_of(g, id), clue(g, id)], "good", t.party[0].id)
		else: g.event = {"id": "relic", "tale": "clue", "t": id, "trip": t.id}
		return true
	var ev := {"id": "relic", "tale": "guard", "t": id, "trip": t.id, "who": suited(g, id, t.party).id}
	if not t.own:
		g.event = ev
		return true
	# On their own they do what comes naturally, and it does not always go well.
	_take(g, ev, 0, true)
	return true

## Whom a thing would like best, out of these people.
static func suited(g: Dictionary, id: String, people: Array) -> Dictionary:
	return people.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if liking(g, id, a) >= liking(g, id, b) else b)

static func liking(g: Dictionary, id: String, d: Dictionary) -> float:
	var v: float = d.insight * 0.2 + d.stage * 3 + absi(hash(int(d.look) * 17 + hash(id))) % 30
	match def(g, id).get("taste", ""):
		"alchemy": v += d.skills.alchemy * 4 + (15 if d.path == "cauldron" else 0) + (10 if d.traits.has("diligent") else 0)
		"guard": v += d.skills.combat * 2 + (18 if d.focus == "guard" else 0) + d.loyal * 0.2
		"calm": v += (25 if d.traits.has("serene") else 0) + (12 if d.path == "heart" else 0) - d.demon * 0.4
		"warm": v += (25 if d.traits.has("warm") else 0) + Person.friends(d) * 6 + (10 if d.law == "greenwood" else 0) - d.kills * 0.3
		"insight": v += d.insight * 0.5 + (18 if d.traits.has("curious") else 0) + (14 if d.traits.has("prodigy") else 0)
		_: if def(g, id).slot == "beast": v += (20 if d.traits.has("warm") else 0) + (8 if not d.gear.has("beast") else 0) + d.mood * 0.2
	return v

static func _odds(g: Dictionary, e: Dictionary, way: int) -> int:
	var t := Region.trip(g, e.trip)
	var s := Region.site(g, t.site)
	var d := Person.any(g, e.who)
	var fight := Region.odds(g, t.party, s) - (18 if is_myth(e.t) else 8) - mini(12, with(g, "ours").size() * 2)
	var gentle: int = 24 + int(d.insight * 0.3 + d.mood * 0.2) + (15 if d.traits.has("warm") or d.traits.has("serene") else 0) + (10 if d.path == "heart" else 0) - (14 if is_myth(e.t) else 0)
	if way == 0: return clampi(gentle + 10 if def(g, e.t).slot == "beast" else fight, 8, 92)
	return clampi((gentle if def(g, e.t).slot != "beast" else fight - 10) + (12 if way == 1 else 0), 8, 92)

const TOLL := {"spirit": 8}

static func _take(g: Dictionary, e: Dictionary, way: int, quiet := false) -> void:
	var t := Region.trip(g, e.trip)
	var d := Person.any(g, e.who)
	var id: String = e.t
	var n := name_of(g, id)
	var s := Region.site(g, t.site)
	if Rng.chance(g, _odds(g, e, way) / 100.0):
		win(g, id, "Found by %s at %s" % [d.name, s.name])
		Mind.remember(g, d, "pride", "I found %s at %s" % [n, s.name], 10)
		Lives.loyalty(g, d, 4, "The road the master sent me on")
		if def(g, id).slot == "beast":
			note(g, id, "Chose %s" % d.name)
			Items.receive(g, d, piece(g, id))
			Sim.say(g, "%s has chosen %s, and climbed into their sleeve." % [n, d.name], "good", d.id)
		else:
			t.finds.append([d.id, piece(g, id)])
			Sim.say(g, "%s has %s. They are bringing it home." % [d.name, n], "good", d.id)
		return
	entry(g, id).until = maxi(entry(g, id).until, g.time + 14 * Data.DAY)
	entry(g, id).rest = g.time + 2 * Data.DAY
	for o: Dictionary in t.party: o.hp = maxf(4, o.hp * 0.55)
	if is_myth(id): d.demon = minf(95, d.demon + 15)
	Sim.say(g, "%s would not come. %s %s home bruised, and may try again." % [n, Region.names(t.party), "is limping" if t.party.size() == 1 else "are limping"], "bad" if not quiet else "info", d.id)

## The finder comes through the gate with it.
static func brought(g: Dictionary, d: Dictionary, it: Dictionary, own: bool) -> void:
	var first := Lives.short(d)
	if it.myth:
		g.vault.append(it)
		Sim.say(g, "%s set %s down on the long table, and everyone found a reason to stay near the door." % [first, it.name], "good", d.id)
	elif Items.better(d, it):
		Items.receive(g, d, it)
		Sim.say(g, "%s came through the gate with %s on them, and the whole yard went quiet." % [first, it.name], "good", d.id)
	elif own and d.loyal < 35 and home(g, "bone").is_empty():
		d.bag.append(it)
		it.hidden = true
		Sim.say(g, "%s came home with something wrapped in cloth, and changed the subject." % first, "info", d.id)
	else:
		Items._offer(g, it)
		Sim.say(g, "%s laid %s on the long table. Nobody has touched it yet." % [first, it.name], "good", d.id)

# --- days ---

static func hourly(g: Dictionary) -> void:
	rouse(g)
	g.treasures.rain = (2.0 if on(g, "seed") else 1.0) * (1.25 if Four.has(g, "dragon") else 1.0) * Wardens.gift(g, "grow") * (1.25 if g.disciples.any(func(d: Dictionary) -> bool: return beast_age(d, "dragon") >= 3) else 1.0)
	for d: Dictionary in g.disciples:
		var fox := beast_age(d, "fox")
		if fox >= 0: d.demon = maxf(0, d.demon - 0.08 * (fox + 1))
		var bird := beast_age(d, "bird")
		if bird >= 0: for o: Dictionary in g.disciples: o.hp = minf(Person.max_hp(o), o.hp + 0.25 * (bird + 1))
	if int(Brain.hour(g)) == 19 and home(g, "song"): for d: Dictionary in g.disciples: d.demon = maxf(0, d.demon - 6)

static func daily(g: Dictionary) -> void:
	_audit(g)
	if home(g, "cup"):
		var low: Dictionary = g.disciples.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if a.hp / Person.max_hp(a) <= b.hp / Person.max_hp(b) else b)
		if low.hp < Person.max_hp(low) * 0.9 or low.downed:
			low.hp = Person.max_hp(low)
			low.downed = false
	if home(g, "bone"):
		for d: Dictionary in g.disciples:
			for it: Dictionary in d.bag:
				if not it.hidden: continue
				it.hidden = false
				Sim.say(g, "%s looked into the mirror, and then unwrapped the cloth: %s." % [Lives.short(d), it.name], "info", d.id)
	for d: Dictionary in g.disciples: _grow(g, d)
	if on(g, "waterclock"):
		for d: Dictionary in Person.everyone(g): d.born += Data.DAY
		g.me.born += Data.DAY
	if on(g, "blankbook"): for d: Dictionary in g.disciples: d.insight = minf(100, d.insight + 1.5)
	if weight(g): for id: String in g.sects: if not g.sects[id].ally: g.sects[id].rel = maxf(-100, g.sects[id].rel - 0.3 * weight(g))
	_rumours(g)
	if Saga._busy(g): return
	for id: String in with(g, "ours"): if is_myth(id) and _spirit(g, id): return
	if g.raid_warned: return
	if weight(g) and g.treasures.union and g.time >= g.treasures.union:
		g.treasures.union = g.time + 40 * Data.DAY
		var ours: Array = with(g, "ours").filter(is_myth)
		g.event = {"id": "relic", "tale": "union", "t": Rng.pick(g, ours), "sect": g.sects.keys().reduce(func(a: String, b: String) -> String: return a if g.sects[a].rel <= g.sects[b].rel else b)}
		return
	if g.time >= g.treasures.ask: _covet(g)

## Keeps the books honest: who carries what, since when, and what they did with it.
static func _audit(g: Dictionary) -> void:
	for id: String in g.treasures.list:
		var e: Dictionary = g.treasures.list[id]
		if e.at != "ours": continue
		var f := find(g, id)
		if f.is_empty():
			adrift(g, id, _place(g, def(g, id).get("kinds", ["ruin"])), "Nobody can say when it was last seen")
			continue
		if f.where == "worn" and f.who.id != e.who:
			e.who = f.who.id
			e.name = f.who.name
			note(g, id, "Carried by %s" % f.who.name)
		for n: int in [10, 30, 60]: if e.kills >= n and not e.get("deed%d" % n, false):
			e["deed%d" % n] = true
			note(g, id, "%d attackers beaten with it" % n)

static func slew(g: Dictionary, d: Dictionary) -> void:
	for it: Dictionary in d.gear.values(): if it.get("unique", ""): entry(g, it.unique).kills += 1

## Legendary beasts grow at the side of the one they chose, faster beside someone who climbs.
static func _grow(g: Dictionary, d: Dictionary) -> void:
	var b: Dictionary = d.gear.get("beast", {})
	if not b.get("unique", ""): return
	var e := entry(g, b.unique)
	e.grown += 1.0 + d.stage * 0.08
	if grade_of(e) <= b.tier: return
	b.tier = grade_of(e)
	Arts.tally(g, d)
	note(g, b.unique, {1: "Outgrew its first bed", 2: "Half grown", 3: "Grown", 4: "Reached its full glory"}[b.tier] + ", beside %s" % d.name)
	g.fx.append({"kind": "rise", "pos": d.pos, "who": d.id, "el": "fire" if b.kind == "bird" else "water", "big": b.tier == 4})
	Mind.remember(g, d, "beast", "%s grew up while I was not looking" % b.name, 6)
	Sim.say(g, "%s is %s now." % [b.name, stage_text(b)], "good", d.id)

static func stage_text(b: Dictionary) -> String:
	if b.power == "fox": return "a fox of %s tails" % ["one", "three", "five", "seven", "nine"][b.tier]
	return ["a hatchling", "a young one", "half grown", "grown", "in its full glory"][b.tier]

# --- the spirit inside ---

static func _pleased(g: Dictionary, id: String) -> bool:
	match id:
		"cauldron": return g.pills.values().reduce(func(a: int, b: int) -> int: return a + b, 0) >= 4
		"banner": return g.time - g.treasures.get("blood", -99999) > 5 * Data.DAY
		"waterclock": return Person.everyone(g).any(func(d: Dictionary) -> bool: return Lives.age(g, d) >= 60) or Heir.age(g) >= 60
		"seed": return g.rooms.filter(func(r: Dictionary) -> bool: return r.done and r.type in ["field", "garden"]).size() >= 4
		"blankbook": return Person.everyone(g).any(func(d: Dictionary) -> bool: return d.insight >= 60)
	return false

## Returns true when it has opened a conversation.
static func _spirit(g: Dictionary, id: String) -> bool:
	var sp: Dictionary = entry(g, id).spirit
	var f := find(g, id)
	if f.is_empty() or f.where == "road": return false
	var was := Person.any(g, sp.who)
	if sp.who >= 0 and was.is_empty():
		sp.trust = maxf(8, sp.trust - 15)
		note(g, id, "Lost the one it had chosen")
		sp.who = -1
	if sp.who < 0:
		var pool: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return Lives.age(g, d) >= 14)
		if pool.is_empty(): return false
		sp.who = suited(g, id, pool).id
		note(g, id, "%s chose %s" % [MYTH[id].spirit, Person.any(g, sp.who).name])
		g.event = {"id": "relic", "tale": "wake", "t": id, "who": sp.who}
		return true
	var held: bool = f.where == "worn" and f.who.id == sp.who
	sp.trust = clampf(sp.trust + ((0.6 if was.mood >= 45 else -0.6) + (0.7 if _pleased(g, id) else -0.2) if held else -1.6), 0, 100)
	if sp.trust > 12 or sp.get("tired", 0) > g.time: return false
	sp.tired = g.time + 12 * Data.DAY
	var others: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return d.id != sp.who and Lives.age(g, d) >= 14)
	if sp.asked >= 2 or others.is_empty():
		gone(g, id, "Left the mountain, and took its silence with it")
		Sim.say(g, "%s has gone. The place where %s stood is a little lighter than the rest of the room." % [MYTH[id].spirit, name_of(g, id)], "bad")
		return false
	# It walks out on whoever has disappointed it.
	sp.asked += 1
	var next := suited(g, id, others)
	Sim.say(g, "%s would not stay with %s. In the morning it was lying beside %s." % [name_of(g, id), Lives.short(was), Lives.short(next)], "bad", next.id)
	note(g, id, "Left %s for %s" % [was.name, next.name])
	Person.feel(g, was, "Found unworthy", -20, 8)
	was.demon = minf(95, was.demon + 15)
	sp.who = next.id
	sp.trust = 32.0
	hand(g, id, next)
	return false

static func hand(g: Dictionary, id: String, d: Dictionary) -> void:
	var f := find(g, id)
	if f.is_empty(): return
	remove(g, id)
	f.item.loan = false
	f.item.hidden = false
	Items.wear(g, d, f.item)
	rouse(g)

static func rouse(g: Dictionary) -> void:
	g.treasures.awake = with(g, "ours").filter(func(id: String) -> bool:
		if not is_myth(id): return false
		var sp: Dictionary = entry(g, id).spirit
		var d := Person.find(g, sp.who)
		return not d.is_empty() and sp.trust >= 30 and d.gear.values().any(func(it: Dictionary) -> bool: return it.get("unique", "") == id))

static func can_speak(g: Dictionary, id: String) -> bool:
	return g.time - entry(g, id).spirit.spoke >= Data.DAY

static func speak(g: Dictionary, id: String) -> String:
	if not can_speak(g, id): return ""
	var sp: Dictionary = entry(g, id).spirit
	sp.spoke = g.time
	sp.trust = minf(100, sp.trust + 3)
	return Rng.pick(g, MYTH[id].lines[0 if sp.trust < 35 else (1 if sp.trust < 70 else 2)])

const GIFT := {"spirit": 8, "herbs": 6}

static func offer_problem(g: Dictionary, id: String) -> String:
	if g.time - entry(g, id).spirit.gift < 3 * Data.DAY: return "It has not finished with the last offering"
	return "" if Sim.can_afford(g, GIFT) else "Needs %s" % Sim.cost_text(GIFT)

static func offer(g: Dictionary, id: String) -> bool:
	if offer_problem(g, id): return false
	Sim.pay(g, GIFT)
	entry(g, id).spirit.gift = g.time
	entry(g, id).spirit.trust = minf(100, entry(g, id).spirit.trust + 9)
	return true

static func trust_text(v: float) -> String:
	return "devoted" if v >= 80 else ("at home here" if v >= 55 else ("willing" if v >= 30 else ("asleep, and not from tiredness" if v > 12 else "looking at the door")))

# --- rivals ---

## A sect that wants what we have sends somebody to say so.
static func _covet(g: Dictionary) -> void:
	g.treasures.ask = g.time + (Rng.i(g, 22, 34) - (10 if Court.hung(g) else 0)) * Data.DAY
	var ours: Array = with(g, "ours").filter(func(id: String) -> bool: return def(g, id).slot != "beast" and not is_myth(id) and find(g, id).get("where", "") in ["vault", "worn"] and (find(g, id).who.is_empty() or g.disciples.has(find(g, id).who)))
	var keen: Array = g.sects.keys().filter(func(s: String) -> bool: return not g.sects[s].ally and g.sects[s].rel < 40 and with(g, "sect").all(func(id: String) -> bool: return entry(g, id).sect != s))
	if ours.is_empty() or keen.is_empty() or g.disciples.is_empty(): return
	g.event = {"id": "relic", "tale": "covet", "t": Rng.pick(g, ours), "sect": Rng.pick(g, keen), "who": Steward._fit(g)[0].id if Steward._fit(g) else g.disciples[0].id}

const ASK := 150

static func buy_problem(g: Dictionary, id: String) -> String:
	var st: Dictionary = g.sects[entry(g, id).sect]
	if st.rel < 40: return "Needs relations of 40"
	return "" if g.stock.spirit >= ASK else "Needs %d spirit stones" % ASK

static func buy(g: Dictionary, id: String) -> bool:
	if buy_problem(g, id): return false
	var sect: String = entry(g, id).sect
	Market.spend(g, "Treasures", ASK)
	g.sects[sect].wealth = minf(150, g.sects[sect].wealth + 40)
	win(g, id, "Bought from the %s for %d spirit stones" % [Sects.ALL[sect].name, ASK])
	g.vault.append(piece(g, id))
	Sim.say(g, "%s came up the steps in a plain box, with a receipt." % name_of(g, id), "good")
	return true

static func dare_problem(g: Dictionary, id: String) -> String:
	if g.time - g.treasures.get("dared", -99999) < 12 * Data.DAY: return "Nobody will take another wager from us for %d days" % ceili((12 * Data.DAY - g.time + g.treasures.dared) / float(Data.DAY))
	if g.enemies or g.trib or g.bout or g.event: return "Not now"
	return "" if Steward.champion(g) else "Nobody is fit to fight"

static func dare_odds(g: Dictionary, id: String) -> int:
	return clampi(roundi(48 + (Person.might(Steward.champion(g)) - 8 - g.sects[entry(g, id).sect].power * 0.36) * 1.3) + Elements.odds([Steward.champion(g)], Sects.ALL[entry(g, id).sect].el, 12), 6, 88)

## Our best against theirs, with the treasure on the table between them.
static func dare(g: Dictionary, id: String) -> bool:
	if dare_problem(g, id): return false
	var sect: String = entry(g, id).sect
	var d := Steward.champion(g)
	var won := Rng.chance(g, dare_odds(g, id) / 100.0)
	g.treasures.dared = g.time
	d.hp = maxf(4, d.hp * (0.6 if won else 0.2))
	Sects.change(g, sect, -16 if won else -4, "We %s %s" % ["won" if won else "played for", name_of(g, id)])
	if won:
		win(g, id, "Won from the %s by %s, blade to blade" % [Sects.ALL[sect].name, d.name])
		g.vault.append(piece(g, id))
		Mind.remember(g, d, "pride", "I won %s with my own hands" % name_of(g, id), 10)
		Sim.say(g, "%s beat the best of the %s. %s is ours." % [d.name, Sects.ALL[sect].name, name_of(g, id)], "good", d.id)
	else:
		Market.spend(g, "Treasures", mini(int(g.stock.spirit), 15))
		Person.feel(g, d, "Lost a wager for the whole sect", -12, 5)
		Sim.say(g, "%s lost to the best of the %s, and the stake with it." % [d.name, Sects.ALL[sect].name], "bad", d.id)
	return won

## The fighter who carries their sect's treasure into a raid.
static func arm(g: Dictionary) -> void:
	Hunt.arm(g)
	if g.time < [60, 40, 30][g.hard] * Data.DAY: return
	var theirs: Array = with(g, "sect").filter(func(id: String) -> bool: return entry(g, id).sect == g.raid_sect and def(g, id).slot != "beast")
	var free: Array = g.enemies.filter(func(e: Dictionary) -> bool: return e.get("exile", -1) < 0)
	if theirs.is_empty() or free.size() < 2 or not Rng.chance(g, 0.6): return
	var id: String = Rng.pick(g, theirs)
	var e: Dictionary = free[0]
	e.merge({"relic": id, "power": def(g, id).power, "aim": "people", "hp": e.hp * 1.5, "atk": e.atk * 1.2}, true)
	e.max_hp = e.hp
	Sim.say(g, "One of them carries %s. Bring them down, and it is ours." % name_of(g, id), "bad")

static func fell(g: Dictionary, e: Dictionary, by: Dictionary) -> void:
	Hunt.fell(g, e, by)
	Beyond.fell(g, e, by)
	var id: String = e.get("relic", "")
	if not id or entry(g, id).at != "sect": return
	win(g, id, "Taken from the %s in our own valley%s" % [Sects.ALL[entry(g, id).sect].name, ", by %s" % by.name if by else ""])
	g.vault.append(piece(g, id))
	Sim.say(g, "%s lies in the grass, and nobody is left to pick it up but us." % name_of(g, id), "good")

## Whoever wins a war between two others takes what the loser was proudest of.
static func spoils(g: Dictionary, low: String, top: String) -> void:
	for id: String in with(g, "sect"):
		if entry(g, id).sect != low: continue
		if top == "us":
			win(g, id, "Taken from the %s when we ended it" % Sects.ALL[low].name)
			g.vault.append(piece(g, id))
			Sim.say(g, "%s is ours now." % name_of(g, id), "good")
		elif top:
			goes(g, id, top, "Taken from the %s when their war was lost" % Sects.ALL[low].name)
			Sim.say(g, "The %s carried %s home over the snow." % [Sects.ALL[top].name, name_of(g, id)], "info")
		else: adrift(g, id, _place(g, ["ruin", "shrine"]), "Lost when the %s fell" % Sects.ALL[low].name)

# --- what the player is asked ---

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	var d := def(g, e.t)
	var n: String = d.name
	var who := Person.any(g, e.get("who", -1))
	var w := Lives.short(who) if who else "someone"
	match e.tale:
		"rumour": return {"title": "A rumour of something old" if is_myth(e.t) else "A rumour worth following", "text": "%s\n\nThey say it is %s %s. %s" % [clue(g, e.t), n, d.han, d.story],
			"options": [["Mark it on the map", "Send a party to %s. The trail has %d stops, and stays warm for %d days" % [Region.site(g, next_stop(entry(g, e.t))).name, d.clues.size(), ceili((entry(g, e.t).until - g.time) / float(Data.DAY))], true]]}
		"clue": return {"title": "The trail goes on", "text": "%s\n\nThe trail of %s leads there next." % [clue(g, e.t), n], "options": [["Mark it on the map", "The party comes home, 4 insight each. Next stop: %s" % Region.site(g, next_stop(entry(g, e.t))).name, true]]}
		"guard":
			var lose := "Otherwise everyone is badly bruised, and may come back in two days"
			var ways := ["%s goes in alone, and is polite about it", "Burn an offering first, and then ask"]
			if d.slot == "beast": return {"title": n, "text": d.guard, "options": [["Let %s sit down and hold out a hand" % w, "%d%%: it chooses %s, for life. %s" % [_odds(g, e, 0), w, lose], true], ["Bring something to eat, and be patient", "Lose %s. %d%%: it chooses %s. %s" % [Sim.cost_text(TOLL), _odds(g, e, 1), w, lose], Sim.can_afford(g, TOLL)], ["Leave it in peace", "It is not seen again for a while. Everyone here gains 8 insight", true]]}
			return {"title": n, "text": d.guard, "options": [["Go in together" if not is_myth(e.t) else "Go in together, and do not look away", "%d%%: %s is ours. %s" % [_odds(g, e, 0), n, lose], true], [ways[1], "Lose %s. %d%%: %s comes with %s. %s" % [Sim.cost_text(TOLL), _odds(g, e, 1), n, w, lose], Sim.can_afford(g, TOLL)],
				["Leave it where it lies", "The trail closes. Everyone here gains 8 insight", true]]}
		"wake": return {"title": MYTH[e.t].spirit, "text": "The thing on the long table clears its throat.\n\n“%s %s”\n\n%s, the spirit of %s, has looked at everybody, and will work with %s. Not with anyone else." % [d.lines[0][0], d.lines[0][1], d.spirit, n, who.get("name", "no one")],
			"options": [["Give it to %s" % w, "%s. The spirit loves %s. But heaven notices: strikes are 12%% harder, raids a little larger, and the other sects cool towards us" % [POWER[d.power], d.loves], true], ["Not yet. It can wait in the stores", "The power sleeps. Its trust falls every day until %s has it" % w, true], ["This is too much for us. Let it go", "It leaves the world. Every sect's relations +12", true]]}
		"covet":
			var s: String = Sects.ALL[e.sect].name
			return {"title": "They have heard about %s" % n, "text": "An elder of the %s sits down without being asked. %s, they explain, was always meant to hang in their hall. They have a document. The ink on the document is still a little damp." % [s, n],
				"options": [["Refuse, and see them to the gate", "Relations with the %s -10. They may come for it with swords" % s, true], ["Let %s fight for it, once and for all" % w, "%d%%: they never ask again, relations +8, everyone's mood +8. Otherwise they take it, and %s is badly hurt" % [_duel(g, e), w], true], ["Give it to them", "%s goes to the %s. Relations +40" % [n, s], true]]}
		"union":
			var s: String = Sects.ALL[e.sect].name
			return {"title": "Five banners on the pass", "text": "They have never agreed on anything before. They agree on this: %s is too much for one mountain. The %s speaks for all of them, and does not take the tea." % [n, s],
				"options": [["It stays. Tell them so", "Relations with everyone but allies -12. The %s lays siege within three days" % s, true], ["Swear to use it for everyone, and pay for the feast", "Lose 30 spirit stones. Relations with everyone +6, and quiet for a season", g.stock.spirit >= 30], ["Hand it over", "%s goes to the %s. Relations with everyone +15" % [n, s], true]]}
	return {"title": n, "text": "", "options": [["Continue", "", true]]}

static func _duel(g: Dictionary, e: Dictionary) -> int:
	return clampi(roundi(52 + (Person.might(Person.any(g, e.who)) - g.sects[e.sect].power * 0.33) * 1.4) + Elements.odds([Person.any(g, e.who)], Sects.ALL[e.sect].el, 12), 8, 90) if Person.any(g, e.who) else 8

static func choose(g: Dictionary, i: int) -> void:
	var v := view(g)
	if i < 0 or i >= v.options.size() or not v.options[i][2]: return
	var e: Dictionary = g.event
	g.event = {}
	var n := name_of(g, e.t)
	match [e.tale, i]:
		["guard", 0], ["guard", 1]:
			if Region.trip(g, e.trip).is_empty(): return
			if i == 1: Sim.pay(g, TOLL)
			_take(g, e, i)
		["guard", 2]:
			for d: Dictionary in Region.trip(g, e.trip).get("party", []): d.insight = minf(100, d.insight + 8)
			if is_myth(e.t): gone(g, e.t, "Was found, and left alone")
			else:
				entry(g, e.t).merge({"at": "lost", "trail": [], "until": g.time + 25 * Data.DAY}, true)
				note(g, e.t, "Was found, and left alone")
		["wake", 0]:
			entry(g, e.t).spirit.met = true
			hand(g, e.t, Person.any(g, e.who))
			Sim.say(g, "%s is awake, and %s is not sure they have ever been looked at properly before." % [n, Lives.short(Person.any(g, e.who))], "good", e.who)
		["wake", 1]:
			var f := find(g, e.t)
			if f and f.where in ["worn", "bag"]:
				remove(g, e.t)
				g.vault.append(f.item)
		["wake", 2]:
			gone(g, e.t, "Was offered a home, and thanked, and let go")
			for s: String in g.sects: Sects.change(g, s, 12, "We let %s go" % n)
		["covet", 0]:
			Sects.change(g, e.sect, -10, "We kept %s" % n)
			if Rng.chance(g, 0.45) and not g.raid_warned and g.enemies.is_empty():
				g.raid_kind = "rival"
				g.raid_sect = e.sect
				g.next_raid = mini(g.next_raid, g.time + int(2.5 * Data.DAY))
				g.treasures.grab = g.next_raid
		["covet", 1]:
			var d := Person.any(g, e.who)
			if Rng.chance(g, _duel(g, e) / 100.0):
				d.hp = maxf(4, d.hp * 0.6)
				Sects.change(g, e.sect, 8, "Beaten fairly, over %s" % n)
				for o: Dictionary in g.disciples: Person.feel(g, o, "We kept what is ours", 8, 4)
				note(g, e.t, "Defended by %s against the %s" % [d.name, Sects.ALL[e.sect].name])
				Sim.say(g, "%s stays. %s made sure of that." % [n, d.name], "good", d.id)
			else:
				d.hp = maxf(3, d.hp * 0.25)
				goes(g, e.t, e.sect, "Lost to the %s in a duel" % Sects.ALL[e.sect].name)
				Sim.say(g, "%s lost, and %s went down the steps wrapped in somebody else's banner." % [d.name, n], "bad", d.id)
		["covet", 2]:
			goes(g, e.t, e.sect, "Given to the %s by the master of %s" % [Sects.ALL[e.sect].name, g.sect])
			Sects.change(g, e.sect, 40, "We gave them %s" % n)
		["union", 0]:
			for s: String in g.sects: if not g.sects[s].ally: Sects.change(g, s, -12, "We kept %s" % n)
			g.raid_kind = "siege"
			g.raid_sect = e.sect
			g.next_raid = g.time + int(2.6 * Data.DAY)
			g.raid_warned = false
			g.treasures.grab = g.next_raid
		["union", 1]:
			Market.spend(g, "Treasures", 30)
			for s: String in g.sects: Sects.change(g, s, 6, "The oath over %s" % n)
		["union", 2]:
			goes(g, e.t, e.sect, "Handed over to the five sects, and kept by the %s" % Sects.ALL[e.sect].name)
			for s: String in g.sects: Sects.change(g, s, 15, "We gave up %s" % n)
