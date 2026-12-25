class_name Tales
## Stories written as data. Each option lists what it does; the text shown to the player is made from that same list,
## so a choice can never say one thing and do another.
## at: "home", "road", or a kind of place. sect: [lowest, highest] relations of a sect that fits. two: needs a second person.
## Effects: gain {res: n}, pill {id: n}, mood [text, n] for everyone, mine [text, n], insight / qi for those present,
## learn (one person), hurt %, bond, rel, power, scar, relic, reveal, recruit, raid, lose_day, and
## chance: % or "party", with win and fail.

const LIST := {
	# --- at home ---
	"envoy": {"at": "home", "sect": [-14, 59], "guest": "Envoy", "goal": 3, "title": "A letter with a ribbon", "text": "An envoy of the {sect} bows exactly as low as manners require. {leader} would like to know what kind of neighbours we are.",
		"options": [{"label": "Pour the good tea", "gain": {"herbs": -3}, "rel": 12}, {"label": "Offer a trade of small gifts", "gain": {"wood": -12, "spirit": 3}, "rel": 4}, {"label": "Ask about the roads", "reveal": 2}]},
	"contest": {"at": "home", "sect": [-30, 100], "guest": "Challenger", "goal": 6, "title": "A friendly bout", "text": "A young fighter of the {sect} plants a wooden sword in our yard and asks for {who} by name.",
		"options": [{"label": "Let {who} answer", "chance": "one", "win": {"rel": 8, "mood": ["We won the bout", 8], "learn": 6}, "fail": {"rel": 3, "hurt": 25, "mine": ["Lost in front of everyone", -8]}}, {"label": "Offer a game of stones instead", "rel": 3, "insight": 2}, {"label": "Send them away", "rel": -8}]},
	"stolen": {"at": "home", "sect": [-60, 20], "goal": 5, "title": "The good teapot", "text": "The good teapot is gone. In its place is a paper token of the {sect}, folded into a very smug bird.",
		"options": [{"label": "Demand it back", "chance": 50, "win": {"gain": {"spirit": 6}, "rel": -3}, "fail": {"rel": -12}}, {"label": "Laugh, and send a cup to match", "rel": 10, "mood": ["The master has a sense of humour", 4]}, {"label": "Post a guard", "mood": ["Extra night watches", -4], "bond": 6}]},
	"aid": {"at": "home", "sect": [25, 100], "guest": "Messenger", "goal": 6, "title": "Fever on the road", "text": "The {sect} has a sickness in its halls. The messenger ran all night and will not sit down.",
		"options": [{"label": "Send herbs", "gain": {"herbs": -12}, "rel": 18, "mood": ["We sent help", 6]}, {"label": "Send a mending pill", "pill": {"heal": -1}, "rel": 14}, {"label": "Close the gate until it passes", "rel": -14}]},
	"ultimatum": {"at": "home", "sect": [-100, -30], "guest": "Herald", "goal": 6, "title": "Three days", "text": "The herald of the {sect} reads from a scroll without looking up. Spirit stones, or steel.",
		"options": [{"label": "Pay", "gain": {"spirit": -10}, "rel": 14}, {"label": "Offer a duel for the matter", "chance": "one", "win": {"rel": 16, "power": -8, "mood": ["We faced them down", 10]}, "fail": {"hurt": 50, "rel": -4}}, {"label": "Tear up the scroll", "rel": -10, "raid": true, "mood": ["The master did not bow", 8]}]},
	"defector": {"at": "home", "sect": [-100, 10], "goal": 4, "beds": true, "title": "Someone in the woodpile", "text": "A runaway from the {sect} is hiding behind our timber. They have a bruise, a knife, and nowhere else to go.",
		"options": [{"label": "Hide them", "recruit": true, "rel": -14}, {"label": "Send them home with a letter", "rel": 8, "mood": ["We sent them back", -7]}, {"label": "Give food and look away", "gain": {"rice": -4}, "mood": ["We were kind", 3]}]},
	"wedding": {"at": "home", "sect": [25, 100], "goal": 5, "title": "Red paper", "text": "An invitation from the {sect}: two elders are marrying after eighty years of arguing. Guests bring rice and patience.",
		"options": [{"label": "Everyone goes", "gain": {"rice": -8}, "rel": 12, "mood": ["The wedding feast", 10]}, {"label": "Send a poem", "rel": 4}, {"label": "Send regrets", "rel": -5}]},
	"mapseller": {"at": "home", "guest": "Map seller", "goal": 3, "title": "Roads for sale", "text": "The map seller insists that every one of these places is real, and that most of them are safe.",
		"options": [{"label": "Buy the large map", "gain": {"spirit": -4}, "reveal": 4}, {"label": "Trade rice for a small one", "gain": {"rice": -6}, "reveal": 2}, {"label": "Tell them a story instead", "chance": 50, "win": {"reveal": 2}, "fail": {"mood": ["The map seller yawned", -1]}}]},
	"storyteller": {"at": "home", "guest": "Storyteller", "goal": 2, "title": "One night only", "text": "A storyteller with a drum asks for supper and a corner by the stove.",
		"options": [{"label": "Feed them well", "gain": {"rice": -4}, "mood": ["A night of stories", 9]}, {"label": "Ask for the old songs", "insight": 4}, {"label": "We rise early here", "mood": ["No stories tonight", -3]}]},
	"nightmare": {"at": "home", "goal": 4, "title": "The same dream", "text": "{who} has dreamt of the same locked door for six nights. This morning there was a key in their hand.",
		"options": [{"label": "Guard their sleep tonight", "mine": ["Someone kept watch", 8], "bond": 10}, {"label": "Let them open the door", "chance": 55, "win": {"learn": 24}, "fail": {"scar": "demon"}}, {"label": "Throw the key in the lake", "mine": ["The door is gone", -3]}]},
	"rivals": {"at": "home", "two": true, "goal": 4, "title": "A line on the training ground", "text": "{who} and {other} have drawn a line in the sand and agreed that only one of them can be right.",
		"options": [{"label": "Let them fight it out", "bond": 14, "hurt": 20}, {"label": "Send them to gather stone together", "gain": {"stone": 10}, "bond": 6}, {"label": "Rub out the line and walk off", "chance": 50, "win": {"bond": 18}, "fail": {"bond": -16}}]},
	"egg": {"at": "home", "goal": 5, "title": "Something warm", "text": "{who} found a warm speckled egg under the eaves and has not put it down since.",
		"options": [{"label": "Keep it by the stove", "chance": 60, "win": {"mood": ["A crane chick lives here now", 12]}, "fail": {"mood": ["The egg never hatched", -4]}}, {"label": "Return it to the cliffs", "qi": 12}, {"label": "Trade it", "gain": {"spirit": 5}, "mine": ["They sold my egg", -8]}]},
	"moon": {"at": "home", "goal": 4, "title": "A moon too large", "text": "Tonight the moon fills half the sky. Qi pools in the courtyards like water.",
		"options": [{"label": "Meditate until dawn", "qi": 30}, {"label": "Put out food and wine", "gain": {"rice": -6}, "mood": ["The great moon", 12]}, {"label": "Read by its light", "insight": 5}]},
	"founder": {"at": "home", "goal": 8, "once": true, "title": "Under the oldest stone", "text": "Digging a drain, {who} struck a sealed box. The name on the lid is the name of this mountain, spelled by someone who loved it.",
		"options": [{"label": "Open it together", "relic": true, "mood": ["We found the founder's box", 8]}, {"label": "Bury it again with honours", "insight": 10, "qi": 20}]},
	# --- on the road ---
	"ford": {"at": "road", "title": "High water", "text": "The river has eaten the bridge. {who} looks at the rope, and then at the others.",
		"options": [{"label": "Cross by rope", "chance": 70, "win": {"bond": 8}, "fail": {"hurt": 25}}, {"label": "Wait for the water to drop", "lose_day": 1}]},
	"bandits": {"at": "road", "title": "A toll, apparently", "text": "Six men with one good sword between them explain that this is a private road.",
		"options": [{"label": "Teach them manners", "chance": "party", "win": {"gain": {"spirit": 3}, "learn": 4}, "fail": {"hurt": 35}}, {"label": "Go round through the bog", "lose_day": 1, "mine": ["Lost a boot in the bog", -3]}]},
	"pilgrim": {"at": "road", "title": "An old pilgrim", "text": "An old pilgrim shares the fire and most of your supper, and asks what you are looking for.",
		"options": [{"label": "The Way", "insight": 6}, {"label": "Somewhere new", "reveal": 2}, {"label": "Supper", "mine": ["The pilgrim laughed", 5], "bond": 5}]},
	# --- places ---
	"ruin_door": {"at": "ruin", "title": "The unopened hall", "text": "{place}. Dust, pillars, and a bronze door that hums when {who} stands near it.",
		"options": [{"label": "Force the door", "chance": "party", "win": {"relic": true, "gain": {"spirit": 6}}, "fail": {"hurt": 45}}, {"label": "Copy the carvings", "insight": 10}, {"label": "Pry loose the bronze", "gain": {"stone": 18, "spirit": 3}}]},
	"ruin_dead": {"at": "ruin", "title": "Someone still sweeps here", "text": "{place}. The floor is clean. A thin ghost with a broom waits politely for you to notice.",
		"options": [{"label": "Bow, and help sweep", "insight": 7, "qi": 15}, {"label": "Ask what it guards", "chance": 45, "win": {"relic": true}, "fail": {"scar": "demon"}}, {"label": "Take what you can carry", "gain": {"spirit": 9}, "mine": ["The ghost only watched", -6]}]},
	"lair_den": {"at": "lair", "title": "Bones at the entrance", "text": "{place}. Something large breathes in, and the grass leans after it.",
		"options": [{"label": "Fight it in the open", "chance": "party", "win": {"gain": {"spirit": 9, "herbs": 12}, "learn": 6}, "fail": {"hurt": 60}}, {"label": "Smoke it out and rob the nest", "chance": 60, "win": {"gain": {"herbs": 12}}, "fail": {"hurt": 30}}, {"label": "Back away slowly", "bond": 4}]},
	"lair_cub": {"at": "lair", "title": "A cub in a snare", "text": "{place}. A cub is caught in a hunter's wire. Its mother is on the ridge, deciding.",
		"options": [{"label": "Cut the wire", "chance": 70, "win": {"qi": 25, "mood": ["The beasts let us pass", 6]}, "fail": {"hurt": 40}}, {"label": "Fight the mother", "chance": "party", "win": {"gain": {"spirit": 8, "herbs": 6}}, "fail": {"hurt": 60}}]},
	"vale_bloom": {"at": "vale", "title": "The flowers turn to look", "text": "{place}. Blue heads nod in no wind at all. {who} is already on their knees in the mud.",
		"options": [{"label": "Pick carefully", "gain": {"herbs": 14}}, {"label": "Go deeper for the old roots", "chance": "party", "win": {"gain": {"herbs": 30}}, "fail": {"hurt": 30, "gain": {"herbs": 6}}}, {"label": "Sleep among them", "qi": 20, "insight": 3}]},
	"vale_hermit": {"at": "vale", "title": "A door in a tree", "text": "{place}. A hermit opens a door in a tree, looks at you all, and sighs.",
		"options": [{"label": "Ask for a pill", "gain": {"herbs": -4}, "pill": {"foundation": 1}}, {"label": "Ask for a lesson", "learn": 18}, {"label": "Ask for the way home", "gain": {"herbs": 8}}]},
	"vein_song": {"at": "vein", "title": "The rock is singing", "text": "{place}. Every blow of the pick rings a clear note, and something below rings back.",
		"options": [{"label": "Dig until dusk", "gain": {"spirit": 8}}, {"label": "Follow the answering note", "chance": "party", "win": {"gain": {"spirit": 20}}, "fail": {"hurt": 40, "gain": {"spirit": 3}}}, {"label": "Sing with it", "insight": 6, "bond": 8}]},
	"village_fair": {"at": "village", "title": "Market day", "text": "{place}. Lanterns, geese, and a man selling the same sword to three people.",
		"options": [{"label": "Sell timber", "gain": {"wood": -20, "spirit": 7}}, {"label": "Buy rice", "gain": {"spirit": -3, "rice": 24}}, {"label": "Listen to the gossip", "reveal": 3}]},
	"village_child": {"at": "village", "beds": true, "title": "Someone keeps following", "text": "{place}. A young person has followed you from stall to stall, copying how you walk.",
		"options": [{"label": "Bring them home", "recruit": true}, {"label": "Teach them one breath", "mine": ["Taught someone to breathe", 8], "learn": 4}]},
	"village_beast": {"at": "village", "title": "They have been waiting", "text": "{place}. The whole village comes out when they see your robes. Something takes a goat every night.",
		"options": [{"label": "Hunt it", "chance": "party", "win": {"gain": {"rice": 20, "spirit": 4}, "mood": ["We saved a village", 8]}, "fail": {"hurt": 45}}, {"label": "Build them a fence", "gain": {"rice": 10}, "lose_day": 1}]},
	"shrine_turtle": {"at": "shrine", "title": "An old silence", "text": "{place}. The incense is lit, though there are no footprints but yours.",
		"options": [{"label": "Sit until it burns down", "insight": 9, "qi": 15}, {"label": "Pray for those at home", "mood": ["A prayer from far away", 9]}, {"label": "Look behind the altar", "chance": 40, "win": {"relic": true}, "fail": {"mine": ["Something disapproved", -10]}}]},
	"rift_mirror": {"at": "rift", "title": "The other side", "text": "{place}. Through the gap the sky is a different colour, and someone who looks like {who} is waving.",
		"options": [{"label": "Step through", "chance": "party", "win": {"relic": true, "qi": 60, "insight": 10}, "fail": {"hurt": 70, "scar": "meridian"}}, {"label": "Reach in with one hand", "chance": 60, "win": {"gain": {"spirit": 14}}, "fail": {"hurt": 35}}, {"label": "Wave back and leave", "insight": 5}]},
	# --- other sects' halls ---
	"seat_open": {"at": "seat", "sect": [0, 100], "title": "Honoured guests", "text": "{leader} receives you under the banners of the {sect}. The tea is excellent and so are the questions.",
		"options": [{"label": "Exchange teachings", "insight": 7, "rel": 8}, {"label": "Speak of friendship", "rel": 16}, {"label": "Join the contest in the yard", "chance": "party", "win": {"rel": 10, "gain": {"spirit": 8}}, "fail": {"rel": 4, "hurt": 25}}]},
	"seat_shut": {"at": "seat", "sect": [-100, -0.01], "title": "A closed gate", "text": "The guards of the {sect} know exactly who you are. {leader} will not be coming down.",
		"options": [{"label": "Ask for peace, with stones", "gain": {"spirit": -8}, "rel": 25}, {"label": "Raid the storehouse", "chance": "party", "win": {"gain": {"spirit": 16, "herbs": 14}, "power": -15, "rel": -20}, "fail": {"hurt": 65, "rel": -14}}, {"label": "Wait at the gate till dawn", "chance": 45, "win": {"rel": 14}, "fail": {"mine": ["A cold night for nothing", -6]}}]},
}

static func pool(g: Dictionary, at: String, s := {}) -> Array:
	return LIST.keys().filter(func(id: String) -> bool:
		var t: Dictionary = LIST[id]
		if t.at != at or g.goal < t.get("goal", 0): return false
		if t.get("two", false) and g.disciples.size() < 2: return false
		if t.get("beds", false) and Person.everyone(g).size() >= Events.beds(g): return false
		if t.get("once", false) and g.told.has(id): return false
		if t.has("sect"): return _fits(g, t, s.sect) if s.get("sect", "") else not sects_for(g, id).is_empty()
		return true)

static func _fits(g: Dictionary, t: Dictionary, sect: String) -> bool:
	return g.sects[sect].rel >= t.sect[0] and g.sects[sect].rel <= t.sect[1]

static func sects_for(g: Dictionary, id: String) -> Array:
	return g.sects.keys().filter(func(s: String) -> bool: return _fits(g, LIST[id], s))

## Fills in who and where, then opens the story, or sends a visitor walking in to bring it.
static func begin(g: Dictionary, ids: Array, e: Dictionary) -> void:
	if ids.is_empty(): return
	var fresh_ids := ids.filter(func(x: String) -> bool: return x != g.last_event)
	e.id = Rng.pick(g, fresh_ids if fresh_ids else ids)
	g.last_event = e.id
	g.told[e.id] = g.told.get(e.id, 0) + 1
	var t: Dictionary = LIST[e.id]
	var party: Array = present(g, e)
	if party.is_empty(): return
	if e.has("trip"): party = party.duplicate()
	party.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.id < b.id)
	var who: Dictionary = Rng.pick(g, party)
	e.who = who.id
	var rest: Array = party.filter(func(d: Dictionary) -> bool: return d.id != who.id)
	if t.get("two", false): rest.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return who.bonds.get(a.id, 0.0) < who.bonds.get(b.id, 0.0))
	e.other = rest[0].id if rest else -1
	if t.has("sect") and not e.get("sect", ""): e.sect = Rng.pick(g, sects_for(g, e.id))
	if t.options.any(func(o: Dictionary) -> bool: return o.has("recruit")): e.recruit = Person.create(g, Vector2(World.center(g)))
	if t.has("guest"): Guests.arrive(g, Guests.stranger(g, e.get("sect", "")), t.guest, e)
	else: g.event = e

static func present(g: Dictionary, e: Dictionary) -> Array:
	return Region.trip(g, e.trip).get("party", []) if e.has("trip") else g.disciples

static func _find(g: Dictionary, id: int) -> Dictionary:
	for d: Dictionary in Person.everyone(g):
		if d.id == id: return d
	return {}

static func _words(g: Dictionary, e: Dictionary, s: String) -> String:
	var sect: String = e.get("sect", "")
	return s.format({"who": _find(g, e.who).get("name", "Someone").get_slice(" ", 1), "other": _find(g, e.get("other", -1)).get("name", "another").get_slice(" ", 1),
		"sect": Sects.ALL[sect].name if sect else "", "leader": Sects.ALL[sect].leader if sect else "", "place": Region.site(g, e.get("site", -1)).get("name", "")})

static func percent(g: Dictionary, e: Dictionary, o: Dictionary) -> int:
	if o.chance is int: return o.chance
	if o.chance == "party":
		var s := Region.site(g, e.site).duplicate()
		if LIST[e.id].at == "road": return clampi(roundi(35 + Region.might(present(g, e)) * 0.7), 10, 94)
		return Region.odds(g, present(g, e), s)
	return clampi(roundi(50 + (Person.might(_find(g, e.who)) - g.sects[e.sect].power * 0.3) * 1.6), 10, 90)

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	var t: Dictionary = LIST[e.id]
	var opts := []
	for o: Dictionary in t.options: opts.append([_words(g, e, o.label), effect_text(g, e, o), can(g, e, o)])
	# Someone can always walk away, even with empty hands.
	if not opts.any(func(o: Array) -> bool: return o[2]): opts.append(["Leave it be", "Nothing changes", true])
	return {"title": _words(g, e, t.title), "text": _words(g, e, t.text), "options": opts}

static func can(g: Dictionary, e: Dictionary, o: Dictionary) -> bool:
	for res: String in o.get("gain", {}):
		if o.gain[res] < 0 and g.stock[res] < -o.gain[res]: return false
	for p: String in o.get("pill", {}):
		if o.pill[p] < 0 and g.pills[p] < -o.pill[p]: return false
	return true

static func effect_text(g: Dictionary, e: Dictionary, o: Dictionary) -> String:
	if o.has("chance"):
		var p := percent(g, e, o)
		return "%d%%: %s. Otherwise: %s" % [p, _list(g, e, o.win), _list(g, e, o.fail)]
	var s := _list(g, e, o)
	return s[0].to_upper() + s.substr(1) if s else "Nothing changes"

static func _list(g: Dictionary, e: Dictionary, o: Dictionary) -> String:
	var out := []
	var who: String = _find(g, e.who).get("name", "someone").get_slice(" ", 1)
	var all := "the party's" if e.has("trip") else "everyone's"
	var up := {}
	var down := {}
	for res: String in o.get("gain", {}): (up if o.gain[res] > 0 else down)[res] = absi(o.gain[res])
	if down: out.append("lose " + Sim.cost_text(down))
	if up: out.append("gain " + Sim.cost_text(up))
	for p: String in o.get("pill", {}): out.append("%s %d %s" % ["gain" if o.pill[p] > 0 else "lose", absi(o.pill[p]), Data.PILLS[p].name.to_lower()])
	if o.has("rel"): out.append("relations with the %s %+d" % [Sects.ALL[e.sect].name, o.rel])
	if o.has("power"): out.append("they grow weaker")
	if o.has("mood"): out.append("everyone's mood %+d" % o.mood[1])
	if o.has("mine"): out.append("%s's mood %+d" % [who, o.mine[1]])
	if o.has("insight"): out.append("%s insight %+d" % [all, o.insight])
	if o.has("qi"): out.append("%s Qi %+d" % [all, o.qi])
	if o.has("learn"): out.append("%s's insight %+d" % [who, o.learn])
	if o.has("bond"): out.append("bonds %+d" % o.bond if present(g, e).size() > 1 or not e.has("trip") else "a quiet walk")
	if o.has("hurt"): out.append("%s lose%s %d%% health" % ["the party" if e.has("trip") else ("both" if LIST[e.id].get("two", false) else who), "" if LIST[e.id].get("two", false) else "s", o.hurt])
	if o.has("scar"): out.append("%s gains a %s" % [who, Data.SCARS[o.scar][0].to_lower()])
	if o.has("relic"): out.append("find a treasure")
	if o.has("reveal"): out.append("learn of %d places" % o.reveal)
	if o.has("recruit"): out.append("gain a disciple")
	if o.has("raid"): out.append("they attack within a day")
	if o.has("lose_day"): out.append("a day's delay")
	return ", ".join(out)

static func choose(g: Dictionary, i: int) -> void:
	var e: Dictionary = g.event
	var t: Dictionary = LIST[e.id]
	var v := view(g)
	if i < 0 or i >= v.options.size() or not v.options[i][2]: return
	if i >= t.options.size():
		g.event = {}
		return
	var o: Dictionary = t.options[i]
	if not o.has("chance"):
		g.event = {}
		_apply(g, e, o)
		return
	var won := Rng.chance(g, percent(g, e, o) / 100.0)
	g.event = {}
	Sim.say(g, "%s: %s." % ["It worked" if won else "It went badly", _list(g, e, o.win if won else o.fail)], "good" if won else "bad", e.who)
	_apply(g, e, o.win if won else o.fail)

static func _apply(g: Dictionary, e: Dictionary, o: Dictionary) -> void:
	var here := present(g, e).duplicate()
	var who := _find(g, e.who)
	var other := _find(g, e.get("other", -1))
	var trip := Region.trip(g, e.get("trip", -1))
	for res: String in o.get("gain", {}):
		# What a party finds has to be carried home first.
		if o.gain[res] > 0 and trip: trip.loot[res] = trip.loot.get(res, 0) + o.gain[res]
		else: g.stock[res] = maxi(0, g.stock[res] + o.gain[res])
	for p: String in o.get("pill", {}): g.pills[p] = maxi(0, g.pills[p] + o.pill[p])
	if o.has("rel"): Sects.change(g, e.sect, o.rel, LIST[e.id].title)
	if o.has("power"): g.sects[e.sect].power = maxf(20, g.sects[e.sect].power + o.power)
	if o.has("mood"): for d: Dictionary in Person.everyone(g): Person.feel(g, d, o.mood[0], o.mood[1], 3)
	if who:
		if o.has("mine"):
			Person.feel(g, who, o.mine[0], o.mine[1], 3)
			Mind.remember(g, who, "event", o.mine[0], o.mine[1] * 0.7)
		if o.has("learn"): who.insight = minf(100, who.insight + o.learn)
		if o.has("scar"): Person.scar(g, who, o.scar)
	for d: Dictionary in here:
		if o.has("insight"): d.insight = minf(100, d.insight + o.insight)
		if o.has("qi"): Cultivation.gain(g, d, o.qi)
	if o.has("bond"):
		if trip:
			for a: Dictionary in here: for b: Dictionary in here: if a.id < b.id: Person.change_bond(g, a, b, o.bond)
		elif who and other: Person.change_bond(g, who, other, o.bond)
	if o.has("hurt"):
		var hit: Array = here if trip else ([who, other] if LIST[e.id].get("two", false) else [who])
		for d: Dictionary in hit:
			if d: d.hp = maxf(4, d.hp * (1 - o.hurt / 100.0))
		for d: Dictionary in here:
			if trip and o.hurt >= 40: Mind.remember(g, d, "danger", "We nearly died at %s" % Region.site(g, e.site).name, -7)
	if o.has("relic"):
		var kind: String = Rng.pick(g, Data.RELICS.keys())
		g.relics.append(kind)
		Sim.say(g, "A treasure: %s. Give it to someone from their Life page." % Data.RELICS[kind].name, "good")
	if o.has("reveal"):
		var n := Region.reveal(g, o.reveal)
		Sim.say(g, "%d new places marked on the map." % n if n else "Every place they name is already on our map.", "good")
	if o.has("recruit"):
		var r: Dictionary = e.recruit
		if trip:
			r.pos = Vector2(World.center(g))
			trip.party.append(r)
		else: g.disciples.append(r)
		Sim.say(g, "%s joins the sect." % r.name, "good", r.id)
	if o.has("raid"):
		g.raid_kind = "rival"
		g.raid_sect = e.sect
		g.next_raid = mini(g.next_raid, g.time + int(0.8 * Data.DAY))
	if o.has("lose_day") and trip: trip.at += o.lose_day * Data.DAY
