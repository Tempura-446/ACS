class_name Callings
## The posts that make nothing you can stack in a shed: tales, records, omens, music, paper charms, order, lessons and maps.

## task kind: what it is called while they do it, the skill it uses, the attribute it slowly shapes.
const KINDS := {
	"tell": {"doing": "Telling a story", "skill": "talk", "hone": "grace"},
	"record": {"doing": "Writing the annals", "skill": "lore", "hone": "wit"},
	"divine": {"doing": "Reading the yarrow sticks", "skill": "lore", "hone": "sense"},
	"play": {"doing": "Playing the zither", "skill": "music", "hone": "grace"},
	"pet": {"doing": "Playing with the beasts", "skill": "beast", "hone": "grace"},
	"groom": {"doing": "Looking after the beasts", "skill": "beast", "hone": "grace"},
	"inscribe": {"doing": "Drawing paper charms", "skill": "arts", "hone": "will"},
	"probe": {"doing": "Looking into a case", "skill": "talk", "hone": "sense"},
	"settle": {"doing": "Settling a quarrel", "skill": "talk", "hone": "will"},
	"tutor": {"doing": "Teaching the children", "skill": "lore", "hone": "grace"},
	"spy": {"doing": "Listening at other people's doors", "skill": "step", "hone": "luck"},
	"match": {"doing": "Arranging an accidental meeting", "skill": "talk", "hone": "grace"},
	"array": {"doing": "Tuning the great formation", "skill": "qisense", "hone": "sense"},
	"tea": {"doing": "Pouring tea", "skill": "cook", "hone": "grace"},
	"chart": {"doing": "Drawing maps", "skill": "lore", "hone": "sense"},
}
const CHARMS := 20
const CHAPTERS := 80
const TALES := ["The Fox Who Paid Her Taxes", "Nine Doors and a Donkey", "The Immortal Who Forgot His Name", "Rain on the Bridge of Teeth", "The Swordsman's Third Wife", "How the Moon Lost a Bet", "The Ghost at the Noodle Stall", "A Thousand Li for One Pear", "The Carp in the Emperor's Bath", "Two Thieves and a Buddha"]
const CLOSING := ["So it was.", "Nobody slept much.", "The tea went cold while this was written.", "Those who were there tell it differently.", "It rained afterwards.", "Let whoever reads this do better.", "The old pine saw all of it."]

## The annals are worth reading: study goes faster by one part in a hundred for each chapter, up to a fifth.
static func learned(g: Dictionary) -> float:
	return 1.0 + minf(0.2, g.annals.size() * 0.01)

## The work of a post, in the shape of Brain's options, or {}.
static func task(g: Dictionary, d: Dictionary, job: String) -> Dictionary:
	match job:
		"storyteller": return Halls._room(g, d, "kitchen", "tell", 50)
		"chronicler": return Halls._room(g, d, "library", "record" if _news(g) else "copy", 60)
		"diviner": return Halls._room(g, d, "library", "copy" if g.foretold else "divine", 60)
		"musician": return {"kind": "play", "pos": World.center(g) + Vector2i(d.id % 5 - 2, 2), "left": 60, "extra": {}}
		"beastkeeper":
			if beasts(g) or g.den: return Halls._room(g, d, "den", "groom", 50)
			return Halls._hunt(g, d)
		"charmwright": return Halls._room(g, d, "library", "inscribe" if g.charms < CHARMS and g.stock.wood >= 1 else "copy", 50)
		"arbiter":
			var case := Justice.task(g)
			if case: return case
			var pair := _quarrel(g, d)
			if pair: return {"kind": "settle", "pos": Vector2i(pair[0].pos.round()), "left": 40, "extra": {"with": pair[0].id, "other": pair[1].id}}
			return Board.task(g, d, {"id": d.id * 7, "kind": "watch", "what": "", "order": false})
		"tutor": return Halls._room(g, d, "library", "tutor" if g.children else "copy", 60)
		"spy": return Halls._room(g, d, "market", "spy", 60)
		"matchmaker":
			var two := _pair(g, d)
			if two: return {"kind": "match", "pos": Vector2i(two[0].pos.round()), "left": 40, "extra": {"with": two[0].id, "other": two[1].id}}
			return Halls._room(g, d, "kitchen", "tell", 50)
		"arraymaster":
			var t: Array = g.rooms.filter(func(r: Dictionary) -> bool: return r.type == "tower" and r.done)
			if t.is_empty(): return {}
			return {"kind": "array", "pos": Brain._spot(g, t[(int(g.time / 60) + d.id) % t.size()]), "left": 60, "extra": {}}
		"teamaster": return Halls._room(g, d, "kitchen", "tea", 50)
		"mapmaker": return Halls._room(g, d, "library", "chart", 60)
	return {}

static func beasts(g: Dictionary) -> Array:
	return g.disciples.filter(func(o: Dictionary) -> bool: return o.gear.has("beast") and o.gear.beast.tier < 4 and Beasts.common(o.gear.beast))

## The two people at home who like each other least.
static func _quarrel(g: Dictionary, d: Dictionary) -> Array:
	var out := []
	var low := -12.0
	for a: Dictionary in Person.folk(g):
		for b: Dictionary in Person.folk(g):
			if a.id >= b.id or d.id in [a.id, b.id]: continue
			var v: float = a.bonds.get(b.id, 0.0)
			if v < low:
				low = v
				out = [a, b]
	return out

## Two people who might suit each other and have not noticed. The matchmaker can be wrong about nothing except the timing.
static func _pair(g: Dictionary, d: Dictionary) -> Array:
	var out := []
	var top := -10.0
	for a: Dictionary in Person.folk(g):
		for b: Dictionary in Person.folk(g):
			if a.id >= b.id or d.id in [a.id, b.id] or a.downed or b.downed: continue
			var v: float = a.bonds.get(b.id, 0.0)
			if v <= top or v >= 60 or not Lives.spark(g, a, b): continue
			top = v
			out = [a, b]
	return out

static func _news(g: Dictionary) -> Array:
	var from: int = g.annals[-1].n if g.annals else 0
	return g.log.filter(func(l: Dictionary) -> bool: return l.n > from and l.tone != "info")

## One step of the work. When it ends, something comes of it.
static func work(g: Dictionary, d: Dictionary, t: Dictionary) -> void:
	var def: Dictionary = KINDS[t.kind]
	var skill: float = d.skills[def.skill]
	t.left -= 1
	Person.learn(d, def.skill, 0.008)
	Stats.grow(d, def.hone, 0.0012)
	if t.kind == "play":
		for o: Dictionary in g.disciples:
			if o.pos.distance_to(d.pos) < 9: o.demon = maxf(0, o.demon - 0.008 * (1 + skill * 0.08))
	if t.left > 0: return
	Titles.did(d, t.kind)
	match t.kind:
		"spy": _spy(g, d, skill)
		"match":
			var a := Person.find(g, t.with)
			var b := Person.find(g, t.other)
			if a and b:
				Person.change_bond(g, a, b, 4 + skill * 0.4)
				for o: Dictionary in [a, b]: Person.feel(g, o, "Ran into someone, quite by accident", 4, 1)
		"array":
			g.array = minf(100, g.array + 5 + skill * 0.6)
			Battle.study(g, d, skill)
			if Flags.broken(g) and Flags.mend(g, true): Sim.say(g, "%s has set a broken flag upright again." % d.name, "info", d.id)
		"tea":
			if g.stock.herbs < 1: return
			g.stock.herbs -= 1
			for o: Dictionary in g.disciples:
				if o.pos.distance_to(d.pos) > 9: continue
				o.rest = minf(100, o.rest + 6 + skill * 0.4)
				o.insight = minf(100, o.insight + 0.4 + skill * 0.04)
				Person.feel(g, o, "A proper cup of tea", 3 + int(skill / 6), 0.8)
		"tell": _tell(g, d, skill)
		"record": _record(g, d, skill)
		"divine":
			if not g.foretold and not g.raid_warned and Rng.chance(g, 0.3 + skill * 0.04):
				g.foretold = true
				var from: String = "beasts from the hills" if g.raid_kind == "beast" else "raiders of the %s" % Sects.ALL[g.raid_sect].name
				Sim.say(g, "%s threw the yarrow sticks three times: %s, about day %d. We will be ready." % [d.name, from, int(g.next_raid / Data.DAY) + 1], "info", d.id)
		"play":
			for o: Dictionary in g.disciples: if o.pos.distance_to(d.pos) < 9: Person.feel(g, o, "Music across the yard", 3 + int(skill / 5), 0.8)
		"groom":
			for o: Dictionary in beasts(g):
				Beasts.grow(g, o.gear.beast, 0.7 + skill * 0.06)
				Beasts.fond(g, o.gear.beast, 0.3)
				Person.feel(g, o, "My beast is well looked after", 3, 1)
			for b: Dictionary in g.den:
				Beasts.grow(g, b, 0.7 + skill * 0.06)
				Beasts.fond(g, b, 0.3)
		"pet": Beasts.play(g, d)
		"inscribe":
			g.stock.wood = maxf(0, g.stock.wood - 1)
			g.charms = mini(CHARMS, g.charms + 1 + int(Rng.chance(g, skill * 0.04)))
			Talisman.scribble(g, skill)
		"probe": Justice.looked(g, d, t.get("case", -1))
		"settle":
			var a := Person.find(g, t.with)
			var b := Person.find(g, t.other)
			if a and b:
				Person.change_bond(g, a, b, 3 + skill * 0.4)
				if a.bonds.get(b.id, 0.0) > -12: Sim.say(g, "%s sat between %s and %s until they ran out of things to shout." % [d.name, Lives.short(a), Lives.short(b)], "good", d.id)
		"tutor":
			for c: Dictionary in g.children:
				Stats.grow(c, "wit", 0.12 + skill * 0.01)
				var best: String = d.skills.keys().reduce(func(x: String, y: String) -> String: return x if d.skills[x] >= d.skills[y] else y)
				Person.learn(c, best, 0.5 + skill * 0.05)
		"chart":
			if not Rng.chance(g, 0.12 + skill * 0.015): return
			var here := Vector2(Region.HOME)
			var dark: Array = g.region.sites.filter(func(s: Dictionary) -> bool: return not s.known)
			if dark.is_empty():
				Market.earn(g, "Maps sold", 1.5)
				return
			dark.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return here.distance_to(Vector2(a.x, a.y)) < here.distance_to(Vector2(b.x, b.y)))
			dark[0].known = true
			Sim.say(g, "%s worked out from old maps and gossip where %s lies." % [d.name, dark[0].name], "good", d.id)

## News, mischief, or a chase over the roofs.
static func _spy(g: Dictionary, d: Dictionary, skill: float) -> void:
	var foe := Sects.most_hostile(g)
	if not foe: foe = g.sects.keys().reduce(func(a: String, b: String) -> String: return a if g.sects[a].rel <= g.sects[b].rel else b)
	var name: String = Sects.ALL[foe].name
	if Rng.chance(g, 0.1 - skill * 0.004):
		Sects.change(g, foe, -5, "We caught a spy")
		d.hp = maxf(5, d.hp - 15)
		Sim.say(g, "%s was seen on a roof of the %s, and came home faster than planned." % [d.name, name], "bad", d.id)
		return
	if not Rng.chance(g, 0.3 + skill * 0.025): return
	if g.raid_kind != "beast" and not g.foretold and not g.raid_warned:
		g.foretold = true
		Sim.say(g, "%s read a letter not meant for us: raiders of the %s, about day %d." % [d.name, Sects.ALL[g.raid_sect].name, int(g.next_raid / Data.DAY) + 1], "good", d.id)
	elif Rng.chance(g, 0.5):
		g.sects[foe].power = maxf(20, g.sects[foe].power - 2)
		Sim.say(g, "%s moved every signpost around the %s. They have lost two days and a cart." % [d.name, name], "good", d.id)
	else:
		Market.earn(g, "Secrets sold", 3)
		Sim.say(g, "%s sold a secret of the %s back to the %s." % [d.name, name, name], "info", d.id)

static func _tell(g: Dictionary, d: Dictionary, skill: float) -> void:
	# Our own deeds go down better than anyone else's.
	var ours: bool = g.annals.size() > 0 and Rng.chance(g, 0.6)
	var about: String = Rng.pick(g, g.annals).title if ours else Rng.pick(g, TALES)
	var n := 0
	for o: Dictionary in g.disciples:
		if o.id == d.id or o.pos.distance_to(d.pos) > 9: continue
		n += 1
		Person.feel(g, o, "Heard \"%s\"" % about, 4 + int(skill / 4) + (2 if ours else 0), 1.0)
		if ours: Lives.loyalty(g, o, 0.6, "Our own story, well told")
	if ours and Rng.chance(g, 0.25 + skill * 0.02):
		g.fame += 1
		Sim.say(g, "%s told \"%s\" to %s, and to a pedlar who will repeat it." % [d.name, about, "%d of us" % n if n else "an empty kitchen"], "info", d.id)

## A chapter holds the three things that mattered most since the last one.
static func _record(g: Dictionary, d: Dictionary, skill: float) -> void:
	var news := _news(g)
	if news.is_empty(): return
	var lines := []
	for l: Dictionary in news: if not lines.has(l.text): lines.append(l.text)
	# Deaths, realms and weddings before broken furnaces.
	var weigh := func(s: String) -> int:
		for w: Array in [["killed", 9], ["died", 9], ["tribulation", 8], ["ascended", 9], ["married", 8], ["child", 7], ["treasure", 7], ["Foundation", 6], ["Core", 7], ["raid", 5], ["friends", 3], ["rivals", 3]]: if s.contains(w[0]): return w[1]
		return 1
	var top := lines.duplicate()
	top.sort_custom(func(a: String, b: String) -> bool: return weigh.call(a) > weigh.call(b))
	top = top.slice(0, 3)
	var text := " ".join(lines.filter(func(s: String) -> bool: return s in top))
	if skill >= 4: text += " " + CLOSING[absi(hash(text)) % CLOSING.size()]
	g.chapters += 1
	var year := int(g.time / Data.DAY) / Admission.YEAR + 1
	g.annals.append({"n": g.log_n, "t": g.time, "by": d.name, "title": "Chapter %d: %s, year %d" % [g.chapters, Cultivation.season(g)[0], year], "text": text})
	if g.annals.size() > CHAPTERS: g.annals.pop_front()
	if g.chapters % 5 == 0:
		g.fame += 2
		Sim.say(g, "%s closed chapter %d of our annals. Travellers have begun to ask for copies." % [d.name, g.chapters], "info", d.id)

## Before a raid, everyone who stands gets a paper charm, while they last.
static func brace(g: Dictionary) -> void:
	var n := 0
	for d: Dictionary in g.disciples:
		if d.downed or g.charms < 1 or not Combat.wants_to_fight(g, d): continue
		g.charms -= 1
		d.ward += Person.max_hp(d) * 0.15
		n += 1
	if n: Sim.say(g, "Paper charms burn blue on %d sleeves." % n, "info")

## Where a post stands, for the list of posts.
static func note(g: Dictionary, job: String) -> String:
	match job:
		"chronicler": return "%d chapters written. Study goes %d%% faster for it" % [g.chapters, roundi((learned(g) - 1) * 100)]
		"charmwright": return "%d of %d charms ready for the next raid" % [g.charms, CHARMS]
		"diviner": return "The next raid is foretold: about day %d" % (int(g.next_raid / Data.DAY) + 1) if g.foretold else "The next raid is not foretold yet"
		"tutor": return "%d children to teach" % g.children.size()
		"beastkeeper": return "%d beasts still growing" % beasts(g).size()
		"arraymaster": return "The formation is %d%% charged: raiders hit %d%% softer, towers %d%% harder" % [g.array, roundi(g.array * 0.15), roundi(g.array * 0.5)]
		"mapmaker": return "%d places still in the mist" % g.region.sites.filter(func(s: Dictionary) -> bool: return not s.known).size()
	return ""
