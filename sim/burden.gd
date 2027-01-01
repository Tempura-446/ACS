class_name Burden
## What weighs on a growing sect 难关. Few people have few troubles; each size of sect has some of its own. A burden is no question with
## three answers: it stands there and costs something every day, and it ends when something is done about it. There are two deeds that
## end each of them, and a price for those who would rather pay. Left alone, it gets worse halfway, and in the end takes its toll and goes.
##
## g.burden: {rng, next (no new one before), now {}, seen [keys], past [[key, way or "", day]]}
## now: {k, since, until, base {way: count when it began}, n {way: how many}, worse, told [hour of the last word about it]}

const DAYS := 12
const SIZE := [0, 0, 10, 24, 50, 90]  ## people from which somebody has the troubles of that form, whatever their grounds look like
## form: of which form of the sect (see Stature). pic: what stands for it. drain: what it costs, see _toll. ways: [what, how many, in words].
const LIST := {
	"road": {"form": 2, "pic": "things/bowl", "place": "gate", "name": "Hungry at the gate", "han": "流民叩山",
		"omen": "The harvest failed in the lowlands. Every morning more people sit before our gate, and nobody has the heart to eat in front of them.",
		"cost": "Rice goes out of the gate every day", "pay": ["rice", 2.5, "Feed them for the road"],
		"ways": [["people", 2, "Take in %d of them"], ["trips", 2, "Find them land: %d journeys"]],
		"ends": ["The ones we took in cooked for the rest before they left.", "There is a valley two days from here with smoke over it now.", "They went home with full sacks, and told everyone whose."],
		"fail": "One morning the place before the gate was empty. Nobody here speaks about it."},
	"watched": {"form": 2, "pic": "banners/sword", "place": "gate", "name": "Eyes on the pass", "han": "山匪窥山",
		"omen": "Somebody has counted our carts. There are fires on the ridge at night, and wood and stone never arrive whole.",
		"cost": "Wood and stone are stolen on the way", "pay": ["spirit", 0.5, "Pay for quiet"],
		"ways": [["raids", 1, "Beat back an attack"], ["watch", 1, "Raise one more ward tower"]],
		"ends": ["They saw how the last ones came down from here, and moved on.", "From the new tower one can see their fires. From their fires one can see the tower.", "They kept their word. Thieves are strict about that."],
		"fail": "They took what they had come for in one night, and left the ridge."},
	"oldnew": {"form": 3, "pic": "tenets/elders", "place": "hall", "name": "Two tables", "han": "新旧之争",
		"omen": "Those who carried the first beams eat at one table, those who came after at another. They have stopped passing the salt.",
		"cost": "Everybody's mood suffers a little every day", "pay": ["meals", 1.5, "One feast, one long table"],
		"ways": [["courts", 1, "Wall in one more court, so that everyone has a place"], ["tasks", 3, "Send them out together: %d missions"]],
		"ends": ["With a court of their own to sweep, nobody was new any more.", "Three times out in the rain together, and nobody remembers who sat where.", "It was past midnight when the last bench was carried back."],
		"fail": "In the end some of them no longer greeted each other, and it has stayed that way."},
	"fingers": {"form": 3, "pic": "things/abacus", "place": "store", "name": "Light fingers", "han": "监守自盗",
		"omen": "The ledger is right and the chest is not. Spirit stones are missing, a few every night, and the lock is whole.",
		"cost": "Spirit stones vanish every night", "pay": ["herbs", 0.8, "Mark every stone with dye"],
		"ways": [["posts", 2, "Give %d more people a post, so that somebody is answerable"], ["craft", 3, "Make %d pieces of gear, and pay for them openly"]],
		"ends": ["Somebody with a seal and a key sleeps in front of the chest now.", "Whoever earns something has no need to take it. The chest has been right ever since.", "Somebody had blue hands at breakfast. They cried, and gave everything back."],
		"fail": "It stopped by itself on the day there was hardly anything left to take."},
	"name": {"form": 4, "pic": "items/fan-plain", "place": "hall", "name": "Somebody with our name", "han": "冒名行骗",
		"omen": "In the towns people in our colours sell blessed water and do not pay for their wine. None of them has ever been here.",
		"cost": "Our fame suffers every day", "pay": ["spirit", 0.6, "Pay what they owe"],
		"ways": [["cup", 1, "Win a bout where everyone can see it"], ["trips", 3, "Show our faces: %d journeys"]],
		"ends": ["Whoever saw that bout knows what our people look like.", "In the third town they ran when they saw the real robes.", "The innkeepers were paid twice over. They keep a list now."],
		"fail": "The false ones were caught at last, by others. It was our name on the charge."},
	"thin": {"form": 4, "pic": "things/censer", "place": "hall", "name": "Too many breathing", "han": "灵气日薄",
		"omen": "The mountain gives what it always gave, but there are so many of us. At dawn the best places are taken, and the Qi tastes of stone.",
		"cost": "Everyone gathers Qi more slowly", "pay": ["spirit", 0.8, "Burn spirit stones in the halls"],
		"ways": [["land", 1, "Raise our banner over one more place beyond the valley"], ["brew", 8, "Refine %d pills to go round"]],
		"ends": ["Every morning a few of us walk over to the new ground to breathe.", "With a pill a day nobody had to get up in the dark any more.", "For ten nights the halls shone. By then the mountain had caught its breath."],
		"fail": "The mountain has got used to us, or we to it. It cost us the best days of a season."},
	"envy": {"form": 5, "pic": "banners/field", "place": "gate", "name": "The tallest tree", "han": "木秀于林",
		"omen": "At every gathering the talk stops when we come in. Nobody has anything against us, they say. They all say it.",
		"cost": "Every sect likes us a little less each day", "pay": ["spirit", 1.0, "Gifts for every gate"],
		"ways": [["allies", 1, "Swear one more alliance"], ["raids", 2, "Beat back %d attacks, so that nobody doubts it"]],
		"ends": ["Two tall trees are a wood. Nobody envies a wood.", "They had wanted to know whether it was true. Now they know.", "They sent the boxes back empty and with thanks."],
		"fail": "It has become a habit to speak badly of us. Habits are hard to beat back."},
	"pilgrims": {"form": 5, "pic": "trees/cherry", "place": "gate", "name": "Ten thousand candles", "han": "香客盈山",
		"omen": "They come to see the immortals. They camp on the stairs, they pick the blossoms, and they ask everyone who carries a bucket for a blessing.",
		"cost": "Everyone's work goes more slowly", "pay": ["meals", 1.6, "Soup for all, and then the way down"],
		"ways": [["people", 4, "Keep %d of them who can hold a broom"], ["courts", 1, "Wall in one more court, where they cannot wander"]],
		"ends": ["The new ones know how to talk to them. They were sitting on those stairs themselves.", "There is a wall now, and behind it somebody can carry a bucket in peace.", "They went down singing. We could hear it until evening."],
		"fail": "With the first cold they went. It took weeks to clear the stairs."},
}

static func fresh(g: Dictionary) -> void:
	if not g.has("burden"): g.burden = {"rng": hash(int(g.seed) * 197 + 4127) & 0xffffffff, "next": int(g.time) + 2 * Data.DAY, "now": {}, "seen": [], "past": []}

static func _ours(g: Dictionary, what: Callable) -> void:
	var keep: int = g.rng
	g.rng = g.burden.rng
	what.call()
	g.burden.rng = g.rng
	g.rng = keep

static func on(g: Dictionary) -> bool: return g.has("burden") and not g.burden.now.is_empty()
static func what(g: Dictionary) -> Dictionary: return LIST[g.burden.now.k] if on(g) else {}

## The size of our troubles, 1 to 5.
static func form(g: Dictionary) -> int:
	var n := Person.folk(g).size()
	return maxi(Stature.form(g), range(1, SIZE.size()).filter(func(i: int) -> bool: return n >= SIZE[i]).max())

static func _quiet(g: Dictionary) -> bool:
	return not (g.event or g.trib or g.bout or g.enemies or g.raiding or g.raid_warned or g.lost or War.on(g) or Roam.here(g) or First.on(g) or Vigil.on(g)) and g.get("crisis", {}).get("now", {}).is_empty()

static func count(g: Dictionary, k: String) -> int:
	match k:
		"watch": return g.rooms.filter(func(r: Dictionary) -> bool: return r.type == "tower" and r.done).size()
		"courts": return Stature.have(g, "court")
		"posts": return Person.everyone(g).filter(func(d: Dictionary) -> bool: return d.job.get("id", "") != "").size()
		"cup": return g.cup.won
		"allies": return g.sects.values().filter(func(s: Dictionary) -> bool: return s.ally).size()
	return int(Quest.count(g, k))

## Whether there is any way at all to do it here.
static func _can(g: Dictionary, k: String) -> bool:
	match LIST[k].form:
		3: return Goals.unlocked(g, "treasury") and Halls.open(g)
		4: return Region.open(g)
		5: return g.sects.values().any(func(s: Dictionary) -> bool: return not s.ally)
	return Region.open(g)

static func hourly(g: Dictionary) -> void:
	if not g.has("burden") or g.goal < Goals.FREE: return
	if on(g):
		_press(g)
		return
	if g.time < g.burden.next or not _quiet(g): return
	var h := Brain.hour(g)
	if h < 8 or h > 19: return
	var top := form(g)
	var can := LIST.keys().filter(func(k: String) -> bool: return LIST[k].form <= top and _can(g, k))
	# The newest troubles first; the old ones only come back when none is left that has not been met.
	var new_ := can.filter(func(k: String) -> bool: return k not in g.burden.seen)
	if new_:
		var most: int = new_.map(func(k: String) -> int: return LIST[k].form).max()
		can = new_.filter(func(k: String) -> bool: return LIST[k].form == most)
	else: can = can.filter(func(k: String) -> bool: return LIST[k].form >= top - 1 and k != g.burden.seen[-1])
	if can.is_empty(): return
	_ours(g, func() -> void: begin(g, Rng.pick(g, can)))

static func begin(g: Dictionary, k: String) -> void:
	var x: Dictionary = LIST[k]
	# Whoever has carried it before is asked for more.
	var again: int = g.burden.past.filter(func(p: Array) -> bool: return p[0] == k).size()
	var now := {"k": k, "since": int(g.time), "until": int(g.time) + DAYS * Data.DAY, "base": {}, "n": {}, "worse": false, "at": _spot(g, x.place)}
	for w: Array in x.ways:
		now.base[w[0]] = count(g, w[0])
		now.n[w[0]] = w[1] + (mini(again, 3) if w[1] > 1 else 0)
	g.burden.now = now
	g.burden.seen.append(k)
	Sim.say(g, x.omen, "bad")

## Where in the valley it can be seen: before the gate, at the great hall, or where the stores are.
static func _spot(g: Dictionary, place: String) -> Vector2i:
	if place != "gate":
		for t: String in (["great", "kitchen", "dorm"] if place == "hall" else ["treasury", "bank", "depot", "great", "dorm"]):
			for r: Dictionary in g.rooms: if r.type == t and r.done: return Scenes._yard(g, Vector2(Roads.door(r)))
	return Scenes.threshold(g)

## What it takes to buy oneself free: [what, how much].
static func price(g: Dictionary) -> Array:
	var p: Array = what(g).pay
	return [p[0], maxi(6, roundi(Person.everyone(g).size() * p[1] * [0.7, 1.0, 1.3][clampi(g.hard, 0, 2)]))]

static func have(g: Dictionary, i: int) -> int:
	var k: String = what(g).ways[i][0]
	return clampi(count(g, k) - g.burden.now.base[k], 0, g.burden.now.n[k])

static func way(g: Dictionary, i: int) -> String:
	var w: Array = what(g).ways[i]
	return w[2] % g.burden.now.n[w[0]] if "%d" in w[2] else w[2]

## Where one goes to do it (see Hud._to).
static func where(k: String) -> String:
	return {"people": "page:guests", "trips": "world", "raids": "battle", "watch": "build:tower", "courts": "page:courts", "tasks": "board", "posts": "page:halls", "craft": "stores:Armoury", "cup": "world", "land": "world",
		"brew": "stores:Pills", "allies": "world"}[k]

static func left(g: Dictionary) -> float: return clampf((g.burden.now.until - g.time) / float(DAYS * Data.DAY), 0, 1) if on(g) else 0.0
static func days(g: Dictionary) -> int: return maxi(0, ceili((g.burden.now.until - g.time) / float(Data.DAY))) if on(g) else 0

static func _press(g: Dictionary) -> void:
	for i in 2: if have(g, i) >= g.burden.now.n[what(g).ways[i][0]]: return _end(g, i)
	if g.time >= g.burden.now.until: return _end(g, -1)
	if int(Brain.hour(g)) == 6: _toll(g, 2.0 if g.burden.now.worse else 1.0)
	if not g.burden.now.worse and g.time - g.burden.now.since > DAYS * Data.DAY / 2:
		g.burden.now.worse = true
		Sim.say(g, "%s: it is getting worse. Nobody has done anything about it yet." % what(g).name, "bad")

## What a day of it costs, `by` times over.
static func _toll(g: Dictionary, by: float) -> void:
	by *= [0.6, 1.0, 1.25][clampi(g.hard, 0, 2)]
	var lose := func(r: String, part: float, least: int) -> void: g.stock[r] = maxi(0, int(g.stock[r]) - maxi(roundi(least * by), roundi(g.stock[r] * part * by)))
	match g.burden.now.k:
		"road": lose.call("rice", 0.08, 2)
		"watched": for r: String in ["wood", "stone"]: lose.call(r, 0.08, 2)
		"oldnew": for d: Dictionary in Person.folk(g): Person.feel(g, d, "Two tables in one hall", -roundi(3 * by), 1.2)
		"fingers": lose.call("spirit", 0.06, 1)
		"name": g.fame = maxf(0, g.fame - maxf(1.0, g.fame * 0.006) * by)
		"thin": Karma.yoke(g, "qi", 1.0 - 0.12 * by, 1.05)
		"envy": for s: Dictionary in g.sects.values(): if not s.ally: s.rel = maxf(-100, s.rel - by)
		"pilgrims": Karma.yoke(g, "work", 1.0 - 0.08 * by, 1.05)

static func can_pay(g: Dictionary) -> bool:
	if not on(g): return false
	var p := price(g)
	return g.stock[p[0]] >= p[1]

static func pay(g: Dictionary) -> bool:
	if not can_pay(g): return false
	var p := price(g)
	g.stock[p[0]] -= p[1]
	_end(g, 2)
	return true

## i: which way it was, 2 for the price, -1 when it has run its course.
static func _end(g: Dictionary, i: int) -> void:
	var x := what(g)
	var k: String = g.burden.now.k
	var hard := form(g)
	if i < 0:
		_toll(g, 4.0)
		Sim.say(g, x.fail, "bad")
		for d: Dictionary in g.disciples: Person.feel(g, d, "We let it come to this", -6, 4)
	else:
		Sim.say(g, x.ends[i], "good")
		for d: Dictionary in g.disciples: Person.feel(g, d, "We got through it together", 6, 4)
		# What was done by hand teaches something. What was paid for is only over.
		if i < 2:
			g.fame += 2 * hard
			for d: Dictionary in Person.everyone(g): d.insight = minf(100, d.insight + hard)
	g.burden.past.append([k, str(i), int(g.time / Data.DAY)])
	g.burden.now = {}
	_ours(g, func() -> void: g.burden.next = int(g.time + Rng.between(g, 4.0, 7.0) * Data.DAY))
