class_name Renown
## Our name, and why anybody would join us. Strangers go where they have heard of somebody, and the gifted can choose.
## Whoever comes in spite of a small name has a reason of their own: a life saved, family, somebody who went to find them, or nowhere else to go.
## Late bloomers 大器晚成 are the other way for a small sect: people the great ones sent home, whose gift opens late and only where somebody has patience.
## d.bloom: {n, need, from, told, done}. g.renown: {rng, grade, thanks: [{k, who, name, place, at, until}]}. d.came: {k, n, name, place}.

## Name, fame it takes, how much it draws on an ordinary day, the best root a stranger brings, and how often one of them is a prodigy.
const GRADES := [
	["Nobody has heard of us 籍籍无名", 0, 0.0, 58, 0.0],
	["Known in the valley 乡里有名", 15, 0.6, 68, 0.02],
	["Known in the province 名闻一州", 45, 1.3, 79, 0.05],
	["People travel for days to us 远近闻名", 100, 2.1, 90, 0.1],
	["Known under all heaven 名动天下", 200, 2.8, 99, 0.16],
	["A holy land 仙门圣地", 400, 3.5, 99, 0.22],
]
const HEARD := [0.0, 0.4, 0.6, 0.75, 0.88, 0.95]  ## how many strangers come because of the name
const NEED := ["There was one mouth too many at home", "Two other gates had already turned them away", "The river took the house, and they followed the road", "Their old master died, and left them a broom", "They were tired of being hungry in the same place"]
## What each reason is worth on the first day: loyalty, and the bond with whoever they came for.
const WORTH := {"name": [0, 0], "need": [6, 0], "saved": [20, 45], "kin": [15, 35], "family": [10, 55], "scout": [4, 30], "met": [2, 0], "cell": [0, 0], "peer": [0, 0], "tale": [0, 0], "freed": [25, 30], "hearth": [22, 0]}
const REST := 8  ## days before the same place is worth another look
const WAIT := 6  ## days somebody with a reason waits for a bed
const TALENTS := ["talent_mother", "talent_price", "talent_duel", "talent_refused", "talent_name", "talent_healer"]

static func fresh(g: Dictionary) -> void:
	if not g.has("renown"): g.renown = {"rng": hash(int(g.seed) * 131 + 7207) & 0xffffffff, "grade": grade(g), "thanks": []}

static func grade(g: Dictionary) -> int:
	var out := 0
	for i in GRADES.size(): if g.fame >= GRADES[i][1]: out = i
	return out

static func title(g: Dictionary) -> String: return GRADES[grade(g)][0]

## What the name does, in words for the page.
static func text(g: Dictionary) -> String:
	var n := grade(g)
	return ["Only people with nowhere else to go come by themselves. The gifted have to be found, or owe us something.", "A few come because they have heard of us. The gifted still go elsewhere.", "Good people come by themselves now, and sometimes a very good one.",
		"Parents bring gifted children, and other sects are annoyed.", "The best knock here first.", "Whoever is turned away here tells people that they were here."][n]

static func next_text(g: Dictionary) -> String:
	var n := grade(g)
	return "" if n + 1 >= GRADES.size() else "Fame %d of %d" % [g.fame, GRADES[n + 1][1]]

# --- reasons ---

static func mark(d: Dictionary, k: String, who := {}, place := "", n := 0) -> void:
	d.came = {"k": k, "n": n, "name": Lives.short(who) if who else "", "place": place}
	d.loyal = clampf(d.loyal + WORTH[k][0], 0, 100)

## Why this person is here, or nothing for those who were here from the beginning.
static func why(d: Dictionary) -> String:
	var c: Dictionary = d.get("came", {})
	match c.get("k", ""):
		"name": return "They had heard of us"
		"need": return NEED[c.n]
		"saved": return "%s saved their life at %s" % [c.name, c.place] if c.place else "%s saved their life" % c.name
		"kin": return "%s saved their family at %s" % [c.name, c.place] if c.place else "%s saved their family" % c.name
		"family": return "They are family of %s" % c.name
		"hearth": return "Their family at %s has known us for years" % c.place if c.place else "Their family has known us for years"
		"scout": return "%s went to find them" % c.name
		"met": return "They met our people before they saw our gate"
		"cell": return "They came as a prisoner, and stayed of their own will"
		"peer": return "They were somebody else's, and came up our stair with one bag"
		"freed": return "%s got them out of %s, after a hundred years" % [c.name, c.place]
		"tale": return "We remember the day: %s" % c.place
	return ""

## Somebody off the road, who comes for our name or because they must. What they bring depends on how far that name reaches.
static func stranger(g: Dictionary) -> Dictionary:
	var d := Admission.applicant(g)
	var r: Dictionary = g.renown
	var n := grade(g)
	var heard := Rng.chance(r, HEARD[n])
	mark(d, "name" if heard else "need", {}, "", 0 if heard else Rng.i(r, 0, NEED.size() - 1))
	# Now and then nobody had noticed what they were sending away.
	if not heard and Rng.chance(r, 0.03): return d
	if not heard and Rng.chance(r, 0.14):
		late(g, d)
		return d
	var top: int = GRADES[n if heard else mini(n, 1)][3] - Rng.i(r, 0, 9)
	for e: String in d.roots: d.roots[e] = mini(d.roots[e], top)
	Person.lose(r, d, "prodigy")
	if heard and Rng.chance(r, GRADES[n][4]):
		d.traits.append("prodigy")
		var best := Admission.best_root(d)
		d.roots[best] = maxi(d.roots[best], Rng.i(r, 78, 95))
	return d

# --- late bloomers ---

## Their roots say little, because no stone can see what is still asleep.
static func late(g: Dictionary, d: Dictionary) -> void:
	var r: Dictionary = g.renown
	for e: String in d.roots: d.roots[e] = mini(d.roots[e], Rng.i(r, 25, 48))
	Person.lose(r, d, "prodigy")
	d.bloom = {"n": 0.0, "need": Rng.i(r, 34, 60), "from": Rng.pick(r, g.sects.keys()), "told": false, "done": false}

## A day in a good place: a teacher, a light heart and something to think about bring it nearer. Where nobody cares it stays asleep.
static func ripen(d: Dictionary) -> float:
	return (0.8 if d.mood >= 40 else 0.0) + (0.8 if d.mood >= 62 else 0.0) + (1.2 if d.get("master", -1) >= 0 else 0.0) + clampf(d.insight / 60.0, 0, 1)

## What an attentive person can see from outside.
static func hint(d: Dictionary) -> String:
	var b: Dictionary = d.get("bloom", {})
	if b.is_empty(): return ""
	if b.done: return "A late bloomer 大器晚成"
	return "" if b.n < b.need * 0.4 else ("Something in them is still asleep. A teacher and good days would wake it" if ripen(d) < 2.0 else "Something in them is about to wake")

static func _bloom(g: Dictionary) -> void:
	for d: Dictionary in g.disciples:
		if not d.has("bloom") or d.bloom.done: continue
		var b: Dictionary = d.bloom
		b.n += ripen(d)
		if not b.told and b.n >= b.need * 0.4:
			b.told = true
			Sim.say(g, "%s has done the same form nine hundred times, and never well. This morning it looked different." % Lives.short(d), "good", d.id)
		if b.n < b.need: continue
		b.done = true
		var best := Admission.best_root(d)
		d.roots[best] = Rng.i(g.renown, 88, 99)
		d.insight = minf(100, d.insight + 25)
		Lives.loyalty(g, d, 15, "They waited for me")
		g.fame += 6
		Mind.remember(g, d, "proud", "It opened late, and it opened here", 14)
		var from: String = b.from if g.sects.has(b.from) else ""
		Sim.say(g, "%s sat down a slow learner and stood up somebody else. The %s root rings like a bell." % [d.name, Data.EL_NAME[best].to_lower()], "good", d.id)
		if from:
			Sim.say(g, "The %s once sent them home. It is said that somebody there has been shouted at." % Sects.ALL[from].name, "info")
			Sects.change(g, from, -5, "We kept the one they sent away")

# --- what we did for others ---

## Somebody out there owes one of us something. Not everybody comes to say so.
static func thank(g: Dictionary, who: Dictionary, place: String, chance: float) -> void:
	if who.is_empty() or Myself.is_me(who) and g.disciples.is_empty() or g.renown.thanks.size() >= 6 or not Rng.chance(g.renown, chance): return
	_owe(g, Rng.pick(g.renown, ["saved", "kin"]), who, place)

static func _owe(g: Dictionary, k: String, who: Dictionary, place: String) -> void:
	var at: int = g.time + Rng.i(g.renown, 2, 7) * Data.DAY
	g.renown.thanks.append({"k": k, "who": who.id, "name": Lives.short(who), "place": place, "at": at, "until": at + WAIT * Data.DAY})

static func daily(g: Dictionary) -> void:
	var r: Dictionary = g.renown
	var n := grade(g)
	if n > r.grade: Sim.say(g, "Our name has grown: %s." % GRADES[n][0], "good")
	elif n < r.grade:
		Sim.say(g, "Our name has shrunk: %s." % GRADES[n][0], "bad")
		for d: Dictionary in g.disciples: if d.get("came", {}).get("k", "") == "name": Lives.loyalty(g, d, -6, "This is not the sect they told me about")
	r.grade = n
	_bloom(g)
	# Whoever is happy here writes home about it.
	if not r.thanks.any(func(t: Dictionary) -> bool: return t.k == "family"):
		var glad: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return d.mood > 58 and d.loyal > 55 and not d.has("homely") and g.time - d.get("made", 0) > 5 * Data.DAY)
		if glad and Rng.chance(r, minf(0.25, 0.03 * glad.size())):
			var d: Dictionary = Rng.pick(r, glad)
			d.homely = true
			_owe(g, "family", d, "")
	if g.enemies: return
	for t: Dictionary in r.thanks.duplicate():
		if t.at > g.time: continue
		if t.until < g.time:
			r.thanks.erase(t)
			Sim.say(g, "Somebody waited %d days at the gate to thank %s, and there was no place for them." % [WAIT, t.name], "bad")
		elif Admission.free_beds(g) > 0 and g.standing.get("doors", "fed") != "none":
			r.thanks.erase(t)
			_come(g, t)
			return

## Those who come for a person do not ask how famous we are, and any of them may be gifted.
static func _come(g: Dictionary, t: Dictionary) -> void:
	var d := Admission.applicant(g)
	var who := Person.find(g, t.who)
	if t.k == "family" and who and " " in who.name: d.name = who.name.get_slice(" ", 0) + " " + d.name.get_slice(" ", 1)
	mark(d, t.k, {"name": "x " + t.name}, t.place)
	Admission._enter(g, d)
	if who:
		if t.k == "family" and Clan.of(g, who): d.clan = who.clan
		Person.change_bond(g, who, d, WORTH[t.k][1])
		if t.k != "family": Mind.remember(g, d, "saved", "%s was there when nobody else was" % t.name, 10, who.id)
	Sim.say(g, "%s has come up the stair and wants to stay. %s." % [d.name, why(d)], "good", d.id)
	if d.traits.has("prodigy"): Sim.say(g, "The root stone rang when %s touched it. A prodigy, and nobody had told them." % d.name, "good", d.id)

# --- looking for talent ---

static func can_look(s: Dictionary) -> bool: return s.known and s.kind in ["village", "shrine", "vale"] and not s.sect

static func look_problem(g: Dictionary, s: Dictionary) -> String:
	if not can_look(s): return "Nobody lives there"
	if Admission.free_beds(g) < 1: return "No free bed"
	if s.get("looked", -9999) + REST * Data.DAY > g.time: return "We have met everybody there. Again in %d days" % ceili((s.looked + REST * Data.DAY - g.time) / float(Data.DAY))
	return ""

static func tongue(d: Dictionary) -> float: return d.skills.get("talk", 0.0)

## How likely a party is to find somebody worth the walk.
static func odds(g: Dictionary, party: Array) -> int:
	var best: float = party.reduce(func(v: float, d: Dictionary) -> float: return maxf(v, tongue(d) * 3.0 + d.insight * 0.15), 0.0)
	return clampi(roundi(48 + best + 4 * grade(g) + 5 * (party.size() - 1)), 30, 92)

static func look(g: Dictionary, t: Dictionary, s: Dictionary) -> void:
	s.looked = g.time
	if not Rng.chance(g.renown, odds(g, t.party) / 100.0):
		t.well = false
		Sim.say(g, "%s looked at every child in %s. Two can whistle. Nobody can hold Qi." % [Region.names(t.party), s.name], "info")
		return
	var d := Admission.applicant(g)
	var best := Admission.best_root(d)
	d.roots[best] = maxi(d.roots[best], Rng.i(g.renown, 72, 96))
	if not d.traits.has("prodigy") and Rng.chance(g.renown, 0.3): d.traits.append("prodigy")
	var who: Dictionary = t.party.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if tongue(a) >= tongue(b) else b)
	mark(d, "scout", who)
	var asks := TALENTS.duplicate()
	asks.erase(g.renown.get("last", ""))
	g.renown.last = Rng.pick(g.renown, asks)
	var e := {"trip": t.id, "site": s.id, "who": who.id, "recruit": d}
	if g.renown.last == "talent_refused":
		late(g, d)
		e.sect = d.bloom.from
		# Some were sent away with good reason.
		if Rng.chance(g.renown, 0.3): d.erase("bloom")
	Tales.begin(g, [g.renown.last], e)

## What a stranger thinks when one of ours names the sect, talks to them, or takes up a sword against them.
static func percent(g: Dictionary, how: String, who: Dictionary, them: Dictionary) -> int:
	match how:
		"name": return [10, 28, 48, 68, 84, 95][grade(g)]
		"talk": return clampi(roundi(28 + tongue(who) * 5 + who.get("insight", 0.0) * 0.2 + 7 * grade(g)), 15, 92)
	return clampi(roundi(50 + (Person.might(who) - Person.might(them) * 1.4) * 1.3), 12, 92)
