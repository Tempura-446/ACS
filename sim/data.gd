class_name Data
## Every tunable table in the game. Texts here are shown to the player.

const HOUR := 20
const DAY := 24 * HOUR
const SEASON_DAYS := 5
const SAVE_VERSION := 1

const ELS := ["wood", "fire", "earth", "metal", "water"]
const GENERATES := {"wood": "fire", "fire": "earth", "earth": "metal", "metal": "water", "water": "wood"}
const CONTROLS := {"wood": "earth", "earth": "water", "water": "fire", "fire": "metal", "metal": "wood"}
const EL_NAME := {"wood": "Wood", "fire": "Fire", "earth": "Earth", "metal": "Metal", "water": "Water"}
const SEASONS := [["Spring", "wood"], ["Summer", "fire"], ["Late summer", "earth"], ["Autumn", "metal"], ["Winter", "water"]]

const RES := ["wood", "stone", "rice", "meals", "herbs", "spirit"]
const RES_NAME := {"wood": "Timber", "stone": "Stone", "rice": "Rice", "meals": "Meals", "herbs": "Herbs", "spirit": "Spirit stones"}

const MATS := {
	"timber": {"name": "Timber", "el": "wood", "cost": {"wood": 1.0}},
	"brick": {"name": "Fired brick", "el": "fire", "cost": {"wood": 0.5, "stone": 0.7}},
	"stone": {"name": "Stone", "el": "earth", "cost": {"stone": 1.0}},
	"bronze": {"name": "Bronze", "el": "metal", "cost": {"stone": 0.7, "spirit": 0.15}},
	"jade": {"name": "Jade", "el": "water", "cost": {"stone": 0.3, "spirit": 0.25}},
}

## unlock = index of the objective at which the room becomes available. el "" = takes its material's element.
const ROOMS := {
	"dorm": {"name": "Dormitory", "w": 3, "h": 3, "el": "earth", "units": 14, "extra": {}, "cap": 2, "unlock": 0, "desc": "Two beds. Disciples sleep faster and wake happier."},
	"field": {"name": "Rice terrace", "w": 4, "h": 3, "el": "wood", "units": 8, "extra": {}, "cap": 1, "unlock": 1, "desc": "Grows rice. Slower in winter."},
	"kitchen": {"name": "Kitchen", "w": 3, "h": 2, "el": "fire", "units": 12, "extra": {}, "cap": 1, "unlock": 2, "desc": "Turns rice into meals, which fill more and lift moods."},
	"hall": {"name": "Meditation hall", "w": 3, "h": 3, "el": "", "units": 16, "extra": {}, "cap": 2, "unlock": 3, "desc": "Gathers Qi. It takes the element of its material, so match it to a disciple's law."},
	"garden": {"name": "Herb garden", "w": 3, "h": 3, "el": "wood", "units": 10, "extra": {}, "cap": 1, "unlock": 5, "desc": "Grows spirit herbs for pills."},
	"alchemy": {"name": "Alchemy room", "w": 3, "h": 3, "el": "fire", "units": 18, "extra": {"spirit": 2}, "cap": 1, "unlock": 5, "desc": "Refines herbs into pills. Set how many to keep in Stores."},
	"yard": {"name": "Training yard", "w": 4, "h": 3, "el": "metal", "units": 14, "extra": {}, "cap": 3, "unlock": 6, "desc": "Disciples practise fighting here."},
	"tower": {"name": "Ward tower", "w": 2, "h": 2, "el": "metal", "units": 16, "extra": {"spirit": 3}, "cap": 0, "unlock": 6, "desc": "Strikes enemies within seven tiles by itself."},
	"library": {"name": "Scripture pavilion", "w": 3, "h": 3, "el": "water", "units": 18, "extra": {}, "cap": 2, "unlock": 8, "desc": "Study builds insight, which steadies breakthroughs."},
	"altar": {"name": "Thunder altar", "w": 4, "h": 4, "el": "metal", "units": 30, "extra": {"spirit": 12}, "cap": 0, "unlock": 10, "desc": "Where a disciple faces the heavenly tribulation. A better score softens the lightning."},
}

const LAWS := {
	"greenwood": {"name": "Greenwood Breathing", "el": "wood", "desc": "Wounds close twice as fast."},
	"ember": {"name": "Ember Heart Scripture", "el": "fire", "desc": "Refines pills 50% faster, hits 10% harder."},
	"mountain": {"name": "Still Mountain Canon", "el": "earth", "desc": "20% more health, softer tribulation."},
	"blade": {"name": "White Blade Sutra", "el": "metal", "desc": "Hits 35% harder."},
	"tide": {"name": "Deep Tide Manual", "el": "water", "desc": "Gains insight 40% faster."},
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
}

const AMBITIONS := {
	"ascend": ["Rise above", "Reach the Foundation realm"],
	"alchemist": ["Master the furnace", "Refine 8 pills"],
	"slayer": ["Shield of the mountain", "Defeat 5 attackers"],
	"friend": ["Find true companions", "Have 2 close friends"],
	"scholar": ["Know the Way", "Reach 60 insight"],
}

const PILLS := {
	"qi": {"name": "Qi gathering pill", "cost": {"herbs": 3}, "work": 60, "diff": 0, "desc": "Taken before meditating, once a day at most: 30 Qi at once."},
	"heal": {"name": "Mending pill", "cost": {"herbs": 4}, "work": 60, "diff": 1, "desc": "Taken when badly hurt: restores 60 health."},
	"foundation": {"name": "Foundation pill", "cost": {"herbs": 8, "spirit": 2}, "work": 120, "diff": 3, "desc": "Used in a realm breakthrough: +20% to the odds."},
	"thunder": {"name": "Thunder-ward pill", "cost": {"herbs": 10, "spirit": 4}, "work": 140, "diff": 5, "desc": "Used at the altar: tribulation strikes hurt 20% less."},
}

## need = Qi to leave the stage. Leaving 3 is a realm breakthrough, leaving 6 is the tribulation.
const STAGES := [
	{"name": "Mortal", "realm": 0, "need": 100.0},
	{"name": "Qi Gathering, early", "realm": 1, "need": 260.0},
	{"name": "Qi Gathering, middle", "realm": 1, "need": 420.0},
	{"name": "Qi Gathering, late", "realm": 1, "need": 700.0},
	{"name": "Foundation, early", "realm": 2, "need": 1000.0},
	{"name": "Foundation, middle", "realm": 2, "need": 1400.0},
	{"name": "Foundation, late", "realm": 2, "need": 1900.0},
	{"name": "Golden Core", "realm": 3, "need": 999999.0},
]

const JOBS := ["build", "farm", "cook", "gather", "alchemy", "study", "train", "meditate", "guard"]
const JOB_NAME := {"build": "Build", "farm": "Farm", "cook": "Cook", "gather": "Gather", "alchemy": "Refine pills", "study": "Study", "train": "Train", "meditate": "Meditate", "guard": "Fight raiders"}
const FOCI := {
	"balanced": {"name": "Balanced", "desc": "Half chores, half practice", "prio": [2, 2, 2, 2, 1, 1, 1, 2, 2]},
	"cultivate": {"name": "Cultivate", "desc": "Meditates and studies whenever possible", "prio": [1, 0, 1, 0, 0, 1, 0, 3, 1]},
	"labor": {"name": "Labour", "desc": "Keeps the sect built, fed and stocked", "prio": [3, 3, 3, 3, 1, 0, 0, 1, 1]},
	"alchemy": {"name": "Alchemy", "desc": "Tends herbs and refines pills first", "prio": [1, 2, 1, 1, 3, 1, 0, 1, 1]},
	"guard": {"name": "Guard", "desc": "Trains to fight and meets raiders first", "prio": [1, 1, 1, 1, 0, 0, 3, 2, 3]},
}

const SCARS := {
	"meridian": ["Cracked meridian", "Gathers Qi 10% slower"],
	"demon": ["Heart demon", "Breakthroughs 8% less likely, mood lower"],
	"limp": ["Old wound", "10% less health"],
}

const NAME_A := ["Lin", "Shen", "Mo", "Qiu", "Yan", "Bai", "Luo", "Tan", "Wei", "Xun", "Gao", "Hua", "Jiang", "Ruan", "Song", "Zhu"]
const NAME_B := ["Heyu", "Anzhi", "Wuchen", "Suyin", "Tingfeng", "Yunxi", "Kesong", "Ruolan", "Zhiyao", "Haoran", "Minglu", "Qingshi", "Daoxin", "Xueyi", "Feiyan", "Chengwan", "Lanzhi", "Jingxu"]

## Laid by dragging. `per` tiles cost one unit of `res`.
const FLOORS := {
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

## Treasures from journeys. Each disciple can carry one.
const RELICS := {
	"needle": {"name": "Star Needle", "desc": "Hits 20% harder", "attack": 0.2},
	"mirror": {"name": "Quiet Mirror", "desc": "Gathers Qi 15% faster", "qi": 15},
	"bell": {"name": "Cracked Dawn Bell", "desc": "Mood +10", "mood": 10},
	"scale": {"name": "River Dragon Scale", "desc": "Takes 12% less damage", "armor": 0.12},
	"gourd": {"name": "Bottomless Gourd", "desc": "Works 20% faster", "work": 0.2},
	"brush": {"name": "Brush of Small Truths", "desc": "Gains insight 40% faster", "insight": 0.4},
	"root": {"name": "Thousand Year Root", "desc": "25% more health", "health": 0.25},
}

const NODES := {
	"tree": {"name": "Tree", "res": "wood", "yield": 6, "work": 30, "regrow": 12},
	"boulder": {"name": "Boulder", "res": "stone", "yield": 5, "work": 36, "regrow": 14},
	"crystal": {"name": "Spirit crystal", "res": "spirit", "yield": 2, "work": 50, "regrow": 8},
}
