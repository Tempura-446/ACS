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
		4: return g.disciples.any(func(d: Dictionary) -> bool: return d.stage >= 1)
		5: return _has(g, "alchemy") and g.disciples.any(func(d: Dictionary) -> bool: return d.brewed > 0)
		6: return _has(g, "yard") or _has(g, "tower")
		7: return g.raids > 0
		8: return _has(g, "library")
		9: return g.disciples.any(func(d: Dictionary) -> bool: return d.stage >= 4)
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
	return g.goal >= Data.ROOMS[type].unlock
