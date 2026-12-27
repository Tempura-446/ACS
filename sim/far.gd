class_name Far
## The sects beyond the five neighbours: eight more, three of them overlords, that we only hear of as the world grows wider.
## Until we meet them they are a rumour. Afterwards they are sects like any other: they trade, quarrel, build and fall.

## goal: how far we must have come before they take notice of us. size: how much stronger than its neighbours it is.
const SECTS := {
	"crane": {"name": "Snow Crane Abbey", "han": "雪鹤观", "side": 1, "el": "water", "base": 12, "start": 8, "leader": "Bai Ruoshuang", "look": 1409, "fighter": "Snow Crane sister", "goods": {"herbs": 12}, "goal": 9, "size": 1.05, "desc": "Nuns and swordswomen above the snow line. Their silence is famous, and so is what ends it.",
		"word": "A crane has landed on our wall with a letter tied to its leg. The Snow Crane Abbey has heard of us."},
	"ink": {"name": "Inkstone Academy", "han": "砚山书院", "side": 1, "el": "wood", "base": 8, "start": 6, "leader": "Mo Huaizhi", "look": 1518, "fighter": "Inkstone scholar", "goods": {"wood": 20, "spirit": 2}, "goal": 11, "size": 1.0, "desc": "Scholars who write their sword forms down first, and win the argument afterwards.",
		"word": "The Inkstone Academy has sent us a questionnaire of ninety pages, and its regards."},
	"silk": {"name": "Red Thread Manor", "han": "红线山庄", "side": -1, "el": "wood", "base": -6, "start": -4, "leader": "Hong Suqin", "look": 1633, "fighter": "Red Thread weaver", "goods": {"hide": 10, "spirit": 2}, "goal": 13, "size": 1.05, "desc": "Every secret in nine provinces hangs on a red thread, and they hold the other end.",
		"word": "A red thread was tied to our gate in the night. The Red Thread Manor knows all our names."},
	"night": {"name": "Nightless Court", "han": "无夜宫", "side": -1, "el": "fire", "base": -18, "start": -10, "leader": "Yan Wuye", "look": 1777, "fighter": "Nightless lampbearer", "goods": {"spirit": 7}, "goal": 16, "size": 1.35, "desc": "Overlords of the north-east. Ten thousand lamps burn there, and each one was somebody's.",
		"word": "At midnight it was bright as noon for a breath. The Nightless Court has turned its eyes this way."},
	"scale": {"name": "Palace of the Level Scales", "han": "天衡宫", "side": 1, "el": "metal", "base": 6, "start": 4, "leader": "Heng Zhaoyi", "look": 1861, "fighter": "Level Scales warden", "goods": {"ore": 14, "spirit": 3}, "goal": 18, "size": 1.4, "desc": "Overlords of the coast, who weigh every deed in the world. Nobody has ever seen the weights.",
		"word": "An envoy of the Palace of the Level Scales stood at our gate, weighed a handful of our dust, wrote down a number and left."},
	"maw": {"name": "Hungry Mountain", "han": "饕山", "side": -1, "el": "earth", "base": -22, "start": -14, "leader": "Tao Wugou", "look": 1942, "fighter": "Hungry Mountain glutton", "goods": {"stone": 24, "hide": 6}, "goal": 20, "size": 1.35, "desc": "Overlords of the north-west. They eat their defeats, their victories, and the furniture.",
		"word": "The ground shook at dinner time. The Hungry Mountain has finished with its neighbours and is looking for a second course."},
}

static func unmet(g: Dictionary) -> Array:
	return SECTS.keys().filter(func(id: String) -> bool: return not g.sects.has(id))

## They step out of the mist. Their strength is measured against the world they walk into.
static func meet(g: Dictionary, id: String) -> void:
	if g.sects.has(id): return
	var all := 0.0
	for o: String in g.sects: all += g.sects[o].power
	g.sects[id] = {"rel": float(SECTS[id].start), "power": clampf(all / g.sects.size() * SECTS[id].size, 55, 260), "pact": false, "ally": false, "gift": -9999, "caravan": 0, "notes": [], "grudge": 0.0, "ties": {}, "wealth": 50.0 * SECTS[id].size}
	Sects.wake(g)
	Nine.seat(g, id)
	Sim.say(g, SECTS[id].word, "bad" if SECTS[id].side < 0 else "good")

static func daily(g: Dictionary) -> void:
	if not Nine.on(g) or not Region.open(g): return
	var n: Dictionary = g.region.nine
	if g.time < n.get("word", 0): return
	for id: String in SECTS:
		if g.sects.has(id) or g.goal < SECTS[id].goal or not Rng.chance(n, 0.12): continue
		meet(g, id)
		n.word = g.time + 6 * Data.DAY
		return
