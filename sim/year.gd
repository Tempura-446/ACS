class_name Year
## The year 四时. Each season has its own day or two: a festival, a danger, a chance. Some come round every year and some
## every other. Five seasons of five days make the year; `day` is the day inside the season, counted from 0.

const LIST := {
	"plough": {"name": "The first furrow", "han": "春耕", "season": 0, "day": 1, "alt": 0, "goal": 4, "soon": "The terraces wait for the plough"},
	"clear": {"name": "Clear and Bright", "han": "清明", "season": 0, "day": 1, "alt": 1, "goal": 4, "soon": "A day for graves and kites"},
	"boats": {"name": "Dragon boats", "han": "端午", "season": 1, "day": 1, "alt": 0, "goal": 5, "soon": "The river villages are painting their boats"},
	"dog": {"name": "The dog days", "han": "三伏", "season": 1, "day": 1, "alt": 1, "goal": 5, "soon": "The worst heat of the year"},
	"storm": {"name": "The great storm", "han": "雷雨", "season": 1, "day": 3, "alt": -1, "goal": 6, "soon": "The swallows are flying low. Lightning will look for our roofs"},
	"seventh": {"name": "Seventh Night", "han": "七夕", "season": 2, "day": 2, "alt": 0, "goal": 5, "soon": "Two stars cross a bridge of magpies"},
	"moon": {"name": "The full moon", "han": "中秋", "season": 2, "day": 3, "alt": 1, "goal": 5, "soon": "The biggest moon of the year. Qi runs with it"},
	"fair": {"name": "The harvest fair", "han": "秋社", "season": 3, "day": 2, "alt": 0, "goal": 5, "soon": "Carts from every village. Rice sells well"},
	"height": {"name": "Climbing the heights", "han": "重阳", "season": 3, "day": 2, "alt": 1, "goal": 5, "soon": "Up the mountain with dogwood in our sleeves"},
	"night": {"name": "The long night", "han": "长夜", "season": 4, "day": 2, "alt": -1, "goal": 7, "soon": "Old things come down from the hills, and the Nian walks in front. They fear fire"},
	"eve": {"name": "New Year's Eve", "han": "除夕", "season": 4, "day": 4, "alt": -1, "goal": 5, "soon": "Red paper, a full table, and everyone home"},
}
const LENGTH := Data.SEASON_DAYS * 5
const OPENS := 8  ## the hour at which it comes up

static func fresh(g: Dictionary) -> void:
	if not g.has("year"): g.year = {"seen": "", "rain": -1, "safe": 0, "night": -1, "how": "", "dogs": 0}

static func number(t: int) -> int: return int(t / Data.DAY / LENGTH)

## The game step at which something opens in a given year.
static func start(id: String, year: int) -> int:
	return (year * LENGTH + LIST[id].season * Data.SEASON_DAYS + LIST[id].day) * Data.DAY + OPENS * Data.HOUR

static func held(id: String, year: int) -> bool:
	return LIST[id].alt < 0 or LIST[id].alt == year % 2

## What comes next: {id, days}. Both festivals that need more of us than we have yet and those already over are left out.
static func next(g: Dictionary) -> Dictionary:
	var out := {}
	for y: int in [number(g.time), number(g.time) + 1]:
		for id: String in LIST:
			if not held(id, y) or g.goal < LIST[id].goal: continue
			var at := start(id, y)
			if at <= g.time or (out and out.at <= at): continue
			out = {"id": id, "at": at, "days": int(at / Data.DAY) - int(g.time / Data.DAY)}
	return out

static func hourly(g: Dictionary) -> void:
	if g.year.rain >= 0 and g.time >= g.year.rain: g.year.rain = -1
	if g.event or g.trib or g.bout or g.enemies or g.disciples.is_empty() or War.on(g) or g.won and not g.endless: return
	var y := number(g.time)
	for id: String in LIST:
		var key := "%s%d" % [id, y]
		var at := start(id, y)
		if not held(id, y) or g.goal < LIST[id].goal or g.time < at or g.time > at + 12 * Data.HOUR or g.year.seen.contains(key + ","): continue
		g.year.seen = g.year.seen.right(160) + key + ","
		# A band of raiders on the road is trouble enough for one night.
		if id == "night" and g.raid_warned: continue
		g.event = {"id": "year", "what": id}
		g.next_event = maxi(g.next_event, g.time + Data.DAY)
		return

static func daily(g: Dictionary) -> void:
	var day := int(g.time / Data.DAY) % LENGTH
	if g.goal >= 4 and day == Data.SEASON_DAYS * 4 - 3:
		var wood := Climate.winter_wood(g)
		Sim.say(g, "Winter comes in three days. The stoves will burn about %d timber, and rice grows at half its pace. We have %d timber." % [wood, g.stock.wood], "bad" if g.stock.wood < wood else "info")

static func _rice(g: Dictionary) -> int: return clampi(int(g.stock.rice * 0.5), 0, 40)

## The person most likely to stand in a storm and like it.
static func bold(g: Dictionary) -> Dictionary:
	var out := {}
	for d: Dictionary in g.disciples:
		if d.downed or d.stage < 1: continue
		if out.is_empty() or d.roots.metal + d.roots.fire + 40 * Mind.temper(d).brave > out.roots.metal + out.roots.fire + 40 * Mind.temper(out).brave: out = d
	return out

static func crew(g: Dictionary) -> Array:
	var out: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed and d.get("ill", {}).is_empty())
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Stats.of(a, "bone") > Stats.of(b, "bone"))
	return out.slice(0, 4)

static func boat_odds(g: Dictionary) -> int:
	var us := crew(g)
	return clampi(10 + us.reduce(func(v: int, d: Dictionary) -> int: return v + Stats.of(d, "bone") + d.stage * 2, 0) * 6 / 5, 10, 90)

static func view(g: Dictionary) -> Dictionary:
	var s: Dictionary = g.stock
	var n: int = g.disciples.size()
	var o := []
	var text := ""
	match g.event.what:
		"plough":
			text = "The ground has gone soft. An old man from the village walks up to lend us his ox, and to see whether we know which end of it is the front."
			o = [["All hands to the terraces", "Every terrace and garden is planted and a third grown. Everyone is tired", true], ["Ask the sky for rain", "Lose 5 rice. Rain today and tomorrow, and everything grows faster", s.rice >= 5], ["Let them sleep in", "Everyone's mood +6", true]]
		"clear":
			text = "Rain so fine that it does not fall, only hangs. In the lowlands people are sweeping graves, and further up children have let the first kites out."
			o = [["Sweep the graves", "Every tablet gains 20 peace, every inner demon falls by 10" if g.tablets else "We have no graves yet. Every inner demon falls by 10", true], ["Fly kites", "Everyone's mood +9, and friends grow closer", true], ["Walk the wet hills", "Bring home 4 rare herbs", true]]
		"boats":
			var us := crew(g)
			text = "Drums on the river since dawn. Nine villages have a dragon on the water, and there is an empty boat with our name on it, spelled wrong."
			o = [["Race them", "%d%%: fame +4, 8 spirit stones. Otherwise a cold bath and a good story. Rowing: %s" % [boat_odds(g), Region.names(us)], us.size() >= 2], ["Send rice dumplings", "Lose 8 rice, fame +2, and every village thinks better of us", s.rice >= 8], ["Hang herbs over the doors", "Up to 5 herbs, as many as there are. Nobody falls ill with heat or cold before winter", true]]
		"dog":
			text = "The dogs lie flat. The bell rope is too hot to hold, and a line of carters has stopped in the shade of our gate because there is no other."
			o = [["Cold tea for the road", "Lose 4 herbs, fame +4", s.herbs >= 4], ["Rest through the noon hours", "Everyone is rested, and nobody falls ill for five days", true], ["Sweat it out in the yard", "Everyone's Fighting +0.6, and those who temper the body gain a great deal. All lose a fifth of their health", true]]
		"storm":
			var d := bold(g)
			text = "By noon it is dark. The swallows have gone, the hens have gone, and something is walking up and down behind the clouds, choosing."
			o = [["Tie everything down", "Lose 12 timber. Nothing is damaged", s.wood >= 12], ["Trust the roofs", "50%: one building is badly damaged", true], ["Let %s stand in it" % (Lives.short(d) if d else "someone"), "65%: insight +20 and a third of a stage of Qi. Otherwise they lose most of their health. One building may be damaged", not d.is_empty()]]
		"seventh":
			text = "The Herd Boy and the Weaver Girl meet tonight, on a bridge made of magpies, and then not for another year. Everyone here is pretending not to look up."
			o = [["Lanterns by the stream", "Lose 3 spirit stones. Everyone who likes someone grows closer to them", s.spirit >= 3], ["A contest of needles and fine work", "Everyone's Craft +0.6. The best of them wins 4 spirit stones", true], ["Tell the old story", "Everyone's mood +7, Talk +0.4", true]]
		"moon":
			text = "It comes up over the east ridge the size of a cartwheel. The cranes have stopped to look. You can feel the Qi go by, all in one direction, like a river that has remembered something."
			o = [["Sit under it all night", "Everyone gains a tenth of a stage of Qi, and nobody sleeps", true], ["Moon cakes", "Lose 8 rice, everyone's mood +12", s.rice >= 8], ["Gather what it drops", "Bring home 2 Moon Dew", true]]
		"fair":
			var rice := _rice(g)
			text = "Carts, pigs, a man on stilts. Every village that can see our lamps has come to sell what it grew and to stare at what we did."
			o = [["Sell half of our rice", "Lose %d rice, gain %d spirit stones" % [rice, _fair(g, rice)], rice >= 8], ["A feast for everyone who came", "Lose 12 rice, everyone's mood +12, fame +4", s.rice >= 12], ["Put food by for the winter", "Turn 12 rice into 11 meals", s.rice >= 12], ["Only look around", "Everyone's mood +5", true]]
		"height":
			text = "Chrysanthemum wine, dogwood in every sleeve, and the whole mountain walking uphill together. From the top you can see our roofs, and count them."
			o = [["Climb together", "Everyone's insight +5, mood +6", true], ["Honour the eldest", "Everyone over fifty, and every elder of ours: loyalty +10. The young ones learn: Will grows", true], ["Search the high cliffs", "60%%: two great herbs. 40%%: %s falls and loses half their health" % Lives.short(g.disciples[0]), true]]
		"night":
			text = "The longest night of the year. Tracks around the woodshed this morning, too wide apart. The old people in the village say its name softly: the Nian. It hates fire, red cloth and noise, and it is coming down tonight with whatever follows it."
			o = [["A fire at every door", "Lose 20 timber. They come a third weaker", s.wood >= 20], ["Leave food at the gate", "Lose 14 rice. Half of them eat and go home, but there is less to win", s.rice >= 14], ["Go out to meet it", "They come as they are. If we win: twice the reward", true]]
		"eve":
			text = "Red paper on every door, and the kitchen has been shouting since noon. Tomorrow the year begins again and everybody is one season older."
			o = [["Red envelopes", "Lose %d spirit stones. Everyone: loyalty +5, mood +8" % n, s.spirit >= n], ["One long table", "Lose 10 rice, mood +10, and everyone at it grows closer to everyone else", s.rice >= 10], ["Write to our friends", "Every sect that does not hate us warms by 5", true]]
	# Nobody is held at the gate by a feast they cannot afford.
	if not o.any(func(x: Array) -> bool: return x[2]): o.append(["Watch from the ridge", "Nothing changes", true])
	return {"title": "%s %s" % [LIST[g.event.what].name, LIST[g.event.what].han], "text": text, "options": o}

static func _fair(g: Dictionary, rice: int) -> int:
	return maxi(1, roundi(rice * 0.45 * g.market.now.rice))

static func choose(g: Dictionary, i: int) -> void:
	var v := view(g)
	if i < 0 or i >= v.options.size() or not v.options[i][2]: return
	var what: String = g.event.what
	Commons.celebrate(g, what)
	var s: Dictionary = g.stock
	g.event = {}
	var all: Array = g.disciples.duplicate()
	var mood := func(text: String, val: int) -> void: for d: Dictionary in all: Person.feel(g, d, text, val, 3)
	var say := func(text: String, tone := "good") -> void: Sim.say(g, text, tone)
	match [what, i]:
		["plough", 0]:
			for r: Dictionary in g.rooms: if r.done and r.type in ["field", "garden"] and r.growth < 1: r.growth = minf(1, maxf(0, r.growth) + 0.34)
			for d: Dictionary in all: d.rest = maxf(10, d.rest - 25)
			say.call("The first furrow is cut, and it is almost straight.")
		["plough", 1]:
			s.rice -= 5
			g.year.rain = (int(g.time / Data.DAY) + 2) * Data.DAY
			say.call("It began to rain before the incense was out. Nobody says anything about it, but everybody looks pleased.")
		["plough", 2]: mood.call("Slept in on the first day of spring", 6)
		["clear", 0]:
			for t: Dictionary in g.tablets: t.peace = minf(100, t.peace + 20)
			for d: Dictionary in all: d.demon = maxf(0, d.demon - 10)
			say.call("The graves are swept, and there is fresh willow over the gate.")
		["clear", 1]:
			mood.call("Flew a kite", 9)
			for d: Dictionary in all: for o: Dictionary in all: if o.id > d.id and d.bonds.get(o.id, 0.0) > 15: Person.change_bond(g, d, o, 4)
		["clear", 2]:
			for _i in 4: Furnace.gather(g, 0.15)
			say.call("They come down the wet hills with full baskets and ruined shoes.")
		["boats", 0]:
			if Rng.chance(g, boat_odds(g) / 100.0):
				g.fame += 4
				s.spirit += 8
				mood.call("We won the boat race", 10)
				say.call("Our boat came in first by the length of its nose. The nine villages want to see its bottom, in case it has legs.")
			else:
				for d: Dictionary in crew(g):
					d.warm -= 8
					Person.feel(g, d, "Fell in the river laughing", 4, 2)
				say.call("Our boat turned over in front of everybody. The villages have never liked us better, but the prize went to Salt Bridge.", "info")
		["boats", 1]:
			s.rice -= 8
			g.fame += 2
			for x: Dictionary in g.region.sites: Faith.warm(g, x, 8)
			say.call("Dumplings in bamboo leaves, tied with five colours of thread. The baskets come back empty and washed.")
		["boats", 2], ["dog", 1]:
			if what == "boats": s.herbs = maxf(0, s.herbs - 5)
			g.year.safe = g.time + (17 if what == "boats" else 5) * Data.DAY
			if what == "dog": for d: Dictionary in all: d.rest = 100.0
			say.call("Mugwort and sweet flag over every door. The whole mountain smells like a medicine chest." if what == "boats" else "From noon to the fourth hour nothing moves on the mountain but the fans.")
		["dog", 0]:
			s.herbs -= 4
			g.fame += 4
			say.call("Carters carry news as well as salt. By evening they know in three valleys where the cold tea is.")
		["dog", 2]:
			for d: Dictionary in all:
				Person.learn(d, "combat", 0.6 * (1.0 + d.skills.combat * 0.6))
				d.hp = maxf(5, d.hp - Person.max_hp(d) * 0.2)
				Flesh.gain(d, 60)
			say.call("They trained until the stones hissed where the sweat fell.")
		["storm", 0]:
			s.wood -= 12
			_storm(g)
			say.call("It walked over us all night, tried every shutter, and went to bother somebody else.")
		["storm", 1]:
			_storm(g)
			if not _struck(g, 0.5): say.call("It roared, it threw a branch at the gate, and it left. The roofs held.")
		["storm", 2]:
			_storm(g)
			var d := bold(g)
			if Rng.chance(g, 0.65):
				d.insight = minf(100, d.insight + 20)
				Cultivation.gain(g, d, Cultivation.need(d) * 0.33)
				Mind.remember(g, d, "pride", "I stood in the storm and it knew my name", 8)
				Sim.say(g, "%s stood on the training stones with both arms out, and the lightning walked round them in a ring." % d.name, "good", d.id)
			else:
				d.hp = maxf(5, d.hp * 0.25)
				Mind.remember(g, d, "danger", "The lightning found me", -5)
				Sim.say(g, "The lightning found %s. They are alive, their eyebrows are not." % d.name, "bad", d.id)
			g.fx.append({"kind": "bolt", "pos": d.pos + Vector2(0, -4), "to": d.pos})
			_struck(g, 0.35)
		["seventh", 0]:
			s.spirit -= 3
			var pairs := 0
			for d: Dictionary in all: for o: Dictionary in all: if o.id > d.id and d.bonds.get(o.id, 0.0) > 12:
				Person.change_bond(g, d, o, 12 if o.id == d.partner or Lives.spark(g, d, o) else 5)
				pairs += 1
			say.call("The stream carried the lanterns out under the wall. %s" % ("Some of them went two by two." if pairs else "People here do not know each other well enough yet. They stood in a row and coughed."))
		["seventh", 1]:
			var best: Dictionary = all.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if a.skills.craft >= b.skills.craft else b)
			for d: Dictionary in all: Person.learn(d, "craft", 0.6 * (1.0 + d.skills.craft * 0.6))
			best.purse += 4
			Sim.say(g, "%s threaded seven needles by moonlight, and won." % best.name, "good", best.id)
		["seventh", 2]:
			mood.call("Heard the old story again", 7)
			for d: Dictionary in all: Person.learn(d, "talk", 0.4 * (1.0 + d.skills.talk * 0.6))
		["moon", 0]:
			for d: Dictionary in all:
				if Cultivation.grows(g, d): Cultivation.gain(g, d, Cultivation.need(d) * 0.1)
				d.rest = maxf(10, d.rest - 40)
			say.call("They sat in rows on the cold stone and let it go through them.")
		["moon", 1]:
			s.rice -= 8
			mood.call("Moon cakes with everyone", 12)
		["moon", 2]:
			Furnace.add(g, "dew", 2)
			say.call("Two bowls of Moon Dew, and one very cold disciple.")
		["fair", 0]:
			var rice := _rice(g)
			var pay := _fair(g, rice)
			s.rice -= rice
			Market.earn(g, "The harvest fair", pay)
			say.call("The rice went before noon, at %d spirit stones for the lot." % pay)
		["fair", 1]:
			s.rice -= 12
			g.fame += 4
			mood.call("The harvest feast", 12)
			for x: Dictionary in g.region.sites: Faith.warm(g, x, 5)
		["fair", 2]:
			s.rice -= 12
			s.meals += 11
			say.call("Dried, salted, pickled and stacked to the ceiling.")
		["fair", 3]: mood.call("A day at the fair", 5)
		["height", 0]:
			for d: Dictionary in all: d.insight = minf(100, d.insight + 5)
			mood.call("Climbed the heights together", 6)
		["height", 1]:
			for d: Dictionary in all:
				if Lives.age(g, d) > 50 or d.rank >= 3: Lives.loyalty(g, d, 10, "They walked at my pace, and carried my cup")
				else: Stats.grow(d, "will", 1.0)
			say.call("The eldest sat in the best seats and complained about them all afternoon.")
		["height", 2]:
			if Rng.chance(g, 0.6):
				for _i in 2: Furnace.gather(g, 1.0)
				say.call("What grows up there has never been picked. Two of them came home with us.")
			else:
				var d: Dictionary = all[0]
				d.hp = maxf(5, d.hp - Person.max_hp(d) * 0.5)
				Sim.say(g, "The ledge was not as wide as it looked. %s is in bed, and furious." % d.name, "bad", d.id)
		["night", 0], ["night", 1], ["night", 2]:
			g.year.how = ["fire", "food", "meet"][i]
			if i == 0: s.wood -= 20
			if i == 1: s.rice -= 14
			_descend(g)
		["eve", 0]:
			s.spirit -= all.size()
			for d: Dictionary in all:
				d.purse += 1
				Lives.loyalty(g, d, 5, "There was a red envelope with my name on it")
			mood.call("A red envelope", 8)
		["eve", 1]:
			s.rice -= 10
			mood.call("One long table", 10)
			for d: Dictionary in all: for o: Dictionary in all: if o.id > d.id: Person.change_bond(g, d, o, 3)
			say.call("They ate until the lamps went out, and then told stories in the dark.")
		["eve", 2]:
			for id: String in g.sects: if g.sects[id].rel > -30: Sects.change(g, id, 5, "New Year's letters")
			say.call("The letters went out with the last light of the year.")

static func _storm(g: Dictionary) -> void:
	g.year.rain = (int(g.time / Data.DAY) + 1) * Data.DAY

## The sky picks a roof. Returns whether it hit one.
static func _struck(g: Dictionary, odds: float) -> bool:
	if not Rng.chance(g, odds): return false
	var pool: Array = g.rooms.filter(func(r: Dictionary) -> bool: return r.done and r.type not in Data.OPEN_AIR and r.type != "hall")
	if pool.is_empty(): return false
	var r: Dictionary = Rng.pick(g, pool)
	r.done = false
	r.progress = 0.6
	for d: Dictionary in g.disciples: if d.task.get("room", -1) == r.id: d.task = {}
	var at := Vector2(r.x + 1, r.y + 1)
	g.fx.append({"kind": "bolt", "pos": at + Vector2(0, -5), "to": at})
	Sim.say(g, "Lightning hit the %s. It must be repaired." % Data.ROOMS[r.type].name.to_lower(), "bad")
	return true

# --- the long night ---

## They come tonight, at the tenth hour after noon, whatever else had been planned.
static func _descend(g: Dictionary) -> void:
	g.next_raid = (int(g.time / Data.DAY)) * Data.DAY + 22 * Data.HOUR
	g.raid_kind = "beast"
	g.raid_sect = ""
	g.raid_warned = false
	g.year.night = g.next_raid
	Sim.say(g, {"fire": "Every door has its fire, and there is red cloth on the gate. Now we wait.", "food": "The food stands steaming at the gate. Nobody looks at it for long.", "meet": "We will go out and meet it. Somebody is sharpening something that is already sharp."}[g.year.how], "info")

static func tonight(g: Dictionary) -> bool: return g.year.night >= 0 and g.year.night == g.next_raid

## The band that comes down: what Combat has put together, changed into what follows the Nian.
static func walk(g: Dictionary) -> void:
	if g.enemies.is_empty(): return
	var fires: int = mini(6, g.decor.filter(func(o: Dictionary) -> bool: return o.kind == "brazier").size())
	var k: float = {"fire": 0.67, "food": 1.0, "meet": 1.0}[g.year.how] * (1.0 - fires * 0.03)
	if g.year.how == "food": g.enemies = g.enemies.slice(0, maxi(1, ceili(g.enemies.size() / 2.0)))
	for e: Dictionary in g.enemies:
		e.merge({"el": "water", "old": true, "size": 1.0, "aim": "people"}, true)
		e.hp *= k
		e.max_hp = e.hp
	var head: Dictionary = g.enemies[-1]
	head.merge({"kind": "Stone boar", "name": "The Nian", "hp": head.hp * 2.2, "atk": head.atk * 1.25, "size": 1.7}, true)
	head.max_hp = head.hp
	g.band.night = true
	Sim.say(g, "The dogs stop barking all at once. Something is standing at the edge of the firelight, and it is as big as a cart.", "bad")

static func seen_out(g: Dictionary) -> void:
	var twice: int = 2 if g.year.how == "meet" else 1
	if g.year.how != "food": Furnace.add_core(g, "water", twice)
	g.fame += 4 * twice
	g.stock.spirit += 8 * twice
	for d: Dictionary in g.disciples:
		Person.feel(g, d, "We saw the long night out", 8, 4)
		Mind.remember(g, d, "battle", "The night we drove the Nian back up the hill", 6)
	Sim.say(g, "The Nian turned at the gate, looked back once, and went up the hill in the first grey light. Fame +%d, %d spirit stones." % [4 * twice, 8 * twice], "good")

# --- for the desk ---

static func text(g: Dictionary) -> String:
	var s := int(g.time / Data.DAY) % LENGTH
	return "Day %d of 5 in %s, year %d. Outside it is %d°: %s." % [s % Data.SEASON_DAYS + 1, Cultivation.season(g)[0].to_lower(), number(g.time) + 1, roundi(Climate.outside(g)), Climate.word(Climate.outside(g)).to_lower()]
