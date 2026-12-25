class_name Sects
## The five neighbouring sects: what they think of us, how strong they are, and what they do about it.

const ALL := {
	"iron": {"name": "Iron Lotus", "el": "metal", "base": -25, "start": -12, "leader": "Gan Tieshan", "look": 1221, "fighter": "Iron Lotus blade", "goods": {"spirit": 4}, "desc": "Conquerors in grey gauntlets. They respect strength and little else."},
	"reed": {"name": "Reed Court", "el": "water", "base": 20, "start": 15, "leader": "Ye Lianqing", "look": 1144, "fighter": "Reed Court sword", "goods": {"herbs": 10}, "desc": "Healers and scribes on a lake. Slow to anger, slower to forget."},
	"cinder": {"name": "Cinder Hall", "el": "fire", "base": 5, "start": 5, "leader": "Rong Baiyan", "look": 1326, "fighter": "Cinder Hall adept", "goods": {"spirit": 3, "herbs": 4}, "desc": "Pill makers who will sell to anyone, at a price."},
	"moss": {"name": "Mossback Grotto", "el": "earth", "base": 10, "start": 0, "leader": "Grandfather Ku", "look": 1035, "fighter": "Mossback monk", "goods": {"stone": 22}, "desc": "Hermits who move once a year and mean it."},
	"kite": {"name": "Kite Pavilion", "el": "wood", "base": -5, "start": -4, "leader": "Fei Qiuyue", "look": 1067, "fighter": "Kite Pavilion duellist", "goods": {"wood": 24}, "desc": "Duellists and pranksters. Your best teapot is not safe."},
}

static func fresh(g: Dictionary) -> Dictionary:
	var out := {}
	for id: String in ALL: out[id] = {"rel": float(ALL[id].start), "power": Rng.between(g, 45, 75), "pact": false, "ally": false, "gift": -9999, "caravan": 0, "notes": []}
	return out

static func leader(id: String) -> Dictionary:
	return {"look": ALL[id].look, "law": {"wood": "greenwood", "fire": "ember", "earth": "mountain", "metal": "blade", "water": "tide"}[ALL[id].el], "stage": 5, "mood": 60, "scars": [], "focus": "balanced"}

static func stance(st: Dictionary) -> String:
	if st.ally: return "Sworn ally"
	if st.rel >= 25: return "Friendly"
	if st.rel > -15: return "Neutral"
	return "Cold" if st.rel > -40 else "Hostile"

## Every change is noted, so the player can always see why a sect feels as it does.
static func change(g: Dictionary, id: String, v: float, note: String) -> void:
	var st: Dictionary = g.sects[id]
	st.rel = clampf(st.rel + v, -100, 100)
	st.notes.push_front([note, roundi(v)])
	st.notes = st.notes.slice(0, 5)
	if st.ally and st.rel < 35:
		st.ally = false
		Sim.say(g, "The %s ends our alliance." % ALL[id].name, "bad")
	if st.pact and st.rel < 5:
		st.pact = false
		Sim.say(g, "The %s recalls its caravans." % ALL[id].name, "bad")

static func my_power(g: Dictionary) -> float:
	var v := 0.0
	for d: Dictionary in Person.everyone(g): v += Person.might(d)
	return v + g.rooms.filter(func(r: Dictionary) -> bool: return r.type == "tower" and r.done).size() * 12

static func most_hostile(g: Dictionary) -> String:
	var got := ""
	for id: String in g.sects:
		if g.sects[id].rel <= -30 and (got == "" or g.sects[id].rel < g.sects[got].rel): got = id
	return got

const GIFT := {"spirit": 5}

## "" when the player may do this now, otherwise what is missing.
static func problem(g: Dictionary, id: String, act: String) -> String:
	var st: Dictionary = g.sects[id]
	match act:
		"gift":
			if g.time - st.gift < 3 * Data.DAY: return "They have our last gift still"
			if not Sim.can_afford(g, GIFT): return "Need 5 spirit stones"
		"pact":
			if st.pact: return "Caravans already run"
			if st.rel < 25: return "Needs relations of 25"
		"ally":
			if st.ally: return "Already sworn"
			if st.rel < 60: return "Needs relations of 60"
	return ""

static func act(g: Dictionary, id: String, what: String) -> bool:
	if problem(g, id, what): return false
	var st: Dictionary = g.sects[id]
	match what:
		"gift":
			Sim.pay(g, GIFT)
			st.gift = g.time
			change(g, id, 12, "Our gift")
		"pact":
			st.pact = true
			st.caravan = g.time + 2 * Data.DAY
			Sim.say(g, "Caravans will now come from the %s." % ALL[id].name, "good")
		"ally":
			st.ally = true
			Sim.say(g, "We are sworn allies of the %s. They will send fighters when we are attacked." % ALL[id].name, "good")
			for o: String in g.sects:
				if o != id and g.sects[o].rel < 0: change(g, o, -8, "Our alliance with the %s" % ALL[id].name)
	return true

static func daily(g: Dictionary) -> void:
	for id: String in g.sects:
		var st: Dictionary = g.sects[id]
		st.rel = move_toward(st.rel, ALL[id].base, 0.4)
		st.power += Rng.between(g, 0.4, 1.8)
		if st.pact and g.time >= st.caravan:
			st.caravan = g.time + 4 * Data.DAY
			var goods: Dictionary = ALL[id].goods
			for res: String in goods: g.stock[res] += goods[res]
			Sim.say(g, "A caravan from the %s brings %s." % [ALL[id].name, Sim.cost_text(goods)], "good")
	# The others have quarrels of their own.
	if g.goal >= 3 and Rng.chance(g, 0.12):
		var a: String = Rng.pick(g, g.sects.keys())
		var b: String = Rng.pick(g, g.sects.keys().filter(func(x: String) -> bool: return x != a))
		var a_won: bool = g.sects[a].power * Rng.f(g) > g.sects[b].power * Rng.f(g)
		var win := a if a_won else b
		var low := b if a_won else a
		g.sects[win].power += 5
		g.sects[low].power = maxf(20, g.sects[low].power - 9)
		Sim.say(g, Rng.pick(g, ["The %s took a spirit mine from the %s.", "A duel at the ford: the %s humbled the %s.", "The %s burned a gatehouse of the %s."]) % [ALL[win].name, ALL[low].name], "info")
		for s: Array in [[win, -5, low], [low, 4, win]]:
			if g.sects[s[2]].ally: change(g, s[0], s[1] if s[0] == win else 0, "Our friendship with the %s" % ALL[s[2]].name)
