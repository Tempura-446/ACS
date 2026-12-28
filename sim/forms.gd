class_name Forms
## The book of battle formations 阵谱. Seventeen of them in five tiers, from three schools: what armies used 兵家, what Daoists walked and
## drew 道门, and what only cultivators can hold 仙门. No game holds them all. A manual has to be found, bought, asked for or worked out,
## and then somebody has to understand it, before anyone can stand in it.
##
## way: a point breaks wings, wings close around a shell, a shell turns a point. A wheel has no weak side, and beats nobody.
## hit, take: what it does to blows given and received. need: how many it takes. squad: how many it can hold.
## Its own strength, for both sides: reach (longer blows), miss (blows that find nobody), share (the linked carry part of a wound),
## gather (how fast light gathers), mend (health for each step), daze (whoever stands inside strikes less often), evens (no weak element),
## wild (what it costs the heart).
## strike: [how much of everyone's blow, at how many, what it is called].

const LIST := {
	"tortoise": {"name": "Tortoise Formation", "han": "玄武阵", "tier": 0, "school": "army", "way": "shell", "need": 3, "squad": 12, "hit": 0.94, "take": 0.78,
		"text": "Shields to the front. Takes far less, gives a little less.", "from": "Old books call it the round formation: everyone faces outwards, and nobody has a back.", "strike": [0.3, 1, "Shell of the tortoise"]},
	"sword": {"name": "Sword Formation", "han": "剑阵", "tier": 1, "school": "army", "way": "point", "need": 3, "squad": 12, "hit": 1.2, "take": 1.08,
		"text": "One edge. Hits hard, and leaves its sides open.", "from": "Sun Bin's awl: a sharp tip, a thick root, made to cut a line in two.", "strike": [0.75, 1, "Ten thousand swords"]},
	"crane": {"name": "Crane Wing Formation", "han": "鹤翼阵", "tier": 1, "school": "army", "way": "wing", "need": 3, "squad": 12, "hit": 1.09, "take": 0.93,
		"text": "Two wings close around the enemy. A little of everything.", "from": "The middle gives way, and the wings do not.", "strike": [0.3, 3, "Beat of the wings"]},
	"snake": {"name": "Long Snake Formation", "han": "一字长蛇阵", "tier": 1, "school": "army", "way": "wing", "need": 5, "squad": 12, "hit": 1.03, "take": 0.96, "share": 0.3,
		"text": "One long line. Whoever is struck, the two beside them carry a third of it.", "from": "Sunzi's snake of Mount Chang: strike the head and the tail comes, strike the tail and the head comes.", "strike": [0.42, 2, "Head and tail together"]},
	"geese": {"name": "Wild Geese Formation", "han": "雁行阵", "tier": 1, "school": "army", "way": "point", "need": 4, "squad": 12, "hit": 1.1, "take": 1.02, "reach": 1.4,
		"text": "Nobody stands in another's line of flight. Blows carry further.", "from": "Sun Bin gave it to the archers.", "strike": [0.34, 3, "The flock turns"]},
	"three": {"name": "Three Powers Formation", "han": "三才阵", "tier": 1, "school": "dao", "way": "wheel", "need": 3, "squad": 3, "hit": 1.06, "take": 0.94, "gather": 1.4,
		"text": "Three people, no more. Light gathers much faster.", "from": "Heaven, earth, and the one who stands between them.", "strike": [0.4, 1, "Heaven, earth and man"]},
	"duck": {"name": "Mandarin Duck Formation", "han": "鸳鸯阵", "tier": 2, "school": "army", "way": "shell", "need": 6, "squad": 12, "hit": 1.05, "take": 0.79, "reach": 0.8,
		"text": "Two files: shields in front, spears behind them. Hard to hurt, and it reaches far.", "from": "General Qi drew it up against pirates: one leader, two of everything, and nobody walks home without their pair.", "strike": [0.38, 2, "The pair does not part"]},
	"maze": {"name": "Dark Banners Formation", "han": "玄襄阵", "tier": 2, "school": "army", "way": "wing", "need": 6, "squad": 12, "hit": 1.07, "take": 0.97, "miss": 0.15,
		"text": "Wide gaps, many banners. One blow in seven finds nobody.", "from": "Sun Bin's own trick: many flags, loud drums, and an enemy who counts twice and is wrong twice.", "strike": [0.4, 2, "Which one was real"]},
	"two": {"name": "Two Forms Formation", "han": "两仪阵", "tier": 2, "school": "dao", "way": "wheel", "need": 4, "squad": 12, "hit": 1.08, "take": 0.91, "mend": 0.0006,
		"text": "Yin turns into yang and back again. Everyone in it slowly recovers.", "from": "One circle, and two eyes in it that never meet and never part.", "strike": [0.42, 2, "Yin and yang change places"]},
	"five": {"name": "Five Elements Formation", "han": "五行阵", "tier": 2, "school": "dao", "way": "wheel", "need": 3, "squad": 12, "hit": 1.07, "take": 0.92, "evens": 1.0,
		"text": "Needs three elements among the fighters. Each covers what another lacks: no element beats us.", "from": "Wood, fire, earth, metal, water. Each feeds one neighbour and holds down another.", "strike": [0.36, 2, "Wheel of the five"]},
	"four": {"name": "Four Symbols Formation", "han": "四象阵", "tier": 2, "school": "dao", "way": "shell", "need": 8, "squad": 12, "hit": 1.05, "take": 0.8, "gather": 1.2,
		"text": "Dragon, tiger, bird and tortoise, each with a side to keep. Firm all round.", "from": "The four that hold up the sky, one at every side of the camp.", "strike": [0.36, 3, "Four beasts, one voice"]},
	"eight": {"name": "Eight Gates Formation", "han": "八阵图", "tier": 3, "school": "army", "way": "shell", "need": 9, "squad": 9, "hit": 1.08, "take": 0.75, "daze": 3.4,
		"text": "Eight gates around one middle. Whoever comes close loses their way, and strikes a third less often.", "from": "Zhuge Liang laid it out in stones by the river. The stones are gone, and people still get lost there.", "strike": [0.4, 3, "The gate of death opens"]},
	"dipper": {"name": "Seven Stars Formation", "han": "北斗七星阵", "tier": 3, "school": "dao", "way": "point", "need": 7, "squad": 7, "hit": 1.22, "take": 1.0, "gather": 1.5, "share": 0.25,
		"text": "Seven people, seven stars. The linked carry a quarter of every wound, and light gathers half again as fast.", "from": "Priests walk these seven stars on the altar floor. The strongest stands at Tianquan, where the bowl meets the handle.", "strike": [0.7, 2, "The Dipper turns its handle"]},
	"blood": {"name": "Blood Fiend Formation", "han": "血煞阵", "tier": 3, "school": "xian", "way": "point", "need": 5, "squad": 10, "hit": 1.32, "take": 1.08, "mend": 0.0009, "wild": 0.012,
		"text": "Three claws around one heart. It hits terribly hard and feeds on what is spilled, and it wakes the inner demons of everyone in it.", "from": "Nobody signs a manual like this one.", "strike": [0.85, 2, "The claws close"]},
	"nine": {"name": "Nine Palaces Formation", "han": "九宫八卦阵", "tier": 4, "school": "dao", "way": "wheel", "need": 9, "squad": 9, "hit": 1.17, "take": 0.83, "miss": 0.12, "evens": 1.0,
		"text": "Every palace leads to every other. No element beats us, and one blow in eight finds nobody.", "from": "The square a tortoise carried out of the river Luo. Count it any way you like, it comes to fifteen.", "strike": [0.5, 4, "Nine palaces change"]},
	"stars": {"name": "Lunar Mansions Formation", "han": "二十八宿阵", "tier": 4, "school": "xian", "way": "shell", "need": 14, "squad": 28, "hit": 1.12, "take": 0.74, "gather": 1.3, "share": 0.2,
		"text": "A whole sky of people, up to twenty-eight in one ring. The linked carry a fifth of every wound.", "from": "Twenty-eight lodgings of the moon, seven to each side of heaven.", "strike": [0.32, 6, "The whole sky moves"]},
	"gates": {"name": "Four Final Swords", "han": "四绝剑阵", "tier": 4, "school": "xian", "way": "point", "need": 8, "squad": 12, "hit": 1.34, "take": 0.99, "reach": 1.0,
		"text": "Four gates, and a sword hangs in each. Blows carry further, and four fall at once.", "from": "It was drawn once, in a war among immortals. There is no account of anyone who walked in.", "strike": [0.6, 4, "Four swords fall"]},
}
const SCHOOL := {"army": ["Of the armies", "兵家"], "dao": ["Of the Dao", "道门"], "xian": ["Of the immortals", "仙门"]}
const WAY := {"shell": "Shell", "point": "Point", "wing": "Wings", "wheel": "Wheel"}
const BEATS := {"shell": "point", "point": "wing", "wing": "shell"}
const ALWAYS := ["tortoise", "sword", "crane"]  ## in every world, so that each kind has its answer
const HOLDS := [1, 4, 3, 2, 1]  ## how many of each tier one world holds
const STUDY := [0.0, 40.0, 90.0, 170.0, 280.0]  ## the work it takes to understand a manual
const MASTER := 3  ## from this tier on, only a formation master can read it
const PRICE := [0, 14, 34, 80, 150]
## Where manuals turn up. `odds` are for the tiers mortal to heaven.
const WAYS := {
	"pedlar": {"name": "A seller of old books", "chance": 0.07, "odds": [0, 78, 20, 2, 0]},
	"trip": {"name": "The world outside", "chance": 0.08, "odds": [0, 60, 34, 6, 0]},
	"friend": {"name": "A friendly sect", "chance": 1.0, "odds": [0, 60, 38, 2, 0]},
	"captain": {"name": "A fallen captain's sleeve", "chance": 0.12, "odds": [0, 45, 43, 12, 0]},
	"realm": {"name": "The heart of a secret realm", "chance": 0.35, "odds": [0, 10, 42, 38, 10]},
	"war": {"name": "Another sect's mountain", "chance": 0.7, "odds": [0, 10, 40, 38, 12]},
	"thunder": {"name": "The heavenly tribulation", "chance": 0.3, "odds": [0, 0, 10, 55, 35]},
}
const LIKE := 45  ## how well a sect has to like us before it shows us a manual
const GIFT := 10

## The great one of a whole sect 镇宗绝阵 (see Grand). It is in no book, and nobody finds it.
const GREAT := {"name": "Last Formation", "han": "镇宗绝阵", "tier": 4, "school": "xian", "way": "wheel", "need": 12, "squad": 121, "hit": 1.1, "take": 0.7, "strike": [0.0, 0, ""]}

static func info(k: String) -> Dictionary: return GREAT if k == "grand" else LIST[k]

static func fresh(g: Dictionary) -> void:
	var b: Dictionary = g.battle
	for k: Array in [["books", {}], ["book", ""], ["ware", {}], ["asked", {}]]: if not b.has(k[0]): b[k[0]] = k[1]
	if b.has("pool"): return
	# Settled with the world, without touching the dice of the game.
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([g.seed, "forms"])
	b.pool = []
	for t in HOLDS.size():
		var has: Array = LIST.keys().filter(func(k: String) -> bool: return LIST[k].tier == t and (k in ALWAYS or b.known.has(k)))
		var rest: Array = LIST.keys().filter(func(k: String) -> bool: return LIST[k].tier == t and k not in has)
		while has.size() < HOLDS[t] and rest: has.append(rest.pop_at(dice.randi_range(0, rest.size() - 1)))
		b.pool.append_array(has)

static func beats(a: String, b: String) -> bool:
	return LIST.has(a) and LIST.has(b) and BEATS.get(LIST[a].way, "") == LIST[b].way

static func gift(form: String, what: String) -> float: return info(form).get(what, 0.0) if form else 0.0

# --- finding a manual ---

static func holds(g: Dictionary, k: String) -> bool: return g.battle.known.has(k) or g.battle.books.has(k)

## What this world still has for us at the end of this way, or "".
static func roll(g: Dictionary, way: String) -> String:
	var left: Array = g.battle.pool.filter(func(k: String) -> bool: return not holds(g, k) and (k != "blood" or g.creed == "demonic" or g.virtue < 0))
	var odds: Array = WAYS[way].odds.duplicate()
	for t in odds.size(): if not left.any(func(k: String) -> bool: return LIST[k].tier == t): odds[t] = 0
	if odds.max() <= 0: return ""
	var t := Rng.weighted(g, odds)
	return Rng.pick(g, left.filter(func(k: String) -> bool: return LIST[k].tier == t))

static func hook(g: Dictionary, way: String) -> void:
	if not Rng.chance(g, WAYS[way].chance): return
	var k := roll(g, way)
	if k: give(g, k, WAYS[way].name)

static func give(g: Dictionary, k: String, how: String) -> void:
	if holds(g, k): return
	g.battle.books[k] = 0.0
	if g.battle.book == "": g.battle.book = k
	Sim.say(g, "A formation manual has come to us: the %s %s. %s. Somebody has to understand it first." % [LIST[k].name, LIST[k].han, how], "good")

## Why nobody gets on with this manual, or "".
static func problem(g: Dictionary, k: String) -> String:
	if LIST[k].tier >= MASTER and Halls.holders(g, "arraymaster").is_empty(): return "Only a formation master can read this one"
	return ""

## Work on the manual that lies open. A formation master with nothing to read works out the simplest one still unknown.
static func study(g: Dictionary, d: Dictionary, much: float) -> void:
	var b: Dictionary = g.battle
	if not b.books.has(b.book): b.book = b.books.keys()[0] if b.books else ""
	# Half of a formation master's time goes to the great one, while it is being drawn.
	if g.grand.work > 0 and d in Halls.holders(g, "arraymaster"):
		much *= 0.5
		Grand.work(g, d, much)
	var k: String = b.book
	if k and problem(g, k): k = ""
	if k == "":
		if d not in Halls.holders(g, "arraymaster"): return
		var new: Array = b.pool.filter(func(x: String) -> bool: return not holds(g, x) and LIST[x].tier in [1, 2])
		new.sort_custom(func(x: String, y: String) -> bool: return LIST[x].tier < LIST[y].tier)
		if new.is_empty(): return
		b.study += much
		# Without a manual it takes twice as long.
		if b.study < STUDY[LIST[new[0]].tier] * 2: return
		b.study = 0.0
		Battle.learn(g, new[0], "%s walked it out in the snow of paper on their floor" % d.name)
		return
	b.books[k] += much
	if b.books[k] < STUDY[LIST[k].tier]: return
	b.books.erase(k)
	b.book = b.books.keys()[0] if b.books else ""
	Person.learn(d, "qisense", 1 + LIST[k].tier)
	Battle.learn(g, k, "%s closed the manual and drew it from memory" % d.name)

static func ask_problem(g: Dictionary, sect: String) -> String:
	var s: Dictionary = g.sects[sect]
	if War.on(g) or Roam.on(g): return "Not while you are away"
	if s.rel < LIKE and not s.ally: return "They do not like us well enough"
	if g.battle.asked.get(sect, 0) > g.time: return "Again in %d days" % ceili((g.battle.asked[sect] - g.time) / float(Data.DAY))
	if not g.battle.pool.any(func(k: String) -> bool: return not holds(g, k) and WAYS.friend.odds[LIST[k].tier] > 0): return "There is nothing they could show us"
	return "" if g.stock.spirit >= GIFT else "Needs %d spirit stones" % GIFT

static func ask(g: Dictionary, sect: String) -> bool:
	if ask_problem(g, sect): return false
	Market.spend(g, "Formations", GIFT)
	g.battle.asked[sect] = g.time + 12 * Data.DAY
	var own := of_sect(g, sect, 99)
	var k := own if own in g.battle.pool and not holds(g, own) and LIST[own].tier <= 2 else ""
	if k == "" and Rng.chance(g, 0.5): k = roll(g, "friend")
	if k: give(g, k, "The %s lent it to us, and did not ask when it comes back" % Sects.ALL[sect].name)
	else: Sim.say(g, "The %s showed us their drill yard, and nothing we did not know." % Sects.ALL[sect].name, "info")
	return true

static func buy(g: Dictionary) -> bool:
	var w: Dictionary = g.battle.ware
	if w.is_empty() or g.stock.spirit < w.price: return false
	Market.spend(g, "Formations", w.price)
	g.battle.ware = {}
	give(g, w.form, "Bought at our gate")
	return true

static func daily(g: Dictionary) -> void:
	if War.on(g) or Roam.on(g): return
	var b: Dictionary = g.battle
	if b.ware and (g.time >= b.ware.until or holds(g, b.ware.form)): b.ware = {}
	if b.ware.is_empty() and Rng.chance(g, WAYS.pedlar.chance):
		var k := roll(g, "pedlar")
		if k:
			b.ware = {"form": k, "price": roundi(PRICE[LIST[k].tier] * Rng.between(g, 0.8, 1.25)), "until": g.time + 4 * Data.DAY}
			Sim.say(g, "A seller of old books sits by our gate. One of the books is a formation manual.", "info")
	if b.books.is_empty(): return
	# Of an evening, whoever has the best sense for Qi turns a few pages.
	var best := {}
	for d: Dictionary in g.disciples: if not d.downed and (best.is_empty() or d.skills.qisense > best.skills.qisense): best = d
	if best: study(g, best, 3.0 + best.skills.qisense * 0.25)

# --- the others ---

## What a sect draws up: of the kind it likes, as good as its strength allows, for as many as come.
static func of_sect(g: Dictionary, sect: String, many: int) -> String:
	var like: String = Sects.ALL[sect].get("form", Battle.HABIT.get(sect, "sword"))
	return better(g, sect, like, many)

static func better(g: Dictionary, sect: String, like: String, many: int) -> String:
	var power: float = g.sects[sect].power
	var top := 1 if g.hard == 0 else int(power > 0) + int(power > 45) + int(power > 85) + int(power > 140)
	var all: Array = LIST.keys().filter(func(k: String) -> bool: return LIST[k].way == LIST[like].way and LIST[k].tier <= top and LIST[k].tier > 0 and LIST[k].need <= many and k in g.battle.pool and (k != "blood" or Sects.ALL[sect].get("side", 0) < 0))
	if all.is_empty(): return like
	# The same sect likes the same one, until it has grown.
	all.sort_custom(func(a: String, b: String) -> bool: return LIST[a].tier * 100 + hash([g.seed, sect, a]) % 100 > LIST[b].tier * 100 + hash([g.seed, sect, b]) % 100)
	return all[0]
