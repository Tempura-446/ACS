class_name Plans
## What someone has set their heart on 志向: a goal of their own with a few steps, followed over days. A plan is chosen from
## how things stand for them, it leans on everything they decide until the step at hand is done, and it is given up when
## it goes nowhere. d.plan: {kind, with, skill, from, since, step, best, moved}

## steps: [what they mean to do, what counts towards it]. The numbers behind them are in part().
const KINDS := {
	"rise": {"name": "Take the next step on the Way", "steps": [["Gather Qi until it is full", ["meditate"]]]},
	"gate": {"name": "Walk through the gate of Foundation", "steps": [["Read until the scrolls make sense", ["study"]], ["See a Foundation pill made", ["alchemy", "farm", "forage"]], ["Gather Qi until it is full", ["meditate"]], ["Go to the gate with a quiet mind", ["chat", "visit", "mourn", "pet"]]]},
	"hand": {"name": "Become really good at one thing", "steps": [["Practise until the hands know it", []]]},
	"steel": {"name": "Never be carried off the field again", "steps": [["Train until the arms give out", ["train"]], ["Try it against a friend", ["spar"]]]},
	"friend": {"name": "Win a friend", "steps": [["Spend time with them", ["chat", "spar", "teach"]]]},
	"pupil": {"name": "See a younger one get further", "steps": [["Teach them, again and again", ["teach"]]]},
	"quiet": {"name": "Get rid of the voice", "steps": [["Talk, walk, and burn some incense", ["chat", "visit", "mourn", "pet"]]]},
	"home": {"name": "Send something home to the family", "steps": [["Put nine spirit stones aside", ["job", "read", "trade", "copy"]]]},
	"winter": {"name": "Be ready before the snow", "steps": [["Fill the woodpile", ["gather:wood"]], ["Put food by", ["farm", "cook"]]]},
}
const LONG := 9  ## days before a plan is given up whatever happens
const STUCK := 3  ## days without getting any further
const NEEDS := {"alchemy": "alchemy", "forge": "forge", "farm": "field", "cook": "kitchen", "study": "library", "train": "yard"}  ## where a craft is practised
const PRACTICE := {"alchemy": "alchemy", "forge": "craft", "farm": "farm", "cook": "cook", "gather": "gather", "study": "lore", "train": "combat"}

## How far the step at hand has come, from 0 to 1.
static func part(g: Dictionary, d: Dictionary, i := -1) -> float:
	var p: Dictionary = d.plan
	if i < 0: i = p.step
	var o := Person.any(g, p.with)
	match [p.kind, i]:
		["rise", 0]: return 1.0 if d.stage > p.from else d.qi / Cultivation.need(d)
		["gate", 0]: return d.insight / 45.0 if d.stage == 3 else 1.0
		["gate", 1]: return 1.0 if g.pills.foundation > 0 or d.stage != 3 else g.stock.herbs / 9.0 * 0.8
		["gate", 2]: return d.qi / Cultivation.need(d) if d.stage == 3 else 1.0
		["gate", 3]: return minf(d.mood / 60.0, d.hp / Person.max_hp(d) / 0.8) if d.stage == 3 else 1.0
		["hand", 0]: return (d.skills[p.skill] - p.from) / 0.8
		["steel", 0]: return (d.skills.combat - p.from) / 0.6
		["steel", 1]: return p.get("tried", 0) / 2.0
		["friend", 0]: return (d.bonds.get(p.with, 0.0) - p.from) / 14.0 if o else 0.0
		["pupil", 0]: return 0.0 if o.is_empty() else (1.0 if o.stage > p.from else o.qi / Cultivation.need(o))
		["quiet", 0]: return (100.0 - d.demon) / 80.0
		["home", 0]: return d.purse / 9.0
		["winter", 0]: return g.stock.wood / float(maxi(1, Climate.winter_wood(g)))
		["winter", 1]: return (g.stock.rice * 0.55 + g.stock.meals) / float(maxi(1, g.disciples.size() * 5))
	return 1.0

static func name_of(g: Dictionary, d: Dictionary) -> String:
	var p: Dictionary = d.plan
	if p.kind in ["friend", "pupil"]:
		var o := Person.any(g, p.with)
		if o: return ("Win %s as a friend" if p.kind == "friend" else "See %s get further") % Lives.short(o)
	if p.kind == "hand": return "Become really good at this: %s" % Stats.SKILLS[p.skill].name.to_lower() if Stats.SKILLS.has(p.skill) else KINDS.hand.name
	return KINDS[p.kind].name

## What could be worth setting out for just now: [kind, how much it calls, with, skill, from].
static func wants(g: Dictionary, d: Dictionary) -> Array:
	var out := []
	var t := Mind.temper(d)
	var ambition: String = "" if d.ambition_done else d.ambition
	if d.law and Cultivation.grows(g, d) and not Cultivation.is_full(d) and d.stage not in [3, 6] and d.qi > Cultivation.need(d) * 0.25: out.append(["rise", 1.0 + t.driven + (1.0 if ambition == "ascend" else 0.0) + d.qi / Cultivation.need(d), -1, "", d.stage])
	if d.stage == 3 and Goals.unlocked(g, "library"): out.append(["gate", 2.2 + t.driven, -1, "", 0])
	if d.scare.get("fight", 0.0) > 0.3 and d.prio.train + d.prio.guard > 0: out.append(["steel", 1.4 + t.brave * 1.6, -1, "", d.skills.combat])
	if d.demon > 35: out.append(["quiet", d.demon / 30.0, -1, "", 0])
	var best := ""
	for k: String in PRACTICE:
		if d.prio.get(k, 0) <= 0 or d.skills[PRACTICE[k]] > 17 or NEEDS.has(k) and not Halls.has_room(g, NEEDS[k]): continue
		if best == "" or d.skills[PRACTICE[k]] + 2 * d.flair[PRACTICE[k]] > d.skills[PRACTICE[best]] + 2 * d.flair[PRACTICE[best]]: best = k
	if best: out.append(["hand", 0.8 + t.driven + 0.3 * d.flair[PRACTICE[best]] + (1.0 if ambition in ["alchemist", "scholar"] and best in ["alchemy", "study"] else 0.0), -1, PRACTICE[best], d.skills[PRACTICE[best]]])
	var close := {}
	for o: Dictionary in g.disciples:
		if o.id == d.id: continue
		var f: float = d.bonds.get(o.id, 0.0)
		if f > 5 and f < 38 and (close.is_empty() or f > d.bonds.get(close.id, 0.0)): close = o
		if d.stage >= 2 and o.stage + 1 < d.stage and (o.master == d.id or f > 25) and Cultivation.grows(g, o): out.append(["pupil", 0.7 + t.social + (1.0 if o.master == d.id else 0.0), o.id, "", o.stage])
	if close: out.append(["friend", 0.6 + t.social * 1.5 + (1.0 if ambition == "friend" else 0.0), close.id, "", d.bonds.get(close.id, 0.0)])
	if Halls.open(g) and d.purse >= 2 and d.purse < 9: out.append(["home", 0.7 + t.driven * 0.5, -1, "", 0])
	if Foresight.winter_need(g) > g.stock.wood and d.prio.gather > 0: out.append(["winter", 1.6 + d.scare.get("cold", 0.0) * 2, -1, "", 0])
	return out

static func hourly(g: Dictionary, d: Dictionary) -> void:
	if d.downed or g.goal < 4: return
	if d.plan.is_empty():
		if g.time < d.get("plan_at", 0): return
		var all := wants(g, d).filter(func(w: Array) -> bool: return w[0] != d.get("gave_up", ""))
		if all.is_empty(): return
		var i := Rng.weighted(g, all.map(func(w: Array) -> float: return w[1] * w[1]))
		var w: Array = all[i]
		d.plan = {"kind": w[0], "with": w[2], "skill": w[3], "from": w[4], "since": g.time, "step": 0, "best": 0.0, "moved": g.time}
		return
	var p: Dictionary = d.plan
	if p.with >= 0 and Person.any(g, p.with).is_empty():
		_drop(g, d, "")
		return
	var x := part(g, d)
	while x >= 1:
		p.step += 1
		p.best = 0.0
		p.moved = g.time
		if p.step >= KINDS[p.kind].steps.size():
			_done(g, d)
			return
		x = part(g, d)
	if x > p.best + 0.03:
		p.best = x
		p.moved = g.time
	if g.time - p.moved > STUCK * Data.DAY or g.time - p.since > LONG * Data.DAY: _drop(g, d, p.kind)

static func _drop(g: Dictionary, d: Dictionary, kind: String) -> void:
	d.plan = {}
	d.gave_up = kind
	d.plan_at = g.time + Rng.i(g, 6, 20) * Data.HOUR

static func _done(g: Dictionary, d: Dictionary) -> void:
	var p: Dictionary = d.plan
	var what := name_of(g, d)
	_drop(g, d, "")
	d.plans_done += 1
	Person.feel(g, d, "Did what I set my heart on", 10, 2.5)
	Mind.remember(g, d, "pride", "I set my heart on something, and did it", 6)
	d.insight = minf(100, d.insight + 5)
	match p.kind:
		"steel": d.scare.erase("fight")
		"home":
			d.purse -= 7
			d.demon = maxf(0, d.demon - 6)
			Lives.loyalty(g, d, 3, "My family eats because of this mountain")
		"friend", "pupil":
			var o := Person.find(g, p.with)
			if o: Person.change_bond(g, d, o, 6)
	Rivalry.murmur(g, "aim", "%s set their heart on something, and did it: %s. Insight +5." % [d.name, what[0].to_lower() + what.substr(1)], "small", d.id)

## What counts towards the step at hand.
static func verbs(d: Dictionary) -> Array:
	var p: Dictionary = d.plan
	if p.kind == "hand": return PRACTICE.keys().filter(func(k: String) -> bool: return PRACTICE[k] == p.skill)
	return KINDS[p.kind].steps[p.step][1]

static func weigh(_g: Dictionary, d: Dictionary, o: Dictionary, why: Array) -> void:
	if d.get("plan", {}).is_empty(): return
	var v := verbs(d)
	if not (o.extra.has("for_job") and "job" in v or o.kind in v or o.kind + ":" + o.extra.get("res", "") in v): return
	if d.plan.with >= 0 and o.extra.get("with", -1) != d.plan.with: return
	why.append(["I have set my heart on it", 2.2])

## A bout with a friend, for those who are trying themselves.
static func tried(d: Dictionary) -> void:
	if d.get("plan", {}).get("kind", "") == "steel" and d.plan.step == 1: d.plan.tried = d.plan.get("tried", 0) + 1
