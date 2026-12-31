class_name Talisman
## Talismans 符箓, drawn by the master's own hand. The paper shows a figure of a few strokes; how close the finger keeps
## to it, in the right order and direction and without letting the ink dry between strokes, is how good the talisman is.
## This holds the figures, the judging and what each one does. The paper itself is ui/talisman_view.gd.

const DAILY := 6  ## sheets a day before the hand shakes
const THROWN := 3  ## in one battle
const GAP := 60  ## steps between two in a battle
const TALL := 1.5  ## the paper is one wide and this high
const MOST := 12  ## of one kind
const POWER := [0.7, 1.0, 1.35, 1.8]
const FROM := [35, 58, 76, 90]  ## the score each grade begins at. Below the first it is only ink
const LEARN := 4  ## good ones until the next figure opens
const DRY := 1.6  ## seconds between two strokes before the Qi begins to leak

## name, where it is used (fight, person, trip, sect), what it does, paper and ink, and the strokes.
## A stroke is [curved, x, y, x, y, ...]: a curve runs through all of its points, a straight one turns at them.
const KINDS := {
	"ward": {"name": "Guarding talisman", "use": "fight", "el": "earth", "does": "A shield worth %d%% of their health for the three worst off", "by": 28.0, "cost": {"wood": 1, "spirit": 1},
		"strokes": [[false, 0.26, 0.38, 0.5, 0.2, 0.74, 0.38], [false, 0.5, 0.24, 0.5, 1.28], [true, 0.5, 0.52, 0.76, 0.66, 0.5, 0.82, 0.24, 0.66, 0.5, 0.52], [true, 0.26, 1.12, 0.5, 1.02, 0.74, 1.12]]},
	"flame": {"name": "Fire talisman", "use": "fight", "el": "fire", "does": "Burns the strongest enemy for %d%% of our best fighter's hit", "by": 330.0, "cost": {"wood": 1, "spirit": 1},
		"strokes": [[true, 0.5, 0.18, 0.36, 0.42, 0.56, 0.62, 0.44, 0.86], [true, 0.28, 0.6, 0.2, 0.9, 0.34, 1.16, 0.5, 1.26], [true, 0.72, 0.56, 0.8, 0.88, 0.68, 1.14, 0.5, 1.26]]},
	"calm": {"name": "Clear heart talisman", "use": "person", "el": "water", "does": "Inner demon -%d, and a lighter heart for two days", "by": 26.0, "cost": {"wood": 1, "spirit": 1},
		"strokes": [[true, 0.24, 0.3, 0.38, 0.22, 0.5, 0.3, 0.62, 0.38, 0.76, 0.3], [true, 0.5, 0.46, 0.72, 0.68, 0.5, 0.9, 0.3, 0.7, 0.48, 0.58, 0.58, 0.7, 0.48, 0.78], [false, 0.3, 1.14, 0.7, 1.14]]},
	"mend": {"name": "Spring talisman", "use": "fight", "el": "wood", "does": "Heals the worst hurt of us by %d%% of their health", "by": 45.0, "cost": {"wood": 1, "spirit": 1},
		"strokes": [[false, 0.5, 0.2, 0.5, 1.28], [true, 0.5, 0.46, 0.34, 0.42, 0.22, 0.28], [true, 0.5, 0.62, 0.66, 0.58, 0.78, 0.44], [true, 0.22, 1.0, 0.36, 1.18, 0.5, 1.22, 0.64, 1.18, 0.78, 1.0]]},
	"bind": {"name": "Binding talisman", "use": "fight", "el": "metal", "does": "Holds their captain still for %d breaths", "by": 4.0, "cost": {"wood": 1, "spirit": 2},
		"strokes": [[false, 0.24, 0.26, 0.76, 0.26, 0.76, 0.62, 0.24, 0.62, 0.24, 0.26], [false, 0.26, 0.76, 0.74, 1.24], [false, 0.74, 0.76, 0.26, 1.24], [false, 0.5, 0.36, 0.5, 0.52]]},
	"swift": {"name": "Swift road talisman", "use": "trip", "el": "wood", "does": "Takes %d%% off the road that is left", "by": 30.0, "cost": {"wood": 1, "spirit": 1},
		"strokes": [[false, 0.26, 0.24, 0.72, 0.4, 0.3, 0.6, 0.7, 0.8], [true, 0.24, 0.92, 0.5, 0.84, 0.76, 0.96, 0.7, 1.16, 0.44, 1.2, 0.22, 1.28]]},
	"veil": {"name": "Veiling talisman", "use": "sect", "el": "water", "does": "Thieves cannot find the valley for %d more days", "by": 5.0, "cost": {"wood": 1, "spirit": 2},
		"strokes": [[true, 0.22, 0.4, 0.5, 0.2, 0.78, 0.4], [true, 0.22, 0.62, 0.5, 0.42, 0.78, 0.62], [true, 0.2, 0.86, 0.5, 0.7, 0.8, 0.86, 0.5, 1.02, 0.2, 0.86], [false, 0.5, 1.08, 0.5, 1.28]]},
	"rain": {"name": "Sweet rain talisman", "use": "sect", "el": "water", "does": "Everything planted grows %d%% at once", "by": 28.0, "cost": {"wood": 1, "spirit": 1},
		"strokes": [[false, 0.24, 0.24, 0.76, 0.24], [true, 0.24, 0.44, 0.38, 0.36, 0.5, 0.44, 0.62, 0.52, 0.76, 0.44], [false, 0.34, 0.64, 0.28, 0.9], [false, 0.54, 0.64, 0.48, 0.9], [false, 0.74, 0.64, 0.68, 0.9], [true, 0.24, 1.14, 0.5, 1.26, 0.76, 1.14]]},
	"thunder": {"name": "Five thunders talisman", "use": "fight", "el": "metal", "does": "Lightning on everyone near their captain, for %d%% of our best fighter's hit", "by": 200.0, "cost": {"wood": 1, "spirit": 4},
		"strokes": [[false, 0.28, 0.2, 0.72, 0.2], [false, 0.62, 0.2, 0.34, 0.56, 0.6, 0.56, 0.36, 0.96], [true, 0.5, 0.74, 0.78, 0.9, 0.5, 1.08, 0.22, 0.9, 0.42, 0.76], [false, 0.3, 1.2, 0.5, 1.32, 0.7, 1.2], [false, 0.5, 1.08, 0.5, 1.3]]},
}

static func fresh(g: Dictionary) -> void:
	if not g.has("fu"): g.fu = {"have": {}, "good": 0, "day": -1, "today": 0, "best": {}, "thrown": 0, "at": -999}
	for k: String in KINDS: if not g.fu.have.has(k): g.fu.have[k] = [0, 0, 0, 0]

static func open(g: Dictionary) -> bool:
	return g.goal >= 6

## The figures we can draw: three to begin with, and one more for every few good ones.
static func known(g: Dictionary) -> Array:
	return KINDS.keys().slice(0, mini(KINDS.size(), 3 + g.fu.good / LEARN))

static func to_next(g: Dictionary) -> int:
	return 0 if known(g).size() == KINDS.size() else LEARN - g.fu.good % LEARN

static func count(g: Dictionary, k: String) -> int:
	return g.fu.have[k].reduce(func(a: int, b: int) -> int: return a + b, 0)

static func total(g: Dictionary) -> int:
	return KINDS.keys().reduce(func(n: int, k: String) -> int: return n + count(g, k), 0)

static func best(g: Dictionary, k: String) -> int:
	for q in [3, 2, 1, 0]: if g.fu.have[k][q]: return q
	return -1

static func does(k: String, q: int) -> String:
	return KINDS[k].does % roundi(KINDS[k].by * POWER[q])

static func left_today(g: Dictionary) -> int:
	return DAILY - (g.fu.today if g.fu.day == int(g.time / Data.DAY) else 0)

static func problem(g: Dictionary, k: String) -> String:
	if not known(g).has(k): return "We do not know this figure yet"
	if left_today(g) < 1: return "Your hand needs rest until tomorrow"
	if count(g, k) >= MOST: return "We have plenty of these"
	if not Sim.can_afford(g, KINDS[k].cost): return "Needs %s" % Sim.cost_text(KINDS[k].cost)
	return ""

# --- judging a hand ---

## A stroke of a figure as a line of points, curves rounded.
static func line(s: Array) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(1, s.size(), 2): pts.append(Vector2(s[i], s[i + 1]))
	if not s[0]: return pts
	var out := PackedVector2Array()
	for i in pts.size() - 1:
		var a := pts[maxi(0, i - 1)]
		var b := pts[mini(pts.size() - 1, i + 2)]
		for t in 8: out.append(pts[i].cubic_interpolate(pts[i + 1], a, b, t / 8.0))
	out.append(pts[-1])
	return out

static func length(p: PackedVector2Array) -> float:
	var n := 0.0
	for i in range(1, p.size()): n += p[i].distance_to(p[i - 1])
	return n

## The same line as n points, evenly apart.
static func even(p: PackedVector2Array, n := 24) -> PackedVector2Array:
	var out := PackedVector2Array()
	if p.is_empty(): return out
	var whole := length(p)
	var step := whole / (n - 1)
	var at := 0.0
	var i := 1
	out.append(p[0])
	while out.size() < n and i < p.size():
		var d := p[i].distance_to(p[i - 1])
		if d > 0 and at + d >= step * out.size() - 0.00001: out.append(p[i - 1].lerp(p[i], clampf((step * out.size() - at) / d, 0, 1)))
		else:
			at += d
			i += 1
	while out.size() < n: out.append(p[-1])
	return out

static func _apart(a: PackedVector2Array, b: PackedVector2Array) -> float:
	var n := 0.0
	for i in a.size(): n += a[i].distance_to(b[i])
	return n / a.size()

## How well one stroke was drawn, 0 to 100, and whether it ran the wrong way.
static func judge(drawn: PackedVector2Array, s: Array) -> Array:
	if drawn.size() < 2: return [0, false]
	var want := even(line(s))
	var got := even(drawn)
	var straight := _apart(got, want)
	var turned := got.duplicate()
	turned.reverse()
	var back := _apart(turned, want)
	var wrong := back < straight * 0.6
	# A hair off is nothing; a wandering line, or one much too long or short, is.
	var v := 1.0 - clampf((minf(straight, back) - 0.009) / 0.11, 0, 1)
	var ratio := length(drawn) / maxf(0.01, length(want))
	v *= 1.0 - clampf(absf(ratio - 1.0) - 0.15, 0, 0.6)
	return [roundi(v * 100 * (0.6 if wrong else 1.0)), wrong]

## The whole sheet: strokes in the order they were drawn, and the pauses between them in seconds.
## {score, strokes: [each], leak: what the pauses cost, note}
static func score(k: String, strokes: Array, pauses := []) -> Dictionary:
	var want: Array = KINDS[k].strokes
	var each := []
	var sum := 0.0
	var turned := false
	for i in want.size():
		var j: Array = judge(strokes[i], want[i]) if i < strokes.size() else [0, false]
		each.append(j[0])
		turned = turned or j[1]
		sum += j[0]
	var leak := 0.0
	for p: float in pauses: leak += maxf(0, p - DRY) * 4
	leak = minf(leak, 25)
	# The worst stroke spoils the rest a little: a figure is only as whole as its weakest line.
	var v: float = sum / want.size() * 0.75 + each.min() * 0.25 - leak - maxi(0, strokes.size() - want.size()) * 10
	var note := "One stroke ran the wrong way." if turned else ("You lifted the brush too long, and the Qi leaked out." if leak >= 6 else ("Stroke %d let the others down." % (each.find(each.min()) + 1) if each.min() < 60 else ("One breath, from the first stroke to the last." if v >= 90 else "")))
	return {"score": clampi(roundi(v), 0, 100), "strokes": each, "leak": roundi(leak), "note": note}

## The grade of a score, -1 for a spoiled sheet. From memory, without the figure showing, a hand counts for more.
static func grade(points: int, by_heart := false) -> int:
	var v := points + (10 if by_heart else 0)
	var out := -1
	for q in 4: if v >= FROM[q]: out = q
	return out

static func grade_name(q: int) -> String:
	return Data.GRADES[q][0] + " grade"

## One sheet, drawn and judged. Returns the judgement with its grade.
static func draw(g: Dictionary, k: String, strokes: Array, pauses := [], by_heart := false) -> Dictionary:
	if problem(g, k): return {}
	Sim.pay(g, KINDS[k].cost)
	var today := int(g.time / Data.DAY)
	if g.fu.day != today:
		g.fu.day = today
		g.fu.today = 0
	g.fu.today += 1
	var r := score(k, strokes, pauses)
	r.paper = Ling.spend(g, "paper")
	r.score = mini(100, r.score + r.paper)
	r.grade = grade(r.score, by_heart)
	r.fresh = ""
	if r.grade >= 0:
		g.fu.have[k][r.grade] += 1
		g.fu.best[k] = maxi(g.fu.best.get(k, 0), r.score)
	if r.grade >= 1:
		var was := known(g).size()
		g.fu.good += 1
		if known(g).size() > was: r.fresh = known(g)[-1]
	return r

## A charm writer at a post now and then manages a proper one.
static func scribble(g: Dictionary, skill: float) -> void:
	if not open(g) or not Rng.chance(g, 0.1 + skill * 0.015 + Ling.power(g, "paper") * 0.02): return
	var k: String = Rng.pick(g, known(g))
	if count(g, k) < 4: g.fu.have[k][int(Rng.chance(g, skill * 0.04 + Ling.spend(g, "paper") * 0.02))] += 1

# --- using them ---

static func _spend(g: Dictionary, k: String) -> float:
	var q := best(g, k)
	g.fu.have[k][q] -= 1
	return KINDS[k].by * POWER[q]

static func in_fight(g: Dictionary) -> Array:
	return KINDS.keys().filter(func(k: String) -> bool: return KINDS[k].use == "fight" and count(g, k) > 0)

static func throw_problem(g: Dictionary, k: String) -> String:
	if g.enemies.is_empty(): return "Nobody to use it on"
	if best(g, k) < 0: return "None left"
	if g.fu.thrown >= THROWN: return "Three in one battle is all the air will bear"
	if g.time - g.fu.at < GAP: return "The air is still ringing"
	return ""

static func throw(g: Dictionary, k: String) -> bool:
	if throw_problem(g, k): return false
	var ours: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed)
	if ours.is_empty(): return false
	var v := _spend(g, k)
	g.fu.thrown += 1
	g.fu.at = g.time
	var arm: float = ours.reduce(func(m: float, d: Dictionary) -> float: return maxf(m, Person.attack(d)), 0.0)
	var worst := ours.duplicate()
	worst.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.hp / Person.max_hp(a) < b.hp / Person.max_hp(b))
	var head := Battle.chief(g)
	if head.is_empty(): head = g.enemies.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if a.hp >= b.hp else b)
	var el: String = KINDS[k].el
	g.fx.append({"pos": head.pos if k in ["flame", "bind", "thunder"] else worst[0].pos, "kind": "art", "text": KINDS[k].name, "el": el, "power": {"ward": "ward", "mend": "mend", "bind": "roar"}.get(k, "bolt")})
	match k:
		"ward": for d: Dictionary in worst.slice(0, 3): d.ward += Person.max_hp(d) * v / 100.0
		"mend": worst[0].hp = minf(Person.max_hp(worst[0]), worst[0].hp + Person.max_hp(worst[0]) * v / 100.0)
		"bind": head.cool = maxi(head.cool, 0) + roundi(v * 10)
		"flame":
			g.fx.append({"pos": worst[-1].pos, "to": head.pos, "kind": "bolt"})
			Combat._hit_enemy(g, head, arm * v / 100.0, {}, el)
		"thunder":
			var at: Vector2 = head.pos
			for e: Dictionary in g.enemies.duplicate():
				if e.pos.distance_to(at) > 4: continue
				g.fx.append({"pos": e.pos + Vector2(0, -4), "to": e.pos, "kind": "bolt"})
				Combat._hit_enemy(g, e, arm * v / 100.0, {}, el)
	return true

## Whoever leads in the master's place uses what lies ready, when it is plainly needed.
static func lead(g: Dictionary, ours: Array) -> void:
	if g.fu.thrown >= THROWN or ours.is_empty(): return
	var low: float = ours.reduce(func(m: float, d: Dictionary) -> float: return minf(m, d.hp / Person.max_hp(d)), 1.0)
	for k: String in (["mend", "ward"] if low < 0.45 else (["thunder", "flame", "bind"] if Battle.chief(g) else [])): if best(g, k) >= 0 and throw(g, k): return

static func rest(g: Dictionary) -> void:
	g.fu.thrown = 0
	g.fu.at = -999

## Burns one in quiet times. at: a person's id, a trip's id, or nothing for the whole sect.
static func use_problem(g: Dictionary, k: String, at := -1) -> String:
	if best(g, k) < 0: return "None left"
	match k:
		"calm": return "" if Person.find(g, at) else "Choose who it is for"
		"mend": return "" if Person.find(g, at) and Person.find(g, at).hp < Person.max_hp(Person.find(g, at)) * 0.95 else "Nobody here is hurt"
		"swift":
			var t := Region.trip(g, at)
			return "" if t and t.stage in ["out", "back"] and t.at - g.time > Data.HOUR else "Nobody is on the road"
		"rain": return "" if g.rooms.any(func(r: Dictionary) -> bool: return r.done and r.growth >= 0 and r.growth < 1) else "Nothing is growing"
		"veil": return ""
	return "Only in a fight"

static func use(g: Dictionary, k: String, at := -1) -> bool:
	if use_problem(g, k, at): return false
	var v := _spend(g, k)
	var d := Person.find(g, at) if k in ["calm", "mend"] else {}
	match k:
		"calm":
			d.demon = maxf(0, d.demon - v)
			Person.feel(g, d, "A clear heart", 8, 2)
			Sim.say(g, "The ash of a talisman in clear water. %s drank it, and slept without dreams." % d.name, "good", d.id)
		"mend":
			d.hp = minf(Person.max_hp(d), d.hp + Person.max_hp(d) * v / 100.0)
			Sim.say(g, "The wounds of %s closed under green light." % d.name, "good", d.id)
		"swift":
			var t := Region.trip(g, at)
			var off := int((t.at - g.time) * minf(0.6, v / 100.0))
			t.at -= off
			t.start -= off
			Sim.say(g, "%s found the road folding up under their feet." % Region.names(t.party), "good")
		"rain":
			for r: Dictionary in g.rooms: if r.done and r.growth >= 0: r.growth = minf(1, r.growth + v / 100.0)
			Sim.say(g, "It rained for an hour, only on our side of the pass, and it was sweet.", "good")
		"veil":
			g.next_thief = maxi(g.next_thief, g.time) + roundi(v * Data.DAY)
			Sim.say(g, "Mist came down over the paths. Whoever has no business here will walk in circles.", "good")
	return true
