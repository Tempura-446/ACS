class_name Above
## The ones who ascended still look down now and then. How they left decides what they send.

static func daily(g: Dictionary) -> void:
	if g.sky.is_empty() or g.time < g.next_sky or Saga._busy(g) or g.raid_warned: return
	if not g.next_sky:
		g.next_sky = g.time + Rng.i(g, 6, 10) * Data.DAY
		return
	g.next_sky = g.time + Rng.i(g, 14, 24) * Data.DAY
	var s: Dictionary = Rng.pick(g, g.sky)
	var kind := Rng.chance(g, clampf(s.loyal / 100.0, 0.25, 0.85))
	var pool: Array = ["skyletter", "skyrain", "skyteacher"] if kind else ["skyhound", "skytax", "skyrival"]
	if s.get("person", {}) and Admission.free_beds(g) > 0 and g.time - s.get("at", 0) > 20 * Data.DAY and Rng.chance(g, 0.2):
		_fell(g, s)
		return
	Tales.begin(g, pool, {"above": s.name, "face": {"look": s.look, "law": s.law, "stage": 8, "mood": 60, "scars": [], "focus": "balanced"}})

## Not everyone who goes up stays up.
static func _fell(g: Dictionary, s: Dictionary) -> void:
	g.sky.erase(s)
	var d: Dictionary = s.person
	d.merge({"stage": 7, "qi": 0.0, "demon": 55.0, "loyal": 70.0, "task": {}, "job": {}, "gear": {}, "bag": [], "mission": -1, "partner": -1, "master": -1, "student": -1, "feud": -1, "heart": -1, "moodlets": [], "oath": {}, "bonds": {}, "wish": {}, "hp": 40.0, "mood": 40.0, "food": 40.0, "rest": 20.0, "downed": false, "hall": "", "heard": g.time, "roamed": g.time}, true)
	Tales.begin(g, ["skyfall"], {"above": s.name, "recruit": d})
