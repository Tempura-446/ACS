class_name Haul
## Bringing it home 搬运. What is cut, dug, picked or harvested is on somebody's shoulder first, and counts from the moment it is set
## down at a store: the treasury, the great hall, a kitchen, a storehouse, or the middle of the sect while there is none of these. People take a few loads
## before they walk back, and set them down in passing when their way leads by a store.
## d.load: {res: how much}; d.loads: how many times something was added; d.laden: since when

const FULL := 3
const LONG := 200  ## steps after which nobody carries a thing about any longer
const NEAR := 3.2
const STORES := ["treasury", "great", "kitchen", "depot"]

static func take(g: Dictionary, d: Dictionary, res: String, n: int) -> void:
	if n <= 0: return
	if not d.has("load"): d.merge({"load": {}, "loads": 0, "laden": g.time}, true)
	d.load[res] = d.load.get(res, 0) + n

## One round of work is over: that was one load.
static func more(d: Dictionary) -> void:
	if d.has("load"): d.loads += 1

static func drop(g: Dictionary, d: Dictionary) -> void:
	for res: String in d.get("load", {}): g.stock[res] += d.load[res]
	clear(d)

static func clear(d: Dictionary) -> void:
	for k: String in ["load", "loads", "laden", "porting", "cart"]: d.erase(k)

## How much of it is on its way, so that nobody fetches what is coming anyway.
static func coming(g: Dictionary, res: String) -> int:
	var n := Goods.lying(g, res)
	for d: Dictionary in g.disciples: if d.has("load"): n += d.load.get(res, 0)
	return n

## The nearest place where things are set down.
static func store(g: Dictionary, d: Dictionary) -> Vector2i:
	var best := World.center(g) + Vector2i(0, 2)
	var far := 1e9
	for r: Dictionary in g.rooms:
		if not r.done or r.type not in STORES: continue
		var p := Roads.way_in(g, r)
		var v := d.pos.distance_to(Vector2(p)) as float
		if v < far and World.reachable(g, p.x, p.y):
			far = v
			best = p
	return best

## Time to go home with it?
static func due(g: Dictionary, d: Dictionary) -> bool:
	if not d.has("load") or d.food < 18 or d.rest < 22: return false  # first things first
	return d.loads >= FULL or g.time - d.laden > LONG or d.food < 45 or d.rest < 45 or Brain.hour(g) >= 20

static func passing(g: Dictionary, d: Dictionary) -> void:
	if d.has("load") and d.pos.distance_to(Vector2(store(g, d))) < NEAR: drop(g, d)

## Whoever left the valley, or was carried off, had given it to somebody.
static func daily(g: Dictionary) -> void:
	if War.on(g) or Roam.here(g): return
	for d: Dictionary in Person.everyone(g): if d.has("load") and not g.disciples.has(d): drop(g, d)

## The thing one sees them carry: the bulkiest.
static func seen(d: Dictionary) -> String:
	var l: Dictionary = d.get("load", {})
	for k: String in ["wood", "rice", "stone", "ore", "hide", "herbs", "spirit"]: if l.get(k, 0) > 0: return k
	return ""
