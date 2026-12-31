class_name Climate
## Heat and cold 寒暑. The season and the sky set the air outside, walls keep part of it out, and fires and ice change it for
## the rooms beside them as well. People carry what they have been through: a cold morning is still in the bones at noon.

## What the air is like halfway through each season.
const AIR := {"Spring": 15.0, "Summer": 30.0, "Late summer": 26.0, "Autumn": 14.0, "Winter": -4.0}
const EVEN := 18.0  ## what walls lean towards
const WALLS := {"timber": 0.4, "brick": 0.6, "stone": 0.5, "bronze": 0.25, "jade": 0.55}  ## the share of the weather that stays outside
const INSIDE := {"forge": 14.0, "kitchen": 8.0, "alchemy": 10.0, "kiln": 30.0, "frost": -30.0, "cellar": -20.0}
const BESIDE := {"forge": 7.0, "kitchen": 4.0, "alchemy": 5.0, "kiln": 9.0, "frost": -9.0, "cellar": -5.0}
const THINGS := {"brazier": 5.0, "basin": -3.0}
const NEAR := 2  ## tiles within which one room warms another
const STOVE := 12.0
const LIVED := ["dorm", "long", "hall", "infirmary", "library", "ancestral"]  ## where a stove is lit on cold nights
const LIT_AT := 9.0
const EASY := Vector2(7, 29)  ## what a mortal in a plain robe can stand for hours
const REALM := [Vector2(0, 0), Vector2(-8, 6), Vector2(-16, 13), Vector2(-60, 60)]
const LAW := {"fire": Vector2(-3, 12), "water": Vector2(-12, 3)}
const DRESS := {"robe": Vector2(-3, 1), "mail": Vector2(-1, -2), "cloak": Vector2(-8, 0)}
const ILL := {"chill": ["A chill 风寒", "%s has caught a chill, and shivers beside the stove."], "heat": ["Heatstroke 中暑", "%s fell over in the heat. Somebody poured a bucket over them."]}
const CARE := 8.0  ## degrees too many before someone can fall ill

static func fresh(g: Dictionary) -> void:
	if not g.has("spoilt"): g.spoilt = -1

# --- the air ---

static func mean(g: Dictionary, at := -1) -> float:
	var t: int = g.time if at < 0 else at
	var day := int(t / Data.DAY)
	var i := int(day / Data.SEASON_DAYS) % 5
	var v: float = AIR[Data.SEASONS[i][0]]
	# The first day of a season still remembers the last one.
	if day % Data.SEASON_DAYS == 0 and day > 0: v = (v + AIR[Data.SEASONS[(i + 4) % 5][0]]) / 2.0
	return v + float(absi(hash(int(g.seed) * 131 + day * 17)) % 9 - 4)

## Out of doors, now.
static func outside(g: Dictionary) -> float:
	if Realm.fighting(g): return EVEN
	var v := mean(g) + 4.0 * cos((Brain.hour(g) - 14.0) / 24.0 * TAU)
	if Sim.weather(g) in ["rain", "snow"]: v -= 3.0
	return v + Hardship.mod(g, "air", 0.0)

## What a room is like inside, and why: {"at", "why": [[words, degrees]]}. `r` needs type, mat, x, y, and id when it exists.
static func reading(g: Dictionary, r: Dictionary) -> Dictionary:
	var out := outside(g)
	var v := out
	var why := [["Outside", roundi(out)]]
	var roof: bool = r.type not in Data.OPEN_AIR
	var add := func(text: String, by: float) -> void:
		if roundi(by): why.append([text, roundi(by)])
	if roof:
		var kept: float = (EVEN - out) * minf(0.9, WALLS[r.mat] + (Works.SKIN[Works.grade(r)] if r.type in LIVED else 0.0))
		add.call("Walls of %s" % Data.MATS[r.mat].name.to_lower(), kept)
		v += kept
	if INSIDE.has(r.type):
		add.call("The fire inside" if INSIDE[r.type] > 0 else "The ice inside", INSIDE[r.type])
		v += INSIDE[r.type]
	if Essence.heat(r):
		add.call(r.anchor.name if r.has("anchor") else Refit.name_of(r), Essence.heat(r))
		v += Essence.heat(r)
	if roof and v < EVEN and "crow" in g.anchors.awake:
		add.call("Golden Crow's Feather", EVEN - v)
		v = EVEN
	var mine := Rect2i(r.x, r.y, Data.ROOMS[r.type].w, Data.ROOMS[r.type].h).grow(NEAR)
	var beside := 0.0
	for o: Dictionary in g.rooms:
		if o.id == r.get("id", -1) or not o.done or not BESIDE.has(o.type) or not mine.intersects(World.room_rect(o)): continue
		var sum := clampf(beside + BESIDE[o.type], -16, 16)
		add.call("Beside the %s" % Data.ROOMS[o.type].name.to_lower(), sum - beside)
		beside = sum
	var near := 0.0
	for o: Dictionary in g.decor:
		if not THINGS.has(o.kind) or not mine.has_point(Vector2i(o.x, o.y)): continue
		var sum := clampf(near + THINGS[o.kind], -9, 10)
		add.call("%s nearby" % Data.DECOR[o.kind].name, sum - near)
		near = sum
	v += beside + near
	if r.get("lit", 0) > g.time:
		add.call("The stove is lit", STOVE)
		v += STOVE
	return {"at": clampf(v, -40, 70), "why": why}

## The same number, as it was at the last full hour. Cheap enough to ask for every step.
static func air(g: Dictionary, r: Dictionary) -> float:
	if not r.has("air"): r.air = reading(g, r).at
	return r.air

static func word(t: float) -> String:
	if t < -8: return "Bitter cold"
	if t < 3: return "Freezing"
	if t < 10: return "Chilly"
	if t < 27: return "Pleasant"
	if t < 35: return "Hot"
	return "Scorching"

## Where someone is standing.
static func at(g: Dictionary, d: Dictionary) -> float:
	var r: Dictionary = {}
	var p := Vector2i(d.pos.round())
	for o: Dictionary in g.rooms:
		if p.x < o.x or p.y < o.y or not o.done: continue
		var kind: Dictionary = Data.ROOMS[o.type]
		if p.x < o.x + kind.w and p.y < o.y + kind.h:
			r = o
			break
	if r: return air(g, r)
	var v := outside(g)
	for o: Dictionary in g.decor: if THINGS.has(o.kind) and absi(o.x - p.x) <= NEAR and absi(o.y - p.y) <= NEAR: return v + THINGS[o.kind]
	return v

## How fast things grow in this air.
static func growth(t: float) -> float:
	if t < 3: return 0.5
	return 0.8 if t < 6 or t > 38 else 1.0

# --- people ---

## The coldest and the hottest someone can stand for hours without harm.
static func bears(d: Dictionary) -> Vector2:
	var v: Vector2 = EASY + REALM[mini(3, Person.realm(d))]
	if d.law and LAW.has(Data.LAWS[d.law].el): v += LAW[Data.LAWS[d.law].el]
	if d.get("gear", {}).has("armor"):
		var it: Dictionary = d.gear.armor
		v += DRESS.get(it.kind, Vector2.ZERO) + Vector2(-1, 1) * it.get("tier", 0)
		match Items.element(it):
			"fire": v.x -= 4
			"water": v.y += 4
	if d.traits.has("hardy"): v += Vector2(-4, 4)
	if d.traits.has("toolborn"): v += Vector2(-20, 20)
	return v + Vector2(-2, 2) * Flesh.place(d)

## Degrees beyond what they can stand: below zero for cold, above for heat.
static func strain(d: Dictionary, t := INF) -> float:
	var x: float = d.get("warm", EVEN) if t == INF else t
	var b := bears(d)
	return minf(0, x - b.x) + maxf(0, x - b.y)

static func work(d: Dictionary) -> float:
	return (1.0 - minf(0.3, absf(strain(d)) * 0.025)) * (0.7 if d.get("ill", {}) else 1.0)

static func text(d: Dictionary) -> String:
	var b := bears(d)
	var s := strain(d)
	var how := "Comfortable" if absf(s) < 1 else (("Cold" if s > -CARE else "Freezing") if s < 0 else ("Too hot" if s < CARE else "Overheated"))
	return "%s. They can stand %d° to %d°." % [how, roundi(b.x), roundi(b.y)] if Person.realm(d) < 3 else "Weather no longer reaches them."

## What the air of a place does for gathering Qi there: [[reason, percent]].
static func qi(g: Dictionary, d: Dictionary, r: Dictionary) -> Array:
	var t := air(g, r) if r else outside(g)
	var out := []
	var el: String = Data.LAWS[d.law].el if d.law else ""
	if el == "fire" and t > 27: out.append(["Fierce heat feeds a fire law", mini(35, roundi((t - 27) * 1.3))])
	elif el == "fire" and t < 3: out.append(["Too cold for a fire law", maxi(-20, roundi(t - 3))])
	elif el == "water" and t < 5: out.append(["Bitter cold feeds a water law", mini(35, roundi((5 - t) * 1.3))])
	elif el == "water" and t > 32: out.append(["Too hot for a water law", maxi(-20, roundi(32 - t))])
	var s := strain(d, t)
	if absf(s) >= 2: out.append(["Too cold to sit still" if s < 0 else "Too hot to sit still", -mini(30, roundi(absf(s) * 1.4))])
	return out

static func hourly(g: Dictionary) -> void:
	if War.on(g): return
	for r: Dictionary in g.rooms: r.air = reading(g, r).at
	var out := outside(g)
	Sim.each(g, g.disciples, func(some: Array) -> void: for d: Dictionary in some: if Person.find(g, d.id): _feel(g, d, out))

static func _feel(g: Dictionary, d: Dictionary, out: float) -> void:
	var here := at(g, d)
	if here < 14 and d.task.get("kind", "") in ["build", "farm", "gather", "train", "spar", "hunt"]: here += 4  # moving about keeps warm
	d.warm = lerpf(d.get("warm", EVEN), here, 0.3)
	var s := strain(d)
	if d.ill and g.time >= d.ill.until:
		d.ill = {}
		Person.feel(g, d, "On my feet again", 5, 1)
	if absf(s) >= 3:
		var bad := absf(s) >= CARE
		Person.feel(g, d, ("Frozen to the bone" if bad else "Cold hands") if s < 0 else ("Stifling heat" if bad else "Sweat in the eyes"), -8 if bad else -4, 0.2)
		# Those who temper the body take weather as a whetstone.
		if d.flesh.on: Flesh.gain(d, 2.5)
	elif out < 3 and here > 11 and here < 28: Person.feel(g, d, "A warm room in winter", 4, 0.3)
	if d.ill or absf(s) < CARE or g.goal < 4: return
	var odds: float = [0.004, 0.008, 0.013][g.hard] * (absf(s) - CARE + 2) / 3.0 * (0.5 if d.traits.has("hardy") else 1.0)
	if Rng.chance(g, odds): sicken(g, d, "chill" if s < 0 else "heat")

static func sicken(g: Dictionary, d: Dictionary, kind: String) -> void:
	if g.time < g.year.safe: return
	if g.pills.heal > 0:
		Furnace.swallow(g, d, "heal")
		Sim.say(g, ("%s was shivering, and a mending pill put them right." if kind == "chill" else "%s went grey in the heat, and a mending pill put them right.") % d.name, "info", d.id)
		return
	var bed: bool = g.rooms.any(func(r: Dictionary) -> bool: return r.type == "infirmary" and r.done)
	d.ill = {"kind": kind, "until": g.time + int((1.5 if bed else 3.0) * Data.DAY)}
	d.hp = maxf(6, d.hp - Person.max_hp(d) * 0.2)
	d.rest = maxf(0, d.rest - 25)
	Person.feel(g, d, "Ill", -6, 1.5 if bed else 3.0)
	Habit.lesson(d, "cold" if kind == "chill" else "heat", 1.0)
	Sim.say(g, ILL[kind][1] % d.name, "bad", d.id)

# --- the stores ---

static func cellar(g: Dictionary) -> bool:
	return g.rooms.any(func(r: Dictionary) -> bool: return r.type == "cellar" and r.done)

## Rooms that will want a fire tonight.
static func cold_rooms(g: Dictionary) -> Array:
	return g.rooms.filter(func(r: Dictionary) -> bool: return r.done and r.type in LIVED and air(g, r) - (STOVE if r.get("lit", 0) > g.time else 0.0) < LIT_AT)

## How much timber the stoves will want through a whole winter.
static func winter_wood(g: Dictionary) -> int:
	return g.rooms.filter(func(r: Dictionary) -> bool: return r.type in LIVED).size() * Data.SEASON_DAYS * _logs(g)

static func _logs(g: Dictionary) -> int: return 2 if g.hard == 2 else 1

static func daily(g: Dictionary) -> void:
	if g.goal >= 1 and g.standing.get("stoves", true):
		var out := 0
		for r: Dictionary in cold_rooms(g):
			if g.stock.wood < _logs(g):
				out += 1
				continue
			g.stock.wood -= _logs(g)
			r.lit = g.time + Data.DAY
			r.air = reading(g, r).at
		if out: Sim.say(g, "There is no timber left for the stoves. The rooms are cold tonight.", "bad")
	if mean(g) < 23 or cellar(g): return
	var lost := {}
	for x: Array in [["meals", 0.14], ["rice", 0.03]]:
		var n := int(g.stock[x[0]] * x[1] * [0.6, 1.0, 1.4][g.hard] + 0.5)
		if n > 0:
			g.stock[x[0]] -= n
			lost[x[0]] = n
	var now := int(g.time / Data.DAY / Data.SEASON_DAYS)
	if lost and g.spoilt != now:
		g.spoilt = now
		Sim.say(g, "The heat has got into the stores: %s spoiled in one night. An ice cellar would keep them." % Sim.cost_text(lost), "bad")
