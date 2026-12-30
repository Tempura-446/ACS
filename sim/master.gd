class_name Master
## The master's own life: people met on the road, courtship, marriages, affairs, and children of the house.

const ACTS := {
	"letter": {"name": "Write a letter", "desc": "Free"},
	"walk": {"name": "Spend an evening together", "desc": "Free. More, if they are drawn to you"},
	"gift": {"name": "Send a gift", "desc": "4 spirit stones"},
	"court": {"name": "Tell them how you feel", "desc": "Needs a bond of 40"},
	"propose": {"name": "Ask them to marry", "desc": "Needs a bond of 70, and a feast: 15 rice, 8 spirit stones"},
	"part": {"name": "End it", "desc": "They will not thank you"},
}
const FEAST := {"rice": 15, "spirit": 8}
const NAMES := ["Shen Wuyi", "Bai Songnian", "Luo Qingshan", "Yan Suihan", "Mo Tingxue", "Gu Changming"]

static func fresh(g: Dictionary) -> Dictionary:
	var roots := {}
	for e: String in Data.ELS: roots[e] = Rng.i(g, 30, 60)
	roots[Rng.pick(g, Data.ELS)] = Rng.i(g, 75, 95)
	return {"name": Rng.pick(g, NAMES), "look": Rng.i(g, 0, 9999), "roots": roots, "hearts": [], "acted": -999999, "born": g.time - Rng.i(g, 34, 42) * Data.YEAR, "heir": -1, "gift": "none"}

## Enough of a person for a portrait.
static func face(g: Dictionary) -> Dictionary:
	var body := Myself.of(g)
	if body: return {"look": body.look, "law": body.law, "stage": body.stage, "mood": body.mood, "scars": body.scars, "focus": "balanced"}
	var el: String = Data.ELS.reduce(func(a: String, b: String) -> String: return a if g.me.roots[a] >= g.me.roots[b] else b)
	var law: String = g.me.get("law", "")
	if not law: for l: String in Data.LAWS: if Data.LAWS[l].el == el and not Data.LAWS[l].has("lost"): law = l
	return {"look": g.me.look, "law": law, "stage": maxi(5, g.me.get("stage", 5)), "mood": 60, "scars": [], "focus": "balanced"}

static func them(g: Dictionary, h: Dictionary) -> Dictionary:
	return h.person if h.person else Person.any(g, h.who)

static func heart(g: Dictionary, id: int) -> Dictionary:
	for h: Dictionary in g.me.hearts: if h.who == id: return h
	return {}

static func with(g: Dictionary, state: String) -> Array:
	return g.me.hearts.filter(func(h: Dictionary) -> bool: return h.state == state)

## Someone of our own age and standing, met among other sects.
static func meet(g: Dictionary, sect: String) -> Dictionary:
	if g.me.hearts.filter(func(h: Dictionary) -> bool: return not h.person.is_empty()).size() >= 5: return {}
	var d := Admission.applicant(g)
	d.born = g.time - Rng.i(g, 24, 45) * Data.YEAR
	d.sect = sect
	Admission.season(d, Rng.i(g, 2, 4))
	d.fork = 0
	g.me.hearts.append({"who": d.id, "person": d, "bond": 14.0, "state": "met", "since": g.time, "secret": false})
	return d

## Whether one of our own may be courted: grown, free, of rank, and no family of the house.
static func may_court(g: Dictionary, d: Dictionary) -> bool:
	return not Myself.is_me(d) and d.rank >= 2 and Lives.age(g, d) >= 22 and d.partner < 0 and not d.get("past", {}).get("raised", false) and not d.traits.has("herbborn") and d.parents.is_empty() and not d.get("spouse", false) and heart(g, d.id).is_empty()

static func notice(g: Dictionary, d: Dictionary) -> void:
	if may_court(g, d): g.me.hearts.append({"who": d.id, "person": {}, "bond": clampf(d.loyal * 0.3, 5, 28), "state": "met", "since": g.time, "secret": false})

## How drawn they are to the master, 0 to 1. Fixed for each pair, as it is between disciples.
static func pull(g: Dictionary, h: Dictionary) -> float:
	return absi(hash(them(g, h).look * 31 + g.me.look)) % 100 / 100.0

static func pull_text(g: Dictionary, h: Dictionary) -> String:
	var p := pull(g, h)
	return "Looks for you in every room" if p > 0.7 else ("Laughs at your jokes" if p > 0.35 else "Polite")

static func problem(g: Dictionary, h: Dictionary, what: String) -> String:
	if them(g, h).is_empty(): return "They are gone"
	if g.time - g.me.acted < Data.DAY / 2 and what != "part": return "You have given today away already"
	match what:
		"walk", "letter": if h.state == "married" and what == "letter": return "They live here"
		"gift": if g.stock.spirit < 4: return "Needs 4 spirit stones"
		"court":
			if h.state != "met": return "They know"
			if h.bond < 40: return "Needs a bond of 40"
		"propose":
			if h.state != "lover": return "They would have to love you first"
			if h.bond < 70: return "Needs a bond of 70"
			if not Sim.can_afford(g, FEAST): return "Needs %s" % Sim.cost_text(FEAST)
		"part": if h.state == "met": return ""
	return ""

## Chance in percent that they say yes, and why.
static func odds(g: Dictionary, h: Dictionary, what: String) -> Dictionary:
	var why := [["What is between you", roundi(h.bond * 0.7)], [pull_text(g, h), roundi(pull(g, h) * 40) - 8], ["The name of the sect", mini(15, g.fame / 8)]]
	var others := with(g, "married").filter(func(o: Dictionary) -> bool: return o != h).size()
	if others: why.append(["You are married", -30 if what == "propose" else -18])
	if them(g, h).traits.has("proud"): why.append(["Proud", -6])
	var t := 0
	for w: Array in why: t += w[1]
	return {"chance": clampi(t, 4, 96), "why": why}

## Acts, and returns what they say to it.
static func act(g: Dictionary, h: Dictionary, what: String) -> String:
	if problem(g, h, what): return ""
	var d := them(g, h)
	var n := Lives.short(d)
	if what != "part": g.me.acted = g.time
	match what:
		"letter":
			h.bond = minf(100, h.bond + 4 + pull(g, h) * 4)
			return Rng.pick(g, ["Your handwriting is terrible. Write again.", "I read it twice. The second time was for the jokes.", "It rained on the letter, or you did."])
		"walk":
			h.bond = minf(100, h.bond + 4 + pull(g, h) * 11)
			return Rng.pick(g, ["You walk too fast for someone with nowhere to be.", "Look, the lamps are coming on below. Stay until the last one.", "Say something unwise. It is that sort of evening."])
		"gift":
			g.stock.spirit -= 4
			h.bond = minf(100, h.bond + 11)
			return Rng.pick(g, ["You remembered. I said that once, in the snow.", "It is too much. I am keeping it."])
		"court":
			if not Rng.chance(g, odds(g, h, what).chance / 100.0):
				h.bond = maxf(0, h.bond - 14)
				return Rng.pick(g, ["You do me an honour. Please do not do it again.", "Ask me in another life. I will be nicer in it."])
			h.state = "lover"
			h.secret = not with(g, "married").is_empty()
			h.bond = minf(100, h.bond + 12)
			return Rng.pick(g, ["You took your time.", "I had a speech ready. I have forgotten all of it. Yes."])
		"propose":
			for o: Dictionary in with(g, "married"):
				# Those already married to you have a say in it.
				if not o.get("open", false) and not Rng.chance(g, clampf(o.bond * 0.008, 0.05, 0.8)):
					o.bond = maxf(0, o.bond - 18)
					return "%s has heard about this from %s. There will be no wedding while they live here." % [n, Lives.short(them(g, o))]
				o.open = true
			if not Rng.chance(g, odds(g, h, what).chance / 100.0):
				h.bond = maxf(0, h.bond - 10)
				return "Not yet. Ask me when the plum trees have finished arguing with the frost."
			Sim.pay(g, FEAST)
			_wed(g, h)
			return "Yes. Now sit down before you fall down."
		"part":
			_part(g, h, "You ended it")
			return "Then I will take my lamp with me."
	return ""

static func _wed(g: Dictionary, h: Dictionary) -> void:
	var d := them(g, h)
	h.state = "married"
	h.secret = false
	h.since = g.time
	h.bond = minf(100, h.bond + 15)
	if h.person:
		h.person = {}
		d.pos = Vector2(World.center(g))
		d.rank = maxi(d.rank, 2)
		d.heard = g.time
		d.roamed = g.time
		g.disciples.append(d)
		Sects.change(g, d.sect, 12, "A marriage between our houses")
	d.spouse = true
	d.loyal = maxf(d.loyal, 88)
	Mind.remember(g, d, "love", "I married the master of this mountain", 10)
	for o: Dictionary in Person.everyone(g): Person.feel(g, o, "The master's wedding", 14, 4)
	Sim.say(g, "You and %s are married. The whole mountain ate too much." % d.name, "good", d.id)

static func _part(g: Dictionary, h: Dictionary, note: String) -> void:
	var d := them(g, h)
	g.me.hearts.erase(h)
	if d.is_empty() or h.state == "met": return
	if h.person: Sects.change(g, d.sect, -8, "You broke %s's heart" % Lives.short(d))
	else:
		d.erase("spouse")
		Lives.loyalty(g, d, -30 if h.state == "married" else -14, note)
		Person.feel(g, d, "It is over between us", -18, 6)
		d.demon = minf(90, d.demon + 12)
	Sim.say(g, "It is over between you and %s." % d.name, "bad", d.id)

static func daily(g: Dictionary) -> void:
	for h: Dictionary in g.me.hearts.duplicate():
		var d := them(g, h)
		if d.is_empty():
			g.me.hearts.erase(h)
			continue
		if h.person: d.hp = Person.max_hp(d)
		h.bond = maxf(0, h.bond - {"met": 0.5, "lover": 0.9, "married": 0.6}[h.state])
		if h.state == "met" and h.bond <= 0: g.me.hearts.erase(h)
		elif h.state != "met" and h.bond < 8: _part(g, h, "The master forgot me")
		elif h.state == "married" and h.bond >= 40: d.loyal = maxf(d.loyal, 60)
	if g.event: return
	var home := with(g, "married")
	for h: Dictionary in with(g, "lover"):
		if home.is_empty():
			h.secret = false
			continue
		if h.get("told", false) or home.all(func(o: Dictionary) -> bool: return o.get("open", false)): continue
		if Rng.chance(g, 0.07 if h.person else 0.14):
			g.event = {"id": "found", "who": them(g, home[0]).id, "other": h.who}
			return
	for h: Dictionary in home:
		var d := Person.find(g, h.who)
		if d.is_empty() or h.bond < 50 or g.time - h.since < 5 * Data.DAY or Lives.age(g, d) > 60 or g.children.size() >= Clan.room(g) or g.children.any(func(c: Dictionary) -> bool: return d.id in c.parents): continue
		if Rng.chance(g, 0.1):
			var c := Lives.born(g, d, Myself.of(g) if Myself.of(g) else {"name": g.me.name, "roots": g.me.roots, "stage": 5})
			c.parents = [d.id]
			c.mine = true
			Clan.settle(g, c, d, Myself.of(g))
			Mind.remember(g, d, "child", "%s was born on this mountain" % Lives.short(c), 10)
			Sim.say(g, "You and %s have a child: %s." % [Lives.short(d), c.name], "good", d.id)
			return

# --- found out ---

static func view(g: Dictionary) -> Dictionary:
	var home := Person.any(g, g.event.who)
	var h := heart(g, g.event.other)
	var other := them(g, h) if h else {}
	var n: String = Lives.short(home) if home else "Someone"
	var o: String = Lives.short(other) if other else "someone"
	return {"title": "A hairpin that is not theirs", "text": "%s has laid it on the table between you, very gently, and has not said a word. It belongs to %s." % [n, o],
		"options": [["End it with %s" % o, "%s's bond -10. %s will not forgive you" % [n, o], true], ["Tell the truth, and ask %s to live with it" % n, "%d%%: they allow it. Otherwise: they leave you" % _mercy(g), true], ["Deny everything", "35%: believed, this once. Otherwise: bond -45", true]]}

static func _mercy(g: Dictionary) -> int:
	return clampi(roundi(heart(g, g.event.who).get("bond", 0.0) * 0.75), 5, 80)

static func choose(g: Dictionary, i: int) -> void:
	if i < 0 or i > 2: return
	var home := heart(g, g.event.who)
	var other := heart(g, g.event.other)
	var ok := Rng.chance(g, (_mercy(g) if i == 1 else 35) / 100.0)
	g.event = {}
	if home.is_empty() or other.is_empty(): return
	var n := Lives.short(them(g, home))
	match i:
		0:
			home.bond = maxf(9, home.bond - 10)
			_part(g, other, "The master chose someone else")
		1:
			if ok:
				home.open = true
				other.told = true
				other.secret = false
				Sim.say(g, "%s thought about it for a day, and set a third cup." % n, "good")
			else: _part(g, home, "The master loved someone else")
		2:
			if ok: Sim.say(g, "%s nodded, and put the hairpin in their own sleeve." % n, "info")
			else:
				home.bond -= 45
				Sim.say(g, "%s does not believe you, and neither does anyone else." % n, "bad")
				Lives.loyalty(g, them(g, home), -15, "The master lied to me")
