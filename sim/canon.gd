class_name Canon
## The book of arts 功法录: forty heart methods, forty forms with a name of their own, and the ten schools every form belongs to.
## Only what is written in the book stands here. Who learns what, and what comes of it, is in Lore.

## For each: name, Chinese, element, tier, what it gives at the fifth layer, what it asks before one may begin, its price, and a line about it.
const HEARTS := {
	"sprout": ["Sprouting Grain Breathing", "萌谷吐纳", "wood", 0, {"heal": 0.3}, {}, {}, "Breathe like something that has just decided to grow."],
	"bamboo": ["Hollow Bamboo Canon", "空竹经", "wood", 1, {"dodge": 3, "insight": 0.08}, {"insight": 15}, {"health": -0.04}, "What is empty bends. What is full breaks."],
	"hive": ["Hive and Blossom Verse", "蜂花诀", "wood", 1, {"work": 0.08, "mood": 2}, {"mood": 55}, {"hunger": -0.15}, "Written by a beekeeper, and stung in several places."],
	"graft": ["Grafted Branch Method", "接木心法", "wood", 2, {"heal": 0.5, "health": 0.06}, {"farm": 4}, {"attack": -0.04}, "One's own life, and a little of somebody else's spring."],
	"fig": ["Strangling Fig Scripture", "绞榕经", "wood", 2, {"attack": 0.08, "drink": 0.04}, {"stage": 3}, {"mood": -4}, "It embraces what it means to outlive."],
	"rings": ["Hundred Ring Canon", "百轮经", "wood", 3, {"years": 40, "health": 0.08}, {"bone": 12}, {"work": -0.06}, "A tree does nothing quickly, and is still there."],
	"wormwood": ["Bitter Wormwood Record", "苦艾录", "wood", 3, {"pure": 4, "trib": 5}, {"scar": 1}, {"mood": -5}, "Only for those who have already tasted worse."],
	"canopy": ["Canopy Over Ten Thousand Miles", "万里华盖经", "wood", 4, {"share": 10, "health": 0.12, "heal": 0.6}, {"stage": 6}, {"insight": -0.1}, "Everyone who sits near its reader sits in the shade of it."],

	"stove": ["Kitchen Stove Breathing", "灶火吐纳", "fire", 0, {"work": 0.05, "hunger": 0.1}, {}, {}, "Every great flame has boiled water first."],
	"candle": ["Candle Against the Wind", "风烛诀", "fire", 1, {"last": 0.2}, {"insight": 15}, {"years": -10}, "Brightest when it is nearly out."],
	"firefly": ["Firefly Night Verse", "流萤夜诀", "fire", 1, {"crit": 3, "flow": 0.06}, {"calm": 40}, {"hunger": -0.15}, "Now here. Now not. Now here."],
	"kiln": ["Dragon Kiln Method", "龙窑心法", "fire", 2, {"brew": 0.2, "armor": 0.02}, {"craft": 4}, {"mood": -3}, "One long breath, uphill, through forty chambers."],
	"wildfire": ["Wildfire Scripture", "燎原经", "fire", 2, {"wide": 0.3, "attack": 0.05}, {"stage": 3}, {"calm": -0.5}, "The first chapter is a spark. There is no second chapter."],
	"ash": ["Ash Remembers Fire", "余烬回光经", "fire", 3, {"last": 0.3, "health": 0.06}, {"scar": 1}, {"years": -20}, "For somebody who has burned down once already."],
	"noon": ["Shadowless Noon Canon", "无影正午经", "fire", 3, {"attack": 0.14}, {"single": 1}, {"mood": -5}, "At noon a person stands alone, without even a shadow."],
	"sunseed": ["Seed of the Tenth Sun", "第十日种经", "fire", 4, {"attack": 0.15, "core": 5, "trib": 6}, {"stage": 6}, {"health": -0.08}, "Nine were shot down. This is about the other one."],

	"furrow": ["Furrow Breathing", "垄亩吐纳", "earth", 0, {"health": 0.04}, {}, {}, "In at the near end of the field, out at the far one."],
	"well": ["Dry Well Canon", "枯井经", "earth", 1, {"calm": 0.6, "armor": 0.015}, {"calm": 40}, {"mood": -3}, "Nothing stirs at the bottom, and that is the whole point."],
	"millstone": ["Millstone Verse", "石磨诀", "earth", 1, {"work": 0.07, "health": 0.03}, {"mine": 3}, {"insight": -0.05}, "Round, and round, and there is flour."],
	"tomb": ["Tomb Guardian Method", "守陵心法", "earth", 2, {"thorns": 0.15, "armor": 0.03}, {"stage": 3}, {"mood": -4}, "They stand very still. It would be wrong to think they are asleep."],
	"terrace": ["Rising Terrace Scripture", "叠田经", "earth", 2, {"core": 4, "health": 0.06}, {"bone": 12}, {"work": -0.05}, "Each step is only as high as a person can carry earth."],
	"cliff": ["Leaning Cliff Canon", "危崖经", "earth", 3, {"first": 0.4, "attack": 0.08}, {"will": 12}, {"dodge": -3}, "A thousand years of waiting, and then one moment of falling."],
	"clay": ["Nine Firings of Clay", "九烧泥经", "earth", 3, {"armor": 0.05, "ward": 0.08}, {"scar": 1}, {"insight": -0.1}, "Mud, eight times. The ninth time, something else."],
	"axis": ["Axis of the Earth", "地轴经", "earth", 4, {"armor": 0.05, "health": 0.15, "trib": 8}, {"stage": 6}, {"dodge": -4}, "Everything turns around whoever has read it to the end."],

	"whet": ["Whetstone Breathing", "砺石吐纳", "metal", 0, {"attack": 0.03}, {}, {}, "Forward on the breath in. Back on the breath out."],
	"coin": ["Square Hole Verse", "方孔诀", "metal", 1, {"work": 0.06, "find": 0.15}, {"talk": 4}, {"calm": -0.3}, "The middle of a coin is a small square of nothing. Look through it."],
	"frostbell": ["Frost Bell Canon", "霜钟经", "metal", 1, {"insight": 0.1, "flow": 0.06}, {"insight": 15}, {"hunger": -0.15}, "On the first cold morning it rings by itself."],
	"cotton": ["Needle in the Cotton", "绵里针心法", "metal", 2, {"crit": 5, "dodge": 2}, {"sense": 12}, {"health": -0.05}, "Soft all the way in, nearly."],
	"assize": ["Autumn Assize Scripture", "秋决经", "metal", 2, {"attack": 0.1, "first": 0.2}, {"season": 3}, {"mood": -5}, "Sentences are carried out in autumn. It may only be begun then."],
	"mercury": ["Quicksilver Canon", "流汞经", "metal", 3, {"flow": 0.18, "dodge": 3}, {"stage": 4}, {"years": -25}, "Heavier than iron, and it will not be held."],
	"scabbard": ["The Empty Scabbard", "空鞘经", "metal", 3, {"first": 0.6, "crit": 5}, {"single": 1}, {"armor": -0.03}, "The question is not where the sword is, but since when."],
	"firmament": ["The Blade That Parts the Sky", "裁天经", "metal", 4, {"attack": 0.16, "crit": 6}, {"stage": 6}, {"calm": -1}, "There is a seam up there. Few have looked for it, and one has cut it."],

	"dew": ["Dew Gathering Breathing", "承露吐纳", "water", 0, {"insight": 0.05}, {}, {}, "Get up early, and hold still."],
	"ferry": ["Ferryman's Verse", "渡子诀", "water", 1, {"dodge": 2, "mood": 2}, {"talk": 4}, {"attack": -0.03}, "Lean, and let the river do it."],
	"icefish": ["Under the Ice Canon", "冰下经", "water", 1, {"pure": 2, "calm": 0.5}, {"season": 4}, {"work": -0.05}, "Fish know it. It can only be begun in winter."],
	"tides": ["Two Tides Method", "双潮心法", "water", 2, {"flow": 0.1, "drink": 0.03}, {"stage": 3}, {"hunger": -0.2}, "What goes out was only borrowed."],
	"ink": ["Spilled Ink Scripture", "泼墨经", "water", 2, {"insight": 0.18}, {"wit": 12}, {"health": -0.05}, "The accident was the best stroke on the page."],
	"moon": ["Drowned Moon Canon", "沉月经", "water", 3, {"drink": 0.06, "last": 0.15}, {"scar": 1}, {"mood": -6}, "They went in after it, and what came up was not quite the same person."],
	"snowmelt": ["Snowmelt in the Third Month", "三月融雪经", "water", 3, {"heal": 0.5, "pure": 4, "break": 4}, {"season": 0}, {"attack": -0.06}, "It loosens everything. It can only be begun in spring."],
	"rivers": ["The Sea Refuses No River", "纳川经", "water", 4, {"qi": 12, "insight": 0.15, "health": 0.08}, {"stage": 6}, {"hunger": -0.3}, "It asks for everything, politely."],
}

## Two methods that were meant for each other, whatever their elements say. Whoever follows both gets this as well.
const TWINS := {
	"candle+ash": ["The Wick and the Ash", "烛尽灰温", {"last": 0.15}], "wildfire+fig": ["Fire Handed On", "薪火相传", {"attack": 0.06, "wide": 0.1}], "tomb+clay": ["The Clay Guard", "陶俑守陵", {"armor": 0.03, "ward": 0.05}],
	"cotton+scabbard": ["Nothing Up the Sleeve", "袖里乾坤", {"crit": 5}], "ink+frostbell": ["Writing by Frostlight", "霜窗夜书", {"insight": 0.12}], "moon+tides": ["The Moon Pulls", "月引潮生", {"drink": 0.04, "flow": 0.06}],
	"rings+terrace": ["The Orchard on the Hill", "山上有园", {"years": 30, "health": 0.05}], "snowmelt+graft": ["Spring Sets the Scion", "春水活枝", {"heal": 0.5}], "noon+sunseed": ["Eleven Suns", "十一日同天", {"attack": 0.08}],
	"firmament+axis": ["Between Heaven and Earth", "天地之间", {"armor": 0.03, "attack": 0.06}], "rivers+canopy": ["Rain on the Canopy", "雨落华盖", {"share": 8, "qi": 8}],
}

## What a price takes away, in words.
const PRICE := {
	"health": ["%d%% less health", 100], "attack": ["Hits %d%% less hard", 100], "armor": ["Takes %d%% more damage", 100], "work": ["Works %d%% slower", 100], "insight": ["Gains insight %d%% slower", 100], "mood": ["Mood -%d", 1],
	"years": ["Lives %d years less", 1], "hunger": ["Needs %d%% more food and sleep", 100], "calm": ["An inner demon grows faster", 1], "dodge": ["Dodges %d%% fewer blows", 1],
}

## Every form belongs to a school. weapons: what it is for; none named means that it does not care. gives: what practice leaves in the body.
const SCHOOLS := {
	"sword": {"name": "Sword arts", "han": "剑法", "noun": "Sword Art", "weapons": ["sword", "twins", "flying"], "powers": ["flurry", "bolt", "strike"], "gives": {"attack": 0.022, "crit": 0.6}, "deep": "It always finds the gap: every blow of it is critical"},
	"saber": {"name": "Sabre arts", "han": "刀法", "noun": "Sabre Art", "weapons": ["saber", "great", "axe", "hammer"], "powers": ["sweep", "strike", "flurry"], "gives": {"attack": 0.03}, "deep": "Whoever it hits goes on bleeding"},
	"palm": {"name": "Palm arts", "han": "拳掌", "noun": "Palm", "weapons": ["", "fan", "parasol"], "powers": ["strike", "mend", "roar"], "gives": {"attack": 0.02, "health": 0.012}, "deep": "It throws them out of step"},
	"finger": {"name": "Finger arts", "han": "指法", "noun": "Finger", "weapons": ["", "pen", "darts", "bow"], "powers": ["seal", "bolt"], "gives": {"attack": 0.02, "crit": 0.8}, "deep": "Whoever it touches cannot move for a breath"},
	"spear": {"name": "Spear arts", "han": "枪法", "noun": "Spear Art", "weapons": ["spear", "halberd", "staff", "whip"], "powers": ["pierce", "sweep"], "gives": {"attack": 0.022, "first": 0.03}, "deep": "It hits harder the more health they have left"},
	"step": {"name": "Movement arts", "han": "身法", "noun": "Step", "weapons": [], "powers": ["step", "flurry"], "gives": {"attack": 0.01, "dodge": 0.7}, "deep": "The next art comes twice as soon"},
	"body": {"name": "Body tempering", "han": "炼体", "noun": "Iron Body", "weapons": [], "powers": ["ward", "strike"], "gives": {"health": 0.015, "armor": 0.006}, "deep": "It leaves a shield behind"},
	"sound": {"name": "Sound arts", "han": "音律", "noun": "Tune", "weapons": ["flute", "zither"], "powers": ["roar", "mend", "sweep"], "gives": {"attack": 0.012, "flow": 0.02}, "deep": "Friends who hear it are ready sooner with their own"},
	"soul": {"name": "Soul arts", "han": "神魂", "noun": "Soul Art", "weapons": [], "powers": ["drain", "seal", "bolt"], "gives": {"attack": 0.015, "insight": 0.015, "calm": 0.08}, "deep": "It quiets the demon of whoever uses it"},
	"array": {"name": "Formation arts", "han": "阵法", "noun": "Array", "weapons": [], "powers": ["circle", "sweep", "ward"], "gives": {"ward": 0.012, "armor": 0.004}, "deep": "Friends who stand near get a small shield as well"},
}
## The school of an art that was written before there were schools, and of one that is asked for by its power.
const HOME := {"strike": "palm", "sweep": "saber", "bolt": "finger", "ward": "body", "mend": "palm", "step": "step", "roar": "sound", "pierce": "spear", "flurry": "sword", "seal": "finger", "drain": "soul", "circle": "array"}

## name, Chinese, school, element, power, tier
const FORMS := {
	"willow": ["Willow Cuts the Rain", "柳断雨剑", "sword", "wood", "flurry", 1], "threshold": ["Frost on the Threshold", "霜阶剑", "sword", "metal", "strike", 2], "cups": ["The Moon in Nine Cups", "九盏月剑", "sword", "water", "bolt", 3], "bridge": ["Farewell at the Long Bridge", "长桥别剑", "sword", "fire", "flurry", 4],
	"butcher": ["The Butcher's Honest Cut", "屠户刀", "saber", "metal", "strike", 1], "reeds": ["Red Reed Sabre", "红苇刀", "saber", "fire", "sweep", 2], "herdsman": ["The Herdsman Turns the Sky", "牧人翻天刀", "saber", "wood", "sweep", 3], "graves": ["Nine Graves in a Row", "九冢刀", "saber", "earth", "flurry", 4],
	"dough": ["Kneading Dough Palm", "揉面掌", "palm", "earth", "strike", 1], "tea": ["The Palm That Warms the Tea", "温茶掌", "palm", "fire", "mend", 2], "snow": ["Snow Does Not Settle", "落雪不沾掌", "palm", "water", "strike", 3], "pushed": ["The Mountain Pushed Home", "推山归位掌", "palm", "earth", "roar", 4],
	"lamp": ["Snuffing the Lamp", "熄灯指", "finger", "fire", "seal", 1], "droplet": ["Raindrop Through Stone", "穿石指", "finger", "water", "bolt", 2], "bramble": ["The Thorn in the Dark", "暗棘指", "finger", "wood", "seal", 3], "asks": ["One Finger Asks Heaven", "一指问天", "finger", "metal", "bolt", 4],
	"pole": ["Ferry Pole Spear", "撑篙枪", "spear", "water", "pierce", 1], "heron": ["The Heron Stabs the Shallows", "鹭啄浅滩枪", "spear", "wood", "sweep", 2], "dawnpoint": ["Sunrise on the Point", "枪尖日出", "spear", "fire", "pierce", 3], "gates": ["Twelve Gates Spear", "十二门枪", "spear", "metal", "pierce", 4],
	"cat": ["The Cat Along the Wall", "墙头猫步", "step", "earth", "step", 1], "lily": ["Crossing on Lily Pads", "踏荷步", "step", "water", "step", 2], "grass": ["The Wind Forgets the Grass", "风过忘草步", "step", "wood", "flurry", 3], "nobody": ["Nobody Was Here", "无人来过", "step", "metal", "step", 4],
	"oxhide": ["Oxhide Drill", "牛皮功", "body", "earth", "ward", 1], "bronze": ["Bronze Bell Bones", "铜钟骨", "body", "metal", "ward", 2], "ironwood": ["Ironwood Shirt", "铁木衫", "body", "wood", "ward", 3], "unburnt": ["The Body No Fire Takes", "不焚身", "body", "fire", "strike", 4],
	"frogs": ["Frogs at Midnight", "夜半蛙声", "sound", "water", "roar", 1], "lament": ["Lament for the Ferry", "渡口哀", "sound", "wood", "mend", 2], "drums": ["Drums Under the Hill", "山下鼓", "sound", "earth", "roar", 3], "note": ["One Note for Ten Thousand", "一音动万军", "sound", "metal", "sweep", 4],
	"borrowed": ["Borrowed Breath", "借息诀", "soul", "wood", "drain", 1], "sheep": ["Counting Sheep at the Gate", "门前数羊诀", "soul", "earth", "seal", 2], "lantern": ["A Lantern for the Lost", "引魂灯诀", "soul", "fire", "bolt", 3], "struck": ["The Name Struck Out", "除名诀", "soul", "water", "drain", 4],
	"chopsticks": ["Three Chopsticks Array", "三箸阵", "array", "wood", "circle", 1], "chess": ["Chessboard on the River", "河上棋局阵", "array", "water", "sweep", 2], "walls": ["Nine Walls of Air", "九重气墙阵", "array", "metal", "circle", 3], "closes": ["The Valley Closes Its Hand", "合谷阵", "array", "earth", "circle", 4],
}

## What the people of a sect are known for.
const OF_SECT := {"iron": "saber", "reed": "sword", "cinder": "palm", "moss": "body", "kite": "spear", "crane": "sound", "ink": "finger", "silk": "step", "night": "soul", "scale": "array", "maw": "saber", "veil": "soul"}

static func twin(a: String, b: String) -> String:
	for k: String in ["%s+%s" % [a, b], "%s+%s" % [b, a]]: if TWINS.has(k): return k
	return ""

## The price of a method, in words.
static func price(k: String) -> String:
	var out := []
	for s: String in HEARTS[k][6]: out.append(PRICE[s][0] % roundi(-HEARTS[k][6][s] * PRICE[s][1]) if PRICE[s][0].contains("%d") else PRICE[s][0])
	return ". ".join(out)

## What it asks of whoever wants to begin, in words.
static func asks(k: String) -> String:
	for s: String in HEARTS[k][5]:
		var v: int = HEARTS[k][5][s]
		match s:
			"stage": return "Begins at %s" % Data.STAGES[v].name
			"insight": return "Begins at insight %d" % v
			"mood": return "Begins only in good spirits: mood %d" % v
			"calm": return "Begins only with a quiet demon: below %d" % v
			"single": return "Only for someone without a partner"
			"scar": return "Only for someone with a scar"
			"season": return "Can only be begun in %s" % Data.SEASONS[v][0].to_lower()
		return "Begins at %s %d" % [Stats.SIX[s].name if Stats.SIX.has(s) else Stats.SKILLS[s].name, v]
	return ""

## May they begin it now?
static func meets(g: Dictionary, d: Dictionary, k: String) -> bool:
	for s: String in HEARTS[k][5]:
		var v: int = HEARTS[k][5][s]
		match s:
			"stage": return d.stage >= v
			"insight": return d.insight >= v
			"mood": return d.mood >= v
			"calm": return d.demon < v
			"single": return d.partner < 0 and not d.get("spouse", false)
			"scar": return not d.scars.is_empty()
			"season": return Cultivation.season(g) == Data.SEASONS[v]
		return Stats.of(d, s) >= v if Stats.SIX.has(s) else d.skills.get(s, 0.0) >= v
	return true
