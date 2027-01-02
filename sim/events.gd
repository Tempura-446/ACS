class_name Events
## Story events. Every choice states its effect before it is taken.

const EARLY := 20  ## days in which something small happens more often, until the sect makes its own news
const IDS := ["wanderer", "merchant", "herbs", "quarrel", "rain", "tribute", "manuscript", "refugees", "comet"]

static func _who(g: Dictionary, e: Dictionary, k := "who") -> Dictionary:
	return Person.find(g, e.get(k, -1))

const SLEEP := ["dorm", "long"]  ## where people sleep

## The beds we have. A house that is only being carried elsewhere keeps its beds: nobody is turned away for the sake of half a day.
static func beds(g: Dictionary) -> int:
	var up: Array = g.rooms.map(func(r: Dictionary) -> Dictionary: return r if not r.has("moved") else r.merged({"done": true}, true))
	return Bygone.beds(g, SLEEP.reduce(func(v: int, t: String) -> int: return v + Works.room(up, t, Data.ROOMS[t].cap, Works.bunk(t)), 0) + Peak.here(g).size())

## The first weeks, when everything is new.
static func young(g: Dictionary) -> bool: return g.time < 20 * Data.DAY

## In the first weeks one question does not come on the heels of another: eight hours pass in between.
static func breath(g: Dictionary) -> bool: return young(g) and g.time - g.get("heard", -9999) < 8 * Data.HOUR

static func step(g: Dictionary) -> void:
	if breath(g): return
	if g.event or g.trib or g.bout or g.enemies or g.time < g.next_event or g.disciples.is_empty(): return
	if g.guests.any(func(u: Dictionary) -> bool: return u.stage == "in"): return
	var young: bool = g.time < EARLY * Data.DAY
	g.next_event = g.time + int((Rng.between(g, 0.7, 1.4) if young else Rng.between(g, 1.8, 3.4)) * Heaven.news(g) * Tenets.news(g) * Data.DAY)
	for x: Dictionary in g.later:
		if x.at > g.time or Tales.LIST[x.id].at == "due": continue
		g.later.erase(x)
		var here: bool = g.disciples.any(func(d: Dictionary) -> bool: return d.id == x.who)
		return Tales.begin(g, [x.id], {"who": x.who} if here else {})
	var small := Tales.pool(g, "early") if young else []
	if small and Rng.chance(g, 0.55): return Tales.begin(g, small, {})
	var tales := Tales.pool(g, "home")
	var needs_people: bool = Person.everyone(g).size() < 4 and _can(g, "wanderer")
	if tales and not needs_people and Rng.chance(g, 0.62):
		Tales.begin(g, tales, {})
		return
	var pool := IDS.filter(func(id: String) -> bool: return id != g.last_event and _can(g, id))
	# An empty bed attracts people more often: a sect needs disciples.
	if _can(g, "wanderer") and g.last_event != "wanderer" and Person.folk(g).size() < 5: pool += ["wanderer", "wanderer"]
	var id: String = Rng.pick(g, pool)
	if Person.folk(g).size() < 4 and _can(g, "wanderer") and Rng.chance(g, 0.6): id = "wanderer"
	g.last_event = id
	var e := {"id": id, "who": Person.someone(g).id}
	if id == "wanderer":
		e.recruit = Renown.stranger(g)
	if id == "quarrel":
		var others: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return d.id != e.who)
		e.other = Rng.pick(g, others).id
	g.event = e

static func _can(g: Dictionary, id: String) -> bool:
	match id:
		"wanderer": return Person.everyone(g).size() < beds(g)
		"quarrel": return Person.folk(g).size() > 1
		"tribute": return g.time > 14 * Data.DAY and g.sects.iron.rel < 25 and not g.sects.iron.get("gen", 0)
		"merchant": return g.goal >= 3
		"manuscript", "comet": return g.goal >= 4
	return true

## {title, text, options: [[label, effect, enabled]]}
static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	if Tales.LIST.has(e.id): return Tales.view(g)
	if e.id == "fair": return Fairs.view(g)
	if e.id == "found": return Master.view(g)
	if e.id == "dare": return Myself.view(g)
	if e.id == "saga": return Saga.view(g)
	if e.id == "seat": return Heir.view(g)
	if e.id == "relic": return Relics.view(g)
	if e.id == "seek": return Hunt.view(g)
	if e.id == "bygone": return Bygone.view(g)
	if e.id == "dawn": return Dawn.view(g)
	if e.id == "oath": return Tenets.view(g)
	if e.id == "concord": return Concord.view(g)
	if e.id == "lore": return Lore.view(g)
	if e.id == "four": return Four.view(g)
	if e.id == "line": return Lineage.view(g)
	if e.id == "clan": return Clan.view(g)
	if e.id == "mart": return Mart.view(g)
	if e.id == "trade": return Trade.view(g)
	if e.id == "ware": return Wares.view(g)
	if e.id == "bank": return Bank.view(g)
	if e.id == "dao": return Reckon.view(g)
	if e.id == "first": return First.view(g)
	if e.id == "crisis": return Crisis.view(g)
	if e.id == "hearth": return Hearth.view(g)
	if e.id == "cast": return Cast.view(g)
	if e.id == "might": return Might.view(g)
	if e.id == "beyond": return Beyond.view(g)
	if e.id == "peer": return Peers.view(g)
	if e.id == "jade": return Zodiac.view(g)
	if e.id == "war": return War.view(g)
	if e.id == "host": return Campaign.view(g)
	if e.id == "realm": return Realm.view(g)
	if e.id == "work": return Furnace.view(g)
	if e.id == "beast": return Beasts.view(g)
	if e.id == "dark": return Demonic.view(g)
	if e.id == "soul": return Souls.view(g)
	if e.id == "year": return Year.view(g)
	if e.id == "roam": return Roam.view(g)
	if e.id == "town": return Town.view(g)
	if e.id == "upper": return Upper.view(g)
	if e.id == "outer": return Outer.view(g)
	if e.id == "story": return Story.view(g)
	var d := _who(g, e)
	var n: String = d.get("name", "A disciple")
	var s: Dictionary = g.stock
	match e.id:
		"wanderer":
			var r: Dictionary = e.recruit
			var best: String = Data.ELS.reduce(func(a: String, b: String) -> String: return a if r.roots[a] >= r.roots[b] else b)
			return {"title": "A stranger at the gate", "text": "%s has walked nine days to find a teacher. %s and %s, with a %s root of %d." % [r.name, Data.TRAITS[r.traits[0]][0], Data.TRAITS[Person.other_side(r)][0].to_lower(), Data.EL_NAME[best].to_lower(), r.roots[best]],
				"options": [["Take them in", "Gain a disciple", true], ["Send them on with rice", "Lose 3 rice, everyone's mood +4", s.rice >= 3], ["Turn them away", "Nothing changes", true]]}
		"merchant": return {"title": "The jade peddler", "text": "A peddler with one ear and three donkeys unrolls a cloth of goods. The donkeys have opinions about the price.",
			"options": [["Buy spirit stones", "Give 25 timber, gain 6 spirit stones", s.wood >= 25], ["Sell spirit stones", "Give 4 spirit stones, gain 14 herbs", s.spirit >= 4], ["Wave them on", "Nothing changes", true]]}
		"herbs": return {"title": "Lights on the north face", "text": "%s saw blue flowers glowing on the cliff at dusk. The climb is bad and the wind is worse." % n,
			"options": [["Let them climb", "65%: gain 12 herbs. 35%: they fall and lose half their health", true], ["Forbid it", "%s's mood -5" % n, true]]}
		"quarrel":
			var o := _who(g, e, "other")
			return {"title": "Raised voices", "text": "%s and %s are arguing over whose turn it was to sweep the steps. It is not about the steps." % [n, o.get("name", "another")],
				"options": [["Hear them both out", "Their bond +20", true], ["Side with %s" % n, "%s's mood +10, their bond -20" % n, true], ["Both sweep the steps", "Both moods -6, gain 6 stone", true]]}
		"rain": return {"title": "Spirit rain", "text": "Warm rain falls from a clear sky, and every leaf hums.",
			"options": [["Sit in the rain", "Every disciple gains 25 Qi", true], ["Put out every bucket", "Rice terraces and herb gardens ripen at once", true]]}
		"tribute": return {"title": "A visitor from the Iron Lotus", "text": "An envoy in grey gauntlets admires your roofs, your stores and your lack of walls. A gift would keep the peace.",
			"options": [["Pay", "Lose 5 spirit stones, Iron Lotus relations +10", s.spirit >= 5], ["Refuse politely", "Iron Lotus relations -12", true], ["Refuse at sword point", "Iron Lotus relations -25, everyone's mood +8", true]]}
		"manuscript": return {"title": "Behind the loose brick", "text": "%s found a water-stained manuscript. Half of it is about soup. The other half is not." % n,
			"options": [["Let %s study it" % n, "Insight +20", true], ["Read it aloud to everyone", "Everyone's insight +7", true]]}
		"refugees": return {"title": "Smoke in the lowlands", "text": "Families fleeing a fire ask for food before the next pass.",
			"options": [["Share what we have", "Lose 8 rice, everyone's mood +10", s.rice >= 8], ["We cannot spare it", "Everyone's mood -6", true]]}
		"comet": return {"title": "A comet over the peak", "text": "%s has not slept. They say the comet drew a character in the sky and they can almost read it." % n,
			"options": [["Let them chase it", "50%: insight +30. 50%: a heart demon takes root", true], ["Order them to bed", "Fully rested, mood -4", true]]}
	return {"title": "", "text": "", "options": [["Continue", "", true]]}

static func choose(g: Dictionary, i: int) -> void:
	if g.event.is_empty(): return
	g.heard = g.time
	if Tales.LIST.has(g.event.id):
		Tales.choose(g, i)
		return
	if g.event.id == "roam": return Roam.choose(g, i)
	if g.event.id == "town": return Town.choose(g, i)
	if g.event.id == "upper": return Upper.choose(g, i)
	if g.event.id == "outer": return Outer.choose(g, i)
	if g.event.id == "story": return Story.choose(g, i)
	if g.event.id == "fair":
		Fairs.choose(g, i)
		return
	if g.event.id == "dare": return Myself.answer(g, i)
	if g.event.id == "found":
		Master.choose(g, i)
		return
	if g.event.id == "saga":
		Saga.choose(g, i)
		return
	if g.event.id == "relic":
		Relics.choose(g, i)
		return
	if g.event.id == "four": return Four.choose(g, i)
	if g.event.id == "line": return Lineage.choose(g, i)
	if g.event.id == "seek": return Hunt.choose(g, i)
	if g.event.id == "bygone": return Bygone.choose(g, i)
	if g.event.id == "clan": return Clan.choose(g, i)
	if g.event.id == "mart": return Mart.choose(g, i)
	if g.event.id == "trade": return Trade.choose(g, i)
	if g.event.id == "ware": return Wares.choose(g, i)
	if g.event.id == "bank": return Bank.choose(g, i)
	if g.event.id == "dao": return Reckon.choose(g, i)
	if g.event.id == "first": return First.choose(g, i)
	if g.event.id == "crisis": return Crisis.choose(g, i)
	if g.event.id == "hearth": return Hearth.choose(g, i)
	if g.event.id == "cast": return Cast.choose(g, i)
	if g.event.id == "might": return Might.choose(g, i)
	if g.event.id == "beyond": return Beyond.choose(g, i)
	if g.event.id == "peer": return Peers.choose(g, i)
	if g.event.id == "host": return Campaign.choose(g, i)
	if g.event.id == "jade": return Zodiac.choose(g, i)
	if g.event.id == "oath": return Tenets.choose(g, i)
	if g.event.id == "concord": return Concord.choose(g, i)
	if g.event.id == "lore": return Lore.choose(g, i)
	if g.event.id == "dawn":
		Dawn.choose(g, i)
		return
	if g.event.id == "war":
		War.choose(g, i)
		return
	if g.event.id == "work":
		Furnace.choose(g, i)
		return
	if g.event.id == "beast":
		Beasts.choose(g, i)
		return
	if g.event.id == "dark":
		Demonic.choose(g, i)
		return
	if g.event.id == "year":
		Year.choose(g, i)
		return
	if g.event.id == "soul":
		Souls.choose(g, i)
		return
	if g.event.id == "realm":
		Realm.choose(g, i)
		return
	if g.event.id == "seat":
		g.event = {}
		return
	var v := view(g)
	if i < 0 or i >= v.options.size() or not v.options[i][2]: return
	var e: Dictionary = g.event
	var d := _who(g, e)
	var s: Dictionary = g.stock
	g.event = {}
	var everyone := func(text: String, val: int) -> void:
		for o: Dictionary in g.disciples: Person.feel(g, o, text, val, 3)
	if d.is_empty() and e.id in ["herbs", "quarrel", "manuscript", "comet"]: return
	match [e.id, i]:
		["wanderer", 0]:
			g.disciples.append(e.recruit)
			Sim.say(g, "%s joins the sect." % e.recruit.name, "good", e.recruit.id)
		["wanderer", 1]:
			s.rice -= 3
			everyone.call("We were kind", 4)
		["merchant", 0]:
			s.wood -= 25
			s.spirit += 6
		["merchant", 1]:
			s.spirit -= 4
			s.herbs += 14
		["herbs", 0]:
			if Rng.chance(g, 0.65):
				s.herbs += 12
				Sim.say(g, "%s came back with an armful of blue flowers: 12 herbs." % d.name, "good", d.id)
			else:
				d.hp *= 0.5
				Sim.say(g, "%s fell from the north face and is badly hurt." % d.name, "bad", d.id)
		["herbs", 1]: Person.feel(g, d, "Forbidden to climb", -5, 3)
		["quarrel", 0]: Person.change_bond(g, d, _who(g, e, "other"), 20)
		["quarrel", 1]:
			Person.feel(g, d, "The master took my side", 10, 3)
			Person.change_bond(g, d, _who(g, e, "other"), -20)
		["quarrel", 2]:
			s.stone += 6
			Person.feel(g, d, "Swept the steps", -6, 2)
			Person.feel(g, _who(g, e, "other"), "Swept the steps", -6, 2)
		["rain", 0]:
			for o: Dictionary in g.disciples.duplicate(): Cultivation.gain(g, o, 25)
		["rain", 1]:
			for r: Dictionary in g.rooms:
				if r.done and r.type in ["field", "garden"]: r.growth = 1.0
		["tribute", 0]:
			s.spirit -= 5
			Sects.change(g, "iron", 10, "We paid tribute")
		["tribute", 1]: Sects.change(g, "iron", -12, "We refused tribute")
		["tribute", 2]:
			Sects.change(g, "iron", -25, "We drew steel on their envoy")
			everyone.call("The master did not bow", 8)
		["manuscript", 0]: d.insight = minf(100, d.insight + 20)
		["manuscript", 1]:
			for o: Dictionary in g.disciples: o.insight = minf(100, o.insight + 7)
		["refugees", 0]:
			s.rice -= 8
			g.virtue = minf(100, g.virtue + 6)
			everyone.call("We fed the hungry", 10)
		["refugees", 1]:
			g.virtue = maxf(-100, g.virtue - 4)
			everyone.call("We turned them away", -6)
		["comet", 0]:
			if Rng.chance(g, 0.5):
				d.insight = minf(100, d.insight + 30)
				Sim.say(g, "%s read the comet's character. Insight +30." % d.name, "good", d.id)
			else: Person.scar(g, d, "demon")
		["comet", 1]:
			d.rest = 100.0
			Person.feel(g, d, "Sent to bed", -4, 2)
