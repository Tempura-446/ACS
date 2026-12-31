class_name Stats
## What someone is made of: six attributes 六维, ten skills with talent, the numbers that follow in a fight,
## and the obsession 执念 their inner demon takes the shape of.

## Ten is ordinary. Every point above or below changes the things named in the text.
const SIX := {
	"bone": {"name": "Bone", "han": "根骨", "text": "How much the body can take. Each point above ten: health +2.5%, damage taken -0.4%, and a longer life.", "by": "training and hard labour"},
	"wit": {"name": "Wit", "han": "慧根", "text": "How quickly things make sense. Each point above ten: every skill is learned 4% faster and insight comes 3% faster.", "by": "study and writing"},
	"sense": {"name": "Sense", "han": "神识", "text": "How far the mind reaches. Each point above ten: dodge +0.8%, pills +0.8% and better odds for a party on the road.", "by": "standing watch and working the furnace"},
	"grace": {"name": "Grace", "han": "风仪", "text": "How gladly others see them come. Each point above ten: friendships grow faster and a cart sells for 0.8% more.", "by": "talking and teaching"},
	"luck": {"name": "Luck", "han": "气运", "text": "What heaven thinks of them. Each point above ten: critical blows +0.7%, wounds are 5% less often fatal, and revelations come more easily.", "by": "journeys alone"},
	"will": {"name": "Will", "han": "心志", "text": "What does not bend. Each point above ten: breakthroughs +0.8%, tribulation strikes 0.8% softer, and inner demons find less to hold.", "by": "meditation"},
}
## Two families: what someone does in a fight, and what they do with the rest of their days.
const BATTLE := ["combat", "arts", "guard", "step", "qisense"]
const SKILLS := {
	"combat": {"name": "Fighting", "han": "武艺", "text": "Harder blows and more critical ones. Learned by training, sparring and raids."},
	"arts": {"name": "Arts", "han": "术法", "text": "Arts loosed in a fight are 2% stronger for each level. Learned by practising forms and using them."},
	"guard": {"name": "Guard", "han": "护体", "text": "Each level turns aside 1% of every blow. Learned by training, sparring and being hit."},
	"step": {"name": "Footwork", "han": "身法", "text": "Each level adds 0.5% dodge and 1% pace. Learned by sparring, standing watch and slipping blows."},
	"qisense": {"name": "Qi Sense", "han": "灵觉", "text": "Each level gathers Qi 0.8% faster, and lands blows 0.5% harder. Learned by meditating."},
	"alchemy": {"name": "Alchemy", "han": "炼丹", "text": "Fewer spoiled pills, faster work, and sometimes two from one furnace."},
	"craft": {"name": "Forging", "han": "炼器", "text": "Higher tiers and finer grades of weapons and armour. A great smith may make one masterpiece."},
	"heal": {"name": "Healing", "han": "医术", "text": "Wounds they tend close faster."},
	"farm": {"name": "Farming", "han": "灵植", "text": "Faster planting and harvest, and now and then a heavier crop."},
	"cook": {"name": "Cooking", "han": "庖厨", "text": "Faster meals, and now and then one more bowl from the same rice."},
	"build": {"name": "Building", "han": "营造", "text": "Raises roofs faster."},
	"mine": {"name": "Mining", "han": "采矿", "text": "Breaks boulders and spirit crystals faster, and now and then finds more in them."},
	"gather": {"name": "Gathering", "han": "采集", "text": "Fells trees, forages and hunts faster."},
	"talk": {"name": "Speech", "han": "交际", "text": "Talks go better, quarrels come less often, and a cart sells for more."},
	"music": {"name": "Music", "han": "音律", "text": "A calmer yard: inner demons fade faster around someone who plays well."},
	"beast": {"name": "Taming", "han": "驭兽", "text": "Beasts in their care grow up sooner, and and their own beast lends them 1% harder blows for each level."},
	"lore": {"name": "Lore", "han": "学识", "text": "Each level gathers insight 1.5% faster, and copied texts sell for more. Learned by study, copying and teaching."},
}
## Where someone from before these skills existed starts out.
const OLD := {"farm": "labor", "cook": "labor", "build": "labor", "gather": "labor", "mine": "labor", "guard": "combat", "step": "combat"}
## Each obsession gives something and takes something. `plus` uses the same keys as gear.
const OBSESS := {
	"anger": {"name": "Anger", "han": "嗔", "plus": {"attack": 0.12, "armor": -0.06}, "text": "Every old quarrel is happening now."},
	"greed": {"name": "Greed", "han": "贪", "plus": {"work": 0.1, "mood": -6}, "text": "There is never quite enough of it, whatever it is."},
	"longing": {"name": "Longing", "han": "痴", "plus": {"insight": 0.15, "work": -0.12}, "text": "Someone's face is in the soup, the smoke and the moon."},
	"pride": {"name": "Pride", "han": "慢", "plus": {"qi": 10, "health": -0.08}, "text": "They have stopped asking, because who is there to ask?"},
	"doubt": {"name": "Doubt", "han": "疑", "plus": {"armor": 0.05, "qi": -12}, "text": "They check every door twice, and then the wall."},
	"grief": {"name": "Grief", "han": "哀", "plus": {"insight": 0.1, "work": -0.1}, "text": "They still set out one cup too many."},
	"fear": {"name": "Fear", "han": "惧", "plus": {"dodge": 8, "attack": -0.12}, "text": "They know the way out of every room."},
	"blood": {"name": "Bloodlust", "han": "杀", "plus": {"attack": 0.18, "health": -0.1}, "text": "The quiet days are the difficult ones."},
}
const TRAIT := {"hardy": {"bone": 3}, "gluttonous": {"bone": 1}, "diligent": {"will": 1, "wit": 1}, "dreamer": {"sense": 2, "will": -1}, "reckless": {"will": 1, "sense": -2}, "timid": {"sense": 3, "will": -2}, "warm": {"grace": 3}, "proud": {"will": 2, "grace": -2}, "serene": {"will": 3},
	"curious": {"wit": 2}, "prodigy": {"wit": 6}, "adamant": {"bone": 3}, "stillwater": {"will": 4}, "truevoice": {"grace": 4}, "farsight": {"sense": 4}, "skyfriend": {"luck": 3}, "longbreath": {"bone": 1}, "swordheart": {"sense": 2}}
const PRACTICE := 5  ## the most a lifetime of effort adds to one attribute

# --- made of ---

## Fills in whatever is missing. The same person always comes out the same.
static func fresh(d: Dictionary) -> void:
	if not d.has("six"):
		d.six = {}
		for k: String in SIX:
			var h := _roll(d, k)
			d.six[k] = 4 + h % 5 + h / 5 % 5 + h / 25 % 5
	if not d.has("flair"):
		d.flair = {}
		for k: String in SKILLS:
			var h := _roll(d, "f" + k) % 100
			d.flair[k] = 3 if h >= 98 else (2 if h >= 90 else (1 if h >= 72 else 0))
	if not d.has("grown"): d.grown = {}
	Habit.fresh(d)
	for k: Array in [["warm", Climate.EVEN], ["ill", {}], ["plan", {}], ["plans_done", 0]]: if not d.has(k[0]): d[k[0]] = k[1]
	Laws.person(d)
	Flesh.fresh(d)
	Lineage.fresh(d)
	Golden.fresh(d)
	Spells.fresh(d)
	if not d.has("obsess"): d.obsess = ""
	if not d.has("story"): d.story = []
	for k: Array in [["titles", []], ["title", ""], ["deeds", {}]]: if not d.has(k[0]): d[k[0]] = k[1]
	for k: String in SKILLS:
		if not d.skills.has(k): d.skills[k] = clampf(d.skills.get(OLD[k], 2.0) + _roll(d, "s" + k) % 31 / 10.0 - 1.5, 0, 20) if OLD.has(k) else _roll(d, "s" + k) % 41 / 10.0
	d.skills.erase("labor")

static func _roll(d: Dictionary, salt: String) -> int:
	return absi(hash("%d/%d/%s" % [d.get("look", 0), d.get("id", 0), salt]))

## An attribute with everything that touches it, itemised.
static func parts(d: Dictionary, k: String) -> Array:
	var out := [["Born with", d.get("six", {}).get(k, 10)]]
	for t: String in d.get("traits", []):
		if TRAIT.get(t, {}).has(k): out.append([Data.TRAITS[t][0], TRAIT[t][k]])
	if practised(d, k): out.append(["Practice", practised(d, k)])
	var r := Person.realm(d)
	if r: out.append([Data.REALMS[r][0], r])
	return out

static func of(d: Dictionary, k: String) -> int:
	var v: int = d.get("six", {}).get(k, 10) + practised(d, k) + Person.realm(d)
	for t: String in d.get("traits", []): if TRAIT.has(t): v += TRAIT[t].get(k, 0)
	return clampi(v, 1, 30)

## How far from ordinary.
static func edge(d: Dictionary, k: String) -> int:
	return of(d, k) - 10

static func practised(d: Dictionary, k: String) -> int:
	return int(d.get("grown", {}).get(k, 0.0))

## Doing the same thing for years changes people. The first point takes about a week of steady work, the fifth more than a month.
static func grow(d: Dictionary, k: String, amount: float) -> void:
	var now: float = d.grown.get(k, 0.0)
	if now < PRACTICE: d.grown[k] = minf(PRACTICE, now + amount / (1.0 + int(now)))

## What attributes and an obsession add to the sums that gear also feeds.
static func adds(d: Dictionary, key: String) -> float:
	var v := 0.0
	match key:
		"health": v = 0.025 * edge(d, "bone")
		"armor": v = 0.004 * edge(d, "bone")
		"insight": v = 0.03 * edge(d, "wit") + 0.015 * d.get("skills", {}).get("lore", 0.0)
	var o: String = d.get("obsess", "")
	if o: v += OBSESS[o].plus.get(key, 0.0)
	var t: String = d.get("title", "")
	return v + Titles.LIST[t].plus.get(key, 0.0) if t else v

# --- in a fight ---

static func dodge(d: Dictionary) -> float:
	return clampf(3 + 0.8 * edge(d, "sense") + 0.5 * d.skills.step + (OBSESS.fear.plus.dodge if d.get("obsess", "") == "fear" else 0) + d.get("sum", {}).get("dodge", 0.0), 0, 40)

static func life() -> Array:
	return SKILLS.keys().filter(func(k: String) -> bool: return k not in BATTLE)

static func crit(d: Dictionary) -> float:
	return clampf(5 + 0.7 * edge(d, "luck") + d.skills.combat * 0.2 + d.get("sum", {}).get("crit", 0.0), 1, 45)

const CRIT := 1.8

# --- the shape of an inner demon ---

## How strongly each obsession pulls at someone, 0 to 100: nature first, then what has happened to them.
static func pulls(g: Dictionary, d: Dictionary) -> Dictionary:
	var t := Mind.temper(d)
	var has := func(x: String, v: float) -> float: return v if d.traits.has(x) else 0.0
	var out := {
		"anger": (1 - t.social) * 14 + Person.rivals(d) * 9 + (20 if d.feud >= 0 else 0) + has.call("reckless", 10.0),
		"greed": t.driven * 14 + minf(24, d.purse * 0.3) + has.call("gluttonous", 14.0),
		"longing": t.social * 14 + (16 if d.heart >= 0 and d.partner < 0 else 0) + has.call("dreamer", 14.0),
		"pride": t.brave * 10 + d.stage * 2.5 + has.call("proud", 18.0) + has.call("prodigy", 10.0),
		"doubt": (1 - t.driven) * 12 + maxf(0, 45 - d.loyal) * 0.5 + d.scars.size() * 5,
		"grief": 4.0, "fear": (1 - t.brave) * 14 + has.call("timid", 18.0) + d.scars.size() * 4, "blood": t.brave * 6 + minf(30, d.kills * 0.7),
	}
	for m: Dictionary in d.mem:
		var into: String = {"loss": "grief", "danger": "fear", "rival": "anger", "slight": "anger", "love": "longing", "pride": "pride", "master": "doubt" if m.val < 0 else ""}.get(m.kind, "")
		if into: out[into] += Mind.weight(g, m) * (3.2 if into == "grief" else 1.5)
	for k: String in out: out[k] = clampf(out[k] * (0.55 + d.demon * 0.012), 0, 100)
	return out

## Once a day. An inner demon past 40 takes a shape and keeps it until it has been talked down below 25.
static func daily(g: Dictionary) -> void:
	for d: Dictionary in Person.folk(g):
		var was: String = d.obsess
		if was and d.demon < 25:
			d.obsess = ""
			d.hp = minf(d.hp, Person.max_hp(d))
			grow(d, "will", 0.5)
			Sim.say(g, "%s has let go of their %s." % [d.name, OBSESS[was].name.to_lower()], "good", d.id)
		elif not was and d.demon >= 40:
			var all := pulls(g, d)
			d.obsess = all.keys().reduce(func(a: String, b: String) -> String: return a if all[a] >= all[b] else b)
			d.hp = minf(d.hp, Person.max_hp(d))
			Sim.say(g, "%s's inner demon has taken a shape: %s %s. %s" % [d.name, OBSESS[d.obsess].name.to_lower(), OBSESS[d.obsess].han, OBSESS[d.obsess].text], "bad", d.id)

static func obsess_text(k: String) -> String:
	var out := []
	for s: String in OBSESS[k].plus:
		var v: float = OBSESS[k].plus[s]
		out.append("%s %+d%s" % [{"attack": "Blows", "armor": "Armour", "health": "Health", "qi": "Qi", "work": "Work", "insight": "Insight", "mood": "Mood", "dodge": "Dodge"}[s], roundi(v * (1 if s in ["qi", "mood", "dodge"] else 100)), "" if s == "mood" else "%"])
	return ", ".join(out)
