class_name Pact
## A hand and a blade that will not be parted 结契. Whoever is at home with a weapon may bind themselves to the one they carry. From then
## on it grows with what the two of them live through, and at the third, sixth and ninth step it learns a move that comes from that life:
## someone who nearly died learns another than someone who cut ten thousand posts. When its person dies it mourns, and goes to an heir.
## (Magic treasures have a bond of their own, see Fabao.natal. This one is for the weapon in the hand.)
##
## it.bound = {who, lv, xp, since, moves [..], lived {LIVED: how often}}
## it.grief = {who, name, foe (a sect, or ""), until}   it.past = {name, lv, moves, of (who may take it up more easily)}

const TOP := 9
const KNOWS := 24.0  ## how well the hand has to know its kind; less for what the master forged, and for what somebody dear left behind
const DAYS := 10  ## how long it has to have been in this hand
const LEARNS := [3, 6, 9]
const EDGE := 0.03  ## how much harder it hits with every step
const STRANGE := 0.6  ## what is left of it in a hand it is not bound to
const MOURNS := 8  ## days

## What the two can live through, what it teaches, and what it is worth: [name, 汉, what is told of it, stats].
const MOVES := {
	"drill": ["Ten Thousand Mornings", "万朝", "It was learned one morning at a time", {"flow": 0.05, "crit": 2.0}],
	"slain": ["The Reaper's Bow", "收魂", "Too many fell before it, and it kept something of each", {"drink": 0.02, "attack": 0.02}],
	"edge": ["Back from the Dead", "死里求生", "It knows what the last breath is worth", {"last": 0.12, "health": 0.02}],
	"storm": ["Borrowed Thunder", "引雷", "Lightning went through both of them, and not all of it left", {"crit": 4.0, "trib": 2.0}],
	"duel": ["First and Last", "一击定局", "It has stood before one person often enough to know when it is over", {"first": 0.3}],
	"kept": ["Between Them and Harm", "护道", "Somebody lay behind it, and nothing came past", {"ward": 0.05, "armor": 0.01}],
}
const GIVES := {"drill": 0.6, "slain": 4.0, "edge": 8.0, "storm": 20.0, "duel": 6.0, "kept": 7.0}

static func of(d: Dictionary) -> Dictionary:
	var it: Dictionary = d.get("gear", {}).get("weapon", {})
	return it if it and it.get("bound", {}).get("who", -1) == d.get("id", -2) else {}

static func need(lv: int) -> float: return 8.0 * pow(lv + 1, 1.35)

static func grieves(g: Dictionary, it: Dictionary) -> bool: return it.has("grief") and g.time < it.grief.until

static func problem(g: Dictionary, d: Dictionary) -> String:
	var it: Dictionary = d.gear.get("weapon", {})
	if it.is_empty(): return "They have no weapon"
	if of(d): return "They are bound to it already"
	if not Arms.plain(it): return "This one belongs to nobody"
	if it.has("bound") and Person.any(g, it.bound.who): return "It is bound to somebody else"
	if grieves(g, it): return "It still mourns %s" % it.grief.name
	if it.tier < 1: return "Plain iron does not remember anybody"
	if Arms.skill(d, it.kind) < KNOWS * (0.6 if d.id in it.get("past", {}).get("of", []) else 1.0) * (0.5 if it.get("hand", false) or it.get("chose", -1) == d.id else 1.0): return "Their hand does not know it well enough yet"
	if it.get("held", [-1, 0])[0] != d.id or it.held[1] < DAYS: return "They have not carried it for long enough"
	return ""

static func bind(g: Dictionary, d: Dictionary) -> bool:
	if problem(g, d): return false
	var it: Dictionary = d.gear.weapon
	var past: Dictionary = it.get("past", {})
	var lv: int = past.get("lv", 0) * (2 if d.id in past.get("of", []) else 1) / 3 if past else 0
	it.bound = {"who": d.id, "lv": lv, "xp": 0.0, "since": int(g.time), "moves": past.get("moves", []).slice(0, LEARNS.filter(func(n: int) -> bool: return n <= lv).size()), "lived": {}}
	# What was only lent is theirs now. Nobody asks for it back.
	it.loan = false
	it.erase("grief")
	Person.feel(g, d, "My hand and this blade", 12, 6)
	Mind.remember(g, d, "pride", "%s and I have an understanding" % it.name, 9)
	g.fx.append({"kind": "rise", "pos": d.pos, "who": d.id, "el": Items.element(it) if Items.element(it) in Data.ELS else "metal", "big": false})
	Sim.say(g, "%s cut a finger on %s and did not wipe the blade. They belong to each other now." % [d.name, it.name] if past.is_empty() else "%s took up %s, which was %s's. It did not resist." % [d.name, it.name, past.name], "good", d.id)
	Arts.tally(g, d)
	return true

## Something the two of them went through together.
static func live(g: Dictionary, d: Dictionary, what: String, by := 1.0) -> void:
	var it := of(d)
	if it.is_empty(): return
	var p: Dictionary = it.bound
	p.lived[what] = p.lived.get(what, 0.0) + GIVES[what] * by
	if p.lv >= TOP: return
	p.xp += GIVES[what] * by
	while p.lv < TOP and p.xp >= need(p.lv):
		p.xp -= need(p.lv)
		p.lv += 1
		if p.lv in LEARNS: _learn(g, d, it)
		Arts.tally(g, d)

static func _learn(g: Dictionary, d: Dictionary, it: Dictionary) -> void:
	var free: Array = MOVES.keys().filter(func(k: String) -> bool: return not k in it.bound.moves)
	free.sort_custom(func(a: String, b: String) -> bool: return it.bound.lived.get(a, 0.0) > it.bound.lived.get(b, 0.0))
	it.bound.moves.append(free[0])
	var m: Array = MOVES[free[0]]
	g.fx.append({"kind": "rise", "pos": d.pos, "who": d.id, "el": "metal", "big": it.bound.lv == TOP})
	Sim.say(g, "%s and %s have learned a move together: %s. %s." % [d.name, it.name, m[0], m[2]], "good", d.id)
	if it.bound.lv == TOP: g.fame += 6

# --- what it is worth ---

static func edge(it: Dictionary, d: Dictionary) -> float:
	if it.has("bound"): return 1.0 + EDGE * it.bound.lv if it.bound.who == d.get("id", -2) or d.is_empty() else STRANGE
	return 0.8 if it.has("grief") else 1.0

static func sums(d: Dictionary) -> Dictionary:
	var out := {}
	var it := of(d)
	if it: for k: String in it.bound.moves: for s: String in MOVES[k][3]: out[s] = out.get(s, 0.0) + MOVES[k][3][s] * (0.7 + 0.3 * it.tier)
	return out

## What stands over a clean blow: the name of a move the two have learned, if there is one.
static func cry(g: Dictionary, d: Dictionary) -> String:
	var it := of(d)
	return "critical" if it.is_empty() or it.bound.moves.is_empty() else MOVES[it.bound.moves[int(g.time) % it.bound.moves.size()]][0]

## Nobody lays it down for a prettier one, and nobody else reaches for it.
static func clings(d: Dictionary, it: Dictionary) -> float:
	if not it.has("bound"): return 0.0
	return 100.0 if it.bound.who == d.get("id", -2) else -100.0

# --- days ---

static func daily(g: Dictionary) -> void:
	for d: Dictionary in Person.everyone(g):
		var it: Dictionary = d.gear.get("weapon", {})
		if it.is_empty(): continue
		if it.has("grief") and not grieves(g, it): it.erase("grief")
		it.held = [d.id, it.held[1] + 1] if it.get("held", [-1, 0])[0] == d.id else [d.id, 1]
		if of(d): live(g, d, "drill", 1.4 if Halls.has_room(g, "yard") else 1.0)
		elif not Myself.is_me(d) and problem(g, d) == "" and absi(hash([int(g.seed), int(d.id), int(g.time / Data.DAY), "pact"])) % 100 < 9: bind(g, d)

## After a raid: who came through by a hair, and who stood before somebody who was down.
static func after_fight(g: Dictionary) -> void:
	for d: Dictionary in g.disciples:
		if of(d).is_empty() or not d.get("begun", false) or d.downed: continue
		if d.hp < Person.max_hp(d) * 0.3: live(g, d, "edge")
		elif g.disciples.any(func(o: Dictionary) -> bool: return o.downed and o.pos.distance_to(d.pos) < 4.0): live(g, d, "kept")

static func slew(g: Dictionary, by: Dictionary) -> void:
	live(g, by, "slain")
	var it: Dictionary = by.gear.get("weapon", {})
	if it.has("grief") and it.grief.foe and g.raiding and g.raid_sect == it.grief.foe:
		Person.feel(g, by, "%s is avenged" % it.grief.name, 14, 6)
		Mind.remember(g, by, "pride", "With %s in my hand, %s is avenged" % [it.name, it.grief.name], 10)
		Sim.say(g, "%s struck down one of the %s with %s. %s is avenged, and the blade is quiet." % [by.name, Sects.ALL[it.grief.foe].name, it.name, it.grief.name], "good", by.id)
		it.erase("grief")
		Arts.tally(g, by)

## Its person is gone. Called before their things are handed on.
static func parted(g: Dictionary, d: Dictionary, died: bool) -> void:
	for it: Dictionary in Items.all_of(d):
		if it.get("bound", {}).get("who", -1) != d.id: continue
		var near := [d.partner, d.student] + Person.everyone(g).filter(func(o: Dictionary) -> bool: return d.id in o.parents or o.master == d.id).map(func(o: Dictionary) -> int: return o.id)
		it.past = {"name": Lives.short(d), "lv": it.bound.lv, "moves": it.bound.moves.duplicate(), "of": near.filter(func(id: int) -> bool: return id >= 0)}
		it.erase("bound")
		it.erase("held")
		if not died: continue
		it.grief = {"who": d.id, "name": Lives.short(d), "foe": g.raid_sect if g.raiding and g.raid_kind == "rival" else "", "until": int(g.time) + MOURNS * Data.DAY}
		Sim.say(g, "%s has gone dull overnight. It mourns %s." % [it.name, Lives.short(d)], "info")
