class_name Scenes
## What happens on the mountain is seen on the mountain 场面. A question that can wait is not only a letter on the desk: two who quarrel stand
## in the yard and quarrel, a stranger stands at the gate, blue flowers glow where somebody saw them. The master goes there, or sends
## somebody, or moves people with their own hand. Nobody has to: what is left alone settles itself, as the letter would have.
##
## g.scenes: [{sid, id, kind, hot, at, who, guests, thing, met}]. The event it belongs to carries the same number as `scene`, on the desk
## as well as in the master's hand. A scene whose event is gone is over.
## kind: "pair" two of us face to face, "gate" somebody from outside, "thing" something lies there, "one" it is about somebody who goes on with their day.

const MOST := 4  ## more than this many at once would be a fair
const SOON := 12  ## hours until a small matter settles itself
const STAND := 7 * Data.HOUR  ## how long two of us stay with it before life goes on
const HOT := ["quarrel", "rivals", "bet", "cookoff", "rainroof", "race_dawn", "race_strap", "race_ahead", "race_praise", "race_bowl", "race_last"]  ## where voices are raised
## What leading them in and showing them out mean: numbers of the answers, or -1.
const WAYS := {"wanderer": [0, 2], "refugees": [0, 1], "merchant": [-1, 2], "tribute": [-1, 1]}
const THINGS := {"herbs": "flowers", "manuscript": "book", "rain": "rain"}
const SAY := {
	"hot": ["You always do this.", "It was your turn!", "Say that again.", "I counted the steps. You did not.", "Ask anybody!", "Then do it yourself.", "You were not even there.", "Fine. Fine!"],
	"wanderer": ["Is this the place?", "I can carry water.", "I have walked nine days.", "I can wait."],
	"merchant": ["Good stones, fair price!", "The donkeys say hello.", "Only today!"],
	"refugees": ["A bowl for the little one?", "It is all burnt.", "Only until the pass is clear."],
	"tribute": ["Handsome roofs.", "And no walls. Interesting.", "The Iron Lotus sends its regards."],
}

## An event that is played out keeps the number of its scene as "staged". Up to 4.0.0 that was "scene", a word the story and the
## revelations use for something else.
static func fresh(g: Dictionary) -> void:
	if not g.has("scenes"): g.scenes = []
	for e: Dictionary in [g.get("event", {})] + g.get("tray", {}).get("list", []).map(func(x: Dictionary) -> Dictionary: return x.e):
		if e.get("scene") is int:
			e.staged = e.scene
			e.erase("scene")

static func home(g: Dictionary) -> bool: return not War.on(g) and not Roam.here(g)

static func find(g: Dictionary, sid: int) -> Dictionary:
	for s: Dictionary in g.scenes: if s.sid == sid: return s
	return {}

static func letter(g: Dictionary, sid: int) -> Dictionary:
	for x: Dictionary in g.tray.list: if x.e.get("staged", -1) == sid: return x
	return {}

## The scene the open question belongs to, or {}.
static func now(g: Dictionary) -> Dictionary: return find(g, g.event.get("staged", -1)) if g.event and home(g) else {}

## What an event looks like from outside, or "" when there is nothing to see.
static func kind(g: Dictionary, e: Dictionary) -> String:
	if g.guests.any(func(u: Dictionary) -> bool: return is_same(u.event, e)): return "gate"
	if e.id in Tray.GATE or e.id == "tribute" or e.id == "lamp2" or e.id == "fox4": return "gate"
	if THINGS.has(e.id): return "thing"
	if Person.find(g, int(e.get("who", -1))).is_empty(): return ""
	if e.id in HOT and Person.find(g, int(e.get("other", -1))): return "pair"
	return "one"

## Whether a small matter can be played out in the valley, instead of being settled behind the master's back.
static func takes(g: Dictionary) -> bool:
	return g.tray.on and home(g) and g.scenes.size() < MOST - 1 and Tray.takes(g) and kind(g, g.event) in ["pair", "gate", "thing"]

# --- setting it up ---

static func stage(g: Dictionary, e: Dictionary) -> void:
	if e.has("staged") or e.has("scene") or not home(g) or g.scenes.size() >= MOST: return
	var k := kind(g, e)
	if k == "": return
	g.next_id += 1
	var s := {"sid": g.next_id, "id": e.id, "kind": k, "hot": e.id in HOT, "at": World.center(g), "who": [], "guests": [], "thing": THINGS.get(e.id, ""), "met": -99999, "since": g.time}
	match k:
		"pair":
			s.who = [e.who, e.other]
			s.at = _yard(g, (Person.find(g, e.who).pos + Person.find(g, e.other).pos) / 2.0)
		"one": s.who = [e.who]
		"thing": s.at = _lies(g, e)
		"gate": _callers(g, s, e)
	e.staged = s.sid
	g.scenes.append(s)
	if k == "pair": _meet(g, s)

## An open place for two beside each other, near `p`: if there is one, where no roof or tree stands in front of them.
static func _yard(g: Dictionary, p: Vector2) -> Vector2i:
	var from := Vector2i(p.round())
	var tall := {}
	for n: Dictionary in g.nodes:
		if n.kind == "tree" and n.regrow <= g.time and absi(n.x - from.x) < 16 and absi(n.y - from.y) < 16: tall[Vector2i(n.x, n.y)] = true
	var any := Vector2i(-1, -1)
	for r in range(0, 14):
		for dy in range(-r, r + 1): for dx in range(-r, r + 1):
			if maxi(absi(dx), absi(dy)) != r: continue
			var a := from + Vector2i(dx, dy)
			if not (_open(g, a) and _open(g, a + Vector2i.RIGHT)): continue
			if any.x < 0: any = a
			if _in_sight(g, a, tall): return a
	return any if any.x >= 0 else World.center(g)

static func _in_sight(g: Dictionary, a: Vector2i, tall: Dictionary) -> bool:
	for dy in 4: for dx in 4:
		var q := a + Vector2i(dx, dy)
		if World.room_at(g, q) or tall.has(q): return false
	return true

static func _open(g: Dictionary, a: Vector2i) -> bool: return World.reachable(g, a.x, a.y) and not World.room_at(g, a)

static func _lies(g: Dictionary, e: Dictionary) -> Vector2i:
	var c := World.center(g)
	if e.id == "manuscript":
		for t: String in ["library", "hall", "dorm"]: for r: Dictionary in g.rooms: if r.type == t and r.done: return _yard(g, Vector2(Roads.door(r)))
	if e.id == "herbs":
		for _i in 40:
			var p := c + Vector2i(Vector2.from_angle(Rng.between(g, 0, TAU)) * Rng.between(g, 9, 15))
			if _open(g, p): return _yard(g, Vector2(p))
	return _yard(g, Vector2(c))

## Where somebody from outside waits: before the gate, or on the southern side of the houses.
static func threshold(g: Dictionary) -> Vector2i:
	if Roads.of(g).get("gate", {}): return _yard(g, Vector2(Roads.root(g) + Vector2i(0, 2)))
	var south := World.center(g).y + 6
	for r: Dictionary in g.rooms: south = maxi(south, mini(World.room_rect(r).end.y + 1, World.center(g).y + 14))
	return _yard(g, Vector2(World.center(g).x, south))

static func _callers(g: Dictionary, s: Dictionary, e: Dictionary) -> void:
	for u: Dictionary in g.guests:
		if not is_same(u.event, e): continue
		# They have just walked in, and stay where they stand.
		g.guests.erase(u)
		u.merge({"stage": "wait", "path": [], "event": {}}, true)
		s.guests = [u]
		s.at = Vector2i(u.pos.round())
		return
	s.at = threshold(g)
	var from := Guests.edge(g)
	var n: int = 3 if e.id == "refugees" else 1
	for i in n:
		g.next_id += 1
		var person: Dictionary = e.recruit if e.has("recruit") and i == 0 else Guests.stranger(g, "iron" if e.id == "tribute" else "")
		var to: Vector2i = s.at + [Vector2i.ZERO, Vector2i.RIGHT, Vector2i(0, 1)][i]
		if not World.reachable(g, to.x, to.y): to = s.at
		s.guests.append({"id": g.next_id, "person": person, "title": "", "pos": from, "path": World.path(g, from, to), "stage": "wait", "event": {}, "cool": 0})

## Two who have something to settle walk up to each other, if nothing keeps them.
static func _meet(g: Dictionary, s: Dictionary) -> void:
	var h := int(Brain.hour(g))
	if s.met > g.time - STAND - 2 * Data.HOUR or h < 6 or h > 21 or g.enemies: return
	var both: Array = s.who.map(func(id: int) -> Dictionary: return Person.find(g, id))
	if not both.all(func(d: Dictionary) -> bool: return d and Hand.problem(g, d) == "" and d.food > 25 and d.rest > 25 and d.task.get("kind", "") not in ["sleep", "eat", "court", "lesson"] and not d.has("load")): return
	s.met = g.time
	for i in 2: Brain._start(g, both[i], "row", s.at + Vector2i(i, 0), STAND, {"with": both[1 - i].id, "scene": s.sid})

# --- looking at it ---

## Those who came from outside and are waiting, for whoever draws them.
static func callers(g: Dictionary) -> Array:
	var out := []
	if home(g): for s: Dictionary in g.get("scenes", []): out.append_array(s.guests)
	return out

static func there(g: Dictionary, s: Dictionary) -> bool:
	return s.kind == "pair" and s.who.all(func(id: int) -> bool:
		var d := Person.find(g, id)
		return d and d.task.get("kind", "") == "row" and d.task.path.is_empty())

## Where to look for it.
static func spot(g: Dictionary, s: Dictionary) -> Vector2:
	if s.kind == "gate" and s.guests: return s.guests[0].pos
	if s.kind == "one" or s.kind == "pair" and not there(g, s):
		var d := Person.find(g, s.who[0])
		if d: return d.pos
	return Vector2(s.at) + (Vector2(0.5, 0) if s.kind == "pair" else Vector2.ZERO)

## How much of the time is left before somebody else settles it, from 1 to 0.
static func left(g: Dictionary, s: Dictionary) -> float:
	var x := letter(g, s.sid)
	return clampf((x.until - g.time) / float(maxi(1, x.until - x.t)), 0, 1) if x else 1.0

static func line(g: Dictionary, s: Dictionary, i: int) -> String:
	var all: Array = SAY.get("hot" if s.hot else s.id, [])
	return all[(i * 5 + s.sid) % all.size()] if all else ""

# --- the hand ---

## Answers it without opening the letter: `i` is the number of the answer. False when it cannot be done.
static func settle(g: Dictionary, s: Dictionary, i: int) -> bool:
	if g.event or g.trib or g.bout or g.enemies: return false
	var x := letter(g, s.sid)
	if not x: return false
	var v := _view(g, x.e)
	if i < 0 or i >= v.options.size() or not v.options[i][2]: return false
	if not Tray.open(g, x): return false
	Events.choose(g, i)
	sweep(g)
	return true

static func _view(g: Dictionary, e: Dictionary) -> Dictionary:
	var was: Dictionary = g.event
	g.event = e
	var v := Events.view(g)
	g.event = was
	return v

## The answer that takes them in, and the one that sends them away, or -1.
static func ways(g: Dictionary, s: Dictionary) -> Array:
	if WAYS.has(s.id): return WAYS[s.id]
	if Tales.LIST.has(s.id): for i: int in Tales.LIST[s.id].options.size(): if Tales.LIST[s.id].options[i].has("recruit"): return [i, -1]
	return [-1, -1]

## What letting go of a stranger at this place would mean: {way, i, no, text}. way 1: they come in, -1: they go, 0: neither.
static func lead(g: Dictionary, s: Dictionary, p: Vector2) -> Dictionary:
	var c := Vector2(World.center(g))
	var gate := Vector2(threshold(g))
	var way := 0
	if World.room_at(g, Vector2i(p.round())) or p.distance_to(c) < p.distance_to(gate) and p.distance_to(gate) > 3.0: way = 1
	elif p.distance_to(gate) > 3.0 and p.distance_to(c) > gate.distance_to(c) + 1.5: way = -1
	var i: int = ways(g, s)[0 if way > 0 else 1] if way else -1
	if i < 0: return {"way": 0, "i": -1, "no": "", "text": ""}
	var x := letter(g, s.sid)
	if not x: return {"way": 0, "i": -1, "no": "", "text": ""}
	var o: Array = _view(g, x.e).options[i]
	return {"way": way, "i": i, "no": "" if o[2] else (o[3] if o.size() > 3 else "You do not have enough"), "text": o[0]}

## The scene somebody would be set down in the middle of, or {}.
static func under(g: Dictionary, d: Dictionary, p: Vector2) -> Dictionary:
	if home(g): for s: Dictionary in g.scenes:
		if not s.who.has(d.id) and s.kind in ["pair", "thing", "gate"] and s.id != "rain" and spot(g, s).distance_to(p) < 2.2 and (s.kind != "pair" or there(g, s)): return s
	return {}

## What sending `d` there would mean, in the shape of Hand's offers.
static func offer(g: Dictionary, d: Dictionary, s: Dictionary) -> Dictionary:
	var out := {"kind": "settle", "scene": s.sid, "skill": "talk", "like": "company", "who": s.who[0] if s.who else d.id, "no": "", "fit": -1}
	if s.kind == "thing":
		out.kind = "take"
		out.fit = 65 if s.id == "herbs" else -1
	elif s.id == "quarrel": out.fit = calm(d)
	return out

## How likely it is that they talk sense into two who quarrel.
static func calm(d: Dictionary) -> int:
	return clampi(roundi(30 + d.skills.talk * 4 + Mind.temper(d).social * 20 + d.rank * 8), 5, 95) if not Myself.is_me(d) else 100

## Somebody is set down in the middle of it, and has agreed. Returns what they say.
static func send(g: Dictionary, d: Dictionary, s: Dictionary) -> String:
	var x := letter(g, s.sid)
	if not x or g.event: return ""
	if s.kind == "thing":
		x.e.who = d.id
		return "I have it, master." if settle(g, s, 0) else ""
	if s.id == "quarrel":
		var a := Person.find(g, s.who[0])
		var b := Person.find(g, s.who[1])
		if not Tray.open(g, x): return ""
		g.event = {}
		Person.learn(d, "talk", 0.3)
		var well := Rng.chance(g, calm(d) / 100.0)
		if well:
			Person.change_bond(g, a, b, 20)
			for o: Dictionary in [a, b]:
				Person.change_bond(g, d, o, 6)
				Person.feel(g, o, "Somebody listened to both of us", 4, 2)
			Sim.say(g, "%s made peace between %s and %s." % [Lives.short(d), Lives.short(a), Lives.short(b)], "good", d.id)
		else:
			Person.change_bond(g, a, b, -8)
			Person.feel(g, d, "They both shouted at me", -4, 2)
			Sim.say(g, "%s and %s would not listen to %s." % [Lives.short(a), Lives.short(b), Lives.short(d)], "bad", d.id)
		sweep(g)
		return "Now shake hands." if well else "I tried."
	if not Tray.open(g, x): return ""
	Tray.answer(g, d)
	sweep(g)
	return "Leave it to me."

## One of two who quarrel has been carried off. Nobody was heard and nobody was right, but it is over.
static func part(g: Dictionary, s: Dictionary) -> bool:
	var x := letter(g, s.sid)
	if s.id != "quarrel" or not x or not Tray.open(g, x): return false
	g.event = {}
	var a := Person.find(g, s.who[0])
	var b := Person.find(g, s.who[1])
	for o: Dictionary in [a, b]: Person.feel(g, o, "Pulled apart like children", -3, 1)
	Person.change_bond(g, a, b, 4)
	Sim.say(g, "You pulled %s and %s apart. By evening both feel a little foolish." % [Lives.short(a), Lives.short(b)], "info")
	sweep(g)
	return true

## The scene in which this person stands, or {}.
static func with(g: Dictionary, d: Dictionary) -> Dictionary: return find(g, d.task.scene) if d.task.has("scene") else {}

# --- as time goes by ---

static func step(g: Dictionary) -> void:
	if g.scenes.is_empty(): return
	sweep(g)
	for s: Dictionary in g.scenes:
		for u: Dictionary in s.guests:
			if u.path.is_empty(): continue
			u.pos = u.pos.move_toward(Vector2(u.path[0]), 0.2 * World.pace(g, u.pos))
			if u.pos.distance_to(Vector2(u.path[0])) < 0.01: u.path.pop_front()
		if s.kind == "pair" and int(g.time) % Data.HOUR == 0: _meet(g, s)

## Closes what has been answered, by whomever.
static func sweep(g: Dictionary) -> void:
	for s: Dictionary in g.scenes.duplicate():
		if g.event.get("staged", -1) == s.sid or letter(g, s.sid): continue
		g.scenes.erase(s)
		for id: int in s.who:
			var d := Person.find(g, id)
			if d and d.task.get("scene", -1) == s.sid: d.task = {}
		for u: Dictionary in s.guests:
			var ours: Array = g.disciples.filter(func(d: Dictionary) -> bool: return is_same(d, u.person) or u.person.has("id") and d.id == u.person.id)
			if ours:
				ours[0].pos = u.pos
				ours[0].task = {}
				continue
			g.guests.append(u)
			Guests._leave(g, u)
