class_name Zodiac
## The twelve signs 十二生肖. Everyone is born under one: the sign of the year they were born in, and a season on the mountain
## is a year of a life. A sign gives a little of its own nature, gets on with some and not with others, and once in twelve
## years it comes round again: 本命年, a year of danger and of sudden understanding.
## There are also twelve jades, one for each. They belong to nobody and turn up by luck. All twelve together wake something.
##
## g.zodiac: rng (numbers of its own, so nothing else in a valley changes), shift (which sign the first year had),
## seen {sign: true}, whole (all twelve are here), year (the last one that was announced).

const ORDER := ["rat", "ox", "tiger", "rabbit", "dragon", "snake", "horse", "goat", "monkey", "rooster", "dog", "pig"]
const SIGNS := {
	"rat": {"name": "Rat", "han": "子鼠", "char": "鼠", "el": "water", "gift": {"find": 0.25}, "jade": {"find": 0.5}, "kind": "gourd", "text": "Knows where everything is, and where it was before."},
	"ox": {"name": "Ox", "han": "丑牛", "char": "牛", "el": "earth", "gift": {"work": 0.06}, "jade": {"work": 0.22}, "kind": "gourd", "text": "Is still at it when the others have gone to supper."},
	"tiger": {"name": "Tiger", "han": "寅虎", "char": "虎", "el": "wood", "gift": {"attack": 0.05}, "jade": {"attack": 0.22}, "kind": "needle", "text": "Goes first, and asks afterwards."},
	"rabbit": {"name": "Rabbit", "han": "卯兔", "char": "兔", "el": "wood", "gift": {"dodge": 3}, "jade": {"dodge": 7}, "kind": "root", "text": "Was here a moment ago."},
	"dragon": {"name": "Dragon", "han": "辰龙", "char": "龙", "el": "earth", "gift": {"qi": 5}, "jade": {"qi": 16}, "kind": "scale", "text": "Breathes in, and the clouds come closer."},
	"snake": {"name": "Snake", "han": "巳蛇", "char": "蛇", "el": "fire", "gift": {"insight": 0.08}, "jade": {"insight": 0.42}, "kind": "brush", "text": "Says little, and has thought about it for a long time."},
	"horse": {"name": "Horse", "han": "午马", "char": "马", "el": "fire", "gift": {"hunger": 0.15}, "jade": {"hunger": 0.3, "work": 0.1}, "kind": "bell", "text": "A long road is only a short one with more of it."},
	"goat": {"name": "Goat", "han": "未羊", "char": "羊", "el": "earth", "gift": {"heal": 0.3}, "jade": {"heal": 0.6, "health": 0.08}, "kind": "root", "text": "Bends, and is standing again by morning."},
	"monkey": {"name": "Monkey", "han": "申猴", "char": "猴", "el": "metal", "gift": {"crit": 3}, "jade": {"crit": 7}, "kind": "mirror", "text": "Finds the one place nobody was guarding."},
	"rooster": {"name": "Rooster", "han": "酉鸡", "char": "鸡", "el": "metal", "gift": {"break": 3}, "jade": {"break": 6}, "kind": "bell", "text": "Is awake when the light comes, every time."},
	"dog": {"name": "Dog", "han": "戌狗", "char": "狗", "el": "earth", "gift": {"armor": 0.02}, "jade": {"armor": 0.12}, "kind": "scale", "text": "Stands in the doorway."},
	"pig": {"name": "Pig", "han": "亥猪", "char": "猪", "el": "water", "gift": {"health": 0.06}, "jade": {"health": 0.22}, "kind": "gourd", "text": "Sleeps well, eats well, and is very hard to upset."},
}
const THREAD := 2  ## spirit stones for a red thread
const NEAR := 3.0  ## how close two have to stand to feel each other's sign in a fight

static func setup(g: Dictionary) -> void:
	var own := {"rng": hash(int(g.seed) * 47 + 1212) & 0xffffffff}
	g.zodiac = {"shift": Rng.i(own, 0, 11), "seen": {}, "whole": false, "year": -1, "rng": own.rng}

# --- the years ---

static func turn(t: float) -> int: return floori(t / float(Data.YEAR))

static func sign_at(g: Dictionary, t: float) -> String: return ORDER[posmod(turn(t) + g.zodiac.shift, 12)]

static func now(g: Dictionary) -> String: return sign_at(g, g.time)

## Gives somebody the sign they were born under. It never changes.
static func mark(g: Dictionary, d: Dictionary, at: float) -> void:
	if not d.has("sign"): d.sign = sign_at(g, at)

static func of(d: Dictionary) -> String: return d.get("sign", "")

static func own_year(g: Dictionary, d: Dictionary) -> bool: return of(d) != "" and of(d) == now(g)

## Whether their own year still means them harm.
static func perilous(g: Dictionary, d: Dictionary) -> bool:
	return own_year(g, d) and not g.zodiac.whole and d.get("thread", -1) != turn(g.time)

static func born_now(g: Dictionary) -> Array: return g.disciples.filter(func(d: Dictionary) -> bool: return own_year(g, d))

static func bare(g: Dictionary) -> Array: return g.disciples.filter(func(d: Dictionary) -> bool: return perilous(g, d))

## A red thread round the wrist of everyone whose year it is. It keeps the danger off and leaves the understanding.
static func tie(g: Dictionary) -> bool:
	var who := bare(g)
	var cost := {"spirit": THREAD * who.size()}
	if who.is_empty() or not Sim.can_afford(g, cost): return false
	Sim.pay(g, cost)
	for d: Dictionary in who:
		d.thread = turn(g.time)
		Person.feel(g, d, "A red thread for my own year", 5, 5)
	Sim.say(g, "Red threads are tied for everyone whose year it is.", "good")
	return true

# --- who gets on with whom ---

## 2 for the six pairs 六合, 1 for the four threes 三合, -1 for the six clashes 六冲, 0 for the rest.
static func fit(a: String, b: String) -> int:
	var i := ORDER.find(a)
	var j := ORDER.find(b)
	if i < 0 or j < 0 or i == j: return 0
	if (i + j) % 12 == 1: return 2
	if absi(i - j) == 6: return -1
	return 1 if absi(i - j) % 4 == 0 else 0

static func fit_text(a: Dictionary, b: Dictionary) -> String:
	return {2: "%s and %s: one of the six pairs 六合", 1: "%s and %s: of the same three 三合", -1: "%s and %s: their signs clash 六冲"}.get(fit(of(a), of(b)), "") % [SIGNS[of(a)].name, SIGNS[of(b)].name] if fit(of(a), of(b)) else ""

## The signs that go with this one, and the one that does not.
static func friends(k: String) -> Array: return ORDER.filter(func(o: String) -> bool: return fit(k, o) > 0)

static func foe(k: String) -> String: return ORDER[(ORDER.find(k) + 6) % 12]

## What an hour in the same place does to a bond, on top of everything else.
static func warmth(a: Dictionary, b: Dictionary) -> float: return [-0.2, 0.0, 0.15, 0.25][fit(of(a), of(b)) + 1]

## How much harder someone hits with these people beside them. Three of a kind standing together are worth the most.
static func beside(g: Dictionary, d: Dictionary) -> float:
	var k := of(d)
	if k == "": return 1.0
	var best := 0
	var worst := 0
	var three := {}
	for o: Dictionary in g.disciples:
		if o.pos.distance_squared_to(d.pos) > NEAR * NEAR or o.id == d.id or o.downed or o.task.get("kind", "") != "fight": continue
		var f := fit(k, of(o))
		best = maxi(best, f)
		worst = mini(worst, f)
		if f == 1: three[of(o)] = true
	if three.size() == 2: return 1.12
	return 1.0 + (0.07 if best == 2 else 0.05 if best == 1 else 0.0) - (0.04 if worst < 0 else 0.0)

# --- what a sign gives ---

static func sums(g: Dictionary, d: Dictionary) -> Dictionary:
	var k := of(d)
	if k == "": return {}
	var out := {}
	for s: String in SIGNS[k].gift: out[s] = SIGNS[k].gift[s] * (2.0 if g.zodiac.whole else 1.0)
	if g.zodiac.whole: out.qi = out.get("qi", 0.0) + 8.0
	return out

static func gift_text(k: String) -> String: return Items.stat_text(SIGNS[k].gift)

# --- the twelve jades ---

static func is_jade(it: Dictionary) -> bool: return it.has("jade")

static func suits(it: Dictionary, d: Dictionary) -> bool: return is_jade(it) and it.jade == of(d)

static func stats(it: Dictionary, d: Dictionary) -> Dictionary:
	var out := {}
	for s: String in SIGNS[it.jade].jade: out[s] = SIGNS[it.jade].jade[s] * (2.0 if suits(it, d) else 1.0)
	return out

static func make(g: Dictionary, k: String) -> Dictionary:
	var it := {"id": g.next_id, "slot": "charm", "kind": SIGNS[k].kind, "tier": 3, "grade": 3, "maker": "", "loan": false, "hidden": false, "name": "Jade of the %s" % SIGNS[k].name, "jade": k, "el": SIGNS[k].el}
	g.next_id += 1
	return it

## Every jade that is ours: {sign: who has it, or {} for the stores}. What travels home with a party counts already.
static func ours(g: Dictionary) -> Dictionary:
	var out := {}
	for it: Dictionary in g.vault: if is_jade(it): out[it.jade] = {}
	for d: Dictionary in Person.everyone(g): for it: Dictionary in Items.all_of(d): if is_jade(it): out[it.jade] = d
	for t: Dictionary in g.region.trips: for f: Array in t.finds: if is_jade(f[1]): out[f[1].jade] = Person.any(g, f[0])
	return out

static func missing(g: Dictionary) -> Array:
	var have := ours(g)
	return ORDER.filter(func(k: String) -> bool: return not have.has(k))

## A chance in percent that one of those we lack turns up here. Returns it, or {}. A sign somebody was born under is likelier.
static func luck(g: Dictionary, percent: float) -> Dictionary:
	if g.goal < 4: return {}
	var z: Dictionary = g.zodiac
	if not Rng.chance(z, percent / 100.0): return {}
	var left := missing(g)
	if left.is_empty(): return {}
	var pool := left.duplicate()
	for d: Dictionary in g.disciples: if left.has(of(d)): pool.append(of(d))
	return make(g, Rng.pick(z, pool))

## The same, straight into the stores. `how` says where from.
static func turn_up(g: Dictionary, percent: float, how: String) -> bool:
	var it := luck(g, percent)
	if it.is_empty(): return false
	g.vault.append(it)
	Sim.say(g, how % it.name, "good")
	settle(g)
	return true

## The same, for a party on the road.
static func on_road(g: Dictionary, percent: float, t: Dictionary) -> void:
	var it := luck(g, percent)
	if it.is_empty() or t.is_empty() or t.party.is_empty(): return
	t.finds.append([t.party[0].id, it])
	Sim.say(g, "%s dug something green out of the dust: %s." % [Lives.short(t.party[0]), it.name], "good", t.party[0].id)
	settle(g)

## Whether all twelve are here. They wake together, and sleep when one of them leaves.
static func settle(g: Dictionary) -> void:
	var z: Dictionary = g.zodiac
	var have := ours(g)
	for k: String in have: z.seen[k] = true
	var whole := have.size() == 12
	if whole == z.whole: return
	z.whole = whole
	for d: Dictionary in Person.everyone(g): Arts.tally(g, d)
	if whole:
		g.fame += 25
		for d: Dictionary in g.disciples: Person.feel(g, d, "The twelve jades woke", 14, 8)
		Sim.say(g, "Twelve jades lie in one circle, and each of them has opened its eyes. 十二生肖 are whole.", "good")
	else: Sim.say(g, "One of the twelve jades has left us, and the others have closed their eyes.", "bad")

static func hourly(g: Dictionary) -> void:
	settle(g)
	_pedlar(g)
	var z: Dictionary = g.zodiac
	if turn(g.time) == z.year: return
	var first: bool = z.year < 0
	z.year = turn(g.time)
	if first: return
	var who := born_now(g)
	Sim.say(g, "The year of the %s begins." % SIGNS[now(g)].name + ((" It is the own year of %s." % ", ".join(who.map(func(d: Dictionary) -> String: return Lives.short(d)))) if who else ""), "info")

# --- someone sells one ---

const PRICE := 38

## Three days in a hundred bring an old man with a tray, and he does not know what he has. Or he does.
static func _pedlar(g: Dictionary) -> void:
	if int(Brain.hour(g)) != 15 or g.goal < 4 or g.raid_warned or Saga._busy(g) or War.on(g) or Roam.on(g): return
	var it := luck(g, 3)
	if it: g.event = {"id": "jade", "item": it, "real": Rng.chance(g.zodiac, 0.75), "price": Rng.i(g.zodiac, PRICE - 10, PRICE + 14)}

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	var eye := _eye(g)
	var ways := [["Buy it for %d spirit stones" % e.price, "Three times in four it is the real one", g.stock.spirit >= e.price]]
	# Said only when it can be done, so that the second answer and the last are always open.
	if eye and g.stock.spirit >= e.price + 8: ways.append(["Let %s look at it first" % Lives.short(eye), "Forging %d: %d%% to see through it, and he will know we looked. If it is real, it costs 8 more" % [int(eye.skills.craft), _sees(eye)], true])
	ways.append(["Send him on his way", "Nothing happens", true])
	return {"title": "A tray of green stones", "text": "An old pedlar has walked up from the road. Among the glass on his tray lies a jade with a %s on it, and it is warm. \"From my grandmother,\" he says, and looks at the clouds." % (SIGNS[e.item.jade].name as String).to_lower(), "options": ways}

static func _eye(g: Dictionary) -> Dictionary:
	var best := {}
	for d: Dictionary in g.disciples: if not d.downed and d.skills.craft >= 3 and (best.is_empty() or d.skills.craft > best.skills.craft): best = d
	return best

static func _sees(d: Dictionary) -> int: return clampi(roundi(40 + d.skills.craft * 4), 0, 95)

static func choose(g: Dictionary, i: int) -> void:
	var v := view(g)
	if i < 0 or i >= v.options.size() or not v.options[i][2]: return
	var e: Dictionary = g.event
	g.event = {}
	if i == v.options.size() - 1: return
	var pay: int = e.price
	if i == 1:
		if not e.real and Rng.chance(g.zodiac, _sees(_eye(g)) / 100.0):
			Sim.say(g, "%s held it against the light and gave it back. Painted glass. The old man bowed, and was gone very quickly." % _eye(g).name, "good")
			return
		if e.real: pay += 8
	Sim.pay(g, {"spirit": pay})
	if e.real:
		g.vault.append(e.item)
		Sim.say(g, "%s is ours." % e.item.name, "good")
		settle(g)
	else: Sim.say(g, "By evening the paint had come off on somebody's thumb. It was glass.", "bad")
