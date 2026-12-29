class_name Foresight
## Looking ahead. Once an hour the sect takes stock of what is coming, and everybody who has eyes knows it: how long the
## food lasts, whether the woodpile will see the winter out, when they are attacked, who is best at what. Each person then
## weighs it with their own body, their own lessons and the weather outside.

const OUT := ["gather", "farm", "forage", "hunt", "train", "watch", "build", "visit", "wander", "spar", "pet", "linger", "drill"]
const HAND := {"farm": "farm", "cook": "cook", "build": "build", "gather": "gather", "forge": "craft"}

## What is coming, worked out once an hour: {"k": {kind or kind:resource: [reason, factor]}, "best": {kind: [id, skill]}, "wood"}
static func sense(g: Dictionary) -> Dictionary:
	var hour := int(g.time / Data.HOUR)
	if g.get("sense", {}).get("at", -1) == hour: return g.sense
	var k := {}
	var mouths: int = maxi(1, g.disciples.size())
	var days: float = (g.stock.meals + g.stock.rice * 0.55) / (mouths * 0.8)
	if days < 4 and g.goal >= 2:
		var much := 2.0 if days < 2 else 1.5
		for x: String in ["farm", "cook"]: k[x] = ["the food will not last", much]
	elif g.rooms.any(func(r: Dictionary) -> bool: return r.type == "field" and r.growth >= 1): k.farm = ["the rice is ripe", 1.3]
	var wood := winter_need(g)
	if g.stock.wood < wood: k["gather:wood"] = ["the woodpile will not see us through the winter", 1.7]
	if g.raid_warned:
		var hours: float = (g.next_raid - g.time) / float(Data.HOUR)
		k.forge = ["we will need it when they come", 1.4]
		if g.pills.heal < 2: k.alchemy = ["there will be wounds to mend", 1.5]
		if hours < 10: k.build = ["there is no time left to build", 0.7]
	if Halls.open(g) and Halls.payday_in(g) <= 2 and Halls.bill(g) > g.stock.spirit: k["gather:spirit"] = ["payday is close and the box is empty", 1.6]
	if g.stock.herbs < 6 and g.goal >= 5: k["gather:herbs"] = ["the herb jars are empty", 1.4]
	var best := {}
	for x: String in HAND:
		for d: Dictionary in g.disciples:
			if d.downed or d.prio.get(x, 0) <= 0 or d.task.get("kind", "") == "sleep": continue
			if not best.has(x) or d.skills[HAND[x]] > best[x][1]: best[x] = [d.id, d.skills[HAND[x]]]
	g.sense = {"at": hour, "k": k, "best": best, "wood": wood}
	return g.sense

## The timber the stoves still have to burn, once winter is near enough to think about.
static func winter_need(g: Dictionary) -> int:
	if g.goal < 4 or not g.standing.get("stoves", true): return 0
	var day := int(g.time / Data.DAY) % (Data.SEASON_DAYS * 5)
	var from := Data.SEASON_DAYS * 4
	if day < from - 6: return 0
	var left: int = Data.SEASON_DAYS if day < from else Data.SEASON_DAYS * 5 - day
	return ceili(Climate.winter_wood(g) * left / float(Data.SEASON_DAYS))

## How much of something is worth gathering: what the master asked for, or more when we can see the need coming.
static func target(g: Dictionary, res: String) -> int:
	var for_us := maxi(g.targets[res], sense(g).wood + 10) if res == "wood" and sense(g).wood else int(g.targets[res])
	return maxi(for_us, Draft.wants(g, res))

## Adds what this person can see coming to the reasons for or against something.
static func weigh(g: Dictionary, d: Dictionary, o: Dictionary, why: Array) -> void:
	var k: String = o.kind
	var s := sense(g)
	var need: Array = s.k.get(k + ":" + o.extra.get("res", ""), s.k.get(k, []))
	if need: why.append(need)
	if s.best.has(k) and s.best[k][0] != d.id and s.best[k][1] >= d.skills[HAND[k]] + 4: why.append(["someone else has better hands for it", 0.75])
	elif s.best.has(k) and s.best[k][0] == d.id and s.best[k][1] >= 6: why.append(["I have the best hands for it", 1.25])
	if k in OUT: _sky(g, d, o, why)
	else:
		var place: int = o.extra.get("room", -1)
		var ache := Climate.strain(d)
		if place >= 0 and absf(ache) > 3:
			var r := Brain.room(g, place)
			if r and absf(Climate.strain(d, Climate.air(g, r))) < 1: why.append(["it is warm in there" if ache < 0 else "it is cool in there", 1.4])
	if k == "meditate" and d.qi > Cultivation.need(d) * 0.85: why.append(["a little more, and I am through", 1.4])
	var lean := Habit.lean(d, k)
	if lean and not o.extra.has("for_job"): why.append(lean)
	Plans.weigh(g, d, o, why)

static func _sky(g: Dictionary, d: Dictionary, o: Dictionary, why: Array) -> void:
	if o.extra.get("room", -1) >= 0 and Brain.room(g, o.extra.room).get("type", "") not in Data.OPEN_AIR: return
	var out := Climate.outside(g)
	var ache := Climate.strain(d, out + (3 if o.kind != "watch" else 0))
	# Once bitten, they go in earlier.
	var wary: float = d.scare.get("cold" if ache < 0 else "heat", 0.0)
	if absf(ache) > 4 - wary * 3: why.append(["it is bitter out there" if ache < 0 else "the sun is at its worst", clampf(1.0 - absf(ache) * (0.04 + wary * 0.03), 0.35, 0.95)])
	elif Climate.mean(g) > 26 and Brain.hour(g) >= 5 and Brain.hour(g) < 10: why.append(["it is still cool this early", 1.25])

## Things worth doing only because of what someone can see coming, in the same shape as Brain's chores.
static func options(g: Dictionary, d: Dictionary) -> Array:
	var out := []
	var ache := Climate.strain(d)
	if absf(ache) > 4:
		var b := Climate.bears(d)
		var want: float = clampf((b.x + b.y) / 2.0, 12, 24)
		var best := {}
		for r: Dictionary in g.rooms:
			if not r.done or r.type in ["tower", "treasury", "depot", "altar", "cell", "stars"]: continue
			if best.is_empty() or absf(Climate.air(g, r) - want) < absf(Climate.air(g, best) - want): best = r
		if best and absf(Climate.strain(d, Climate.air(g, best))) < absf(ache) - 2:
			out.append({"kind": "thaw" if ache < 0 else "shade", "prio": 0.8 + absf(ache) * 0.12, "note": "I cannot feel my hands" if ache < 0 else "my head is swimming", "pos": Brain._spot(g, best), "left": 45, "extra": {}})
	for o: Dictionary in g.disciples:
		if o.id == d.id or o.get("ill", {}).is_empty() or o.downed or o.get("nursed", -9999) > g.time - Data.DAY / 2: continue
		var f := Mind.feeling(g, d, o)
		if f < 0 or Crowd.cared(g, o.id, "nurse"): continue
		out.append({"kind": "nurse", "prio": 0.9 + f * 0.02 + d.skills.heal * 0.04 + (1.0 if o.id == d.partner else 0.0), "note": "they are ill", "pos": Vector2i(o.pos.round()), "left": 34, "extra": {"with": o.id}})
	return out

static func nurse(g: Dictionary, d: Dictionary, t: Dictionary) -> void:
	t.left -= 1
	var o := Person.find(g, t.with)
	if o.is_empty() or o.ill.is_empty():
		t.left = 0
		return
	if t.left > 0: return
	if d.pos.distance_to(o.pos) > 4: return
	o.nursed = g.time
	o.ill.until -= int((8 + d.skills.heal) * Data.HOUR)
	Person.learn(d, "heal", 0.8)
	Person.change_bond(g, d, o, 8)
	Mind.remember(g, o, "kind", "%s brought me soup when I was ill" % Lives.short(d), 6, d.id)

## Somebody who sees trouble coming goes to bed or to table before it arrives. Returns the kind, or "".
static func ready_for(g: Dictionary, d: Dictionary) -> String:
	if not g.raid_warned or g.enemies or d.prio.guard <= 0: return ""
	var hours: float = (g.next_raid - g.time) / float(Data.HOUR)
	if hours > 12 or hours < 1: return ""
	if d.food < 60 and g.stock.rice + g.stock.meals >= 1: return "eat"
	return "sleep" if d.rest < 55 and hours > 4 else ""

const WORDS := {
	"the food will not last": ["Two more days of rice, if we eat like birds.", "Leave that. The bowls come first."],
	"the woodpile will not see us through the winter": ["That woodpile will not see the snow out.", "One more load. You will thank me in the dark."],
	"there will be wounds to mend": ["Somebody will need a pill before this is over.", "I would rather have it and not need it."],
	"payday is close and the box is empty": ["The pay box rattles. I will see to it.", "No stones, no payday."],
	"I cannot feel my hands": ["Move over. I cannot feel my hands.", "Five minutes by the fire. Then I will go back."],
	"my head is swimming": ["The sun has a hammer today.", "Shade. Any shade."],
	"they are ill": ["Soup first. Then you may argue.", "Stay down. I brought the good bowl."],
}

## What moved them most, said aloud now and then.
static func speak(g: Dictionary, d: Dictionary) -> void:
	for w: String in WORDS:
		if d.why.begins_with(w) and Rng.chance(g, 0.3):
			g.fx.append({"pos": d.pos, "kind": "say", "who": d.id, "text": Rng.pick(g, WORDS[w])})
			return
