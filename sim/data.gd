class_name Data
## Every tunable table in the game. Texts here are shown to the player.

const HOUR := 20
const DAY := 24 * HOUR
const SEASON_DAYS := 5
const SAVE_VERSION := 3

const ELS := ["wood", "fire", "earth", "metal", "water"]
const GENERATES := {"wood": "fire", "fire": "earth", "earth": "metal", "metal": "water", "water": "wood"}
const CONTROLS := {"wood": "earth", "earth": "water", "water": "fire", "fire": "metal", "metal": "wood"}
const EL_NAME := {"wood": "Wood", "fire": "Fire", "earth": "Earth", "metal": "Metal", "water": "Water"}
const SEASONS := [["Spring", "wood"], ["Summer", "fire"], ["Late summer", "earth"], ["Autumn", "metal"], ["Winter", "water"]]

const RES := ["wood", "stone", "rice", "meals", "herbs", "spirit"]  ## shown along the top
const RARE := ["ore", "hide"]  ## shown in Stores
const RES_NAME := {"wood": "Timber", "stone": "Stone", "rice": "Rice", "meals": "Meals", "herbs": "Herbs", "spirit": "Spirit stones", "ore": "Ore", "hide": "Hides"}

const MATS := {
	"timber": {"name": "Timber", "el": "wood", "cost": {"wood": 1.0}},
	"brick": {"name": "Fired brick", "el": "fire", "cost": {"wood": 0.5, "stone": 0.7}},
	"stone": {"name": "Stone", "el": "earth", "cost": {"stone": 1.0}},
	"bronze": {"name": "Bronze", "el": "metal", "cost": {"stone": 0.7, "spirit": 0.15}},
	"jade": {"name": "Jade", "el": "water", "cost": {"stone": 0.3, "spirit": 0.25}},
}

## unlock = index of the objective at which the room becomes available. el "" = takes its material's element.
const ROOMS := {
	"dorm": {"name": "Dormitory", "w": 3, "h": 3, "el": "earth", "units": 14, "extra": {}, "cap": 4, "unlock": 0, "desc": "Four beds. Disciples sleep faster and wake happier."},
	"long": {"name": "Long house", "w": 6, "h": 3, "el": "earth", "units": 34, "extra": {"rice": 10}, "cap": 12, "unlock": 5, "desc": "Twelve beds under one long roof. Nobody sleeps alone, and nobody keeps a secret."},
	"field": {"name": "Rice terrace", "w": 4, "h": 3, "el": "wood", "units": 8, "extra": {}, "cap": 1, "unlock": 1, "desc": "Grows rice. Slower in winter."},
	"kitchen": {"name": "Kitchen", "w": 3, "h": 2, "el": "fire", "units": 12, "extra": {}, "cap": 2, "unlock": 2, "desc": "Turns rice into meals, which fill more and lift moods. Two can cook at once, more with every grade."},
	"hall": {"name": "Meditation hall", "w": 3, "h": 3, "el": "", "units": 16, "extra": {}, "cap": 2, "unlock": 3, "desc": "Gathers Qi. It takes the element of its material, so match it to a disciple's law."},
	"great": {"name": "Great hall", "w": 5, "h": 4, "el": "earth", "units": 30, "extra": {"spirit": 4}, "cap": 0, "unlock": 4, "desc": "The heart of the sect. You hold court here, guests are received here, and no other building stands at a higher grade."},
	"garden": {"name": "Herb garden", "w": 3, "h": 3, "el": "wood", "units": 10, "extra": {}, "cap": 1, "unlock": 5, "desc": "Grows spirit herbs for pills."},
	"alchemy": {"name": "Alchemy room", "w": 3, "h": 3, "el": "fire", "units": 18, "extra": {"spirit": 2}, "cap": 1, "unlock": 5, "desc": "Refines herbs into pills. Set how many to keep in Stores."},
	"yard": {"name": "Training yard", "w": 4, "h": 3, "el": "metal", "units": 14, "extra": {}, "cap": 3, "unlock": 6, "desc": "Disciples practise fighting here."},
	"tower": {"name": "Ward tower", "w": 2, "h": 2, "el": "metal", "units": 16, "extra": {"spirit": 3}, "cap": 0, "unlock": 6, "desc": "Strikes enemies within seven tiles by itself, with the element it is built of."},
	"market": {"name": "Market street", "w": 4, "h": 3, "el": "earth", "units": 14, "extra": {"spirit": 2}, "cap": 3, "unlock": 5, "desc": "Stalls by the gate. Traders and envoys work here, and disciples spend their wages."},
	"library": {"name": "Scripture pavilion", "w": 3, "h": 3, "el": "water", "units": 18, "extra": {}, "cap": 2, "unlock": 8, "desc": "Study builds insight, which steadies breakthroughs."},
	"ancestral": {"name": "Ancestral hall", "w": 3, "h": 3, "el": "earth", "units": 16, "extra": {}, "cap": 2, "unlock": 6, "desc": "Tablets for our dead. Offerings give them peace; they steady the living, speak in dreams, and find the way back sooner."},
	"infirmary": {"name": "Healing house", "w": 3, "h": 2, "el": "wood", "units": 12, "extra": {"herbs": 4}, "cap": 2, "unlock": 6, "desc": "The struck down recover three times as fast, wherever they lie."},
	"forge": {"name": "Forge", "w": 3, "h": 3, "el": "fire", "units": 18, "extra": {"ore": 2}, "cap": 1, "unlock": 7, "desc": "Turns ore into weapons. Set orders in Stores."},
	"loom": {"name": "Armour room", "w": 3, "h": 2, "el": "earth", "units": 14, "extra": {}, "cap": 1, "unlock": 7, "desc": "Turns hides and thread into robes, mail and cloaks."},
	"bank": {"name": "Spirit vault", "w": 3, "h": 3, "el": "metal", "units": 20, "extra": {"ore": 4}, "cap": 1, "unlock": 6, "desc": "People leave spirit stones with us and carry home a note with our qi in it. We lend against heart oaths, and hope that not everybody comes back on one day."},
	"workshop": {"name": "Workshop", "w": 3, "h": 3, "el": "earth", "units": 16, "extra": {}, "cap": 2, "unlock": 5, "desc": "Tea, wine, silk, paper, incense, ironware or porcelain: one craft to a workshop. Hands get better at it, and our seal gets known."},
	"outer": {"name": "Outer court", "w": 4, "h": 3, "el": "earth", "units": 18, "extra": {"rice": 10}, "cap": 0, "unlock": 8, "desc": "Straw mats for eight hands, who farm, haul, cook and sweep so that disciples need not. They eat our rice and want to be paid."},
	"treasury": {"name": "Treasury", "w": 2, "h": 2, "el": "metal", "units": 18, "extra": {"spirit": 4}, "cap": 0, "unlock": 8, "desc": "Thick walls. Thieves and raiders carry off a third as much."},
	"depot": {"name": "Storehouse", "w": 3, "h": 2, "el": "wood", "units": 10, "extra": {}, "cap": 0, "unlock": 3, "desc": "Things are set down here instead of being carried home, and there is a larder, so that nobody crosses the mountain for a meal. Workshops close to it have their material at hand, and two ox carts can stand beside it."},
	"relay": {"name": "Relay station", "w": 3, "h": 2, "el": "wood", "units": 12, "extra": {"rice": 6}, "cap": 0, "unlock": 6, "desc": "Cranes live here and fetch whoever has a long walk ahead, the weary first. With a second station far away, a roc can carry a whole crowd between them."},
	"den": {"name": "Beast garden", "w": 4, "h": 3, "el": "wood", "units": 14, "extra": {"rice": 6}, "cap": 1, "unlock": 9, "desc": "Spirit beasts live here, eggs are kept warm, and those who feel at home guard it."},
	"cell": {"name": "Holding cell", "w": 2, "h": 2, "el": "metal", "units": 12, "extra": {"ore": 2}, "cap": 0, "unlock": 8, "desc": "Keeps three raiders taken alive, dry and fed. Without one there is only the woodshed, and its lock is a joke."},
	"cellar": {"name": "Ice cellar", "w": 2, "h": 2, "el": "water", "units": 12, "extra": {}, "cap": 0, "unlock": 6, "desc": "Food no longer spoils in the heat. Cools whatever stands beside it."},
	"frost": {"name": "Frost chamber", "w": 3, "h": 2, "el": "water", "units": 16, "extra": {"spirit": 4}, "cap": 2, "unlock": 8, "desc": "A hall for sitting in bitter cold. Water laws gather Qi best here, and those who temper the body come for the pain."},
	"kiln": {"name": "Fire chamber", "w": 3, "h": 2, "el": "fire", "units": 16, "extra": {"spirit": 4}, "cap": 2, "unlock": 8, "desc": "A hall over a coal bed. Fire laws gather Qi best here. It warms the rooms beside it all winter."},
	"stage": {"name": "Contest stage", "w": 4, "h": 4, "el": "earth", "units": 24, "extra": {"spirit": 5}, "cap": 2, "unlock": 11, "desc": "Bouts here teach twice as much, and guests spread our name."},
	"teach": {"name": "Teaching hall", "w": 4, "h": 3, "el": "wood", "units": 18, "extra": {"spirit": 2}, "cap": 0, "unlock": 7, "desc": "One speaks here and many listen, and each hears something else. Lines of teachers and pupils begin here, and peaks of their own."},
	"law": {"name": "Discipline hall", "w": 3, "h": 3, "el": "metal", "units": 18, "extra": {"ore": 2}, "cap": 2, "unlock": 8, "desc": "Whoever is accused of something is heard here. The arbiter looks into it, and you judge. Rules are kept better where it stands."},
	"guest": {"name": "Guest court", "w": 4, "h": 3, "el": "wood", "units": 18, "extra": {"spirit": 3}, "cap": 0, "unlock": 9, "desc": "Clean sheets for envoys and hostages of other sects. Now and then somebody here draws a map of our store room."},
	"stars": {"name": "Star terrace", "w": 3, "h": 3, "el": "water", "units": 24, "extra": {"spirit": 12}, "cap": 0, "unlock": 17, "desc": "Somebody watches the sky here at night, reads what is on its way, and can try to change it. In time a gate opens above it."},
	"bell": {"name": "Dawn Bell Tower", "w": 3, "h": 3, "el": "metal", "units": 44, "extra": {"spirit": 10, "ore": 14}, "cap": 0, "unlock": 12, "desc": "A great work in three stages. When it sounds at dawn the whole mountain gets up, and morning practice on the square is worth more."},
	"lamps": {"name": "Pagoda of Ten Thousand Lamps", "w": 3, "h": 3, "el": "fire", "units": 50, "extra": {"spirit": 16}, "cap": 0, "unlock": 14, "desc": "A great work in three stages. One lamp for everybody who ever lived here, lit every evening. People go to bed lighter."},
	"mirror": {"name": "Moon-Catching Pool", "w": 5, "h": 4, "el": "water", "units": 46, "extra": {"spirit": 14}, "cap": 0, "unlock": 13, "desc": "A great work in three stages. Still water that holds the moon. Whoever sits beside it gathers Qi without trying."},
	"swordwall": {"name": "Sword Wall", "w": 5, "h": 3, "el": "earth", "units": 48, "extra": {"spirit": 12, "ore": 10}, "cap": 0, "unlock": 15, "desc": "A great work in three stages. A cliff of our own with one stroke in it from every master. Whoever stands before it learns something."},
	"seasons": {"name": "Garden of Four Seasons", "w": 6, "h": 5, "el": "wood", "units": 46, "extra": {"spirit": 10, "herbs": 20}, "cap": 0, "unlock": 13, "desc": "A great work in three stages. Something is always in flower here, and some of it can be brewed."},
	"altar": {"name": "Thunder altar", "w": 4, "h": 4, "el": "metal", "units": 30, "extra": {"spirit": 12}, "cap": 0, "unlock": 10, "desc": "Where a disciple faces the heavenly tribulation. A better score softens the lightning."},
}

const SEATS := ["hall", "frost", "kiln"]  ## where people sit and gather Qi
const OPEN_AIR := ["field", "garden", "yard", "altar", "den", "stage", "market", "stars", "relay", "mirror", "seasons"]  ## rooms without walls or a roof

static func a_room(type: String) -> String:
	var n: String = ROOMS[type].name.to_lower()
	return ("an " if n[0] in ["a", "e", "i", "o"] else "a ") + n

const LAWS := {
	"greenwood": {"name": "Greenwood Breathing", "el": "wood", "desc": "Wounds close twice as fast."},
	"ember": {"name": "Ember Heart Scripture", "el": "fire", "desc": "Refines pills 50% faster, hits 10% harder."},
	"mountain": {"name": "Still Mountain Canon", "el": "earth", "desc": "20% more health, softer tribulation."},
	"blade": {"name": "White Blade Sutra", "el": "metal", "desc": "Hits 35% harder."},
	"tide": {"name": "Deep Tide Manual", "el": "water", "desc": "Gains insight 40% faster."},
	# Lost, and put together again from torn pages. What they give is added up with their marks, see Laws.
	"herbal": {"name": "Hundred Herb Canon", "el": "wood", "lost": true, "gives": {"brew": 0.3, "pure": 3, "years": 20}, "desc": "Refines pills 30% faster. Pill poison fades sooner, and they live 20 years longer."},
	"crows": {"name": "Three Crow Scripture", "el": "fire", "lost": true, "gives": {"attack": 0.2, "last": 0.2}, "desc": "Hits 20% harder, and 20% more when below half health."},
	"springs": {"name": "Yellow Springs Record", "el": "earth", "lost": true, "gives": {"armor": 0.05, "health": 0.12, "drink": 0.04}, "desc": "Tough as clay, and heals a little with every blow it lands."},
	"rain": {"name": "Sword Rain Canon", "el": "metal", "lost": true, "gives": {"flow": 0.25, "attack": 0.18}, "desc": "Hits 18% harder, and arts come ready a quarter sooner."},
	"mirror": {"name": "Mirror Moon Art", "el": "water", "lost": true, "gives": {"dodge": 5, "insight": 0.3, "calm": 1}, "desc": "Gains insight 30% faster, dodges more, and inner demons fade."},
}

const TRAITS := {
	"diligent": ["Diligent", "Works 25% faster."],
	"dreamer": ["Dreamer", "Gathers Qi 15% faster, works 15% slower."],
	"reckless": ["Reckless", "Hits 20% harder. Breakthroughs 5% less likely."],
	"timid": ["Timid", "Avoids fights unless guarding is their focus."],
	"gluttonous": ["Gluttonous", "Gets hungry 40% faster."],
	"warm": ["Warm", "Makes friends easily."],
	"proud": ["Proud", "Gathers Qi 10% faster, makes rivals easily."],
	"serene": ["Serene", "Calmer mood. Breakthroughs 6% more likely."],
	"hardy": ["Hardy", "20% more health."],
	"curious": ["Curious", "Gains insight 30% faster."],
	"prodigy": ["Prodigy", "Gathers Qi 20% faster, and can write arts of their own from Qi Refining on."],
	"swordheart": ["Sword heart 剑心", "Hits 30% harder. The blade arrives before the thought."],
	"adamant": ["Adamant body 金身", "25% more health, and takes 8% less damage."],
	"stillwater": ["Still water 止水", "Inner demons find nothing to hold, and fade by themselves."],
	"turning": ["The turning wheel 周天", "Qi keeps gathering while they work, eat and sleep, at about a third of the usual pace."],
	"emberear": ["Hears the furnace 丹心", "Pills succeed 20% more often, and refining goes 30% faster."],
	"makerhand": ["Heaven's hand 天工", "What they forge comes out nearly one tier better, and a masterpiece is far likelier."],
	"skyfriend": ["Friend of thunder 雷友", "Tribulation strikes hurt 20% less."],
	"truevoice": ["True voice 真言", "Everyone else at home is in better spirits for hearing them."],
	"longbreath": ["Tortoise breath 龟息", "Lives half as long again."],
	"farsight": ["Sees the road 天眼", "Parties they travel with have odds 12 better."],
	"beastborn": ["Born a beast 妖身", "20% more health. Was a spirit beast once, and still sleeps curled up."],
	"herbborn": ["Born a root 参精", "Afraid of cooks, and never cooks. Everyone at home heals faster, and a rare herb turns up every six days."],
	"treeborn": ["Born a tree 树灵", "Lives six times as long. Never leaves the valley, never cuts wood. Everyone at home gains insight in their shade."],
	"toolborn": ["Born a treasure 器灵", "Hits 15% harder, does not eat, and cannot lie. Sees through anyone who can."],
	"lotusborn": ["Lotus body 莲身", "A body grown from lotus root. Wounds close twice as fast."],
	"twicelived": ["Remembers a life 宿慧", "Has lived before, and remembers it. Qi comes 40% faster until they stand where they once stood."],
}
const RARE_TRAITS := ["prodigy"]  ## never given out by the ordinary roll
const BORN := 11  ## how many of the traits people can be born with. The rest only come with a revelation

const AMBITIONS := {
	"ascend": ["Rise above", "Reach the Foundation realm"],
	"alchemist": ["Master the furnace", "Refine 8 pills"],
	"slayer": ["Shield of the mountain", "Defeat 5 attackers"],
	"friend": ["Find true companions", "Have 2 close friends"],
	"scholar": ["Know the Way", "Reach 60 insight"],
}

## tier: how rare the recipe is, see PILL_TIERS.
const PILLS := {
	"qi": {"name": "Qi gathering pill", "tier": 0, "cost": {"herbs": 3}, "work": 60, "diff": 0, "desc": "Taken before meditating, once a day at most: 30 Qi at once."},
	"heal": {"name": "Mending pill", "tier": 0, "cost": {"herbs": 4}, "work": 60, "diff": 1, "desc": "Taken when badly hurt: restores 60 health."},
	"clarity": {"name": "Clear dew pill", "tier": 1, "cost": {"herbs": 6}, "work": 90, "diff": 2, "desc": "Taken before study, once a day at most: 6 insight."},
	"calm": {"name": "Still heart pill", "tier": 1, "cost": {"herbs": 6, "spirit": 1}, "work": 90, "diff": 3, "desc": "Taken when an inner demon stirs: quiets it by 40."},
	"vigor": {"name": "Tiger marrow pill", "tier": 1, "cost": {"herbs": 5, "hide": 1}, "work": 90, "diff": 3, "desc": "Taken when enemies come: hits 25% harder until the fight is over."},
	"foundation": {"name": "Foundation pill", "tier": 2, "cost": {"herbs": 8, "spirit": 2}, "work": 120, "diff": 3, "desc": "Used in a realm breakthrough: +20% to the odds."},
	"thunder": {"name": "Thunder-ward pill", "tier": 3, "cost": {"herbs": 10, "spirit": 4}, "work": 140, "diff": 5, "desc": "Used at the altar: tribulation strikes hurt 20% less."},
	"gold": {"name": "Core-forming pill", "tier": 3, "cost": {"herbs": 12, "spirit": 5}, "work": 150, "diff": 6, "desc": "Used at the altar in late Foundation: the golden core forms a grade finer."},
	"renewal": {"name": "Bone renewal pill", "tier": 3, "cost": {"herbs": 14, "spirit": 5}, "work": 160, "diff": 6, "desc": "Taken by the scarred: one lasting scar heals."},
}

## The great realms, as every manual names them.
const REALMS := [
	["Mortal", "凡人", "Flesh, breath and rice. The first trickle of Qi is the hardest."],
	["Qi Refining", "炼气", "Nine layers. Qi is drawn in and refined until the body can hold no more."],
	["Foundation", "筑基", "Qi turns to liquid and the body is laid anew. The breakthrough can fail. Everyone chooses a path here."],
	["Golden Core", "金丹", "Nine strikes of heaven, and a core that turns by itself. There are nine grades, and most of the grade is won in the days before."],
	["Nascent Soul", "元婴", "The core opens. Something small and bright sits inside it, and has your face."],
	["Spirit Transformation", "化神", "The soul leaves the body and comes back when it likes."],
	["Void Refining", "炼虚", "The empty places between things turn out not to be empty."],
	["Body Integration", "合体", "Soul and body are one again, and neither can be cut from the other."],
	["Great Vehicle", "大乘", "Nothing under heaven is a match. Only heaven is left."],
	["Crossing Tribulation", "渡劫", "One foot is already through the sky."],
]
## need = Qi to leave the stage. Leaving 3 is a realm breakthrough, leaving 6 is the tribulation.
## Within a stage people climb in thirds: three layers each in Qi Refining, then early, middle and late.
## Everything after the Golden Core is only walked in endless play, and every step of it is a tribulation.
const STAGES := [
	{"name": "Mortal", "realm": 0, "need": 100.0},
	{"name": "Qi Refining, layer 1", "realm": 1, "need": 260.0},
	{"name": "Qi Refining, layer 4", "realm": 1, "need": 420.0},
	{"name": "Qi Refining, layer 7", "realm": 1, "need": 700.0},
	{"name": "Foundation, early", "realm": 2, "need": 1000.0},
	{"name": "Foundation, middle", "realm": 2, "need": 1400.0},
	{"name": "Foundation, late", "realm": 2, "need": 1900.0},
	{"name": "Golden Core", "realm": 3, "need": 2600.0},
	{"name": "Nascent Soul", "realm": 4, "need": 3400.0},
	{"name": "Spirit Transformation", "realm": 5, "need": 4200.0},
	{"name": "Void Refining", "realm": 6, "need": 5000.0},
	{"name": "Body Integration", "realm": 7, "need": 5800.0},
	{"name": "Great Vehicle", "realm": 8, "need": 6600.0},
	{"name": "Crossing Tribulation", "realm": 9, "need": 999999.0},
]
const STEPS := [["early", "初期"], ["middle", "中期"], ["late", "后期"], ["peak", "圆满"]]
## Golden cores, best to worst: the grade, what it adds to gathering Qi from then on, and to attack and health.
const CORES := {
	"Flawless": ["first grade", "一品", 32, 0.2], "Violet": ["second grade", "二品", 26, 0.16], "Radiant": ["third grade", "三品", 20, 0.13],
	"Lustrous": ["fourth grade", "四品", 16, 0.1], "Clear": ["fifth grade", "五品", 12, 0.07], "Bright": ["sixth grade", "六品", 8, 0.05],
	"Dim": ["seventh grade", "七品", 5, 0.03], "Cracked": ["eighth grade", "八品", 2, 0.01], "Clouded": ["ninth grade", "九品", 0, 0.0],
}

const JOBS := ["build", "farm", "cook", "gather", "alchemy", "study", "train", "meditate", "guard", "forge"]
const JOB_NAME := {"build": "Build", "farm": "Farm", "cook": "Cook", "gather": "Gather", "alchemy": "Refine pills", "study": "Study", "train": "Train", "meditate": "Meditate", "guard": "Fight raiders", "forge": "Forge and sew"}
const FOCI := {
	"balanced": {"name": "Balanced", "desc": "Half chores, half practice", "prio": [2, 2, 2, 2, 1, 1, 1, 2, 2, 1]},
	"cultivate": {"name": "Cultivate", "desc": "Meditates and studies whenever possible", "prio": [1, 0, 1, 0, 0, 1, 0, 3, 1, 0]},
	"labor": {"name": "Labour", "desc": "Keeps the sect built, fed and stocked", "prio": [3, 3, 3, 3, 1, 0, 0, 1, 1, 2]},
	"alchemy": {"name": "Craft", "desc": "Tends herbs, refines pills and works the forge first", "prio": [1, 2, 1, 1, 3, 1, 0, 1, 1, 2]},
	"guard": {"name": "Guard", "desc": "Trains to fight and meets raiders first", "prio": [1, 1, 1, 1, 0, 0, 3, 2, 3, 1]},
}

const SCARS := {
	"meridian": ["Cracked meridian", "Gathers Qi 10% slower"],
	"demon": ["Heart demon", "Breakthroughs 8% less likely, mood lower"],
	"limp": ["Old wound", "10% less health"],
}

const NAME_A := ["Lin", "Shen", "Mo", "Qiu", "Yan", "Bai", "Luo", "Tan", "Wei", "Xun", "Gao", "Hua", "Jiang", "Ruan", "Song", "Zhu", "Fang", "Gu", "Han", "He", "Ji", "Lu", "Meng", "Nie", "Pei", "Qin", "Su", "Tao", "Wen", "Xie", "Ye", "Yun", "Zhao", "Zhong", "Duan", "Cheng", "Du", "Fu", "Ning", "Sang"]
const NAME_B := ["Heyu", "Anzhi", "Wuchen", "Suyin", "Tingfeng", "Yunxi", "Kesong", "Ruolan", "Zhiyao", "Haoran", "Minglu", "Qingshi", "Daoxin", "Xueyi", "Feiyan", "Chengwan", "Lanzhi", "Jingxu", "Anran", "Baiyu", "Boyan", "Changqing", "Chenxi", "Chuyun", "Danqiu", "Dongli", "Fanyin", "Fuling", "Fusheng", "Guanlan", "Guiyuan", "Hanshuang", "Hansheng", "Hongye", "Huaijin", "Jiangli", "Jinghong", "Jingyan", "Jiuge", "Junshan", "Lianqiao", "Linchuan", "Lingxi", "Liuyun", "Mingche", "Mingzhu", "Moran", "Muxue", "Nanxing", "Nianci", "Pinghu", "Qianxun", "Qingfeng", "Qinghe", "Qiubai", "Rongyue", "Ruchu", "Shaoyao", "Shihan", "Shouzhuo", "Shuyu", "Sinian", "Songyue", "Suwen", "Taoyao", "Tianqing", "Tingyu", "Wangshu", "Weilan", "Weiming", "Wuyou", "Xiangsi", "Xiaoman", "Xingchen", "Xinghe", "Xiuzhu", "Xuanqing", "Xunzhi", "Yanqiu", "Yaoguang", "Yeqing", "Yichen", "Yinshan", "Yuchi", "Yuheng", "Zhaolu", "Zhiwei", "Zhiyuan", "Zijin", "Ziling"]

## Laid by dragging. `per` tiles cost one unit of `res`.
const FLOORS := {
	"gravel": {"name": "Gravel", "res": "stone", "per": 8},
	"slate": {"name": "Slate", "res": "stone", "per": 4},
	"jade": {"name": "Jade tile", "res": "stone", "per": 3},
	"sand": {"name": "Pale stone", "res": "stone", "per": 4},
	"carpet": {"name": "Red carpet", "res": "wood", "per": 3},
}
const WALL_PER := 2  ## wall tiles per stone
const DECOR := {
	"pagoda": {"name": "Pagoda", "el": "metal", "cost": {"stone": 20, "spirit": 5}},
	"blossom": {"name": "Blossom tree", "el": "wood", "cost": {"wood": 8, "spirit": 2}},
	"lion": {"name": "Stone lion", "el": "earth", "cost": {"stone": 12}},
	"brazier": {"name": "Brazier", "el": "fire", "cost": {"wood": 6, "stone": 4}},
	"basin": {"name": "Lotus basin", "el": "water", "cost": {"stone": 8, "spirit": 1}},
}

## Old places in the valley that disciples visit in their free time.
const WONDERS := {
	"spring": {"name": "The hot spring", "desc": "Rest and health return faster here"},
	"stele": {"name": "The weathered stele", "desc": "Reading it gives insight"},
	"elder": {"name": "The elder tree", "desc": "Sitting beneath it lifts the mood"},
	"shrine": {"name": "The hill shrine", "desc": "Incense for the dead, calm for the living"},
}

## One ladder for everything worth owning or learning.
const GEAR_TIERS := [["Mortal tool", "凡器", "Mortal"], ["Magic artifact", "法器", "Magic"], ["Spirit artifact", "灵器", "Spirit"], ["Dharma treasure", "法宝", "Dharma"], ["Immortal artifact", "仙器", "Immortal"]]
const ART_TIERS := [["Mortal", "凡阶"], ["Yellow", "黄阶"], ["Profound", "玄阶"], ["Earth", "地阶"], ["Heaven", "天阶"]]
const BEAST_TIERS := [["First order", "一阶"], ["Second order", "二阶"], ["Third order", "三阶"], ["Fourth order", "四阶"], ["Fifth order", "五阶"]]
const PILL_TIERS := [["First rank", "一品"], ["Second rank", "二品"], ["Third rank", "三品"], ["Fourth rank", "四品"]]
## Every piece of gear and every art also has a grade inside its tier.
const GRADES := [["low", "下品"], ["middle", "中品"], ["high", "上品"], ["peerless", "极品"]]
const GRADE_MULT := [0.9, 1.0, 1.1, 1.22]  ## kept close, so the poorest piece of one tier still beats the finest of the tier below
const TIER_MULT := [1.0, 1.5, 2.1, 2.9, 4.0]
const TIER_VALUE := [2, 5, 11, 24, 50]  ## in spirit stones

## What can be worn, one of each slot. Numbers are for a mortal tool of middle grade; a charm is never less than a spirit artifact.
const SLOTS := {"weapon": "Weapon", "head": "Headwear", "armor": "Body", "hands": "Hands", "belt": "Belt", "feet": "Feet", "charm": "Treasure", "beast": "Spirit beast"}
const GEAR := {
	"weapon": {
		"sword": {"name": "sword", "attack": 0.12}, "spear": {"name": "spear", "attack": 0.10, "armor": 0.015},
		"hammer": {"name": "hammer", "attack": 0.14, "work": 0.02}, "fan": {"name": "iron fan", "attack": 0.07, "qi": 3}, "flute": {"name": "jade flute", "attack": 0.05, "insight": 0.08, "mood": 1},
		"saber": {"name": "sabre", "attack": 0.125}, "great": {"name": "heavy sword", "attack": 0.12, "armor": 0.01}, "twins": {"name": "twin blades", "attack": 0.12}, "halberd": {"name": "halberd", "attack": 0.11, "armor": 0.01},
		"staff": {"name": "staff", "attack": 0.09, "armor": 0.02}, "axe": {"name": "axe", "attack": 0.125, "work": 0.02}, "whip": {"name": "long whip", "attack": 0.09, "mood": 1}, "bow": {"name": "bow", "attack": 0.07},
		"darts": {"name": "flying darts", "attack": 0.07, "work": 0.02}, "zither": {"name": "zither", "attack": 0.05, "qi": 2, "mood": 1}, "pen": {"name": "judge's brush", "attack": 0.1, "insight": 0.05},
		"parasol": {"name": "parasol", "attack": 0.08, "armor": 0.015, "mood": 1}, "flying": {"name": "flying sword", "attack": 0.08, "qi": 2}},
	"head": {
		"crown": {"name": "crown", "insight": 0.04, "qi": 1}, "helm": {"name": "helm", "armor": 0.014}, "hood": {"name": "bamboo hat", "armor": 0.005, "health": 0.02}},
	"armor": {
		"robe": {"name": "robe", "armor": 0.03, "qi": 3}, "mail": {"name": "scale mail", "armor": 0.06}, "cloak": {"name": "cloak", "armor": 0.03, "health": 0.05},
		"plate": {"name": "bright plate", "armor": 0.072, "work": -0.01}, "silk": {"name": "silk undercoat", "armor": 0.04, "qi": 1.5}, "hide": {"name": "hide coat", "armor": 0.045, "health": 0.025}},
	"hands": {
		"gauntlets": {"name": "gauntlets", "attack": 0.012, "armor": 0.007}, "bracers": {"name": "bracers", "armor": 0.012}, "wraps": {"name": "hand wraps", "attack": 0.018}},
	"belt": {
		"sash": {"name": "silk sash", "qi": 1.2, "mood": 1}, "girdle": {"name": "jade belt", "health": 0.03}, "pouch": {"name": "pouch belt", "work": 0.025}},
	"feet": {
		"boots": {"name": "boots", "armor": 0.007, "work": 0.012}, "shoes": {"name": "cloud shoes", "qi": 1.5}, "sandals": {"name": "straw sandals", "work": 0.015, "mood": 1}},
	"charm": {
		"needle": {"name": "Star Needle", "attack": 0.095}, "mirror": {"name": "Quiet Mirror", "qi": 7}, "bell": {"name": "Cracked Dawn Bell", "mood": 5},
		"scale": {"name": "River Dragon Scale", "armor": 0.057}, "gourd": {"name": "Bottomless Gourd", "work": 0.095}, "brush": {"name": "Brush of Small Truths", "insight": 0.19}, "root": {"name": "Thousand Year Root", "health": 0.12},
		"beads": {"name": "Hundred and Eight Beads", "qi": 4, "mood": 2}, "seal": {"name": "Seal That Turns the Sky", "attack": 0.05, "armor": 0.03}, "pagoda": {"name": "Little Pagoda", "armor": 0.035, "health": 0.05}, "lantern": {"name": "Lamp That Waits Up", "insight": 0.1, "qi": 3},
		"compass": {"name": "South-Pointing Spoon", "work": 0.05, "insight": 0.09}, "pendant": {"name": "Half a Jade Ring", "mood": 3, "health": 0.05}, "rope": {"name": "Rope for Immortals", "attack": 0.06, "work": 0.03}},
	"beast": {
		"wolf": {"name": "ash wolf", "attack": 0.06, "health": 0.03}, "lynx": {"name": "mist lynx", "attack": 0.08}, "boar": {"name": "stone boar", "work": 0.06, "armor": 0.02},
		"crane": {"name": "snow crane", "qi": 5, "mood": 1}, "tortoise": {"name": "ink tortoise", "armor": 0.04, "insight": 0.05}},
}
## Beasts there is only one of. See Relics.
const GREAT := {"dragon": {"name": "dragon", "attack": 0.08, "armor": 0.02}, "fox": {"name": "fox", "qi": 6, "mood": 2, "insight": 0.04}, "bird": {"name": "vermilion bird", "health": 0.07, "qi": 3}}
const STAT := {"attack": "Hits %d%% harder", "armor": "Takes %d%% less damage", "health": "%d%% more health", "qi": "Gathers Qi %d%% faster", "work": "Works %d%% faster", "insight": "Gains insight %d%% faster", "mood": "Mood +%d"}
## The word in a thing's name is its element. The first few of each are older than the elements, and old saves are read by them.
const GEAR_WORDS := {
	"weapon": {"wood": ["Wind", "Weeping", "Thousand Leaf", "Willow"], "fire": ["Ember", "Red Lantern", "Cinder", "Sunward"], "earth": ["Patient", "Nameless", "Yellow Clay", "Buried"],
		"metal": ["Widow", "Thunder", "Cold Edge", "Falling Star"], "water": ["Frost", "Heron", "Moonlit", "Ninth Wave"]},
	"armor": {"wood": ["Pine", "Orchard", "Moss"], "fire": ["Ashen", "Lantern", "Smoulder"], "earth": ["Stubborn", "Quiet", "Terrace"], "metal": ["Evening", "Ninefold", "Autumn"], "water": ["Cloud", "Tide", "Still Lake"]},
}
## Every place on the body borrows the words of a robe.
static func words_for(slot: String) -> Dictionary: return GEAR_WORDS["weapon" if slot == "weapon" else "armor"]
## Charms and beasts are what they are, whoever finds them.
const KIND_EL := {"needle": "metal", "mirror": "water", "bell": "fire", "scale": "water", "gourd": "earth", "brush": "wood", "root": "wood", "beads": "wood", "seal": "earth", "pagoda": "metal", "lantern": "fire", "compass": "metal", "pendant": "water", "rope": "earth", "wolf": "fire", "lynx": "wood", "boar": "earth", "crane": "metal", "tortoise": "water"}
## The things there is only one of, by their power. The empty book takes the element of its reader.
const POWER_EL := {"first": "water", "stagger": "earth", "gate": "metal", "wind": "wood", "song": "water", "nine": "metal", "eel": "water", "shadow": "earth", "wake": "fire", "line": "wood", "cup": "earth", "bone": "water",
	"dragon": "wood", "fox": "earth", "bird": "fire", "cauldron": "fire", "banner": "earth", "hours": "water", "seed": "wood", "book": "any"}
const BEAST_NAMES := ["Dumpling", "Biscuit", "Thunder", "Old Sock", "Pepper", "Moss", "Button", "Radish", "Plum", "Trouble"]

## What a forging costs. fine: extra spirit stones for a chance at a higher tier.
const CRAFT := {
	"weapon": {"name": "Weapons", "room": "forge", "cost": {"ore": 3, "wood": 3}, "work": 110},
	"armor": {"name": "Armour", "room": "loom", "cost": {"hide": 2, "wood": 2}, "work": 110},
}
const FINE := [["Plain work", 0, "Quick and cheap"], ["Fine work", 2, "2 spirit stones each, one tier better on average"], ["Masterwork", 6, "6 spirit stones each, two tiers better on average"]]

## The active power inside a form. {p} grows with tier and mastery.
const POWERS := {
	"strike": ["Heavy blow", "One blow worth %d%% of a normal hit", "Fist"], "sweep": ["Sweep", "Hits everyone near for %d%% of a normal hit", "Blade"],
	"bolt": ["Flying light", "Strikes from six tiles away for %d%%", "Finger"], "ward": ["Ward", "A shield worth %d%% of their health", "Bell"],
	"mend": ["Mending palm", "Heals the most wounded friend near by %d%% of the healer's health", "Palm"], "step": ["Ghost step", "Slips the next blows, %d%% of the time", "Step"],
	"roar": ["Roar", "Stuns everyone near, %d%% as long as a breath", "Roar"],
	"pierce": ["Run through", "Goes through the first and into whoever stands behind, for %d%% of a normal hit", "Spear"], "flurry": ["Flurry", "Three blows, each worth %d%% of a normal hit", "Sword"],
	"seal": ["Sealed point", "Hits for %d%% of a normal hit, and they cannot move for a breath", "Needle"], "drain": ["Drain", "Hits for %d%% of a normal hit, and a third of it comes back as health", "Breath"],
	"circle": ["Circle", "Everyone near stands behind a shield worth %d%% of their health", "Circle"],
}

## Chosen once, on reaching Foundation.
const PATHS := {
	"sword": {"name": "The Sword Path", "attack": 0.25, "desc": "Hits 25% harder and learns to fight twice as fast. The world becomes a series of openings."},
	"cauldron": {"name": "The Cauldron Path", "work": 0.3, "desc": "Works 30% faster. Pills, blades and robes come out better."},
	"heart": {"name": "The Heart Path", "insight": 0.4, "desc": "Insight grows 40% faster, lessons teach twice as much, and inner demons find little to hold."},
	"body": {"name": "The Mountain Body", "health": 0.35, "armor": 0.06, "desc": "35% more health and harder skin. Lightning is only weather."},
	"crooked": {"name": "The Crooked Path", "qi": 35, "attack": 0.1, "desc": "Qi comes 35% faster and blows land harder, but an inner demon grows every day, and loyalty wears thin."},
}
const RANKS := ["Outer disciple", "Inner disciple", "Core disciple", "Elder"]
const RANK_STAGE := [0, 1, 4, 5]  ## the stage at which someone has earned each rank
const YEAR := SEASON_DAYS * DAY  ## a season on the mountain counts as a year of a life
const LIFESPAN := [80, 120, 200, 500, 1000, 2000, 3000, 5000, 9000, 99999]

const HARD := [["Gentle", "Fewer, weaker enemies, and the first of them on day 9. The gate can fall four times."], ["True", "Thin stores, and an attack on day 6. People can be lost. The gate can fall twice, and the third time ends it."], ["Merciless", "Raiders look for your weak spot, rice goes bad, and winter kills. The gate can fall once."]]

const NODES := {
	"tree": {"name": "Tree", "res": "wood", "yield": 6, "work": 30, "regrow": 12},
	"boulder": {"name": "Boulder", "res": "stone", "yield": 5, "ore": 1, "work": 36, "regrow": 14},
	"crystal": {"name": "Spirit crystal", "res": "spirit", "yield": 2, "work": 50, "regrow": 8},
}
