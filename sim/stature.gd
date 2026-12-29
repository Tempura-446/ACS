class_name Stature
## The five forms of a sect 宗门五象: from a camp under the trees to the immortal mountain. A form is nothing one builds. It is what a stranger sees
## from the foot of the mountain, and it adds up what the ground plan already is: people, a gate, ways, courts, Qi at the doors, walls, great
## works. Each form wants a number of people and some of the things on its list, never all of them, so that no two mountains come to it the same way.
## What has been reached is kept.
##
## g.stature: {n: 1 to 5, since: the day, book: [[form, day]], day: the last day one was reached}

const FORMS := [
	{"name": "A camp under the trees", "han": "草创之初", "text": "Roofs wherever there was room for one. A shepherd took it for a camp, and he was not wrong."},
	{"name": "A gate in the hills", "han": "山中小派", "text": "There is a gate now, and a way that leads somewhere. Peddlers have begun to stop."},
	{"name": "A sect of courts", "han": "一方宗门", "text": "Walls, courts and a bell for meals. In the villages they say the name without explaining it."},
	{"name": "A great mountain sect", "han": "名山大宗", "text": "Cranes circle over the roofs. Travellers use the great hall to tell where north is."},
	{"name": "The immortal mountain", "han": "人间仙山", "text": "The clouds lie below the gate. Children are held up to look, and remember it when they are old."},
]
const PEOPLE := [0, 8, 20, 45, 80]
const NEED := [0, 3, 4, 5, 6]  ## how many things of its list a form wants
const FAME := [0, 4, 8, 14, 25]
const EARLY := 10  ## until this goal the next thing on the list is shown under the goal
## What each form looks at, and how much of it: [what, how much]. The first on a list is the one shown first.
const ASKS := [
	[],
	[["gate", 1], ["doors", 60], ["square", 5], ["court", 1], ["peace", 0]],
	[["court", 3], ["great", 1], ["doors", 75], ["qi", 50], ["wall", 1], ["order", 1], ["work", 1]],
	[["gate", 2], ["fine", 2], ["qi", 60], ["square", 9], ["wall", 1], ["order", 2], ["work", 2], ["peace", 0]],
	[["gate", 3], ["famous", 2], ["qi", 70], ["work", 3], ["whole", 2], ["order", 3], ["watch", 2], ["name", 4]],
]

static func home(g: Dictionary) -> bool: return g.has("stature") and not War.on(g) and not Roam.here(g)

## A sect from before this was thought of is what it is, without drums.
static func fresh(g: Dictionary) -> void:
	if g.has("stature"): return
	g.stature = {"n": 1, "since": 0, "book": [[1, 0]], "day": -1}
	if g.time <= 0 or War.on(g) or Roam.here(g): return
	var today := int(g.time / Data.DAY)
	while g.stature.n < FORMS.size() and ready(g):
		g.stature.n += 1
		g.stature.book.append([g.stature.n, today])
		g.stature.since = today

static func form(g: Dictionary) -> int: return g.get("stature", {}).get("n", 1)

static func title(g: Dictionary) -> String: return "%s %s" % [FORMS[form(g) - 1].name, FORMS[form(g) - 1].han]

static func houses(g: Dictionary) -> Array: return g.rooms.filter(func(r: Dictionary) -> bool: return r.done and r.type not in Data.OPEN_AIR and r.type not in Layout.FIELD)

## How much of a thing there is.
static func have(g: Dictionary, k: String) -> int:
	match k:
		"gate": return g.get("ways", {}).get("gate", {}).get("grade", 0)
		"doors":
			var all := houses(g)
			var on := Roads.net(g)
			return all.filter(func(r: Dictionary) -> bool: return Roads.joined(g, r, on)).size() * 100 / all.size() if all else 0
		"square":
			var q := Commons.square(g)
			return mini(q.rect.size.x, q.rect.size.y) if q and not q.yard else 0
		"court": return g.courts.filter(func(c: Dictionary) -> bool: return Precinct.closed(g, c) and Precinct.own(g, c).size() > 0).size()
		"fine": return g.courts.filter(func(c: Dictionary) -> bool: return c.grade >= 2).size()
		"famous": return g.courts.filter(func(c: Dictionary) -> bool: return c.grade >= 3).size()
		"peace": return Precinct.quarrels(g).size()
		"great": return Works.best(g.rooms, "great")
		"qi":
			var all := houses(g)
			var f := QiFlow.field(g)
			return all.filter(func(r: Dictionary) -> bool: return f.box.has_point(Roads.door(r)) and QiFlow.at(g, Roads.door(r)) * QiFlow.FULL >= QiFlow.SOME).size() * 100 / all.size() if all else 0
		"wall": return 1 if Bastion.holds(g) else 0
		"order": return Layout.step(g)
		"work": return Marvels.LIST.keys().filter(func(t: String) -> bool: return Works.best(g.rooms, t) > 0).size()
		"whole": return Marvels.LIST.keys().filter(func(t: String) -> bool: return Works.best(g.rooms, t) >= 3).size()
		"watch": return Bastion.towers(g).size()
		"name": return Renown.grade(g)
	return 0

## One line of a form's list, in words.
static func words(k: String, n: int) -> String:
	match k:
		"gate": return ["", "A gate at the foot of the mountain", "A mountain gate of the second grade", "A mountain gate of the highest grade"][n]
		"doors": return "%d%% of the houses lie on the main way" % n
		"square": return "A paved square of %d by %d" % [n, n]
		"court": return "A walled court with a purpose" if n == 1 else "%d walled courts with a purpose" % n
		"fine": return "%d fine courts" % n
		"famous": return "%d famous courts" % n
		"peace": return "Nobody lives beside what is loud, smoky or smelly"
		"great": return "A great hall"
		"qi": return "Qi reaches the doors of %d%% of the houses" % n
		"wall": return "A wall round everything, with a gate in it"
		"order": return "The grounds are at least: %s" % Zh.of(Layout.STEPS[n][1])
		"work": return "A great work" if n == 1 else "%d great works" % n
		"whole": return "%d great works in their last stage" % n
		"watch": return "%d ward towers that keep watch" % n
		"name": return "Our name: %s" % Zh.of(Renown.GRADES[n][0])
	return ""

## Where one goes to do something about it (see Hud._to).
static func where(k: String) -> String:
	return {"gate": "page:roads", "doors": "page:roads", "square": "paint:slate", "court": "page:courts", "fine": "page:courts", "famous": "page:courts", "peace": "page:courts", "great": "build:great",
		"qi": "page:qi", "wall": "page:bastion", "order": "page:plan", "work": "page:works", "whole": "page:works", "watch": "build:tower", "name": "world"}[k]

## Is there anything one could do about it yet?
static func can(g: Dictionary, k: String) -> bool:
	match k:
		"great": return Goals.unlocked(g, "great")
		"watch": return Goals.unlocked(g, "tower")
		"work", "whole": return Marvels.LIST.keys().any(func(t: String) -> bool: return Goals.unlocked(g, t))
		"qi": return g.goal >= 4
		"wall": return g.goal >= 7
		"peace": return g.goal >= 5
		"court": return g.goal >= 3
	return true

## The list of the form to come: [{k, n, have, met, text, to}]. Empty when there is none.
static func asks(g: Dictionary, n := form(g) + 1) -> Array:
	if n > FORMS.size(): return []
	return ASKS[n - 1].map(func(a: Array) -> Dictionary:
		var has := have(g, a[0])
		# Peace is worth something only where there are houses to quarrel.
		return {"k": a[0], "n": a[1], "have": has, "met": has >= a[1] if a[0] != "peace" else has == 0 and houses(g).size() >= 5, "text": words(a[0], a[1]), "to": where(a[0])})

static func ready(g: Dictionary) -> bool:
	var n := form(g) + 1
	if n > FORMS.size() or Person.folk(g).size() < PEOPLE[n - 1]: return false
	return asks(g, n).filter(func(a: Dictionary) -> bool: return a.met).size() >= NEED[n - 1]

## While a goal only wants waiting there is something to plan: the first thing on the list one can do now. {} when there is nothing.
static func hint(g: Dictionary) -> Dictionary:
	if not home(g) or g.goal < 1 or g.goal >= EARLY or g.enemies or form(g) >= FORMS.size(): return {}
	var list := asks(g)
	if list.filter(func(a: Dictionary) -> bool: return a.met).size() >= NEED[form(g)]: return {}
	for a: Dictionary in list: if not a.met and can(g, a.k): return a
	return {}

## Where banners stand along the main way: every few steps, now left and now right.
static var _rows := []
static var _rows_for := []
static func banners(g: Dictionary) -> Array:
	var key := [g.seed, g.get("edit_n", 0), g.rooms.size(), form(g)]
	if key == _rows_for: return _rows
	_rows_for = key
	_rows = []
	if form(g) < 2 or not home(g): return _rows
	var q: Dictionary = Roads.of(g).get("gate", {})
	if q.is_empty(): return _rows
	var h := Court.hall(g)
	var way := Roads._line(g, Vector2i(q.x, q.y), Roads.door(h) if h else World.center(g))
	for i in range(2, way.size() - 1, 4):
		var dir: Vector2i = way[i + 1] - way[i - 1]
		var side := Vector2i(-signi(dir.y), signi(dir.x)) * (1 if i % 8 == 2 else -1)
		for far in [2, 3]:
			var p: Vector2i = way[i] + side * far
			if World.reachable(g, p.x, p.y) and not g.floors.has(p) and not World.room_at(g, p) and not g.walls.has(p) and Sim.decor_at(g, p).is_empty():
				_rows.append(p)
				break
		if _rows.size() >= 6 * form(g): break
	return _rows

static func hourly(g: Dictionary) -> void:
	if not home(g) or g.enemies or g.event: return
	var today := int(g.time / Data.DAY)
	if g.stature.day == today or not ready(g): return
	g.stature.n += 1
	g.stature.day = today
	g.stature.since = today
	g.stature.book.append([g.stature.n, today])
	var x: Dictionary = FORMS[form(g) - 1]
	g.fame += FAME[form(g) - 1]
	for d: Dictionary in Person.folk(g): Person.feel(g, d, "I was there when we became more than we had been", 6 + 2 * form(g), 3.0)
	Sim.say(g, "From the foot of the mountain it looks different now: %s. Fame +%d." % [x.name.to_lower(), FAME[form(g) - 1]], "good")
	Commons.rejoice(g)

## How far the next form is, in one line.
static func next_text(g: Dictionary) -> String:
	if form(g) >= FORMS.size(): return ""
	var list := asks(g)
	return "%d of %d people, %d of %d things" % [Person.folk(g).size(), PEOPLE[form(g)], mini(NEED[form(g)], list.filter(func(a: Dictionary) -> bool: return a.met).size()), NEED[form(g)]]
