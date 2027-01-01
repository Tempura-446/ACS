class_name Arms
## The hundred arms 百兵谱. Weapons that fight in their own way, armour for every part of the body, what a piece is made
## of, what is written on it, and what a long life in one hand does to it. Its chances are its own: g.arms carries a rng.

const BODY := ["head", "armor", "hands", "belt", "feet"]  ## what the loom makes
const WORN := ["weapon", "head", "armor", "hands", "belt", "feet", "charm"]

## How each family fights. hit and cool: weight and pace of a blow (10 is an arm's own pace). reach in tiles.
const MANNER := {
	"sword": {"han": "剑", "hit": 1.0, "cool": 10, "crit": 6.0, "text": "Finds the gap: critical blows +6%"},
	"saber": {"han": "刀", "hit": 1.0, "cool": 10, "bleed": 0.25, "text": "One blow in four leaves a wound that goes on bleeding"},
	"great": {"han": "重剑", "hit": 1.5, "cool": 15, "stop": 0.25, "text": "Slow and terrible. One blow in four knocks them out of step"},
	"twins": {"han": "双刃", "hit": 0.68, "cool": 7, "crit": 3.0, "text": "Two edges, no pause between them"},
	"spear": {"han": "枪", "hit": 1.0, "cool": 10, "reach": 2.1, "text": "Reaches past a friend's shoulder"},
	"halberd": {"han": "戟", "hit": 1.1, "cool": 12, "reach": 2.1, "wide": 0.3, "text": "Three blows in ten also catch whoever stands beside"},
	"staff": {"han": "棍", "hit": 0.9, "cool": 9, "stop": 0.18, "reach": 1.9, "text": "Quick at both ends. One blow in five knocks them out of step"},
	"axe": {"han": "斧", "hit": 1.12, "cool": 11, "split": 0.3, "text": "Hits a third harder while they are still fresh"},
	"hammer": {"han": "锤", "hit": 1.1, "cool": 12, "stop": 0.3, "text": "Three blows in ten knock them out of step"},
	"whip": {"han": "鞭", "hit": 0.9, "cool": 10, "reach": 2.6, "slow": 3, "text": "Reaches far, and every blow makes them slower"},
	"bow": {"han": "弓", "hit": 1.15, "cool": 13, "reach": 5.5, "text": "Strikes from five tiles away"},
	"darts": {"han": "暗器", "hit": 0.66, "cool": 8, "reach": 4.0, "bleed": 0.4, "text": "Strikes from four tiles away. Two in five are poisoned"},
	"fan": {"han": "扇", "hit": 1.0, "cool": 10, "reach": 3.0, "text": "Its wind reaches three tiles"},
	"flute": {"han": "笛", "hit": 1.0, "cool": 10, "reach": 3.2, "text": "Its notes reach three tiles, through any armour of nerves"},
	"zither": {"han": "琴", "hit": 0.8, "cool": 11, "reach": 3.6, "wide": 0.5, "text": "Every second chord also finds whoever stands beside"},
	"pen": {"han": "笔", "hit": 0.95, "cool": 9, "still": 0.1, "text": "Strikes at the points. One blow in ten holds them still for a breath"},
	"parasol": {"han": "伞", "hit": 0.9, "cool": 10, "reach": 1.9, "guard": 0.14, "text": "Turns one blow in seven aside"},
	"flying": {"han": "飞剑", "hit": 0.85, "cool": 10, "reach": 5.0, "sense": 0.02, "text": "Flies five tiles, and hits 2% harder for each point of Qi Sense"},
}

## What a piece can be made of, beside plain ore and hide. for: which places it suits.
const STUFF := {
	"cold": {"name": "cold iron", "han": "寒铁", "for": ["weapon", "hands"], "el": "water", "plus": {"crit": 2.0}, "text": "Never takes the warmth of the hand"},
	"copper": {"name": "red copper", "han": "赤铜", "for": ["weapon", "belt"], "el": "fire", "plus": {"attack": 0.02}, "text": "Glows a little before a fight"},
	"meteor": {"name": "fallen iron", "han": "陨铁", "for": ["weapon", "head"], "el": "metal", "plus": {"attack": 0.025}, "text": "It fell a long way, and hits like it"},
	"mystic": {"name": "dark gold", "han": "玄金", "for": ["armor", "head", "hands"], "el": "metal", "plus": {"armor": 0.008}, "text": "Heavy to lift, hard to argue with"},
	"thunder": {"name": "thunderstruck wood", "han": "雷击木", "for": ["weapon", "belt"], "el": "wood", "plus": {"trib": 1.5}, "text": "Lightning has been here once and remembers"},
	"ironwood": {"name": "ironwood", "han": "铁桦木", "for": ["weapon", "feet"], "el": "wood", "plus": {"health": 0.015}, "text": "Sinks in water, and does not burn"},
	"bone": {"name": "old beast bone", "han": "荒兽骨", "for": ["weapon", "armor", "head"], "el": "earth", "plus": {"health": 0.018}, "text": "Whatever it belonged to died angry"},
	"horn": {"name": "dragon-fish horn", "han": "蛟角", "for": ["weapon", "hands", "head"], "el": "water", "plus": {"last": 0.05}, "text": "Fights hardest with its back to a wall"},
	"icesilk": {"name": "ice silk", "han": "冰蚕丝", "for": ["armor", "belt", "hands"], "el": "water", "plus": {"qi": 1.2}, "text": "Ten years of a cold and patient worm"},
	"spider": {"name": "cliff spider silk", "han": "崖蛛丝", "for": ["armor", "feet", "belt"], "el": "wood", "plus": {"dodge": 1.0}, "text": "Weighs nothing and forgives nothing"},
	"firefeather": {"name": "sunbird down", "han": "阳雀羽", "for": ["armor", "feet", "head"], "el": "fire", "plus": {"heal": 0.08}, "text": "Warm on the coldest night"},
	"clay": {"name": "star clay", "han": "星壤", "for": ["feet", "belt", "armor"], "el": "earth", "plus": {"work": 0.015}, "text": "Dug where a star went in"},
}

## Inscriptions 铭文. slots: where they may stand; nothing means anywhere.
const WORDS := {
	"keen": {"name": "Keen", "han": "锋", "slots": ["weapon"], "plus": {"attack": 0.022}},
	"mercy": {"name": "No Mercy", "han": "破", "slots": ["weapon", "hands"], "plus": {"crit": 2.5}},
	"dawn": {"name": "First Light", "han": "晓", "slots": ["weapon"], "plus": {"first": 0.18}},
	"wall": {"name": "Back to the Wall", "han": "绝", "slots": ["weapon", "head"], "plus": {"last": 0.07}},
	"wave": {"name": "Wave after Wave", "han": "涛", "slots": ["weapon"], "plus": {"wide": 0.14}},
	"thirst": {"name": "Thirsty", "han": "饮", "slots": ["weapon"], "plus": {"drink": 0.012}},
	"stone": {"name": "Standing Stone", "han": "磐", "slots": ["head", "armor", "hands", "belt", "feet"], "plus": {"armor": 0.007}},
	"pine": {"name": "Old Pine", "han": "松", "slots": ["head", "armor", "hands", "belt", "feet"], "plus": {"health": 0.018}},
	"bramble": {"name": "Bramble", "han": "棘", "slots": ["armor", "hands"], "plus": {"thorns": 0.04}},
	"bellies": {"name": "Full Granary", "han": "廪", "slots": ["belt"], "plus": {"hunger": 0.05}},
	"swallow": {"name": "Swallow", "han": "燕", "slots": ["feet", "armor"], "plus": {"dodge": 1.4}},
	"road": {"name": "Long Road", "han": "行", "slots": ["feet", "belt"], "plus": {"find": 0.05}},
	"spring": {"name": "Hidden Spring", "han": "泉", "slots": [], "plus": {"qi": 1.1}},
	"lamp": {"name": "Night Lamp", "han": "烛", "slots": ["head", "charm"], "plus": {"insight": 0.03}},
	"smile": {"name": "Good Company", "han": "怡", "slots": ["head", "belt", "charm"], "plus": {"mood": 1.0}},
	"ox": {"name": "Willing Ox", "han": "勤", "slots": ["hands", "feet", "belt"], "plus": {"work": 0.02}},
	"willow": {"name": "Willow Water", "han": "柳", "slots": ["armor", "charm", "belt"], "plus": {"heal": 0.1}},
	"river": {"name": "Quick River", "han": "疾", "slots": ["weapon", "hands"], "plus": {"flow": 0.04}},
	"door": {"name": "Shut Door", "han": "阖", "slots": ["armor", "head"], "plus": {"ward": 0.03}},
	"still": {"name": "Still Water", "han": "静", "slots": ["charm", "head"], "plus": {"calm": 0.25}},
	"sky": {"name": "Asks the Sky", "han": "霄", "slots": ["head", "armor", "charm"], "plus": {"trib": 1.2}},
	"crane": {"name": "Crane's Years", "han": "鹤", "slots": ["charm", "belt"], "plus": {"years": 4}},
	"clean": {"name": "Clean Hands", "han": "净", "slots": ["hands", "charm"], "plus": {"pure": 0.4}},
	"ladder": {"name": "One More Step", "han": "登", "slots": ["feet", "charm"], "plus": {"break": 1.0}},
}

## Pieces made to be worn together 套装. What two, three and five of them give.
const SETS := {
	"farmer": {"name": "Eight Hundred Terraces", "han": "千畴", "el": "earth", "two": {"work": 0.03}, "three": {"health": 0.05}, "five": {"hunger": 0.2, "armor": 0.02}, "text": "What the first farmers of the red hills were buried in"},
	"gate": {"name": "Those Who Kept the Gate", "han": "守关", "el": "earth", "two": {"armor": 0.01}, "three": {"thorns": 0.1}, "five": {"ward": 0.15, "armor": 0.015}, "text": "Forty soldiers, one pass, one winter"},
	"crane": {"name": "Snow Crane", "han": "雪羽", "el": "water", "two": {"dodge": 2.0}, "three": {"qi": 3.0}, "five": {"dodge": 5.0, "crit": 4.0}, "text": "White on white. One sees the eyes first"},
	"tide": {"name": "Night Ferry", "han": "夜渡", "el": "water", "two": {"qi": 2.0}, "three": {"heal": 0.3}, "five": {"drink": 0.04, "qi": 4.0}, "text": "The ferrymen never say who gave them these"},
	"ember": {"name": "Ember Watch", "han": "守烬", "el": "fire", "two": {"attack": 0.02}, "three": {"last": 0.15}, "five": {"attack": 0.05, "rise": 1}, "text": "They sit by a fire that must not go out"},
	"bride": {"name": "Red Procession", "han": "红妆", "el": "fire", "two": {"mood": 2.0}, "three": {"wide": 0.25}, "five": {"attack": 0.05, "mood": 4.0}, "text": "Sewn for a wedding that became a battle"},
	"orchard": {"name": "Hundred Herbs", "han": "百草", "el": "wood", "two": {"heal": 0.25}, "three": {"pure": 1.5}, "five": {"health": 0.08, "years": 30}, "text": "Every pocket still smells of something bitter"},
	"scholar": {"name": "Ten Years at a Window", "han": "寒窗", "el": "wood", "two": {"insight": 0.05}, "three": {"qi": 3.0}, "five": {"insight": 0.12, "break": 4.0}, "text": "Patched at the elbows, by moonlight"},
	"verdict": {"name": "The Level Verdict", "han": "天衡", "el": "metal", "two": {"crit": 2.0}, "three": {"attack": 0.03}, "five": {"crit": 6.0, "first": 0.4}, "text": "Judges wore it, and so did those who came for judges"},
	"wake": {"name": "Awake at Dawn", "han": "闻鸡", "el": "metal", "two": {"flow": 0.06}, "three": {"attack": 0.03}, "five": {"flow": 0.15, "work": 0.06}, "text": "For people who are already training when the cock crows"},
}

## Fifty pieces with a name of their own. One of each, somewhere: [slot, kind, element, tier, inscriptions, what is told of it].
const FAMED := {
	"plumrain": ["Plum Rain", "梅雨", "weapon", "sword", "water", 3, ["mercy", "spring"], "It was made in the wet month and has never been quite dry."],
	"evenfall": ["Evenfall", "薄暮", "weapon", "sword", "metal", 2, ["dawn"], "Its owner fought only at dusk, so as to be home for supper."],
	"secondthought": ["Second Thought", "三思", "weapon", "sword", "earth", 2, ["wall"], "Drawn slowly on purpose."],
	"butcher": ["The Honest Butcher", "庖丁", "weapon", "saber", "fire", 2, ["keen"], "Nineteen years of oxen, and the edge like new."],
	"autumnriver": ["Autumn River", "秋水", "weapon", "saber", "water", 3, ["keen", "thirst"], "Leaves that touch it upstream arrive in two halves."],
	"redletter": ["Red Letter", "朱批", "weapon", "saber", "metal", 3, ["wall", "keen"], "A magistrate's, from the days when they signed in person."],
	"threshold": ["Threshold", "门槛", "weapon", "great", "earth", 3, ["wall", "dawn"], "Two people carry it in. One carries it out."],
	"noedge": ["No Edge at All", "无锋", "weapon", "great", "metal", 4, ["dawn", "mercy", "keen"], "Great skill needs no cleverness, and this one has none."],
	"mandarins": ["Mandarin Ducks", "鸳鸯", "weapon", "twins", "fire", 2, ["river"], "Lost separately twice. They found each other both times."],
	"swallows": ["Swallows Before Rain", "双燕", "weapon", "twins", "wood", 3, ["river", "mercy"], "They fly low, and then it pours."],
	"pearblossom": ["Pear Blossom", "梨花", "weapon", "spear", "metal", 3, ["wave", "keen"], "One sees the petals. Nobody sees the point."],
	"longroadhome": ["The Long Way Round", "迢迢", "weapon", "spear", "earth", 2, ["wall"], "It has been to every border and come back from each."],
	"firsttooth": ["First Tooth", "乳虎", "weapon", "spear", "fire", 1, ["dawn"], "A boy of twelve held a bridge with it."],
	"paintedsky": ["Painted Halberd", "画戟", "weapon", "halberd", "fire", 4, ["wave", "keen", "wall"], "The best fighter under heaven, and the worst friend, carried it."],
	"crescent": ["Crescent over the Pass", "关月", "weapon", "halberd", "metal", 2, ["wave"], "It hung in a gatehouse for ninety years, and swung by itself on some nights."],
	"wishing": ["As One Wishes", "如意", "weapon", "staff", "metal", 4, ["river", "keen", "mercy"], "It was a pillar once, and got bored."],
	"doorbar": ["The Kitchen Monk's Pole", "烧火棍", "weapon", "staff", "fire", 2, ["river"], "Black at one end from forty years under a pot."],
	"greenbamboo": ["Green Bamboo", "打狗", "weapon", "staff", "wood", 3, ["mercy", "river"], "Handed from beggar to beggar. No dog has ever forgiven it."],
	"threestrokes": ["Three Strokes", "三板", "weapon", "axe", "earth", 2, ["dawn"], "Its owner knew three moves. Nobody stayed for a fourth."],
	"skyopener": ["Sky Opener", "开山", "weapon", "axe", "metal", 4, ["keen", "dawn", "wave"], "There used to be a mountain in the way."],
	"moonwood": ["The Moon's Woodcutter", "伐桂", "weapon", "axe", "wood", 3, ["thirst", "wall"], "The tree always heals. So does whoever swings it."],
	"twinmelons": ["Winter Melon", "瓮金", "weapon", "hammer", "metal", 3, ["wall", "keen"], "Carried by a thin young man whom nobody moved."],
	"morningdrum": ["Morning Drum", "晨鼓", "weapon", "hammer", "fire", 2, ["dawn"], "A temple woke to it. So did the bandits."],
	"ninedragons": ["Nine Dragon Tail", "九节", "weapon", "whip", "water", 3, ["wave", "river"], "Nine joints, nine opinions."],
	"oxherd": ["The Oxherd's Whip", "牧牛", "weapon", "whip", "wood", 1, ["river"], "It never touched the ox."],
	"suntaker": ["Sun Taker", "落日", "weapon", "bow", "fire", 4, ["dawn", "mercy", "keen"], "There used to be more suns."],
	"wildgoose": ["Goose Feather", "惊鸿", "weapon", "bow", "metal", 3, ["mercy", "keen"], "The goose fell before the string was let go."],
	"huntress": ["The Huntress of Ash Hill", "灰岭", "weapon", "bow", "wood", 2, ["keen"], "Every notch is a winter that somebody ate through."],
	"stormneedles": ["Pear Rain Needles", "暴雨", "weapon", "darts", "water", 4, ["mercy", "river", "wave"], "Twenty-seven at once. It has been counted only from the inside."],
	"oldcoins": ["Eleven Old Coins", "十一钱", "weapon", "darts", "metal", 2, ["mercy"], "There were twelve. One paid for a drink."],
	"plantain": ["Plantain Leaf", "芭蕉", "weapon", "fan", "wood", 4, ["wave", "spring", "river"], "One wave for wind, two for rain, three to be left alone."],
	"nocomment": ["No Comment", "莫谈", "weapon", "fan", "metal", 2, ["spring"], "Written on both sides, and it answers both kinds of question."],
	"fallingplums": ["Plums Fall in the River City", "落梅", "weapon", "flute", "water", 3, ["spring", "wave"], "Whoever hears it thinks of a house they no longer have."],
	"mountainstream": ["High Mountain, Running Water", "高山", "weapon", "zither", "water", 3, ["spring", "wave"], "One friend understood it. When they died, the player broke the strings. Someone mended them."],
	"charredtail": ["Charred Tail", "焦尾", "weapon", "zither", "fire", 4, ["wave", "spring", "wall"], "Pulled out of a cooking fire by a man who heard the wood sing."],
	"lifeanddeath": ["Book-keeper of the Dead", "判官", "weapon", "pen", "earth", 3, ["mercy", "keen"], "It crosses out names. The ink is patient."],
	"flyingwhite": ["Flying White", "飞白", "weapon", "pen", "metal", 2, ["river"], "The strokes where the brush runs dry are the deep ones."],
	"rainbridge": ["Broken Bridge", "断桥", "weapon", "parasol", "water", 3, ["spring", "river"], "Lent to a stranger in the rain, who came back a thousand years later to return it."],
	"qingping": ["Tip of the Green Reed", "青萍", "weapon", "flying", "wood", 3, ["mercy", "spring"], "Great winds begin here, they say, and point at it."],
	"sixteen": ["The Sixteenth Night", "既望", "weapon", "flying", "metal", 4, ["mercy", "keen", "spring"], "A full moon is for poets. The night after is for this."],
	"phoenixwing": ["Phoenix Wings", "凤翅", "head", "helm", "fire", 3, ["wall", "stone"], "A general wore it at the front, where everybody could see."],
	"notofficial": ["The Hat He Handed Back", "挂冠", "head", "crown", "wood", 2, ["lamp"], "He hung it on the gate and went home to his chrysanthemums."],
	"coldriver": ["Alone on the Cold River", "寒江", "head", "hood", "water", 3, ["still", "sky"], "An old man fished in the snow under it, and caught the snow."],
	"goldthread": ["Gold Thread Coat", "金缕", "armor", "silk", "metal", 4, ["door", "swallow", "stone"], "Thinner than a letter. No letter has ever stopped a spear."],
	"rattan": ["The Coat That Floats", "藤甲", "armor", "hide", "wood", 3, ["pine", "swallow"], "Good against everything but fire. Ask three thousand people."],
	"brightlight": ["Bright Light", "明光", "armor", "plate", "metal", 3, ["stone", "door"], "At noon nobody can look at whoever wears it."],
	"ironpalms": ["Iron Sand Palms", "铁砂", "hands", "gauntlets", "earth", 2, ["ox"], "Three years in a bucket of hot sand, and then these."],
	"thousandmiles": ["Thousand Miles before Supper", "神行", "feet", "boots", "wood", 3, ["swallow", "road"], "Two charms are sewn into the soles. Do not take them off while they run."],
	"cloudclimber": ["Cloud Climbers", "步云", "feet", "shoes", "water", 4, ["swallow", "ladder", "spring"], "The last step is always the one that is not there."],
	"drunkenbelt": ["Nine Rings", "蹀躞", "belt", "pouch", "earth", 3, ["road", "bellies"], "A knife, a flint, a whetstone, and six more things for places without a shop."],
}

const TEMPER := [3, 5, 7, 8, 9]  ## how far each tier can be tempered 淬炼
const CHANCE := [100, 96, 88, 80, 70, 60, 50, 42, 34]
const HAND := [[0, "Clumsy with it", "生疏"], [20, "Knows it", "入门"], [45, "At home with it", "纯熟"], [75, "Part of the arm", "化境"]]
const WAKE := 40  ## days in one hand before a piece begins to have opinions
const SOULS := ["Little Ache", "Old Third", "Quiet", "Plum Stone", "Not Yet", "Sparrow", "Uncle Rust", "Nine Lives", "Hush", "Winter Radish", "Knot", "Moth", "Second Bowl", "Ember", "Grandfather Cough", "Loose Thread"]

static func fresh(g: Dictionary) -> void:
	if not g.has("arms"): g.arms = {"rng": hash(int(g.seed) * 101 + 4201) & 0xffffffff, "seen": {}, "famed": [], "stuff": {}, "use": "any", "set": "", "sets": []}
	if g.smith.get("part", "") == "": g.smith.part = "any"
	for d: Dictionary in Person.everyone(g):
		if not d.has("arms"): d.arms = {}

# --- what a piece is ---

## Anything the forge or the loom could have made: no relics, no beasts, no books, no woken pots.
static func plain(it: Dictionary) -> bool:
	return it.get("slot", "") in ["weapon"] + BODY and not it.get("unique", "") and not Essence.is_one(it) and not Fabao.is_one(it)

static func family(slot: String) -> String:
	return "armor" if slot in BODY else slot

static func room_for(tier: int) -> int:
	return [0, 1, 2, 3, 3][tier]

## Somewhere a piece turns up. pick draws once from the world's luck, as before; everything else is our own.
static func roll(g: Dictionary, slot: String, tier: int, maker := "", grade := -1, el := "") -> Dictionary:
	var place := slot
	if slot == "armor" and g.has("arms") and Rng.chance(g.arms, 0.55): place = Rng.pick(g.arms, ["head", "hands", "belt", "feet"])
	var it := Items.make(g, place, Rng.pick(g, Data.GEAR[place].keys()), tier, maker, grade, el)
	return dress(g, it)

## Which part of the body the loom sews for next: what the most people lack, unless we asked for one.
static func next_place(g: Dictionary, slot: String) -> String:
	if slot != "armor" or not g.has("arms"): return slot
	var part: String = g.smith.get("part", "any")
	if part in BODY: return part
	var best := "armor"
	var most := -1.0
	for p: String in BODY:
		var bare: float = g.disciples.filter(func(d: Dictionary) -> bool: return not d.gear.has(p)).size() - g.vault.filter(func(it: Dictionary) -> bool: return it.slot == p).size() * 2.0 + (2.5 if p == "armor" else 0.0)
		if bare > most:
			most = bare
			best = p
	return best

## Of a shape somebody chose.
static func dress(g: Dictionary, it: Dictionary) -> Dictionary:
	if not g.has("arms") or it.slot == "beast": return it
	var luck: Dictionary = g.arms
	see(g, it)
	if it.slot == "charm" or not plain(it): return _write_all(g, it) if it.slot == "charm" and Rng.chance(luck, 0.5) else it
	if it.tier >= 2 and not it.maker and Rng.chance(luck, 0.05 + 0.02 * it.tier):
		var f := unknown(g, it.slot)
		if f: return famous(g, f, it)
	if it.tier >= 1 and not it.maker and Rng.chance(luck, 0.3):
		var fits: Array = STUFF.keys().filter(func(k: String) -> bool: return it.slot in STUFF[k].for)
		it.stuff = Rng.pick(luck, fits)
	if it.tier >= 1 and it.slot in BODY and not it.maker and Rng.chance(luck, 0.34): _mark(g, it, Rng.pick(luck, SETS.keys()))
	return _write_all(g, it)

static func _mark(g: Dictionary, it: Dictionary, s: String) -> void:
	it.set = s
	it.el = SETS[s].el
	it.name = "%s %s" % [SETS[s].name, Data.GEAR[it.slot][it.kind].name]
	if s not in g.arms.sets: g.arms.sets.append(s)

static func _write_all(g: Dictionary, it: Dictionary) -> Dictionary:
	it.words = []
	for i in room_for(it.tier): if Rng.chance(g.arms, 0.55): it.words.append(Rng.pick(g.arms, fitting(it)))
	return it

## Inscriptions that suit its place and are not on it yet.
static func fitting(it: Dictionary) -> Array:
	return WORDS.keys().filter(func(k: String) -> bool: return (WORDS[k].slots.is_empty() or it.slot in WORDS[k].slots) and k not in it.get("words", []))

# --- the fifty ---

static func unknown(g: Dictionary, slot: String) -> String:
	var free: Array = FAMED.keys().filter(func(k: String) -> bool: return FAMED[k][2] == slot and k not in g.arms.famed and k != Hunt.now(g).get("k", ""))
	return Rng.pick(g.arms, free) if free else ""

## A piece becomes one of the fifty.
static func famous(g: Dictionary, k: String, it: Dictionary) -> Dictionary:
	var f: Array = FAMED[k]
	it.merge({"famed": k, "name": f[0], "slot": f[2], "kind": f[3], "el": f[4], "tier": f[5], "grade": 3, "words": f[6].filter(func(w: String) -> bool: return WORDS.has(w))}, true)
	it.erase("stuff")
	g.arms.famed.append(k)
	see(g, it)
	return it

static func see(g: Dictionary, it: Dictionary) -> void:
	if g.has("arms") and Data.GEAR.get(it.slot, {}).has(it.kind): g.arms.seen[it.kind] = true

# --- what it gives ---

## Tempering lifts it, dents hold it back, and a spirit helps whoever it knows.
static func edge(it: Dictionary, d := {}) -> float:
	return (1.0 + 0.035 * it.get("forged", 0)) * (1.0 - 0.08 * it.get("nick", 0)) * (1.1 if awake(it, d) else 1.0) * Pact.edge(it, d)

static func awake(it: Dictionary, d: Dictionary) -> bool:
	return it.get("soul", "") != "" and not d.is_empty() and it.get("friend", -1) == d.get("id", -2)

## Stats beyond its shape. Numbers like attack grow with the piece; deeds do not grow as fast.
static func extra(it: Dictionary, d := {}) -> Dictionary:
	var out := {}
	var add := func(plus: Dictionary) -> void:
		for k: String in plus: out[k] = out.get(k, 0.0) + plus[k] * (sqrt(Data.TIER_MULT[it.tier]) if k not in ["rise"] else 1.0)
	for w: String in it.get("words", []): add.call(WORDS[w].plus)
	if it.get("stuff", ""): add.call(STUFF[it.stuff].plus)
	if it.has("water"): add.call(Smithy.WATER[it.water][4])
	return out

## How many pieces of each set someone wears.
static func worn_sets(d: Dictionary) -> Dictionary:
	var n := {}
	for it: Dictionary in d.get("gear", {}).values(): if it.get("set", ""): n[it.set] = n.get(it.set, 0) + 1
	return n

## Sets that woke, and a hand that knows its weapon. For Arts.tally.
static func sums(d: Dictionary) -> Dictionary:
	var out := {}
	var n := worn_sets(d)
	for s: String in n:
		for x: Array in [[2, "two"], [3, "three"], [5, "five"]]:
			if n[s] >= x[0]: for k: String in SETS[s][x[1]]: out[k] = out.get(k, 0.0) + SETS[s][x[1]][k]
	var w: Dictionary = d.get("gear", {}).get("weapon", {})
	if w: out.attack = out.get("attack", 0.0) + skill(d, w.kind) * 0.0012
	return out

static func set_text(s: String, n: int) -> Array:
	return [[2, "two"], [3, "three"], [5, "five"]].map(func(x: Array) -> Array: return [n >= x[0], x[0], Laws.text(SETS[s][x[1]]) if not SETS[s][x[1]].keys().all(func(k: String) -> bool: return Data.STAT.has(k)) else Items.stat_text(SETS[s][x[1]])])

## Added to its rank when people choose what to wear.
static func plus(d: Dictionary, it: Dictionary) -> float:
	if not plain(it): return it.get("words", []).size() * 0.3
	var v: float = it.get("forged", 0) * 0.35 - it.get("nick", 0) * 0.5 + it.get("words", []).size() * 0.35 + (0.4 if it.get("stuff", "") else 0.0) + (1.0 if it.get("famed", "") else 0.0) + (2.0 if awake(it, d) else 0.0)
	if it.get("set", ""):
		var n: int = worn_sets(d).get(it.set, 0) - int(d.get("gear", {}).get(it.slot, {}) == it)
		v += [0.2, 1.2, 1.8, 1.0, 3.0][mini(n, 4)]
	if it.slot == "weapon": v += skill(d, it.kind) * 0.02 + Pact.clings(d, it)
	return v

# --- the hand ---

static func skill(d: Dictionary, kind: String) -> float:
	return d.get("arms", {}).get(kind, 0.0)

## The family someone was born for. Nobody chooses it.
static func knack(d: Dictionary) -> String:
	return MANNER.keys()[absi(hash(d.get("id", 0) * 7919 + 13)) % MANNER.size()]

static func hand_text(d: Dictionary, kind: String) -> Array:
	var out: Array = HAND[0]
	for h: Array in HAND: if skill(d, kind) >= h[0]: out = h
	return out

static func practise(d: Dictionary, by: float) -> void:
	var w: Dictionary = d.get("gear", {}).get("weapon", {})
	if w.is_empty() or not d.has("arms") or not MANNER.has(w.kind): return
	d.arms[w.kind] = minf(100, skill(d, w.kind) + by * (2.0 if knack(d) == w.kind else 1.0) * (1.0 - skill(d, w.kind) / 140.0))

# --- in a fight ---

static func manner(d: Dictionary) -> Dictionary:
	var w: Dictionary = d.get("gear", {}).get("weapon", {})
	return MANNER.get(w.kind, {}) if w else {}

## The weight of this blow, before it lands.
static func weight(d: Dictionary, foe: Dictionary) -> float:
	var m := manner(d)
	var v: float = m.get("hit", 1.0) * (1.0 + m.get("sense", 0.0) * d.skills.qisense)
	if m.has("split") and foe.hp > foe.get("max_hp", foe.hp) * 0.6: v *= 1.0 + m.split
	return v

## What the blow does besides hurting. Returns who else is caught by it.
static func struck(g: Dictionary, d: Dictionary, foe: Dictionary, blow: float) -> Array:
	var m := manner(d)
	practise(d, 0.12)
	if m.is_empty() or not g.has("arms"): return []
	var luck: Dictionary = g.arms
	if g.enemies.has(foe):
		if m.has("stop") and Rng.chance(luck, m.stop): foe.cool = maxi(foe.cool, 0) + 8
		if m.has("slow"): foe.cool = mini(foe.cool + m.slow, 16)
		if m.has("still") and Rng.chance(luck, m.still):
			foe.still = maxi(foe.get("still", 0), int(g.time) + 14)
			g.fx.append({"pos": foe.pos, "text": "sealed", "kind": "hit"})
		if m.has("bleed") and Rng.chance(luck, m.bleed): foe.bleed = {"left": 5, "by": blow * 0.09, "who": d.id}
	if not m.has("wide") or not Rng.chance(luck, m.wide): return []
	return g.enemies.filter(func(e: Dictionary) -> bool: return e != foe and e.pos.distance_to(foe.pos) < 1.9).slice(0, 2)

## A parasol opens at the right moment.
static func turns(g: Dictionary, d: Dictionary) -> bool:
	return g.has("arms") and Rng.chance(g.arms, manner(d).guard) if manner(d).has("guard") else false

## Hard fights leave marks on whatever was in them.
static func after_fight(g: Dictionary) -> void:
	Pact.after_fight(g)
	if not g.has("arms"): return
	var n := 0
	for d: Dictionary in g.disciples:
		if not d.get("begun", false): continue
		for slot: String in ["weapon"] + BODY:
			var it: Dictionary = d.gear.get(slot, {})
			if it.is_empty() or not plain(it) or not Rng.chance(g.arms, 0.12 - 0.015 * it.tier): continue
			it.nick = mini(3, it.get("nick", 0) + 1)
			n += 1
		Arts.tally(g, d)
	if n: Sim.say(g, "%d pieces of gear came out of it with dents. The forge or the armour room puts that right by itself." % n if n > 1 else "One piece of gear came out of it with a dent. The forge or the armour room puts that right by itself.", "info")

# --- in the workshop ---

static func bench(g: Dictionary, it: Dictionary) -> bool:
	return Halls.has_room(g, "forge" if it.slot == "weapon" else "loom")

static func res_of(it: Dictionary) -> String: return "ore" if it.slot == "weapon" else "hide"

static func best_smith(g: Dictionary) -> Dictionary:
	var best := {}
	for d: Dictionary in g.disciples: if not d.downed and (best.is_empty() or d.skills.craft > best.skills.craft): best = d
	return best

static func temper_cost(it: Dictionary) -> Dictionary:
	var n: int = it.get("forged", 0)
	return {res_of(it): 1 + n / 2, "spirit": 1 + n + it.tier * 2}

static func temper_odds(g: Dictionary, it: Dictionary) -> int:
	var d := best_smith(g)
	return clampi(CHANCE[mini(it.get("forged", 0), 8)] + roundi(d.skills.craft * 1.2 if d else 0.0), 5, 100)

static func temper_problem(g: Dictionary, it: Dictionary) -> String:
	if not plain(it): return "Nobody dares to put it in a fire"
	if it.get("forged", 0) >= TEMPER[it.tier]: return "It cannot take more"
	if not bench(g, it): return "Build %s first" % Data.a_room("forge" if it.slot == "weapon" else "loom")
	if not Sim.can_afford(g, temper_cost(it)): return "Not enough in the stores"
	return ""

## 1 it took, 0 it did not, -1 it went back a step. Below the fifth step nothing is ever lost.
## `skill` is how well the master's own blows fell, from 0 to 1.
static func temper(g: Dictionary, it: Dictionary, skill := 0.0) -> int:
	if temper_problem(g, it): return 0
	Sim.pay(g, temper_cost(it))
	var d := best_smith(g)
	if d: Person.learn(d, "craft", 0.3)
	var n: int = it.get("forged", 0)
	if Rng.chance(g.arms, (temper_odds(g, it) + Baton.FORGE * clampf(skill, 0, 1)) / 100.0):
		it.forged = n + 1
		_retally(g, it)
		if n + 1 == TEMPER[it.tier]: Sim.say(g, "%s has been through the fire %d times, and can take no more. It rings like a bell." % [it.name, n + 1], "good")
		return 1
	if n < 5: return 0
	it.forged = n - 1
	_retally(g, it)
	return -1

static func write_cost(it: Dictionary) -> Dictionary: return {"spirit": 3 + it.tier * 3}

static func write_problem(g: Dictionary, it: Dictionary) -> String:
	if not plain(it): return "Nobody dares to write on it"
	if room_for(it.tier) == 0: return "A mortal tool holds no inscription"
	if not bench(g, it): return "Build %s first" % Data.a_room("forge" if it.slot == "weapon" else "loom")
	if not Sim.can_afford(g, write_cost(it)): return "Not enough in the stores"
	return ""

## Pays, and lays out three inscriptions to choose from. They wait on the piece until one is taken.
static func draft(g: Dictionary, it: Dictionary) -> bool:
	if it.get("offer", []) or write_problem(g, it): return false
	Sim.pay(g, write_cost(it))
	var pool := fitting(it)
	it.offer = []
	while pool and it.offer.size() < 3:
		var w: String = Rng.pick(g.arms, pool)
		pool.erase(w)
		it.offer.append(w)
	return true

## at: which old one gives way when it is full.
static func write(g: Dictionary, it: Dictionary, w: String, at := 0) -> void:
	if w not in it.get("offer", []): return
	it.erase("offer")
	if not it.has("words"): it.words = []
	if it.words.size() < room_for(it.tier): it.words.append(w)
	else: it.words[clampi(at, 0, it.words.size() - 1)] = w
	_retally(g, it)

static func leave(it: Dictionary) -> void: it.erase("offer")

static func mend(g: Dictionary, it: Dictionary) -> bool:
	if it.get("nick", 0) <= 0 or not bench(g, it) or not Sim.can_afford(g, {res_of(it): 1}): return false
	Sim.pay(g, {res_of(it): 1})
	it.nick -= 1
	_retally(g, it)
	return true

static func _retally(g: Dictionary, it: Dictionary) -> void:
	for d: Dictionary in Person.everyone(g): if d.gear.get(it.slot, {}) == it: Arts.tally(g, d)

## What the workshop puts into the next piece, if the stores hold something fitting.
static func use(g: Dictionary, it: Dictionary, want := "") -> void:
	if not g.has("arms") or it.tier < 1 or not plain(it): return
	if want == "": want = g.arms.use
	var k := want
	if want == "any":
		k = ""
		for x: String in STUFF: if g.arms.stuff.get(x, 0) > 0 and it.slot in STUFF[x].for and (k == "" or g.arms.stuff[x] > g.arms.stuff[k]): k = x
	if k in ["", "none"] or g.arms.stuff.get(k, 0) < 1 or it.slot not in STUFF[k].for: return
	g.arms.stuff[k] -= 1
	it.stuff = k

## A piece from our own workshop: the pattern we follow, what we have to put in, and what the smith writes on it.
static func finish(g: Dictionary, it: Dictionary, d: Dictionary, want := "") -> Dictionary:
	if not g.has("arms") or not plain(it): return it
	use(g, it, want)
	if it.tier >= 1 and it.slot in BODY and g.arms.set in g.arms.sets and SETS.has(g.arms.set): _mark(g, it, g.arms.set)
	it.words = []
	for i in room_for(it.tier): if Rng.chance(g.arms, 0.25 + d.skills.craft * 0.03): it.words.append(Rng.pick(g.arms, fitting(it)))
	see(g, it)
	return it

# --- what comes home ---

static func gain(g: Dictionary, k: String, n := 1) -> void:
	g.arms.stuff[k] = g.arms.stuff.get(k, 0) + n

## A party looks round. Veins hold ores, lairs bones and silk, and every place a little of everything.
static func gather(g: Dictionary, s: Dictionary, luck := 0.3) -> String:
	if not g.has("arms") or not Rng.chance(g.arms, luck + s.get("danger", 0) * 0.003): return ""
	var pool: Array = {"vein": ["cold", "copper", "meteor", "mystic", "clay"], "lair": ["bone", "horn", "spider", "firefeather"], "vale": ["thunder", "ironwood", "icesilk", "spider", "firefeather"],
		"ruin": ["mystic", "copper", "bone", "thunder"], "rift": ["meteor", "clay", "horn", "icesilk"]}.get(s.get("kind", ""), STUFF.keys())
	var k: String = Rng.pick(g.arms, pool)
	gain(g, k)
	return k

static func daily(g: Dictionary) -> void:
	fresh(g)
	_mend_all(g)
	Pact.daily(g)
	Hunt.daily(g)
	var yard := Halls.has_room(g, "yard")
	Sim.each(g, Person.everyone(g), func(some: Array) -> void: _drill(g, some, yard))

static func _drill(g: Dictionary, some: Array, yard: bool) -> void:
	for d: Dictionary in some:
		if not d.has("arms"): d.arms = {}
		practise(d, 0.35 if yard else 0.2)
		for slot: String in ["weapon"] + BODY:
			var it: Dictionary = d.gear.get(slot, {})
			if it.is_empty() or it.tier < 2 or not plain(it) or it.loan: continue
			_live(g, d, it)
		if g.disciples.has(d): Arts.tally(g, d)

static func _live(g: Dictionary, d: Dictionary, it: Dictionary) -> void:
	if it.get("friend", -1) != d.id:
		if it.get("soul", "") and not it.get("moved", false):
			it.moved = true
			Sim.say(g, "%s lies in %s's hand and will not say a word." % [it.name, Lives.short(d)], "info", d.id)
		# A woken piece takes its time with a new hand, and then forgives.
		it.days = it.get("days", 0) + 1 if it.get("next", -1) == d.id else 1
		it.next = d.id
		if it.days >= (WAKE / 2 if it.get("soul", "") else 1):
			it.friend = d.id
			it.days = 0
			it.moved = false
			it.erase("next")
			if it.get("soul", ""): Sim.say(g, "%s in %s has made its peace with %s." % [it.soul, it.name, Lives.short(d)], "good", d.id)
		return
	it.days = it.get("days", 0) + 1
	if it.get("soul", "") or it.slot != "weapon" and not it.get("famed", "") or it.days < WAKE or not Rng.chance(g.arms, 0.04 + 0.03 * it.tier): return
	it.soul = Rng.pick(g.arms, SOULS)
	Person.feel(g, d, "It spoke to me", 10, 6)
	Mind.remember(g, d, "pride", "%s woke in my hand" % it.name, 8)
	Sim.say(g, "%s hummed all night. In the morning it had a voice, and answers to %s. It will hit harder for %s, and for nobody else." % [it.name, it.soul, Lives.short(d)], "good", d.id)

## The benches work through the dents: a few a day, and more with someone who knows how.
static func _mend_all(g: Dictionary) -> void:
	if g.raiding: return
	var hurt: Array = g.vault.filter(func(it: Dictionary) -> bool: return it.get("nick", 0) > 0)
	for d: Dictionary in g.disciples: hurt.append_array(d.gear.values().filter(func(it: Dictionary) -> bool: return it.get("nick", 0) > 0))
	var n := 3 + (Halls.holders(g, "smith").size() + Halls.holders(g, "armourer").size()) * 3
	for it: Dictionary in hurt:
		if n <= 0: return
		if mend(g, it): n -= 1

# --- the book ---

## Every page of the book, whether we have seen it or not: [slot, kind] for shapes, [id] for the fifty.
static func pages() -> Array:
	var out := []
	for slot: String in WORN: for k: String in Data.GEAR[slot]: out.append([slot, k])
	return out

static func known(g: Dictionary) -> int:
	return pages().filter(func(p: Array) -> bool: return g.arms.seen.get(p[1], false)).size() + g.arms.famed.size()

static func total() -> int: return pages().size() + FAMED.size()

static func where(g: Dictionary, k: String) -> String:
	for it: Dictionary in g.vault: if it.get("famed", "") == k: return "In our stores"
	for d: Dictionary in Person.everyone(g): for it: Dictionary in Items.all_of(d): if it.get("famed", "") == k: return "With %s" % d.name
	return "Somewhere in the world again" if k in g.arms.famed else "Nobody here has seen it"

## The small words under a piece: +3, what it is made of, what is written on it.
static func notes(it: Dictionary) -> Array:
	var out := []
	if it.get("forged", 0): out.append("Through the fire %d times" % it.forged if it.forged > 1 else "Through the fire once")
	if it.get("stuff", ""): out.append("Made with %s" % STUFF[it.stuff].name)
	for w: String in it.get("words", []): out.append("%s: %s" % [WORDS[w].name, line_of(it, WORDS[w].plus)])
	if it.get("nick", 0): out.append(["", "One dent", "Badly dented", "Close to breaking"][it.nick])
	if it.get("soul", ""): out.append("Its spirit answers to %s" % it.soul)
	if it.get("hand", false): out.append("Forged by the master's own hand")
	if it.has("water"): out.append("%s: %s" % [Smithy.WATER[it.water][1], line_of(it, Smithy.WATER[it.water][4])])
	if it.get("storm", false): out.append("Heaven tried it, and it held")
	if it.has("grief"): out.append("It mourns %s" % it.grief.name)
	if it.get("past", {}): out.append("It was %s's" % it.past.name)
	return out

static func line_of(it: Dictionary, plus_: Dictionary) -> String:
	var st := {}
	for k: String in plus_: st[k] = plus_[k] * sqrt(Data.TIER_MULT[it.tier])
	return (Items.stat_text(st) if st.keys().all(func(k: String) -> bool: return Data.STAT.has(k)) else Laws.text(st))
