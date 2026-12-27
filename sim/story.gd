class_name Story
## The long scroll 长卷: one enemy drawn by chance, five chapters whose scenes are drawn from a pool, a fate card after each,
## and five ways for it to end. The words are in sim/scroll.gd, the cards in sim/fate.gd, what is carried over in sim/cycle.gd.
##
## The enemy has four marks out of eight. Clues are marks we are sure of; hearsay is right seven times in ten. Whoever
## names them early has the better of them. Without a story (`g.story.on` false) nothing here ever happens.

const GATES := [0, 4, 7, 10, 13, 16]  ## the goal at which a chapter may open
const SLOW := 26  ## days after which the next chapter opens all the same
const BEATS := [0, 3, 3, 3, 4, 1]  ## how many scenes a chapter has
const TRUE := 0.7  ## how often hearsay is right
const NEED := 5  ## how well we have to understand them, or how whole the seal has to be, before it can be tried
const KEEP := 0.7  ## how often a kindness comes back as one
const EVERY := [4.5, 7.5]  ## days between two things they do behind our backs
const HAND := 0.45  ## how often a named enemy is caught at it

static func fresh(g: Dictionary) -> void:
	if not g.has("story"): g.story = {"on": false}

static func on(g: Dictionary) -> bool: return g.has("story") and g.story.on

## The enemy is still out there.
static func open(g: Dictionary) -> bool: return on(g) and g.story.ending == ""

## Begins the scroll. `open_` names the endings seen in earlier games, `last` is who led the sect then.
static func begin(g: Dictionary, start := "plain", open_ := [], last := {}, foe := "") -> void:
	var pool: Array = Scroll.FOES.keys().filter(func(k: String) -> bool: return not Scroll.FOES[k].lock or open_.has("fight") and not last.is_empty())
	# Not the one we have only just had.
	if pool.size() > 1 and last: pool.erase(last.get("foe", ""))
	if foe == "": foe = Rng.pick(g, pool)
	var echo: bool = foe == "echo" and last.get("master", "") != ""
	g.story = {"on": true, "start": start, "open": open_.duplicate(), "foe": foe, "name": last.master if echo else Rng.pick(g, Scroll.FOES[foe].names), "look": last.look if echo else Rng.i(g, 0, 9999),
		"chapter": 0, "since": g.time, "beats": 0, "next": g.time + 2 * Data.DAY, "seen": [], "flags": {}, "clues": [], "known": false, "late": false, "tried": [], "again": 0,
		"foe_might": 10.0, "heart": 0, "seal": 0, "fates": [], "passed": [], "redraw": true, "spared": 0, "due": "", "watch": "people", "acts": [], "act_next": g.time + int(6.5 * Data.DAY), "sap": 0,
		"march": {}, "learnt": {"form": "", "el": ""}, "beaten": 0, "ending": "", "told": false, "after": 1.0}
	var s: Dictionary = g.story
	match start:
		"ashes":
			var d: Dictionary = Person.folk(g)[0]
			Admission.season(d, 2)
			d.insight = 40.0
			Person.scar(g, d, "limp")
			for r: Array in [["wood", 30], ["stone", 25], ["rice", 14], ["herbs", 4]]: g.stock[r[0]] += r[1]
			Mind.remember(g, d, "home", "I have climbed these steps before", 4)
		"pupil":
			var d := Admission.applicant(g)
			Admission.season(d, 2)
			Admission.join(g, d)
			d.loyal = 85.0
		"above":
			g.stock.spirit += 10
			Laws.page(g, 2)
			s.due = "fate"
			s.next = g.time + Data.HOUR
		"five": s.foe_might += 20

# --- the one behind it ---

static func foe(g: Dictionary) -> Dictionary: return Scroll.FOES[g.story.foe]

## What to call them: nobody knows, until we do.
static func called(g: Dictionary) -> String: return g.story.name if g.story.known else "The unseen hand"

## Someone to draw a portrait of.
static func face(g: Dictionary) -> Dictionary:
	return {"look": g.story.look, "law": "", "stage": 8, "mood": 40, "scars": [], "focus": "balanced", "name": g.story.name, "foe": g.story.foe}

## Everybody it might be, in this game.
static func suspects(g: Dictionary) -> Array:
	return Scroll.FOES.keys().filter(func(k: String) -> bool: return not Scroll.FOES[k].lock or k == g.story.foe or g.story.open.has("fight"))

static func sure(g: Dictionary) -> Array:
	return g.story.clues.filter(func(c: Dictionary) -> bool: return c.sure).map(func(c: Dictionary) -> String: return c.mark)

## Ruled out by something we are sure of, or by having been accused already.
static func cleared(g: Dictionary, k: String) -> bool:
	return g.story.tried.has(k) or sure(g).any(func(m: String) -> bool: return not m in Scroll.FOES[k].marks)

static func left(g: Dictionary) -> Array: return suspects(g).filter(func(k: String) -> bool: return not cleared(g, k))

static func _clue(g: Dictionary) -> void:
	var s: Dictionary = g.story
	var known := sure(g)
	var free: Array = foe(g).marks.filter(func(m: String) -> bool: return not known.has(m))
	if free.is_empty() or s.known:
		# There is nothing left to learn about who; what we find weakens them instead.
		_grow(g, -2)
		return
	var m: String = Rng.pick(g, free)
	s.clues = s.clues.filter(func(c: Dictionary) -> bool: return c.mark != m)
	s.clues.append({"mark": m, "sure": true, "at": g.time, "alt": Rng.chance(g, 0.5)})
	Sim.say(g, "A clue: %s. %s" % [Scroll.MARKS[m].name.to_lower(), clue_text(s.clues[-1])], "good")

static func _hear(g: Dictionary) -> void:
	var s: Dictionary = g.story
	var had: Array = s.clues.map(func(c: Dictionary) -> String: return c.mark)
	var yes: Array = foe(g).marks.filter(func(m: String) -> bool: return not had.has(m))
	var no: Array = Scroll.MARKS.keys().filter(func(m: String) -> bool: return not had.has(m) and not m in foe(g).marks)
	if s.known or yes.is_empty() and no.is_empty(): return
	var from: Array = yes if yes and (no.is_empty() or Rng.chance(g, TRUE)) else no
	s.clues.append({"mark": Rng.pick(g, from), "sure": false, "at": g.time, "alt": Rng.chance(g, 0.5)})
	Sim.say(g, "Hearsay: %s. It may even be true." % Scroll.MARKS[s.clues[-1].mark].name.to_lower(), "info")

static func clue_text(c: Dictionary) -> String: return Scroll.MARKS[c.mark]["alt" if c.alt else "clue"]

static func name_problem(g: Dictionary) -> String:
	if not open(g) or g.story.known: return "We know who it is"
	if g.story.chapter < 1: return "Nothing has happened yet"
	if g.story.clues.size() < 2: return "Two clues, at least, before we accuse anybody"
	if g.time < g.story.again: return "Nobody will listen to another name for %d days" % ceili((g.story.again - g.time) / float(Data.DAY))
	return ""

## What we gain by naming them now: less with every chapter.
static func edge(g: Dictionary) -> int: return maxi(4, 24 - 5 * g.story.chapter)

static func accuse(g: Dictionary, k: String) -> bool:
	if name_problem(g) or not Scroll.FOES.has(k) or g.story.tried.has(k): return false
	var s: Dictionary = g.story
	if k == s.foe:
		_grow(g, -edge(g))
		s.heart += 1
		s.seal += 1
		unmask(g, false)
		g.fame += 5
		for d: Dictionary in Person.everyone(g): Lives.loyalty(g, d, 4, "The master saw through it")
		return true
	s.tried.append(k)
	s.again = g.time + 4 * Data.DAY
	_grow(g, 7)
	g.fame = maxi(0, g.fame - 4)
	Sim.say(g, "We named %s before everyone, and it was not so. Somewhere, somebody is laughing." % Scroll.FOES[k].name, "bad")
	return false

static func unmask(g: Dictionary, late: bool) -> void:
	var s: Dictionary = g.story
	if s.known: return
	s.known = true
	s.late = late
	Sim.say(g, "Now we know whose hand it is: %s, %s." % [s.name, foe(g).name], "bad" if late else "good")
	if not late and g.event.is_empty(): g.event = {"id": "story", "beat": "told", "title": "%s, %s" % [s.name, foe(g).name], "text": "“%s”" % foe(g).reveal, "well": true}

## They grow with us: whatever is done to them, a later chapter finds them no weaker than this.
static func least(g: Dictionary) -> float: return 6.0 + 6.0 * g.story.chapter

static func _grow(g: Dictionary, by: float) -> void:
	var now_: float = g.story.foe_might
	g.story.foe_might = minf(100, now_ + by) if by > 0 else maxf(minf(now_, least(g)), now_ + by)

# --- behind our backs ---

static func usual_stage(g: Dictionary) -> int:
	var all: Array = Person.everyone(g).map(func(d: Dictionary) -> int: return d.stage)
	all.sort()
	return all[all.size() / 2] if all else 0

static func watch(g: Dictionary, k: String) -> void: if Scroll.WATCH.has(k): g.story.watch = k

## Where we expect them next, from what they have done so far: {what: percent}.
static func hunch(g: Dictionary) -> Dictionary:
	var out := {}
	var total := 0.0
	var w := _weights(g, g.story.known)
	for k: String in w:
		out[Scroll.ACTS[k].at] = out.get(Scroll.ACTS[k].at, 0.0) + w[k]
		total += w[k]
	for k: String in out: out[k] = roundi(out[k] / total * 100)
	return out

## Everyone has their habits. `told` is whether we may use what we know of theirs.
static func _weights(g: Dictionary, told: bool) -> Dictionary:
	var out := {}
	for k: String in Scroll.ACTS:
		out[k] = 1.0
		if told: out[k] += 5.0 if k in foe(g).acts else 0.0
		else: for a: Dictionary in g.story.acts: if a.kind == k: out[k] += 1.5
	return out

static func _act(g: Dictionary) -> void:
	var s: Dictionary = g.story
	s.act_next = g.time + int(Rng.between(g, EVERY[0], EVERY[1]) * Data.DAY * [1.3, 1.0, 0.8][g.hard] * (2.0 if Fate.has(g, "veil") else 1.0))
	var w := _weights(g, true)
	var k: String = w.keys()[Rng.weighted(g, w.values())]
	var a: Dictionary = Scroll.ACTS[k]
	var who := _soft(g) if k == "turn" else {}
	var pal := _pal(g) if k == "bribe" else ""
	if k == "turn" and not who or k == "bribe" and not pal: return
	var held_: bool = s.watch == a.at
	var foiled: bool = held_ or s.known and Rng.chance(g, HAND) or Rng.chance(g, Fate.sum(g, "foil") / 100.0)
	var name: String = Lives.short(who) if who else (Sects.ALL[pal].name if pal else "")
	var line: String = a.caught if foiled else a.done
	if line.contains("%s"): line = line % ([name, name] if line.count("%s") == 2 else name)
	line = line.replace("%%", "%")
	s.acts.push_front({"kind": k, "at": g.time, "foiled": foiled, "text": line})
	s.acts = s.acts.slice(0, 8)
	Sim.say(g, line, "good" if foiled else "bad", who.id if who else -1)
	if foiled:
		_grow(g, -3)
		if held_: _clue(g)
		return
	_grow(g, 3)
	match k:
		"steal":
			g.stock.spirit -= mini(int(g.stock.spirit), 4 + 2 * s.chapter)
			if g.charts.scraps > 0 and Rng.chance(g, 0.5): g.charts.scraps -= 1
		"poison": for r: String in ["rice", "meals", "herbs"]: g.stock[r] = int(g.stock[r] * 0.67)
		"turn":
			Lives.loyalty(g, who, -14, "Someone made a better offer")
			if who.loyal < 12 and Person.folk(g).size() > 4 and who.id != g.me.heir and not who.get("spouse", false) and who.partner < 0: Lives.betray(g, who, Rng.pick(g, g.sects.keys()))
		"dream": for d: Dictionary in g.disciples: d.demon = minf(90, d.demon + 9)
		"rumour":
			g.fame = maxi(0, g.fame - 5)
			for d: Dictionary in g.disciples: Person.feel(g, d, "They are laughing at us in the markets", -5, 3)
		"bribe": Sects.change(g, pal, -10, "Somebody spoke against us")
		"sap": s.sap = g.time + 3 * Data.DAY
	if Rng.chance(g, 0.55): _clue(g)
	else: _hear(g)

## Whoever is easiest to talk to.
static func _soft(g: Dictionary) -> Dictionary:
	return Person.folk(g).reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if a.loyal <= b.loyal else b) if Person.folk(g) else {}

static func _pal(g: Dictionary) -> String:
	var best := ""
	for k: String in g.sects: if best == "" or g.sects[k].rel > g.sects[best].rel: best = k
	return best if best and g.sects[best].rel > -20 else ""

static func sapped(g: Dictionary) -> bool: return open(g) and g.story.sap > g.time

# --- the chapters ---

static func _busy(g: Dictionary) -> bool:
	return not (g.event.is_empty() and g.enemies.is_empty() and g.trib.is_empty() and g.bout.is_empty()) or g.disciples.is_empty() or War.on(g) or Roam.on(g) or g.raid_warned and g.next_raid - g.time < Data.DAY / 2 or Events.breath(g)

static func hourly(g: Dictionary) -> void:
	if not on(g): return
	for d: Dictionary in g.disciples: Fate.demon(g, d)
	var s: Dictionary = g.story
	if s.ending or _busy(g): return
	if s.march:
		# Something else came over the pass instead of them. They are still on their way.
		if s.march.led and not g.raiding: after(g, s.march.fell)  # it ended some other way
		elif not s.march.led and g.time > s.march.at + 6 * Data.HOUR: _set_out(g, 1.2)
		return
	if s.due and g.time >= s.next: return _due(g)
	if g.time < s.next: return
	if s.chapter == 0 or s.beats >= BEATS[s.chapter] and s.get("closed", false):
		if s.chapter < 5 and (g.goal >= GATES[s.chapter + 1] or s.chapter in [1, 2, 3] and g.time - s.since > SLOW * Data.DAY or s.chapter == 4 and g.won): _open(g)
		return
	if s.beats < BEATS[s.chapter]: _scene(g)
	elif s.chapter in [2, 4] and not s.get("fought", false):
		s.fought = true
		_march(g, false)
	elif s.chapter < 5:
		s.closed = true
		s.due = "fate"
		_due(g)
	else: g.event = {"id": "story", "beat": "last"}

static func daily(g: Dictionary) -> void:
	if not on(g): return
	Fate.daily(g)
	if not open(g) or g.story.chapter < 1: return
	_grow(g, [0.6, 0.9, 1.15][g.hard])
	if g.time >= g.story.act_next and not War.on(g) and not Roam.on(g) and g.enemies.is_empty() and g.disciples: _act(g)

static func _open(g: Dictionary) -> void:
	var s: Dictionary = g.story
	s.chapter += 1
	s.since = g.time
	s.beats = 0
	s.closed = false
	s.fought = false
	if s.chapter == 4: unmask(g, true)
	g.event = {"id": "story", "beat": "open"}

static func _due(g: Dictionary) -> void:
	g.event = {"id": "story", "beat": "fate", "cards": Fate.deal(g)}
	if g.event.cards.is_empty():
		g.event = {}
		g.story.due = ""

static func _wait(g: Dictionary, low := 2.0, high := 3.6) -> void: g.story.next = g.time + int(Rng.between(g, low, high) * Data.DAY)

## What we did, as far as a scene asks after it.
static func _did(g: Dictionary, what: String) -> bool:
	return g.story.flags.has("burnt") or g.story.flags.has("answered") or g.story.flags.has("bargained") if what == "letter" else g.story.flags.has(what)

static func pool(g: Dictionary) -> Array:
	return Scroll.SCENES.keys().filter(func(k: String) -> bool:
		var v: Dictionary = Scroll.SCENES[k]
		return v.ch == g.story.chapter and not g.story.seen.has(k) and (not v.has("need") or _did(g, v.need)))

static func _scene(g: Dictionary) -> void:
	var s: Dictionary = g.story
	s.beats += 1
	if s.chapter == 4 and s.beats == 2:
		g.event = {"id": "story", "beat": "heart"}
		return
	if s.chapter == 5:
		g.event = {"id": "story", "beat": "eve"}
		return
	var free := pool(g)
	# What we once did comes before what merely happens.
	var back: Array = free.filter(func(k: String) -> bool: return Scroll.SCENES[k].has("need"))
	if back and s.beats != 3: free = back
	if free.is_empty(): return
	var id: String = Rng.pick(g, free)
	s.seen.append(id)
	g.event = {"id": "story", "beat": "scene", "scene": id, "who": Rng.pick(g, Person.folk(g)).id, "bad": Scroll.SCENES[id].has("bad") and not Rng.chance(g, KEEP + 0.04 * s.heart)}

static func heading(g: Dictionary) -> String: return "Chapter %s: %s" % [["None", "One", "Two", "Three", "Four", "Five"][g.story.chapter], Scroll.CHAPTERS[g.story.chapter].name]

# --- the event window ---

static func scene(g: Dictionary) -> Dictionary:
	var v: Dictionary = Scroll.SCENES[g.event.scene]
	return v.bad if g.event.get("bad", false) else v

static func _named(g: Dictionary, t: String) -> String:
	if not t.contains("%s"): return t
	var n: String = Lives.short(Person.any(g, g.event.get("who", -1))) if Person.any(g, g.event.get("who", -1)) else "someone"
	return t.replace("%s", n)

static func view(g: Dictionary) -> Dictionary:
	var s: Dictionary = g.story
	var c: Dictionary = Scroll.CHAPTERS[s.chapter] if s.chapter else {}
	match g.event.beat:
		"open":
			var t: String = c.text
			if s.chapter == 4: t += "\n\n“%s”" % foe(g).reveal
			return {"title": heading(g), "text": t, "options": [["Turn the page", "The %s is watching" % ("enemy" if s.known else "unseen hand") if s.chapter > 1 else "The story of this sect begins", true]]}
		"scene":
			var v := scene(g)
			return {"title": v.name, "text": _named(g, v.text), "options": v.options.map(func(o: Dictionary) -> Array: return [_named(g, o.label), effect_text(g, o), can(g, o.do), "We do not have enough"])}
		"heart": return {"title": "Who they were", "text": "%s\n\n%s" % [Scroll.FOES[s.foe].who, foe(g).heart], "options": Scroll.HEART.map(func(o: Dictionary) -> Array: return [o.label, effect_text(g, o), true])}
		"fate":
			var out: Array = g.event.cards.map(func(x: Dictionary) -> Array: return ["%s %s%s" % [Scroll.FATES[x.id].name, Scroll.FATES[x.id].han, " ★" if x.great else ""], Fate.text(x) + (". It has a price" if Scroll.FATES[x.id].price else ""), true])
			out.append(["Shuffle, and draw again", "Once in a game, and these cards will not come back", s.redraw])
			return {"title": "A card of fate 天命", "text": "The chapter closes. The wind lays some cards on the table, face up. One of them is yours, for as long as this sect stands.", "options": out}
		"eve": return {"title": "The night before", "text": "%s has set up camp below the pass, and sent up a card with the hour on it. Everybody knows what this is. How shall we spend the night?" % s.name, "options": [
			["Mend the walls and the seal", "The old seal +1, the great formation filled", true], ["Go down alone, and drink with them", "We understand them better: +1", true], ["Sleep, all of us", "Everyone rested and healed, everyone's mood +6", true]]}
		"last": return {"title": "One mountain", "text": "%s is at the gate. “%s”" % [s.name, foe(g).reveal], "options": ways(g)}
		"told": return {"title": g.event.title, "text": g.event.text, "options": [["Continue", g.event.get("note", "Nothing more happens tonight"), true]]}
	return {"title": "", "text": "", "options": [["Continue", "", true]]}

static func can(g: Dictionary, do: Dictionary) -> bool:
	if do.has("pct"): return true
	return [["stones", "spirit"], ["rice", "rice"], ["wood", "wood"], ["stone", "stone"], ["herbs", "herbs"]].all(func(x: Array) -> bool: return do.get(x[0], 0) >= 0 or g.stock[x[1]] >= -do[x[0]])

static func effect_text(g: Dictionary, o: Dictionary) -> String:
	if not o.do.has("pct"): return _list(g, o.do)
	return "%d%%: %s. Otherwise: %s" % [pct(g, o.do), _raw(g, o.do), _raw(g, o.fail)]


static func pct(g: Dictionary, do: Dictionary) -> int:
	var who := Person.any(g, g.event.get("who", -1))
	return clampi(do.pct + (roundi(Stats.edge(who, "luck") * 1.5) if who else 0), 10, 95)

static func _list(g: Dictionary, do: Dictionary) -> String:
	var t := _raw(g, do)
	return t[0].to_upper() + t.substr(1) if t else "Nothing changes"

static func _raw(g: Dictionary, do: Dictionary) -> String:
	var up := {}
	var down := {}
	for x: Array in [["stones", "spirit"], ["rice", "rice"], ["wood", "wood"], ["stone", "stone"], ["herbs", "herbs"]]:
		if do.get(x[0], 0): (up if do[x[0]] > 0 else down)[x[1]] = absi(do[x[0]])
	var out := []
	if down: out.append("lose " + Sim.cost_text(down))
	if up: out.append("gain " + Sim.cost_text(up))
	if do.has("clue"): out.append("a sure clue" if not g.story.known else "they grow weaker by 2")
	if do.has("hear") and not g.story.known: out.append("some hearsay")
	if do.has("heart"): out.append("we understand them better: +%d" % do.heart)
	if do.has("seal"): out.append("the old seal +%d" % do.seal)
	if do.has("foe"): out.append("they grow %s by %d" % ["stronger" if do.foe > 0 else "weaker", absi(do.foe)])
	if do.has("mood"): out.append("everyone's mood %+d" % do.mood)
	if do.has("loyal"): out.append("everyone's loyalty %+d" % do.loyal)
	if do.has("insight"): out.append("everyone's insight %+d" % do.insight)
	if do.has("demon"): out.append("everyone's inner demon %+d" % do.demon)
	if do.has("fame"): out.append("fame %+d" % do.fame)
	if do.has("chart"): out.append("formation charts")
	if do.has("hurt"): out.append("%s is badly hurt" % _named(g, "%s"))
	if do.has("flag"): out.append("this will be remembered")
	return ", ".join(out)

static func _do(g: Dictionary, do: Dictionary) -> void:
	var s: Dictionary = g.story
	for x: Array in [["rice", "rice"], ["wood", "wood"], ["stone", "stone"], ["herbs", "herbs"], ["stones", "spirit"]]:
		if do.has(x[0]): g.stock[x[1]] = maxi(0, int(g.stock[x[1]]) + do[x[0]])
	if do.has("clue"): _clue(g)
	if do.has("hear"): _hear(g)
	for k: String in ["heart", "seal"]: if do.has(k): s[k] += do[k]
	if do.has("foe"): _grow(g, do.foe)
	for d: Dictionary in Person.everyone(g):
		if do.has("mood"): Person.feel(g, d, "What happened that night", do.mood, 4)
		if do.has("loyal"): Lives.loyalty(g, d, do.loyal, "What the master did")
		if do.has("insight"): d.insight = minf(100, d.insight + do.insight)
		if do.has("demon"): d.demon = minf(90, d.demon + do.demon)
	if do.has("fame"): g.fame = maxi(0, g.fame + do.fame)
	if do.has("chart"): Charts.find(g, "captain")
	if do.has("hurt"):
		var d := Person.any(g, g.event.get("who", -1))
		if d: d.hp = maxf(1.0, minf(d.hp, Person.max_hp(d) * 0.3))
	if do.has("flag"): s.flags[do.flag] = true

static func choose(g: Dictionary, i: int) -> void:
	var s: Dictionary = g.story
	var e: Dictionary = g.event
	var opts: Array = view(g).options
	if i < 0 or i >= opts.size() or not opts[i][2]: return
	match e.beat:
		"open":
			g.event = {}
			_wait(g, 0.6, 1.4)
		"scene", "heart":
			var v: Array = scene(g).options if e.beat == "scene" else Scroll.HEART
			var o: Dictionary = v[i]
			var well: bool = not o.do.has("pct") or Rng.chance(g, pct(g, o.do) / 100.0)
			var said := _named(g, o.said if well else o.lost)
			var note := _list(g, o.do if well else o.fail)
			var title: String = scene(g).name if e.beat == "scene" else "Who they were"
			_do(g, o.do if well else o.fail)
			Sim.say(g, said, "info" if well else "bad")
			g.event = {"id": "story", "beat": "told", "title": title, "text": said, "note": note, "well": well}
			_wait(g)
		"told": g.event = {}
		"fate":
			g.event = {}
			if i == e.cards.size():
				s.redraw = false
				s.passed.append_array(e.cards.map(func(x: Dictionary) -> String: return x.id))
				return _due(g)
			s.due = ""
			Fate.take(g, e.cards[i])
			_wait(g, 1.0, 2.0)
		"eve":
			g.event = {}
			match i:
				0:
					s.seal += 1
					if g.aegis.laid: g.aegis.power = 1.0
				1: s.heart += 1
				2: for d: Dictionary in g.disciples:
					d.rest = 100.0
					d.hp = maxf(d.hp, Person.max_hp(d))
					Person.feel(g, d, "We slept, of all things", 6, 3)
			_wait(g, 0.5, 0.8)
		"last":
			g.event = {}
			_last(g, i)

# --- the end ---

static func talk_odds(g: Dictionary) -> int: return clampi(50 + 10 * (g.story.heart - NEED) + (0 if g.story.late else 10), 5, 95)

static func seal_odds(g: Dictionary) -> int: return clampi(50 + 10 * (g.story.seal - NEED) + (10 if g.aegis.laid else 0), 5, 95)

static func risers(g: Dictionary) -> Array: return g.disciples.filter(func(d: Dictionary) -> bool: return d.stage >= 7)

static func ways(g: Dictionary) -> Array:
	var s: Dictionary = g.story
	var up := risers(g)
	return [
		["Meet them at the pass", "Everything they have comes in half a day. Beat them, or lose the mountain", true],
		["Open the gate, and ask them in", "%d%%: they stay. Otherwise: they come with swords" % talk_odds(g), s.heart >= NEED, "We understand them too little: %d of %d" % [s.heart, NEED]],
		["Close the old seal over them", "%d%%: they are sealed away, for 20 spirit stones. Otherwise: they come, weaker by 20" % seal_odds(g), s.seal >= NEED and g.stock.spirit >= 20, "The old seal stands at %d of %d, and closing it takes 20 spirit stones" % [s.seal, NEED]],
		["Let %s rise, and leave them the world" % (Lives.short(up[0]) if up else "a golden core"), "%s ascends for good. The enemy stays, and every attack is a tenth stronger" % (Lives.short(up[0]) if up else "Someone"), not up.is_empty() and Person.everyone(g).size() > 1, "It takes a golden core"]]

static func _last(g: Dictionary, i: int) -> void:
	var s: Dictionary = g.story
	match i:
		0: _march(g, true)
		1:
			if Rng.chance(g, talk_odds(g) / 100.0):
				_joins(g)
				finish(g, "friend")
			else:
				Sim.say(g, "%s listened to all of it, and thanked us, and drew." % s.name, "bad")
				_march(g, true)
		2:
			g.stock.spirit -= 20
			if Rng.chance(g, seal_odds(g) / 100.0): finish(g, "seal")
			else:
				_grow(g, -20)
				Sim.say(g, "The seal closed on a sleeve. %s tore it off, and came on." % s.name, "bad")
				_march(g, true)
		3:
			var d: Dictionary = risers(g)[0]
			g.risen += 1
			g.fame += 30
			g.fx.append({"kind": "ascend", "pos": d.pos, "who": d.id})
			g.sky.append({"name": d.name, "look": d.look, "law": d.law, "loyal": d.loyal, "person": d.duplicate(true), "at": g.time})
			Person.remove(g, d, false)
			s.after = 1.1
			finish(g, "ascend")

static func _joins(g: Dictionary) -> void:
	var d := Admission.applicant(g)
	Admission.season(d, clampi(usual_stage(g) + 2, 3, 6))
	d.name = g.story.name
	d.look = g.story.look
	d.insight = 60.0
	Admission.join(g, d)

static func finish(g: Dictionary, how: String) -> void:
	var s: Dictionary = g.story
	if s.ending: return
	s.ending = how
	s.known = true
	s.march = {}
	s.ended = g.time
	if how in ["fight", "friend", "seal"]:
		g.fame += 20
		for d: Dictionary in Person.everyone(g): Person.feel(g, d, "It is over, and we are here", 15, 8)
	Sim.say(g, "The long scroll ends: %s." % Scroll.ENDS[how].name, "bad" if how == "fall" else "good")

## How the rest of the world bears on us afterwards.
static func weight(g: Dictionary) -> float: return g.story.get("after", 1.0) if on(g) else 1.0

# --- when they come themselves ---

static func _march(g: Dictionary, final: bool) -> void:
	g.story.march = {"final": final, "led": false, "fell": false, "at": 0}
	_set_out(g, 0.6 if final else 1.4)
	if final: Sim.say(g, "%s is coming up the pass, with everything they have." % g.story.name, "bad")
	else: Sim.say(g, "Drums below the pass. This time %s walks in front." % ("the one behind it all" if not g.story.known else g.story.name), "bad")

## They walk behind another sect's banner, bought or bewitched. A sworn friend lends nobody any.
static func _set_out(g: Dictionary, days: float) -> void:
	var from: Array = g.sects.keys().filter(func(k: String) -> bool: return not g.sects[k].ally and not War.bowed(g, k))
	if from.is_empty(): from = g.sects.keys()
	g.raid_sect = Sects.most_hostile(g) if Sects.most_hostile(g) in from else Rng.pick(g, from)
	g.raid_kind = "rival"
	g.plan = ""
	g.raid_warned = false
	g.next_raid = g.time + int(days * Data.DAY)
	g.story.march.at = g.next_raid

static func marching(g: Dictionary) -> bool: return open(g) and not g.story.march.is_empty()

static func final(g: Dictionary) -> bool: return marching(g) and g.story.march.final and g.story.march.led

## The formation they have made up their minds to use: the answer to the one that beat them last time.
static func form(g: Dictionary, plain: String) -> String:
	if not marching(g): return plain
	var a := Battle.answer(g.story.learnt.form)
	return a if a else foe(g).form

## They walk in front.
static func head(g: Dictionary) -> void:
	if not marching(g) or War.on(g) or g.enemies.is_empty() or g.band.get("kind", "") == "thief" or g.story.march.led: return
	var s: Dictionary = g.story
	var e: Dictionary = g.enemies[-1]
	if e.get("exile", -1) >= 0 and g.enemies.size() > 1: e = g.enemies[-2]
	var k: float = [0.8, 1.0, 1.2][g.hard] * (1.25 if s.march.final else 1.0)
	e.merge({"story": true, "name": s.name if s.known else "The one in the mask", "aim": "people", "hp": e.hp * (1.5 + s.foe_might / 55.0) * k, "atk": e.atk * (1.1 + s.foe_might / 260.0) * k, "el": foe(g).el}, true)
	# Dressed against whatever struck them hardest.
	if s.learnt.el: for el: String in Data.ELS: if Elements.edge(s.learnt.el, el) < 1.0: e.el = el
	e.max_hp = e.hp
	s.march.led = true
	if s.beaten and s.learnt.form: Sim.say(g, "They remember the last time. They have practised against our %s." % Battle.FORMS[s.learnt.form].name + (" Their robes are proof against %s." % Data.EL_NAME[s.learnt.el].to_lower() if s.learnt.el else ""), "bad")

## They went down. Only at the very end does that settle anything.
static func fell(g: Dictionary) -> void:
	if not marching(g): return
	var s: Dictionary = g.story
	s.march.fell = true
	_grow(g, -10)
	Sim.say(g, "%s falls, and does not get up." % s.name if s.march.final else "%s goes down on one knee, laughs, and is not there any more." % (s.name if s.known else "The one in the mask"), "good")
	if not s.march.final: _clue(g)

## After every raid: what it meant, and what they learned from it.
static func after(g: Dictionary, won: bool, robbed := false) -> void:
	if not marching(g) or not g.story.march.led: return
	var s: Dictionary = g.story
	var last: bool = s.march.final
	var down: bool = s.march.fell
	s.march = {}
	if won:
		s.beaten += 1
		var held: String = g.battle.report.get("held", g.battle.get("held", ""))
		s.learnt = {"form": held if Battle.FORMS.has(held) else "", "el": _hardest(g)}
	if last:
		if won or down: finish(g, "fight")
		elif robbed: finish(g, "fall")
		else:
			# Nobody won. They will be back at the gate, and may be spoken to again.
			_grow(g, -5)
			Sim.say(g, "%s draws off below the pass. It is not over." % s.name, "info")
			_wait(g, 2.0, 3.0)
		return
	if not won: _grow(g, 6)
	_wait(g, 0.6, 1.2)

## The element most of our fighters strike with.
static func _hardest(g: Dictionary) -> String:
	var n := {}
	for d: Dictionary in Battle.line(g):
		var el := Elements.strikes(d)
		if el: n[el] = n.get(el, 0.0) + Person.attack(d)
	var top := ""
	for k: String in n: if top == "" or n[k] > n[top]: top = k
	return top

## Everyone is gone: that is an ending too.
static func lost(g: Dictionary) -> void: if open(g): finish(g, "fall")
