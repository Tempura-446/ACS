class_name Fairs
## The great gatherings of the cultivation world. Every sect with a name is asked to some of them.

const NOTICE := 4  ## days between the invitation and the opening
const HOST := {"rice": 20, "spirit": 8}
## side: 1 for the upright sects, -1 for the crooked ones, 0 for everybody. test: what the competition measures. acts: what there is to do.
const LIST := {
	"exchange": {"name": "Exchange of Five Peaks", "han": "交流会", "side": 0, "test": "might", "acts": ["compete", "listen", "drink", "scout"], "text": "Five sects, forty tents, one kitchen. Young cultivators compare arts by day and broken bones by night."},
	"white": {"name": "White Banner Assembly", "han": "正道会", "side": 1, "test": "might", "acts": ["swear", "listen", "compete", "drink"], "text": "The upright sects sit in rows and speak in turn. Anyone who smiles is suspected of something."},
	"truce": {"name": "Truce at Crossed Rivers", "han": "黑白会", "side": 0, "test": "might", "acts": ["peace", "compete", "drink", "lots"], "text": "Upright and crooked share one island for two days. Every sword is tied into its sheath with red string."},
	"night": {"name": "Night Market under the Hill", "han": "夜市", "side": -1, "test": "might", "acts": ["page", "lots", "drink", "compete"], "text": "No names, no lamps brighter than a candle. The crooked sects sell here what they would never admit to owning."},
	"pills": {"name": "Meeting of a Hundred Cauldrons", "han": "丹会", "side": 0, "test": "alchemy", "acts": ["compete", "listen", "sell", "scout"], "text": "A hundred furnaces on one hillside. The smoke can be seen for three days, and tasted for four."},
	"blades": {"name": "The Great Quenching", "han": "剑会", "side": 0, "test": "craft", "acts": ["compete", "listen", "lots", "scout"], "text": "Smiths stand beside their own blades and say nothing. The blades are swung at iron posts, and then the talking starts."},
	"robes": {"name": "Gathering of a Thousand Stitches", "han": "衣会", "side": 0, "test": "craft", "acts": ["compete", "listen", "lots", "drink"], "text": "Mail, robes and lacquered plate on forty wooden dolls. Archers test the entries. The dolls have seen worse years."},
}
const ACTS := {
	"compete": "Enter the competition", "listen": "Sit in on the talks", "drink": "Share a table with the others", "scout": "Watch the young ones",
	"swear": "Swear the banner oath", "peace": "Sit between two enemies", "page": "Buy a forbidden page", "lots": "Bid for a sealed lot", "sell": "Sell from our furnace",
}
const METRIC := {"might": "strength", "alchemy": "alchemy", "craft": "craft"}

static func open(g: Dictionary) -> bool:
	return g.goal >= 5

## Which sects come. The Kite Pavilion goes to every party.
static func comes(kind: String) -> Array:
	var side: int = LIST[kind].side
	return Sects.ALL.keys().filter(func(s: String) -> bool: return side == 0 or Sects.ALL[s].side in [side, 0])

## How the world sees us, from -100 crooked to 100 upright.
static func name_of(g: Dictionary) -> int:
	return clampi(roundi(g.virtue - Person.everyone(g).filter(func(d: Dictionary) -> bool: return d.path == "crooked").size() * 8), -100, 100)

static func name_text(g: Dictionary) -> String:
	var v := name_of(g)
	return "Upright" if v >= 25 else ("Well spoken of" if v >= 8 else ("Nobody is sure" if v > -8 else ("Whispered about" if v > -25 else "Crooked")))

static func problem(g: Dictionary, kind: String, host: String) -> String:
	if LIST[kind].side == 1 and name_of(g) < -20: return "The upright sects will not sit with us"
	if LIST[kind].side == -1 and name_of(g) > 20: return "They think we would tell"
	if host and g.sects[host].rel <= -45: return "The %s hates us too much to let us in" % Sects.ALL[host].name
	return ""

static func days_left(g: Dictionary) -> int:
	return maxi(0, ceili((g.fair.at - g.time) / float(Data.DAY)))

static func host_problem(g: Dictionary) -> String:
	if g.fair.kind == "": return "Nothing is planned"
	if g.fair.ours: return "It is ours already"
	if g.fame < 20: return "Needs 20 fame"
	if LIST[g.fair.kind].side and problem(g, g.fair.kind, ""): return problem(g, g.fair.kind, "")
	if not Sim.can_afford(g, HOST): return "Needs %s" % Sim.cost_text(HOST)
	return ""

static func host(g: Dictionary) -> bool:
	if host_problem(g): return false
	Sim.pay(g, HOST)
	g.fair.ours = true
	g.fair.party = []
	Sim.say(g, "The %s will be held on our mountain. Somebody sweep the steps." % LIST[g.fair.kind].name, "good")
	return true

static func daily(g: Dictionary) -> void:
	if not open(g): return
	var f: Dictionary = g.fair
	if not f.at: f.at = g.time + (NOTICE + 1) * Data.DAY
	if f.kind == "" and f.at - g.time <= NOTICE * Data.DAY:
		f.kind = Rng.pick(g, LIST.keys().filter(func(k: String) -> bool: return k != f.last))
		f.host = Rng.pick(g, comes(f.kind).filter(func(s: String) -> bool: return Sects.ALL[s].side == LIST[f.kind].side or LIST[f.kind].side == 0))
		f.party = []
		f.ours = false
		var no := problem(g, f.kind, f.host)
		Sim.say(g, "%s opens at the %s in %d days. %s" % [_the(f.kind), Sects.ALL[f.host].name, days_left(g), "Choose who goes, in World." if not no else no + "."], "good" if not no else "info")
	if f.kind == "" or g.time < f.at or g.event or g.trib or g.bout or g.enemies: return
	var party: Array = f.party.filter(func(id: int) -> bool: return not Person.find(g, id).is_empty() and Region.can_go(Person.find(g, id)) == "")
	if f.ours: _receive(g)
	elif party:
		var seat: Dictionary = g.region.sites.filter(func(s: Dictionary) -> bool: return s.sect == f.host)[0]
		if Region.send(g, party.slice(0, Region.PARTY), seat.id, "fair"): g.region.trips[-1].fair = f.kind
	f.last = f.kind
	f.kind = ""
	f.party = []
	f.ours = false
	f.at = g.time + Rng.i(g, 10, 14) * Data.DAY

static func _the(kind: String) -> String:
	var n: String = LIST[kind].name
	return n if n.begins_with("The ") else "The " + n

static func _receive(g: Dictionary) -> void:
	var kind: String = g.fair.kind
	for s: String in comes(kind):
		Sects.change(g, s, 6, "Guests at our gathering")
		Guests.arrive(g, Guests.stranger(g, s), "Guest", {})
	g.fame += 8
	Market.earn(g, "Gatherings", 8 + g.fame * 0.05)
	_begin(g, kind, "", -1, Rng.pick(g, Person.folk(g)).id)

static func hold(g: Dictionary, t: Dictionary, s: Dictionary) -> void:
	_begin(g, t.get("fair", "exchange"), s.sect, t.id, t.party[0].id)

static func _begin(g: Dictionary, kind: String, host_: String, trip: int, who: int) -> void:
	g.fairs += 1
	if LIST[kind].side: g.virtue = clampf(g.virtue + LIST[kind].side * 5, -100, 100)
	g.event = {"id": "fair", "kind": kind, "sect": host_, "trip": trip, "who": who, "left": 2, "did": [], "said": LIST[kind].text}

static func party(g: Dictionary) -> Array:
	return Region.trip(g, g.event.trip).get("party", []) if g.event.trip >= 0 else g.disciples

static func skill(d: Dictionary, test: String) -> float:
	return Person.might(d) if test == "might" else d.skills[test] * 2.0 + d.insight * 0.05 + Data.STAGES[d.stage].realm

static func best(g: Dictionary) -> Dictionary:
	var test: String = LIST[g.event.kind].test
	return party(g).reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if skill(a, test) >= skill(b, test) else b)

static func chance(g: Dictionary, what: String) -> int:
	var day: float = g.time / float(Data.DAY)
	match what:
		"compete":
			var test: String = LIST[g.event.kind].test
			var field: float = (15 + day * 0.28 if test == "might" else 9 + day * 0.09) * [0.8, 1.0, 1.15][g.hard]
			return clampi(roundi(50 + (skill(best(g), test) / field - 1) * 45), 8, 90)
		"scout": return clampi(35 + g.fame / 4, 35, 70)
		"peace": return clampi(40 + name_of(g) / 2 + int(best(g).insight * 0.2), 15, 85)
	return 100

static func price(g: Dictionary, what: String) -> int:
	return {"lots": 9, "page": 7}.get(what, 0) + int(minf(12, g.time / Data.DAY * 0.04)) if what in ["lots", "page"] else 0

static func able(g: Dictionary, what: String) -> bool:
	match what:
		"lots", "page": return g.stock.spirit >= price(g, what)
		"scout": return Admission.free_beds(g) > 0
		"peace": return not g.wars.is_empty()
		"sell": return g.pills.values().any(func(n: int) -> bool: return n > 0)
	return true

static func note(g: Dictionary, what: String) -> String:
	match what:
		"compete": return "%s, by %s, %d%%. The prize is %s" % [Lives.short(best(g)), METRIC[LIST[g.event.kind].test], chance(g, what), {"might": "a manual", "alchemy": "rare pills", "craft": "fine gear"}[LIST[g.event.kind].test]]
		"listen": return "Insight +10 for everyone who went, and perhaps an art for our shelves"
		"drink": return "Relations +5 with every sect here. You may meet someone"
		"scout": return "%d%%: someone comes home with us, often a prodigy" % chance(g, what) if able(g, what) else "There is no free bed at home"
		"swear": return "We are seen as more upright. Relations +10 with the upright, -6 with the crooked"
		"peace": return "%d%%: a war ends, and both sides owe us" % chance(g, what) if able(g, what) else "Nobody is at war"
		"page": return "%d spirit stones: a strong art, and a stronger inner demon for the one who copies it" % price(g, what)
		"lots": return "%d spirit stones: one sealed box, anything from a mortal tool to an immortal one" % price(g, what)
		"sell": return "Every spare pill, a third above the market price"
	return ""

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	var out := []
	if e.left > 0: for a: String in choices(g): out.append([ACTS[a], note(g, a), able(g, a)])
	out.append(["Start for home" if e.trip >= 0 else "See the guests to the gate", "%d more thing%s could be done here" % [e.left, "" if e.left == 1 else "s"] if e.left else "It is over for this year", true])
	return {"title": LIST[e.kind].name, "text": e.said, "options": out}

static func choices(g: Dictionary) -> Array:
	return LIST[g.event.kind].acts.filter(func(a: String) -> bool: return a not in g.event.did)

static func choose(g: Dictionary, i: int) -> void:
	var e: Dictionary = g.event
	var v := view(g)
	if i < 0 or i >= v.options.size() or not v.options[i][2]: return
	if i == v.options.size() - 1:
		g.event = {}
		return
	var what: String = choices(g)[i]
	e.left -= 1
	e.did.append(what)
	e.said = _do(g, what)
	Sim.say(g, "%s. %s" % [LIST[e.kind].name, e.said], "info", e.who)

static func _tier(g: Dictionary) -> int:
	return clampi(1 + int(g.time / Data.DAY / 45.0) + Rng.i(g, 0, 1), 1, 4)

static func _do(g: Dictionary, what: String) -> String:
	var e: Dictionary = g.event
	var here := party(g)
	var d := best(g)
	var n := Lives.short(d)
	var trip := Region.trip(g, e.trip)
	match what:
		"compete":
			if not Rng.chance(g, chance(g, what) / 100.0):
				d.insight = minf(100, d.insight + 5)
				Person.feel(g, d, "Beaten in front of five sects", -7, 3)
				return "%s went out in the third round, to a stranger half their size. They learned something. Insight +5." % n
			g.fame += 6
			Person.feel(g, d, "Won at the %s" % LIST[e.kind].name, 14, 5)
			Lives.loyalty(g, d, 6, "The master sent me, and I won")
			if e.sect: Sects.change(g, e.sect, 3, "A good showing at their gathering")
			match LIST[e.kind].test:
				"alchemy":
					g.pills.foundation += 1
					g.pills.renewal += 1
					g.pills.calm += 1
					return "%s's furnace burned the cleanest. The prize: a foundation pill, a bone renewal pill and a still heart pill." % n
				"craft":
					var slot := "weapon" if e.kind == "blades" else "armor"
					var it := Items.make(g, slot, Rng.pick(g, Data.GEAR[slot].keys()), mini(4, _tier(g) + 1))
					Tales._found(g, it, trip, d)
					return "The old masters passed %s's work from hand to hand and said nothing, which is the highest praise. The prize: %s." % [n, it.name]
			var id := Arts.invent(g, "heart" if Rng.chance(g, 0.4) else "form", Rng.pick(g, Data.ELS), mini(4, _tier(g) + 1), "")
			Arts.shelve(g, id)
			return "%s was still standing when the drum stopped. The prize: a copy of %s, for our shelves." % [n, g.arts[id].name]
		"listen":
			for o: Dictionary in here: o.insight = minf(100, o.insight + 10)
			if Rng.chance(g, 0.4):
				var id := Arts.invent(g, "heart" if Rng.chance(g, 0.5) else "form", Rng.pick(g, Data.ELS), Rng.i(g, 0, 2), "")
				Arts.shelve(g, id)
				return "Six hours of talk, and one hour that mattered. Someone wrote it down: %s, for our shelves." % g.arts[id].name
			return "An old woman spoke for one breath about water. Everyone who heard it is still thinking."
		"drink":
			for s: String in comes(e.kind): Sects.change(g, s, 5, "Good company at the %s" % LIST[e.kind].name)
			if Rng.chance(g, 0.6):
				var o := Master.meet(g, Rng.pick(g, comes(e.kind)))
				if o: return "Too much wine, no fights. You shared a lantern with %s of the %s, who asked twice when you would be back." % [o.name, Sects.ALL[o.sect].name]
			return "Too much wine, no fights, and one song that will have to be denied by everyone."
		"scout":
			if not Rng.chance(g, chance(g, what) / 100.0): return "Three were good. All three already had a teacher glaring at us."
			var r := Admission.applicant(g)
			if Rng.chance(g, 0.45) and not r.traits.has("prodigy"): r.traits.append("prodigy")
			if trip:
				trip.party.append(r)
				Sim.say(g, "%s joins the sect." % r.name, "good", r.id)
			else: Admission.join(g, r)
			return "%s was washing bowls behind the tents and correcting everyone's stance under their breath. They are coming with us." % r.name
		"swear":
			g.virtue = minf(100, g.virtue + 12)
			for s: String in g.sects:
				if Sects.ALL[s].side == 1: Sects.change(g, s, 10, "The banner oath")
				elif Sects.ALL[s].side == -1: Sects.change(g, s, -6, "The banner oath")
			return "One cup, one cut thumb, one long list of things we will never do. The upright sects saw it."
		"peace":
			var w: Dictionary = Rng.pick(g, g.wars)
			if not Rng.chance(g, chance(g, what) / 100.0):
				for s: String in [w.a, w.b]: Sects.change(g, s, -4, "Our poor peacemaking")
				return "By sunset the only thing the %s and the %s agreed on was that we should have stayed at home." % [Sects.ALL[w.a].name, Sects.ALL[w.b].name]
			g.wars.erase(w)
			Sects._tie(g, w.a, w.b, 40)
			g.fame += 6
			g.virtue = minf(100, g.virtue + 5)
			for s: String in [w.a, w.b]: Sects.change(g, s, 12, "We made peace for them")
			return "It took all night and one broken table. The war between the %s and the %s is over." % [Sects.ALL[w.a].name, Sects.ALL[w.b].name]
		"page":
			Market.spend(g, "Gatherings", price(g, what))
			g.virtue = maxf(-100, g.virtue - 6)
			d.demon = minf(95, d.demon + 25)
			var id := Arts.invent(g, "form", Data.LAWS[d.law].el if d.law else Rng.pick(g, Data.ELS), mini(4, _tier(g) + 1), "")
			Arts.shelve(g, id)
			return "%s copied it by candlelight and has not slept well since. On our shelves now: %s." % [n, g.arts[id].name]
		"lots":
			Market.spend(g, "Gatherings", price(g, what))
			var slot: String = Rng.pick(g, ["weapon", "armor", "charm"])
			var it := Items.make(g, slot, Rng.pick(g, Data.GEAR[slot].keys()), [0, 1, 1, 2, 2, 2, 3, 3, 4][Rng.i(g, 0, 8)])
			Tales._found(g, it, trip, d)
			return "The lid came off with a sound like a sigh. Inside: %s, a %s." % [it.name, Items.tier_text(it)]
		"sell":
			var got := 0.0
			for p: String in g.pills:
				var spare: int = maxi(0, g.pills[p] - Market.promised(g, p))
				got += spare * Market.pill_price(g, p) * 1.33
				g.pills[p] -= spare
			Market.earn(g, "Gatherings", got)
			return "Every jar went before noon: about %d spirit stones for the chest." % roundi(got)
	return ""
