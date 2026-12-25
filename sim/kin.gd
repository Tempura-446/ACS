class_name Kin
## The family book. It remembers faces and marriages after people have died or gone, so that a house can be followed back.

const ME := -100  ## the master, who has no number of their own

static func daily(g: Dictionary) -> void:
	for d: Dictionary in Person.everyone(g) + g.children: note(g, d)
	_prune(g)

static func entry(g: Dictionary, id: int) -> Dictionary:
	if id == ME: return {"id": ME, "name": g.me.name, "face": Master.face(g), "parents": [], "wed": [], "born": g.me.born, "end": 0, "how": ""}
	return g.kin.get(id, {})

static func note(g: Dictionary, d: Dictionary) -> Dictionary:
	var e: Dictionary = g.kin.get(d.id, {"id": d.id, "wed": [], "parents": [], "end": 0, "how": ""})
	e.name = d.name
	e.born = d.born if not g.children.has(d) else d.since
	e.face = {"look": d.look, "law": d.law, "stage": d.stage, "mood": 60, "scars": d.scars.duplicate(), "focus": d.focus}
	for p: int in d.parents: if not p in e.parents: e.parents.append(p)
	if d.get("mine", false) and not ME in e.parents: e.parents.append(ME)
	if d.partner >= 0 and not d.partner in e.wed: e.wed.append(d.partner)
	if d.get("spouse", false) and not ME in e.wed: e.wed.append(ME)
	g.kin[d.id] = e
	return e

## Called while they can still be described.
static func gone(g: Dictionary, d: Dictionary, died: bool) -> void:
	var e := note(g, d)
	e.end = g.time
	e.how = "died" if died else "left"

## Strangers who came and went without leaving anyone behind are let go.
static func _prune(g: Dictionary) -> void:
	var held := {}
	for e: Dictionary in g.kin.values(): for id: int in e.parents + e.wed: held[id] = true
	for e: Dictionary in g.kin.values(): if e.end and not held.has(e.id) and e.parents.is_empty() and e.wed.is_empty(): g.kin.erase(e.id)

static func children(g: Dictionary, id: int) -> Array:
	return g.kin.values().filter(func(e: Dictionary) -> bool: return id in e.parents).map(func(e: Dictionary) -> int: return e.id)

static func partners(g: Dictionary, id: int) -> Array:
	var out: Array = entry(g, id).get("wed", []).duplicate()
	for e: Dictionary in g.kin.values(): if id in e.wed and not e.id in out: out.append(e.id)
	return out

static func parents(g: Dictionary, id: int) -> Array:
	return entry(g, id).get("parents", []).filter(func(p: int) -> bool: return not entry(g, p).is_empty())

## Five rows around one person, oldest first: grandparents, parents, their own generation, children, grandchildren.
static func tree(g: Dictionary, id: int) -> Array:
	var up: Array = parents(g, id)
	var top := []
	for p: int in up: for q: int in parents(g, p): if not q in top: top.append(q)
	var own := []
	for p: int in up: for c: int in children(g, p): if c != id and not c in own: own.append(c)
	own.append(id)
	for w: int in partners(g, id): if not w in own and entry(g, w): own.append(w)
	var down: Array = children(g, id)
	var last := []
	for c: int in down: for q: int in children(g, c): if not q in last: last.append(q)
	return [top, up, own, down, last]

## "Year 3 to year 9, died" in the sect's own years.
static func years(g: Dictionary, e: Dictionary) -> String:
	if e.end: return "%s day %d" % [e.how, int(e.end / Data.DAY) + 1]
	for c: Dictionary in g.children: if c.id == e.id: return "age %d" % int((g.time - c.since) / float(Data.DAY))
	return "age %d" % int((g.time - e.born) / float(Data.YEAR))
