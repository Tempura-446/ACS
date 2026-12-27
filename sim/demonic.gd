class_name Demonic
## The demonic way: who is drawn to it, the signs they leave behind, what the master does about it, the sect that takes
## in whoever is driven out, and the master's own choice to walk it.

const SECT := "veil"
const VEIL := {"name": "Drowned Bell", "side": -1, "el": "water", "base": -24, "start": -24, "leader": "Mo Wuyin", "look": 1289, "fighter": "Drowned Bell shade", "goods": {"spirit": 3, "hide": 6}, "desc": "They ring a bell under black water, and whoever was thrown away hears it. Nobody asks what you did."}
const STAGES := ["First stain", "Deep in it", "Nearly lost"]
const HAN := ["初染", "深陷", "入魔"]
const FIRST_DAY := 12  ## nobody is tempted before this
const SAVE := {"herbs": 8, "spirit": 6}
const RECANT := {"spirit": 20}
const NIGHT := 10  ## hours someone is watched for
const CAP := 80.0  ## how deep it goes when a whole sect walks it together and minds each other

static func fresh(g: Dictionary) -> void:
	if not g.has("creed"): g.creed = ""
	if not g.has("dark"): g.dark = {}
	for k: Array in [["next", maxi(g.time + 4 * Data.DAY, FIRST_DAY * Data.DAY)], ["tell", 0], ["clues", []], ["watch", {}], ["asked", {}], ["cleared", []], ["sure", -1], ["book", ""], ["judged", 0], ["fallen", 0], ["crusade", 0]]:
		if not g.dark.has(k[0]): g.dark[k[0]] = k[1]

# --- who walks it ---

static func on(d: Dictionary) -> bool:
	return not d.get("fell", {}).is_empty()

static func hidden(d: Dictionary) -> bool:
	return on(d) and not d.fell.known

static func openly(d: Dictionary) -> bool:
	return on(d) and d.fell.known

## 0, 1 or 2: see STAGES.
static func deep(d: Dictionary) -> int:
	return 0 if d.fell.depth < 33 else (1 if d.fell.depth < 70 else 2)

static func depth_text(d: Dictionary) -> String:
	return STAGES[deep(d)] if Zh.on else "%s %s" % [STAGES[deep(d)], HAN[deep(d)]]

## The one who walks it in secret, wherever they are, or {}.
static func culprit(g: Dictionary) -> Dictionary:
	for d: Dictionary in Person.everyone(g): if hidden(d): return d
	return {}

static func walkers(g: Dictionary) -> Array:
	return Person.folk(g).filter(openly)

## Percent added to Qi. In secret it is in nobody's list of reasons, though the sum gives it away.
static func qi(d: Dictionary) -> int:
	return 0 if not on(d) else 30 + 10 * deep(d)

static func bite(d: Dictionary) -> float:
	return 0.0 if not on(d) else 0.15 + 0.08 * deep(d)

## How strongly it calls to someone. Above 40 they listen at once; see daily for what quiet years do.
static func pull(d: Dictionary) -> float:
	if Myself.is_me(d): return 0.0
	if d.traits.has("serene") or d.traits.has("stillwater"): return 0.0
	var v: float = d.demon * 0.6 + (50 - d.loyal) * (0.6 if d.loyal < 50 else 0.25) + 6 + Mind.temper(d).driven * 14 - Stats.edge(d, "will") * 1.5
	if d.feud >= 0: v += 12
	if d.path == "crooked": v += 18
	if d.path == "heart": v -= 20
	return maxf(0, v)

static func take(g: Dictionary, d: Dictionary, how: String, known := false) -> void:
	d.fell = {"since": g.time, "depth": 5.0, "how": how, "known": known, "allowed": known}
	if known: return
	g.dark.tell = g.time + int(Rng.between(g, 0.8, 1.4) * Data.DAY)
	_forget(g)

static func release(d: Dictionary) -> void:
	d.erase("fell")

static func _forget(g: Dictionary) -> void:
	g.dark.merge({"clues": [], "watch": {}, "asked": {}, "cleared": [], "sure": -1}, true)

# --- time passing ---

## Once an hour, for everyone.
static func turns(g: Dictionary, d: Dictionary) -> void:
	if not on(d): return
	var v: float = (0.11 if d.fell.known else 0.17) * clampf(1.0 - 0.04 * Stats.edge(d, "will"), 0.5, 1.5)
	if g.creed: v *= 0.6
	d.fell.depth = minf(CAP if g.creed and d.fell.known else 100.0, d.fell.depth + v)
	d.demon = minf(95, d.demon + 0.14)
	if d.fell.known and d.fell.depth > 55 and g.pills.calm > 1:
		d.fell.depth -= 12 * Furnace.swallow(g, d, "calm")
	if d.fell.depth >= 100 and not Saga._busy(g) and g.disciples.has(d): g.event = {"id": "dark", "tale": "outbreak", "who": d.id}

static func hourly(g: Dictionary) -> void:
	var x: Dictionary = g.dark
	var d := culprit(g)
	if d.is_empty():
		if x.clues:
			Sim.say(g, "The signs have stopped. Whoever it was is not among us any more.", "info")
			_forget(g)
		return
	if x.watch and g.time >= x.watch.until: _dawn(g)
	if g.time >= x.tell and g.disciples.has(d) and g.enemies.is_empty() and not g.event:
		x.tell = g.time + int(Rng.between(g, 1.1, 2.0) * Data.DAY)
		_sign(g, d)

static func daily(g: Dictionary) -> void:
	if g.creed: _crusade(g)
	for d: Dictionary in walkers(g):
		if deep(d) == 2 and Rng.chance(g, 0.2):
			var v := _victim(g, d)
			if v: Sim.say(g, "%s woke pale and shaking, two doors from %s." % [v.name, Lives.short(d)], "bad", v.id)
	if g.goal < 5 or g.time < g.dark.next or Saga._busy(g) or Person.folk(g).size() < 4: return
	if culprit(g) or Husk.culprit(g): return
	# The first time it comes as a book that everyone hears of. After that it finds people by itself.
	if not g.dark.book:
		if Rng.chance(g, 0.25): _book(g)
		return
	# The longer it has been quiet, the less it takes: nobody is content every night of the year.
	var least := maxf(6, 40 - 2.5 * (g.time - g.dark.next) / Data.DAY)
	var ear: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return d.stage >= 1 and d.stage < 7 and not on(d) and not d.downed and pull(d) >= least)
	if ear.is_empty() or not Rng.chance(g, 0.3 if g.dark.book == "kept" else 0.15): return
	g.dark.next = g.time + Rng.i(g, 9, 15) * Data.DAY
	ear.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return pull(a) > pull(b))
	take(g, ear[0], "book" if g.dark.book == "kept" else "voice")

static func _book(g: Dictionary) -> void:
	var who: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return d.stage >= 1 and not d.downed)
	if who.is_empty(): return
	g.event = {"id": "dark", "tale": "book", "who": Rng.pick(g, who).id}

# --- signs ---

## Someone near them pays for what they gain.
static func _victim(g: Dictionary, d: Dictionary) -> Dictionary:
	var near: Array = Person.folk(g).filter(func(o: Dictionary) -> bool: return o.id != d.id and not o.downed and not on(o))
	if near.is_empty(): return {}
	var v: Dictionary = Rng.pick(g, near)
	v.hp = maxf(4, v.hp - Person.max_hp(v) * 0.25)
	v.qi = maxf(0, v.qi - Cultivation.need(v) * 0.12)
	Person.feel(g, v, "Woke cold and tired", -6, 2)
	return v

## One more sign. Whoever did it is always among the names, so what the signs have in common is who it is.
static func _sign(g: Dictionary, d: Dictionary) -> void:
	var kinds := ["lamp", "water", "voices", "victim", "victim"]
	if g.pills.qi + g.pills.heal > 0: kinds.append_array(["pills", "pills"])
	if Beasts.all(g): kinds.append_array(["beast", "beast"])
	var rows: Array = g.rooms.filter(func(r: Dictionary) -> bool: return r.type == "garden" and r.done and r.growth > 0.2)
	if rows: kinds.append("garden")
	var last: String = g.dark.clues[-1].kind if g.dark.clues else ""
	var kind: String = Rng.pick(g, kinds.filter(func(k: String) -> bool: return k != last))
	var victim := {}
	if kind == "victim":
		victim = _victim(g, d)
		if victim.is_empty(): kind = "lamp"
	var others: Array = Person.folk(g).filter(func(o: Dictionary) -> bool: return o.id != d.id and o.id != victim.get("id", -1))
	var names := [d]
	var most := mini(3, others.size())
	while names.size() <= most:
		var o: Dictionary = Rng.pick(g, others)
		others.erase(o)
		names.append(o)
	names.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.id < b.id)
	var list := Region.names(names)
	var text := ""
	match kind:
		"lamp": text = "A lamp stood cold all night beside an empty bed. Nobody can say where these were: %s." % list
		"water": text = "The well tasted of iron this morning. These drew the last buckets: %s." % list
		"voices": text = "Two voices were heard behind the wood store, and one person walked away. It was one of these: %s." % list
		"victim": text = "%s woke pale and cannot say why. They had supper with %s." % [victim.name, list]
		"pills":
			var p := "qi" if g.pills.qi > 0 else "heal"
			g.pills[p] -= 1
			text = "A pill is missing from the stores. These had been near the shelves: %s." % list
		"beast": text = "%s will not eat, and shrinks from the same people: %s." % [Beasts.call_name(Rng.pick(g, Beasts.all(g))), list]
		"garden":
			var r: Dictionary = Rng.pick(g, rows)
			r.growth = maxf(0.05, r.growth - 0.4)
			text = "A row of the herb garden has gone black at the root. These were there last: %s." % list
	g.dark.clues.append({"t": g.time, "kind": kind, "text": text, "ids": names.map(func(o: Dictionary) -> int: return o.id)})
	Sim.say(g, text, "bad")

## Everyone the signs still point to, at home or on the road.
static func suspects(g: Dictionary) -> Array:
	if g.dark.clues.is_empty(): return []
	return Person.everyone(g).filter(func(d: Dictionary) -> bool: return not d.id in g.dark.cleared and not openly(d) and g.dark.clues.all(func(c: Dictionary) -> bool: return d.id in c.ids))

## Whether the page of whispers has anything on it that everyone may know.
static func stirring(g: Dictionary) -> bool:
	return astir(g) or not walkers(g).is_empty() or g.creed != "" or g.dark.book == "kept"

static func astir(g: Dictionary) -> bool:
	return not g.dark.clues.is_empty()

# --- finding out ---

static func watch_problem(g: Dictionary, id: int, by: int) -> String:
	if g.dark.watch: return "Someone is already keeping watch"
	if id == by: return "Nobody can watch themselves"
	var o := Person.find(g, by)
	if Person.find(g, id).is_empty(): return "They are not at home"
	if o.is_empty() or o.downed: return "They are not fit for it"
	if o.rest < 30: return "They are too tired"
	return ""

## Whoever sees best and is not under suspicion themselves.
static func watcher(g: Dictionary, id: int) -> Dictionary:
	var left := suspects(g)
	var fit: Array = Person.folk(g).filter(func(o: Dictionary) -> bool: return watch_problem(g, id, o.id) == "")
	var clean: Array = fit.filter(func(o: Dictionary) -> bool: return not left.has(o))
	fit = clean if clean else fit
	return fit.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if Stats.of(a, "sense") >= Stats.of(b, "sense") else b) if fit else {}

static func watch_odds(o: Dictionary) -> int:
	return clampi(65 + Stats.edge(o, "sense") * 2, 40, 92)

static func watch(g: Dictionary, id: int, by: int) -> bool:
	if watch_problem(g, id, by): return false
	g.dark.watch = {"who": id, "by": by, "until": g.time + NIGHT * Data.HOUR}
	return true

static func _dawn(g: Dictionary) -> void:
	var w: Dictionary = g.dark.watch
	g.dark.watch = {}
	var d := Person.find(g, w.who)
	var o := Person.find(g, w.by)
	if d.is_empty() or o.is_empty(): return
	o.rest = maxf(5, o.rest - 35)
	# A watcher who walks that way themselves sees what suits them.
	if hidden(o):
		Sim.say(g, "%s watched %s all night, and says there is something about them." % [o.name, Lives.short(d)], "bad")
	elif not Rng.chance(g, watch_odds(o) / 100.0):
		Sim.say(g, "%s watched %s, and cannot swear to anything. There was fog." % [o.name, Lives.short(d)], "info")
	elif hidden(d):
		g.dark.sure = d.id
		Sim.say(g, "%s followed %s to the back of the hill, and saw what they do there. It is the demonic way." % [o.name, Lives.short(d)], "bad", d.id)
	else:
		if not d.id in g.dark.cleared: g.dark.cleared.append(d.id)
		Sim.say(g, "%s watched %s until morning. They snore. It is not them." % [o.name, Lives.short(d)], "good")

## Whoever is closest to someone and at home.
static func closest(g: Dictionary, d: Dictionary) -> Dictionary:
	var best := {}
	for o: Dictionary in g.disciples:
		if o.id != d.id and (best.is_empty() or d.bonds.get(o.id, 0.0) > d.bonds.get(best.id, 0.0)): best = o
	return best

## Asks the one who knows them best. A friend may cover for them, and somebody who dislikes them may do the opposite.
static func ask(g: Dictionary, id: int) -> String:
	var d := Person.find(g, id)
	if d.is_empty() or g.dark.asked.has(id): return ""
	var o := closest(g, d)
	if o.is_empty(): return ""
	var bond: float = d.bonds.get(o.id, 0.0)
	var doubt: bool = Rng.chance(g, clampf(0.55 + o.loyal * 0.005 - bond * 0.006, 0.1, 0.9)) if hidden(d) else Rng.chance(g, 0.1 if bond > 0 else 0.3)
	var said: String = Rng.pick(g, ["They do not sleep any more. I have stopped asking.", "Their hands are cold, master. In summer.", "I heard them talking last night. There was nobody else in the room."] if doubt else ["They were with me all evening. Ask the teapot.", "Them? They apologise to furniture.", "I would know, master. It is not them."])
	g.dark.asked[id] = {"by": o.id, "text": said, "doubt": doubt}
	return said

## Says it to their face.
static func confront(g: Dictionary, id: int) -> bool:
	var d := Person.find(g, id)
	if d.is_empty() or g.event: return false
	if on(d):
		if hidden(d):
			d.fell.known = true
			g.dark.fallen += 1
			_forget(g)
			awaken(g)
			Sim.say(g, "%s does not deny it." % d.name, "bad", d.id)
		g.event = {"id": "dark", "tale": "judge", "who": id}
		return true
	Lives.loyalty(g, d, -20, "The master accused me of the demonic way")
	Person.feel(g, d, "Falsely accused", -14, 5)
	Mind.remember(g, d, "slight", "The master looked at me and saw a demon", -9)
	for o: Dictionary in g.disciples: if o.id != id and d.bonds.get(o.id, 0.0) >= 25: Lives.loyalty(g, o, -5, "%s was accused of something they did not do" % Lives.short(d))
	if not id in g.dark.cleared: g.dark.cleared.append(id)
	Sim.say(g, "It was not %s. They bowed, and walked out without a word. Whoever it is will be careful for a while." % d.name, "bad", id)
	g.dark.tell = maxi(g.dark.tell, g.time + 2 * Data.DAY)
	return true

# --- the sect under the water ---

## "" until they have shown themselves, and again when others have taken their peak.
static func sect(g: Dictionary) -> String:
	return SECT if g.sects.has(SECT) and not g.sects[SECT].has("now") else ""

static func awaken(g: Dictionary) -> void:
	if g.sects.has(SECT): return
	g.sects[SECT] = {"rel": float(VEIL.start), "power": Rng.between(g, 45, 60), "pact": false, "ally": false, "gift": -9999, "caravan": 0, "notes": [], "grudge": 0.0, "ties": {}, "wealth": 50.0}
	Sects.wake(g)
	# Their mountain stands where there is most room left on the map.
	var at := Vector2.ZERO
	var most := -1.0
	for y in range(50, 400, 14):
		for x in range(40, 360, 14):
			var p := Vector2(x, y)
			var room := p.distance_to(Region.HOME) * 0.6
			for s: Dictionary in g.region.sites: room = minf(room, p.distance_to(Vector2(s.x, s.y)))
			if room > most:
				most = room
				at = p
	g.region.sites.append({"kind": "seat", "name": VEIL.name, "sect": SECT, "id": g.region.sites.size(), "x": at.x, "y": at.y, "known": true, "ready": 0, "visits": 0, "owner": "", "threat": {}, "danger": 60})
	Sim.say(g, "A bell is ringing under the lake, a day's walk from here. The Drowned Bell is awake again, and takes in whoever has been thrown away.", "bad")

## They go to those who will have them, and remember the way back.
static func flee(g: Dictionary, d: Dictionary) -> void:
	awaken(g)
	if on(d):
		d.fell.known = true
		d.fell.allowed = false
	if sect(g): g.sects[SECT].power += Person.might(d) * 0.35
	Saga.leave(g, d, sect(g), "foe")
	Person.remove(g, d, false)

# --- judgement ---

static func save_odds(g: Dictionary, d: Dictionary) -> int:
	var o := closest(g, d)
	return clampi(roundi(48 + (d.loyal - 40) * 0.5 + maxf(0, d.bonds.get(o.get("id", -1), 0.0)) * 0.2 + d.insight * 0.15 + Stats.edge(d, "will") * 2 - d.fell.depth * 0.45), 8, 92)

static func call_odds(g: Dictionary, d: Dictionary) -> int:
	var o := closest(g, d)
	return clampi(roundi(12 + d.loyal * 0.4 + maxf(0, d.bonds.get(o.get("id", -1), 0.0)) * 0.4), 8, 80)

static func fight_odds(g: Dictionary, d: Dictionary) -> int:
	var best := 0.0
	for o: Dictionary in g.disciples: if o.id != d.id and not o.downed: best = maxf(best, Person.might(o))
	return clampi(roundi(50 + (best / maxf(1, Person.might(d)) - 1) * 55), 10, 90)

## How the others take it, by how close they stood.
static func _react(g: Dictionary, d: Dictionary, what: String) -> void:
	for o: Dictionary in g.disciples:
		if o.id == d.id: continue
		var near: bool = d.bonds.get(o.id, 0.0) >= 25
		var v: Array = {"save": [6, 2], "seal": [-4, 1], "cast": [-9, 2], "allow": [3, -4]}[what]
		var n: int = v[0] if near else v[1]
		if what == "allow" and not near and (g.creed or o.path == "crooked" or on(o)): n = 2
		Lives.loyalty(g, o, n, {"save": "%s was brought back" % Lives.short(d), "seal": "%s had their cultivation sealed" % Lives.short(d), "cast": "%s was driven out" % Lives.short(d), "allow": "%s is allowed to walk the demonic way" % Lives.short(d)}[what])

static func _sides(g: Dictionary, upright: float, note: String) -> void:
	for id: String in g.sects: if Sects.ALL[id].side == 1: Sects.change(g, id, upright, note)

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	var d := Person.find(g, e.get("who", -1))
	var n := Lives.short(d) if d else "Someone"
	if d.is_empty() or e.tale != "book" and not on(d): return {"title": "They are gone", "text": "There is nobody here to answer for it.", "options": [["Continue", "", true]]}
	match e.tale:
		"book":
			return {"title": "A book nobody shelved", "text": "%s has found it behind the rice jars: black covers, no name, and warm to the touch. It promises in ten nights what the law gives in ten years. The first page is about loneliness." % n,
				"options": [["Burn it in front of everyone", "Virtue +4, upright sects +4. What has been read stays read", true],
					["Lock it away", "%s gains 12 insight. Unhappy people will know that it is there" % n, true],
					["Let %s walk that way, openly" % n, "Faster Qi and harder blows, and an inner demon that grows. Virtue -6, upright sects -6", true]]}
		"judge":
			var can := Sim.can_afford(g, SAVE)
			return {"title": "What is to be done with %s" % n, "text": "%s is kneeling in the hall, and will not look up. %s" % [n, ["It has only begun. Their hands are still warm.", "It has gone deep. When they speak, something waits for them to finish.", "There is not much left of them that is theirs."][deep(d)]],
				"options": [["Bring them back 渡化", "%d%%: free of it, loyalty +25. Otherwise it goes deeper. Costs %s" % [save_odds(g, d), Sim.cost_text(SAVE)], can],
					["Seal their cultivation 封印", "Certain. They fall two stages, with a cracked meridian. Loyalty -15", true],
					["Cast them out 逐出师门", "Upright sects +4. Their friends will not forgive it soon, and they know our mountain", true],
					["Leave them be", "Nothing changes", true] if d.fell.allowed else ["Let them carry on 默许", "Their strength is ours, and it goes on growing. Virtue -6, upright sects -6", true]]}
		"outbreak":
			return {"title": "%s is not %s any more" % [n, n], "text": "The lamps on the terrace go out one after another, in the order in which someone walks past them. It has %s's face, and it is smiling at everyone in turn." % n,
				"options": [["Bring them down", "%d%%: beaten, sealed, and alive. Otherwise two are badly hurt, and they are gone" % fight_odds(g, d), true],
					["Bar the doors", "Nobody is hurt. They wreck a building and leave for the Drowned Bell", true],
					["Call them by name", "%d%%: they stop, and listen. Otherwise whoever stands closest is badly hurt, and they are gone" % call_odds(g, d), true]]}
	return {"title": "", "text": "", "options": [["Continue", "", true]]}

static func choose(g: Dictionary, i: int) -> void:
	var v := view(g)
	if i < 0 or i >= v.options.size() or not v.options[i][2]: return
	var e: Dictionary = g.event
	var d := Person.find(g, e.get("who", -1))
	g.event = {}
	if d.is_empty(): return
	match e.tale:
		"book": _read(g, d, i)
		"judge": judge(g, d, ["save", "seal", "cast", "allow"][i])
		"outbreak": _outbreak(g, d, i)

static func _read(g: Dictionary, d: Dictionary, i: int) -> void:
	g.dark.next = g.time + Rng.i(g, 5, 9) * Data.DAY
	match i:
		0:
			g.dark.book = "burnt"
			g.virtue = minf(100, g.virtue + 4)
			_sides(g, 4, "We burned a forbidden book")
			Sim.say(g, "The book took an hour to burn, and screamed for the last of it.", "good")
			if pull(d) >= 40: take(g, d, "page")
		1:
			g.dark.book = "kept"
			d.insight = minf(100, d.insight + 12)
			Sim.say(g, "The book lies in an iron box. Several people have asked where the box is.", "info")
		2:
			g.dark.book = "kept"
			take(g, d, "leave", true)
			_allow(g, d)

static func _allow(g: Dictionary, d: Dictionary) -> void:
	d.fell.allowed = true
	g.virtue = maxf(-100, g.virtue - 6)
	_sides(g, -6, "We let %s walk the demonic way" % Lives.short(d))
	awaken(g)
	Sim.say(g, "%s walks the demonic way, with the master's leave." % d.name, "bad", d.id)

static func judge(g: Dictionary, d: Dictionary, what: String) -> void:
	if not on(d) or what == "save" and not Sim.can_afford(g, SAVE): return
	g.dark.judged += 1
	match what:
		"save":
			Sim.pay(g, SAVE)
			if Rng.chance(g, save_odds(g, d) / 100.0):
				release(d)
				d.demon = minf(d.demon, 15)
				Lives.loyalty(g, d, 25, "The master came in after me")
				Mind.remember(g, d, "master", "The master sat with me for three nights and would not let go", 10)
				Sim.say(g, "On the third night %s slept, and woke as themselves." % d.name, "good", d.id)
				_react(g, d, what)
			else:
				d.fell.depth = minf(99, d.fell.depth + 12)
				d.fell.allowed = false
				Sim.say(g, "%s wanted to come back, and could not. It has gone deeper. You can try again." % d.name, "bad", d.id)
		"seal":
			release(d)
			d.stage = maxi(0, d.stage - 2)
			d.qi = 0.0
			d.demon = 20.0
			Person.scar(g, d, "meridian")
			d.hp = minf(d.hp, Person.max_hp(d))
			Lives.loyalty(g, d, -15, "The master sealed my cultivation")
			Sim.say(g, "%s's cultivation is sealed. They are %s now, and very quiet." % [d.name, Cultivation.title(d)], "bad", d.id)
			_react(g, d, what)
		"cast":
			_react(g, d, what)
			_sides(g, 4, "We drove out a demonic cultivator")
			Sim.say(g, "%s was led to the gate. They looked at every roof on the way down, as if counting." % d.name, "bad")
			flee(g, d)
		"allow":
			if d.fell.allowed: return
			_allow(g, d)
			Lives.loyalty(g, d, 10, "The master let me be what I am")
			_react(g, d, what)

static func _outbreak(g: Dictionary, d: Dictionary, i: int) -> void:
	if hidden(d): g.dark.fallen += 1
	d.fell.known = true
	_forget(g)
	var others: Array = Person.folk(g).filter(func(o: Dictionary) -> bool: return o.id != d.id and not o.downed)
	others.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Person.might(a) > Person.might(b))
	match i:
		0:
			if Rng.chance(g, fight_odds(g, d) / 100.0):
				Sim.say(g, "It took all of us, and %s went down laughing. When they woke, it was gone, and so was most of their strength." % d.name, "good", d.id)
				d.hp = Person.max_hp(d) * 0.2
				judge(g, d, "seal")
				return
			for o: Dictionary in others.slice(0, 2): _maul(g, o, d)
		1:
			var up: Array = g.rooms.filter(func(r: Dictionary) -> bool: return r.done and r.type != "altar")
			if up:
				var r: Dictionary = Rng.pick(g, up)
				r.done = false
				r.progress = 0.45
				for o: Dictionary in g.disciples: if o.task.get("room", -1) == r.id: o.task = {}
				Sim.say(g, "The %s is wrecked. It must be rebuilt." % Data.ROOMS[r.type].name.to_lower(), "bad")
		2:
			if Rng.chance(g, call_odds(g, d) / 100.0):
				d.fell.depth = 45.0
				d.fell.allowed = false
				Sim.say(g, "%s stopped, with one hand on the last lamp, and asked what day it was." % d.name, "good", d.id)
				g.event = {"id": "dark", "tale": "judge", "who": d.id}
				return
			var o := closest(g, d)
			if o: _maul(g, o, d)
	Sim.say(g, "%s went over the wall, and did not touch it. The bell under the lake rang once." % d.name, "bad")
	flee(g, d)

static func _maul(g: Dictionary, o: Dictionary, d: Dictionary) -> void:
	o.hp = minf(o.hp, Person.max_hp(o) * 0.12)
	Mind.remember(g, o, "slight", "%s did this to me, and smiled" % Lives.short(d), -8, d.id)
	Sim.say(g, "%s is badly hurt." % o.name, "bad", o.id)

# --- the master's own choice ---

static func creed_problem(g: Dictionary) -> String:
	if g.creed: return "We walk it already"
	if g.goal < 9: return "Reach the tenth goal first"
	if g.dark.book != "kept" and not sect(g): return "Nobody here knows the way"
	return ""

## The whole sect turns. The upright ones will come for us; other doors open.
static func turn(g: Dictionary) -> bool:
	if creed_problem(g): return false
	g.creed = "demonic"
	g.dark.book = "kept"
	g.virtue = maxf(-100, g.virtue - 25)
	awaken(g)
	for id: String in g.sects: Sects.change(g, id, 45 if id == sect(g) else [8, -10, -35][Sects.ALL[id].side + 1], "We walk the demonic way")
	g.dark.crusade = g.time + 9 * Data.DAY
	for d: Dictionary in g.disciples:
		if d.traits.has("serene") or d.path == "heart": Lives.loyalty(g, d, -16, "The master has turned to the demonic way")
		elif d.path == "crooked" or on(d) or pull(d) >= 40: Lives.loyalty(g, d, 10, "The master has stopped pretending")
		else: Lives.loyalty(g, d, -6, "The master has turned to the demonic way")
		if on(d): d.fell.merge({"known": true, "allowed": true}, true)
	_forget(g)
	Sim.say(g, "The %s walks the demonic way from today. The old plaque was taken down, and nobody would carry it." % g.sect, "bad")
	return true

static func recant_problem(g: Dictionary) -> String:
	if not g.creed: return "We do not walk it"
	if not Sim.can_afford(g, RECANT): return "Needs %s" % Sim.cost_text(RECANT)
	return ""

static func recant(g: Dictionary) -> bool:
	if recant_problem(g): return false
	Sim.pay(g, RECANT)
	g.creed = ""
	g.dark.next = g.time + 10 * Data.DAY
	g.virtue = minf(100, g.virtue + 12)
	for id: String in g.sects: Sects.change(g, id, -50 if id == sect(g) else [-4, 6, 18][Sects.ALL[id].side + 1], "We turned back from the demonic way")
	for d: Dictionary in walkers(g): d.fell.allowed = false
	Sim.say(g, "The %s has turned back. Those who still walk the demonic way must be judged one by one." % g.sect, "good")
	return true

## How far a sect's feelings lean because of what we are.
static func tilt(g: Dictionary, id: String) -> float:
	if not g.get("creed", ""): return 0.0
	return 60.0 if id == sect(g) else [10.0, -12.0, -50.0][Sects.ALL[id].side + 1]

static func teach_problem(g: Dictionary, d: Dictionary) -> String:
	if not g.creed: return "Our sect does not walk that way"
	if on(d): return "They walk it already"
	if d.stage < 1: return "They have to begin cultivating first"
	if g.time - d.get("shown", -99999) < 5 * Data.DAY: return "They have said no. Give them time"
	return ""

static func teach_odds(d: Dictionary) -> int:
	if d.traits.has("serene") or d.traits.has("stillwater"): return 5
	return clampi(roundi(pull(d) * 0.7 + d.loyal * 0.5), 5, 95)

static func show_way(g: Dictionary, d: Dictionary) -> String:
	if teach_problem(g, d): return ""
	d.shown = g.time
	if Rng.chance(g, teach_odds(d) / 100.0):
		take(g, d, "creed", true)
		Sim.say(g, "%s has opened the black book, and did not look away." % d.name, "info", d.id)
		return Rng.pick(g, ["It is warm. I thought it would be cold.", "If you walk in front, master, I will walk behind."])
	Lives.loyalty(g, d, -4, "The master showed me the black book")
	return Rng.pick(g, ["No, master. Ask me for anything else.", "My mother burned incense so that I would never see that page."])

## The upright sects do not leave a demonic mountain alone.
static func _crusade(g: Dictionary) -> void:
	if g.time < g.dark.crusade or g.raid_warned or g.raiding or g.enemies or War.on(g): return
	var them: Array = g.sects.keys().filter(func(id: String) -> bool: return Sects.ALL[id].side == 1 and not g.sects[id].ally and not War.quiet(g, id))
	g.dark.crusade = g.time + Rng.i(g, 20, 28) * Data.DAY
	if them.is_empty(): return
	them.sort_custom(func(a: String, b: String) -> bool: return g.sects[a].power > g.sects[b].power)
	g.raid_kind = "rival"
	g.raid_sect = them[0]
	g.next_raid = g.time + int(1.6 * Data.DAY)
	Sim.say(g, "The upright sects have sworn an oath against us, and the %s carries it. They are coming to put an end to the demonic way." % Sects.ALL[them[0]].name, "bad")
