class_name Index
## Everything there is to open 全览: which pages the sect has, under which heading, and when each of them turns up.
##
## A page belongs to the sect from the moment there is something to do on it. When several open at once they come one after
## another, half a day apart, so that nobody is handed a dozen new things in one morning. Whatever is pressing comes at once.
##
## g.index: known (pages that have turned up, in that order), fresh (those not yet looked at), pins (the master's own
## shortcuts), used {page: when it was last opened}, next (when the next one may turn up)

const APART := 12  ## hours between two new pages
const PINS := 6
## Pages about one thing stand together. The list of everything names only these, and a strip above each page leads to the others.
const GROUPS := {
	"bar": "Always at hand",
	"plan": "Laying out the sect 营造",
	"scene": "The mountain and its guests",
	"folk": "Our people",
	"way": "Cultivation",
	"craft": "Workshops and tools",
	"beast": "Beasts and treasures",
	"trade": "Trade 商道",
	"guard": "Defence",
	"world": "The world outside",
	"rule": "Order and belief",
	"tale": "Chronicle and story",
	"game": "The game itself",
}
## Which pages those are, in the order in which the strip shows them, and their names there.
const STRIP := {
	"bar": {"build": "Build", "people": "Disciples", "board": "Missions", "world": "World", "stores": "Stores"},
	"plan": {"plan": "Plan", "draft": "Drawing", "courts": "Courts", "roads": "Paths", "qi": "Feng shui", "land": "Map"},
	"scene": {"commons": "Daily life", "stature": "Outlook", "goals": "Long road", "relay": "Relays", "peak": "Second peak"},
	"folk": {"life": "Cliques", "clans": "Families", "lines": "Teachers", "cast": "Known faces", "outer": "Outer court", "me": "Yourself"},
	"way": {"lore": "Library", "teach": "Lectures", "core": "Golden core", "mights": "Great powers", "stars": "Stars"},
	"craft": {"wares": "Crafts", "furnace": "Pill furnace", "talisman": "Talismans", "arms": "Arms", "refine": "Treasure spirits", "anchors": "Rooms"},
	"beast": {"beasts": "Garden", "beasts_guard": "Guardians", "signs": "Signs", "treasures": "Treasures"},
	"trade": {"trade": "Caravans", "mart": "Market", "hearth": "Families", "below": "Town", "bank": "Vault", "goods": "Porters"},
	"guard": {"battle": "Battle plan", "teams": "Teams", "bastion": "Walls", "aegis": "Great formation", "flags": "Flags", "charts": "Charts", "grand": "Last resort"},
	"world": {"concord": "Assembly", "nine": "Provinces", "peers": "Other houses", "roam": "Travel", "campaign": "War"},
	"rule": {"court": "Great hall", "oath": "Creed", "justice": "Discipline", "faith": "Incense", "souls": "Ancestors", "cell": "Prisoners", "dark": "Whispers"},
	"tale": {"story": "Story", "log": "Log", "annals": "Annals"},
	"game": {"settings": "Settings", "saves": "Saves", "heaven": "This run", "handbook": "Handbook", "updates": "Updates"},
}
## page: [name, heading, what one does there]. In the order in which they turn up when several open at once.
const LIST := {
	"build": ["Build", "bar", "Choose a building and place it"],
	"people": ["Disciples", "bar", "Everybody who lives here"],
	"stores": ["Stores", "bar", "What we have, and how much to keep"],
	"me": ["Yourself", "folk", "Your name, your heart, and who comes after you"],
	"log": ["Chronicle", "tale", "What has happened, day by day"],
	"handbook": ["Handbook 万法阁", "game", "What every name in the game means"],
	"settings": ["Settings", "game", "Sound, letters, saving and language"],
	"board": ["Missions", "bar", "Tasks, posts and paid work"],
	"world": ["World", "bar", "The map beyond the pass, and everybody on it"],
	"stature": ["Forms of the sect 宗门五境", "scene", "What we look like from the foot of the mountain"],
	"goals": ["The long road 长路", "scene", "What is open to us, and what we have behind us"],
	"roads": ["Gate and roads 山门与道路", "plan", "The mountain gate, the main way, a path to every door"],
	"battle": ["Battle plan", "guard", "Who stands where when somebody comes"],
	"courts": ["Courts 院落", "plan", "A piece of ground with a purpose and a wall round it"],
	"plan": ["The plan of the sect 宗门布局图", "plan", "One long way with wings on either side"],
	"qi": ["Feng shui of the mountain 风水大局", "plan", "Where the Qi rises and which doors it reaches"],
	"story": ["The long scroll 长卷", "tale", "Who is behind it all"],
	"cast": ["People you know 人物", "folk", "Those with a past, and how close they are to you"],
	"lines": ["Teacher and pupil 师承", "folk", "Who teaches whom"],
	"clans": ["Families 家族", "folk", "The families, their children, and who might suit whom"],
	"bank": ["Stones and oaths 灵石庄", "trade", "Our spirit notes, loans and heart oaths, shares in spirit veins, and a hoard"],
	"wares": ["A hundred crafts 百工", "craft", "Workshops, the people in them, our seal, and orders"],
	"trade": ["Roads of silver 商路", "trade", "What things cost in every town, our caravans, and our houses there"],
	"below": ["The town below 山下镇", "trade", "Who lives at our feet, what they need, and what happens to them when raiders come"],
	"hearth": ["Townspeople 众生", "trade", "The families who buy here, what they remember, and how their towns do"],
	"mart": ["Market street 坊市", "trade", "Shops, rumours, contracts, and a sale under the hammer"],
	"oath": ["The way of the sect 道统", "rule", "What we swear to, and what it asks of us"],
	"commons": ["Life on the mountain 人间烟火", "scene", "The square, the visitors, and what they say about us"],
	"draft": ["The drawing 蓝图", "plan", "Lay everything out on paper first"],
	"land": ["The lay of the land 山门舆图", "plan", "The whole valley at a glance"],
	"bastion": ["Defence 山门防务", "guard", "Walls, gates and towers"],
	"teams": ["Teams", "guard", "People who fight side by side"],
	"goods": ["Goods on the way 物流", "trade", "Who carries what, and how far"],
	"furnace": ["The pill furnace", "craft", "Tend a fire yourself, and find new recipes"],
	"lore": ["Library 藏经阁", "way", "Methods and schools, ours and theirs"],
	"talisman": ["Talismans", "craft", "Draw them with a finger"],
	"arms": ["The hundred arms 百兵谱", "craft", "Every kind of weapon there is"],
	"life": ["Life in the sect 门中百态", "folk", "Cliques, debts, contests and halls"],
	"outer": ["The outer court 外院", "folk", "Hands who do the plain work"],
	"roam": ["Walk the world 云游", "world", "Leave the gate and see it for yourself"],
	"peers": ["Rivers and lakes 江湖", "world", "Rivals and friends from other houses"],
	"nine": ["The nine provinces 九州", "world", "The whole world, and who rules where"],
	"signs": ["Signs and guardians 四象生肖", "beast", "Twelve jades and four guardians"],
	"aegis": ["Formation 护山大阵", "guard", "One light over the whole mountain"],
	"flags": ["Formation flags", "guard", "Small formations on the ground"],
	"charts": ["Formation charts 阵图", "guard", "The charts we have, and how to get better ones"],
	"court": ["Great hall 宗门大殿", "rule", "Elders, quarrels and the word of the master"],
	"teach": ["Teaching hall 传功堂", "way", "Lectures for everybody at once"],
	"refine": ["Waking a treasure", "craft", "Give a thing a spirit of its own"],
	"faith": ["Incense 香火", "rule", "The villages that pray to us"],
	"beasts": ["The beast garden", "beast", "Spirit beasts, and eggs kept warm"],
	"treasures": ["Treasures of the world", "beast", "The great treasures, and where their trail is"],
	"anchors": ["Specialty rooms 五行秘室", "craft", "Rooms rebuilt round one element"],
	"core": ["Forming a golden core", "way", "Get somebody ready for the storm"],
	"mights": ["Great powers 大神通", "way", "The few who can move mountains"],
	"stars": ["Star terrace 观星台", "way", "Read what is written above, and climb to it"],
	"concord": ["The wide world 天下大势", "world", "The assembly of sects, and who leads it"],
	"campaign": ["Sect wars 宗门大战", "world", "Armies, camps and sieges"],
	"grand": ["The last formation 镇宗绝阵", "guard", "What we do when nothing else is left"],
	"beasts_guard": ["Guardian beasts 护山灵兽", "beast", "Who watches the gate at night"],
	"relay": ["Relay stations 驿站", "scene", "Great birds that carry people"],
	"souls": ["Ancestral hall", "rule", "Those who have died, and those who have come back"],
	"justice": ["Discipline hall 执法堂", "rule", "Rules, and what happens to whoever breaks them"],
	"cell": ["Prisoners", "rule", "People we have caught"],
	"dark": ["Whispers", "rule", "Somebody here walks the demonic way"],
	"peak": ["A second mountain", "scene", "Our own people on a mountain of their own"],
	"annals": ["Annals of the sect", "tale", "Everybody who ever lived here"],
	"saves": ["Save places 存档", "game", "Keep this day, or go back to another"],
	"heaven": ["The will of heaven 天道", "game", "What this run was dealt"],
	"updates": ["Updates", "game", "Look for a newer version"],
}
const FIRST := ["build", "people", "stores", "me", "log", "handbook", "settings", "saves", "heaven", "updates", "story"]

static func fresh(g: Dictionary) -> void:
	if g.has("index"): return
	g.index = {"known": FIRST.duplicate(), "fresh": [], "pins": [], "used": {}, "next": 0}
	# Whoever has lived with it for weeks is not introduced to it again.
	if g.time > 0: for k: String in LIST: if k not in g.index.known and ready(g, k): g.index.known.append(k)

## Whether there is something to do on a page.
static func ready(g: Dictionary, k: String) -> bool:
	match k:
		"board": return Halls.open(g) or not g.board.is_empty()
		"world": return Region.open(g)
		"stature": return g.goal > 0
		"goals": return g.goal >= Goals.FREE
		"roads", "battle": return g.goal >= (1 if k == "roads" else 6) or k == "battle" and g.raid_warned
		"courts", "plan", "qi": return g.goal >= 3
		"draft": return g.goal >= 4
		"cast": return g.disciples.any(func(d: Dictionary) -> bool: return Cast.has_past(d))
		"lines", "oath": return g.goal >= 2
		"clans": return Clan.on(g) or g.disciples.any(func(d: Dictionary) -> bool: return d.partner >= 0)
		"commons": return g.goal >= 4
		"mart": return Mart.open(g)
		"hearth": return Hearth.on(g) and Hearth.open(g)
		"below": return Below.on(g) and g.below.state > 0
		"trade": return Trade.open(g)
		"wares": return Wares.open(g)
		"bank": return Bank.open(g)
		"land": return Wide.on(g) and g.goal >= 2
		"bastion": return g.goal >= 3 and g.raids > 0
		"teams": return g.goal >= 7
		"goods": return Goods.open(g)
		"furnace": return Halls.has_room(g, "alchemy")
		"lore": return Lore.open(g)
		"talisman": return Talisman.open(g)
		"arms": return Goals.unlocked(g, "forge") or not g.vault.is_empty()
		"life": return Halls.open(g) and g.disciples.size() >= 6
		"outer": return Outer.open(g)
		"roam": return g.time > 7 * Data.DAY and Region.open(g) or Roam.on(g)
		"peers": return g.has("peers") and not g.peers.list.is_empty()
		"nine": return Region.open(g) and g.region.done > 0
		"signs": return not g.zodiac.seen.is_empty() or not g.four.seals.is_empty() or Four.vowed(g)
		"aegis", "charts": return Aegis.open(g)
		"flags": return Flags.open(g)
		"court": return not Court.hall(g).is_empty()
		"teach": return Lineage.grade(g) > 0
		"refine": return Fabao.open(g)
		"faith": return Faith.open(g)
		"beasts": return not Beasts.all(g).is_empty() or not g.eggs.is_empty() or Halls.has_room(g, "den")
		"treasures": return g.goal >= 9
		"anchors": return Essence.open(g)
		"core": return g.disciples.any(func(d: Dictionary) -> bool: return Golden.near(d))
		"mights": return not Might.holders(g).is_empty()
		"stars": return Stars.grade(g) > 0
		"concord": return Concord.open(g)
		"campaign": return Campaign.open(g)
		"grand": return Grand.open(g)
		"beasts_guard": return not g.wardens.kept.is_empty() or not g.wardens.guest.is_empty()
		"relay": return Halls.has_room(g, "relay")
		"souls": return not g.tablets.is_empty() or not g.jars.is_empty() or Husk.astir(g)
		"justice": return Justice.open(g)
		"cell": return not g.cell.is_empty()
		"dark": return Demonic.stirring(g)
		"peak": return not g.peak.is_empty() or Peak.problem(g) == ""
		"annals": return g.fallen.size() > 0 or g.time > 3 * Data.DAY
	return true

const PRESSING := ["board", "world", "battle", "campaign", "souls", "cell", "dark", "core", "mights", "faith", "beasts", "court", "stars", "relay", "teach", "justice", "furnace", "peak"]  ## these follow from something that has just happened

static func known(g: Dictionary, k: String) -> bool: return k in g.index.known

## Lets the next page turn up, if there is one and it is time for it.
static func hourly(g: Dictionary) -> void:
	for k: String in LIST:
		if known(g, k): continue
		if k not in PRESSING and not LIST[k][1] in ["bar", "tale", "game"] and _met(g, LIST[k][1]):
			# It only joins others that are known already, so nobody is called for it.
			if ready(g, k): g.index.known.append(k)
			continue
		if k not in PRESSING and g.time < g.index.next or not ready(g, k): continue
		turn_up(g, k)
		if k not in PRESSING:
			g.index.next = g.time + APART * Data.HOUR
			return

## Whether the master has met any page of this heading.
static func _met(g: Dictionary, group: String) -> bool:
	return STRIP[group].keys().any(func(k: String) -> bool: return k != "me" and known(g, k))

## Known, and never looked at.
static func unseen(g: Dictionary, k: String) -> bool: return known(g, k) and not g.index.used.has(k) and k not in FIRST

## The page a heading opens with: what is new, then what was open last, then the first.
static func door(g: Dictionary, group: String) -> String:
	var all := under(g, group)
	for k: String in all: if k in g.index.fresh: return k
	var used: Array = all.filter(func(k: String) -> bool: return g.index.used.has(k))
	used.sort_custom(func(a: String, b: String) -> bool: return g.index.used[a] > g.index.used[b])
	return used[0] if used else (all[0] if all else "")

static func turn_up(g: Dictionary, k: String) -> void:
	if known(g, k): return
	g.index.known.append(k)
	g.index.fresh.append(k)

## How many have turned up and wait for their turn.
static func waiting(g: Dictionary) -> int: return LIST.keys().filter(func(k: String) -> bool: return not known(g, k) and ready(g, k)).size()

## A page has been opened: it is no longer new, and it is remembered as used.
static func looked(g: Dictionary, k: String) -> void:
	if not LIST.has(k): return
	turn_up(g, k)
	g.index.fresh.erase(k)
	g.index.used[k] = g.time

static func pin(g: Dictionary, k: String) -> bool:
	if k in g.index.pins: g.index.pins.erase(k)
	elif g.index.pins.size() >= PINS: return false
	else: g.index.pins.append(k)
	return true

## The master's own shortcuts, filled up with what was opened last.
static func near(g: Dictionary) -> Array:
	var out: Array = g.index.pins.duplicate()
	var used: Array = g.index.used.keys().filter(func(k: String) -> bool: return k not in out and LIST.has(k) and k not in ["build", "people", "board", "world", "stores", "log", "settings"])
	used.sort_custom(func(a: String, b: String) -> bool: return g.index.used[a] > g.index.used[b])
	return (out + used).slice(0, PINS)

static func under(g: Dictionary, group: String) -> Array:
	return STRIP[group].keys().filter(func(k: String) -> bool: return known(g, k))

## Pages, people and buildings whose name or line has `said` in it, in either language: [[what, key], ...].
static func find(g: Dictionary, said: String) -> Array:
	var t := said.strip_edges().to_lower()
	if t == "": return []
	var fits := func(s: String) -> bool: return t in s.to_lower() or t in Zh.of(s).to_lower()
	var out := []
	for k: String in LIST: if known(g, k) and fits.call(LIST[k][0]): out.append(["page", k])
	for d: Dictionary in Person.everyone(g): if fits.call(d.name): out.append(["person", d.id])
	for k: String in Data.ROOMS: if Goals.unlocked(g, k) and fits.call(Data.ROOMS[k].name): out.append(["room", k])
	for k: String in LIST: if known(g, k) and not ["page", k] in out and fits.call(LIST[k][2]): out.append(["page", k])
	return out
