class_name Husk
## Souls without a body 残魂 and bodies with the wrong soul 夺舍. A strong soul slips out of a ruined body; it can be kept
## in a jar or a bound treasure and given a body of lotus root. One that is left to fade, or one that somebody brings
## home from an old grave, may take a body that is not its own, and then the signs begin.

const TALES := ["slip", "caught"]
const JAR := {"spirit": 6}
const FEED := {"spirit": 3}
const BODY := {"herbs": 30, "spirit": 18}
const DAYS := 4  ## how long a lotus body grows
const MIRROR := {"spirit": 4}
const WEAK := 30.0  ## below this a soul gets desperate
const FIRST_DAY := 24
## Old souls nobody has thought of for a long time: name, how they died, where they were kept.
const OLD := [["Yin Jiuge", "drank poison to win an argument", "a wine cup"], ["Shen Kurong", "sat down to meditate and forgot to stop", "a stone pillow"], ["Gu Canyang", "was betrayed by three sworn brothers on one evening", "a broken sword"], ["Duan Changming", "went looking for a way not to die", "a lamp without a wick"], ["Mei Suhan", "burned her own sect down, and will not say why", "a hairpin"]]

static func fresh(g: Dictionary) -> void:
	if not g.has("husk"): g.husk = {}
	for k: Array in [["next", maxi(g.time + 5 * Data.DAY, FIRST_DAY * Data.DAY)], ["tell", 0], ["queue", []], ["clues", []], ["asked", {}], ["cleared", []], ["sure", -1], ["mirror", 0], ["freed", 0], ["taken", 0], ["n", 0], ["bodies", 0]]:
		if not g.husk.has(k[0]): g.husk[k[0]] = k[1]

# --- out of the body ---

## A treasure that was bound to someone's life, wherever it is now, or {}.
static func treasure(g: Dictionary, id: int) -> Dictionary:
	var all: Array = g.vault.duplicate()
	for d: Dictionary in Person.everyone(g): all.append_array(Items.all_of(d))
	for it: Dictionary in all: if Fabao.is_one(it) and (it.fab.natal == id or str(it.fab.get("was", -1)) == str(id)): return it
	return {}

## The chance that a soul gets out, in percent.
static func slips(d: Dictionary) -> int:
	if d.get("hollow", false): return 0
	var v := 100 if d.stage >= 8 else (45 if d.stage == 7 else 0)
	return maxi(v, 60) if Fabao.natal(d) else v

static func slip(g: Dictionary, d: Dictionary, t: Dictionary) -> void:
	if not slips(d) or not Rng.chance(g, slips(d) / 100.0): return
	t.state = "loose"
	g.husk.queue.append(t.id)

## Whoever carried a second soul is gone, and it has to go somewhere too.
static func adrift(g: Dictionary, d: Dictionary, died: bool) -> void:
	if not on(d) or d.get("hollow", false): return
	var own := Souls.find(g, d.seized.own)
	if own: own.state = "rest" if died else "lost"
	_forget(g)

static func jar(g: Dictionary, id: int) -> Dictionary:
	for j: Dictionary in g.jars: if j.id == id: return j
	return {}

static func _keep(g: Dictionary, t: Dictionary, power: float) -> void:
	var it := treasure(g, t.id)
	t.state = "jar"
	g.jars.append({"id": t.id, "power": power, "vessel": it.name if it else "", "since": g.time, "teach": -1, "ready": 0, "warned": false})

static func feed(g: Dictionary, id: int) -> bool:
	var j := jar(g, id)
	if j.is_empty() or j.power >= 95 or not Sim.can_afford(g, FEED): return false
	Sim.pay(g, FEED)
	j.power = minf(100, j.power + 25)
	if j.power > WEAK: j.warned = false
	return true

static func body_problem(g: Dictionary, j: Dictionary) -> String:
	if j.ready: return "It is growing already"
	if not Sim.can_afford(g, BODY): return "Needs %s" % Sim.cost_text(BODY)
	return ""

static func grow_body(g: Dictionary, id: int) -> bool:
	var j := jar(g, id)
	if j.is_empty() or body_problem(g, j): return false
	Sim.pay(g, BODY)
	j.ready = g.time + DAYS * Data.DAY
	Sim.say(g, "Lotus root for the bones, leaves for the skin. In %d days %s will need clothes." % [DAYS, Souls.find(g, id).name], "good")
	return true

static func release(g: Dictionary, id: int) -> void:
	var t := Souls.find(g, id)
	g.jars.erase(jar(g, id))
	if t.is_empty(): return
	t.state = "rest"
	t.free = true
	t.peace = minf(100, t.peace + 30)

## A new body of lotus root: young, whole, and not as far along the road as the old one was.
static func rise(g: Dictionary, t: Dictionary) -> void:
	var d: Dictionary = t.person
	g.jars.erase(jar(g, t.id))
	g.tablets.erase(t)
	d.merge(Lives.fresh(g), false)
	var stage: int = maxi(1 if d.stage else 0, d.stage - 2)
	d.merge({"stage": stage, "qi": 0.0, "demon": 15.0, "loyal": maxf(80, d.loyal), "task": {}, "job": {}, "gear": {}, "bag": [], "mission": -1, "master": -1, "student": -1, "feud": -1, "moodlets": [], "oath": {}, "wish": {}, "mood": 65.0, "food": 60.0, "rest": 60.0, "downed": false, "scars": [], "born": g.time - 20 * Data.YEAR, "heard": g.time, "roamed": g.time}, true)
	if stage < 7: d.core = ""
	for k: String in ["old", "fell", "packing", "risen", "lifted"]: d.erase(k)
	Halls.fresh(d)
	Stats.fresh(d)
	if not d.traits.has("lotusborn"): d.traits.append("lotusborn")
	d.pos = Vector2(World.center(g))
	for id: int in d.bonds.keys():
		var o := Person.any(g, id)
		if o: o.bonds[d.id] = d.bonds[id]
		else: d.bonds.erase(id)
	# Whoever waited has waited for this.
	var love := Person.any(g, d.partner)
	if love.is_empty() or love.partner != d.id: d.partner = -1
	g.disciples.append(d)
	Arts.tally(g, d)
	d.hp = Person.max_hp(d)
	var e := Kin.note(g, d)
	e.end = 0
	e.how = ""
	g.fallen.erase(d.name)
	g.husk.bodies += 1
	for o: Dictionary in Person.everyone(g): if o.id != d.id: Person.feel(g, o, "%s came back" % Lives.short(d), 14 if o.bonds.get(d.id, 0.0) >= 40 else 5, 6)
	Mind.remember(g, d, "home", "I woke up smelling of ponds, and everyone was shouting", 10)
	g.fx.append({"kind": "rise", "pos": d.pos, "who": d.id, "el": "wood", "big": true})
	Sim.say(g, "%s opened new eyes, looked at new hands, and asked who had been using their cup." % d.name, "good", d.id)

# --- the wrong soul in the right body ---

static func on(d: Dictionary) -> bool:
	return not d.get("seized", {}).is_empty()

static func hidden(d: Dictionary) -> bool:
	return on(d) and not d.seized.known

static func openly(d: Dictionary) -> bool:
	return on(d) and d.seized.known

static func culprit(g: Dictionary) -> Dictionary:
	for d: Dictionary in Person.everyone(g): if hidden(d): return d
	return {}

static func guests(g: Dictionary) -> Array:
	return g.disciples.filter(openly)

static func bite(d: Dictionary) -> float:
	return 0.18 if on(d) else 0.0

static func hold_text(d: Dictionary) -> String:
	return "%s still struggles" % Lives.short(d) if d.seized.hold < 40 else ("%s is growing faint" % Lives.short(d) if d.seized.hold < 75 else "There is hardly anything left of %s" % Lives.short(d))

static func seize(g: Dictionary, d: Dictionary, name: String, own := -1, stage := 7, tale := 0) -> void:
	d.seized = {"name": name, "own": own, "stage": stage, "old": tale, "hold": 12.0, "known": false, "allowed": false, "since": g.time, "tried": -Data.DAY}
	g.husk.tell = g.time + int(Rng.between(g, 0.8, 1.4) * Data.DAY)
	g.husk.n += 1
	_forget(g)

static func _forget(g: Dictionary) -> void:
	g.husk.merge({"clues": [], "asked": {}, "cleared": [], "sure": -1}, true)

## Whoever a wandering soul would find it easiest to push aside, or {}.
static func _weakest(g: Dictionary) -> Dictionary:
	var fit: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return d.stage >= 1 and not on(d) and not Demonic.on(d) and not d.traits.has("toolborn") and not d.get("spouse", false))
	if fit.is_empty(): return {}
	fit.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Stats.of(a, "will") + a.stage < Stats.of(b, "will") + b.stage)
	return Rng.pick(g, fit.slice(0, 3))

static func turns(g: Dictionary, d: Dictionary) -> void:
	if not on(d) or d.seized.allowed: return
	d.seized.hold = minf(100, d.seized.hold + 0.23 * clampf(1.0 - 0.03 * Stats.edge(d, "will"), 0.6, 1.4))
	if d.seized.hold >= 100 and g.enemies.is_empty() and g.disciples.has(d): _lose(g, d)

## Too late: whoever wore them has put down roots, and has no more reason to stay.
static func _lose(g: Dictionary, d: Dictionary) -> void:
	var own := Souls.find(g, d.seized.own)
	if own: own.state = "lost"
	g.husk.taken += 1
	Sim.say(g, "%s walked out of the gate this morning without a coat. It was not %s any more, and had not been for days. It was %s." % [d.name, Lives.short(d), d.seized.name], "bad")
	d.hollow = true
	_forget(g)
	Person.remove(g, d, true)

static func hourly(g: Dictionary) -> void:
	var x: Dictionary = g.husk
	if x.queue and not Saga._busy(g):
		var t := Souls.find(g, x.queue.pop_front())
		if t and t.state == "loose": g.event = {"id": "soul", "tale": "slip", "t": t.id, "face": t.face}
		return
	for j: Dictionary in g.jars.duplicate():
		if j.ready and g.time >= j.ready and Souls.find(g, j.id): rise(g, Souls.find(g, j.id))
	var d := culprit(g)
	if d.is_empty():
		if x.clues:
			Sim.say(g, "Everyone in this house is who they say they are again, as far as anyone can tell.", "info")
			_forget(g)
		return
	if g.time >= x.tell and g.disciples.has(d) and g.enemies.is_empty() and not g.event:
		x.tell = g.time + int(Rng.between(g, 1.1, 1.9) * Data.DAY)
		_sign(g, d)

static func daily(g: Dictionary) -> void:
	for j: Dictionary in g.jars.duplicate():
		var t := Souls.find(g, j.id)
		if t.is_empty():
			g.jars.erase(j)
			continue
		if j.ready: continue
		_teach(g, j, t)
		j.power -= 3.0
		if j.power < WEAK and not j.warned:
			j.warned = true
			Sim.say(g, "The soul of %s has grown thin, and has stopped answering when spoken to kindly." % t.name, "bad")
		elif j.power < WEAK and not culprit(g) and Rng.chance(g, 0.22):
			var host := _weakest(g)
			if host:
				g.jars.erase(j)
				t.state = "thief"
				seize(g, host, t.name, t.id, t.person.stage)
				Sim.say(g, "The vessel of %s is cold and empty this morning. Nobody opened it." % t.name, "bad")
				continue
		if j.power <= 0:
			release(g, j.id)
			t.peace = 10.0
			Sim.say(g, "The soul of %s went out in the night, like a lamp nobody had filled." % t.name, "bad")
	if g.goal < 9 or g.time < g.husk.next or Saga._busy(g) or Person.folk(g).size() < 5 or culprit(g) or Demonic.culprit(g) or guests(g): return
	if not Rng.chance(g, 0.12): return
	# Somebody back from the road has brought more than mud.
	var far: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return d.stage >= 1 and d.stage < 7 and not Demonic.on(d) and not d.traits.has("toolborn") and not d.get("spouse", false) and g.time - d.roamed < 8 * Data.DAY)
	var host: Dictionary = Rng.pick(g, far) if far else _weakest(g)
	if host.is_empty(): return
	g.husk.next = g.time + Rng.i(g, 22, 34) * Data.DAY
	var k := Rng.i(g, 0, OLD.size() - 1)
	seize(g, host, OLD[k][0], -1, 7, k)

static func _teach(g: Dictionary, j: Dictionary, t: Dictionary) -> void:
	var d := Person.find(g, j.teach)
	if d.is_empty(): return
	var p: Dictionary = t.person
	var best: String = d.skills.keys().reduce(func(a: String, b: String) -> String: return a if p.skills.get(a, 0.0) - d.skills[a] >= p.skills.get(b, 0.0) - d.skills[b] else b)
	if p.skills.get(best, 0.0) > d.skills[best]: Person.learn(d, best, 4.0)
	d.insight = minf(100, d.insight + 2.0)

# --- signs ---

static func _sign(g: Dictionary, d: Dictionary) -> void:
	var kinds := ["hand", "song", "words", "mirror", "cup"]
	if Beasts.all(g): kinds.append("beast")
	var last: String = g.husk.clues[-1].kind if g.husk.clues else ""
	var kind: String = Rng.pick(g, kinds.filter(func(k: String) -> bool: return k != last))
	var others: Array = Person.folk(g).filter(func(o: Dictionary) -> bool: return o.id != d.id)
	var names := [d]
	var most := mini(3, others.size())
	while names.size() <= most:
		var o: Dictionary = Rng.pick(g, others)
		others.erase(o)
		names.append(o)
	names.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.id < b.id)
	var list := Region.names(names)
	var text: String = {
		"hand": "Someone signed for the rice in a hand nobody has used for three hundred years. On duty were: %s.",
		"song": "A tune was heard from the bath house that no living person knows. These were bathing: %s.",
		"words": "Someone paid a pedlar in coins of a dynasty that has fallen. He remembers these faces: %s.",
		"mirror": "The mirror by the stairs has been turned to the wall. These sleep on that floor: %s.",
		"cup": "Somebody at table reached for the cup with the wrong hand, and hid it. At table were: %s.",
		"beast": "The beasts went quiet, all at once, when these walked by: %s.",
	}[kind] % list
	g.husk.clues.append({"t": g.time, "kind": kind, "text": text, "ids": names.map(func(o: Dictionary) -> int: return o.id)})
	Sim.say(g, text, "bad")

static func astir(g: Dictionary) -> bool:
	return not g.husk.clues.is_empty()

static func suspects(g: Dictionary) -> Array:
	if g.husk.clues.is_empty(): return []
	return Person.everyone(g).filter(func(d: Dictionary) -> bool: return not d.id in g.husk.cleared and not openly(d) and g.husk.clues.all(func(c: Dictionary) -> bool: return d.id in c.ids))

## A friend asks about something only the two of them could know.
static func ask(g: Dictionary, id: int) -> String:
	var d := Person.find(g, id)
	if d.is_empty() or g.husk.asked.has(id): return ""
	var o := Demonic.closest(g, d)
	if o.is_empty(): return ""
	var doubt := Rng.chance(g, 0.8 if hidden(d) else 0.1)
	var said: String = Rng.pick(g, ["I asked about the summer of the flood. They said it was a lovely summer.", "They laughed at the right place, master, and a moment too late.", "They did not know the name of my dog. They named my dog."] if doubt else ["They still owe me two coins, and still deny it. It is them.", "They finished the joke before I did.", "They remembered the soup. Nobody could invent that soup."])
	g.husk.asked[id] = {"by": o.id, "text": said, "doubt": doubt}
	return said

## The soul mirror 照魂镜 cannot be wrong, but it has to rest.
static func mirror_problem(g: Dictionary) -> String:
	if g.time < g.husk.mirror: return "The mirror is clouded for %d hours" % ceili((g.husk.mirror - g.time) / float(Data.HOUR))
	if not Sim.can_afford(g, MIRROR): return "Needs %s" % Sim.cost_text(MIRROR)
	return ""

static func mirror(g: Dictionary, id: int) -> bool:
	var d := Person.find(g, id)
	if d.is_empty() or mirror_problem(g): return false
	Sim.pay(g, MIRROR)
	g.husk.mirror = g.time + int(1.5 * Data.DAY)
	if hidden(d):
		g.husk.sure = id
		Sim.say(g, "%s walked past the soul mirror. The face in it was older, and looked back." % d.name, "bad", id)
	else:
		if not id in g.husk.cleared: g.husk.cleared.append(id)
		Sim.say(g, "%s walked past the soul mirror, and stopped to fix their hair. It is them." % d.name, "good")
	return true

static func confront(g: Dictionary, id: int) -> bool:
	var d := Person.find(g, id)
	if d.is_empty() or g.event: return false
	if on(d):
		if hidden(d):
			d.seized.known = true
			_forget(g)
			Sim.say(g, "The person who answered to %s's name put down the broom, and stood up straighter than %s ever did." % [d.name, Lives.short(d)], "bad", id)
		g.event = {"id": "soul", "tale": "caught", "who": id}
		return true
	Lives.loyalty(g, d, -12, "The master asked me who I really was")
	Person.feel(g, d, "Taken for a ghost", -9, 4)
	if not id in g.husk.cleared: g.husk.cleared.append(id)
	Sim.say(g, "It was %s all along, and they were hurt to be asked." % d.name, "bad", id)
	return true

# --- settling it ---

static func drive_odds(g: Dictionary, d: Dictionary) -> int:
	var o := Demonic.closest(g, d)
	return clampi(roundi(62 + maxf(0, d.bonds.get(o.get("id", -1), 0.0)) * 0.3 + Stats.edge(d, "will") * 2 - d.seized.hold * 0.55 - d.seized.stage), 8, 92)

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	if e.tale == "slip":
		var t := Souls.find(g, e.t)
		if t.is_empty(): return {"title": "A cold wind", "text": "It is gone before anyone can name it.", "options": [["Continue", "", true]]}
		var it := treasure(g, t.id)
		var n: String = t.name.get_slice(" ", 1)
		return {"title": "Something bright came out of the ruin", "text": "It is no bigger than a thumb, it has %s's face, and it is very angry about all of this. A soul this strong does not have to go. It cannot stay out in the wind for long, either." % t.name,
			"options": [["Shelter it in %s" % (it.name if it else "a soul jar"), "It drank their blood once, and opens for them. No cost" if it else "Lose %s. It has to be fed, and may be given a new body" % Sim.cost_text(JAR), not it.is_empty() or Sim.can_afford(g, JAR)],
				["Let %s go on" % n, "Their peace +30, and they may be born again sooner", true]]}
	var d := Person.any(g, e.get("who", -1))
	if d.is_empty() or not on(d): return {"title": "Nobody else is there", "text": "Only %s, looking puzzled." % d.get("name", "a draught"), "options": [["Continue", "", true]]}
	var s: Dictionary = d.seized
	var own := Souls.find(g, s.own)
	var n := Lives.short(d)
	var text: String = "“I was so cold,” says %s, with %s's mouth. “You stopped coming to talk to me. I only meant to get warm.”" % [s.name, n] if own else "“%s,” they say, and bow a little too correctly. “I %s. I have been in %s since. You would not believe how good soup is.”" % [s.name, OLD[s.old][1], OLD[s.old][2]]
	return {"title": "Who is in there", "text": text,
		"options": [["Drive it out, tonight", "%d%%: %s is free%s. Otherwise: it digs in deeper, and %s is hurt" % [drive_odds(g, d), n, ", and the soul goes back into a jar" if own else " and insight +20", n], g.time - s.tried >= Data.DAY, "Everyone has lost their voice. Tomorrow"],
			["Offer it a body of its own", "Lose %s. %s is free at once, and %s joins us in a lotus body" % [Sim.cost_text(BODY), n, s.name], Sim.can_afford(g, BODY)],
			["Let the two of them share", "It teaches us 2 torn pages and stays. %s hits 18%% harder, and their friends' mood -10" % n if Laws.lost(g) else "Everyone's insight +8, and it stays. %s hits 18%% harder, and their friends' mood -10" % n, not s.allowed, "They share already"],
			["Say nothing more tonight", "It keeps its hold on them" if s.allowed else "Its hold grows by the hour", true]]}

static func choose(g: Dictionary, i: int) -> void:
	var v := view(g)
	if i < 0 or i >= v.options.size() or not v.options[i][2]: return
	var e: Dictionary = g.event
	g.event = {}
	if v.options.size() < 2: return
	if e.tale == "slip":
		var t := Souls.find(g, e.t)
		if i == 0:
			if treasure(g, t.id).is_empty(): Sim.pay(g, JAR)
			_keep(g, t, 80.0)
			Sim.say(g, "%s is in there now, and has opinions about the housekeeping." % t.name, "good")
		else:
			release(g, t.id)
			Sim.say(g, "The little light went once around the yard, and up." , "info")
		return
	var d := Person.any(g, e.who)
	var s: Dictionary = d.seized
	var own := Souls.find(g, s.own)
	match i:
		0:
			s.tried = g.time
			if not Rng.chance(g, drive_odds(g, d) / 100.0):
				s.hold = minf(99, s.hold + 18)
				s.allowed = false
				d.hp = maxf(4, d.hp * 0.5)
				Sim.say(g, "They burned incense and shouted until dawn. %s is still in there, and so is %s." % [Lives.short(d), s.name], "bad", d.id)
				return
			_free(g, d)
			d.insight = minf(100, d.insight + 20)
			if own: _keep(g, own, 45.0)
			Sim.say(g, "It left through the window, with a sound like a cork. %s asked what day it was." % d.name, "good", d.id)
		1:
			Sim.pay(g, BODY)
			_free(g, d)
			if own: rise(g, own)
			else: _guest(g, s)
		2:
			s.allowed = true
			if Laws.lost(g): Laws.page(g, 2)
			else: for o: Dictionary in g.disciples: o.insight = minf(100, o.insight + 8)
			for o: Dictionary in g.disciples: if o.id != d.id and d.bonds.get(o.id, 0.0) >= 25: Person.feel(g, o, "Someone else looks out of %s's eyes" % Lives.short(d), -10, 8)
			Sim.say(g, "%s and %s have divided the day between them. Mornings are the difficult part." % [d.name, s.name], "info", d.id)

static func _free(g: Dictionary, d: Dictionary) -> void:
	d.erase("seized")
	g.husk.freed += 1
	d.hp = maxf(4, d.hp * 0.7)
	Mind.remember(g, d, "saved", "I was under the water, and somebody called my name", 9)
	Lives.loyalty(g, d, 12, "They noticed that it was not me")
	var o := Demonic.closest(g, d)
	if o: Person.change_bond(g, d, o, 15)

## An old ghost with new hands.
static func _guest(g: Dictionary, s: Dictionary) -> void:
	var p := Person.create(g, Vector2(World.center(g)))
	p.name = s.name
	var best: int = g.disciples.reduce(func(v: int, d: Dictionary) -> int: return maxi(v, d.stage), 1)
	Admission.season(p, clampi(best, 1, 6))
	p.traits = [p.traits[0], "lotusborn"]
	for k: String in ["qisense", "lore", "arts", "combat"]: p.skills[k] = maxf(p.skills[k], 11)
	p.insight = 45.0
	p.loyal = 48.0
	p.born = g.time - 22 * Data.YEAR
	Arts.tally(g, p)
	p.hp = Person.max_hp(p)
	g.disciples.append(p)
	g.husk.bodies += 1
	g.fx.append({"kind": "rise", "pos": p.pos, "who": p.id, "el": "wood", "big": true})
	Sim.say(g, "%s has hands again, and has spent the morning touching things. They have asked for a robe like everyone else's." % p.name, "good", p.id)
