class_name Teams
## Who fights beside whom 分队. A formation holds only so many people, so a sect fights in several of them at once. The master
## can name teams and give each its own formation. Everyone else forms up by themselves, or fights alone, as they were told.
##
## g.battle.teams: [{id, form ("" when they choose), who: [ids]}]; g.battle.rest: "" when the others form up, "alone" when they do not.

const MOST := 10  ## figures one side can keep in order
const WAIT := 40  ## steps the first team is waited for, while people are still running up
const NAMES := [["Team One", "甲队"], ["Team Two", "乙队"], ["Team Three", "丙队"], ["Team Four", "丁队"], ["Team Five", "戊队"], ["Team Six", "己队"], ["Team Seven", "庚队"], ["Team Eight", "辛队"], ["Team Nine", "壬队"], ["Team Ten", "癸队"]]
const LONER := 1.08  ## whoever fights alone waits for nobody

static func fresh(g: Dictionary) -> void:
	var b: Dictionary = g.battle
	if not b.has("teams"): b.merge({"teams": [], "rest": ""})
	# A battle that was saved when one side made one figure is drawn up anew.
	if b.get("figs", {}).get("us", []) is Dictionary: b.figs = Zhen.fresh()

static func daily(g: Dictionary) -> void:
	if War.on(g) or Roam.on(g): return
	for t: Dictionary in g.battle.teams: t.who = t.who.filter(func(id: int) -> bool: return not Person.any(g, id).is_empty())

# --- the master's own teams ---

static func title(t: Dictionary) -> String: return NAMES[t.id][0]

static func by_id(g: Dictionary, id: int) -> Dictionary:
	for t: Dictionary in g.battle.teams: if t.id == id: return t
	return {}

static func of(g: Dictionary, who: int) -> Dictionary:
	for t: Dictionary in g.battle.teams: if who in t.who: return t
	return {}

static func add(g: Dictionary) -> Dictionary:
	for i in MOST:
		if by_id(g, i): continue
		var t := {"id": i, "form": "", "who": []}
		g.battle.teams.append(t)
		g.battle.teams.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.id < b.id)
		return t
	return {}

static func remove(g: Dictionary, t: Dictionary) -> void: g.battle.teams.erase(t)

static func room(t: Dictionary) -> int: return Forms.info(t.form).squad if t.form else 12

static func put(g: Dictionary, t: Dictionary, who: int) -> bool:
	if who in t.who: return true
	if t.who.size() >= room(t): return false
	leave(g, who)
	t.who.append(who)
	return true

static func leave(g: Dictionary, who: int) -> void: for t: Dictionary in g.battle.teams: t.who.erase(who)

## A smaller formation sends the last to join back to the others.
static func set_form(t: Dictionary, form: String) -> void:
	t.form = form
	if t.who.size() > room(t): t.who.resize(room(t))

static func people(g: Dictionary, t: Dictionary) -> Array: return g.disciples.filter(func(d: Dictionary) -> bool: return d.id in t.who)

## Why this team could not draw up now, or "".
static func problem(g: Dictionary, t: Dictionary) -> String:
	var who: Array = people(g, t).filter(func(d: Dictionary) -> bool: return not d.downed and Combat.wants_to_fight(g, d))
	if t.form: return Battle.problem(g, t.form, who)
	return "" if who.size() >= 3 else "Needs %d who will fight" % 3

## The strongest who are in no team yet, until it is full.
static func fill(g: Dictionary, t: Dictionary) -> void:
	var left := Battle.line(g).filter(func(d: Dictionary) -> bool: return of(g, d.id).is_empty() and Battle.station(g, d) in ["", "gate"])
	left.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Person.might(a) > Person.might(b))
	for d: Dictionary in left: if not put(g, t, d.id): return

## The teams they would make by themselves, written down so that the master can change them.
static func draft(g: Dictionary) -> void:
	var b: Dictionary = g.battle
	b.teams = []
	var loose := _by_might(Battle.line(g).filter(func(d: Dictionary) -> bool: return Battle.station(g, d) in ["", "gate"]), false)
	var used := {}
	while loose.size() >= 3 and b.teams.size() < MOST:
		var form := next(g, "us", loose, used, b.choose if b.known.has(b.choose) and used.is_empty() else "")
		if form == "": return
		used[form] = used.get(form, 0) + 1
		var t := add(g)
		t.form = form
		for d: Dictionary in loose.slice(0, Forms.info(form).squad): t.who.append(d.id)
		loose = loose.slice(Forms.info(form).squad)

static func _by_might(all: Array, foe: bool) -> Array:
	var out := all.duplicate()
	if foe: out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.get("captain", false) and not b.get("captain", false) or a.get("captain", false) == b.get("captain", false) and a.max_hp > b.max_hp)
	else:
		var v := {}
		for d: Dictionary in all: v[d.id] = Person.might(d)
		out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return v[a.id] > v[b.id])
	return out

# --- in a battle ---

## The formation for the next group: the one that was asked for, or whatever suits them and is not yet standing. An Earth or
## Heaven formation can stand only once on each side: there is one set of banners for it.
static func next(g: Dictionary, side: String, loose: Array, used: Dictionary, want := "") -> String:
	if want and (not used.has(want) or Forms.info(want).tier < Forms.MASTER) and _can(g, side, want, loose): return want
	var all: Array = g.battle.known.keys() if side == "us" else _theirs(g, loose.size())
	var best := ""
	var top := -99.0
	for k: String in all:
		if used.has(k) and Forms.info(k).tier >= Forms.MASTER or not _can(g, side, k, loose): continue
		var v: float = Battle.worth(g, k) if side == "us" else 0.2 * Forms.info(k).tier
		# Many who can stand in it are better than a few, and two different ones are better than the same one twice.
		v += minf(loose.size(), Forms.info(k).squad) * 0.02 - used.get(k, 0) * 0.3
		if v > top:
			top = v
			best = k
	return best

static func _can(g: Dictionary, side: String, k: String, loose: Array) -> bool:
	var who := loose.slice(0, Forms.info(k).squad)
	return Battle.problem(g, k, who) == "" if side == "us" else who.size() >= Forms.info(k).need

static func _theirs(g: Dictionary, n: int) -> Array:
	var out := Forms.ALWAYS.duplicate()
	if g.sects.has(g.raid_sect): for k: String in Forms.ALWAYS: out.append(Forms.better(g, g.raid_sect, k, n))
	return out

## Everyone on one side finds their team: whoever fell is replaced, newcomers join where there is room, and those left over make a new
## figure, as long as there are three of them.
static func draw_up(g: Dictionary, side: String, all: Array, against: Array) -> void:
	var b: Dictionary = g.battle
	var figs: Array = b.figs[side]
	var foe := side == "them"
	var want: String = b.foe.get("form", "") if foe else b.form
	var ids := {}
	for x: Dictionary in all: ids[x.id] = x
	var waited: bool = g.time - b.start > WAIT
	var great: bool = Grand.standing(g, side)
	var sig := hash([ids.keys(), want, waited, great] + ([] if foe else [b.teams, b.rest, b.stations]))
	if not b.has("drawn"): b.drawn = {}
	if b.drawn.get(side, 0) == sig: return
	b.drawn[side] = sig
	# Who is still where they were.
	for f: Dictionary in figs: Zhen.fill(f, f.who.filter(func(id: int) -> bool: return ids.has(id) and _stays(g, f, id, foe)))
	figs = figs.filter(func(f: Dictionary) -> bool: return _keeps(g, f, side, want, ids, great))
	b.figs[side] = figs
	var loose := {}
	for id: int in ids: loose[id] = true
	for f: Dictionary in figs: for id: int in f.who: loose.erase(id)
	if great and not figs.any(func(f: Dictionary) -> bool: return f.form == "grand"):
		# Everyone goes to the great one first.
		var most := Grand.most(g, side)
		var who := _by_might(all, foe).slice(0, most)
		figs.clear()
		figs.append(Zhen.raise(g, side, "grand", who, "great", against))
		loose = {}
		for x: Dictionary in all: if x.id not in figs[0].who: loose[x.id] = true
	if not foe:
		for t: Dictionary in b.teams:
			var who: Array = t.who.filter(func(id: int) -> bool: return loose.has(id))
			if who.is_empty(): continue
			var f := _team(figs, t.id)
			var form: String = t.form if t.form else next(g, side, who.map(func(id: int) -> Dictionary: return ids[id]), _used(figs))
			if f: Zhen.fill(f, f.who + who.slice(0, maxi(0, Forms.info(f.form).squad - f.who.size())))
			elif form and _can(g, side, form, who.map(func(id: int) -> Dictionary: return ids[id])): figs.append(Zhen.raise(g, side, form, who.slice(0, Forms.info(form).squad).map(func(id: int) -> Dictionary: return ids[id]), t.id, against))
			elif not waited: pass  # the others of the team are still on their way
			else: continue
			for id: int in who: loose.erase(id)
		for id: int in loose.keys(): if alone(g, id): loose.erase(id)
	# Room in those that stand already.
	for f: Dictionary in figs:
		if f.team is int: continue
		var n: int = (Grand.most(g, side) if f.form == "grand" else Forms.info(f.form).squad as int) - f.who.size()
		var more := loose.keys().slice(0, maxi(0, n))
		if more: Zhen.fill(f, f.who + more)
		for id: int in more: loose.erase(id)
	var rest := _by_might(loose.keys().map(func(id: int) -> Dictionary: return ids[id]), foe)
	# The first of them is worth waiting for: half a minute, while people are still pulling on their boots.
	var lead := figs.any(func(f: Dictionary) -> bool: return f.team is String and f.team != "")
	if not lead and not waited and not foe and not _can(g, side, want, rest) and Battle.problem(g, want) == "": rest = []
	while rest.size() >= 3 and figs.size() < MOST:
		var form := next(g, side, rest, _used(figs), "" if lead else want)
		if form == "": break
		var f := Zhen.raise(g, side, form, rest.slice(0, Forms.info(form).squad), "" if lead else "lead", against)
		if lead: figs.append(f)
		else: figs.insert(1 if great else 0, f)
		lead = true
		rest = rest.slice(Forms.info(form).squad)
	for f: Dictionary in figs: f.wide = Zhen.width(f)

static func _team(figs: Array, id: int) -> Dictionary:
	for f: Dictionary in figs: if f.team is int and f.team == id: return f
	return {}

static func _used(figs: Array) -> Dictionary:
	var out := {}
	for f: Dictionary in figs: out[f.form] = out.get(f.form, 0) + 1
	return out

## Is this still where they belong?
static func _stays(g: Dictionary, f: Dictionary, id: int, foe: bool) -> bool:
	if foe or f.form == "grand": return true
	var t := of(g, id)
	return t.id == f.team if t and f.team is int else (t.is_empty() and not f.team is int and not alone(g, id))

static func _keeps(g: Dictionary, f: Dictionary, side: String, want: String, ids: Dictionary, great: bool) -> bool:
	if f.form == "grand": return great and f.who.size() >= 3
	if f.who.size() < maxi(3, ceili(Forms.info(f.form).need * 0.5)): return false
	if side == "them": return f.team is not String or f.team != "lead" or f.form == want
	if f.form == "five" and Battle.problem(g, "five", f.who.map(func(id: int) -> Dictionary: return ids[id])): return false
	if f.team is int:
		var t := by_id(g, f.team)
		return not t.is_empty() and t.form in ["", f.form]
	return f.team != "lead" or f.form == want or Battle.problem(g, want) != ""

static func alone(g: Dictionary, id: int) -> bool:
	return g.battle.stations.get(id, "") == "alone" or g.battle.rest == "alone" and of(g, id).is_empty()

## Whoever was told to fight alone goes where they like, and strikes a little harder for it.
static func loner(g: Dictionary, d: Dictionary) -> float:
	return LONER if d.has("id") and alone(g, d.id) else 1.0
