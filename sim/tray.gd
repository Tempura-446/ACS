class_name Tray
## The letter tray 信匣: what does not have to be answered this minute waits here instead of stopping the day.
##
## A question that comes up by itself is folded into a letter. The master opens it when they like, or hands it to whoever
## keeps the desk. That one answers as the person they are, and can be told afterwards whether it was well judged.
## Light letters nobody answers are settled by whoever they concern. Weighty ones are put into the master's hand on the last day.
##
## g.tray: on, stop {kind of question: true when it stops the day}, help (whoever keeps the desk answers light letters),
## trust (weighty ones too), list ([{t, until, e, title, kind, heavy}], the oldest first),
## done ([{t, title, how, who, why, lean, said}], what others answered, the newest first), n (letters so far)

const DAYS := 2  ## how long a letter waits
const SOON := 10  ## hours before whoever keeps the desk takes a letter up
const FULL := 6  ## more than this many do not fit, and the next question stops the day after all
const KEEP := 10  ## how many answers are remembered
## The kinds of question: [name, what they are about].
const KINDS := {
	"home": ["Daily life", "Small news, quarrels and favours among our own"],
	"heart": ["Somebody's past", "What people carry with them from before they came"],
	"matter": ["Weighty decisions", "Everything with a price, and whatever comes of it later"],
	"gate": ["People at the gate", "Strangers, pedlars and families on the road"],
	"sects": ["Other sects", "Visitors, letters and demands from other mountains"],
	"scroll": ["The long scroll", "What the one behind it all is up to between two chapters"],
	"year": ["Festivals", "How we keep the days of the year. They wait until evening"],
}
const GATE := ["wanderer", "merchant", "refugees", "jade"]

static func fresh() -> Dictionary:
	return {"on": false, "stop": {}, "help": true, "trust": false, "list": [], "done": [], "n": 0}

static func begin(g: Dictionary) -> void: g.tray.on = true

# --- what can wait ---

## Which kind of question lies open, or "" when it is one that cannot wait.
static func kind(g: Dictionary) -> String:
	var e: Dictionary = g.event
	if e.is_empty() or e.has("trip") or War.on(g) or Roam.on(g) or Myself.shut(g): return ""
	if e.id in GATE: return "gate"
	if e.id in Events.IDS: return "sects" if e.id == "tribute" else "home"
	if Tales.LIST.has(e.id): return {"home": "home", "early": "home", "matter": "matter", "due": "matter", "past": "heart", "called": "home"}.get(Tales.LIST[e.id].at, "")
	match e.id:
		"year": return "year"
		"line": return "home"
		"clan": return "matter" if Clan.heavy(e) else "home"
		"trade", "ware": return "home"
		"hearth": return "" if e.m == "below_raid" else "matter" if Hearth.heavy(e) else "home"
		"bank": return "matter" if e.m == "queue" else "home"
		"dao": return "matter" if e.m == "breaker" else "home"
		"mart": return "" if e.k == "sale" else ("matter" if Mart.heavy(e) else "home")
		"oath": return "matter" if e.tenet != "duel" else ""
		"peer": return "sects" if e.what in ["letter", "meet", "fallen"] else ""
		"story": return "scroll" if e.beat == "scene" else ""
		"outer": return "home"
		"dark": return "matter" if e.tale == "book" else ""
		"relic": return "sects" if e.tale == "covet" else ""
	return ""

## Whether so much hangs on it that nobody else answers it unasked.
static func heavy(g: Dictionary) -> bool:
	# Two people the master hardly knows can marry without them.
	if g.event.id == "courting" and Person.folk(g).size() >= Steward.CROWD and not ["who", "other"].any(func(k: String) -> bool: return _close(g, int(g.event.get(k, -1)))): return false
	return kind(g) in ["matter", "heart", "scroll"] or Tales.LIST.has(g.event.id) and Tales.LIST[g.event.id].options.any(Karma._heavy) or g.event.id == "relic"

## Whether somebody is close to the master, or of rank.
static func _close(g: Dictionary, id: int) -> bool:
	return id == g.me.id or Person.any(g, id).get("rank", 0) >= 2 or Cast.circle(g).any(func(d: Dictionary) -> bool: return d.id == id)

## Whether the open question can be laid aside. What has waited its two days cannot.
static func may(g: Dictionary) -> bool:
	return kind(g) != "" and (not g.event.has("late")) and g.tray.list.size() < FULL and g.enemies.is_empty()

## Whether it goes into the tray before anybody is disturbed.
static func takes(g: Dictionary) -> bool:
	return g.tray.on and may(g) and not g.tray.stop.get(kind(g), false)

# --- in and out ---

## `small`: nobody is told that it waits, and it settles itself before the day is over.
static func lay(g: Dictionary, small := false) -> void:
	var e: Dictionary = g.event
	var k := kind(g)
	var x := {"t": g.time, "until": g.time + DAYS * Data.DAY, "e": e, "title": Events.view(g).title, "kind": k, "heavy": heavy(g)}
	small = small or e.get("small", false)
	if small:
		e.small = true
		x.merge({"small": true, "until": g.time + Scenes.SOON * Data.HOUR}, true)
	if k == "year": x.until = g.time + maxi(2, 21 - int(Brain.hour(g))) * Data.HOUR
	# One that has been read and laid back does not gain a day by it.
	if e.has("due_by"): x.until = e.due_by
	else:
		g.tray.n += 1
		g.heard = g.time
	e.due_by = x.until
	g.tray.list.append(x)
	g.tray.list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.until < b.until)
	Scenes.stage(g, e)
	g.event = {}

## Whoever a letter is about may be gone by the time it is opened.
static func _stands(g: Dictionary, x: Dictionary) -> bool:
	var e: Dictionary = x.e
	# Only tales know how to speak of somebody who is on the road.
	var here := func(id: int) -> bool: return id < 0 or not (Person.any(g, id) if Tales.LIST.has(e.id) else Person.find(g, id)).is_empty()
	if not ["who", "other"].all(func(k: String) -> bool: return here.call(int(e.get(k, -1)))): return false
	if e.id == "line" and not ["a", "b"].all(func(k: String) -> bool: return not e.has(k) or not Lineage.line(g, e[k]).is_empty()): return false
	if e.id == "clan" and Clan._over(g, e): return false
	if e.id == "mart" and Mart._over(g, e): return false
	if e.id == "hearth" and Hearth.over(g, e): return false
	if e.id == "trade": return not Trade.over(g, e)
	if e.id == "ware": return not Wares.over(g, e)
	if e.id == "bank": return not Bank.over(g, e)
	if e.id == "dao": return not Reckon.over(g, e)
	if e.id == "oath" and not g.oath.held.any(func(t: Dictionary) -> bool: return t.id == e.tenet): return false
	return e.id != "peer" or not Peers.find(g, e.p).is_empty()

## Takes a letter up. False when there is nothing left to answer.
static func open(g: Dictionary, x: Dictionary) -> bool:
	if g.event or not g.tray.list.has(x): return false
	g.tray.list.erase(x)
	if not _stands(g, x):
		Sim.say(g, "%s. Time has settled it before you could." % x.title, "info")
		return false
	g.event = x.e
	return true

static func hours_left(g: Dictionary, x: Dictionary) -> int: return maxi(0, ceili((x.until - g.time) / float(Data.HOUR)))

static func when(g: Dictionary, x: Dictionary) -> String:
	var h := hours_left(g, x)
	return "Waits for %d more hours" % h if h > 1 else "Has to be answered now"

# --- somebody else answers ---

## Whoever would answer for us, or {}.
static func elder(g: Dictionary) -> Dictionary: return Steward.aide(g)

## `d` answers the open question the way they are.
static func answer(g: Dictionary, d: Dictionary) -> void:
	var v := Events.view(g)
	var best: int = Rivalry.drift(g, v) if str(g.event.id).begins_with("race_") else Roam.lean(g, v, d)
	var o: Array = v.options[best]
	var by := "bold" if "%" in str(o[1]) else ("open" if str(o[1]).to_lower().contains("lose") else "calm")
	var heard: int = g.get("heard", -9999)
	Events.choose(g, best)
	g.event = {}
	g.heard = heard
	g.tray.done.push_front({"t": g.time, "title": v.title, "how": o[0], "who": d.id, "lean": by, "said": 0})
	while g.tray.done.size() > KEEP: g.tray.done.pop_back()
	Sim.say(g, "%s. %s answered for you: %s." % [v.title, Lives.short(d), str(o[0])[0].to_lower() + str(o[0]).substr(1)], "info", d.id)

const WHY := {
	"bold": "%s would sooner dare than wonder.",
	"open": "%s does not count what it costs when somebody is asking.",
	"calm": "%s took the way with the fewest surprises.",
}

static func why(g: Dictionary, x: Dictionary) -> String: return WHY[x.lean] % Lives.short(Person.any(g, x.who))

## Tells them what we think of an answer. They remember it, and the next time they lean our way a little more.
static func judge(g: Dictionary, x: Dictionary, good: bool) -> void:
	var d := Person.find(g, x.who)
	if x.said or d.is_empty(): return
	x.said = 1 if good else -1
	if not d.has("taught"): d.taught = {}
	for k: String in WHY: if k == x.lean: d.taught[k] = clampf(d.taught.get(k, 0.0) + (0.3 if good else -0.45), -1.2, 1.2)
	if good:
		d.loyal = minf(100, d.loyal + 2)
		Person.feel(g, d, "My judgement was praised", 5, 3)
	else: Person.feel(g, d, "I answered for the master, and got it wrong", -4, 2)

## How much what they were told weighs when they look at an answer.
static func taught(d: Dictionary, said: String) -> float:
	if not d.has("taught"): return 0.0
	return d.taught.get("bold" if "%" in said else ("open" if said.to_lower().contains("lose") else "calm"), 0.0)

# --- the hours ---

static func hourly(g: Dictionary) -> void:
	if g.tray.list.is_empty() or g.event or g.trib or g.bout or g.enemies or War.on(g): return
	var away: bool = Roam.on(g) or Myself.shut(g)
	var by := elder(g)
	for x: Dictionary in g.tray.list.duplicate():
		if x.get("small", false):
			if x.until <= g.time and open(g, x): Karma.settle(g)
		elif not x.heavy and by and g.tray.help or x.heavy and by and g.tray.trust:
			if g.time - x.t < SOON * Data.HOUR and x.until > g.time: continue
			if open(g, x): answer(g, by)
		elif x.until <= g.time and not away:
			if not open(g, x): continue
			if x.heavy:
				g.event.late = true
				return
			var d := Person.find(g, g.event.get("who", -1))
			answer(g, d if d and not Myself.is_me(d) else Person.someone(g))
		# While we are on the road the letters wait for us, weighty or not.
		elif away and x.until <= g.time: x.until = g.time + Data.DAY / 2
