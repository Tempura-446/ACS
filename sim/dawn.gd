class_name Dawn
## Sudden revelation (顿悟). In the middle of something ordinary the world opens for a moment. The master sees it happen
## and decides what to guard: a gift that stays for life, a leap in strength, or a leap in cultivation.

const APART := 28  ## days before the same person can have another

## What someone was doing when it happened. {n} is their name.
const SCENES := {
	"meditate": ["{n} has been sitting since last night. The incense in front of them stopped burning halfway, and the smoke is standing still.", "{n} breathed in an hour ago and has not breathed out. They look very well."],
	"study": ["{n} has been on the same line since noon. The ink on the page has begun to move, very slowly, like fish.", "{n} closed the scroll and went on reading."],
	"farm": ["{n} is standing in the terrace with a rice seedling in one hand. Every seedling in the field is leaning towards them.", "{n} put down the hoe and looked at the mud for a long time, and the mud looked back."],
	"cook": ["{n} is watching a pot. The pot has been boiling without a fire since morning.", "{n} cut a radish once. It fell into a hundred slices, and each of them is perfectly round."],
	"alchemy": ["The furnace is humming, and {n} is humming too, one note lower. Neither of them seems to have started it."],
	"forge": ["{n} struck the iron, and the sound has not stopped. The hammer is hanging in the air, and so, a little, is {n}."],
	"train": ["{n} was halfway through a stroke when a leaf touched the blade. That was two hours ago. The leaf is still there.", "{n} has been practising the same step all day, and has just taken it for the first time."],
	"watch": ["{n} was counting stars on the night watch, and got to the end."],
	"gather": ["{n} raised the axe and then did not see why. The tree is holding out a branch."],
	"build": ["{n} laid the last tile, and the whole roof sighed."],
	"visit": ["{n} went for a walk and found the place they were walking to in themselves. They are standing in the rain, quite dry."],
	"chat": ["In the middle of somebody else's joke, {n} suddenly understood it. All of it. They are laughing and crying, and there is a wind."],
	"mourn": ["{n} was burning paper for the dead. The ash went up, and did not come down, and is writing something."],
	"rest": ["{n} lay down to mend, and has stopped noticing which parts of the world are {n}."],
	"wander": ["{n} was going nowhere in particular, and has arrived."],
	"road": ["At {place}, {n} stopped to drink from a stream and saw their own face from before they were born."],
}
## Gifts that only a revelation gives. fit: what makes one likely.
const GIFTS := {
	"swordheart": "combat", "adamant": "body", "stillwater": "calm", "turning": "qi", "emberear": "alchemy", "makerhand": "craft", "skyfriend": "storm", "truevoice": "warm", "longbreath": "age", "farsight": "curious", "prodigy": "insight",
}

static func ready(g: Dictionary, d: Dictionary) -> bool:
	return d.stage >= 1 and d.law != "" and not d.downed and g.time - d.get("dawned", -99999) > APART * Data.DAY and Lives.age(g, d) >= 10

## How near someone is to it: a full mind, a curious one, a heavy loss, a narrow escape.
static func pull(g: Dictionary, d: Dictionary) -> float:
	var v: float = 0.3 + d.insight / 50.0 + (0.5 if d.traits.has("curious") else 0.0) + (0.5 if d.traits.has("prodigy") else 0.0) + (0.3 if d.traits.has("dreamer") else 0.0) + (0.4 if d.path == "heart" else 0.0)
	v += 0.05 * Stats.edge(d, "luck") + (1.2 if Zodiac.own_year(g, d) else 0.0)
	if d.mem.any(func(m: Dictionary) -> bool: return m.kind in ["loss", "danger"] and g.time - m.t < 8 * Data.DAY): v += 0.8
	return maxf(0.05, v)

static func hourly(g: Dictionary) -> void:
	if g.goal < 5 or g.time < g.next_dawn or Saga._busy(g) or g.raid_warned: return
	if not Rng.chance(g, 0.07): return
	var all: Array = g.disciples.filter(func(d: Dictionary) -> bool: return ready(g, d) and SCENES.has(d.task.get("kind", "")))
	if all.is_empty(): return
	var sum := 0.0
	for d: Dictionary in all: sum += pull(g, d)
	var roll := Rng.f(g) * sum
	for d: Dictionary in all:
		roll -= pull(g, d)
		if roll > 0: continue
		g.event = begin(g, d, Rng.pick(g, SCENES[d.task.kind]))
		return

## Sets out the three doors for one person.
static func begin(g: Dictionary, d: Dictionary, scene: String) -> Dictionary:
	g.next_dawn = g.time + int(Rng.between(g, 9, 16) * Data.DAY * (0.35 if Relics.on(g, "blankbook") else 1.0) * (0.5 if Fate.has(g, "rope") else 1.0))
	d.dawned = g.time
	return {"id": "dawn", "who": d.id, "scene": scene.format({"n": Lives.short(d)}), "gift": _gift(g, d), "boon": _boon(g, d)}

static func _gift(g: Dictionary, d: Dictionary) -> String:
	var best := ""
	var top := -1.0
	for k: String in GIFTS:
		if d.traits.has(k): continue
		var v := Rng.between(g, 0, 1.2)
		match GIFTS[k]:
			"combat": v += d.skills.combat * 0.07 + (0.4 if d.path == "sword" else 0.0)
			"body": v += (0.4 if d.path == "body" else 0.0) + (0.3 if d.traits.has("hardy") else 0.0) + d.scars.size() * 0.2
			"calm": v += d.demon * 0.015 + (0.3 if d.traits.has("serene") else 0.0)
			"qi": v += 0.2
			"alchemy", "craft": v += d.skills[GIFTS[k]] * 0.08 + (0.3 if d.path == "cauldron" else 0.0)
			"storm": v += 0.5 if d.stage >= 5 else -0.3
			"warm": v += Person.friends(d) * 0.15 + (0.3 if d.traits.has("warm") else 0.0)
			"age": v += 0.6 if Lives.age(g, d) > 45 else -0.2
			"curious": v += Mind.temper(d).curious * 0.6
			"insight": v += d.insight * 0.006
		if v > top:
			top = v
			best = k
	return best

static func _boon(g: Dictionary, d: Dictionary) -> String:
	if d.scars.size() or d.demon >= 45: return "cleanse"
	return Rng.pick(g, ["root", "skill", "insight", "six"])

static func _skill(d: Dictionary) -> String:
	return d.skills.keys().reduce(func(a: String, b: String) -> String: return a if d.skills[a] >= d.skills[b] else b)

static func boon_text(d: Dictionary, boon: String) -> Array:
	match boon:
		"cleanse": return ["Let them set everything down", "All scars heal, and no inner demon is left"]
		"root": return ["Let it run down into the roots", "%s root +25, every other root +8" % Data.EL_NAME[Data.LAWS[d.law].el]]
		"six": return ["Let it remake them", "All six attributes +2"]
		"skill": return ["Let it settle in the hands", "%s +5" % Stats.SKILLS[_skill(d)].name]
	return ["Let them see all of it", "Insight +45"]

static func can_leap(g: Dictionary, d: Dictionary) -> bool:
	return Cultivation.grows(g, d)

static func leap_text(d: Dictionary) -> String:
	if d.stage < 3: return "They rise at once to %s" % Data.STAGES[d.stage + 1].name
	if d.stage == 3: return "Foundation opens by itself, without a breakthrough and without risk"
	if d.stage < 6: return "They rise at once to %s" % Data.STAGES[d.stage + 1].name
	return "Their Qi fills to the brim, and every strike of the next tribulation hurts 35% less"

static func odds(d: Dictionary) -> int:
	return clampi(roundi(22 + d.insight * 0.35 + d.mood * 0.12 - d.demon * 0.3 + (12 if d.traits.has("serene") else 0) + (10 if d.path == "heart" else 0) + (8 if d.traits.has("prodigy") else 0)), 8, 75)

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	var d := Person.any(g, e.who)
	var t: Array = Data.TRAITS[e.gift]
	var n := Lives.short(d)
	var boon := boon_text(d, e.boon)
	return {"title": "Sudden revelation 顿悟", "text": "%s\n\nEveryone has gone quiet. It will be over in a moment. What do you guard?" % e.scene,
		"options": [["Let it carry them upwards", leap_text(d) if can_leap(g, d) else "There is nowhere higher for them to go yet", can_leap(g, d)],
			["Let it stay with them: %s" % t[0], "A gift for life. %s" % t[1], true], [boon[0], boon[1], true],
			["Tell nobody to breathe, and let %s go on" % n, "%d%%: %s, and more: %s. Otherwise it breaks: inner demon +25, and nothing is kept" % [odds(d), t[0], (leap_text(d) if can_leap(g, d) else boon[1])[0].to_lower() + (leap_text(d) if can_leap(g, d) else boon[1]).substr(1)], true]]}

static func choose(g: Dictionary, i: int) -> void:
	var v := view(g)
	if i < 0 or i >= v.options.size() or not v.options[i][2]: return
	var e: Dictionary = g.event
	g.event = {}
	settle(g, Person.any(g, e.who), e, i)

static func settle(g: Dictionary, d: Dictionary, e: Dictionary, i: int) -> void:
	if d.is_empty(): return
	var got := ""
	match i:
		0: got = _leap(g, d)
		1: got = _give(g, d, e.gift)
		2: got = _bless(d, e.boon)
		3:
			if not Rng.chance(g, odds(d) / 100.0):
				d.demon = minf(95, d.demon + 25)
				Person.feel(g, d, "It was right there", -14, 6)
				Mind.remember(g, d, "danger", "I had it in my hand, and it closed", -7)
				g.fx.append({"kind": "broke", "pos": d.pos, "who": d.id})
				Sim.say(g, "It broke. %s is sitting on the ground, asking everyone what they were just saying." % d.name, "bad", d.id)
				return
			got = _give(g, d, e.gift) + ", and " + (_leap(g, d) if can_leap(g, d) else _bless(d, e.boon))
			g.fame += 5
	d.dawns = d.get("dawns", 0) + 1
	g.dawns += 1
	d.marks += 1
	Person.feel(g, d, "The world opened", 18, 8)
	Mind.remember(g, d, "pride", "For one moment I understood all of it", 10)
	Lives.loyalty(g, d, 5, "The master kept the yard quiet for me")
	if g.disciples.has(d):
		g.fx.append({"kind": "dawn", "pos": d.pos, "who": d.id, "el": Data.LAWS[d.law].el})
		# Those who stood near enough caught the edge of it.
		for o: Dictionary in g.disciples: if o.id != d.id and o.pos.distance_to(d.pos) < 7: o.insight = minf(100, o.insight + 8)
	Arts.tally(g, d)
	Sim.say(g, "Sudden revelation 顿悟. %s: %s." % [d.name, got], "good", d.id)

static func _leap(g: Dictionary, d: Dictionary) -> String:
	if d.stage < 6:
		Cultivation._advance(g, d)
		return "risen to %s in one breath" % Cultivation.title(d)
	d.qi = Cultivation.need(d)
	d.clear_sky = true
	return "full to the brim, and the sky knows their name"

static func _give(_g: Dictionary, d: Dictionary, gift: String) -> String:
	d.traits.append(gift)
	return "%s, for life" % Data.TRAITS[gift][0].to_lower()

static func _bless(d: Dictionary, boon: String) -> String:
	match boon:
		"cleanse":
			d.scars = []
			d.demon = 0.0
			return "every scar gone, and nothing whispering"
		"root":
			for el: String in d.roots: d.roots[el] = mini(100, d.roots[el] + (25 if el == Data.LAWS[d.law].el else 8))
			return "deeper roots"
		"six":
			for k: String in d.six: d.six[k] += 2
			return "remade, from the bones out"
		"skill":
			var s := _skill(d)
			d.skills[s] = minf(20, d.skills[s] + 5)
			return "surer hands"
	d.insight = minf(100, d.insight + 45)
	return "they saw it whole"

## It can also happen on the road, with nobody there to guard anything. Then they take what comes.
static func road(g: Dictionary, d: Dictionary, s: Dictionary) -> bool:
	if g.goal < 5 or g.time < g.next_dawn or not ready(g, d) or s.kind not in ["shrine", "vale", "rift"] or not Rng.chance(g, 0.12 * pull(g, d)): return false
	var e := begin(g, d, SCENES.road[0].format({"place": s.name, "n": Lives.short(d)}))
	settle(g, d, e, 0 if can_leap(g, d) and Rng.chance(g, 0.4) else (1 if Rng.chance(g, 0.7) else 2))
	return true

# --- what the gifts do from day to day ---

static func daily(g: Dictionary) -> void:
	for d: Dictionary in g.disciples:
		if d.traits.has("truevoice"): for o: Dictionary in g.disciples: if o.id != d.id: Person.feel(g, o, "%s said the right thing" % Lives.short(d), 5, 1.2)

static func turns(g: Dictionary, d: Dictionary) -> void:
	if d.traits.has("turning"): Cultivation.gain(g, d, Cultivation.qi_rate(g, d, {}) * Data.HOUR * 0.3)
