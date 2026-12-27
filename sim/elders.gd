class_name Elders
## Elders 长老 carry the weight. Every hall has someone who leads it: each morning they look at what is needed and hand out
## the day's work to their people by what each does best. That is duty 值役, not a paid post: it earns merit, not wages.
## The master may still open posts, name heads and move people. How many one person can direct depends on their rank.

const PER := 12  ## people for each further elder
const MOST := 12
const FEW := 12  ## a sect smaller than this only hands out what it cannot do without
const REACH := [5, 6, 8, 20]  ## how many people someone of each rank can give work to
const DUTY := [5.0, 3.0, 0.0, 0.0]  ## hours of duty a day, by rank: labour belongs to the outer court
## What part of the sect each hall wants, when all of them stand.
const SHARE := {"works": 0.26, "hearth": 0.26, "blade": 0.17, "cauldron": 0.11, "anvil": 0.08, "scripture": 0.08, "road": 0.04}
## Work that a leader hands out by themselves. Spying and writing to other sects stay with the master.
const EXTRA := ["storyteller", "musician", "teamaster", "chronicler", "diviner", "tutor", "charmwright", "arraymaster", "beastkeeper", "arbiter", "trader", "mapmaker"]

# --- seats ---

static func seats(g: Dictionary) -> int:
	return mini(MOST, 2 + Person.everyone(g).size() / PER + Court.grade(g))

static func count(g: Dictionary) -> int:
	return Person.everyone(g).filter(func(d: Dictionary) -> bool: return d.rank == 3 and not Myself.is_me(d)).size()

static func has_seat(g: Dictionary) -> bool: return count(g) < seats(g)

# --- who leads ---

static func on(g: Dictionary) -> bool: return Halls.open(g) and g.standing.get("halls", true)

## The head the master named, or else whoever has taken it on: {} when a hall has nobody.
static func leader(g: Dictionary, hall: String) -> Dictionary:
	var h: Dictionary = g.halls[hall]
	return Person.any(g, h.head if h.head >= 0 else h.get("acting", -1))

static func reach(d: Dictionary) -> int: return REACH[d.rank] + int(d.skills.talk / 5.0)

static func _step_up(g: Dictionary, hall: String, folk: Array) -> void:
	var h: Dictionary = g.halls[hall]
	if h.head >= 0:
		h.acting = -1
		return
	if folk.any(func(d: Dictionary) -> bool: return d.id == h.get("acting", -1)): return
	h.acting = -1
	var best := {}
	for d: Dictionary in folk:
		if best.is_empty() or _weight(d, hall) > _weight(best, hall): best = d
	# In a handful of people everyone looks after something, and nobody needs to be told of it.
	if best.is_empty() or folk.size() < 2 and Person.folk(g).size() >= FEW: return
	h.acting = best.id
	if Person.folk(g).size() >= FEW: Sim.say(g, "%s looks after the %s until you name a head." % [best.name, Halls.HALLS[hall].name], "info", best.id)

static func _weight(d: Dictionary, hall: String) -> float:
	return d.rank * 10 + d.stage + d.skills.talk * 0.3 + d.merit.get(hall, 0.0) * 0.2

# --- which hall for whom ---

## The hall that suits someone best, also by which halls lack people.
static func fit(g: Dictionary, d: Dictionary) -> String:
	var lean := Halls.leaning(d)
	var all := maxf(1, Person.everyone(g).size())
	var best := ""
	var top := -1e9
	for h: String in SHARE:
		if not Halls.has_room(g, Halls.HALLS[h].key): continue
		var v: float = lean[h] + (SHARE[h] - Halls.members(g, h).filter(func(o: Dictionary) -> bool: return o.id != d.id).size() / all) * 3.0
		if v > top:
			top = v
			best = h
	return best

## Gives a hall to whoever has none.
static func place(g: Dictionary, d: Dictionary) -> void:
	if not on(g) or d.hall or d.focus == "cultivate" and d.rank > 1: return
	var h := fit(g, d)
	if h:
		Halls.join(g, d, h, true)
		d.placed = true

## A newcomer put somewhere for want of anything better may move once a hall for their gift is built.
static func _move(g: Dictionary, d: Dictionary) -> void:
	if not d.get("placed", false) or d.job or d.merit.get(d.hall, 0.0) >= 5: return
	var lean := Halls.leaning(d)
	for h: String in lean:
		if h == d.hall or not Halls.has_room(g, Halls.HALLS[h].key) or lean[h] < lean[d.hall] + 0.45 or Halls.members(g, h).size() > Person.everyone(g).size() * SHARE[h] * 1.5: continue
		Halls.join(g, d, h)
		return

# --- the morning ---

static func hungry(g: Dictionary) -> bool: return g.stock.rice + g.stock.meals < Person.folk(g).size() * 4

static func daily(g: Dictionary) -> void:
	for d: Dictionary in Person.everyone(g): d.shift = {}
	if not on(g): return
	for d: Dictionary in Person.folk(g):
		if d.hall: _move(g, d)
		else: place(g, d)
	var few: bool = Person.folk(g).size() < FEW
	for h: String in Halls.HALLS:
		var folk: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return d.hall == h)
		_step_up(g, h, folk)
		if not few: hand_out(g, h, folk)
	if few: _one_crew(g)

## A handful of people is one crew, and the master gives out the work: food first, then the roof, then what is running out.
static func _one_crew(g: Dictionary) -> void:
	var hands: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return can_serve(d, true))
	for h: String in ["hearth", "works", "cauldron"]: _share(g, needs(g, h), hands, true)

## Whether someone can be given work today.
static func hours(d: Dictionary, few := false) -> float: return maxf(DUTY[d.rank], 3.0) if few and d.rank < 3 else DUTY[d.rank]

static func can_serve(d: Dictionary, few := false) -> bool:
	return d.job.is_empty() and d.mission < 0 and not d.downed and d.ill.is_empty() and hours(d, few) > 0 and d.focus != "cultivate" and d.hp > Person.max_hp(d) * 0.5

static func willing(d: Dictionary) -> bool: return d.loyal >= 22 and d.mood >= 20

## One leader's morning: what is needed first, and for each the best pair of hands that is left.
static func hand_out(g: Dictionary, hall: String, folk: Array) -> void:
	var by := leader(g, hall)
	if by.is_empty() or not g.disciples.has(by): return
	_share(g, needs(g, hall), folk.filter(func(d: Dictionary) -> bool: return can_serve(d)).slice(0, reach(by)), false)

static func _share(g: Dictionary, wants: Array, hands: Array, few: bool) -> void:
	for need: Array in wants:
		for i: int in need[1]:
			if hands.is_empty(): return
			var skill: String = Halls.JOBS[need[0]].skill
			var best: Dictionary = {}
			for d: Dictionary in hands:
				if d.stage < Halls.JOBS[need[0]].get("stage", 0): continue
				if best.is_empty() or d.skills[skill] > best.skills[skill]: best = d
			if best.is_empty(): break
			hands.erase(best)
			if willing(best): best.shift = {"id": need[0], "today": 0.0, "of": hours(best, few)}

## What a hall has to do today, the most pressing first: [[post, how many]]. Whoever holds a paid post already counts.
static func needs(g: Dictionary, hall: String) -> Array:
	var all: int = Person.folk(g).size()
	var out := []
	var add := func(job: String, n: int) -> void:
		if not Halls.has_room(g, Halls.JOBS[job].room): return
		n -= Halls.holders(g, job).size()
		if n > 0: out.append([job, n])
	var stands := func(type: String) -> int: return g.rooms.filter(func(r: Dictionary) -> bool: return r.type == type and r.done).size()
	# An empty pot comes before everything: other halls lend their hands to the fields.
	if all >= FEW and hungry(g) and hall not in ["hearth", "works"]:
		add.call("farmer", ceili(stands.call("field") / 3.0))
		return out
	match hall:
		"hearth":
			if g.stock.meals < all * 3 and g.stock.rice >= 3: add.call("cook", ceili(all / 14.0))
			if g.stock.rice < all * 12: add.call("farmer", stands.call("field"))
			elif g.stock.herbs < 40: add.call("farmer", 1)
		"works":
			var sites: int = g.rooms.filter(Works.wanted).size()
			if sites: add.call("builder", mini(sites * 2, ceili(all / (3.0 if all < FEW else 5.0))))
			if ["wood", "stone", "spirit"].any(func(r: String) -> bool: return g.stock[r] < maxi(80, g.targets[r] * 2)): add.call("gatherer", ceili(all / 5.0))
		"cauldron":
			var hurt: int = Person.folk(g).filter(func(d: Dictionary) -> bool: return d.hp < Person.max_hp(d) * 0.7).size()
			if hurt: add.call("healer", ceili(hurt / 4.0))
			if Sim.next_order(g): add.call("alchemist", 1 + all / 40)
			if g.stock.herbs < 60 + all: add.call("herbalist", ceili(all / 16.0))
		"anvil":
			if Items.wanted(g, "weapon") or g.stock.ore < 20: add.call("smith", 1 + all / 40)
			if Items.wanted(g, "armor"): add.call("armourer", 1 + all / 40)
		"blade":
			add.call("guard", ceili(all / 16.0))
			if g.stock.hide < 20: add.call("hunter", ceili(all / 30.0))
		"scripture":
			if Person.folk(g).any(func(d: Dictionary) -> bool: return d.stage < 2): add.call("lecturer", ceili(all / 25.0))
			add.call("scribe", ceili(all / 40.0))
	# A handful of people cannot spare anyone for the walls and the desk.
	if all < FEW: return out.filter(func(n: Array) -> bool: return n[0] in ["cook", "farmer", "builder", "healer", "alchemist"] or n[0] == "gatherer" and not hungry(g))
	if all >= 20:
		for job: String in EXTRA: if Halls.JOBS[job].hall == hall: add.call(job, 1)
	return out

## Today's list of a hall, for the page: {post: [who]}.
static func plan(g: Dictionary, hall: String) -> Dictionary:
	var out := {}
	for d: Dictionary in Person.folk(g):
		if d.get("shift", {}).is_empty() or Halls.JOBS[d.shift.id].hall != hall: continue
		out[d.shift.id] = out.get(d.shift.id, []) + [d]
	return out
