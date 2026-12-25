extends SceneTree
## godot --headless --path . -s tests/run.gd [-- bot [seed ...]]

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
		for m in get_script().get_script_method_list():
			if m.name.begins_with("test_"): call(m.name)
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
