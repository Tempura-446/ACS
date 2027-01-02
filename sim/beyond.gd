class_name Beyond
## The realms above the Golden Core 金丹之上. Every one of them opens something new, and keeps what the lower ones gave:
##   Nascent Soul 元婴: the soul leaves the body, and sits down in any place on the map
##   Spirit Transformation 化神: a mind that lies over the whole province
##   Void Refining 炼虚: whoever travels with them is there at once, and they can fetch everybody home
##   Body Integration 合体: they and the mountain are one for a day
##   Great Vehicle 大乘: one word, and it is so
##   Crossing Tribulation 渡劫: the lightning comes when they call
## Each storm on the way has a face of its own (FACES). And whoever stands so high is seen from far away: old ancestors
## of other houses come out of their caves, to look, or with a sword.
##
## d.gifts: {k: when it can be used again}   d.soul: {site, until}   g.beyond: {rng, next, sense, hill {who, until}, seen, met}
## Its chances are its own.

const LIST := {
	"soul": {"stage": 8, "name": "Out of the body", "han": "元婴出窍", "glyph": "婴", "el": "water", "rest": 3, "does": "The soul sits down in a place on the map for ten hours. It finds that place and what lies near it, hears what is said there, and a party of ours there does 20% better. The body stays behind, and cannot defend itself"},
	"sense": {"stage": 9, "name": "A mind over the land", "han": "神识外放", "glyph": "神", "el": "metal", "rest": 7, "does": "For three days nothing moves on any road unseen, six more places are found, and nobody under our own roof can hide what they are"},
	"home": {"stage": 10, "name": "Fetch them home", "han": "破碎虚空", "glyph": "虚", "el": "earth", "rest": 5, "does": "Everyone who is on the road, or lost at the end of it, stands in our yard. Even in the middle of a fight"},
	"hill": {"stage": 11, "name": "One with the mountain", "han": "身合山川", "glyph": "山", "el": "wood", "rest": 8, "does": "For a day they and the mountain are one: blows on us here do 40% less, and every hour closes a tenth of our wounds"},
	"word": {"stage": 12, "name": "One word, and it is so", "han": "言出法随", "glyph": "言", "el": "fire", "rest": 9, "does": "They say one word, and the world does it"},
	"sky": {"stage": 13, "name": "The sky answers", "han": "代天行罚", "glyph": "雷", "el": "metal", "rest": 7, "does": "Nine bolts fall on our enemies, and three of them on whoever leads"},
}
const WORDS := {
	"halt": ["Halt", "止", "Every enemy stands still for eight breaths, whoever leads them for four"],
	"back": ["Begone", "退", "Whoever means to attack us next comes four days later"],
	"grow": ["Grow", "生", "Every field is ripe, and every felled tree stands again"],
	"peace": ["Peace", "和", "The house that hates us most forgets half of the reasons"],
	"well": ["Be well", "愈", "Everyone at home is healed, and nobody is ill"],
}
## What is different about the storm on the way out of each stage.
const FACES := {
	7: ["The fire of the heart 心火", "It burns whatever they have not forgiven. Their inner demon makes every strike up to 40% heavier."],
	8: ["The wind that loosens 罡风", "It blows through the meridians. Circulating Qi costs 30 instead of 20."],
	9: ["The empty storm 虚雷", "No strike is like the one before. Each may do half of what it should, or half as much again."],
	10: ["The weight of the mountain 山岳劫", "It presses. But whoever takes the lightning in is only hurt a little more by it."],
	11: ["Three beasts of cloud 雷兽", "Every third strike is a beast, and half as heavy again. The others are lighter."],
	12: ["The last nine 九九归一", "Heaven means it. Everything that softens a strike counts for a quarter less."],
}
const SOUL := 10 * 20  ## steps the soul stays away
const HELP := 20
const SENSE := 3
const BREATH := 12

static func fresh(g: Dictionary) -> void:
	if not g.has("beyond"): g.beyond = {"rng": hash(int(g.seed) * 131 + 4703) & 0xffffffff, "next": 0, "sense": 0, "hill": {}, "seen": [], "met": 0, "old": -1, "beaten": 0}

static func _ours(g: Dictionary, what: Callable) -> void:
	var keep: int = g.rng
	g.rng = g.beyond.rng
	what.call()
	g.beyond.rng = g.rng
	g.rng = keep

static func can(d: Dictionary, k: String) -> bool: return d.stage >= LIST[k].stage

static func gifts(d: Dictionary) -> Array: return LIST.keys().filter(func(k: String) -> bool: return can(d, k))

static func wait(g: Dictionary, d: Dictionary, k: String) -> int: return maxi(0, int(d.get("gifts", {}).get(k, 0)) - int(g.time))

## The highest anybody of ours has come, and who that is.
static func highest(g: Dictionary) -> Dictionary:
	return Person.everyone(g).reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if a and a.stage >= b.stage else b, {})

static func top(g: Dictionary) -> int: return highest(g).get("stage", 0)

static func _afar(g: Dictionary) -> bool: return War.on(g) or Roam.here(g) or Realm.fighting(g)

# --- when it can be used ---

static func problem(g: Dictionary, d: Dictionary, k: String) -> String:
	if not can(d, k): return "Not before %s" % Data.REALMS[Data.STAGES[LIST[k].stage].realm][0]
	if d.downed: return "They are down"
	if not g.disciples.has(d): return "They are away"
	if empty(g, d): return "Their soul is somewhere else"
	var left := wait(g, d, k)
	if left: return "It comes back in %d days" % ceili(left / float(Data.DAY)) if left > Data.DAY else "It comes back in %d hours" % ceili(left / float(Data.HOUR))
	match k:
		"soul", "sense": if g.enemies or _afar(g): return "Not in the middle of a fight" if g.enemies else "Only at home"
		"home":
			if _afar(g): return "Only at home"
			if away(g).is_empty(): return "Nobody is on the road"
		"hill": if _afar(g): return "Only at home"
		"sky": if g.enemies.is_empty(): return "It is kept for a fight"
	if k == "soul" and not Region.open(g): return "The mist still lies on the pass"
	return ""

static func word_problem(g: Dictionary, w: String) -> String:
	match w:
		"halt": if g.enemies.is_empty(): return "Nobody is attacking"
		"back": if g.enemies or g.raiding: return "They are here already"
		"peace": if _hater(g) == "": return "Nobody hates us"
		"grow": if not g.rooms.any(func(r: Dictionary) -> bool: return r.done and r.growth >= 0 and r.growth < 1) and not g.nodes.any(func(n: Dictionary) -> bool: return n.kind == "tree" and n.regrow > g.time): return "Nothing here is waiting to grow"
	return "Only at home" if _afar(g) and w != "halt" else ""

static func _hater(g: Dictionary) -> String:
	var all: Array = g.sects.keys().filter(func(id: String) -> bool: return g.sects[id].rel < 0)
	return all.reduce(func(a: String, b: String) -> String: return a if g.sects[a].rel <= g.sects[b].rel else b) if all else ""

## Trips that can be fetched. Whoever is a prisoner, in a secret realm or with an army is held by more than distance.
static func away(g: Dictionary) -> Array:
	return g.region.trips.filter(func(t: Dictionary) -> bool: return t.party and t.stage in ["out", "back", "lost"] and not t.get("captive", "") and t.aim not in ["war", "realm", "roam"])

# --- using it ---

static func use(g: Dictionary, d: Dictionary, k: String, aim := {}) -> bool:
	if problem(g, d, k): return false
	if k == "soul" and Region.site(g, aim.get("site", -1)).is_empty(): return false
	if k == "word" and (not WORDS.has(aim.get("word", "")) or word_problem(g, aim.word)): return false
	if not d.has("gifts"): d.gifts = {}
	d.gifts[k] = g.time + LIST[k].rest * Data.DAY
	g.fx.append({"kind": "beyond", "k": k, "who": d.id, "pos": d.pos, "el": LIST[k].el, "text": WORDS[aim.word][1] if k == "word" else LIST[k].han})
	_ours(g, func() -> void: _do(g, d, k, aim))
	return true

static func _do(g: Dictionary, d: Dictionary, k: String, aim: Dictionary) -> void:
	var n := Lives.short(d)
	match k:
		"soul": _leaves(g, d, Region.site(g, aim.site))
		"sense":
			g.beyond.sense = g.time + SENSE * Data.DAY
			var found := Region.reveal(g, 6)
			for x: Array in [[Husk.culprit(g), g.husk], [Demonic.culprit(g), g.dark]]: if x[0]:
				x[1].sure = x[0].id
				Sim.say(g, "%s opened their eyes and looked at %s for a long time. Whoever lives in there is not who we think." % [n, x[0].name], "bad", x[0].id)
			Sim.say(g, "%s closed their eyes, and every road in the province lay open before them.%s" % [n, " %d places nobody had told us about." % found if found > 1 else ""], "good", d.id)
		"home":
			var them := []
			for t: Dictionary in away(g).duplicate():
				them.append_array(t.party)
				Region._home(g, t)
			for o: Dictionary in them: if g.disciples.has(o): o.pos = d.pos + Vector2.from_angle(Rng.f(g) * TAU) * 1.4
			Sim.say(g, "%s put a hand through the air as if it were paper, and pulled %s home by the sleeve." % [n, Region.names(them)], "good", d.id)
		"hill":
			g.beyond.hill = {"who": d.id, "until": g.time + Data.DAY}
			Sim.say(g, "%s sat down, and the mountain breathed with them." % n, "good", d.id)
		"word": _said(g, d, aim.word)
		"sky":
			for i in 9:
				if g.enemies.is_empty(): break
				var head := Battle.chief(g)
				var e: Dictionary = head if head and i % 3 == 0 else Rng.pick(g, g.enemies)
				g.fx.append({"kind": "strike", "pos": e.pos})
				Combat._hit_enemy(g, e, Person.attack(d) * 2.6 * Rng.between(g, 0.8, 1.2), d, "metal")

static func _said(g: Dictionary, d: Dictionary, w: String) -> void:
	match w:
		"halt":
			for e: Dictionary in g.enemies:
				var n := BREATH * (4 if e.get("captain", false) else 8)
				e.still = maxi(e.get("still", 0), g.time + n)
				e.cool = maxi(0, e.cool) + n
		"back":
			g.next_raid += 4 * Data.DAY
			g.raid_warned = false
		"grow":
			for r: Dictionary in g.rooms: if r.done and r.growth >= 0: r.growth = 1.0
			for x: Dictionary in g.nodes: if x.kind == "tree": x.regrow = mini(x.regrow, g.time)
		"peace":
			var id := _hater(g)
			Sects.change(g, id, int(-g.sects[id].rel / 2.0), "A word nobody could argue with")
		"well":
			for o: Dictionary in g.disciples:
				o.hp = Person.max_hp(o)
				o.downed = false
				o.ill = {}
	Sim.say(g, {"halt": "%s said one word. Even the dust stopped.", "back": "%s said one word to the road. Somewhere an army forgot what it had come for.", "grow": "%s said one word, and the fields hurried.", "peace": "%s said one word, and far away somebody put down a sword and wondered why they had held it.", "well": "%s said one word, and everybody got up."}[w] % Lives.short(d), "good", d.id)

# --- the soul on its way ---

static func empty(g: Dictionary, d: Dictionary) -> bool: return d.get("soul", {}).get("until", 0) > g.time

static func _leaves(g: Dictionary, d: Dictionary, s: Dictionary) -> void:
	d.soul = {"site": s.id, "until": g.time + SOUL}
	d.task = {}
	var new: int = 0 if s.known else 1
	s.known = true
	for o: Dictionary in g.region.sites: if not o.known and Vector2(o.x, o.y).distance_to(Vector2(s.x, s.y)) < 30:
		o.known = true
		new += 1
	Sim.say(g, "Something small and bright left %s by the crown of the head, and was at %s before the tea was cold." % [Lives.short(d), s.name] + (" It found %d places on the way." % new if new > 1 else ""), "good", d.id)
	if s.sect:
		var it: Dictionary = g.sects[s.sect]
		var said := "They are not thinking about us at all."
		if g.raid_sect == s.sect and g.raid_kind != "beast": said = "They are sharpening for us. They mean to be here on day %d." % (int(g.next_raid / Data.DAY) + 1)
		elif it.rel <= -30: said = "Our name is said there often, and never kindly."
		elif it.rel >= 30: said = "They speak well of us when they think nobody is listening."
		Sim.say(g, "%s sat on a roof beam of the %s and listened: %d live there. %s" % [Lives.short(d), Sects.ALL[s.sect].name, Rivals.heads(g, s.sect), said], "info", d.id)

static func return_soul(g: Dictionary, d: Dictionary) -> void:
	if not d.has("soul"): return
	d.erase("soul")
	d.task = {}
	g.fx.append({"kind": "layer", "pos": d.pos, "who": d.id, "el": "water", "text": "归窍"})

## Whether one of ours sits unseen in that place, and helps.
static func help(g: Dictionary, site: int) -> int:
	return HELP if g.disciples.any(func(d: Dictionary) -> bool: return empty(g, d) and d.soul.site == site) else 0

## Blows on an empty body go deep, and blows on us while the mountain is awake do not.
static func taken(g: Dictionary, d: Dictionary) -> float:
	var v := 2.0 if empty(g, d) else 1.0
	return v * (0.6 if awake(g) and not _afar(g) else 1.0)

static func awake(g: Dictionary) -> bool: return g.has("beyond") and g.beyond.hill.get("until", 0) > g.time

static func senses(g: Dictionary) -> bool: return g.has("beyond") and g.beyond.sense > g.time

static func struck(g: Dictionary, d: Dictionary) -> void:
	if not d.has("soul"): return
	return_soul(g, d)
	d.qi *= 0.7
	Sim.say(g, "%s's soul came back to a body on the floor. A third of the Qi they had gathered is gone." % Lives.short(d), "bad", d.id)

# --- storms ---

static func face(stage: int) -> Array: return FACES.get(stage, [])

## How heavy the next strike is, before what softens it: [times, spread].
static func weight(g: Dictionary, t: Dictionary) -> Array:
	match int(t.get("stage", 6)):
		7: return [1.0 + 0.004 * Person.find(g, t.who).get("demon", 0.0), 0.15]
		9: return [1.0, 0.5]
		11: return [1.5 if t.wave % 3 == 2 else 0.85, 0.15]
	return [1.0, 0.15]

static func guard_cost(t: Dictionary) -> int: return 30 if t.get("stage", 6) == 8 else 20

static func temper_hurt(t: Dictionary) -> float: return 1.2 if t.get("stage", 6) == 10 else 1.6

static func ward(t: Dictionary) -> float: return t.ward * (0.75 if t.get("stage", 6) == 12 else 1.0)

## Somebody who has come further stands beside the altar.
static func beside(g: Dictionary, d: Dictionary) -> Array:
	var best := {}
	for o: Dictionary in g.disciples: if o.id != d.id and o.stage >= 8 and o.stage > d.stage and not o.downed and o.stage > best.get("stage", 0): best = o
	return [["%s stands beside them" % Lives.short(best), (best.stage - 7) * 4]] if best else []

## Another realm: what it opens.
static func opened(g: Dictionary, d: Dictionary) -> void:
	for k: String in LIST: if LIST[k].stage == d.stage:
		Sim.say(g, "%s can do something new: %s." % [Lives.short(d), LIST[k].name.to_lower()], "good", d.id)
	if d.stage >= 8 and not g.beyond.next: g.beyond.next = g.time + 4 * Data.DAY

# --- whoever sees it from far away ---

static func hourly(g: Dictionary) -> void:
	for d: Dictionary in g.disciples: if d.has("soul") and not empty(g, d): return_soul(g, d)
	if awake(g) and not _afar(g): for d: Dictionary in g.disciples: if not d.downed: d.hp = minf(Person.max_hp(d), d.hp + Person.max_hp(d) * 0.1)
	if not g.beyond.next and top(g) >= 8: g.beyond.next = g.time + 4 * Data.DAY
	if not g.beyond.next or g.time < g.beyond.next or _busy(g): return
	var d := _champion(g)
	if d.is_empty() or d.stage < 8: return
	_ours(g, func() -> void:
		g.beyond.next = g.time + Rng.i(g, 22, 34) * Data.DAY
		var all: Array = g.sects.keys().filter(func(id: String) -> bool: return not g.beyond.seen.has(id))
		if all.is_empty():
			g.beyond.seen = []
			all = g.sects.keys()
		var id: String = Rng.pick(g, all)
		g.beyond.seen.append(id)
		g.event = {"id": "beyond", "tale": "old", "sect": id, "who": d.id, "name": Rivals._name(g), "face": {"look": Rng.i(g, 0, 9999), "law": {"wood": "greenwood", "fire": "ember", "earth": "mountain", "metal": "blade", "water": "tide"}[Sects.ALL[id].el], "stage": 12, "mood": 60, "scars": [], "focus": "balanced"}})

static func _busy(g: Dictionary) -> bool:
	return g.event or g.trib or g.bout or g.enemies or g.raiding or g.raid_warned or g.lost or _afar(g) or Vigil.on(g)

static func _champion(g: Dictionary) -> Dictionary:
	return g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed and not empty(g, d)).reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if a and a.stage >= b.stage else b, {})

static func odds(g: Dictionary, d: Dictionary) -> int:
	return clampi(roundi(38 + (d.stage - 8) * 11 + Stats.edge(d, "will") * 2 + Elements.edge(Elements.own(d), Sects.ALL[g.event.sect].el) * 20 - 20 - 6 * g.hard), 10, 92)

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	var d := Person.any(g, e.who)
	if d.is_empty(): return {"title": "An empty cloud", "text": "Whoever stood there has gone.", "options": [["Continue", "", true]]}
	var n := Lives.short(d)
	var warm: bool = g.sects[e.sect].rel >= 0
	return {"title": "An old one stands over the gate", "text": "%s has not left the back caves of the %s for three hundred years. This morning they are sitting on a cloud above our gate, looking at %s.\n\n“So it is you,” they say. “Sit up straight.”" % [e.name, Sects.ALL[e.sect].name, n],
		"options": [["Meet their eyes", "%d%%: fame +15, and no ancestor of the %s comes near us for 30 days. Otherwise: %s is badly hurt, fame -6" % [odds(g, d), Sects.ALL[e.sect].name, n], true],
			["Ask them for a lesson", "%s: insight +40, and some Qi. Costs 25 spirit stones in tea" % n if warm else "They would rather not. We are not on good terms", warm and g.stock.spirit >= 25],
			["Bow, and say nothing", "Fame -4. They leave in a good mood: relations +10", true]]}

static func choose(g: Dictionary, i: int) -> void:
	var v := view(g)
	if i < 0 or i >= v.options.size() or not v.options[i][2]: return
	var e: Dictionary = g.event
	var chance := odds(g, Person.any(g, e.who)) if v.options.size() > 1 else 0
	g.event = {}
	if v.options.size() < 2: return
	g.beyond.met += 1
	var d := Person.any(g, e.who)
	_ours(g, func() -> void: _answer(g, e, d, i, chance))

static func _answer(g: Dictionary, e: Dictionary, d: Dictionary, i: int, chance: int) -> void:
	match i:
		0:
			if Rng.chance(g, chance / 100.0):
				g.fame += 15
				g.sects[e.sect].fear = g.time + 30 * Data.DAY
				d.insight = minf(100, d.insight + 15)
				Mind.remember(g, d, "awe", "The day an old one looked away first", 8)
				g.fx.append({"kind": "rise", "pos": d.pos, "who": d.id, "el": "metal", "big": true})
				Sim.say(g, "They looked at each other until noon. Then %s laughed, and the cloud went home. The whole province has heard of it." % e.name, "good", d.id)
			else:
				g.fame = maxi(0, g.fame - 6)
				d.hp = maxf(1, d.hp * 0.2)
				Person.feel(g, d, "An old one looked at me", -12, 5)
				Sim.say(g, "%s's knees gave way before noon. %s nodded, not unkindly, and left." % [Lives.short(d), e.name], "bad", d.id)
		1:
			g.stock.spirit -= 25
			d.insight = minf(100, d.insight + 40)
			Cultivation.gain(g, d, Cultivation.need(d) * 0.12)
			Sects.change(g, e.sect, 4, "Our tea was good enough for their ancestor")
			Sim.say(g, "%s talked until the stars came out, about everything %s was doing wrong." % [e.name, Lives.short(d)], "good", d.id)
		2:
			g.fame = maxi(0, g.fame - 4)
			Sects.change(g, e.sect, 10, "We know how to bow")
			Sim.say(g, "%s looked at the bowed heads for a while, and went home pleased." % e.name, "info")

## An old ancestor walks with them. Only against a house where somebody has come so far, and not from one that has been stared down.
static func arm(g: Dictionary) -> void:
	if not g.has("beyond"): return
	g.beyond.old = -1
	var high := top(g)
	var head := Battle.chief(g)
	if high < 8 or head.is_empty() or not head.human or War.on(g) or Realm.fighting(g) or g.raid_kind not in ["rival", "siege"] or not g.sects.has(g.raid_sect) or g.sects[g.raid_sect].get("fear", 0) > g.time: return
	_ours(g, func() -> void:
		if not Rng.chance(g, minf(0.75, 0.3 + 0.08 * (high - 8))): return
		head.ancestor = true
		head.hp *= 1.5 + 0.22 * (high - 8)
		head.max_hp = head.hp
		head.atk *= 1.2 + 0.1 * (high - 8)
		g.beyond.old = head.id
		Sim.say(g, "One of them is very old, and walks a hand above the grass. The %s has woken an ancestor for us." % Sects.ALL[g.raid_sect].name, "bad"))

static func fell(g: Dictionary, e: Dictionary, by: Dictionary) -> void:
	if not e.get("ancestor", false) or not g.has("beyond"): return
	g.beyond.old = -1
	g.beyond.beaten += 1
	g.fame += 12
	g.stock.spirit += 20
	for d: Dictionary in g.disciples: if not d.downed: d.insight = minf(100, d.insight + 8)
	Sim.say(g, "Three hundred years sat down in the grass%s. Fame +12, 20 spirit stones, and insight +8 for everyone who saw it." % (" before %s" % Lives.short(by) if by else ""), "good", by.get("id", -1))
