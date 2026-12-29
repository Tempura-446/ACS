class_name Marvels
## Great works 奇观: five things nobody needs and everybody will remember. A sect has one of each. Each is raised in three stages of
## many days, does one thing for the whole mountain, and is what strangers come to see.

const LIST := {
	"bell": {"han": "晨钟楼", "gives": "Morning practice teaches %d%% more, and the gong carries further", "by": 50, "read": "Everybody within hearing gets up at the same time, and pretends to have wanted to."},
	"lamps": {"han": "万灯塔", "gives": "Whoever goes to bed on the mountain does so with mood +%d", "by": 2, "read": "One lamp for everybody who ever lived here. Somebody climbs up every evening and counts."},
	"mirror": {"han": "揽月池", "gives": "Whoever sits there gathers %d Qi", "by": 6, "read": "On a still night the moon lies in it, and nobody has yet had the heart to throw a stone."},
	"swordwall": {"han": "问剑壁", "gives": "Whoever stands before it gains insight +%d", "by": 2, "read": "Every master cut one stroke into it. Each stroke is an answer. Nobody wrote down the questions."},
	"seasons": {"han": "四时园", "gives": "It yields %d herbs a day", "by": 3, "read": "Plum, peony, chrysanthemum and pine, laid out so that something is always at its best."},
}
const SLOW := 3.0  ## how much longer a great work takes than a house of its size
const FAME := [0, 6, 9, 14]
const STAGE := ["", "The first stage stands", "The second stage stands", "It is finished"]

static func is_one(type: String) -> bool: return LIST.has(type)

static func of(g: Dictionary, type: String) -> Dictionary:
	for r: Dictionary in g.rooms: if r.type == type: return r
	return {}

static func problem(g: Dictionary, type: String) -> String: return "A sect has only one of these" if is_one(type) and of(g, type) else ""

static func gain(type: String, n: int) -> String: return LIST[type].gives % (LIST[type].by * n)

static func grade(g: Dictionary, type: String) -> int: return Works.best(g.rooms, type)

## A stage is finished: everybody looks up.
static func raised(g: Dictionary, r: Dictionary) -> void:
	if not is_one(r.type): return
	var n := Works.grade(r)
	if r.get("told", 0) >= n: return  # it was only carried, or mended
	r.told = n
	g.edit_n += 1  # people walk round it from now on
	g.fame += FAME[n]
	for d: Dictionary in Person.folk(g): Person.feel(g, d, "We built that", 5 + n * 2, 3)
	Sim.say(g, "%s: %s. People have come out to look at it, and nobody says anything for a while." % [Data.ROOMS[r.type].name, STAGE[n].to_lower()], "good")
	g.fx.append({"pos": Vector2(World.room_rect(r).get_center()), "text": LIST[r.type].han, "kind": "up"})

## The middle of it, where nobody walks who has another way.
static func heart(r: Dictionary) -> Rect2i: return World.room_rect(r).grow(-1) if r.done and is_one(r.type) else Rect2i()

## What somebody has of it who sat there.
static func touch(g: Dictionary, d: Dictionary, type: String) -> void:
	if not is_one(type): return
	var n := grade(g, type)
	match type:
		"mirror": if n and d.stage > 0: Cultivation.gain(g, d, LIST.mirror.by * n)
		"swordwall":
			d.insight = minf(100, d.insight + LIST.swordwall.by * n)
			Person.learn(d, "combat", 0.1 * n)

static func daily(g: Dictionary) -> void:
	if not Roads.home(g): return
	var n := grade(g, "seasons")
	if n: g.stock.herbs += LIST.seasons.by * n
	n = grade(g, "lamps")
	if n: for d: Dictionary in Person.folk(g): Person.feel(g, d, "The lamps were lit when I went to bed", LIST.lamps.by * n, 1.1)
