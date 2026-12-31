class_name Lineage
## Teacher and pupil 师承. Every teacher has a manner of their own and leaves it on those they teach, who leave half of it on theirs,
## so that a fighter shows who taught their teacher. A founder's pupils and their pupils are a line 一脉, and a line whose head is an
## elder may keep a peak 峰, with a bent, a banner and wishes. Lines rub against each other, and the master keeps the peace or does not.
##
## g.lineage: lines {id: line}, book {person: who taught them, kept after they are gone}, rift {"a|b": 0 to 100}, manner (what the
## master passes on), next (the next matter between lines), cup (the next contest of the peaks), rng.
## A person has master, line, gen (1 founded it), steep (0 to 1, how far a teacher's manner has soaked in), marks {manner: strength}.

const ME := -100  ## the master as a teacher. Each heir has a number of their own, see me()

const MANNERS := {
	"edge": {"name": "Strikes first", "han": "锋", "el": "metal", "plus": {"attack": 0.1}, "words": ["Cold Edge", "First Light"], "against": "heart"},
	"root": {"name": "Gives no ground", "han": "稳", "el": "earth", "plus": {"armor": 0.05}, "words": ["Still Stone", "Old Pine"], "against": "wind"},
	"breath": {"name": "Breathes slowly", "han": "息", "el": "water", "plus": {"qi": 10}, "words": ["Long Breath", "Morning Mist"], "against": "bone"},
	"eye": {"name": "Watches before moving", "han": "观", "el": "water", "plus": {"insight": 0.15}, "words": ["Clear Mirror", "Night Lamp"], "against": "hand"},
	"hand": {"name": "Never leaves work half done", "han": "工", "el": "fire", "plus": {"work": 0.1}, "words": ["Patient Hand", "Ten Thousand Strokes"], "against": "eye"},
	"heart": {"name": "Laughs when hit", "han": "和", "el": "fire", "plus": {"mood": 8}, "words": ["Open Door", "Warm Wine"], "against": "edge"},
	"wind": {"name": "Is never where the blow lands", "han": "轻", "el": "wood", "plus": {"dodge": 5}, "words": ["Fallen Leaf", "Crane Step"], "against": "root"},
	"bone": {"name": "Gets up again", "han": "韧", "el": "earth", "plus": {"health": 0.12}, "words": ["Iron Bell", "Deep Root"], "against": "breath"},
}
const SHARE := [1.0, 0.5, 0.35]  ## of a teacher's manner, of their teacher's, and of the founder's beyond that
const BENTS := {
	"sword": {"name": "Swords", "han": "剑", "el": "metal", "text": "Everyone of the line hits 8% harder", "plus": {"attack": 0.08}, "skills": []},
	"pill": {"name": "Pills", "han": "丹", "el": "fire", "text": "They refine and heal 20% faster", "plus": {}, "skills": ["alchemy", "heal"]},
	"craft": {"name": "Tools", "han": "器", "el": "earth", "text": "They forge and build 20% faster", "plus": {}, "skills": ["craft", "build"]},
	"field": {"name": "Herbs and beasts", "han": "灵", "el": "wood", "text": "They farm, gather and tend beasts 20% faster", "plus": {}, "skills": ["farm", "gather", "beast"]},
	"book": {"name": "Books", "han": "经", "el": "water", "text": "They gain insight 15% faster", "plus": {"insight": 0.15}, "skills": ["lore", "arts"]},
}
const BENT := 1.2
const SULK := 25.0  ## a peak less content than this gives nothing
const COST := {"wood": 30, "stone": 30, "spirit": 8}
const MOST := 4  ## peaks on one mountain
const WISHES := {
	"gift": {"name": "They want something for the peak", "act": "Give it"},
	"word": {"name": "They want one of theirs to be heard in the teaching hall", "act": ""},
	"pupil": {"name": "They want one more pupil", "act": ""},
	"visit": {"name": "They want the master to come and see", "act": "Go and see"},
}
const GIFTS := {"sword": {"ore": 5}, "pill": {"herbs": 8}, "craft": {"wood": 20}, "field": {"rice": 15}, "book": {"spirit": 6}}
const WAIT := 6  ## days a wish is left open
const CONTEST := 12  ## days between two contests of the peaks
const CAUSES := ["Two of them reached for the same mat in the hall, and neither has sat down since.",
	"Somebody copied a stance through a hole in the fence, and got it wrong, and showed it to people.",
	"A pupil was told that the other line learns its breathing from cows.",
	"There is one good practice post in the yard, and this morning it had both their names cut into it.",
	"They cannot agree which of their founders was carried home drunk by the other."]

static func setup(g: Dictionary) -> void:
	g.lineage = {"rng": hash(int(g.seed) * 61 + 2525) & 0xffffffff, "lines": {}, "book": {}, "rift": {}, "manner": "", "next": g.time + 6 * Data.DAY, "cup": 0, "knelt": 0, "made": 0}
	for d: Dictionary in Person.everyone(g): fresh(d)
	# Teachers and pupils of an older save keep each other.
	for d: Dictionary in Person.everyone(g):
		var o := Person.any(g, d.master)
		if o and not _circle(g, o, d): _bind(g, o.id, d, 0.6)

static func fresh(d: Dictionary) -> void:
	for x: Array in [["line", -1], ["gen", 0], ["steep", 0.0], ["ways", {}], ["bent", ""], ["asked", -99999]]: if not d.has(x[0]): d[x[0]] = x[1]

static func _circle(g: Dictionary, o: Dictionary, d: Dictionary) -> bool:
	var at: int = o.master
	for _i in 40:
		if at == d.id: return true
		at = Person.any(g, at).get("master", -1)
		if at == -1: return false
	return true

# --- who teaches whom ---

static func me(g: Dictionary) -> int: return ME - g.get("line", []).size()

static func is_me(g: Dictionary, id: int) -> bool: return id == me(g)

static func name_of(g: Dictionary, id: int) -> String:
	if id == me(g): return g.me.name
	var d := Person.any(g, id)
	return d.name if d else g.lineage.book.get(id, {}).get("name", "")

## Living pupils of somebody, eldest first.
static func pupils(g: Dictionary, id: int) -> Array:
	return Person.everyone(g).filter(func(d: Dictionary) -> bool: return d.master == id)

static func room(g: Dictionary, id: int) -> int:
	var hall := Works.best(g.rooms, "teach")
	if id == me(g): return 1 + hall
	return (2 if Person.any(g, id).get("rank", 0) >= 2 else 1) + hall

## What somebody passes on: the one thing they are, as others see it. It never changes once somebody has learned from them.
static func manner(g: Dictionary, id: int) -> String:
	if id == me(g): return g.lineage.manner if g.lineage.manner else "breath"
	if g.lineage.book.has(id) and g.lineage.book[id].manner: return g.lineage.book[id].manner
	var d := Person.any(g, id)
	if d.is_empty(): return "breath"
	var t := Mind.temper(d)
	var v := {"edge": Stats.of(d, "will") * 0.5 + d.skills.combat + t.brave * 6, "root": Stats.of(d, "bone") * 0.6 + d.skills.guard + (1 - t.curious) * 5,
		"breath": Stats.of(d, "sense") * 0.6 + d.skills.qisense + (1 - t.social) * 5, "eye": Stats.of(d, "wit") * 0.7 + d.skills.lore + t.curious * 5 - 2.2,
		"hand": maxf(d.skills.craft, maxf(d.skills.alchemy, d.skills.build)) + t.driven * 6 + 6.5, "heart": Stats.of(d, "grace") * 0.7 + d.skills.talk + t.social * 5 - 1.8,
		"wind": Stats.of(d, "luck") * 0.6 + d.skills.step + (1 - t.brave) * 5, "bone": Stats.of(d, "bone") * 0.7 + (1 - t.driven) * 4 + (3 if d.traits.has("hardy") else 0)}
	var best := "edge"
	for k: String in v:
		v[k] += absi(hash(int(d.look) * 7 + k.hash())) % 60 / 10.0
		if v[k] > v[best]: best = k
	return best

## "" when `o` could teach `d`. o may be me().
static func problem(g: Dictionary, o: int, d: Dictionary) -> String:
	if d.stage > 3: return "Has found their own way already"
	if Person.any(g, d.master) or is_me(g, d.master): return "Has a teacher"
	if pupils(g, o).size() >= room(g, o): return "Has no room for another pupil"
	if is_me(g, o): return "Is family already" if d.get("spouse", false) or d.get("mine", false) else ""
	var t := Person.find(g, o)
	if t.is_empty() or t.id == d.id or Myself.is_me(t): return "Is not here"
	if t.stage < 3 or t.stage < d.stage + 2: return "Is not far enough ahead"
	if t.id == d.partner or t.id in d.parents: return "Is family already"
	if t.feud == d.id or _circle(g, t, d): return "It would not be fitting"
	return ""

## What the teacher thinks of it: {chance, why}.
static func odds(g: Dictionary, o: int, d: Dictionary) -> Dictionary:
	var why := [["Everyone needs a teacher", 35]]
	var t := Person.find(g, o)
	if t:
		var f := int(Mind.feeling(g, t, d) * 0.5)
		if f: why.append(["What they think of each other", clampi(f, -40, 40)])
		if t.law and d.roots[Data.LAWS[t.law].el] >= 60: why.append(["The right root for it", 12])
		if pupils(g, o): why.append(["Has pupils already", -10 * pupils(g, o).size()])
		if t.traits.has("proud") and d.roots.values().max() < 60: why.append(["Wants somebody with gifts", -12])
	if Stats.edge(d, "wit"): why.append(["How quick they are", clampi(int(Stats.edge(d, "wit") * 4), -20, 20)])
	if grade(g): why.append(["The teaching hall", 10 * grade(g)])
	return {"why": why, "chance": Mind.total(why, 5, 95)}

static func grade(g: Dictionary) -> int: return Works.best(g.get("rooms", []), "teach")

## The master asks someone to take a pupil. Asking again needs three days. Returns whether they did.
static func ask(g: Dictionary, o: int, d: Dictionary) -> bool:
	if problem(g, o, d) or not may_ask(g, d): return false
	d.asked = g.time
	if is_me(g, o) or Rng.chance(g.lineage, odds(g, o, d).chance / 100.0):
		take(g, o, d)
		return true
	Sim.say(g, "%s will not have %s for a pupil. Not yet." % [name_of(g, o), d.name], "info", d.id)
	return false

static func may_ask(g: Dictionary, d: Dictionary) -> bool: return g.time - d.asked >= 3 * Data.DAY

## The tea is drunk. The pupil takes the teacher's line, and a first part of their best form.
static func take(g: Dictionary, o: int, d: Dictionary) -> void:
	_bind(g, o, d, 0.25)
	if is_me(g, o):
		Lives.loyalty(g, d, 12, "The master took me as a pupil")
		Mind.remember(g, d, "taught", "The master themselves drank my tea", 10)
		for x: Dictionary in g.disciples: if x.id != d.id and x.traits.has("proud"): Person.feel(g, x, "The master has a favourite", -4, 3)
	else:
		var t := Person.any(g, o)
		t.student = d.id
		Mind.remember(g, d, "taught", "%s drank my tea and called me student" % Lives.short(t), 9, o)
		Mind.remember(g, t, "taught", "%s is my student now" % Lives.short(d), 7, d.id)
		Person.change_bond(g, d, t, 10)
		_inherit(g, t, d)
	Sim.say(g, "%s has taken %s as a student." % [name_of(g, o), d.name], "small", d.id)
	if d.gen == 2 and pupils(g, o).size() == 1: Sim.say(g, "A line begins with them: the %s." % line_name(line(g, d.line)), "good", d.id)
	if d.gen == 3 and g.lineage.lines[d.line].get("deep", 0) < 3:
		g.lineage.lines[d.line].deep = 3
		g.fame += 5
		Sim.say(g, "The %s has a third generation. People on the road can tell it by how they stand." % line_name(line(g, d.line)), "good", d.id)

static func _bind(g: Dictionary, o: int, d: Dictionary, steep: float) -> void:
	var t := Person.any(g, o)
	var id: int = t.line if t else _mine(g)
	if not g.lineage.lines.has(id): id = _found(g, o)
	if t:
		t.line = id
		t.gen = maxi(1, t.gen)
		note(g, t)
	else: note_me(g)
	g.lineage.book[o].manner = manner(g, o)
	d.master = o
	d.steep = steep
	_settle(g, d, id, (t.gen if t else 1) + 1)

## Puts somebody, and everyone they have taught, into a line.
static func _settle(g: Dictionary, d: Dictionary, id: int, gen: int) -> void:
	d.line = id
	d.gen = gen
	note(g, d)
	stamp(g, d)
	if gen < 60: for p: Dictionary in pupils(g, d.id): _settle(g, p, id, gen + 1)

static func _inherit(g: Dictionary, t: Dictionary, d: Dictionary) -> void:
	var best := -1
	for id: int in t.forms: if t.forms[id] >= 40 and (best < 0 or t.forms[id] > t.forms[best]): best = id
	if best < 0 or not Arts.learn(g, d, best): return
	d.forms[best] = 5.0 + t.forms[best] * 0.25
	Arts.tally(g, d)
	Sim.say(g, "%s has passed %s on to %s." % [t.name, g.arts[best].name, d.name], "good", d.id)

# --- the book ---

static func note(g: Dictionary, d: Dictionary) -> void:
	var e: Dictionary = g.lineage.book.get(d.id, {"id": d.id, "manner": "", "end": 0})
	e.merge({"name": d.name, "master": d.master, "line": d.line, "gen": d.gen, "face": {"look": d.look, "law": d.law, "stage": d.stage, "mood": 60, "scars": d.scars.duplicate(), "focus": d.focus}}, true)
	g.lineage.book[d.id] = e

static func note_me(g: Dictionary) -> void:
	var id := me(g)
	var e: Dictionary = g.lineage.book.get(id, {"id": id, "manner": "", "end": 0, "master": -1, "gen": 1})
	e.merge({"name": g.me.name, "line": _mine(g), "face": Master.face(g)}, true)
	g.lineage.book[id] = e

static func gone(g: Dictionary, d: Dictionary, died: bool) -> void:
	if not g.has("lineage") or not d.has("line") or d.line < 0: return
	note(g, d)
	g.lineage.book[d.id].end = maxi(1, g.time)
	g.lineage.book[d.id].how = "died" if died else "left"

## Whoever left without having taught anybody is forgotten after a season.
static func _prune(g: Dictionary) -> void:
	var held := {}
	for e: Dictionary in g.lineage.book.values(): held[e.master] = true
	for e: Dictionary in g.lineage.book.values():
		if e.end and not held.has(e.id) and g.time - e.end > Admission.YEAR * Data.DAY: g.lineage.book.erase(e.id)

# --- the manner of a teacher ---

## [[manner, strength, whose]] from the nearest teacher to the founder.
static func from(g: Dictionary, d: Dictionary) -> Array:
	var out := []
	var at: int = d.master
	var last := -1
	for i in 40:
		if not g.lineage.book.has(at): break
		var e: Dictionary = g.lineage.book[at]
		if i < 2 and e.manner: out.append([e.manner, SHARE[i], at])
		last = at
		at = e.master
	if last != -1 and out.size() == 2 and last != out[1][2] and g.lineage.book[last].manner: out.append([g.lineage.book[last].manner, SHARE[2], last])
	return out

static func stamp(g: Dictionary, d: Dictionary) -> void:
	d.ways = {}
	for x: Array in from(g, d): d.ways[x[0]] = d.ways.get(x[0], 0.0) + x[1]
	var l := line(g, d.line)
	d.bent = l.peak.bent if l and l.peak and l.peak.content >= SULK else ""
	Arts.tally(g, d)

static func sums(d: Dictionary) -> Dictionary:
	var out := {}
	for k: String in d.get("ways", {}): for s: String in MANNERS[k].plus: out[s] = out.get(s, 0.0) + MANNERS[k].plus[s] * d.ways[k] * d.steep
	if d.get("bent", ""): for s: String in BENTS[d.bent].plus: out[s] = out.get(s, 0.0) + BENTS[d.bent].plus[s]
	return out

static func pace(d: Dictionary, skill: String) -> float: return BENT if d.get("bent", "") and skill in BENTS[d.bent].skills else 1.0

## "Strikes first, like Shen Yu", one line for each teacher that still shows.
static func signs(g: Dictionary, d: Dictionary) -> Array:
	return from(g, d).map(func(x: Array) -> String: return "%s, like %s" % [MANNERS[x[0]].name, name_of(g, x[2])])

## How far the teaching has gone, in words.
static func depth(d: Dictionary) -> String:
	return "It is in their bones" if d.steep >= 1 else "It shows when they stop thinking" if d.steep >= 0.6 else "It shows now and then" if d.steep >= 0.3 else "They are still copying"

static func soak(g: Dictionary, d: Dictionary, by: float) -> void:
	if d.master == -1 or d.steep >= 1: return
	d.steep = minf(1.0, d.steep + by)
	Arts.tally(g, d)

# --- lines ---

static func line(g: Dictionary, id: int) -> Dictionary: return g.lineage.lines.get(id, {})

static func line_name(l: Dictionary) -> String: return "%s line" % l.word

static func peak_name(l: Dictionary) -> String: return "%s Peak" % l.word

static func called(l: Dictionary) -> String: return peak_name(l) if l.peak else line_name(l)

## The line the master of this sect founded, or -1.
static func _mine(g: Dictionary) -> int:
	for id: int in g.lineage.lines: if g.lineage.lines[id].founder == me(g): return id
	return -1

static func _found(g: Dictionary, o: int) -> int:
	g.lineage.made += 1
	var id: int = g.lineage.made
	var m := manner(g, o)
	var used: Array = g.lineage.lines.values().map(func(l: Dictionary) -> String: return l.word)
	var pool: Array = MANNERS[m].words.filter(func(w: String) -> bool: return not w in used)
	if pool.is_empty(): for k: String in MANNERS: pool.append_array(MANNERS[k].words.filter(func(w: String) -> bool: return not w in used))
	if pool.is_empty(): pool = MANNERS[m].words
	g.lineage.lines[id] = {"id": id, "word": Rng.pick(g.lineage, pool), "manner": m, "founder": o, "since": g.time, "honour": 0, "peak": {}, "deep": 0}
	return id

static func members(g: Dictionary, id: int) -> Array: return Person.everyone(g).filter(func(d: Dictionary) -> bool: return d.line == id)

## Whoever leads a line: its founder while they are here, then the one furthest along. {} for the master's own.
static func head(g: Dictionary, l: Dictionary) -> Dictionary:
	if is_me(g, l.founder): return {}
	var at_home: Array = members(g, l.id).filter(func(d: Dictionary) -> bool: return g.disciples.has(d))
	for d: Dictionary in at_home: if d.id == l.founder: return d
	at_home.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.rank * 100 + a.stage * 10 - a.gen > b.rank * 100 + b.stage * 10 - b.gen)
	return at_home[0] if at_home else {}

## Lines with people in them, the largest first.
static func alive(g: Dictionary) -> Array:
	var n := {}
	for d: Dictionary in Person.everyone(g): n[int(d.line)] = n.get(int(d.line), 0) + 1
	var out: Array = g.lineage.lines.values().filter(func(l: Dictionary) -> bool: return n.has(int(l.id)))
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return n[int(a.id)] > n[int(b.id)])
	return out

static func peaks(g: Dictionary) -> Array: return alive(g).filter(func(l: Dictionary) -> bool: return not l.peak.is_empty())

# --- between two lines ---

static func _pair(a: int, b: int) -> String: return "%d|%d" % [mini(a, b), maxi(a, b)]

static func rift(g: Dictionary, a: int, b: int) -> float: return g.lineage.rift.get(_pair(a, b), 0.0)

static func push(g: Dictionary, a: int, b: int, v: float) -> void:
	g.lineage.rift[_pair(a, b)] = clampf(rift(g, a, b) + v, 0, 100)

static func rift_text(v: float) -> String:
	return "They would rather lose than lose to each other" if v >= 70 else "They no longer share a table" if v >= 45 else "They compare themselves" if v >= 20 else "They get on"

## Lines large enough to have an opinion of each other.
static func _proud(g: Dictionary) -> Array: return alive(g).filter(func(l: Dictionary) -> bool: return members(g, l.id).size() >= 2 or l.peak)

static func _rub(g: Dictionary) -> void:
	var all := _proud(g)
	var heads := all.map(func(l: Dictionary) -> Dictionary: return head(g, l))
	for i in all.size(): for j in range(i + 1, all.size()):
		var a: Dictionary = all[i]
		var b: Dictionary = all[j]
		var v := 0.7
		if MANNERS[a.manner].against == b.manner or MANNERS[b.manner].against == a.manner: v += 2.0
		if a.peak and b.peak: v += 1.2
		var x: Dictionary = heads[i]
		var y: Dictionary = heads[j]
		if x and y: v -= clampf(x.bonds.get(y.id, 0.0) / 25.0, -2.0, 2.0)
		push(g, a.id, b.id, v)

static func worst(g: Dictionary) -> Array:
	var out := []
	var all := _proud(g)
	for i in all.size(): for j in range(i + 1, all.size()):
		var v := rift(g, all[i].id, all[j].id)
		if v >= 45 and (out.is_empty() or v > out[2]): out = [all[i], all[j], v]
	return out

# --- peaks ---

static func peak_problem(g: Dictionary, l: Dictionary) -> String:
	if l.peak: return "Has a peak already"
	if is_me(g, l.founder): return "Your own pupils live where you live"
	if not grade(g): return "Needs a teaching hall"
	if peaks(g).size() >= mini(MOST, grade(g) + 1): return "A better teaching hall could hold one more" if grade(g) + 1 < MOST else "There is no room for another"
	var d := head(g, l)
	if d.is_empty() or d.rank < 2 or d.stage < 4: return "Needs a core disciple or elder of Foundation to lead it"
	if members(g, l.id).size() < 3: return "Needs three people of the line"
	if not Sim.can_afford(g, COST): return "Needs %s" % Sim.cost_text(COST)
	return ""

## What a line would be good at: whatever its people do best.
static func bent_of(g: Dictionary, l: Dictionary) -> String:
	var best := "sword"
	var top := -1.0
	for k: String in BENTS:
		var v := 0.0
		for d: Dictionary in members(g, l.id):
			var own := 0.0
			for s: String in (BENTS[k].skills if BENTS[k].skills else ["combat"]): own = maxf(own, d.skills[s])
			v += own * (2.0 if d == head(g, l) else 1.0)
		if v > top:
			top = v
			best = k
	return best

static func open(g: Dictionary, l: Dictionary, bent: String) -> bool:
	if peak_problem(g, l) or not BENTS.has(bent): return false
	Sim.pay(g, COST)
	l.peak = {"bent": bent, "since": g.time, "content": 60.0, "wish": {}, "next": g.time + 3 * Data.DAY}
	g.fame += 6
	var d := head(g, l)
	Lives.loyalty(g, d, 12, "The master gave us a peak of our own")
	for x: Dictionary in members(g, l.id): stamp(g, x)
	if g.lineage.cup == 0: g.lineage.cup = g.time + 5 * Data.DAY
	Sim.say(g, "%s has hung a banner over the east path. It is called %s now, and nobody else may sweep there." % [d.name, peak_name(l)], "good", d.id)
	return true

static func content(g: Dictionary, l: Dictionary, v: float) -> void:
	if l.peak.is_empty(): return
	var was: bool = l.peak.content >= SULK
	l.peak.content = clampf(l.peak.content + v, 0, 100)
	if was == (l.peak.content >= SULK): return
	for d: Dictionary in members(g, l.id): stamp(g, d)
	if was: Sim.say(g, "%s has taken in its banner. They do what they are told, and not one thing more." % peak_name(l), "bad")
	else: Sim.say(g, "The banner of %s is up again." % peak_name(l), "good")

static func content_text(v: float) -> String:
	return "Proud to be here" if v >= 70 else "Content" if v >= 45 else "They feel passed over" if v >= SULK else "They have taken in their banner"

static func wish_cost(l: Dictionary) -> Dictionary: return GIFTS[l.peak.bent]

static func wish_text(l: Dictionary) -> String:
	var w: Dictionary = l.peak.wish
	if w.is_empty(): return ""
	return WISHES[w.kind].name + (": %s" % Sim.cost_text(wish_cost(l)) if w.kind == "gift" else "")

static func wish_problem(g: Dictionary, l: Dictionary) -> String:
	match l.peak.get("wish", {}).get("kind", ""):
		"gift": return "" if Sim.can_afford(g, wish_cost(l)) else "Needs %s" % Sim.cost_text(wish_cost(l))
		"visit": return "You have given today away already" if g.time - g.me.acted < Data.DAY / 2 else ""
	return "This one they have to see happen"

static func grant(g: Dictionary, l: Dictionary) -> bool:
	if l.peak.is_empty() or l.peak.wish.is_empty() or wish_problem(g, l): return false
	if l.peak.wish.kind == "gift": Sim.pay(g, wish_cost(l))
	else: g.me.acted = g.time
	_granted(g, l)
	return true

static func _granted(g: Dictionary, l: Dictionary) -> void:
	l.peak.wish = {}
	l.peak.next = g.time + Rng.i(g.lineage, 5, 9) * Data.DAY
	l.honour += 2
	content(g, l, 22)
	var d := head(g, l)
	if d: Lives.loyalty(g, d, 5, "The master listened to us")
	# The others have seen it.
	for o: Dictionary in peaks(g): if o.id != l.id: content(g, o, -4)
	Sim.say(g, "%s has what it asked for." % peak_name(l), "good")

## Somebody of a line has spoken before the hall.
static func spoke(g: Dictionary, d: Dictionary) -> void:
	var l := line(g, d.line)
	if l.is_empty(): return
	l.honour += 1
	if l.peak and l.peak.wish.get("kind", "") == "word": _granted(g, l)

static func _wishes(g: Dictionary) -> void:
	for l: Dictionary in peaks(g):
		var p: Dictionary = l.peak
		p.content = move_toward(p.content, 50.0, 0.8)
		if p.wish:
			if p.wish.kind == "pupil" and members(g, l.id).size() > p.wish.had: _granted(g, l)
			elif g.time >= p.wish.until:
				p.wish = {}
				p.next = g.time + Rng.i(g.lineage, 5, 9) * Data.DAY
				content(g, l, -18)
				Sim.say(g, "%s has stopped waiting for an answer." % peak_name(l), "bad")
		elif g.time >= p.next:
			p.wish = {"kind": Rng.pick(g.lineage, WISHES.keys()), "until": g.time + WAIT * Data.DAY, "had": members(g, l.id).size()}
			Sim.say(g, "A letter from %s. %s." % [peak_name(l), wish_text(l)], "info")

# --- every day ---

static func daily(g: Dictionary) -> void:
	for d: Dictionary in Person.everyone(g):
		if d.line < 0: continue
		if Person.any(g, d.master) or is_me(g, d.master): soak(g, d, 0.025)
		note(g, d)
		g.lineage.book[d.id].end = 0
	if g.lineage.book.has(me(g)): note_me(g)
	_prune(g)
	_rub(g)
	_wishes(g)
	# A peak nobody lives on any more is just a hill.
	for l: Dictionary in g.lineage.lines.values():
		if l.peak and members(g, l.id).is_empty():
			l.peak = {}
			Sim.say(g, "The banner of the %s was carried down and folded. Nobody of theirs is left." % line_name(l), "bad")
	if g.event or g.enemies or g.guests.any(func(u: Dictionary) -> bool: return u.stage != "tour") or g.raid_warned or Saga._busy(g): return
	if peaks(g).size() >= 2 and g.time >= g.lineage.cup:
		g.event = {"id": "line", "k": "contest"}
		return
	# Not before the opening is over: see Goals.
	if g.time < g.lineage.next or g.goal < 7: return
	g.lineage.next = g.time + Rng.i(g.lineage, 4, 7) * Data.DAY
	var bad := worst(g)
	if bad:
		g.event = {"id": "line", "k": "rift", "a": bad[0].id, "b": bad[1].id, "why": Rng.i(g.lineage, 0, CAUSES.size() - 1)}
		return
	for l: Dictionary in alive(g):
		if peak_problem(g, l) or l.get("refused", -99999) > g.time - 10 * Data.DAY: continue
		g.event = {"id": "line", "k": "peak", "a": l.id, "bent": bent_of(g, l), "who": head(g, l).id}
		return
	if pupils(g, me(g)).size() < room(g, me(g)) and g.time - g.lineage.knelt > 9 * Data.DAY:
		var some: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return problem(g, me(g), d) == "" and (d.traits.has("prodigy") or d.roots.values().max() >= 65 or Stats.edge(d, "wit") >= 3))
		if some:
			g.lineage.knelt = g.time
			g.event = {"id": "line", "k": "kneel", "who": Rng.pick(g.lineage, some).id}

# --- matters for the master ---

## The best teacher here for somebody, or {}.
static func fitting(g: Dictionary, d: Dictionary) -> Dictionary:
	var out := {}
	var top := 0
	for o: Dictionary in Person.folk(g):
		if problem(g, o.id, d): continue
		var v: int = odds(g, o.id, d).chance
		if v > top:
			top = v
			out = o
	return out

## Three of a line at most stand for it.
static func champions(g: Dictionary, l: Dictionary) -> Array:
	var out: Array = members(g, l.id).filter(func(d: Dictionary) -> bool: return g.disciples.has(d) and not d.downed)
	Person.strongest(out)
	return out.slice(0, 3)

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	if _over(g, e): return {"title": "Teacher and pupil 师承", "text": "There was something to decide here. Whoever it was about is no longer at home.", "options": [["Let it rest", "Nobody asks again", true]]}
	match e.k:
		"kneel":
			var d := Person.find(g, e.who)
			var o := fitting(g, d)
			return {"title": "Someone at your door 拜师", "text": "%s has been on their knees outside your door since before light, holding a cup of tea in both hands. It is cold by now." % d.name,
				"options": [["Drink the tea", "%s is your own pupil from today: %s" % [Lives.short(d), MANNERS[manner(g, me(g))].name.to_lower()], problem(g, me(g), d) == ""]]
					+ ([["Send them to %s" % Lives.short(o), "%s teaches them instead: %s" % [Lives.short(o), MANNERS[manner(g, o.id)].name.to_lower()], true]] if o else [])
					+ [["Tell them to come back when they are ready", "Insight +8 for them, and a little less warmth", true]]}
		"peak":
			var l := line(g, e.a)
			var d := Person.find(g, e.who)
			return {"title": "A peak of their own 开峰", "text": "%s has brought a drawing of the east ridge, with a gate on it, and a well, and a small banner. \"There are %d of us now,\" they say. \"We are always in somebody's way.\"" % [d.name if d else line_name(l), members(g, l.id).size()],
				"options": [["Give them the ridge", "Lose %s. %s opens. %s" % [Sim.cost_text(COST), peak_name(l), BENTS[e.bent].text], peak_problem(g, l) == ""],
					["Not this year", "They will ask again, and like you a little less", true]]}
		"contest":
			return {"title": "Contest of the peaks 诸峰会武", "text": "The posts are up in the yard, and somebody has already drawn a line in the dust that nobody else may step over. The banners are out: %s." % ", ".join(peaks(g).map(peak_name)),
				"options": [["Put up a prize", "Lose 10 spirit stones. The winners are proud for a long time, and everyone learns more", g.stock.spirit >= 10], ["Let them fight for the honour", "One peak wins. The others will remember it", true],
					["Call it off", "Every peak is a little less content", true]]}
	var a := line(g, e.a)
	var b := line(g, e.b)
	return {"title": "Two lines at odds", "text": "%s Now %s and %s have both sent somebody to you, and the two are standing at opposite ends of the room." % [CAUSES[e.why], _the(a, false), _the(b, false)],
		"options": [["Side with %s" % _the(a, false), "They are glad of it, and the others are not", true], ["Side with %s" % _the(b, false), "They are glad of it, and the others are not", true],
			["Let them settle it in the yard", "Their best fight each other. It clears the air, or it does not", champions(g, a).size() > 0 and champions(g, b).size() > 0],
			["Make them teach each other", "%d%%: both learn, and it is nearly forgotten. Otherwise it gets worse" % swap_odds(g), true]]}

## Those it was about may have left before it was answered.
static func _over(g: Dictionary, e: Dictionary) -> bool:
	match e.k:
		"kneel": return Person.find(g, e.who).is_empty()
		"peak": return members(g, e.a).is_empty()
		"rift": return members(g, e.a).is_empty() or members(g, e.b).is_empty()
	return peaks(g).size() < 2

static func _the(l: Dictionary, first := true) -> String: return called(l) if l.peak else ("The " if first else "the ") + line_name(l)

static func swap_odds(g: Dictionary) -> int: return clampi(45 + grade(g) * 10 + (10 if Halls.holders(g, "arbiter").size() else 0), 0, 90)

static func choose(g: Dictionary, i: int) -> void:
	var v := view(g)
	if i < 0 or i >= v.options.size() or not v.options[i][2]: return
	var e: Dictionary = g.event
	var last: bool = i == v.options.size() - 1
	g.event = {}
	if _over(g, e): return
	match e.k:
		"kneel":
			var d := Person.find(g, e.who)
			if i == 0: take(g, me(g), d)
			elif last:
				d.insight = minf(100, d.insight + 8)
				Lives.loyalty(g, d, -3, "The master did not drink my tea")
			else: take(g, fitting(g, d).id, d)
		"peak":
			var l := line(g, e.a)
			if i == 0: open(g, l, e.bent)
			else:
				l.refused = g.time
				var d := Person.find(g, e.who)
				if d: Lives.loyalty(g, d, -5, "The master kept the ridge")
		"contest": _contest(g, i)
		"rift": _judge(g, line(g, e.a), line(g, e.b), i)

static func _judge(g: Dictionary, a: Dictionary, b: Dictionary, i: int) -> void:
	match i:
		0, 1:
			var up := a if i == 0 else b
			var low := b if i == 0 else a
			up.honour += 2
			content(g, up, 14)
			content(g, low, -20)
			for d: Dictionary in members(g, low.id): Person.feel(g, d, "The master took their side", -7, 4)
			for d: Dictionary in members(g, up.id): Person.feel(g, d, "The master took our side", 6, 3)
			var d := head(g, low)
			if d: Lives.loyalty(g, d, -5, "The master took their side")
			push(g, a.id, b.id, -22)
			Sim.say(g, "You have spoken for %s. It is quiet now, in the way a kettle is." % _the(up, false), "info")
		2:
			var won := _bout(g, a, b)
			var up: Dictionary = won[0]
			var low: Dictionary = won[1]
			up.honour += 3
			content(g, up, 10)
			content(g, low, -8)
			var sore: bool = champions(g, low).any(func(d: Dictionary) -> bool: return d.traits.has("proud"))
			push(g, a.id, b.id, 8 if sore else -30)
			Sim.say(g, "%s won in the yard. %s" % [_the(up), "Somebody on the other side is already practising." if sore else "Afterwards they carried each other to the kitchen."], "bad" if sore else "good")
		3:
			if Rng.chance(g.lineage, swap_odds(g) / 100.0):
				push(g, a.id, b.id, -45)
				for d: Dictionary in members(g, a.id) + members(g, b.id): d.insight = minf(100, d.insight + 6)
				Sim.say(g, "For a week they taught each other's pupils. Nobody admits to having learned anything.", "good")
			else:
				push(g, a.id, b.id, 12)
				Sim.say(g, "They taught each other's pupils everything wrong, on purpose.", "bad")

## Their best against each other. Returns [winner, loser].
static func _bout(g: Dictionary, a: Dictionary, b: Dictionary) -> Array:
	var weight := func(l: Dictionary) -> float: return champions(g, l).reduce(func(v: float, d: Dictionary) -> float: return v + Person.might(d) * Rng.between(g.lineage, 0.7, 1.3), 0.0)
	var won: bool = weight.call(a) >= weight.call(b)
	for d: Dictionary in champions(g, a) + champions(g, b):
		Person.learn(d, "combat", 0.6)
		d.hp = maxf(Person.max_hp(d) * 0.3, d.hp * Rng.between(g.lineage, 0.7, 0.95))
	return [a, b] if won else [b, a]

static func _contest(g: Dictionary, i: int) -> void:
	g.lineage.cup = g.time + CONTEST * Data.DAY
	var all := peaks(g)
	if i == 2 or all.size() < 2:
		for l: Dictionary in all: content(g, l, -5)
		Sim.say(g, "The posts are taken down again. Nobody says anything about it, at length.", "info")
		return
	if i == 0: g.stock.spirit -= 10
	var top: Dictionary = all[0]
	for k in range(1, all.size()):
		var x := _bout(g, top, all[k])
		top = x[0]
		push(g, x[0].id, x[1].id, 7)
	top.honour += 5
	g.lineage.won = {"line": top.id, "at": g.time}
	content(g, top, 20 if i == 0 else 12)
	for l: Dictionary in all:
		if l.id != top.id: content(g, l, -5)
		for d: Dictionary in members(g, l.id):
			d.insight = minf(100, d.insight + (6 if i == 0 else 3))
			if l.id == top.id: Person.feel(g, d, "Our peak won", 10, 4)
	g.fame += 4 if i == 0 else 2
	Sim.say(g, "%s has won the contest of the peaks. Their banner hangs over the gate until the next one." % peak_name(top), "good", head(g, top).get("id", -1))
