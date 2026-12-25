extends SceneTree
## godot --headless --path . -s tests/run.gd [-- bot [seed ...] | part I N]

var failed := 0
var count := 0

func ok(cond: bool, what: String) -> void:
	count += 1
	if not cond:
		failed += 1
		printerr("FAIL  ", what)

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.has("bot"): Bot.new().run(self, Array(args.slice(1)).map(func(a: String) -> int: return int(a)) if args.size() > 1 else [1, 2, 3])
	else:
		# "part 0 4" runs every fourth test, so four of these side by side cover them all.
		var share: Array = [int(args[1]), int(args[2])] if args.size() == 3 and args[0] == "part" else [0, 1]
		var tests: Array = get_script().get_script_method_list().map(func(m: Dictionary) -> String: return m.name).filter(func(n: String) -> bool: return n.begins_with("test_"))
		for i in tests.size(): if i % share[1] == share[0]: call(tests[i])
	print("%d checks, %d failed" % [count, failed])
	quit(1 if failed else 0)

func game(s := 7) -> Dictionary: return Sim.new_game(s, "Test")

func put(g: Dictionary, type: String, mat := "timber") -> Dictionary:
	for y in g.h:
		for x in g.w:
			if World.place_problem(g, type, x, y) == "":
				var r := {"id": g.next_id, "type": type, "mat": mat, "x": x, "y": y, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0}
				g.next_id += 1
				g.rooms.append(r)
				return r
	return {}

func test_voice() -> void:
	ok(Voice.clean("The rain found my boots again.\nThen stop leaving them by the door.", "Lin", "Tao").size() == 2, "good lines pass")
	for bad: String in ["One line only.", "The rain is here.\nThe rain is here.", "Lin knows that the raiders are near.\nThen we wait for them.", "The roof is dry today.\nTao nods and says we should go.", "It is late, go to bed.\nThat  is odd, go.", "I have swept that stair four times and the snow has won four times.\nThen go to bed now."]:
		ok(Voice.clean(bad, "Lin", "Tao").is_empty(), "refused: %s" % bad.replace("\n", " / "))
	var g := game()
	var talks := 0
	for i in Data.DAY * 5:
		Sim.step(g)
		if g.event: Events.choose(g, 0)
		for x: Dictionary in g.fx:
			if x.kind != "say": continue
			ok(x.has("with") and x.has("second") and (x.second or x.reply != ""), "a spoken line names the listener and the answer")
		g.fx.clear()
		for d: Dictionary in g.disciples:
			if d.task.get("kind", "") not in Mind.SOCIAL or d.task.get("met", false): continue
			ok(d.task.has("topic"), "the topic is known on the way")
			var b := Voice.brief(g, d, Person.find(g, d.task.with), d.task)
			ok(b.count("\n") == 2 and not b.contains("{"), "brief is complete: %s" % b)
			talks += 1
	ok(talks > 2, "people set out to talk")
	for k: String in Mind.LINES: ok(Voice.GIST.has(k), "a gist for %s" % k)

func test_world() -> void:
	for s in 25:
		var g := game(s)
		ok(g.terrain == game(s).terrain, "same seed, same valley")
		ok(g.nodes.all(func(n: Dictionary) -> bool: return World.reachable(g, n.x, n.y)), "nodes reachable, seed %d" % s)
		var c := World.center(g)
		ok(World.place_problem(g, "altar", c.x - 2, c.y - 2) == "", "centre buildable, seed %d" % s)
		var land := 0
		for i in g.w * g.h: land += int(World.reachable(g, i % g.w, i / g.w))
		ok(land > 1300, "enough walkable land, seed %d: %d" % [s, land])

func test_placement_rejects_unreachable() -> void:
	var g := game()
	var t: PackedByteArray = g.terrain
	t.fill(World.GRASS)
	for y in g.h: t[y * g.w + 5] = World.ROCK
	g.terrain = t
	ok(World.place_problem(g, "dorm", 0, 10) == "Nobody can walk here", "walled-off land refused")
	ok(World.place_problem(g, "dorm", 10, 10) == "", "open land accepted")
	ok(World.place_problem(g, "dorm", -1, 10) != "", "outside refused")

func test_feng_shui() -> void:
	var g := game()
	var c := World.center(g)
	var spot := {"type": "alchemy", "mat": "timber", "x": c.x, "y": c.y}
	var a := FengShui.score(g, spot)
	var total := 0
	for w: Array in a.why: total += w[1]
	ok(total == a.score, "reasons add up to the score")
	spot.mat = "jade"
	ok(FengShui.score(g, spot).score == a.score - 40, "water stifles a fire room, wood feeds it")
	ok(FengShui.harmony("water", "wood") == 30 and FengShui.harmony("metal", "wood") == -25, "harmony follows the cycles")

func test_build_and_refund() -> void:
	var g := game()
	var c := World.center(g)
	var before: Dictionary = g.stock.duplicate()
	ok(Sim.build_problem(g, "altar", "stone", c.x, c.y) == "Not learned yet", "locked rooms refused")
	ok(Sim.build(g, "dorm", "timber", c.x - 1, c.y - 1), "dorm placed")
	ok(g.stock.wood == before.wood - 14, "cost paid")
	ok(not Sim.build(g, "dorm", "timber", c.x, c.y), "overlap refused")
	Sim.demolish(g, g.rooms[0].id)
	ok(g.stock == before, "unfinished work refunds fully")
	g.stock.wood = 0
	ok(Sim.build_problem(g, "dorm", "timber", c.x, c.y) == "Need 14 more timber", "says what is missing")

func test_breakthrough() -> void:
	var g := game()
	var d: Dictionary = g.disciples[0]
	d.stage = 3
	d.law = "tide"
	d.qi = Cultivation.need(d) - 1
	ok(not Cultivation.can_break(d), "needs full Qi")
	d.qi = Cultivation.need(d)
	var o := Cultivation.odds(g, d, false)
	ok(Cultivation.odds(g, d, true).chance >= o.chance + 15, "pill helps")
	var won := 0
	for i in 400:
		var h := g.duplicate(true)
		h.rng = i * 7919
		if Cultivation.attempt(h, h.disciples[0], false): won += 1
		else: ok(h.disciples[0].scars.size() == 1 and h.disciples[0].qi < Cultivation.need(d) * 0.7, "failure leaves a scar and costs Qi")
	ok(absf(won / 4.0 - o.chance) < 8, "shown odds are the real odds: %d%% vs %d%%" % [won / 4, o.chance])

func test_law_and_stage() -> void:
	var g := game()
	var d: Dictionary = g.disciples[0]
	Cultivation.gain(g, d, 500)
	ok(d.stage == 0 and d.qi == 100, "a mortal without a law waits")
	Cultivation.choose_law(g, d, "ember")
	ok(d.stage == 1 and d.qi == 0, "choosing a law begins Qi Gathering")

func trib_game() -> Dictionary:
	var g := game()
	put(g, "altar", "stone")
	var d: Dictionary = g.disciples[0]
	d.stage = 6
	d.law = "tide"
	d.qi = Cultivation.need(d)
	d.traits = ["warm", "curious"]
	d.hp = Person.max_hp(d)
	Trib.start(g, d, false)
	return g

func test_tribulation() -> void:
	var live := 0
	for i in 300:
		var g := trib_game() if i == 0 else {}
		if i: g = trib_base.duplicate(true)
		else: trib_base = g.duplicate(true)
		g.rng = i * 104729
		while not g.trib.result: Trib.strike(g, "guard" if g.trib.wave >= 4 else "endure")
		live += int(g.trib.result == "core")
	ok(live > 200, "a prepared disciple who guards late usually lives: %d/300" % live)
	var g := trib_base.duplicate(true)
	Trib.strike(g, "endure")
	SaveGame.store(g, "user://t.save")
	var h := SaveGame.load_game("user://t.save")
	ok(h.trib.wave == 1 and h.trib.hp == g.trib.hp, "resumes mid-tribulation")
	var t: int = h.time
	Sim.step(h)
	ok(h.time == t, "time waits for the tribulation")
	Trib.withdraw(h)
	ok(h.disciples.size() == 3 and h.disciples[0].scars.has("meridian") and h.disciples[0].stage == 6, "withdrawing saves a life at a price")
	Trib.close(h)
	ok(h.trib.is_empty(), "closes")
var trib_base := {}

func test_save_corruption() -> void:
	var p := "user://c.save"
	for x: String in ["", ".old", ".broken"]: DirAccess.remove_absolute(p + x)
	ok(SaveGame.load_game(p).is_empty(), "no save is fine")
	var g := game()
	SaveGame.store(g, p)
	g.time = 999
	SaveGame.store(g, p)
	ok(SaveGame.load_game(p) == g, "round trip is exact")
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string("not a save at all, sorry")
	f.close()
	ok(SaveGame.load_game(p).get("time", 0) == 120, "falls back to the previous save")
	ok(FileAccess.file_exists(p + ".broken"), "broken file kept")
	var whole := FileAccess.get_file_as_bytes(p + ".old")
	f = FileAccess.open(p, FileAccess.WRITE)
	f.store_buffer(whole.slice(0, whole.size() / 2))
	f.close()
	ok(SaveGame.load_game(p).get("time", 0) == 120, "truncated save falls back")

func test_replay() -> void:
	var a := game(3)
	for i in 1500: Sim.step(a)
	SaveGame.store(a, "user://r.save")
	var b := SaveGame.load_game("user://r.save")
	for g: Dictionary in [a, b]:
		g.event = {}
		for i in 1000:
			Sim.step(g)
			if g.event: Events.choose(g, 0)
	a.fx = []
	b.fx = []
	ok(a == b, "a loaded game continues identically")

func test_everyone_gone() -> void:
	var g := game()
	for d: Dictionary in g.disciples.duplicate(): Person.remove(g, d, true)
	ok(g.lost, "an empty sect is lost")
	var t: int = g.time
	for i in 100: Sim.step(g)
	ok(g.time == t, "and time stops")

func test_events() -> void:
	for id: String in Events.IDS:
		for i in 3:
			var g := game()
			g.stock = {"wood": 50, "stone": 50, "rice": 50, "meals": 50, "herbs": 50, "spirit": 50}
			g.event = {"id": id, "who": g.disciples[0].id, "other": g.disciples[1].id, "recruit": Person.create(g, Vector2(22, 22))}
			var v := Events.view(g)
			if i >= v.options.size(): continue
			ok(v.title != "" and v.options[i][1] != "", "%s explains itself" % id)
			Events.choose(g, i)
			ok(g.event.is_empty(), "%s option %d resolves" % [id, i])
	var g := game()
	g.stock.rice = 0
	g.event = {"id": "refugees", "who": g.disciples[0].id}
	Events.choose(g, 0)
	ok(g.stock.rice == 0 and g.event, "an unaffordable choice does nothing")

func test_neglect() -> void:
	for s in 4:
		var g := game(s)
		for i in Data.DAY * 25:
			Sim.step(g)
			if g.event: Events.choose(g, Events.view(g).options.size() - 1)
			if g.lost: break
		for res: String in g.stock: ok(g.stock[res] >= 0, "stock never negative")

func test_unstaffed_job_is_reported() -> void:
	var g := game()
	put(g, "alchemy")
	g.stock.herbs = 20
	for d: Dictionary in g.disciples: Person.set_focus(d, "cultivate")
	ok(Sim.alerts(g).any(func(a: Array) -> bool: return a[0] == "Nobody is set to refine pills"), "warns when no one refines")
	Person.set_focus(g.disciples[0], "alchemy")
	ok(Sim.unstaffed(g) == "", "and stops when someone does")

func test_free_building() -> void:
	var g := game()
	var c := World.center(g)
	g.stock.stone = 100
	var ring := Sim.plan(g, "wall", c - Vector2i(3, 3), c + Vector2i(3, 3), false)
	ok(ring.size() == 24, "a dragged wall is a ring: %d" % ring.size())
	ok(Sim.paint(g, "wall", ring) and g.stock.stone == 88, "walls cost one stone per two tiles")
	var way := World.path(g, Vector2(c), c + Vector2i(5, 0))
	ok(way.size() > 0, "a sealed ring never traps anyone")
	ok(Sim.paint(g, "erase", [c + Vector2i(0, 3)] as Array[Vector2i]), "a gate can be opened")
	way = World.path(g, Vector2(c), c + Vector2i(5, 0))
	ok(not way.any(func(p: Vector2i) -> bool: return g.walls.has(p)), "people walk round to the gate")
	var both := Sim.plan(g, "slate", c + Vector2i(1, 0), c + Vector2i(2, 0), true)
	ok(both.has(c + Vector2i(-2, 0)) and both.size() == 4, "mirror copies across the axis")
	g.stock.stone = 0
	ok(not Sim.paint(g, "slate", both) and g.floors.is_empty(), "nothing is laid without materials")

func test_ornaments_shape_feng_shui() -> void:
	var g := game()
	var c := World.center(g)
	var spot := {"type": "alchemy", "mat": "stone", "x": c.x, "y": c.y}
	var before: int = FengShui.score(g, spot).score
	g.decor.append({"kind": "blossom", "x": c.x - 1, "y": c.y})
	ok(FengShui.score(g, spot).score == before + 5, "wood feeds a fire room")
	g.decor.append({"kind": "basin", "x": c.x - 1, "y": c.y + 1})
	ok(FengShui.score(g, spot).score == before - 1, "water stifles it")
	ok(World.place_problem(g, "dorm", c.x - 2, c.y - 1) == "Overlaps the blossom tree", "rooms cannot cover ornaments")

func test_old_saves_gain_the_new_world() -> void:
	var g := game()
	for k: String in ["sects", "region", "guests", "relics", "told", "wonders", "raid_sect"]: g.erase(k)
	for d: Dictionary in g.disciples: for k: String in ["mem", "wish", "last", "why", "relic"]: d.erase(k)
	g.rivalry = 2
	g.raid_kind = "rival"
	SaveGame.store(g, "user://old.save")
	var h := SaveGame.load_game("user://old.save")
	ok(h.sects.iron.rel == -36.0 and not h.has("rivalry"), "old grudges carry over: %s" % h.sects.iron.rel)
	ok(h.region.sites.size() == 23 and h.wonders.size() > 0, "an old valley gets a region and old places")
	for i in Data.DAY * 3:
		Sim.step(h)
		if h.event: Events.choose(h, 0 if Events.view(h).options[0][2] else Events.view(h).options.size() - 1)
	ok(h.time > g.time + Data.DAY * 2, "and plays on")

func test_every_tale() -> void:
	for id: String in Tales.LIST:
		var t: Dictionary = Tales.LIST[id]
		for i: int in t.options.size():
			for luck in 2:
				var g := game(luck * 31 + i)
				g.goal = 10
				for r: String in g.stock: g.stock[r] = 60
				for p: String in g.pills: g.pills[p] = 2
				if t.has("sect"): for s: String in g.sects: g.sects[s].rel = (t.sect[0] + t.sect[1]) / 2.0
				put(g, "dorm")
				put(g, "dorm")
				var e := {}
				if t.at != "home":
					var kind: String = t.at if t.at != "road" else "ruin"
					var s: Dictionary = g.region.sites.filter(func(x: Dictionary) -> bool: return x.kind == kind)[0]
					s.ready = 0
					ok(Region.send(g, [g.disciples[0].id, g.disciples[1].id], s.id), "a party sets out")
					e = {"trip": g.region.trips[0].id, "site": s.id, "sect": s.sect}
				Tales.begin(g, [id], e)
				if t.has("guest"):
					ok(g.guests.size() == 1 and not g.event, "%s walks in first" % id)
					for k in 900: if not g.event: Sim.step(g)
				ok(g.event.get("id", "") == id, "%s opens" % id)
				if g.event.is_empty(): continue
				var v := Events.view(g)
				ok("{" not in v.title + v.text + str(v.options.map(func(o: Array) -> String: return o[0] + o[1])), "%s has no gaps: %s" % [id, v])
				ok(v.options[i][2], "%s option %d affordable when rich" % [id, i])
				var before: int = g.stock.herbs
				Events.choose(g, i)
				ok(g.event.is_empty(), "%s option %d resolves" % [id, i])
				if t.options[i].get("gain", {}).get("herbs", 0) < 0: ok(g.stock.herbs == before + t.options[i].gain.herbs, "%s takes what it says" % id)
				for d: Dictionary in Person.everyone(g): ok(d.hp > 0 and is_finite(d.mood), "nobody breaks")
	var g := game()
	for r: String in g.stock: g.stock[r] = 0
	g.event = {"id": "ultimatum", "who": g.disciples[0].id, "sect": "iron"}
	Events.choose(g, 0)
	ok(g.event.size() > 0 and g.stock.spirit == 0, "nobody pays with empty hands")

func test_journeys() -> void:
	var g := game()
	g.goal = 5
	var ids: Array = g.disciples.map(func(d: Dictionary) -> int: return d.id)
	var s: Dictionary = g.region.sites.filter(func(x: Dictionary) -> bool: return x.kind == "vale")[0]
	ok(Region.problem(g, ids, s) == "Someone must stay home", "the mountain is never left empty")
	ok(Region.send(g, ids.slice(0, 2), s.id) and g.disciples.size() == 1 and Person.everyone(g).size() == 3, "two leave, one stays")
	ok(Region.problem(g, [ids[2]], s) != "", "nobody follows to the same place")
	SaveGame.store(g, "user://j.save")
	g = SaveGame.load_game("user://j.save")
	g.next_raid = 99999
	for i in Data.DAY * 9:
		Sim.step(g)
		if g.event: Events.choose(g, 0 if Events.view(g).options[0][2] else 1)
	ok(g.region.trips.is_empty() and g.disciples.size() >= 3 and g.region.done == 1, "they come home")
	ok(g.disciples.any(func(d: Dictionary) -> bool: return d.mem.any(func(m: Dictionary) -> bool: return m.kind == "journey")), "and remember the road")
	ok(g.region.sites[s.id].known and g.region.sites[s.id].ready > 0, "the place is marked and needs time")
	var weak := Region.odds(g, g.disciples.slice(0, 1), s)
	ok(Region.odds(g, g.disciples.slice(0, 3), s) >= weak, "numbers help")

func test_sects() -> void:
	var g := game()
	g.stock.spirit = 50
	ok(not Sects.act(g, "reed", "ally"), "allies must be earned")
	ok(Sects.act(g, "reed", "gift") and g.stock.spirit == 45 and g.sects.reed.rel == 27, "a gift warms them")
	ok(not Sects.act(g, "reed", "gift"), "once every three days")
	ok(Sects.act(g, "reed", "pact"), "friends trade")
	var herbs: int = g.stock.herbs
	g.time += 2 * Data.DAY
	Sects.daily(g)
	ok(g.stock.herbs == herbs + 10, "and the caravan comes")
	g.sects.reed.rel = 70.0
	ok(Sects.act(g, "reed", "ally"), "sworn at last")
	g.raid_kind = "rival"
	g.raid_sect = "iron"
	g.next_raid = g.time
	Sim.step(g)
	ok(g.enemies.size() > 0 and g.enemies[0].kind == "Iron Lotus blade", "the Iron Lotus attacks")
	ok(g.guests.filter(func(u: Dictionary) -> bool: return u.stage == "fight").size() == 2, "and allies answer")
	for i in 3000: if g.enemies: Sim.step(g)
	ok(g.enemies.is_empty(), "the raid ends")
	Sects.change(g, "reed", -60, "Test")
	ok(not g.sects.reed.ally and g.sects.reed.notes[0] == ["Test", -60], "alliances can be lost, and we are told why")

func test_minds() -> void:
	var g := game(5)
	g.next_raid = 999999
	g.stock.rice = 200
	var kinds := {}
	for i in Data.DAY * 8:
		Sim.step(g)
		if g.event: Events.choose(g, Events.view(g).options.size() - 1)
		for d: Dictionary in g.disciples: kinds[d.task.get("kind", "")] = kinds.get(d.task.get("kind", ""), 0) + 1
	ok(kinds.has("chat") and kinds.has("visit"), "people talk and explore on their own: %s" % kinds)
	ok(kinds.get("gather", 0) > kinds.get("chat", 0), "but the work still gets done")
	ok(g.disciples.all(func(d: Dictionary) -> bool: return d.mem.size() > 0 and d.mem.size() <= Mind.KEEP and d.wish.size() > 0 and Mind.temper_text(d) != ""), "everyone remembers and wants something")
	var a: Dictionary = g.disciples[0]
	var b: Dictionary = g.disciples[1]
	b.downed = true
	b.hp = 1.0
	a.task = {}
	a.food = 90.0
	a.rest = 90.0
	a.hp = Person.max_hp(a)
	Person.set_focus(a, "cultivate")
	var opts := Mind.options(g, a)
	ok(opts.any(func(o: Dictionary) -> bool: return o.kind == "tend"), "the wounded are not ignored")
	for k in 60: Mind.remember(g, a, "x", "thing %d" % k, 0.1)
	Mind.remember(g, a, "loss", "We lost Someone", -10)
	ok(a.mem.size() <= Mind.KEEP and Mind.strongest(g, a, 1)[0].val == -10, "strong memories outlive small ones")

func test_treasures() -> void:
	var g := game()
	var d: Dictionary = g.disciples[0]
	var was := Person.attack(d)
	g.relics = ["needle", "bell"]
	Sim.give_relic(g, d, "needle")
	ok(is_equal_approx(Person.attack(d), was * 1.2) and g.relics == ["bell"], "a treasure helps its bearer")
	Sim.give_relic(g, d, "bell")
	ok(is_equal_approx(Person.attack(d), was) and g.relics == ["needle"], "one each")
	Person.remove(g, d, true)
	ok(g.relics.has("bell"), "and it is not lost with them")

func test_a_raid_ends_once() -> void:
	var g := game()
	g.next_raid = g.time
	Sim.step(g)
	ok(g.enemies.size() > 0, "a raid comes")
	g.enemies.resize(1)
	Combat._hit_enemy(g, g.enemies[0], 9999, g.disciples[0])
	Sim.step(g)
	ok(g.raids == 1 and g.enemies.is_empty() and g.next_raid > g.time + 4 * Data.DAY, "a disciple's last blow ends it")
	g.next_raid = g.time
	g.time = 80 * Data.DAY + 1
	Sim.step(g)
	ok(g.enemies.size() > 3, "a big one")
	g.stock.wood = 100
	for d: Dictionary in g.disciples:
		d.downed = true
		d.hp = 1.0
	Sim.step(g)
	ok(g.stock.wood == 70 and g.raids == 1 and g.enemies.is_empty(), "a lost raid robs once: %d" % g.stock.wood)
