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
	["Nine strikes of heaven", "Fill a late Foundation disciple's Qi and survive the tribulation.", {}],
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
		11: return g.won
	return false

static func step(g: Dictionary) -> void:
	if g.goal >= LIST.size() or not met(g): return
	var gift: Dictionary = LIST[g.goal][2]
	for res: String in gift: g.stock[res] += gift[res]
	Sim.say(g, "Goal reached: %s.%s" % [LIST[g.goal][0], " Gift: %s." % Sim.cost_text(gift) if gift else ""], "good")
	g.goal += 1
	if g.goal == 7: g.next_raid = mini(g.next_raid, g.time + 2 * Data.DAY)

static func unlocked(g: Dictionary, type: String) -> bool:
	return g.goal >= Data.ROOMS[type].unlock
