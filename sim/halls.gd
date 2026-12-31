class_name Halls
## Divisions, posts and wages. The master opens posts and sets the pay; people weigh them and sign, or do not.
## A signature binds both sides for a term of two paydays.

const TERM := 10  ## days a signature lasts
const SHIFT := 6.0  ## hours of work a day
const HALLS := {
	"cauldron": {"name": "Medicine Hall", "han": "丹堂", "key": "alchemy", "verbs": ["alchemy", "forage", "tend", "treat"], "desc": "Pills, herbs and the sick."},
	"anvil": {"name": "Forging Hall", "han": "器堂", "key": "forge", "verbs": ["forge", "make", "inscribe"], "desc": "Blades, mail and robes."},
	"blade": {"name": "Battle Hall", "han": "武堂", "key": "yard", "verbs": ["train", "watch", "hunt", "spar", "settle", "probe", "array"], "desc": "The gate, the night and the hunt."},
	"scripture": {"name": "Scripture Hall", "han": "经堂", "key": "library", "verbs": ["study", "write", "copy", "teach", "record", "divine", "tutor"], "desc": "Books, copies and lessons."},
	"hearth": {"name": "Hearth Hall", "han": "膳堂", "key": "kitchen", "verbs": ["cook", "farm", "tell", "play", "tea", "match"], "desc": "Everyone else depends on it."},
	"works": {"name": "Works Hall", "han": "工堂", "key": "", "verbs": ["build", "gather", "groom"], "desc": "Timber, stone and roofs."},
	"road": {"name": "Road Hall", "han": "商堂", "key": "market", "verbs": ["trade", "vault", "letters", "chart", "spy"], "desc": "Trade, letters and other people's money."},
}
## pay: an ordinary wage for an unskilled hand, each payday. room: what the post needs to exist.
const JOBS := {
	"alchemist": {"name": "Alchemist", "hall": "cauldron", "room": "alchemy", "skill": "alchemy", "pay": 5, "desc": "Fills the pill orders, and paid orders from outside"},
	"herbalist": {"name": "Herb keeper", "hall": "cauldron", "room": "garden", "skill": "farm", "pay": 3, "desc": "Tends the garden and searches the hills"},
	"healer": {"name": "Healer", "hall": "cauldron", "room": "infirmary", "skill": "heal", "pay": 4, "desc": "Sits with the wounded until they mend"},
	"smith": {"name": "Smith", "hall": "anvil", "room": "forge", "skill": "craft", "pay": 5, "desc": "Makes weapons, and digs ore between orders"},
	"armourer": {"name": "Armourer", "hall": "anvil", "room": "loom", "skill": "craft", "pay": 5, "desc": "Makes robes and mail"},
	"artisan": {"name": "Artisan 工匠", "hall": "anvil", "room": "workshop", "skill": "craft", "pay": 4, "desc": "Works in a workshop, whatever is made there, and gets better at it"},
	"charmwright": {"name": "Charm writer 符师", "hall": "anvil", "room": "library", "skill": "arts", "pay": 5, "desc": "Draws paper charms. In a raid each fighter burns one, and it takes the first blows"},
	"guard": {"name": "Gate guard", "hall": "blade", "room": "yard", "skill": "combat", "pay": 4, "desc": "Walks the walls by day and drills between rounds"},
	"nightwatch": {"name": "Night watch", "hall": "blade", "room": "yard", "skill": "combat", "pay": 5, "night": true, "desc": "Sleeps by day. Thieves hate them"},
	"hunter": {"name": "Hunter", "hall": "blade", "room": "yard", "skill": "combat", "pay": 4, "desc": "Brings back hides and meat"},
	"arbiter": {"name": "Arbiter 执法", "hall": "blade", "room": "yard", "skill": "talk", "pay": 4, "desc": "Sits down with the two who like each other least, and walks the walls when all is quiet"},
	"arraymaster": {"name": "Formation master 阵师", "hall": "blade", "room": "tower", "skill": "qisense", "pay": 5, "desc": "Tunes the great formation at the ward towers. Raiders hit softer and towers hit harder. Each raid drains half of it"},
	"scribe": {"name": "Scribe", "hall": "scripture", "room": "library", "skill": "lore", "pay": 3, "desc": "Copies texts that outsiders pay for, and learns from them"},
	"lecturer": {"name": "Lecturer", "hall": "scripture", "room": "library", "skill": "lore", "pay": 5, "stage": 2, "desc": "Teaches those below them. Needs Qi Refining, middle"},
	"chronicler": {"name": "Chronicler 史官", "hall": "scripture", "room": "library", "skill": "lore", "pay": 4, "desc": "Writes down what happens to us, chapter by chapter. The annals make everyone's study faster, and storytellers use them"},
	"diviner": {"name": "Diviner 卜师", "hall": "scripture", "room": "library", "skill": "lore", "pay": 5, "desc": "Reads the sticks for the day of the next raid. A raid that was foretold is met 8% harder"},
	"tutor": {"name": "Tutor 塾师", "hall": "scripture", "room": "library", "skill": "lore", "pay": 4, "desc": "Teaches the children what they themselves do best, and sharpens their wit"},
	"teamaster": {"name": "Tea master 茶师", "hall": "hearth", "room": "kitchen", "skill": "cook", "pay": 3, "desc": "One herb makes a pot. Everyone near the stove leaves rested, and a little wiser"},
	"matchmaker": {"name": "Matchmaker 红娘", "hall": "hearth", "room": "kitchen", "skill": "talk", "pay": 3, "desc": "Sees who might suit whom, and arranges for them to meet. Tells stories when everyone is settled"},
	"storyteller": {"name": "Storyteller 说书人", "hall": "hearth", "room": "kitchen", "skill": "talk", "pay": 3, "desc": "Lifts the mood of everyone near the stove. Tales from our own annals bring loyalty and fame"},
	"musician": {"name": "Musician 琴师", "hall": "hearth", "room": "", "skill": "music", "pay": 3, "desc": "Plays in the yard. Moods rise and inner demons fade for all who can hear it"},
	"cook": {"name": "Cook", "hall": "hearth", "room": "kitchen", "skill": "cook", "pay": 3, "desc": "Keeps a warm pot for everyone"},
	"farmer": {"name": "Farmer", "hall": "hearth", "room": "field", "skill": "farm", "pay": 3, "desc": "Rice first, then everything else that grows"},
	"beastkeeper": {"name": "Beast keeper 驯兽师", "hall": "works", "room": "den", "skill": "beast", "pay": 4, "desc": "Beasts grow up much faster in good hands. Hunts when there are none"},
	"builder": {"name": "Builder", "hall": "works", "room": "", "skill": "build", "pay": 4, "desc": "Raises roofs, and carries timber when none are wanted"},
	"gatherer": {"name": "Gatherer", "hall": "works", "room": "", "skill": "gather", "pay": 3, "desc": "Brings in whatever the stores lack most"},
	"mapmaker": {"name": "Mapmaker 舆图师", "hall": "road", "room": "library", "skill": "lore", "pay": 4, "desc": "Finds places in the mist without leaving the desk, and sells maps when there are none left to find"},
	"spy": {"name": "Spy 细作", "hall": "road", "room": "market", "skill": "step", "pay": 6, "desc": "Learns when raiders will come, turns signposts round and sells secrets. Now and then they are seen"},
	"keeper": {"name": "Keeper of the vault 司库", "hall": "road", "room": "bank", "skill": "qisense", "pay": 5, "desc": "Feels which note is ours and which oath is meant. Knows how likely a loan comes back"},
	"trader": {"name": "Trader", "hall": "road", "room": "market", "skill": "talk", "pay": 4, "desc": "Buys and sells to your standing orders in Market"},
	"envoy": {"name": "Envoy", "hall": "road", "room": "market", "skill": "talk", "pay": 4, "desc": "Writes to other sects, which slowly warm to us"},
}
const GRADES := ["Apprentice", "Journeyman", "Master"]
const GRADE_AT := [0, 8, 24]  ## full days worked in the hall
const LEVEL_AT := [0, 20, 60, 140]  ## full days worked by everyone in it

static func fresh(d: Dictionary) -> void:
	for k: Array in [["hall", ""], ["merit", {}], ["job", {}]]: if not d.has(k[0]): d[k[0]] = k[1]

static func setup(g: Dictionary) -> void:
	if not g.has("halls"): g.halls = {}
	for h: String in HALLS: if not g.halls.has(h): g.halls[h] = {"done": 0.0, "head": -1}
	if not g.has("posts"): g.posts = {}
	for j: String in JOBS: if not g.posts.has(j): g.posts[j] = {"seats": 0, "pay": JOBS[j].pay}
	if not g.has("late"): g.late = 0

static func has_room(g: Dictionary, type: String) -> bool:
	return type == "" or g.rooms.any(func(r: Dictionary) -> bool: return r.type == type and r.done)

static func open(g: Dictionary) -> bool:
	return g.goal >= 4

static func holders(g: Dictionary, job: String) -> Array:
	return Person.everyone(g).filter(func(d: Dictionary) -> bool: return d.job.get("id", "") == job)

static func members(g: Dictionary, hall: String) -> Array:
	return Person.everyone(g).filter(func(d: Dictionary) -> bool: return d.hall == hall)

static func grade(d: Dictionary, hall: String) -> int:
	var v: float = d.merit.get(hall, 0.0)
	return 2 if v >= GRADE_AT[2] else (1 if v >= GRADE_AT[1] else 0)

static func level(g: Dictionary, hall: String) -> int:
	var n := 0
	for i in LEVEL_AT.size(): if g.halls[hall].done >= LEVEL_AT[i]: n = i
	return n

## What this person thinks the work is worth. Skill and grade raise it, and so does the price of rice.
static func fair(g: Dictionary, d: Dictionary, job: String) -> int:
	var def: Dictionary = JOBS[job]
	var v: float = def.pay + grade(d, def.hall) + d.rank * 0.5 + (d.skills[def.skill] * 0.12 if def.skill else 0.0) + (1 if d.traits.has("proud") else 0)
	return maxi(1, roundi(v * Market.living(g)))

# --- saying yes ---

static func problem(g: Dictionary, d: Dictionary, job: String) -> String:
	if d.job: return "Bound as %s for %d days" % [JOBS[d.job.id].name.to_lower(), days_left(g, d)]
	if not has_room(g, JOBS[job].room): return "Needs %s" % Data.a_room(JOBS[job].room)
	if d.stage < JOBS[job].get("stage", 0): return "Needs %s" % Data.STAGES[JOBS[job].stage].name
	return ""

static func days_left(g: Dictionary, d: Dictionary) -> int:
	return maxi(0, ceili((d.job.until - g.time) / float(Data.DAY)))

static func reasons(g: Dictionary, d: Dictionary, job: String, asked: bool) -> Array:
	var def: Dictionary = JOBS[job]
	var t := Mind.temper(d)
	var why := [["You are asking me yourself", 42] if asked else ["There is a post open", 26]]
	var gap: int = g.posts[job].pay - fair(g, d, job)
	why.append(["That is an insult, not a wage" if gap <= -3 else ("The pay is thin" if gap < 0 else ("The pay is fair" if gap == 0 else "The pay is good")), clampi(gap * 9 + 5, -45, 32)])
	if d.hall == def.hall: why.append(["It is my hall's work", 20])
	elif d.hall: why.append(["That belongs to another hall", -14])
	if def.skill:
		var s: int = int(d.skills[def.skill])
		if s >= 5: why.append(["I am good at it", mini(20, s * 2)])
		elif s < 2: why.append(["I have never done this", -8])
	if Mind.AMBITION_JOB[d.ambition] in HALLS[def.hall].verbs and not d.ambition_done: why.append(["It is what I came here for", 14])
	if d.traits.has("diligent"): why.append(["I like to keep busy", 8])
	if d.traits.has("dreamer"): why.append(["Every single day?", -10])
	if t.curious > 0.62 and def.hall != "road": why.append(["Ten days in one place", -8])
	if def.hall == "blade" and t.brave < 0.35: why.append(["Someone might hit me", -20])
	if job == "nightwatch" and t.brave >= 0.35: why.append(["I would miss the sun", -8])
	if def.hall == "road" and job not in ["mapmaker", "spy"] or job in ["matchmaker", "lecturer", "storyteller", "arbiter", "tutor"]: why.append(["I like talking to people" if t.social >= 0.5 else "I would have to talk to people", roundi((t.social - 0.5) * 36)])
	if d.purse < 4: why.append(["I could use the money", 12])
	elif d.purse > 25: why.append(["I have money enough", -12])
	if d.focus == "cultivate": why.append(["You told me to cultivate", -26])
	elif d.stage >= 6: why.append(["I am close to the end of the road", -14])
	if d.rank >= 2 and def.pay <= 3: why.append(["This is beneath my rank", -18 if d.traits.has("proud") else -8])
	if g.late > 0: why.append(["I hear the wages come late", -10 * mini(3, g.late)])
	why.append(["I trust you" if d.loyal >= 50 else "Why should I, for this sect?", roundi((d.loyal - 50) * 0.35)])
	return why.filter(func(w: Array) -> bool: return w[1] != 0)

static func odds(g: Dictionary, d: Dictionary, job: String, asked := false) -> int:
	return Mind.total(reasons(g, d, job, asked), 2, 97)

## The master offers a post to one person. Returns {yes, line}.
static func offer(g: Dictionary, d: Dictionary, job: String) -> Dictionary:
	if problem(g, d, job): return {"yes": false, "line": problem(g, d, job)}
	var why := reasons(g, d, job, true)
	why.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
	if Rng.chance(g, Mind.total(why, 2, 97) / 100.0):
		g.posts[job].seats = maxi(g.posts[job].seats, holders(g, job).size() + 1)
		take_post(g, d, job)
		return {"yes": true, "line": Rng.pick(g, ["Where do I put my name?", "Ten days, then. You have my word.", "Then I start in the morning."])}
	d.refused += 1
	var bad: Array = why.filter(func(w: Array) -> bool: return w[1] < 0)
	return {"yes": false, "line": Rng.pick(g, ["No, master.", "I will not sign that.", "Not this post."]) + Board._because(bad[-1][0] if bad else "Not today")}

static func take_post(g: Dictionary, d: Dictionary, job: String) -> void:
	d.job = {"id": job, "wage": g.posts[job].pay, "since": g.time, "until": g.time + TERM * Data.DAY, "today": 0.0, "have": 0.0, "days": 0, "skip": false, "owed": 0, "ask": 0, "boost": 0.0, "terms": 0}
	_boost(g, d)
	if not d.hall: join(g, d, JOBS[job].hall, true)
	Sim.say(g, "%s signed on as %s: %d spirit stones every payday, for %d days." % [d.name, JOBS[job].name.to_lower(), d.job.wage, TERM], "info", d.id)

static func _boost(g: Dictionary, d: Dictionary) -> void:
	var h: String = JOBS[d.job.id].hall
	d.job.boost = 0.1 * grade(d, h) + 0.06 * level(g, h) + (0.08 if g.halls[h].head >= 0 else 0.0) + (0.05 if d.hall == h else 0.0)

## The master ends a contract early. It costs half a wage and some trust.
static func dismiss(g: Dictionary, d: Dictionary) -> void:
	if d.job.is_empty(): return
	var due: int = mini(int(g.stock.spirit), d.job.owed + (0 if d.job.ask else ceili(d.job.wage / 2.0)))
	Market.spend(g, "Wages", due)
	d.purse += due
	if not d.job.ask: Lives.loyalty(g, d, -6, "Sent from my post before the term was up")
	d.job = {}

static func answer_raise(g: Dictionary, d: Dictionary, yes: bool) -> void:
	if not d.job.get("ask", 0): return
	if yes:
		d.job.wage = d.job.ask
		Lives.loyalty(g, d, 5, "The master agreed to my raise")
		_renew(g, d)
		return
	Sim.say(g, "%s has put down their tools. The post of %s is free." % [d.name, JOBS[d.job.id].name.to_lower()], "info", d.id)
	dismiss(g, d)

static func _renew(g: Dictionary, d: Dictionary) -> void:
	d.job.until = g.time + TERM * Data.DAY
	d.job.ask = 0
	d.job.terms += 1

# --- halls ---

## How well each hall suits someone: what they can do for it, what they like doing, and who they are.
static func leaning(d: Dictionary) -> Dictionary:
	var t := Mind.temper(d)
	var a: String = d.ambition
	var out := {
		"cauldron": (0.5 if a == "alchemist" else 0.0) + (0.2 if d.law == "ember" else 0.0) + (0.3 if d.path == "cauldron" else 0.0),
		"anvil": (0.2 if d.traits.has("hardy") else 0.0) + (0.2 if d.path == "cauldron" else 0.0),
		"blade": t.brave * 0.5 + (0.4 if a == "slayer" else 0.0) + (0.3 if d.path == "sword" else 0.0),
		"scripture": d.insight * 0.005 + t.curious * 0.4 + (0.5 if a == "scholar" else 0.0),
		"hearth": t.social * 0.3 + (0.4 if d.traits.has("gluttonous") else 0.0),
		"works": (0.3 if d.traits.has("diligent") else 0.0) + 0.1,
		"road": t.social * 0.4 + t.curious * 0.2,
	}
	var best := {}
	for j: String in JOBS:
		var k: String = JOBS[j].skill
		# Letters and maps need a scholar now and then, but a scholar belongs among the books.
		var much := 0.6 if k == "lore" and JOBS[j].hall != "scripture" else 1.0
		best[JOBS[j].hall] = maxf(best.get(JOBS[j].hall, 0.0), (d.skills[k] * 0.1 + d.flair.get(k, 0) * 0.12) * much)
	for h: String in out: out[h] += best[h]
	return out

static func best_hall(g: Dictionary, d: Dictionary) -> String:
	var v := leaning(d)
	var got := ""
	for h: String in v: if has_room(g, HALLS[h].key) and (not got or v[h] > v[got]): got = h
	return got

static func join(g: Dictionary, d: Dictionary, hall: String, quiet := false) -> void:
	if g.halls.has(d.hall) and g.halls[d.hall].head == d.id: g.halls[d.hall].head = -1
	d.hall = hall
	if not quiet: Sim.say(g, "%s has joined the %s." % [d.name, HALLS[hall].name], "info", d.id)

static func invite_odds(g: Dictionary, d: Dictionary, hall: String) -> int:
	var v := leaning(d)
	var now: float = v.get(d.hall, 0.2) + (0.3 if d.hall else 0.0) + d.merit.get(d.hall, 0.0) * 0.02
	return clampi(roundi(55 + (v[hall] - now) * 70 + (d.loyal - 50) * 0.4), 4, 96)

static func invite(g: Dictionary, d: Dictionary, hall: String) -> bool:
	if Rng.chance(g, invite_odds(g, d, hall) / 100.0):
		join(g, d, hall)
		return true
	d.refused += 1
	return false

## A head lends the whole hall their eye, and is paid 2 more each payday.
static func head_problem(g: Dictionary, hall: String, d: Dictionary) -> String:
	if d.hall != hall: return "Not of this hall"
	if grade(d, hall) < 1: return "Still an apprentice"
	return ""

static func set_head(g: Dictionary, hall: String, d: Dictionary) -> void:
	if head_problem(g, hall, d) or g.halls[hall].head == d.id: return
	var old := Person.any(g, g.halls[hall].head)
	if old: Lives.loyalty(g, old, -10, "Another leads my hall now")
	g.halls[hall].head = d.id
	Lives.loyalty(g, d, 9, "The master gave me the %s" % HALLS[hall].name)
	Sim.say(g, "%s now leads the %s." % [d.name, HALLS[hall].name], "good", d.id)
	for o: Dictionary in members(g, hall):
		if o.id != d.id and o.merit.get(hall, 0.0) > d.merit.get(hall, 0.0): Mind.remember(g, o, "slight", "%s was given the hall I built" % Lives.short(d), -7 if o.traits.has("proud") else -3, d.id)

# --- the working day ---

## What someone has to do today: their paid post, or the duty their hall gave them this morning.
static func turn(d: Dictionary) -> Dictionary: return d.job if d.job else d.get("shift", {})

## Whether the hours owed today are done.
static func served(d: Dictionary) -> bool: return turn(d).get("today", 0.0) >= turn(d).get("of", SHIFT)

static func on_shift(d: Dictionary, h: float) -> bool:
	if turn(d).is_empty() or d.job.get("skip", false): return false
	if d.job and JOBS[d.job.id].get("night", false): return h >= 20 or h < 4
	return h >= 7 and h < 18

static func works_nights(d: Dictionary) -> bool:
	return d.job and JOBS[d.job.id].get("night", false) and not d.job.skip

## Every step at work counts towards the day, and so does an errand for the master.
static func clock(g: Dictionary, d: Dictionary) -> void:
	var j := turn(d)
	if j.is_empty() or served(d): return
	if d.task.has("for_job"):
		j.today += 1.0 / Data.HOUR
		Market.hours(g, JOBS[j.id].hall, 1.0 / Data.HOUR)
	elif d.task.has("for_mission") and on_shift(d, Brain.hour(g)) and Board.find(g, d.mission).get("official", false): j.today += 1.0 / Data.HOUR

## Standing ready with nothing to do is still half a day's work.
static func hourly(g: Dictionary, d: Dictionary) -> void:
	if Myself.is_me(d): return
	if not on_shift(d, Brain.hour(g)) or served(d) or d.task.has("for_job"): return
	if d.downed or g.raiding or task(g, d).is_empty(): turn(d).today += 0.5

## The next piece of work for someone's post, in the shape of Brain's options.
static func duty(g: Dictionary, d: Dictionary) -> Dictionary:
	if not on_shift(d, Brain.hour(g)) or served(d) or Circles.off(g): return {}
	var out := task(g, d)
	if out.is_empty(): return {}
	out.prio = 10.0  # they signed for it: little else wins during a shift
	out.note = "it is my post" if d.job else "my hall asked me to"
	out.extra.for_job = true
	return out

static func _room(g: Dictionary, d: Dictionary, type: String, kind: String, left: float, extra := {}) -> Dictionary:
	var r := Brain._open(g, type, d)
	if r.is_empty(): return {}
	extra.room = r[0].id
	return {"kind": kind, "pos": Brain._spot(g, r[0]), "left": left, "extra": extra}

static func _fetch(g: Dictionary, d: Dictionary, res: String) -> Dictionary:
	return Board.task(g, d, {"id": -1, "kind": "gather", "what": res, "order": false})

static func _plant(g: Dictionary, d: Dictionary, type: String) -> Dictionary:
	for r: Dictionary in Brain._open(g, type, d):
		if r.growth < 0 and not Draft.leaves(g, r) or r.growth >= 1: return {"kind": "farm", "pos": Brain._spot(g, r), "left": 40, "extra": {"room": r.id}}
	return {}

static func task(g: Dictionary, d: Dictionary) -> Dictionary:
	var out := {}
	var id: String = turn(d).get("id", "")
	match id:
		"alchemist":
			var pill := Sim.next_order(g)
			if pill: out = _room(g, d, "alchemy", "alchemy", Data.PILLS[pill].work, {"pill": pill})
			if out.is_empty() and g.stock.herbs < 60: out = _plant(g, d, "garden")
			if out.is_empty() and g.stock.herbs < 60: out = _fetch(g, d, "herbs")
		"herbalist":
			if g.stock.herbs < 120: out = _plant(g, d, "garden")
			if out.is_empty() and g.stock.herbs < 90: out = _fetch(g, d, "herbs")
		"healer":
			var worst := {}
			for o: Dictionary in g.disciples:
				if o.id != d.id and o.hp < Person.max_hp(o) * 0.85 and (worst.is_empty() or o.hp / Person.max_hp(o) < worst.hp / Person.max_hp(worst)): worst = o
			if worst: out = {"kind": "tend" if worst.downed else "treat", "pos": Vector2i(worst.pos.round()), "left": 40, "extra": {"with": worst.id}}
			elif g.stock.herbs < 60: out = _fetch(g, d, "herbs")
		"smith", "armourer":
			var slot := "weapon" if id == "smith" else "armor"
			if Items.wanted(g, slot): out = _room(g, d, Data.CRAFT[slot].room, "forge", Data.CRAFT[slot].work, {"slot": slot})
			if out.is_empty() and id == "smith" and g.stock.ore < 40: out = _fetch(g, d, "ore")
			if out.is_empty() and id == "armourer" and g.stock.hide < 20: out = _hunt(g, d)
		"artisan":
			out = Wares.task(g, d)
			if out.is_empty() and g.stock.wood < 60: out = _fetch(g, d, "wood")
		"guard", "nightwatch":
			if id == "guard" and int(turn(d).today) % 3 == 2: out = _room(g, d, "yard", "train", 50)
			if out.is_empty(): out = Board.task(g, d, {"id": d.id * 7, "kind": "watch", "what": "", "order": false})
		"hunter": out = _hunt(g, d)
		"scribe": out = _room(g, d, "library", "copy", 60)
		"lecturer":
			var pupils: Array = g.disciples.filter(func(o: Dictionary) -> bool: return o.stage < d.stage and Mind._free(o) and not o.task.has("for_job"))
			if pupils:
				var o: Dictionary = Rng.pick(g, pupils)
				out = {"kind": "teach", "pos": Vector2i(o.pos.round()), "left": 40, "extra": {"with": o.id, "tries": 0}}
			else: out = _room(g, d, "library", "copy", 60)
		"cook":
			if g.stock.rice >= 3 and g.stock.meals < g.disciples.size() * 6: out = _room(g, d, "kitchen", "cook", 40)
		"farmer":
			out = _plant(g, d, "field")
			if out.is_empty() and g.stock.herbs < 90: out = _plant(g, d, "garden")
			if out.is_empty() and g.stock.herbs < 30: out = _fetch(g, d, "herbs")
		"builder", "gatherer":
			if id == "builder": for r: Dictionary in g.rooms:
				if out.is_empty() and Works.wanted(r) and Brain.builders(g, r.id) < 3: out = {"kind": "build", "pos": Brain._spot(g, r), "left": 60, "extra": {"room": r.id}}
			var need := ["wood", "stone", "spirit"]
			need.sort_custom(func(a: String, b: String) -> bool: return g.stock[a] / float(g.targets[a] + 1) < g.stock[b] / float(g.targets[b] + 1))
			for res: String in need: if out.is_empty() and g.stock[res] < maxi(80, g.targets[res] * 2): out = _fetch(g, d, res)
		"keeper": out = _room(g, d, "bank", "vault", 50)
		"trader": out = _room(g, d, "market", "trade", 50)
		"envoy": out = {"kind": "letters", "pos": g.post + Vector2i(1, 1), "left": 60, "extra": {}}
		_: out = Callings.task(g, d, id)
	if out: out.extra.erase("for_mission")
	return out

static func _hunt(g: Dictionary, d: Dictionary) -> Dictionary:
	return {"kind": "hunt", "pos": Board._wild(g, d), "left": 60, "extra": {}}

# --- days and paydays ---

static func payday_in(g: Dictionary) -> int:
	return Data.SEASON_DAYS - int(g.time / Data.DAY) % Data.SEASON_DAYS

static func bill(g: Dictionary) -> int:
	var v := 0
	for d: Dictionary in Person.everyone(g): if d.job: v += d.job.wage + d.job.owed
	for h: String in g.halls: if g.halls[h].head >= 0: v += 2
	return v

static func _earn(g: Dictionary, d: Dictionary, h: String, much: float) -> void:
	var before := grade(d, h)
	var lv := level(g, h)
	d.merit[h] = d.merit.get(h, 0.0) + much
	g.halls[h].done += much
	if grade(d, h) > before: Sim.say(g, "%s is now a %s of the %s." % [d.name, GRADES[grade(d, h)].to_lower(), HALLS[h].name], "good", d.id)
	if level(g, h) > lv: Sim.say(g, "The %s has grown: everyone in it works faster." % HALLS[h].name, "good")

static func daily(g: Dictionary) -> void:
	for d: Dictionary in Person.everyone(g):
		if d.job.is_empty():
			var done: Dictionary = d.get("shift", {})
			if done and done.today >= done.of * 0.7: _earn(g, d, JOBS[done.id].hall, 0.5)
			continue
		var away: bool = not g.disciples.has(d)
		var j: Dictionary = d.job
		if away or g.life.rest == int(g.time / Data.DAY) - 1: j.today = SHIFT  # a day off that was given is a day's work
		j.have += minf(j.today, SHIFT) / SHIFT
		j.days += 1
		if j.today >= SHIFT * 0.7:
			_earn(g, d, JOBS[j.id].hall, 1.0)
		j.today = 0.0
		var lazy := 0.02 + (0.07 if d.traits.has("dreamer") else 0.0) + (0.03 if d.traits.has("gluttonous") else 0.0) + (0.12 if d.mood < 35 else 0.0) + (0.1 if d.loyal < 30 else 0.0) + (0.3 if j.owed else 0.0)
		j.skip = not d.traits.has("diligent") and Rng.chance(g, lazy)
		if j.skip and not away: Sim.say(g, "%s has not come to work today. It will show in their wage." % d.name, "info", d.id)
		_boost(g, d)
	for h: String in g.halls:
		var head := Person.any(g, g.halls[h].head)
		if head.is_empty() or head.hall != h: g.halls[h].head = -1
	if int(g.time / Data.DAY) % Data.SEASON_DAYS == 0: _payday(g)
	if not open(g): return
	var taken := {}
	for d: Dictionary in Person.everyone(g): if d.job: taken[d.job.id] = taken.get(d.job.id, 0) + 1
	for d: Dictionary in Person.folk(g):
		if not d.hall and Rng.chance(g, 0.2):
			var h := best_hall(g, d)
			if h and leaning(d)[h] > 0.45: join(g, d, h)
		if d.job.is_empty() and d.mission < 0 and not d.downed: _apply(g, d, taken)

## Looks through the open posts and takes the one that suits, if any does.
static func _apply(g: Dictionary, d: Dictionary, taken: Dictionary) -> void:
	var best := ""
	var top := 45
	for j: String in JOBS:
		if taken.get(j, 0) >= g.posts[j].seats or problem(g, d, j): continue
		var o := odds(g, d, j)
		if o > top:
			top = o
			best = j
	if best and Rng.chance(g, top / 100.0):
		take_post(g, d, best)
		if d.job: taken[best] = taken.get(best, 0) + 1

static func _payday(g: Dictionary) -> void:
	var paid := 0
	var short := false
	var all := Person.everyone(g).filter(func(d: Dictionary) -> bool: return not d.job.is_empty())
	for d: Dictionary in all:
		var j: Dictionary = d.job
		var share := clampf(j.have / maxf(1, j.days) * 1.15, 0, 1)
		var due: int = roundi(j.wage * share * j.days / float(Data.SEASON_DAYS)) + j.owed
		j.have = 0.0
		j.days = 0
		var got: int = mini(due, int(g.stock.spirit))
		Market.spend(g, "Wages", got)
		d.purse += got
		paid += got
		j.owed = due - got
		if j.owed:
			short = true
			Lives.loyalty(g, d, -7, "My wages were not paid")
			Person.feel(g, d, "Unpaid", -9, 4)
			if j.owed > j.wage:
				Sim.say(g, "%s has waited two paydays and walked away from the post of %s." % [d.name, JOBS[j.id].name.to_lower()], "bad", d.id)
				d.job = {}
				continue
		elif got:
			Person.feel(g, d, "Payday", 6, 2)
			d.loyal = minf(100, d.loyal + 1.5)
		if j.ask:
			Sim.say(g, "%s waited for an answer about their raise, and has gone." % d.name, "bad", d.id)
			d.job = {}
		elif g.time >= j.until - Data.DAY / 2: _term_over(g, d)
	for h: String in g.halls:
		var head := Person.any(g, g.halls[h].head)
		if head and g.stock.spirit >= 2:
			Market.spend(g, "Wages", 2)
			head.purse += 2
			paid += 2
	g.late = g.late + 1 if short else maxi(0, g.late - 1)
	if short: Sim.say(g, "Payday, and the stores do not hold enough. People went home with promises.", "bad")
	elif paid: Sim.say(g, "Payday: %d spirit stones went out in wages." % paid, "info")
	Market.close_books(g)
	for d: Dictionary in Person.folk(g): Market.shop(g, d)

static func _term_over(g: Dictionary, d: Dictionary) -> void:
	var j: Dictionary = d.job
	var want := fair(g, d, j.id)
	if want > j.wage:
		j.ask = want
		Sim.say(g, "%s's term is over. They will stay on as %s for %d a payday, not %d." % [d.name, JOBS[j.id].name.to_lower(), want, j.wage], "good", d.id)
	elif d.loyal + d.mood > 60 and Rng.chance(g, 0.88): _renew(g, d)
	else:
		Sim.say(g, "%s has served their term as %s and wants a change." % [d.name, JOBS[j.id].name.to_lower()], "info", d.id)
		d.job = {}
