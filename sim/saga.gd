class_name Saga
## Stories that take years: people who left and come back changed, children who find letters, and debts of blood
## handed from parent to child.

const MOST := 5
const LINES := {
	"wages": "You paid in promises. I have brought you some back.", "forgot": "You could not remember my name at the end. You will now.",
	"passed": "Tell the one who got my place that I have come to look at it.", "plain": "I counted the steps on the way down. There are fewer than I thought.",
}

# --- those who leave ---

static func _why(d: Dictionary) -> String:
	for n: Array in d.notes:
		var t: String = n[0]
		if n[1] >= 0: continue
		if t.contains("wages"): return "wages"
		if t.contains("forgotten") or t.contains("forgot"): return "forgot"
		if t.contains("heir") or t.contains("Passed") or t.contains("rank"): return "passed"
	return "plain"

## Called just before someone goes. mood: "foe" for those who left angry, "friend" for those who left well.
static func leave(g: Dictionary, d: Dictionary, sect: String, mood: String) -> void:
	if g.exiles.size() >= MOST or d.get("spouse", false): return
	# Those who go in anger with nowhere to go hear the bell.
	if mood == "foe" and not sect: sect = Demonic.sect(g)
	var p := d.duplicate(true)
	for k: Array in [["task", {}], ["job", {}], ["gear", {}], ["bag", []], ["mission", -1], ["partner", -1], ["master", -1], ["student", -1], ["feud", -1], ["heart", -1], ["oath", {}], ["downed", false], ["hall", ""], ["packing", 0], ["demon", 0.0], ["despair", 0]]: p[k[0]] = k[1]
	g.exiles.append({"id": d.id, "person": p, "sect": sect, "mood": mood, "why": _why(d), "since": g.time, "at": g.time + Rng.i(g, 9, 20) * Data.DAY, "state": "away", "times": 0, "flags": Flags.marks(g), "form": g.battle.form})

static func find(g: Dictionary, id: int) -> Dictionary:
	for x: Dictionary in g.exiles: if x.id == id: return x
	return {}

static func _friend(g: Dictionary, x: Dictionary) -> Dictionary:
	var best := {}
	for o: Dictionary in Person.folk(g):
		var v: float = x.person.bonds.get(o.id, 0.0)
		if v > 0 and (best.is_empty() or v > x.person.bonds.get(best.id, 0.0)): best = o
	if best.is_empty() and Person.folk(g): best = Person.folk(g).reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if Mind.temper(a).social >= Mind.temper(b).social else b)
	# When everybody else has gone, the master goes down in person.
	if best.is_empty() and g.disciples: best = g.disciples[0]
	return best

static func _strongest(g: Dictionary) -> Dictionary:
	return g.disciples.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if Person.might(a) >= Person.might(b) else b) if g.disciples else {}

## They come home as they are now: older, stronger, and with their own memories of us.
static func _home(g: Dictionary, x: Dictionary, loyal: float) -> void:
	var d: Dictionary = x.person
	g.exiles.erase(x)
	d.erase("spouse")
	if Demonic.on(d): d.fell.merge({"depth": 40.0, "known": true, "allowed": false}, true)
	d.loyal = loyal
	d.mood = 55.0
	d.moodlets = []
	d.hp = Person.max_hp(d)
	d.food = 70.0
	d.rest = 70.0
	d.pos = Vector2(World.center(g))
	d.heard = g.time
	d.roamed = g.time
	d.wish = {}
	for o: Dictionary in Person.everyone(g): if d.bonds.has(o.id): o.bonds[d.id] = d.bonds[o.id]
	for id: int in d.bonds.keys(): if Person.any(g, id).is_empty(): d.bonds.erase(id)
	g.disciples.append(d)
	Arts.tally(g, d)
	Mind.remember(g, d, "home", "I came back up the steps, and someone had kept my cup", 9)
	Sim.say(g, "%s has come home." % d.name, "good", d.id)

# --- time passing ---

static func daily(g: Dictionary) -> void:
	var best: int = Person.everyone(g).reduce(func(v: int, d: Dictionary) -> int: return maxi(v, d.stage), 0)
	for x: Dictionary in g.exiles:
		if x.state != "away": continue
		var d: Dictionary = x.person
		# Anger is a good teacher, up to a point.
		if int((g.time - x.since) / float(Data.DAY)) % 5 == 4 and d.stage < mini(8, best + 1):
			d.stage += 1
			if not d.law: d.law = Steward.best_law(d)
		d.skills.combat = minf(20, d.skills.combat + 0.25)
	if g.goal < 4: return
	if _caught(g): return
	if _busy(g): return
	for x: Dictionary in g.exiles:
		if x.state != "away" or g.time < x.at: continue
		if x.mood == "foe" and x.sect and x.times < (2 if x.sect == Demonic.sect(g) else 1) and not g.raid_warned and Rng.chance(g, 0.8 if x.sect == Demonic.sect(g) else 0.45):
			_lead(g, x)
			return
		x.times += 1
		g.returned += 1
		g.event = {"id": "saga", "tale": "friend" if x.mood == "friend" else "foe", "x": x.id, "recruit": x.person}
		return
	if _letters(g): return
	_vows(g)
	if g.event or g.exiles.size() >= 2 or Person.folk(g).size() < 5 or g.time < g.next_leave or not Rng.chance(g, 0.08): return
	var restless: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return d.stage >= 1 and d.stage < 6 and d.job.is_empty() and d.partner < 0 and d.mission < 0 and not d.get("spouse", false) and d.id != g.me.heir and (Mind.temper(d).curious > 0.55 or d.traits.has("proud")))
	if restless.is_empty(): return
	g.next_leave = g.time + Rng.i(g, 15, 26) * Data.DAY
	Tales.begin(g, ["wander"], {"who": Rng.pick(g, restless).id})

static func _busy(g: Dictionary) -> bool:
	return not (g.event.is_empty() and g.enemies.is_empty() and g.trib.is_empty() and g.bout.is_empty()) or g.disciples.is_empty() or Events.breath(g)

## They come at the head of someone else's fighters.
static func _lead(g: Dictionary, x: Dictionary) -> void:
	x.state = "march"
	x.times += 1
	g.raid_kind = "rival"
	g.raid_sect = x.sect
	g.next_raid = g.time + int(1.4 * Data.DAY)
	Sim.say(g, "A letter nailed to the gate, in a hand we know. %s is coming back, and not alone. “%s”" % [x.person.name, LINES[x.why]], "bad")
	if Flags.told(g, x.sect, x.get("flags", [])): Sim.say(g, "%s helped to plant our flags, and knows where they stand. Flags moved since then will surprise them." % x.person.name, "bad")
	# Nor have they forgotten how we like to stand.
	if x.get("form", ""):
		var st: Dictionary = g.sects[x.sect]
		if not st.has("seen"): st.seen = {}
		st.seen[x.form] = st.seen.get(x.form, 0.0) + 1.5

static func leader(g: Dictionary) -> Dictionary:
	for x: Dictionary in g.exiles: if x.state == "march" and x.sect == g.raid_sect: return x
	return {}

## The raid is over and they were not caught.
static func scattered(g: Dictionary) -> void:
	for x: Dictionary in g.exiles:
		if x.state != "march": continue
		x.state = "away"
		x.at = g.time + Rng.i(g, 10, 18) * Data.DAY

static func down(g: Dictionary, id: int) -> void:
	var x := find(g, id)
	if x: x.state = "caught"

static func _caught(g: Dictionary) -> bool:
	if _busy(g): return false
	for x: Dictionary in g.exiles:
		if x.state != "caught": continue
		g.returned += 1
		g.event = {"id": "saga", "tale": "caught", "x": x.id, "recruit": x.person}
		return true
	return false

# --- letters found ---

## A child of the master's, old enough to read, and something hidden to read about.
static func _letters(g: Dictionary) -> bool:
	var h := {}
	for y: Dictionary in Master.with(g, "lover"): if y.secret: h = y
	if h.is_empty() or Master.with(g, "married").is_empty(): return false
	for c: Dictionary in g.children + Person.folk(g):
		if not c.get("mine", false) or c.has("since") and g.time - c.since < 9 * Data.DAY: continue
		if c.get("knows", 0):
			# Keeping a parent's secret is heavy.
			c.demon = minf(90, c.demon + 2.0)
			if Rng.chance(g, 0.04):
				c.knows = 0
				Lives.loyalty(g, c, -14, "I kept your secret for years")
				_tell(g, h)
				return true
			continue
		if not Rng.chance(g, 0.1): continue
		g.event = {"id": "saga", "tale": "letters", "who": c.id, "child": c.id, "other": h.who}
		return true
	return false

static func _young(g: Dictionary, id: int) -> Dictionary:
	for c: Dictionary in g.children: if c.id == id: return c
	return Person.any(g, id)

static func _tell(g: Dictionary, h: Dictionary) -> void:
	var home := Master.with(g, "married")
	if home and Master.heart(g, h.who): g.event = {"id": "found", "who": home[0].who, "other": h.who}

# --- debts of blood ---

## Called when someone dies: whoever they were at odds with is remembered by their children.
static func bury(g: Dictionary, d: Dictionary) -> void:
	var foe: int = d.feud
	if foe < 0:
		for m: Dictionary in d.mem: if m.kind == "slight" and m.with >= 0 and m.val <= -5: foe = m.with
	# If they had already inherited a debt, their children inherit it from them.
	for v: Dictionary in g.vows.duplicate():
		if v.child == d.id:
			if foe < 0: foe = v.foe
			g.vows.erase(v)
		elif v.foe == d.id:
			var theirs: Array = (g.children + Person.everyone(g)).filter(func(c: Dictionary) -> bool: return d.id in c.parents)
			if theirs: v.foe = theirs[0].id
			else: g.vows.erase(v)
	if foe < 0: return
	for c: Dictionary in g.children + Person.everyone(g):
		if not d.id in c.parents or c.id == foe: continue
		g.vows.append({"child": c.id, "foe": foe, "of": d.name, "at": g.time + Rng.i(g, 3, 9) * Data.DAY})
		return

static func _vows(g: Dictionary) -> void:
	for v: Dictionary in g.vows.duplicate():
		if g.time < v.at: continue
		if v.child < 0:
			# Someone from outside, whose parent we broke.
			g.vows.erase(v)
			var s := Person.create(g, Vector2(World.center(g)))
			s.name = "%s %s" % [v.of.get_slice(" ", 0), Lives.short(s)]
			Admission.season(s, clampi(v.get("stage", 3), 1, 6))
			s.skills.combat = 9.0
			g.event = {"id": "saga", "tale": "stranger", "of": v.of, "sect": "", "recruit": s}
			return
		var c := Person.find(g, v.child)
		var foe := Person.find(g, v.foe)
		if _young(g, v.child).is_empty() or Person.any(g, v.foe).is_empty() and _young(g, v.foe).is_empty():
			g.vows.erase(v)
			continue
		if c.is_empty() or foe.is_empty() or c.downed or foe.downed or not Rng.chance(g, 0.3): continue
		g.vows.erase(v)
		g.event = {"id": "saga", "tale": "vow", "who": c.id, "other": foe.id, "of": v.of}
		return

# --- what the master sees and chooses ---

static func _pct(g: Dictionary, what: String) -> int:
	var e: Dictionary = g.event
	var x := find(g, e.get("x", -1))
	match what:
		"talk":
			var f := _friend(g, x)
			return clampi(roundi(22 + x.person.bonds.get(f.id, 0.0) * 0.5 + Mind.temper(f).social * 18 - (10 if x.why == "passed" else 0)), 8, 85)
		"fight": return clampi(roundi(50 + (Person.might(_strongest(g)) / maxf(1, Person.might(x.person if x else e.recruit)) - 1) * 55), 8, 94)
		"robe": return clampi(roundi(38 + g.virtue * 0.25 + (12 if x.why == "plain" else 0) + x.person.bonds.get(_friend(g, x).get("id", -1), 0.0) * 0.25), 10, 88)
		"stay": return clampi(roundi(35 + g.fame * 0.2 + x.person.bonds.get(_friend(g, x).get("id", -1), 0.0) * 0.3), 15, 85)
		"hush": return clampi(roundi(_young(g, e.child).loyal * 0.8 + 8), 10, 85)
		"story": return clampi(roundi(18 + Person.any(g, e.who).insight * 0.25 + Person.any(g, e.who).loyal * 0.4 + (12 if Person.any(g, e.who).traits.has("serene") else 0)), 8, 88)
		"grave": return clampi(roundi(32 + g.virtue * 0.4), 8, 85)
	return 50

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	var x := find(g, e.get("x", -1))
	var p: Dictionary = x.get("person", {})
	var n: String = Lives.short(p) if p else ""
	var top: String = Lives.short(_strongest(g))
	var realm: String = Cultivation.title(p) if p else ""
	match e.tale:
		"foe":
			var f := Lives.short(_friend(g, x))
			return {"title": "A face from the old days", "text": "%s is standing at the gate%s. %s now, and thinner. “%s”" % [p.name, " in the colours of the %s" % Sects.ALL[x.sect].name if x.sect else "", realm, LINES[x.why]],
				"options": [["Send %s down to talk" % f, "%d%%: %s comes home. Otherwise: they will be back with fighters" % [_pct(g, "talk"), n], true],
					["%s will answer" % top, "%d%%: they leave for good, fame +3. Otherwise: %s is badly hurt, fame -4" % [_pct(g, "fight"), top], true],
					["Pay what we owed, and say so", "Lose 10 spirit stones. They leave in peace, everyone's mood +3", g.stock.spirit >= 10], ["Shut the gate", "They will be back with fighters", true]]}
		"friend":
			return {"title": "Someone has kept the key", "text": "%s let themselves in by the kitchen, the way they always did. %s, with a pack on their back and a great many stories." % [p.name, realm],
				"options": [["Lay an extra place", "Lose 6 rice. Everyone's mood +9, everyone's insight +8", g.stock.rice >= 6], ["Ask them to stay for good", "%d%%: %s comes home. Otherwise: they leave in the morning, smiling" % [_pct(g, "stay"), n], Admission.free_beds(g) > 0], ["Ask what is in the pack", "Gain 12 spirit stones, 8 ore. Learn of 2 places", true]]}
		"caught":
			return {"title": "On their knees in the yard", "text": "%s led them here, and was still standing when the others ran. Now they are looking at the paving they once laid. Nobody wants to be the one to speak first." % p.name,
				"options": [["Give them back their robe", "%d%%: %s comes home. Otherwise: they run, and will return" % [_pct(g, "robe"), n], true], ["Open the gate and let them walk", "The world hears of it: name +8, everyone's mood +4. They will not raise a hand to us again", true], ["Break their cultivation", "They will never return, but someone may, one day. Name -10, everyone's mood -6, fame +4", true]]}
		"letters":
			var c := _young(g, e.child)
			var o := Master.them(g, Master.heart(g, e.other)) if Master.heart(g, e.other) else {}
			var who: String = Lives.short(o) if o else "someone"
			return {"title": "Found in the lining of a coat", "text": "%s has your letters to %s. They have not been crying, or not lately. They want to know who else in this house can read." % [c.name, who],
				"options": [["Ask them to keep it between you", "%d%%: they do, and it weighs on them. Otherwise: they tell the table" % _pct(g, "hush"), true], ["Tell the truth at supper", "%s's loyalty +5. Your marriage hears it from you" % Lives.short(c), true], ["End it with %s tonight" % who, "%s's loyalty +10. %s will not forgive you" % [Lives.short(c), who], true]]}
		"vow":
			var c := Person.any(g, e.who)
			var o := Person.any(g, e.other)
			return {"title": "A sword under the bed", "text": "%s has kept something of %s's since they were small enough to hide behind the stove. This morning they laid it on the table in front of %s, and waited." % [c.name, e.of, o.name],
				"options": [["Let it be settled at dawn", "They fight. The loser is badly hurt, and the debt is paid", true], ["Tell them how it really was", "%d%%: they put it down, bond +45, both insight +12. Otherwise: a feud" % _pct(g, "story"), true], ["Send %s to another house for a few years" % Lives.short(c), "%s leaves as a friend, and may come back" % Lives.short(c), true]]}
		"stranger":
			return {"title": "Whose child is this", "text": "%s has %s's eyes, which is the last thing you expected to see again. “You broke my parent's hands. I have come to see yours.”" % [e.recruit.name, e.of.get_slice(" ", 1)],
				"options": [["%s will answer" % top, "%d%%: they leave with their life. Otherwise: %s is badly hurt, fame -4" % [_pct(g, "fight"), top], true], ["Show them everything, and ask them to stay", "%d%%: gain a disciple, name +5. Otherwise: they leave, everyone's mood -5" % _pct(g, "grave"), Admission.free_beds(g) > 0], ["Kneel", "Fame -6, name +6. They go home with nothing to hate", true]]}
	return {"title": "", "text": "", "options": [["Continue", "", true]]}

static func choose(g: Dictionary, i: int) -> void:
	var v := view(g)
	if i < 0 or i >= v.options.size() or not v.options[i][2]: return
	var e: Dictionary = g.event
	var x := find(g, e.get("x", -1))
	var ok := false
	var keys: Array = {"foe": ["talk", "fight"], "friend": ["", "stay"], "caught": ["robe"], "letters": ["hush"], "vow": ["", "story"], "stranger": ["fight", "grave"]}[e.tale]
	var key: String = keys[i] if i < keys.size() else ""
	if key: ok = Rng.chance(g, _pct(g, key) / 100.0)
	g.event = {}
	var mood := func(text: String, by: int) -> void: for o: Dictionary in Person.everyone(g): Person.feel(g, o, text, by, 3)
	var beaten := func(who: String) -> void:
		var d := _strongest(g)
		d.hp = maxf(4, d.hp * 0.4)
		g.fame = maxi(0, g.fame - 4)
		Mind.remember(g, d, "slight", "%s beat me at our own gate" % who, -7)
		Sim.say(g, "%s was beaten at our own gate by %s." % [d.name, who], "bad", d.id)
	match e.tale:
		"foe":
			if i == 0 and ok: _home(g, x, 55)
			elif i == 1 and ok:
				g.exiles.erase(x)
				g.fame += 3
				Sim.say(g, "%s went down the mountain without looking back. That is the end of it." % x.person.name, "good")
			elif i == 2:
				g.stock.spirit -= 10
				g.exiles.erase(x)
				mood.call("An old debt was paid", 3)
			else:
				if i == 1: beaten.call(x.person.name)
				if x.sect and x.times < 3: _lead(g, x)
				else: g.exiles.erase(x)
		"friend":
			if i == 1 and ok: _home(g, x, 78)
			else:
				g.exiles.erase(x)
				if i == 0:
					g.stock.rice -= 6
					mood.call("An old friend at the table", 9)
					for o: Dictionary in g.disciples: o.insight = minf(100, o.insight + 8)
				elif i == 2:
					g.stock.spirit += 12
					g.stock.ore += 8
					Region.reveal(g, 2)
				else: Sim.say(g, "%s left at first light, and had already swept the step." % x.person.name, "info")
		"caught":
			if i == 0 and ok: _home(g, x, 60)
			elif i == 0:
				x.state = "away"
				x.at = g.time + Rng.i(g, 12, 20) * Data.DAY
				x.mood = "foe"
				Sim.say(g, "%s was gone before the robe was folded." % x.person.name, "bad")
			elif i == 1:
				g.exiles.erase(x)
				g.virtue = minf(100, g.virtue + 8)
				mood.call("The master let them go", 4)
			else:
				g.exiles.erase(x)
				g.virtue = maxf(-100, g.virtue - 10)
				g.fame += 4
				mood.call("We heard it from the yard", -6)
				g.vows.append({"child": -1, "foe": -1, "of": x.person.name, "stage": x.person.stage, "at": g.time + Rng.i(g, 18, 35) * Data.DAY})
		"letters":
			var c := _young(g, e.child)
			var h := Master.heart(g, e.other)
			if c.is_empty() or h.is_empty(): return
			if i == 0 and ok:
				c.knows = 1
				Lives.loyalty(g, c, -5, "The master asked me to lie")
			elif i == 2:
				Lives.loyalty(g, c, 10, "The master did the right thing")
				Master._part(g, h, "The master chose their family")
			else:
				Lives.loyalty(g, c, 5 if i == 1 else -12, "The master told the truth" if i == 1 else "The master asked me to lie")
				_tell(g, h)
		"vow":
			var c := Person.any(g, e.who)
			var o := Person.any(g, e.other)
			if c.is_empty() or o.is_empty(): return
			if i == 0:
				Lives.duel(g, c, o, true)
				for d: Dictionary in [c, o]: d.feud = -1
				Person.change_bond(g, c, o, maxf(0, -c.bonds.get(o.id, 0.0)))
			elif i == 1 and ok:
				Person.change_bond(g, c, o, 45)
				for d: Dictionary in [c, o]: d.insight = minf(100, d.insight + 12)
				Mind.remember(g, c, "peace", "%s told me how it really was" % Lives.short(o), 8, o.id)
				Sim.say(g, "%s and %s sat until dark, and then ate together." % [c.name, o.name], "good", c.id)
			elif i == 1:
				Person.change_bond(g, c, o, -60)
				if c.feud < 0 and o.feud < 0:
					c.feud = o.id
					o.feud = c.id
				Sim.say(g, "%s did not believe a word of it. It is a feud now." % c.name, "bad", c.id)
			else:
				leave(g, c, "", "friend")
				Sim.say(g, "%s left for a few years, with a letter of introduction and a very small bag." % c.name, "info")
				Person.remove(g, c, false)
		"stranger":
			if i == 0 and not ok: beaten.call(e.recruit.name)
			elif i == 1 and ok:
				g.virtue = minf(100, g.virtue + 5)
				Admission.join(g, e.recruit)
			elif i == 1: mood.call("They spat on the step", -5)
			elif i == 2:
				g.fame = maxi(0, g.fame - 6)
				g.virtue = minf(100, g.virtue + 6)
