class_name Habit
## What experience teaches. After everything someone does they compare how they are with how they were, against what an
## ordinary hour does for them, and lean a little towards what went well. Hard lessons are kept apart: the cold that made
## them ill, the fight they were carried out of, the element that did it.

const FADE := 0.94  ## how much of a hard lesson is left after a day
const LEARN := 0.22

static func fresh(d: Dictionary) -> void:
	for k: Array in [["learnt", {}], ["scare", {}], ["usual", 0.0], ["before", {}]]: if not d.has(k[0]): d[k[0]] = k[1]

static func _look(d: Dictionary) -> Dictionary:
	var skills := 0.0
	for k: String in d.skills: skills += d.skills[k]
	return {"mood": Person.mood_target(d), "hp": d.hp / Person.max_hp(d), "qi": d.stage + d.qi / Cultivation.need(d), "insight": d.insight, "skills": skills, "ache": absf(Climate.strain(d))}

## What has just begun. Its worth is known when the next thing begins.
static func begin(g: Dictionary, d: Dictionary, kind: String) -> void:
	d.before = _look(d)
	d.before.kind = kind
	d.before.at = g.time

static func settle(g: Dictionary, d: Dictionary) -> void:
	if d.before.is_empty(): return
	var a: Dictionary = d.before
	d.before = {}
	if a.kind in ["eat", "sleep", "rest", "flee"] or g.time - a.at < 10: return
	var b := _look(d)
	var worth: float = clampf((b.mood - a.mood) / 14.0, -1, 1) + clampf((b.hp - a.hp) * 2.0, -1, 0.3) + clampf((b.qi - a.qi) * 5.0, 0, 0.6) + clampf((b.insight - a.insight) / 12.0, 0, 0.5) + clampf((b.skills - a.skills) * 0.5, 0, 0.5) - clampf((b.ache - a.ache) / 12.0, -0.4, 0.6)
	var old: float = d.learnt.get(a.kind, 0.0)
	d.learnt[a.kind] = clampf(old + LEARN * (clampf((worth - d.usual) * 1.4, -1, 1) - old), -1, 1)
	d.usual = lerpf(d.usual, worth, 0.08)

static func lesson(d: Dictionary, what: String, much: float) -> void:
	d.scare[what] = minf(2.0, d.scare.get(what, 0.0) + much)

static func daily(g: Dictionary) -> void:
	for d: Dictionary in Person.everyone(g):
		for k: String in d.scare.keys():
			d.scare[k] *= FADE
			if d.scare[k] < 0.08: d.scare.erase(k)

## [reason, factor] for doing something again, or [].
static func lean(d: Dictionary, kind: String) -> Array:
	var v: float = d.learnt.get(kind, 0.0)
	if v > 0.16: return ["it did me good before", 1.0 + v * 0.5]
	if v < -0.16: return ["it did me no good last time", 1.0 + v * 0.5]
	return []

## What they have made of it all, for their page: [text, tone].
static func told(d: Dictionary) -> Array:
	var out := []
	const LESSONS := {"cold": "Was ill with cold once. Stays in when it is bitter", "heat": "Was ill with heat once. Keeps out of the midday sun", "fight": "Was carried out of a fight. Steps back sooner now"}
	for k: String in LESSONS: if d.scare.get(k, 0.0) >= 0.15: out.append([LESSONS[k], "bad"])
	for el: String in Data.ELS: if d.scare.get("el_" + el, 0.0) >= 0.15: out.append(["Was struck down by %s. Leaves such enemies to others" % Data.EL_NAME[el].to_lower(), "bad"])
	var all: Array = d.learnt.keys().filter(func(k: String) -> bool: return absf(d.learnt[k]) > 0.16 and Brain.DOING.has(k))
	all.sort_custom(func(a: String, b: String) -> bool: return absf(d.learnt[a]) > absf(d.learnt[b]))
	for k: String in all.slice(0, 4): out.append([("Does better after this: %s" if d.learnt[k] > 0 else "Comes away worse after this: %s") % Brain.DOING[k].replace(" with %s", "").replace(" for %s", "").replace(" to %s", "").replace(" %s", "").to_lower(), "good" if d.learnt[k] > 0 else "info"])
	return out
