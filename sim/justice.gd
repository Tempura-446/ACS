class_name Justice
## The discipline hall 执法堂. Somebody is accused; the arbiter, or the master, looks into it until it is clear enough;
## the master judges. The accused is not always the one who did it. Good order 门风 makes fewer cases and stronger rules.

const WAIT := 6  ## days before a case that nobody judges goes cold
const MOST := 2  ## open at once
const FINE := 6
const START := 60.0
const GOOD := 75
const POOR := 30
## weight: how much it deserves, on the scale of SENTENCES.
const CRIMES := {
	"rule": {"name": "Breaking the rule on the wall", "han": "犯戒", "weight": 1.0},
	"brawl": {"name": "Raising a hand against one of ours", "han": "私斗", "weight": 2.0},
	"theft": {"name": "Taking from the stores", "han": "窃库", "weight": 3.0},
	"leak": {"name": "Telling others what we guard", "han": "通敌", "weight": 4.0},
	"cheat": {"name": "Selling a fake to one of ours", "han": "售假", "weight": 2.0},
	"debt": {"name": "Not paying what is owed", "han": "赖账", "weight": 2.0},
	"purse": {"name": "Reaching into the purse of the hall", "han": "中饱私囊", "weight": 3.0},
}
const BROUGHT := ["cheat", "debt", "purse"]  ## these only come from what really happened
const SENTENCES := {
	"clear": {"name": "Not guilty", "han": "无罪", "weight": 0.0, "text": "The matter is dropped, and so is the suspicion."},
	"mercy": {"name": "Forgive it", "han": "赦免", "weight": 0.0, "text": "They did it, and they are forgiven. Some never forget such a day. Others see that it costs nothing."},
	"scold": {"name": "A stern word", "han": "训诫", "weight": 1.0, "text": "Said once, before the whole hall."},
	"copy": {"name": "Copy the rules", "han": "抄录门规", "weight": 2.0, "text": "A day with brush and paper. They learn something by it."},
	"fine": {"name": "A fine", "han": "罚没", "weight": 2.0, "text": "%d spirit stones out of their own sleeve, and back into the stores."},
	"wall": {"name": "Three days facing the wall", "han": "面壁思过", "weight": 3.0, "text": "They sit in the discipline hall. It quiets inner demons, and work waits."},
	"out": {"name": "Cast out of the sect", "han": "逐出师门", "weight": 5.0, "text": "They hand back their token and walk down the stair. Some come back with friends."},
}
const DAYS := {"copy": 1, "wall": 3}
const CLUES := {
	"against": ["Somebody saw them where they had no business being", "Their story changes each time they tell it", "Mud on their boots, of a colour only found there", "They knew something nobody had told them yet"],
	"for": ["Two people swear they were asleep in their bed", "The hand in the accounts is not theirs", "The footprints are a size too large", "Whoever says they saw it was not even there"],
}

static func fresh(g: Dictionary) -> void:
	if not g.has("justice"): g.justice = {}
	for k: Array in [["order", START], ["cases", []], ["past", []], ["later", []], ["n", 0], ["small", true], ["next", 0]]: if not g.justice.has(k[0]): g.justice[k[0]] = k[1]

static func hall(g: Dictionary) -> Dictionary:
	for r: Dictionary in g.rooms: if r.type == "law" and r.done: return r
	return {}

static func open(g: Dictionary) -> bool: return not hall(g).is_empty()

static func find(g: Dictionary, id: int) -> Dictionary:
	for c: Dictionary in g.justice.cases: if c.id == id: return c
	return {}

static func order_word(g: Dictionary) -> String:
	var v: float = g.justice.order
	return "Strict and fair" if v >= GOOD else ("In good order" if v >= 50 else ("Slack" if v > POOR else "Everyone does as they please"))

static func _order(g: Dictionary, v: float) -> void: g.justice.order = clampf(g.justice.order + v, 0, 100)

## What the state of things does to everyone's mood.
static func mood(g: Dictionary) -> Array:
	if not g.has("justice") or not open(g): return []
	return [["A sect where right is right", 3]] if g.justice.order >= GOOD else ([["Nobody keeps the rules here", -5]] if g.justice.order <= POOR else [])

## What a rule on the wall gives is worth a quarter more where it is kept.
static func teeth(g: Dictionary) -> float: return 1.25 if g.has("justice") and open(g) and g.justice.order >= START else 1.0

# --- how it comes to a case ---

static func chance(g: Dictionary) -> float: return clampf(0.24 + (START - g.justice.order) * 0.006, 0.07, 0.45)

static func away(g: Dictionary, c: Dictionary) -> bool: return Person.find(g, c.who).is_empty()

static func daily(g: Dictionary) -> void:
	if War.on(g) or not open(g): return
	_later(g)
	for c: Dictionary in g.justice.cases.duplicate():
		if Person.any(g, c.who).is_empty():
			g.justice.cases.erase(c)
			Sim.say(g, "%s is gone, and nobody will ever be judged for it." % c.name, "bad")
			continue
		if away(g, c):
			# It waits until they are home again.
			c.at += Data.DAY
			continue
		if g.time - c.at < WAIT * Data.DAY: continue
		g.justice.cases.erase(c)
		_order(g, -5)
		var hurt := Person.any(g, c.harmed)
		if hurt: Lives.loyalty(g, hurt, -4, "Nobody cared what was done to me")
		Sim.say(g, "The case against %s has gone cold. People draw their own conclusions." % c.name, "bad", c.who)
	g.justice.order = move_toward(g.justice.order, 55, 0.4)
	if g.justice.cases.size() < MOST and g.time >= g.justice.next and not g.enemies and Rng.chance(g, chance(g)): accuse(g)

## Two who cannot stand each other, the worst pair first. It takes less than a quarrel to come to blows.
static func rough(g: Dictionary) -> Array:
	var out := []
	for a: Dictionary in Person.folk(g): for b: Dictionary in Person.folk(g):
		if a.id >= b.id or a.downed or b.downed or a.get("spouse", false) or b.get("spouse", false) or a.get("penance", {}) or b.get("penance", {}): continue
		var v: float = minf(a.bonds.get(b.id, 0.0), b.bonds.get(a.id, 0.0)) - (30.0 if a.feud == b.id or b.feud == a.id else 0.0)
		if v <= -6: out.append([a, b, v])
	out.sort_custom(func(x: Array, y: Array) -> bool: return x[2] < y[2])
	return out

## Who would do such a thing, as weights over everybody at home.
static func _lean(g: Dictionary, d: Dictionary, kind: String) -> float:
	if d.get("spouse", false) or d.downed or d.get("penance", {}): return 0.0
	var t := Mind.temper(d)
	var sour := clampf((65.0 - d.loyal) / 40.0, 0.0, 1.5)
	match kind:
		"rule": return 0.3 + sour + (0.6 if d.traits.has("proud") or d.traits.has("reckless") else 0.0) + (1.0 - t.driven) * 0.5
		# Even in a happy sect a full store is a temptation.
		"theft": return 0.12 + sour + (0.3 if d.traits.has("gluttonous") else 0.0) + 0.15 * (1.0 - t.driven)
		"leak": return maxf(0.0, sour - 0.5)
	return 0.0

static func _enemy(g: Dictionary) -> String:
	var foe := ""
	for s: String in g.sects: if g.sects[s].rel <= -15 and not g.sects[s].ally and (foe == "" or g.sects[s].rel < g.sects[foe].rel): foe = s
	return foe

## Something has happened. Returns the case, or {}.
static func accuse(g: Dictionary, want := "") -> Dictionary:
	var kinds := {}
	if Person.folk(g).size() < 4: return {}
	for k: String in CRIMES:
		if k in BROUGHT or want and k != want or k == "rule" and not g.court.rule or k == "theft" and g.stock.spirit < 8 or k == "leak" and (_enemy(g) == "" or not g.flags and not g.aegis.pillars): continue
		if k == "brawl":
			var pairs := rough(g)
			if pairs: kinds[k] = 1.2 if pairs[0][2] <= -20 else 0.7
			continue
		var all: float = Person.folk(g).reduce(func(v: float, d: Dictionary) -> float: return v + _lean(g, d, k), 0.0)
		if all > 0.05: kinds[k] = minf(1.5, all) * (0.4 if k == "leak" else 1.0)
	if kinds.is_empty(): return {}
	# Seldom the same thing twice in a row.
	if kinds.has(g.justice.get("last", "")): kinds[g.justice.last] *= 0.4
	var kind: String = kinds.keys()[Rng.weighted(g, kinds.values())]
	var c := {"id": g.next_id, "kind": kind, "who": -1, "real": -1, "harmed": -1, "loss": 0, "sect": "", "sure": Rng.between(g, 40, 60), "clues": [], "at": g.time, "heard": -Data.DAY}
	var free: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return not d.get("spouse", false) and not d.downed)
	if kind == "brawl":
		var q: Array = rough(g)[0].slice(0, 2)
		if Rng.chance(g, 0.5): q.reverse()
		c.real = q[0].id
		# Each says that the other one began.
		c.who = q[0].id if Rng.chance(g, 0.6) else q[1].id
		c.harmed = q[1].id if c.who == q[0].id else q[0].id
		for d: Dictionary in q: d.hp = maxf(Person.max_hp(d) * 0.4, d.hp - Person.max_hp(d) * 0.2)
	else:
		c.real = Person.folk(g)[Rng.weighted(g, Person.folk(g).map(func(d: Dictionary) -> float: return _lean(g, d, kind)))].id
		c.who = c.real
		var others := free.filter(func(d: Dictionary) -> bool: return d.id != c.real)
		if others and Rng.chance(g, 0.3): c.who = Rng.pick(g, others).id
	var who := Person.find(g, c.who)
	c.name = who.name
	match kind:
		"theft":
			c.loss = mini(Rng.i(g, 3, 7), int(g.stock.spirit) - 2)
			g.stock.spirit -= c.loss
		"leak":
			c.sect = _enemy(g)
			Flags.told(g, c.sect, Flags.marks(g))
			Aegis.told(g, c.sect)
	g.next_id += 1
	g.justice.cases.append(c)
	g.justice.n += 1
	g.justice.last = kind
	g.justice.next = g.time + 3 * Data.DAY
	Sim.say(g, story(g, c), "bad", who.id)
	return c

## Somebody brings a matter of money before the hall. False if there is no time for it.
static func bring(g: Dictionary, kind: String, who: int, harmed: int, much: float) -> bool:
	var d := Person.find(g, who)
	if d.is_empty() or g.justice.cases.size() > MOST or g.justice.cases.any(func(x: Dictionary) -> bool: return x.kind == kind and x.who == who): return false
	# Now and then a fake was sold in good faith.
	var honest: bool = kind == "cheat" and Rng.chance(g.life, 0.2)
	g.justice.cases.append({"id": g.next_id, "kind": kind, "who": who, "name": d.name, "real": -1 if honest else who, "harmed": harmed, "loss": 0, "owe": much, "sect": "", "sure": Rng.between(g.life, 50, 72), "clues": [], "at": g.time, "heard": -Data.DAY})
	g.next_id += 1
	g.justice.n += 1
	Sim.say(g, story(g, g.justice.cases[-1]), "bad", who)
	return true

static func story(g: Dictionary, c: Dictionary) -> String:
	var n: String = c.name
	match c.kind:
		"cheat": return "%s sold %s a fake at the market, for %d spirit stones." % [n, Person.any(g, c.harmed).get("name", "somebody"), ceili(c.owe)]
		"debt": return "%s owes %s %d spirit stones and does not pay." % [n, Person.any(g, c.harmed).get("name", "somebody"), ceili(c.owe)]
		"purse": return "%d spirit stones from the purse of a hall cannot be accounted for. %s held the purse." % [ceili(c.owe), n]
		"theft": return "%d spirit stones are missing from the stores. People say it was %s." % [c.loss, n]
		"leak": return "The %s know where our flags and pillars stand. People say that %s wrote to them." % [Sects.ALL[c.sect].name, n]
		"brawl": return "%s and %s have come to blows. It is said that %s began it." % [n, Person.any(g, c.harmed).get("name", "somebody"), n]
	return "%s is said to laugh at the rule on the wall, and to live as if it were not there." % n

# --- finding out ---

static func guilty(c: Dictionary) -> bool: return c.who == c.real

## One more thing comes to light. It points the right way more often the better whoever asks is at asking.
static func probe(g: Dictionary, c: Dictionary, by: Dictionary, much: float) -> void:
	var skill: float = by.skills.talk + Stats.edge(by, "grace") * 0.5 if by else 8.0
	# Friends swear to whatever helps.
	var right := Rng.chance(g, clampf(0.78 + skill * 0.012 - (Circles.cover(g, c.who) if guilty(c) else 0.0), 0.55, 0.97))
	var against := guilty(c) == right
	c.sure = clampf(c.sure + (much if against else -much), 2, 98)
	var side: String = "against" if against else "for"
	var fresh_ones: Array = CLUES[side].filter(func(t: String) -> bool: return not c.clues.any(func(x: Array) -> bool: return x[0] == t))
	c.clues.append([Rng.pick(g, fresh_ones if fresh_ones else CLUES[side]), 1 if against else -1])
	c.clues = c.clues.slice(-5)
	# Once it is plain that it was not them, it is often plain who it was.
	if c.sure > 12 or guilty(c): return
	var real := Person.any(g, c.real)
	if real.is_empty(): return
	Lives.loyalty(g, Person.any(g, c.who), 3, "They found out that it was not me")
	if c.harmed == c.real: c.harmed = c.who
	c.merge({"who": c.real, "name": real.name, "sure": 80.0, "clues": [["Everything points to somebody else after all", 1]]}, true)
	Sim.say(g, "It was not them. Everything points to %s." % real.name, "info", real.id)

static func hear_problem(g: Dictionary, c: Dictionary) -> String:
	if War.on(g) or Roam.on(g): return "Not while you are away"
	if away(g, c): return "They are on the road"
	return "Heard today already" if g.time - c.heard < Data.DAY else ""

## The master asks them, face to face, once a day.
static func hear(g: Dictionary, c: Dictionary) -> bool:
	if hear_problem(g, c): return false
	c.heard = g.time
	probe(g, c, {}, 16)
	return true

## Work for an arbiter: the case that is least clear.
static func task(g: Dictionary) -> Dictionary:
	var r := hall(g)
	if r.is_empty(): return {}
	var some: Array = g.justice.cases.filter(func(c: Dictionary) -> bool: return c.sure > 12 and c.sure < 88)
	if some.is_empty(): return {}
	some.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return absf(a.sure - 50) < absf(b.sure - 50))
	return {"kind": "probe", "pos": Brain._spot(g, r), "left": 60, "extra": {"room": r.id, "case": some[0].id}}

static func looked(g: Dictionary, d: Dictionary, id: int) -> void:
	var c := find(g, id)
	if c.is_empty(): return
	probe(g, c, d, 9.0 * Works.force(hall(g)) if open(g) else 7.0)
	if not g.justice.small or CRIMES[c.kind].weight > 2 or c not in g.justice.cases: return
	if c.sure >= 80: judge(g, c, "scold" if c.kind == "rule" else "copy", d)
	elif c.sure <= 15: judge(g, c, "clear", d)

# --- judgement ---

## Why a sentence cannot be given, or "".
static func bar(g: Dictionary, c: Dictionary, how: String) -> String:
	if away(g, c): return "They are on the road"
	if how == "fine" and c.kind == "rule": return "Too small a thing for a fine"
	if how == "out" and Person.folk(g).size() <= 3: return "We are too few"
	return ""

## How the others would take it if the accused did it: "fair", "hard" or "soft".
static func weighed(c: Dictionary, how: String) -> String:
	var v: float = SENTENCES[how].weight - CRIMES[c.kind].weight
	return "fair" if absf(v) <= 1.0 else ("hard" if v > 0 else "soft")

static func judge(g: Dictionary, c: Dictionary, how: String, by := {}) -> bool:
	var d := Person.find(g, c.who)
	if d.is_empty() or c not in g.justice.cases or bar(g, c, how): return false
	g.justice.cases.erase(c)
	var did := guilty(c)
	var hurt := Person.any(g, c.harmed)
	var n: String = d.name
	g.justice.past.push_front({"who": n, "kind": c.kind, "how": how, "day": int(g.time / Data.DAY) + 1, "sure": roundi(c.sure), "wrong": false, "id": c.id})
	g.justice.past = g.justice.past.slice(0, 8)
	if by: Titles.did(by, "settle")
	if c.kind == "debt": Debts.judged(g, c.who, c.harmed, how)
	elif c.kind in BROUGHT and did and how not in ["clear", "mercy", "scold"]: Debts.give_back(g, d, hurt, c.owe)
	if how == "clear":
		Sim.say(g, "%s leaves the discipline hall with a clean name." % n, "good", d.id)
		if did: _order(g, -3)
		else:
			_order(g, 4)
			Lives.loyalty(g, d, 5, "They believed me, and they were right to")
		return true
	Sim.say(g, "%s is judged for %s: %s." % [n, CRIMES[c.kind].name.to_lower(), SENTENCES[how].name.to_lower()], "info", d.id)
	var fair := weighed(c, how)
	if did:
		match fair:
			"fair":
				_order(g, 7)
				if hurt: Lives.loyalty(g, hurt, 3, "What was done to me was judged")
				if how != "mercy": Lives.loyalty(g, d, -2, "I was judged, and had earned it")
			"hard":
				_order(g, 3)
				Lives.loyalty(g, d, -9, "They judged me harder than I deserved")
				for o: Dictionary in Person.folk(g): if o.id != d.id: Lives.loyalty(g, o, -3 if o.bonds.get(d.id, 0.0) >= 40 else -1, "That sentence was too hard")
			"soft":
				_order(g, -6)
				if hurt: Lives.loyalty(g, hurt, -4, "Nobody cared what was done to me")
		if how == "mercy":
			# Those who still care are bound by it. Those who do not have learned what it costs: nothing.
			if d.loyal >= 30 or Mind.temper(d).social >= 0.5:
				Lives.loyalty(g, d, 12, "I was forgiven, and will not forget it")
				Mind.remember(g, d, "master", "The master knew what I had done, and let me stay", 9)
			else: g.justice.next = g.time
	else:
		Lives.loyalty(g, d, -12 if how != "mercy" else -5, "I was judged for something I never did")
		Mind.remember(g, d, "slight", "They judged me for something I never did", -9)
		if c.sure < 60: _order(g, -3)
		else: _order(g, 2)
		g.justice.later.append({"id": c.id, "who": d.id, "name": n, "real": c.real, "kind": c.kind, "how": how, "at": g.time + Rng.i(g, 3, 7) * Data.DAY})
	_carry_out(g, c, d, how)
	return true

static func _carry_out(g: Dictionary, c: Dictionary, d: Dictionary, how: String) -> void:
	if how in ["mercy", "clear"]: return
	if c.loss and guilty(c) and how != "scold":
		g.stock.spirit += c.loss
		Sim.say(g, "The missing %d spirit stones are back in the stores." % c.loss, "good")
	match how:
		"scold": Person.feel(g, d, "Told off before everyone", -4, 1)
		"fine":
			g.stock.spirit += FINE
			Person.feel(g, d, "Paid a fine", -6, 2)
		"copy", "wall":
			d.penance = {"kind": how, "until": g.time + DAYS[how] * Data.DAY}
			d.task = {}
		"out":
			for o: Dictionary in Person.folk(g): if o.id != d.id and o.bonds.get(d.id, 0.0) >= 40: Lives.loyalty(g, o, -5, "They cast out my friend")
			Sim.say(g, "%s hands back the token, bows once to the gate, and walks down the stair." % d.name, "bad")
			Saga.leave(g, d, "", "foe" if not guilty(c) or d.loyal < 35 else "friend")
			Person.remove(g, d, false)

## The truth about old verdicts comes out by itself.
static func _later(g: Dictionary) -> void:
	for x: Dictionary in g.justice.later.duplicate():
		if g.time < x.at: continue
		g.justice.later.erase(x)
		_order(g, -7)
		for p: Dictionary in g.justice.past: if p.id == x.id: p.wrong = true
		var real := Person.any(g, x.real)
		var them := Person.any(g, x.who)
		Sim.say(g, "It comes out that %s never did what they were judged for%s." % [x.name, ". It was %s" % real.name if real else ""], "bad", x.who)
		if them:
			them.erase("penance")
			Lives.loyalty(g, them, 4, "At least they know the truth now")
		if real.is_empty() or g.justice.cases.size() >= MOST or real.get("spouse", false): continue
		g.justice.cases.append({"id": g.next_id, "kind": x.kind, "who": x.real, "name": real.name, "real": x.real, "harmed": x.who if them else -1, "loss": 0, "sect": _enemy(g) if _enemy(g) else g.sects.keys()[0], "sure": 90.0, "clues": [["They let somebody else be judged for it", 1]], "at": g.time, "heard": -Data.DAY})
		g.next_id += 1

# --- serving it ---

## Still sitting it out? The horn sets everyone free for as long as it sounds.
static func held(g: Dictionary, d: Dictionary) -> bool:
	var p: Dictionary = d.get("penance", {})
	if p.is_empty(): return false
	if g.time < p.until and open(g): return true
	d.erase("penance")
	if g.time >= p.until:
		if p.kind == "wall":
			d.demon = maxf(0, d.demon - 15)
			d.insight = minf(100, d.insight + 4)
			Person.feel(g, d, "The wall had nothing to say, and I listened", 3, 2)
		else: d.insight = minf(100, d.insight + 3)
		Sim.say(g, "%s has served their time in the discipline hall." % d.name, "info", d.id)
	return false

static func go(g: Dictionary, d: Dictionary) -> void:
	var r := hall(g)
	Brain._start(g, d, "penance", Brain._spot(g, r), 60, {"room": r.id})
	d.why = "it was the sentence"
