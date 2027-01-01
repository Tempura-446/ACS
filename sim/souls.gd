class_name Souls
## The dead: their tablets in the ancestral hall 祠堂, the peace they find there, and those who are born again 转世.
## A tablet keeps everything someone was, so that whoever comes back can remember it. What becomes of a soul that
## does not want to go at all is in Husk.

const WAIT := 5  ## days before anyone can be born again
const TOP := 60  ## tablets kept
const GROWN := Lives.GROWN  ## an old soul grows a year in a day, wherever it is
## What can be laid before a tablet, once a day each: name, cost, how much peace it brings.
const OFFER := {"incense": ["Incense", {"herbs": 1}, 7], "supper": ["A warm supper", {"meals": 3}, 13], "paper": ["Spirit money", {"spirit": 4}, 24]}
const STEPS := ["Nothing yet", "Old habits", "Old faces", "Old skills", "Everything"]

static func fresh(g: Dictionary) -> void:
	for k: Array in [["jars", []], ["reborn", 0], ["whole", 0], ["next_dream", g.time + 3 * Data.DAY], ["next_folk", maxi(g.time + 6 * Data.DAY, 24 * Data.DAY)], ["folk", 0]]:
		if not g.has(k[0]): g[k[0]] = k[1]
	if not g.has("tablets"):
		g.tablets = []
		# Those who died before there were tablets have one too, though nobody wrote down enough to bring them back.
		for e: Dictionary in g.get("kin", {}).values(): if e.how == "died": g.tablets.append(_tablet(g, e.id, e.name, e.face, "", e.end))
	Husk.fresh(g)
	if not g.has("folk_said"): g.folk_said = {}

static func _tablet(g: Dictionary, id: int, name: String, face: Dictionary, title: String, at: int) -> Dictionary:
	return {"id": id, "name": name, "face": face, "title": title, "at": at, "peace": 20.0, "fed": -Data.DAY, "state": "rest", "person": {}, "life": {}}

static func find(g: Dictionary, id: int) -> Dictionary:
	for t: Dictionary in g.tablets: if t.id == id: return t
	return {}

## Called while they can still be described, before their things are shared out.
static func bury(g: Dictionary, d: Dictionary) -> void:
	var t := _tablet(g, d.id, d.name, Kin.note(g, d).face, Cultivation.title(d), g.time)
	var p := d.duplicate(true)
	for k: String in ["gear", "bag", "task", "moodlets", "wish", "seized", "hollow", "job", "mission"]: p.erase(k)
	t.person = p
	# Whoever was loved, and whoever went in their sleep, goes more easily.
	t.peace = clampf(16 + Person.friends(d) * 5 + (12 if d.get("old", false) else 0) - (10 if d.feud >= 0 else 0), 5, 50)
	g.tablets.append(t)
	if g.tablets.size() > TOP:
		for o: Dictionary in g.tablets:
			if o.state in ["rest", "lost", "whole", "master"]:
				g.tablets.erase(o)
				break
	# Somebody who dies in the middle of a second life leaves the first one behind for good.
	var was := find(g, d.get("past", {}).get("id", -1))
	if was: g.tablets.erase(was)
	Husk.slip(g, d, t)

## A master who dies in the seat has a tablet as well, and stays there to keep an eye on things.
static func master(g: Dictionary, name: String, face: Dictionary) -> void:
	var t := _tablet(g, g.next_id, name, face, "Master of the house", g.time)
	g.next_id += 1
	t.state = "master"
	t.peace = 45.0
	g.tablets.append(t)

# --- the hall ---

static func hall(g: Dictionary) -> Dictionary:
	for r: Dictionary in g.rooms: if r.type == "ancestral" and r.done: return r
	return {}

## Those with a tablet that still needs tending: the living do not need incense.
static func here(g: Dictionary) -> Array:
	return g.tablets.filter(func(t: Dictionary) -> bool: return t.state in ["rest", "master"])

## How much the dead steady the living, 0 to 1.
static func steady(g: Dictionary) -> float:
	if hall(g).is_empty(): return 0.0
	var last: Array = here(g).slice(-8)
	return last.reduce(func(v: float, t: Dictionary) -> float: return v + t.peace, 0.0) / last.size() / 100.0 if last else 0.0

static func ward(g: Dictionary) -> int:
	return roundi(steady(g) * 10)

static func offer_problem(g: Dictionary, t: Dictionary, kind: String) -> String:
	if hall(g).is_empty(): return "Build an ancestral hall first"
	if g.time - t.fed < Data.DAY: return "Come back tomorrow"
	if t.peace >= 100: return "They want for nothing"
	if not Sim.can_afford(g, OFFER[kind][1]): return "Needs %s" % Sim.cost_text(OFFER[kind][1])
	return ""

static func offer(g: Dictionary, id: int, kind: String) -> bool:
	var t := find(g, id)
	if t.is_empty() or offer_problem(g, t, kind): return false
	Sim.pay(g, OFFER[kind][1])
	t.fed = g.time
	g.offered = g.get("offered", 0) + 1
	t.peace = minf(100, t.peace + OFFER[kind][2] * Works.FORCE[Works.best(g.rooms, "ancestral")] * Refit.best(g, "ancestral"))
	var d := _friend(g, t)
	if d: Person.feel(g, d, "The master remembered %s" % t.name.get_slice(" ", 1), 5, 3)
	return true

## One stick of incense for everyone who has had nothing today.
static func offer_all(g: Dictionary) -> int:
	var n := 0
	for t: Dictionary in here(g): if offer(g, t.id, "incense"): n += 1
	return n

## A disciple who burns incense by themselves does the dead some good too.
static func mourned(g: Dictionary) -> void:
	for t: Dictionary in here(g).slice(-3): t.peace = minf(100, t.peace + (5 if hall(g) else 2))

## Whoever at home was closest to one of the dead, or {}.
static func _friend(g: Dictionary, t: Dictionary) -> Dictionary:
	var best := {}
	var bonds: Dictionary = t.person.get("bonds", {})
	for d: Dictionary in Person.folk(g):
		if bonds.get(d.id, 0.0) > (bonds.get(best.id, 0.0) if best else 10.0): best = d
	return best

static func peace_text(t: Dictionary) -> String:
	return "At peace" if t.peace >= 70 else ("Resting" if t.peace >= 40 else ("Restless" if t.peace >= 15 else "Forgotten"))

# --- time passing ---

static func daily(g: Dictionary) -> void:
	Bygone.daily(g)
	var home := not hall(g).is_empty()
	for t: Dictionary in here(g): t.peace = move_toward(t.peace, 25.0 if home else 5.0, 1.0)
	var v := steady(g)
	if v >= 0.3:
		for d: Dictionary in g.disciples:
			Person.feel(g, d, "The ancestors are at peace", roundi(v * 8), 1.5)
			d.demon = maxf(0, d.demon - v * 1.5)
	for t: Dictionary in g.tablets.duplicate():
		if t.state == "rest" and Rng.chance(g, chance(g, t) / 100.0): _reborn(g, t)
		elif t.state == "born": _growing(g, t)
	for c: Dictionary in g.children: if c.has("past"): c.past.wake = minf(30, c.past.wake + 1)
	for d: Dictionary in g.disciples:
		if d.has("past") and d.past.step < 4 and Rng.chance(g, 0.07) and not (Bygone.on(g) and Myself.is_me(d)):
			Sim.say(g, "%s stopped halfway down the stairs, and remembered a whole winter." % d.name, "good", d.id)
			stir(g, d, 22)
	_dream(g)

## Once an hour, for everyone at home.
static func turns(g: Dictionary, d: Dictionary) -> void:
	if not d.has("past"): return
	if d.past.step < 4: stir(g, d, 0.2 * Bygone.stirs(g, d) * (2.0 if Fabao.of(d) and str(Fabao.of(d).fab.get("was", -1)) == str(d.past.id) else 1.0))
	elif d.past.get("due", false) and find(g, d.past.id).is_empty(): d.past.due = false
	elif d.past.get("due", false) and not Saga._busy(g):
		g.event = {"id": "soul", "tale": "remember", "who": d.id, "t": d.past.id}

# --- born again ---

## The chance in percent, each day, that someone is born again.
static func chance(g: Dictionary, t: Dictionary) -> int:
	if t.state != "rest" or t.person.is_empty() or g.time - t.at < (1 if t.get("free", false) else WAIT) * Data.DAY: return 0
	if g.tablets.filter(func(o: Dictionary) -> bool: return o.state == "born").size() >= 2: return 0
	return clampi(roundi(3 + t.peace * 0.12 + Person.realm(t.person)), 2, 22)

## Where a child can be born: villages and the other peaks.
static func places(g: Dictionary) -> Array:
	return g.region.sites.filter(func(s: Dictionary) -> bool: return s.kind == "village" or s.kind == "seat" and s.sect != Demonic.SECT)

static func _reborn(g: Dictionary, t: Dictionary) -> void:
	# Some come back to the same mountain.
	if g.children.size() < 3 and Rng.chance(g, 0.3):
		for a: Dictionary in Person.folk(g):
			var b := Person.find(g, a.partner)
			if b.is_empty() or b.id < a.id or Lives.age(g, a) > 60 or g.children.any(func(c: Dictionary) -> bool: return a.id in c.parents): continue
			Lives._child(g, a, b)
			if not g.children[-1].has("past"): settle(g, t, g.children[-1])
			return
	var all := places(g)
	var near: Array = all.filter(func(s: Dictionary) -> bool: return s.kind == "village")
	var s: Dictionary = Rng.pick(g, near if near and Rng.chance(g, 0.65) else all)
	var c := Person.create(g, Vector2(World.center(g)))
	_carry(g, t, c)
	c.erase("made")
	t.state = "born"
	t.life = {"site": s.id, "sect": s.sect, "since": g.time, "next": g.time + Rng.i(g, 1, 2) * Data.DAY, "signs": [], "tried": [], "child": c, "promise": false}

## What comes along with a soul: some of the roots, some of the gifts, and nothing else yet.
static func _carry(_g: Dictionary, t: Dictionary, c: Dictionary) -> void:
	var p: Dictionary = t.person
	for e: String in Data.ELS: c.roots[e] = clampi(maxi(c.roots[e], roundi(p.roots[e] * 0.8)) + 4, 5, 99)
	for k: String in Stats.SKILLS: c.flair[k] = maxi(c.flair[k], p.get("flair", {}).get(k, 0))
	for k: String in Stats.SIX: c.six[k] = maxi(c.six[k], roundi((c.six[k] + p.six[k]) / 2.0))
	c.past = {"id": t.id, "name": t.name, "stage": p.stage, "wake": 0.0, "step": 0, "raised": true}

## A baby of our own turns out to be someone we knew.
static func enter(g: Dictionary, c: Dictionary) -> void:
	if not g.has("tablets"): return
	var pool: Array = g.tablets.filter(func(t: Dictionary) -> bool: return chance(g, t) > 0)
	if pool.is_empty() or not Rng.chance(g, 0.5): return
	settle(g, Rng.pick(g, pool), c)

static func settle(g: Dictionary, t: Dictionary, c: Dictionary) -> void:
	_carry(g, t, c)
	t.state = "home"
	t.life = {"who": c.id}
	g.reborn += 1
	Sim.say(g, "%s was born with a mark where %s had a scar, and stopped crying when carried past the hall. Nobody says it aloud yet." % [c.name, t.name], "good")

static func age(g: Dictionary, t: Dictionary) -> int:
	return int((g.time - t.life.since) / float(Data.DAY))

## The places a reborn child may be, as far as the signs go.
static func left(g: Dictionary, t: Dictionary) -> Array:
	return places(g).filter(func(s: Dictionary) -> bool: return not s.id in t.life.tried and t.life.signs.all(func(x: Dictionary) -> bool: return s.id in x.ids))

## Everyone we could be looking for: born somewhere, and heard of.
static func sought(g: Dictionary) -> Array:
	return g.tablets.filter(func(t: Dictionary) -> bool: return t.state == "born" and not t.life.signs.is_empty())

static func _growing(g: Dictionary, t: Dictionary) -> void:
	if age(g, t) >= GROWN:
		_grown(g, t)
		return
	if g.time < t.life.next or left(g, t).size() < 2 and t.life.signs: return
	t.life.next = g.time + Rng.i(g, 2, 3) * Data.DAY
	sign_of(g, t)

## One more sign. The right place is always among those it names.
static func sign_of(g: Dictionary, t: Dictionary) -> void:
	var it := Husk.treasure(g, t.id)
	var o := _friend(g, t)
	var kinds := ["mark", "words"]
	if o: kinds.append_array(["dream", "dream"])
	if it: kinds.append_array(["thing", "thing", "thing"])
	var last: String = t.life.signs[-1].kind if t.life.signs else ""
	var kind: String = Rng.pick(g, kinds.filter(func(k: String) -> bool: return k != last))
	var others := left(g, t).filter(func(s: Dictionary) -> bool: return s.id != t.life.site)
	var names := [Region.site(g, t.life.site)]
	# About half of what was still open stays open. The rest of the sentence is filled with doors we have ruled out already.
	var keep := mini(1 if kind == "thing" else 2, others.size() / 2)
	var stale: Array = places(g).filter(func(s: Dictionary) -> bool: return not others.has(s) and s.id != t.life.site and not s.id in t.life.tried)
	for part: Array in [[others, 1 + keep], [stale, 2 if kind == "thing" else 3]]:
		while part[0] and names.size() < part[1]:
			var s: Dictionary = Rng.pick(g, part[0])
			part[0].erase(s)
			names.append(s)
	names.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.id < b.id)
	for s: Dictionary in names: s.known = true
	var list := " or ".join(names.map(func(s: Dictionary) -> String: return s.name))
	var text := ""
	match kind:
		"mark": text = "A pedlar speaks of a child with a birthmark exactly where %s had a scar. He was not sober. It was in %s." % [t.name, list]
		"words": text = "A small child refuses its own name, and answers only to %s. The letter could be from %s." % [t.name, list]
		"dream": text = "%s dreamed of %s, very small, laughing at a goose. By the light it was %s." % [o.name, t.name, list]
		"thing": text = "%s woke in the night and turned on its peg. It is pointing at %s, and will not say more." % [it.name, list]
	t.life.signs.append({"t": g.time, "kind": kind, "text": text, "ids": names.map(func(s: Dictionary) -> int: return s.id)})
	Sim.say(g, text, "good")

## A party we sent to look has asked at every door.
static func arrive(g: Dictionary, trip: Dictionary, s: Dictionary) -> void:
	for t: Dictionary in g.tablets:
		if t.state != "born": continue
		if t.life.site != s.id:
			if not s.id in t.life.tried: t.life.tried.append(s.id)
			continue
		if t.life.signs.is_empty(): sign_of(g, t)
		g.event = {"id": "soul", "tale": "robe" if s.kind == "seat" else "found", "t": t.id, "trip": trip.id, "who": trip.party[0].id, "face": t.life.child}
		return
	trip.well = false
	Sim.say(g, "%s asked at every door in %s. No child there has ever heard of us." % [Region.names(trip.party), s.name], "info")

## Their eighteenth year, and nobody came.
static func _grown(g: Dictionary, t: Dictionary) -> void:
	var c: Dictionary = t.life.child
	var s := Region.site(g, t.life.site)
	if s.kind == "village" and (t.life.promise or Rng.chance(g, 0.35 + t.peace * 0.005)):
		if Saga._busy(g): return
		g.event = {"id": "soul", "tale": "gate", "t": t.id, "face": c}
		return
	t.state = "lost"
	if s.kind == "seat":
		g.sects[s.sect].power += 5
		Sim.say(g, "A young disciple of the %s bows exactly the way %s used to. They looked at our banner for a long time, and went on." % [Sects.ALL[s.sect].name, t.name], "bad")
	else: Sim.say(g, "The signs of %s have stopped. Somewhere a grown person has a trade, a dog, and one dream they cannot explain." % t.name, "info")

## Takes the child home. Grown ones put on a robe at once.
static func fetch(g: Dictionary, t: Dictionary) -> void:
	var c: Dictionary = t.life.child
	c.pos = Vector2(World.center(g))
	c.parents = []
	c.purse = 0.0
	c.loyal = 72.0 if not t.life.promise else 82.0
	c.mem = []
	g.reborn += 1
	if age(g, t) >= GROWN:
		c.past.raised = false
		c.born = g.time - GROWN * Data.YEAR
		c.heard = g.time
		c.roamed = g.time
		c.hp = Person.max_hp(c)
		Mind.remember(g, c, "home", "I had never seen this gate, and knew where it sticks", 8)
		g.disciples.append(c)
		Arts.tally(g, c)
	else:
		c.since = t.life.since
		g.children.append(c)
	t.state = "home"
	t.life = {"who": c.id}
	Sim.say(g, "%s has come home as %s. They found the kitchen without being shown." % [t.name, c.name], "good", c.id)

# --- remembering ---

static func stir(g: Dictionary, d: Dictionary, by: float) -> void:
	d.past.wake = minf(100, d.past.wake + by)
	while d.past.step < 4 and d.past.wake >= (d.past.step + 1) * 25:
		d.past.step += 1
		_recall(g, d, d.past.step)

static func _skills(d: Dictionary, p: Dictionary, share: float) -> void:
	for k: String in d.skills: d.skills[k] = maxf(d.skills[k], p.skills.get(k, 0.0) * share)

static func _recall(g: Dictionary, d: Dictionary, step: int) -> void:
	var t := find(g, d.past.id)
	var p: Dictionary = t.get("person", {})
	if p.is_empty(): return
	match step:
		1:
			_skills(d, p, 0.4)
			Mind.remember(g, d, "past", "My hands know things nobody taught them", 6)
			Sim.say(g, "%s tied a knot this morning that only %s ever tied." % [d.name, t.name], "good", d.id)
		2:
			for o: Dictionary in Person.everyone(g):
				var v: float = p.bonds.get(o.id, p.bonds.get(o.get("past", {}).get("id", -1), 0.0))
				if Myself.is_me(o) and p.has("dear"): v = maxf(v, p.dear)
				if o.id == d.id or absf(v) < 25: continue
				Person.change_bond(g, d, o, v * 0.55)
				if v > 0:
					Mind.remember(g, d, "past", "I knew %s before I was born" % Lives.short(o), 8, o.id)
					Mind.remember(g, o, "past", "%s looks at me with %s's eyes" % [Lives.short(d), t.name.get_slice(" ", 1)], 9, d.id)
				else: Mind.remember(g, d, "past", "%s and I have quarrelled before, in another coat" % Lives.short(o), -6, o.id)
			var it := Husk.treasure(g, d.past.id)
			if it and g.vault.has(it):
				g.vault.erase(it)
				Items.receive(g, d, it)
			if it and Items.all_of(d).has(it):
				it.fab.natal = d.id
				it.fab.was = d.past.id
				Sim.say(g, "%s crossed the room by itself, and lay down in %s's hand." % [it.name, d.name], "good", d.id)
			else: Sim.say(g, "%s called people by name today who had never been introduced." % d.name, "good", d.id)
			Arts.tally(g, d)
		3:
			_skills(d, p, 0.75)
			d.insight = minf(100, d.insight + 20)
			if not d.law and d.stage >= 1 and p.law and Laws.known(g, p.law): Cultivation.choose_law(g, d, p.law)
			Mind.remember(g, d, "past", "I remember how it ended. It did not hurt for long", 5)
			Sim.say(g, "%s went through the old forms before dawn, all of them, without a mistake." % d.name, "good", d.id)
		4: d.past.due = true

## Percent added to Qi while they climb a road they have climbed before.
static func qi(d: Dictionary) -> int:
	if not d.has("past") or d.past.step < 1 or d.stage >= maxi(d.past.stage, 1): return 0
	return 10 * d.past.step

## Whether an old life forbids what a new one might want: family is family, and whoever watched them grow up is family too.
static func bars(g: Dictionary, a: Dictionary, b: Dictionary) -> bool:
	for x: Array in [[a, b], [b, a]]:
		if not x[0].has("past"): continue
		if x[0].past.raised and x[1].born < x[0].born - 2 * Data.YEAR: return true
		if x[0].past.id in x[1].parents or x[1].id in find(g, x[0].past.id).get("person", {}).get("parents", []): return true
	return false

# --- dreams ---

static func _dream(g: Dictionary) -> void:
	if hall(g).is_empty() or g.time < g.next_dream or Saga._busy(g): return
	var pool: Array = here(g).filter(func(t: Dictionary) -> bool: return t.peace >= 45)
	if pool.is_empty() or not Rng.chance(g, 0.35): return
	g.next_dream = g.time + Rng.i(g, 5, 8) * Data.DAY
	var t: Dictionary = Rng.pick(g, pool)
	var d := _friend(g, t)
	if d.is_empty(): d = Person.someone(g)
	var kinds := ["insight"]
	var thief := Husk.culprit(g)
	if not thief: thief = Demonic.culprit(g)
	if thief and g.disciples.has(thief) and thief.id != d.id and Person.folk(g).size() >= 4: kinds = ["thief"]
	elif not sought(g).is_empty(): kinds.append("child")
	if Laws.lost(g): kinds.append("page")
	if g.region.sites.any(func(s: Dictionary) -> bool: return not s.known): kinds.append("road")
	g.event = {"id": "soul", "tale": "dream", "t": t.id, "who": d.id, "kind": Rng.pick(g, kinds), "face": t.face}

static func _tell(g: Dictionary, t: Dictionary, d: Dictionary, kind: String) -> void:
	match kind:
		"thief":
			var dark := Husk.culprit(g).is_empty()
			var x := Demonic.culprit(g) if dark else Husk.culprit(g)
			var rest: Array = Person.folk(g).filter(func(o: Dictionary) -> bool: return x and o.id != x.id and o.id != d.id)
			if x.is_empty() or rest.is_empty(): return
			var two := [x, Rng.pick(g, rest)]
			two.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.id < b.id)
			var clue := {"t": g.time, "kind": "dream", "text": "%s came in a dream, and pointed at two doors: %s." % [t.name, Region.names(two)], "ids": [two[0].id, two[1].id]}
			(g.dark if dark else g.husk).clues.append(clue)
			Sim.say(g, clue.text, "bad")
		"child":
			var them := sought(g)
			if them: sign_of(g, them[0])
		"page":
			Laws.page(g, 1)
			Sim.say(g, "It was behind the third shelf, exactly where %s said: a torn page of a lost law." % t.name, "good")
		"road":
			Region.reveal(g, 1)
			Sim.say(g, "%s drew the way %s had walked in the dream. There is a place there we did not know." % [d.name, t.name], "good", d.id)
		_:
			d.insight = minf(100, d.insight + 18)
			Sim.say(g, "%s woke up understanding something %s had said years ago. Insight +18." % [d.name, t.name], "good", d.id)

# --- what the master sees and chooses ---

static func _pct(g: Dictionary, what: String) -> int:
	var t := find(g, g.event.t)
	match what:
		"thing": return clampi(roundi(38 + t.peace * 0.35 + (18 if Husk.treasure(g, t.id) else 0)), 15, 92)
		"ask": return clampi(roundi(25 + g.sects[t.life.sect].rel * 0.7 + (25 if g.sects[t.life.sect].ally else 0)), 6, 90)
	return 50

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	if e.tale in Husk.TALES: return Husk.view(g)
	if e.tale in Spirits.TALES: return Spirits.view(g)
	var t := find(g, e.get("t", -1))
	var d := Person.any(g, e.get("who", -1))
	if t.is_empty() or e.tale in ["found", "robe", "gate"] and t.state != "born" or e.tale in ["dream", "remember"] and d.is_empty(): return {"title": "Nobody is there", "text": "Only a cold cup, and the door moving a little.", "options": [["Continue", "", true]]}
	var n: String = t.name
	match e.tale:
		"found":
			var c: Dictionary = t.life.child
			return {"title": "A child who knows the way", "text": "%s found a child of %d in %s who does not run from strangers. It is called %s. It took %s by the sleeve and asked whether the third step is still loose." % [Lives.short(d), age(g, t), Region.site(g, t.life.site).name, c.name, Lives.short(d)],
				"options": [["Bring them home", "Lose 4 spirit stones to the family. %s grows up with us" % Lives.short(c), g.stock.spirit >= 4], ["Let them have a childhood", "Virtue +4. They will come to the gate when they are grown", true],
					["Show them something of %s's" % n.get_slice(" ", 1), "%d%%: they remember, and nobody could keep them there. Otherwise: they are frightened, and the family shuts the door" % _pct(g, "thing"), true]]}
		"robe":
			var c: Dictionary = t.life.child
			var s: String = Sects.ALL[t.life.sect].name
			return {"title": "In another house's robe", "text": "A child of %d sweeps the courtyard of the %s, badly, humming a tune %s used to hum. They call it %s here, and are quite proud of it." % [age(g, t), s, n, c.name],
				"options": [["Ask the %s to let them go" % s, "%d%%: %s comes home, relations -3. Otherwise: relations -6, and they watch the child" % [_pct(g, "ask"), Lives.short(c)], true], ["Pay for their upbringing", "Lose 15 spirit stones. %s comes home, relations +2" % Lives.short(c), g.stock.spirit >= 15], ["Leave them where they are happy", "Virtue +3. They will belong to the %s" % s, true]]}
		"gate":
			return {"title": "They do not know why they came", "text": "%s has walked since the thaw, past four other sects. They put a hand on the gate exactly where the wood is worn, and then looked at the hand." % t.life.child.name,
				"options": [["Open the gate", "%s joins the sect, and may remember being %s" % [Lives.short(t.life.child), n], true], ["Send them back to their own life", "Virtue +6. It is over", true]]}
		"dream":
			var says: String = {"thief": "Someone in this house is not who they say. Let me show you two doors.", "child": "The one you are looking for asked me the way. Listen.", "page": "Has nobody ever moved the third shelf?", "road": "There is a road I never told anyone about.", "insight": "You were nearly right, that evening. Shall I tell you the rest?"}[e.kind]
			return {"title": "Someone sat on the edge of the bed", "text": "%s dreamed of %s, who looked well, and complained about the tea. “%s”" % [d.name, n, says],
				"options": [["Listen", {"thief": "One more sign, with only two names in it", "child": "One more sign of the one we are looking for", "page": "Gain a torn page of a lost law", "road": "Learn of a new place", "insight": "%s's insight +18" % Lives.short(d)}[e.kind], true], ["Ask how they are", "%s's peace +25, everyone's mood +4" % n.get_slice(" ", 1), true]]}
		"remember":
			return {"title": "All of it, at once", "text": "%s set down the bucket in the middle of the yard and wept, and then laughed. “%s,” they said. “That was my name. Whose turn is it to sweep the steps? It was mine.”" % [d.name, n],
				"options": [["Welcome back, %s" % n.get_slice(" ", 1), "They take their old name again. Old friends' mood +12, loyalty +12", true], ["You are %s now" % Lives.short(d), "They keep both lives. Insight +25, and their inner demon falls silent", true]]}
	return {"title": "", "text": "", "options": [["Continue", "", true]]}

static func choose(g: Dictionary, i: int) -> void:
	var v := view(g)
	if i < 0 or i >= v.options.size() or not v.options[i][2]: return
	var e: Dictionary = g.event
	if e.tale in Husk.TALES:
		Husk.choose(g, i)
		return
	if e.tale in Spirits.TALES:
		Spirits.choose(g, i)
		return
	var t := find(g, e.get("t", -1))
	var d := Person.any(g, e.get("who", -1))
	var ok := false
	if v.options.size() > 1 and e.tale == "found" and i == 2: ok = Rng.chance(g, _pct(g, "thing") / 100.0)
	if v.options.size() > 1 and e.tale == "robe" and i == 0: ok = Rng.chance(g, _pct(g, "ask") / 100.0)
	g.event = {}
	if v.options.size() < 2: return
	match e.tale:
		"found":
			if i == 0:
				g.stock.spirit -= 4
				fetch(g, t)
			elif i == 1:
				t.life.promise = true
				g.virtue = minf(100, g.virtue + 4)
				Sim.say(g, "%s left a wooden sword, and a map with one place marked on it." % d.name, "good", d.id)
			elif ok:
				t.life.child.past.wake = 28.0
				fetch(g, t)
			else:
				t.life.promise = false
				t.life.tried.append(t.life.site)
				Sim.say(g, "The child screamed and would not stop. The family has shut the door, and they will not open it again.", "bad")
		"robe":
			if i == 0 and ok:
				Sects.change(g, t.life.sect, -3, "We asked for one of their children")
				fetch(g, t)
			elif i == 0: Sects.change(g, t.life.sect, -6, "We asked for one of their children")
			elif i == 1:
				g.stock.spirit -= 15
				Sects.change(g, t.life.sect, 2, "We paid for a child's upbringing")
				fetch(g, t)
			else:
				g.virtue = minf(100, g.virtue + 3)
				t.state = "lost"
				g.sects[t.life.sect].power += 5
		"gate":
			if i == 0: fetch(g, t)
			else:
				g.virtue = minf(100, g.virtue + 6)
				t.state = "lost"
				Sim.say(g, "%s went down the steps again, and looked back twice." % t.life.child.name, "info")
		"dream":
			if i == 0: _tell(g, t, d, e.kind)
			else:
				t.peace = minf(100, t.peace + 25)
				for o: Dictionary in g.disciples: Person.feel(g, o, "Someone asked after us", 4, 3)
		"remember": _whole(g, d, t, i == 0)

static func _whole(g: Dictionary, d: Dictionary, t: Dictionary, back: bool) -> void:
	d.past.due = false
	_skills(d, t.person, 1.0)
	for k: String in t.person.traits:
		if not d.traits.has(k) and k in Data.TRAITS.keys().slice(0, Data.BORN):
			d.traits.append(k)
			break
	d.traits.append("twicelived")
	if back:
		var was: String = d.name
		d.name = t.name
		if Myself.is_me(d): g.me.name = d.name
		g.fallen.erase(t.name)
		Lives.loyalty(g, d, 12, "They gave me my name back")
		for o: Dictionary in Person.everyone(g): if o.id != d.id and d.bonds.get(o.id, 0.0) >= 25: Person.feel(g, o, "%s came back to us" % Lives.short(d), 12, 6)
		Sim.say(g, "%s has taken back the name %s, and carried the tablet out of the hall under one arm." % [was, d.name], "good", d.id)
	else:
		d.insight = minf(100, d.insight + 25)
		d.demon = 0.0
		Sim.say(g, "%s bowed to a tablet with their own old name on it, and left it standing." % d.name, "good", d.id)
	Arts.tally(g, d)
	g.whole += 1
	t.state = "whole"
	t.person = {}
	g.fx.append({"kind": "rise", "pos": d.pos, "who": d.id, "el": Data.LAWS[d.law].el if d.law else "water", "big": true})
	if back: g.tablets.erase(t)
