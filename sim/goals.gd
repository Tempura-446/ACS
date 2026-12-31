class_name Goals
## The guided path. Each goal unlocks the next system (see Data.ROOMS.unlock).

const LIST := [
	["A roof before nightfall", "Build a dormitory. Open Build, pick it, drag it where the score is good.", {"wood": 10}],
	["Rice for the mountain", "Build a rice terrace. Disciples plant and harvest by themselves.", {"stone": 10}],
	["Smoke from the kitchen", "Build a kitchen so rice becomes warm meals.", {"spirit": 3}],
	["A place to breathe", "Build a meditation hall. Turn on Qi sight to find the ley lines.", {"herbs": 6}],
	["The first thread of Qi", "Fill a disciple's Qi, then choose a law for them that matches their strongest root.", {"spirit": 4}],
	["The furnace is lit", "Build a herb garden and an alchemy room, then refine one pill. Set orders in Stores.", {"herbs": 8}],
	["Something in the mist", "Build a training yard or a ward tower. Beasts are coming.", {"stone": 15}],
	["Hold the mountain", "Beat back an attack. Disciples with a Guard focus fight best.", {"spirit": 6}],
	["Words of the ancients", "Build a scripture pavilion. Insight raises breakthrough odds.", {"spirit": 4}],
	["Lay the Foundation", "Bring a disciple through the Foundation breakthrough. Tap them to see their odds.", {"spirit": 8}],
	["An altar for the storm", "Build a thunder altar. A better feng shui score softens the lightning.", {"herbs": 12}],
	["Steel of our own", "Build a forge or an armour room and make something. Set orders in Stores.", {"ore": 8, "hide": 6}],
	["Paper on the board", "See three missions finished. Post them from Missions, or ask someone directly.", {"spirit": 8}],
	["Ground beyond the pass", "Visit a vein, vale, village or shrine, then raise our banner over it from World.", {"wood": 30, "stone": 30}],
	["A name on the spine", "Have a disciple write an art of their own. Prodigies and high realms can, once their insight passes 30.", {"spirit": 10}],
	["Five peaks, one stage", "Win a bout at the Contest of Five Peaks. Choose a champion in World.", {"spirit": 12}],
	["Nine strikes of heaven", "Fill a late Foundation disciple's Qi and survive the tribulation.", {"spirit": 10}],
	["Beyond the mist", "Open World and bring three parties home from journeys.", {"spirit": 8}],
	["A voice among the sects", "Swear an alliance with another sect. Gifts and visits warm them to you.", {"spirit": 12}],
	["No more tribute", "Settle things with the Iron Lotus: win their friendship, or break their strength to 25.", {"spirit": 20}],
	["Who comes after", "Name an heir. Tap your own portrait in Disciples, then the card about who comes after you.", {"spirit": 10}],
	["The gate swings both ways", "Meet someone again who once left the mountain. The restless go; let them, and wait.", {"rice": 30}],
	["Two lamps in the dark", "Found a daughter house on land we hold. Open that place in World.", {"wood": 40, "stone": 40}],
	["The sixth peak", "Win the whole contest, or hold four places beyond the valley.", {"spirit": 30}],
]

static func _has(g: Dictionary, type: String) -> bool:
	return g.rooms.any(func(r: Dictionary) -> bool: return r.type == type and r.done)

static func met(g: Dictionary) -> bool:
	match int(g.goal):
		0: return _has(g, "dorm")
		1: return _has(g, "field")
		2: return _has(g, "kitchen")
		3: return _has(g, "hall")
		4: return Person.folk(g).any(func(d: Dictionary) -> bool: return d.stage >= 1)
		5: return _has(g, "alchemy") and Person.folk(g).any(func(d: Dictionary) -> bool: return d.brewed > 0)
		6: return _has(g, "yard") or _has(g, "tower")
		7: return g.raids > 0
		8: return _has(g, "library")
		9: return Person.folk(g).any(func(d: Dictionary) -> bool: return d.stage >= 4)
		10: return _has(g, "altar")
		11: return g.crafted > 0
		12: return g.tasks_done >= 3
		13: return Region.held(g).size() > 0
		14: return g.written > 0
		15: return g.cup.won > 0
		16: return g.won
		17: return g.region.done >= 3
		18: return g.sects.values().any(func(s: Dictionary) -> bool: return s.ally)
		20: return g.me.heir >= 0 or g.line.size() > 0
		21: return g.returned > 0
		22: return g.housed
		23: return g.cup.titles > 0 or Region.held(g).size() >= 4
		19: return g.sects.iron.rel >= 25 or g.sects.iron.power <= 25 or g.sects.iron.get("gen", 0) > 0
	return false

# --- the next step ---

## What to do right now for the goal at hand: {"text": how it stands, "to": where to do it, or ""}. {} when the goal says it all.
## `to` is "build:<room>", "person:<id>", "work:<id>", "stores:<tab>", "board", "world", "people", "battle", "core:<id>" or "me".
## "wait" says that nothing has to be done there, only time has to pass.
static func next(g: Dictionary) -> Dictionary:
	var war := Campaign.word(g)
	if war: return {"text": war, "to": "page:campaign"}
	if g.goal >= LIST.size() or met(g) or War.on(g): return {}
	match int(g.goal):
		0: return _raise(g, "dorm")
		1: return _raise(g, "field")
		2: return _raise(g, "kitchen")
		3: return _raise(g, "hall")
		4:
			var d := _first(g)
			if d.is_empty(): return {}
			if not d.law and d.qi >= 40: return {"text": "%s is ready. Choose a law for them." % d.name, "to": "person:%d" % d.id}
			if Person.folk(g).all(func(x: Dictionary) -> bool: return x.prio.meditate == 0): return {"text": "Nobody is set to meditate. Give someone the Cultivate focus.", "to": "work:%d" % d.id}
			if Person.folk(g).all(func(x: Dictionary) -> bool: return x.prio.meditate < 2) and Person.folk(g).size() > 2: return {"text": "%s has gathered %d of %d Qi. The Cultivate focus in their Work tab would make it quicker." % [d.name, int(d.qi), int(Cultivation.need(d))], "to": "work:%d" % d.id}
			return {"text": "%s has gathered %d of %d Qi, and meditates when nothing else is urgent." % [d.name, int(d.qi), int(Cultivation.need(d))], "to": "person:%d" % d.id, "wait": true}
		5:
			for t: String in ["garden", "alchemy"]: if not _has(g, t): return _raise(g, t)
			var want: Array = g.orders.keys().filter(func(p: String) -> bool: return g.orders[p] > g.pills[p])
			if want.is_empty(): return {"text": "The furnace is cold. Order a pill.", "to": "stores:Pills"}
			var easy: Array = want.filter(func(p: String) -> bool: return Sim.can_afford(g, Data.PILLS[p].cost))
			if easy.is_empty(): return {"text": "A %s needs %s." % [Data.PILLS[want[0]].name, Sim.cost_text(Data.PILLS[want[0]].cost)], "to": "stores:Pills"}
			if Person.folk(g).all(func(x: Dictionary) -> bool: return x.prio.alchemy == 0): return {"text": "Nobody is set to refine pills.", "to": "people"}
			return {"text": "Everything is ready. Someone will light the furnace when they are free.", "to": "stores:Pills", "wait": true}
		6: return _raise(g, "yard" if g.rooms.any(func(r: Dictionary) -> bool: return r.type == "yard") else "tower")
		7:
			if g.raiding: return {"text": "They are here.", "to": ""}
			return {"text": "The next attack is about %d hours away. See who will fight." % maxi(1, int((g.next_raid - g.time) / Data.HOUR)), "to": "battle", "wait": true}
		8: return _raise(g, "library")
		9:
			var d := _first(g)
			if d.is_empty(): return {}
			if Cultivation.can_break(d): return {"text": "%s can try now. Their page shows the odds." % d.name, "to": "person:%d" % d.id}
			return _toward(g, d, 4)
		10: return _raise(g, "altar")
		11:
			if not _has(g, "forge") and not _has(g, "loom"): return _raise(g, "loom" if g.rooms.any(func(r: Dictionary) -> bool: return r.type == "loom") else "forge")
			return {"text": "Say what to keep on the racks, or work the forge yourself.", "to": "stores:Armoury"}
		12: return {"text": "%d of 3 missions finished." % g.tasks_done, "to": "board"}
		16:
			var d := _first(g)
			if d and Golden.near(d):
				var f := Golden.forecast(g, d)
				return {"text": "%s could form a core of the %s now. There is more to prepare." % [d.name, Golden.grade_text(f[0])] if Golden.number(f[0]) > 3 else "%s is as ready as anyone has ever been." % d.name, "to": "core:%d" % d.id}
			return _toward(g, d, 7) if d else {}
		17: return {"text": "%d of 3 parties have come home." % g.region.done, "to": "world"}
		13, 15, 18, 19, 22, 23: return {"text": "", "to": "world"}
		20: return {"text": "", "to": "me"}
	return {}

## How much of the way from one realm to the next somebody has behind them, 0 to 1.
static func climbed(d: Dictionary, top: int) -> float:
	var from := 0 if top <= 4 else 4
	if d.stage >= top: return 1.0
	if d.stage < from: return 0.0
	var all := 0.0
	var have := minf(d.qi, Cultivation.need(d))
	for i in range(from, top):
		all += Data.STAGES[i].need
		if i < d.stage: have += Data.STAGES[i].need
	return clampf(have / all, 0.0, 1.0)

## The long wait for the next realm: who is nearest, how far they are, and the one thing that would help most now.
static func _toward(g: Dictionary, d: Dictionary, top: int) -> Dictionary:
	var out := {"text": "%s is %d%% of the way there." % [d.name, int(climbed(d, top) * 100)], "to": "person:%d" % d.id, "wait": true, "who": d.id, "top": top}
	if d.prio.meditate < 3:
		out.text += " The Cultivate focus would make it quicker."
		out.to = "work:%d" % d.id
	elif top == 4 and _has(g, "alchemy") and g.pills.foundation < 1 and g.orders.get("foundation", 0) < 1:
		out.text += " Order a Foundation pill for the day they try."
		out.to = "stores:Pills"
	return out

## Whether a goal leaves time for something else.
static func waits(step: Dictionary) -> bool: return not step.get("to", "") or step.get("wait", false)

## Whoever stands highest.
static func _first(g: Dictionary) -> Dictionary:
	return Person.folk(g).reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if a.stage * 1000 + a.qi >= b.stage * 1000 + b.qi else b) if Person.folk(g) else {}

## How far a building is, and what holds it up.
static func _raise(g: Dictionary, type: String) -> Dictionary:
	var what: String = Data.ROOMS[type].name.to_lower()
	for r: Dictionary in g.rooms:
		if r.type != type or r.done: continue
		if Person.folk(g).all(func(d: Dictionary) -> bool: return d.prio.build == 0): return {"text": "Nobody is set to build.", "to": "people"}
		return {"text": "The %s is being built: %d%%." % [what, int(r.progress * 100)], "to": ""}
	var cost := Sim.room_cost(type, "timber")
	var short := {}
	for res: String in cost: if g.stock[res] < cost[res]: short[res] = cost[res] - g.stock[res]
	if short.is_empty(): return {"text": "We have all it takes. Place the %s." % what, "to": "build:" + type}
	for res: String in short:
		if g.targets.has(res) and g.targets[res] < cost[res]: return {"text": "The %s needs %d %s, and we stop gathering at %d. Raise that number." % [what, cost[res], Data.RES_NAME[res].to_lower(), g.targets[res]], "to": "stores:Goods"}
	return {"text": "For the %s we are short of %s. Disciples gather it by themselves." % [what, Sim.cost_text(short)], "to": ""}

## What the sect is working towards: [name, how, gift], or [] when there is nothing left to ask.
static func now(g: Dictionary) -> Array:
	return LIST[g.goal] if g.goal < LIST.size() else Endless.goal(g)

static func step(g: Dictionary) -> void:
	if g.goal >= LIST.size(): Endless.step(g)
	if g.goal >= LIST.size() or not met(g): return
	var gift: Dictionary = LIST[g.goal][2]
	for res: String in gift: g.stock[res] += gift[res]
	Sim.say(g, "Goal reached: %s.%s" % [LIST[g.goal][0], " Gift: %s." % Sim.cost_text(gift) if gift else ""], "good")
	g.goal += 1
	if g.goal == 3: Sim.say(g, "The mist on the pass has thinned. Open World to send parties out and deal with other sects.", "good")
	if g.goal == 4: Sim.say(g, "Halls are open. Offer posts and wages in Missions, and watch prices in Stores.", "good")
	if g.goal == 7: g.next_raid = mini(g.next_raid, g.time + 2 * Data.DAY)

static func unlocked(g: Dictionary, type: String) -> bool:
	return g.goal >= Data.ROOMS[type].unlock or Tenets.opens(g, type) or type in ["yard", "tower"] and Karma.toll(g) and g.goal >= 3
