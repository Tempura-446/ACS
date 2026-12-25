class_name Mind
## How a disciple thinks: temperament, memories, a daily wish, and weighing every option against them.

const KEEP := 24
const SOCIAL := ["chat", "spar", "teach"]
const LEISURE := ["chat", "spar", "teach", "visit", "mourn", "wander"]
const AMBITION_JOB := {"ascend": "meditate", "alchemist": "alchemy", "slayer": "train", "friend": "chat", "scholar": "study"}

## Topic: pairs of [first line, answer]. {o} the listener, {s} the speaker, {x} a third person, {m} a memory.
const LINES := {
	"small": [["The mist is late today.", "It is waiting for you to sweep."], ["Did you hear the pines last night?", "I thought that was you snoring."], ["My tea has gone cold again.", "Then drink it before you talk."], ["One more step on that stair and I leave.", "You say that every morning."]],
	"rain": [["Rain on new tiles. I like that sound.", "Ask me again when the roof leaks."], ["The rice will be glad of this.", "My socks are not."]],
	"snow": [["Even the crows look cold.", "Circulate your Qi, then."]],
	"hungry": [["I dreamt of dumplings.", "We all did. You talk in your sleep."], ["Is it rice again?", "Be glad it is rice."]],
	"ambition": [["I know what I want from this mountain.", "Then stop telling me and go and get it."], ["Do you think I can do it, {o}?", "Ask the mountain. It likes you."], ["I got a little further today.", "I saw. Keep going."]],
	"praise": [["{x} has been good to me.", "I will remember that."], ["You should sit with {x} sometime.", "Perhaps I misjudged them."]],
	"complain": [["{x} looked straight through me.", "I had noticed that too."], ["Do not trust {x} with the good teapot.", "What did they do?"]],
	"past": [["I still think about it: {m}.", "So do I."], ["Remember? {m}.", "How could I forget."]],
	"grief": [["The steps are quieter now.", "Sit with me a while."], ["I set out one bowl too many.", "Leave it there tonight."]],
	"warning": [["Something is coming up the valley.", "Then keep your blade close."], ["Sleep near the tower tonight.", "I was not going to sleep."]],
	"mend": [["I spoke badly to you, {o}.", "So did I. Sit down."], ["Can we begin again?", "Bring tea next time, and yes."]],
	"cheer": [["You have been quiet, {o}.", "Not so quiet, now you are here."], ["Come. The view is better than the worry.", "You are a stubborn friend."]],
	"cold": [["You are standing in my light.", "The sun is not yours."], ["I have nothing to say to you.", "And yet here you are."]],
	"journey": [["The road goes much further than I thought.", "Tell me all of it."]],
	"teach": [["Breathe lower. Lower. There.", "Oh. Oh, I see."], ["Do not push the Qi. Invite it.", "It is a very shy guest."]],
	"spar": [["Mind your left side.", "Mind your own!"], ["Again.", "You are enjoying this."]],
}

## Four leanings from 0 to 1. They never change, so they are worked out rather than stored.
static func temper(d: Dictionary) -> Dictionary:
	var h := absi(hash(int(d.look) * 31 + 7))
	var t := {"social": (h % 100) / 100.0, "brave": (h / 100 % 100) / 100.0, "driven": (h / 10000 % 100) / 100.0, "curious": (h / 1000000 % 100) / 100.0}
	for x: Array in [["warm", "social", 0.3], ["proud", "social", -0.25], ["timid", "brave", -0.5], ["reckless", "brave", 0.4], ["diligent", "driven", 0.4], ["dreamer", "driven", -0.3], ["curious", "curious", 0.4], ["serene", "social", 0.1]]:
		if d.traits.has(x[0]): t[x[1]] = clampf(t[x[1]] + x[2], 0, 1)
	return t

static func temper_text(d: Dictionary) -> String:
	var t := temper(d)
	var out := []
	for x: Array in [["social", "seeks company", "keeps to themselves"], ["brave", "stands their ground", "backs away when hurt"], ["driven", "loses track of time at work", "needs time off"], ["curious", "wanders far", "stays close to home"]]:
		if t[x[0]] > 0.62: out.append(x[1])
		elif t[x[0]] < 0.38: out.append(x[2])
	if out.is_empty(): return "Even-tempered."
	var s := ", ".join(out)
	return s[0].to_upper() + s.substr(1) + "."

# --- memory ---

## Strong memories last, faint ones are forgotten first. `val` is how good or bad it felt, -10 to 10.
static func remember(g: Dictionary, d: Dictionary, kind: String, text: String, val: float, with := -1) -> void:
	for m: Dictionary in d.mem:
		if m.text == text:
			m.t = g.time
			m.val = clampf(m.val + val * 0.3, -10, 10)
			return
	d.mem.append({"t": g.time, "kind": kind, "text": text, "val": val, "with": with})
	if d.mem.size() <= KEEP: return
	var faint: Dictionary = d.mem[0]
	for m: Dictionary in d.mem:
		if weight(g, m) < weight(g, faint): faint = m
	d.mem.erase(faint)

static func weight(g: Dictionary, m: Dictionary) -> float:
	return absf(m.val) * exp(-(g.time - m.t) / float(Data.DAY) / 12.0)

## What someone feels about another: their bond, coloured by what they remember.
static func feeling(g: Dictionary, d: Dictionary, o: Dictionary) -> float:
	var v: float = d.bonds.get(o.id, 0.0)
	for m: Dictionary in d.mem:
		if m.with == o.id: v += signf(m.val) * weight(g, m)
	return v

static func strongest(g: Dictionary, d: Dictionary, n: int) -> Array:
	var all: Array = d.mem.duplicate()
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return weight(g, a) > weight(g, b))
	return all.slice(0, n)

# --- wishes ---

## Once a day everyone wakes with something they would like to do.
static func hourly(g: Dictionary, d: Dictionary) -> void:
	if d.wish and d.wish.until > g.time: return
	d.wish = {}
	if d.downed: return
	var t := temper(d)
	var picks := []
	for o: Dictionary in g.disciples:
		if o.id == d.id: continue
		var f := feeling(g, d, o)
		var first: String = o.name.get_slice(" ", 1)
		if o.mood < 35 and f > 15: picks.append(["cheer", o.id, "Cheer up %s" % first, 3.0 + t.social])
		elif f <= -25 and (t.social > 0.55 or d.traits.has("serene")): picks.append(["mend", o.id, "Make peace with %s" % first, 1.6])
		elif f > -10 and f < 40: picks.append(["chat", o.id, "Get to know %s" % first, t.social * (2.0 if d.ambition == "friend" and not d.ambition_done else 1.0)])
		if t.brave > 0.6 and f > -20: picks.append(["spar", o.id, "Test %s with a practice blade" % first, t.brave * 0.6])
		if d.stage >= 2 and o.stage + 1 < d.stage: picks.append(["teach", o.id, "Teach %s something" % first, 0.9])
	if d.mem.any(func(m: Dictionary) -> bool: return m.kind == "loss" and g.time - m.t < 6 * Data.DAY): picks.append(["mourn", -1, "Burn incense for the dead", 3.0])
	if g.wonders: picks.append(["visit", -1, "Walk to %s" % Data.WONDERS[Rng.pick(g, g.wonders).kind].name.to_lower(), 0.4 + t.curious])
	if not d.ambition_done and d.ambition != "friend": picks.append(["job", -1, {"ascend": "Sit until the Qi moves", "alchemist": "Stand at the furnace", "slayer": "Train until dark", "scholar": "Read one more scroll"}[d.ambition], 0.7 + t.driven])
	if picks.is_empty(): return
	var total := 0.0
	for p: Array in picks: total += p[3]
	var roll := Rng.f(g) * total
	for p: Array in picks:
		roll -= p[3]
		if roll > 0: continue
		d.wish = {"kind": p[0] if p[0] != "job" else AMBITION_JOB[d.ambition], "with": p[1], "text": p[2], "until": g.time + Data.DAY, "done": false}
		return

static func _wished(d: Dictionary, kind: String, with := -1) -> bool:
	if d.wish.is_empty() or d.wish.done: return false
	var same: bool = d.wish.kind == kind or (kind == "chat" and d.wish.kind in ["cheer", "mend"])
	return same and (d.wish.with < 0 or d.wish.with == with)

static func fulfil(g: Dictionary, d: Dictionary, kind: String, with := -1) -> void:
	if not _wished(d, kind, with): return
	d.wish.done = true
	Person.feel(g, d, "Did what I set out to do", 7, 1.5)

# --- weighing options ---

## What someone could do for its own sake, in the same shape as Brain's chores.
static func options(g: Dictionary, d: Dictionary) -> Array:
	var out := []
	var t := temper(d)
	for o: Dictionary in g.disciples:
		if o.id == d.id: continue
		var at := Vector2i(o.pos.round())
		if o.downed:
			if not g.disciples.any(func(x: Dictionary) -> bool: return x.id != d.id and x.task.get("kind", "") == "tend" and x.task.with == o.id):
				out.append({"kind": "tend", "prio": 4.0, "pos": at, "left": 50, "extra": {"with": o.id}})
			continue
		if not _free(o) or d.pos.distance_to(o.pos) > 22: continue
		var f := feeling(g, d, o)
		var chat: float = 0.25 + t.social * 0.55 + clampf(f, -40, 60) * 0.006
		if _wished(d, "chat", o.id): chat += 0.9
		out.append({"kind": "chat", "prio": chat, "pos": at, "left": 26, "extra": {"with": o.id, "tries": 0}})
		if d.hp > Person.max_hp(d) * 0.8 and o.hp > Person.max_hp(o) * 0.8 and g.goal >= 6:
			out.append({"kind": "spar", "prio": 0.15 + t.brave * 0.4, "pos": at, "left": 36, "extra": {"with": o.id, "tries": 0}})
		if d.stage >= 2 and o.stage + 1 < d.stage and f > -20:
			out.append({"kind": "teach", "prio": 0.7 + t.social * 0.4, "pos": at, "left": 40, "extra": {"with": o.id, "tries": 0}})
	for w: Dictionary in g.wonders:
		if d.pos.distance_to(Vector2(w.x, w.y)) > 16 + t.curious * 26: continue
		out.append({"kind": "visit", "prio": 0.15 + t.curious * 0.45, "pos": Vector2i(w.x, w.y + 1), "left": 40, "extra": {"wonder": w.kind}})
	if _wished(d, "mourn"):
		var shrine: Array = g.wonders.filter(func(w: Dictionary) -> bool: return w.kind == "shrine")
		out.append({"kind": "mourn", "prio": 1.0, "pos": Vector2i(shrine[0].x, shrine[0].y + 1) if shrine else World.center(g), "left": 40, "extra": {}})
	return out

static func _free(o: Dictionary) -> bool:
	if o.downed or o.food < 25 or o.rest < 15: return false
	return o.task.is_empty() or o.task.kind in ["wander", "gather", "farm", "train", "study", "visit", "rest", "meditate", "build"]

## Multiplies an option by everything that speaks for or against it, and keeps the reasons.
static func weigh(g: Dictionary, d: Dictionary, o: Dictionary) -> void:
	var why := []
	var t := temper(d)
	var k: String = o.kind
	var fun: bool = k in LEISURE
	var h := Brain.hour(g)
	if fun and k != "teach":
		if h >= 17 and h < 22: why.append(["the day's work is done", 2.2])
		if d.mood < 40: why.append(["my spirits are low", 1.6])
		if g.stock.rice + g.stock.meals < g.disciples.size() * 2: why.append(["the stores are nearly empty", 0.3])
		if g.raid_warned: why.append(["trouble is coming", 0.6])
	elif k in ["meditate", "study"]:
		if h < 8: why.append(["mornings are clear", 1.15])
	elif h >= 18 and k not in ["tend", "cook", "train"]: why.append(["it is getting late", 0.75 + t.driven * 0.25])
	if k == "chat":
		var quiet: float = (g.time - d.get("talked", 0)) / float(Data.DAY)
		if quiet > 0.4: why.append(["I have not talked to anyone all day", minf(3.0, 1.2 + quiet * 1.6)])
		elif quiet < 0.15: why.append(["we have only just talked", 0.3])
		if d.pos.distance_to(Vector2(o.pos)) < 6: why.append(["they are right here", 1.6])
	if _wished(d, k, o.extra.get("with", -1)): why.append(["I promised myself I would", 2.0 if fun else 1.5])
	if not d.ambition_done and AMBITION_JOB[d.ambition] == k: why.append(["it is what I came here for", 1.25])
	if d.last.has(k) and k not in ["build", "tend"]: why.append(["I have done enough of it", lerpf(0.75, 0.95, t.driven)])
	if k == "train" and g.raid_warned: why.append(["raiders are close", 1.6])
	if k == "alchemy" or k == "train":
		var skill := "alchemy" if k == "alchemy" else "combat"
		var best := true
		for x: Dictionary in g.disciples:
			if x.id != d.id and x.prio.get(k, 0) > 0 and x.skills[skill] > d.skills[skill]: best = false
		if best and k == "alchemy": why.append(["nobody here does it better", 1.25])
		elif not best and k == "train": why.append(["others fight better than I do", 1.1])
	var place: int = o.extra.get("room", -1)
	if place >= 0:
		for x: Dictionary in g.disciples:
			if x.id == d.id or x.task.get("room", -1) != place: continue
			var f := feeling(g, d, x)
			if f >= 40: why.append(["%s is there" % x.name.get_slice(" ", 1), 1.2])
			elif f <= -30: why.append(["%s is there" % x.name.get_slice(" ", 1), 0.65])
	if o.has("pos") and d.rest < 30 and d.pos.distance_to(Vector2(o.pos)) > 14: why.append(["it is a long walk and I am tired", 0.5])
	if o.has("note"): why.append([o.note, 1.0])
	o.why = why
	o.score = maxf(0.01, o.prio)
	for w: Array in why: o.score *= w[1]

## Better options are likelier, but nobody is a clock.
static func pick(g: Dictionary, d: Dictionary, opts: Array) -> Dictionary:
	var total := 0.0
	for o: Dictionary in opts: total += pow(o.score, 2.4)
	var roll := Rng.f(g) * total
	var got: Dictionary = opts[-1]
	for o: Dictionary in opts:
		roll -= pow(o.score, 2.4)
		if roll <= 0:
			got = o
			break
	var said: Array = got.why.filter(func(w: Array) -> bool: return w[1] >= 1.0)
	said.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
	d.why = " and ".join(said.slice(0, 2).map(func(w: Array) -> String: return w[0]))
	d.last.append(got.kind)
	if d.last.size() > 2: d.last.pop_front()
	return got

# --- being together ---

static func _say(g: Dictionary, d: Dictionary, o: Dictionary, text: String, second: bool, reply := "") -> void:
	g.fx.append({"pos": d.pos, "kind": "say", "who": d.id, "with": o.id, "text": text, "second": second, "reply": reply})

## What they will talk about is settled when they set out, so the words can be found on the way.
static func plan_talk(g: Dictionary, d: Dictionary, t: Dictionary) -> void:
	var o := Person.find(g, t.with)
	if o.is_empty(): return
	var topic := _topic(g, d, o, t)
	t.topic = topic.id
	t.about = topic.get("about", -1)
	t.x = topic.get("name", "")
	t.m = topic.get("mem", "")

## One step of talking, sparring or teaching. The one who started it leads; the other goes along.
static func together(g: Dictionary, d: Dictionary, t: Dictionary) -> void:
	var o := Person.find(g, t.with)
	if o.is_empty() or o.downed:
		t.left = 0
		return
	if not t.get("met", false):
		if d.pos.distance_to(o.pos) > 2.3:
			t.tries += 1
			if t.tries > 12: t.left = 0
			else: t.path = World.path(g, d.pos, Vector2i(o.pos.round()))
			return
		if not _free(o):
			# Wait politely for a moment, unless they are asleep or in trouble.
			t.left -= 1
			if o.downed or o.task.get("kind", "") in ["sleep", "fight", "flee"]: t.left = 0
			return
		t.left = maxf(t.left, 26)
		d.talked = g.time
		o.talked = g.time
		t.met = true
		t.lead = true
		o.task = {"kind": t.kind, "with": d.id, "met": true, "lead": false, "pos": Vector2i(o.pos.round()), "left": t.left + 6, "path": [], "room": -1}
		if not t.has("x"): plan_talk(g, d, t)
		var pair: Array = Rng.pick(g, LINES[t.topic])
		var fill := func(s: String, by: Dictionary, to: Dictionary) -> String:
			return s.format({"o": to.name.get_slice(" ", 1), "s": by.name.get_slice(" ", 1), "x": t.x, "m": t.m})
		t.reply = fill.call(pair[1], o, d)
		_say(g, d, o, fill.call(pair[0], d, o), false, t.reply)
	t.left -= 1
	if not t.lead: return
	if o.task.get("with", -1) != d.id:
		t.left = 0
		return
	if t.reply and t.left <= 12:
		_say(g, o, d, t.reply, true)
		t.reply = ""
	if t.left > 0: return
	_after(g, d, o, t)
	o.task = {}

static func _topic(g: Dictionary, d: Dictionary, o: Dictionary, t: Dictionary) -> Dictionary:
	if t.kind != "chat": return {"id": t.kind}
	if d.wish and d.wish.with == o.id and d.wish.kind in ["cheer", "mend"]: return {"id": d.wish.kind}
	if feeling(g, d, o) <= -25: return {"id": "cold"}
	if g.raid_warned and Rng.chance(g, 0.5): return {"id": "warning"}
	var pool: Array = [{"id": "small"}, {"id": "ambition"}]
	var sky := Sim.weather(g)
	if sky in ["rain", "snow"]: pool.append({"id": sky})
	if d.food < 45: pool.append({"id": "hungry"})
	for m: Dictionary in strongest(g, d, 3):
		if m.kind == "loss": pool.append({"id": "grief"})
		elif m.kind == "journey": pool.append({"id": "journey"})
		elif m.with == o.id: pool.append({"id": "past", "mem": m.text})
	for x: Dictionary in g.disciples:
		if x.id in [d.id, o.id]: continue
		var f := feeling(g, d, x)
		if absf(f) > 25: pool.append({"id": "praise" if f > 0 else "complain", "about": x.id, "name": x.name.get_slice(" ", 1)})
	return Rng.pick(g, pool)

static func _after(g: Dictionary, d: Dictionary, o: Dictionary, t: Dictionary) -> void:
	var dn: String = d.name.get_slice(" ", 1)
	var on: String = o.name.get_slice(" ", 1)
	match t.kind:
		"chat":
			var v := Person.click(d, o) * 9.0 - 1.5
			for x: Dictionary in [d, o]:
				if x.traits.has("warm"): v += 2
				if x.traits.has("proud"): v -= 1.5
			match t.topic:
				"mend":
					v = 14.0
					remember(g, o, "peace", "%s asked to begin again" % dn, 6, d.id)
					remember(g, d, "peace", "I made peace with %s" % on, 6, o.id)
				"cheer":
					v = 8.0
					Person.feel(g, o, "%s came to find me" % dn, 9, 2)
					remember(g, o, "kind", "%s sat with me on a bad day" % dn, 7, d.id)
				"cold":
					v = -5.0
					remember(g, o, "slight", "%s was cold to me" % dn, -4, d.id)
				"grief":
					v += 4
					for x: Dictionary in [d, o]: Person.feel(g, x, "Shared the grief", 5, 2)
				"praise", "complain":
					# Word gets around: the listener's view of the third person shifts, if they trust the speaker.
					var x := Person.find(g, t.about)
					if x: Person.change_bond(g, o, x, (4.0 if t.topic == "praise" else -4.0) * clampf(0.5 + feeling(g, o, d) / 80.0, 0, 1.3))
			Person.change_bond(g, d, o, v)
			for x: Dictionary in [d, o]: Person.feel(g, x, "Good company" if v > 0 else "A sour conversation", 5 if v > 0 else -4, 0.7)
			if v > 4:
				remember(g, d, "talk", "A long talk with %s" % on, 3, o.id)
				remember(g, o, "talk", "A long talk with %s" % dn, 3, d.id)
		"spar":
			for x: Dictionary in [d, o]: Person.learn(x, "combat", 0.7)
			var won: bool = Person.attack(d) * Rng.between(g, 0.7, 1.3) > Person.attack(o) * Rng.between(g, 0.7, 1.3)
			var top := d if won else o
			var low := o if won else d
			Person.feel(g, top, "Won a practice bout", 5, 1)
			remember(g, low, "spar", "%s beat me at practice" % top.name.get_slice(" ", 1), -2 if low.traits.has("proud") else 2, top.id)
			Person.change_bond(g, d, o, -5 if low.traits.has("proud") else 5)
		"teach":
			o.insight = minf(100, o.insight + 4)
			Cultivation.gain(g, o, 10)
			remember(g, o, "taught", "%s taught me patiently" % dn, 5, d.id)
			Person.feel(g, o, "A good lesson", 5, 1)
			Person.change_bond(g, d, o, 6)
	fulfil(g, d, t.kind, o.id)
	fulfil(g, o, t.kind, d.id)
