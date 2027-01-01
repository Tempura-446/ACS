class_name Cultivation

const BASE := 0.2  ## Qi per step before bonuses

static func season(g: Dictionary) -> Array:
	return Data.SEASONS[int(g.time / (Data.DAY * Data.SEASON_DAYS)) % 5]

## Itemised percentage bonuses; `room` is {} when meditating outdoors.
static func qi_reasons(g: Dictionary, d: Dictionary, room: Dictionary) -> Array:
	var out := []
	var law: String = d.law
	if law:
		var el: String = Data.LAWS[law].el
		out.append(["%s root %d" % [Data.EL_NAME[el], d.roots[el]], int(d.roots[el] * 0.7)])
		if season(g)[1] == el:
			out.append(["%s favours %s" % [season(g)[0], Data.EL_NAME[el]], 15])
	out.append_array(_there(g, d, room))
	var deep: int = roundi(Lore.hearts(g, d).get("qi", 0.0))
	if deep: out.append(["%s, layer %d" % [g.arts[d.heart].name, Lore.layer(d, d.heart)] if d.heart >= 0 else "Heart method", deep])
	var worn: int = roundi(Person.sum(d, "qi")) - deep - (Data.PATHS[d.path].get("qi", 0) if d.path else 0)
	var marks: int = roundi(Laws.sums(d).get("qi", 0.0))
	var flesh: int = roundi(Flesh.sums(d).get("qi", 0.0))
	worn -= marks + flesh
	if marks: out.append(["Marks in the law", marks])
	if flesh: out.append(["Tempered marrow", flesh])
	if worn: out.append(["Gear and beast", int(worn)])
	if d.core and Data.CORES[d.core][2]: out.append(["%s core" % d.core, Data.CORES[d.core][2]])
	if Flags.flow(g, d.pos): out.append([Flags.PATTERNS.spring.name, Flags.flow(g, d.pos)])
	if d.get("shut", false): out.append(["Behind closed doors", Myself.DEEP])
	if d.get("severed", ""): out.append(["A bond cut in two", -6])
	if d.get("toxin", 0.0) >= 15: out.append(["Pill poison", -int(d.toxin * 0.5)])
	out.append_array(Court.qi(g, d))
	if Aegis.up(g) and Aegis.inside(g, d.pos): out.append(["Under the great formation", Aegis.QI * (2 if Charts.does(g, "spring") else 1)])
	if Faith.qi(g, d): out.append(["Incense from the villages", Faith.qi(g, d)])
	if g.risen: out.append(["Those who ascended", g.risen * 6])
	if Endless.mod(g, "qi", 0): out.append([Endless.AGES[g.age.id].name, int(Endless.mod(g, "qi", 0))])
	if Hardship.mod(g, "qi", 0): out.append([Hardship.LIST[g.want.id].name, int(Hardship.mod(g, "qi", 0))])
	if d.flesh.on: out.append(["Body before breath", Flesh.BREATH])
	if g.refine and g.refine.who == d.id and not g.refine.offer: out.append(["Feeding a treasure", -25])
	if Golden.hidden(d): out.append(["Behind a closed door", 10])
	if d.path == "crooked": out.append(["The Crooked Path", Data.PATHS.crooked.qi])
	if Souls.qi(d): out.append(["Has walked this road before", Souls.qi(d)])
	if Demonic.openly(d): out.append(["The demonic way", Demonic.qi(d)])
	var teacher := Person.any(g, d.master)
	if teacher and teacher.stage > d.stage: out.append(["%s's teaching" % Lives.short(teacher), 12])
	if room.is_empty() and Sim.weather(g) == "rain": out.append(["Sitting in the rain", -10])
	out.append_array(Climate.qi(g, d, room))
	out.append_array(_own_last(g, d))
	return out

## What the place itself gives or takes.
static func _there(g: Dictionary, d: Dictionary, room: Dictionary) -> Array:
	var out := []
	var law: String = d.law
	if room.is_empty():
		out.append(["Meditating outdoors", -40])
	else:
		var s: int = FengShui.sensed(g, room)
		if s: out.append(["Hall feng shui", s])
		if Works.QI[Works.grade(room)]: out.append(["%s hall" % Works.NAMES[Works.grade(room)], Works.QI[Works.grade(room)]])
		if Refit.qi(room): out.append([Refit.name_of(room), Refit.qi(room)])
		if Reckon.vault_qi(g, room): out.append(["The vault breathes close by", Reckon.vault_qi(g, room)])
		if law:
			var h := 30 if Refit.many(room) else FengShui.harmony(Essence.element(room), Data.LAWS[law].el)
			if h: out.append(["Hall element and law", h])
		for o: Dictionary in Crowd.inside(g, room.id):
			if o.id != d.id:
				var b: float = d.bonds.get(o.id, 0.0)
				if o.task.get("kind", "") == "meditate" and Person.sum(o, "share"): out.append(["%s's law" % Lives.short(o), roundi(Person.sum(o, "share"))])
				if b >= 40: out.append(["Beside a friend", 12])
				elif b <= -30: out.append(["Beside a rival", -12])
	return out

static func _own_last(g: Dictionary, d: Dictionary) -> Array:
	var out := []
	if Fate.sum(g, "qi"): out.append(["Our fate", int(Fate.sum(g, "qi"))])
	if Bygone.qi(g, d): out.append([Bygone.LIVES.lone.name, Bygone.qi(g, d)])
	if Heaven.qi(g): out.append(["The will of heaven", Heaven.qi(g)])
	out.append_array(Reckon.qi(d))
	if Story.sapped(g): out.append(["Pegs in the ley line", -15])
	if Relics.on(g, "waterclock"): out.append([Relics.MYTH.waterclock.name, 30])
	if roundi(d.skills.qisense * 0.8): out.append(["Qi Sense %d" % d.skills.qisense, roundi(d.skills.qisense * 0.8)])
	var match_ := Rivalry.other(g, d)
	if match_: out.append(["Keeping up with %s" % Lives.short(match_), 10])
	if d.traits.has("dreamer"): out.append(["Dreamer", 15])
	if d.traits.has("proud"): out.append(["Proud", 10])
	if d.traits.has("prodigy"): out.append(["Prodigy", 20])
	if d.mood >= 70: out.append(["High spirits", 10])
	elif d.mood < 30: out.append(["Low spirits", -20])
	var c: int = d.scars.count("meridian")
	if c: out.append(["Cracked meridian", -10 * c])
	return out

static func qi_rate(g: Dictionary, d: Dictionary, room: Dictionary) -> float:
	var s := 0.0
	for r: Array in qi_reasons(g, d, room):
		s += r[1]
	if Demonic.hidden(d): s += Demonic.qi(d)  # nobody can say where it comes from
	return BASE * maxf(0.2, 1.0 + s / 100.0)

## The same for several rooms: only what the place gives is asked again for each of them.
static func qi_rates(g: Dictionary, d: Dictionary, rooms: Array) -> Array:
	if rooms.is_empty(): return []
	var here := func(r: Dictionary) -> float:
		var s := 0.0
		for x: Array in _there(g, d, r) + Climate.qi(g, d, r): s += x[1]
		return s
	var first: float = here.call(rooms[0])
	var rest := -first
	for x: Array in qi_reasons(g, d, rooms[0]): rest += x[1]
	if Demonic.hidden(d): rest += Demonic.qi(d)
	var out := []
	for i in rooms.size(): out.append(BASE * maxf(0.2, 1.0 + (rest + (first if i == 0 else here.call(rooms[i]))) / 100.0))
	return out

## How far inside a stage: 0, 1 or 2 thirds of the Qi it takes, 3 when full.
static func step(d: Dictionary) -> int:
	return clampi(int(d.get("qi", 0.0) / Data.STAGES[d.stage].need * 3.0), 0, 3)

## The stage with the thirds counted in, for how strong a body is. Every layer is worth something.
static func level(d: Dictionary) -> float:
	return d.stage + (mini(2, step(d)) * 0.3 if d.stage else 0.0)

static func _place(d: Dictionary) -> Array:
	var realm: Array = Data.REALMS[Data.STAGES[d.stage].realm]
	var s := step(d)
	if d.stage == 0 or d.stage >= Endless.TOP: return [realm[0], realm[1]]
	if d.stage <= 3:
		if d.stage == 3 and s == 3: return [realm[0] + ", peak", realm[1] + "圆满"]
		var layer: int = d.stage * 3 - 2 + mini(2, s)
		return ["%s, layer %d" % [realm[0], layer], realm[1] + "一二三四五六七八九"[layer - 1] + "层"]
	var i: int = s if d.stage >= 7 else (3 if d.stage == 6 and s == 3 else d.stage - 4)
	return ["%s, %s" % [realm[0], Data.STEPS[i][0]], realm[1] + Data.STEPS[i][1]]

## "Qi Refining, layer 5", "Golden Core, late".
static func title(d: Dictionary) -> String:
	return _place(d)[0]

static func han(d: Dictionary) -> String:
	return _place(d)[1]

static func need(d: Dictionary) -> float:
	return Data.STAGES[d.stage].need

static func is_full(d: Dictionary) -> bool:
	return d.stage < Endless.TOP and d.qi >= need(d)

## Whether Qi still does anything for them.
static func grows(g: Dictionary, d: Dictionary) -> bool:
	return d.stage < (Endless.TOP if g.endless else 7)

static func gain(g: Dictionary, d: Dictionary, qi: float) -> void:
	if not grows(g, d):
		return
	if qi > 0: qi *= Karma.mod(g, "qi")
	var was := step(d)
	d.qi = minf(need(d), d.qi + qi)
	if d.stage and step(d) in [1, 2] and step(d) > was: g.fx.append({"kind": "layer", "pos": d.pos, "who": d.id, "el": Data.LAWS[d.law].el if d.law else "wood", "text": han(d)})
	if not is_full(d) or d.stage == 3 or d.stage >= 6 or (d.stage == 0 and not d.law):
		return
	_advance(g, d)

static func _advance(g: Dictionary, d: Dictionary) -> void:
	d.stage += 1
	d.qi = 0.0
	d.hp = Person.max_hp(d)
	g.fx.append({"kind": "rise", "pos": d.pos, "who": d.id, "el": Data.LAWS[d.law].el if d.law else "wood", "big": d.stage in [4, 7]})
	if d.stage in [4, 7, 8]: Might.stir(d, "break")
	Person.feel(g, d, "A step along the Way", 8, 3)
	if d.stage >= 4 or Myself.is_me(d): Sim.say(g, "%s reached %s." % [d.name, title(d)], "good", d.id)
	else: Rivalry.murmur(g, "layer", "%s reached %s." % [d.name, title(d)], "good" if d.stage == 1 else "small", d.id)
	Person.check_ambition(g, d)

static func choose_law(g: Dictionary, d: Dictionary, law: String) -> void:
	if d.law == law:
		return
	if not Laws.known(g, law): return
	if d.law:
		d.qi *= 0.5
		Laws.forget(d)
	d.law = law
	if d.heart >= 0 and not Arts.suits(d, g.arts[d.heart]): Lore.drop(g, d, "heart")
	Arts.tally(g, d)
	d.task = {}
	d.hp = minf(d.hp, Person.max_hp(d))
	gain(g, d, 0)

static func best_hall(g: Dictionary) -> int:
	var best := -1000
	for r: Dictionary in g.rooms:
		if r.type in Data.SEATS and r.done:
			best = maxi(best, FengShui.score(g, r).score)
	return best

## Itemised odds of the Foundation breakthrough, in percent points.
static func odds(g: Dictionary, d: Dictionary, use_pill: bool) -> Dictionary:
	var why := [["Base chance", 35]]
	if d.insight >= 1: why.append(["Insight %d" % d.insight, int(d.insight * 0.3)])
	if d.law:
		var el: String = Data.LAWS[d.law].el
		why.append(["%s root %d" % [Data.EL_NAME[el], d.roots[el]], int((d.roots[el] - 30) * 0.2)])
		if season(g)[1] == el: why.append(["%s favours the law" % season(g)[0], 6])
	var hall := best_hall(g)
	if hall > -1000: why.append(["Best meditation hall", clampi(int(hall * 0.25), -10, 15)])
	else: why.append(["No meditation hall", -10])
	if use_pill: why.append(["Foundation pill", roundi(20 * Furnace.FINER[Furnace.best(g, "foundation")])])
	why.append(["Mood %d" % d.mood, clampi(int((d.mood - 50) * 0.2), -10, 10)])
	if d.hp < Person.max_hp(d) * 0.8: why.append(["Wounded", -12])
	if d.traits.has("serene"): why.append(["Serene", 6])
	if d.traits.has("reckless"): why.append(["Reckless", -5])
	var demons: int = d.scars.count("demon")
	if demons: why.append(["Heart demon", -8 * demons])
	if d.demon >= 20: why.append(["Inner demon %d" % d.demon, -int(d.demon * 0.2)])
	if Person.sum(d, "break"): why.append(["Marks in the law", int(Person.sum(d, "break"))])
	if Flesh.place(d): why.append([Flesh.title(d), Flesh.place(d) * 3])
	if d.get("toxin", 0.0) >= 20: why.append(["Pill poison %d" % d.toxin, -int(d.toxin * 0.2)])
	if Souls.ward(g): why.append(["The ancestors stand behind them", Souls.ward(g)])
	if Fate.sum(g, "break"): why.append(["Our fate", int(Fate.sum(g, "break"))])
	if d.partner >= 0: why.append(["Someone keeps watch at the door", 3])
	why.append_array(Reckon.weighed(g, d))
	if Reckon.incense(g): why.append(["Soul calming incense", Reckon.incense(g)])
	why.append(["Will %d" % Stats.of(d, "will"), roundi(Stats.edge(d, "will") * 0.8)])
	why = why.filter(func(w: Array) -> bool: return w[1] != 0)
	var t := 0
	for w: Array in why: t += w[1]
	return {"chance": clampi(t, 5, 95), "why": why}

static func can_break(d: Dictionary) -> bool:
	return d.stage == 3 and is_full(d) and not d.downed

## `more` is what somebody did for them while they sat there (see Vigil).
static func attempt(g: Dictionary, d: Dictionary, use_pill: bool, more := 0) -> bool:
	if not can_break(d):
		return false
	use_pill = use_pill and g.pills.foundation > 0
	var c: int = clampi(odds(g, d, use_pill).chance + more, 5, 95)
	if use_pill:
		Furnace.swallow(g, d, "foundation")
	Ling.spend(g, "incense")
	d.task = {}
	if Rng.chance(g, c / 100.0):
		d.insight *= 0.5
		_advance(g, d)
		return true
	d.qi *= 0.6
	d.hp = clampf(d.hp * 0.4, 5.0, Person.max_hp(d))
	d.insight = minf(100, d.insight + 12)
	g.fx.append({"kind": "broke", "pos": d.pos, "who": d.id})
	Person.feel(g, d, "A failed breakthrough", -15, 5)
	Sim.say(g, "%s failed to break through and lost much of their Qi. The lesson gave 12 insight." % d.name, "bad", d.id)
	Person.scar(g, d, Rng.pick(g, ["meridian", "demon"]))
	return false
