class_name Sects
## The five neighbouring sects: what they think of us, how strong they are, and what they do about it.

const ALL := {
	"iron": {"name": "Iron Lotus", "side": -1, "el": "metal", "base": -25, "start": -12, "leader": "Gan Tieshan", "look": 1221, "fighter": "Iron Lotus blade", "goods": {"spirit": 4}, "desc": "Conquerors in grey gauntlets. They respect strength and little else."},
	"reed": {"name": "Reed Court", "side": 1, "el": "water", "base": 20, "start": 15, "leader": "Ye Lianqing", "look": 1144, "fighter": "Reed Court sword", "goods": {"herbs": 10}, "desc": "Healers and scribes on a lake. Slow to anger, slower to forget."},
	"cinder": {"name": "Cinder Hall", "side": -1, "el": "fire", "base": 5, "start": 5, "leader": "Rong Baiyan", "look": 1326, "fighter": "Cinder Hall adept", "goods": {"spirit": 3, "herbs": 4}, "desc": "Pill makers who will sell to anyone, at a price."},
	"moss": {"name": "Mossback Grotto", "side": 1, "el": "earth", "base": 10, "start": 0, "leader": "Grandfather Ku", "look": 1035, "fighter": "Mossback monk", "goods": {"stone": 22}, "desc": "Hermits who move once a year and mean it."},
	"kite": {"name": "Kite Pavilion", "side": 0, "el": "wood", "base": -5, "start": -4, "leader": "Fei Qiuyue", "look": 1067, "fighter": "Kite Pavilion duellist", "goods": {"wood": 24}, "desc": "Duellists and pranksters. Your best teapot is not safe."},
}

static func fresh(g: Dictionary) -> Dictionary:
	var out := {}
	for id: String in ALL: out[id] = {"rel": float(ALL[id].start), "power": Rng.between(g, 45, 75), "pact": false, "ally": false, "gift": -9999, "caravan": 0, "notes": [], "grudge": 0.0, "ties": {}}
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
	# Injuries are remembered long after the smile returns.
	st.grudge = clampf(st.grudge - v * (0.6 if v < 0 else 0.25), 0, 100)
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
		if g.sects[id].rel <= -30 + g.sects[id].grudge * 0.15 and (got == "" or g.sects[id].rel < g.sects[got].rel): got = id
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

static func tie(g: Dictionary, a: String, b: String) -> float:
	return g.sects[a].ties.get(b, 0.0)

static func _tie(g: Dictionary, a: String, b: String, v: float) -> void:
	for p: Array in [[a, b], [b, a]]: g.sects[p[0]].ties[p[1]] = clampf(tie(g, p[0], p[1]) + v, -100, 100)

static func at_war(g: Dictionary, id: String) -> Dictionary:
	for w: Dictionary in g.wars: if id in [w.a, w.b]: return w
	return {}

static func other(w: Dictionary, id: String) -> String:
	return w.b if w.a == id else w.a

static func daily(g: Dictionary) -> void:
	for id: String in g.sects:
		var st: Dictionary = g.sects[id]
		st.rel = move_toward(st.rel, ALL[id].base - st.grudge * 0.5, 0.4)
		st.grudge = maxf(0, st.grudge - 0.35)
		# Blades cost money: a rich sect grows, a poor one stands still.
		st.power += Rng.between(g, 0.3, 1.3) * [0.8, 1.0, 1.25][g.hard] * (0.5 + st.wealth / 100.0) * clampf(1.75 - st.power / 200.0, 0.1, 1.0)
		if st.pact and g.time >= st.caravan:
			st.caravan = g.time + 4 * Data.DAY
			var goods: Dictionary = ALL[id].goods
			for res: String in goods: g.stock[res] += goods[res]
			Sim.say(g, "A caravan from the %s brings %s." % [ALL[id].name, Sim.cost_text(goods)], "good")
	if g.goal < 3: return
	_wars(g)
	if g.event: return
	# A hungry sect looks for people who are unhappy where they are.
	if g.goal >= 6 and Rng.chance(g, 0.12):
		var sad: Array = g.disciples.filter(func(d: Dictionary) -> bool: return d.loyal < 42 and d.stage >= 1 and d.job.is_empty())
		if sad: Tales.begin(g, ["poach"], {"who": Rng.pick(g, sad).id, "sect": Rng.pick(g, g.sects.keys().filter(func(s: String) -> bool: return not g.sects[s].ally))})

## The five have quarrels, wars and friendships of their own.
static func _wars(g: Dictionary) -> void:
	for w: Dictionary in g.wars.duplicate():
		var a_won: bool = g.sects[w.a].power * Rng.f(g) > g.sects[w.b].power * Rng.f(g)
		var low: String = w.b if a_won else w.a
		var top := other(w, low)
		g.sects[low].power = maxf(20, g.sects[low].power - Rng.between(g, 2, 6))
		g.sects[top].power += 1
		if g.time < w.until: continue
		g.wars.erase(w)
		_tie(g, w.a, w.b, 25)
		var lands := Region.held(g, low)
		if lands: lands[0].owner = top
		Sim.say(g, "The war is over: the %s has humbled the %s%s." % [ALL[top].name, ALL[low].name, " and taken %s" % lands[0].name if lands else ""], "info")
	if not Rng.chance(g, 0.3): return
	var a: String = Rng.pick(g, g.sects.keys())
	var b: String = Rng.pick(g, g.sects.keys().filter(func(x: String) -> bool: return x != a))
	var v := Rng.between(g, -42, 24)
	_tie(g, a, b, v)
	if v < 0: Sim.say(g, Rng.pick(g, ["The %s and the %s have quarrelled over a spirit mine.", "A duel at the ford: the %s and the %s will not say who began it.", "Someone from the %s burned a gatehouse of the %s."]) % [ALL[a].name, ALL[b].name], "info")
	else: Sim.say(g, Rng.pick(g, ["The %s and the %s traded brides, bells and compliments.", "The %s sent healers to the %s."]) % [ALL[a].name, ALL[b].name], "info")
	if tie(g, a, b) > -45 or at_war(g, a) or at_war(g, b): return
	g.wars.append({"a": a, "b": b, "until": g.time + 8 * Data.DAY})
	Sim.say(g, "War: the %s has marched on the %s." % [ALL[a].name, ALL[b].name], "bad")
	if g.event.is_empty() and g.goal >= 5:
		var ask := a if g.sects[a].rel >= g.sects[b].rel else b
		Tales.begin(g, ["callarms"], {"sect": ask, "foe": b if ask == a else a})
