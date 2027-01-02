class_name Sim
## The game: creation, one time step, and everything the player can order.

static func new_game(seed_: int, sect: String, hard := 1) -> Dictionary:
	var g := {
		"v": Data.SAVE_VERSION, "seed": seed_, "rng": seed_ & 0xffffffff, "hard": hard, "time": 6 * Data.HOUR, "sect": sect, "next_id": 1,
		"rooms": [], "floors": {}, "walls": {}, "decor": [], "edit_n": 0, "disciples": [], "enemies": [], "fallen": [], "log": [], "log_n": 0, "fx": [],
		"stock": {"wood": 60, "stone": 45, "rice": 24, "meals": 9, "herbs": 4, "spirit": 5, "ore": 4, "hide": 3},
		"targets": {"wood": 60, "stone": 60, "spirit": 25},
		"pills": {}, "orders": {"qi": 1, "heal": 1},
		"goal": 0, "event": {}, "last_event": "", "trib": {}, "won": false, "lost": false,
		"next_raid": 10 * Data.DAY, "raid_warned": false, "raid_kind": "beast", "raid_ends": 0, "raids": 0, "raid_sect": "", "raiding": false,
		"next_event": int(0.6 * Data.DAY), "later": [],
	}
	World.generate(g)
	upgrade(g)
	var c := Vector2(World.center(g))
	for i in 3: g.disciples.append(Person.create(g, c + Vector2(i - 1, i % 2)))
	for d: Dictionary in g.disciples: Mind.remember(g, d, "home", "We climbed out of the mist together", 5)
	Myself.fresh(g)
	Sim.say(g, "Three disciples climb out of the mist and call this place home.", "info")
	return g

## People the sect knows who are not in it now: at the gate, courted, gone elsewhere, or above. Children too.
static func _elsewhere(g: Dictionary) -> Array:
	var out: Array = g.children.duplicate()
	for t: Dictionary in g.get("tablets", []): out.append_array([t.person, t.life.get("child", {})])
	for x: Dictionary in g.exiles + g.sky + g.me.hearts + g.get("cell", []): out.append(x.get("person", {}))
	for h: Dictionary in g.get("hermits", []): out.append(h.person)
	for f: Dictionary in g.get("upper", {}).get("folk", []): out.append(f.person)
	out.append_array(Town.people_of(g) + Mart.people_of(g) + Hearth.people_of(g) + Outer.people_of(g))
	return (out + g.gate.get("people", [])).filter(func(d: Dictionary) -> bool: return d.has("skills"))

## Gives a sect saved by an older version whatever has been added since.
static func upgrade(g: Dictionary) -> void:
	# The Golden Core used to be the last page for whoever had not asked for more.
	if g.get("won", false): g.endless = true
	if not g.has("sects"): g.sects = Sects.fresh(g)
	if g.has("rivalry"):
		g.sects.iron.rel -= g.rivalry * 12
		g.erase("rivalry")
	if not g.has("region"):
		g.region = Region.fresh(g)
		Nine.grow(g, true)
	Nine.grow(g)
	if not g.has("me"): g.me = Master.fresh(g)
	for k: Array in [["hard", 1], ["vault", []], ["board", []], ["children", []], ["wars", []], ["bout", {}], ["band", {}], ["fame", 0], ["crafted", 0], ["written", 0], ["tasks_done", 0], ["next_thief", g.time + 9 * Data.DAY],
		["smith", {"weapon": 1, "armor": 1, "fine": 0}], ["rules", {"roam": true, "elders": true, "borrow": true, "shop": true}], ["cup", {"next": 0, "who": -1, "won": 0, "titles": 0}],
		["gate", {}], ["fair", {"at": 0, "kind": "", "host": "", "party": [], "ours": false, "last": ""}], ["fairs", 0], ["virtue", 0.0], ["endless", false], ["age", {}], ["decree", {}], ["risen", 0],
		["standing", {}], ["report", {}], ["want", {}], ["last_want", ""], ["next_want", g.time + (8 + absi(int(g.seed)) % 6) * Data.DAY], ["plan", ""], ["omen", 1.0], ["exiles", []], ["vows", []], ["line", []], ["sky", []], ["next_sky", 0], ["next_leave", maxi(g.time + 5 * Data.DAY, 22 * Data.DAY)], ["peak", {}], ["hints", {}], ["returned", 0], ["tide", 0.0], ["next_plea", 0], ["annals", []], ["chapters", 0], ["charms", 0], ["foretold", false], ["array", 0.0], ["raid_beast", ""], ["battle", Battle.fresh()], ["kin", {}], ["next_dawn", g.time + 5 * Data.DAY], ["dawns", 0], ["housed", not g.get("peak", {}).is_empty()], ["feud", {}], ["away", {}], ["realm", {}], ["next_realm", maxi(g.time + 3 * Data.DAY, 11 * Data.DAY)], ["realms", 0], ["seeds", 0], ["work", {}], ["refine", {}]]:
		if not g.has(k[0]): g[k[0]] = k[1]
	if not g.has("treasures"): Relics.setup(g)
	if not g.has("zodiac"): Zodiac.setup(g)
	if not g.has("four"): Four.setup(g)
	if not g.has("heaven"): Heaven.setup(g)
	if not g.has("lecture"): Lecture.setup(g)
	if not g.has("anchors"): Essence.setup(g)
	for d: Dictionary in _elsewhere(g): Stats.fresh(d)
	for res: String in Data.RARE: if not g.stock.has(res): g.stock[res] = 6
	for p: String in Data.PILLS:
		if not g.pills.has(p): g.pills[p] = 0
		if not g.orders.has(p): g.orders[p] = 0
	Furnace.fresh(g)
	Depths.fresh(g)
	Arms.fresh(g)
	Smithy.fresh(g)
	Hunt.fresh(g)
	Lore.fresh(g)
	Court.fresh(g)
	Flags.fresh(g)
	Aegis.fresh(g)
	Charts.fresh(g)
	Forms.fresh(g)
	Teams.fresh(g)
	Grand.fresh(g)
	Wardens.fresh(g)
	Story.fresh(g)
	Justice.fresh(g)
	Laws.fresh(g)
	Talisman.fresh(g)
	Captives.fresh(g)
	Faith.fresh(g)
	Quest.fresh(g)
	Climate.fresh(g)
	Year.fresh(g)
	Roam.fresh(g)
	Town.fresh(g)
	Outer.fresh(g)
	Karma.fresh(g)
	if not g.has("tray"): g.tray = Tray.fresh()
	Scenes.fresh(g)
	Burden.fresh(g)
	Rivalry.fresh(g)
	Goals.fit(g)
	Renown.fresh(g)
	Travel.fresh(g)
	Relay.fresh(g)
	Precinct.fresh(g)
	Draft.fresh(g)
	Bastion.fresh(g)
	Goods.fresh(g)
	Slope.fresh(g)
	Roads.fresh(g)
	Afoot.fresh(g)
	Bazaar.fresh(g)
	Beds.fresh(g)
	Upper.fresh(g)
	Stars.fresh(g)
	if not g.has("arts"): Arts.fresh(g)
	if not g.has("post"): g.post = _post(g)
	Giants.fresh(g)
	Halls.setup(g)
	Market.setup(g)
	var orders := Steward.fresh()
	for k: String in orders: if not g.standing.has(k): g.standing[k] = orders[k]
	for k: Array in [["born", g.time - 38 * Data.YEAR], ["heir", -1], ["gift", "none"]]: if not g.me.has(k[0]): g.me[k[0]] = k[1]
	Sects.wake(g)
	for id: String in g.sects: for k: Array in [["grudge", 0.0], ["ties", {}]]: if not g.sects[id].has(k[0]): g.sects[id][k[0]] = k[1]
	for s: Dictionary in g.region.sites: for k: Array in [["owner", ""], ["threat", {}]]: if not s.has(k[0]): s[k[0]] = k[1]
	for t: Dictionary in g.region.trips: for k: Array in [["finds", []], ["aim", "journey"], ["own", false], ["well", true], ["cargo", {}], ["taking", 0.0]]: if not t.has(k[0]): t[k[0]] = k[1]
	for e: Dictionary in g.enemies: for k: Array in [["aim", "people"], ["loot", {}], ["item", {}]]: if not e.has(k[0]): e[k[0]] = k[1]
	if g.enemies and not g.band: g.band = {"kind": g.raid_kind, "seen": true, "next": 0, "waves": 0}
	# Five goals were added before the tribulation in 0.5.
	if g.v < 2 and g.goal >= 11: g.goal += 5
	# Three more realms were put below the last one in 0.6.1.
	if g.v < 3: for d: Dictionary in Person.everyone(g): if d.stage == 10: d.stage = Endless.TOP
	g.v = Data.SAVE_VERSION
	for k: Array in [["later", []], ["guests", []], ["told", {}], ["raid_sect", ""], ["raiding", not g.enemies.is_empty()]]:
		if not g.has(k[0]): g[k[0]] = k[1]
	if not g.has("wonders"): World.wonders(g)
	if not Wide.on(g) and g.away.is_empty(): Wide.grow(g, true)
	if not g.has("lake"): g.lake = {}
	if g.raid_kind == "rival" and not g.raid_sect: g.raid_sect = "iron"
	for d: Dictionary in Person.everyone(g) + g.guests.map(func(u: Dictionary) -> Dictionary: return u.event.get("recruit", {})) + [g.event.get("recruit", {})] + g.tray.list.map(func(x: Dictionary) -> Dictionary: return x.e.get("recruit", {})):
		if d.is_empty(): continue
		for k: Array in [["mem", []], ["wish", {}], ["last", []], ["why", ""]]:
			if not d.has(k[0]): d[k[0]] = k[1]
		if not d.has("gear"):
			d.merge(Lives.fresh(g))
			# Those who were here before ranks existed have already earned theirs.
			for i in 4: if d.stage >= Data.RANK_STAGE[i]: d.rank = i
			d.fork = 0
		Halls.fresh(d)
		Stats.fresh(d)
		Lore.person(d)
		Zodiac.mark(g, d, d.get("since", g.time) if g.children.has(d) else d.get("born", g.time))
		if not d.skills.has("craft"): d.skills.craft = Rng.between(g, 0, 4)
		if not d.prio.has("forge"): d.prio.forge = Data.FOCI[d.focus].prio[-1] if Data.FOCI.has(d.focus) else 1
		if d.get("relic", ""): d.gear.charm = Items.make(g, "charm", d.relic, 2)
		d.erase("relic")
		Arts.tally(g, d)
	# Once everybody has everything a teacher is judged by.
	if not g.has("lineage"): Lineage.setup(g)
	if not g.has("oath"): Tenets.setup(g)
	if not g.has("throne"): Throne.setup(g)
	if not g.has("envoys"): Envoys.setup(g)
	if not g.has("concord"): Concord.setup(g)
	for k: String in Concord.SMALL: if not g.concord.small.has(k): g.concord.small[k] = {"lord": "", "trust": 50.0, "warm": 10.0, "gift": -99999, "ask": 0}
	if not g.has("lessons"):
		g.lessons = {}
		if g.time > Data.DAY: Steward.catch_up(g)
	for k: String in g.get("relics", []): g.vault.append(Items.make(g, "charm", k, 2))
	g.erase("relics")
	Commons.fresh(g)
	Sightseers.fresh(g)
	Beasts.fresh(g)
	Demonic.fresh(g)
	Souls.fresh(g)
	Roam.hide(g)
	if g.disciples: Myself.fresh(g)
	Cast.fresh(g)
	Might.fresh(g)
	Beyond.fresh(g)
	Clan.fresh(g)
	Mart.fresh(g)
	Trade.fresh(g)
	Wares.fresh(g)
	Bank.fresh(g)
	Reckon.fresh(g)
	Peers.fresh(g)
	Campaign.fresh(g)
	Stature.fresh(g)
	Deeds.fresh(g)
	Index.fresh(g)
	# 0.20.1 kept a woken treasure's old shape where the number of its former owner belongs.
	for it: Dictionary in Person.everyone(g).reduce(func(all: Array, d: Dictionary) -> Array: return all + Items.all_of(d), g.vault.duplicate()):
		if it.has("fab") and it.fab.get("was") is String:
			it.fab.form = it.fab.was
			it.fab.erase("was")

## A free spot near the middle for the mission board.
static func _post(g: Dictionary) -> Vector2i:
	var c := World.center(g)
	for r in range(5, 14):
		for i in 16:
			var p := c + Vector2i((Vector2.from_angle(1.2 + i * TAU / 16) * r).round())
			if World.reachable(g, p.x, p.y) and World.reachable(g, p.x, p.y + 1) and not World.room_at(g, p) and not World.room_at(g, p + Vector2i.DOWN) and not g.walls.has(p) and decor_at(g, p).is_empty() and World.wonder_at(g, p).is_empty():
				for n: Dictionary in g.nodes.duplicate(): if absi(n.x - p.x) <= 1 and absi(n.y - p.y) <= 1: g.nodes.erase(n)
				return p
	return c

## The weather where the player is looking.
static func weather(g: Dictionary) -> String:
	if Realm.fighting(g): return "clear"
	if g.has("roam") and Roam.here(g) and g.roam.site >= Upper.FIRST: return "clear"
	if g.has("roam") and Roam.here(g) and g.roam.site >= 0: return Skies.plain(g, Lands.spot(g, g.roam.site))
	return valley_sky(g)

## The day's weather over our own valley, settled by the date alone.
static func valley_sky(g: Dictionary) -> String:
	if g.get("year", {}).get("rain", -1) > g.time: return "rain"
	var roll := absi(hash(int(g.seed) * 7919 + int(g.time / Data.DAY))) % 100
	var s: String = Cultivation.season(g)[0]
	if s == "Winter": return "snow" if roll < 45 else "clear"
	return "rain" if roll < (32 if s == "Spring" else 18) else "clear"

## One day is a day, however the sentence was put together.
const COUNTED := "day|hour|trial|hopeful|year|piece|time|stone|point|flag|thing|prisoner|place|pill|hand|building|attacker|seat|mark|beast|step|stage|prayer|pillar|other|lesson|journey|chapter|camp|breath|art|wound|wedding|weapon|tile|stroke|stop|stall|spell|sleeve|sign|shrine|sheet|second|scrap|room|recipe|rank|raid|quarrel|pot|peak|page|order|offering|mission|miracle|land|herb|hearer|guest|friendship|favour|evening|clue|charm|broom|bout|bed|attack|realm|disciple|contest|friend|scar|core|wave|pupil|lot|gathering"
static var _many: RegEx
static var _one: RegEx
static func plain(text: String) -> String:
	if not text.contains("1 "): return text
	if not _many: _many = RegEx.create_from_string("(?<![\\w.,/+-])(1 (?:(?:more|spirit|new|torn|secret|young|small|close|lasting|beast) )?(?:%s))s\\b" % COUNTED)
	return _many.sub(text, "$1", true)

## The other way round, for whoever only knows the sentence with many of them.
static func plural(text: String) -> String:
	if not text.contains("1 "): return text
	if not _one: _one = RegEx.create_from_string("(?<![\\w.,/+-])(1 (?:(?:more|spirit|new|torn|secret|young|small|close|lasting|beast) )?(?:%s))\\b" % COUNTED)
	return _one.sub(text, "$1s", true)

static func say(g: Dictionary, text: String, tone := "info", who := -1) -> void:
	g.log_n += 1
	g.log.append({"n": g.log_n, "t": g.time, "text": plain(text), "tone": tone, "who": who})
	if g.log.size() > 150: g.log.pop_front()
	keep(g, text, tone, who)

## What mattered to someone stays with them longer than the chronicle keeps it.
static func keep(g: Dictionary, text: String, tone: String, who: int) -> void:
	if who < 0 or tone == "info": return
	var d := Person.any(g, who)
	if d.is_empty() or d.story.any(func(s: Dictionary) -> bool: return s.text == plain(text)): return
	d.story.append({"t": g.time, "text": plain(text), "tone": tone})
	if d.story.size() > 40: d.story.remove_at(1)

## What is done once a day, in this order.
static var _daily: Array[Callable] = []
## Carts, workshops and the vault are quick to look after, and go together: a crowd's day has to be through within the hour.
static func _goods_day(g: Dictionary) -> void:
	Trade.daily(g)
	Wares.daily(g)
	Bank.daily(g)
	Reckon.daily(g)
	Hearth.daily(g)
	Below.daily(g)

## Two small things in one go: the first hour has only so many.
static func _rival_day(g: Dictionary) -> void:
	Rivalry.daily(g)
	Heads.daily(g)

static func dailies() -> Array[Callable]:
	if _daily.is_empty(): _daily = [Haul.daily, Deeds.daily, Goods.daily, Relay.daily, Roads.daily, Renown.daily, Market.daily, Mart.daily, _goods_day, Halls.daily, Sects.daily, War.daily, Realm.daily, Furnace.daily, Charts.daily, Story.daily, Region.daily, Lives.daily, Lineage.daily, Clan.daily, Cast.daily, Peers.daily, Tenets.daily, Concord.daily, Far.daily, Rivals.daily, Nine.daily, Board.daily, Cup.daily, Endless.daily, Fairs.daily, Master.daily, Admission.daily, Elders.daily, Beasts.daily, Hardship.daily, Heir.daily, Saga.daily, Above.daily, Peak.daily, Relics.daily, Dawn.daily, Stats.daily, Titles.daily, Arms.daily, Kin.daily, Demonic.daily, Souls.daily, Husk.daily, Spirits.daily, Laws.daily, Lore.daily, Flesh.daily, Captives.daily, Justice.daily, Faith.daily, Climate.daily, Year.daily, Habit.daily, Outer.daily, Afoot.daily, Myself.daily, Bazaar.daily, Debts.daily, Circles.daily, Contest.daily, _rival_day, Upper.daily, Forms.daily, Teams.daily, Grand.daily, Wardens.daily, Marvels.daily, Campaign.daily]
	return _daily

## Does up to `n` of today's things that are still due. A crowd's day begins over the first hour instead of in one step.
static func _dues(g: Dictionary, n: int) -> void:
	var at: int = g.get("due", -1)
	if at < 0: return
	for i in n:
		if at >= dailies().size(): break
		g.due = at + 1
		var more: Variant = dailies()[at].call(g)
		if more is bool and more:  # not through with it yet: the rest comes in the next step
			g.due = at
			continue
		at += 1
	if at >= dailies().size(): g.due = -1

## Advances 0.1 seconds of game time. Time stands still for story choices and tribulations.
static func step(g: Dictionary) -> void: part(g, -1)

## The step that has been begun and is not through yet: whose it is, who has had their turn, and what is still to be done.
static var _turn := {}

## The same as `step`, but puts the work down once the clock (in usec) has passed `until`, and takes it up again where it was the next
## time. In a sect of two hundred a step would otherwise hold up the picture. True once the step is through.
static func part(g: Dictionary, until: int) -> bool:
	var fresh: bool = _turn.is_empty() or not is_same(_turn.g, g)
	if fresh:
		_turn = {"g": g, "asked": not g.event.is_empty(), "had": true, "folk": [], "here": 0, "at": 0, "units": [], "u": 0, "crowd": false}
	else:
		# Between two parts the master may have acted: sent somebody away, or begun something themselves.
		_turn.here = -1
		if g.event and not _turn.had: _turn.asked = true
	if g.enemies or Crowd.many(g): Person.fighting()
	if fresh and not _begin(g): return _end(g)
	var t := _turn
	while t.at < t.folk.size():
		var d: Dictionary = t.folk[t.at]
		t.at += 1
		if g.disciples.size() == t.here or g.disciples.has(d): Brain.step(g, d)  # somebody may have left since the step began
		if until >= 0 and Time.get_ticks_usec() >= until: return _put_down(g)
	while t.u < t.units.size():
		var unit: Callable = t.units[t.u]
		t.u += 1
		unit.call(g)
		if until >= 0 and t.u < t.units.size() and Time.get_ticks_usec() >= until: return _put_down(g)
	return _end(g)

## Something to be done for everybody in a list, by handfuls. In a crowd each handful is a piece of work of its own that can wait for the
## next picture; it all still happens before anything else does. Whoever calls this must not need it done yet when the call returns.
static func each(g: Dictionary, list: Array, what: Callable) -> void:
	var all := list.duplicate()  # somebody may leave before it is their turn
	if not _turn or not _turn.crowd or not is_same(_turn.g, g):
		what.call(all)
		return
	for i in range(0, all.size(), 16):
		_turn.units.insert(_turn.u + i / 16, func(_g: Dictionary) -> void: what.call(all.slice(i, i + 16)))

static func halfway() -> bool: return not _turn.is_empty()

## Brings a step that has been begun to its end, before the game is put away.
static func through(g: Dictionary) -> void: if _turn and is_same(_turn.g, g): part(g, -1)

static func _put_down(g: Dictionary) -> bool:
	_turn.had = not g.event.is_empty()
	Person.rested()
	return false

static func _end(g: Dictionary) -> bool:
	var asked: bool = _turn.asked
	_turn = {}
	if g.event and Karma.small(g):
		if not asked and Scenes.takes(g): Tray.lay(g, true)
		else: Karma.settle(g)
	# A question that came up by itself is laid in the tray, if it can wait. What the master began is never taken from their hand.
	if g.event and not asked and Tray.takes(g): Tray.lay(g)
	Person.rested()
	return true

## False when time stands still, or when it goes by somewhere else.
static func _begin(g: Dictionary) -> bool:
	if g.lost:
		Story.lost(g)
		return false
	# While the master walks the world, whoever holds the seal answers what anybody could answer.
	if g.event and (Myself.shut(g) or Roam.on(g) and not Roam.here(g)) and Roam.ordinary(g): Roam.decide(g)
	if g.event or g.trib or g.bout: return false
	if War.on(g):
		War.step(g)
		return false
	g.time += 1
	_turn.here = g.disciples.size()
	_turn.folk = g.disciples.duplicate()
	_turn.units = _always().duplicate()
	return true

static var _all: Array[Callable] = []
static var _hour: Array[Callable] = []

## What is done in every step once everybody has had their turn, and what comes on top of it on the hour.
static func _always() -> Array[Callable]:
	if _all.is_empty(): _all = [Relay.step, Vigil.step, _growth, Combat.step, Bastion.step, Guests.step, Scenes.step, Mart.step, _scouts, _rest]
	return _all

static func _hours() -> Array[Callable]:
	if _hour.is_empty(): _hour = [
		_few_climate, First.step, Crisis.hourly, Burden.hourly, Hearth.hourly, Below.hourly, Court.hourly, _few_mingle, _few_hourly, Region.hourly, War.hourly,
		Campaign.hourly, Realm.hourly, Relics.hourly, Dawn.hourly, Zodiac.hourly, Four.hourly, Heaven.hourly, Lecture.hourly, Essence.hourly, Tenets.hourly,
		Concord.hourly, Lore.hourly, Flags.hourly, Aegis.hourly, Demonic.hourly, Husk.hourly, Golden.hourly, Fabao.hourly, _few_spells, Faith.hourly,
		Quest.hourly, Story.hourly, Year.hourly, Outer.hourly, Afoot.hourly, Myself.hourly, Layout.hourly, Precinct.hourly, Draft.hourly, Bastion.hourly,
		Goods.hourly, Bazaar.hourly, Mart.hourly, Contest.hourly, Commons.hourly, Sightseers.hourly, Stature.hourly, Stars.hourly, Upper.hourly,
		Karma.hourly, Tray.hourly, Index.hourly, Deeds.hourly, Deeds._guest, Cast.hourly, Might.hourly, Beyond.hourly, Peers.hourly, Board.meet, _day, _few_steward,
		Goals.step]
	return _hour

## Looks at the clock and lays out the rest of the step. A crowd's hourly business is spread over the hour.
static func _rest(g: Dictionary) -> void:
	var out: Array = _turn.units
	_turn.crowd = Crowd.many(g)
	if _turn.crowd:
		for d: Dictionary in g.disciples: if (int(g.time) + int(d.id)) % Data.HOUR == 0: out.append(_hourly.bind(d))
		for i in 4: out.append(_dues.bind(1))
		match int(g.time) % Data.HOUR:
			4: out.append(Climate.hourly)
			8: out.append(Person.mingle)
			12: out.append(Spells.hourly)
			16: out.append(Steward.hourly)
	elif g.get("due", -1) >= 0: out.append(_dues.bind(999))
	if int(g.time) % Data.HOUR == 0: out.append_array(_hours())
	out.append(Events.step)

static func _few_climate(g: Dictionary) -> void: if not _turn.crowd: Climate.hourly(g)
static func _few_mingle(g: Dictionary) -> void: if not _turn.crowd: Person.mingle(g)
static func _few_spells(g: Dictionary) -> void: if not _turn.crowd: Spells.hourly(g)
static func _few_steward(g: Dictionary) -> void: if not _turn.crowd: Steward.hourly(g)
static func _few_hourly(g: Dictionary) -> void: if not _turn.crowd: for d: Dictionary in g.disciples.duplicate(): _hourly(g, d)

static func _day(g: Dictionary) -> void:
	if int(g.time) % Data.DAY: return
	_dues(g, 999)  # whatever a very long night left over
	g.due = 0
	if not _turn.crowd: _dues(g, 999)

static func _growth(g: Dictionary) -> void:
	for r: Dictionary in g.rooms:
		if r.done and r.growth >= 0 and r.growth < 1:
			var pace := Hardship.mod(g, r.type, 1.0) * Climate.growth(Climate.air(g, r)) * (1.4 if weather(g) == "rain" else 1.0)
			if not r.has("power") or int(g.time) % 100 == 0: r.power = FengShui.power(g, r)
			r.growth = minf(1, r.growth + pace * Karma.mod(g, "grow") * r.power / (2.2 * Data.DAY) * g.treasures.get("rain", 1.0))

static func _scouts(g: Dictionary) -> void:
	if not g.raid_warned and not g.enemies and g.next_raid - g.time < Data.DAY:
		g.raid_warned = true
		Combat.scout(g)
		say(g, "Scouts report %s a day away: about %d." % ["the " + Sects.ALL[g.raid_sect].name + (" in siege order" if g.raid_kind == "siege" else "") if g.raid_kind != "beast" else {"Ash wolf": "ash wolves", "Stone boar": "stone boars", "Mist lynx": "mist lynxes"}.get(g.raid_beast, "beasts"), Combat.size(g)] + (" " + Elements.text(Elements.raid(g)) if Elements.raid(g) else "") + (" " + Combat.sign_text(g) if g.plan else ""), "bad")

static func _hourly(g: Dictionary, d: Dictionary) -> void:
	d.moodlets = d.moodlets.filter(func(m: Dictionary) -> bool: return m.until > g.time)
	Person.check_ambition(g, d)
	Mind.hourly(g, d)
	Plans.hourly(g, d)
	Lives.hourly(g, d)
	Halls.hourly(g, d)
	Bazaar.turns(g, d)
	Contest.turns(g, d)
	Dawn.turns(g, d)
	Demonic.turns(g, d)
	Husk.turns(g, d)
	if not g.disciples.has(d): return
	Souls.turns(g, d)
	if d.get("spur", 0) and d.spur < g.time: d.erase("spur")
	if d.get("twin", 0) and d.twin < g.time: d.erase("twin")
	d.despair = d.despair + 1 if d.mood < 12 and not Myself.is_me(d) else 0
	if d.despair == 24: say(g, "%s is thinking of leaving. Lift their mood soon." % d.name, "bad", d.id)
	if d.despair >= 72:
		say(g, "%s has left the sect." % d.name, "bad")
		Person.remove(g, d, false)

# --- orders ---

static func room_cost(type: String, mat: String) -> Dictionary:
	var def: Dictionary = Data.ROOMS[type]
	var out := {}
	for res: String in Data.MATS[mat].cost: out[res] = maxi(1, roundi(Data.MATS[mat].cost[res] * def.units))
	for res: String in def.extra: out[res] = out.get(res, 0) + def.extra[res]
	return out

static func can_afford(g: Dictionary, cost: Dictionary) -> bool:
	for res: String in cost:
		if g.stock[res] < cost[res]: return false
	return true

static func pay(g: Dictionary, cost: Dictionary) -> void:
	for res: String in cost: g.stock[res] -= cost[res]

static func cost_text(cost: Dictionary) -> String:
	var parts := []
	for res: String in cost: parts.append("%d %s" % [cost[res], "spirit stone" if res == "spirit" and cost[res] == 1 else Data.RES_NAME[res].to_lower()])
	return ", ".join(parts)

## "" when the room can be placed, otherwise what stops it.
static func build_problem(g: Dictionary, type: String, mat: String, x: int, y: int) -> String:
	if Roam.here(g): return "Not out here"
	if War.on(g): return "Not in there" if Realm.fighting(g) else "Not on their mountain"
	if not Goals.unlocked(g, type): return "Not learned yet"
	if type == "great" and Court.hall(g): return "A sect has only one great hall"
	if Marvels.problem(g, type): return Marvels.problem(g, type)
	var p := World.place_problem(g, type, x, y)
	if p: return p
	var cost := room_cost(type, mat)
	for res: String in cost:
		if g.stock[res] < cost[res]: return "Need %d more %s" % [cost[res] - g.stock[res], Data.RES_NAME[res].to_lower()]
	return ""

static func build(g: Dictionary, type: String, mat: String, x: int, y: int) -> bool:
	if build_problem(g, type, mat, x, y): return false
	pay(g, room_cost(type, mat))
	var r := {"id": g.next_id, "type": type, "mat": mat, "x": x, "y": y, "progress": 0.0, "done": false, "growth": -1.0, "cool": 0, "since": g.time}
	g.next_id += 1
	g.rooms.append(r)
	settle(g, r)
	Roads.built(g, r)
	return true

## Whatever grows or lies on the plot goes to the stores.
static func settle(g: Dictionary, r: Dictionary) -> void:
	var rect := World.room_rect(r)
	for n: Dictionary in g.nodes.duplicate():
		if rect.has_point(Vector2i(n.x, n.y)):
			_clear_node(g, n)
	for p: Vector2i in g.floors.keys() + g.walls.keys():
		if rect.has_point(p):
			g.floors.erase(p)
			g.walls.erase(p)
			g.edit_n += 1

static func _clear_node(g: Dictionary, n: Dictionary) -> void:
	if n.regrow <= g.time: g.stock[Data.NODES[n.kind].res] += 2
	g.nodes.erase(n)

# --- free building: floors, walls, ornaments ---

## Tiles a drag from a to b would change. Tools: a floor kind, "wall", an ornament kind, or "erase".
static func plan(g: Dictionary, tool: String, a: Vector2i, b: Vector2i, mirror: bool) -> Array[Vector2i]:
	var rect := Rect2i(a, Vector2i.ZERO).expand(b)
	if Data.DECOR.has(tool) or tool.begins_with("flag_") or tool in ["pillar", "unpillar"]: rect = Rect2i(b, Vector2i.ZERO)
	var axis := World.center(g).x * 2
	if Slope.TOOLS.has(tool):
		var them := Slope.plan(g, tool, rect)
		if mirror: for p: Vector2i in Slope.plan(g, tool, Rect2i(Vector2i(axis - rect.end.x, rect.position.y), rect.size)): if p not in them: them.append(p)
		return them
	var out: Array[Vector2i] = []
	var seen := {}
	for y in range(rect.position.y, rect.end.y + 1):
		for x in range(rect.position.x, rect.end.x + 1):
			if tool == "wall" and x > rect.position.x and x < rect.end.x and y > rect.position.y and y < rect.end.y: continue
			for p: Vector2i in ([Vector2i(x, y), Vector2i(axis - x, y)] if mirror else [Vector2i(x, y)]):
				if not seen.has(p) and _paintable(g, tool, p): out.append(p)
				seen[p] = true
	return out

static func decor_at(g: Dictionary, p: Vector2i) -> Dictionary:
	for o: Dictionary in g.decor:
		if o.x == p.x and o.y == p.y: return o
	return {}

static func _paintable(g: Dictionary, tool: String, p: Vector2i) -> bool:
	if tool == "unpillar": return not Aegis.at(g, p).is_empty() and not g.enemies
	if tool == "pillar": return Aegis.problem(g, p) == ""
	if tool == "erase": return g.stairs.has(p) or g.floors.has(p) or g.walls.has(p) or not decor_at(g, p).is_empty() or not Flags.at(g, p).is_empty()
	if not Flags.at(g, p).is_empty() or not Aegis.at(g, p).is_empty(): return false
	if tool.begins_with("flag_"): return Flags.problem(g, p) == ""
	if not World.wonder_at(g, p).is_empty() or g.post == p: return false
	if not World.reachable(g, p.x, p.y) or World.room_at(g, p) or not decor_at(g, p).is_empty(): return false
	if tool != "wall" and not Below.at(g, p).is_empty(): return false  # for a wall they move over, see Below.give_way
	if tool == "wall": return not g.walls.has(p)
	if Data.DECOR.has(tool): return not g.walls.has(p)
	return g.floors.get(p, "") != tool and not g.walls.has(p)

static func plan_cost(tool: String, n: int) -> Dictionary:
	if n == 0 or tool in ["erase", "unpillar"]: return {}
	if tool == "pillar": return {"stone": Aegis.COST.stone * n, "spirit": Aegis.COST.spirit * n}
	if tool.begins_with("flag_"):
		var each := {}
		for res: String in Flags.COST: each[res] = Flags.COST[res] * n
		return each
	if Slope.TOOLS.has(tool): return Slope.cost(tool, n)
	if tool == "wall": return {"stone": ceili(n / float(Data.WALL_PER))}
	if Data.FLOORS.has(tool): return {Data.FLOORS[tool].res: ceili(n / float(Data.FLOORS[tool].per))}
	var cost: Dictionary = Data.DECOR[tool].cost.duplicate()
	for res: String in cost: cost[res] *= n
	return cost

static func paint(g: Dictionary, tool: String, tiles: Array[Vector2i]) -> bool:
	var cost := plan_cost(tool, tiles.size())
	if tiles.is_empty() or not can_afford(g, cost): return false
	if Slope.TOOLS.has(tool):
		if not Slope.paint(g, tool, tiles): return false
		pay(g, cost)
		if tool == "stream": for n: Dictionary in g.nodes.duplicate(): if Vector2i(n.x, n.y) in tiles: _clear_node(g, n)
		return true
	pay(g, cost)
	if tool == "wall": Below.give_way(g, tiles)
	var hit := {}
	for p in tiles: hit[p] = true
	if tool not in ["erase", "unpillar"]:
		for n: Dictionary in g.nodes.duplicate():
			if hit.has(Vector2i(n.x, n.y)): _clear_node(g, n)
	for p in tiles:
		match tool:
			"erase":
				if not g.floors.erase(p) and not g.walls.erase(p): g.stairs.erase(p)
				g.decor.erase(decor_at(g, p))
				Flags.remove(g, Flags.at(g, p))
			"pillar": Aegis.plant(g, p)
			"unpillar": Aegis.remove(g, Aegis.at(g, p))
			"wall":
				g.floors.erase(p)
				g.walls[p] = true
			_:
				if tool.begins_with("flag_"): Flags.plant(g, tool.trim_prefix("flag_"), p)
				elif Data.DECOR.has(tool): g.decor.append({"kind": tool, "x": p.x, "y": p.y})
				else: g.floors[p] = tool
	g.edit_n += 1
	return true

static func refund(r: Dictionary) -> Dictionary:
	var cost := room_cost(r.type, r.mat)
	if r.done:
		var more := Works.spent(r)
		for res: String in more: cost[res] = cost.get(res, 0) + more[res]
		for res: String in cost: cost[res] = cost[res] / 2
	if r.has("up"):
		var held := Works.cost(r, Works.grade(r) + 1)
		for res: String in held: cost[res] = cost.get(res, 0) + held[res]
	return cost

static func demolish(g: Dictionary, id: int) -> void:
	var r := Brain.room(g, id)
	if r.is_empty(): return
	var back := refund(r)
	for res: String in back: g.stock[res] += back[res]
	Refit.undo(g, r)
	g.rooms.erase(r)
	Essence.settle(g)
	for d: Dictionary in g.disciples:
		if d.task.get("room", -1) == id: d.task = {}

## The next pill to refine: an order below its target whose ingredients are in stock.
static func next_order(g: Dictionary) -> String:
	for p: String in ["thunder", "foundation", "heal", "calm", "qi", "vigor", "renewal", "clarity"]:
		if g.pills[p] < g.orders[p] + Market.promised(g, p) and can_afford(g, Data.PILLS[p].cost): return p
	return ""

## Things only the player can decide, for the alert chips: [text, where to look]. See Steward.asks.
## `left` is what Steward.left says, if whoever asks knows it already.
static func alerts(g: Dictionary, left := Steward.left(g)) -> Array:
	var road := []
	if Roam.on(g) and not War.on(g): road.append(["%s, %d hours" % ["On the road home" if g.roam.next < 0 else "On the road to %s" % Roam.name_at(g, g.roam.next), Roam.hours_left(g)], -17])
	var read := Steward.unread(g).size()
	if Karma.toll(g) and Karma.left(g) == 1: road.append([Karma.standing(g), -7])
	return road + left.map(func(a: Dictionary) -> Array: return [a.text, a.to]) + ([["Something new to read about" if read == 1 else "%d new things to read about" % read, -33]] if read else [])

## A job that has work waiting but that no disciple's priorities allow.
static func unstaffed(g: Dictionary) -> String:
	var has := func(type: String) -> bool: return g.rooms.any(func(r: Dictionary) -> bool: return r.type == type and r.done)
	var waiting := {
		"build": g.rooms.any(Works.wanted),
		"alchemy": has.call("alchemy") and next_order(g) != "",
		"forge": (has.call("forge") or has.call("loom")) and Items.next_craft(g) != "",
		"farm": has.call("garden") and g.stock.herbs < 10,
		"gather": g.stock.wood < 15 or g.stock.stone < 15,
	}
	for job: String in waiting:
		if waiting[job] and not g.disciples.any(func(d: Dictionary) -> bool: return d.prio[job] > 0): return job
	return ""

## The best nearby plot for a room, so newcomers can learn from a good example.
static func suggest(g: Dictionary, type: String, mat: String, but := -1, far := 9) -> Vector2i:
	if but < 0:
		var court := Precinct.spot(g, type, mat)
		if court.x >= 0: return court
	if Layout.drawn(g) and but < 0:
		var kept := Layout.spot(g, type)
		if kept.x >= 0: return kept
	if type == Goods.ROOM and but < 0:
		var near := Goods.suggest(g)
		if near.x >= 0: return near
	if type == Relay.ROOM and but < 0:
		var away := Relay.suggest(g)
		if away.x >= 0: return away
	var c := World.center(g)
	var best := c
	var top := -1e9
	for y in range(c.y - far, c.y + far + 1):
		for x in range(c.x - far, c.x + far + 1):
			if World.place_problem(g, type, x, y, but) or Precinct.unfit(g, type, Rect2i(x, y, Data.ROOMS[type].w, Data.ROOMS[type].h)): continue
			# As long as there is ground with a lane round it, nothing is put wall to wall.
			if far < 32 and Streets.close(g, type, Vector2i(x, y), but): continue
			var s: float = FengShui.score(g, {"id": but if but >= 0 else -2, "type": type, "mat": mat, "x": x, "y": y}).score - Vector2(x - c.x, y - c.y).length() * 1.5 + Roads.ease_of(g, type, Vector2i(x, y), but)
			if s > top:
				top = s
				best = Vector2i(x, y)
	# A full valley: look further out rather than point at ground that is taken.
	if top == -1e9 and far < 32: return suggest(g, type, mat, but, far + 8)
	return best
