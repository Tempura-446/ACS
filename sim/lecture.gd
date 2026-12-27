class_name Lecture
## The teaching hall 传功堂: one speaks and many listen, and what is heard depends on the hearer.

const WAIT := 2  ## days between two lessons
const LONG := 2  ## hours a lesson takes at least
const LATE := 6  ## and how long it waits for those still on the way
const SEATS := [0, 8, 12, 16]
const TOPICS := {
	"way": {"name": "The Way", "han": "讲道", "text": "Insight and Qi"},
	"art": {"name": "A form", "han": "传法", "text": "Teaches a form to those who lack it, and deepens it in those who know it"},
	"craft": {"name": "A craft", "han": "授艺", "text": "The skill the speaker is best at"},
}
const HEARD := [["Slept", "睡"], ["Heard the words", "闻"], ["Took it in", "悟"], ["Saw it whole", "通"]]
const WORTH := [0.0, 0.5, 1.0, 2.5]

static func setup(g: Dictionary) -> void:
	g.lecture = {"next": 0, "on": {}, "auto": false, "who": -1, "topic": "way", "art": -1, "last": {}, "held": 0}

static func hall(g: Dictionary) -> Dictionary:
	var out := {}
	for r: Dictionary in g.get("rooms", []): if r.type == "teach" and r.done and (out.is_empty() or Works.grade(r) > Works.grade(out)): out = r
	return out

## Whoever may stand in front, the master first: ids.
static func speakers(g: Dictionary) -> Array:
	var some: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return (d.stage >= 4 or d.rank >= 2) and _fit(d))
	some.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return voice(g, a.id) > voice(g, b.id))
	return [Lineage.me(g)] + some.map(func(d: Dictionary) -> int: return d.id)

static func _fit(d: Dictionary) -> bool:
	return not d.downed and not Golden.hidden(d) and d.hp >= Person.max_hp(d) * 0.35 and d.task.get("kind", "") not in ["sleep", "fight", "flee"]

## How well somebody explains things, in points of being understood.
static func voice(g: Dictionary, id: int) -> int:
	if Lineage.is_me(g, id): return 16
	var d := Person.find(g, id)
	return int(d.skills.lore * 1.5 + d.skills.talk * 0.7 + Stats.edge(d, "grace") * 1.5) if d else 0

## The forms somebody can teach. The master reads from whatever lies on the shelf.
static func forms(g: Dictionary, id: int) -> Array:
	if Lineage.is_me(g, id): return g.shelf.filter(func(a: int) -> bool: return g.arts[a].type == "form")
	var d := Person.find(g, id)
	return d.forms.keys().filter(func(a: int) -> bool: return d.forms[a] >= 33) if d else []

static func craft(d: Dictionary) -> String:
	var best := "combat"
	for k: String in Stats.SKILLS: if d.skills[k] > d.skills[best]: best = k
	return best

static func topic_problem(g: Dictionary, id: int, topic: String) -> String:
	if topic == "art" and forms(g, id).is_empty(): return "Knows no form well enough"
	if topic == "craft" and Lineage.is_me(g, id): return "You have people for that"
	return ""

static func problem(g: Dictionary, id: int) -> String:
	if War.on(g) or Roam.on(g): return "Not while you are away"
	if hall(g).is_empty(): return "Needs a teaching hall"
	if g.lecture.on: return "Everyone is on the way"
	if g.enemies: return "Not while we are under attack"
	if g.court.on: return "Everyone is in the great hall"
	if g.lecture.next > g.time:
		var left := ceili((g.lecture.next - g.time) / float(Data.HOUR))
		return "Again in %d hours" % left if left < 24 else "Again in %d days" % ceili(left / 24.0)
	var h := Brain.hour(g)
	if h < 6 or h >= 16: return "Only by day, well before the evening"
	if not id in speakers(g): return "Cannot speak today"
	if Lineage.is_me(g, id) and g.time - g.me.acted < Data.DAY / 2: return "You have given today away already"
	if hearers(g, id).is_empty(): return "There is nobody to teach"
	return ""

## Whoever has something to learn from them, the youngest in front.
static func hearers(g: Dictionary, id: int) -> Array:
	var by := Person.find(g, id)
	var out: Array = g.disciples.filter(func(d: Dictionary) -> bool: return d.id != id and _fit(d) and (by.is_empty() or d.stage < by.stage))
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.stage < b.stage or a.stage == b.stage and a.id < b.id)
	return out.slice(0, SEATS[Lineage.grade(g)])

static func element(g: Dictionary, id: int, topic: String, art: int) -> String:
	if topic == "art": return g.arts[art].el if g.arts.has(art) else ""
	if topic == "craft": return ""
	var law: String = Master.face(g).law if Lineage.is_me(g, id) else Person.find(g, id).get("law", "")
	return Data.LAWS[law].el if law else ""

## How likely somebody is to understand it: {chance, why}.
static func ear(g: Dictionary, d: Dictionary, id: int, topic: String, art := -1) -> Dictionary:
	var why := [["Sitting still and listening", 25], ["How well it is told", voice(g, id)]]
	var add := func(t: String, v: float) -> void: if int(v): why.append([t, int(v)])
	add.call("How quick they are", clampf(Stats.edge(d, "wit") * 4, -25, 25))
	var el := element(g, id, topic, art)
	if el: add.call("%s root %d" % [Data.EL_NAME[el], d.roots[el]], clampf((d.roots[el] - 45) * 0.4, -14, 20))
	if d.master == id: why.append(["Their own teacher", 15])
	var by := Person.find(g, id)
	if by:
		add.call("What they think of the speaker", clampf(Mind.feeling(g, d, by) * 0.2, -15, 15))
		if by.stage - d.stage >= 4: why.append(["Too far over their head", -10])
		if d.line >= 0 and by.line >= 0 and d.line != by.line and Lineage.rift(g, d.line, by.line) >= 45: why.append(["Of a line at odds with ours", -20])
	if d.rest < 30: why.append(["Can hardly keep their eyes open", -20])
	if d.mood < 30: why.append(["Their mind is elsewhere", -10])
	if Lineage.grade(g) > 1: why.append(["A better hall", 6 * (Lineage.grade(g) - 1)])
	return {"why": why, "chance": Mind.total(why, 3, 95)}

static func begin(g: Dictionary, id: int, topic: String, art := -1) -> bool:
	if topic == "art" and not art in forms(g, id): art = _best(g, id)
	if problem(g, id) or not TOPICS.has(topic) or topic_problem(g, id, topic): return false
	var people := hearers(g, id).map(func(d: Dictionary) -> int: return d.id)
	g.lecture.on = {"who": id, "topic": topic, "art": art if topic == "art" else -1, "people": people, "until": g.time + LONG * Data.HOUR}
	if Lineage.is_me(g, id): g.me.acted = g.time
	var r := hall(g)
	var i := 0
	for d: Dictionary in g.disciples:
		if d.id == id: _go(g, d, Vector2i(r.x + 1, r.y), "about to teach")
		elif d.id in people:
			_go(g, d, Vector2i(r.x + i % 4, r.y + 1 + i / 4 % 2), "a lesson in the teaching hall")
			i += 1
	Sim.say(g, "The wooden fish sounds from the teaching hall. %s will speak." % Lineage.name_of(g, id), "info")
	return true

static func _best(g: Dictionary, id: int) -> int:
	var out := -1
	for a: int in forms(g, id): if out < 0 or Items.rank(g.arts[a]) > Items.rank(g.arts[out]): out = a
	return out

static func _go(g: Dictionary, d: Dictionary, at: Vector2i, why: String) -> void:
	Brain._start(g, d, "lesson", at, maxf(0, g.lecture.on.until - g.time) + (LATE + 1) * Data.HOUR, {"room": hall(g).id})
	d.why = why

static func present(g: Dictionary) -> Array:
	var r := hall(g)
	if r.is_empty(): return []
	var area := World.room_rect(r).grow(1)
	return g.disciples.filter(func(d: Dictionary) -> bool: return d.task.get("kind", "") == "lesson" and area.has_point(Vector2i(d.pos.round())))

static func _awaited(g: Dictionary) -> bool:
	return g.time < g.lecture.on.until + LATE * Data.HOUR and g.disciples.any(func(d: Dictionary) -> bool: return d.task.get("kind", "") == "lesson" and not d.task.path.is_empty())

static func hourly(g: Dictionary) -> void:
	if War.on(g) or Roam.here(g): return
	if g.lecture.on:
		if g.time >= g.lecture.on.until and not _awaited(g) or g.enemies or hall(g).is_empty(): _close(g)
	elif g.lecture.auto and int(Brain.hour(g)) == 8:
		var who: int = g.lecture.who
		if not who in speakers(g) or Lineage.is_me(g, who): who = speakers(g)[1] if speakers(g).size() > 1 else -1
		if who == -1: return
		var topic: String = g.lecture.topic if topic_problem(g, who, g.lecture.topic) == "" else "way"
		begin(g, who, topic, g.lecture.art)

static func _close(g: Dictionary) -> void:
	var on: Dictionary = g.lecture.on
	var here := present(g)
	g.lecture.on = {}
	for d: Dictionary in g.disciples: if d.task.get("kind", "") == "lesson": d.task = {}
	var by := Person.find(g, on.who)
	var some := here.filter(func(d: Dictionary) -> bool: return d.id in on.people)
	if hall(g).is_empty() or g.enemies or some.is_empty() or not Lineage.is_me(g, on.who) and not here.has(by):
		Sim.say(g, "The lesson is broken off.", "info")
		return
	var rows := []
	var got := 0
	for d: Dictionary in some:
		var k := _hear(g, d, ear(g, d, on.who, on.topic, on.art).chance)
		_give(g, d, on, by, k)
		rows.append([d.id, d.name, k])
		if k >= 2: got += 1
	g.lecture.last = {"who": Lineage.name_of(g, on.who), "topic": on.topic, "art": on.art, "at": g.time, "rows": rows}
	g.lecture.next = g.time + WAIT * Data.DAY
	g.lecture.held += 1
	if by:
		Person.learn(by, "lore", 0.6)
		by.insight = minf(100, by.insight + mini(4, got))
		Lineage.spoke(g, by)
		if rows.size() >= 3 and got == 0: Person.feel(g, by, "Nobody understood a word", -4, 2)
		elif got >= 3: Person.feel(g, by, "They understood me", 5, 2)
	Sim.say(g, "%s has spoken in the teaching hall. %d came, and %d understood." % [Lineage.name_of(g, on.who), rows.size(), got], "good", by.get("id", -1))

## 0 slept, 1 heard the words, 2 understood, 3 saw it whole.
static func _hear(g: Dictionary, _d: Dictionary, chance: int) -> int:
	var v := Rng.i(g.lineage, 0, 99)
	return 3 if v < chance / 9 else 2 if v < chance else 1 if v < chance + 40 else 0

static func _give(g: Dictionary, d: Dictionary, on: Dictionary, by: Dictionary, k: int) -> void:
	var v: float = WORTH[k]
	if k == 0:
		d.rest = minf(100, d.rest + 10)
		return
	match on.topic:
		"way":
			d.insight = minf(100, d.insight + 5 * v)
			Cultivation.gain(g, d, 10 * v)
		"art":
			if d.forms.has(on.art): d.forms[on.art] = minf(100, d.forms[on.art] + 10 * v)
			elif k >= 2 and Arts.learn(g, d, on.art): d.forms[on.art] = 5.0 * v
			Person.learn(d, "arts", 0.5 * v)
			Arts.tally(g, d)
		"craft": Person.learn(d, craft(by), 1.0 * v)
	if d.master == on.who: Lineage.soak(g, d, 0.06 * v)
	if by and k >= 2: Person.change_bond(g, d, by, 2 * k - 2)
	if k == 3:
		g.fx.append({"kind": "layer", "pos": d.pos, "who": d.id, "el": Data.LAWS[d.law].el if d.law else "wood", "text": "悟"})
		Mind.remember(g, d, "taught", "It all made sense at once, in the teaching hall", 7, on.who if by else -1)
		Sim.say(g, "%s sat up in the middle of the lesson, and has not blinked since." % d.name, "good", d.id)
