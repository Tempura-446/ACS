class_name Mind
## How a disciple thinks: temperament, memories, a daily wish, and weighing every option against them.

const KEEP := 24
const SOCIAL := ["chat", "spar", "teach"]
const LEISURE := ["chat", "spar", "teach", "visit", "mourn", "wander", "read", "depart", "pet", "linger"]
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
	"love": [["You left your scarf at my table.", "I know. Now you have to bring it back."], ["Walk with me to the elder tree?", "I was already putting on my shoes."], ["Your hands are cold again.", "Then hold them properly."]],
	"student": [["You are holding the brush like a chicken leg.", "I learned it from you, teacher."], ["What did you see today?", "The same stone. But it was louder."]],
	"mission": [["I took a paper from the board.", "Which one? Not the well again."], ["That paper is worth good stones.", "Then why are you telling me?"]],
	"art": [["I have been working on something. A new way to breathe.", "Is that what the smoke was?"], ["Watch my left foot when the art turns.", "I was watching the wall you broke."]],
	"treasure": [["Do not ask me what is in the cloth.", "So there is something in the cloth."], ["I found it. Why should I hand it over?", "Nobody has asked you to. Yet."]],
	"demon": [["Do you ever hear yourself, but from behind?", "Sit down. Tell me when it started."], ["I have not slept. It talks when I sleep.", "Then I will talk louder."]],
	"child": [["They ate a talisman today.", "Which kind?"], ["They have your stubborn chin.", "And your terrible singing."]],
	"age": [["My knees knew it would rain.", "Your knees say that every day."], ["I remember when that pine was shorter than me.", "And did you complain then, too?"]],
	"relic": [["They let me hold {m} once. Once.", "I know. You have told the soup about it."], ["Do you ever feel that {m} is listening?", "Only since you started talking to it."], ["Four sects want {m}. I only want my tea.", "Then keep it out of the tea room."]],
	"dawn": [["It was all so simple. I had it. I had all of it.", "You were standing in a bucket."], ["Have you ever understood a tree?", "Sit down. I will make you something hot."], ["I can still see it when I close my eyes.", "Then stop closing them on the stairs."]],
	"beast": [["{m} stole a fish again.", "Yours is the one who opened the door."], ["{m} likes you. That is rare.", "Is that why it is chewing my sleeve?"]],
	"restless": [["Do you ever count the steps to the gate?", "No. And you should stop."], ["They feed people better, over the ridge.", "Say that where the master can hear it."]],
	"war": [["They are burning each other's gatehouses now.", "As long as it is not ours."]],
	"post": [["Four days to payday.", "You said that yesterday, and it was five."], ["What are they paying you?", "Enough to buy cakes. Not enough to share them."], ["My hands smell of the job even in my sleep.", "So does the room, {o}. Trust me."]],
	"prices": [["Have you seen what they want for rice?", "Then eat slower."], ["My cousin sold a cart of timber and bought a goat.", "The goat was the better bargain."]],
	"master": [["The master promised me something.", "Then write down the date."], ["Did you see the master look at me?", "They were looking at the roof."]],
	"teach": [["Breathe lower. Lower. There.", "Oh. Oh, I see."], ["Do not push the Qi. Invite it.", "It is a very shy guest."]],
	"spar": [["Mind your left side.", "Mind your own!"], ["Again.", "You are enjoying this."]],
}

## Four leanings from 0 to 1. They never change, so they are worked out rather than stored.
static var _tempers := {}  ## face to [traits, temper], since neither changes from one day to the next

static func temper(d: Dictionary) -> Dictionary:
	var kept: Array = _tempers.get(int(d.look), [])
	if kept and kept[0] == d.traits: return kept[1]
	if _tempers.size() > 600: _tempers = {}
	var t := _temper(d)
	t.make_read_only()
	_tempers[int(d.look)] = [d.traits.duplicate(), t]
	return t

static func _temper(d: Dictionary) -> Dictionary:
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

## What everything someone remembers adds to how they feel about each person in it.
static func kept(g: Dictionary, d: Dictionary) -> Dictionary:
	var out := {}
	for m: Dictionary in d.mem: if m.with >= 0: out[m.with] = out.get(m.with, 0.0) + signf(m.val) * weight(g, m)
	return out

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
	var held := kept(g, d)
	for o: Dictionary in g.disciples:
		if o.id == d.id: continue
		var f: float = d.bonds.get(o.id, 0.0) + held.get(o.id, 0.0)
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

## Adds up itemised reasons into a chance, kept between two bounds.
static func total(why: Array, low: int, high: int, extra := 0) -> int:
	var t := extra
	for w: Array in why: t += int(w[1])
	return clampi(t, low, high)

# --- weighing options ---

## What someone could do for its own sake, in the same shape as Brain's chores.
static func options(g: Dictionary, d: Dictionary) -> Array:
	var out := []
	var t := temper(d)
	for o: Dictionary in Crowd.company(g, d):
		if o.id == d.id: continue
		var at := Vector2i(o.pos.round())
		if o.downed:
			if Commons.ward(g, o) and not Crowd.cared(g, o.id, "bear", d.id):
				out.append({"kind": "bear", "prio": 4.4, "pos": at, "left": 12, "extra": {"with": o.id}})
			elif not Crowd.cared(g, o.id, "tend", d.id):
				out.append({"kind": "tend", "prio": 4.0, "pos": at, "left": 50, "extra": {"with": o.id}})
			continue
		if d.pos.distance_to(o.pos) > 22: continue
		var care := Debts.care(g, d, o)
		if care: out.append(care)
		if not _free(o): continue
		var f := feeling(g, d, o)
		var chat: float = 0.25 + t.social * 0.55 + clampf(f, -40, 60) * 0.006
		if _wished(d, "chat", o.id): chat += 0.9
		if o.id in [d.partner, d.student, d.master] or o.master == d.id: chat += 0.4
		out.append({"kind": "chat", "prio": chat, "pos": at, "left": 26, "extra": {"with": o.id, "tries": 0}})
		if d.hp > Person.max_hp(d) * 0.8 and o.hp > Person.max_hp(o) * 0.8 and g.goal >= 6:
			out.append({"kind": "spar", "prio": 0.15 + t.brave * 0.4, "pos": at, "left": 36, "extra": {"with": o.id, "tries": 0}})
		if d.stage >= 2 and o.stage + 1 < d.stage and f > -20:
			out.append({"kind": "teach", "prio": 0.7 + t.social * 0.4 + (0.6 if o.master == d.id else 0.0), "pos": at, "left": 40, "extra": {"with": o.id, "tries": 0}})
	for w: Dictionary in g.wonders:
		if d.pos.distance_to(Vector2(w.x, w.y)) > 16 + t.curious * 26: continue
		out.append({"kind": "visit", "prio": 0.15 + t.curious * 0.45, "pos": Vector2i(w.x, w.y + 1), "left": 40, "extra": {"wonder": w.kind}})
	for w: Dictionary in Giants.of(g):
		if d.pos.distance_to(Vector2(w.x, w.y)) > 16 + t.curious * 16: continue
		out.append({"kind": "visit", "prio": 0.12 + t.curious * 0.4, "pos": Vector2i(w.x + 1, w.y + 1), "left": 40, "extra": {"wonder": "tree_" + w.k}})
	out.append_array(Commons.options(g, d))
	var den := Beasts.garden(g)
	if den and (g.den or Beasts.of(d)): out.append({"kind": "pet", "prio": 0.2 + t.social * 0.2 + d.skills.beast * 0.02 + (0.3 if Beasts.of(d) else 0.0), "pos": Vector2i(den.x + 1, den.y + 1), "left": 36, "extra": {}})
	# The board: worth a look twice a day, sooner for the poor and the busy.
	if d.mission < 0 and g.time - d.get("looked", -9999) > Data.DAY * 0.45 and g.board.any(func(m: Dictionary) -> bool: return m.taken < 0 and not m.order and m.by != d.id):
		out.append({"kind": "read", "prio": 0.9 + t.driven * 0.6 + (0.3 if d.purse < 3 else 0.0), "pos": g.post + Vector2i(0, 1), "left": 14, "extra": {}})
	# And sometimes the road calls. The master may forbid it; not everyone listens.
	if (g.rules.roam or d.loyal < 35) and int(g.time) % 3 == 0:
		var trip := Region.dream(g, d)
		if trip: out.append({"kind": "depart", "prio": 0.9 + t.curious * 1.3 + t.brave * 0.6 + (0.4 if d.traits.has("reckless") else 0.0), "pos": World.center(g) + Vector2i(0, 5), "left": 4, "extra": {"site": trip.site, "buddy": trip.with, "aim": "journey", "mission": -1}})
	if _wished(d, "mourn"):
		var shrine: Array = g.wonders.filter(func(w: Dictionary) -> bool: return w.kind == "shrine")
		var hall := Souls.hall(g)
		out.append({"kind": "mourn", "prio": 1.0, "pos": Brain._spot(g, hall) if hall else (Vector2i(shrine[0].x, shrine[0].y + 1) if shrine else World.center(g)), "left": 40, "extra": {"room": hall.id} if hall else {}})
	return out

static func _free(o: Dictionary) -> bool:
	if o.downed or o.food < 25 or o.rest < 15: return false
	return o.task.is_empty() or o.task.kind in ["wander", "gather", "farm", "train", "study", "visit", "rest", "meditate", "build", "forage", "watch", "read", "cook"]

## Whether someone can be stopped for a thing that was promised: work waits, danger does not, and a sleeper who has had most of a night gets up.
static func reachable(o: Dictionary) -> bool:
	if o.task.get("kind", "") == "sleep": return not o.downed and o.food >= 15 and o.rest >= 45
	return not o.downed and o.food >= 15 and o.rest >= 5 and o.task.get("kind", "") not in ["eat", "fight", "flee", "depart", "chat", "spar", "teach"]

## Multiplies an option by everything that speaks for or against it, and keeps the reasons.
static func weigh(g: Dictionary, d: Dictionary, o: Dictionary) -> void:
	var why := []
	var t := temper(d)
	var k: String = o.kind
	var fun: bool = k in LEISURE
	var h := Brain.hour(g)
	if o.extra.has("for_job"): pass
	elif o.extra.has("for_mission"):
		if d.get("spur", 0) > g.time: why.append(["the master is watching", 1.4])
	elif k == "depart": why.append(["the road is calling", 1.0])
	elif k == "write": why.append(["the words will not leave me alone", 1.5])
	elif fun and k != "teach":
		if h >= 17 and h < 22: why.append(["the day's work is done", 2.2])
		if d.mood < 40: why.append(["my spirits are low", 1.6])
		if g.stock.rice + g.stock.meals < g.disciples.size() * 2: why.append(["the stores are nearly empty", 0.3])
		if g.raid_warned: why.append(["trouble is coming", 0.6])
	elif k in ["meditate", "study"]:
		if h < 8: why.append(["mornings are clear", 1.15])
	elif h >= 18 and not o.extra.has("for_job") and k not in ["tend", "treat", "cook", "train"]: why.append(["it is getting late", 0.75 + t.driven * 0.25])
	if k == "chat":
		var quiet: float = (g.time - d.get("talked", 0)) / float(Data.DAY)
		if quiet > 0.4: why.append(["I have not talked to anyone all day", minf(3.0, 1.2 + quiet * 1.6)])
		elif quiet < 0.15: why.append(["we have only just talked", 0.3])
		if d.pos.distance_to(Vector2(o.pos)) < 6: why.append(["they are right here", 1.6])
	# While the sect is finding its feet, everyone leans towards what it is waiting for.
	if g.goal == 4 and k == "meditate" or g.goal == 5 and k == "alchemy": why.append(["we are all waiting for this", 2.0])
	if _wished(d, k, o.extra.get("with", -1)): why.append(["I promised myself I would", 2.0 if fun else 1.5])
	if not d.ambition_done and AMBITION_JOB[d.ambition] == k: why.append(["it is what I came here for", 1.25])
	if d.last.has(k) and k not in ["build", "tend", "treat"] and not o.extra.has("for_mission") and not o.extra.has("for_job"): why.append(["I have done enough of it", lerpf(0.75, 0.95, t.driven)])
	if d.hall and k in Halls.HALLS[d.hall].verbs and k not in LEISURE: why.append(["it is my hall's work", 1.3])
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
		for x: Dictionary in Crowd.inside(g, place):
			if x.id == d.id: continue
			var f := feeling(g, d, x)
			if f >= 40: why.append(["%s is there" % x.name.get_slice(" ", 1), 1.2])
			elif f <= -30: why.append(["%s is there" % x.name.get_slice(" ", 1), 0.65])
	if o.has("pos") and d.rest < 30 and d.pos.distance_to(Vector2(o.pos)) > 14: why.append(["it is a long walk and I am tired", 0.5])
	Foresight.weigh(g, d, o, why)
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
		if not (reachable(o) if t.has("for_mission") else _free(o)):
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
	if t.kind == "teach" and o.master == d.id: return {"id": "student"}
	if t.kind != "chat": return {"id": t.kind}
	if t.get("peace", false): return {"id": "mend"}
	if d.demon > 65 and feeling(g, d, o) > 20: return {"id": "demon"}
	if d.wish and d.wish.with == o.id and d.wish.kind in ["cheer", "mend"]: return {"id": d.wish.kind}
	if feeling(g, d, o) <= -25: return {"id": "cold"}
	if g.raid_warned and Rng.chance(g, 0.5): return {"id": "warning"}
	var pool: Array = [{"id": "small"}, {"id": "ambition"}]
	var sky := Sim.weather(g)
	if sky in ["rain", "snow"]: pool.append({"id": sky})
	if d.food < 45: pool.append({"id": "hungry"})
	if o.id == d.partner or (Lives.spark(g, d, o) and d.bonds.get(o.id, 0.0) > 35): for _i in 3: pool.append({"id": "love"})
	if o.id == d.partner and g.children.any(func(c: Dictionary) -> bool: return d.id in c.parents): pool.append({"id": "child"})
	if d.job: for _i in 2: pool.append({"id": "post"})
	if g.goal >= 4 and absf(g.market.now.rice - 1.0) > 0.2: pool.append({"id": "prices"})
	if d.mission >= 0: pool.append({"id": "mission"})
	if d.muse: pool.append({"id": "art"})
	if d.oath or d.mem.any(func(m: Dictionary) -> bool: return m.kind == "master"): pool.append({"id": "master"})
	if d.bag.any(func(it: Dictionary) -> bool: return it.hidden): for _i in 2: pool.append({"id": "treasure"})
	if g.time - d.get("dawned", -99999) < 5 * Data.DAY: for _i in 2: pool.append({"id": "dawn"})
	for it: Dictionary in d.gear.values() + o.gear.values(): if it.get("unique", "") and it.slot != "beast": pool.append({"id": "relic", "mem": it.name})
	if d.gear.has("beast"): pool.append({"id": "beast", "mem": d.gear.beast.name.get_slice(" the ", 0)})
	if d.loyal < 28 and feeling(g, d, o) > 0: for _i in 2: pool.append({"id": "restless"})
	if Lives.age(g, d) > 55: pool.append({"id": "age"})
	if g.wars: pool.append({"id": "war"})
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
			var v: float = Person.click(d, o) * 9.0 - 1.9 + d.skills.talk * 0.2 + 0.1 * (Stats.edge(d, "grace") + Stats.edge(o, "grace"))
			for x: Dictionary in [d, o]:
				Person.learn(x, "talk", 0.5)
				Stats.grow(x, "grace", 0.07)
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
				"love": v += 5
				"demon":
					v += 5
					d.demon = maxf(0, d.demon - 18)
				"restless": Lives.loyalty(g, d, 6 if o.loyal > 55 else -3, "I talked to %s about leaving" % on)
				"treasure":
					# A secret told to a loyal friend does not stay one.
					for it: Dictionary in d.bag:
						if it.hidden and o.loyal > 45:
							it.hidden = false
							Sim.say(g, "%s let slip that %s has been hiding %s." % [o.name, dn, it.name], "info", d.id)
							break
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
			var staged: float = Works.FORCE[Works.best(g.rooms, "stage")]
			for x: Dictionary in [d, o]:
				for k: String in ["combat", "guard", "step"]: Person.learn(x, k, (1.4 * staged if staged else 0.7) * (1.0 if k == "combat" else 0.6))
				Arts.practise(g, x, false, 5.0)
				Flesh.gain(x, 14.0 * staged if staged else 9.0)
				Plans.tried(x)
			var won: bool = Person.attack(d) * Rng.between(g, 0.7, 1.3) > Person.attack(o) * Rng.between(g, 0.7, 1.3)
			var top := d if won else o
			var low := o if won else d
			Person.feel(g, top, "Won a practice bout", 5, 1)
			remember(g, low, "spar", "%s beat me at practice" % top.name.get_slice(" ", 1), -2 if low.traits.has("proud") else 2, top.id)
			Person.change_bond(g, d, o, -5 if low.traits.has("proud") else 5)
		"teach":
			var deep := 2.0 if d.path == "heart" else 1.0
			if o.master == d.id:
				deep += 0.5
				Lineage.soak(g, o, 0.08)
			o.insight = minf(100, o.insight + 4 * deep)
			Cultivation.gain(g, o, 10 * deep)
			# A teacher's own arts, even secret ones, pass to a student.
			if o.master == d.id: for id: int in d.forms.keys() + [d.heart, d.lesser].filter(func(id: int) -> bool: return id >= 0):
				if d.forms.get(id, 100.0) >= 40 and Arts.learn(g, o, id):
					Sim.say(g, "%s has passed %s on to %s." % [d.name, g.arts[id].name, o.name], "good", o.id)
					break
			remember(g, o, "taught", "%s taught me patiently" % dn, 5, d.id)
			Person.feel(g, o, "A good lesson", 5, 1)
			Person.change_bond(g, d, o, 6)
	Board.did(g, d, t.kind, o.id)
	Board.did(g, o, t.kind, d.id)
	fulfil(g, d, t.kind, o.id)
	fulfil(g, o, t.kind, d.id)
