class_name Refit
## Specialty rooms 五行秘室: a room of ours rebuilt with things full of one element. It keeps its place and its use, takes the element, and
## does what it is for much better.
##
## r.spec = {key, tier, fine}; while the work goes on r.remake = {key, tier, p, used [materials], fee}. A better one can be built over it.

const LIST := {
	"grove": {"name": "Green Silence Hall", "han": "青木静室", "type": "hall", "el": "wood", "qi": 20, "text": "The pillars have taken root. Nobody has had to sweep since."},
	"flame": {"name": "Still Flame Hall", "han": "离火静室", "type": "hall", "el": "fire", "qi": 20, "text": "One lamp burns in the middle. It was never lit."},
	"soil": {"name": "Deep Earth Hall", "han": "厚土静室", "type": "hall", "el": "earth", "qi": 20, "text": "It stands a little lower every year, and so do your worries."},
	"edge": {"name": "White Edge Hall", "han": "庚金静室", "type": "hall", "el": "metal", "qi": 20, "text": "Every sound in it is finished cleanly."},
	"pool": {"name": "Cold Pool Hall", "han": "寒潭静室", "type": "hall", "el": "water", "qi": 20, "text": "The floor is dry. It only looks deep."},
	"five": {"name": "Hall of Five Elements", "han": "五行殿", "type": "hall", "el": "", "qi": 32, "text": "Five doors and no windows. Whatever law you bring, one of the doors is yours."},
	"herbs": {"name": "Hundred-Year Garden", "han": "百年药圃", "type": "garden", "el": "wood", "force": 0.35, "text": "A spring planted here is a hundred springs old by autumn."},
	"terrace": {"name": "Spirit Spring Terrace", "han": "灵泉稻田", "type": "field", "el": "water", "force": 0.35, "text": "The water comes up by itself, and leaves when the rice has had enough."},
	"broth": {"name": "Kitchen of the Old Stove", "han": "灵灶膳堂", "type": "kitchen", "el": "fire", "force": 0.35, "text": "The stove god lives in it, and has opinions about salt."},
	"spring": {"name": "House of Returning Spring", "han": "回春堂", "type": "infirmary", "el": "wood", "best": 0.5, "text": "The beds have buds on them. Patients are asked not to pick any."},
	"earthfire": {"name": "Earthfire Pill Hall", "han": "地火丹房", "type": "alchemy", "el": "fire", "force": 0.35, "text": "The fire comes from far below and has never once been in a hurry."},
	"star": {"name": "Star Fire Forge", "han": "天火器坊", "type": "forge", "el": "fire", "force": 0.35, "text": "At night the chimney is hard to tell from the sky."},
	"cave": {"name": "Cave Dwelling", "han": "洞府", "type": "dorm", "el": "earth", "force": 0.35, "sums": {"mood": 2}, "text": "Bigger inside than the hill it is in. People come out of it kinder."},
	"vault": {"name": "Vault under the Mountain", "han": "镇山宝库", "type": "treasury", "el": "earth", "best": 0.6, "text": "The door is a joke. The mountain on top of it is not."},
	"swords": {"name": "Field of Ten Thousand Swords", "han": "万剑坪", "type": "yard", "el": "metal", "force": 0.35, "sums": {"attack": 0.03}, "text": "They stand in the ground, hilts up, and lean towards whoever is trying hardest."},
	"rain": {"name": "Sword Rain Tower", "han": "剑雨塔", "type": "tower", "el": "metal", "force": 0.35, "text": "It is always about to rain here, and it is never water."},
	"blaze": {"name": "Heaven Fire Tower", "han": "天火塔", "type": "tower", "el": "fire", "force": 0.35, "text": "Birds do not land on it twice."},
	"still": {"name": "Still Water Pavilion", "han": "止水阁", "type": "library", "el": "water", "force": 0.35, "sums": {"insight": 0.04}, "text": "The books float a finger above the shelves, open where you left them."},
	"rest": {"name": "Hall of Settled Souls", "han": "安魂殿", "type": "ancestral", "el": "earth", "best": 0.35, "sums": {"mood": 2}, "text": "The incense goes straight up here, and nobody dreams badly."},
}
const M := [0.7, 0.85, 1.0, 1.2, 1.4]  ## what the rank of the ingredients makes of it
const STEADY := [5, 9, 13, 18, 24]  ## feng shui
const FEE := [0.4, 0.8, 1.4, 2.2, 3.2]  ## spirit stones, against the size of the room
const FINE := 0.14  ## the chance that it comes out better than it was drawn
const OPEN := 7

static func open(g: Dictionary) -> bool: return g.goal >= OPEN

static func element(r: Dictionary) -> String: return LIST[r.spec.key].el if r.has("spec") else ""

## A room that holds all five at once.
static func many(r: Dictionary) -> bool: return r.has("spec") and r.spec.key == "five" and not r.has("anchor")

static func name_of(r: Dictionary) -> String: return LIST[r.spec.key].name if r.has("spec") else Data.ROOMS[r.type].name

static func mult(s: Dictionary) -> float: return M[s.tier] * (1.2 if s.fine else 1.0)

static func force(r: Dictionary) -> float: return 1.0 + (LIST[r.spec.key].get("force", 0.0) * mult(r.spec) if r.has("spec") else 0.0)

static func qi(r: Dictionary) -> int: return roundi(LIST[r.spec.key].get("qi", 0) * mult(r.spec)) if r.has("spec") else 0

## For what a kind of room gives the whole sect: how much better the best of them does it.
static func best(g: Dictionary, type: String) -> float:
	var v := 0.0
	for r: Dictionary in g.rooms: if r.type == type and r.done and r.has("spec"): v = maxf(v, LIST[r.spec.key].get("best", 0.0) * mult(r.spec))
	return 1.0 + v

## Two alike do not count twice.
static func sums(g: Dictionary) -> Dictionary:
	var top := {}
	for r: Dictionary in g.rooms: if r.done and r.has("spec"): top[r.spec.key] = maxf(top.get(r.spec.key, 0.0), mult(r.spec))
	var out := {}
	for k: String in top: for s: String in LIST[k].get("sums", {}): out[s] = out.get(s, 0.0) + LIST[k].sums[s] * top[k]
	return out

## What it does, in words, at a rank.
static func gives(key: String, s: Dictionary) -> Array:
	var x: Dictionary = LIST[key]
	var m := mult(s)
	var out := []
	if x.has("qi"): out.append("Whoever sits here gathers Qi with +%d%%" % roundi(x.qi * m))
	if key == "five": out.append("It suits every law, and stands for a missing element in the circle of five")
	if x.has("force"):
		var n := roundi(x.force * m * 100)
		out.append({"tower": "Hits %d%% harder", "field": "Grows %d%% faster", "garden": "Grows %d%% faster", "dorm": "People sleep %d%% faster"}.get(x.type, "Everything done here goes %d%% better") % n)
	if x.has("best"): out.append({"infirmary": "The struck down recover %d%% faster still", "treasury": "Thieves carry off less still, by %d%%", "ancestral": "Offerings give the dead %d%% more peace"}[x.type] % roundi(x.best * m * 100))
	if x.has("sums"): out.append("Everyone: %s" % Items.stat_text(_times(x.sums, m)).to_lower())
	if x.el: out.append(Essence.aura_text(x.el, s.tier + 1))
	out.append("Feng shui %+d" % STEADY[s.tier])
	return out

static func _times(st: Dictionary, m: float) -> Dictionary:
	var out := {}
	for k: String in st: out[k] = st[k] * m
	return out

# --- building one ---

## Two of its element and one of the element that feeds it. The hall of five wants one of each.
static func recipe(key: String) -> Dictionary:
	var el: String = LIST[key].el
	if el == "": return {"wood": 1, "fire": 1, "earth": 1, "metal": 1, "water": 1}
	return {el: 2, _feeder(el): 1}

static func _feeder(el: String) -> String:
	for k: String in Data.GENERATES: if Data.GENERATES[k] == el: return k
	return ""

## How many of each we have at this rank or above.
static func have(g: Dictionary, key: String, tier: int) -> Dictionary:
	var out := {}
	for el: String in recipe(key): out[el] = Essence.goods(g, el).filter(func(it: Dictionary) -> bool: return it.tier >= tier).size()
	return out

static func enough(g: Dictionary, key: String, tier: int) -> bool:
	var h := have(g, key, tier)
	var need := recipe(key)
	return need.keys().all(func(el: String) -> bool: return h[el] >= need[el])

## The highest rank we have the ingredients for, or -1.
static func reach(g: Dictionary, key: String) -> int:
	for t in range(4, -1, -1): if enough(g, key, t): return t
	return -1

static func fee(key: String, tier: int) -> int: return ceili(Data.ROOMS[LIST[key].type].units * FEE[tier])

static func problem(g: Dictionary, r: Dictionary, key: String, tier: int) -> String:
	if War.on(g) or Roam.here(g): return "Not out here"
	if not open(g): return "Not before this: %s" % Goals.LIST[OPEN - 1][0]
	if not r.done: return "Finish it first"
	if r.has("up") or r.has("remake"): return "The work is under way"
	if r.has("spec") and r.spec.key == key and r.spec.tier >= tier: return "It is that already"
	if Essence.great(r) and r.anchor.legend != "stone" and r.anchor.el != LIST[key].el: return "Take the anchor out first"
	if not enough(g, key, tier): return "The ingredients are not together"
	return Works.short(g, {"spirit": fee(key, tier)})

static func begin(g: Dictionary, id: int, key: String, tier: int) -> bool:
	var r := Brain.room(g, id)
	if r.is_empty() or LIST[key].type != r.type or problem(g, r, key, tier): return false
	var used := []
	var need := recipe(key)
	for el: String in need:
		var line := Essence.goods(g, el).filter(func(it: Dictionary) -> bool: return it.tier >= tier)
		line.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.tier < b.tier)
		used += line.slice(0, need[el])
	for it: Dictionary in used: g.vault.erase(it)
	Sim.pay(g, {"spirit": fee(key, tier)})
	r.remake = {"key": key, "tier": tier, "p": 0.0, "used": used, "fee": fee(key, tier), "since": g.time}
	return true

## Everything that was set aside comes back.
static func stop(g: Dictionary, r: Dictionary) -> void:
	if not r.has("remake"): return
	g.vault.append_array(r.remake.used)
	g.stock.spirit += r.remake.fee
	r.erase("remake")
	Works._free(g, r, true)

static func work(g: Dictionary, r: Dictionary, speed: float) -> void:
	r.remake.p += speed / (Data.ROOMS[r.type].units * 9.0)
	if r.remake.p < 1: return
	r.spec = {"key": r.remake.key, "tier": r.remake.tier, "fine": Rng.chance(g.anchors, FINE)}
	r.erase("remake")
	r.erase("power")
	if r.has("anchor"):
		if not Essence.great(r): Essence.take_out(g, r)
		elif r.anchor.legend == "stone" and element(r): r.anchor.el = element(r)
	Sim.say(g, "The %s is finished." % LIST[r.spec.key].name.to_lower(), "good")
	if r.spec.fine: Sim.say(g, "It came out better than it was drawn. Nobody can say who did that. 天成", "good")
	g.fx.append({"pos": Vector2(World.room_rect(r).get_center()), "text": Elements.HAN[LIST[r.spec.key].el] if LIST[r.spec.key].el else "五行", "kind": "up"})
	g.fame += 2 + 2 * r.spec.tier
	Essence.settle(g)
	for d: Dictionary in Person.everyone(g): Arts.tally(g, d)

## When a room is taken down: its anchor, what waited for the work, and one of the things built into it.
static func undo(g: Dictionary, r: Dictionary) -> void:
	stop(g, r)
	if r.has("anchor"): g.vault.append(r.anchor)
	if r.has("spec"): g.vault.append(Essence.make(g, LIST[r.spec.key].el if LIST[r.spec.key].el else Rng.pick(g.anchors, Data.ELS), r.spec.tier))
