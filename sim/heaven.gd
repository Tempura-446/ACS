class_name Heaven
## The will of heaven 天道: who watches over a game, how high it climbs, and how it is told to a friend.
##
## g.heaven: way (who sets the pace), step (0, or which of the nine heavens 九重天), grow and foe (0 to 2: how fast people
## grow, how hard enemies hit), size (how large the next attack is, thrown once when it is planned), told (the attack that was
## announced), climbed (this win was written down), rng (its own numbers).
## Which steps are open is kept by Cycle, outside of any game. The rules here never ask for it.

const WAYS := {
	"steady": {"name": "The Constant Heaven", "han": "天道有常", "text": "Trials come at an even pace, and grow as you do."},
	"idle": {"name": "The Resting Heaven", "han": "天道无为", "text": "Long quiet between attacks, and more behind each of them."},
	"fickle": {"name": "The Changing Heaven", "han": "天道无常", "text": "It throws dice. Two attacks in one week, or none in three. Some are nothing, some are terrible."},
}
const GROW := [["Slowly", -25], ["As usual", 0], ["Quickly", 35]]  ## percent of Qi
const FOE := [["Softer", 0.75], ["As usual", 1.0], ["Harder", 1.3]]
## Each heaven keeps the rules of all below it.
const NINE := [
	["Attackers have 20% more health", "钧天"],
	["Whatever we sell brings 20% less", "苍天"],
	["Attacks come a fifth sooner", "变天"],
	["Wounds close a third slower", "玄天"],
	["Every enemy hits 20% harder", "幽天"],
	["The world is merciless: raiders look for the weak spot, rice goes bad, winter kills", "颢天"],
	["Every attack brings three more", "朱天"],
	["Whoever is struck down dies twice as often", "炎天"],
	["Nobody spares a sect that has been brought low", "阳天"],
]
const GREAT := 1.3  ## from this size an attack is a great danger, and is announced
const WARN := 3.0  ## days before it comes

static func setup(g: Dictionary) -> void:
	g.heaven = {"way": "steady", "step": 0, "grow": 1, "foe": 1, "size": 1.0, "told": -1, "climbed": false, "rng": hash(int(g.seed) * 59 + 9999) & 0xffffffff}

## The difficulty a valley is made with: a heaven brings its own.
static func hardness(how: Dictionary, hard: int) -> int:
	var step: int = how.get("step", 0)
	return hard if step <= 0 else 2 if step >= 6 else 1

## Before the first day. A game that climbs has the same difficulty for everyone.
static func begin(g: Dictionary, how: Dictionary) -> void:
	var h: Dictionary = g.heaven
	if WAYS.has(how.get("way", "")): h.way = how.way
	h.step = clampi(how.get("step", 0), 0, NINE.size())
	h.grow = clampi(how.get("grow", 1), 0, 2)
	h.foe = clampi(how.get("foe", 1), 0, 2)
	if h.step:
		h.grow = 1
		h.foe = 1
		g.hard = hardness(how, g.hard)

static func over(g: Dictionary, step: int) -> bool: return g.heaven.step >= step

# --- the pace ---

## How long until the next attack, against the usual. Throws for its size at the same time.
static func gap(g: Dictionary) -> float:
	var h: Dictionary = g.heaven
	var v := 1.0
	h.size = 1.0
	match h.way:
		"idle":
			v = 1.7
			h.size = 1.25
		"fickle":
			h.size = Rng.between(h, 0.5, 1.6)
			v = Rng.between(h, 0.45, 1.9)
			# Whatever is terrible leaves time to get ready for it.
			if h.size >= GREAT: v = maxf(v, 0.9)
	return v * (0.8 if over(g, 3) else 1.0)

## The same for whatever else happens.
static func news(g: Dictionary) -> float:
	match g.heaven.way:
		"idle": return 1.35
		"fickle": return Rng.between(g.heaven, 0.4, 1.7)
	return 1.0

static func great(g: Dictionary) -> bool: return g.heaven.size >= GREAT or g.raid_kind == "siege"

## A great danger is always seen coming.
static func hourly(g: Dictionary) -> void:
	var h: Dictionary = g.heaven
	var left: float = (g.next_raid - g.time) / float(Data.DAY)
	if h.told == g.next_raid or g.enemies or not great(g) or left > WARN: return
	if left < 1.5:
		# Something brought it forward. Whoever comes early has not gathered everyone.
		h.size = minf(h.size, 1.2)
		return
	h.told = g.next_raid
	Sim.say(g, "The birds have left the lower woods. Something large is coming, in about %d days. Heal the wounded and call people home." % roundi(left), "bad")

# --- the weight ---

static func size(g: Dictionary) -> float: return g.heaven.size

static func health(g: Dictionary) -> float: return FOE[g.heaven.foe][1] * (1.2 if over(g, 1) else 1.0)

static func hit(g: Dictionary) -> float: return FOE[g.heaven.foe][1] * (1.2 if over(g, 5) else 1.0)

static func sells(g: Dictionary) -> float: return 0.8 if over(g, 2) else 1.0

static func heals(g: Dictionary) -> float: return 0.67 if over(g, 4) else 1.0

static func more(g: Dictionary) -> int: return 3 if over(g, 7) else 0

static func dies(g: Dictionary) -> float: return 2.0 if over(g, 8) else 1.0

static func pity(g: Dictionary) -> bool: return not over(g, 9)

static func qi(g: Dictionary) -> int: return GROW[g.heaven.grow][1]

## Climbing pays in fates: great ones are likelier, and from the fifth heaven one more is laid out.
static func bright(g: Dictionary) -> float: return 0.03 * g.heaven.step

static func cards(g: Dictionary) -> int: return 1 if over(g, 5) else 0

# --- the word ---

const LETTERS := "0123456789ABCDEFGHJKMNPQRSTVWXYZ"  ## nothing that looks like something else
const SEEDS := 1 << 20

static func _sum(v: int) -> int: return absi(hash(v * 31 + 7)) & 0xff

## Eight letters that hold the valley and everything chosen here: "K3F0-9TQA". The same version of the game reads it the same way.
static func word(seed_: int, hard: int, how: Dictionary) -> String:
	var v := seed_ & (SEEDS - 1)
	v = v << 2 | maxi(0, WAYS.keys().find(how.get("way", "steady")))
	v = v << 2 | hardness(how, hard)
	v = v << 4 | int(how.get("step", 0))
	v = v << 2 | int(how.get("grow", 1))
	v = v << 2 | int(how.get("foe", 1))
	v = v << 8 | _sum(v)
	var out := ""
	for i in 8: out += LETTERS[(v >> (35 - i * 5)) & 31]
	return out.left(4) + "-" + out.right(4)

static func word_of(g: Dictionary) -> String: return word(g.seed, g.hard, g.heaven) if int(g.seed) < SEEDS else ""

## What a word says: {seed, hard, way, step, grow, foe}, or {} if it is not one.
static func read(text: String) -> Dictionary:
	text = text.to_upper().replace("-", "").replace(" ", "").replace("O", "0").replace("I", "1").replace("L", "1")
	if text.length() != 8: return {}
	var v := 0
	for c: String in text:
		var n := LETTERS.find(c)
		if n < 0: return {}
		v = v << 5 | n
	var sum := v & 0xff
	v >>= 8
	if _sum(v) != sum: return {}
	var out := {"foe": v & 3, "grow": v >> 2 & 3, "step": v >> 4 & 15, "hard": v >> 8 & 3, "way": "", "seed": v >> 12}
	var way := v >> 10 & 3
	if out.foe > 2 or out.grow > 2 or out.step > NINE.size() or out.hard > 2 or way >= WAYS.size(): return {}
	out.way = WAYS.keys()[way]
	return out
