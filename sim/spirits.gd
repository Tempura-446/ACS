class_name Spirits
## What grows old here grows eyes 化形. Beasts do it (see Beasts), and so do thousand-year herbs, the elder tree and
## treasures that have been loved for long enough. Each keeps something of what it was.

const TALES := ["steps", "herbling", "treefolk", "toolfolk"]
const RIPE := 24  ## days a herb garden has to stand
const OLD_TREE := 34  ## the day the elder tree may first come in from the rain
const LOVED := 8  ## the level from which a treasure may step out of itself
const HAIR := 6  ## days between the rare herbs a ginseng child leaves on the sill

static func daily(g: Dictionary) -> void:
	for r: Dictionary in g.rooms: if r.type == "garden" and r.done: r.old = r.get("old", 0) + 1
	for d: Dictionary in g.disciples.duplicate(): _nature(g, d)
	if g.goal < 6 or g.time < g.next_folk or Saga._busy(g) or g.raid_warned: return
	var pool := []
	var said: Dictionary = g.folk_said
	for r: Dictionary in g.rooms: if r.type == "garden" and r.get("old", 0) >= RIPE and not said.has("herb"): pool.append({"id": "soul", "tale": "steps", "room": r.id})
	if said.get("herb", "") == "milk": pool = [{"id": "soul", "tale": "herbling"}]
	if not said.has("tree") and g.time >= OLD_TREE * Data.DAY and g.virtue >= 0 and g.wonders.any(func(w: Dictionary) -> bool: return w.kind == "elder"): pool.append({"id": "soul", "tale": "treefolk"})
	for d: Dictionary in g.disciples:
		var it := Fabao.of(d)
		if it and it.fab.natal == d.id and it.fab.lv >= LOVED and not it.fab.get("asked", false) and not it.get("unique", ""): pool.append({"id": "soul", "tale": "toolfolk", "who": d.id, "item": it.id})
	if pool.is_empty() or not Rng.chance(g, 0.3): return
	g.next_folk = g.time + Rng.i(g, 9, 15) * Data.DAY
	_begin(g, Rng.pick(g, pool))

static func _begin(g: Dictionary, e: Dictionary) -> void:
	if e.tale != "steps":
		var p := _make(g, e)
		if p.is_empty(): return
		e.face = p
		e.recruit = p
	g.event = e

static func _said(g: Dictionary, k: String, v: String) -> void:
	g.folk_said[k] = v

static func _make(g: Dictionary, e: Dictionary) -> Dictionary:
	var p := Person.create(g, Vector2(World.center(g)))
	for el: String in p.roots: p.roots[el] = mini(p.roots[el], 45)
	p.law = ""
	match e.tale:
		"herbling":
			p.roots.wood = 97
			p.traits = ["timid", "herbborn"]
			p.skills.farm = 12.0
			p.skills.heal = 10.0
			p.loyal = 85.0
			p.was = "the old root in the herb garden"
		"treefolk":
			p.roots.wood = 94
			p.roots.earth = 70
			Admission.season(p, 5)
			p.traits = ["serene", "treeborn"]
			for k: String in ["lore", "build", "guard"]: p.skills[k] = maxf(p.skills[k], 11)
			p.born = g.time - 300 * Data.YEAR
			p.loyal = 88.0
			p.insight = 60.0
			p.was = "the elder tree"
		"toolfolk":
			var d := Person.find(g, e.who)
			var it := Fabao.of(d) if d else {}
			if it.is_empty(): return {}
			p.roots[it.el] = 97
			Admission.season(p, clampi(d.stage - 1, 3, 6))
			p.traits = ["proud" if it.fab.stat == "attack" else "diligent", "toolborn"]
			p.skills.combat = maxf(p.skills.combat, 12)
			p.skills.guard = maxf(p.skills.guard, 8)
			p.born = g.time - 20 * Data.YEAR
			p.loyal = 92.0
			p.was = it.name
	p.hp = Person.max_hp(p)
	return p

# --- what they cannot help ---

static func folk(d: Dictionary) -> String:
	for t: String in ["beastborn", "herbborn", "treeborn", "toolborn"]: if d.traits.has(t): return t
	return ""

## Whether something they are will not let them do a chore.
static func refuses(d: Dictionary, job: String) -> bool:
	return job == "cook" and d.traits.has("herbborn") or job == "gather" and d.traits.has("treeborn")

static func _nature(g: Dictionary, d: Dictionary) -> void:
	if d.traits.has("herbborn"):
		var cooks: Array = g.disciples.filter(func(o: Dictionary) -> bool: return o.id != d.id and (o.job.get("id", "") == "cook" or o.skills.cook >= 8))
		if cooks and Rng.chance(g, 0.2):
			var o: Dictionary = Rng.pick(g, cooks)
			Person.feel(g, d, "%s looked at me over the soup" % Lives.short(o), -7, 2)
			Person.change_bond(g, d, o, -5)
		for o: Dictionary in g.disciples: if o.id != d.id: o.hp = minf(Person.max_hp(o), o.hp + 12)
		if g.time >= d.get("hair", 0):
			d.hair = g.time + HAIR * Data.DAY
			var k := Furnace.gather(g, 0.5)
			Sim.say(g, "%s left something on the kitchen sill, and ran: %s." % [d.name, Furnace.SIMPLES[k].name], "good", d.id)
	elif d.traits.has("treeborn"):
		d.demon = maxf(0, d.demon - 4)
		for o: Dictionary in g.disciples: if o.id != d.id: o.insight = minf(100, o.insight + 0.5)
	elif d.traits.has("toolborn"): _truth(g, d)

## They cannot lie, and have not yet learned when to say nothing.
static func _truth(g: Dictionary, d: Dictionary) -> void:
	if g.event: return
	for x: Array in [[Husk.culprit(g), g.husk], [Demonic.culprit(g), g.dark]]:
		var who: Dictionary = x[0]
		if who.is_empty() or who.id == d.id or not g.disciples.has(who) or x[1].sure == who.id or x[1].clues.is_empty() or not Rng.chance(g, 0.3): continue
		x[1].sure = who.id
		Sim.say(g, "“But it is %s,” said %s at breakfast, passing the salt. “Did nobody want to mention it?”" % [Lives.short(who), d.name], "bad", d.id)
		return
	if g.disciples.size() < 3 or not Rng.chance(g, 0.1): return
	var o: Dictionary = Rng.pick(g, g.disciples.filter(func(p: Dictionary) -> bool: return p.id != d.id))
	Person.change_bond(g, d, o, -6)
	o.insight = minf(100, o.insight + 6)
	Sim.say(g, "%s told %s the truth about their sword form. It took a while. Insight +6." % [d.name, Lives.short(o)], "info", d.id)

# --- what the master sees and chooses ---

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	match e.tale:
		"steps":
			return {"title": "Small footprints", "text": "Bare feet, very small, between the rows of the herb garden, from the oldest plant to the water bucket and back. The bucket is empty. The cook has noticed too.",
				"options": [["Leave a bowl of milk by the bed", "Lose 1 meal. Whoever it is will know they are welcome", g.stock.meals >= 1], ["Tie a red thread to its ankle", "Gain 3 great herbs and 2 mending pills. Virtue -10. It will not come again", true], ["Rake the path smooth, and say nothing", "It may show itself another time", true]]}
		"herbling":
			return {"title": "A child who smells of earth", "text": "They stand on one leg in the kitchen garden, no taller than the beans, with a leaf in their hair that is not a decoration. “You are the one with the milk,” they say. “Will the person with the big knife be there?”",
				"options": [["Promise them there will be no soup", "%s grows up with us, and leaves rare herbs on the sill" % e.recruit.name, true], ["Show them the way to deeper woods", "Virtue +10. Every herb garden ripens at once", true]]}
		"treefolk":
			return {"title": "The elder tree has come in from the rain", "text": "An old person sits on the step, very straight, with moss on one shoulder. “I have held that swing for four generations of you,” they say. “I should like to sit down now, if it is not a trouble.”",
				"options": [["Offer them a chair and a robe", "%s joins the sect. They never leave the valley, and never cut wood" % e.recruit.name, true], ["Ask for their blessing", "Everyone's insight +15 and mood +8. They go back to being a tree", true]]}
		"toolfolk":
			var d := Person.any(g, e.get("who", -1))
			var it := Fabao.of(d) if d else {}
			if it.is_empty() or it.id != e.item: return {"title": "An empty stand", "text": "Whatever it was has thought better of it.", "options": [["Continue", "", true]]}
			return {"title": "It has learned to knock", "text": "%s was not on its stand this morning. Someone was sitting there instead, straight-backed, with %s's way of tilting the head. “I would like to try the other end of the sleeve,” they said. “I am told I may not lie. I do not see why anyone would.”" % [it.name, Lives.short(d)],
				"options": [["Let them step out", "Lose %s. %s joins the sect, and is devoted to %s" % [it.name, e.recruit.name, Lives.short(d)], true], ["Ask them to stay in %s's hand" % Lives.short(d), "%s keeps the treasure, and it gives 12%% more for good" % Lives.short(d), true], ["Set them free", "Lose %s. Virtue +10, fame +5" % it.name, true]]}
	return {"title": "", "text": "", "options": [["Continue", "", true]]}

static func choose(g: Dictionary, i: int) -> void:
	var v := view(g)
	if i < 0 or i >= v.options.size() or not v.options[i][2]: return
	var e: Dictionary = g.event
	g.event = {}
	if v.options.size() < 2: return
	var p: Dictionary = e.get("recruit", {})
	match e.tale:
		"steps":
			if i == 0:
				g.stock.meals -= 1
				_said(g, "herb", "milk")
				g.next_folk = g.time + 2 * Data.DAY
				Sim.say(g, "In the morning the bowl was clean, and there was a daisy in it.", "good")
			elif i == 1:
				_said(g, "herb", "caught")
				for _k in 3: Furnace.gather(g, 1.0)
				g.pills.heal += 2
				g.virtue = maxf(-100, g.virtue - 10)
				Sim.say(g, "It made no sound at all. The herb garden has been very tidy since.", "bad")
		"herbling":
			_said(g, "herb", "done")
			if i == 0:
				p.since = g.time - 7 * Data.DAY
				p.parents = []
				p.mem = []
				g.children.append(p)
				g.folk += 1
				Sim.say(g, "%s sleeps in a flower pot by the stove, on the side away from the stove. They will be grown in %d days." % [p.name, Lives.GROWN - 7], "good")
			else:
				g.virtue = minf(100, g.virtue + 10)
				for r: Dictionary in g.rooms: if r.done and r.type == "garden": r.growth = 1.0
		"treefolk":
			_said(g, "tree", "done")
			if i == 0: _join(g, p, {})
			else:
				for o: Dictionary in g.disciples:
					o.insight = minf(100, o.insight + 15)
					Person.feel(g, o, "The elder tree knows my name", 8, 5)
		"toolfolk":
			var d := Person.any(g, e.who)
			var it := Fabao.of(d)
			it.fab.asked = true
			if i == 1:
				it.fab.kept = true
				Arts.tally(g, d)
				Sim.say(g, "%s thought about it, and lay down again. It is warmer now than metal ought to be." % it.name, "good", d.id)
				return
			d.gear.erase("charm")
			Arts.tally(g, d)
			if i == 0: _join(g, p, d)
			else:
				g.virtue = minf(100, g.virtue + 10)
				g.fame += 5
				Mind.remember(g, d, "beast", "%s bowed to me at the gate, and I bowed lower" % it.name, 6)
				Sim.say(g, "%s went to find out what is on the other side of the hill, and has promised to describe it accurately." % it.name, "good", d.id)

static func _join(g: Dictionary, p: Dictionary, d: Dictionary) -> void:
	p.pos = d.pos if d and g.disciples.has(d) else Vector2(World.center(g))
	p.heard = g.time
	p.roamed = g.time
	g.disciples.append(p)
	Arts.tally(g, p)
	p.hp = Person.max_hp(p)
	g.folk += 1
	g.fame += 6
	if d:
		Person.change_bond(g, p, d, 85)
		Mind.remember(g, d, "beast", "%s has hands now, and corrects my grip" % p.was, 10, p.id)
	g.fx.append({"kind": "rise", "pos": p.pos, "who": p.id, "el": Data.LAWS[p.law].el if p.law else "wood", "big": true})
	Sim.say(g, "%s has taken human shape, and the name %s." % [Items.cap(p.was), p.name], "good", p.id)
