class_name Golden
## Forming a golden core 结丹. Nine grades, and most of the grade is decided in the days before the first strike:
## when, where, what they have taken in, how still they have become. The lightning only finishes it.

## From how many points on, best to worst. The names are in Data.CORES, in the same order.
const FROM := [112, 100, 88, 76, 64, 52, 40, 28, -999]
const STILL := 7  ## days of seclusion that count
const HOURS := {"wood": [3, 7], "fire": [9, 13], "metal": [15, 19], "water": [21, 25]}  ## earth has what lies between
const FEEDS := {"wood": "water", "fire": "wood", "earth": "fire", "metal": "earth", "water": "metal"}  ## each element and its mother

static func fresh(d: Dictionary) -> void:
	if not d.has("prep"): d.prep = {"gifts": {}, "still": 0.0, "shut": false, "fed": -1}

static func names() -> Array:
	return Data.CORES.keys()

static func grade_of(points: int) -> String:
	for i in FROM.size(): if points >= FROM[i]: return names()[i]
	return names()[-1]

## 1 to 9, 0 for none.
static func number(core: String) -> int:
	return names().find(core) + 1

## Whether they are at the gate: late Foundation, with nothing between them and a core but this.
static func near(d: Dictionary) -> bool:
	return d.stage == 6

static func hour_of(g: Dictionary) -> String:
	var h := Brain.hour(g)
	for el: String in HOURS: if h >= HOURS[el][0] and h < HOURS[el][1] or h + 24 < HOURS[el][1]: return el
	return "earth"

## Days until the season of an element begins, 0 while it lasts.
static func season_in(g: Dictionary, el: String) -> int:
	var day := int(g.time / Data.DAY)
	for n in Data.SEASON_DAYS * 5: if Data.SEASONS[(day + n) / Data.SEASON_DAYS % 5][1] == el: return n
	return 0

## Everything that counts before the lightning, itemised in points.
static func reasons(g: Dictionary, d: Dictionary, pill := false) -> Array:
	var el: String = Data.LAWS[d.law].el if d.law else "earth"
	var out := [["%s root %d" % [Data.EL_NAME[el], d.roots[el]], int(d.roots[el] * 0.12)], ["Insight %d" % d.insight, int(d.insight * 0.1)]]
	var p: Dictionary = d.prep
	for e: String in p.gifts: out.append(["%s essence taken in" % Data.EL_NAME[e], p.gifts[e]])
	if p.gifts.size() == 5: out.append(["The five Qi return to one source", 5])
	if int(p.still * 2): out.append(["%d days of stillness" % int(p.still), int(p.still * 2)])
	var a := Trib.altar(g)
	if a:
		out.append(["Feng shui of the altar", clampi(int(FengShui.score(g, a).score * 0.1), -5, 9)])
		var h := FengShui.harmony(FengShui.element(a.type, a.mat), el)
		out.append(["Altar and law", clampi(int(h * 0.3), -4, 5)])
		if Flags.flow(g, Vector2(a.x + 1.5, a.y + 1.5)): out.append(["A formation around the altar", 4])
	var s: Array = Cultivation.season(g)
	if s[1] == el: out.append(["%s favours %s" % [s[0], Data.EL_NAME[el]], 8])
	elif s[1] == FEEDS[el]: out.append(["%s feeds %s" % [s[0], Data.EL_NAME[el]], 4])
	if hour_of(g) == el: out.append(["The hour of %s" % Data.EL_NAME[el].to_lower(), 4])
	if pill: out.append(["Core-forming pill", roundi(8 * Furnace.FINER[Furnace.best(g, "gold")])])
	var worn := 0
	for slot: String in ["weapon", "armor", "charm"]: if d.gear.has(slot): worn += d.gear[slot].tier
	if worn: out.append(["What they wear", mini(9, worn)])
	if Fabao.natal(d): out.append(["A life-bound treasure", 5])
	if Person.sum(d, "core"): out.append(["Law and body", int(Person.sum(d, "core"))])
	out.append(["Mood %d" % d.mood, clampi(int((d.mood - 50) * 0.1), -5, 4)])
	if d.demon >= 15: out.append(["Inner demon %d" % d.demon, -int(d.demon * 0.2)])
	if d.get("toxin", 0.0) >= 10: out.append(["Pill poison %d" % d.toxin, -int(d.toxin * 0.2)])
	if d.scars: out.append(["Scars", -3 * d.scars.size()])
	return out.filter(func(r: Array) -> bool: return r[1] != 0)

static func points(g: Dictionary, d: Dictionary, pill := false) -> int:
	return Mind.total(reasons(g, d, pill), -999, 999)

## What nine strikes add: courage, and what is left of them at the end.
static func storm(t: Dictionary) -> int:
	return t.temper * 3 + int(t.hp / t.max_hp * 8)

## The grade if the strikes are only endured, and the grade if they are embraced.
static func forecast(g: Dictionary, d: Dictionary, pill := false) -> Array:
	var n := points(g, d, pill)
	return [grade_of(n + 3), grade_of(n + 18)]

static func grade_text(core: String) -> String:
	return Data.CORES[core][0]

# --- the days before ---

## What can be taken in for one element: [key, name, points], best first. A beast's core, or a rare herb.
static func offers(g: Dictionary, el: String) -> Array:
	var out := []
	if g.cores.get(el, 0): out.append(["core", Furnace.core_name(el), 5])
	for k: String in Furnace.SIMPLES: if Furnace.SIMPLES[k].el == el and g.simples.get(k, 0): out.append([k, Furnace.SIMPLES[k].name, 4 if Furnace.SIMPLES[k].power == 3 else 2])
	out.sort_custom(func(a: Array, b: Array) -> bool: return a[2] > b[2])
	return out

static func take_problem(g: Dictionary, d: Dictionary, el: String) -> String:
	if not near(d): return "Only in late Foundation"
	if d.prep.gifts.has(el): return "Taken in"
	if d.prep.fed == int(g.time / Data.DAY): return "One a day. It has to settle"
	if offers(g, el).is_empty(): return "Needs a %s, or a rare herb of %s" % [Furnace.core_name(el).to_lower(), Data.EL_NAME[el].to_lower()]
	return ""

static func take(g: Dictionary, d: Dictionary, el: String, key := "") -> bool:
	if take_problem(g, d, el): return false
	for o: Array in offers(g, el):
		if key and o[0] != key: continue
		if o[0] == "core": g.cores[el] -= 1
		else: g.simples[o[0]] -= 1
		d.prep.gifts[el] = o[2]
		d.prep.fed = int(g.time / Data.DAY)
		g.fx.append({"kind": "layer", "pos": d.pos, "who": d.id, "el": el, "text": Data.EL_NAME[el]})
		return true
	return false

## Behind a closed door: no work, no visitors, no fighting. Only then does the stillness gather.
static func shut(d: Dictionary, on: bool) -> void:
	d.prep.shut = on
	d.task = {}

static func hidden(d: Dictionary) -> bool:
	return d.get("prep", {}).get("shut", false) and d.stage == 6

static func hourly(g: Dictionary) -> void:
	for d: Dictionary in g.disciples:
		if hidden(d):
			if g.enemies.is_empty() and not d.downed: d.prep.still = minf(STILL, d.prep.still + 1.0 / 24)
		elif d.stage == 6 and d.prep.still > 0: d.prep.still = maxf(0, d.prep.still - 0.5 / 24)

# --- when it is done ---

static func form(g: Dictionary, d: Dictionary, t: Dictionary) -> void:
	d.core = grade_of(t.ready + storm(t))
	d.prep.shut = false
	var n := number(d.core)
	g.fame += (10 - n) * 2
	Arts.tally(g, d)
	if n > 2: return
	Sim.say(g, "The clouds over the valley turned the colour of old gold and stayed until evening. People three sects away put down their tools to look.", "good", d.id)
	for o: Dictionary in g.disciples:
		if o.id == d.id: continue
		o.insight = minf(100, o.insight + 8)
		Person.feel(g, o, "I saw the golden sky", 12, 6)

## What a core adds beside the Qi.
static func sums(d: Dictionary) -> Dictionary:
	if not d.get("core", ""): return {}
	var v: float = Data.CORES[d.core][3]
	return {"attack": v, "health": v} if v else {}
